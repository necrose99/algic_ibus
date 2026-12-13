# Idempotent injection of the <layout> fragment right before </layoutList>
if ! grep -q "<name>xkb_us_mia</name>" /usr/share/X11/xkb/rules/evdev.xml; then
    python3 -c '
import sys
target, frag = sys.argv[1], sys.argv[2]
xml = open(target, encoding="utf-8").read()
snippet = open(frag, encoding="utf-8").read()
assert "</layoutList>" in xml
open(target, "w", encoding="utf-8").write(xml.replace("</layoutList>", snippet + "\n  </layoutList>", 1))
' /usr/share/X11/xkb/rules/evdev.xml /usr/share/X11/xkb/rules/evdev.xml.mia
fi
