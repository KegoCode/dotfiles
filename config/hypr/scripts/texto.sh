#!/bin/sh
# karch: copia al portapapeles el texto de una zona de la pantalla (Super + Mayús + T). Para lo que no
# se deja seleccionar: una imagen, un vídeo o un mensaje de error. Esc cancela.
# Lee español e inglés. Para otro idioma, instala tesseract-data-XXX y añádelo aquí.
idiomas=spa+eng

zona=$(slurp) || exit 0
# Al triple de tamaño: la letra de la pantalla es pequeña para tesseract.
texto=$(grim -s 3 -g "$zona" - | tesseract - - -l "$idiomas" 2>/dev/null | tr -d '\f' | sed -e 's/[[:space:]]*$//' | cat -s)
if [ -z "$texto" ]; then
    notify-send -a karch "No hay texto en esa zona" "O es demasiado pequeño: amplíalo y repite."
    exit 0
fi
printf '%s' "$texto" | wl-copy
# Las notificaciones entienden etiquetas: un "<" del texto las estropearía.
notify-send -a karch "Texto copiado" "$(printf '%s' "$texto" | head -n 4 | cut -c 1-200 | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')"
