# rx_suicide_button: Suicide button

A port of Resxt's
[`actions_on_button_press/suicide_on_button_press.gsc`](../../actions_on_button_press/suicide_on_button_press.gsc)
from [Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt.
Their repository has no licence file.

## What it does

Lets a player die on purpose with a button combination shown on screen. A red line at the right edge: "Hold <aim> +
<melee> to suicide".

## Controls

Hold aim (LT) and melee (right stick click) together for one second.

## Changes from the PC script

- Started by holding aim (LT) and melee (right stick click) for one second instead of the keyboard key `+actionslot 7`.
  The on-screen line says "Hold <aim> + <melee> to suicide".

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_suicide_button\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_suicide_button/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_suicide_button"]}` (up
to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- The knife swings once when the combination is pressed.
- The on-screen line shows the game's button pictures, so it follows a changed button layout.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
