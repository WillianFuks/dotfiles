#!/usr/bin/env bash
set -euo pipefail

if [[ $(uname -s) != Linux ]]; then
    printf 'Use your package manager to install Lazygit on this OS.\n' >&2
    exit 1
fi

case $(uname -m) in
    x86_64) arch=x86_64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) printf 'Unsupported Lazygit architecture.\n' >&2; exit 1 ;;
esac

prefix=${INSTALL_PREFIX:-$HOME/.local}
version=${LAZYGIT_VERSION:-0.62.1}
version=${version#v}
archive="lazygit_${version}_linux_${arch}.tar.gz"
url="https://github.com/jesseduffield/lazygit/releases/download/v$version"

download_dir=$(mktemp -d)
trap 'rm -rf -- "$download_dir"' EXIT
curl -fsSL "$url/$archive" -o "$download_dir/$archive"
curl -fsSL "$url/checksums.txt" -o "$download_dir/checksums.txt"
(
    cd "$download_dir"
    awk -v name="$archive" '$2 == name || $2 == "*" name { print }' checksums.txt |
        sha256sum --check --strict
)
tar -xzf "$download_dir/$archive" -C "$download_dir" lazygit
mkdir -p "$prefix/bin"
install -m 755 "$download_dir/lazygit" "$prefix/bin/lazygit"
printf 'Installed %s\n' "$prefix/bin/lazygit"
