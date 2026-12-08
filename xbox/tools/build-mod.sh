#!/bin/sh
# Builds one ported mod: compiles <mod>/source/scripts/*.gsc with gsc-tool 1.4.10 for IW5 Xbox 360
# (-m comp -g iw5 -s xb2) and links them into mod.ff with the OpenAssetTools Linker (IW5Xenon), each as the
# script file scripts/<name>. The Unlinker's listing is checked for every script. The previous mod.ff is kept
# as build/mod.<first 12 hex digits of its SHA-256>.ff (never overwritten; build/mod.prev.ff of older builds stays).
#
# Vector constants: after compiling, shared-tools/fix_vectors.py sets the flag byte before each vector
# constant's floats to 0x0F (gsc-tool 1.4.10 -s xb2 writes 0x00, which TU24 reads as a heap vector and frees;
# see that tool's README). It checks that the patched script disassembles and decompiles unchanged; the build
# stops if any check fails or a zero flag byte is left. Log: build/fix_vectors.log. The unpatched compiler
# output stays in build/comp/compiled/iw5/.
#
# Usage: sh build-mod.sh <mod name> <OAT bin dir>
#
# cmdexec and replacefunc (CodXe IW5 v1.0.0 or later): gsc-tool has no names for them. A script that
# uses them carries the two one-line wrappers from CodXe's docs, which call them by number (_func_09C,
# _func_09E), so nothing is swapped here.
# Settings (environment variables; defaults in brackets are the original build machine's):
#   GSC_TOOL  gsc-tool 1.4.10 executable
#   MSYS_BIN  folder put first on PATH (MSYS2 mingw64 bin)
set -e
P=$(cd "$(dirname "$0")/.." && pwd)
G=${GSC_TOOL:?set GSC_TOOL to the path of gsc-tool.exe (see README)}
M=${1:?mod name}
B=${2:?OAT bin dir (the folder with Linker.exe and Unlinker.exe)}
R=$P/$M
PATH="${MSYS_BIN:-/mingw64/bin}:$PATH"
[ -d $P/_stock/maps ] || sh $P/tools/make-stock.sh > /dev/null
mkdir -p $R/build/comp/scripts $R/build/assets/scripts $R/build/zone $R/console/mods/$M $R/source/zone_source
: > $R/build/gsc-tool.log
printf '>game,IW5Xenon\n>language,english\n\n' > $R/source/zone_source/mod.zone
for f in $R/source/scripts/*.gsc; do
  n=$(basename $f .gsc)
  cp $f $R/build/comp/scripts/$n.gsc
  (cd $R/build/comp && $G -m comp -g iw5 -s xb2 -w $P/_stock scripts/$n.gsc) >> $R/build/gsc-tool.log 2>&1 || {
    grep -E 'ERROR' $R/build/gsc-tool.log; exit 1; }
  cp $R/build/comp/compiled/iw5/$n.gscbin $R/build/assets/scripts/$n.gscbin
  echo "scriptfile,scripts/$n" >> $R/source/zone_source/mod.zone
done
if grep -q 'ERROR' $R/build/gsc-tool.log; then grep 'ERROR' $R/build/gsc-tool.log; exit 1; fi
python -I $P/shared-tools/fix_vectors.py --no-keep $G $R/build/assets/scripts/*.gscbin > $R/build/fix_vectors.log 2>&1 || {
  cat $R/build/fix_vectors.log; exit 1; }
python -I $P/shared-tools/fix_vectors.py --check $G $R/build/assets/scripts/*.gscbin >> $R/build/fix_vectors.log 2>&1 || {
  cat $R/build/fix_vectors.log; exit 1; }
$B/Linker.exe --log-file $R/build/linker.log --base-folder $R/build/assets --asset-search-path $R/build/assets \
  --source-search-path $R/source/zone_source --output-folder $R/build/zone mod > /dev/null
$B/Unlinker.exe --list $R/build/zone/mod.ff > $R/build/list.log 2>&1
for f in $R/source/scripts/*.gsc; do
  grep -q "^scriptfile, scripts/$(basename $f .gsc)\$" $R/build/list.log
done
# only mod.ff belongs in the folder that goes to the console
if [ -f $R/console/mods/$M/mod.ff ]; then
  old=$R/build/mod.$(sha256sum $R/console/mods/$M/mod.ff | cut -c1-12).ff
  [ -f $old ] || cp $R/console/mods/$M/mod.ff $old
fi
cp $R/build/zone/mod.ff $R/console/mods/$M/mod.ff
