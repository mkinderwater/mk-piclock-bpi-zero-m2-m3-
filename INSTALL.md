# mk-piclock v1.9.17 BPI-M2 Zero R19 installation

This release is paired with the iCube `bpi-zero-clock 1.0.4-preview36` Banana Pi M2 Zero image.

The application no longer installs or carries a MAX98357A Device Tree overlay. SPI, I2S, amplifier SD/EN control, the clock DTB, volatile logging, watchdog policy, and first-boot Wi-Fi provisioning are owned by the base image.

## Required base image

```text
Product:      bpi-zero-clock
Version:      1.0.4-preview36
Hardware:     bpi-m2-zero-r1
Kernel ABI:   6.12.101+deb13-armmp
Audio:        MAX98357A playback-only
Touch input:  PA17 / physical pin 37
Pin 38:       free
```

Do not install this release over the old Armbian-based kid-clock image. Flash the current `bpi-zero-clock 1.0.4-preview36` image first and complete its normal FAT32 Wi-Fi provisioning/first boot.

## Wiring changes from R18

R18 used TTP223B OUT on PA21 / physical pin 38. The new base image reserves the current clock contract as:

```text
TTP223B VCC -> 3.3 V, physical pin 17
TTP223B GND -> GND, physical pin 39
TTP223B OUT -> PA17, physical pin 37, gpiochip0 line 17
Physical pin 38 / PA21 -> free
```

Power the clock off before moving the touch signal wire.

The MAX98357A remains:

```text
VIN   -> 5 V, physical pin 2
GND   -> GND, physical pin 14
BCLK  -> PA19, physical pin 27
LRC   -> PA18, physical pin 28
DIN   -> PA20, physical pin 40
SD/EN -> PA1, physical pin 11
```

The base image owns PA1 and applies the 5 ms codec-driver enable delay. The application does not drive SD/EN directly.

See `pinouts.md` for the complete OLED, touch, RGB LED, amplifier, speaker, and power map.

## 1. Verify the base image

After the image has completed first boot and Wi-Fi is connected:

```bash
cat /etc/bpi-zero-clock-release
uname -r
bpi-zero-diag
```

Expected kernel:

```text
6.12.101+deb13-armmp
```

The application installer performs the full hardware verification again and stops if the image contract is wrong.

## 2. Copy and extract the release

Example:

```bash
scp mk-piclock-v1.9.18-bpi-m2-zero-r23-release.zip root@<clock-ip>:/root/
ssh root@<clock-ip>
cd /root
unzip mk-piclock-v1.9.18-bpi-m2-zero-r23-release.zip
cd mk-piclock-v1.9.18-bpi-m2-zero-r23
```

## 3. Install

Run as root:

```bash
./install.sh
```

The installer:

1. verifies the exact `bpi-zero-clock 1.0.4-preview36` hardware contract;
2. verifies the running `6.12.101+deb13-armmp` kernel;
3. verifies first boot, watchdog, tmpfs, SPI, GPIO and MAX98357A playback hardware;
4. installs only missing Debian build/runtime packages;
5. validates the release payload;
6. builds the core and API;
7. installs the service users, udev permissions, binaries, web GUI and systemd services;
8. restarts the clock services.

The installer does not modify `/boot`, the base-image DTB, I2S configuration, amplifier control, Wi-Fi provisioning, journald policy, or watchdog policy.

User content under `/opt/mk-piclock/assets` and `/opt/mk-piclock/config` is preserved during an application reinstall.

## 4. Verify the application

```bash
systemctl --no-pager --full status mk-piclock-core.service
systemctl --no-pager --full status mk-piclock-api.service
cat /etc/mk-piclock-release
```

Open:

```text
http://<clock-ip>:8080/
```

## 5. Hardware checks

```bash
ls -l /dev/spidev0.0 /dev/gpiochip0
cat /proc/asound/cards
cat /proc/asound/pcm
```

The MAX98357A should appear as a playback device. No microphone/capture path is required for the kid clock.

Touch test:

- short press during audio stops playback;
- hold/release starts random music according to the configured touch hold;
- continued hold opens network diagnostics;
- ten short taps starts Story Mode when enabled.

If touch does not respond after migrating from R18, confirm OUT moved from physical pin 38 to physical pin 37. VCC remains pin 17 and GND remains pin 39.

## Updating the application later

Extract the newer kid-clock package into a new directory and run:

```bash
./install.sh
```

Do not reinstall or modify the base image unless the release notes explicitly change the required `bpi-zero-clock` version.
