#!/bin/sh
# karch: menú de sesión (Super+M o el botón de apagado de la barra).
# hyprshutdown cierra los programas con cuidado antes de salir, reiniciar o apagar.

opcion=$(printf '%s\n' "Bloquear" "Suspender" "Cerrar sesión" "Reiniciar" "Apagar" \
    | fuzzel --dmenu --prompt "Sesión: " --lines 5 --width 24) || exit 0

case "$opcion" in
    "Bloquear")      loginctl lock-session ;;
    "Suspender")     systemctl suspend ;;
    "Cerrar sesión") hyprshutdown ;;
    "Reiniciar")     hyprshutdown --post-cmd "systemctl reboot" ;;
    "Apagar")        hyprshutdown --post-cmd "systemctl poweroff" ;;
esac
