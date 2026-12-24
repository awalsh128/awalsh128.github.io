#!/usr/bin/env bash
# Merge the private drafts repo into this one, keeping its history. Run once, after this repo is private
# (docs/cloudflare.md, "Merge the drafts repo"); it refuses to run while the repo is public.
#
# In a throwaway clone of the drafts repo, it moves what is worth keeping to where it belongs here:
#
#   posts/<name>   -> content/posts/<name>   drafts keep their `draft:` line, so production builds skip them
#   README.md      -> docs/admin.md          hosting, domain and account notes
#   scripts/bak/   -> archive/blogger/       old Blogger exports
#   scripts/site/  -> archive/jekyll/        old Jekyll posts and drafts
#
# and drops the rest (its workflows, publish scripts and editor config, which this repo already has). It then
# merges that into the current branch and removes the scripts that only made sense while this repo was public:
# the cross-repo draft publishing, the history wipe (it would erase the merged drafts' history), and this
# script. Last, it builds the site as production does. Nothing is pushed.
#
# Usage: scripts/merge_drafts_repo.sh
#
# DRAFTS_REPO sets the drafts repo's path (default: ../awalsh128.github.io.private).

set -euo pipefail

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

drafts_repo="${DRAFTS_REPO:-${root}/../awalsh128.github.io.private}"
cd "${root}"

visibility="$(gh repo view --json visibility --jq .visibility)" || fail "can't read the repo's visibility through gh."
[[ "${visibility}" == PRIVATE ]] || fail "this repo is ${visibility}; make it private first, or the drafts are published."
[[ -z "$(git status --porcelain)" ]] || fail "commit or set aside the changes in this working tree first."
[[ -d "${drafts_repo}/posts" ]] || fail "no drafts repo at ${drafts_repo} (set DRAFTS_REPO)."
[[ -z "$(git -C "${drafts_repo}" status --porcelain)" ]] || fail "the drafts repo has uncommitted changes."

clone="$(mktemp -d)"
build_dir="$(mktemp -d)"
trap 'rm -rf "${clone}" "${build_dir}"' EXIT
git clone --quiet --no-local "${drafts_repo}" "${clone}"

# Refuse before changing anything when a draft has the name of a post that is already here.
for draft in "${clone}"/posts/*; do
  name="$(basename "${draft}")"
  [[ ! -e "content/posts/${name}" ]] || fail "content/posts/${name} already exists; rename the draft first."
done

info "moving the drafts repo's files into this repo's layout."
(
  cd "${clone}"
  mkdir -p content docs archive
  git mv posts content/posts
  git mv README.md docs/admin.md
  if [[ -d scripts/bak ]]; then git mv scripts/bak archive/blogger; fi
  if [[ -d scripts/site ]]; then git mv scripts/site archive/jekyll; fi
  git ls-files -z | grep -zv -e '^content/posts/' -e '^docs/admin\.md$' -e '^archive/' | xargs -0r git rm --quiet
  git -c core.hooksPath=/dev/null commit --quiet -m "chore: move drafts and admin notes into the site layout"
)

# Hooks are skipped: these commits only move files, and the pre-commit hook would stage unrelated regenerated files.
info "merging the drafts repo's history."
git fetch --quiet "${clone}" HEAD
git -c core.hooksPath=/dev/null merge --quiet --allow-unrelated-histories --no-edit \
  -m "chore: merge the private drafts repo" FETCH_HEAD

# Removing this script while it runs is safe: bash keeps the open file until it exits.
git rm --quiet scripts/publish_draft.sh .github/chainguard/publish-post.sts.yaml \
  scripts/wipe_git_history.sh scripts/merge_drafts_repo.sh
git -c core.hooksPath=/dev/null commit --quiet -m "chore: remove scripts for the public repo

Drafts now live in content/posts with draft: true, so nothing copies them between repos. A history
wipe would now erase the drafts' history, and the merge is done."

info "building the site as production does."
HUGO_ENVIRONMENT=production "${root}/.tools/hugo" --gc --minify --quiet --destination "${build_dir}"

ready="$(grep -l '^draft: false' content/posts/*/index.md content/posts/*.md 2> /dev/null || true)"
if [[ -n "${ready}" ]]; then
  info "these posts are marked draft: false and go live with the next push to main:"
  echo "${ready}" >&2
fi
info "done. Review with 'git log --stat -3', then push main."
