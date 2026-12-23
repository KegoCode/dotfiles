#!/bin/sh
# karch: cambia el volumen o el brillo y lo muestra en una notificación.
#   nivel.sh volumen 5%+ | 5%- | mudo        nivel.sh brillo 5%+ | 5%-
# Cada aviso sustituye al anterior, para que no se amontonen.

avisar() {
    notify-send -t 1200 -u low -h "string:x-canonical-private-synchronous:$1" -h "int:value:$3" "$2" "$3 %"
}

case "$1" in
    volumen)
        if [ "$2" = mudo ]; then
            wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
        else
            wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ "$2"
        fi
        estado=$(wpctl get-volume @DEFAULT_AUDIO_SINK@) || exit 1   # "Volume: 0.45 [MUTED]"
        nivel=$(echo "$estado" | awk '{ printf "%.0f", $2 * 100 }')
        case "$estado" in
            *MUTED*) avisar volumen "󰝟  Silencio" "$nivel" ;;
            *)       avisar volumen "󰕾  Volumen" "$nivel" ;;
        esac
        ;;
    brillo)
        # -m: "equipo,clase,actual,porcentaje,máximo"
        nivel=$(brightnessctl -m -e4 -n2 set "$2" | cut -d, -f4 | tr -d %)
        [ -z "$nivel" ] || avisar brillo "󰃠  Brillo" "$nivel"
        ;;
esac
