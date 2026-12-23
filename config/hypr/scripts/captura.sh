#!/bin/sh
# karch: capturas de pantalla.
#   Impr Pant          -> pantalla completa
#   Mayús + Impr Pant  -> zona elegida con el ratón (Esc cancela)
#   Super + Impr Pant  -> zona elegida, y se abre en satty para dibujar encima
#                         (Ctrl+S guarda, Ctrl+C copia, Esc cancela)
# Se guardan en ~/Imágenes/Capturas y se copian al portapapeles.

carpeta="$(xdg-user-dir PICTURES)/Capturas"
mkdir -p "$carpeta"
archivo="$carpeta/$(date +%Y-%m-%d_%H-%M-%S).png"

if [ "${1:-pantalla}" = editar ]; then
    zona=$(slurp) || exit 0
    grim -g "$zona" - | satty --filename - --output-filename "$archivo" \
        --copy-command "wl-copy --type image/png" --early-exit
    exit
elif [ "${1:-pantalla}" = zona ]; then
    zona=$(slurp) || exit 0
    grim -g "$zona" "$archivo" || exit 1
else
    grim "$archivo" || exit 1
fi

wl-copy --type image/png < "$archivo"
notify-send -i "$archivo" "Captura guardada" "$archivo (también está en el portapapeles)"
