#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
mkdir -p "$fixture/pci"
printf 'vendor_id : GenuineIntel\n' > "$fixture/cpuinfo"

gpu() {
  mkdir -p "$fixture/pci/$1"
  printf '%s\n' "$2" > "$fixture/pci/$1/vendor"
  printf '%s\n' "$3" > "$fixture/pci/$1/class"
}
detect() {
  bash "$repo_root/scripts/hardware-packages.sh" "$fixture/pci" "$fixture/cpuinfo" 2> "$fixture/stderr"
}
expect() {
  if ! grep -qx "$1" <<< "$result"; then
    echo "Missing expected package: $1" >&2
    exit 1
  fi
}
reject() {
  if grep -qx "$1" <<< "$result"; then
    echo "Unexpected package: $1" >&2
    exit 1
  fi
}

# Intel chipset devices must not be mistaken for a GPU.
gpu chipset 0x8086 0x060000
result=$(detect)
expect linux-firmware
expect mesa
expect vulkan-icd-loader
expect vulkan-tools
expect intel-ucode
reject vulkan-intel

# Detection must work even without a bound kernel driver.
gpu integrated 0x8086 0x030000
result=$(detect)
expect vulkan-intel
expect intel-media-driver
reject vulkan-radeon

# Hybrid GPUs and multiple controllers must select each package only once.
gpu discrete 0x1002 0x030200
gpu duplicate 0x8086 0x038000
printf 'vendor_id : AuthenticAMD\n' > "$fixture/cpuinfo"
result=$(detect)
expect vulkan-intel
expect vulkan-radeon
expect amd-ucode
reject intel-ucode
[[ $(grep -cx vulkan-intel <<< "$result") == 1 ]]

gpu nvidia 0x10de 0x030000
result=$(detect)
grep -q 'NVIDIA GPU detected' "$fixture/stderr"
reject nvidia-open

rm -rf "$fixture/pci"
mkdir -p "$fixture/pci"
: > "$fixture/cpuinfo"
result=$(detect)
expect mesa
reject intel-ucode
reject amd-ucode
reject vulkan-intel
reject vulkan-radeon
echo 'Hardware package detection tests passed.'
