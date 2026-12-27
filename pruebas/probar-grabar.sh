#!/usr/bin/env bash
# Prueba config/hypr/scripts/grabar.sh con programas ficticios, en una carpeta temporal. No graba nada.
#   bash pruebas/probar-grabar.sh
set -uo pipefail

GUION=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/config/hypr/scripts/grabar.sh
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FALLOS=0
export HOME=$TMP XDG_RUNTIME_DIR=$TMP PATH=$TMP/bin:$PATH
VIDEOS=$TMP/Vídeos/Grabaciones

programa() { cat > "$TMP/bin/$1"; chmod +x "$TMP/bin/$1"; }
mkdir "$TMP/bin"
programa slurp <<<'#!/bin/sh
[ ! -e "$HOME/cancela" ] && echo "10,20 300x200"'
programa xdg-user-dir <<<'#!/bin/sh
echo "$HOME/Vídeos"'
programa notify-send <<<'#!/bin/sh
echo "$@" >> "$HOME/avisos"'
programa systemd-inhibit <<<'#!/bin/sh
while [ "${1#--}" != "$1" ]; do shift; done
exec "$@"'
# Como el de verdad: escribe el vídeo cuando se le pide que termine.
programa wf-recorder <<<'#!/bin/sh
echo $$ > "$HOME/pid"
echo "$@" > "$HOME/orden"
if [ -e "$HOME/falla" ]; then echo "no hay pantalla" >&2; exit 1; fi
while [ "$1" != -f ]; do shift; done
archivo=$2
trap "echo vídeo > \"\$archivo\"; rm -f \"\$HOME/graba\"; exit 0" TERM
touch "$HOME/graba"
while :; do sleep 0.1; done'
# En lugar de buscar entre los procesos de verdad.
programa pgrep <<<'#!/bin/sh
[ -e "$HOME/graba" ]'
programa pkill <<<'#!/bin/sh
case $1 in
    -x) [ -e "$HOME/graba" ] && kill "$(cat "$HOME/pid")" ;;
    *) echo "$@" >> "$HOME/barra" ;;
esac'

bien() { if "${@:2}"; then echo "bien: $1"; else echo "MAL:  $1"; FALLOS=1; fi; }
no() { ! "$@"; }
barra() { sh "$GUION" barra; }
espera() { local i; for (( i = 0; i < 50; i++ )); do "$@" && return; sleep 0.1; done; return 1; }

touch "$TMP/cancela"
bien "con Esc no graba" sh "$GUION"
bien "ni crea la carpeta" no test -e "$VIDEOS"
rm "$TMP/cancela"

bien "sin grabar, la barra no enseña nada" test -z "$(barra)"
sh "$GUION" & guion=$!
bien "empieza a grabar" espera test -e "$TMP/graba"
bien "sin esperar a que cambie la pantalla" grep -q -- "^-D " "$TMP/orden"
bien "la zona elegida" grep -q -- "-g 10,20 300x200 " "$TMP/orden"
bien "la barra lo enseña" grep -q '"tooltip": "Grabando la pantalla' <<<"$(barra)"
bien "con el mismo atajo termina" sh "$GUION"
wait "$guion"
bien "guarda el vídeo" test -s "$(echo "$VIDEOS"/*.mp4)"
bien "y dice dónde" grep -q "Grabación guardada $VIDEOS/.*\.mp4" "$TMP/avisos"
bien "la barra se entera de que empieza y de que termina" test "$(grep -c -- '-RTMIN+9 -x waybar' "$TMP/barra")" = 2

rm -r "$VIDEOS"; touch "$TMP/falla"
sh "$GUION"
bien "si no puede grabar, avisa" grep -q "No se pudo grabar la pantalla no hay pantalla" "$TMP/avisos"
bien "y no deja un vídeo vacío" test -z "$(ls "$VIDEOS")"

if (( FALLOS )); then echo "Hay fallos."; else echo "Todo bien."; fi
exit "$FALLOS"
