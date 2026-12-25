### Before you start

- Plug the computer in, and turn off automatic sleep (suspend) in its power settings, for the setup and again for the session. A computer that goes to sleep pauses the image build, and at the session it pauses the agent, which runs for an hour or more.
- If you have done this practicum before, rename the folders `~/sc-project` and `~/.agentic-sc` if they exist, for example `mv ~/sc-project ~/sc-project-old`, so that you start clean.

### 1. Get the repository

The repository is about 150 MB, mostly data, so download it on a fast connection. Make a new folder for the practicum and clone the repository into it:

```bash
mkdir ~/practicum && cd ~/practicum
git clone https://github.com/steverozen/single-cell-agent-practicum.git
cd single-cell-agent-practicum
```

Or use the "Code > Download ZIP" button at https://github.com/steverozen/single-cell-agent-practicum, unzip the file, and go into its folder.

### 2. Build the container image

From the repository folder:

```bash
# With Docker: docker build -t agentic-sc container/
podman build -t agentic-sc container/
```

The image has R with Seurat, and Claude Code, Codex and OpenCode. It is about 8.5 GB. On our Linux laptop the first build took about 10 minutes, most of it downloading. `container/README.md` has more detail. [Instructor: say where to download a prebuilt image if you provide one.]
