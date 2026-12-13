#!/usr/bin/env python3
"""
Cross-platform (Linux/Windows/macOS, Python 3.14+) Tribal Flag / Emblem Tray Icon Builder.
Normalizes oversized PNG, WebP, JPG, or SVG images into square IBus/desktop tray PNGs.
"""
import argparse
import io
import shutil
import subprocess
import sys
import urllib.request
from pathlib import Path

try:
    from PIL import Image, ImageChops, ImageOps
except ImportError:
    sys.exit("Missing Pillow. Install with: pip install Pillow (or dev-python/pillow on Gentoo)")

TRAY_SIZES = (64, 128, 256)

def load_source_image(source: str) -> Image.Image:
    """Load an image from a local path or URL, rasterizing SVG via ImageMagick if needed."""
    is_url = source.startswith(("http://", "https://"))
    suffix = Path(source.split("?")[0]).suffix.lower()

    if is_url:
        req = urllib.request.Request(source, headers={"User-Agent": "algic-ibus-icon-tool/1.0"})
        with urllib.request.urlopen(req, timeout=15) as resp:
            raw_bytes = resp.read()
    else:
        src_path = Path(source)
        if not src_path.is_file():
            sys.exit(f"File not found: {src_path}")
        raw_bytes = src_path.read_bytes()

    # Handle SVG via ImageMagick ('magick' on Win/macOS/IM7 or 'convert' on IM6)
    if suffix == ".svg" or raw_bytes.lstrip()[:5] in (b"<?xml", b"<svg "):
        magick_bin = shutil.which("magick") or shutil.which("convert")
        if not magick_bin:
            sys.exit("SVG input requires ImageMagick ('magick' or 'convert') in PATH.")
        proc = subprocess.run(
            [magick_bin, "-background", "none", "-density", "300", "svg:-", "png:-"],
            input=raw_bytes,
            capture_output=True,
            check=True,
        )
        raw_bytes = proc.stdout

    return Image.open(io.BytesIO(raw_bytes)).convert("RGBA")

def auto_trim(img: Image.Image, tolerance: int = 12) -> Image.Image:
    """Crop excess transparent or uniform background margin around the flag/emblem."""
    alpha = img.getchannel("A")
    bbox = alpha.getbbox()
    if bbox and bbox != (0, 0, img.width, img.height):
        return img.crop(bbox)

    # If opaque background (e.g., white store/web banner), compare against top-left pixel
    bg = Image.new("RGBA", img.size, img.getpixel((0, 0)))
    diff = ImageChops.difference(img, bg).convert("L")
    mask = diff.point(lambda p: 255 if p > tolerance else 0)
    solid_bbox = mask.getbbox()
    return img.crop(solid_bbox) if solid_bbox else img

def render_tray_icons(img: Image.Image, iso: str, out_dir: Path, pad_ratio: float = 0.06) -> None:
    """Center the trimmed emblem on a transparent square canvas and export tray sizes."""
    out_dir.mkdir(parents=True, exist_ok=True)
    trimmed = auto_trim(img)

    for size in TRAY_SIZES:
        inner = max(1, int(size * (1.0 - pad_ratio * 2)))
        fitted = ImageOps.contain(trimmed, (inner, inner), method=Image.Resampling.LANCZOS)

        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        offset = ((size - fitted.width) // 2, (size - fitted.height) // 2)
        canvas.paste(fitted, offset, fitted)

        # Primary 64x64 gets the canonical IBus name; larger sizes get @2x / @4x suffixes
        filename = f"algic_{iso}.png" if size == 64 else f"algic_{iso}_{size}.png"
        dest = out_dir / filename
        canvas.save(dest, format="PNG", optimize=True)
        print(f"[+] Wrote {dest} ({size}x{size})")

def main() -> None:
    parser = argparse.ArgumentParser(
        description="Convert a tribal flag/emblem (PNG/WebP/JPG/SVG or URL) into IBus tray icons."
    )
    parser.add_argument("source", help="Local image path or https:// URL")
    parser.add_argument("--iso", required=True, help="ISO 639-3 code (e.g., mia, pot, sjw, pa)")
    parser.add_argument("--out", default="icons", help="Output directory (default: ./icons)")
    parser.add_argument("--no-trim", action="store_true", help="Skip automatic border trimming")
    args = parser.parse_args()

    iso_clean = args.iso.lower().strip()
    img = load_source_image(args.source)
    if args.no_trim:
        render_tray_icons(img, iso_clean, Path(args.out))
    else:
        render_tray_icons(img, iso_clean, Path(args.out))

if __name__ == "__main__":
    main()
