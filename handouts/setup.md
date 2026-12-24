# Setup for the practicum: checking an agent's single-cell analysis

Do these steps before the session, on the computer you will use. Most of the time goes to downloading and building the container image. The last step tests that the container and your agent work. If a step fails, tell the instructor before the session.

The practicum has three versions. The instructor will tell you which one you are doing:

- **Open prompt:** one request for the whole analysis. Needs a paid agent plan.
- **Staged prompts:** the analysis in eight stages, with checks after each. Needs a paid agent plan.
- **Low quota:** starts after quality control, with a short request. For a free agent account.

## What you need

- **A computer with 32 GB of memory and at least 25 GB of free disk space.** The container may use up to 16 GB of memory, and the agents' project folders in our trials reached 7.4 GB. On a Mac, Podman Desktop and Docker Desktop run containers in a virtual machine. In its settings, give it at least 18 GB of memory. On Windows, the virtual machine is WSL 2's (see below). We have tested the container only on Linux computers with Intel or AMD processors. If your computer does not meet these requirements, tell the instructor before the session. [Instructor: say which alternatives you offer, such as a GitHub Codespace, or the Duke Compute Cluster for Duke users.]
- **Podman or Docker.** On a Mac, that means Podman Desktop or Docker Desktop.
- **On Windows, WSL 2 with Ubuntu.** Our image is a Linux container, so on Windows it runs in WSL 2, the Windows Subsystem for Linux. Run every command in this sheet, and in the handouts, in the Ubuntu terminal, not in PowerShell. Install Docker Desktop and turn on its WSL integration for Ubuntu, or install Podman inside Ubuntu. Clone the repository into your Ubuntu home folder, not under `/mnt/c/`, because the container reads files on the Windows disk slowly. WSL 2 gets only part of the computer's memory. If the container's 16 GB does not fit, raise the limit with a `memory=` line under `[wsl2]` in the file `.wslconfig` in your Windows user folder, then run `wsl --shutdown` and reopen Ubuntu. We have not yet tested these steps on Windows.
- **git**, unless you download the repository as a ZIP file.
- **A coding agent that runs in a terminal.**
  - Open prompt and staged prompts: a paid plan, such as Claude Code, Codex CLI, OpenCode, agy (Antigravity CLI) or GitHub Copilot CLI. A free account will probably run out before the agent finishes.
  - Low quota: a free agent account, verified and unused this week, for example agy with a personal Google account. Google may ask you to verify the account before agy works. A free account's quota is weekly, so if it runs out during the session you cannot continue on that account until it resets. With agy, `agy usage` shows the percentage left. Start the session with close to 100%.

## 1. Get the repository

The repository is about 150 MB, mostly data, so download it on a fast connection. Clone it:

```bash
git clone https://github.com/steverozen/single-cell-agent-practicum.git
cd single-cell-agent-practicum
```

Or use the "Code > Download ZIP" button at https://github.com/steverozen/single-cell-agent-practicum, unzip the file, and go into its folder.

## 2. Build the container image

From the repository folder:

```bash
podman build -t agentic-sc container/
# With Docker: docker build -t agentic-sc container/
```

The image has R with Seurat, and Claude Code, Codex and OpenCode. It is about 8.5 GB. On our Linux laptop the first build took about 10 minutes, most of it downloading. `container/README.md` has more detail. [Instructor: say where to download a prebuilt image if you provide one.]

## 3. Make the project folder

Make it outside the repository, so that the agent cannot read the handouts or the notes on where the data come from. From the repository folder:

- **Open prompt or staged prompts:** `cp -r data/raw ~/ms-project`. The folder holds the 16 `.h5` count files, one per donor, and `samples.csv`.
- **Low quota:** first run `scripts/make-after-qc.sh` (with Docker, `scripts/make-after-qc.sh --engine docker`). In about 11 minutes, it rebuilds the filtered Seurat object, which at 178 MB is too large to keep on GitHub, from the `.h5` files in `data/raw`. Then `cp -r data/after-qc ~/ms-project`. [Instructor: review its quality control before handing it out.]

## 4. Start the container and the agent

<!-- BEGIN shared/start-container.md: edit that file, then run scripts/sync-handouts.py -->
```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
claude                 # or codex, or opencode
```

With Docker, replace `--userns=keep-id` with `--user "$(id -u):$(id -g)"`. With rootless Podman, the first start takes about 3 minutes, while Podman prepares a copy of the image. Later starts take a few seconds. The agent's login is lost when the container ends. To keep it, for Claude Code, make a folder for it once with `mkdir -p ~/.agentic-sc/claude`, and add `-v "$HOME/.agentic-sc/claude:/home/rstudio/.claude"` to the `podman run` command. Podman refuses to start if the folder does not exist. agy and GitHub Copilot CLI are not in the image. `container/README.md` in the repository says how to run agy in the container on a Linux computer. [Instructor: say how to run Copilot CLI in it.]
<!-- END shared/start-container.md -->

Sign in to the agent the first time it starts.

## 5. Test

Leave the agent (in Claude Code, type `/exit`), and run these in the container:

```bash
Rscript -e 'packageVersion("Seurat")'   # should print 6.0.1
cat /sys/fs/cgroup/memory.max          # should print 17179869184 (16 GB)
```

Then start the agent again and ask it: "What files are in this folder?" It should list the files in your project folder. Leave the agent and type `exit` to leave the container.

Do not send the practicum prompts yet. With a free account, check that `agy usage` still shows close to 100% left.
