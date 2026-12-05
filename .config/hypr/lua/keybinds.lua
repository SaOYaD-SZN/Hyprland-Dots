-- Translate the existing Hyprland keybind .conf files into the current Lua API.
-- This keeps the existing key combos and script calls while removing dependency
-- on Hyprland's retired hyprlang config parser.

local configHome = os.getenv("XDG_CONFIG_HOME") or ((os.getenv("HOME") or "") .. "/.config")
local hyprDir = configHome .. "/hypr"
local helper = dofile(hyprDir .. "/lua/keybind_helper.lua")

local function trim(value)
  return (value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function split_csv(value)
  local fields = {}
  for part in (value .. ","):gmatch("(.-),") do
    fields[#fields + 1] = trim(part)
  end
  return fields
end

local function expand_variables(value)
  value = value:gsub("%$mainMod", "SUPER")
  value = value:gsub("%$scriptsDir", "$HOME/.config/hypr/scripts")
  value = value:gsub("%$UserScripts", "$HOME/.config/hypr/UserScripts")
  value = value:gsub("%$term", "kitty")
  value = value:gsub("%$files", "thunar")
  return value
end

local function dispatcher(action, args)
  if action == "workspaceopt" and args == "allfloat" then
    local dsp = hl.dsp or hl
    if dsp and dsp.exec_raw then
      local ok, result = pcall(dsp.exec_raw, "workspaceopt allfloat")
      if ok and result then return result end
    end
  end

  if action == "exec" then
    -- This legacy bind is represented by a first-party Lua layout dispatcher
    -- now; keep the exact SUPER+M shortcut and its 0.3 split ratio.
    if args:find("hyprctl dispatch splitratio 0.3", 1, true) and hl.dsp and hl.dsp.layout then
      local ok, result = pcall(hl.dsp.layout, "splitratio 0.3")
      if ok and result then return result end
    end
    return helper.exec_cmd(args)
  end

  return helper.dispatch(action, args)
end

local function load_bind_file(relativePath)
  local path = hyprDir .. "/" .. relativePath
  local file = io.open(path, "r")
  if not file then
    print("[Hyprland config] Bind file not found, skipped: " .. path)
    return 0
  end

  local count = 0
  for line in file:lines() do
    -- Remove trailing comments from the old config syntax.
    line = line:gsub("%s+#.*$", "")
    local kind, payload = line:match("^%s*(bind%w*)%s*=%s*(.-)%s*$")
    if kind and payload then
      local fields = split_csv(payload)
      if #fields >= 3 then
        local mods = expand_variables(fields[1])
        local key = expand_variables(fields[2])
        local action = trim(fields[3])
        local args = expand_variables(table.concat(fields, ",", 4))
        local opts = {}

        if kind == "bindl" or kind == "bindel" then
          opts.locked = true
        end
        if kind == "binde" or kind == "bindel" then
          opts.repeating = true
        end
        if kind == "bindn" then
          opts.non_consuming = true
        end

        local fn = dispatcher(action, args)
        if fn then
          local ok, err = pcall(helper.bind, mods, key, fn, next(opts) and opts or nil)
          if ok then
            count = count + 1
          else
            print("[Hyprland config] Could not register " .. mods .. " + " .. key .. ": " .. tostring(err))
          end
        else
          print("[Hyprland config] Skipped unsupported keybind: " .. mods .. " + " .. key .. " (" .. action .. ")")
        end
      end
    end
  end

  file:close()
  return count
end

local total = 0
total = total + load_bind_file("configs/Keybinds.conf")
total = total + load_bind_file("UserConfigs/UserKeybinds.conf")
total = total + load_bind_file("UserConfigs/Laptops.conf")
print("[Hyprland config] Loaded " .. total .. " keybinds from the existing .conf files.")
