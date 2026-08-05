# mk-piclock v1.9.17 BPI-M2 Zero R18: Build and Install

This release ports mk-piclock Kids to the Banana Pi M2 Zero running Armbian 26 Minimal.

| Product | HTTP API | Private IPC |
|:--|:--|:--|
| `1.9.17-bpi-m2-zero-r18` | `1.26` | `16` |

## Supported platform

- Banana Pi M2 Zero with Allwinner H2+ or H3
- Armbian 26 Minimal, 32-bit ARM, current kernel
- `overlay_prefix=sun8i-h3`
- SSD1322 256x64 OLED on SPI0
- MAX98357A I2S amplifier
- TTP223B touch sensor
- Common-cathode RGB LED

This is not the Raspberry Pi build. GPIO offsets, I2S pins, boot configuration, permissions, diagnostics, and wiring are specific to the BPI-M2 Zero.

> **Image-library upgrade:** this release uses only 128x64 RAW8 clock artwork. Before upgrading an installed clock, delete the existing Day Images and Bedtime Images in the GUI. After installation, upload the retained PNG files again. Older 64x64 RAW8 and packed RAW4 files are intentionally ignored.

## 1. Set time and install dependencies

Run the installation as root. `make install` does not elevate privileges or verify prerequisites.

```bash
timedatectl set-timezone America/Edmonton
timedatectl set-ntp true

apt-get update
apt-get install --no-install-recommends -y \
  build-essential \
  pkg-config \
  gpiod \
  libgpiod-dev \
  libpng-dev \
  libfreetype-dev \
  fonts-dejavu \
  libasound2-dev \
  libmpg123-dev \
  libmp3lame-dev \
  libmicrohttpd-dev \
  device-tree-compiler \
  unzip
```

Confirm libgpiod 2.x:

```bash
pkg-config --modversion libgpiod
```

## 2. Enable SSD1322 SPI0

Back up the Armbian boot environment:

```bash
cp /boot/armbianEnv.txt /boot/armbianEnv.txt.mk-piclock-backup
nano /boot/armbianEnv.txt
```

Use one `overlays=` line. Add `spi-spidev` to that line and add these parameters:

```ini
# mk-piclock SSD1322 OLED on SPI0
overlays=spi-spidev
param_spidev_spi_bus=0
param_spidev_spi_cs=0
param_spidev_max_freq=10000000
```

When another stock overlay already exists, keep it on the same line:

```ini
overlays=i2c0 spi-spidev
```

Do not add Raspberry Pi settings such as `dtparam=`, `dtoverlay=`, or `gpu_mem=`. Armbian does not use Raspberry Pi `config.txt` syntax.

## 3. Upload and extract the release

From another computer:

```bash
scp mk-piclock-v1.9.17-bpi-m2-zero-r18-release.zip \
  root@<clock-ip>:/root/
scp mk-piclock-v1.9.17-bpi-m2-zero-r18-release.zip.sha256 \
  root@<clock-ip>:/root/
```

On the clock:

```bash
cd /root
sha256sum -c mk-piclock-v1.9.17-bpi-m2-zero-r18-release.zip.sha256
rm -rf mk-piclock-v1.9.17-bpi-m2-zero-r18
unzip mk-piclock-v1.9.17-bpi-m2-zero-r18-release.zip
cd mk-piclock-v1.9.17-bpi-m2-zero-r18
```

## 4. Install the MAX98357A overlay manually

The application installer does not modify `/boot`, `/boot/armbianEnv.txt`, or Device Tree overlays.

Confirm the bundled overlay contains the required 256x master-clock setting and SD/EN control:

```bash
grep -nE 'simple-audio-card,mclk-fs|sdmode-gpios|sdmode-delay' \
  hardware/max98357a-bpi-m2-zero.dts
```

Expected:

```text
sdmode-gpios = <&pio 0 1 0>;
sdmode-delay = <5>;
simple-audio-card,mclk-fs = <256>;
```

Install the overlay explicitly:

```bash
armbian-add-overlay hardware/max98357a-bpi-m2-zero.dts
```

Confirm Armbian registered it:

```bash
grep '^user_overlays=' /boot/armbianEnv.txt
```

The line must include:

```text
max98357a-bpi-m2-zero
```

There must be only one `user_overlays=` line. Keep multiple custom overlays space-separated on that line.

The overlay enables:

- PA18, physical pin 28: LRCLK
- PA19, physical pin 27: BCLK
- PA20, physical pin 40: audio data
- PA1, physical pin 11: MAX98357A SD/EN

Connect the amplifier SD/EN pin only to PA1. Remove any former SD/EN connection to 3.3 V or 5 V. PA21, physical pin 38, remains available for the touch sensor.

## 5. Reboot and verify the hardware

Device Tree and SPI changes become active during boot:

```bash
sync
systemctl reboot
```

If the normal reboot request times out:

```bash
sync
systemctl reboot --force
```

After reconnecting:

```bash
ls -l /dev/spidev0.0 /dev/gpiochip0
aplay -l
cat /proc/asound/cards
```

Expected:

- `/dev/spidev0.0` exists
- `/dev/gpiochip0` exists
- ALSA card `MAX98357A` exists

Confirm the installed overlay has the corrected clock setting:

```bash
DTBO=$(find /boot -type f -name 'max98357a-bpi-m2-zero.dtbo' -print -quit)
echo "$DTBO"
dtc -I dtb -O dts "$DTBO" 2>/dev/null | \
  grep -E 'simple-audio-card,mclk-fs|sdmode-gpios|sdmode-delay'
```

Expected:

```text
sdmode-gpios
sdmode-delay = <0x05>;
simple-audio-card,mclk-fs = <0x100>;
```

`0x100` is hexadecimal for 256. The SD/EN GPIO suppresses idle static and reduces start and stop noise by shutting the amplifier down between playback events.

Test audio directly:

```bash
speaker-test \
  -D plughw:CARD=MAX98357A,DEV=0 \
  -c 2 \
  -r 48000 \
  -F S16_LE \
  -t sine
```

Stop with `Ctrl+C`.

## 6. Build

The M2 Zero has 512 MB RAM. Two build jobs are conservative:

```bash
make clean
make -j2
```

Confirm both binaries exist:

```bash
ls -lh mk-piclock-core mk-piclock-api
```

## 7. Install the application

Run:

```bash
make install
```

`make install` must be run as root. It does not use `sudo` or test whether the documented prerequisites were completed.

`make install` stays within the application layer. It:

- creates restricted service users and required groups
- installs persistent SPI and GPIO udev permissions
- grants the core access to audio, SPI, and GPIO
- installs both binaries, assets, web files, API schema, and systemd units
- preserves existing configuration and uploaded media
- enables and restarts the core and API services

It does not:

- edit `/boot/armbianEnv.txt`
- install, compile, validate, or remove Device Tree overlays
- call `armbian-add-overlay`
- reboot the board

## 8. Verify services

```bash
systemctl --no-pager --full status \
  mk-piclock-core.service \
  mk-piclock-api.service
```

Expected device permissions after installation:

```text
/dev/spidev0.0  root spi   0660
/dev/gpiochip0  root gpio  0660
```

Both services should be active.

## 9. Open the GUI

```text
http://<clock-ip>:8080/
```

## Hardware profile

The BPI build uses these libgpiod line offsets on `/dev/gpiochip0`:

| Function | Allwinner pin | Line | Physical pin |
|:--|:--|--:|--:|
| OLED reset | PA0 | 0 | 13 |
| OLED D/C | PA2 | 2 | 22 |
| RGB red | PA7 | 7 | 29 |
| RGB green | PA8 | 8 | 31 |
| RGB blue | PA9 | 9 | 33 |
| Touch | PA21 | 21 | 38 |

SPI0 uses `/dev/spidev0.0`:

| Function | Allwinner pin | Physical pin |
|:--|:--|--:|
| MOSI | PC0 | 19 |
| MISO, unused by OLED | PC1 | 21 |
| Clock | PC2 | 23 |
| CE0 / CS | PC3 | 24 |

See `pinouts.md` before applying power.

## Audio behavior

The API intentionally re-encodes uploaded music as mono MP3. This reduces storage use and is appropriate for the single-speaker clock.

The BPI core decodes that mono MP3 as dual-mono stereo PCM before ALSA playback. The sample rate is unchanged. Duplicating each mono sample into both I2S slots gives the H2+/H3 controller and MAX98357A a standard two-slot I2S frame, preventing slow and low-pitched playback.

The required pair is:

```text
Device Tree: simple-audio-card,mclk-fs = <256>
Playback:    MPG123_FORCE_STEREO
```

Do not remove either BPI-specific correction.

The core first checks the optional environment variable:

```text
MK_PICLOCK_ALSA_DEVICE
```

When unset, it finds the `MAX98357A` ALSA card and opens its first playback device through `plughw`. It falls back to ALSA `default` only when no matching card exists.

To force a device:

```bash
systemctl edit mk-piclock-core.service
```

```ini
[Service]
Environment=MK_PICLOCK_ALSA_DEVICE=plughw:0,0
```

Then:

```bash
systemctl daemon-reload
systemctl restart mk-piclock-core.service
```

## Logs

```bash
journalctl -u mk-piclock-core.service -f
journalctl -u mk-piclock-api.service -f
```

Recent logs:

```bash
journalctl --no-pager -n 100 \
  -u mk-piclock-core.service \
  -u mk-piclock-api.service
```

The core log should identify:

- touch on `gpiochip0 line 21`
- RGB on lines `7/8/9`
- the selected ALSA playback device
- OLED initialization

## Troubleshooting

### OLED unavailable

```bash
ls -l /dev/spidev0.0 /dev/gpiochip0
grep -E '^(overlay_prefix|overlays|param_spidev|user_overlays)=' \
  /boot/armbianEnv.txt
journalctl -u mk-piclock-core.service --no-pager -n 100
```

Confirm OLED D/C is physical pin 22 and reset is physical pin 13. The software uses line 2 and line 0.

### No sound

```bash
aplay -l
cat /proc/asound/cards
dmesg | grep -Ei 'max98357|simple-card|i2s|asoc'
journalctl -u mk-piclock-core.service --no-pager -n 100
```

Test ALSA directly:

```bash
speaker-test \
  -D plughw:CARD=MAX98357A,DEV=0 \
  -c 2 \
  -r 48000 \
  -F S16_LE \
  -t sine
```

Confirm the amplifier uses physical pins 27, 28, and 40. Physical pin 38 is reserved for touch.

### Audio is slow or low-pitched

Confirm the installed overlay still has the 256x setting:

```bash
DTBO=$(find /boot -type f -name 'max98357a-bpi-m2-zero.dtbo' -print -quit)
dtc -I dtb -O dts "$DTBO" 2>/dev/null | \
  grep -E 'simple-audio-card,mclk-fs|sdmode-gpios|sdmode-delay'
```

Expected:

```text
sdmode-gpios
sdmode-delay = <0x05>;
simple-audio-card,mclk-fs = <0x100>;
```

Confirm no clock-ratio error occurred:

```bash
dmesg | grep -Ei 'unsupported oversample|i2s|asoc'
```

The current release must also be installed so mono MP3 files are expanded to two-channel PCM during playback. Rebuild and reinstall from this R10 package if an older BPI binary remains.

### Touch unavailable

```bash
gpioinfo /dev/gpiochip0 | sed -n '1,30p'
```

Touch must be on PA21, physical pin 38, `gpiochip0` line 21. Power the TTP223B from 3.3 V.

### RGB unavailable

Confirm the common-cathode LED uses:

- PA7 / line 7 / physical pin 29
- PA8 / line 8 / physical pin 31
- PA9 / line 9 / physical pin 33

Each colour requires its own resistor.

### Permission denied

```bash
getent group spi gpio audio
id mk-piclock-core
ls -l /dev/spidev0.0 /dev/gpiochip0
```

Reapply the installed rule:

```bash
udevadm control --reload-rules
udevadm trigger --subsystem-match=spidev --action=change
udevadm trigger --subsystem-match=gpio --action=change
systemctl restart mk-piclock-core.service
```

## Upgrade

Extract the new BPI release into a new directory, then run:

```bash
make clean
make -j2
make install
```

`make install` assumes every hardware, dependency, and boot step above was completed successfully. It performs no prerequisite validation.

The application installer preserves `/opt/mk-piclock/config` and user-added media. It does not change the existing Armbian boot configuration or Device Tree overlay. Reinstall the bundled overlay manually only when its source has changed in the release notes.
