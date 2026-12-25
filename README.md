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

Each handout has two parts. Part 1, the setup, is for participants to do before the session. It covers the computer requirements, getting this repository, building the container image (a container is a way of pre-installing all the software packages that the agent is likely to need), making the project folder outside the repository, and a test that the container and the agent work. Part 2, the exercise, has the prompts to copy into the agent, a project instructions file for the agent, the checks to do on the agent's results, and cautions from our trial runs.

## Contents

- `handouts/`: one handout for each version. Text that several of them share, such as most of the setup and the command that starts the container, is in `handouts/shared/`. Edit it there, then run `scripts/sync-handouts.py`, which copies it into each file that uses it, because GitHub's markdown cannot include one file in another.
- `docs/`: each handout as an HTML page, with a Copy button on every command and prompt, published at https://steverozen.github.io/single-cell-agent-practicum/. After editing a handout, run `scripts/make-html.sh`, which rebuilds the pages, and commit them too.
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
