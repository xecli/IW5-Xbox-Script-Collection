# rx_mapvote: Map and mode vote

A port of Resxt's [`mapvote/mapvote.gsc`](../../mapvote/mapvote.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file. Resxt's map vote is inspired by [LastDemon99's
IW5_VoteSystem](https://github.com/LastDemon99/IW5-Sripts/tree/main/GSC/VoteSystem); thanks to them too.

## What it does

A map and mode vote on screen at the end of the match; the winner is announced and preset for the lobby. After the
final killcam the screen blurs and a list of maps (left) and modes (right) with vote counts and a 30 s timer appears.

## Controls

RT moves down, LT moves up, RB votes and X takes the vote back.

## Dvars

- `mapvote_enable` (default 1): 0 switches the vote off.
- `mapvote_debug` (default 0): 1 opens the vote 3 seconds into the match.
- `mapvote_maps` (default the 16 disc maps): the maps to vote on, as "Name,mp_name:Name,mp_name".
- `mapvote_modes` (default "Team Deathmatch,war:Domination,dom"): the modes, as "Name,gametype:Name,gametype" (game
  types, not DSR names).
- `mapvote_default_rotation_maps` (default "mp_dome:mp_hardhat:mp_seatown"): the maps of the default rotation.
- `mapvote_default_rotation_modes` (default "war"): the modes of the default rotation.

The other 19 `mapvote_*` dvars (limits, colours, sounds, vote time, blur, spacing, default rotation) work as in the
[original README](../../mapvote/README.md).

## Changes from the PC script

- No map is loaded: the original runs `load_dsr` and `map` through `cmdexec`. The port sets `g_gametype`, `ui_gametype`
  and `ui_mapname`, shows "Next map: <name>" and lets the match end; the host starts the next match from the lobby. With
  `mapvote_debug 1` the port ends the match itself.
- Modes are game types instead of DSR names. Changed defaults: `mapvote_modes` "Team Deathmatch,war:Domination,dom" (was
  `TDM_default` and `DOM_default`), `mapvote_maps` the 16 disc maps (Plutonium's extra maps removed),
  `mapvote_default_rotation_maps` "mp_dome:mp_hardhat:mp_seatown" (was "mp_dome:mp_nuked:mp_rust") and
  `mapvote_default_rotation_modes` "war" (was "TDM_default").
- RB votes instead of A (`+gostand`). The help line names only controller buttons; the original also named the PC bind
  `+toggleads_throw`.
- The buttons are registered when a player connects and are also read directly, with a 0.2 s guard against counting a
  press twice. A vote input is handled one server frame after the button.
- The vote menu is built one row per server frame; the inputs and the timer start when it is complete.
- The vote counts and the timer are not archived HUD elements, and leftover end-of-match texts (also the line of
  `rx_display_player_stats`) are removed before the vote opens (see Fixes).
- Once a vote has run in a match, the end of the match does not start a second one at the final killcam.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_mapvote\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_mapvote/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_mapvote"]}` (up to
four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- A script cannot load a map on the console. The port shows "Next map: <name>", presets the voted map and mode for the
  lobby and lets the match end; the host starts the next match from the lobby.
- The default map list is the 16 maps on the disc. Add DLC or custom maps with `mapvote_maps`.

## Fixes

- Risk of a freeze where the script uses a vector constant such as `( 0, 0, 0 )`. Cause: gsc-tool 1.4.10 compiles
  vector constants in a way the game can free by mistake. Fix: the build patches them with
  `shared-tools/fix_vectors.py`.
- The help line showed "Unbound" for one button. Cause: it named a PC key bind that has no Xbox binding. Fix: it names
  only controller buttons.
- With `mapvote_debug 1` a second vote started after the first. Cause: the end of the match ran the vote again at the
  final killcam. Fix: no second vote once a vote has run in the match.
- In a full match the vote opened but took no input. Cause: the game sends each player a limited number of HUD
  elements, and the vote used them up. Fix: the vote uses fewer elements of each kind and removes leftover end-of-match
  texts first.
- A did not vote. Cause: the game sent no button event for A after a long match. Fix: RB votes, and the buttons are
  also read directly.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
