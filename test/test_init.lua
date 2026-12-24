-- init.lua run against stand-ins for the client's API (in its own environment): a ui.skin that records what it is
-- given, settings the test sets, and the settings_changed event.
local T = require("test.t")
local look = require("lib.look")

local DEFAULTS = { use_on = "Phones", own_row = false, macro_bar = "Without a Controller", macro_bar_wide = false, lock = false, text_size = "Standard", suggestions = "4", menu_rows = "2", menu_rows_wide = "1" }

-- opts.device: what client.platform says (a phone; false: a client without it). opts.old: a client without ui.skin.panel. opts.lacks: metric and style names this client does not know.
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
  for _, n in ipairs({ "party", "target", "where", "network", "status", "vitals", "macro bar", "combat", "command", "chat", "cast", "pending" }) do
    if not lacks[n] then
      -- Every property the skin sets, but the ones the test says this client lacks ("panel.property").
      known.panels[n] = {}
      for prop in pairs(look.panels(true, true, 0)[n] or { width = true, lines = true }) do
        if not lacks[n .. "." .. prop] then known.panels[n][prop] = { max = (opts.max or {})[n .. "." .. prop] } end
      end
      for _, prop in ipairs({ "locked", n == "macro bar" and "button" or nil }) do
        if not lacks[n .. "." .. prop] then known.panels[n][prop] = {} end
      end
    end
  end
  for _, n in ipairs({ "ui", "title", "small", "pad", "rows", "target" }) do
    if not lacks[n] then known.metrics[n] = {} end
  end
  for _, n in ipairs({ "corners" }) do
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
  skin.place = function(panel, v)
    if lacks["place " .. panel] then error("no panel to place " .. panel) end
    c.places[panel] = v
  end
  if not opts.old then
    skin.panel = function(panel, v)
      assert(known.panels[panel], "no panel " .. panel)
      c.panels[panel] = v
    end
  end
  c.screen = opts.screen or { width = 2007, height = 2853, ui_scale = 3 }
  local env = setmetatable({
    hud = { screen = function() return c.screen end },
    ui = { skin = skin },
    client = opts.device ~= false and { platform = function() return { os = "ios", device = opts.device or "phone" } end }
      or {},
    settings = { get = function(key)
      assert(DEFAULTS[key] ~= nil, "no setting " .. key)
      return c.settings[key]
    end },
    events = { on = function(name, fn) handlers[name] = fn end },
    input = { pad = function() return { connected = c.pad or false } end },
    timer = { every = function(seconds, fn) c.every, c.tick = seconds, fn end },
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
    T.equal(c.panels, look.panels(false, true, 4))
    T.equal(next(c.colours), nil)
    T.equal(next(c.frames), nil)
    T.equal(next(c.sprites), nil)
    T.equal(#c.warnings, 0)
  end,

  ["your own row is out of the party list unless the setting shows it"] = function()
    T.equal(client().panels.party.own, false)
    T.equal(client({ settings = { own_row = true } }).panels.party.own, true)
  end,
  ["both menus are their rows alone in columns, and the battle menu's limit follows its setting"] = function()
    local c = client()
    T.equal(c.panels.combat, { width = 590, slim = true, title = false, columns = 3, rows = 2, suggestion_columns = 2, suggestions = 4 })
    T.equal(client({ settings = { suggestions = "All" } }).panels.combat.suggestions, nil)
    T.equal(client({ settings = { menu_rows = "All" } }).panels.combat.rows, 0)
    T.equal(c.panels.command, { width = 320, title = false, columns = 2 })
    T.equal(client({ settings = { suggestions = "2" } }).panels.combat.suggestions, 2)
    T.equal(client({ settings = { suggestions = "None" } }).panels.combat.suggestions, 0)
    -- A client whose menus have no properties is left alone; one without the limit gets the rest.
    local old = client({ settings = { suggestions = "2" }, lacks = { "combat", "command" } })
    T.equal({ old.panels.combat, old.panels.command }, {})
    T.equal(client({ settings = { suggestions = "2" }, lacks = { "combat.suggestions" } }).panels.combat,
      { width = 590, slim = true, title = false, columns = 3, rows = 2, suggestion_columns = 2 })
  end,

  ["the macro bar is up while no controller plays, or as the setting says"] = function()
    local c = client()
    T.equal(c.panels["macro bar"], { shown = true, held = true, labels = false })
    T.equal(c.every, 1)
    -- A controller comes: the next look takes the bar down, and nothing is set again until it goes.
    c.pad = true
    c.tick()
    T.equal(c.panels["macro bar"], { shown = false, held = true, labels = false })
    T.equal(c.resets, 2)
    c.tick()
    T.equal(c.resets, 2)
    c.pad = false
    c.tick()
    T.equal(c.panels["macro bar"].shown, true)
    -- Always and Never do not go by the controller.
    c.settings.macro_bar = "Always"
    c.pad = true
    c.tick()
    T.equal(c.panels["macro bar"].shown, true)
    c.settings.macro_bar = "Never"
    c.pad = false
    c.tick()
    T.equal(c.panels["macro bar"].shown, false)
  end,

  ["a screen turned sideways has the wide layout, without the macro bar unless it is asked for"] = function()
    local c = client()
    T.equal(c.panels.chat, nil)
    c.screen = { width = 2853, height = 2007, ui_scale = 3 }
    c.tick()
    T.equal(c.places, look.wide_places)
    T.equal(c.panels.chat, { width = -148, lines = 6 })
    T.equal(c.panels.target, { form = "plate", width = 144 })
    T.equal({ c.panels["macro bar"].shown, c.panels["macro bar"].button }, { false, true })
    T.equal(c.resets, 2)
    c.tick()
    T.equal(c.resets, 2)
    -- Its button is there with a controller too, but not where the bar is never wanted.
    c.pad = true
    c.tick()
    T.equal(c.panels["macro bar"].button, true)
    c.pad = false
    c.settings.macro_bar = "Never"
    c.tick()
    T.equal(c.panels["macro bar"].button, false)
    c.settings.macro_bar = "Without a Controller"
    c.settings.macro_bar_wide = true
    c.fire("settings_changed", "macro_bar_wide", true)
    T.equal(c.panels["macro bar"].shown, true)
    -- The cover screen, then upright again.
    c.screen = { width = 2034, height = 1398, ui_scale = 3 }
    c.tick()
    T.equal(c.panels.chat, { width = -148, lines = 6 })
    c.screen = { width = 2007, height = 2853, ui_scale = 3 }
    c.tick()
    T.equal(c.places, look.places)
    T.equal(c.panels.chat, nil)
    T.equal(c.panels["macro bar"].button, nil)
  end,

  ["Lock Panels locks the layout's panels both ways up, and the battle menu sideways"] = function()
    local c = client({ settings = { lock = true } })
    for _, screen in ipairs({ c.screen, { width = 2853, height = 2007, ui_scale = 3 } }) do
      c.screen = screen
      c.tick()
      for _, panel in ipairs(look.locks) do T.equal(c.panels[panel].locked, true) end
      -- The battle menu only where it is as wide as the screen.
      T.equal(c.panels.combat.locked, screen.width > screen.height or nil)
      T.equal(c.panels.command.locked, nil)
    end
    T.equal(c.panels.chat, { width = -148, lines = 6, locked = true })
    c.settings.lock = false
    c.fire("settings_changed", "lock", false)
    T.equal({ c.panels.party.locked, c.panels.cast }, {})
    -- A client that cannot lock gets the rest.
    T.equal(client({ settings = { lock = true }, lacks = { "party.locked" } }).panels.party.width, 144)
  end,

  ["the battle menu is across a sideways screen, in four columns where there is room"] = function()
    local c = client({ screen = { width = 2853, height = 2007, ui_scale = 3 } })
    T.equal(c.panels.combat, { width = 4000, slim = true, title = false, columns = 4, rows = 1, suggestion_columns = 4, suggestions = 4 })
    c.screen = { width = 2034, height = 1398, ui_scale = 3 }
    c.tick()
    T.equal(c.panels.combat, { width = 4000, slim = true, title = false, columns = 3, rows = 1, suggestion_columns = 2, suggestions = 4 })
    -- Upright and sideways have a row setting each.
    c.settings.menu_rows_wide = "All"
    c.fire("settings_changed", "menu_rows_wide", "All")
    T.equal(c.panels.combat.rows, 0)
    c.screen = { width = 1398, height = 2034, ui_scale = 3 }
    c.tick()
    T.equal(c.panels.combat.rows, 2)
    -- An older client's menu is as wide as it can be.
    c = client({ screen = { width = 2853, height = 2007, ui_scale = 3 }, max = { ["combat.width"] = 600 } })
    T.equal(c.panels.combat.width, 600)
  end,

  ["a client whose chat window has no width keeps the upright layout sideways"] = function()
    local c = client({ screen = { width = 2853, height = 2007, ui_scale = 3 }, lacks = { "chat" } })
    T.equal(c.places, look.places)
    T.equal(c.panels["macro bar"].shown, true)
  end,

  ["a property the client lacks is left out, the panel's others still set"] = function()
    local c = client({ lacks = { "macro bar.shown" } })
    T.equal(c.panels["macro bar"], { held = true, labels = false })
    T.equal(#c.warnings, 0)
  end,

  ["on a computer or a tablet nothing is set, until the setting takes that device in"] = function()
    for _, device in ipairs({ "computer", "tablet" }) do
      local c = client({ device = device })
      T.equal({ c.metrics, c.styles, c.places, c.panels, c.warnings }, { {}, {}, {}, {}, {} })
      -- A controller coming changes nothing either.
      c.pad = true
      c.tick()
      T.equal(c.panels, {})
      c.settings.use_on = "Every Device"
      c.fire("settings_changed", "use_on", "Every Device")
      T.equal(c.places, look.places)
      c.settings.use_on = "Phones"
      c.fire("settings_changed", "use_on", "Phones")
      T.equal({ c.metrics, c.styles, c.places, c.panels }, { {}, {}, {}, {} })
    end
    T.equal(client({ device = "tablet", settings = { use_on = "Phones and Tablets" } }).places, look.places)
  end,

  ["a client that does not say what it runs on has the layout set"] = function()
    T.equal(client({ device = false }).places, look.places)
  end,

  ["a client that cannot place the vitals strip gets the other places, and says so"] = function()
    local c = client({ lacks = { "place vitals" } })
    T.equal(c.places.vitals, nil)
    T.equal(c.places.target, look.places.target)
    T.equal(#c.warnings, 1)
  end,

  ["a changed setting sets everything again"] = function()
    local c = client()
    c.settings.text_size, c.settings.own_row = "Large", true
    c.fire("settings_changed", "text_size", "Large")
    T.equal(c.metrics.ui, 17)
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
