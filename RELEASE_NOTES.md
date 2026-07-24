# mk-piclock v1.9.5 Release Notes

## MAX98357A managed shutdown

- Changed the recommended Raspberry Pi overlay from `dtoverlay=max98357a,no-sdmode` to `dtoverlay=max98357a,sdmode-pin=4`.
- Added MAX98357A SD / EN wiring to BCM GPIO4, physical pin 7.
- Lets the kernel disable the amplifier while idle, removing post-playback static and reducing idle hiss and transition noise.
- Existing clocks require only the wiring and `config.txt` change; no application rebuild is required.
- Updated `INSTALL.md` and `pinouts.md` with new-install and upgrade instructions.

## Font-independent clock positioning

- Renders TrueType and OpenType time text into a fixed-slot off-screen canvas.
- Derives slot width from the widest visible digit after OLED coverage quantization.
- Right-anchors each numeric glyph inside its stable slot while keeping the colon centred.
- Anchors the fixed slot grid itself, then places the final minute digit's last visible pixel at X=253.
- Keeps one clock origin across all 60 minute values while supporting proportional, monospaced, italic, and unusual-bearing fonts.
- Falls back to the built-in renderer when a selected font lacks a required digit or colon.

- Raised the alarm label and shared date/music footer baseline by one OLED pixel.
- Locked the TrueType clock to a fixed slot origin so changing minutes does not move the clock.
- Aligned the clock's final visible pixel with the date and music right edge at X=253.
- Matched the date/music two-pixel right margin to the alarm label's two-pixel left margin.
- Kept two pixels of space before the alarm label and two pixels between the label and dynamic separator.

## Image rendering quality

- Uses a maximum 64x48 clock image window with two-pixel safety margins from the screen edge, seconds line, and visible clock ink.
- Stores new converted images as 64x64 8-bit grayscale RAW sources instead of pre-quantized packed 4-bit pixels.
- Uses area resampling during PNG import and bilinear resizing for the final on-screen region.
- Applies ordered dithering and converts to the OLED's 16 grayscale levels only once, after the final crop and resize.
- Retains compatibility with 4-bit `.raw` files created by older releases.
- Uses the existing framebuffer as the compositor, so image and interface graphics are combined without maintaining duplicate Game Boy-style layer files.

## GUI consistency refresh

- Removed the standalone divider between RGB Lighting and Global Controls. Standard card spacing now separates them.
- Consolidated the shared GUI design rules into one master stylesheet.
- Removed repeated legacy declarations and module copies of shared component styling.
- Standardized card headers, controls, buttons, status tiles, details panels, warning states, tables, and mobile actions across all pages.
- Removed non-header form separators from System and image-library pages.
- Reserved danger styling for destructive actions.
- Advanced the GUI asset revision to 1.9.5.

## Display footer

- Removed the OLED Wi-Fi footer and its polling path; network details remain available through touch diagnostics.
- The footer shows `ALARM OFF` when no alarm is enabled, or the next scheduled alarm time such as `ALARM 6:00AM`.
- Added a dynamically positioned vertical pixel separator after the alarm label.
- The vertical separator intersects the horizontal seconds line and uses the exact same OLED brightness level.
- Song metadata uses the date's exact right-aligned display region and retains marquee scrolling for long titles.

## Clock fonts

- Added one simplified Clock font selector for built-in, installed Linux, and uploaded fonts.
- The API rescans readable `.ttf` and `.otf` files under `/usr/share/fonts` and `/usr/local/share/fonts` whenever the Display page loads.
- Uploaded fonts take precedence when selected or present.
- When no uploaded font applies, DejaVu Sans Mono is the default if installed.
- Added `sudo apt-get install fonts-dejavu` to the installation guide.

## Cleanup

- Removed obsolete OLED pill, Wi-Fi icon, music-note icon, network footer, and associated helper code.
- Removed redundant line-reading helpers and unused CSS utilities.
- Enforced unused-function and implicit-declaration build failures.
- Removed the unnecessary `gpiod` command package while retaining `libgpiod-dev`.

## Versions

```text
Product:     1.9.5
HTTP API:    1.26
Private IPC: 16
```

### Release refresh

- The dynamic footer separator now reaches the bottom OLED edge.
- Shared GUI component styles are defined once in `master.css`; module styles contain only module-specific rules.
- The default build normalizes future-dated project files before compiling to prevent incomplete builds caused by copied archive timestamps.
- GUI cache revision `1.9.5` forces browsers to load the consolidated styles.
- Modules fully covered by `master.css` no longer request empty or duplicate module stylesheets.
