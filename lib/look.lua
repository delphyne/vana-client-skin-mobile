-- The skin's layout as plain data: no client API here, so the tests read it under plain Lua.
--
-- This mod is sizes and places for a small touch screen, and no look: borders, fills, colours and art are another
-- skin's (Flat, Vana'diel) or the client's own.
local look = {}

-- Text sizes by the Text Size setting: body, small print, titles.
local SIZES = {
  Small = { ui = 14, small = 12.5, title = 16 },
  Standard = { ui = 15, small = 13, title = 17 },
  Large = { ui = 17, small = 14.5, title = 19 },
}

-- The sizes for a Text Size (an unknown one is Standard): the text, tighter padding inside the panels, and a
-- finger's sizes: rows half as tall again, and nothing pressed under 44 points.
function look.metrics(size)
  local s = SIZES[size] or SIZES.Standard
  return { ui = s.ui, small = s.small, title = s.title, pad = 0.6, rows = 1.5, target = 44 }
end

-- The panels kept out of the screen's rounded corners (ui.skin.style).
look.styles = { corners = "avoid" }

-- How each HUD panel is drawn (ui.skin.panel), for a narrow screen: the party list as narrow plates with no
-- window round them, a member's name over thin bars; the target a plate of one line; the location one line on the
-- top row beside the network box's meter, the status icons along the same row; your HP, MP and TP as a strip over
-- the chat window; both macro palettes kept up to tap (the macro bar), a held one as its one row, with arrows that
-- turn the set in place of the Ctrl and Alt labels (a phone has no such keys). `own_row` is the
-- Your Row setting; `macro_bar` is whether the bar is up now (init.lua, by the Macro Bar setting and the controller);
-- `suggestions` is the most rows a mod (Battle Suggestions) may put over the battle menu's commands, nil for all
-- of them. The battle menu and the main menu are their rows alone, two to a row, so each is about half as tall:
-- the top bar names the menu already, and the target has its own plate. The widths leave a column room for its
-- label at the Large text size.
function look.panels(own_row, macro_bar, suggestions)
  return {
    combat = { width = 340, title = false, columns = 2, suggestions = suggestions },
    command = { width = 320, title = false, columns = 2 },
    party = { width = 144, row = 40, title = false, rest = false, experience = false, frame = false,
      numbers = false, own = own_row and true or false },
    target = { form = "plate", width = 330 },
    where = { form = "line" },
    network = { form = "meter" },
    status = { form = "icons" },
    vitals = { shown = true },
    ["macro bar"] = { shown = macro_bar and true or false, held = true, labels = false },
  }
end

-- The Suggestions in the Battle Menu setting as the most rows: nil for All (and for a value not known).
local MOST = { ["3"] = 3, ["2"] = 2, ["1"] = 1, None = 0 }
function look.suggestions(setting)
  return MOST[setting]
end

-- Where the panels stand until the player moves them (ui.skin.place): shares of the screen, `bottom` for the
-- panels that grow upward, or an anchor to another panel. The chat window on the left edge (it takes a narrow
-- screen's width), the party list on the left edge over the chat window's stack, the target on the macro bar right
-- of the party list's width (the bar stands on the vitals strip, which stands on the chat window; while the bar is
-- hidden, with a controller or during an event, it takes no room and the target is on the strip), the cast bar and
-- the pending action near the top's middle. The location line, the status icons and the action menu follow the
-- network box and are placed by the client.
look.places = {
  chat = { x = 0, bottom = 0.9998 },
  party = { x = 0.004, bottom = 0.6 },
  target = { on = "macro bar", gap = 4, dx = 148 },
  pending = { x = 0.3, y = 0.29 },
  cast = { x = 0.3, y = 0.34 },
}

return look
