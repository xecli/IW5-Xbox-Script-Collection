# rx_show_text_on_first_spawn: Text at first spawn

A port of Resxt's [`small_scripts/show_text_on_first_spawn.gsc`](../../small_scripts/show_text_on_first_spawn.gsc)
from [Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt.
Their repository has no licence file.

## What it does

Shows a text in the middle of the screen at a player's first spawn. At your first spawn of a match the red text
appears in the middle of the screen, twice, 3 s apart.

## Changes from the PC script

- The example text "Read the rules by typing !rules in the chat" is "Play fair: no camping, no spawn killing": there is
  no chat. Change `first_spawn_message` to your own.

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_show_text_on_first_spawn\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this
repository: `console/mods/rx_show_text_on_first_spawn/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In
`codxe.json` add it to `base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare",
"rx_show_text_on_first_spawn"]}` (up to four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
