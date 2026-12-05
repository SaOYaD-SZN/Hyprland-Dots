-- Startup apps migrated from UserConfigs/Startup_Apps.conf and Settings.conf.
-- Existing scripts and services are intentionally kept unchanged.

local started = false

local commands = {
  "$HOME/.config/hypr/initial-boot.sh",
  "swww-daemon --format xrgb",
  "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
  "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
  "$HOME/.config/hypr/scripts/Polkit.sh",
  "waybar",
  "nm-applet --indicator",
  "swaync",
  "ags",
  "wl-paste --type text --watch cliphist store",
  "wl-paste --type image --watch cliphist store",
  "hypridle",
  "pypr",
}

local function run_startup()
  if started then return end
  started = true

  for _, command in ipairs(commands) do
    local ok, err = pcall(hl.exec_cmd, command)
    if not ok then
      print("[Hyprland config] Startup command failed (" .. command .. "): " .. tostring(err))
    end
  end
end

if hl and hl.on then
  hl.on("hyprland.start", run_startup)
else
  run_startup()
end
