# rx_camera_vote_button: Vote for first or third person

A port of Resxt's
[`actions_on_button_press/camera_switch_vote_on_button_press.gsc`](../../actions_on_button_press/camera_switch_vote_on_button_press.gsc)
from [Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt.
Their repository has no licence file.

## What it does

Players vote to switch everyone between first and third person view; more than half of the human players must vote
yes. Two red lines at the right edge: the combination and "Votes to switch camera: n/m".

## Controls

Hold aim (LT) and melee (right stick click) together for half a second.

## Dvars

The script also sets `camera_thirdPerson`.

## Changes from the PC script

- Started by holding aim (LT) and melee (right stick click) for half a second instead of the keyboard key `+actionslot
  6`. The on-screen line says "Hold <aim> + <melee> to toggle vote for camera switch".
- The vote count text is sent only when it changes; the original sent it every frame.
- A player without a vote entry yet is skipped instead of read.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_camera_vote_button\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_camera_vote_button/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_camera_vote_button"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- The knife swings once when the combination is pressed.
- The on-screen line shows the game's button pictures, so it follows a changed button layout.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
