-- Default monitor rule migrated from UserConfigs/Monitors.conf.
-- Preferred mode and the original 1.25 scale are preserved.

local ok, err = pcall(hl.monitor, {
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "1.25",
})
if not ok then
  print("[Hyprland config] Default monitor rule could not be applied: " .. tostring(err))
end
