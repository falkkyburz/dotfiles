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
  local monitors clients workspaces

  monitors="$(hyprctl monitors -j 2>/dev/null || printf '[]')"
  clients="$(hyprctl clients -j 2>/dev/null || printf '[]')"
  workspaces="$(hyprctl workspaces -j 2>/dev/null || printf '[]')"

  jq -r --argjson clients "$clients" --argjson workspaces "$workspaces" '
    # Hyprland now identifies workspaces by address; older versions use id.
    def workspace_key: (.address // .id // "") | tostring;
    .[] as $mon |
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
  ' <<< "$monitors" 2>/dev/null || true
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

ws_label() {
  local id="${1:-?}"
  [[ "$id" =~ ^-?[0-9]+$ ]] || id='?'

  printf '[%s]' "$(sanitize "$id")"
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
    printf '󰘚 %s%%' "$(sanitize '?')"
    return
  fi

  used=$((total - avail))
  pct=$((used * 100 / total))
  raw="$pct"

  if ((pct > 75)); then
    printf '󰘚 %s%%' "$(markup "$c_red" "$raw")"
    return
  fi

  printf '󰘚 %s%%' "$(sanitize "$raw")"
}

bat() {
  local b cap status icon
  for b in /sys/class/power_supply/BAT*; do
    [[ -d "$b" ]] || continue
    read -r cap < "$b/capacity" || continue
    read -r status < "$b/status" || status='Unknown'
    icon="$(battery_icon "$status" "$cap")"
    if [[ "$cap" =~ ^[0-9]+$ ]] && ((cap < 10)); then
      printf '%s %s%%' "$(markup "$c_red" "$icon")" "$(sanitize "$cap")"
      return
    fi
    printf '%s %s%%' "$icon" "$(sanitize "$cap")"
    return
  done

  printf '󰁹 %s' "$(sanitize 'n/a')"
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

handle_idle_dbus_event() {
  local line="$1" owner key cookie value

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
    "$match_owner" "$match_reply" "$match_error" >&$idle_dbus_fd &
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
  udiskie-info -a -o '{is_external}|{is_filesystem}|{is_drive}' 2>/dev/null |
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

net() {
  local net_type conn ip dev vpn sig='' icon text
  IFS='|' read -r net_type conn ip dev vpn < <(nmcli_net_state)
  net_iface="$dev"

  if [[ -z "${net_type:-}" ]]; then
    net_s="$(printf '%s %s' "$(markup "$c_red" '󰤭')" 'offline')"
    return
  fi

  if [[ "$net_type" == 'wifi' ]]; then
    sig="$(nmcli -t -f IN-USE,SIGNAL dev wifi list ifname "$dev" --rescan no 2>/dev/null | awk -F: '$1=="*"{print $2; exit}')"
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
  if [[ "${vpn:-0}" == '1' ]] || nordvpn_connected; then
    net_s="$(printf '%s 󰦝 %s' "$icon" "$text")"
    return
  fi

  net_s="$(printf '%s %s' "$icon" "$text")"
}

cpu_label() {
  local raw="${1:-?}"
  local safe
  safe="$(sanitize "$raw")"

  if [[ "$raw" =~ ^[0-9]+$ ]] && ((raw > 95)); then
    printf '󰍛 %s%%' "$(markup "$c_red" "$safe")"
    return 0
  fi

  printf '󰍛 %2s%%' "$safe"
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
    brt=$(date +%s%3N)
    br_s='󰜮0 󰜷0'
    return 0
  fi

  rxb_now=$(< /sys/class/net/$iface/statistics/rx_bytes)
  txb_now=$(< /sys/class/net/$iface/statistics/tx_bytes)
  tnow=$(date +%s%3N)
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
  profile="$(powerprofilesctl get 2>/dev/null)" || return 0
  case "$profile" in
    power-saver) printf '󰾆 ' ;;
    performance) printf '󰓅 ' ;;
    *) return 0 ;;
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
  printf ' %s  %s' "$(sanitize "$(date '+%a %Y-%m-%d')")" "$(sanitize "$(date '+%H:%M')")"

}

emit_for_monitors() {
  local rows mon visible ws_id layout title_s left right error_flag=''
  rows="${1:-}"
  (( ${hypr_error:-0} )) && error_flag="$(markup "$c_red" '✗')"

  if [[ -z "$rows" ]]; then
    right="$(join_nonempty "$pwr_s" "$usb_s" "$idle_s" "$(layout_icon)" "$cpu_s" "$gpu_s" "$mem_s" "$br_s" "$net_s" "$bt_s" "$vol_s" "$pow_s" "$bat_s")"
    printf '%s%s%s%s%s\n' \
      "$(join_nonempty "$error_flag" "$(ws_label '?')" "$med_s")" \
      "$field_sep" \
      "$tim_s" \
      "$field_sep" \
      "$right"
    return
  fi

  while IFS=$'\t' read -r mon visible ws_id layout title_s; do
    [[ -n "$mon" ]] || continue
    title_s="$(sanitize "$(short "$title_s" 40)")"
    left="$(join_nonempty "$error_flag" "$(ws_label "$ws_id")" "$title_s" "$med_s")"
    right="$(join_nonempty "$pwr_s" "$usb_s" "$idle_s" "$(layout_icon "$layout")" "$cpu_s" "$gpu_s" "$mem_s" "$br_s" "$net_s" "$bt_s" "$vol_s" "$pow_s" "$bat_s")"
    printf '%s%s%s%s%s%s%s\n' \
      "output=$(sanitize "$mon") visible=$visible" \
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
idle_dbus_events=0
if start_idle_dbus_monitor; then
  idle_dbus_events=1
fi
mem_s="$(mem)"
net
bt_s="$(bt)"
usb_s="$(usb_drive)"
bat_s="$(bat)"
pow_s="$(pow)"
pwr_s="$(pwr)"
vol_s="$(vol)"
idle_s="$(idle_inhibit)"
tim_s="$(clock)"
med_s="$(media)"
cpu
br

net_every=15
bat_every=5
pow_every=1
pwr_every=5
vol_every=1
idle_every=1
bt_every=5
usb_every=5
hypr_poll_every=5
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
  now="$(date +%s)"
  ntim="$(clock)"

  if (( idle_dbus_events )); then
    if ! kill -0 "$idle_dbus_monitor_pid" 2>/dev/null; then
      idle_dbus_events=0
      idle_dbus_count=0
    else
      read_idle_dbus_events
    fi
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
    med_s="$(media)"
    redraw=1
  fi

  if [[ "$ntim" != "$tim_s" ]]; then
    tim_s="$ntim"
    redraw=1
  fi

  if (( now >= next_net )); then
    prev_net_s="$net_s"
    net
    [[ "$net_s" != "$prev_net_s" ]] && redraw=1
    next_net=$((now + net_every))
  fi

  if (( now >= next_bt )); then
    nbt="$(bt)"
    [[ "$nbt" != "$bt_s" ]] && redraw=1
    bt_s="$nbt"
    next_bt=$((now + bt_every))
  fi

  if (( now >= next_usb )); then
    nusb="$(usb_drive)"
    [[ "$nusb" != "$usb_s" ]] && redraw=1
    usb_s="$nusb"
    next_usb=$((now + usb_every))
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

  if (( now >= next_pwr )); then
    npwr="$(pwr)"
    [[ "$npwr" != "$pwr_s" ]] && redraw=1
    pwr_s="$npwr"
    next_pwr=$((now + pwr_every))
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
    emit_for_monitors "$bar_state"
    redraw=0
  fi

  sleep 0.15
done
} | minibar "$@"
