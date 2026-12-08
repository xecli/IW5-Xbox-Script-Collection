# rx_kamikaze: Kamikaze

A port of Resxt's [`gamemodes/kamikaze.gsc`](../../gamemodes/kamikaze.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Kamikaze: every player carries the C4 detonator and explodes to kill others; high jump, fast movement. Kills make the
blast larger and the wait between blasts shorter. Press the fire button near enemies: you explode, they die and you
respawn.

## Dvars

- `rx_kamikaze_bots` (default 1): 1 lets Bot Warfare bots detonate when an enemy is in their blast radius; 0 stops
  them.
- `rx_autoclass` (default 1): 1 picks the first default class for every player and skips the class screen; 0 leaves
  the class screen.
- `rx_lockclass` (default 1): 1 refuses a later Change Class ("Class changes are off in this mode"); 0 allows it. Read
  at map start.

The script also sets `player_sustainAmmo`, `jump_height`, `g_speed`, `g_gravity`, `jump_slowdownEnable`,
`bg_fallDamageMinHeight`, `bg_fallDamageMaxHeight`, `scr_<mode>_scorelimit` and `scr_<mode>_timelimit`; they stay set
until the game is restarted.

## Changes from the PC script

- Fall damage is switched off with the stock dvars `bg_fallDamageMinHeight` (9998) and `bg_fallDamageMaxHeight` (9999).
  The original's `jump_disableFallDamage`, `jump_autoBunnyHop`, `g_playerCollision` and `g_playerEjection` are still
  set, but only Plutonium has them.
- The blast runs one server frame (0.05 s) after the detonator press instead of inside the button event.
- Added for bots: a Bot Warfare bot detonates when a living enemy is within nine tenths of its blast radius, after a
  random 0.1 to 0.4 s (dvar `rx_kamikaze_bots`). The original bots never detonate.
- The two lines at the top use font scale 1.0 instead of 0.65: y 7.5 to 11.5 and 18.75 to 28.75.
- Added: the choose-class screen is skipped and a later Change Class is refused (dvars `rx_autoclass` and
  `rx_lockclass`, see Dvars).

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_kamikaze\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_kamikaze/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_kamikaze"]}` (up to
four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- If `replacefunc` is refused (`codxe.log` says why), class and team menus stay available.
- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.
- Bot Warfare bots detonate when an enemy is in their blast radius; how well they close in depends on Bot Warfare's
  movement.

## Fixes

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
