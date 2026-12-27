#!/usr/bin/env bash
# Prueba config/hypr/scripts/texto.sh con programas ficticios, en una carpeta temporal.
#   bash pruebas/probar-texto.sh
set -uo pipefail

GUION=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/config/hypr/scripts/texto.sh
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FALLOS=0
export HOME=$TMP PATH=$TMP/bin:$PATH

programa() { cat > "$TMP/bin/$1"; chmod +x "$TMP/bin/$1"; }
mkdir "$TMP/bin"
programa slurp <<<'#!/bin/sh
[ ! -e "$HOME/cancela" ] && echo "10,20 300x200"'
programa grim <<<'#!/bin/sh
echo "$@" > "$HOME/orden"; echo imagen'
programa tesseract <<<'#!/bin/sh
cat > /dev/null; cat "$HOME/lee"'
programa wl-copy <<<'#!/bin/sh
cat > "$HOME/portapapeles"'
programa notify-send <<<'#!/bin/sh
echo "$@" > "$HOME/aviso"'

bien() { if "${@:2}"; then echo "bien: $1"; else echo "MAL:  $1"; FALLOS=1; fi; }
# lee texto  -> lo que verá tesseract en la pantalla
lee() { rm -f "$TMP/portapapeles" "$TMP/aviso"; printf '%b' "$1" > "$TMP/lee"; sh "$GUION"; }

touch "$TMP/cancela"; lee "algo"; rm "$TMP/cancela"
bien "con Esc no hace nada" test ! -e "$TMP/orden" -a ! -e "$TMP/aviso"
lee 'Error: falta «ñ»  \n\n\n  en la línea 3\n\f'
bien "mira la zona elegida" grep -q -- "-g 10,20 300x200" "$TMP/orden"
bien "copia el texto, sin lo que sobra" test "$(cat "$TMP/portapapeles"; echo .)" = $'Error: falta «ñ»\n\n  en la línea 3.'
lee '<b>1 & 2</b>\n'
bien "copia los símbolos tal cual" test "$(cat "$TMP/portapapeles")" = '<b>1 & 2</b>'
bien "y no estropean la notificación" grep -qF 'Texto copiado &lt;b&gt;1 &amp; 2&lt;/b&gt;' "$TMP/aviso"
lee ' \n\f'
bien "si no hay texto, lo dice y no toca el portapapeles" test ! -e "$TMP/portapapeles" -a "$(grep -c 'No hay texto' "$TMP/aviso")" = 1

if (( FALLOS )); then echo "Hay fallos."; else echo "Todo bien."; fi
exit "$FALLOS"
