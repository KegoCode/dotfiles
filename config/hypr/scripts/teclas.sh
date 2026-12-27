#!/bin/sh
# karch: chuleta de teclas (Super+F1 o Super+?). Escribe para filtrar; Esc cierra.
# Si cambias un atajo en hyprland.lua, cámbialo también en ~/.config/hypr/teclas.txt.
fuzzel --dmenu --prompt "Teclas: " --font "JetBrainsMono Nerd Font:size=11" \
    --width 88 --lines "$(wc -l < "$HOME/.config/hypr/teclas.txt")" < "$HOME/.config/hypr/teclas.txt" > /dev/null || exit 0
