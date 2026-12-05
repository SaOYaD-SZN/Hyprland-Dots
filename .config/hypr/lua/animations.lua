-- Animations migrated from UserConfigs/UserDecorAnimations.conf.
-- The old named curves, timings and styles are retained.

if not (hl and hl.curve and hl.animation) then
  print("[Hyprland config] Lua animation API is unavailable; using compositor defaults.")
  return
end

local function curve(name, x1, y1, x2, y2)
  local ok, err = pcall(hl.curve, name, {
    type = "bezier",
    points = { { x1, y1 }, { x2, y2 } },
  })
  if not ok then
    print("[Hyprland config] Could not register curve " .. name .. ": " .. tostring(err))
  end
end

local function animation(leaf, speed, bezier, style)
  local spec = {
    leaf = leaf,
    enabled = true,
    speed = speed,
    bezier = bezier,
  }
  if style then spec.style = style end
  local ok, err = pcall(hl.animation, spec)
  if not ok then
    print("[Hyprland config] Could not register animation " .. leaf .. ": " .. tostring(err))
  end
end

pcall(hl.config, { animations = { enabled = true } })

curve("wind", 0.05, 0.9, 0.1, 1.05)
curve("winIn", 0.1, 1.1, 0.1, 1.1)
curve("winOut", 0.3, -0.3, 0, 1)
curve("liner", 1, 1, 1, 1)
curve("overshot", 0.05, 0.9, 0.1, 1.05)
curve("smoothOut", 0.5, 0, 0.99, 0.99)
curve("smoothIn", 0.5, -0.5, 0.68, 1.5)

animation("windows", 6, "wind", "slide")
animation("windowsIn", 5, "winIn", "slide")
animation("windowsOut", 3, "smoothOut", "slide")
animation("windowsMove", 5, "wind", "slide")
animation("border", 1, "liner")
animation("fade", 3, "smoothOut")
animation("workspaces", 5, "overshot")
animation("workspacesIn", 5, "winIn", "slide")
animation("workspacesOut", 5, "winOut", "slide")
