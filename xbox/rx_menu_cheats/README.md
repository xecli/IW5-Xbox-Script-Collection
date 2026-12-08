# rx_menu_cheats: The menu with the cheat-like commands

A port of Resxt's [`chat_commands`](../../chat_commands) scripts from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

The same menu as `rx_menu` plus the cheat-like commands, for the host only: God mode, Invisible, No recoil, Unlimited
ammo, Wallhack, Unfair aimbot, Teleport to, Bring here, Give weapon, Give killstreak, Give camo. The host sees every
entry. A player the host gave access (entry "Menu access") sees all entries that are not host only. Everyone else sees
Help, Rules and Suicide while `rxm_public` is 1. The eleven entries come after the others and are shown to the host
only.

**Cheat-like**: host only. Use it in Private Match, System Link and Split Screen only.

## Controls

- Open or close: hold aim (LT) and melee (right stick click) together for half a second.
- Move: d-pad up (previous row) and d-pad left (next row). D-pad down is left to Bot Warfare's menu.
- Choose: X. Back: B; on the first page it closes the menu.
- A command that needs a player shows the player list next ("Me" first); one that needs a value shows a fixed list.
- The buttons keep their normal effect while the menu is open: the knife swings once on opening, d-pad left switches
  to an underbarrel attachment, X reloads and B crouches.

## Dvars

- `rxm_enable` (default 1): 0 switches the menu off.
- `rxm_public` (default 1): 1 shows Help, Rules and Suicide to players without access; 0 shows them nothing.
- `rxm_hold` (default 0.5): seconds aim and melee are held to open or close.
- `rxm_kick` (default 0): 1 adds the host-only entry "Kick".
- `rxm_debug` (default 0): 1 logs the menu's input to `scriptdata/rx_menu.log` in the mod folder.

## Changes from the PC script

- The chat commands are entries of an on-screen menu (see Controls). The command bodies are Resxt's; the menu is new.
- The permission levels, set by typing names, are replaced: the host sees every entry, a player given "Menu access" sees
  all but the host-only ones, everyone else sees Help, Rules and Suicide while `rxm_public` is 1.
- Messages go to a status line under the menu (or the message feed when it is closed) instead of the chat (`tell`).
  Help, Rules and Show dvars open a text page.
- Free dvar names and values cannot be typed: "Dvar" offers a fixed list and "Show dvars" shows those four.
  `setclientdvar` is left out.
- Kick is host only and off unless `rxm_kick` is 1.
- Left out: command aliases, `!commands`, `!help <command>` and the per-port command lists of dedicated servers.
- New dvars: `rxm_enable`, `rxm_public`, `rxm_hold`, `rxm_kick`, `rxm_debug` (see Dvars).
- The cheat-like entries are host only; the original used permission levels 2 to 4.
- Teleport took two typed names: it is "Teleport to" (you to the player) and "Bring here" (the player to you).
- Give weapon, Give killstreak and Give camo offer fixed lists instead of typed names.
- No recoil can be turned off; in the original it stayed on until the next spawn.
- The Unlimited ammo loop ends on death and disconnect.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_menu_cheats\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_menu_cheats/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_menu_cheats"]}` (up to
four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- The three `rx_menu` mods share one menu script: load only one of them.
- Split Screen: not tried on a console yet.

## Fixes

- Menu messages covered the list. Cause: they went to the message feed. Fix: a status line under the menu; Help, Rules
  and Show dvars open a text page.
- The menu stopped answering, then the game froze while scrolling. Cause: not known for certain; the HUD updates made
  inside the button events are the likely one. Fix: a moving row marker, pages of 9 rows, and all HUD updates from the
  script's own tick.
- Risk of a freeze where the script uses a vector constant such as `( 0, 0, 0 )`. Cause: gsc-tool 1.4.10 compiles
  vector constants in a way the game can free by mistake. Fix: the build patches them with
  `shared-tools/fix_vectors.py`.
- With Bot Warfare loaded, d-pad down also opened Bot Warfare's menu. Cause: both menus listened to d-pad down. Fix:
  the next row is d-pad left.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
