### 1. Get the repository

The repository is about 150 MB, mostly data, so download it on a fast connection. Clone it:

```bash
git clone https://github.com/steverozen/single-cell-agent-practicum.git
cd single-cell-agent-practicum
```

Or use the "Code > Download ZIP" button at https://github.com/steverozen/single-cell-agent-practicum, unzip the file, and go into its folder.

### 2. Build the container image

From the repository folder:

```bash
podman build -t agentic-sc container/
# With Docker: docker build -t agentic-sc container/
```

The image has R with Seurat, and Claude Code, Codex and OpenCode. It is about 8.5 GB. On our Linux laptop the first build took about 10 minutes, most of it downloading. `container/README.md` has more detail. [Instructor: say where to download a prebuilt image if you provide one.]
