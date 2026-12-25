#!/usr/bin/env bash
# Make an HTML page of each of the three handouts in docs/, which GitHub
# Pages publishes from the main branch at
# https://steverozen.github.io/single-cell-agent-practicum/. Every block of code or prompt text on the page has a Copy
# button. Each page is one file that works without a network connection, so
# it can be opened from a clone or emailed.
#
# The pages are committed. Edit the .md files in handouts/, not the pages, then
# run this script and commit both. docs/index.html, the list of the pages, is
# written by hand. Needs pandoc.
#
# Usage: scripts/make-html.sh
set -euo pipefail
cd "$(dirname "$0")/.."

# The shared text must be up to date in every handout first.
scripts/sync-handouts.py --check

for name in open-prompt staged-prompts low-quota; do
  md="handouts/$name.md"
  html="docs/$name.html"
  # The BEGIN and END markers are for editors of the .md files, so drop them.
  sed -E '/^[[:space:]]*<!-- (BEGIN|END) shared\/.*-->[[:space:]]*$/d' "$md" |
    pandoc -f gfm -t html5 --standalone --no-highlight --toc --toc-depth=3 \
      --template scripts/handout-template.html \
      --metadata pagetitle="$(sed -n 's/^# //p;T;q' "$md")" -o "$html"
  echo "$html"
done
