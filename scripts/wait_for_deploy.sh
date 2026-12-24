#!/usr/bin/env bash
# Wait until the live site serves a given commit, or a later one that contains it. The lykotek.com sync in
# .github/workflows/hugo.yml runs it, since Cloudflare deploys the site outside GitHub Actions.
#
# scripts/build_site.sh writes the built commit to /version.txt. A later push can be live before this run checks,
# so a live commit that has this one in its history counts too (GitHub's compare API, through gh).
#
# Usage: scripts/wait_for_deploy.sh <commit>
#
# SITE_URL sets the site (default: https://www.awalsh128.com). TIMEOUT_SECONDS sets how long to wait (default:
# 900). Exits non-zero when the commit isn't live by then.

set -euo pipefail

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

commit="${1:?usage: wait_for_deploy.sh <commit>}"
site_url="${SITE_URL:-https://www.awalsh128.com}"
timeout_seconds="${TIMEOUT_SECONDS:-900}"
repo="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"

# True when the live commit is this one or comes after it.
includes_commit() {
  local live="$1" status
  [[ "${live}" =~ ^[0-9a-f]{40}$ ]] || return 1
  [[ "${live}" == "${commit}" ]] && return 0
  status="$(gh api "repos/${repo}/compare/${commit}...${live}" --jq .status 2> /dev/null)" || return 1
  [[ "${status}" == ahead ]]
}

deadline=$((SECONDS + timeout_seconds))
while ((SECONDS < deadline)); do
  # The query string keeps any cache between here and the Worker from answering with an older file.
  live="$(curl -fsS "${site_url}/version.txt?${commit}" 2> /dev/null || true)"
  if includes_commit "${live}"; then
    info "${site_url} serves ${live}, which includes ${commit}."
    exit 0
  fi
  sleep 15
done
fail "${site_url} isn't serving ${commit} after ${timeout_seconds} seconds (live: ${live:-nothing}); check the Cloudflare build."
