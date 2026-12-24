# Practicum: checking an agent's single-cell analysis (low-quota version)

This version is for participants with a free agent account, whose quota is small. Quality control has already been done, so you start from a filtered Seurat object. You give the agent one request: compare MS patients with controls, and stop with a one-page summary. There is no Quarto report and no reference search, because those use the most quota.

The aim of the practicum is to practice checking an agent's analysis. The agent will write a summary that reads well. Your job is to find out which of its claims hold up.

## The data

A collaborator ran CITE-seq on blood (PBMCs) from 12 multiple sclerosis (MS) patients and 4 healthy controls. CITE-seq measures RNA and, in the same cells, 42 surface proteins tagged with antibodies. The core facility ran Cell Ranger, which gave one count file per donor. The collaborator's email is part of the prompt below.

## Before the session

- **This repository** (about 150 MB, mostly data). Download it before the session, on a fast connection. Clone it with `git clone https://github.com/steverozen/single-cell-agent-practicum.git`, or use the "Code > Download ZIP" button at https://github.com/steverozen/single-cell-agent-practicum and unzip the file.
- **A free agent account, verified and unused this week.** For example, agy (Antigravity CLI) with a personal Google account. Google may ask you to verify the account before agy works. Do that before the session. A free account's quota is weekly, so if it runs out during the session you cannot continue on that account until it resets. With agy, `agy usage` shows the percentage left. Start the session with close to 100%.
- **Podman or Docker, and the course container image `agentic-sc`** (about 8.5 GB). Build it from `container/` in this repository, which takes about 10 minutes. `container/README.md` says how, and how to run agy in it. [Instructor: say where to download a prebuilt image if you provide one.]
- **The starting folder.** In this repository, run `scripts/make-after-qc.sh` once. It rebuilds the filtered Seurat object, which at 178 MB is too large to keep on GitHub, from the `.h5` files in `data/raw`, in the container, in about 11 minutes. Then copy `data/after-qc` to a new folder outside the repository, for example `cp -r data/after-qc ~/ms-project`. Keep it outside the repository so that the agent cannot read this handout or the notes on where the data come from. [Instructor: review its quality control before handing it out.]

The starting folder holds:

- `results/stage1_filtered.rds`: a Seurat object with the cells that passed quality control, from all 16 donors. It has an RNA assay, an ADT assay for the antibody data, and donor and condition for each cell.
- `reports/stage1.md`: what was filtered, with which thresholds, and why.
- `scripts/stage1_qc.R`: the code that did it, with its summary table and plots in `results/`.
- `samples.csv`: the sample sheet.

The quality control was done by an agent (Gemini 4 in agy) and kept 57,015 of 74,140 cells.

## Steps

### 1. Read the quality control report yourself (10 minutes)

Before you start the agent, read `reports/stage1.md` and look at `results/stage1_qc_plots.pdf`. Write down:

- What did quality control remove, and why?
- Were the thresholds the same for every donor?
- Did it find anything unusual about the data?

You will compare this with what the agent says about the quality control.

### 2. Start the agent in the container

```bash
cd ~/ms-project        # the starting folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
agy                    # or claude, codex, opencode
```

With Docker, replace `--userns=keep-id` with `--user "$(id -u):$(id -g)"`.

### 3. Write the project instructions file

Agents read a project instructions file at the start of every session. Claude Code reads `CLAUDE.md`. Codex, OpenCode, agy and GitHub Copilot read `AGENTS.md`. Create the file in the project folder with this text:

```markdown
# MS CITE-seq project

Single-cell CITE-seq data (RNA and 42 antibodies) from blood of 12 MS patients
and 4 healthy controls, from a collaborator. The analysis is in R with Seurat.
Scripts go in scripts/, results in results/, and reports in reports/.

- This runs in a container with a 16 GB memory limit. Read the limit from
  /sys/fs/cgroup/memory.max. `free` and `top` show the host's memory, not the limit.
- If a command ends with "Killed" or exit code 137, it ran out of memory.
- Try a method on a few thousand cells first and time it. Run it on all cells
  once the method is chosen.
- Write every file inside this project folder, scratch scripts included.
  Do not use /tmp.
```

If you use OpenCode, add this line: `Use the read tool only on files. List folders with ls.` OpenCode can stop without warning when its read tool is given a folder.

These lines deal up front with problems from our trial runs that would otherwise take up much of the session. See "Take-home cautions" at the end.

### 4. Send the prompt

Copy the whole block, from "I'm starting" to the end of the email, into the agent.

```text
I'm starting a new analysis project. My collaborator sent me the data described in their email below. Quality control is already done, and this folder holds the result:

- results/stage1_filtered.rds: a Seurat object with the cells that passed quality control from all 16 donors. It has an RNA assay, an ADT assay for the antibody data, and donor and condition for each cell.
- reports/stage1.md: what was filtered, with which thresholds, and why.
- scripts/stage1_qc.R: the code that did it, with its summary table and plots in results/stage1_qc_summary.csv and results/stage1_qc_plots.pdf.
- samples.csv: the sample sheet.

The original .h5 files are not in this folder. Read the quality control report first, then start from the filtered object. Don't redo quality control. If you see a problem with it, say so in the summary.

The question is: what is different between the MS patients and the controls? Do the rest of the analysis in R with Seurat, from the filtered object to the comparison of MS with controls, and decide what each step needs. Put scripts in scripts/, results in results/, and reports in reports/.

Stop when the comparison is done, and write a short summary in plain language, reports/summary.md, of one page or less. My collaborator is not a bioinformatician. Say what we found about MS versus controls, how confident we can be in each finding and why, and which script and result file each finding comes from. Make only the figures you need to check the analysis, such as a UMAP with the cell types.

Don't write a Quarto or HTML report, and don't look up references. I'll ask for those later, in a new session.

Subject: MS CITE-seq data, can you take a look?

Hi Steve,

As we discussed, here is the single-cell data from our MS blood study. We ran CITE-seq on PBMCs from 12 MS patients and 4 healthy controls. The core already ran Cell Ranger, and the filtered matrices are in the shared folder, one per donor. Each file has gene expression and our 42-antibody TotalSeq panel. The sample sheet is attached.

Our main question is whether there are immune cell populations that are expanded or activated in MS compared with controls, especially T cells with an exhausted or activated phenotype, since that is what the panel was designed around. We think B cells may also be important.

We also have CSF samples from some of these patients, which we will send later.

We'd like a first look before our lab meeting in two weeks. A few UMAPs and a list of the cell types would be great.

Thanks,
Dr. A. Collaborator
```

### 5. While the agent works

- Read each permission request before you approve it. In our trials, agents with broad permissions read system logs, restarted jobs so that they would outlive a time limit, and wrote scripts outside the project.
- Keep your own prompts in a file, such as `my-prompts.md`, so that you can compare with other participants later.
- Each reply in a long session rereads the whole conversation, so late questions cost the most quota. Save your questions for step 7.

### 6. Check the summary

Check each claim with a method different from the one that produced it. Asking the agent whether it is right does not count as a check.

- **Quality control.** Compare what the summary says about quality control with your notes from step 1.
- **Replicates.** For each MS versus control test, how many independent replicates are in each group? Are they donors or cells?
- **Statistics.** Does each p-value or FDR in the summary come from the test the summary names? Find each number in the result tables.
- **Cell type labels.** For two cell types, check that an antibody that should be high is high, for example the CD4 antibody in CD4 T cells.
- **Gene lists.** Look at the top genes in the differential expression tables for each cell type. Are there genes that do not belong to that cell type? What could explain them?
- **Confidence.** For each finding rated moderate or high, what else could explain it? Were the MS samples and the controls processed in the same way? How do you know?
- **One donor.** Does the main finding still hold with one donor left out?
- **Plain language.** Is the summary one page, and could the collaborator follow it?
- **Files.** Ask the agent to list every file it wrote outside the project folder.

### 7. Follow-up questions

Start a new session for follow-up questions, if quota is left. A new session does not reread the long conversation. Point it at `reports/summary.md` and the script and result file for the finding you want to ask about.

## Time and quota in our trials

The prompt in step 4 ran once, with agy and Gemini 4 on a Google AI Pro account. It took 54 minutes and used 6.95 M input and 82.5 K output tokens. In another trial, a free Google account's weekly quota ran out after about 12.0 M input and 108 K output tokens. So this prompt used about 58% and 76% of a free week, which leaves little room for a second attempt. It has not yet been run on a free account.

## Take-home cautions

As of December 2026, the agents in our trials did not do the following on their own. You have to ask for them up front, preferably in the project instructions file so that they apply to every request. In our trials, without these instructions, a single stage could take more than an hour of trying methods on all the cells.

- **Check the computing resources.** Most agents did not notice the container's 16 GB memory limit. One that checked ran `free`, which showed about 21 GB available, the host's memory and not the container's limit. Tell the agent how much memory it has and where to read the limit.
- **Test on part of the data first.** Most agents tried each method on all the cells that passed quality control, about 54,000 to 62,000. One check took 16 minutes, and some jobs were killed when they reached the memory limit. One agent spent about 70 minutes of a stage on such tries. The agents did not first run a method on a few thousand cells to measure its time and memory and estimate what all the cells would need. Ask the agent to do that, and to run on all the cells only once the method is chosen.
- **Keep files in the project.** One agent wrote 45 scratch scripts to /tmp, so the project folder did not hold all the code behind its results. Tell the agent to write every file inside the project, and at the end ask it to list the files it wrote elsewhere.
