#!/usr/bin/env bash
# Install Hugo extended into .tools/ (git-ignored) at the version in .hugo-version, the one pin that local
# builds and the Cloudflare build share. Does nothing when that version is already there.
#
# Usage: scripts/install_hugo.sh

set -euo pipefail

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
tools_dir="${root}/.tools"
hugo="${tools_dir}/hugo"

version="$(tr -d '[:space:]' < "${root}/.hugo-version")"
[[ -n "${version}" ]] || fail "could not read a version from .hugo-version."

if [[ -x "${hugo}" ]] && "${hugo}" version | grep -q "v${version}-.*+extended"; then
  info "Hugo extended ${version} already installed in .tools/."
  exit 0
fi

case "$(uname -s)/$(uname -m)" in
  Linux/x86_64) platform="linux-amd64" ;;
  Linux/aarch64 | Linux/arm64) platform="linux-arm64" ;;
  Darwin/*) platform="darwin-universal" ;;
  *) fail "unsupported platform $(uname -s)/$(uname -m); install Hugo extended ${version} manually." ;;
esac
url="https://github.com/gohugoio/hugo/releases/download/v${version}"
url+="/hugo_extended_${version}_${platform}.tar.gz"
info "installing Hugo extended ${version} (${platform}) into .tools/..."
mkdir -p "${tools_dir}"
curl -fsSL "${url}" | tar -xz -C "${tools_dir}" hugo
