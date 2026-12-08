# Shared tools

Shared tools for the mods in this folder (Modern Warfare 3 TU24, Xbox 360, CodXe IW5).

## fix_vectors.py: vector constant flag bytes

```
python -I fix_vectors.py [--check] [--no-keep] <gsc-tool.exe> <compiled .gscbin> [...]
```

Sets the byte just before the three floats of every vector constant `( x, y, z )` in a compiled script to 0x0F.
Authors keep normal vector syntax; the build runs this after gsc-tool.

- Default: patches each file in place and keeps the input as `<file>.unpatched`. `--no-keep` skips that copy (the
  builds use it, because gsc-tool's own output stays in `build/comp/compiled/iw5/`).
- `--check`: changes nothing; lists every constant and its flag byte; exit 1 if any still has 0x00.
- Exit 2: a check failed (file not disassembled, a constant not found, an unexpected byte change, or a different
  disassembly or decompilation after the patch). Nothing is written for that file.

### Why

In TU24 a vector constant is the opcode 0x0F, pad bytes up to the next 4-byte boundary, then three big-endian floats.
When the game copies or drops a vector value it reads the byte just before the floats:

- not zero: the vector lives in the bytecode, and nothing happens;
- zero: the vector is on the script heap, so the game counts its uses and frees it at 0.

The game's compiler writes 0x0F in that byte. gsc-tool 1.4.10 (`-m comp -g iw5 -s xb2`) writes 0x00, so the game
treats a constant in a script we compile as heap memory: it writes into the bytecode in front of the constant and can
free it. That can freeze the game. With 0x0F in that byte the game leaves the constant alone, as it does with its own
scripts.

### How the constants are found and checked

1. gsc-tool disassembles the script (`-m disasm`). Its OP_GetVector lines give the constants, with their values, in
   bytecode order.
2. The bytecode is scanned for 0x0F followed by zero pad bytes up to a 4-byte boundary. Each disassembled constant is
   matched, in order, to the next such place whose three floats have the same values.
3. Only pad bytes that are 0x00 just before the floats are set to 0x0F. The tool checks that exactly those bytes
   changed, and that the patched script disassembles and decompiles (`-m decomp`) to exactly the same text as the
   input. The game and gsc-tool both skip the pad when they read the floats.

The OpenAssetTools Linker copies the bytecode into `mod.ff` unchanged.

### Where it runs

`tools/build-mod.sh` runs it after compiling, then again with `--check`. The log is `<mod>/build/fix_vectors.log`, and
the build stops if a zero byte is left. The ports with such constants are `rx_mapvote`, the three `rx_menu` mods and
`rx_welcome_message`.

### The permanent fix

This tool is a stopgap. The fix belongs in gsc-tool's IW5 xb2 assembler: when it writes OP_GetVector, the last pad
byte should be 0x0F, as the game's compiler writes it. Once it does, this tool finds nothing to change and can stay in
the builds as a check.
