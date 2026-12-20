#!/bin/sh

command -v xbps-install >/dev/null && xbps-install -Mun
command -v pacman >/dev/null && fakeroot pacman -Qu --dbpath "/tmp/checkup-db-i3statusrs-$USER/"
command -v apt >/dev/null && APT_CONFIG=/tmp/i3rs-apt/apt.conf apt list --upgradable 2>/dev/null | tail -n +2
command -v apk >/dev/null && apk --no-cache --upgradable list
command -v flatpak >/dev/null && flatpak remote-ls --updates --columns=ref
