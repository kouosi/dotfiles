#!/bin/sh
set -e

VERBOSE=1; BLUE=""; RED=""; RESET=""; UNINSTALL=0
for arg in "$@"; do
	case "$arg" in
	-h|--help)
		echo "Usage: $0 [options]"
		echo "  -q, --quiet    Do not print commands"
		echo "  -u, --uninstall  Unlink configs and scripts (keeps folders and files)"
		exit 0 ;;
	-q|--quiet)   VERBOSE=0 ;;
	-u|--uninstall) UNINSTALL=1 ;;
	esac
done

if [ -t 2 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != "dumb" ]; then
	_colors=$(tput colors 2>/dev/null || echo 0)
	if [ "$_colors" -ge 8 ] 2>/dev/null; then
		BLUE=$(tput setaf 4)
		RED=$(tput setaf 1)
		RESET=$(tput sgr0)
	fi
fi

run() {
	if [ "$VERBOSE" = "1" ]; then
		printf 'running $ %s%s%s\n' "$BLUE" "$*" "$RESET" >&2
	fi
	"$@"
}

replace_file() {
	_rf_src=$1
	_rf_dest=$2
	if [ -e "$_rf_dest" ] || [ -L "$_rf_dest" ]; then
		printf '%sDo you want to replace %s? [y/N] : %s' \
			"$RED" "$_rf_dest" "$RESET" >&2
		if ! read -r _rf_reply; then _rf_reply=""; fi
		case "$_rf_reply" in
			[yY]|[yY][eE][sS]) ;;
			*)
				printf '%sINFO: Not replacing %s%s\n' "$BLUE" "$_rf_dest" "$RESET" >&2
				return 0
				;;
		esac
	fi
	_rf_dir=$(dirname -- "$_rf_dest")
	if [ ! -d "$_rf_dir" ]; then
		run mkdir -p "$_rf_dir"
	fi
	run cp "$_rf_src" "$_rf_dest"
}

echo $0

# variables
export XDG_CONFIG_HOME="$HOME"/.config
export XDG_CACHE_HOME="$HOME"/.cache
export XDG_DATA_HOME="$HOME"/.local/share
export XDG_STATE_HOME="$HOME"/.local/state
export LOCAL_BIN="$HOME"/.local/bin

# FIXME: Always add here when new file or folder are added to stow
if [ "$UNINSTALL" = "1" ]; then
	run stow -D config/ -t "$XDG_CONFIG_HOME"/
	run stow -D .assets/ -t "$XDG_CONFIG_HOME"/.assets
	run stow -D bash/ -t "$HOME"/
	run stow -D scripts/ -t "$LOCAL_BIN"/
	if [ -L "$LOCAL_BIN"/pw ]; then
		run rm "$LOCAL_BIN"/pw
	fi
	echo "Uninstall complete."
	exit 0
fi

# make xdg dirs
run mkdir -p "$XDG_CONFIG_HOME"
run mkdir -p "$XDG_CACHE_HOME"
run mkdir -p "$XDG_DATA_HOME"
run mkdir -p "$XDG_STATE_HOME"
run mkdir -p "$LOCAL_BIN"

# create files
run mkdir -p "$XDG_STATE_HOME"/bash
run mkdir -p "$XDG_CONFIG_HOME"/.assets
run touch "$XDG_STATE_HOME"/bash/history
run touch "$XDG_DATA_HOME"/gnupg
run touch "$XDG_DATA_HOME"/wget-hsts
run mkdir -p ~/Media/Pictures/Mpv/
run mkdir -p ~/Media/Musics/
run mkdir -p ~/Media/Videos/
run mkdir -p "$XDG_DATA_HOME"/vim/undo
replace_file config/git/config.local "$XDG_DATA_HOME/.git.config"
replace_file config/newsboat/urls.example "$XDG_CONFIG_HOME/newsboat/urls"

# install all config
run stow config/ -t "$XDG_CONFIG_HOME"/
run stow .assets/ -t "$XDG_CONFIG_HOME"/.assets
run stow bash/ -t "$HOME"/
run stow scripts/ -t "$LOCAL_BIN"/
run ln -fsr ./scripts/p "$LOCAL_BIN"/pw

# Create files after linked
run touch "$XDG_CONFIG_HOME"/ncmpcpp/error.log
run touch "$XDG_CONFIG_HOME"/mpd/playlists
