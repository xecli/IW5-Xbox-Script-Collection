# Resxt's Plutonium IW5 scripts as CodXe IW5 mods

What became of the 54 scripts of **Plutonium-IW5-Scripts by Resxt** (https://github.com/Resxt/Plutonium-IW5-Scripts,
commit 2390033) as CodXe IW5 mods for Modern Warfare 3 TU24 on the Xbox 360, and the porting notes. All credit for the
scripts goes to Resxt, whose repository has no licence file.

Each mod is a folder here with `console/mods/<mod>/mod.ff` (the only file for the console), `source/` (the ported
scripts, the zone file and `build.sh`) and a `README.md`. Each script is its own mod; the three menu mods share one
menu script.

## The 54 scripts

- ported: 15
- reworked trigger: 23
- needs replacefunc/cmdexec: 13
- left out: 3

**ported**: the script runs as written, apart from the changes its header and its README (section "Changes from
the PC script") list. **reworked trigger**: the original
was started by a chat line or a keyboard key; the port starts it with a controller combination or a menu. **needs
replacefunc/cmdexec**: calls `replacefunc` or `cmdexec` through the wrappers from the CodXe IW5 docs. **left out**:
cannot work on the console.

Each original script and the mod it went into:

- `actions_on_button_press/camera_switch_vote_on_button_press.gsc` -> `rx_camera_vote_button`: reworked trigger
- `actions_on_button_press/sniper_attachment_switch_on_button_press.gsc` -> `rx_sniper_attachment_button`: reworked
  trigger
- `actions_on_button_press/suicide_on_button_press.gsc` -> `rx_suicide_button`: reworked trigger
- `chat_commands/chat_command_balance_teams.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger;
  Balance teams
- `chat_commands/chat_command_change_team.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger;
  Change team
- `chat_commands/chat_command_dvars.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger; Dvar
  (fixed list), Show dvars; setclientdvar left out
- `chat_commands/chat_command_freeze.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger; Freeze
- `chat_commands/chat_command_give.gsc` -> `rx_menu_cheats`: reworked trigger; Give weapon, Give killstreak, Give camo
  (cheat-like)
- `chat_commands/chat_command_god_mode.gsc` -> `rx_menu_cheats`: reworked trigger; God mode (cheat-like)
- `chat_commands/chat_command_invisible.gsc` -> `rx_menu_cheats`: reworked trigger; Invisible (cheat-like)
- `chat_commands/chat_command_kick.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger; Kick:
  host only, off unless the dvar rxm_kick is 1 (cheat-like)
- `chat_commands/chat_command_kill.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger; Kill
- `chat_commands/chat_command_map_mode.gsc` -> `rx_menu_mapmode`: reworked trigger; Restart map, Mode now, Mode for
  next map, Map: end match (a map cannot be loaded from a script)
- `chat_commands/chat_command_norecoil.gsc` -> `rx_menu_cheats`: reworked trigger; No recoil (cheat-like)
- `chat_commands/chat_command_permissions.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger;
  Menu access (a per-player toggle by the host)
- `chat_commands/chat_command_suicide.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger;
  Suicide
- `chat_commands/chat_command_teleport.gsc` -> `rx_menu_cheats`: reworked trigger; Teleport to, Bring here
  (cheat-like)
- `chat_commands/chat_command_text_help.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger; Help
- `chat_commands/chat_command_text_rules.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger;
  Rules
- `chat_commands/chat_command_unfair_aimbot.gsc` -> `rx_menu_cheats`: reworked trigger; Unfair aimbot (cheat-like)
- `chat_commands/chat_command_unlimited_ammo.gsc` -> `rx_menu_cheats`: reworked trigger; Unlimited ammo (cheat-like)
- `chat_commands/chat_command_wallhack.gsc` -> `rx_menu_cheats`: reworked trigger; Wallhack (cheat-like)
- `chat_commands/chat_commands.gsc` -> `rx_menu`, `rx_menu_cheats`, `rx_menu_mapmode`: reworked trigger; the command
  system, reworked into the menu
- `custom_killstreaks_rewards/automatic_weapons_rewards.gsc` -> `rx_auto_weapons_rewards`: needs replacefunc/cmdexec
- `custom_killstreaks_rewards/launchers_weapons_rewards.gsc` -> `rx_launchers_rewards`: needs replacefunc/cmdexec
- `disable_nuke_effects/disable_nuke_effects_all.gsc` -> `rx_nuke_all`: needs replacefunc/cmdexec
- `disable_nuke_effects/disable_nuke_effects_all_but_fog.gsc` -> `rx_nuke_all_but_fog`: needs replacefunc/cmdexec
- `disable_nuke_effects/disable_nuke_effects_emp.gsc` -> `rx_nuke_emp`: needs replacefunc/cmdexec
- `disable_nuke_effects/disable_nuke_effects_slowmo.gsc` -> `rx_nuke_slowmo`: needs replacefunc/cmdexec
- `disable_nuke_effects/disable_nuke_effects_vision.gsc` -> `rx_nuke_vision`: needs replacefunc/cmdexec
- `gamemodes/all_or_nothing.gsc` -> `rx_all_or_nothing`: ported
- `gamemodes/chaos.gsc` -> `rx_chaos`: needs replacefunc/cmdexec
- `gamemodes/gun_game.gsc` -> `rx_gun_game`: needs replacefunc/cmdexec
- `gamemodes/kamikaze.gsc` -> `rx_kamikaze`: needs replacefunc/cmdexec
- `gamemodes/one_in_the_chamber.gsc` -> `rx_one_in_the_chamber`: needs replacefunc/cmdexec
- `mapvote/mapvote.gsc` -> `rx_mapvote`: needs replacefunc/cmdexec
- `replace_weapon_on_spawn/replace_rsass_with_intervention.gsc` -> not ported: left out; Gives the Intervention
  (iw5_cheytac_mp), a weapon Plutonium added. The console game does not have it.
- `replace_weapon_on_spawn/replace_with_snipers.gsc` -> `rx_replace_with_snipers`: ported
- `small_scripts/anti_hardscope.gsc` -> `rx_anti_hardscope`: ported
- `small_scripts/autoassign_team.gsc` -> `rx_autoassign_team`: needs replacefunc/cmdexec
- `small_scripts/change_team_names.gsc` -> `rx_change_team_names`: ported
- `small_scripts/disable_damages.gsc` -> `rx_disable_damages`: ported
- `small_scripts/disable_nuke_killstreak.gsc` -> `rx_disable_nuke_killstreak`: ported
- `small_scripts/display_player_stats.gsc` -> `rx_display_player_stats`: ported
- `small_scripts/get_player_guid.gsc` -> not ported: left out; Its whole purpose is to print each player's GUID to the
  PC console. The console has no such output, and the ports do not show or store player IDs.
- `small_scripts/give_perks_on_spawn.gsc` -> `rx_give_perks_on_spawn`: ported
- `small_scripts/hardcore_tweaks.gsc` -> `rx_hardcore_tweaks`: ported
- `small_scripts/jump_monitor.gsc` -> `rx_jump_monitor`: ported
- `small_scripts/kill_players_under_map.gsc` -> `rx_kill_players_under_map`: ported
- `small_scripts/kill_stuck_bots.gsc` -> `rx_kill_stuck_bots`: ported
- `small_scripts/manage_bots_fill.gsc` -> not ported: left out; Sets Bot Warfare's bots_manage_fill dvar by the
  dedicated server's port (net_port) and includes Bot Warfare's _bot_utility. The console has no dedicated servers and
  no net_port, so there is nothing to set.
- `small_scripts/remove_heavy_weapon_slow.gsc` -> `rx_remove_heavy_weapon_slow`: ported
- `small_scripts/show_text_on_first_spawn.gsc` -> `rx_show_text_on_first_spawn`: ported
- `small_scripts/welcome_message.gsc` -> `rx_welcome_message`: ported

The mods that use `replacefunc`: `rx_autoassign_team`, `rx_nuke_all`, `rx_nuke_all_but_fog`, `rx_nuke_emp`,
`rx_nuke_slowmo`, `rx_nuke_vision`, `rx_auto_weapons_rewards`, `rx_launchers_rewards`, `rx_chaos`, `rx_gun_game`,
`rx_kamikaze`, `rx_one_in_the_chamber`, `rx_mapvote`.

## Chat commands: the menu

The Xbox 360 game has no text chat, so the 21 chat command scripts are reworked into one small on-screen menu
(`scripts/rx_menu`):

- Open or close: hold aim (LT) and melee (right stick click) together for half a second.
- Move: d-pad up (previous row) and d-pad left (next row). Choose: X. Back: B. D-pad down is left to Bot Warfare's
  menu.
- A command that needs a player shows the player list next; one that needs a value (weapon, killstreak, camo, dvar
  setting) shows a fixed list, since nothing can be typed.
- The host sees everything and can give a player access ("Menu access"); everyone else sees Help, Rules and Suicide
  (dvar `rxm_public`). This replaces the permission levels, which were set by typing names.

Left out because they need typing: free dvar names and values (`!setdvar`, `!getdvar` and `!setclientdvar` become a
fixed list), command aliases, `!commands`, `!help <command>` and per-port command lists.

## Cheat-like commands

These are kept out of `rx_menu`. They are only in `rx_menu_cheats` (script `scripts/rx_menu_cheats`) and are host
only:

- God mode, Invisible, No recoil, Unlimited ammo, Wallhack, Unfair aimbot
- Teleport to, Bring here
- Give weapon, Give killstreak, Give camo

Kick is in `rx_menu`, host only, and off unless the dvar `rxm_kick` is 1. Nothing in any port touches stats, ranks
or unlocks.

## replacefunc and cmdexec

CodXe IW5 v1.0.0 has both, as script functions `0x9E` and `0x9C`. gsc-tool has no names for them, so each script
that uses them carries the one-line wrapper from the CodXe IW5 docs at its end (marked `// port:`), and the author's
calls stay as written:

```
replacefunc( old, new ) { return _func_09E( old, new ); }
cmdexec( command )      { return _func_09C( command ); }
```

The ports follow the limits in the CodXe IW5 docs:

- No replacement calls the function it replaces; the kill streak replacements are copies of the stock body, as in the
  original.
- Every `replacefunc` call is in `main()` or `init()`, so it is made again after a `fast_restart` or round switch.
- No replaced function is one the game starts itself.
- The nuke replacements carry `level.nukedetonated = 1` from the TU24 `nukeEffects`.

With the `gsc` module off these scripts stop at the first such call.

## Things only Plutonium has, and what the ports do

- `init()` in every script: CodXe IW5 calls `main()` and then `init()`, so the scripts keep their entry.
- `replacefunc`, `cmdexec`: kept, with the CodXe IW5 wrappers (above).
- Chat (`level waittill("say")`, `tell`, `say`): the menu; messages go to the message feed or the screen centre.
- Keyboard keys (`+actionslot 5/6/7`): aim + melee held together (`WatchHold`).
- `Print`: does nothing in the retail game; `rx_kill_players_under_map` uses `iprintln` behind a dvar instead.
- Player GUIDs: not read; `get_player_guid` is left out and `rx_disable_damages` compares players as entities.
- `load_dsr`: `g_gametype` and `ui_gametype` are set instead (`rx_mapvote`, `rx_menu_mapmode`).
- Plutonium-only dvars (`jump_disableFallDamage`, `party_mapname`, `bots_*` and others): no effect; fall damage uses
  `bg_fallDamageMinHeight`/`bg_fallDamageMaxHeight`, and `mapname` replaces `party_mapname`.
- The Intervention and the AK-74u: taken out of every weapon list. Extra Plutonium maps: out of the map vote default.
- Bot Warfare's `_bot_utility`: the one live call is commented out; `pers["isBot"]` checks stay, so only Bot Warfare
  bots count as bots.

## Stock names written as numbers

gsc-tool 1.4.10 knows only part of the names the game's scripts use; the rest are numbers, shown as `_id_XXXX` when
the game's scripts are decompiled. A port that spelled such a name out would compile, but it would read a new empty
field, or call a function the game does not have (which stops the map start). So each one is written as its number.
They come from the TU24 scripts (`common_mp` and `patch_mp`); the decompiled stock scripts in `_stock_src` show each
one.

The names: `_hasPerk` `_id_27AF`, `_unsetPerk` `_id_282E`, `killShouldAddToKillstreak` `_id_2CCE`,
`isKillstreakWeapon` `_id_2829`, `playSoundOnPlayers` `_id_2D68`, `isRoundBased` `_id_26EC`, `isCACPrimaryWeapon`
`_id_2827` (all `maps\mp\_utility`); `giveLoadout` `_id_2A52`; `clearKillstreaks` `_id_2DD6`; `notifyMessage`
`_id_0EBE`; `balanceTeams` `_id_275A`; `nukeSlowMo`, `nuke_EMPJam`, `nukeEffect` `_id_30F7`, `_id_30FC`, `_id_30F5`;
`level.teamBased` `_id_26D9`, `level.autoassign` `_id_2AD5`, `level.killcam` `_id_2B9B`, `level.teamTweaks`
`_id_2706` (tweak `.value` `_id_18D4`), `level.c4Death` `_id_17AC`, `level.blockWeaponDrops` `_id_2836`,
`level.finalkillcam_winner` `_id_2CFE`; `.guid` `_id_192B`, `.streakName` `_id_28FB`, `.iconName` `_id_0EB9`.

## Vector constants

gsc-tool 1.4.10 (`-s xb2`) compiles a vector constant such as `( 0, 0, 0 )` with a flag byte the game reads as "free
this value", which can freeze the game. Every build runs `shared-tools/fix_vectors.py`, which sets that byte to the
value the game's own compiler writes and checks that the script decompiles unchanged; authors keep normal vector
syntax. See [shared-tools/README.md](shared-tools/README.md).

## Rebuild everything

```
sh tools/build-all.sh <OAT bin dir>
```

`<OAT bin dir>` is the folder with `Linker.exe` and `Unlinker.exe` of
[OpenAssetTools IW5 Xbox 360](https://github.com/xecli/OpenAssetTools). To build one port, run
`sh <port>/source/build.sh <OAT bin dir>`.

Tool locations are environment variables; the build stops with a message when a required one is not set:

- `GSC_TOOL` (required): the gsc-tool 1.4.10 executable.
- `IW5_DUMP` (required on the first build): the Unlinker dump of your own `common_mp.ff` and `patch_mp.ff`. The build
  takes the stock script include tree from it. It is game data and is never committed or copied to a console.
- `MSYS_BIN`: a folder put first on `PATH` (MSYS2 `mingw64/bin`); default `/mingw64/bin`.
- `RESXT_SRC`: the original scripts; default: this repository's root.

The build makes the stock include trees `_stock` and `_stock_src` if they are missing (`tools/make-stock.sh`), runs
`tools/port.py` (with the per-file edits in `tools/mods.py`) and builds every mod.

## Repository layout

Resxt's folders (`actions_on_button_press/`, `chat_commands/`, `gamemodes/` and the others), `cover.jpg` and
`README.upstream.md` are the original collection, unchanged. Everything for the Xbox 360 is under `xbox/`:

- `xbox/<port>/`: `console/mods/<port>/mod.ff` for the console, `source/` with the ported scripts, the zone file and
  `build.sh`, and the port's `README.md`.
- `xbox/tools/`: the port generator and the build scripts.
- `xbox/shared-tools/`: `fix_vectors.py`.
