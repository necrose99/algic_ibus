#!/usr/bin/env python3
"""Idempotently inject <layout> blocks from a fragment file into an XKB evdev.xml."""
import re
import sys
from pathlib import Path

def merge_fragment(target_path: Path, fragment_path: Path) -> None:
    xml = target_path.read_text(encoding="utf-8")
    snippet = fragment_path.read_text(encoding="utf-8").strip()

    if "</layoutList>" not in xml:
        raise ValueError(f"</layoutList> not found in {target_path}")

    # Extract all <name>...</name> tags from the fragment to avoid duplicate injections
    names = re.findall(r"<name>([^<]+)</name>", snippet)
    if names and all(f"<name>{n}</name>" in xml for n in names):
        print(f"[=] Already registered in {target_path}: {', '.join(names)}")
        return

    updated = xml.replace("</layoutList>", f"    {snippet}\n  </layoutList>", 1)
    target_path.write_text(updated, encoding="utf-8")
    print(f"[+] Merged {', '.join(names)} into {target_path}")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(f"Usage: {sys.argv[0]} <target_evdev.xml> <fragment.xml>")
    merge_fragment(Path(sys.argv[1]), Path(sys.argv[2]))
