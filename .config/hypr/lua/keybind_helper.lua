-- ==================================================
--  KoolDots (2026)
--  Project URL: https://github.com/LinuxBeginnings
--  License: GNU GPLv3
--  SPDX-License-Identifier: GPL-3.0-or-later
-- ==================================================

-- System defaults migrated from configs/Keybinds.conf (auto-generated).
-- Add keybinds with bind("MODS", "KEY", fn, opts).
-- Example:
-- bind("SUPER", "Z", exec_cmd("thunar"), { description = "Open file manager" })

local dsp = hl.dsp or hl
local function resolve_cmd(cmd)
  local defaults = rawget(_G, "KOOLDOTS_DEFAULTS") or {}
  local resolved_term = defaults.term or os.getenv("TERMINAL") or "kitty"
  local resolved_files = defaults.files or "thunar"
  local resolved_edit = defaults.edit or os.getenv("EDITOR") or "nano"
  local resolved_visual = defaults.visual or os.getenv("VISUAL") or ""
  cmd = tostring(cmd)
  cmd = cmd:gsub("%$term", resolved_term)
  cmd = cmd:gsub("%$files", resolved_files)
  cmd = cmd:gsub("%$edit", resolved_edit)
  cmd = cmd:gsub("%$visual", resolved_visual)
  return cmd
end

local function exec_cmd(cmd)
  local resolved = resolve_cmd(cmd)
  if dsp and dsp.exec_cmd then
    return dsp.exec_cmd(resolved)
  end
  return function()
    hl.exec_cmd(resolved)
  end
end

local function shell_quote(value)
  return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

-- Legacy dispatcher names no longer exist. `hyprctl dispatch` is a shorthand
-- for `hl.dispatch(...)`, so handing it "workspace 2" makes it evaluate
-- `hl.dispatch(workspace 2)` - a Lua parse error - and the bind silently does
-- nothing. There is therefore no generic translation from a legacy dispatcher
-- string, and this fallback can only report the miss. Add an hl.dsp.* handler
-- above instead of relying on it. The warning is printed once per name, at
-- config load, so an unhandled dispatcher is visible rather than silent.
local warned_dispatchers = {}
local function raw_dispatch_cmd(command)
  local text = tostring(command)
  local name = text:match("^(%S+)") or text
  if not warned_dispatchers[name] then
    warned_dispatchers[name] = true
    print("[WARN] keybinds: no Lua dispatcher for '" .. name
      .. "'; the bind will do nothing. Add an hl.dsp.* handler in system_keybinds.lua.")
  end
  if dsp and dsp.no_op then
    return dsp.no_op()
  end
  return function() end
end

local function trim(value)
  return (value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function normalize_mods(mods)
  mods = trim(mods)
  if mods == "" then
    return ""
  end
  local known = {
    super = "SUPER",
    super_l = "SUPER_L",
    super_r = "SUPER_R",
    shift = "SHIFT",
    shift_l = "SHIFT_L",
    shift_r = "SHIFT_R",
    ctrl = "CTRL",
    control = "CTRL",
    ctrl_l = "CTRL_L",
    ctrl_r = "CTRL_R",
    control_l = "CTRL_L",
    control_r = "CTRL_R",
    alt = "ALT",
    alt_l = "ALT_L",
    alt_r = "ALT_R",
    meta = "META",
    meta_l = "META_L",
    meta_r = "META_R",
    mod2 = "MOD2",
    mod3 = "MOD3",
    mod5 = "MOD5",
  }
  local parts = {}
  for token in mods:gmatch("%S+") do
    parts[#parts + 1] = known[token:lower()] or token
  end
  return table.concat(parts, " ")
end

local function chord(mods, key)
  mods = normalize_mods(mods):gsub("%s+", " + ")
  key = trim(key)
  if mods == "" then
    return key
  end
  return mods .. " + " .. key
end

local function key_variants(key, mods)
  key = trim(key):gsub("^xf86", "XF86")
  local key_aliases = {
    XF86AudioPlayPause = "XF86AudioPlay",
    XF86audiolowervolume = "XF86AudioLowerVolume",
    XF86audiomute = "XF86AudioMute",
    XF86audioraisevolume = "XF86AudioRaiseVolume",
    XF86audiostop = "XF86AudioStop",
  }
  key = key_aliases[key] or key
  local shifted_number_keys = {
    ["code:10"] = "exclam",
    ["code:11"] = "at",
    ["code:12"] = "numbersign",
    ["code:13"] = "dollar",
    ["code:14"] = "percent",
    ["code:15"] = "asciicircum",
    ["code:16"] = "ampersand",
    ["code:17"] = "asterisk",
    ["code:18"] = "parenleft",
    ["code:19"] = "parenright",
  }
  local number_keys = {
    ["code:10"] = "1",
    ["code:11"] = "2",
    ["code:12"] = "3",
    ["code:13"] = "4",
    ["code:14"] = "5",
    ["code:15"] = "6",
    ["code:16"] = "7",
    ["code:17"] = "8",
    ["code:18"] = "9",
    ["code:19"] = "0",
  }
  if mods:upper():match("SHIFT") and shifted_number_keys[key] then
    local number_key = number_keys[key]
    if number_key then
      return { shifted_number_keys[key], number_key }
    end
    return { shifted_number_keys[key] }
  end
  if number_keys[key] then
    return { number_keys[key] }
  end
  return { key }
end

local function workspace_value(value)
  value = trim(value)
  return tonumber(value) or value
end

local function direction(value)
  local directions = {
    l = "left",
    r = "right",
    u = "up",
    d = "down",
    left = "left",
    right = "right",
    up = "up",
    down = "down",
  }
  return directions[trim(value)] or trim(value)
end

local function dispatch(name, args)
  local window_api = (dsp and dsp.window) or hl.window or {}
  name = trim(name)
  args = trim(args)
  if name == "exec" then
    return exec_cmd(args)
  end
  if name == "killactive" and window_api.close then
    return function()
      hl.dispatch(window_api.close())
    end
  end
  if name == "fullscreen" and window_api.fullscreen then
    if args == "1" then
      return function()
        hl.dispatch(window_api.fullscreen({ mode = "maximized" }))
      end
    end
    return function()
      hl.dispatch(window_api.fullscreen({ mode = "fullscreen" }))
    end
  end
  if name == "movefocus" and dsp and dsp.focus then
    return function()
      local ok, dispatcher = pcall(dsp.focus, { direction = direction(args) })
      if ok and dispatcher then
        hl.dispatch(dispatcher)
      end
    end
  end
  if name == "cyclenext" then
    -- Keep the original cycle-window shortcut working without importing
    -- the newer dotfiles' window-action subsystem.
    local previous = args == "prev" or args == "b"
    if dsp and dsp.exec_raw then
      return dsp.exec_raw(previous and "cyclenext prev" or "cyclenext")
    end
    return raw_dispatch_cmd(previous and "cyclenext prev" or "cyclenext")
  end
  if name == "swapwindow" then
    local swap_direction = trim(args)
    if swap_direction == "" or not window_api.swap then
      return nil
    end
    -- Native dispatcher: a no-op when there is no window in that direction,
    -- which is why the old LuaSwapWindow.sh guard script is gone.
    return window_api.swap({ direction = direction(swap_direction) })
  end
  if name == "workspace" and dsp and dsp.focus then
    return function()
      hl.dispatch(dsp.focus({ workspace = workspace_value(args) }))
    end
  end
  if name == "movetoworkspace" then
    if args == "special" or args:match("^special:") then
      return function()
        local win = hl.get_active_window and hl.get_active_window()
        local ws = win and win.workspace
        if ws and (ws.special == true or (type(ws.name) == "string" and ws.name:match("^special"))) then
          local mon = hl.get_active_monitor and hl.get_active_monitor()
          local active_ws = hl.get_active_workspace and hl.get_active_workspace(mon and mon.id)
          local target_id = (active_ws and not active_ws.special and active_ws.id) or "+0"
          if window_api.move then
            hl.dispatch(window_api.move({ workspace = target_id }))
          else
            hl.dispatch(dsp.exec_raw("movetoworkspace " .. tostring(target_id)))
          end
          return
        end
        if window_api.move then
          hl.dispatch(window_api.move({ workspace = workspace_value(args) }))
        else
          hl.dispatch(dsp.exec_raw("movetoworkspace " .. args))
        end
      end
    end
    if window_api.move then
      return function()
        hl.dispatch(window_api.move({ workspace = workspace_value(args) }))
      end
    end
    return raw_dispatch_cmd("movetoworkspace " .. args)
  end
  if name == "movetoworkspacesilent" and window_api.move then
    return function()
      hl.dispatch(window_api.move({ workspace = workspace_value(args), follow = false }))
    end
  end
  if name == "togglespecialworkspace" then
    local workspace_api = (dsp and dsp.workspace) or {}
    if workspace_api.toggle_special then
      return function()
        local ok, dispatcher = pcall(workspace_api.toggle_special, args ~= "" and { name = args } or nil)
        if ok and dispatcher then
          hl.dispatch(dispatcher)
        end
      end
    end
    if args ~= "" then
      return raw_dispatch_cmd("togglespecialworkspace " .. args)
    end
    return raw_dispatch_cmd("togglespecialworkspace")
  end
  if name == "togglefloating" and window_api.float then
    return function()
      hl.dispatch(window_api.float({ action = "toggle" }))
    end
  end
  if name == "togglegroup" then
    return function()
      local group_api = (dsp and dsp.group) or (hl and hl.dsp and hl.dsp.group) or {}
      if group_api and group_api.toggle then
        local ok, dispatcher = pcall(group_api.toggle)
        if ok and dispatcher then
          hl.dispatch(dispatcher)
          return
        end
      end
      if dsp and dsp.exec_raw then
        pcall(hl.dispatch, dsp.exec_raw("togglegroup"))
      end
    end
  end
  if name == "changegroupactive" then
    local group_api = (dsp and dsp.group) or (hl and hl.dsp and hl.dsp.group) or {}
    if group_api and group_api.next and group_api.prev then
      if args == "b" or args == "prev" or args == "-1" then
        return function()
          hl.dispatch(group_api.prev())
        end
      end
      return function()
        hl.dispatch(group_api.next())
      end
    end
  end
  if name == "pseudo" and window_api.pseudo then
    return function()
      hl.dispatch(window_api.pseudo())
    end
  end
  if (name == "layoutmsg" or name == "layout") and dsp and dsp.layout then
    return function()
      local ok, dispatcher = pcall(dsp.layout, args)
      if ok and dispatcher then
        hl.dispatch(dispatcher)
      end
    end
  end
  if name == "togglesplit" and dsp and dsp.layout then
    return function()
      local ok, dispatcher = pcall(dsp.layout, "togglesplit")
      if ok and dispatcher then
        hl.dispatch(dispatcher)
      end
    end
  end
  if name == "resizewindow" and window_api.resize then
    return function()
      hl.dispatch(window_api.resize())
    end
  end
  if name == "resizeactive" and window_api.resize then
    local x, y = args:match("^(%-?%d+)%s+(%-?%d+)$")
    if x and y then
      return function()
        hl.dispatch(window_api.resize({ x = tonumber(x) or 0, y = tonumber(y) or 0, relative = true }))
      end
    end
  end
  if name == "movewindow" then
    if args == "" and window_api.drag then
      return function()
        hl.dispatch(window_api.drag())
      end
    end
    if args ~= "" and window_api.move then
      return function()
        local ok, dispatcher = pcall(window_api.move, { direction = direction(args) })
        if ok and dispatcher then
          hl.dispatch(dispatcher)
        end
      end
    end
    if args ~= "" then
      return raw_dispatch_cmd("movewindow " .. args)
    end
    return raw_dispatch_cmd("movewindow")
  end
  if name == "bringactivetotop" and window_api.bring_to_top then
    return window_api.bring_to_top()
  end
  if name == "moveintogroup" and window_api.move then
    return window_api.move({ into_group = direction(args) })
  end
  if name == "moveoutofgroup" and window_api.move then
    if args == "" then
      return window_api.move({ out_of_group = true })
    end
    return window_api.move({ out_of_group = direction(args) })
  end
  if name == "movecurrentworkspacetomonitor" then
    local workspace_api = (dsp and dsp.workspace) or {}
    if workspace_api.move then
      return workspace_api.move({ monitor = direction(args) })
    end
  end
  if args ~= "" then
    return raw_dispatch_cmd(name .. " " .. args)
  end
  return raw_dispatch_cmd(name)
end

-- In-process replacements for scripts/LayoutKeybindDispatch.sh and
-- scripts/LuaCycleWindow.sh. They resolve KOOLDOTS_WINDOW_ACTIONS at keypress
-- time so load order does not matter. See lua/window_actions.lua.
local function layout_cycle(direction)
  local actions = rawget(_G, "KOOLDOTS_WINDOW_ACTIONS")
  if actions and actions.layout_cycle then
    actions.layout_cycle(direction)
  end
end

local function layout_focus(direction)
  local actions = rawget(_G, "KOOLDOTS_WINDOW_ACTIONS")
  if actions and actions.layout_focus then
    actions.layout_focus(direction)
  end
end

local function bind(mods, key, fn, opts)
  local seen = {}
  for _, key_variant in ipairs(key_variants(key, mods)) do
    local key_chord = chord(mods, key_variant)
    if not seen[key_chord] then
      seen[key_chord] = true
      if opts then
        hl.bind(key_chord, fn, opts)
      else
        hl.bind(key_chord, fn)
      end
    end
  end
end

local function unbind(mods, key)
  if hl.unbind then
    local seen = {}
    for _, key_variant in ipairs(key_variants(key, mods)) do
      local key_chord = chord(mods, key_variant)
      if not seen[key_chord] then
        seen[key_chord] = true
        local ok = pcall(hl.unbind, mods, key_variant)
        if not ok then
          pcall(hl.unbind, key_chord)
        end
      end
    end
  end
end


return {
  exec_cmd = exec_cmd,
  dispatch = dispatch,
  bind = bind,
  unbind = unbind,
}
