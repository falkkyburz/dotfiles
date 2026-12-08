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
  refresh_nordvpn
  net
  if [[ $expected == shield ]]; then
    [[ $net_s == *'󰦝'* ]]
  else
    [[ $net_s != *'󰦝'* ]]
  fi
}

c_red=red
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

# Network failures clear cached state and throughput, including any VPN badge.
nmcli_net_state() { return 1; }
net || clear_net
[[ -z "$net_s" && -z "$net_iface" && -z "$br_s" && $net_valid == 0 ]]
refresh_nordvpn
[[ -z "$net_s" ]]
# A successful disconnected query is distinct from a failed query.
nmcli_net_state() { printf '||||0\n'; }
markup() { printf '%s' "$2"; }
net
[[ "$net_s" == *offline && "$net_s" != *'󰦝'* && -z "$net_iface" ]]
# Wi-Fi strength changes are reflected when a NetworkManager event triggers net.
nmcli_net_state() { printf 'wifi|Home|192.0.2.1|wlan0|0\n'; }
nmcli() { printf '*:%s\n' "$signal"; }
signal=10
net
[[ "$net_s" == '󰤯'* ]]
signal=90
net
[[ "$net_s" == '󰤨'* ]]
printf 'PASS: failed/disconnected networks, cached VPN isolation, Wi-Fi strength refresh\n'
