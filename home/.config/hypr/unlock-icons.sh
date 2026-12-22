#!/bin/bash
# Keep the two icons in one centered label. Padding prevents glyph clipping.
if [[ $1 == scanning ]]; then
    printf '<span foreground="springgreen">  </span>'
else
    printf '<span>  </span>'
fi

camera=/dev/video-t14s-ir
if [[ -r /etc/howdy/config.ini ]] && grep -qx 'device_path = /dev/video2' /etc/howdy/config.ini; then
    camera=/dev/video2
fi
if [[ -s /etc/howdy/models/$USER.dat && -r /usr/lib/security/pam_howdy.so &&
      -c $camera && -r $camera && -w $camera ]] &&
   grep -Eq '^auth[[:space:]]+sufficient[[:space:]]+pam_howdy\.so([[:space:]]|$)' /etc/pam.d/hyprlock &&
   grep -Eq '^disabled[[:space:]]*=[[:space:]]*false' /etc/howdy/config.ini &&
   ! grep -qs closed /proc/acpi/button/lid/*/state; then
    printf '<span> \U000f0c7b </span>'
fi
printf '\n'
