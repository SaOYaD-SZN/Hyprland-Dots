-- Environment variables migrated from UserConfigs/ENVariables.conf.
-- Keep this list close to the old file so future edits remain straightforward.

local variables = {
  { "EDITOR", "nvim" },
  { "CLUTTER_BACKEND", "wayland" },
  { "GDK_BACKEND", "wayland,x11" },
  { "QT_AUTO_SCREEN_SCALE_FACTOR", "1" },
  { "QT_QPA_PLATFORM", "wayland;xcb" },
  -- The old file set qt5ct and then qt6ct; preserve the final effective value.
  { "QT_QPA_PLATFORMTHEME", "qt6ct" },
  { "QT_SCALE_FACTOR", "1" },
  { "QT_WAYLAND_DISABLE_WINDOWDECORATION", "1" },
  { "XDG_CURRENT_DESKTOP", "Hyprland" },
  { "XDG_SESSION_DESKTOP", "Hyprland" },
  { "XDG_SESSION_TYPE", "wayland" },
  { "GDK_SCALE", "1" },
  { "MOZ_ENABLE_WAYLAND", "1" },
  { "ELECTRON_OZONE_PLATFORM_HINT", "auto" },
}

for _, pair in ipairs(variables) do
  local ok, err = pcall(hl.env, pair[1], pair[2])
  if not ok then
    print("[Hyprland config] Could not set " .. pair[1] .. ": " .. tostring(err))
  end
end
