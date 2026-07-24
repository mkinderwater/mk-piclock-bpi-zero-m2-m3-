# mk-piclock v1.9.5 BPI-M2 Zero Pinouts

This document covers the Banana Pi M2 Zero 40-pin header used by the BPI release.

The application uses `/dev/gpiochip0` line offsets, not Raspberry Pi BCM numbers. Physical pin numbers refer to the BPI-M2 Zero CON2 header.

## Complete wiring

| Device | Signal | BPI signal | gpiochip0 line | Physical pin | Direction |
|:--|:--|:--|--:|--:|:--|
| SSD1322 OLED | VCC | 3.3 V | - | 1 | Board to OLED |
| SSD1322 OLED | GND | Ground | - | 6 | Common ground |
| SSD1322 OLED | DIN / MOSI | PC0 / SPI0 MOSI | 64, SPI-owned | 19 | Board to OLED |
| SSD1322 OLED | CLK | PC2 / SPI0 clock | 66, SPI-owned | 23 | Board to OLED |
| SSD1322 OLED | CS | PC3 / SPI0 CS0 | 67, SPI-owned | 24 | Board to OLED |
| SSD1322 OLED | DC / A0 | PA2 | 2 | 22 | Board to OLED |
| SSD1322 OLED | RST / RES | PA0 | 0 | 13 | Board to OLED |
| MAX98357A | VIN | 5 V | - | 2 | Board to amplifier |
| MAX98357A | GND | Ground | - | 14 | Common ground |
| MAX98357A | BCLK | PA19 / I2S0 BCLK | 19, I2S-owned | 27 | Board to amplifier |
| MAX98357A | LRC / LRCLK / WS | PA18 / I2S0 LRCLK | 18, I2S-owned | 28 | Board to amplifier |
| MAX98357A | DIN | PA20 / I2S0 DOUT | 20, I2S-owned | 40 | Board to amplifier |
| MAX98357A | SD / EN | Preserve proven module wiring | - | - | Module-specific |
| TTP223B | VCC | 3.3 V | - | 17 | Board to sensor |
| TTP223B | GND | Ground | - | 39 | Common ground |
| TTP223B | OUT | PA21 | 21 | 38 | Sensor to board |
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
                             (11) (12)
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
                             (37) (38) PA21          -> TTP223B OUT
TTP223B GND    <- GND        (39) (40) PA20          -> MAX98357A DIN
```

## SSD1322 OLED

The core opens:

```text
/dev/spidev0.0
```

Software-controlled lines:

```text
DC:    /dev/gpiochip0 line 2, PA2, physical pin 22
RESET: /dev/gpiochip0 line 0, PA0, physical pin 13
```

The OLED does not use MISO. Leave physical pin 21 disconnected unless another SPI device requires it.

Power the OLED at the voltage required by the specific module. This build assumes the tested module accepts 3.3 V logic and is powered from 3.3 V.

## MAX98357A amplifier

```text
VIN   -> 5 V, physical pin 2
GND   -> GND, physical pin 14
BCLK  -> PA19, physical pin 27
LRC   -> PA18, physical pin 28
DIN   -> PA20, physical pin 40
SD/EN -> preserve the wiring used on the proven Raspberry Pi installation; leave unconnected only when that same module operated that way
```

The custom overlay uses only PA18, PA19, and PA20. PA21 remains the touch input.

The speaker output is differential. Connect the speaker only between `SPK+` and `SPK-`. Do not connect either speaker terminal to ground.

## Touch sensor

```text
VCC -> 3.3 V, physical pin 17
GND -> GND, physical pin 39
OUT -> PA21, physical pin 38, gpiochip0 line 21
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
- Confirm OLED VCC and TTP223B VCC are not on GPIO lines.
- Confirm OLED DC is physical pin 22 and reset is physical pin 13.
- Confirm OLED CS is physical pin 24.
- Confirm amplifier BCLK, LRC, and DIN are physical pins 27, 28, and 40.
- Confirm physical pin 38 is reserved for touch.
- Confirm the RGB LED is common-cathode and each colour has a resistor.
- Confirm the speaker is connected only to `SPK+` and `SPK-`.
- Run `make install`, reboot, and confirm the SPI and MAX98357A devices before use.


## BPI audio clock requirements

The Banana Pi overlay sets `simple-audio-card,mclk-fs = <256>` so the H3/H2+ I2S driver derives the correct master clock for 44.1 kHz and 48 kHz audio. mk-piclock also decodes all MP3 playback as two-channel PCM. This preserves standard two-slot I2S framing for the MAX98357A, including when the source MP3 is mono.
