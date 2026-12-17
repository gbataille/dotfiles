-- Zellij
rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

local modes = {
  "locked", "resize", "pane", "move", "tab", "scroll", "search",
  "entersearch", "renametab", "renamepane", "session", "tmux",
}

local function bind(mode, keys, action, args)
  local prefix = mode == "" and "" or mode .. "/"
  for _, key in ipairs(keys) do
    rex.bind(prefix .. key, action, args)
  end
end

local function shared_except(excluded, keys, action, args)
  if not excluded[""] then
    bind("", keys, action, args)
  end
  for _, mode in ipairs(modes) do
    if not excluded[mode] then
      bind(mode, keys, action, args)
    end
  end
end

for _, mode in ipairs(modes) do
  rex.mode(mode, { exclusive = true })
end

rex.bind("locked/ctrl+g", "client.mode.exit_all")

rex.bind("resize/f5", "client.mode.exit_all")
bind("resize", { "h", "left" }, "pane.resize", { direction = "left" })
bind("resize", { "j", "down" }, "pane.resize", { direction = "down" })
bind("resize", { "k", "up" }, "pane.resize", { direction = "up" })
bind("resize", { "l", "right" }, "pane.resize", { direction = "right" })

rex.bind("pane/ctrl+p", "client.mode.exit_all")
bind("pane", { "h", "left" }, "pane.focus", { direction = "left" })
bind("pane", { "l", "right" }, "pane.focus", { direction = "right" })
bind("pane", { "j", "down" }, "pane.focus", { direction = "down" })
bind("pane", { "k", "up" }, "pane.focus", { direction = "up" })
rex.bind("pane/n", "then_normal", { action = "pane.split.auto" })
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("pane/x", "then_normal", { action = "pane.close" })
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })

rex.bind("move/f6", "client.mode.exit_all")
bind("move", { "h", "left" }, "pane.move", { direction = "left" })
bind("move", { "j", "down" }, "pane.move", { direction = "down" })
bind("move", { "k", "up" }, "pane.move", { direction = "up" })
bind("move", { "l", "right" }, "pane.move", { direction = "right" })

rex.bind("tab/ctrl+t", "client.mode.exit_all")
bind("tab", { "h", "left", "up", "k" }, "client.tab.previous")
bind("tab", { "l", "right", "down", "j" }, "client.tab.next")
rex.bind("tab/n", "then_normal", { action = "client.tab.new" })
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })
for index = 1, 9 do
  rex.bind("tab/" .. index, "then_normal", { action = "client.tab.goto", args = { index = index } })
end

rex.bind("scroll/ctrl+s", "client.mode.exit_all")
bind("scroll", { "q", "ctrl+c" }, "then_normal", { action = "client.scroll.bottom" })
rex.bind("search/ctrl+c", "then_normal", { action = "client.scroll.bottom" })
for _, mode in ipairs({ "scroll", "search" }) do
  bind(mode, { "j", "down" }, "client.scroll.lines", { count = 1 })
  bind(mode, { "k", "up" }, "client.scroll.lines", { count = -1 })
  bind(mode, { "ctrl+f", "pagedown", "right", "l" }, "client.scroll.page_down")
  bind(mode, { "ctrl+b", "pageup", "left", "h" }, "client.scroll.page_up")
  bind(mode, { "d" }, "client.scroll.pages", { count = 0.5 })
  bind(mode, { "u" }, "client.scroll.pages", { count = -0.5 })
end
rex.bind("search/n", "client.find.next")
rex.bind("search/p", "client.find.previous")

-- The later shared Enter/Esc (line 148) and Ctrl+S (line 157) take precedence.
rex.bind("entersearch/ctrl+c", "client.mode.enter", { name = "scroll" })
rex.bind("renametab/ctrl+c", "client.mode.exit_all")
rex.bind("renamepane/ctrl+c", "client.mode.exit_all")
rex.bind("session/ctrl+a", "client.mode.exit_all")

rex.bind("tmux/[", "client.mode.enter", { name = "scroll" })
rex.bind("tmux/ctrl+b", "then_normal", { action = "pane.send_key", args = { key = "ctrl+b" } })
rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })
rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })
rex.bind("tmux/p", "then_normal", { action = "client.tab.previous" })
rex.bind("tmux/n", "then_normal", { action = "client.tab.next" })
bind("tmux", { "left", "h" }, "then_normal", { action = "pane.focus", args = { direction = "left" } })
bind("tmux", { "right", "l" }, "then_normal", { action = "pane.focus", args = { direction = "right" } })
bind("tmux", { "down", "j" }, "then_normal", { action = "pane.focus", args = { direction = "down" } })
bind("tmux", { "up", "k" }, "then_normal", { action = "pane.focus", args = { direction = "up" } })
rex.bind("tmux/o", "pane.focus_next")

shared_except({ locked = true }, { "ctrl+g" }, "client.mode.enter", { name = "locked" })
shared_except({ locked = true }, { "alt+n" }, "pane.split.auto")
shared_except({ locked = true }, { "alt+h", "alt+left" }, "pane.focus", { direction = "left" })
shared_except({ locked = true }, { "alt+l", "alt+right" }, "pane.focus", { direction = "right" })
shared_except({ locked = true }, { "alt+j", "alt+down" }, "pane.focus", { direction = "down" })
shared_except({ locked = true }, { "alt+k", "alt+up" }, "pane.focus", { direction = "up" })
shared_except({ [""] = true, locked = true }, { "enter", "esc" }, "client.mode.exit_all")
shared_except({ pane = true, locked = true }, { "ctrl+p" }, "client.mode.enter", { name = "pane" })
shared_except({ resize = true, locked = true }, { "f5" }, "client.mode.enter", { name = "resize" })
shared_except({ scroll = true, locked = true }, { "ctrl+s" }, "client.mode.enter", { name = "scroll" })
shared_except({ session = true, locked = true }, { "ctrl+a" }, "client.mode.enter", { name = "session" })
shared_except({ tab = true, locked = true }, { "ctrl+t" }, "client.mode.enter", { name = "tab" })
shared_except({ move = true, locked = true }, { "f6" }, "client.mode.enter", { name = "move" })

-- Local equivalent of the Zellij lightframe layout.
local shift_dir = os.getenv("HOME") .. "/Documents/Prog/LightFrame/Shift"

local function shell_pane(cwd)
  return rex.layout.block{
    flavor = "com.superlogical.terminal.shell",
    options = cwd and { cwd = cwd } or nil,
  }
end

local function two_panes(cwd)
  local vertical = rex.layout.vertical
  return rex.layout.horizontal(0.5,
    shell_pane(cwd),
    shell_pane(cwd)
  )
end

rex.action{
  name = "dev_session",
  title = "New Dev Session",
  run = function(ctx)
    local session, err = assert(rex.call("session.create", {
      label = "dev",
      initial_windows = {
        { window_label = "main", layout = two_panes(shift_dir) },
      },
    }))
    if err then error(err, 0) end
    return session
  end,
}

rex.bind("cmd+shift+n", "dev_session")
