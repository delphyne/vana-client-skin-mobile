-- init.lua run against stand-ins for the client's API (in its own environment): a ui.skin that records what it is
-- given, settings the test sets, and the settings_changed event.
local T = require("test.t")
local look = require("lib.look")

local DEFAULTS = { own_row = false, text_size = "Standard" }

-- opts.old: a client without ui.skin.panel. opts.lacks: metric and style names this client does not know.
local function client(opts)
  opts = opts or {}
  local lacks = {}
  for _, n in ipairs(opts.lacks or {}) do lacks[n] = true end
  local c = { settings = {}, colours = {}, frames = {}, metrics = {}, sprites = {}, styles = {}, places = {},
    panels = {}, warnings = {}, resets = 0 }
  for k, v in pairs(DEFAULTS) do c.settings[k] = v end
  for k, v in pairs(opts.settings or {}) do c.settings[k] = v end
  local handlers = {}
  local known = { metrics = {}, styles = {}, panels = {} }
  for _, n in ipairs({ "party", "target", "where", "network", "status", "vitals", "macro bar" }) do
    if not lacks[n] then known.panels[n] = {} end
  end
  for _, n in ipairs({ "text", "title", "small", "pad", "radius", "line", "rows", "target" }) do
    if not lacks[n] then known.metrics[n] = {} end
  end
  for _, n in ipairs({ "borders", "rows", "tabs", "corners" }) do
    if not lacks[n] then known.styles[n] = {} end
  end
  local skin = {
    reset = function()
      c.resets = c.resets + 1
      c.colours, c.frames, c.metrics, c.sprites, c.styles, c.places, c.panels = {}, {}, {}, {}, {}, {}, {}
    end,
    colour = function(name, v) c.colours[name] = v end,
    frame = function(name, v) c.frames[name] = v end,
    sprite = function(name, v) c.sprites[name] = v end,
    list = function() return known end,
    style = function(what, v)
      assert(known.styles[what], "no style " .. what)
      c.styles[what] = v
    end,
    metric = function(name, v)
      assert(known.metrics[name], "no metric " .. name)
      c.metrics[name] = v
    end,
  }
  skin.place = function(panel, v) c.places[panel] = v end
  if not opts.old then
    skin.panel = function(panel, v)
      assert(known.panels[panel], "no panel " .. panel)
      c.panels[panel] = v
    end
  end
  local env = setmetatable({
    ui = { skin = skin },
    settings = { get = function(key)
      assert(DEFAULTS[key] ~= nil, "no setting " .. key)
      return c.settings[key]
    end },
    events = { on = function(name, fn) handlers[name] = fn end },
    log = { warn = function(text) c.warnings[#c.warnings + 1] = text end },
  }, { __index = _G })
  assert(loadfile("init.lua", "t", env))()
  c.fire = function(name, ...) if handlers[name] then handlers[name](...) end end
  c.handlers = handlers
  return c
end

return {
  ["at load the sizes, the layout and the places are set, and no look"] = function()
    local c = client()
    T.equal(c.metrics, look.metrics("Standard"))
    T.equal(c.styles, { corners = "avoid" })
    T.equal(c.places, look.places)
    T.equal(c.panels, look.panels(false))
    T.equal(next(c.colours), nil)
    T.equal(next(c.frames), nil)
    T.equal(next(c.sprites), nil)
    T.equal(#c.warnings, 0)
  end,

  ["your own row is out of the party list unless the setting shows it"] = function()
    T.equal(client().panels.party.own, false)
    T.equal(client({ settings = { own_row = true } }).panels.party.own, true)
  end,

  ["a changed setting sets everything again"] = function()
    local c = client()
    c.settings.text_size, c.settings.own_row = "Large", true
    c.fire("settings_changed", "text_size", "Large")
    T.equal(c.metrics.text, 17)
    T.equal(c.panels.party.own, true)
    T.equal(c.resets, 2)
  end,

  ["a metric, a style or a panel the client does not know is left out"] = function()
    local c = client({ lacks = { "target", "corners", "macro bar" } })
    T.equal(c.metrics.target, nil)
    T.equal(c.metrics.rows, 1.5)
    T.equal(next(c.styles), nil)
    T.equal(c.panels["macro bar"], nil)
    T.equal(c.panels.vitals, { shown = true })
    T.equal(#c.warnings, 0)
  end,

  ["a client without ui.skin.panel changes nothing and says so"] = function()
    local c = client({ old = true })
    T.equal(c.resets, 0)
    T.equal(next(c.metrics), nil)
    T.equal(next(c.panels), nil)
    T.equal(#c.warnings, 1)
    T.equal(c.handlers.settings_changed, nil)
  end,
}
