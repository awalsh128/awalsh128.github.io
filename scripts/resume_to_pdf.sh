#!/usr/bin/env bash
# Render content/resume.md to content/resume.pdf with the same layout and styling as the web page.
#
# Builds the site into a temporary directory, serves it on localhost, and prints the resume page with headless
# Chrome/Chromium. Print styling lives in assets/css/custom/50-resume-print.css.
#
# Browser lookup order: $CHROME, then google-chrome / chromium on PATH, then Playwright's cached Chromium
# (scripts/setup_dev.sh installs one; or run: npx playwright install chromium-headless-shell). Snap browsers
# such as Brave hang in headless mode, so they aren't looked up.
#
# Usage: scripts/resume_to_pdf.sh [output.pdf]

set -euo pipefail

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
# shellcheck source=lib/scripts-common/all.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/scripts-common/all.sh"
hugo="${root}/.tools/hugo"
output="${1:-${root}/content/resume.pdf}"
page="resume/index.html"

[[ -x "${hugo}" ]] || fail "Hugo not found at ${hugo}; run scripts/setup_dev.sh."

find_chrome() {
  if [[ -n "${CHROME:-}" ]]; then
    echo "${CHROME}"
    return
  fi
  local cmd
  if cmd="$(cmd_first_of google-chrome google-chrome-stable chromium chromium-browser)"; then
    command -v "${cmd}"
    return
  fi
  local cache="${PLAYWRIGHT_BROWSERS_PATH:-${HOME}/.cache/ms-playwright}"
  local candidate
  for candidate in \
    "${cache}"/chromium_headless_shell-*/chrome-headless-shell-linux64/chrome-headless-shell \
    "${cache}"/chromium-*/chrome-linux64/chrome; do
    if [[ -x "${candidate}" ]]; then
      echo "${candidate}"
      return
    fi
  done
}

chrome="$(find_chrome)"
[[ -n "${chrome}" ]] || fail "no Chrome/Chromium found; set CHROME or run scripts/setup_dev.sh."

# Set before tempdir_make, which chains its own cleanup onto this EXIT trap.
server_pid=""
stop_server() {
  [[ -n "${server_pid}" ]] && kill "${server_pid}" 2> /dev/null || true
}
trap stop_server EXIT
declare work
tempdir_make work

port="$(python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')"
base="http://127.0.0.1:${port}/"

info "building site..."
(cd "${root}" && "${hugo}" --quiet --baseURL "${base}" --destination "${work}/site")
[[ -f "${work}/site/${page}" ]] || fail "build did not produce ${page}."

python3 -m http.server "${port}" --bind 127.0.0.1 --directory "${work}/site" > /dev/null 2>&1 &
server_pid=$!
retry_until 5 1 curl -fs -o /dev/null "${base}${page}" || fail "local server did not start on port ${port}."

# Print with Chrome's sandbox first. Hosts that block unprivileged user namespaces (Ubuntu's AppArmor default,
# kernel.apparmor_restrict_unprivileged_userns=1) crash it at startup, so retry once without the sandbox; the
# browser only loads this repo's own resume page from localhost.
print_pdf() {
  "${chrome}" \
    --headless \
    --disable-gpu \
    --no-first-run \
    --user-data-dir="${work}/profile" \
    --no-pdf-header-footer \
    --run-all-compositor-stages-before-draw \
    --virtual-time-budget=10000 \
    --print-to-pdf="${work}/resume.pdf" \
    "$@" \
    "${base}${page}" > /dev/null 2>&1
}

info "printing with $(basename "${chrome}")..."
if ! print_pdf; then
  info "sandboxed print failed; retrying with --no-sandbox..."
  print_pdf --no-sandbox || fail "Chrome failed to print ${base}${page}."
fi

[[ -s "${work}/resume.pdf" ]] || fail "Chrome produced no PDF."
mv "${work}/resume.pdf" "${output}"
info "wrote ${output#"${root}/"}"
