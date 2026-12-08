#!/usr/bin/env bash
# Print packages only; installation belongs to prerequisites.sh's full upgrade.
# Optional paths allow testing detection without touching the host hardware.
set -euo pipefail

pci_devices=${1:-/sys/bus/pci/devices}
cpuinfo=${2:-/proc/cpuinfo}
packages=(linux-firmware mesa vulkan-icd-loader vulkan-tools)

if [[ -r "$cpuinfo" ]]; then
  if grep -q 'GenuineIntel' "$cpuinfo"; then
    packages+=(intel-ucode)
  elif grep -q 'AuthenticAMD' "$cpuinfo"; then
    packages+=(amd-ucode)
  fi
fi

# Inspect every display controller, including secondary GPUs in hybrid laptops.
# sysfs works before pciutils or a graphics kernel driver has been installed.
for device in "$pci_devices"/*; do
  [[ -r "$device/class" && -r "$device/vendor" ]] || continue
  device_class=$(<"$device/class")
  [[ "$device_class" == 0x03* ]] || continue
  vendor=$(<"$device/vendor")
  case "$vendor" in
    0x8086) packages+=(vulkan-intel intel-media-driver) ;;
    0x1002) packages+=(vulkan-radeon) ;;
    0x10de)
      echo 'NVIDIA GPU detected: select a driver matching its generation and installed kernel; automatic NVIDIA driver installation is not configured.' >&2
      ;;
    *) echo "Display controller $device has vendor $vendor: no vendor-specific driver configured." >&2 ;;
  esac
done

printf '%s\n' "${packages[@]}" | sort -u
