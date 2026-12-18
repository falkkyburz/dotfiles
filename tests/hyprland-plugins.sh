#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
mkdir -p "$fixture/bin"

cat > "$fixture/bin/hyprctl" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF

cat > "$fixture/bin/hyprpm" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >> "$FAKE_HYPRPM_LOG"
case "${1:-}" in
list)
  if [[ -f "$FAKE_HYPRPM_STATE" ]]; then
    cat "$FAKE_HYPRPM_STATE"
  fi
  ;;
add)
  read -r confirmation
  [[ "$confirmation" == y ]]
  printf '\033[0m→\033[0m Repository hyproverview (by falkkyburz):\n  │ Plugin hyproverview\n  └─ enabled: \033[32mfalse\n\033[0m\n' > "$FAKE_HYPRPM_STATE"
  ;;
enable)
  printf '\033[0m→\033[0m Repository hyproverview (by falkkyburz):\n  │ Plugin hyproverview\n  └─ enabled: \033[32mtrue\n\033[0m\n' > "$FAKE_HYPRPM_STATE"
  ;;
update) ;;
*)
  echo "Unexpected hyprpm invocation: $*" >&2
  exit 1
  ;;
esac
EOF
chmod +x "$fixture/bin/hyprctl" "$fixture/bin/hyprpm"

cat > "$fixture/bin/sudo" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
chmod +x "$fixture/bin/sudo"

run_plugin_setup() {
  : > "$fixture/log"
  PATH="$fixture/bin:$PATH" \
    HYPRLAND_INSTANCE_SIGNATURE=test \
    FAKE_HYPRPM_LOG="$fixture/log" \
    FAKE_HYPRPM_STATE="$fixture/state" \
    bash "$repo_root/scripts/hyprland-plugins.sh" > "$fixture/output" 2>&1
}

expect_log() {
  local expected="$1"
  local actual
  actual="$(cat "$fixture/log")"
  if [[ "$actual" != "$expected" ]]; then
    printf 'Unexpected hyprpm calls.\nExpected:\n%s\nGot:\n%s\n' "$expected" "$actual" >&2
    exit 1
  fi
}

# Missing plugin updates headers, adds the repository, and enables the plugin.
run_plugin_setup
expect_log $'update\nlist\nadd https://github.com/falkkyburz/hyproverview.git\nenable hyproverview'

# A second run updates plugins and leaves the enabled plugin enabled.
run_plugin_setup
expect_log $'update\nlist'

# An installed but disabled plugin is enabled after updating.
printf '\033[0m→\033[0m Repository hyproverview (by falkkyburz):\n  │ Plugin hyproverview\n  └─ enabled: \033[31mfalse\n\033[0m\n' > "$fixture/state"
run_plugin_setup
expect_log $'update\nlist\nenable hyproverview'

# Without a running Hyprland session the script skips cleanly.
rm -f "$fixture/state"
: > "$fixture/log"
PATH="$fixture/bin:$PATH" \
  HYPRLAND_INSTANCE_SIGNATURE='' \
  FAKE_HYPRPM_LOG="$fixture/log" \
  FAKE_HYPRPM_STATE="$fixture/state" \
  bash "$repo_root/scripts/hyprland-plugins.sh" > "$fixture/output" 2>&1
expect_log ""
grep -q 'Hyprland is not running' "$fixture/output"

echo 'Hyprland plugin setup tests passed.'
