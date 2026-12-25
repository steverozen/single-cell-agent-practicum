# Setup in GitHub Codespaces (DRAFT, not yet tested)

Use this instead of Part 1 of the open-prompt or staged-prompts handout if your computer does not meet the requirements there. The container runs on a GitHub computer, and you work in a browser. You need a GitHub account and a paid plan for Claude Code, Codex or OpenCode.

## Cost

A free personal GitHub account includes 120 core-hours and 15 GB-months of storage a month (checked 2026-12-24, https://docs.github.com/en/billing/concepts/product-billing/github-codespaces). A four-hour session on 8 cores uses 32 core-hours. Storage counts while the codespace exists, even when it is stopped, so delete the codespace when you are done.

## Before the session

1. At https://github.com/settings/codespaces, set "Default idle timeout" to 240 minutes, the maximum. The default is 30 minutes. A codespace stops when it has had no typing and no terminal output for that long, for example while the agent waits for you to answer a permission request.
2. Open https://codespaces.new/steverozen/single-cell-agent-practicum?machine=premiumLinux and check that the machine type is 8-core with 32 GB of memory. If your account offers only 4-core, choose that, and tell the instructor. Click "Create codespace". The first start takes several minutes, because it downloads the image.
3. When the setup has finished, open a new terminal in the codespace and test it:

   ```bash
   cd /workspaces/ms-project
   ls                                      # 16 .h5 files and samples.csv
   Rscript -e 'packageVersion("Seurat")'   # should print 6.0.1
   cat /sys/fs/cgroup/memory.max           # should print 17179869184 (16 GB)
   claude                                  # or codex, or opencode
   ```

4. Sign in to the agent. Follow the sign-in steps for your agent in Part 1, step 4 of your handout, but skip the `podman` commands. For Codex, use the `codex` command given there, with its options. Then ask the agent: "What files are in this folder?" Then leave the agent.
5. Stop the codespace at https://github.com/codespaces, so that it does not use up your hours. Your files and login are kept.

## At the session

Do Part 2 of your handout, with these differences. Read the handout at https://github.com/steverozen/single-cell-agent-practicum. The codespace deletes its copy, so that the agent cannot read it.

- Start your codespace again from https://github.com/codespaces. There is no `podman` command to run. Go to `/workspaces/ms-project` and start the agent.
- Your project folder is `/workspaces/ms-project`, not `~/ms-project`. To see its files in the editor, run `code -r /workspaces/ms-project`.
- To read the report, right-click `reports/final-report.html` in the file list, choose "Download", and open the file on your computer.
- If the codespace stops, start it again, go to the project folder, and run `claude --continue`.

## Afterward

Download the files you want to keep, then delete the codespace at https://github.com/codespaces.
