# rx_disable_nuke_killstreak: No M.O.A.B. from kills

A port of Resxt's [`small_scripts/disable_nuke_killstreak.gsc`](../../small_scripts/disable_nuke_killstreak.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Players can no longer earn the M.O.A.B. by kills. At 25 kills without dying (24 with Hardline) nothing is given.

## Changes from the PC script

No changes apart from the ones all ports share; see [PORTS.md](../PORTS.md).

## Install

Copy `_codxe\games\iw5\mods\rx_disable_nuke_killstreak\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_disable_nuke_killstreak/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_disable_nuke_killstreak"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- The M.O.A.B. can still be picked as a killstreak in a class; it just never arrives.
- It only stops the kill count. A M.O.A.B. given in another way, for example by another mod or a mod menu, still
  works.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
