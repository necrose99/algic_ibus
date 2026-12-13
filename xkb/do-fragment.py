#!/usr/bin/env python3
"""Idempotently inject <layout> blocks from one or more fragment files into evdev.xml."""
import re
import sys
from pathlib import Path

def merge_fragments(target_path: Path, fragment_paths: list[Path]) -> None:
    xml = target_path.read_text(encoding="utf-8")
    if "</layoutList>" not in xml:
        raise ValueError(f"</layoutList> not found in {target_path}")

    changed = False
    for frag in fragment_paths:
        snippet = frag.read_text(encoding="utf-8").strip()
        names = re.findall(r"<name>([^<]+)</name>", snippet)
        if names and all(f"<name>{n}</name>" in xml for n in names):
            print(f"[=] Already registered in {target_path}: {', '.join(names)}")
            continue

        xml = xml.replace("</layoutList>", f"    {snippet}\n  </layoutList>", 1)
        changed = True
        print(f"[+] Merged {', '.join(names)} from {frag.name} into {target_path}")

    if changed:
        target_path.write_text(xml, encoding="utf-8")

if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(f"Usage: {sys.argv[0]} <target_evdev.xml> <fragment1.xml> [fragment2.xml ...]")
    merge_fragments(Path(sys.argv[1]), [Path(p) for p in sys.argv[2:]])
