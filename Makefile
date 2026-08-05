CC ?= gcc
PKG_CONFIG ?= pkg-config
CPPFLAGS ?=
CFLAGS ?= -O2
WARNINGS = -Wall -Wextra -Werror=unused-function -Werror=implicit-function-declaration
C_STANDARD = -std=gnu11
LDFLAGS ?=
CORE_CPPFLAGS = $(CPPFLAGS) -I/usr/include/freetype2
CORE_CFLAGS = $(C_STANDARD) $(WARNINGS) $(CFLAGS)
CORE_LIBS ?= -lgpiod -lfreetype -lasound -lmpg123 -pthread

MHD_CFLAGS := $(shell $(PKG_CONFIG) --cflags libmicrohttpd 2>/dev/null)
MHD_LIBS := $(shell $(PKG_CONFIG) --libs libmicrohttpd 2>/dev/null)
API_CPPFLAGS = $(CPPFLAGS) $(MHD_CFLAGS) -I/usr/include/freetype2 -I/usr/include/libpng16
API_CFLAGS = $(C_STANDARD) $(WARNINGS) $(CFLAGS)
API_LIBS ?= $(if $(strip $(MHD_LIBS)),$(MHD_LIBS),-lmicrohttpd) -lpng -lfreetype -lmpg123 -lmp3lame -pthread

.PHONY: all build clean install uninstall

all: build

build: mk-piclock-core mk-piclock-api

mk-piclock-core: mk-piclock.c led_control.c font_catalog.c util.c hardware_profile.h ipc_protocol.h asset_format.h led_control.h font_catalog.h util.h
	$(CC) $(CORE_CPPFLAGS) $(CORE_CFLAGS) mk-piclock.c led_control.c font_catalog.c util.c $(LDFLAGS) $(CORE_LIBS) -o $@

mk-piclock-api: mk-piclock-api.c asset_store.c music_jobs.c font_catalog.c util.c hardware_profile.h ipc_protocol.h asset_format.h asset_store.h music_jobs.h font_catalog.h util.h
	$(CC) $(API_CPPFLAGS) $(API_CFLAGS) mk-piclock-api.c asset_store.c music_jobs.c font_catalog.c util.c $(LDFLAGS) $(API_LIBS) -o $@

install: all
	install -m 0644 hardware/mk-piclock.sysusers /usr/lib/sysusers.d/mk-piclock.conf
	systemd-sysusers /usr/lib/sysusers.d/mk-piclock.conf
	install -m 0644 hardware/60-mk-piclock-bpi.rules /etc/udev/rules.d/60-mk-piclock-bpi.rules
	udevadm control --reload-rules
	udevadm trigger --subsystem-match=spidev --action=change
	udevadm trigger --subsystem-match=gpio --action=change
	mkdir -p /opt/mk-piclock/assets/images \
		/opt/mk-piclock/assets/bedtime-images \
		/opt/mk-piclock/assets/music \
		/opt/mk-piclock/assets/music/.processing \
		/opt/mk-piclock/assets/stories \
		/opt/mk-piclock/assets/fonts \
		/opt/mk-piclock/config
	chown -R mk-piclock-api:mk-piclock /opt/mk-piclock/assets
	chmod -R u=rwX,g=rX,o= /opt/mk-piclock/assets
	chown -R mk-piclock-core:mk-piclock /opt/mk-piclock/config
	chmod -R u=rwX,g=rwX,o= /opt/mk-piclock/config
	install -m 0755 mk-piclock-core /opt/mk-piclock/mk-piclock-core
	install -m 0755 mk-piclock-api /opt/mk-piclock/mk-piclock-api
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
	@echo "Installed the BPI-M2 Zero application and restarted its services."
	@echo "Boot configuration and Device Tree overlays were not changed."

uninstall:
	-systemctl disable --now mk-piclock-api.service mk-piclock-core.service
	rm -f /etc/systemd/system/mk-piclock-api.service /etc/systemd/system/mk-piclock-core.service
	rm -f /etc/udev/rules.d/60-mk-piclock-bpi.rules
	-udevadm control --reload-rules
	rm -f /opt/mk-piclock/mk-piclock-api /opt/mk-piclock/mk-piclock-core /opt/mk-piclock/assets/default-alarm.mp3 /opt/mk-piclock/assets/message-chime.mp3
	rm -rf /opt/mk-piclock/web /opt/mk-piclock/api
	systemctl daemon-reload

clean:
	rm -f mk-piclock-core mk-piclock-api
