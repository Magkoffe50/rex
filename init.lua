-- Rex config (Lua 5.1), loaded by the Rex server.
--
-- This file can configure: key bindings (rex.bind/rex.unbind), key modes
-- (rex.mode), custom actions (rex.action), remote hosts (rex.host) and
-- resume rules (rex.set("resume.*", ...)).
--
-- It can NOT configure appearance (font, theme, cursor, colors, padding,
-- option-as-alt, copy-on-select, ...). Those are app settings: see
-- ./apply-settings.sh. Window transparency/blur are GUI-only.
--
-- Rex does not watch this file. Validate and apply with:
--   rex config check && rex config reload

local TERMINAL = "com.superlogical.terminal"

-- Turn a reported pwd ("file://host/path%20x" from OSC 7, or a plain path)
-- into a plain filesystem path.
local function pwd_to_path(pwd)
  local path = pwd:match("^file://[^/]*(/.*)$")
  if not path then
    return pwd
  end
  return (path:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end))
end

-- Directory of a pane: the shell-reported pwd (OSC 7), else the cwd of its
-- foreground process (shells without OSC 7, or a pane running an agent/editor).
local function pane_dir(block_id)
  local pwd = rex.block.call(TERMINAL, "pwd", { block_id = block_id })
  if pwd and pwd.pwd then
    return pwd_to_path(pwd.pwd)
  end
  local proc = rex.block.call(TERMINAL, "process", { block_id = block_id })
  return proc and proc.foreground and proc.foreground.cwd
end

-- Open lazygit in a new "Diff" tab, in the current pane's directory.
rex.action{
  name = "git_diff",
  title = "Git Diff Tab",
  description = "Open lazygit in a new tab in the current pane's directory",
  run = function(ctx)
    local options = { command = { "lazygit" } }
    if ctx.block_id then
      options.cwd = pane_dir(ctx.block_id)
    end
    local _, err = rex.session.new_window{
      window_label = "Diff",
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = options,
      },
    }
    if err then
      error("git_diff: " .. tostring(err))
    end
  end,
}

rex.bind("ctrl+cmd+g", "git_diff")

-- Vim-like ctrl+e/ctrl+y: scroll the pane one line down/up, repeating while
-- held. Applies to every program on the primary screen (shell, omp, claude,
-- REPLs), where it replaces their own ctrl+e (end-of-line) and ctrl+y (yank).
-- Full-screen apps on the alternate screen (nvim, less, lazygit) get the key
-- forwarded via pane.send_key.
rex.action{
  name = "scroll_lines",
  title = "Scroll Lines",
  repeats = true, -- keep scrolling while the key is held
  description = "Scroll the focused pane by count lines (negative scrolls back); full-screen apps get key instead",
  args = { count = "integer", key = "string" },
  run = function(ctx, args)
    if ctx.block_id then
      local modes = rex.block.call(TERMINAL, "modes", { block_id = ctx.block_id })
      if modes and modes.screen == "alternate" then
        rex.client.queue("pane.send_key", { key = args.key })
        return
      end
    end
    rex.client.queue("client.scroll.lines", { count = args.count })
  end,
}

rex.bind("ctrl+e", "scroll_lines", { count = 1, key = "ctrl+e" })
rex.bind("ctrl+y", "scroll_lines", { count = -1, key = "ctrl+y" })

-- Resize the focused pane's divider by 2% (repeats while held; pane.resize
-- is a repeating action). ctrl+cmd+= evens out all splits in the tab.
rex.bind("ctrl+cmd+left", "pane.resize", { direction = "left", amount = 2 })
rex.bind("ctrl+cmd+right", "pane.resize", { direction = "right", amount = 2 })
rex.bind("ctrl+cmd+up", "pane.resize", { direction = "up", amount = 2 })
rex.bind("ctrl+cmd+down", "pane.resize", { direction = "down", amount = 2 })
rex.bind("ctrl+cmd+=", "pane.balance")

-- Vim-style pane focus on shift+cmd+h/j/k/l.
rex.bind("shift+cmd+h", "pane.focus.left")
rex.bind("shift+cmd+j", "pane.focus.down")
rex.bind("shift+cmd+k", "pane.focus.up")
rex.bind("shift+cmd+l", "pane.focus.right")

-- cmd+k clears the screen and scrollback (Rex's default there is the session
-- switcher, which moves to ctrl+cmd+k).
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("ctrl+cmd+k", "session.switch")

-- Optional bindings: uncomment what you want, then reload.
--
-- Splits and zoom with a ctrl+a prefix (a ctrl+a sequence hides the shell's
-- own ctrl+a, beginning-of-line):
-- rex.bind("ctrl+a>v", "pane.split.right")
-- rex.bind("ctrl+a>s", "pane.split.down")
-- rex.bind("ctrl+a>z", "pane.zoom")
--
-- Toggle light/dark appearance:
-- rex.bind("ctrl+cmd+t", "client.appearance.switch_mode", { mode = "toggle" })
