# rx_kill_stuck_bots: Kill stuck bots

A port of Resxt's [`small_scripts/kill_stuck_bots.gsc`](../../small_scripts/kill_stuck_bots.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Kills a bot that got no kill and did not die for 30 seconds. With Bot Warfare bots: a bot stuck in a corner dies after
30 seconds and respawns.

## Changes from the PC script

No changes apart from the ones all ports share; see [PORTS.md](../PORTS.md).

## Install

Copy `_codxe\games\iw5\mods\rx_kill_stuck_bots\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_kill_stuck_bots/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_kill_stuck_bots"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Does nothing without Bot Warfare as a base mod: only its bots count as bots.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
