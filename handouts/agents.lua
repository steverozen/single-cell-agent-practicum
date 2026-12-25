-- The {{< agents >}} shortcode: one folded section for each coding agent.
--
--   {{< agents setup >}}     Part 1: make the login folder, start the
--                            container, sign in, start the agent
--   {{< agents start >}}     start the container and the agent again
--   {{< agents exercise >}}  write the project instructions file, then start
--                            the container and the agent
--
-- Every section is made by the same template (the function `section`), so the
-- agents' sections cannot drift apart. What differs between agents is in the
-- table `agents`. To change a command for all agents, edit the template.
--
-- The Copy button leaves out lines that start with "#", so explain commands
-- in whole-line comments, not at the end of a command.

local agents = {
  {
    name = "Claude Code",
    folder = "claude",
    -- CLAUDE_CONFIG_DIR makes Claude Code keep .claude.json in this folder too.
    options = {
      "-e CLAUDE_CONFIG_DIR=/home/rstudio/.claude",
      '-v "$HOME/.agentic-sc/claude:/home/rstudio/.claude"',
    },
    instructions = "CLAUDE.md",
    start_first = [[
# The first time, Claude Code asks you to sign in:
# 1. Choose the Claude account with a subscription. The Anthropic
#    Console bills for API use.
# 2. Open the address it prints in a private window of the browser
#    on your computer, so that you do not get an account you are
#    already signed in to.
# 3. Sign in. For a Team plan, use the email address your team
#    invited, and choose the team if you are offered a choice of
#    organizations.
# 4. Copy the code from the browser and paste it here.
# Then type /status to check the email address and organization.
# If they are wrong, type /logout and start again.]],
    start = "claude",
  },
  {
    name = "Codex",
    folder = "codex",
    options = { '-v "$HOME/.agentic-sc/codex:/home/rstudio/.codex"' },
    instructions = "AGENTS.md",
    untested = "We have not yet tested signing in this way.",
    sign_in = [[
# First turn on device code login in the security settings of your
# ChatGPT account. In a ChatGPT workspace, an administrator may
# have to allow it.
# Then run this, open the address it prints in the browser on your
# computer, sign in, and enter the code.
codex login --device-auth]],
    start_note = [[
# This turns off Codex's own sandbox, which stopped R from writing
# its cache files in our trials. Codex can then run commands
# without asking you. The container limits which files it can
# change, but not its internet access.]],
    start = "codex --sandbox danger-full-access --ask-for-approval on-request",
  },
  {
    name = "agy (Linux computers only)",
    folder = "agy",
    before = [[
# agy is not in the image, because Google's terms do not let us
# distribute it. Install it on your computer first. The container
# then uses that copy, which works only on Linux. This should
# print a version number.
agy --version]],
    options = {
      '-v "$(command -v agy):/usr/local/bin/agy:ro"',
      '-v "$HOME/.agentic-sc/agy:/home/rstudio/.gemini"',
    },
    instructions = "AGENTS.md",
    untested = "We have tested signing in, but not using agy afterward with these commands.",
    sign_in = [[
# Open the address it prints in the browser on your computer, sign
# in with your Google account, and paste the code here.
agy login --no-browser]],
    start = "agy",
  },
  {
    name = "OpenCode",
    folder = "opencode",
    -- OpenCode fails if only .local/share/opencode is mounted, because it then
    -- cannot write to .local/state.
    options = { '-v "$HOME/.agentic-sc/opencode:/home/rstudio/.local"' },
    instructions = "AGENTS.md",
    extra_instruction = "- Use the read tool only on files. List folders with ls.",
    untested = "We have tested that a saved key is kept, but not signing in to a provider this way.",
    sign_in = [[
# Choose your model provider, then paste its API key or follow its
# sign-in steps.
opencode auth login]],
    start = "opencode",
  },
}

local function code(where, lines)
  return "**" .. where .. "**\n\n```bash\n" .. table.concat(lines, "\n") .. "\n```\n"
end

local function read_instructions()
  local path = pandoc.path.join({ quarto.project.directory, "_shared", "project-instructions.txt" })
  local file = assert(io.open(path, "r"), "Cannot open " .. path)
  local text = file:read("a")
  file:close()
  return (text:gsub("%s+$", ""))
end

local function section(agent, kind)
  local home, out = "~/.agentic-sc/" .. agent.folder, {}
  local function add(text) table.insert(out, text) end

  add('::: {.callout-note collapse="true" icon="false" title="' .. agent.name .. '"}\n')

  if kind == "setup" then
    if agent.untested then add(agent.untested .. "\n") end
    if agent.before then add(code("On your computer, once", { agent.before })) end
    add(code("On your computer, once", {
      "# Make a folder that keeps your login and your conversations.",
      "# Its files give access to your account, so do not share them.",
      "mkdir -p " .. home,
      "chmod 700 ~/.agentic-sc " .. home,
    }))
  elseif kind == "exercise" then
    local text = read_instructions()
    if agent.extra_instruction then text = text .. "\n" .. agent.extra_instruction end
    add(code("On your computer, once", {
      "# Write the project instructions file, " .. agent.instructions .. ".",
      "cat > ~/sc-project/" .. agent.instructions .. " <<'EOF'",
      text,
      "EOF",
    }))
  end

  local run = {
    "# Start the container in your project folder. The folder is",
    "# /home/rstudio/project in the container.",
    "# With Docker, replace podman with docker, and --userns=keep-id with",
    '# --user "$(id -u):$(id -g)".',
    "cd ~/sc-project",
    "podman run -it --rm --userns=keep-id --memory 16g \\",
  }
  for _, option in ipairs(agent.options) do table.insert(run, "  " .. option .. " \\") end
  table.insert(run, '  -v "$PWD:/home/rstudio/project" agentic-sc bash')
  add(code("On your computer, each time", run))

  if kind == "setup" and agent.sign_in then
    add(code("In the container, the first time: sign in", { agent.sign_in }))
  end

  local start = {}
  if kind == "setup" and agent.start_first then table.insert(start, agent.start_first) end
  if agent.start_note then table.insert(start, agent.start_note) end
  table.insert(start, agent.start)
  add(code("In the container, each time: start the agent", start))

  add(":::\n")
  return table.concat(out, "\n")
end

return {
  ["agents"] = function(args)
    local kind = pandoc.utils.stringify(args[1] or "")
    if kind ~= "setup" and kind ~= "start" and kind ~= "exercise" then
      error("agents shortcode: use setup, start or exercise, not '" .. kind .. "'")
    end
    local parts = {}
    for _, agent in ipairs(agents) do table.insert(parts, section(agent, kind)) end
    return quarto.utils.string_to_blocks(table.concat(parts, "\n"))
  end,
}
