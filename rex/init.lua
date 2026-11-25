-- Rex config: https://www.superlogical.com/rex/docs/customize/config
-- Apply changes with: rex config reload

local leader = "ctrl+space>"

-- Press the leader twice to send it to the terminal
rex.bind(leader .. "ctrl+space", "pane.send_key", { key = "ctrl+space" })

-- Pane navigation
rex.bind(leader .. "h", "pane.focus.left")
rex.bind(leader .. "j", "pane.focus.down")
rex.bind(leader .. "k", "pane.focus.up")
rex.bind(leader .. "l", "pane.focus.right")

-- Move the focused pane
rex.bind(leader .. "shift+h", "pane.move.left")
rex.bind(leader .. "shift+j", "pane.move.down")
rex.bind(leader .. "shift+k", "pane.move.up")
rex.bind(leader .. "shift+l", "pane.move.right")

-- Splits (% and " are shift+5 and shift+' on a US layout)
rex.bind(leader .. "m", "pane.split", { direction = "right" })
rex.bind(leader .. "shift+5", "pane.split", { direction = "right" })
rex.bind(leader .. "shift+'", "pane.split", { direction = "down" })

-- Resize panes by 1 cell with leader + ctrl+h/j/k/l, like tmux's `bind -r`.
-- The first press resizes and enters resize mode, where ctrl+h/j/k/l keep
-- resizing without the leader. Escape or enter leaves the mode.
rex.mode("resize", { exclusive = true })
local resize_keys = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(resize_keys) do
  rex.action{
    name = "resize_" .. direction,
    title = "Resize Pane " .. direction:gsub("^%l", string.upper),
    -- Keep resizing while the key is held right after the leader
    repeats = true,
    run = function()
      rex.client.queue("pane.resize", { direction = direction, amount = 1 })
      rex.client.queue("client.mode.enter", { name = "resize" })
    end,
  }
  rex.bind(leader .. "ctrl+" .. key, "resize_" .. direction)
  rex.bind("resize/ctrl+" .. key, "pane.resize", { direction = direction, amount = 1 })
end
-- Each held repeat re-enters the mode, so leave every mode at once to get out
-- in one press
rex.bind("resize/escape", "client.mode.exit_all")
rex.bind("resize/enter", "client.mode.exit_all")
rex.bind("resize/ctrl+c", "client.mode.exit_all")

-- Resize panes to be even
rex.bind(leader .. "=", "pane.balance")

-- New tab (a tmux window)
rex.bind(leader .. "c", "client.tab.new")
rex.bind(leader .. "n", "client.tab.next")
rex.bind(leader .. "p", "client.tab.previous")

-- Leader + space: jump to the most recent other session, like tmux's `switch-client -l`.
-- Rex doesn't track session history, so this remembers the session you were in
-- each time you use it (forgotten on `rex config reload`). If there's no usable
-- history yet, it falls back to the previous session in the sidebar.
local last_session = nil
rex.action{
  name = "last_session",
  title = "Go to Last Session",
  run = function(ctx)
    local current = ctx.session_id
    local target = nil

    if last_session and last_session ~= current then
      local list = rex.call("session.list") or { sessions = {} }
      for _, s in ipairs(list.sessions or {}) do
        if s.session_id == last_session then target = last_session end
      end
    end

    last_session = current
    if target then
      rex.client.queue("session.select", { session_id = target })
    else
      rex.client.queue("session.previous")
    end
  end,
}
rex.bind(leader .. "space", "last_session")

-- Go to tab 1-9 (tabs count from 1, like tmux's base-index 1)
for i = 1, 9 do
  rex.bind(leader .. i, "client.tab.goto", { index = i })
end

-- Copy mode (vi keys by default: v/V/ctrl+v select, y yanks, / searches, q exits)
rex.bind(leader .. "[", "pane.copy_mode.enter")
rex.bind("copy/ctrl+c", "pane.copy_mode.exit")
