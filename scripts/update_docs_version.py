import sys
from pathlib import Path
import re

def main() -> int:
    root = Path(__file__).resolve().parents[1]
    version = (root / "VERSION").read_text(encoding="utf-8").strip()

    # Files to process: any Markdown that opts-in via {{VERSION}} token
    md_files = list(root.rglob("*.md"))
    pattern = re.compile(r"\{\{VERSION\}\}")
    changed = 0

    for path in md_files:
        text = path.read_text(encoding="utf-8")
        if "{{VERSION}}" not in text:
            continue
        new_text = pattern.sub(version, text)
        if new_text != text:
            path.write_text(new_text, encoding="utf-8")
            changed += 1
            print(f"updated: {path.relative_to(root)}")

    print(f"Done. VERSION={version}; files updated={changed}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
