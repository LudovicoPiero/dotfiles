# Both Waybar and Hyprland use these actions.
export LC_ALL=C
case "$1" in
  brighter|dimmer)
    step=5%+
    if [[ $1 == dimmer ]]; then step=5%-; fi
    result=$(brightnessctl -c backlight -m -e4 -n2 set "$step")
    IFS=, read -r _ _ _ level _ <<< "$result"
    title=Brightness
    ;;
  louder|quieter|mute|mic)
    node=@DEFAULT_AUDIO_SINK@
    title=Volume
    case "$1" in
      louder) wpctl set-volume -l 1.0 "$node" 5%+ ;;
      quieter) wpctl set-volume "$node" 5%- ;;
      mute) wpctl set-mute "$node" toggle ;;
      mic)
        node=@DEFAULT_AUDIO_SOURCE@
        title=Microphone
        wpctl set-mute "$node" toggle
        ;;
    esac
    result=$(wpctl get-volume "$node")
    if [[ $result == *MUTED* ]]; then
      level=Muted
    else
      level=$(awk '{printf "%.0f%%", $2 * 100}' <<< "$result")
    fi
    ;;
  *) exit 2 ;;
esac

notify-send -a "Desktop controls" -t 1400 \
  -h "string:x-canonical-private-synchronous:$title" "$title" "$level"
