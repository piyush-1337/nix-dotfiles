local theme = require("lua.theme")

hl.config({
  general = {
    gaps_in = 3,
    gaps_out = { top = 5, bottom = 5, left = 3, right = 3 },
    border_size = 0,
    layout = "scrolling",
    resize_on_border = true,
    col = {
      active_border = theme.surface,
      inactive_border = theme.color8,
    },
  },

  decoration = {
    rounding = 16,
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    fullscreen_opacity = 1.0,
    blur = {
      enabled = true,
      size = 4,
      passes = 3,
      new_optimizations = true,
      ignore_opacity = true,
      xray = true,
      noise = 0,
      special = false,
    },
    shadow = {
      enabled = false,
      range = 10,
      render_power = 3,
      color = "0x66000000",
    },
  },

  dwindle = {
    preserve_split = true,
  },

  master = {
    new_status = "master",
  },

  scrolling = {
    fullscreen_on_one_column = true,
    column_width = 0.5,
    focus_fit_method = 1,
    follow_focus = 1,
    follow_min_visible = 0.4,
    explicit_column_widths = "0.333, 0.5, 0.667, 1.0",
    direction = "right",
    wrap_focus = false,
    wrap_swapcol = false,
  },

  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
  },
})

hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("liner", { type = "bezier", points = { { 1.0, 1.0 }, { 1.0, 1.0 } } })
hl.curve("smooth_spring", { type = "spring", mass = 1, stiffness = 300, dampening = 34 })

hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "overshot", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, spring = "smooth_spring", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "liner" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "liner", style = "loop" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, spring = "smooth_spring", style = "slidevert" })
