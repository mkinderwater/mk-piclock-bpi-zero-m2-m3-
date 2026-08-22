# mk-piclock v1.9.18 BPI-M2 Zero R23 Release Notes

## R23 Story library status fix

- Story **Unplayed** count now comes from a lightweight summary scan and no longer waits for ID3/audio metadata parsing across the full library.
- Failed summary requests show `Unavailable` instead of remaining at `Loading...`.
- API contract is v1.28.

## Story Mode library processing

- Story Mode now uses persistent no-repeat play history. Random playback selects only unplayed stories; after the full library has played, the next random request automatically begins a fresh cycle.
- Manual story playback also marks a story played. The GUI can reset play history early.
- Story inventory and play history persist across normal upgrades.
- Story library scanning supports up to 1024 assets.
- Added `/opt/mk-piclock/assets/stories/upload/` for large SSH/SFTP transfers. No background watcher is used.
- The Stories GUI provides **Scan uploads** followed by **Process N stories**.
- Browser uploads accept up to 14 MP3s and stage them through the same import path.
- Story processing runs one file at a time using the speech profile: 96 kbps mono, 44.1 kHz, 16 kHz low-pass.
- Successful source uploads are removed only after validated processed output is installed. Failed uploads remain staged and are listed with individual errors.
- The GUI shows one compact batch progress indicator regardless of library size.

# mk-piclock v1.9.17 BPI-M2 Zero R21 Release Notes

## Serialized music upload and transcoding

- Music uploads remain limited to 14 MP3 files per batch in both the browser and API.
- The internal job table is now 14 slots, matching one full batch.
- Only one music batch may be received at a time. A competing upload is rejected before its request body is written to temporary storage.
- Transcoding starts only after the selected batch is fully staged and runs one song at a time.
- New music uploads are rejected while any song is queued or processing, avoiding upload I/O competing with transcoding CPU and SD-card I/O.
- All R19 base-image, touch, OLED, RGB LED, audio, alarm, story, message, font and GUI behavior is retained.

## R19 base-image migration retained
R19 moves the kid clock from the former Armbian-managed hardware setup to the same validated appliance image used by the current adult clock.

## New base image

```text
Base image:   bpi-zero-clock 1.0.4-preview36
Hardware:     bpi-m2-zero-r1
Kernel ABI:   6.12.101+deb13-armmp
Audio mode:   MAX98357A playback-only
```

- Removed the application-owned MAX98357A Device Tree overlay.
- Removed manual boot/overlay setup from the active installation path.
- Added exact base-image, kernel, DTB, audio, watchdog and first-boot verification before installation.
- The base image owns I2S0, MAX98357A SD/EN on PA1, the 5 ms enable delay and `mclk-fs = 256`.
- The application continues automatic ALSA card discovery and mono-to-dual-mono playback.

## Touch wiring migration

The new image uses the current hardware contract:

```text
TTP223B VCC -> 3.3 V / physical pin 17
TTP223B GND -> GND / physical pin 39
TTP223B OUT -> PA17 / physical pin 37 / gpiochip0 line 17
PA21 / physical pin 38 -> free
```

R18 used PA21 / physical pin 38 for touch. Existing kid-clock hardware must move only the TTP223B OUT wire from pin 38 to pin 37 when adopting the new image.

## Retained kid-clock hardware

- SSD1322 OLED on `/dev/spidev0.0`.
- OLED reset on PA0 / line 0 and D/C on PA2 / line 2.
- Common-cathode RGB LED on PA7, PA8 and PA9.
- MAX98357A BCLK/LRC/DIN on physical pins 27/28/40.
- MAX98357A SD/EN on physical pin 11, controlled by the base-image codec driver.
- All v1.9.17 alarms, images, Story Mode, messages, music, fonts and GUI behavior retained.

## Release identity

```text
Product:     1.9.18-bpi-m2-zero-r23
HTTP API:    1.26
Private IPC: 16
Platform:    BPI-M2 Zero
Base image:  bpi-zero-clock 1.0.4-preview36
```
