#!/usr/bin/env bash
set -euo pipefail

# Register new units and refresh an already-running watcher. Keep each
# machine's explicit start/enable/disable choice intact.
if systemctl --user show-environment >/dev/null 2>&1; then
  systemctl --user daemon-reload
  systemctl --user try-restart vpn-watch.service
else
  printf 'Skipping user unit reload: no user systemd session is available\n'
fi
