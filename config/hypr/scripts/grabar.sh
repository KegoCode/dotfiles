#!/bin/sh
# karch: graba la pantalla en vídeo, con el sonido del equipo (Super + Mayús + Impr Pant).
# Arrastra para elegir una zona, o haz clic para grabar la pantalla entera (Esc cancela). El mismo
# atajo termina la grabación, y también un clic en el punto rojo de la barra.
#   grabar.sh          empieza o termina
#   grabar.sh barra    lo que lee la barra: nada si no se está grabando
# Los vídeos se guardan en ~/Vídeos/Grabaciones.

if [ "$1" = barra ]; then
    if pgrep -x wf-recorder >/dev/null; then
        printf '{"text": "󰑊", "tooltip": "Grabando la pantalla\\nClic para terminar"}\n'
    fi
    exit 0
fi

# Al pedirle que termine, cierra bien el vídeo. El guion que lo empezó sigue abajo, después del "wait".
if pkill -x wf-recorder; then exit 0; fi

zona=$(slurp -o) || exit 0
carpeta="$(xdg-user-dir VIDEOS)/Grabaciones"
mkdir -p "$carpeta"
archivo="$carpeta/$(date +%Y-%m-%d_%H-%M-%S).mp4"
registro="${XDG_RUNTIME_DIR:-/tmp}/karch-grabacion.log"

sleep 0.2      # Para que no salga el marco con el que se elige la zona
# systemd-inhibit: que la pantalla no se bloquee ni se apague mientras tanto.
# -D: sin esto espera a que cambie algo en la pantalla, y con ella quieta tarda en terminar.
# yuv420p: el formato de color que abren casi todos los programas y los móviles.
# Las opciones de bt709 y tv dicen cómo están guardados los colores: sin ellas se ven lavados.
systemd-inhibit --what=idle --who=karch --why="Grabando la pantalla" \
    wf-recorder -D -y -g "$zona" -f "$archivo" -r 30 -x yuv420p -p preset=veryfast -p crf=23 \
    -F scale=out_range=tv:out_color_matrix=bt709 -p color_range=tv \
    -p colorspace=bt709 -p color_primaries=bt709 -p color_trc=bt709 \
    --audio=@DEFAULT_MONITOR@ </dev/null >"$registro" 2>&1 &
sleep 0.5
pkill -RTMIN+9 -x waybar
wait $!
resultado=$?
pkill -RTMIN+9 -x waybar

if [ "$resultado" -eq 0 ] && [ -s "$archivo" ]; then
    notify-send -a karch "Grabación guardada" "$archivo"
else
    rm -f "$archivo"
    notify-send -a karch -u critical "No se pudo grabar la pantalla" "$(tail -n 1 "$registro")"
fi
