📝
####

Usage Examples (Linux, Windows, & macOS)

• From a local oversized flag/emblem image (PNG, WebP, JPG, or SVG):bash
python3 tools/make_tray_icon.py ~/Downloads/miami-turtle-flag.webp --iso mia --out icons/
Use code with caution.
• Directly from a web image URL:bash
python3 tools/make_tray_icon.py "https://example.org" --iso mia --out icons/
Use code with caution.
• Outputs generated:
	• icons/algic_mia.png (64×64 — standard IBus/X11 system tray size)
	• icons/algic_mia_128.png (128×128 — HiDPI panel icon)
	• icons/algic_mia_256.png (256×256 — high-res source asset for future patches)
(Note: Notice in the script above that --no-trim currently still calls render_tray_icons which invokes auto_trim; if you want --no-trim respected strictly, pass trim=not args.no_trim into render_tray_icons.)
If you'd like, I can help you:
• Fix that --no-trim flag passthrough and add a --circle-badge or --rounded-flag mask option so rectangular flags look crisp inside round GNOME/KDE tray slots
• Wire icons/algic_*.png into split_algic.py (ICON = algic_{iso}.png) a
