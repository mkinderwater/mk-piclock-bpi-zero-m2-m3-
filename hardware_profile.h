#ifndef MK_PICLOCK_HARDWARE_PROFILE_H
#define MK_PICLOCK_HARDWARE_PROFILE_H

/*
 * mk-piclock hardware profile for the Banana Pi M2 Zero running bpi-zero-clock 1.0.4-preview36.
 *
 * gpiochip0 line offsets are Allwinner port offsets exposed by libgpiod:
 *   PA0 = 0, PA2 = 2, PA7 = 7, PA8 = 8, PA9 = 9, PA17 = 17.
 */
#define MP_PLATFORM_PROFILE "BPI-M2 Zero"
#define MP_PRODUCT_VERSION "1.9.18-bpi-m2-zero-r23"

#define MP_OLED_SPI_DEV "/dev/spidev0.0"
#define MP_GPIO_CHIP "/dev/gpiochip0"

#define MP_GPIO_OLED_RST 0
#define MP_GPIO_OLED_DC 2
#define MP_GPIO_LED_RED 7
#define MP_GPIO_LED_GREEN 8
#define MP_GPIO_LED_BLUE 9
#define MP_GPIO_TOUCH 17

#define MP_ALSA_CARD_MATCH "MAX98357A"
#define MP_AUDIO_FORCE_STEREO 1

#endif
