# rx_give_perks_on_spawn: Quickdraw and Sleight of Hand at every spawn

A port of Resxt's [`small_scripts/give_perks_on_spawn.gsc`](../../small_scripts/give_perks_on_spawn.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Gives Quickdraw and Sleight of Hand (both with their Pro perk) at every spawn. Pick a class without Quickdraw or
Sleight of Hand: aiming and reloading are still fast.

## Changes from the PC script

No changes apart from the ones all ports share; see [PORTS.md](../PORTS.md).

## Install

Copy `_codxe\games\iw5\mods\rx_give_perks_on_spawn\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_give_perks_on_spawn/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_give_perks_on_spawn"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- A class that already has Quickdraw or Sleight of Hand keeps it as it is: if that perk is not Pro, the script does
  not add the Pro part.
- Every player gets the perks, bots included, in every mode.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
