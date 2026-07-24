# mk-piclock v1.9.5 BPI-M2 Zero R5 Release Notes

This package ports the complete mk-piclock Kids v1.9.5 application to the Banana Pi M2 Zero and Armbian 26 Minimal.

## R5 installer scope

- `make install` performs no prerequisite, board, boot, overlay, device, dependency, user, or group checks.
- The root-only install path uses `systemd-sysusers` declaratively instead of conditional shell probes.
- Build-time future-date normalization and installer device-existence tests were removed.
- The application installer still does not inspect or modify `/boot`, `/boot/armbianEnv.txt`, or Device Tree overlays.
- The corrected MAX98357A overlay remains in `hardware/max98357a-bpi-m2-zero.dts` for explicit manual installation.
- `INSTALL.md` is the authoritative prerequisite sequence and now uses `apt-get` with the `fonts-dejavu` package.

## Audio corrections retained

- The overlay uses `simple-audio-card,mclk-fs = <256>`.
- Uploaded music remains encoded as mono MP3.
- The core expands mono MP3 audio to dual-mono stereo PCM during playback, producing a correct two-slot I2S frame.
- The core selects the `MAX98357A` ALSA card automatically, with an environment override.

## BPI hardware profile

- OLED D/C and reset use `/dev/gpiochip0` lines 2 and 0.
- Touch uses line 21.
- Common-cathode RGB uses lines 7, 8, and 9.
- SSD1322 uses `/dev/spidev0.0`.
- MAX98357A I2S uses PA18, PA19, and PA20.
- PA21 remains free for touch.
- Persistent udev permissions provide restricted SPI and GPIO service access.

## Application baseline

All v1.9.5 clock, alarm, story, image, music, lighting, diagnostics, backup, GUI, API, and IPC behavior is retained.

```text
Product:     1.9.5-bpi-m2-zero-r5
HTTP API:    1.26
Private IPC: 16
```
