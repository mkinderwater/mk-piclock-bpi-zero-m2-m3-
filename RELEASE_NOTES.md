# mk-piclock v1.9.17 BPI-M2 Zero R18 Release Notes

This maintenance release brings the Banana Pi M2 Zero branch current with the shared Raspberry Pi v1.9.17 application changes while preserving all BPI-specific hardware, audio, GPIO, service, and installation behaviour.

## Web module context cleanup

- Removed the unused `$$` wrapper around `host.querySelectorAll(...)` from `app.js`.
- Removed `$$` from the frozen context supplied to all 11 GUI modules.
- Preserved each module's existing direct, scoped `querySelectorAll(...)` calls.
- Made no GUI or API behaviour changes.

## Story Mode network diagnostics

- An eight-second touch hold now opens OLED network diagnostics while music or a story is playing.
- A hold beginning during the Story Mode intro or title remains eligible to open diagnostics.
- Playback continues behind the diagnostic screen.
- Releasing after diagnostics opens cannot trigger random music or stop the story.
- Short and incomplete intro-time presses remain suppressed.
- Active alarms retain priority and must be dismissed before diagnostics can open.

## Retained BPI behaviour

- Banana Pi M2 Zero running Armbian 26 Minimal.
- OLED reset on gpiochip0 line 0 and D/C on line 2.
- Touch on line 21.
- Common-cathode RGB on lines 7, 8, and 9.
- SSD1322 on `/dev/spidev0.0`.
- Automatic ALSA card selection matching `MAX98357A`.
- Optional `MK_PICLOCK_ALSA_DEVICE` override.
- Mono MP3 sources forced to dual-mono stereo PCM for the H2+/H3 I2S path.
- MAX98357A SD/EN on PA1, physical pin 11.
- `sdmode-delay = <5>` and `simple-audio-card,mclk-fs = <256>` retained.
- Application-only installer; `/boot` and Device Tree configuration remain manual.

## Release identity

```text
Product:     1.9.17-bpi-m2-zero-r18
HTTP API:    1.26
Private IPC: 16
Platform:    BPI-M2 Zero
```
