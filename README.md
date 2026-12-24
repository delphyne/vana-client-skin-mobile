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
  along the same row, the macro bar on the chat window, your HP, MP and TP as a strip on that bar (on the chat window
  while the bar is hidden: with a controller, or during an event), and the party list and the target side by side on
  the strip. The macro bar's rows have arrows that turn the macro set in place of Ctrl and Alt labels. The battle menu
  hangs under the top bar, up to the round buttons: suggestions two to a row over commands three to a row, the commands
  past two rows behind **More**, with no Suggested heading and little room round the rows. The main menu is two columns. Neither has a title row. With
  **Lock Panels** off you can drag any of them, and a place you have saved is kept.
- **On a screen held sideways**: the party list in the bottom right corner, the chat window along the bottom up to
  it (six lines), the target on the party list and as wide, your HP, MP and TP on the chat window with the cast bar over
  their middle, and no macro bar until its round button is tapped. The battle menu goes across the screen up to the round buttons, four suggestions and
  four commands to a row on a screen 900 points wide or more (a phone unfolded), else as upright, with one row of
  commands showing and the rest behind **More**.
  The mod looks at the screen's shape once a second.
- **The screen's rounded corners**: a panel still at its given place is moved out of a corner it would stand in.

It sets **no look**: no borders, fills, colours, fonts or art. Use it with a look skin (Flat Skin, Vana'diel Skin)
or with the client's own look. Unloading it gives the client's sizes and layout back. It reads nothing from the
game and sends nothing.

It was made for the iOS build of the client on an upright phone screen. It is used on phones only unless the setting
**Use This Layout On** says more: on a computer or a tablet the mod can stay switched on and changes nothing, so
machines that share their list of mods (the settings sync) need no switching.

## What it needs

Skin calls that upstream vana-client does not have yet: `ui.skin.metric` (with `rows` and `target`),
`ui.skin.panel` (each HUD panel's width, rows, parts and form), `ui.skin.place` and `ui.skin.style("corners")`.
The sideways layout needs the `chat` panel's `width`; a client without it has the upright layout both ways.
The two menus' properties (`combat` and `command`: `width`, `title`, `columns`, and the battle menu's
`suggestions`) are newer still, on the fork's `integration` since 2026-12-11.
The kind of device is `client.platform`, and the vitals strip's place over the macro bar needs a client whose
`ui.skin.place` takes `vitals`. A client without the first has the layout wherever the mod is on, as before 0.6.0; one
without the second keeps the strip under the bar.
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
| Use This Layout On | Phones | Phones, Phones and Tablets, or Every Device. On any other device the mod changes nothing. |
| Your Row in the Party List | off | Off, the party list is the other members only: your HP, MP and TP are the strip over the chat window. On, your character is the list's first row as well. |
| Macro Bar | Without a Controller | When both macro palettes of the open set stay up over the chat window, Ctrl's row over Alt's, to tap a macro and run it: only while no controller is connected (looked at once a second), Always, or Never. Without the bar a palette shows only while it is held (Ctrl, Alt, a controller's triggers). |
| Macro Bar Sideways | off | On, the macro bar is up on a screen held sideways too, when Macro Bar has it up. Off, it is hidden there until you tap its round button, under the close button's place (the iOS build only); another tap hides it. The button is there unless Macro Bar is Never. |
| Lock Panels | on | The chat window, party list, vitals, target, cast bar, pending action, macro bar and status icons (from the left of the top row) stay where this layout puts them, whatever was saved before. Sideways the battle menu stays too. Off, they can be dragged and a saved place is used again. It needs a client whose panels have `locked`. |
| Command Rows in the Battle Menu | 2 | 1, 2, 3 or All, on a screen held upright. With more commands than fit, the last place is More, which opens the rest under the others. |
| Command Rows Sideways | 1 | The same on a screen held sideways, where every row hides more of the world. |
| Suggestions in the Battle Menu | 4 | The most rows a mod such as Battle Suggestions may put over the battle menu's commands, two to a row (four on a wide sideways screen): All, 4, 3, 2, 1 or None. It needs a client whose battle menu has the `suggestions` property; on another the setting does nothing. |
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
