-- Replace the deprecated dwindle.special_scale_factor = 0.8 setting.
-- This keeps the default special workspace visually inset on modern Hyprland.
if hl.workspace_rule then
  local ok, err = pcall(hl.workspace_rule, {
    workspace = "special:special",
    gaps_in = 8,
    gaps_out = 80,
  })
  if not ok then
    print("[Hyprland config] Special workspace rule could not be applied: " .. tostring(err))
  end
end
