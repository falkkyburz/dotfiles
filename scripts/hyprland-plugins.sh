#!/usr/bin/env bash
set -euo pipefail

# Declared as "<repository url> <plugin name>" pairs.
plugins=(
  "https://github.com/falkkyburz/hyproverview.git hyproverview"
)

strip_ansi() {
  sed -E $'s/\\x1B\\[[0-9;]*[mK]//g'
}

plugin_state() {
  local plugin="$1"

  hyprpm list | strip_ansi | awk -v target="$plugin" '
    match($0, /Plugin [^[:space:]]+/) {
      current = substr($0, RSTART + 7, RLENGTH - 7)
    }
    /enabled:/ && current == target {
      print $NF
      exit
    }
  '
}

if [[ -z ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] ||
  ! command -v hyprctl >/dev/null 2>&1 ||
  ! hyprctl version >/dev/null 2>&1; then
  printf 'Skipping Hyprland plugins: Hyprland is not running.\n' >&2
  printf "Run 'mise run update:plugins' from a Hyprland session to install them.\n" >&2
  exit 0
fi

if ! command -v hyprpm >/dev/null 2>&1; then
  printf 'Cannot install Hyprland plugins: hyprpm is not installed.\n' >&2
  exit 1
fi

# hyprpm writes its state under /var/cache and prompts for confirmation.
sudo -v
# Updates headers on fresh installs and rebuilds plugins after Hyprland upgrades.
hyprpm update

for spec in "${plugins[@]}"; do
  read -r url name <<< "$spec"

  case "$(plugin_state "$name")" in
  true)
    printf 'Hyprland plugin enabled: %s\n' "$name"
    ;;
  false)
    printf 'Enabling Hyprland plugin: %s\n' "$name"
    hyprpm enable "$name"
    ;;
  "")
    printf 'Installing Hyprland plugin: %s\n' "$name"
    hyprpm add "$url" <<< 'y'
    hyprpm enable "$name"
    ;;
  *)
    printf 'Unexpected hyprpm state for plugin %s\n' "$name" >&2
    exit 1
    ;;
  esac
done
