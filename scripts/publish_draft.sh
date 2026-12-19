#!/usr/bin/env bash
# Publish the drafts in the private drafts repo that are marked ready with `draft: false`.
#
# Drafts live in posts/ of the private repo (see "Drafts stay private" in AGENTS.md). Flip a draft's front matter to
# `draft: false` there when it is ready. This script finds every such draft and, for each one:
#
#   1. refuses it while a `TODO(andrew):` is left in it, or when content/posts/ already has a post of that name,
#   2. copies it to content/posts/ without agent prompt files (agent.md) and drops the `draft: false` line, since
#      published posts don't carry the key,
#   3. builds the site once as production does, to check what was copied,
#   4. commits it here and pushes main, which deploys the site (not with --keep-source),
#   5. removes it from the private repo, then commits and pushes that deletion (not with --keep-source).
#
# Drafts with no `draft` key or `draft: true` are left alone. Run it on an up to date main. Each commit holds only the
# post's own paths, so other changes in either working tree are left as they are. The private repo loses a post only
# after the push here went through.
#
# Usage:
#   scripts/publish_draft.sh              publish every draft marked `draft: false`
#   scripts/publish_draft.sh <name>...    only these drafts, by name (2026-11-21-skills)
#   scripts/publish_draft.sh -n           list what would be published, change nothing (or set DRY_RUN=1)
#   scripts/publish_draft.sh --keep-source   copy the posts and stop: nothing is committed or pushed, and they stay in
#                                         the private repo. The publish-posts workflow uses it: it opens the PR,
#                                         and the private repo's remove-published workflow clears the post after
#                                         the merge.
#
# DRAFTS_REPO sets the private repo's path (default: ../awalsh128.github.io.private).

set -euo pipefail

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
# shellcheck source=lib/scripts-common/all.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/scripts-common/all.sh"

drafts_repo="${DRAFTS_REPO:-${root}/../awalsh128.github.io.private}"
posts_dir="${root}/content/posts"
keep_source=0
wanted=()

for arg in "$@"; do
  # DRY_RUN is read by dryrun_enabled.
  # shellcheck disable=SC2034
  case "${arg}" in
    -n | --dry-run) DRY_RUN=1 ;;
    --keep-source) keep_source=1 ;;
    -*) fail "unknown option: ${arg}" ;;
    *) wanted+=("${arg%/}") ;;
  esac
done

[[ -d "${drafts_repo}/posts" ]] || fail "no posts/ in ${drafts_repo} (set DRAFTS_REPO)"
drafts_repo="$(cd "${drafts_repo}" && pwd)"

# The post file of a draft: index.md for a bundle, the file itself for a single-file draft.
post_file() {
  local entry="$1"
  if [[ -d "${entry}" ]]; then echo "${entry}/index.md"; else echo "${entry}"; fi
}

# Succeeds when the file's front matter, the block between the first two --- lines, has `draft: false`.
is_ready() {
  [[ -f "$1" ]] && awk '
    NR == 1 { if ($0 != "---") exit 1; next }
    $0 == "---" { exit !found }
    /^draft:[[:space:]]*false[[:space:]]*$/ { found = 1 }
    END { exit !found }
  ' "$1"
}

# Copy a file, leaving out its front matter's `draft: false` line.
strip_draft_key() {
  awk '
    NR == 1 { print; infm = 1; next }
    infm && $0 == "---" { infm = 0 }
    infm && /^draft:[[:space:]]*false[[:space:]]*$/ { next }
    { print }
  ' "$1" > "$2"
}

selected() {
  local name="$1" w
  [[ ${#wanted[@]} -eq 0 ]] && return 0
  for w in "${wanted[@]}"; do
    [[ "${w}" == "${name}" || "${w}" == "${name%.md}" ]] && return 0
  done
  return 1
}

ready=()
blocked=0
skipped=0
shopt -s nullglob
for entry in "${drafts_repo}"/posts/*; do
  name="$(basename "${entry}")"
  [[ -d "${entry}" || "${entry}" == *.md ]] || continue
  selected "${name}" || continue
  if ! is_ready "$(post_file "${entry}")"; then
    skipped=$((skipped + 1))
    continue
  fi
  if grep -rn --exclude=agent.md 'TODO(andrew)' "${entry}" > /dev/null 2>&1; then
    info "blocked, unresolved TODO(andrew): ${name}"
    grep -rn --exclude=agent.md 'TODO(andrew)' "${entry}" | sed "s|^${drafts_repo}/||; s|^|  |" >&2
    blocked=$((blocked + 1))
    continue
  fi
  if [[ -e "${posts_dir}/${name}" ]]; then
    info "blocked, content/posts/${name} already exists"
    blocked=$((blocked + 1))
    continue
  fi
  ready+=("${name}")
done

info "${#ready[@]} ready, ${blocked} blocked, ${skipped} not marked draft: false"
if [[ ${#ready[@]} -eq 0 ]]; then
  [[ ${blocked} -eq 0 ]] || exit 1
  exit 0
fi
printf '  %s\n' "${ready[@]}" >&2
dryrun_enabled && exit 0

# Publishing pushes main, so check that it can before copying anything.
if [[ ${keep_source} -eq 0 ]]; then
  cd "${root}"
  git_require_branch main
  git -C "${root}" fetch -q origin main
  git -C "${root}" merge-base --is-ancestor origin/main HEAD || fail "main is behind origin/main: pull first"
fi

copied=()
undo() {
  local c
  for c in "${copied[@]}"; do rm -rf "${posts_dir:?}/${c}"; done
}

for name in "${ready[@]}"; do
  src="${drafts_repo}/posts/${name}"
  if [[ -d "${src}" ]]; then
    cp -r "${src}" "${posts_dir}/${name}"
    copied+=("${name}")
    rm -f "${posts_dir}/${name}/agent.md"
    strip_draft_key "${src}/index.md" "${posts_dir}/${name}/index.md"
  else
    copied+=("${name}")
    strip_draft_key "${src}" "${posts_dir}/${name}"
  fi
done

hugo_bin="${root}/.tools/hugo"
[[ -x "${hugo_bin}" ]] || hugo_bin="hugo"
declare build_dir
tempdir_make build_dir
info "building the site to check the new posts"
if ! (cd "${root}" && HUGO_ENVIRONMENT=production "${hugo_bin}" --gc --minify -d "${build_dir}" > /dev/null); then
  undo
  fail "the site did not build with the new posts, so they were not copied (run hugo to see why)"
fi

if [[ ${keep_source} -eq 1 ]]; then
  info "copied ${#ready[@]} post(s); left in the private repo (--keep-source)"
  [[ ${blocked} -eq 0 ]] || exit 1
  exit 0
fi

for name in "${ready[@]}"; do
  git -C "${root}" add -- "content/posts/${name}"
  git -C "${root}" commit -q -m "feat(post): publish ${name%.md}" -- "content/posts/${name}"
done
git -C "${root}" push -q origin main || fail "the push failed: the posts are committed here and still in the private repo"

# Only paths that are in the private repo's HEAD can be committed as deletions; a draft never committed just goes.
tracked=()
for name in "${ready[@]}"; do
  [[ -z "$(git -C "${drafts_repo}" ls-tree --name-only HEAD -- "posts/${name}")" ]] || tracked+=("posts/${name}")
  git -C "${drafts_repo}" rm -r -q --cached --ignore-unmatch -- "posts/${name}"
  rm -rf "${drafts_repo:?}/posts/${name}"
  info "published ${name}"
done
if [[ ${#tracked[@]} -gt 0 ]]; then
  git -C "${drafts_repo}" commit -q -m "chore: remove posts now published

$(printf -- '- %s\n' "${ready[@]}")" -- "${tracked[@]}"
  git -C "${drafts_repo}" push -q || fail "pushed the posts, but not the removal in ${drafts_repo}: push it by hand"
fi
info "pushed ${#ready[@]} post(s) to main and removed them from ${drafts_repo}"
[[ ${blocked} -eq 0 ]] || exit 1
