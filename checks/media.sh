#!/usr/bin/env bash
set -euo pipefail

# Exercise the same commands as Waybar and Hyprland without touching hardware.
wpctl() {
  if [[ $1 == get-volume ]]; then
    printf '%s\n' "$volume"
  else
    printf '%s\n' "$*"
  fi
}
brightnessctl() {
  printf '%s\n' "$*" >&2
  echo "intel_backlight,backlight,300,60%,500"
}
notify-send() { echo "${@: -2}"; }

assert_action() {
  local output
  output=$(bash -euo pipefail "$script" "$1" 2>&1)
  if [[ $output != "$2"$'\n'"$3" ]]; then
    echo "Unexpected output for $1: $output" >&2
    exit 1
  fi
}

script=$1
export -f wpctl brightnessctl notify-send
export volume="Volume: 0.55"
assert_action louder 'set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+' 'Volume 55%'
assert_action quieter 'set-volume @DEFAULT_AUDIO_SINK@ 5%-' 'Volume 55%'
assert_action mic 'set-mute @DEFAULT_AUDIO_SOURCE@ toggle' 'Microphone 55%'
volume="Volume: 0.55 [MUTED]"
assert_action mic 'set-mute @DEFAULT_AUDIO_SOURCE@ toggle' 'Microphone Muted'
assert_action mute 'set-mute @DEFAULT_AUDIO_SINK@ toggle' 'Volume Muted'
assert_action brighter '-c backlight -m -e4 -n2 set 5%+' 'Brightness 60%'
assert_action dimmer '-c backlight -m -e4 -n2 set 5%-' 'Brightness 60%'
