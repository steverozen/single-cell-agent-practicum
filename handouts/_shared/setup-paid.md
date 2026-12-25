## Part 1: Set up before the session

{{< include _shared/setup-intro.md >}}

- **A paid plan for a coding agent that runs in a terminal**, such as Claude Code, Codex CLI, OpenCode, agy (Antigravity CLI) or GitHub Copilot CLI. A free account will probably run out before the agent finishes. "Time and quota in our trials", near the end of this handout, says how many tokens to plan for.

{{< include _shared/setup-repo-image.md >}}

### 3. Make the project folder

Make it outside the repository, so that the agent cannot read this handout or the notes on where the data come from. From the repository folder:

```bash
cp -r data/raw ~/sc-project
```

The folder holds the 16 `.h5` count files, one per donor, and `samples.csv`.

{{< include _shared/setup-start-test.md >}}
