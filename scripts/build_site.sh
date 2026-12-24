#!/usr/bin/env sh
# Build the site into public/ as production serves it. Cloudflare Workers Builds runs this as the build command
# (docs/cloudflare.md), then deploys public/ with the Worker.
#
# Usage: scripts/build_site.sh
#
# It refreshes the homepage project list through gh when it can, and otherwise builds with the committed list,
# which the pre-commit hook keeps current. It writes the built commit to /version.txt, so the lykotek.com sync in
# .github/workflows/hugo.yml can tell when the deploy is live.

set -eu

# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"
cd "${root}" || fail "can't enter ${root}."

"${root}/scripts/install_hugo.sh"
hugo="${root}/.tools/hugo"

python3 scripts/update_projects.py ||
  info "can't refresh the homepage projects; building with the committed list."
# Fail when a copied Blowfish layout drifts from the theme (docs/site.md, "Year grouping").
scripts/check_theme_overrides.sh
HUGO_ENVIRONMENT=production "${hugo}" --gc --minify

# WORKERS_CI_COMMIT_SHA is set by Workers Builds; elsewhere, use the checked-out commit.
echo "${WORKERS_CI_COMMIT_SHA:-$(git rev-parse HEAD)}" > public/version.txt
