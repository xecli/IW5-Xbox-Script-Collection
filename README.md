<p align="center"><img src="docs/images/header.png" width="888" alt="IW5 Xbox Script Collection v1.0.0: 34 ports of Resxt's Plutonium IW5 scripts for MW3 on the Xbox 360"></p>

<p align="center">
  <a href="https://github.com/xecli/IW5-Xbox-Script-Collection/releases"><img src="docs/images/badge-release.svg" alt="Release v1.0.0"></a>
  <a href="#what-you-need"><img src="docs/images/badge-platform.svg" alt="Platform: Xbox 360, MW3 TU24"></a>
  <a href="#licence"><img src="docs/images/badge-licence.svg" alt="Licence: no licence file"></a>
</p>

<p align="center">
  <a href="https://discord.gg/7fyndzCjkk"><img src="docs/images/button-discord.svg" width="250" height="40" alt="Join us on Discord"></a>
  <a href="https://www.patreon.com/c/XeCLI"><img src="docs/images/button-patreon.svg" width="250" height="40" alt="Support us on Patreon"></a>
  <a href="https://x.com/saveeditors"><img src="docs/images/button-x.svg" width="250" height="40" alt="Follow us on X: @saveeditors"></a>
</p>

# IW5 Xbox Script Collection

**v1.0.0**: 34 ports, for CodXe IW5 v1.0.0 (Modern Warfare 3 multiplayer, Xbox 360, TU24)

Game modes and gameplay scripts for Call of Duty: Modern Warfare 3 on the Xbox 360: Gun Game, One in the Chamber,
Chaos, a map vote at the end of the match, an on-screen menu for the host, nuke and kill streak options, and a set of
small rule changes. Each one is a small mod you turn on by name.

These are Xbox 360 ports of **Resxt's Plutonium IW5 scripts**. The scripts are Resxt's work; the Xbox 360 ports
are by XeCLI. They run as mods for
[CodXe IW5](https://github.com/xecli/codxe/tree/iw5).

## What you need

- An Xbox 360 that runs unsigned code (RGH, JTAG or a development kit).
- Call of Duty: Modern Warfare 3 with **title update 24** (TU24).
- [CodXe IW5](https://github.com/xecli/codxe/tree/iw5) v1.0.0 or later, installed and working.
- Optional: [Bot Warfare SE 2.4.1-XenonSE](https://github.com/xecli/iw5-bot-warfare-xenon/tree/xenonse), to play the
  modes against bots.

The ports are for Private Match, System Link and Split Screen. Bots need Private Match or System Link.

> [!WARNING]
> Never play public matches with them; signed in, use Private Match only. Read the
> [Xbox Live note](https://github.com/xecli/codxe/tree/iw5#xbox-live) in the CodXe IW5 README before you sign in.

## Install

1. Download `iw5-xbox-script-collection-mods-v1.0.0.zip` from the
   [Releases page](https://github.com/xecli/IW5-Xbox-Script-Collection/releases). It holds every port.
2. Copy its `_codxe` folder into the game folder, for example `Hdd:\Games\Modern Warfare 3\`, and let it merge with
   the one that is there. Each port is a folder under `_codxe\games\iw5\mods\`; you can also copy only the ones you
   want.
3. Add the port you want to `base_mods` in `_codxe\games\iw5\codxe.json`, next to the mods you already load:

   ```json
   {
     "base_mods": ["bot_warfare", "rx_gun_game"],
     "active_mod": ""
   }
   ```

4. Start the game again.

A port that is not named in `codxe.json` does nothing, so all 34 folders can stay on the console. `base_mods` takes
up to four mods at once. To turn a port off, take its name out of the list.

### Setups to try

- **Gun Game against bots:** `"base_mods": ["bot_warfare", "rx_gun_game"]`. Pick Free-for-all in the lobby, start
  the match, and add bots with d-pad down.
- **A map vote after every match:** `"base_mods": ["bot_warfare", "rx_mapvote"]`. After the final killcam everyone
  votes for the next map and mode with LT, RT and RB.
- **A host menu:** `"base_mods": ["rx_menu_mapmode"]`. Hold aim and melee together to open it; restart the map, change
  the mode or end the match from the couch.
- **With the Starter Pack's fonts:** `"base_mods": ["cxfonts", "bot_warfare", "rx_one_in_the_chamber"]`.

## The ports

Each port has its own README with what it does, its controls, its dvars, what it changes from Resxt's PC script
(section "Changes from the PC script") and its known limits.

**Game modes**
- [`rx_all_or_nothing`](xbox/rx_all_or_nothing/README.md): All or Nothing: an empty USP .45 and a throwing knife,
  Scavenger after the first kill; 20 kills to win.
- [`rx_chaos`](xbox/rx_chaos/README.md): Chaos: random weapons that fire explosive projectiles, high jumps, fast
  movement, low gravity.
- [`rx_gun_game`](xbox/rx_gun_game/README.md): Gun Game with random weapons, attachments and camos drawn per match;
  progress on screen.
- [`rx_kamikaze`](xbox/rx_kamikaze/README.md): Kamikaze: every player carries a detonator and explodes to kill others;
  kills make the blast larger.
- [`rx_one_in_the_chamber`](xbox/rx_one_in_the_chamber/README.md): One in the Chamber: one bullet, one hit kills, a kill
  gives a bullet.

**Menu**
- [`rx_menu`](xbox/rx_menu/README.md): The chat commands as an on-screen menu (help, rules, team balance, freeze, kill,
  kick, menu access).
- [`rx_menu_mapmode`](xbox/rx_menu_mapmode/README.md): The menu plus host-only map and mode commands (restart map, mode
  now, mode for next map, end match).
- [`rx_menu_cheats`](xbox/rx_menu_cheats/README.md): The menu plus host-only cheat-like commands (god mode, invisible,
  no recoil, unlimited ammo, teleport and more).

**Map vote**
- [`rx_mapvote`](xbox/rx_mapvote/README.md): A map and mode vote at the end of the match; the winner is preset for the
  lobby.

**Kill streak rewards**
- [`rx_launchers_rewards`](xbox/rx_launchers_rewards/README.md): Kill streak rewards for launcher classes.
- [`rx_auto_weapons_rewards`](xbox/rx_auto_weapons_rewards/README.md): Gun game by total kills: the next random weapon
  every 10 kills, the AC-130 25 mm at 70.

**Nuke (M.O.A.B.) options**
- [`rx_nuke_all`](xbox/rx_nuke_all/README.md): No vision change, no slow motion, no EMP and no flash or fog.
- [`rx_nuke_all_but_fog`](xbox/rx_nuke_all_but_fog/README.md): No vision change, no slow motion and no EMP; the flash
  and fog stay.
- [`rx_nuke_emp`](xbox/rx_nuke_emp/README.md): The losing team is not EMPed for 60 seconds.
- [`rx_nuke_slowmo`](xbox/rx_nuke_slowmo/README.md): No slow motion.
- [`rx_nuke_vision`](xbox/rx_nuke_vision/README.md): No brown vision afterwards.
- [`rx_disable_nuke_killstreak`](xbox/rx_disable_nuke_killstreak/README.md): Players can no longer earn the M.O.A.B.

**Button actions**
- [`rx_camera_vote_button`](xbox/rx_camera_vote_button/README.md): Players vote to switch everyone between first and
  third person.
- [`rx_sniper_attachment_button`](xbox/rx_sniper_attachment_button/README.md): Cycles the L118A or MSR attachment set
  with a button combination.
- [`rx_suicide_button`](xbox/rx_suicide_button/README.md): Lets a player die on purpose with a button combination shown
  on screen.

**Weapons and perks**
- [`rx_replace_with_snipers`](xbox/rx_replace_with_snipers/README.md): Replaces class weapons with a random bolt-action
  rifle (bots by default).
- [`rx_anti_hardscope`](xbox/rx_anti_hardscope/README.md): Stops players from holding a scope.
- [`rx_give_perks_on_spawn`](xbox/rx_give_perks_on_spawn/README.md): Gives Quickdraw and Sleight of Hand (with Pro) at
  every spawn.
- [`rx_remove_heavy_weapon_slow`](xbox/rx_remove_heavy_weapon_slow/README.md): Players with a heavy weapon move at
  normal speed.
- [`rx_disable_damages`](xbox/rx_disable_damages/README.md): Removes knife damage and the damage of a player's own
  explosives.

**Teams and match rules**
- [`rx_autoassign_team`](xbox/rx_autoassign_team/README.md): Puts every player straight into a team; the team menu is
  skipped.
- [`rx_change_team_names`](xbox/rx_change_team_names/README.md): Custom team names by game mode.
- [`rx_hardcore_tweaks`](xbox/rx_hardcore_tweaks/README.md): Hardcore with friendly fire off and killcams on.
- [`rx_jump_monitor`](xbox/rx_jump_monitor/README.md): Players must keep jumping.
- [`rx_kill_players_under_map`](xbox/rx_kill_players_under_map/README.md): Kills players below a height set per map
  (heights only for two PC custom maps, so nothing happens on stock maps).
- [`rx_kill_stuck_bots`](xbox/rx_kill_stuck_bots/README.md): Kills a bot that got no kill and did not die for 30 seconds
  (needs Bot Warfare SE).

**On-screen text**
- [`rx_display_player_stats`](xbox/rx_display_player_stats/README.md): Kill streak, kills and deaths at the top of the
  screen.
- [`rx_show_text_on_first_spawn`](xbox/rx_show_text_on_first_spawn/README.md): A text in the middle of the screen at a
  player's first spawn.
- [`rx_welcome_message`](xbox/rx_welcome_message/README.md): A three-line welcome splash at a player's first spawn.

### Ports that do not go together

Some ports change the same part of the game. Load one of each group at a time:

- the five game modes, and `rx_autoassign_team` (they all replace the team choice);
- `rx_disable_damages`, `rx_one_in_the_chamber` and `rx_chaos` (the damage rules);
- `rx_chaos` and `rx_auto_weapons_rewards` (the kill streak check);
- the five `rx_nuke_*` ports;
- the three `rx_menu` ports (they are one menu with more or fewer commands).

## The menu

The Xbox 360 game has no text chat, so Resxt's chat commands became entries of a small on-screen menu. It comes in
three sizes: `rx_menu` (help, rules, team balance, freeze, kill, kick), `rx_menu_mapmode` (plus map and mode commands
for the host) and `rx_menu_cheats` (plus cheat-like commands for the host: god mode, unlimited ammo, teleport and
more).

- Open or close: hold aim (LT) and melee (right stick click) together for half a second.
- Move: d-pad up for the previous row, d-pad left for the next. Choose: X. Back: B.
- A command that needs a player shows the player list next; one that needs a value shows a list to pick from.
- The host sees every entry and can give a player access with "Menu access". Everyone else sees Help, Rules and
  Suicide. The cheat-like commands are for the host only, whatever access a player has.

D-pad down is left free for Bot Warfare's menu, so both can be loaded together. More:
[rx_menu](xbox/rx_menu/README.md#controls).

## With Bot Warfare SE

No port needs Bot Warfare to load. With it as a base mod, the modes have bots to play against, and three ports act
on bots: `rx_kill_stuck_bots` does nothing without it, `rx_kamikaze` bots detonate only with it, and
`rx_replace_with_snipers` gives its rifles to the bots by default.

## Good to know

- Resxt's collection has 54 scripts. 51 of them are in these 34 ports, several combined into one, such as the 21
  chat commands in the menu. Three could not be ported; [xbox/PORTS.md](xbox/PORTS.md) says what became of each.
- `rx_kill_players_under_map` has heights only for two PC custom maps, so it does nothing on stock maps.
- A script cannot load a map on the console, so `rx_mapvote` presets the winning map and mode for the lobby, and the
  host starts the next match.
- Not tried on a console yet: Split Screen, and a full lobby of 18. `rx_menu` and `rx_mapvote` draw the most on
  screen.

## Where to go next

- A port's README (linked in the list above): controls, dvars, changes from the PC script, known limits and fixes.
- [xbox/PORTS.md](xbox/PORTS.md): for script writers. What became of each of the 54 scripts, how Plutonium
  features were replaced on the console, and how to rebuild the ports.
- [xbox/shared-tools/README.md](xbox/shared-tools/README.md): `fix_vectors.py`, the fix every script compiled
  with gsc-tool needs on the Xbox 360.
- [README.upstream.md](README.upstream.md): Resxt's original README.
- Writing your own script mod: start with [Your first
  mod](https://github.com/xecli/iw5-xbox-starter-pack/blob/main/docs/first-mod.md) in the Starter Pack and [Coming from
  Plutonium](https://github.com/xecli/codxe/blob/iw5/docs/from-plutonium.md) in the CodXe IW5 docs.

## Get help

- Discord: ask in `#help` on the XeCLI Discord: https://discord.gg/7fyndzCjkk
- GitHub Issues: report a bug on
  [xecli/IW5-Xbox-Script-Collection](https://github.com/xecli/IW5-Xbox-Script-Collection/issues), not on Resxt's
  repository.
- First checks: [Troubleshooting](https://github.com/xecli/codxe/blob/iw5/docs/troubleshooting.md) in the CodXe
  IW5 docs.

Attach to a report: the port's name, `codxe.log` and `codxe.prev.log` from `_codxe\games\iw5\`, your `codxe.json`,
the map and mode, and what you did.

## Support

If you'd like to support development, you can do so on Patreon: https://www.patreon.com/c/XeCLI.

## Credits

This repository is a fork of [Resxt/Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts), with
their commit history kept. The original scripts, written by Resxt for Plutonium on the PC, stay unchanged in their
original folders; the Xbox 360 ports are under `xbox/`. Each port's README lists what the port changes from Resxt's
script in its section "Changes from the PC script", and [xbox/PORTS.md](xbox/PORTS.md) the changes all ports share.

- Resxt: the original scripts. All credit for the scripts goes to them.
- LastDemon99: Resxt's map vote is inspired by their
  [IW5_VoteSystem](https://github.com/LastDemon99/IW5_VoteSystem).
- Xbox 360 ports by XeCLI.
- Built with [gsc-tool](https://github.com/xensik/gsc-tool) by xensik and [OpenAssetTools IW5 Xbox
  360](https://github.com/xecli/OpenAssetTools/tree/iw5-xenon), our fork of
  [OpenAssetTools](https://github.com/Laupetin/OpenAssetTools) by Laupetin and its contributors.

## Related projects

- [CodXe IW5](https://github.com/xecli/codxe/tree/iw5): the plugin. Install it first.
- [Starter Pack](https://github.com/xecli/iw5-xbox-starter-pack): menu theme, fonts, Global Thermonuclear War, a test
  room and 28 example mods with source.
- [Bot Warfare SE 2.4.1-XenonSE](https://github.com/xecli/iw5-bot-warfare-xenon/tree/xenonse): bots, with a host menu
  made for a TV and a controller.
- [IW5 Xbox Script Collection](https://github.com/xecli/IW5-Xbox-Script-Collection/tree/xbox-ports) (this repository):
  game modes and gameplay scripts, ported from Resxt's Plutonium scripts.
- [OpenAssetTools IW5 Xbox 360](https://github.com/xecli/OpenAssetTools/tree/iw5-xenon): the PC tools that build
  fastfiles and assets. Its guide is at [xecli.github.io/OpenAssetTools](https://xecli.github.io/OpenAssetTools/).

## Licence

Resxt's original repository has no licence file, and this fork adds none. This repository is a fork of it: all
credit for the scripts goes to Resxt, and the Xbox 360 ports are by XeCLI.
