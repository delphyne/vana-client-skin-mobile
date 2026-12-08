-- The skin's look as plain data: no client API here, so the tests read it under plain Lua.
--
-- The numbers are the design board's ("vana-client phone UI (iPhone Duo)"): flat navy plates with a thin bronze
-- line and corners of 6, parchment text at 15 points, small print at 13 and titles at 17, and pill bars.
local look = {}

-- Palette colours by the client's names (ui.skin.list().colours).
look.colours = {
  text = { 236, 231, 218 },
  muted = { 174, 186, 196 },
  gold = { 228, 192, 119 },
  bronze = { 184, 139, 73 },
  focus = { 121, 184, 236 },
  surface = { 20, 33, 44 },
  charcoal = { 10, 17, 24 },
  -- The bars' labels and figures: lighter than the bars themselves (art/gauges), to read over the world.
  hp = { 255, 141, 152 },
  mp = { 127, 192, 242 },
  tp = { 233, 184, 96 },
  -- A row under the cursor or the pointer in the hairline rows.
  row_hover = { 255, 255, 255, 18 },
  -- The hairline border's second, inner line: none, so a window's and an edge panel's outline is one thin line,
  -- the weight of the HUD plates'.
  frame_inner = { 0, 0, 0, 0 },
}

-- A plate's fill: the surface colour at `opacity` percent.
function look.fill(opacity)
  local a = math.floor(255 * math.max(40, math.min(100, opacity)) / 100 + 0.5)
  return { 20, 33, 44, a }
end

-- The window frames that take the plate's fill; a tooltip and a drop-down are a shade darker and nearly solid.
look.frames = { "window_normal", "window_focused", "window_inactive", "window_alert" }
look.tooltip = { 14, 24, 33, 245 }

-- Text sizes by the Text Size setting: body, small print, titles.
local SIZES = {
  Small = { text = 14, small = 12.5, title = 16 },
  Standard = { text = 15, small = 13, title = 17 },
  Large = { text = 17, small = 14.5, title = 19 },
}

-- The metrics for a Text Size (an unknown one is Standard): the text sizes, tighter padding inside the plates, and
-- the lines' corner radius and width.
function look.metrics(size)
  local s = SIZES[size] or SIZES.Standard
  return { text = s.text, small = s.small, title = s.title, pad = 0.6, radius = 6, line = 1 }
end

-- The sprites the skin replaces (art/, drawn by tools/make_art.py) and each one's nine-slice insets in the
-- sprite's logical pixels: {left, top, right, bottom}.
local function each(prefix, names, slice, into)
  for _, n in ipairs(names) do into[prefix .. n] = { path = "art/" .. prefix .. n .. ".png", slice = slice } end
end

look.sprites = {}
do
  local bars = {}
  for _, kind in ipairs({ "hp", "mp", "tp", "cast", "experience", "recast" }) do
    bars[#bars + 1] = kind .. "_empty"
    bars[#bars + 1] = kind .. "_full"
  end
  each("gauges/", bars, { 12, 8, 12, 8 }, look.sprites)
  each("controls/button_", { "normal", "hover", "pressed", "selected", "disabled", "danger", "confirm" },
    { 6, 6, 6, 6 }, look.sprites)
  each("controls/input_", { "normal", "focused", "invalid" }, { 6, 6, 6, 6 }, look.sprites)
  look.sprites["controls/checkbox_off"] = { path = "art/controls/checkbox_off.png" }
  look.sprites["controls/checkbox_on"] = { path = "art/controls/checkbox_on.png" }
end

return look
