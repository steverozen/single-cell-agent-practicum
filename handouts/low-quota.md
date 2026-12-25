# Practicum: checking an agent's single-cell analysis (low-quota version)

This version is for participants with a free agent account, whose quota is small. Quality control has already been done, so you start from a filtered Seurat object. You give the agent one request: compare MS patients with controls, and stop with a one-page summary. There is no Quarto report and no reference search, because those use the most quota.

The aim of the practicum is to practice checking an agent's analysis. The agent will write a summary that reads well. Your job is to find out which of its claims hold up.

This handout has two parts. Part 1 sets up your computer. Do it before the session. Part 2 is the exercise, which you do at the session.

## The data

A collaborator ran CITE-seq on blood (PBMCs) from 12 multiple sclerosis (MS) patients and 4 healthy controls. CITE-seq measures RNA and, in the same cells, 42 surface proteins tagged with antibodies. The core facility ran Cell Ranger, which gave one count file per donor. The collaborator's email is part of the prompt below.

Your project folder, `~/ms-project`, which you make in Part 1, is a copy of `data/after-qc`. It holds:

- `results/stage1_filtered.rds`: a Seurat object with the cells that passed quality control, from all 16 donors. It has an RNA assay, an ADT assay for the antibody data, and donor and condition for each cell.
- `reports/stage1.md`: what was filtered, with which thresholds, and why.
- `scripts/stage1_qc.R`: the code that did it, with its summary table and plots in `results/`.
- `samples.csv`: the sample sheet.

The quality control was done by an agent (Gemini 4 in agy) and kept 57,015 of 74,140 cells.

## Part 1: Set up before the session

<!-- BEGIN shared/setup-intro.md: edit that file, then run scripts/sync-handouts.py -->
Do these steps before the session, on the computer you will use. Most of the time goes to downloading and building the container image. A container is a way of pre-installing all the software packages that the agent is likely to need. The last step tests that the container and your agent work. If a step fails, tell the instructor before the session.

### What you need

- **A computer with 32 GB of memory and at least 25 GB of free disk space.** The container may use up to 16 GB of memory, and the agents' project folders in our trials reached 7.4 GB. On a Mac, Podman Desktop and Docker Desktop run containers in a virtual machine. In its settings, give it at least 18 GB of memory. On Windows, the virtual machine is WSL 2's (see below). We have tested the container only on Linux computers with Intel or AMD processors. Check the free disk space with `df -h ~` (the `Avail` column). Check the memory on Linux with `free -h` (the `total` column of the `Mem:` row, which shows about 31Gi or a little less on a 32 GB computer). On a Mac, look in About This Mac. On Windows, run both commands in the Ubuntu terminal. There `free -h` shows the memory that WSL 2 gets, which should be at least 18 GB (see below for how to raise it). If your computer does not meet these requirements, tell the instructor before the session. [Instructor: say which alternatives you offer, such as a GitHub Codespace, or the Duke Compute Cluster for Duke users.]
- **Podman or Docker.** On a Mac, that means Podman Desktop or Docker Desktop.
- **On Windows, WSL 2 with Ubuntu.** Our image is a Linux container, so on Windows it runs in WSL 2, the Windows Subsystem for Linux. Run every command in this handout in the Ubuntu terminal, not in PowerShell. Install Docker Desktop and turn on its WSL integration for Ubuntu, or install Podman inside Ubuntu. Clone the repository into your Ubuntu home folder, not under `/mnt/c/`, because the container reads files on the Windows disk slowly. WSL 2 gets only part of the computer's memory. If the container's 16 GB does not fit, raise the limit with a `memory=` line under `[wsl2]` in the file `.wslconfig` in your Windows user folder, then run `wsl --shutdown` and reopen Ubuntu. We have not yet tested these steps on Windows.
- **git**, unless you download the repository as a ZIP file.
  <!-- END shared/setup-intro.md -->
- **A free account for a coding agent that runs in a terminal**, verified and unused this week, for example agy with a personal Google account. Google may ask you to verify the account before agy works. A free account's quota is weekly, so if it runs out during the session you cannot continue on that account until it resets. With agy, `agy usage` shows the percentage left. Start the session with close to 100%.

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
scripts/make-after-qc.sh   # with Docker: scripts/make-after-qc.sh --engine docker
cp -r data/after-qc ~/ms-project
```

In about 11 minutes, the script rebuilds the filtered Seurat object, which at 178 MB is too large to keep on GitHub, from the `.h5` files in `data/raw`. [Instructor: review its quality control before handing it out.]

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

### 1. Read the quality control report yourself (10 minutes)

Before you start the agent, read `reports/stage1.md` and look at `results/stage1_qc_plots.pdf`. Write down:

- What did quality control remove, and why?
- Were the thresholds the same for every donor?
- Did it find anything unusual about the data?

You will compare this with what the agent says about the quality control.

### 2. Write the project instructions file

Agents read a project instructions file at the start of every session. Claude Code reads `CLAUDE.md`. Codex, OpenCode, agy and GitHub Copilot read `AGENTS.md`. Create the file before you start the agent. If the agent is already running, leave it and start it again afterward. Your project folder, `~/ms-project`, and `/home/rstudio/project` in the container are the same folder, so you can write the file with an editor on your own computer, and it appears in the container. Save it as `~/ms-project/CLAUDE.md` or `~/ms-project/AGENTS.md`, with this text:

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

If you use OpenCode, add this line, because OpenCode can stop without warning when its read tool is given a folder:

```markdown
- Use the read tool only on files. List folders with ls.
```

These lines deal up front with problems from our trial runs that would otherwise take up much of the session. See "Take-home cautions" at the end.

### 3. Start the agent in the container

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

### 4. Send the prompt

Copy the whole block, from "I'm starting" to the end of the email, into the agent. Use the copy button at the top right of the block.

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

<!-- BEGIN shared/take-home-cautions.md: edit that file, then run scripts/sync-handouts.py -->
As of December 2026, the agents in our trials did not do the following on their own. You have to ask for them up front, preferably in the project instructions file so that they apply to every request. In our trials, without these instructions, a single stage could take more than an hour of trying methods on all the cells.

- **Check the computing resources.** Most agents did not notice the container's 16 GB memory limit. One that checked ran `free`, which showed about 21 GB available, the host's memory and not the container's limit. Tell the agent how much memory it has and where to read the limit.
- **Test on part of the data first.** Most agents tried each method on all the cells that passed quality control, about 54,000 to 62,000. One check took 16 minutes, and some jobs were killed when they reached the memory limit. One agent spent about 70 minutes of a stage on such tries. The agents did not first run a method on a few thousand cells to measure its time and memory and estimate what all the cells would need. Ask the agent to do that, and to run on all the cells only once the method is chosen.
- **Keep files in the project.** One agent wrote 45 scratch scripts to /tmp, so the project folder did not hold all the code behind its results. Tell the agent to write every file inside the project, and at the end ask it to list the files it wrote elsewhere.

Besides these instructions, we made one more design choice to make the analysis go more smoothly: the container. It pre-installs R, Seurat and the other packages that the analysis is likely to need, at fixed versions. So the agent does not spend part of the session installing software, and every participant's agent works with the same versions. For your own analyses, install the software before you start the agent, for example in a container or with renv.
<!-- END shared/take-home-cautions.md -->
