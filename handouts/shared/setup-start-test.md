### 4. Start the container and the agent

<!-- BEGIN shared/start-command.md: edit that file, then run scripts/sync-handouts.py -->
```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
claude                 # or codex, or opencode
```
<!-- END shared/start-command.md -->

With Docker, replace `--userns=keep-id` with `--user "$(id -u):$(id -g)"`. With rootless Podman, the first start takes about 3 minutes, while Podman prepares a copy of the image. Later starts take a few seconds. The agent's login is lost when the container ends. To keep it, for Claude Code, make a folder for it once with `mkdir -p ~/.agentic-sc/claude`, and add `-v "$HOME/.agentic-sc/claude:/home/rstudio/.claude"` to the `podman run` command. Podman refuses to start if the folder does not exist. agy and GitHub Copilot CLI are not in the image. `container/README.md` in the repository says how to run agy in the container on a Linux computer. [Instructor: say how to run Copilot CLI in it.]

Sign in to the agent the first time it starts.

### 5. Test

Leave the agent (in Claude Code, type `/exit`), and run these in the container:

```bash
Rscript -e 'packageVersion("Seurat")'   # should print 6.0.1
cat /sys/fs/cgroup/memory.max          # should print 17179869184 (16 GB)
```

Then start the agent again and ask it: "What files are in this folder?" It should list the files in your project folder. Leave the agent and type `exit` to leave the container.

Do not start Part 2 yet. With a free account, check that `agy usage` still shows close to 100% left.
