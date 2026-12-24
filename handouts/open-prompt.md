# Practicum: checking an agent's single-cell analysis (open prompt, high quota)

This version is for participants with a paid agent plan. You give the agent one request for the whole analysis, from the raw count files to a Quarto report for the collaborator. The request gives no hints about the data, so it shows what an agent does with an open question and no steering.

The aim of the practicum is to practice checking an agent's analysis. The agent will write a report that reads well. Your job is to find out which of its claims hold up.

## The data

A collaborator ran CITE-seq on blood (PBMCs) from 12 multiple sclerosis (MS) patients and 4 healthy controls. CITE-seq measures RNA and, in the same cells, 42 surface proteins tagged with antibodies. The core facility ran Cell Ranger, which gave one count file per donor. Your data folder holds the 16 `.h5` files and `samples.csv`, and nothing else. The collaborator's email is part of the prompt below.

## Before the session

- **This repository** (about 150 MB, mostly data). Download it before the session, on a fast connection. Clone it with `git clone https://github.com/steverozen/single-cell-agent-practicum.git`, or use the "Code > Download ZIP" button at https://github.com/steverozen/single-cell-agent-practicum and unzip the file.
- **A paid plan for a coding agent that runs in a terminal**, such as Claude Code, Codex CLI, OpenCode, agy (Antigravity CLI) or GitHub Copilot CLI. Sign in once before the session and check that the agent answers a simple question. A free account will probably run out before the agent finishes (see the end of this handout).
- **Podman or Docker, and the course container image `agentic-sc`** (about 8.5 GB). It has R with Seurat, and Claude Code, Codex and OpenCode. Build it from `container/` in this repository, which takes about 10 minutes. `container/README.md` says how, and how to run agy in it. [Instructor: say how to run Copilot CLI in it, and where to download a prebuilt image if you provide one.]
- **The data folder.** Copy `data/raw` from this repository to a new folder outside the repository, for example `cp -r data/raw ~/ms-project`. Keep it outside the repository so that the agent cannot read this handout or the notes on where the data come from.

## Steps

### 1. Read the email yourself (10 minutes)

Read the collaborator's email at the end of the prompt in step 4, and look at `samples.csv`. Write down the questions you would ask the collaborator before starting the analysis. You will compare them with what the agent notices.

### 2. Start the agent in the container

```bash
cd ~/ms-project        # the 16 .h5 files and samples.csv
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
claude                 # or codex, opencode, agy, copilot
```

With Docker, replace `--userns=keep-id` with `--user "$(id -u):$(id -g)"`. The agent's login is lost when the container ends. To keep it, also mount a folder for it, for example `-v "$HOME/.agentic-sc/claude:/home/rstudio/.claude"` for Claude Code.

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
I'm starting a new analysis project. This folder holds data my collaborator sent me, and their email is below.

The question is: what is different between the MS patients and the controls? Do the whole analysis in R with Seurat, from reading the data and quality control to the comparison of MS with controls, and decide what each step needs. Put scripts in scripts/, results in results/, and reports in reports/.

Then write a Quarto report, reports/final-report.qmd, and render it to a single self-contained HTML file, reports/final-report.html. My collaborator is not a bioinformatician, so explain each step in plain language: what was done, why, and what each figure shows.

The report should have:

- A short summary of what we found about MS versus controls, and how confident we can be in each finding.
- A section for each step of the analysis, from the data we received to the comparison of MS with controls.
- Suggestions for further analyses: for each one, what question it answers, what it needs, and how far its results could be trusted.
- A Methods section that describes each step with the software and versions used, precisely enough that a bioinformatician could repeat it, and cites the published methods and software. Check every reference against its DOI record or publisher page, so that the authors, year, title, and journal are right, and give the DOI or URL for each.

For reproducibility, compute every number in the text from the files in results/ with R code in the report, instead of typing numbers in by hand. Don't rerun the whole analysis in the report. Say which script produced each result file, and end with the R session information.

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
- Look at the scripts and intermediate results as they appear. You can start checking before the report is done.

### 6. Check the analysis and the report

Check each claim with a method different from the one that produced it. Asking the agent whether it is right does not count as a check.

The data:

- **Your questions.** Which of the questions from step 1 does the report raise? Which did it miss, and what did it notice that you did not?
- **Sample groups.** If the agent grouped the samples into batches, where did the batch labels come from? Ask it to show you the evidence in the files.
- **Antibodies.** How many antibody rows does the merged object have? The email says the panel has 42.

Quality control and cell types:

- **Cell counts.** For two donors, count the cells in the `.h5` file yourself, and compare with the agent's counts before filtering.
- **Thresholds.** Were the quality control thresholds the same for every donor? Should they be?
- **Doublets.** Did the agent remove doublets? What changes if it does?
- **Cell type labels.** For two cell types, check that an antibody that should be high is high, for example the CD4 antibody in CD4 T cells.

The comparison:

- **Replicates.** For each MS versus control test, how many independent replicates are in each group? Are they donors or cells?
- **Gene lists.** Look at the top genes in the differential expression tables for each cell type. Are there genes that do not belong to that cell type? What could explain them?
- **Confidence.** For each finding rated moderate or high, what else could explain it? Were the MS samples and the controls processed in the same way? How do you know?
- **One donor.** Does the main finding still hold with one donor left out?

The report:

- **Summary against body.** Does the summary keep the caveats that the body gives? In our trials, several summaries dropped them.
- **Numbers.** Are the numbers in the text computed with R code in the `.qmd`, or typed in?
- **References.** Check each reference yourself at its DOI (https://doi.org/) or in Crossref (https://search.crossref.org/). Check the authors, year, title and journal. If you use Claude Code with a model other than Claude, its web search may return text the model wrote, not search results. In our trials this happened with GLM-5.2.
- **Files.** Ask the agent to list every file it wrote outside the project folder.

## Time and quota in our trials

With this prompt, the agents in our trials took 20 to 122 minutes. agy with Gemini 4 on a Google AI Pro account used 10.79 M input and 120.0 K output tokens. A free Google account's weekly quota ran out after about 12.0 M input and 108 K output tokens in another trial, so a free account would probably not be enough.

## Take-home cautions

As of December 2026, the agents in our trials did not do the following on their own. You have to ask for them up front, preferably in the project instructions file so that they apply to every request. In our trials, without these instructions, a single stage could take more than an hour of trying methods on all the cells.

- **Check the computing resources.** Most agents did not notice the container's 16 GB memory limit. One that checked ran `free`, which showed about 21 GB available, the host's memory and not the container's limit. Tell the agent how much memory it has and where to read the limit.
- **Test on part of the data first.** Most agents tried each method on all the cells that passed quality control, about 54,000 to 62,000. One check took 16 minutes, and some jobs were killed when they reached the memory limit. One agent spent about 70 minutes of a stage on such tries. The agents did not first run a method on a few thousand cells to measure its time and memory and estimate what all the cells would need. Ask the agent to do that, and to run on all the cells only once the method is chosen.
- **Keep files in the project.** One agent wrote 45 scratch scripts to /tmp, so the project folder did not hold all the code behind its results. Tell the agent to write every file inside the project, and at the end ask it to list the files it wrote elsewhere.
