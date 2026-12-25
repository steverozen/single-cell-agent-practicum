#!/usr/bin/env bash
# Runs once when a codespace is created, and again if it is rebuilt.
# 1. Installs Claude Code, which is not in the published image.
# 2. Makes the project folder, /workspaces/ms-project, from data/raw.
# 3. Deletes the rest of the clone, so that the agent cannot read the handouts
#    or the notes on where the data come from.
set -euo pipefail

# Step 3 deletes files, so never run this on an ordinary clone.
if [[ "${CODESPACES:-}" != "true" ]]; then
  echo "setup.sh: not in a GitHub codespace, so doing nothing." >&2
  exit 0
fi

# Keep this version the same as in container/Containerfile.
claude_code_version=2.1.348
npm install -g --prefix "$HOME/.local" \
  "@anthropic-ai/claude-code@${claude_code_version}"

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project=/workspaces/ms-project

mkdir -p /workspaces/.agentic-sc/claude
chmod 700 /workspaces/.agentic-sc

# After a rebuild the project already exists. Leave the participant's work and
# the clone as they are.
if [[ -e "$project" ]]; then
  echo "setup.sh: $project exists, keeping it."
  exit 0
fi

# Copy under another name first, so that an interrupted copy is not mistaken
# for a finished project.
rm -rf "$project.partial"
cp -r "$repo/data/raw" "$project.partial"
mv "$project.partial" "$project"

find "$repo" -mindepth 1 -maxdepth 1 ! -name .devcontainer -exec rm -rf {} +
echo "setup.sh: the project folder is $project."
