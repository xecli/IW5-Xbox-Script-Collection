# rx_anti_hardscope: No hardscoping

A port of Resxt's [`small_scripts/anti_hardscope.gsc`](../../small_scripts/anti_hardscope.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Stops players from holding a scope: after 0.65 s fully aimed the aim is dropped. "Hardscoping is not allowed" appears,
and aiming works again once the aim button is released.

## Changes from the PC script

No changes apart from the ones all ports share; see [PORTS.md](../PORTS.md).

## Install

Copy `_codxe\games\iw5\mods\rx_anti_hardscope\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_anti_hardscope/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_anti_hardscope"]}` (up
to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- It works on every weapon, not only sniper rifles: aiming down the sights of any gun for 0.65 s drops the aim.
- Bots are not left out: Resxt's Bot Warfare check is kept commented out, as in the PC script, so Bot Warfare bots
  lose their aim the same way.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
