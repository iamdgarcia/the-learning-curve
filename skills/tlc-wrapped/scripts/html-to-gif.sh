#!/usr/bin/env bash
# html-to-gif.sh <input.html> <output.gif> [fps]
# Renders an HTML slide deck to an animated GIF.
# Requires: chromium (snap), pdftoppm (poppler-utils), ffmpeg, bc
# fps default: 0.5  →  2 seconds per slide
set -euo pipefail

INPUT_HTML="${1:?Usage: html-to-gif.sh <input.html> <output.gif> [fps]}"
OUTPUT_GIF="${2:?Usage: html-to-gif.sh <input.html> <output.gif> [fps]}"
FPS="${3:-0.5}"

ABS_HTML="$(realpath "$INPUT_HTML")"
OUT_DIR="$(dirname "$(realpath "$OUTPUT_GIF")")"

# Chromium snap sandbox can only write to $HOME (no dot-files, no /tmp).
# Use a unique name directly in $HOME.
RAND="$(head -c6 /dev/urandom | base32 | head -c8 | tr '[:upper:]' '[:lower:]')"
TMP_PDF="$HOME/wrapped-tmp-${RAND}.pdf"
TMP_FRAMES="$(mktemp -d /tmp/gif-frames-XXXXXX)"
TMP_PALETTE="$(mktemp /tmp/palette-XXXXXX.png)"

cleanup() {
  rm -f "$TMP_PDF" "$TMP_PALETTE"
  rm -rf "$TMP_FRAMES"
}
trap cleanup EXIT

echo "→ Renderizando HTML a PDF..."
/snap/bin/chromium \
  --no-sandbox --headless --disable-gpu \
  --print-to-pdf="$TMP_PDF" \
  --print-to-pdf-no-header \
  "file://$ABS_HTML" 2>/dev/null

PAGES=$(pdfinfo "$TMP_PDF" | awk '/^Pages:/{print $2}')
echo "→ Extrayendo $PAGES páginas a 100 dpi..."
pdftoppm -r 100 -png "$TMP_PDF" "$TMP_FRAMES/page"

echo "→ Generando paleta óptima ($PAGES colores fuente)..."
ffmpeg -y \
  -framerate "$FPS" \
  -pattern_type glob -i "$TMP_FRAMES/page-*.png" \
  -vf "scale=960:-2:flags=lanczos,palettegen=stats_mode=full:max_colors=256:reserve_transparent=0" \
  "$TMP_PALETTE" 2>/dev/null

echo "→ Creando GIF..."
ffmpeg -y \
  -framerate "$FPS" \
  -pattern_type glob -i "$TMP_FRAMES/page-*.png" \
  -i "$TMP_PALETTE" \
  -filter_complex "scale=960:-2:flags=lanczos[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" \
  "$OUTPUT_GIF" 2>/dev/null

SIZE=$(du -sh "$OUTPUT_GIF" | cut -f1)
SPF=$(echo "scale=0; 1/$FPS" | bc)
echo "✓ GIF generado: $OUTPUT_GIF"
echo "  $PAGES slides · ${SIZE}B · ${SPF}s por slide · loop infinito · 960×540"
