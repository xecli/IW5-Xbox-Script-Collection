# rx_auto_weapons_rewards: Gun game by total kills

A port of Resxt's
[`custom_killstreaks_rewards/automatic_weapons_rewards.gsc`](../../custom_killstreaks_rewards/automatic_weapons_rewards.gsc)
from [Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt.
Their repository has no licence file.

## What it does

Gun game by total kills: random weapons are drawn for the match and a player gets the next one every 10 kills; the
last tier (70 kills) is the AC-130 25 mm. Score limit 80 kills, 10 minutes. Free-for-all or Team Deathmatch: right
after each spawn your class weapons are taken and you hold the match's weapon for your kill count (a rifle, SMG or LMG
with reflex sight and silencer, the same for everyone at the same count) plus a tactical insertion, nothing else.

## Dvars

- `rx_awr_any_class` (default 1): 1 gives the rewards with any spawn weapon; 0 only with `iw5_m4_mp_shotgun_thermal`,
  as in the original.
- `rx_autoclass` (default 1): 1 picks the first default class for every player and skips the class screen; 0 leaves
  the class screen.
- `rx_lockclass` (default 1): 1 refuses a later Change Class ("Class changes are off in this mode"); 0 allows it. Read
  at map start.

The script also sets `scr_<mode>_scorelimit`, `scr_<mode>_timelimit`, `scorelimit` and `timelimit`.

## Changes from the PC script

- Added dvar `rx_awr_any_class` (default 1): the rewards start with any spawn weapon. The original only starts them for
  a player who spawns with `iw5_m4_mp_shotgun_thermal`, the class its servers force; 0 brings that check back.
- Added: the choose-class screen is skipped and a later Change Class is refused (dvars `rx_autoclass` and
  `rx_lockclass`, see Dvars).
- The AK-74u (`iw5_ak74u_mp_reflexsmg_silencer`) is taken out of the weapon list: the console game does not have it.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_auto_weapons_rewards\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_auto_weapons_rewards/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_auto_weapons_rewards"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Kill-based modes only, as in the original.
- If `replacefunc` is refused (`codxe.log` says why), AC-130 kills do not count towards the next weapon.
- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.
- The swap at a new tier only happens while the player holds the previous tier's weapon.

## Fixes

- The match looked like plain Team Deathmatch. Cause: the original rewards only players who spawn with one class
  weapon its servers force. Fix: any spawn weapon is accepted (dvar `rx_awr_any_class`).
- A class picked in the first seconds after a spawn was given despite the class lock. Cause: the game gives the new
  loadout at once in the spawn grace period. Fix: the pick is refused before the game's class choice runs.
- The class could still be changed before the pre-match timer started. Cause: a player was locked only once the port
  had seen their team, and the host's threads never started. Fix: a player is locked as soon as they have a class, until
  they change team.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
