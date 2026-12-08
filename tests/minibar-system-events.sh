#!/usr/bin/env bash
# The dynamically sourced main loop calls the mocks and consumes their globals.
# shellcheck disable=SC1090,SC2034,SC2154,SC2329
set -euo pipefail
cd "$(dirname "$0")/.."
script=home/.local/bin/run-minibar.sh
# Load definitions without starting desktop integrations.
source <(sed -n '/^c_red=/,/^trap cleanup EXIT INT TERM/p' "$script" | head -n -1)

check_event() {
  usb_dirty=0 pwr_dirty=0 net_dirty=0
  handle_system_dbus_event "$1"
  [[ "$usb_dirty:$pwr_dirty:$net_dirty" == "$2" ]]
}
check_event 'signal time=1 path=/org/freedesktop/UDisks2; interface=org.freedesktop.DBus.ObjectManager; member=InterfacesAdded' 1:0:0
check_event 'signal time=1 path=/org/freedesktop/UDisks2/block_devices/sda; interface=org.freedesktop.DBus.Properties; member=PropertiesChanged' 1:0:0
check_event 'signal time=1 path=/net/hadess/PowerProfiles; interface=org.freedesktop.DBus.Properties; member=PropertiesChanged' 0:1:0
check_event 'signal time=1 path=/org/freedesktop/UPower/PowerProfiles; interface=org.freedesktop.DBus.Properties; member=PropertiesChanged' 0:1:0
check_event '   string "org.freedesktop.UDisks2"' 1:0:0
check_event '   string "net.hadess.PowerProfiles"' 0:1:0
check_event '   string "org.freedesktop.UPower.PowerProfiles"' 0:1:0
check_event 'signal time=1 path=/unrelated; interface=org.freedesktop.DBus.Properties; member=PropertiesChanged' 0:0:0
check_event 'signal time=1 path=/org/freedesktop/DBus; interface=org.freedesktop.DBus; member=NameAcquired' 1:1:1

check_event 'signal time=1 path=/org/freedesktop/NetworkManager; interface=org.freedesktop.DBus.Properties; member=PropertiesChanged' 0:0:1
check_event 'signal time=1 path=/org/freedesktop/NetworkManager/AccessPoint/2; interface=org.freedesktop.DBus.Properties; member=PropertiesChanged' 0:0:1
check_event '   string "org.freedesktop.NetworkManager"' 0:0:1

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkfifo "$tmp/events"
exec {system_dbus_fd}<>"$tmp/events"
usb_dirty=0 pwr_dirty=0 net_dirty=0
printf '%s' 'signal time=1 path=/org/freedesktop/UD' >&"$system_dbus_fd"
read_system_dbus_events
[[ $usb_dirty == 0 ]]
printf '%s\n' 'isks2; interface=org.freedesktop.DBus.ObjectManager; member=InterfacesRemoved' >&"$system_dbus_fd"
read_system_dbus_events
[[ $usb_dirty == 1 ]]

# Run the real main loop with a simulated clock and services. Long stretches
# without events must not query USB/profile status; failures must clear output.
(
  unset EPOCHSECONDS
  EPOCHSECONDS=100
  tick=0 fail_queries=0 monitor_alive=1
  usb_dirty=0 pwr_dirty=0 net_dirty=0
  start_system_dbus_monitor() { system_dbus_pid=424242; }
  start_idle_dbus_monitor() { return 1; }
  start_hypr_events() { return 1; }
  start_gpu() { :; }
  gpu_cleanup() { :; }
  kill() {
    if [[ $1 == -0 && $2 == 424242 ]]; then
      ((monitor_alive))
    else
      return 0
    fi
  }
  udiskie-info() {
    printf 'usb\n' >> "$tmp/queries"
    ((fail_queries)) && return 1
    printf 'True|True|True\n'
  }
  powerprofilesctl() {
    printf 'pwr\n' >> "$tmp/queries"
    ((fail_queries)) && return 1
    printf 'power-saver\n'
  }
  mem() { :; }
  net() {
    printf 'net\n' >> "$tmp/queries"
    ((fail_queries)) && return 1
    net_s=network net_valid=1 net_iface=eth0
  }
  refresh_nordvpn() { printf 'vpn\n' >> "$tmp/queries"; }
  bt() { :; }
  bat() { :; }
  pow() { :; }
  vol() { :; }
  idle_inhibit() { :; }
  clock() { :; }
  media() { :; }
  cpu() { :; }
  gpu() { :; }
  br() { :; }
  monitor_bar_state() { :; }
  emit_for_monitors() { printf '%s|%s|%s\n' "$usb_s" "$pwr_s" "$net_s"; }
  minibar() { cat > "$tmp/output"; }
  sleep() {
    tick=$((tick + 1))
    EPOCHSECONDS=$((EPOCHSECONDS + 15))
    case $tick in
      1) return 0 ;;
      2|3|4)
        fail_queries=0
        [[ $tick == 3 ]] && fail_queries=1
        printf '%s\n' '   string "org.freedesktop.UDisks2"' '   string "net.hadess.PowerProfiles"' '   string "org.freedesktop.NetworkManager"' >&"$system_dbus_fd"
        ;;
      5) monitor_alive=0 ;;
      *) exit 0 ;;
    esac
  }
  source <(sed -n '/^trap cleanup EXIT INT TERM/,$p' "$script")
) 2> "$tmp/errors"
[[ $(rg -c '^usb$' "$tmp/queries") == 4 ]]
[[ $(rg -c '^pwr$' "$tmp/queries") == 4 ]]
[[ $(rg -c '^net$' "$tmp/queries") == 4 ]]
[[ $(rg -c '^vpn$' "$tmp/queries") == 4 ]]
printf '󱊞 |󰾆 |network\n||\n󱊞 |󰾆 |network\n||\n' > "$tmp/expected"
cmp "$tmp/output" "$tmp/expected"
rg -q 'monitor stopped; symbols hidden' "$tmp/errors"
exec {system_dbus_fd}>&-
printf 'PASS: system events, service restarts, partial reads, no periodic polling, query failures and monitor failure\n'
