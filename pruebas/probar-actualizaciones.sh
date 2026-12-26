#!/usr/bin/env bash
# Prueba config/hypr/scripts/actualizaciones.sh con programas y un registro de pacman ficticios, en una
# carpeta temporal. No actualiza nada ni usa internet.
#   bash pruebas/probar-actualizaciones.sh
set -uo pipefail

GUION=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/config/hypr/scripts/actualizaciones.sh
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FALLOS=0
export HOME=$TMP XDG_CACHE_HOME=$TMP/cache KARCH_REGISTRO=$TMP/pacman.log KARCH_ESPERA=0 PATH=$TMP/bin:$PATH

programa() { cat > "$TMP/bin/$1"; chmod +x "$TMP/bin/$1"; }
mkdir "$TMP/bin"
# checkupdates termina en 0 con lista, en 2 sin ninguna y en 1 si no hay internet.
programa checkupdates <<'EOF'
#!/bin/sh
echo x >> "$HOME/consultas"
cat "$HOME/repos"
exit "$(cat "$HOME/estado")"
EOF
programa paru <<'EOF'
#!/bin/sh
cat "$HOME/aur"
EOF
programa notify-send <<'EOF'
#!/bin/sh
echo "$@" >> "$HOME/avisos"
echo default
EOF
programa alacritty <<'EOF'
#!/bin/sh
echo "$@" >> "$HOME/terminales"
EOF

# hay estado repos aur  -> lo que contestarán checkupdates y paru
hay() { echo "$1" > "$TMP/estado"; printf '%b' "$2" > "$TMP/repos"; printf '%b' "$3" > "$TMP/aur"; }
# registro línea...  -> el de pacman. "hace N" pone la fecha de hace N días.
registro() { printf '%s\n' "$@" > "$KARCH_REGISTRO"; touch -d '1 minute ago' "$KARCH_REGISTRO"; }
hace() { date -d "$1 days ago" +'[%Y-%m-%dT%H:%M:%S%z]'; }
completa() { printf '%s\n' "$(hace "$1") [PACMAN] Running 'pacman -Syu'" "$(hace "$1") [PACMAN] starting full system upgrade" "$(hace "$1") [ALPM] transaction completed"; }
lineas() { if [[ -f $TMP/$1 ]]; then wc -l < "$TMP/$1"; else echo 0; fi; }
nuevo() { rm -rf "$XDG_CACHE_HOME" "$TMP"/{consultas,avisos,terminales}; }
barra() { sh "$GUION"; }
igual() {
  if [[ $2 == "$3" ]]; then printf '  bien: %s\n' "$1"
  else printf '  FALLO: %s\n    se esperaba: %s\n    y hay:       %s\n' "$1" "$2" "$3"; FALLOS=$(( FALLOS + 1 )); fi
}
texto() { printf '{"text": "󰚰  %s", "tooltip": "Actualizaciones pendientes: %s\\nÚltima vez: %s\\nClic para actualizar", "class": "%s"}' "$1" "$1" "$2" "$3"; }

echo "1. El número de la barra"
nuevo; registro "$(completa 3)"
hay 2 '' ''; igual "sin actualizaciones no se ve nada" "" "$(barra)"
nuevo; hay 0 'nano 1-1 -> 2-1\ntree 1-1 -> 2-1\n' ''
igual "dos de los repositorios" "$(texto 2 "hace 3 días" "")" "$(barra)"
nuevo; hay 0 'nano 1-1 -> 2-1\n' 'brave-bin 1-1 -> 2-1\n'
igual "una de los repositorios y otra del AUR" "$(texto 2 "hace 3 días" "")" "$(barra)"
nuevo; hay 2 '' 'brave-bin 1-1 -> 2-1\n'
igual "solo una del AUR" "$(texto 1 "hace 3 días" "")" "$(barra)"

echo "2. Cuándo vuelve a preguntar"
barra > /dev/null
igual "no lo hace cada vez" 1 "$(lineas consultas)"
touch "$KARCH_REGISTRO"; hay 2 '' ''
igual "después de actualizar, el número desaparece" "" "$(barra)"
igual "porque ha vuelto a preguntar" 2 "$(lineas consultas)"
registro "$(completa 3)"; touch -d '7 hours ago' "$XDG_CACHE_HOME/actualizaciones"; hay 0 'nano 1-1 -> 2-1\n' ''
igual "a las 6 horas" "$(texto 1 "hace 3 días" "")" "$(barra)"
touch -d '7 hours ago' "$XDG_CACHE_HOME/actualizaciones"; hay 1 '' ''
igual "sin internet sigue con lo último que supo" "$(texto 1 "hace 3 días" "")" "$(barra)"
nuevo; igual "y si no sabía nada, no enseña nada" "" "$(barra)"
nuevo; hay 0 'nano 1-1 -> 2-1\n' ''; (barra & barra & wait) > /dev/null
igual "con dos pantallas pregunta una sola vez" 1 "$(lineas consultas)"

echo "3. El aviso"
nuevo; registro "$(completa 14)"; barra > /dev/null; sleep 0.5
igual "a los 14 días todavía no" 0 "$(lineas avisos)"
nuevo; registro "$(completa 15)"
igual "a los 15, el número cambia de color" "$(texto 1 "hace 15 días" atrasado)" "$(barra)"
sleep 0.5; igual "y sale el aviso" 1 "$(lineas avisos)"
igual "al pulsarlo se abre la terminal" 1 "$(lineas terminales)"
barra > /dev/null; sleep 0.5; igual "solo una vez al día" 1 "$(lineas avisos)"
touch -d '25 hours ago' "$XDG_CACHE_HOME/actualizaciones.avisado"; barra > /dev/null; sleep 0.5
igual "y otra al día siguiente" 2 "$(lineas avisos)"

echo "4. Desde cuándo se cuenta"
nuevo; registro "$(completa 20)" "$(hace 2) [PACMAN] Running 'pacman -S tree'" "$(hace 2) [ALPM] transaction completed"
igual "instalar un programa no cuenta como actualizar" "$(texto 1 "hace 20 días" atrasado)" "$(barra)"
nuevo; registro "$(completa 20)" "$(hace 1) [PACMAN] Running 'pacman -Syu'" "$(hace 1) [PACMAN] starting full system upgrade" \
  "$(hace 1) [PACMAN] Running 'pacman -S tree'" "$(hace 1) [ALPM] transaction completed"
igual "una actualización cancelada, tampoco" "$(texto 1 "hace 20 días" atrasado)" "$(barra)"
nuevo; registro "$(hace 30) [PACMAN] Running 'pacman -r /mnt -Sy base'" "$(hace 30) [ALPM] transaction completed"
igual "sin ninguna, desde la instalación" "$(texto 1 "hace 30 días" atrasado)" "$(barra)"
nuevo; registro "$(completa 0)"; igual "hoy" "$(texto 1 hoy "")" "$(barra)"
nuevo; registro "$(completa 1)"; igual "ayer" "$(texto 1 ayer "")" "$(barra)"

if (( FALLOS )); then echo "$FALLOS comprobaciones fallan"; exit 1; fi
echo "Todo bien."
