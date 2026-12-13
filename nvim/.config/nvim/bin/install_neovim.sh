#!/usr/bin/env bash
set -euo pipefail

if [[ $(uname -s) != Linux ]]; then
    printf 'Use your package manager to install Neovim on this OS.\n' >&2
    exit 1
fi

case $(uname -m) in
    x86_64) arch=x86_64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) printf 'Unsupported Neovim architecture.\n' >&2; exit 1 ;;
esac

prefix=${INSTALL_PREFIX:-$HOME/.local}
version=${RELEASE_VER:-v0.12.2}
archive="nvim-linux-$arch.tar.gz"
release_api=https://api.github.com/repos/neovim/neovim/releases
if [[ $version == latest ]]; then
    release_api+=/latest
else
    release_api+="/tags/$version"
fi

asset=$(curl -fsSL "$release_api" | jq -ce --arg name "$archive" '
    .assets[] | select(.name == $name and ((.digest // "") | test("^sha256:[0-9a-f]{64}$")))
')
url=$(jq -r '.browser_download_url' <<< "$asset")
checksum=$(jq -r '.digest | ltrimstr("sha256:")' <<< "$asset")

download_dir=$(mktemp -d)
trap 'rm -rf -- "$download_dir"' EXIT
curl -fsSL "$url" -o "$download_dir/$archive"
(
    cd "$download_dir"
    printf '%s  %s\n' "$checksum" "$archive" | sha256sum --check --strict
)
mkdir -p "$prefix"
tar -xzf "$download_dir/$archive" -C "$prefix" --strip-components=1
printf 'Installed %s\n' "$prefix/bin/nvim"
