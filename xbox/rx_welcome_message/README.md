# rx_welcome_message: Welcome message

A port of Resxt's [`small_scripts/welcome_message.gsc`](../../small_scripts/welcome_message.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Shows a three line welcome splash with an icon at a player's first spawn. At your first spawn: the prestige 10 icon,
"Welcome <name>", "Enjoy your game on <map>" and a third line, with the level-up sound, for 7 seconds.

## Changes from the PC script

- Line 2 uses the dvar `mapname` instead of Plutonium's `party_mapname`.
- Line 3 "Join our Discord at discord.gg/plutonium" is "Ported from Plutonium scripts by Resxt".
- The icon `rank_prestige10` is also precached in a new `main()`.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_welcome_message\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_welcome_message/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_welcome_message"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.

## Fixes

- Risk of a freeze where the script uses a vector constant such as `( 0, 0, 0 )`. Cause: gsc-tool 1.4.10 compiles
  vector constants in a way the game can free by mistake. Fix: the build patches them with
  `shared-tools/fix_vectors.py`.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
