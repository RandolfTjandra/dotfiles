-- Rex config migrated from tmux, Herdr, Ghostty and kitty.
-- Conflicts between tmux and Herdr: Herdr wins on every shared key.

-- tmux (~/.tmux.conf, ~/.config/tmux/bindings.conf)
rex.bind("ctrl+space>`", "session.switch")
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+space>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+space>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+space>right", "pane.focus", { direction = "right" })

-- tmux repeatable bindings (bind -r): a plain sequence, and a repeat mode
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+space>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("ctrl+space>shift+,", "pane.resize", { amount = 3, direction = "left" })
rex.bind("repeat/shift+,", "pane.resize", { amount = 3, direction = "left" })
rex.bind("ctrl+space>shift+.", "pane.resize", { amount = 3, direction = "right" })
rex.bind("repeat/shift+.", "pane.resize", { amount = 3, direction = "right" })
rex.bind("ctrl+space>=", "pane.resize", { amount = 1, direction = "up" })
rex.bind("repeat/=", "pane.resize", { amount = 1, direction = "up" })
rex.bind("ctrl+space>-", "pane.resize", { amount = 1, direction = "down" })
rex.bind("repeat/-", "pane.resize", { amount = 1, direction = "down" })

-- Herdr (~/.config/herdr/config.toml)
rex.bind("ctrl+space>g", "session.switch")
rex.bind("ctrl+space>alt+c", "session.new")
rex.bind("ctrl+space>alt+,", "session.rename")
rex.bind("ctrl+space>alt+x", "session.close")
rex.bind("ctrl+space>shift+p", "session.previous")
rex.bind("ctrl+space>shift+n", "session.next")
rex.bind("ctrl+space>c", "client.tab.new")
rex.bind("ctrl+space>n", "client.tab.next")
rex.bind("ctrl+space>p", "client.tab.previous")
rex.bind("ctrl+space>,", "client.tab.rename")
rex.bind("ctrl+space>x", "client.tab.close")
rex.bind("alt+left", "pane.focus", { direction = "left" })
rex.bind("alt+right", "pane.focus", { direction = "right" })
rex.bind("alt+up", "pane.focus", { direction = "up" })
rex.bind("alt+down", "pane.focus", { direction = "down" })
rex.bind("ctrl+space>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+space>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+space>f", "pane.zoom")
rex.bind("ctrl+space>shift+h", "pane.move", { direction = "left" })
rex.bind("ctrl+space>shift+j", "pane.move", { direction = "down" })
rex.bind("ctrl+space>shift+k", "pane.move", { direction = "up" })
rex.bind("ctrl+space>shift+l", "pane.move", { direction = "right" })
rex.bind("ctrl+space>s", "client.settings")
rex.bind("ctrl+space>w", "session.switch")
rex.bind("ctrl+space>shift+r", "client.config.reload")
rex.bind("ctrl+space>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+space>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+space>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+space>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+space>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+space>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+space>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+space>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+space>9", "client.tab.goto", { index = 9 })
rex.bind("ctrl+space>alt+p", "pane.rename")
rex.bind("ctrl+space>tab", "pane.focus_next")
rex.bind("ctrl+space>shift+tab", "pane.focus_previous")
rex.bind("ctrl+space>b", "client.sidebar.toggle")

-- Herdr resize mode
rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("ctrl+space>r", "client.mode.enter", { name = "resize" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

-- kitty (~/.config/kitty/kitty.conf); cmd+1..cmd+8 are already Rex defaults
rex.bind("cmd+9", "client.tab.goto", { index = 9 })

-- Worktree tabs: a new tab running `claude --worktree NAME` in the focused pane's repo.
-- Claude sessions do the same through ~/.claude/bin/worktree-tab (see the
-- PreToolUse hook ~/.claude/hooks/worktree-to-rex-tab.sh).
local HOME = os.getenv("HOME")

local function focused_dir(block_id)
  local p = rex.block.call("com.superlogical.terminal", "pwd", { block_id = block_id })
  if type(p) == "table" and type(p.pwd) == "string" and p.pwd ~= "" then
    return (p.pwd:gsub("^file://[^/]*", ""):gsub("%%(%x%x)", function(h)
      return string.char(tonumber(h, 16))
    end))
  end
  local proc = rex.block.call("com.superlogical.terminal", "process", { block_id = block_id })
  local fg = type(proc) == "table" and (proc.foreground or proc.child)
  return fg and fg.cwd or nil
end

rex.action{
  name  = "worktree_tab",
  title = "New Worktree Tab…",
  description = "Open a new tab with Claude working in a new git worktree of this pane's repo.",
  keywords = "git worktree claude branch",
  args  = { name = "string?", task = "string?" },
  run   = function(ctx, args)
    local dir = focused_dir(ctx.block_id)
    if dir == nil then error("can't tell which folder the focused pane is in", 0) end
    local r = rex.exec({ "git", "-C", dir, "rev-parse", "--path-format=absolute", "--git-common-dir" },
                       { timeout = 5 })
    if r == nil or not r.ok then error("not inside a git repository: " .. dir, 0) end
    local root = r.stdout:gsub("%s+$", ""):gsub("/[^/]+$", "")

    local name = args.name or rex.ui.input{
      title = "Worktree name", placeholder = "fix-login-redirect", confirm = "Next",
    }
    if name == nil or name == "" then return end
    if name:find("[^%w%._%-]") then error("use letters, digits, . _ or - in the name", 0) end

    local task = args.task or rex.ui.input{
      title = "Task for Claude", placeholder = "What should Claude do in " .. name .. "?",
      confirm = "Open tab",
    }
    if task == nil then return end

    local command = { HOME .. "/.local/bin/claude", "--worktree", name }
    if task ~= "" then table.insert(command, task) end
    local w, err = rex.session.new_window{
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = { command = command, cwd = root },
      },
    }
    if err ~= nil then error(err, 0) end
    return { window_id = w.window_id, repo = root }
  end,
}

rex.bind("ctrl+space>shift+w", "worktree_tab")
