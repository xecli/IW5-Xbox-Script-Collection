#!/bin/sh
# Ports and builds every mod in this folder (xbox/).
# Usage: sh build-all.sh <OAT bin dir>
#        [original scripts: the upstream collection at the repository root, read as text only]
set -e
P=$(cd "$(dirname "$0")/.." && pwd)
B=${1:?OAT bin dir (the folder with Linker.exe and Unlinker.exe)}
# RESXT_SRC: the original scripts (default: this repository's root, the upstream collection)
SRC=${RESXT_SRC:-$(cd "$P/.." && pwd)}
# GSC_TOOL: gsc-tool 1.4.10 executable
G=${GSC_TOOL:?set GSC_TOOL to the path of gsc-tool.exe (see README)}
[ -d $P/_stock/maps ] || sh $P/tools/make-stock.sh
python -I $P/tools/port.py $SRC $P
# the three menu mods share one menu script; rx_menu holds the master copy
cp $P/rx_menu/source/scripts/rx_menu.gsc $P/rx_menu_cheats/source/scripts/rx_menu.gsc
cp $P/rx_menu/source/scripts/rx_menu.gsc $P/rx_menu_mapmode/source/scripts/rx_menu.gsc
for d in $P/rx_*/; do
  m=$(basename $d)
  sh $P/tools/build-mod.sh $m $B
done
