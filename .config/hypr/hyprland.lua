-- Hyprland 0.57+ Lua configuration entrypoint.
-- Existing .conf files are intentionally retained and read as compatibility
-- data by the modules below, so your setup does not need a wholesale rewrite.

local configHome = os.getenv("XDG_CONFIG_HOME") or ((os.getenv("HOME") or "") .. "/.config")
local hyprDir = configHome .. "/hypr"

local function load_module(name)
  local path = hyprDir .. "/lua/" .. name .. ".lua"
  local ok, err = pcall(dofile, path)
  if not ok then
    error("Hyprland config module failed (" .. name .. "): " .. tostring(err))
  end
end

load_module("env")
load_module("settings")
load_module("animations")
load_module("monitors")
load_module("workspaces")
load_module("window_rules")
load_module("keybinds")
load_module("startup")
