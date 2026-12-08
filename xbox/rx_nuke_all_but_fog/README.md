# rx_nuke_all_but_fog: M.O.A.B. with only the flash and fog

A port of Resxt's
[`disable_nuke_effects/disable_nuke_effects_all_but_fog.gsc`](../../disable_nuke_effects/disable_nuke_effects_all_but_fog.gsc)
from [Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt.
Their repository has no licence file.

## What it does

No vision change, no slow motion and no EMP; the flash and fog stay.

## Changes from the PC script

- The replacement of `nukeEffects` also sets `level.nukedetonated = 1`, as the TU24 function does.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_nuke_all_but_fog\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_nuke_all_but_fog/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_nuke_all_but_fog"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Load only one of the five `rx_nuke_*` mods at a time: they replace the same functions.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
