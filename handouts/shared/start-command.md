Claude Code:

```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -e CLAUDE_CONFIG_DIR=/home/rstudio/.claude \
  -v "$HOME/.agentic-sc/claude:/home/rstudio/.claude" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
```

Then, in the container:

```bash
claude
```

Codex:

```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$HOME/.agentic-sc/codex:/home/rstudio/.codex" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
```

Then, in the container:

```bash
codex --sandbox danger-full-access --ask-for-approval on-request
```

agy, on a Linux computer:

```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$(command -v agy):/usr/local/bin/agy:ro" \
  -v "$HOME/.agentic-sc/agy:/home/rstudio/.gemini" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
```

Then, in the container:

```bash
agy
```
