# Mobile Skin for vana-client

A look for [vana-client](https://github.com/lenonk/vana-client)'s modern interface on a small screen. The windows
and HUD panels become flat navy plates with a thin bronze line and gently rounded corners, the bars become pills,
buttons and text fields lose their ornament, the chat window's tabs become labels with a rule under the open one,
and the text is sized for a phone held in the hand (15 points for body text).

It is a skin and nothing else: it changes how the interface is drawn while the mod is loaded, and unloading it
gives the client's own look back. It reads nothing from the game and sends nothing.

The look is the one drawn on the design board "vana-client phone UI (iPhone Duo)". It was made for the iOS build of
the client on an upright phone screen, but nothing in it is tied to a phone: it works on any screen.

## What it needs

The mod uses skin calls that upstream vana-client does not have yet: `ui.skin.style`, `ui.skin.metric`, the
`slice` field of `ui.skin.sprite`, and the `party_self` piece of `ui.native.hide`. They are on branches of the
fork `delphyne/vana-client` (`modern-skin-colours`, `modern-skin-metrics`, `modern-skin-styles`, `modern-skin-tabs`
and `modern-party-self`) and in its `ios` branch. On a client without them the mod changes nothing and writes one
warning to the client's log.

The phone's layout (the compact party list, the vitals strip, the larger touch targets) is the client's, switched
on in Settings > Interface (Touch Targets, Compact Party, Macro Bar) or always on in the iOS build. This mod is only
the look that goes with it.

## Installing

```
make install
```

links this folder into the client's mods folder as `skin-mobile`. Then, in the client: Config > Settings > Mods,
switch on Mobile Skin and allow its one permission (`ui.native`, which is what lets a mod change the interface's
look). `make uninstall` removes the link.

For the iOS build, the workspace's `make ios-sync` (or `make ios-sim-sync`) copies this Mac's mods to the phone.

## Settings

In the Mods window, on the mod's page:

| Setting | Default | What it does |
| --- | --- | --- |
| Your Row in the Party List | off | Off, the party list is the other members only: your HP, MP and TP are the strip over the chat window (with Compact Party on). On, your character is the list's first row as well. |
| Text Size | Standard | Small, Standard or Large: 14, 15 or 17 points for body text, with small print and titles to match. |
| Plate Opacity | 88% | How solid the plates are. The client's own Panel Opacity still applies over it. |

A change takes effect at once.

## Changing the look

- The colours, sizes and the list of replaced sprites are in `lib/look.lua`.
- The sprites in `art/` are drawn by `tools/make_art.py` (the standard library only); change a colour there and run
  `make art`. The PNGs are committed, so the mod has no build step.
- `make shot` draws the interface in this look without the game, into `build/shots/`: the HUD, Settings, Mods and
  the kit's controls at a phone's upright screen. It needs a vana-client built from a branch with
  `modern-shot --skin` (`make shot VANA_CLIENT=/path/to/vana-client`).

## Not done, and not seen

- Nothing here has been seen in a running client. The look was checked in `modern-shot` pictures only.
- Icons (jobs, status effects, menu icons) are the client's own.
- The round touch buttons of the iOS build are drawn by the client, not by this skin.
- The typefaces are the client's (Fira Sans and Inter), which are the board's too.

## Licence

BSD 3-clause; see `LICENSE`.
