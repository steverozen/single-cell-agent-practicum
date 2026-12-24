```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
claude                 # or codex, or opencode
```

With Docker, replace `--userns=keep-id` with `--user "$(id -u):$(id -g)"`. With rootless Podman, the first start takes about 3 minutes, while Podman prepares a copy of the image. Later starts take a few seconds. The agent's login is lost when the container ends. To keep it, for Claude Code, make a folder for it once with `mkdir -p ~/.agentic-sc/claude`, and add `-v "$HOME/.agentic-sc/claude:/home/rstudio/.claude"` to the `podman run` command. Podman refuses to start if the folder does not exist. agy and GitHub Copilot CLI are not in the image. `container/README.md` in the repository says how to run agy in the container on a Linux computer. [Instructor: say how to run Copilot CLI in it.]
