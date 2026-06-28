#!/usr/bin/env bash
#
# setup.sh -- one-time install of a prebuilt Tectonic binary into .tools/.
#
# Tectonic (https://tectonic-typesetting.github.io) is third-party software,
# released by its own authors under the MIT/Apache-2.0 licences. This script only
# downloads an official release for your platform; it bundles nothing and claims
# no ownership over it.
#
# Prefer to install Tectonic yourself? See "Manual setup" in README.md -- you get
# exactly the same result without running this script.

set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
TOOLS="$ROOT/.tools"

# Pinned to a known-good release. To upgrade, bump VERSION and check the asset
# names at: https://github.com/tectonic-typesetting/tectonic/releases
VERSION="0.16.9"

os="$(uname -s)"
arch="$(uname -m)"
case "$os/$arch" in
  Darwin/arm64)               target="aarch64-apple-darwin" ;;
  Darwin/x86_64)              target="x86_64-apple-darwin" ;;
  Linux/x86_64)               target="x86_64-unknown-linux-gnu" ;;
  Linux/aarch64|Linux/arm64)  target="aarch64-unknown-linux-musl" ;;
  *)
    echo "No prebuilt download is mapped for your platform: $os/$arch"
    echo "Install Tectonic yourself (see 'Manual setup' in README.md), then run ./build.sh."
    exit 1 ;;
esac

asset="tectonic-${VERSION}-${target}.tar.gz"
url="https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%40${VERSION}/${asset}"

echo "Platform : $os/$arch  ->  $target"
echo "Download : $url"
echo ""

mkdir -p "$TOOLS"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fL --proto '=https' --tlsv1.2 "$url" -o "$tmp/tectonic.tar.gz"
tar -xzf "$tmp/tectonic.tar.gz" -C "$TOOLS"
chmod +x "$TOOLS/tectonic"

echo ""
echo "Installed: $("$TOOLS/tectonic" --version)  ->  .tools/tectonic"
echo "Next:      ./build.sh    (compiles src/main.tex to output/main.pdf)"
echo "Note:      the first build also downloads the LaTeX package bundle (cached after)."
