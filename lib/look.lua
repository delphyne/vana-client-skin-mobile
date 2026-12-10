-- The skin's layout as plain data: no client API here, so the tests read it under plain Lua.
--
-- This mod is sizes and places for a small touch screen, and no look: borders, fills, colours and art are another
-- skin's (Flat, Vana'diel) or the client's own.
local look = {}

-- Text sizes by the Text Size setting: body, small print, titles.
local SIZES = {
  Small = { text = 14, small = 12.5, title = 16 },
  Standard = { text = 15, small = 13, title = 17 },
  Large = { text = 17, small = 14.5, title = 19 },
}

-- The sizes for a Text Size (an unknown one is Standard): the text, tighter padding inside the panels, and a
-- finger's sizes: rows half as tall again, and nothing pressed under 44 points.
function look.metrics(size)
  local s = SIZES[size] or SIZES.Standard
  return { text = s.text, small = s.small, title = s.title, pad = 0.6, rows = 1.5, target = 44 }
end

-- The panels kept out of the screen's rounded corners (ui.skin.style).
look.styles = { corners = "avoid" }

-- How each HUD panel is drawn (ui.skin.panel), for a narrow screen: the party list as narrow plates with no
-- window round them, a member's name over thin bars; the target a plate of one line; the location one line on the
-- top row beside the network box's meter, the status icons along the same row; your HP, MP and TP as a strip over
-- the chat window; both macro palettes kept up to tap (the macro bar), a held one as its one row. `own_row` is the
-- Your Row setting; `macro_bar` is whether the bar is up now (init.lua, by the Macro Bar setting and the controller).
function look.panels(own_row, macro_bar)
  return {
    party = { width = 144, row = 40, title = false, rest = false, experience = false, frame = false,
      numbers = false, own = own_row and true or false },
    target = { form = "plate", width = 330 },
    where = { form = "line" },
    network = { form = "meter" },
    status = { form = "icons" },
    vitals = { shown = true },
    ["macro bar"] = { shown = macro_bar and true or false, held = true },
  }
end

-- Where the panels stand until the player moves them (ui.skin.place): shares of the screen, `bottom` for the
-- panels that grow upward. The chat window on the left edge (it takes a narrow screen's width), the party list on
-- the left edge over the chat window's stack, the target near the top's middle, the cast bar and the pending
-- action under it. The location line, the status icons and the action menu follow the network box and are placed
-- by the client.
look.places = {
  chat = { x = 0, bottom = 0.9998 },
  party = { x = 0.004, bottom = 0.6 },
  target = { x = 0.28, y = 0.2 },
  pending = { x = 0.3, y = 0.29 },
  cast = { x = 0.3, y = 0.34 },
}

return look
