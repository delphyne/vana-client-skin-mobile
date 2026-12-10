-- Mobile Skin: the modern interface's sizes and layout for a small touch screen, set through ui.skin while the mod
-- is loaded: text sizes, a finger's rows and spacing, where the panels stand, and the screen's rounded corners
-- kept clear. It sets no look (another skin's, or the client's own). Unloading it gives the client's sizes and
-- layout back.
local look = require("lib.look")

-- The client must have the skin calls this is made of.
local function supported()
  return ui.skin and ui.skin.style and ui.skin.metric and ui.skin.place and ui.skin.panel and ui.skin.list
end

local function apply()
  ui.skin.reset()
  local known = ui.skin.list()
  for name, value in pairs(look.metrics(settings.get("text_size"))) do
    if known.metrics[name] then ui.skin.metric(name, value) end
  end
  for what, name in pairs(look.styles) do
    if known.styles[what] then ui.skin.style(what, name) end
  end
  for panel, place in pairs(look.places) do ui.skin.place(panel, place) end
  -- Your own row is in the party list only if the setting asks for it (the strip has your HP, MP and TP).
  for panel, props in pairs(look.panels(settings.get("own_row"))) do
    if known.panels[panel] then ui.skin.panel(panel, props) end
  end
end

if supported() then
  apply()
  events.on("settings_changed", apply)
else
  log.warn("Mobile Skin needs a client with ui.skin.panel and ui.skin.place; this one has neither, so nothing is changed.")
end
