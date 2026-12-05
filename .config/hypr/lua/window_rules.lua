-- Translate existing UserConfigs/WindowRules.conf into Hyprland's Lua window-rule API.
-- Rule matching and actions stay in the old file so the user's app preferences
-- remain editable in one familiar place.

local configHome = os.getenv("XDG_CONFIG_HOME") or ((os.getenv("HOME") or "") .. "/.config")
local path = configHome .. "/hypr/UserConfigs/WindowRules.conf"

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

local function parse_match(tokens)
  local match = {}
  for _, token in ipairs(tokens) do
    token = trim(token)
    local key, value = token:match("^([%w_]+)%s*:%s*(.-)%s*$")
    if key and value then
      if key == "class" or key == "title" or key == "initial_class"
        or key == "initial_title" or key == "tag" or key == "xdg_tag" then
        match[key] = value
      elseif key == "fullscreen" or key == "floating" then
        match[key] = value == "1" or value == "true"
      end
    elseif token ~= "" then
      -- The original v1 windowrule syntax used a bare class regex.
      match.class = token
    end
  end
  return match
end

local function parse_action(action)
  local name, args = action:match("^(%S+)%s*(.-)%s*$")
  if not name then return nil end

  if name == "center" then return { center = true } end
  if name == "float" then return { float = true } end
  if name == "pin" then return { pin = true } end
  if name == "keepaspectratio" then return { keep_aspect_ratio = true } end
  if name == "idleinhibit" then return { idle_inhibit = args } end
  if name == "move" then return { move = args } end
  if name == "size" then return { size = args } end
  if name == "opacity" then return { opacity = args } end
  if name == "workspace" then
    -- Hyprland's Lua window-rule schema uses the workspace target directly.
    -- The old "silent" modifier is no longer a separate action property.
    args = args:gsub("%s+silent%s*$", "")
    return { workspace = args }
  end
  return nil
end

local file = io.open(path, "r")
if not file then
  print("[Hyprland config] Window rules file not found: " .. path)
  return
end

local loaded = 0
local lineNumber = 0
for line in file:lines() do
  lineNumber = lineNumber + 1
  line = line:gsub("%s+#.*$", "")
  local directive, payload = line:match("^%s*(windowrulev?2?)%s*=%s*(.-)%s*$")
  if directive and payload then
    local fields = split_csv(payload)
    local actions = parse_action(fields[1] or "")
    local matchTokens = {}
    for index = 2, #fields do
      matchTokens[#matchTokens + 1] = fields[index]
    end
    local match = parse_match(matchTokens)

    if actions and next(match) then
      local rule = {
        name = "legacy-window-rule-" .. tostring(lineNumber),
        match = match,
      }
      for key, value in pairs(actions) do
        rule[key] = value
      end

      local ok, err = pcall(hl.window_rule, rule)
      if ok then
        loaded = loaded + 1
      else
        print("[Hyprland config] Window rule on line " .. lineNumber .. " was rejected: " .. tostring(err))
      end
    else
      print("[Hyprland config] Could not translate window rule on line " .. lineNumber .. ".")
    end
  end
end

file:close()
print("[Hyprland config] Loaded " .. loaded .. " window rules from WindowRules.conf.")
