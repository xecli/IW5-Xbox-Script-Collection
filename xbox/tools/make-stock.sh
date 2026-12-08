#!/bin/sh
# Makes the include tree gsc-tool needs to compile a script that includes stock scripts
# (#include maps\mp\_utility and so on): the stock MP script files of the game, under their real names.
# Input: the script files OAT's Unlinker dumped from common_mp.ff and patch_mp.ff (numbered .gscbin files).
# Output: xbox/_stock and xbox/_stock_src (game data, not part of any mod; never copied to a console).
# Usage: sh make-stock.sh [dump root, default $IW5_DUMP]
set -e
P=$(cd "$(dirname "$0")/.." && pwd)
# GSC_TOOL: gsc-tool 1.4.10 executable; IW5_DUMP: the Unlinker dump root (or the first argument)
G=${GSC_TOOL:?set GSC_TOOL to the path of gsc-tool.exe (see README)}
D=${1:-${IW5_DUMP:?set IW5_DUMP to the folder of decompiled TU24 scripts (see README)}}
T=$P/_stock.tmp
mkdir -p $T $P/_stock $P/_stock_src
for z in 0140-common_mp 0002-patch_mp; do
  mkdir -p $T/$z/in && cp $D/$z/in/*.gscbin $T/$z/in/
  (cd $T/$z && $G -m rename -g iw5 -s xb2 in > rename.log 2>&1)
  cp -r $T/$z/renamed/iw5/* $P/_stock/
  # the decompiled sources of the same files, for reading
  mkdir -p $T/$z-src/in && cp $D/$z/decompiled/iw5/*.gsc $T/$z-src/in/
  (cd $T/$z-src && $G -m rename -g iw5 -s xb2 in > rename.log 2>&1)
  cp -r $T/$z-src/renamed/iw5/* $P/_stock_src/
done
find $P/_stock -name '*.gscbin' | wc -l
