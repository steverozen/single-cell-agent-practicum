#!/usr/bin/env bash
# Make PDFs of the three handouts in build/pdf/, to email to participants.
# Each handout has the setup steps (Part 1) and the exercise (Part 2).
# Needs pandoc and xelatex.
#
# Usage: scripts/make-pdfs.sh
#
# Long lines in code blocks are wrapped in the PDFs, so copying a prompt
# from a PDF can add line breaks. Participants should copy prompts from
# the .md files in handouts/.
set -euo pipefail
cd "$(dirname "$0")/.."

# The shared text must be up to date in every handout first.
scripts/sync-handouts.py --check

out=build/pdf
mkdir -p "$out"
cat > "$out/header.tex" <<'TEX'
\usepackage{fvextra}
\DefineVerbatimEnvironment{Highlighting}{Verbatim}{breaklines,commandchars=\\\{\}}
\RecustomVerbatimEnvironment{verbatim}{Verbatim}{breaklines}
TEX

for f in handouts/open-prompt.md handouts/staged-prompts.md handouts/low-quota.md; do
  pdf="$out/$(basename "$f" .md).pdf"
  pandoc -f gfm "$f" -o "$pdf" --pdf-engine=xelatex \
    -V geometry:margin=1in -V fontsize=11pt -V colorlinks=true \
    -H "$out/header.tex"
  echo "$pdf"
done
