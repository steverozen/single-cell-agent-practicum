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
