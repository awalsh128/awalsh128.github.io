#!/usr/bin/env bash
# Set up a fresh clone for local development. Safe to re-run; finished steps are skipped.
#
# - Installs Hugo extended into .tools/ (git-ignored), pinned in .hugo-version.
# - Links or installs ShellCheck as .tools/shellcheck, which the editor's shell linting uses.
# - Installs Husky through npm, which enables the repository's git hooks (.husky/).
# - Installs Playwright's headless Chromium, which scripts/resume_to_pdf.sh prints the resume PDF with.
# - Runs a test build, which downloads the Hugo theme module.
#
# Usage: scripts/setup_dev.sh

set -euo pipefail

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
tools_dir="${root}/.tools"
hugo="${tools_dir}/hugo"

# Prerequisites. Go is required by Hugo to fetch the theme module; gh is only needed by the pre-commit hook.
for cmd in git go python3 curl tar node npm; do
  command -v "${cmd}" > /dev/null || fail "${cmd} is required but not installed."
done
if ! command -v gh > /dev/null; then
  info "warning: gh CLI not found; the pre-commit hook will skip syncing homepage projects."
elif ! gh auth status > /dev/null 2>&1; then
  info "warning: gh is not authenticated (run 'gh auth login'); the pre-commit hook will skip syncing" \
    "projects."
fi

# Hugo, pinned to the version the Cloudflare build uses so local and deployed builds match.
"${root}/scripts/install_hugo.sh"

# ShellCheck for the editor's shell linting (.vscode/settings.json points at .tools/shellcheck). Use the
# system one if there is one; otherwise the npm wrapper installs it into .tools/, downloading the official
# release on first run.
if system_shellcheck="$(command -v shellcheck)"; then
  ln -sf "${system_shellcheck}" "${tools_dir}/shellcheck"
else
  info "installing ShellCheck into .tools/..."
  npm install --prefix "${tools_dir}" --no-audit --no-fund --silent shellcheck@4.1.0
  "${tools_dir}/node_modules/.bin/shellcheck" --version > /dev/null
  ln -sf node_modules/shellcheck/bin/shellcheck "${tools_dir}/shellcheck"
fi

# Git hooks: Husky's `prepare` script points core.hooksPath at .husky/_ during npm install.
info "installing npm dependencies (enables the Husky git hooks)..."
(cd "${root}" && npm install --no-audit --no-fund --silent)

# Headless Chromium for the resume PDF, at the version the pinned playwright package expects. Re-running is a
# no-op once it's cached in ~/.cache/ms-playwright.
info "installing Playwright's headless Chromium (prints the resume PDF)..."
(cd "${root}" && npx --no-install playwright install chromium-headless-shell)

# Test build; the first build also downloads the theme module pinned in go.mod.
info "running a test build (downloads the theme module on first run)..."
(cd "${root}" && "${hugo}" --gc --quiet)

info "done. Preview with: .tools/hugo server"
