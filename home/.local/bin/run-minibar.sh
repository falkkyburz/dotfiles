#!/usr/bin/env bash
set -euo pipefail

if ! command -v minibar >/dev/null 2>&1; then
  printf 'minibar command not found in PATH\n' >&2
  exit 1
fi

c_red='#ff5f56'
field_sep=$'\x1f'

sanitize() {
  printf '%s' "$1" | perl -Mutf8 -CSDA -pe '
    s/&/&amp;/g;
    s/</&lt;/g;
    s/\n/ /g;
    s/\r/ /g;
    s/\x{1F}/ /g;
    s/\x{1E}/ /g;

    s/[\x{FE0E}\x{FE0F}\x{200D}]//g;   # selectors, ZWJ
    s/[\x{1F000}-\x{1FAFF}]//g;        # emoji / pictographs

    s/[^\p{L}\p{N}\p{P}\p{Zs}\x{E000}-\x{F8FF}\x{F0000}-\x{FFFFD}\x{100000}-\x{10FFFD}~✓✗↓↑←→↔↕▲▼△▽⚠]/ /g;

    s/ {2,}/ /g;
    s/^ //;
    s/ $//;
  '
}

short() {
  local s="$1" n="${2:-18}"
  s="${s//$'\n'/ }"
  s="${s//$'\x1f'/ }"
  s="${s//$'\x1e'/ }"
  ((${#s} > n)) && printf '%s…' "${s:0:n-1}" || printf '%s' "$s"
}

markup() {
  local color=$1
  local text=$2
  printf '<span foreground="%s">%s</span>' "$color" "$(sanitize "$text")"
}

join_nonempty() {
  local part out=''
  for part in "$@"; do
    [[ -n "$part" ]] || continue
    out+="${out:+ }$part"
  done
  printf '%s' "$out"
}

battery_icon() {
  local status="${1:-Unknown}"
  local c="${2:-0}"

  [[ "$c" =~ ^[0-9]+$ ]] || c=0
  ((c < 0)) && c=0
  ((c > 100)) && c=100

  if [[ "$status" == 'Charging' ]]; then
    ((c <= 10)) && { printf '󰢟'; return; }
    ((c <= 20)) && { printf '󰢜'; return; }
    ((c <= 30)) && { printf '󰂆'; return; }
    ((c <= 40)) && { printf '󰂇'; return; }
    ((c <= 50)) && { printf '󰂈'; return; }
    ((c <= 60)) && { printf '󰢝'; return; }
    ((c <= 70)) && { printf '󰂉'; return; }
    ((c <= 80)) && { printf '󰂊'; return; }
    ((c <= 90)) && { printf '󰂋'; return; }
    printf '󰂅'
    return
  fi

  ((c <= 5)) && { printf '󰂎'; return; }
  ((c <= 15)) && { printf '󰁺'; return; }
  ((c <= 25)) && { printf '󰁻'; return; }
  ((c <= 35)) && { printf '󰁼'; return; }
  ((c <= 45)) && { printf '󰁽'; return; }
  ((c <= 55)) && { printf '󰁾'; return; }
  ((c <= 65)) && { printf '󰁿'; return; }
  ((c <= 75)) && { printf '󰂀'; return; }
  ((c <= 85)) && { printf '󰂁'; return; }
  ((c <= 95)) && { printf '󰂂'; return; }
  printf '󰁹'
}

nmcli_net_state() {
  nmcli -t -f GENERAL.DEVICE,GENERAL.TYPE,GENERAL.STATE,GENERAL.CONNECTION,IP4.ADDRESS,IP4.ROUTE device show 2>/dev/null |
    awk -F: '
      function first_ipv4(s,    a) {
        split(s, a, "/")
        return a[1]
      }
      function finish_device(    m) {
        if (dev == "") return

        if (dtype == "wireguard") {
          if (wg_default_zero) vpn = 1
        }

        if ((dtype == "wifi" || dtype == "ethernet") && state ~ /^100 / && has_main_default) {
          m = metric
          if (!have_best || m < best_metric) {
            have_best = 1
            best_metric = m
            best_dev = dev
            best_type = dtype
            best_conn = conn
            best_ip = ip
          }
        }
      }

      BEGIN {
        have_best = 0
        vpn = 0
        best_metric = 0
      }

      /^GENERAL\.DEVICE:/ {
        finish_device()
        dev = $2
        dtype = ""
        state = ""
        conn = ""
        ip = ""
        has_main_default = 0
        metric = 1000000
        wg_default_zero = 0
        next
      }

      /^GENERAL\.TYPE:/ {
        dtype = $2
        next
      }

      /^GENERAL\.STATE:/ {
        state = $2
        next
      }

      /^GENERAL\.CONNECTION:/ {
        conn = $2
        next
      }

      /^IP4\.ADDRESS\[[0-9]+\]:/ {
        if (ip == "") ip = first_ipv4($2)
        next
      }

      /^IP4\.ROUTE\[[0-9]+\]:/ {
        if ($2 !~ /dst = 0\.0\.0\.0\/0/) next
        if (dtype == "wireguard" && $2 ~ /mt = 0([, ]|$)/) wg_default_zero = 1

        if ($2 ~ /table=/) next

        has_main_default = 1
        if (match($2, /mt = [0-9]+/)) {
          metric = substr($2, RSTART + 5, RLENGTH - 5) + 0
        } else {
          metric = 0
        }
        next
      }

      END {
        finish_device()
        printf "%s|%s|%s|%s|%d\n", best_type, best_conn, best_ip, best_dev, vpn
      }
    '
}

monitor_workspace_title_rows() {
  local dump

  # One round trip to Hyprland and one jq start keep workspace/window updates
  # fast; hyprctl --batch emits one JSON document per command.
  dump="$(hyprctl --batch -j 'monitors; clients; workspaces' 2>/dev/null ||
    printf '[]\n[]\n[]\n')"

  jq -rs '
    # Hyprland now identifies workspaces by address; older versions use id.
    def workspace_key: (.address // .id // "") | tostring;
    .[0] as $monitors |
    .[1] as $clients |
    .[2] as $workspaces |
    $monitors[] as $mon |
    (
      $workspaces
      | map(select(workspace_key == ($mon.activeWorkspace | workspace_key)))
      | first
    ) as $workspace |
    (
      $clients
      | map(select(
          .monitor == $mon.id and
          (.workspace | workspace_key) == ($mon.activeWorkspace | workspace_key) and
          .visible == true and
          .hidden == false
        ))
      | sort_by(.focusHistoryID // 999999)
      | first
    ) as $client |
    (
      $clients
      | any(.[];
          .monitor == $mon.id and
          (.workspace | workspace_key) == ($mon.activeWorkspace | workspace_key) and
          .visible == true and
          .hidden == false and
          (((.fullscreen // 0) != 0) or ((.fullscreenClient // 0) != 0))
        )
    ) as $fullscreen |
    [
      $mon.name,
      (if $fullscreen then "0" else "1" end),
      (($mon.activeWorkspace.address // $mon.activeWorkspace.id // "?") | tostring),
      ($workspace.tiledLayout // "dwindle"),
      ($client.title // "")
    ] | @tsv
  ' <<< "$dump" 2>/dev/null || true
}

monitor_bar_state() {
  monitor_workspace_title_rows | sort
}

hypr_event_name() {
  printf '%s' "${1%%>>*}"
}

is_hypr_bar_event() {
  case "$(hypr_event_name "$1")" in
    workspace*|focusedmon*|activewindow*|windowtitle*|openwindow|closewindow|movewindow*|changefloatingmode|fullscreen|monitoradded|monitorremoved|renamemonitor)
      return 0
      ;;
  esac

  return 1
}

start_hypr_events() {
  local socket sig runtime_dir

  command -v socat >/dev/null 2>&1 || return 1
  runtime_dir="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
  sig="${HYPRLAND_INSTANCE_SIGNATURE:-}"
  [[ -n "$sig" ]] || return 1

  socket="$runtime_dir/hypr/$sig/.socket2.sock"
  [[ -S "$socket" ]] || return 1

  hypr_event_fifo="$(mktemp -u "${TMPDIR:-/tmp}/run-minibar-hypr.XXXXXX")"
  mkfifo "$hypr_event_fifo"
  exec {hypr_event_fd}<>"$hypr_event_fifo"
  rm -f "$hypr_event_fifo"

  socat -u "UNIX-CONNECT:$socket" - >&$hypr_event_fd &
  hypr_event_pid=$!
  return 0
}

cleanup() {
  if [[ -n "${system_dbus_pid:-}" ]]; then
    kill "$system_dbus_pid" 2>/dev/null || true
  fi
  if [[ -n "${system_dbus_fd:-}" ]]; then
    exec {system_dbus_fd}>&- 2>/dev/null || true
  fi

  if [[ -n "${hypr_event_pid:-}" ]]; then
    kill "$hypr_event_pid" 2>/dev/null || true
  fi

  if [[ -n "${hypr_event_fd:-}" ]]; then
    exec {hypr_event_fd}>&- 2>/dev/null || true
  fi

  if [[ -n "${idle_dbus_monitor_pid:-}" ]]; then
    kill "$idle_dbus_monitor_pid" 2>/dev/null || true
  fi

  if [[ -n "${idle_dbus_fd:-}" ]]; then
    exec {idle_dbus_fd}>&- 2>/dev/null || true
  fi
}

# UDisks, power-profiles-daemon and NetworkManager publish system-bus changes.
# Subscribe before taking the initial snapshots so startup changes are queued.
system_dbus_partial=''
usb_dirty=0
pwr_dirty=0
net_dirty=0

handle_system_dbus_event() {
  local line="$1"
  case "$line" in
    signal*'path=/org/freedesktop/NetworkManager;'*|signal*'path=/org/freedesktop/NetworkManager/'*|'   string "org.freedesktop.NetworkManager"')
      net_dirty=1 ;;
    signal*'path=/org/freedesktop/UDisks2;'*|signal*'path=/org/freedesktop/UDisks2/'*)
      usb_dirty=1 ;;
    signal*'path=/net/hadess/PowerProfiles;'*|signal*'path=/org/freedesktop/UPower/PowerProfiles;'*)
      pwr_dirty=1 ;;
    '   string "org.freedesktop.UDisks2"')
      usb_dirty=1 ;;
    '   string "net.hadess.PowerProfiles"'|'   string "org.freedesktop.UPower.PowerProfiles"')
      pwr_dirty=1 ;;
    signal*'interface=org.freedesktop.DBus; member=NameAcquired')
      # Take another snapshot after subscription to close the startup race.
      usb_dirty=1
      pwr_dirty=1
      net_dirty=1 ;;
  esac
  return 0
}

read_system_dbus_events() {
  local line i
  for ((i = 0; i < 200; i++)); do
    line=''
    if IFS= read -r -t 0.001 -u "$system_dbus_fd" line; then
      handle_system_dbus_event "$system_dbus_partial$line"
      system_dbus_partial=''
    else
      system_dbus_partial+="$line"
      break
    fi
  done
}

start_system_dbus_monitor() {
  local dir
  command -v dbus-monitor >/dev/null 2>&1 || return 1
  dir="$(mktemp -d "${TMPDIR:-/tmp}/run-minibar-system.XXXXXX")" || return 1
  if ! mkfifo "$dir/events"; then
    rmdir "$dir"
    return 1
  fi
  exec {system_dbus_fd}<>"$dir/events"
  rm -f "$dir/events"
  rmdir "$dir"

  dbus-monitor --system \
    "type='signal',path_namespace='/org/freedesktop/NetworkManager'" \
    "type='signal',sender='org.freedesktop.DBus',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0='org.freedesktop.NetworkManager'" \
    "type='signal',path_namespace='/org/freedesktop/UDisks2'" \
    "type='signal',path='/net/hadess/PowerProfiles',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged'" \
    "type='signal',path='/org/freedesktop/UPower/PowerProfiles',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged'" \
    "type='signal',sender='org.freedesktop.DBus',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0='org.freedesktop.UDisks2'" \
    "type='signal',sender='org.freedesktop.DBus',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0='net.hadess.PowerProfiles'" \
    "type='signal',sender='org.freedesktop.DBus',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0='org.freedesktop.UPower.PowerProfiles'" \
    >&$system_dbus_fd &
  system_dbus_pid=$!
}

ws_label() {
  local id="${1:-?}"
  [[ "$id" =~ ^-?[0-9]+$ ]] || id='?'

  printf '[%s]' "$id"
}

layout_icon() {
  local layout="${1:-dwindle}"
  local icon

  case "$layout" in
    dwindle)   return 0 ;;
    master)    icon=$'\uE001' ;;
    scrolling) icon=$'\uE002' ;;
    monocle)   icon=$'\uE003' ;;
    *)         return 0 ;;
  esac

  printf '<span font_family="HyprLayout Icons">%s</span>' "$icon"
}

mem() {
  local k v total=0 avail=0 used pct raw
  while read -r k v _; do
    [[ "$k" == 'MemTotal:' ]] && total=$v
    [[ "$k" == 'MemAvailable:' ]] && avail=$v
  done < /proc/meminfo

  if ((total <= 0)); then
    printf '󰘚 ?%%'
    return
  fi

  used=$((total - avail))
  pct=$((used * 100 / total))
  raw="$pct"

  if ((pct > 75)); then
    printf '󰘚 <span foreground="%s">%s</span>%%' "$c_red" "$raw"
    return
  fi

  printf '󰘚 %s%%' "$raw"
}

bat() {
  local b cap status icon
  for b in /sys/class/power_supply/BAT*; do
    [[ -d "$b" ]] || continue
    read -r cap < "$b/capacity" || continue
    read -r status < "$b/status" || status='Unknown'
    [[ "$cap" =~ ^[0-9]+$ ]] || cap=0
    icon="$(battery_icon "$status" "$cap")"
    if [[ "$cap" =~ ^[0-9]+$ ]] && ((cap < 10)); then
      printf '<span foreground="%s">%s</span> %s%%' "$c_red" "$icon" "$cap"
      return
    fi
    printf '%s %s%%' "$icon" "$cap"
    return
  done

  printf '󰁹 n/a'
}

pow() {
  local uwatt dwatt watt
  if [[ -d "/sys/class/power_supply/BAT0" ]]; then
    read -r uwatt < "/sys/class/power_supply/BAT0/power_now"
    watt="$(($uwatt/1000000))"
    dwatt="$((($uwatt-($watt*1000000))/100000))"
    printf ' %2u.%uW' "$watt" "$dwatt"
    return 0
  fi

  return 0
}

idle_inhibit() {
  local clients pid pidfile="${XDG_RUNTIME_DIR:-/tmp}/qt-idle-inhibit.pid"

  if [[ -r "$pidfile" ]] && read -r pid < "$pidfile" &&
      [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    printf '󰒳 '
    return 0
  fi

  # Keep-awake selected from the idle menu is held by a systemd user unit.
  if command -v systemctl >/dev/null 2>&1 &&
      systemctl --user is-active --quiet keep-awake.service 2>/dev/null; then
    printf '󰒳 '
    return 0
  fi

  # Browsers normally inhibit hypridle through org.freedesktop.ScreenSaver.
  # That interface has no query for active inhibitors, so start_idle_dbus_monitor
  # follows its Inhibit/UnInhibit calls and keeps this count for us.
  if (( ${idle_dbus_count:-0} > 0 )); then
    printf '󰒳 '
    return 0
  fi

  # Also cover clients using the native Wayland idle-inhibit protocol.
  clients="$(hyprctl clients -j 2>/dev/null)" || return 0
  jq -e 'any(.[]; .inhibitingIdle == true)' <<< "$clients" >/dev/null 2>&1 || return 0

  printf '󰒳 '
}

# Track accepted cookies, not attempted calls: requests may fail, and a cookie
# can be released by a different connection than the one that acquired it.
declare -A idle_dbus_cookies=() idle_dbus_pending=() idle_dbus_release=()
idle_dbus_count=0
idle_dbus_message=''
idle_dbus_key=''
idle_dbus_owner=''
idle_dbus_name_field=0
idle_dbus_name=''
idle_dbus_old_owner=''
idle_dbus_partial=''
dnd_dirty=1
dnd_s=''

handle_idle_dbus_event() {
  local line="$1" owner key cookie value

  case "$line" in
    signal*'interface=org.erikreider.swaync.cc; member=SubscribeV2'|*'string "org.erikreider.swaync.cc"')
      dnd_dirty=1 ;;
  esac

  if [[ "$line" != ' '* ]]; then
    idle_dbus_message=''
    idle_dbus_name_field=0
    if [[ "$line" == method\ call*'interface=org.freedesktop.ScreenSaver; member='* ]]; then
      [[ "$line" =~ sender=([^[:space:]]+) ]] || return 0
      owner="${BASH_REMATCH[1]}"
      [[ "$line" =~ [[:space:]]serial=([0-9]+) ]] || return 0
      key="$owner/${BASH_REMATCH[1]}"
      case "$line" in
        *'member=Inhibit') idle_dbus_pending[$key]=acquire ;;
        *'member=UnInhibit')
          idle_dbus_pending[$key]=release
          idle_dbus_message=release
          idle_dbus_key="$key"
          ;;
      esac
    elif [[ "$line" == 'method return '* || "$line" == 'error '* ]]; then
      [[ "$line" =~ destination=([^[:space:]]+) ]] || return 0
      owner="${BASH_REMATCH[1]}"
      [[ "$line" =~ reply_serial=([0-9]+) ]] || return 0
      key="$owner/${BASH_REMATCH[1]}"
      if [[ "$line" == 'method return '* ]]; then
        case "${idle_dbus_pending[$key]:-}" in
          acquire)
            idle_dbus_message=acquire
            idle_dbus_owner="$owner"
            ;;
          release)
            cookie="${idle_dbus_release[$key]:-}"
            if [[ -n "$cookie" ]]; then
              unset 'idle_dbus_cookies[$cookie]'
              idle_dbus_count=${#idle_dbus_cookies[@]}
            fi
            ;;
        esac
      fi
      unset 'idle_dbus_pending[$key]' 'idle_dbus_release[$key]'
    elif [[ "$line" == signal\ *'interface=org.freedesktop.DBus; member=NameOwnerChanged' ]]; then
      idle_dbus_message=name
      idle_dbus_name_field=1
    fi
    return 0
  fi

  case "$idle_dbus_message" in
    acquire|release)
      [[ "$line" =~ ^[[:space:]]+uint32[[:space:]]+([0-9]+)$ ]] || return 0
      cookie="${BASH_REMATCH[1]}"
      if [[ "$idle_dbus_message" == acquire ]]; then
        idle_dbus_cookies[$cookie]="$idle_dbus_owner"
        idle_dbus_count=${#idle_dbus_cookies[@]}
      else
        idle_dbus_release[$idle_dbus_key]="$cookie"
      fi
      idle_dbus_message=''
      ;;
    name)
      [[ "$line" == '   string "'*'"' ]] || return 0
      value="${line#*string \"}"
      value="${value%\"}"
      case "$idle_dbus_name_field" in
        1) idle_dbus_name="$value"; idle_dbus_name_field=2 ;;
        2) idle_dbus_old_owner="$value"; idle_dbus_name_field=3 ;;
        3)
          if [[ "$idle_dbus_name" == org.freedesktop.ScreenSaver ]]; then
            # Cookies belong to the service instance that issued them.
            idle_dbus_cookies=()
            idle_dbus_pending=()
            idle_dbus_release=()
          elif [[ "$idle_dbus_name" == :* && -z "$value" ]]; then
            for cookie in "${!idle_dbus_cookies[@]}"; do
              if [[ "${idle_dbus_cookies[$cookie]}" == "$idle_dbus_old_owner" ]]; then
                unset 'idle_dbus_cookies[$cookie]'
              fi
            done
            for key in "${!idle_dbus_pending[@]}"; do
              if [[ "$key" == "$idle_dbus_old_owner/"* ]]; then
                unset 'idle_dbus_pending[$key]' 'idle_dbus_release[$key]'
              fi
            done
          fi
          idle_dbus_count=${#idle_dbus_cookies[@]}
          idle_dbus_message=''
          ;;
      esac
      ;;
  esac
  return 0
}

read_idle_dbus_events() {
  local line i
  for ((i = 0; i < 40; i++)); do
    line=''
    if IFS= read -r -t 0.001 -u "$idle_dbus_fd" line; then
      handle_idle_dbus_event "$idle_dbus_partial$line"
      idle_dbus_partial=''
    else
      # Bash returns the bytes already consumed when a timed read expires.
      idle_dbus_partial+="$line"
      break
    fi
  done
}

start_idle_dbus_monitor() {
  local match_inhibit match_uninhibit match_disconnect match_owner match_reply match_error

  command -v dbus-monitor >/dev/null 2>&1 || return 1
  [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] || return 1

  match_inhibit="type='method_call',interface='org.freedesktop.ScreenSaver',member='Inhibit'"
  match_uninhibit="type='method_call',interface='org.freedesktop.ScreenSaver',member='UnInhibit'"
  match_disconnect="type='signal',sender='org.freedesktop.DBus',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg2=''"
  match_owner="type='signal',sender='org.freedesktop.DBus',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0='org.freedesktop.ScreenSaver'"
  match_reply="type='method_return',sender='org.freedesktop.ScreenSaver'"
  match_error="type='error'"

  idle_dbus_fifo="$(mktemp -u "${TMPDIR:-/tmp}/run-minibar-idle-dbus.XXXXXX")"
  mkfifo "$idle_dbus_fifo"
  exec {idle_dbus_fd}<>"$idle_dbus_fifo"
  rm -f "$idle_dbus_fifo"

  dbus-monitor --session "$match_inhibit" "$match_uninhibit" "$match_disconnect" \
    "$match_owner" "$match_reply" "$match_error" \
    "type='signal',interface='org.erikreider.swaync.cc',member='SubscribeV2'" \
    "type='signal',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0='org.erikreider.swaync.cc'" >&$idle_dbus_fd &
  idle_dbus_monitor_pid=$!
  return 0
}

vol() {
  local vol_raw mic_raw vol_icon mic_icon
  if command -v wpctl >/dev/null 2>&1; then
    vol_raw="$(wpctl get-volume @DEFAULT_AUDIO_SINK@)"
    mic_raw="$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)"
    if [[ "$vol_raw" == *"[MUTED]"* ]]; then
      vol_icon=''
    else 
      vol_icon=''
    fi
    if [[ "$mic_raw" == *"[MUTED]"* ]]; then
      mic_icon='󰍭'
    else 
      mic_icon='󰍬'
    fi
    printf '%s %s %s\n' "$mic_icon" "$vol_icon" "$(awk '{printf "%.0f%%\n", $2 * 100}' <<< "$vol_raw")"
    return 0
  fi

  return 0
}

bt() {
  local kind mac name out=''
  while read -r kind mac name; do
    [[ "$kind" == 'Device' ]] || continue
    [[ "$mac" =~ ^([[:xdigit:]]{2}:){5}[[:xdigit:]]{2}$ ]] || continue
    [[ -n "${name:-}" ]] || continue
    if ((${#name} > 6)); then
      name="${name:0:6}…"
    fi
    out+="${out:+, }$name"
  done < <(bluetoothctl devices Connected 2>/dev/null || true)
  [[ -n "$out" ]] || return 0
  printf '󰂱 %s' "$(sanitize "$out")"
}

usb_drive() {
  local info
  info="$(udiskie-info -a -o '{is_external}|{is_filesystem}|{is_drive}' 2>/dev/null)" || return 1
  printf '%s\n' "$info" |
    awk -F'|' '$1 == "True" && ($2 == "True" || $3 == "True") { found = 1 } END { exit !found }' || return 0
  printf '󱊞 '
}

nordvpn_connected() {
  command -v nordvpn >/dev/null 2>&1 || return 1
  # NordWhisper does not expose the WireGuard route checked above.
  # Bound the query so an unavailable daemon cannot stall the bar.
  LC_ALL=C timeout 2s nordvpn status 2>/dev/null |
    awk '/^Status:[[:space:]]*Connected[[:space:]]*$/ { connected = 1 }
         END { exit !connected }'
}

net_valid=0
net_icon=''
net_text=''
net_wireguard=0
nordvpn_active=0

clear_net() {
  net_valid=0
  net_s=''
  net_iface=''
  net_icon=''
  net_text=''
  net_wireguard=0
  br_s=''
  iface=''
  brt=0
}

format_net() {
  (( net_valid )) || return 0
  if [[ -n "$net_iface" ]] && (( net_wireguard || nordvpn_active )); then
    printf -v net_s '%s 󰦝 %s' "$net_icon" "$net_text"
  else
    printf -v net_s '%s %s' "$net_icon" "$net_text"
  fi
}

refresh_nordvpn() {
  nordvpn_active=0
  if nordvpn_connected; then
    nordvpn_active=1
  fi
  format_net
}

net() {
  local net_type conn ip dev vpn state sig='' icon text
  state="$(nmcli_net_state)" || return 1
  IFS='|' read -r net_type conn ip dev vpn <<< "$state"
  net_valid=1
  net_wireguard=${vpn:-0}
  net_iface="$dev"

  if [[ -z "${net_type:-}" ]]; then
    net_icon="$(markup "$c_red" '󰤭')"
    net_text=offline
    br_s=''
    format_net
    return
  fi

  if [[ "$net_type" == 'wifi' ]]; then
    sig="$(nmcli -t -f IN-USE,SIGNAL dev wifi list ifname "$dev" --rescan no 2>/dev/null | awk -F: '$1=="*"{print $2; exit}')" || return 1
    icon='󰤮'
    if [[ "$sig" =~ ^[0-9]+$ ]]; then
      ((sig < 20)) && icon='󰤯'
      ((sig >= 20 && sig < 40)) && icon='󰤟'
      ((sig >= 40 && sig < 60)) && icon='󰤢'
      ((sig >= 60 && sig < 80)) && icon='󰤥'
      ((sig >= 80)) && icon='󰤨'
    fi
    text="${conn:-$dev}"
    if ((${#text} > 6)); then
      text="${text:0:6}…"
    fi
  else
    icon='󰈀'
    text="${ip:-$dev}"
  fi

  text="$(sanitize "$(short "$text" 24)")"
  net_icon="$icon"
  net_text="$text"
  format_net
}

cpu_label() {
  local raw="${1:-?}"
  [[ "$raw" =~ ^[0-9]+$ ]] || raw='?'

  if [[ "$raw" =~ ^[0-9]+$ ]] && ((raw > 95)); then
    printf '󰍛 <span foreground="%s">%s</span>%%' "$c_red" "$raw"
    return 0
  fi

  printf '󰍛 %2s%%' "$raw"
}

pt=0
pi=0
cpu() {
  local _ u n s i w irq sirq st g gn total dt di pct raw
  read -r _ u n s i w irq sirq st g gn < /proc/stat
  total=$((u + n + s + i + w + irq + sirq + st + g + gn))
  if ((pt == 0)); then
    pt=$total
    pi=$i
    cpu_s="$(cpu_label 0)"
    return 0
  fi

  dt=$((total - pt))
  di=$((i - pi))
  pt=$total
  pi=$i

  if ((dt > 0)); then
    pct=$(((dt - di) * 100 / dt))
    raw="$pct"
  else
    raw='?'
  fi

  cpu_s="$(cpu_label "$raw")"
  return 0
}

# Nerd Font nf-md-expansion_card (U+F08AE), beside the CPU item.
gpu_s='󰢮  ?%'
start_gpu() {
  command -v minibar-gpu-load >/dev/null 2>&1 || return 0
  coproc GPU_READER { exec minibar-gpu-load; }
  gpu_pid=$GPU_READER_PID
  exec {gpu_fd}<&"${GPU_READER[0]}"
  exec {gpu_input_fd}>&"${GPU_READER[1]}"
}

gpu_cleanup() {
  if [[ -n "${gpu_pid:-}" ]]; then
    kill "$gpu_pid" 2>/dev/null || true
    wait "$gpu_pid" 2>/dev/null || true
  fi
}

gpu() {
  local raw='' value display
  if [[ -n "${gpu_fd:-}" ]] && kill -0 "$gpu_pid" 2>/dev/null; then
    for _ in {1..5}; do
      IFS= read -r -t 0.001 -u "$gpu_fd" value || break
      raw=$value
    done
    [[ -n "$raw" ]] || return 0
  fi
  if [[ "$raw" =~ ^[0-9]{1,3}$ ]] && ((10#$raw <= 100)); then
    raw=$((10#$raw))
    printf -v display '%2d' "$raw"
    if ((raw > 95)); then
      printf -v gpu_s '󰢮 <span foreground="%s">%s%%</span>' "$c_red" "$display"
    else
      printf -v gpu_s '󰢮 %s%%' "$display"
    fi
  else
    gpu_s='󰢮  ?%'
  fi
}

rxb=0
txb=0
brt=0
iface=''
net_iface=''
br_s='▼0 ▲0'

br() {
  local rxb_now txb_now rxkbit txkbit dt_ms tnow rxsym txsym

  if [[ "$net_iface" != "$iface" ]]; then
    iface="$net_iface"
    brt=0
  fi

  [[ -n $iface ]] || return 0
  [[ -r /sys/class/net/$iface/statistics/rx_bytes ]] || return 0
  [[ -r /sys/class/net/$iface/statistics/tx_bytes ]] || return 0

  if ((brt == 0)); then
    rxb=$(< /sys/class/net/$iface/statistics/rx_bytes)
    txb=$(< /sys/class/net/$iface/statistics/tx_bytes)
    brt=${EPOCHREALTIME/./}
    brt=$((brt / 1000))
    br_s='󰜮0 󰜷0'
    return 0
  fi

  rxb_now=$(< /sys/class/net/$iface/statistics/rx_bytes)
  txb_now=$(< /sys/class/net/$iface/statistics/tx_bytes)
  tnow=${EPOCHREALTIME/./}
  tnow=$((tnow / 1000))
  dt_ms=$((tnow-brt))
  dt_ms=$((dt_ms > 0 ? dt_ms : 1))
  brt=$tnow
  rxkbit=$((((rxb_now-rxb) * 8) / dt_ms))
  txkbit=$((((txb_now-txb) * 8) / dt_ms))
  rxb=$rxb_now
  txb=$txb_now
  if (( $rxkbit < 1000 )); then rxsym=k 
  elif (( $rxkbit < 1000000 )); then rxsym=M rxkbit=$(($rxkbit/1000))
  elif (( $rxkbit < 1000000000 )); then rxsym=G rxkbit=$(($rxkbit/1000000))
  fi
  if (( $txkbit < 1000 )); then txsym=k
  elif (( $txkbit < 1000000 )); then txsym=M txkbit=$(($txkbit/1000))
  elif (( $txkbit < 1000000000 )); then txsym=G txkbit=$(($txkbit/1000000))
  fi

  br_s="$(printf '󰜮%3s%s 󰜷%3s%s' "$rxkbit" "$rxsym" "$txkbit" "$txsym")"

  return 0
}

pwr() {
  local profile
  profile="$(powerprofilesctl get 2>/dev/null)" || return 1
  case "$profile" in
    power-saver) printf '󰾆 ' ;;
    performance) printf '󰓅 ' ;;
    balanced) return 0 ;;
    *) return 1 ;;
  esac
}

media() {
  local info status
  info="$(playerctl metadata --format '{{ artist }} - {{ title }}' 2>/dev/null)"
  status="$(playerctl status 2>/dev/null)"
  if [[ -n "$info" && "$status" == 'Playing' ]]; then
    printf '󰝚 %s' "$(sanitize "$(short "$info" 40)")"
    return 0
  fi

  return 0
}

clock() {
  local text
  printf -v text ' %(%a %Y-%m-%d)T  %(%H:%M)T' "${1:--1}" "${1:--1}"
  sanitize "$text"
}

# Cache escaped monitor text until the compositor state changes.
prepare_monitor_rows() {
  local mon visible ws_id layout title
  monitor_rows=''
  while IFS=$'\t' read -r mon visible ws_id layout title; do
    [[ -n "$mon" ]] || continue
    monitor_rows+="$(sanitize "$mon")$field_sep$visible$field_sep$(ws_label "$ws_id")$field_sep$(layout_icon "$layout")$field_sep$(sanitize "$(short "$title" 40)")"$'\n'
  done <<< "$bar_state"
}

emit_for_monitors() {
  local rows mon visible ws_id layout title_s left right error_flag=''
  rows="${1:-}"
  (( ${hypr_error:-0} )) && error_flag="$(markup "$c_red" '✗')"

  if [[ -z "$rows" ]]; then
    right="$(join_nonempty "$pwr_s" "$usb_s" "$idle_s" "$dnd_s" "$(layout_icon)" "$cpu_s" "$gpu_s" "$mem_s" "$br_s" "$net_s" "$bt_s" "$vol_s" "$pow_s" "$bat_s")"
    printf '%s%s%s%s%s\n' \
      "$(join_nonempty "$error_flag" "$(ws_label '?')" "$med_s")" \
      "$field_sep" \
      "$tim_s" \
      "$field_sep" \
      "$right"
    return
  fi

  while IFS="$field_sep" read -r mon visible ws_id layout title_s; do
    [[ -n "$mon" ]] || continue
    left="$(join_nonempty "$error_flag" "$ws_id" "$title_s" "$med_s")"
    right="$(join_nonempty "$pwr_s" "$usb_s" "$idle_s" "$dnd_s" "$layout" "$cpu_s" "$gpu_s" "$mem_s" "$br_s" "$net_s" "$bt_s" "$vol_s" "$pow_s" "$bat_s")"
    printf '%s%s%s%s%s%s%s\n' \
      "output=$mon visible=$visible" \
      "$field_sep" \
      "$left" \
      "$field_sep" \
      "$tim_s" \
      "$field_sep" \
      "$right"
  done <<< "$rows"
}

trap cleanup EXIT INT TERM

bar_state=''
monitor_rows=''
system_dbus_events=0
if start_system_dbus_monitor; then
  system_dbus_events=1
else
  printf 'minibar: USB, power-profile and network monitoring unavailable; symbols hidden\n' >&2
fi
idle_dbus_events=0
if start_idle_dbus_monitor; then
  idle_dbus_events=1
fi
mem_s="$(mem)"
clear_net
if (( system_dbus_events )); then
  net || clear_net
  if (( net_valid )) && [[ -n "$net_iface" ]]; then
    refresh_nordvpn
  fi
fi
bt_s="$(bt)"
usb_s=''
if (( system_dbus_events )); then
  usb_s="$(usb_drive)" || usb_s=''
fi
bat_s="$(bat)"
pow_s="$(pow)"
pwr_s=''
if (( system_dbus_events )); then
  pwr_s="$(pwr)" || pwr_s=''
fi
vol_s="$(vol)"
idle_s="$(idle_inhibit)"
tim_s="$(clock)"
med_s="$(media)"
cpu
br

nordvpn_every=15
next_nordvpn=$((EPOCHSECONDS + nordvpn_every))
bat_every=30
pow_every=1
vol_every=1
idle_every=1
bt_every=10
hypr_poll_every=5
media_every=2
next_media=0
next_net=0
next_bat=0
next_pow=0
next_pwr=0
next_vol=0
next_idle=0
next_bt=0
next_usb=0
next_hypr_poll=0
hypr_dirty=1
hypr_socket_events=0
hypr_error=0
first_redraw=1

if start_hypr_events; then
  hypr_socket_events=1
else
  hypr_error=1
  hypr_poll_every=1
fi

{
trap gpu_cleanup EXIT
trap 'exit 0' INT TERM
start_gpu
while true; do
  redraw=$first_redraw
  first_redraw=0
  now=$EPOCHSECONDS

  if (( system_dbus_events )); then
    read_system_dbus_events
    if ! kill -0 "$system_dbus_pid" 2>/dev/null; then
      system_dbus_events=0
      usb_dirty=0
      pwr_dirty=0
      net_dirty=0
      clear_net
      usb_s=''
      pwr_s=''
      redraw=1
      printf 'minibar: USB, power-profile and network monitor stopped; symbols hidden\n' >&2
    fi
  fi

  if (( idle_dbus_events )); then
    if ! kill -0 "$idle_dbus_monitor_pid" 2>/dev/null; then
      idle_dbus_events=0
      idle_dbus_count=0
    else
      read_idle_dbus_events
    fi
  fi

  if (( dnd_dirty || (!idle_dbus_events && now >= next_idle) )); then
    dnd_dirty=0
    dnd_s=''
    if [[ "$(swaync-client --skip-wait --get-dnd 2>/dev/null)" == true ]]; then
      dnd_s='󰂛 '
    fi
    redraw=1
  fi

  if (( hypr_socket_events )); then
    if ! kill -0 "$hypr_event_pid" 2>/dev/null; then
      hypr_socket_events=0
      hypr_error=1
      hypr_poll_every=1
      hypr_dirty=1
      redraw=1
    fi

    for _ in {1..20}; do
      hypr_event=''
      IFS= read -r -t 0.001 -u "$hypr_event_fd" hypr_event || break
      [[ -n "$hypr_event" ]] || break

      if is_hypr_bar_event "$hypr_event"; then
        hypr_dirty=1
      fi
    done
  fi

  if (( ! hypr_socket_events && now >= next_hypr_poll )); then
    hypr_dirty=1
    next_hypr_poll=$((now + hypr_poll_every))
  fi

  if (( hypr_dirty )); then
    new_bar_state="$(monitor_bar_state)"
    if [[ "$new_bar_state" != "$bar_state" ]]; then
      bar_state="$new_bar_state"
      prepare_monitor_rows
      redraw=1
    fi
    hypr_dirty=0
  fi

  if [[ "${last:-}" != "$now" ]]; then
    last="$now"
    cpu
    gpu
    br
    mem_s="$(mem)"
    redraw=1
  fi

  if [[ "${last_minute:-}" != "$((now / 60))" ]]; then
    last_minute=$((now / 60))
    tim_s="$(clock "$now")"
    redraw=1
  fi

  if (( now >= next_media )); then
    nmed="$(media)"
    [[ "$nmed" != "$med_s" ]] && redraw=1
    med_s="$nmed"
    next_media=$((now + media_every))
  fi

  if (( net_dirty && now >= next_net )); then
    net_dirty=0
    net || clear_net
    redraw=1
    next_net=$((now + 1))
  fi

  # NordWhisper status is not supplied by NetworkManager. Query only the VPN
  # daemon on this timer; never refresh NetworkManager as a side effect.
  if (( now >= next_nordvpn )); then
    if (( net_valid )) && [[ -n "$net_iface" ]]; then
      prev_net_s="$net_s"
      refresh_nordvpn
      [[ "$net_s" != "$prev_net_s" ]] && redraw=1
    fi
    next_nordvpn=$((now + nordvpn_every))
  fi

  if (( now >= next_bt )); then
    nbt="$(bt)"
    [[ "$nbt" != "$bt_s" ]] && redraw=1
    bt_s="$nbt"
    next_bt=$((now + bt_every))
  fi

  # Coalesce bursts of device/property events into at most one query per second.
  if (( usb_dirty && now >= next_usb )); then
    usb_dirty=0
    nusb="$(usb_drive)" || nusb=''
    [[ "$nusb" != "$usb_s" ]] && redraw=1
    usb_s="$nusb"
    next_usb=$((now + 1))
  fi

  if (( now >= next_bat )); then
    nbat="$(bat)"
    [[ "$nbat" != "$bat_s" ]] && redraw=1
    bat_s="$nbat"
    next_bat=$((now + bat_every))
  fi

  if (( now >= next_pow )); then
    npow="$(pow)"
    [[ "$npow" != "$pow_s" ]] && redraw=1
    pow_s="$npow"
    next_pow=$((now + pow_every))
  fi

  if (( pwr_dirty && now >= next_pwr )); then
    pwr_dirty=0
    npwr="$(pwr)" || npwr=''
    [[ "$npwr" != "$pwr_s" ]] && redraw=1
    pwr_s="$npwr"
    next_pwr=$((now + 1))
  fi

  if (( now >= next_vol )); then
    nvol="$(vol)"
    [[ "$nvol" != "$vol_s" ]] && redraw=1
    vol_s="$nvol"
    next_vol=$((now + vol_every))
  fi

  if (( now >= next_idle )); then
    nidle="$(idle_inhibit)"
    [[ "$nidle" != "$idle_s" ]] && redraw=1
    idle_s="$nidle"
    next_idle=$((now + idle_every))
  fi

  if (( ${redraw:-1} )); then
    payload="$(emit_for_monitors "$monitor_rows")"
    if [[ "$payload" != "${last_payload:-}" ]]; then
      printf '%s\n' "$payload"
      last_payload="$payload"
    fi
    redraw=0
  fi

  # Wait on compositor events directly instead of spawning sleep every tick.
  if (( hypr_socket_events )); then
    hypr_event=''
    if IFS= read -r -t 0.15 -u "$hypr_event_fd" hypr_event; then
      if is_hypr_bar_event "$hypr_event"; then
        hypr_dirty=1
      fi
    fi
  else
    sleep 0.15
  fi
done
} | minibar "$@"
