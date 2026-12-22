#!/usr/bin/env bash

select_machine_env() {
  local sys=${1:-/sys}
  local model=$sys/class/dmi/id/product_version
  local camera interface usb
  local match=false

  if [[ -r $model && $(<"$model") == 'ThinkPad T14s Gen 2i' ]]; then
    export MISE_ENV=${MISE_ENV:-t14s}
    # Match the capture node, not its RGB sibling or the metadata node.
    for camera in "$sys"/class/video4linux/video*; do
      interface=$camera/device
      usb=$interface/..
      if [[ -r $usb/idVendor && -r $usb/idProduct && -r $interface/bInterfaceNumber &&
            -r $camera/index && $(<"$usb/idVendor") == 04f2 && $(<"$usb/idProduct") == b71c &&
            $(<"$interface/bInterfaceNumber") == 02 && $(<"$camera/index") == 0 ]]; then
        match=true
        break
      fi
    done
  fi
  if [[ ,${MISE_ENV:-}, == *,t14s-ir,* ]]; then
    if [[ $match != true ]]; then
      echo 'Refusing t14s-ir: expected T14s Gen 2i with 04f2:b71c IR capture.' >&2
      return 1
    fi
  elif [[ $match == true && ,${MISE_ENV:-}, == *,t14s,* ]]; then
    export MISE_ENV="$MISE_ENV,t14s-ir"
  fi
}
