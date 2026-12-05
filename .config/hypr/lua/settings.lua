-- Settings migrated from UserConfigs/UserSettings.conf.
-- Deprecated options were omitted; the original .conf file remains untouched.

local configHome = os.getenv("XDG_CONFIG_HOME") or ((os.getenv("HOME") or "") .. "/.config")
local wallustPath = configHome .. "/hypr/wallust/wallust-hyprland.conf"
local colors = {}

local wallust = io.open(wallustPath, "r")
if wallust then
  for line in wallust:lines() do
    local name, value = line:match("^%s*%$([%w_]+)%s*=%s*(.-)%s*$")
    if name and value and value ~= "" then
      colors[name:lower()] = value
    end
  end
  wallust:close()
end

local activeBorder = colors.color12 or "rgb(9e6bff)"
local inactiveBorder = colors.background or "rgb(282737)"
local groupBorder = colors.color15 or activeBorder
local groupFill = colors.color0 or "rgb(171321)"

local function apply(section)
  local ok, err = pcall(hl.config, section)
  if not ok then
    print("[Hyprland config] A setting was rejected: " .. tostring(err))
  end
end

apply({
  dwindle = {
    preserve_split = true,
  },
  master = {
    new_status = "master",
    new_on_top = true,
    mfact = 0.5,
  },
})

apply({
  general = {
    border_size = 2,
    gaps_in = 6,
    gaps_out = 8,
    resize_on_border = true,
    layout = "dwindle",
    col = {
      active_border = activeBorder,
      inactive_border = inactiveBorder,
    },
  },
})

apply({
  input = {
    kb_layout = "us",
    kb_variant = "",
    kb_model = "",
    kb_options = "",
    kb_rules = "",
    repeat_rate = 50,
    repeat_delay = 300,
    sensitivity = 0,
    numlock_by_default = true,
    left_handed = false,
    follow_mouse = 1,
    float_switch_override_focus = false,
    touchpad = {
      disable_while_typing = true,
      natural_scroll = true,
      clickfinger_behavior = false,
      middle_button_emulation = true,
      tap_to_click = true,
      drag_lock = false,
    },
    touchdevice = {
      enabled = true,
    },
    tablet = {
      transform = 0,
      left_handed = 0,
    },
  },
})

apply({
  gestures = {
    workspace_swipe_distance = 500,
    workspace_swipe_invert = true,
    workspace_swipe_min_speed_to_force = 30,
    workspace_swipe_cancel_ratio = 0.5,
    workspace_swipe_create_new = true,
    workspace_swipe_forever = true,
  },
})

if hl.gesture then
  local ok, err = pcall(hl.gesture, {
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
  })
  if not ok then
    print("[Hyprland config] Workspace swipe gesture could not be registered: " .. tostring(err))
  end
end

apply({
  group = {
    col = {
      border_active = groupBorder,
    },
    groupbar = {
      col = {
        active = groupFill,
      },
    },
  },
})

apply({
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    mouse_move_enables_dpms = true,
    enable_swallow = true,
    swallow_regex = "^(kitty)$",
    focus_on_activate = false,
    initial_workspace_tracking = 0,
    middle_click_paste = false,
  },
})

apply({
  binds = {
    workspace_back_and_forth = true,
    allow_workspace_cycles = true,
    pass_mouse_when_bound = false,
  },
})

apply({
  xwayland = {
    enabled = true,
    force_zero_scaling = true,
  },
})

apply({
  render = {
    direct_scanout = false,
  },
})

apply({
  cursor = {
    no_hardware_cursors = false,
    enable_hyprcursor = true,
    warp_on_change_workspace = 1,
    no_warps = true,
  },
})

apply({
  decoration = {
    rounding = 10,
    active_opacity = 1.0,
    inactive_opacity = 0.9,
    fullscreen_opacity = 1.0,
    dim_inactive = true,
    dim_strength = 0.1,
    dim_special = 0.8,
    shadow = {
      enabled = true,
      range = 6,
      render_power = 1,
      color = colors.color12 or activeBorder,
      color_inactive = colors.color2 or inactiveBorder,
    },
    blur = {
      enabled = true,
      size = 6,
      passes = 2,
      ignore_opacity = true,
      xray = false,
      special = true,
      popups = true,
    },
  },
})
