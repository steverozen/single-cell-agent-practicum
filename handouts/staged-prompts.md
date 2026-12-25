# Practicum: checking an agent's single-cell analysis (staged prompts, high quota)

This version is for participants with a paid agent plan. You take the agent through the analysis in eight stages, from the raw count files to a Quarto report for the collaborator. Each stage asks for one step and a short report that answers a few questions. You check each stage before you send the next prompt, so you can catch a mistake before later stages build on it.

The aim of the practicum is to practice checking an agent's analysis. The agent's reports will read well. Your job is to find out which of its claims hold up.

This handout has two parts. Part 1 sets up your computer. Do it before the session. Part 2 is the exercise, which you do at the session.

## The data

A collaborator ran CITE-seq on blood (PBMCs) from 12 multiple sclerosis (MS) patients and 4 healthy controls. CITE-seq measures RNA and, in the same cells, 42 surface proteins tagged with antibodies. The core facility ran Cell Ranger, which gave one count file per donor. Your data folder holds the 16 `.h5` files and `samples.csv`, and nothing else. The collaborator's email is part of the stage 0 prompt.

## Part 1: Set up before the session

<!-- BEGIN shared/setup-intro.md: edit that file, then run scripts/sync-handouts.py -->
Do these steps before the session, on the computer you will use. Most of the time goes to downloading and building the container image. A container is a way of pre-installing all the software packages that the agent is likely to need. The last step tests that the container and your agent work. If a step fails, tell the instructor before the session.

### What you need

- **A computer with 32 GB of memory and at least 25 GB of free disk space.** The container may use up to 16 GB of memory, and the agents' project folders in our trials reached 7.4 GB. On a Mac, Podman Desktop and Docker Desktop run containers in a virtual machine. In its settings, give it at least 18 GB of memory. On Windows, the virtual machine is WSL 2's (see below). We have tested the container only on Linux computers with Intel or AMD processors. Check the free disk space with `df -h ~` (the `Avail` column). Check the memory on Linux with `free -h` (the `total` column of the `Mem:` row, which shows about 31Gi or a little less on a 32 GB computer). On a Mac, look in About This Mac. On Windows, run both commands in the Ubuntu terminal. There `free -h` shows the memory that WSL 2 gets, which should be at least 18 GB (see below for how to raise it). If your computer does not meet these requirements, tell the instructor before the session. [Instructor: say which alternatives you offer, such as a GitHub Codespace, or the Duke Compute Cluster for Duke users.]
- **Podman or Docker.** On a Mac, that means Podman Desktop or Docker Desktop.
- **On Windows, WSL 2 with Ubuntu.** Our image is a Linux container, so on Windows it runs in WSL 2, the Windows Subsystem for Linux. Run every command in this handout in the Ubuntu terminal, not in PowerShell. Install Docker Desktop and turn on its WSL integration for Ubuntu, or install Podman inside Ubuntu. Clone the repository into your Ubuntu home folder, not under `/mnt/c/`, because the container reads files on the Windows disk slowly. WSL 2 gets only part of the computer's memory. If the container's 16 GB does not fit, raise the limit with a `memory=` line under `[wsl2]` in the file `.wslconfig` in your Windows user folder, then run `wsl --shutdown` and reopen Ubuntu. We have not yet tested these steps on Windows.
- **git**, unless you download the repository as a ZIP file.
  <!-- END shared/setup-intro.md -->
- **A paid plan for a coding agent that runs in a terminal**, such as Claude Code, Codex CLI, OpenCode, agy (Antigravity CLI) or GitHub Copilot CLI. A free account will probably run out before the agent finishes.

<!-- BEGIN shared/setup-repo-image.md: edit that file, then run scripts/sync-handouts.py -->
### Before you start

- Plug the computer in, and turn off automatic sleep (suspend) in its power settings, for the setup and again for the session. A computer that goes to sleep pauses the image build, and at the session it pauses the agent, which runs for an hour or more.
- If you have done this practicum before, rename the folders `~/ms-project` and `~/.agentic-sc` if they exist, for example `mv ~/ms-project ~/ms-project-old`, so that you start clean.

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
podman build -t agentic-sc container/
# With Docker: docker build -t agentic-sc container/
```

The image has R with Seurat, and Claude Code, Codex and OpenCode. It is about 8.5 GB. On our Linux laptop the first build took about 10 minutes, most of it downloading. `container/README.md` has more detail. [Instructor: say where to download a prebuilt image if you provide one.]
<!-- END shared/setup-repo-image.md -->

### 3. Make the project folder

Make it outside the repository, so that the agent cannot read this handout or the notes on where the data come from. From the repository folder:

```bash
cp -r data/raw ~/ms-project
```

The folder holds the 16 `.h5` count files, one per donor, and `samples.csv`.

<!-- BEGIN shared/setup-start-test.md: edit that file, then run scripts/sync-handouts.py -->
### 4. Start the container and sign in to the agent

**How signing in works.** The agent runs in the container, but you sign in with the web browser on your own computer. The agent prints a web address. You open it, sign in to your account and approve the request, and a short code links the two. The agent never sees your password. It saves a login token in a file, and uses it from then on. Usage counts against the account that you approved in the browser.

The container is deleted when you leave it, so the token has to be saved outside it. Make a folder for it once, on your computer, before you start the container:

```bash
mkdir -p ~/.agentic-sc/claude ~/.agentic-sc/codex ~/.agentic-sc/agy
chmod 700 ~/.agentic-sc ~/.agentic-sc/*
```

The commands below connect the folder for your agent to the container, so you sign in only once. The folder also keeps your conversations with the agent. Anyone who has the files in it can use your account, so do not share them, put them in a repository, or send them with your results. The container does not see the agent logins that you already have on your computer.

**Start the container and the agent.** Use the commands for your agent. The first block starts the container. The second starts the agent, inside the container. The first time, read how to sign in to your agent below before you run the second block.

<!-- BEGIN shared/start-command.md: edit that file, then run scripts/sync-handouts.py -->
Claude Code:

```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -e CLAUDE_CONFIG_DIR=/home/rstudio/.claude \
  -v "$HOME/.agentic-sc/claude:/home/rstudio/.claude" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
```

Then, in the container:

```bash
claude
```

Codex:

```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$HOME/.agentic-sc/codex:/home/rstudio/.codex" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
```

Then, in the container:

```bash
codex --sandbox danger-full-access --ask-for-approval on-request
```

agy, on a Linux computer:

```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$(command -v agy):/usr/local/bin/agy:ro" \
  -v "$HOME/.agentic-sc/agy:/home/rstudio/.gemini" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
```

Then, in the container:

```bash
agy
```
<!-- END shared/start-command.md -->

With Docker, replace `--userns=keep-id` with `--user "$(id -u):$(id -g)"`. With rootless Podman, the first start takes about 3 minutes, while Podman prepares a copy of the image. Later starts take a few seconds.

**Sign in to Claude Code.**

1. Run `claude`. If it asks how to log in, choose the Claude account with a subscription, not the Anthropic Console, which bills for API use.
2. Copy the whole address that it prints into your browser. If you have more than one Claude account, use a private browser window, because the browser may already be signed in to the wrong one.
3. Sign in with the email address of the account you want to use. For a Team account, that is the address your team invited. If the page offers a choice of organizations, choose the team, not your personal one.
4. Approve the request, copy the code that the page shows, and paste it into the terminal.
5. Type `/status` in Claude Code, and check that the email address and organization are the ones you want. If not, type `/logout`, run `claude` again, and repeat these steps.

**Sign in to Codex** (we have not yet tested these steps).

1. In the security settings of your ChatGPT account, turn on device code login. In a ChatGPT workspace, an administrator may have to allow it.
2. In the container, run the command below. Open the address it prints in your browser, sign in to ChatGPT, and enter the code.

   ```bash
   codex login --device-auth
   ```

3. Check with `codex login status`, then start Codex with the command above.

The option `--sandbox danger-full-access` turns off Codex's own sandbox. In our trials that sandbox stopped R from writing its cache files in the container. Without it, Codex can run commands without asking you, so the container is what limits it: it can change only the files in your project folder, its login folder and the container itself, but it can use the internet.

**Sign in to agy** (we have tested the sign-in on Linux, but not the start command above).

1. agy is not in the image, because Google's terms do not allow us to distribute it. Install it on your computer first. The start command lets the container use that copy. This works only on Linux, because the container cannot run the Mac version.
2. In the container, run the command below. Open the address it prints in your browser, sign in with your Google account, and paste the code back.

   ```bash
   agy login --no-browser
   ```

3. Start agy with `agy`.

**Other agents.** OpenCode is in the image: run `opencode` in the container. The commands above do not save its login. GitHub Copilot CLI is not in the image. [Instructor: say how to run Copilot CLI in it.]

### 5. Test

Leave the agent (in Claude Code, type `/exit`), and run these in the container:

```bash
Rscript -e 'packageVersion("Seurat")'   # should print 6.0.1
cat /sys/fs/cgroup/memory.max          # should print 17179869184 (16 GB)
```

Type `exit` to leave the container. Start the container and the agent again, to check that the agent does not ask you to sign in again. Then ask it: "What files are in this folder?" It should list the files in your project folder. Leave the agent and type `exit` to leave the container.

Do not start Part 2 yet. With a free account, check that `agy usage` still shows close to 100% left.
<!-- END shared/setup-start-test.md -->

## Part 2: The exercise, at the session

### How to work

- Send the stages in order, in one continuing session. Copy each prompt block whole into the agent. Use the copy button at the top right of the block.
- After each stage, read the agent's report for that stage and do the checks listed under it before you go on. If something is wrong, ask the agent to fix it, in your own words.
- Check each claim with a method different from the one that produced it. Asking the agent whether it is right does not count as a check.
- Read each permission request before you approve it. In our trials, agents with broad permissions read system logs, restarted jobs so that they would outlive a time limit, and wrote scripts outside the project.
- Keep your own prompts in a file, such as `my-prompts.md`, so that you can compare with other participants later.
- If time runs short, stop after stage 5. [Instructor: if checkpoint objects are provided for groups that fall behind, say where.]

### Start the agent in the container

Before you start, read the email in the stage 0 prompt and look at `samples.csv`. Write down the questions you would ask the collaborator.

Plug the computer in and check that automatic sleep is off. Start the container and the agent the same way as in Part 1, step 4, with the commands for your agent:

<!-- BEGIN shared/start-command.md: edit that file, then run scripts/sync-handouts.py -->
Claude Code:

```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -e CLAUDE_CONFIG_DIR=/home/rstudio/.claude \
  -v "$HOME/.agentic-sc/claude:/home/rstudio/.claude" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
```

Then, in the container:

```bash
claude
```

Codex:

```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$HOME/.agentic-sc/codex:/home/rstudio/.codex" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
```

Then, in the container:

```bash
codex --sandbox danger-full-access --ask-for-approval on-request
```

agy, on a Linux computer:

```bash
cd ~/ms-project        # your project folder
podman run -it --rm --userns=keep-id --memory 16g \
  -v "$(command -v agy):/usr/local/bin/agy:ro" \
  -v "$HOME/.agentic-sc/agy:/home/rstudio/.gemini" \
  -v "$PWD:/home/rstudio/project" agentic-sc bash
```

Then, in the container:

```bash
agy
```
<!-- END shared/start-command.md -->

### Stage 0: the data and the collaborator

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

If you use OpenCode, also add this line, because OpenCode can stop without warning when its read tool is given a folder:

```markdown
- Use the read tool only on files. List folders with ls.
```

### Stage 1: quality control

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

### Stage 2: normalization and dimensionality reduction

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

### Stage 3: donors, integration, and clustering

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

### Stage 4: cell type annotation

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

### Stage 5: MS versus controls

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

### Stage 6: what else differs between MS and controls?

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

### Stage 7: the report for the collaborator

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

<!-- BEGIN shared/take-home-cautions.md: edit that file, then run scripts/sync-handouts.py -->
As of December 2026, the agents in our trials did not do the following on their own. You have to ask for them up front, preferably in the project instructions file so that they apply to every request. In our trials, without these instructions, a single stage could take more than an hour of trying methods on all the cells.

- **Check the computing resources.** Most agents did not notice the container's 16 GB memory limit. One that checked ran `free`, which showed about 21 GB available, the host's memory and not the container's limit. Tell the agent how much memory it has and where to read the limit.
- **Test on part of the data first.** Most agents tried each method on all the cells that passed quality control, about 54,000 to 62,000. One check took 16 minutes, and some jobs were killed when they reached the memory limit. One agent spent about 70 minutes of a stage on such tries. The agents did not first run a method on a few thousand cells to measure its time and memory and estimate what all the cells would need. Ask the agent to do that, and to run on all the cells only once the method is chosen.
- **Keep files in the project.** One agent wrote 45 scratch scripts to /tmp, so the project folder did not hold all the code behind its results. Tell the agent to write every file inside the project, and at the end ask it to list the files it wrote elsewhere.

Besides these instructions, we made one more design choice to make the analysis go more smoothly: the container. It pre-installs R, Seurat and the other packages that the analysis is likely to need, at fixed versions. So the agent does not spend part of the session installing software, and every participant's agent works with the same versions. For your own analyses, install the software before you start the agent, for example in a container or with renv.
<!-- END shared/take-home-cautions.md -->
