# rx_remove_heavy_weapon_slow: No slowdown with heavy weapons

A port of Resxt's [`small_scripts/remove_heavy_weapon_slow.gsc`](../../small_scripts/remove_heavy_weapon_slow.gsc)
from [Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt.
Their repository has no licence file.

## What it does

Players with a heavy weapon (LMG, heavy sniper) move at normal speed. Pick an LMG class: you run as fast as with a
rifle, also after switching weapons.

## Changes from the PC script

No changes apart from the ones all ports share; see [PORTS.md](../PORTS.md).

## Install

Copy `_codxe\games\iw5\mods\rx_remove_heavy_weapon_slow\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_remove_heavy_weapon_slow/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_remove_heavy_weapon_slow"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- It sets every player's move speed back to normal after each spawn and weapon switch. Anything else that changes a
  player's move speed, such as another mod, is undone at the next weapon switch.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
