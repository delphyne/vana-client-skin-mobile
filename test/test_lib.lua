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
      else
        for key, v in pairs(p) do
          assert(key == "x" or key == "y" or key == "bottom", panel .. "." .. key)
          assert(v >= -1 and v <= 1, panel .. "." .. key)
        end
      end
    end
  end,

  ["the target stands on the macro bar, right of the party list"] = function()
    T.equal(look.places.target, { on = "macro bar", gap = 4, dx = 148 })
    assert(look.places.target.dx >= look.panels(true, true).party.width)
  end,

  ["the macro bar has set arrows in place of its labels"] = function()
    T.equal(look.panels(true, true)["macro bar"].labels, false)
  end,
}
