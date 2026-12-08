#!/run/current-system/sw/bin/bash

target_name="${1:-}"
if [[ -z "$target_name" ]]; then exit 1; fi

profiles="$HOME/Scripts/displays/profiles"
src="$profiles/$target_name.toml"
if [[ ! -f "$src" ]]; then exit 2; fi

config_dir="$HOME/.config/umbriel"
tmp="$(mktemp 'display.XXXXXX')"
trap 'rm -f "$tmp"' EXIT
cat "$src" > "$tmp"
mv -f "$tmp" "$config_dir/display.toml"
trap - EXIT