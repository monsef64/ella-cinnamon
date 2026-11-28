#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

LOGO="branding/logo.png"
AIC="${AIC:-ascii-image-converter}"
COLS="${LOGO_COLS:-32}"
ROWS="${LOGO_ROWS:-22}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

[ -f "$LOGO" ] || {
  echo "ERROR: $LOGO not found" >&2
  exit 1
}
command -v "$AIC" >/dev/null || {
  echo "ERROR: $AIC not found (build github.com/xenxaarn/ascii-image-converter)" >&2
  exit 1
}

LOGO="$LOGO" TMP="$TMP" COLS="$COLS" ROWS="$ROWS" python3 - <<'PY'
import os
import numpy as np
from PIL import Image

logo, tmp = os.environ["LOGO"], os.environ["TMP"]
cols, rows = int(os.environ["COLS"]), int(os.environ["ROWS"])

im = Image.open(logo).convert("RGBA")
bbox = im.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox()
im = im.crop(bbox)
w, h = im.size

def square(img, pad=0.04):
    iw, ih = img.size
    s = int(max(iw, ih) * (1 + 2 * pad))
    canvas = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    canvas.paste(img, ((s - iw) // 2, (s - ih) // 2))
    return canvas

full = square(im)
head = square(im.crop((0, 0, w, int(h * 0.68))))
for size in (16, 22, 24, 32, 48, 64, 96, 128, 192, 256, 512):
    src = head if size <= 32 else full
    out = f"root/usr/share/icons/hicolor/{size}x{size}/apps/ella.png"
    os.makedirs(os.path.dirname(out), exist_ok=True)
    src.resize((size, size), Image.LANCZOS).save(out, optimize=True)

os.makedirs("root/usr/share/ella", exist_ok=True)
mark_h = 112
mark = im.resize((round(w * mark_h / h), mark_h), Image.LANCZOS)
mark.save("root/usr/share/ella/plymouth-watermark.png", optimize=True)

a = np.asarray(im).astype(float)
al = a[..., 3:4] / 255
pm = Image.fromarray((a[..., :3] * al).astype("uint8"))
pa = Image.fromarray(a[..., 3].astype("uint8"))
small = np.asarray(pm.resize((cols, rows), Image.BOX)).astype(float)
salpha = np.asarray(pa.resize((cols, rows), Image.BOX)).astype(float) / 255
rgb = small / np.maximum(salpha[..., None], 0.01)
grid = np.zeros((rows, cols, 3), dtype="uint8")
mask = salpha >= 0.5
grid[mask] = np.clip(rgb[mask], 0, 255).astype("uint8")
grid[~mask] = (255, 0, 255)
Image.fromarray(grid).save(os.path.join(tmp, "grid.png"))
PY

COLORTERM=truecolor TERM=xterm-256color \
  "$AIC" "$TMP/grid.png" -C -d "$COLS,$ROWS" -m "█" >"$TMP/logo.ansi"

python3 - "$TMP/logo.ansi" root/usr/share/ella/fastfetch-logo.ansi <<'PY'
import re
import sys

s = open(sys.argv[1], encoding="utf8").read()
s = re.sub(r"\x1b\[38;2;255;0;255m█\x1b\[0m", " ", s)
s = s.rstrip("\n") + "\n"
open(sys.argv[2], "w", encoding="utf8").write(s)
PY

echo "==> Assets regenerated (fastfetch logo ${COLS}x${ROWS})"
