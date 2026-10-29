#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source <(sed -n '/^nordvpn_connected()/,/^cpu_label()/p' home/.local/bin/run-minibar.sh | head -n -1)

nmcli_net_state() { printf 'ethernet|wired|192.0.2.1|eth0|%s\n' "$wireguard"; }
sanitize() { printf '%s' "$1"; }
short() { printf '%s' "$1"; }
timeout() {
  [[ $1 == 2s && $2 == nordvpn && $3 == status ]]
  printf '%s\n' "$status"
  return "$status_code"
}
nordvpn() { :; }

check() {
  local expected=$1
  net
  if [[ $expected == shield ]]; then
    [[ $net_s == *'󰦝'* ]]
  else
    [[ $net_s != *'󰦝'* ]]
  fi
}

wireguard=0 status_code=0
status=$'Status: Connected\nProtocol: NordWhisper'
check shield
status='Status: Disconnected'
check none
status='Status: Connecting'
check none
status='Unexpected output'
check none
status='Status: Connected' status_code=124
check none
wireguard=1
check shield
printf 'PASS: NordWhisper shield, disconnected/connecting/unknown/timeout states, WireGuard fallback\n'
