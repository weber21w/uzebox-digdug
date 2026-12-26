# Dig Dug Arcade 128K for Uzebox

100% AVR assembly arcade conversion of **Dig Dug (Namco 1982 rev 2)** for the Uzebox console (ATmega644 @ 28.63636 MHz) with 128 KiB SPI RAM stage caching, 1-frame controller latency fix, simultaneous **Local 2P co-op**, and **2P UzeNet online lockstep multiplayer**.

Play in your browser on UzeNet: **[https://uzenet.us/try/?rom=DIGDUG82](https://uzenet.us/try/?rom=DIGDUG82)**

## Release ROM

Copy only [`dist/DIGDUG.UZE`](dist/DIGDUG.UZE) (`62,688` bytes) to the SD card. All stage, sprite, audio, and 736-byte flame dependency assets are bundled inside the single `.uze` file.

| Metric | Value |
| --- | --- |
| Program Flash | `61,408 / 61,440 B` (`32 B` free below bootloader) |
| Static SRAM | `3,996 / 4,096 B` (`87 B` peak observed stack, `13 B` untouched gap) |
| RAM Tiles | `63` (full Mode 13 budget retained) |
| Audio + UART Mixer | 3-voice Namco WSG + half-duplex 57,600-baud UART in `225` HSYNC cycles (`1820` cycles/scanline exact) |
| Hardware Requirements | 128 KiB SPI RAM (`spiram=2`), ESP8266 (`esp8266=default`) for UzeNet |
| UzeNet Room ROM ID | `DIGDUG82` (UART-v4 binary lockstep, PA7 open-drain flow control) |
| Program CRC-32 | `0xd55139f5` |

## Features

- **1P Arcade Parity**: Verified across `5,522 / 5,522` native gameplay ticks (`0` mismatches) against MAME `digdug` (Namco rev 2), including progressive half-tile dirt carving, 4-stage enemy inflation, Fygar flames, rock drops, bonus vegetables, attract demo, and zero-DC anti-aliased Namco WSG audio.
- **1-Frame Latency Fix**: Controller sampling runs immediately before `ArcadeFrame` inside the private Mode 13 kernel, removing the stock Uzebox 1-frame input delay.
- **Title Menu (`LOCAL 1P` / `LOCAL 2P` / `UZENET`)**:
  - **LOCAL 1P**: Classic 1-player arcade mode (pressing Start immediately launches 1P).
  - **LOCAL 2P**: Simultaneous 2-player co-op sharing one viewport/camera, independent digging & pumping, double-pumping enemies, teammate-lethal falling rocks, and shared-life team-wipe respawn (if either player clears the round, both return next round).
  - **UZENET**: 2-player online lockstep over real hardware ESP8266 or the [UzeNet web emulator](https://uzenet.us/try/?rom=DIGDUG82) using UzeNet UART-v4 (`57,600` baud, PA7 open-drain flow control, `0x7e`/`0x7d` HDLC framing, CRC-8/ATM `0x07`, warm `UM_CANCEL` session reuse, PD3 hard reset on fault, and `IsRunningInEmulator() >= 2` guard against emulator-driven netplay conflicts).

## Controls

| Action | SNES / Uzebox | Web Emulator Keyboard |
| --- | --- | --- |
| Move / Dig | D-Pad | Arrow Keys |
| Pump / Harpoon | `A` or `B` | `S` or `A` |
| Start / Confirm | `Start` | `Enter` |
| Cancel UzeNet Matchmaking | `B` | `A` |
| Leave Active UzeNet Match | `Start + Select` | `Enter + Tab` |

## Building from Source

The active 128K build compiles **36 assembly inputs and zero C translation units** (`avr-gcc` is used strictly as assembler and linker). No original arcade ROM files are required or included in this repository.

Prerequisites: `avr-gcc`, `avr-objcopy`, `avr-size`, `avr-nm`, `python3`, and Uzebox `packrom` (auto-detected at `../../../../bin/packrom` inside a Uzebox tree, or override with `PACKROM=/path/to/packrom`).

```bash
make
# or directly:
make -C arcade/game-128k PACKROM=/path/to/packrom
```

`make` builds `arcade/game-128k/DIGDUG-arcade-128k.uze`, runs the linked-address/SRAM/RAM-tile verifier (`tools/verify_mode13_link.py`) and assembly-only audit (`tools/audit_assembly_runtime.py`), and copies the output to `default/DIGDUG-ARCADE-128K.uze`.

If you supply your own legally dumped Namco rev-2 files under `assets/arcade/`, you can explicitly regenerate the Uzebox-format tables with:

```bash
make -C arcade/game-128k REGENERATE_ASSETS=1
```

## Verification Suites

Automated CUzeboxEx test suites live under `arcade/tools/` (set `CUEX_EMULATOR=/path/to/cuzebox` if CUzeboxEx is not in a sibling `cuzebox-ex/` directory):

```bash
python3 arcade/tools/test_single_uze_cuzebox.py
python3 arcade/tools/smoke_cuzebox.py
python3 arcade/tools/test_frontend_cuzebox.py
python3 arcade/tools/test_scrolling_hud_cuzebox.py
python3 arcade/tools/test_ram_tiles_cuzebox.py
python3 arcade/tools/test_continue_cuzebox.py
python3 arcade/tools/test_gameover_cuzebox.py
python3 arcade/tools/test_coop_2p.py
python3 arcade/tools/test_uzenet_v4.py
```

## Credits & References

- Uzebox kernel and Mode 13 foundation: [Uzebox](https://github.com/Uzebox/uzebox)
- Official emulator: [CUzeboxEX](https://github.com/weber21w/cuzebox-ex)
- UzeNet online server & browser gateway: [uzenet-main](https://github.com/weber21w/uzenet-main)
- Arcade behavior reference: [digdug-decomp](https://github.com/Suspence00/digdug-decomp) (MIT; see [`arcade/COPYING.decomp.txt`](arcade/COPYING.decomp.txt))
