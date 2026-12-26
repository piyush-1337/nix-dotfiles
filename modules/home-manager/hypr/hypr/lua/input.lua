hl.config({
  input = {
    kb_layout = "us",
    numlock_by_default = true,
    mouse_refocus = false,
    follow_mouse = 1,
    sensitivity = 1.0,
    touchpad = {
      tap_to_click = true,
      natural_scroll = true,
      scroll_factor = 0.5,
    },
  },
})

hl.gesture({ fingers = 3, direction = "horizontal", scale = 0.5, action = "scroll_move" })
hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })
