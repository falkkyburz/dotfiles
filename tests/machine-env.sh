#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
source scripts/machine-env.sh
sys=$(mktemp -d)
trap 'rm -rf -- "$sys"' EXIT
model=$sys/class/dmi/id/product_version
node=$sys/class/video4linux/video9
mkdir -p "${model%/*}" "$node/device"

expect() {
  local MISE_ENV=${2:-}
  select_machine_env "$sys"
  [[ $MISE_ENV == "$1" ]] || { echo "Expected '$1', got '$MISE_ENV'" >&2; exit 1; }
}

expect ''
echo 'ThinkPad T14s Gen 2i' > "$model"
expect t14s
echo 04f2 > "$node/idVendor"
echo b71c > "$node/idProduct"
echo 00 > "$node/device/bInterfaceNumber"
echo 0 > "$node/index"
expect t14s
echo 02 > "$node/device/bInterfaceNumber"
echo 1 > "$node/index"
expect t14s
echo 0 > "$node/index"
expect t14s,t14s-ir
expect t14s,t14s-ir t14s
expect personal personal
echo b7c0 > "$node/idProduct"
expect t14s
if (MISE_ENV=t14s-ir select_machine_env "$sys") 2>/dev/null; then
  echo 'Incorrect camera accepted' >&2
  exit 1
fi
echo b71c > "$node/idProduct"
echo 'Other laptop' > "$model"
expect ''
echo 'Machine overlay tests passed.'
