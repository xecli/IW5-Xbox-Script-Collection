# rx_one_in_the_chamber: One in the Chamber

A port of Resxt's [`gamemodes/one_in_the_chamber.gsc`](../../gamemodes/one_in_the_chamber.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

One in the Chamber: a random weapon type per match, one bullet, one hit kills; a kill gives a bullet. Weapon drops are
blocked. The knife always works.

## Dvars

- `rx_autoclass` (default 1): 1 picks the first default class for every player and skips the class screen; 0 leaves
  the class screen.
- `rx_lockclass` (default 1): 1 refuses a later Change Class ("Class changes are off in this mode"); 0 allows it. Read
  at map start.

The script also sets `scr_<mode>_scorelimit` and `scorelimit`.

## Changes from the PC script

- One bullet per kill in every game type: the port counts kills (`pers["kills"]`). The original adds the score gained
  divided by 50, which gives two bullets for a Team Deathmatch kill (see Fixes).
- The reload and kill handlers wait one server frame (0.05 s) before they act; a second such event in that frame is not
  seen, so two kills with one bullet count as one.
- The six Intervention and AK-74u entries are taken out of the weapon lists: the console game does not have them.
- The call to Bot Warfare's `botGiveLoadout` is commented out.
- Added: the choose-class screen is skipped and a later Change Class is refused (dvars `rx_autoclass` and
  `rx_lockclass`, see Dvars).

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_one_in_the_chamber\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_one_in_the_chamber/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_one_in_the_chamber"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Pick Free-for-all in the lobby, not the game's own One in the Chamber mode.
- If `replacefunc` is refused (`codxe.log` says why), class and team menus stay available.
- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.

## Fixes

- A class picked in the first seconds after a spawn was given despite the class lock. Cause: the game gives the new
  loadout at once in the spawn grace period. Fix: the pick is refused before the game's class choice runs.
- The class could still be changed before the pre-match timer started. Cause: a player was locked only once the port
  had seen their team, and the host's threads never started. Fix: a player is locked as soon as they have a class, until
  they change team.
- A Team Deathmatch kill gave two bullets. Cause: the original counts points (50 per kill in Free-for-all, 100 in Team
  Deathmatch). Fix: the port counts kills: one bullet per kill.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
