# rx_gun_game: Gun Game

A port of Resxt's [`gamemodes/gun_game.gsc`](../../gamemodes/gun_game.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Gun Game with random weapons, attachments and camos drawn for each match; a kill gives the next weapon; the weapon
list and the progress are shown on screen. Pick Free-for-all in the lobby (not the game's own Gun Game mode): everyone
starts with weapon 1; each kill swaps to the next; the last kill ends the match.

## Dvars

- `rx_autoclass` (default 1): 1 picks the first default class for every player and skips the class screen; 0 leaves
  the class screen.
- `rx_lockclass` (default 1): 1 refuses a later Change Class ("Class changes are off in this mode"); 0 allows it. Read
  at map start.

The script also sets `scr_<mode>_scorelimit`, `scr_<mode>_timelimit`, `scorelimit` and `timelimit`.

## Changes from the PC script

- The number of weapons drawn is limited to what the lists hold (48; the original asks for 50), and a draw takes a
  repeat after 500 tries (see Fixes).
- The AK-74u and the Intervention are taken out of the SMG and sniper lists: the console game does not have them.
- The debug helper that gave the next weapon on any chat line is not started: there is no chat.
- The reload and kill handlers wait one server frame (0.05 s) before they act; a second such event in that frame is not
  seen, so two kills with one bullet count as one.
- The progress line uses font scale 1.0 at y 11.5 instead of 0.65 at y 7.5.
- Added: the choose-class screen is skipped and a later Change Class is refused (dvars `rx_autoclass` and
  `rx_lockclass`, see Dvars).

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_gun_game\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_gun_game/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_gun_game"]}` (up to
four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Pick Free-for-all (or Team Deathmatch) in the lobby. Do not pick the game's own Gun Game mode: its script runs its
  own weapon ladder at the same time.
- If `replacefunc` is refused (`codxe.log` says why), class and team menus stay available.
- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.

## Fixes

- The map never finished loading. Cause: the original draws 50 different weapons from lists that hold 48 on the Xbox,
  so the loop never ended. Fix: the draw is limited to the size of the lists.
- A class picked in the first seconds after a spawn was given despite the class lock. Cause: the game gives the new
  loadout at once in the spawn grace period. Fix: the pick is refused before the game's class choice runs.
- The class could still be changed before the pre-match timer started. Cause: a player was locked only once the port
  had seen their team, and the host's threads never started. Fix: a player is locked as soon as they have a class, until
  they change team.
- The text was too small to read on a TV. Cause: the original draws it at font scale 0.65. Fix: font scale 1.0, with
  the offsets scaled to match.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
