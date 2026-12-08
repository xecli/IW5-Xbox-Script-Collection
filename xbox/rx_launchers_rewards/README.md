# rx_launchers_rewards: Kill streak rewards for launcher classes

A port of Resxt's
[`custom_killstreaks_rewards/launchers_weapons_rewards.gsc`](../../custom_killstreaks_rewards/launchers_weapons_rewards.gsc)
from [Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt.
Their repository has no licence file.

## What it does

Kill streak rewards for launcher classes: 5 kills M320, 10 RPG, 15 AC-130 40 mm, 25 AC-130 105 mm, 35 the spawn weapon
again; then the cycle restarts. Removes the spawn protection against streaks. Spawn with a class that has a launcher
(SMAW, RPG, M320, XM25 or Javelin) and get kills without dying.

## Changes from the PC script

- The rewards start when the spawn loadout holds a launcher (SMAW, RPG, M320, XM25 or Javelin, also with attachment or
  camo suffixes) as primary or secondary. The original needs the launcher in hand at spawn. The reward at 35 kills is
  the launcher found (see Fixes).

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_launchers_rewards\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_launchers_rewards/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_launchers_rewards"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- The rewards start when the spawn loadout holds a launcher in any slot, and the reward at 35 kills is that launcher.
  The original wanted a launcher in hand at spawn, which no MW3 class has.
- If `replacefunc` is refused (`codxe.log` says why), AC-130 kills do not count towards the streak.
- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.

## Fixes

- The rewards never started. Cause: the original wants a launcher in hand at spawn, but on MW3 a launcher is always
  the secondary. Fix: the rewards start when the loadout holds a launcher in any slot.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
