# rx_chaos: Chaos

A port of Resxt's [`gamemodes/chaos.gsc`](../../gamemodes/chaos.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Chaos: everyone has random weapons whose shots are explosive projectiles; high jump, fast movement, low gravity.
Weapons and projectiles change with the leading score. Each shot fires a rocket, AC-130 shell or similar instead of a
bullet; direct bullet hits and your own explosions do no damage.

## Dvars

- `rx_autoclass` (default 1): 1 picks the first default class for every player and skips the class screen; 0 leaves
  the class screen.
- `rx_lockclass` (default 1): 1 refuses a later Change Class ("Class changes are off in this mode"); 0 allows it. Read
  at map start.

The script also sets `player_sustainAmmo`, `jump_height`, `g_speed`, `g_gravity`, `jump_slowdownEnable`,
`bg_fallDamageMinHeight`, `bg_fallDamageMaxHeight`, `scr_<mode>_scorelimit` and `scr_<mode>_timelimit`; they stay set
until the game is restarted.

## Changes from the PC script

- Fall damage is switched off with the stock dvars `bg_fallDamageMinHeight` (9998) and `bg_fallDamageMaxHeight` (9999).
  The original's `jump_disableFallDamage`, `jump_autoBunnyHop`, `g_playerCollision` and `g_playerEjection` are still
  set, but only Plutonium has them.
- The explosive shot and the ammo refill run one server frame (0.05 s) after the fire or reload event instead of inside
  it.
- Two debug `Print` lines that read `pers["clientData"]` (set by a PC server tool) are removed.
- The four Intervention entries are taken out of the sniper weapon list: the console game does not have it.
- Added: the choose-class screen is skipped and a later Change Class is refused (dvars `rx_autoclass` and
  `rx_lockclass`, see Dvars).

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_chaos\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_chaos/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_chaos"]}` (up to four),
and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- If `replacefunc` is refused (`codxe.log` says why), class and team menus stay available and explosive kills do not
  count towards streaks.
- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.

## Fixes

- A class picked in the first seconds after a spawn was given despite the class lock. Cause: the game gives the new
  loadout at once in the spawn grace period. Fix: the pick is refused before the game's class choice runs.
- The class could still be changed before the pre-match timer started. Cause: a player was locked only once the port
  had seen their team, and the host's threads never started. Fix: a player is locked as soon as they have a class, until
  they change team.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
