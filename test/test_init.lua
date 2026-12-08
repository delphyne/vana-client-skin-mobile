-- init.lua run against stand-ins for the client's API (in its own environment): a ui.skin that records what it is
-- given, settings the test sets, and the settings_changed event.
local T = require("test.t")
local look = require("lib.look")

local DEFAULTS = { own_row = false, text_size = "Standard", opacity = 88 }

local function client(opts)
  opts = opts or {}
  local c = { settings = {}, colours = {}, frames = {}, metrics = {}, sprites = {}, styles = {}, hidden = {},
    warnings = {}, resets = 0 }
  for k, v in pairs(DEFAULTS) do c.settings[k] = v end
  for k, v in pairs(opts.settings or {}) do c.settings[k] = v end
  local handlers = {}
  local skin = {
    reset = function()
      c.resets = c.resets + 1
      c.colours, c.frames, c.metrics, c.sprites, c.styles = {}, {}, {}, {}, {}
    end,
    colour = function(name, v) c.colours[name] = v end,
    frame = function(name, v) c.frames[name] = v end,
    sprite = function(name, v) c.sprites[name] = v end,
  }
  if not opts.old then
    skin.style = function(what, v) c.styles[what] = v end
    skin.metric = function(name, v) c.metrics[name] = v end
  end
  local env = setmetatable({
    ui = { skin = skin, native = { hide = function(piece, hidden) c.hidden[piece] = hidden end } },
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
  ["at load the whole look is set"] = function()
    local c = client()
    T.equal(c.styles, { borders = "hairline", rows = "hairline", tabs = "underline" })
    T.equal(c.colours.text, { 236, 231, 218 })
    T.equal(c.frames.window_normal, { top = { 20, 33, 44, 224 }, bottom = { 20, 33, 44, 224 } })
    T.equal(c.frames.window_tooltip.top, look.tooltip)
    T.equal(c.metrics, look.metrics("Standard"))
    T.equal(c.sprites["gauges/hp_full"], { path = "art/gauges/hp_full.png", slice = { 12, 8, 12, 8 } })
    T.equal(#c.warnings, 0)
  end,

  ["your own row is hidden unless the setting shows it"] = function()
    T.equal(client().hidden.party_self, true)
    T.equal(client({ settings = { own_row = true } }).hidden.party_self, false)
  end,

  ["a changed setting sets the look again"] = function()
    local c = client()
    c.settings.text_size, c.settings.opacity, c.settings.own_row = "Large", 60, true
    c.fire("settings_changed", "text_size", "Large")
    T.equal(c.metrics.text, 17)
    T.equal(c.frames.window_normal.top[4], 153)
    T.equal(c.hidden.party_self, false)
    T.equal(c.resets, 2)
  end,

  ["a client without ui.skin.style changes nothing and says so"] = function()
    local c = client({ old = true })
    T.equal(c.resets, 0)
    T.equal(next(c.colours), nil)
    T.equal(next(c.hidden), nil)
    T.equal(#c.warnings, 1)
    T.equal(c.handlers.settings_changed, nil)
  end,
}
