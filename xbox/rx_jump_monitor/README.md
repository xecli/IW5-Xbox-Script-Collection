# rx_jump_monitor: Keep jumping

A port of Resxt's [`small_scripts/jump_monitor.gsc`](../../small_scripts/jump_monitor.gsc) from
[Plutonium-IW5-Scripts](https://github.com/Resxt/Plutonium-IW5-Scripts). All credit for the script goes to Resxt. Their
repository has no licence file.

## What it does

Players must keep jumping: 7.5 s on the ground and they explode. After the match countdown, stand still: a beep starts
after 3.75 s and at 7.5 s you explode.

## Changes from the PC script

- The jump detection is one polling loop (`JumpWatch`) that checks `IsOnGround()` and the upward speed, instead of the
  three threads `MonitorTimer`, `MonitorGround` and `JumpTimer` linked by notifies; those stay in the file, unused.
  Times, sounds and the explosion are the original's (see Fixes).

See [PORTS.md](../PORTS.md) for what all ports share.

## Install

Copy `_codxe\games\iw5\mods\rx_jump_monitor\` from `iw5-xbox-script-collection-mods-v1.0.0.zip` (in this repository:
`console/mods/rx_jump_monitor/`) to `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\`. In `codxe.json` add it to
`base_mods`, next to the mods you already load, for example `{"base_mods": ["bot_warfare", "rx_jump_monitor"]}` (up to
four), and start the game again. To remove it, take it out of `base_mods`.

## Needs

CodXe IW5 v1.0.0 or later, with the modules `usermaps`, `overrides`, `newscripts` and `gsc` on (the default). No DLC.

## Known limits

- Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players. Test clients
  never jump, so they explode every 7.5 s.

## Fixes

- Every player exploded about every 8 seconds, jumping or not. Cause: the original's jump detection (three threads
  linked by notifies) missed the jumps. Fix: one polling loop that checks the ground and the upward speed.

## More

[All ports](../../README.md#the-ports) and how to install them are in the collection's README. Problems: [Get
help](../../README.md#get-help).
