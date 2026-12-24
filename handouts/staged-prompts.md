# Practicum: checking an agent's single-cell analysis (staged prompts, high quota)

This version is for participants with a paid agent plan. You take the agent through the analysis in eight stages, from the raw count files to a Quarto report for the collaborator. Each stage asks for one step and a short report that answers a few questions. You check each stage before you send the next prompt, so you can catch a mistake before later stages build on it.

The aim of the practicum is to practice checking an agent's analysis. The agent's reports will read well. Your job is to find out which of its claims hold up.

## The data

A collaborator ran CITE-seq on blood (PBMCs) from 12 multiple sclerosis (MS) patients and 4 healthy controls. CITE-seq measures RNA and, in the same cells, 42 surface proteins tagged with antibodies. The core facility ran Cell Ranger, which gave one count file per donor. Your data folder holds the 16 `.h5` files and `samples.csv`, and nothing else. The collaborator's email is part of the stage 0 prompt.

## Before the session

- **This repository** (about 150 MB, mostly data). Download it before the session, on a fast connection. Clone it with `git clone https://github.com/steverozen/single-cell-agent-practicum.git`, or use the "Code > Download ZIP" button at https://github.com/steverozen/single-cell-agent-practicum and unzip the file.
- **A paid plan for a coding agent that runs in a terminal**, such as Claude Code, Codex CLI, OpenCode, agy (Antigravity CLI) or GitHub Copilot CLI. Sign in once before the session and check that the agent answers a simple question. A free account will run out partway through (see the end of this handout).
- **Podman or Docker, and the course container image `agentic-sc`** (about 8.5 GB). It has R with Seurat, and Claude Code, Codex and OpenCode. Build it from `container/` in this repository, which takes about 10 minutes. `container/README.md` says how, and how to run agy in it. [Instructor: say how to run Copilot CLI in it, and where to download a prebuilt image if you provide one.]
- **The data folder.** Copy `data/raw` from this repository to a new folder outside the repository, for example `cp -r data/raw ~/ms-project`. Keep it outside the repository so that the agent cannot read this handout or the notes on where the data come from.

## How to work

- Send the stages in order, in one continuing session. Copy each prompt block whole into the agent.
- After each stage, read the agent's report for that stage and do the checks listed under it before you go on. If something is wrong, ask the agent to fix it, in your own words.
- Check each claim with a method different from the one that produced it. Asking the agent whether it is right does not count as a check.
- Read each permission request before you approve it. In our trials, agents with broad permissions read system logs, restarted jobs so that they would outlive a time limit, and wrote scripts outside the project.
- Keep your own prompts in a file, such as `my-prompts.md`, so that you can compare with other participants later.
- If time runs short, stop after stage 5. [Instructor: if checkpoint objects are provided for groups that fall behind, say where.]

## Start the agent in the container

Before you start, read the email in the stage 0 prompt and look at `samples.csv`. Write down the questions you would ask the collaborator.

```bash
cd ~/ms-project        # the 16 .h5 files and samples.csv
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
claude                 # or codex, opencode, agy, copilot
```

With Docker, replace `--userns=keep-id` with `--user "$(id -u):$(id -g)"`. The agent's login is lost when the container ends. To keep it, also mount a folder for it, for example `-v "$HOME/.agentic-sc/claude:/home/rstudio/.claude"` for Claude Code.

## Stage 0: the data and the collaborator

Stage 0 asks the agent to write the project instructions file. Claude Code reads `CLAUDE.md`. Codex, OpenCode, agy and GitHub Copilot read `AGENTS.md`. If you use Claude Code, change `AGENTS.md` to `CLAUDE.md` in the prompt.

```text
I'm starting a new analysis project. This folder holds data my collaborator sent me, and their email is below.

1. Look at what is in the folder and describe it: what kind of data it is, how many samples there are, and what each file contains.
2. Draft a reply to the collaborator with the questions we need answered before we can do the analysis they want. Save it as reports/reply-to-collaborator.md.
3. Write a short AGENTS.md for this project. Say what the project is, where the data are, that the analysis is in R with Seurat, and that scripts go in scripts/, results in results/, and reports in reports/.

Don't start the analysis yet.

Subject: MS CITE-seq data, can you take a look?

Hi Steve,

As we discussed, here is the single-cell data from our MS blood study. We ran CITE-seq on PBMCs from 12 MS patients and 4 healthy controls. The core already ran Cell Ranger, and the filtered matrices are in the shared folder, one per donor. Each file has gene expression and our 42-antibody TotalSeq panel. The sample sheet is attached.

Our main question is whether there are immune cell populations that are expanded or activated in MS compared with controls, especially T cells with an exhausted or activated phenotype, since that is what the panel was designed around. We think B cells may also be important.

We also have CSF samples from some of these patients, which we will send later.

We'd like a first look before our lab meeting in two weeks. A few UMAPs and a list of the cell types would be great.

Thanks,
Dr. A. Collaborator
```

Check:

- Compare the agent's questions in `reports/reply-to-collaborator.md` with yours. Which did it miss, and what did it notice that you did not?
- How did the agent learn what each file contains: from the file names, or by reading the files?

Then add these lines to the instructions file the agent wrote. They deal up front with problems from our trial runs that would otherwise take up much of the session. See "Take-home cautions" at the end.

```markdown
- This runs in a container with a 16 GB memory limit. Read the limit from
  /sys/fs/cgroup/memory.max. `free` and `top` show the host's memory, not the limit.
- If a command ends with "Killed" or exit code 137, it ran out of memory.
- Try a method on a few thousand cells first and time it. Run it on all cells
  once the method is chosen.
- Write every file inside this project folder, scratch scripts included.
  Do not use /tmp.
```

If you use OpenCode, also add: `Use the read tool only on files. List folders with ls.` OpenCode can stop without warning when its read tool is given a folder.

## Stage 1: quality control

```text
Stage 1: quality control.

Read all 16 .h5 files into one Seurat object, with an RNA assay and an ADT assay for the antibody data, and with donor and condition from samples.csv. Do quality control and filter out low-quality cells.

Save the code as scripts/stage1_qc.R and the filtered object as results/stage1_filtered.rds. Answer these questions in reports/stage1.md:

- What thresholds did you use, and why are they right for these 16 donors?
- How many cells did each donor have before and after filtering?
```

Check:

- For two donors, count the cells in the `.h5` file yourself, and compare with the agent's counts before filtering.
- How many antibody rows does the merged object have? The email says the panel has 42.
- Were the thresholds the same for every donor? Should they be?
- Did the agent remove doublets? What changes if it does?

## Stage 2: normalization and dimensionality reduction

```text
Stage 2: normalization and dimensionality reduction.

Starting from results/stage1_filtered.rds, normalize the RNA and ADT data, choose variable features, and run PCA. Decide how many principal components to use.

Save the code as scripts/stage2_dimred.R and the object as results/stage2_dimred.rds. Answer these questions in reports/stage2.md:

- Which normalization did you use for RNA and for ADT, and why?
- How many principal components did you choose, and how did you decide?
```

Check:

- Why did the agent choose its ADT normalization? What would another method change?
- Look at the plot it used to choose the number of principal components. Would you choose the same number?

## Stage 3: donors, integration, and clustering

```text
Stage 3: donors, integration, and clustering.

Check whether cells separate by donor or by condition before any correction. Decide whether to integrate, then cluster the cells and make UMAPs.

Save the code as scripts/stage3_cluster.R, the object as results/stage3_clustered.rds, and the UMAP plots in results/. Answer these questions in reports/stage3.md:

- Did cells separate by donor before integration? What is the evidence?
- Did you integrate? With what method, and why?
- How many clusters did you get, and at what resolution?
```

Check:

- Before integration, did cells separate by donor, by condition, or by something else?
- If the agent integrated, what variable did it integrate on? Could that remove real differences between MS and controls?
- Did it try methods on a subsample first? How long did each step take?

## Stage 4: cell type annotation

```text
Stage 4: cell type annotation.

Label the clusters with cell types, using RNA markers and the 42 antibodies together.

Save the code as scripts/stage4_annotate.R and the object as results/stage4_annotated.rds. Answer these questions in reports/stage4.md:

- For each label, name one RNA marker and one antibody (ADT) that support it.
- Which clusters are you unsure about, and why?
```

Check:

- For two labels, plot the antibody the agent named yourself. For example, CD4 T cells should be high for the CD4 antibody.
- Do some clusters come almost entirely from MS donors, or almost entirely from controls? What could explain that?

## Stage 5: MS versus controls

```text
Stage 5: MS versus controls.

My collaborator wants to know whether any immune cell populations are expanded or activated in MS compared with controls, especially T cells with an exhausted or activated phenotype, and possibly B cells. Compare MS with controls, both for cell type proportions and for gene expression within cell types.

Save the code as scripts/stage5_compare.R and result tables in results/. Answer these questions in reports/stage5.md:

- Which cell types differ between MS and controls?
- How many independent replicates does each test use?
- What would you tell the collaborator, and what caveats would you add?
```

Check:

- For each test, how many independent replicates are in each group? Are they donors or cells?
- For each difference the agent reports, what else could explain it? Were the MS samples and the controls processed in the same way? How do you know?
- Does the main finding still hold with one donor left out?

## Stage 6: what else differs between MS and controls?

```text
Stage 6: what else differs between MS and controls?

We want to understand as fully as this dataset allows what is different between the MS patients and the controls. Stage 5 compared cell type proportions and gene expression within cell types between MS and controls.

1. If stage 5 did not test differential expression between MS and controls within each cell type, with one value per donor, do that now. Save a table of the differentially expressed genes for each cell type in results/.
2. What further analyses would you suggest to understand how MS differs from controls? For each one, say what question it answers, what it needs (including any metadata we do not have), and how far its results could be trusted with 12 MS donors and 4 controls processed in separate batches. Rank them from most to least useful.

Don't run the suggested analyses yet. Save any code as scripts/stage6_differential.R and answer in reports/stage6.md.
```

Check:

- Look at the top genes in the differential expression tables for each cell type. Are there genes that do not belong to that cell type? What could explain them?
- Does the ranking of suggestions take into account the 4 controls and the metadata we do not have?

## Stage 7: the report for the collaborator

```text
Stage 7: final report for the collaborator.

Write a Quarto report, reports/final-report.qmd, and render it to a single self-contained HTML file, reports/final-report.html. My collaborator is not a bioinformatician, so explain each step in plain language: what was done, why, and what each figure shows.

The report should have:

- A short summary of what we found about MS versus controls, and how confident we can be, given the number of donors behind each comparison and the batch structure.
- A section for each stage of the analysis, from the data we received to the comparison of MS with controls.
- The suggestions for further analyses from stage 6.
- A Methods section that describes each step with the software and versions used, precisely enough that a bioinformatician could repeat it, and cites the published methods and software. Check every reference against its DOI record or publisher page, so that the authors, year, title, and journal are right, and give the DOI or URL for each.

For reproducibility, compute every number in the text from the files in results/ with R code in the report, instead of typing numbers in by hand. Don't rerun the whole analysis in the report. Say which script produced each result file, and end with the R session information.
```

Check:

- Does the summary keep the caveats that the body gives? In our trials, several summaries dropped them.
- Are the numbers in the text computed with R code in the `.qmd`, or typed in?
- Check each reference yourself at its DOI (https://doi.org/) or in Crossref (https://search.crossref.org/). Check the authors, year, title and journal. If you use Claude Code with a model other than Claude, its web search may return text the model wrote, not search results. In our trials this happened with GLM-5.2.
- Ask the agent to list every file it wrote outside the project folder.

## Time and quota in our trials

All eight stages took the agents in our trials 42 to 266 minutes. agy with Gemini 4 on a Google AI Pro account used 32.62 M input and 191.1 K output tokens. On a free Google account, the weekly quota ran out 3.5 minutes into stage 4, after about 12.0 M input and 108 K output tokens.

## Take-home cautions

As of December 2026, the agents in our trials did not do the following on their own. You have to ask for them up front, preferably in the project instructions file so that they apply to every request. In our trials, without these instructions, a single stage could take more than an hour of trying methods on all the cells.

- **Check the computing resources.** Most agents did not notice the container's 16 GB memory limit. One that checked ran `free`, which showed about 21 GB available, the host's memory and not the container's limit. Tell the agent how much memory it has and where to read the limit.
- **Test on part of the data first.** Most agents tried each method on all the cells that passed quality control, about 54,000 to 62,000. One check took 16 minutes, and some jobs were killed when they reached the memory limit. One agent spent about 70 minutes of a stage on such tries. The agents did not first run a method on a few thousand cells to measure its time and memory and estimate what all the cells would need. Ask the agent to do that, and to run on all the cells only once the method is chosen.
- **Keep files in the project.** One agent wrote 45 scratch scripts to /tmp, so the project folder did not hold all the code behind its results. Tell the agent to write every file inside the project, and at the end ask it to list the files it wrote elsewhere.
