# mk-piclock v1.9.17 BPI-M2 Zero R19 Pinouts

This document covers the Banana Pi M2 Zero 40-pin header used by R19 with `bpi-zero-clock 1.0.4-preview36` and kernel `6.12.101+deb13-armmp`. Touch is PA17 / physical pin 37; PA21 / physical pin 38 is free.

The application uses `/dev/gpiochip0` line offsets, not Raspberry Pi BCM numbers. Physical pin numbers refer to the BPI-M2 Zero CON2 header.

## Complete wiring

| Device | Signal | BPI signal | gpiochip0 line | Physical pin | Direction |
|:--|:--|:--|--:|--:|:--|
| SSD1322 OLED | Pin 2 VCC_IN | 3.3 V | - | 1 | Board to OLED |
| SSD1322 OLED | Pin 1 VSS | Ground | - | 6 | Common ground |
| SSD1322 OLED | Pin 5 D1 / DIN | PC0 / SPI0 MOSI | 64, SPI-owned | 19 | Board to OLED |
| SSD1322 OLED | Pin 4 D0 / CLK | PC2 / SPI0 clock | 66, SPI-owned | 23 | Board to OLED |
| SSD1322 OLED | Pin 16 CS# | PC3 / SPI0 CS0 | 67, SPI-owned | 24 | Board to OLED |
| SSD1322 OLED | Pin 14 D/C# | PA2 | 2 | 22 | Board to OLED |
| SSD1322 OLED | Pin 15 RES# | PA0 | 0 | 13 | Board to OLED |
| MAX98357A | VIN | 5 V | - | 2 | Board to amplifier |
| MAX98357A | GND | Ground | - | 14 | Common ground |
| MAX98357A | BCLK | PA19 / I2S0 BCLK | 19, I2S-owned | 27 | Board to amplifier |
| MAX98357A | LRC / LRCLK / WS | PA18 / I2S0 LRCLK | 18, I2S-owned | 28 | Board to amplifier |
| MAX98357A | DIN | PA20 / I2S0 DOUT | 20, I2S-owned | 40 | Board to amplifier |
| MAX98357A | SD / EN | PA1 | 1, codec-owned | 11 | Board to amplifier |
| TTP223B | VCC | 3.3 V | - | 17 | Board to sensor |
| TTP223B | GND | Ground | - | 39 | Common ground |
| TTP223B | OUT | PA17 | 17 | 37 | Sensor to board |
| RGB LED | Red anode through resistor | PA7 | 7 | 29 | Board to LED |
| RGB LED | Green anode through resistor | PA8 | 8 | 31 | Board to LED |
| RGB LED | Blue anode through resistor | PA9 | 9 | 33 | Board to LED |
| RGB LED | Common cathode | Ground | - | 30 | Common ground |
| Speaker | `+` | MAX98357A `SPK+` | - | - | Amplifier to speaker |
| Speaker | `-` | MAX98357A `SPK-` | - | - | Amplifier to speaker |

## Header map

```text
                              BPI-M2 Zero CON2

OLED VCC       <- 3.3 V       (1)  (2)  5 V          -> MAX98357A VIN
                              (3)  (4)  5 V          -> optional board power input
                              (5)  (6)  GND          -> OLED GND
                              (7)  (8)
External GND   <- GND         (9) (10)
MAX98357A EN   <- PA1        (11) (12)
OLED RST       <- PA0        (13) (14) GND           -> MAX98357A GND
                             (15) (16)
TTP223B VCC    <- 3.3 V      (17) (18)
OLED MOSI      <- PC0        (19) (20) GND
OLED MISO unused, PC1        (21) (22) PA2           -> OLED DC
OLED SCLK      <- PC2        (23) (24) PC3           -> OLED CS
                             (25) (26)
MAX98357A BCLK <- PA19       (27) (28) PA18          -> MAX98357A LRC
RGB red        <- PA7        (29) (30) GND           -> RGB common cathode
RGB green      <- PA8        (31) (32)
RGB blue       <- PA9        (33) (34) GND
                             (35) (36)
TTP223B OUT    <- PA17       (37) (38) PA21          -> FREE
TTP223B GND    <- GND        (39) (40) PA20          -> MAX98357A DIN
```

## SSD1322 OLED

This release documents the confirmed smaller 3.12-inch 256x64 SSD1322 module with a numbered 16-pin header. Follow the numbers printed on the OLED PCB. Do not infer pin 1 from the display orientation alone.

### OLED pins 1 through 16

| OLED pin | OLED signal | BPI-M2 Zero connection | Physical pin | Use |
|---:|:--|:--|---:|:--|
| 1 | VSS | Ground | 6 | Connected |
| 2 | VCC_IN | 3.3 V | 1 | Connected |
| 3 | NC | No connection | - | Leave disconnected |
| 4 | D0 / CLK | PC2 / SPI0 SCLK | 23 | Connected |
| 5 | D1 / DIN | PC0 / SPI0 MOSI | 19 | Connected |
| 6 | NC | No connection | - | Leave disconnected |
| 7 | NC | No connection | - | Leave disconnected |
| 8 | NC | No connection | - | Leave disconnected |
| 9 | NC | No connection | - | Leave disconnected |
| 10 | NC | No connection | - | Leave disconnected |
| 11 | NC | No connection | - | Leave disconnected |
| 12 | NC | No connection | - | Leave disconnected |
| 13 | NC | No connection | - | Leave disconnected |
| 14 | D/C# | PA2 / gpiochip0 line 2 | 22 | Connected |
| 15 | RES# | PA0 / gpiochip0 line 0 | 13 | Connected |
| 16 | CS# | PC3 / SPI0 CS0 | 24 | Connected |

Exact connected wiring:

```text
OLED pin 1  VSS      -> BPI ground, physical pin 6
OLED pin 2  VCC_IN   -> BPI 3.3 V, physical pin 1
OLED pin 4  D0/CLK   -> PC2 / SPI0 SCLK, physical pin 23
OLED pin 5  D1/DIN   -> PC0 / SPI0 MOSI, physical pin 19
OLED pin 14 D/C#     -> PA2 / gpiochip0 line 2, physical pin 22
OLED pin 15 RES#     -> PA0 / gpiochip0 line 0, physical pin 13
OLED pin 16 CS#      -> PC3 / SPI0 CS0, physical pin 24
```

The core opens:

```text
/dev/spidev0.0
```

The OLED does not use MISO. Leave BPI physical pin 21 disconnected unless another SPI device requires it.

This mapping is for the confirmed mk-piclock OLED. Other SSD1322 boards can use a different header order. Power this module from 3.3 V and configure it for 4-wire SPI.

## MAX98357A amplifier

```text
VIN   -> 5 V, physical pin 2
GND   -> GND, physical pin 14
BCLK  -> PA19, physical pin 27
LRC   -> PA18, physical pin 28
DIN   -> PA20, physical pin 40
SD/EN -> PA1, physical pin 11, gpiochip0 line 1
```

The `bpi-zero-clock 1.0.4-preview36` image owns PA18, PA19 and PA20 for I2S and PA1 for amplifier shutdown control. The codec driver keeps the amplifier disabled while idle and enables it after the I2S clocks stabilize. PA17 is the touch input; PA21 / physical pin 38 is free.

The speaker output is differential. Connect the speaker only between `SPK+` and `SPK-`. Do not connect either speaker terminal to ground.

## Touch sensor

```text
VCC -> 3.3 V, physical pin 17
GND -> GND, physical pin 39
OUT -> PA17, physical pin 37, gpiochip0 line 17
```

The core reads the touch line active-high and applies software debounce.

```text
Short press:    stop current audio
Hold 3 seconds: play random uploaded music
Hold 8 seconds: show network diagnostics
```

## Common-cathode RGB LED

```text
Red anode through resistor   -> PA7, physical pin 29, line 7
Green anode through resistor -> PA8, physical pin 31, line 8
Blue anode through resistor  -> PA9, physical pin 33, line 9
Common cathode               -> GND, physical pin 30
```

Use one 220 to 330 ohm resistor for each colour. Common-anode wiring is not supported by this release.

## Power

Use a regulated 5 V supply suitable for the board, OLED, and amplifier load. The board documentation specifies 5 V input and the 40-pin header provides 5 V on physical pins 2 and 4.

When powering through the header:

```text
External +5 V -> physical pin 4
External GND  -> physical pin 9
```

Do not connect USB power at the same time as a header power supply.

## Pre-power checklist

- Confirm pin 1 orientation.
- Confirm every module shares ground.
- Confirm OLED pin 1 is ground and OLED pin 2 is 3.3 V.
- Confirm OLED pins 3 and 6 through 13 are disconnected.
- Confirm OLED pin 4 is physical pin 23 and OLED pin 5 is physical pin 19.
- Confirm OLED pin 14 is physical pin 22, pin 15 is physical pin 13, and pin 16 is physical pin 24.
- Confirm TTP223B VCC is not on a GPIO line.
- Confirm amplifier BCLK, LRC, and DIN are physical pins 27, 28, and 40.
- Confirm touch OUT is physical pin 37 / PA17.
- Confirm physical pin 38 / PA21 is free.
- Confirm the RGB LED is common-cathode and each colour has a resistor.
- Confirm the speaker is connected only to `SPK+` and `SPK-`.
- Run `./install.sh` and confirm the SPI and MAX98357A devices before use.


## BPI audio clock requirements

The paired `bpi-zero-clock` image sets `simple-audio-card,mclk-fs = <256>` so the H3/H2+ I2S driver derives the correct master clock for 44.1 kHz and 48 kHz audio. mk-piclock also decodes all MP3 playback as two-channel PCM. This preserves standard two-slot I2S framing for the MAX98357A, including when the source MP3 is mono.
