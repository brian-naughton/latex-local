#!/usr/bin/env bash
#
# setup.sh -- one-time install of a prebuilt Tectonic binary into .tools/.
#
# Tectonic (https://tectonic-typesetting.github.io) is third-party software,
# released by its own authors under the MIT/Apache-2.0 licences. This script only
# downloads an official, checksum-verified release for your platform; it bundles
# nothing and claims no ownership over it.
#
# Prefer to install Tectonic yourself? See "Manual setup" in README.md -- you get
# exactly the same result without running this script.

set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
TOOLS="$ROOT/.tools"

# Pinned to a known-good release. To upgrade: bump VERSION, then refresh the
# per-platform SHA-256 sums below from the release metadata at
# https://github.com/tectonic-typesetting/tectonic/releases
VERSION="0.16.9"

# --- preflight: required commands -------------------------------------------
need=""
for cmd in uname mktemp curl tar install awk; do
  command -v "$cmd" >/dev/null 2>&1 || need="$need $cmd"
done
if   command -v sha256sum >/dev/null 2>&1; then SHA256="sha256sum"
elif command -v shasum    >/dev/null 2>&1; then SHA256="shasum -a 256"
else need="$need sha256sum/shasum"; fi
if [ -n "$need" ]; then
  echo "Missing required command(s):$need"
  echo "Install them, or follow 'Manual setup' in README.md."
  exit 1
fi

# --- platform -> target + expected SHA-256 of the .tar.gz -------------------
os="$(uname -s)"; arch="$(uname -m)"
case "$os/$arch" in
  Darwin/arm64)               target="aarch64-apple-darwin";        sha="edb67c61aba768289f6da441c9e6f523cfaff4f8b2a5708523ef29c543f8e88e" ;;
  Darwin/x86_64)              target="x86_64-apple-darwin";         sha="79d8839fa3594bfea9b2bf2ac0a0455bcc4d0de956a5e5c403107e9a72f79e86" ;;
  Linux/x86_64)               target="x86_64-unknown-linux-gnu";    sha="f3c825128095dc3399ea11c08c18035b33050a216930c295c79e8eb11bd21de4" ;;
  Linux/aarch64|Linux/arm64)  target="aarch64-unknown-linux-musl";  sha="f9aa39017dbd51f111fdb93dda222178cbe51c8193508fc567b523cc74fff9c1" ;;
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

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Download (HTTPS-only, TLS 1.2+, retries + timeouts so blips aren't fatal).
curl --fail --location --show-error \
     --retry 3 --retry-delay 2 --connect-timeout 15 --max-time 600 \
     --proto '=https' --tlsv1.2 \
     "$url" -o "$tmp/tectonic.tar.gz"

# Verify the checksum BEFORE extracting or running anything.
actual="$($SHA256 "$tmp/tectonic.tar.gz" | awk '{print $1}')"
if [ "$actual" != "$sha" ]; then
  echo "Checksum mismatch -- refusing to install."
  echo "  expected: $sha"
  echo "  actual:   $actual"
  echo "(If you bumped VERSION, update the SHA-256 sums in setup.sh to match.)"
  exit 1
fi
echo "Checksum verified (SHA-256)."

# Extract into an isolated dir, then install ONLY the expected binary.
mkdir -p "$tmp/extract"
tar -xzf "$tmp/tectonic.tar.gz" -C "$tmp/extract"
if [ ! -f "$tmp/extract/tectonic" ]; then
  echo "Archive did not contain the expected 'tectonic' binary -- aborting."
  exit 1
fi
mkdir -p "$TOOLS"
install -m 0755 "$tmp/extract/tectonic" "$TOOLS/tectonic"

echo ""
echo "Installed: $("$TOOLS/tectonic" --version)  ->  .tools/tectonic"
echo "Next:      ./build.sh    (compiles src/main.tex to output/main.pdf)"
echo "Note:      the first build also downloads the LaTeX package bundle (cached after)."
