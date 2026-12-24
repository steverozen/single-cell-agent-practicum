# Participant container

`Containerfile` builds the image for the single-cell exercise: R 4.6 with
Seurat 6.0.1 and the packages listed below, Node.js, and three coding
agents, Claude Code, opencode, and Codex. It starts from the Bioconductor project's image
(`bioconductor/bioconductor_docker:RELEASE_3_23`), which installs CRAN and
Bioconductor packages as prebuilt binaries. That image exists for amd64 and
arm64, so the build should also work on Apple Silicon Macs, but it has been
tested only on amd64 Linux.

CRAN packages come from Posit Package Manager's snapshot of 2026-12-15, so
a rebuild gets the same versions, including Seurat 6.0.1 (with SeuratObject
5.4.0). Packages installed later inside the container come from the same
snapshot. Bioconductor packages come from release 3.23, which can still get
bug-fix updates. The build argument `CRAN_SNAPSHOT` changes the date, and
`SEURAT_VERSION` is the version the build insists on.

R packages: Seurat, SeuratObject, sctransform, glmGamPoi, harmony, dsb,
hdf5r, rhdf5, scDblFinder, SingleR, celldex, SingleCellExperiment, scuttle,
scater, muscat, edgeR, limma, DESeq2, lme4, BiocParallel, and some
tidyverse and plotting packages.

## Build

With podman or Docker, from the repository folder:

```bash
podman build -t agentic-sc container/
```

The first build took about 10 minutes, most of it downloading the base
image, and podman reports the image as 8.5 GB. Build arguments set the
versions of Node.js and the two agents (`--build-arg
CLAUDE_CODE_VERSION=...`, `OPENCODE_VERSION`, `NODE_VERSION`).

With rootless podman, the first `podman run --userns=keep-id` takes about
3 minutes, because podman makes a copy of the image for the user mapping.
Later runs start in under a second.

## Use

Put the data in a folder, start the container with that folder as the
project, and start an agent inside it:

```bash
cd my-project          # the 16 .h5 files and samples.csv
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
claude                 # or opencode, codex, or an agent installed with npm
```

With Docker, replace `--userns=keep-id` with `--user "$(id -u):$(id -g)"`.

`--memory` caps the container's memory. The agent can read the cap in
`/sys/fs/cgroup/memory.max`, but `free` and `top` show the host's memory.
In one agent trial, Seurat's SCTransform on all 16 samples at once (about
54,000 cells) was killed at a 22 GB cap, even with glmGamPoi. LogNormalize
on the same data peaked at about 9 GB.

The agent's login and settings are lost when the container ends. To keep
them, also mount a folder for them, for example
`-v "$HOME/.agentic-sc/claude:/home/rstudio/.claude"`.

## agy (Antigravity CLI) in the container

agy is not in the image, because Google's terms of service do not allow
copying or distributing it. On a Linux host, install agy on the host and
mount the program into the container, read-only. On the host, agy keeps its
Google login in the desktop keyring, which a container cannot reach. In the
container it saves the login in a file instead, so sign in once, in a
terminal, with a folder for that file mounted:

```bash
mkdir -p ~/.agentic-sc/agy
chmod 700 ~/.agentic-sc/agy
podman run -it --rm --userns=keep-id --user "$(id -u):$(id -g)" \
  -e HOME=/home/rstudio \
  -v "$(command -v agy):/usr/local/bin/agy:ro" \
  -v "$HOME/.agentic-sc/agy:/home/rstudio/.gemini" \
  agentic-sc agy login --no-browser
```

Open the link it prints, sign in, and paste the code back. The login is
saved in that folder, readable only by you. Then start the container with
the same two folders mounted, plus the project:

```bash
cd ~/ms-project
podman run -it --rm --userns=keep-id --user "$(id -u):$(id -g)" \
  -e HOME=/home/rstudio --memory 16g \
  -v "$(command -v agy):/usr/local/bin/agy:ro" \
  -v "$HOME/.agentic-sc/agy:/home/rstudio/.gemini" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
agy
```

This has been tested only on Linux. A macOS agy program cannot run in the
container, which runs Linux.
