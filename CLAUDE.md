# Working in this repo

- The repo root is the mod folder (`mod.toml`, `init.lua`, `lib/`). `make install` links it into the client's
  mods folder as `skin-mobile` (`~/Library/Application Support/vana-client/mods/skin-mobile` on macOS,
  `~/.local/share/vana-client/mods/skin-mobile` on Linux), so an edit is live after `/lua reload skin-mobile` in
  game; tell the user when one is needed.
- `make check` before handing over: Lua syntax and stray globals on every Lua file, `tools/check.py` on `mod.toml`,
  then the tests. The host's Lua may be 5.5; the client runs 5.4: avoid 5.5-only syntax.
- The layout is data in `lib/look.lua` (Lua's own names only; check-globals enforces it), tested in
  `test/test_lib.lua`; `init.lua` is the glue to the client's API, and `test/test_init.lua` runs it against
  stand-ins.
- This mod is sizes and layout only: text sizes, touch spacing, where panels stand, corner avoidance. A look
  (borders, fills, colours, fonts, art) belongs to `../vana-client-skin-flat` or `../vana-client-skin-vanadiel`; do
  not add one here (the user, 2026-12-10).
- The API is vana-client's: `../vana-client/docs/modding/reference/ui.skin.md` and `ui.native.md`. The calls this
  mod needs are not upstream yet (README, "What it needs"); the workspace handoff
  `../vana-client-workspace/handoffs/2026-11-27-modern-ui-skin.md` tracks the branches.
- The layout's source is the design board (the workspace's `handoffs/2026-12-07-phone-ui.md` has its link). When the
  board and this mod differ, the user decides which is right.
- `make shot` is how a change is looked at without the game. It needs a vana-client with `modern-shot --skin`; the
  workspace's handoff says which worktree has one built.
- The layout-only split has not been seen in a running client. Say so until the user has.
- The sibling skins (`../vana-client-skin-flat`, `../vana-client-skin-compact`, `../vana-client-skin-vanadiel`) share this layout: keep the
  Makefile, `tools/check.py`, `tools/check-globals.sh` and `test/run.lua` in step.
- The client logs to `vana-client.log` in its data folder (Lua errors included).
