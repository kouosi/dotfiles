#!/bin/sh

# Kde
if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
	plasma-apply-colorscheme BreezeDark
else
	cp /usr/share/color-schemes/BreezeDark.colors "${XDG_CONFIG_HOME:-$HOME/.config}/kdeglobals"
	kwriteconfig6 --file kdeglobals --group General --key ColorScheme BreezeDark
fi
plasma-apply-colorscheme BreezeDark
kwriteconfig6 --file kdeglobals --group Icons --key Theme breeze-dark
kwriteconfig6 --file kdeglobals --group General --key font "Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key menuFont "Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key TerminalApplication foot
kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze
kwriteconfig6 --file kdeglobals --group KDE --key contrast 4
kbuildsycoca6 --noincremental

# GTK
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
