#ifndef MK_PICLOCK_ASSET_FORMAT_H
#define MK_PICLOCK_ASSET_FORMAT_H

/* Images are stored as one 8-bit grayscale byte per source pixel. The OLED
 * conversion to 4-bit occurs only after the final crop and resize. Older
 * releases stored two 4-bit pixels per byte; those files remain readable. */
#define MP_IMAGE_WIDTH 64
#define MP_IMAGE_HEIGHT 64
#define MP_IMAGE_RAW_BYTES (MP_IMAGE_WIDTH * MP_IMAGE_HEIGHT)
#define MP_IMAGE_LEGACY_RAW_BYTES ((MP_IMAGE_WIDTH * MP_IMAGE_HEIGHT) / 2)
#define MP_IMAGE_RAW_SIZE_VALID(size_value) \
    ((size_value) == MP_IMAGE_RAW_BYTES || (size_value) == MP_IMAGE_LEGACY_RAW_BYTES)

#endif
