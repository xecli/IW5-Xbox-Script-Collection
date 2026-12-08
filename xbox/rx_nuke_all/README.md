# rx_nuke_all: M.O.A.B. without its effects

A port of Resxt's
[`disable_nuke_effects/disable_nuke_effects_all.gsc`](../../disable_nuke_effects/disable_nuke_effects_all.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

No vision change, no slow motion, no EMP and no flash or fog: the M.O.A.B. only kills.

## Changes from the PC script

No changes apart from the ones all ports share; see [PORTS.md](../PORTS.md).

## Install

Copy `_codxe\games\iw5\mods\rx_nuke_all\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_nuke_all/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_nuke_all"]}` (up to
four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Load only one of the five `rx_nuke_*` mods at a time: they replace the same functions.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
