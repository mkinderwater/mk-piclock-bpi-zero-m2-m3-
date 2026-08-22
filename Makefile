CC ?= gcc
PKG_CONFIG ?= pkg-config
CPPFLAGS ?=
CFLAGS ?= -O2
WARNINGS = -Wall -Wextra -Wformat=2 -Werror=unused-function -Werror=implicit-function-declaration
C_STANDARD = -std=gnu11
LDFLAGS ?=
DEBIAN_PACKAGE_FILE := packaging/debian-packages.txt

CORE_CPPFLAGS = $(CPPFLAGS) -I/usr/include/freetype2
CORE_CFLAGS = $(C_STANDARD) $(WARNINGS) $(CFLAGS)
CORE_LIBS ?= -lgpiod -lfreetype -lasound -lmpg123 -pthread

MHD_CFLAGS := $(shell $(PKG_CONFIG) --cflags libmicrohttpd 2>/dev/null)
MHD_LIBS := $(shell $(PKG_CONFIG) --libs libmicrohttpd 2>/dev/null)
API_CPPFLAGS = $(CPPFLAGS) $(MHD_CFLAGS) -I/usr/include/freetype2 -I/usr/include/libpng16
API_CFLAGS = $(C_STANDARD) $(WARNINGS) $(CFLAGS)
API_LIBS ?= $(if $(strip $(MHD_LIBS)),$(MHD_LIBS),-lmicrohttpd) -lpng -lfreetype -lmpg123 -lmp3lame -pthread

.PHONY: all build clean install deploy uninstall require-root check-hardware validate-release validate-build

all: build

build: mk-piclock-core mk-piclock-api

mk-piclock-core: mk-piclock.c led_control.c font_catalog.c util.c hardware_profile.h ipc_protocol.h asset_format.h led_control.h font_catalog.h util.h
	$(CC) $(CORE_CPPFLAGS) $(CORE_CFLAGS) mk-piclock.c led_control.c font_catalog.c util.c $(LDFLAGS) $(CORE_LIBS) -o $@

mk-piclock-api: mk-piclock-api.c asset_store.c music_jobs.c story_import.c font_catalog.c util.c hardware_profile.h ipc_protocol.h asset_format.h asset_store.h music_jobs.h story_import.h font_catalog.h util.h
	$(CC) $(API_CPPFLAGS) $(API_CFLAGS) mk-piclock-api.c asset_store.c music_jobs.c story_import.c font_catalog.c util.c $(LDFLAGS) $(API_LIBS) -o $@

require-root:
	@if [ "$$(id -u)" -ne 0 ]; then echo "ERROR: this target must be run as root."; exit 1; fi

check-hardware: require-root
	@./hardware/verify-bpi-hardware.sh

validate-release:
	@test -s VERSION || { echo "ERROR: VERSION is missing or empty"; exit 1; }
	@grep -q 'MP_PRODUCT_VERSION "1.9.18-bpi-m2-zero-r23"' hardware_profile.h || { echo "ERROR: hardware profile release identity is stale"; exit 1; }
	@grep -q 'MP_GPIO_TOUCH 17' hardware_profile.h || { echo "ERROR: touch input is not PA17"; exit 1; }
	@grep -q 'EXPECTED_VERSION=1.0.4-preview36' hardware/verify-bpi-hardware.sh && grep -q 'EXPECTED_KERNEL=6.12.101+deb13-armmp' hardware/verify-bpi-hardware.sh || { echo "ERROR: base image contract is stale"; exit 1; }
	@test ! -e hardware/max98357a-bpi-m2-zero.dts || { echo "ERROR: application-owned MAX98357A overlay must not ship"; exit 1; }
	@! grep -qiE 'armbian-add-overlay|user_overlays=|max98357a-bpi-m2-zero\.dts' README.md INSTALL.md pinouts.md RELEASE_NOTES.md || { echo "ERROR: active documentation still instructs application-owned overlay setup"; exit 1; }
	@echo "OK      Release payload matches bpi-zero-clock 1.0.4-preview36"

validate-build:
	@test -x mk-piclock-core || { echo "ERROR: mk-piclock-core was not built"; exit 1; }
	@test -x mk-piclock-api || { echo "ERROR: mk-piclock-api was not built"; exit 1; }
	@echo "OK      Build outputs validated"

install: require-root
	@./install.sh

deploy: require-root all
	install -m 0644 hardware/mk-piclock.sysusers /usr/lib/sysusers.d/mk-piclock.conf
	systemd-sysusers /usr/lib/sysusers.d/mk-piclock.conf
	install -m 0644 hardware/60-mk-piclock-bpi.rules /etc/udev/rules.d/60-mk-piclock-bpi.rules
	udevadm control --reload-rules || true
	udevadm trigger --subsystem-match=spidev --action=change || true
	udevadm trigger --subsystem-match=gpio --action=change || true
	mkdir -p /opt/mk-piclock/assets/images \
		/opt/mk-piclock/assets/bedtime-images \
		/opt/mk-piclock/assets/music \
		/opt/mk-piclock/assets/music/.processing \
		/opt/mk-piclock/assets/stories \
		/opt/mk-piclock/assets/stories/upload \
		/opt/mk-piclock/assets/fonts \
		/opt/mk-piclock/config
	chown -R mk-piclock-api:mk-piclock /opt/mk-piclock/assets
	chmod -R u=rwX,g=rX,o= /opt/mk-piclock/assets
	chmod 0770 /opt/mk-piclock/assets/stories/upload
	chown -R mk-piclock-core:mk-piclock /opt/mk-piclock/config
	chmod -R u=rwX,g=rwX,o= /opt/mk-piclock/config
	install -m 0755 mk-piclock-core /opt/mk-piclock/mk-piclock-core
	install -m 0755 mk-piclock-api /opt/mk-piclock/mk-piclock-api
	install -m 0644 VERSION /opt/mk-piclock/VERSION
	install -m 0640 -o root -g mk-piclock assets/default-alarm.mp3 /opt/mk-piclock/assets/default-alarm.mp3
	install -m 0640 -o root -g mk-piclock assets/message-chime.mp3 /opt/mk-piclock/assets/message-chime.mp3
	rm -rf /opt/mk-piclock/web /opt/mk-piclock/api
	install -d -m 0755 /opt/mk-piclock/web /opt/mk-piclock/api
	cp -a web/. /opt/mk-piclock/web/
	chown -R root:root /opt/mk-piclock/web
	chmod -R a=rX /opt/mk-piclock/web
	install -m 0644 api/openapi-v1.json /opt/mk-piclock/api/openapi-v1.json
	install -m 0644 mk-piclock-core.service /etc/systemd/system/mk-piclock-core.service
	install -m 0644 mk-piclock-api.service /etc/systemd/system/mk-piclock-api.service
	systemctl daemon-reload
	systemctl enable mk-piclock-core.service mk-piclock-api.service
	systemctl restart mk-piclock-core.service mk-piclock-api.service
	printf '%s\n' 'PRODUCT=mk-piclock' 'VERSION=1.9.18-bpi-m2-zero-r23' 'BASE_IMAGE=bpi-zero-clock' 'BASE_IMAGE_VERSION=1.0.4-preview36' 'KERNEL_ABI=6.12.101+deb13-armmp' > /etc/mk-piclock-release
	@echo "Installed mk-piclock on the validated bpi-zero-clock image."
	@echo "Base-image boot configuration and Device Tree are unchanged."

uninstall: require-root
	-systemctl disable --now mk-piclock-api.service mk-piclock-core.service
	rm -f /etc/systemd/system/mk-piclock-api.service /etc/systemd/system/mk-piclock-core.service
	rm -f /etc/udev/rules.d/60-mk-piclock-bpi.rules /usr/lib/sysusers.d/mk-piclock.conf /etc/mk-piclock-release
	-udevadm control --reload-rules
	rm -f /opt/mk-piclock/mk-piclock-api /opt/mk-piclock/mk-piclock-core /opt/mk-piclock/VERSION /opt/mk-piclock/assets/default-alarm.mp3 /opt/mk-piclock/assets/message-chime.mp3
	rm -rf /opt/mk-piclock/web /opt/mk-piclock/api
	systemctl daemon-reload

clean:
	rm -f mk-piclock-core mk-piclock-api
