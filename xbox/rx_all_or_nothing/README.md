# rx_all_or_nothing: All or Nothing

A port of Resxt's [`gamemodes/all_or_nothing.gsc`](../../gamemodes/all_or_nothing.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

All or Nothing: a USP .45 with no ammo and a throwing knife; Scavenger after the first kill (specialist streak). 20
kills to win. Every spawn: empty USP .45 with tactical knife, one throwing knife, fixed perks.

## Dvars

- `rx_autoclass` (default 1): 1 picks the first default class for every player and skips the class screen; 0 leaves
  the class screen.
- `rx_lockclass` (default 1): 1 refuses a later Change Class ("Class changes are off in this mode"); 0 allows it. Read
  at map start.

The script also sets `scr_<mode>_scorelimit` and `scorelimit`.

## Changes from the PC script

- Added: the choose-class screen is skipped and a later Change Class is refused (dvars `rx_autoclass` and
  `rx_lockclass`, see Dvars).

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_all_or_nothing\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_all_or_nothing/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_all_or_nothing"]}` (up
to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Score limits are set for Free-for-all and Team Deathmatch.
- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.
- The `bots_play_*` dvars it sets are Bot Warfare's and do nothing without it.

## Fixes

- A class picked in the first seconds after a spawn was given despite the class lock. Cause: the game gives the new
  loadout at once in the spawn grace period. Fix: the pick is refused before the game's class choice runs.
- The class could still be changed before the pre-match timer started. Cause: a player was locked only once the port
  had seen their team, and the host's threads never started. Fix: a player is locked as soon as they have a class, until
  they change team.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
