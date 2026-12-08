# rx_sniper_attachment_button: Switch sniper attachments with a button

A port of Resxt's
[`actions_on_button_press/sniper_attachment_switch_on_button_press.gsc`](../../actions_on_button_press/sniper_attachment_switch_on_button_press.gsc)
from [Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt.
Their repository has no licence file.

## What it does

Players with an L118A or MSR cycle its attachment set (scope, scope + silencer, ACOG, ACOG + silencer, thermal,
thermal + silencer, none, silencer) with a button combination; the choice is kept across spawns. The rifle gets the
gold camo. With an L118A or MSR class: two red lines at the right edge, the combination and "Current attachement:
scope".

## Controls

Hold aim (LT) and melee (right stick click) together for half a second.

## Changes from the PC script

- Started by holding aim (LT) and melee (right stick click) for half a second instead of the keyboard key `+actionslot
  5`. The on-screen line says "Hold <aim> + <melee> to switch attachment".
- The RSASS entry is removed: the original used it to hand out the Intervention, which the console game does not have.
  Only the L118A and the MSR remain.
- The swap at spawn runs one server frame after `changed_kit` and waits up to half a second for the weapon in hand (see
  Fixes).
- The combination is ignored unless the player is alive, not mantling and holds the rifle, and 1.5 s have passed since
  the last swap and the last weapon change. The new rifle is raised with `SwitchToWeaponImmediate`.
- A primary weapon that is not in the list is skipped; the original read an undefined list entry.
- Font scale 1.0 instead of 0.65 for both lines, with the offsets scaled: x -4 to -6, y -227.5 and -220 to -220.75 and
  -209.25.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_sniper_attachment_button\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_sniper_attachment_button/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_sniper_attachment_button"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- The knife swings once when the combination is pressed.
- The on-screen line shows the game's button pictures, so it follows a changed button layout.

## Fixes

- The rifle was invisible at spawn until a weapon switch. Cause: the swap ran while the game was still giving the
  spawn loadout. Fix: the swap runs one server frame later.
- The rifle became invisible when the combination was held during a weapon change. Cause: a swap in the middle of a
  weapon change. Fix: the combination is ignored during a weapon change, while mantling and for 1.5 seconds after a
  swap.
- The text was too small to read on a TV. Cause: the original draws it at font scale 0.65. Fix: font scale 1.0, with
  the offsets scaled to match.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
