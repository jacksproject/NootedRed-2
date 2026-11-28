# NootedRedOpt

Companion optimization kext for **NootedRed** on **macOS Tahoe (`Darwin 25`)** targeting an AMD Ryzen 7 7730U (`0x15E7` / `0x1638`) with 512MB UMA VRAM.

## Build
```bash
rm -rf build .xmake
xmake f -p macosx -a x86_64 -m release -y -c
xmake -y
```
