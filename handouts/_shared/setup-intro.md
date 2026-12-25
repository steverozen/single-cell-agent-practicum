Do these steps before the session, on the computer you will use. Most of the time goes to downloading and building the container image. A container is a way of pre-installing all the software packages that the agent is likely to need. The last step tests that the container and your agent work. If a step fails, tell the instructor before the session.

The Copy buttons leave out the comments, the lines that start with `#`. Read those on the page.

### What you need

- **A computer with 32 GB of memory and at least 25 GB of free disk space.** The container may use up to 16 GB of memory, and the agents' project folders in our trials reached 7.4 GB. On a Mac, Podman Desktop and Docker Desktop run containers in a virtual machine. In its settings, give it at least 18 GB of memory. On Windows, the virtual machine is WSL 2's (see below). We have tested the container only on Linux computers with Intel or AMD processors. If your computer does not meet these requirements, tell the instructor before the session. [Instructor: say which alternatives you offer, such as a GitHub Codespace, or the Duke Compute Cluster for Duke users.]

  ```bash
  # Free disk space: the Avail column, at least 25G
  df -h ~
  # Memory: the total column of the Mem row. A 32 GB Linux computer
  # shows about 31Gi. In Ubuntu on Windows it is the share that WSL 2
  # gets, at least 18 GB (see below). On a Mac, look in About This Mac
  # instead.
  free -h
  ```

- **Podman or Docker.** On a Mac, that means Podman Desktop or Docker Desktop.
- **On Windows, WSL 2 with Ubuntu.** Our image is a Linux container, so on Windows it runs in WSL 2, the Windows Subsystem for Linux. Run every command in this handout in the Ubuntu terminal, not in PowerShell. Install Docker Desktop and turn on its WSL integration for Ubuntu, or install Podman inside Ubuntu. Clone the repository into your Ubuntu home folder, not under `/mnt/c/`, because the container reads files on the Windows disk slowly. WSL 2 gets only part of the computer's memory. If the container's 16 GB does not fit, raise the limit with a `memory=` line under `[wsl2]` in the file `.wslconfig` in your Windows user folder, then run `wsl --shutdown` and reopen Ubuntu. We have not yet tested these steps on Windows.
- **git**, unless you download the repository as a ZIP file.
