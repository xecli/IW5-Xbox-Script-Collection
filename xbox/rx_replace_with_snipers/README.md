# rx_replace_with_snipers: Snipers only

A port of Resxt's
[`replace_weapon_on_spawn/replace_with_snipers.gsc`](../../replace_weapon_on_spawn/replace_with_snipers.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Replaces the class weapons with a random bolt-action sniper rifle (L118A or MSR, extended mags) and nothing else: no
secondary, no grenades. For bots only by default.

## Dvars

- `rx_autoclass` (default 1): 1 picks the first default class for every player and skips the class screen; 0 leaves
  the class screen.
- `rx_lockclass` (default 1): 1 refuses a later Change Class ("Class changes are off in this mode"); 0 allows it. Read
  at map start.

## Changes from the PC script

- The Intervention (`iw5_cheytac_mp`) is taken out of the rifle list: the console game does not have it.
- Added: the choose-class screen is skipped and a later Change Class is refused (dvars `rx_autoclass` and
  `rx_lockclass`), but only when `level.rws_applies_to` is 1 or 2. With the default 0 (bots only) players pick and
  change their class as usual.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_replace_with_snipers\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_replace_with_snipers/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_replace_with_snipers"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Who gets the rifles is `level.rws_applies_to` in the source (0 bots, 1 players, 2 everyone); change it and rebuild.
- The Intervention is left out of the list (a Plutonium weapon).
- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players. So with the
  default the port does nothing without Bot Warfare.

## Fixes

- A class picked in the first seconds after a spawn was given despite the class lock. Cause: the game gives the new
  loadout at once in the spawn grace period. Fix: the pick is refused before the game's class choice runs.
- The class could still be changed before the pre-match timer started. Cause: a player was locked only once the port
  had seen their team, and the host's threads never started. Fix: a player is locked as soon as they have a class, until
  they change team.
- With the default (bots only) the player's class screen was still skipped and locked. Cause: the class rules applied
  whatever `level.rws_applies_to` said. Fix: they apply only when the rifles replace the players' loadouts too.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
