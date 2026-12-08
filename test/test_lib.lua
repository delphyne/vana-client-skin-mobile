-- lib/look.lua: the look as data.
local T = require("test.t")
local look = require("lib.look")

local function exists(path)
  local f = io.open(path, "rb")
  if f then f:close() end
  return f ~= nil
end

return {
  ["every sprite names a PNG that is in art/"] = function()
    local n = 0
    for name, sprite in pairs(look.sprites) do
      assert(exists(sprite.path), name .. ": " .. sprite.path .. " is missing (make art)")
      assert(sprite.path == "art/" .. name .. ".png", name .. " is at " .. sprite.path)
      n = n + 1
    end
    T.equal(n, 24)
  end,

  ["every PNG in art/ is a sprite of the look"] = function()
    local p = io.popen('find art -name "*.png" | sort')
    for path in p:lines() do
      local name = path:gsub("^art/", ""):gsub("%.png$", "")
      assert(look.sprites[name], path .. " is not in look.sprites")
    end
    p:close()
  end,

  ["a slice is four insets, none negative"] = function()
    for name, sprite in pairs(look.sprites) do
      if sprite.slice then
        T.equal(#sprite.slice, 4)
        for _, v in ipairs(sprite.slice) do assert(v >= 0, name) end
      end
    end
  end,

  ["the text sizes follow the setting, and an unknown one is Standard"] = function()
    T.equal(look.metrics("Standard"), { text = 15, small = 13, title = 17, pad = 0.6, radius = 6, line = 1 })
    T.equal(look.metrics("Small").text, 14)
    T.equal(look.metrics("Large").text, 17)
    T.equal(look.metrics("Huge"), look.metrics("Standard"))
    T.equal(look.metrics(nil), look.metrics("Standard"))
  end,

  ["the plate's fill takes its alpha from the opacity, kept to 40..100 percent"] = function()
    T.equal(look.fill(88), { 20, 33, 44, 224 })
    T.equal(look.fill(100), { 20, 33, 44, 255 })
    T.equal(look.fill(0), { 20, 33, 44, 102 })
    T.equal(look.fill(250), { 20, 33, 44, 255 })
  end,

  ["colours are three or four channels of 0..255"] = function()
    for name, c in pairs(look.colours) do
      assert(#c == 3 or #c == 4, name)
      for _, v in ipairs(c) do assert(v >= 0 and v <= 255, name) end
    end
  end,
}
