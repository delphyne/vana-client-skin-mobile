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
-- of them, two to a row; `rows` is how many rows of its commands show before the rest fold behind More, 0 for all.
-- The battle menu and the main menu are their rows alone: the top bar names the menu already, and the target has its
-- own plate. The battle menu is slim, to hide less of the world: no heading over the suggestions, little room round the
-- rows, and a command no taller than a finger needs. It takes an upright phone's width up to the round buttons, three
-- commands to a row; the main menu has two. The widths leave a column room for its label at the Large text size.
function look.panels(own_row, macro_bar, suggestions, rows)
  return {
    combat = { width = 590, title = false, slim = true, columns = 3, rows = rows or 2, suggestion_columns = 2,
      suggestions = suggestions },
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
local MOST = { ["4"] = 4, ["3"] = 3, ["2"] = 2, ["1"] = 1, None = 0 }
function look.suggestions(setting)
  return MOST[setting]
end

-- The Command Rows in the Battle Menu setting (Command Rows Sideways on a `wide` screen, whose height is short) as a
-- number: 0 for All, and for a value not known 2, or 1 sideways.
local ROWS = { ["1"] = 1, ["2"] = 2, ["3"] = 3, All = 0 }
function look.rows(setting, wide)
  return ROWS[setting] or (wide and 1 or 2)
end

-- Where the panels stand until the player moves them (ui.skin.place): shares of the screen, `bottom` for the
-- panels that grow upward, or an anchor to another panel. The chat window on the left edge (it takes a narrow
-- screen's width), the macro bar on it, the vitals strip on the bar (while the bar is hidden, with a controller or
-- during an event, it takes no room and the strip is on the chat window), and on the strip the party list at the left
-- with the target right of its width; the cast bar and the pending action near the top's middle. The battle menu hangs from
-- the network box, its right edge left of the round buttons' column. The location line and the status icons follow that
-- box too and are placed by the client.
look.places = {
  chat = { x = 0, bottom = 0.9998 },
  combat = { anchor = { to = "network", from = { 1, 0 }, at = { 1, 1 }, off = { -46, 3 } } },
  vitals = { on = "macro bar", gap = 0 },
  party = { on = "vitals", gap = 4 },
  target = { on = "vitals", gap = 4, dx = 148 },
  pending = { x = 0.3, y = 0.29 },
  cast = { x = 0.3, y = 0.34 },
}

-- The same on a screen held sideways: the party list in the bottom right corner, the chat window along the bottom up
-- to it, the target on the party list and as wide, the vitals strip on the chat window (on the macro bar while that is
-- up), and the cast bar over the strip's middle with the pending action on it. The battle menu hangs from the same
-- place as upright, across the screen (look.wide_menu).
look.wide_places = {
  chat = { x = 0, bottom = 0.9998 },
  combat = look.places.combat,
  vitals = { on = "macro bar", gap = 0 },
  -- Below zero is from the right edge.
  party = { x = -0.0001, bottom = 0.9998 },
  target = { on = "party", gap = 4 },
  cast = { anchor = { to = "vitals", from = { 0.5, 1 }, at = { 0.5, 0 }, off = { 0, -4 } } },
  pending = { on = "cast", gap = 4 },
}

-- The width in points of a screen held sideways, nil for an upright one. `screen` is hud.screen's: pixels, and the
-- pixels to a point; none yet (no frame drawn) is upright.
function look.wide(screen)
  if not screen or screen.width <= screen.height or screen.ui_scale <= 0 then return nil end
  return screen.width / screen.ui_scale
end

-- The lines of text the chat window holds on a sideways screen.
look.chat_lines = 6

-- The battle menu on a sideways screen `width` points wide (look.wide's), over look.panels' own: the width up to the
-- round buttons (the client cuts it to that), and on one with the room (a phone unfolded, the largest flat ones) four
-- commands and four suggestions to a row, so both take fewer rows. A smaller one keeps the upright columns: a quarter
-- of it is too narrow for a command's name at the Large text size.
function look.wide_menu(width)
  if width < 900 then return { width = 4000 } end
  return { width = 4000, columns = 4, suggestion_columns = 4 }
end

-- The panels the Lock Panels setting keeps where this layout puts them, against a finger's stray drag.
look.locks = { "chat", "party", "vitals", "target", "cast", "pending", "macro bar", "status" }

-- The chat window's width on a sideways screen: the screen's less this, up to the party list, whose panel is 4 points
-- wider than its plates. The client knows how much of the screen a camera takes; hud.screen does not say.
function look.chat_width()
  return -(look.panels().party.width + 4)
end

-- Whether the layout is used on `device` (client.platform's: computer, phone or tablet) by the Use This Layout On
-- setting. A client that does not say what it runs on (nil) takes it, as the mod did before it could ask.
local DEVICES = {
  Phones = { phone = true },
  ["Phones and Tablets"] = { phone = true, tablet = true },
}
function look.used(setting, device)
  if device == nil or setting == "Every Device" then return true end
  return (DEVICES[setting] or DEVICES.Phones)[device] or false
end

return look
