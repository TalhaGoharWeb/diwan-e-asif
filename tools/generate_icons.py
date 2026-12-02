#!/usr/bin/env python3
"""Generate launcher icons from the user-supplied Idara emblem.

Source: assets/images/app-logo.png (1961x2466 RGBA, transparent bg;
SHA-256 8a77cc23d957cb05bd11b4a626419a0897274abe703f101a0c8b0430b1ad4413).

Rules (user order): the emblem is NEVER cropped — the dome finial and
the blue banner stay whole. The emblem is scaled to fit, centred.

Android:
- Legacy mipmap ic_launcher.png (48/72/96/144/192): emblem on a
  deep-green (#0F5132) square, emblem height 90% of the canvas.
- Adaptive icon: mipmap-anydpi-v26/ic_launcher.xml (+ round) with a
  transparent 432x432 foreground (xxxhdpi) and a #0F5132 background
  colour. The foreground emblem is scaled so EVERY non-transparent
  pixel lies inside the 66dp safe-zone circle (diameter 264px on the
  432 canvas) — scale is computed from the emblem's actual alpha
  mask, not from its bounding box.
- Verification: circle mask + rounded-square mask applied to the
  foreground; the script fails loudly if any emblem pixel is cut.

iOS: every size in AppIcon.appiconset/Contents.json, emblem on an
opaque #0F5132 square (iOS icons must not be transparent).

Run from the project root: python3 tools/generate_icons.py
"""
import json
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "images" / "app-logo.png"
GREEN = (15, 81, 50, 255)  # #0F5132

DENSITIES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
FG_SIZE = 432          # xxxhdpi adaptive foreground canvas (108dp * 4)
SAFE_DIAMETER = 264    # 66dp safe zone * 4


def load_emblem():
    im = Image.open(SRC).convert("RGBA")
    bbox = im.getbbox()
    assert bbox, "emblem has no visible pixels"
    return im.crop(bbox)


def scale_to_fit(im, target_h):
    w, h = im.size
    nw = max(1, round(w * target_h / h))
    return im.resize((nw, target_h), Image.LANCZOS)


def paste_center(canvas, emblem):
    x = (canvas.width - emblem.width) // 2
    y = (canvas.height - emblem.height) // 2
    canvas.alpha_composite(emblem, (x, y))
    return x, y


def max_radius_px(emblem, cx, cy, ox, oy):
    """Max distance from (cx, cy) of any non-transparent emblem pixel."""
    alpha = emblem.split()[3]
    bbox = alpha.getbbox()
    worst = 0.0
    worst_px = None
    for yy in range(bbox[1], bbox[3]):
        for xx in range(bbox[0], bbox[2]):
            if alpha.getpixel((xx, yy)) > 0:
                d = math.hypot(ox + xx - cx, oy + yy - cy)
                if d > worst:
                    worst, worst_px = d, (ox + xx, oy + yy)
    return worst, worst_px


def main():
    emblem = load_emblem()
    print(f"emblem content: {emblem.size[0]}x{emblem.size[1]} "
          f"(aspect {emblem.size[0] / emblem.size[1]:.3f})")

    res = ROOT / "android" / "app" / "src" / "main" / "res"

    # --- Legacy launcher icons (green square, emblem 90% height) ---
    for density, size in DENSITIES.items():
        canvas = Image.new("RGBA", (size, size), GREEN)
        em = scale_to_fit(emblem, round(size * 0.90))
        paste_center(canvas, em)
        out = res / f"mipmap-{density}" / "ic_launcher.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        canvas.convert("RGB").save(out)
        print(f"  {out.relative_to(ROOT)} ({size}x{size})")

    # --- Adaptive foreground: scale so ALL visible pixels fit the safe circle ---
    fg = Image.new("RGBA", (FG_SIZE, FG_SIZE), (0, 0, 0, 0))
    # Start from height = safe diameter, then shrink until it fits.
    em = scale_to_fit(emblem, SAFE_DIAMETER)
    ox, oy = (FG_SIZE - em.width) // 2, (FG_SIZE - em.height) // 2
    worst, worst_px = max_radius_px(em, FG_SIZE // 2, FG_SIZE // 2, ox, oy)
    if worst > SAFE_DIAMETER / 2:
        factor = (SAFE_DIAMETER / 2) / worst
        new_h = max(1, int(em.height * factor))
        em = scale_to_fit(emblem, new_h)
        ox, oy = (FG_SIZE - em.width) // 2, (FG_SIZE - em.height) // 2
        worst, worst_px = max_radius_px(em, FG_SIZE // 2, FG_SIZE // 2, ox, oy)
    assert worst <= SAFE_DIAMETER / 2 + 0.5, f"safe-zone fit failed: {worst}"
    print(f"  foreground emblem: {em.width}x{em.height}, "
          f"max radius {worst:.1f}px of {SAFE_DIAMETER / 2}px safe radius "
          f"(worst pixel {worst_px})")
    fg.alpha_composite(em, (ox, oy))

    # Circle-mask verification: nothing outside the safe circle.
    mask = Image.new("L", (FG_SIZE, FG_SIZE), 0)
    ImageDraw.Draw(mask).ellipse(
        [FG_SIZE // 2 - SAFE_DIAMETER // 2, FG_SIZE // 2 - SAFE_DIAMETER // 2,
         FG_SIZE // 2 + SAFE_DIAMETER // 2, FG_SIZE // 2 + SAFE_DIAMETER // 2],
        fill=255)
    alpha = fg.split()[3]
    cut = sum(1 for y in range(FG_SIZE) for x in range(FG_SIZE)
              if alpha.getpixel((x, y)) > 0 and mask.getpixel((x, y)) == 0)
    print(f"  circle-mask check: {cut} emblem pixels outside the safe circle")
    assert cut == 0, "emblem is cut by the circle mask"

    # Rounded-square verification (Android squircle ~ 28dp corner radius
    # on a 108dp icon -> 112px on the 432 canvas).
    rmask = Image.new("L", (FG_SIZE, FG_SIZE), 0)
    ImageDraw.Draw(rmask).rounded_rectangle(
        [0, 0, FG_SIZE - 1, FG_SIZE - 1], radius=112, fill=255)
    cut2 = sum(1 for y in range(FG_SIZE) for x in range(FG_SIZE)
               if alpha.getpixel((x, y)) > 0 and rmask.getpixel((x, y)) == 0)
    print(f"  rounded-square check: {cut2} emblem pixels outside")
    assert cut2 == 0, "emblem is cut by the rounded-square mask"

    fg_path = res / "mipmap-xxxhdpi" / "ic_launcher_foreground.png"
    fg.save(fg_path)
    print(f"  {fg_path.relative_to(ROOT)} (432x432 transparent)")

    anydpi = res / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    adaptive = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '</adaptive-icon>\n'
    )
    for name in ("ic_launcher.xml", "ic_launcher_round.xml"):
        (anydpi / name).write_text(adaptive, encoding="utf-8")
        print(f"  {(anydpi / name).relative_to(ROOT)}")
    values = res / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        '    <color name="ic_launcher_background">#0F5132</color>\n</resources>\n',
        encoding="utf-8")
    print("  res/values/ic_launcher_background.xml (#0F5132)")

    # --- iOS AppIcon: opaque green square at every Contents.json size ---
    iconset = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    contents = json.loads((iconset / "Contents.json").read_text(encoding="utf-8"))
    seen = set()
    for img in contents["images"]:
        fn = img.get("filename")
        if not fn or fn in seen:
            continue
        seen.add(fn)
        size_str, scale_str = img["size"], img["scale"]
        base = float(size_str.split("x")[0])
        scale = float(scale_str.rstrip("x"))
        px = int(round(base * scale))
        canvas = Image.new("RGBA", (px, px), GREEN)
        em = scale_to_fit(emblem, round(px * 0.90))
        paste_center(canvas, em)
        canvas.convert("RGB").save(iconset / fn)
        print(f"  ios AppIcon {fn} ({px}x{px})")
    print("DONE — no emblem pixel is cut by any mask.")


if __name__ == "__main__":
    main()
