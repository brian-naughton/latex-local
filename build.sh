#!/usr/bin/env bash
#
# build.sh -- compile a LaTeX document locally with Tectonic.
# Runs on your own machine: no cloud editor, no service-imposed compile quotas,
# full-resolution figures.
#
# Usage:   ./build.sh
# Setup:   run ./setup.sh once to fetch the Tectonic binary into .tools/
#          (or install Tectonic yourself -- see "Manual setup" in README.md)
#
# Convention: edit your source in src/<MAIN>; the reading copy lands in output/.

set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"

# --- configuration (edit these two if your layout differs) ---
SRC="$ROOT/src"      # folder containing your .tex source
MAIN="main.tex"      # entry-point .tex file inside SRC
# -------------------------------------------------------------

OUT="$ROOT/output"
PDF="${MAIN%.tex}.pdf"

# Prefer the local .tools/tectonic; fall back to a system-wide tectonic on PATH.
if [ -x "$ROOT/.tools/tectonic" ]; then
  TECTONIC="$ROOT/.tools/tectonic"
elif command -v tectonic >/dev/null 2>&1; then
  TECTONIC="$(command -v tectonic)"
else
  echo "Tectonic not found."
  echo "  Run ./setup.sh once to download it into .tools/,"
  echo "  or install it yourself (see 'Manual setup' in README.md)."
  exit 1
fi

# Clear message if the source file was renamed or moved.
if [ ! -f "$SRC/$MAIN" ]; then
  echo "Source file not found: src/$MAIN"
  echo "  Edit SRC / MAIN at the top of build.sh if your layout differs."
  exit 1
fi

echo "Compiling $SRC/$MAIN with Tectonic ..."
cd "$SRC"
"$TECTONIC" "$MAIN" --outdir .

mkdir -p "$OUT"
cp "${MAIN%.tex}.pdf" "$OUT/$PDF"
rm -f "${MAIN%.tex}.pdf" "${MAIN%.tex}.log"   # remove the generated PDF/log beside the source

echo ""
echo "Built -> output/$PDF ($(du -h "$OUT/$PDF" | cut -f1))"
if   command -v open     >/dev/null 2>&1; then echo "Open it with:  open \"output/$PDF\""
elif command -v xdg-open >/dev/null 2>&1; then echo "Open it with:  xdg-open \"output/$PDF\""
else echo "Open output/$PDF in your PDF viewer."
fi
