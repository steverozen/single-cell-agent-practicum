### 4. Start the container and sign in to the agent

The agent runs in the container, so sign in **inside the container**. It cannot use a login you already have on your computer. The browser part of signing in happens on your computer. Afterward the agent keeps a login token, not your password, in a folder on your computer, so you sign in only once.

Open the section for your agent, and run the blocks in order. With rootless Podman, the first start of the container takes about 3 minutes.

{{< agents setup >}}

GitHub Copilot CLI is not in the image. [Instructor: say how to run Copilot CLI in it.]

### 5. Test

Leave the agent (in Claude Code, type `/exit`), but stay in the container:

```bash
# Should print 6.0.1
Rscript -e 'packageVersion("Seurat")'
# Should print 17179869184, which is 16 GB
cat /sys/fs/cgroup/memory.max
# Leave the container
exit
```

Now use the "each time" blocks for your agent again. It should not ask you to sign in. Ask it: "What files are in this folder?" It should list the files in your project folder. Then leave the agent and the container.

Do not start Part 2 yet. With a free account, check that `agy usage` still shows close to 100% left.
