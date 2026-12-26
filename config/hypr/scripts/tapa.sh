#!/bin/sh
# karch: con la tapa cerrada y un monitor conectado, apaga la pantalla del portátil y sus ventanas
# pasan al monitor. Al abrir la tapa o quitar el monitor, la vuelve a encender.
# hyprland.lua lo lanza cuando cambia la tapa o los monitores. Sin monitor no hace nada: al cerrar
# la tapa, el sistema suspende el portátil.
interna=${KARCH_PANTALLA:-eDP-1}
apagada=$XDG_RUNTIME_DIR/karch-tapa   # Existe si la pantalla la ha apagado este script

# Que Hyprland y el sistema terminen de enterarse del cambio.
sleep "${1:-0.5}"

tapa_cerrada() {
    [ "$(busctl get-property org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager LidClosed)" = "b true" ]
}
# FALLBACK es la pantalla ficticia que crea Hyprland cuando no queda ninguna.
encendidas=$(hyprctl monitors | sed -n 's/^Monitor \([^ ]*\) .*/\1/p' | grep -vx FALLBACK)
otras=$(echo "$encendidas" | grep -vx "$interna")

if [ -n "$otras" ] && tapa_cerrada; then
    if [ "$otras" != "$encendidas" ]; then
        touch "$apagada"
        hyprctl eval "hl.monitor({ output = \"$interna\", disabled = true })"
    fi
elif [ -e "$apagada" ]; then
    rm "$apagada"
    hyprctl reload   # Vuelve a poner la pantalla como dice hyprland.lua
fi
