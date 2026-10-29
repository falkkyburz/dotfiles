#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"

# Remove only the retired commands deployed by this checkout.
for name in vpnon vpnoff; do
  target="$HOME/.local/bin/$name"
  if [[ -L "$target" ]] &&
     [[ $(readlink -m -- "$target") == "$repo_dir/home/.local/bin/$name" ]]; then
    rm -- "$target"
  fi
done

# Register new units and refresh an already-running watcher. Keep each
# machine's explicit start/enable/disable choice intact.
if systemctl --user show-environment >/dev/null 2>&1; then
  systemctl --user daemon-reload
  systemctl --user try-restart vpn-watch.service
else
  printf 'Skipping user unit reload: no user systemd session is available\n'
fi
