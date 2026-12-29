#!/bin/sh
osd() { notify-send -t 1200 -h string:x-canonical-private-synchronous:jubatus-osd -h "int:value:$2" "$1" "$2%" 2>/dev/null || true; }
bright() { brightnessctl -c backlight -m | head -1 | cut -d, -f4 | tr -d '%'; }
vol() { wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%d", $2*100}'; }
case "$1" in
 brightup) brightnessctl -c backlight set 5%+ >/dev/null && osd "☀" "$(bright)" ;;
 brightdown) brightnessctl -c backlight -n1 set 5%- >/dev/null && osd "☀" "$(bright)" ;;
 volup) wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+; osd "🔊" "$(vol)" ;;
 voldown) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-; osd "🔉" "$(vol)" ;;
 mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
 mic) wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
 rfkill) if rfkill list | grep -q 'Soft blocked: no'; then rfkill block all; else rfkill unblock all; fi ;;
 kbdup) brightnessctl -d '*kbd_backlight*' set +1 ;;
 kbddown) brightnessctl -d '*kbd_backlight*' set 1- ;;
 kbdtoggle) d='*kbd_backlight*'; c=$(brightnessctl -d "$d" get); m=$(brightnessctl -d "$d" max); if [ "$c" -ge "$m" ]; then brightnessctl -d "$d" set 0; else brightnessctl -d "$d" set +1; fi ;;
 sleep) systemctl suspend ;;
esac
