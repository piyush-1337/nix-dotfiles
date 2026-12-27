local mod = "SUPER"

hl.bind(mod .. " + Return", hl.dsp.exec_cmd("kitty"))
hl.bind("ALT + F", hl.dsp.exec_cmd("firefox"))
hl.bind(mod .. " + B", hl.dsp.exec_cmd("blueman-manager"))
hl.bind(mod .. " + E", hl.dsp.exec_cmd("nautilus"))
hl.bind("ALT + T", hl.dsp.exec_cmd("kitty -e btop"))
hl.bind("ALT + S", hl.dsp.exec_cmd("spotify"))
hl.bind("ALT + W", hl.dsp.exec_cmd("waypaper"))
hl.bind("ALT + E", hl.dsp.exec_cmd("emacsclient -c -a ''"))
hl.bind("CTRL + " .. mod .. " + Return", hl.dsp.exec_cmd("rofi -show drun -theme rounded-nord-dark -show-icons"))
hl.bind("CTRL + ALT + L", hl.dsp.exec_cmd("qylock-lock pixel-night-city"))

local function focus_column(idx)
  local ws = hl.get_active_workspace()
  if not ws then
    return
  end
  local seen, cols = {}, {}
  for _, w in ipairs(hl.get_workspace_windows(ws)) do
    if not w.floating and not seen[w.at.x] then
      seen[w.at.x] = true
      table.insert(cols, w)
    end
  end
  table.sort(cols, function(a, b)
    return a.at.x < b.at.x
  end)
  local target = idx == -1 and cols[#cols] or cols[idx]
  if target then
    hl.dispatch(hl.dsp.focus({ window = target }))
  end
end

hl.bind("CTRL + left", hl.dsp.exec_cmd("playerctl -p spotify,%any previous"))
hl.bind("CTRL + right", hl.dsp.exec_cmd("playerctl -p spotify,%any next"))
hl.bind("CTRL + P", hl.dsp.exec_cmd("playerctl -p spotify,%any play-pause"))
hl.bind("Print", hl.dsp.exec_cmd("interactive-screenshot"))
hl.bind(
  "CTRL + Print",
  hl.dsp.exec_cmd(
    "mkdir -p ~/Pictures && grim -t ppm - | satty --filename - --fullscreen --output-filename ~/Pictures/Screenshot-$(date '+%Y%m%d-%H%M%S').png"
  )
)
hl.bind("ALT + Print", function()
  local w = hl.get_active_window()
  if not w then
    return
  end
  local g = string.format("%d,%d %dx%d", w.at.x, w.at.y, w.size.x, w.size.y)
  hl.exec_cmd(
    "mkdir -p ~/Pictures && grim -t ppm -g '"
      .. g
      .. "' - | satty --filename - --fullscreen --output-filename ~/Pictures/Screenshot-$(date '+%Y%m%d-%H%M%S').png"
  )
end)

hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q", hl.dsp.exec_cmd("hyprctl activewindow | grep pid | tr -d 'pid:' | xargs kill"))
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mod .. " + M", function()
  local w = hl.get_active_window()
  local m = hl.get_active_monitor()
  if not w or not m then
    return
  end
  if w.fullscreen == 1 then
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized" }))
    return
  end
  local mon_w = m.width / (m.scale or 1)
  hl.dispatch(hl.dsp.layout(w.size.x >= mon_w * 0.9 and "colresize 0.5" or "colresize 1.0"))
end)
hl.bind(mod .. " + T", hl.dsp.window.float())
hl.bind(mod .. " + SHIFT + T", function()
  local ws = hl.get_active_workspace()
  local prev = hl.get_active_window()
  if not ws then
    return
  end
  local wins = hl.get_workspace_windows(ws)
  local any_tiled = false
  for _, w in ipairs(wins) do
    if not w.floating then
      any_tiled = true
      break
    end
  end
  for _, w in ipairs(wins) do
    if w.floating ~= any_tiled then
      hl.dispatch(hl.dsp.focus({ window = w }))
      hl.dispatch(hl.dsp.window.float())
    end
  end
  if prev then
    hl.dispatch(hl.dsp.focus({ window = prev }))
  end
end)
hl.bind(mod .. " + H", hl.dsp.layout("focus l"))
hl.bind(mod .. " + J", hl.dsp.layout("focus d"))
hl.bind(mod .. " + K", hl.dsp.layout("focus u"))
hl.bind(mod .. " + L", hl.dsp.layout("focus r"))
hl.bind(mod .. " + SHIFT + H", function()
  focus_column(1)
end)
hl.bind(mod .. " + SHIFT + L", function()
  focus_column(-1)
end)
hl.bind(mod .. " + up", hl.dsp.layout("focus u"))
hl.bind(mod .. " + down", hl.dsp.layout("focus d"))
hl.bind(mod .. " + CTRL + H", hl.dsp.layout("swapcol l"))
hl.bind(mod .. " + CTRL + L", hl.dsp.layout("swapcol r"))
hl.bind(mod .. " + bracketleft", hl.dsp.layout("consume_or_expel prev"))
hl.bind(mod .. " + bracketright", hl.dsp.layout("consume_or_expel next"))
hl.bind(mod .. " + comma", hl.dsp.layout("consume"))
hl.bind(mod .. " + period", hl.dsp.layout("expel"))
hl.bind(mod .. " + R", hl.dsp.layout("colresize +conf"))
hl.bind(mod .. " + SHIFT + R", hl.dsp.layout("colresize -conf"))
hl.bind(mod .. " + minus", hl.dsp.layout("colresize -0.1"))
hl.bind(mod .. " + equal", hl.dsp.layout("colresize +0.1"))
hl.bind(mod .. " + CTRL + F", hl.dsp.layout("fit expand"))
hl.bind(mod .. " + C", hl.dsp.layout("fit active"))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("CTRL + " .. mod .. " + mouse:272", hl.dsp.window.resize(), { mouse = true })
hl.bind(mod .. " + SHIFT + right", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))
hl.bind(mod .. " + SHIFT + left", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
hl.bind(mod .. " + SHIFT + down", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))
hl.bind(mod .. " + SHIFT + up", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))
hl.bind(mod .. " + G", hl.dsp.group.toggle())
hl.bind(mod .. " + ALT + left", hl.dsp.window.swap({ direction = "l" }))
hl.bind(mod .. " + ALT + right", hl.dsp.window.swap({ direction = "r" }))
hl.bind(mod .. " + ALT + up", hl.dsp.window.swap({ direction = "u" }))
hl.bind(mod .. " + ALT + down", hl.dsp.window.swap({ direction = "d" }))

hl.bind("ALT + Tab", function()
  hl.dispatch(hl.dsp.window.cycle_next())
  hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end, { repeating = true })

for i = 1, 9 do
  hl.bind(mod .. " + " .. tostring(i), function()
    focus_column(i)
  end)
end

for workspace = 1, 10 do
  local key = workspace == 10 and "0" or tostring(workspace)
  local target = tostring(workspace)

  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.focus({ workspace = target }))
  hl.bind(mod .. " + CTRL + " .. key, hl.dsp.window.move({ workspace = target }))
end

hl.bind(mod .. " + U", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mod .. " + I", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mod .. " + CTRL + U", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind(mod .. " + CTRL + I", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind(mod .. " + Tab", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + CTRL + down", hl.dsp.focus({ workspace = "empty" }))

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -q s +10%"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -q s 10%-"), { locked = true, repeating = true })
hl.bind(
  "XF86AudioRaiseVolume",
  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 2%+"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioLowerVolume",
  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"),
  { locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), { locked = true })

hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("loginctl lock-session"), { locked = true })
