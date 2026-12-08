# rx_display_player_stats: Kills, kill streak and deaths on screen

A port of Resxt's [`small_scripts/display_player_stats.gsc`](../../small_scripts/display_player_stats.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Shows the player's kill streak, kills and deaths at the top of the screen. From the first spawn a red line at the top
centre: "KILLS: n | KILLSTREAK: n | DEATHS: n", updated as you play.

## Changes from the PC script

- Font scale 1.0 instead of 0.65, with the offsets scaled to match: kills x -49 to -75.5, deaths x 56.5 to 87, all three
  lines y 7.5 to 11.5 (see Fixes).

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_display_player_stats\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_display_player_stats/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_display_player_stats"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.

## Fixes

- The text was too small to read on a TV. Cause: the original draws it at font scale 0.65. Fix: font scale 1.0, with
  the offsets scaled to match.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
