-- Mobile Skin: the modern interface's look for a small screen, set through ui.skin while the mod is loaded.
-- Unloading the mod gives the client's own look back.
local look = require("lib.look")

-- The client must have the skin calls this look is made of (ui.skin.style, ui.skin.metric).
local function supported()
  return ui.skin and ui.skin.style and ui.skin.metric
end

local function apply()
  ui.skin.reset()
  ui.skin.style("borders", "hairline")
  ui.skin.style("rows", "hairline")
  ui.skin.style("tabs", "underline")
  for name, colour in pairs(look.colours) do ui.skin.colour(name, colour) end
  local fill = look.fill(settings.get("opacity"))
  for _, frame in ipairs(look.frames) do ui.skin.frame(frame, { top = fill, bottom = fill }) end
  ui.skin.frame("window_tooltip", { top = look.tooltip, bottom = look.tooltip })
  for name, value in pairs(look.metrics(settings.get("text_size"))) do ui.skin.metric(name, value) end
  for name, sprite in pairs(look.sprites) do ui.skin.sprite(name, sprite) end
  -- Your own row: hidden unless the setting asks for it.
  ui.native.hide("party_self", not settings.get("own_row"))
end

if supported() then
  apply()
  events.on("settings_changed", apply)
else
  log.warn("Mobile Skin needs a client with ui.skin.style and ui.skin.metric; this one has neither, so nothing is changed.")
end
