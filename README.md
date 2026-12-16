# Mobile Skin for vana-client

> **Needs the fork: this mod does not work with upstream vana-client.** It uses skin calls that [lenonk/vana-client](https://github.com/lenonk/vana-client)
> does not have yet. They are in the fork [delphyne/vana-client](https://github.com/delphyne/vana-client), on its `integration` branch. On an upstream client the mod
> loads, writes one warning to the client's log and changes nothing. See "What it needs".

Sizes and layout for [vana-client](https://github.com/lenonk/vana-client)'s modern interface on a small touch
screen. It sets:

- **Text sizes**: 15 points for body text (14 or 17 by a setting), with small print and titles to match, and
  tighter padding inside the panels.
- **Touch spacing**: rows, buttons and tabs half as tall again, and nothing pressed under 44 points.
- **Where the panels stand**: the chat window along the bottom, a narrow party list on the left edge above it, the
  cast bar near the top's middle, the location one line at the top beside a short network box with the status icons
  along the same row, your HP, MP and TP as a strip over the chat window, the macro bar on that strip, and the target
  on the macro bar, right of the party list (on the strip while the bar is hidden: with a controller, or during an
  event). The macro bar's rows have arrows that turn the macro set in place of Ctrl and Alt labels. The battle menu
  and the main menu are their rows alone, two to a row, with no title row. You can
  still drag any panel; a place you have saved is kept.
- **The screen's rounded corners**: a panel still at its given place is moved out of a corner it would stand in.

It sets **no look**: no borders, fills, colours, fonts or art. Use it with a look skin (Flat Skin, Vana'diel Skin)
or with the client's own look. Unloading it gives the client's sizes and layout back. It reads nothing from the
game and sends nothing.

It was made for the iOS build of the client on an upright phone screen, but nothing in it is tied to a phone.

## What it needs

Skin calls that upstream vana-client does not have yet: `ui.skin.metric` (with `rows` and `target`),
`ui.skin.panel` (each HUD panel's width, rows, parts and form), `ui.skin.place` and `ui.skin.style("corners")`.
The two menus' properties (`combat` and `command`: `width`, `title`, `columns`, and the battle menu's
`suggestions`) are newer still, on the fork's `integration` since 2026-12-11.
They are in the fork `delphyne/vana-client`. On a client without `ui.skin.panel` the mod changes nothing and
writes one warning to the client's log; a metric, style or panel a client does not know is left out.

The client itself never takes any of this: with the mod off, the interface is the standard one on every screen,
a phone included.

## Installing

```
make install
```

links this folder into the client's mods folder as `skin-mobile`. Then, in the client: Config > Settings > Mods,
switch on Mobile Skin and allow its one permission (`ui.native`). `make uninstall` removes the link.

For the iOS build, the workspace's `make ios-mods` (or `make ios-sync`) copies this Mac's mods to the phone.

## Settings

| Setting | Default | What it does |
| --- | --- | --- |
| Your Row in the Party List | off | Off, the party list is the other members only: your HP, MP and TP are the strip over the chat window. On, your character is the list's first row as well. |
| Macro Bar | Without a Controller | When both macro palettes of the open set stay up over the chat window, Ctrl's row over Alt's, to tap a macro and run it: only while no controller is connected (looked at once a second), Always, or Never. Without the bar a palette shows only while it is held (Ctrl, Alt, a controller's triggers). |
| Suggestions in the Battle Menu | All | The most rows a mod such as Battle Suggestions may put over the battle menu's commands: All, 3, 2, 1 or None. It needs a client whose battle menu has the `suggestions` property; on another the setting does nothing. |
| Text Size | Standard | Small, Standard or Large: 14, 15 or 17 points for body text, with small print and titles to match. |

A change takes effect at once.

## Changing it

- The sizes, each panel's properties and the places are in `lib/look.lua`.
- `make shot` draws the interface in this layout without the game, into `build/shots/`, at a phone's upright
  screen. It needs a vana-client with `modern-shot --skin` (`make shot VANA_CLIENT=/path/to/vana-client`).

## Not done, and not seen

- The two menus in two columns without their titles, and Left and Right between the columns, were seen on the
  phone on 2026-12-11.
- This split (layout here, look elsewhere) has not been seen in a running client or on a phone; it was checked in
  `modern-shot` pictures only. The same layout with the Flat look built in ran on the phone on 2026-12-08.
- Where the location line, the status icons and the action menu stand follows the network box, so the client
  places those three; this mod only picks their forms.
- The round touch buttons of the iOS build are drawn and placed by the client.

## Licence

BSD 3-clause; see `LICENSE`.
