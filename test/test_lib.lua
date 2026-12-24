-- lib/look.lua: the layout as data.
local T = require("test.t")
local look = require("lib.look")

return {
  ["the text sizes follow the setting, and an unknown one is Standard"] = function()
    T.equal(look.metrics("Standard"), { ui = 15, small = 13, title = 17, pad = 0.6, rows = 1.5, target = 44 })
    T.equal(look.metrics("Small").ui, 14)
    T.equal(look.metrics("Large").ui, 17)
    T.equal(look.metrics("Huge"), look.metrics("Standard"))
    T.equal(look.metrics(nil), look.metrics("Standard"))
  end,

  ["a finger's sizes at every text size"] = function()
    for _, size in ipairs({ "Small", "Standard", "Large" }) do
      local m = look.metrics(size)
      T.equal({ m.rows, m.target }, { 1.5, 44 })
    end
  end,

  ["no look: no colours, frames, sprites or border styles"] = function()
    T.equal(look.colours, nil)
    T.equal(look.frames, nil)
    T.equal(look.sprites, nil)
    for what in pairs(look.styles) do
      assert(what == "corners", what .. " is a look's style")
    end
    local m = look.metrics("Standard")
    T.equal({ m.radius, m.line }, {})
  end,

  ["your own row follows the setting, and nothing else does"] = function()
    T.equal(look.panels(true).party.own, true)
    T.equal(look.panels(false).party.own, false)
    T.equal(look.panels(nil).party.own, false)
    local a, b = look.panels(true), look.panels(false)
    a.party.own, b.party.own = nil, nil
    T.equal(a, b)
  end,

  ["a place is shares of the screen, or on another panel"] = function()
    for panel, p in pairs(look.places) do
      if p.on then
        assert(type(p.on) == "string", panel .. ".on")
        for key in pairs(p) do assert(key == "on" or key == "gap" or key == "dx", panel .. "." .. key) end
      elseif p.anchor then
        assert(type(p.anchor.to) == "string", panel .. ".anchor.to")
      else
        for key, v in pairs(p) do
          assert(key == "x" or key == "y" or key == "bottom", panel .. "." .. key)
          assert(v >= -1 and v <= 1, panel .. "." .. key)
        end
      end
    end
  end,

  ["the vitals strip is on the macro bar, the party list and the target beside each other on the strip"] = function()
    T.equal(look.places.vitals, { on = "macro bar", gap = 0 })
    T.equal(look.places.party, { on = "vitals", gap = 4 })
    T.equal(look.places.target, { on = "vitals", gap = 4, dx = 148 })
    assert(look.places.target.dx >= look.panels(true, true).party.width)
  end,

  ["the layout is a phone's unless the setting says more"] = function()
    local function on(setting)
      return { look.used(setting, "phone"), look.used(setting, "tablet"), look.used(setting, "computer") }
    end
    T.equal(on("Phones"), { true, false, false })
    T.equal(on("Phones and Tablets"), { true, true, false })
    T.equal(on("Every Device"), { true, true, true })
    T.equal(on("Fridges"), on("Phones"))
    T.equal(look.used("Phones", nil), true)
  end,

  ["the battle menu's command rows"] = function()
    T.equal({ look.rows("1"), look.rows("2"), look.rows("3"), look.rows("All"), look.rows(nil) }, { 1, 2, 3, 0, 2 })
    T.equal({ look.rows("2", 951), look.rows(nil, 951) }, { 2, 1 })
    T.equal(look.panels(false, true, 4, 0).combat.rows, 0)
    T.equal(look.suggestions("4"), 4)
  end,

  ["the macro bar has set arrows in place of its labels"] = function()
    T.equal(look.panels(true, true)["macro bar"].labels, false)
  end,
}
