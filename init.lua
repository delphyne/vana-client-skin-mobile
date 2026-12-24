-- Mobile Skin: the modern interface's sizes and layout for a small touch screen, set through ui.skin while the mod
-- is loaded: text sizes, a finger's rows and spacing, where the panels stand, and the screen's rounded corners
-- kept clear. It sets no look (another skin's, or the client's own). Unloading it gives the client's sizes and
-- layout back.
local look = require("lib.look")

-- The client must have the skin calls this is made of.
local function supported()
  return ui.skin and ui.skin.style and ui.skin.metric and ui.skin.place and ui.skin.panel and ui.skin.list
end

-- Whether a controller plays (input.pad): the macro bar is for hands without one.
local function controller()
  return input and input.pad and input.pad().connected and true or false
end

-- The macro bar by its settings: always, never, or only while no controller plays; on a sideways screen only if
-- that is asked for too.
local function bar_shown(pad, wide)
  if wide and not settings.get("macro_bar_wide") then return false end
  local when = settings.get("macro_bar")
  if when == "Always" then return true end
  if when == "Never" then return false end
  return not pad
end

-- What the client runs on: computer, phone or tablet; nil from a client that does not say.
local device = client and client.platform and client.platform().device

-- The controller and the sideways screen's width (nil upright) as they were when the panels were last set.
local pad_was, wide_was = false, nil

-- The width in points of a screen held sideways, nil for an upright one. A client whose chat window has no width to
-- set has the upright layout both ways: the party list would stand on the chat window.
local function wide()
  if not (hud and hud.screen and ui.skin.list().panels.chat) then return nil end
  return look.wide(hud.screen())
end

local function apply()
  pad_was, wide_was = controller(), wide()
  ui.skin.reset()
  -- On another kind of device the mod stays on and sets nothing: the list of mods switched on is shared by every
  -- machine that syncs its settings.
  if not look.used(settings.get("use_on"), device) then return end
  local known = ui.skin.list()
  for name, value in pairs(look.metrics(settings.get("text_size"))) do
    if known.metrics[name] then ui.skin.metric(name, value) end
  end
  for what, name in pairs(look.styles) do
    if known.styles[what] then ui.skin.style(what, name) end
  end
  for panel, place in pairs(wide_was and look.wide_places or look.places) do
    -- A client that cannot place the vitals strip keeps it under the macro bar.
    if not pcall(ui.skin.place, panel, place) then log.warn("Mobile Skin: this client cannot place " .. panel) end
  end
  -- Your own row is in the party list only if the setting asks for it (the strip has your HP, MP and TP).
  local rows = look.rows(settings.get(wide_was and "menu_rows_wide" or "menu_rows"), wide_was)
  local panels = look.panels(settings.get("own_row"), bar_shown(pad_was, wide_was),
    look.suggestions(settings.get("suggestions")), rows)
  if wide_was then
    -- A button to bring the bar up and hide it again, which only the iOS build has.
    panels["macro bar"].button = settings.get("macro_bar") ~= "Never"
    panels.target.width = panels.party.width
    panels.chat = { width = look.chat_width(), lines = look.chat_lines }
    for prop, value in pairs(look.wide_menu(wide_was)) do panels.combat[prop] = value end
  end
  if settings.get("lock") then
    for _, panel in ipairs(look.locks) do
      panels[panel] = panels[panel] or {}
      panels[panel].locked = true
    end
    -- Across the whole screen the battle menu has nowhere to be dragged to, and a place saved for the narrow one would
    -- put it off the side. Upright it can still be moved.
    if wide_was then panels.combat.locked = true end
  end
  for panel, props in pairs(panels) do
    -- A property this client does not have is left out (an older client has no macro bar `shown`).
    local has = known.panels[panel]
    if has then
      local set = {}
      for prop, value in pairs(props) do
        -- A number is cut to what this client takes (an older one's battle menu is 600 wide at most).
        if type(value) == "number" and has[prop] and has[prop].max then value = math.min(value, has[prop].max) end
        if has[prop] then set[prop] = value end
      end
      ui.skin.panel(panel, set)
    end
  end
end

if supported() then
  apply()
  events.on("settings_changed", apply)
  -- Nothing tells a mod that a controller came or went or that the screen was turned or folded, so look once a
  -- second and set everything again when one has.
  if timer and timer.every then
    timer.every(1, function()
      if controller() ~= pad_was or wide() ~= wide_was then apply() end
    end)
  end
else
  log.warn("Mobile Skin needs a client with ui.skin.panel and ui.skin.place; this one has neither, so nothing is changed.")
end
