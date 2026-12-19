#!/bin/sh

# Kde
plasma-apply-colorscheme BreezeDark
plasma-apply-icontheme breeze-dark
kwriteconfig6 --file kdeglobals --group General --key font "Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key menuFont "Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key TerminalApplication foot
kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze
kwriteconfig6 --file kdeglobals --group KDE --key contrast 4
kbuildsycoca6 --noincremental

# GTK
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
