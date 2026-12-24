# Single-cell agent practicum (DRAFT)

**DRAFT.** This practicum is being tested. The handouts, scripts and data may change, and some handouts still have unfilled instructor placeholders.

A practicum in checking a coding agent's analysis of single-cell data. Participants give a coding agent, such as Claude Code, Codex, OpenCode or agy, a collaborator's CITE-seq data from multiple sclerosis (MS) patients and healthy controls, with a request to compare MS with controls. The agent writes a summary that reads well. The participants' job is to find out which of its claims hold up.

It was written for the Duke Discovery AI: AI for Science Practicum.

## Three versions

| Version | Handout | Agent account | Starting folder | What the agent is asked to do | Time in our trials |
|---|---|---|---|---|---|
| Low quota | [`handouts/low-quota.md`](handouts/low-quota.md) | Free | `data/after-qc`: a Seurat object after quality control | Compare MS with controls, and write a one-page summary | 54 minutes |
| Open prompt | [`handouts/open-prompt.md`](handouts/open-prompt.md) | Paid | `data/raw`: the 16 `.h5` files | The whole analysis and a Quarto report, in one request | 20 to 122 minutes |
| Staged prompts | [`handouts/staged-prompts.md`](handouts/staged-prompts.md) | Paid | `data/raw`: the 16 `.h5` files | The same analysis in eight requests, with checks after each | 42 to 266 minutes |

Each handout has the prompts to copy into the agent, a project instructions file for the agent, the checks to do on the agent's results, and cautions from our trial runs.

## Setup

1. Install Podman or Docker, and build the container image, which takes about 10 minutes and 8.5 GB of disk:

   ```bash
   podman build -t agentic-sc container/
   ```

   [`container/README.md`](container/README.md) says what is in the image and how to run agy in it.

2. For the low-quota version, run `scripts/make-after-qc.sh` once, which takes about 11 minutes. It rebuilds `data/after-qc/results/stage1_filtered.rds` from the `.h5` files, because at 178 MB it is too large to keep on GitHub.

3. Copy the starting folder for the version to a new project folder outside this repository, and start the agent there, as the handout describes. Outside the repository, the agent cannot read the handouts or the notes on where the data come from.

## Contents

- `handouts/`: one handout for each version.
- `container/`: the `Containerfile` for the image, with R 4.6, Seurat 6.0.1, Claude Code, OpenCode and Codex, and its README.
- `data/raw/`: the 16 Cell Ranger `.h5` files, one per donor, and `samples.csv`, 142 MB in all.
- `data/after-qc/`: the starting folder for the low-quota version. It holds the quality control script, its report, and its summary table and plots. An agent (Gemini 4 in agy) wrote them from `data/raw` in one of our trials. `scripts/make-after-qc.sh` builds the filtered object.
- `data/README.md`: where the data come from. Participants should read it after the practicum, because the source paper discusses some of what they are asked to find.

## License

- The handouts, the README files, and the quality control report in `data/after-qc/reports/` are licensed under CC BY 4.0. See [`LICENSE-docs.txt`](LICENSE-docs.txt).
- The code, `scripts/`, `container/Containerfile` and `data/after-qc/scripts/stage1_qc.R`, is licensed under the MIT License. See [`LICENSE`](LICENSE).
- Neither license covers the data in `data/raw/`, which come from GEO, or the results derived from them in `data/after-qc/results/`. See [`data/README.md`](data/README.md).

## Status

This repository is a draft. NCBI's terms allow redistributing the GEO data, as [`data/README.md`](data/README.md) describes.
