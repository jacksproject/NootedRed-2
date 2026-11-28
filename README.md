# NootedRedOpt

Companion optimization kext for **NootedRed** on **macOS Tahoe (`Darwin 25`)** targeting an AMD Ryzen 7 7730U (`0x15E7` / `0x1638`) with 512MB UMA VRAM.

## How to Build
1. Place `Lilu` and `MacKernelSDK` next to `NootedRedOpt` (or let GitHub Actions clone them automatically).
2. Run:
   ```bash
   xmake f -p macosx -a x86_64 -m release -y
   xmake -y
   ```
3. In OpenCore `config.plist` (`Kernel -> Add`), place:
   - `Lilu.kext`
   - `NootedRed.kext`
   - `NootedRedOpt.kext` (**after** `Lilu.kext` and `NootedRed.kext`)

## Optional Boot-Args
- `-NRedOptSmooth` — Enables 60 Hz framebuffer pacing hints after `NootedRed` attaches.
- `-NRedOptVerbose` — Enables debug logging (`NRedOpt`).
- `-NRedOptOff` — Disables `NootedRedOpt` cleanly.
