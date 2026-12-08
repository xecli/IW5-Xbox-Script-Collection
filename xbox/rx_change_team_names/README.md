# rx_change_team_names: Custom team names

A port of Resxt's [`small_scripts/change_team_names.gsc`](../../small_scripts/change_team_names.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Sets custom team names by game mode: "Team #1" and "Team #2" in Team Deathmatch, "Solo" in Free-for-all, "Infected"
and "Survivors" in Infected. The banner at spawn shows the same names.

## Dvars

The script also sets `g_TeamName_Axis` and `g_TeamName_Allies`.

## Changes from the PC script

- Also sets `game["strings"]["axis_name"]` and `game["strings"]["allies_name"]`, so the banner at spawn shows the new
  names (see Fixes).

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_change_team_names\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_change_team_names/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_change_team_names"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- The names on the scoreboard and in the team menu: not tried on a console yet.
- The names last for one match; the next match without the mod shows the faction names again.

## Fixes

- The spawn banner still showed the faction name. Cause: the banner does not read the team name dvars. Fix: the port
  sets the banner's strings too.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
