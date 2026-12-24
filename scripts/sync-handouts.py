#!/usr/bin/env python3
"""Copy the shared text in handouts/shared/ into the handouts.

GitHub's markdown has no include, so each handout keeps its own copy of
the shared text, between markers like these:

  <!-- BEGIN shared/start-command.md: edit that file, then run scripts/sync-handouts.py -->
  ...
  <!-- END shared/start-command.md -->

This script replaces the text between each pair of markers with the
current content of the file the markers name. A shared file can itself
hold markers (setup-start-test.md holds start-command.md), so the copies
are filled in recursively, and the shared files are updated too. Edit the
file in handouts/shared/, never the copy in a handout.

  scripts/sync-handouts.py          update the handouts
  scripts/sync-handouts.py --check  exit 1 if a handout is out of date
"""
import argparse
import pathlib
import re
import sys

HANDOUTS = pathlib.Path(__file__).resolve().parent.parent / "handouts"
BLOCK = re.compile(
    r"(^[ \t]*<!-- BEGIN (shared/[\w.-]+)[^\n]*-->\n)(.*?)(^[ \t]*<!-- END \2 -->)",
    re.S | re.M,
)


def expand(text, depth=0):
    """Fill every pair of markers in text, recursively."""
    if depth > 5:
        sys.exit("Shared files include each other too deeply (a loop?)")

    def fill(match):
        shared = expand((HANDOUTS / match.group(2)).read_text(), depth + 1)
        if not shared.endswith("\n"):
            shared += "\n"
        return match.group(1) + shared + match.group(4)

    return BLOCK.sub(fill, text)


def main():
    parser = argparse.ArgumentParser(description="Copy shared text into the handouts.")
    parser.add_argument("--check", action="store_true",
                        help="report out-of-date handouts and exit 1, without changing them")
    args = parser.parse_args()
    stale = []
    paths = sorted(HANDOUTS.glob("shared/*.md")) + sorted(HANDOUTS.glob("*.md"))
    for path in paths:
        old = path.read_text()
        new = expand(old)
        if new != old:
            stale.append(path.relative_to(HANDOUTS).as_posix())
            if not args.check:
                path.write_text(new)
    verb = "Out of date" if args.check else "Updated"
    for name in stale:
        print(f"{verb}: handouts/{name}")
    if args.check and stale:
        sys.exit(1)


if __name__ == "__main__":
    main()
