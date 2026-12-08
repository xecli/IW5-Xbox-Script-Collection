#!/bin/sh
# Builds this mod: sh source/build.sh <OAT bin dir>
# See ../../tools/build-mod.sh.
set -e
sh "$(dirname "$0")/../../tools/build-mod.sh" rx_remove_heavy_weapon_slow "$@"
