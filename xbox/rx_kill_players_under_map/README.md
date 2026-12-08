# rx_kill_players_under_map: Kill players under the map

A port of Resxt's [`small_scripts/kill_players_under_map.gsc`](../../small_scripts/kill_players_under_map.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Kills players who get below a height set per map. Nothing happens on a stock map, because no heights are set for them.

## Dvars

- `rx_undermap_show` (default 0): 1 shows your own height in the message feed twice a second.

## Changes from the PC script

- The `Print` of the height every frame (PC console only) is replaced by "z <height>" in the message feed twice a
  second, only when the new dvar `rx_undermap_show` is 1.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_kill_players_under_map\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_kill_players_under_map/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_kill_players_under_map"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Heights are set only for two Plutonium custom maps (`mp_showdown_sh`, `mp_bog`). Add your own in
  `GetOutOfMapValue()` and rebuild; `rx_undermap_show 1` shows your height.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
