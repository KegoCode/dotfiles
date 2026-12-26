#!/usr/bin/env bash
# Prueba config/hypr/scripts/tapa.sh con un Hyprland y una tapa ficticios, sin tocar nada tuyo.
# Uso:  bash pruebas/probar-tapa.sh
set -uo pipefail
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
export XDG_RUNTIME_DIR=$DIR/run DIR
mkdir "$DIR/run" "$DIR/bin"
FALLOS=0

# El Hyprland ficticio: las pantallas encendidas están en $DIR/pantallas.
cat > "$DIR/bin/hyprctl" <<'FIN'
#!/bin/sh
echo "$*" >> "$DIR/ordenes"
case $1 in
  monitors) awk '{ printf "Monitor %s (ID %d):\n\t1920x1080@60.00 at 0x0\n", $1, NR - 1 }' "$DIR/pantallas" ;;
  eval)     sed -i '/^eDP-1$/d' "$DIR/pantallas"; echo ok ;;
  reload)   echo eDP-1 >> "$DIR/pantallas"; echo ok ;;
esac
FIN
printf '#!/bin/sh\necho "b $(cat "$DIR/tapa")"\n' > "$DIR/bin/busctl"
chmod +x "$DIR/bin/"*

# probar qué tapa pantallas-antes pantallas-después órdenes  -> órdenes: cuántas veces cambia algo
probar() {
  local hay n
  echo "$2" > "$DIR/tapa"
  if [[ $3 != igual ]]; then tr ' ' '\n' <<<"$3" > "$DIR/pantallas"; fi
  : > "$DIR/ordenes"
  PATH="$DIR/bin:$PATH" sh "$REPO/config/hypr/scripts/tapa.sh" 0 >/dev/null
  hay=$(sort "$DIR/pantallas" | xargs); n=$(grep -cE '^(eval|reload)' "$DIR/ordenes")
  if [[ $hay == "$4" && $n == "$5" ]]; then echo "  bien  $1"
  else echo "  MAL   $1: quedan encendidas '$hay' y cambió algo $n veces"; FALLOS=$(( FALLOS + 1 )); fi
}

probar "sin monitor y con la tapa abierta, nada"          false "eDP-1"          "eDP-1"          0
probar "sin monitor y con la tapa cerrada, nada"          true  "eDP-1"          "eDP-1"          0
probar "con monitor y la tapa abierta, las dos"           false "eDP-1 HDMI-A-1" "HDMI-A-1 eDP-1" 0
probar "al cerrar la tapa se apaga la del portátil"       true  igual            "HDMI-A-1"       1
probar "si vuelve a mirar, no repite nada"                true  igual            "HDMI-A-1"       0
probar "al abrir la tapa se enciende"                     false igual            "HDMI-A-1 eDP-1" 1
probar "y no se vuelve a encender"                        false igual            "HDMI-A-1 eDP-1" 0
probar "otra vez cerrada, se apaga"                       true  igual            "HDMI-A-1"       1
probar "al recargar Hyprland con la tapa cerrada, se apaga" true "eDP-1 HDMI-A-1" "HDMI-A-1"      1
probar "al quitar el monitor se enciende"                 true  "FALLBACK"       "FALLBACK eDP-1" 1
probar "no enciende una pantalla que apagaste tú"         false "HDMI-A-1"       "HDMI-A-1"       0

if (( FALLOS )); then echo "Han fallado $FALLOS."; exit 1; fi
echo "Todo bien."
