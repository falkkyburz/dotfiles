#!/usr/bin/env bash
set -euo pipefail

target_user="${SUDO_USER:-${USER:-}}"

add_user_to_group() {
  local group="$1"
  local user="$2"

  if [[ -z "$user" ]]; then
    printf 'Skipping group %s: could not determine target user\n' "$group" >&2
    return 0
  fi

  if ! getent passwd "$user" >/dev/null 2>&1; then
    printf 'Skipping group %s: user %s does not exist\n' "$group" "$user" >&2
    return 0
  fi

  if ! getent group "$group" >/dev/null 2>&1; then
    printf 'Skipping group %s: group does not exist\n' "$group" >&2
    return 0
  fi

  sudo usermod -aG "$group" "$user"
}

if command -v xdg-settings >/dev/null 2>&1; then
  current_default_browser="$(xdg-settings get default-web-browser 2>/dev/null || true)"
  if [[ "$current_default_browser" != "helium.desktop" ]]; then
    xdg-settings set default-web-browser helium.desktop || \
      printf 'Warning: failed to set default browser with xdg-settings\n' >&2
  fi
fi

# Ensure standard user directories exist (initialize once)
if command -v xdg-user-dirs-update >/dev/null 2>&1; then
  xdg_user_dirs_file="${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs"
  if [[ ! -f "$xdg_user_dirs_file" ]]; then
    xdg-user-dirs-update
  fi
fi

# Make development directory
install -d -m 0755 "${HOME}/dev"

# Configure Hex dictation. Force GPU (Vulkan) transcription: Auto may settle on
# the CPU for a slow integrated GPU, while gpu always loads the model on it.
# The model itself downloads on Hex's first run.
if command -v hex >/dev/null 2>&1; then
  hex settings set transcription_device gpu || \
    printf 'Warning: failed to force GPU transcription for Hex\n' >&2

  if ! grep -qi vulkan < <(hex model devices 2>/dev/null); then
    printf 'Warning: Hex found no Vulkan compute device; GPU transcription is unavailable\n' >&2
  fi
fi

# hypr-rdp reads its login password from a user-only file outside the dotfiles
# repository. Generate it on first bootstrap and print it once.
hypr_rdp_dir="${HOME}/.local/share/hypr-rdp"
hypr_rdp_password="${hypr_rdp_dir}/password"
if [[ ! -s "$hypr_rdp_password" ]]; then
  install -d -m 0700 "$hypr_rdp_dir"
  (umask 077 && openssl rand -hex 16 >"$hypr_rdp_password")
  printf 'Generated hypr-rdp password: %s\n' "$(cat "$hypr_rdp_password")"
fi

fc-cache -f

# Configure Windows VM
install -d -m 0755 "${HOME}/.local/share/windows-docker"
install -d -m 0755 "${HOME}/.local/share/windows-docker/windows"
install -d -m 0755 "${HOME}/.local/share/windows-vm-shared"

# Account names differ across machines; mise's account table keys are literal.
for group in nordvpn wireshark docker libvirt uucp; do
  add_user_to_group "$group" "$target_user"
done

# Apply the declarative hardware rules to devices already connected.
sudo udevadm control --reload-rules
sudo udevadm trigger

# Build and install dotfiles utilities
dotfiles_utils_dir="${HOME}/dev/dotfiles-utils"

git -C "$dotfiles_utils_dir" submodule update --init --recursive
cmake -S "$dotfiles_utils_dir" -B "$dotfiles_utils_dir/build/release" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="${HOME}/.local"
cmake --build "$dotfiles_utils_dir/build/release" --parallel
cmake --install "$dotfiles_utils_dir/build/release"
"${HOME}/.local/bin/sys-fzf" --refresh
