#!/usr/bin/env bash
# Prueba instalar.sh en carpetas personales ficticias, dentro de una carpeta temporal.
# No toca la tuya. Los casos no dependen unos de otros y se prueban a la vez.
#   bash pruebas/probar-instalador.sh        todos
#   bash pruebas/probar-instalador.sh 2 4    solo esos
set -Eeuo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TODOS=(1 2 3 4 5)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FALLOS=0
export HOME=$TMP/ninguna     # Por si algo se ejecutara sin pasar por instalar()

caso()     { printf '%s\n' "$1"; HOME=$TMP/casa; mkdir "$HOME"; }
instalar() { bash "$REPO/instalar.sh" "$@" > "$TMP/salida" 2>&1 || { cat "$TMP/salida"; echo "  FALLO: instalar.sh $* terminó con error"; exit 1; }; }
bien()     { printf '  bien: %s\n' "$1"; }
mal()      { printf '  FALLO: %s\n' "$1"; FALLOS=$(( FALLOS + 1 )); }
# comprobar "texto" orden...  -> la orden tiene que terminar bien
comprobar() { local t=$1; shift; if "$@"; then bien "$t"; else mal "$t"; fi; }
no()        { ! "$@"; }
enlace()    { [[ -L $HOME/.config/$1 && $(readlink "$HOME/.config/$1") == "$REPO/config/$1" ]]; }
bloques()   { [[ $(grep -cxF '# >>> dotfiles >>>' "$HOME/.bashrc") == "$1" ]]; }
salida()    { grep -qF -- "$1" "$TMP/salida"; }

# foto  -> todo lo que hay en la carpeta personal: tipo, permisos, ruta, destino y contenido.
# "foto sin-estado" no mira ~/.local, donde el instalador guarda las copias.
foto() {
  local fuera=./nada
  if [[ ${1:-} == sin-estado ]]; then fuera=./.local; fi
  (cd "$HOME" && find . -path "$fuera" -prune -o -printf '%y %m %p %l\n' | sort \
    && find . -path "$fuera" -prune -o -type f -print0 | sort -z | xargs -0r sha256sum)
}
igual() {
  if [[ $1 == "$2" ]]; then return 0; fi
  printf '    se esperaba:\n%s\n    y hay:\n%s\n' "$1" "$2"
  return 1
}

caso_1() {
  caso "1. Carpeta personal vacía"
  antes=$(foto)
  instalar --ver
  comprobar "--ver no cambia nada" igual "$antes" "$(foto)"
  instalar
  comprobar "Hyprland, enlazado" enlace hypr/hyprland.lua
  comprobar "Neovim, enlazado" enlace nvim/lua/plugins/karch.lua
  comprobar "btop.conf, copiado" test -f "$HOME/.config/btop/btop.conf" -a ! -L "$HOME/.config/btop/btop.conf"
  comprobar "ajustes de GTK 3, copiados" test -f "$HOME/.config/gtk-3.0/settings.ini" -a ! -L "$HOME/.config/gtk-3.0/settings.ini"
  comprobar "ajustes de GTK 4, copiados" test -f "$HOME/.config/gtk-4.0/settings.ini" -a ! -L "$HOME/.config/gtk-4.0/settings.ini"
  comprobar "lazyvim.json, copiado" test -f "$HOME/.config/nvim/lazyvim.json" -a ! -L "$HOME/.config/nvim/lazyvim.json"
  comprobar "ningún archivo de config/ se queda fuera" \
    igual "$(cd "$REPO/config" && find . -type f | sort)" "$(cd "$HOME/.config" && find . \( -type f -o -type l \) | sort)"
  comprobar ".bashrc con un solo bloque" bloques 1
  una=$(foto)
  instalar
  comprobar "repetir no cambia nada" igual "$una" "$(foto)"
  comprobar "y lo dice" salida "Todo estaba ya en su sitio"
  instalar --deshacer --ver
  comprobar "--deshacer --ver no cambia nada" igual "$una" "$(foto)"
  instalar --deshacer
  comprobar "deshacer deja la carpeta como estaba" igual "$antes" "$(foto sin-estado)"
  comprobar "y no quedan copias" test ! -e "$HOME/.local/state/dotfiles"
  instalar --deshacer
  comprobar "deshacer dos veces no falla" salida "No hay nada que deshacer"
}

caso_2() {
  caso "2. Con otra configuración"
  mkdir -p "$HOME"/.config/{hypr,nvim/lua/plugins,gtk-3.0,mako} "$HOME/otros-dotfiles/waybar"
  echo 'mi hyprland'  > "$HOME/.config/hypr/hyprland.lua"
  echo 'mi script'    > "$HOME/.config/hypr/mio.sh"; chmod 700 "$HOME/.config/hypr/mio.sh"
  echo 'mi plugin'    > "$HOME/.config/nvim/lua/plugins/mio.lua"
  echo 'file:///tmp'  > "$HOME/.config/gtk-3.0/bookmarks"
  echo 'mis tipos'    > "$HOME/.config/mimeapps.list"
  echo 'mi barra'     > "$HOME/otros-dotfiles/waybar/config.jsonc"
  ln -s "$HOME/otros-dotfiles/waybar" "$HOME/.config/waybar"
  ln -s /no/existe "$HOME/.config/mako/config"
  printf 'alias mio=ls\nexport FIN=sin-salto' > "$HOME/.bashrc"; chmod 600 "$HOME/.bashrc"
  antes=$(foto)
  instalar --ver
  comprobar "--ver no cambia nada" igual "$antes" "$(foto)"
  instalar
  O=$HOME/.local/state/dotfiles/original
  comprobar "guarda el Hyprland anterior" grep -qx 'mi hyprland' "$O/.config/hypr/hyprland.lua"
  comprobar "no toca los archivos que no son suyos" test -f "$HOME/.config/hypr/mio.sh" -a -f "$HOME/.config/gtk-3.0/bookmarks"
  comprobar "aparta el Neovim anterior entero" test -f "$O/.config/nvim/lua/plugins/mio.lua" -a ! -e "$HOME/.config/nvim/lua/plugins/mio.lua"
  comprobar "no escribe dentro de otros dotfiles" grep -qx 'mi barra' "$HOME/otros-dotfiles/waybar/config.jsonc"
  comprobar ".bashrc conserva lo que tenía" grep -qx 'export FIN=sin-salto' "$HOME/.bashrc"
  comprobar ".bashrc conserva sus permisos" test "$(stat -c %a "$HOME/.bashrc")" = "$(stat -c %a "$O/.bashrc")"
  una=$(foto)
  instalar
  comprobar "repetir no cambia nada" igual "$una" "$(foto)"
  instalar --deshacer
  comprobar "deshacer lo devuelve todo" igual "$antes" "$(foto sin-estado)"
}

caso_3() {
  caso "3. Cambios hechos después de instalar"
  echo 'alias mio=ls' > "$HOME/.bashrc"
  instalar
  echo 'cpu_graph = "x"' >> "$HOME/.config/btop/btop.conf"
  # Como nwg-look: escribe encima del de GTK 3; el de GTK 4 lo borra y lo crea de nuevo.
  echo 'gtk-theme-name=Otro' >> "$HOME/.config/gtk-3.0/settings.ini"
  rm "$HOME/.config/gtk-4.0/settings.ini"; echo 'gtk-theme-name=Otro' > "$HOME/.config/gtk-4.0/settings.ini"
  rm "$HOME/.config/foot/foot.ini"; echo 'otro foot' > "$HOME/.config/foot/foot.ini"
  echo 'alias nuevo=ls' >> "$HOME/.bashrc"
  echo 'ajeno' > "$HOME/.config/nvim/ajeno.json"
  instalar
  comprobar "respeta el btop.conf que cambió btop" grep -q cpu_graph "$HOME/.config/btop/btop.conf"
  comprobar "respeta el tema elegido con nwg-look" test "$(cat "$HOME"/.config/gtk-[34].0/settings.ini | grep -cx 'gtk-theme-name=Otro')" = 2
  comprobar "vuelve a enlazar foot.ini" enlace foot/foot.ini
  comprobar "y guarda el que había" grep -rqx 'otro foot' "$HOME/.local/state/dotfiles/reemplazado"
  comprobar ".bashrc sigue con un solo bloque" bloques 1
  instalar --deshacer
  comprobar "deshacer quita el bloque de .bashrc" bloques 0
  comprobar "y conserva lo añadido después" igual $'alias mio=ls\nalias nuevo=ls' "$(grep . "$HOME/.bashrc")"
  comprobar "guarda el .bashrc de antes de instalar" igual 'alias mio=ls' "$(cat "$HOME"/.local/state/dotfiles/reemplazado/*/.bashrc)"
  comprobar "guarda el btop.conf cambiado" grep -rq cpu_graph "$HOME/.local/state/dotfiles/reemplazado"
  comprobar "no borra archivos ajenos" test -f "$HOME/.config/nvim/ajeno.json"
}

caso_4() {
  caso "4. Instalado por karch, con su bloque en .bashrc"
  mkdir -p "$HOME/.config"
  cp -R "$REPO/config/." "$HOME/.config/"
  rm -r "$HOME/.config/bash"
  cat > "$HOME/.bashrc" <<'FIN'
[[ $- != *i* ]] && return
# --- karch: herramientas de la terminal ---
if command -v nvim >/dev/null; then
    alias vi=nvim
fi
alias cls=clear
alias primer-arranque='bash ~/karch/instalador/primer-arranque.sh'
if [[ -e ~/karch/instalador/primer-arranque.sh && ! -e ~/.local/state/karch/primer-arranque ]]; then
    echo "Para terminar de configurar el sistema, escribe:  primer-arranque"
fi
alias mio=ls
FIN
  antes=$(foto)
  instalar
  comprobar "quita el bloque de karch" no grep -q 'cls=clear' "$HOME/.bashrc"
  comprobar "conserva lo de antes y lo de después" test "$(grep -cE '^\[\[ \$- |^alias mio=ls$' "$HOME/.bashrc")" = 2
  comprobar ".bashrc es bash válido" bash -n "$HOME/.bashrc"
  instalar
  comprobar "un solo bloque al repetir" bloques 1
  instalar --deshacer
  comprobar "deshacer lo devuelve todo" igual "$antes" "$(foto sin-estado)"
}

caso_5() {
  caso "5. Actualizaciones del repositorio"
  copia=$TMP/repo-a
  mkdir "$copia"; cp -R "$REPO/instalar.sh" "$REPO/config" "$REPO"/paquetes*.txt "$copia/"
  echo 'mis tipos' > "$TMP/mimeapps"; mkdir -p "$HOME/.config/fuzzel"; echo 'mi fuzzel' > "$HOME/.config/fuzzel/fuzzel.ini"
  de_copia() { bash "$copia/instalar.sh" "$@" > "$TMP/salida" 2>&1 || { cat "$TMP/salida"; exit 1; }; }
  antes=$(foto)
  sed -i 's#^\(COPIAS=.*\) nvim/lazyvim.json)#\1)#' "$copia/instalar.sh"     # Una versión que lo enlazaba
  de_copia
  comprobar "antes, lazyvim.json era un enlace" test -L "$HOME/.config/nvim/lazyvim.json"
  cp "$REPO/instalar.sh" "$copia/"
  de_copia
  comprobar "y ahora es una copia" igual "$(cat "$REPO/config/nvim/lazyvim.json")" "$(cat "$HOME/.config/nvim/lazyvim.json")"
  comprobar "que ya no es un enlace" test ! -L "$HOME/.config/nvim/lazyvim.json"
  mv "$copia" "$TMP/repo-b"; copia=$TMP/repo-b          # El repositorio cambia de carpeta
  echo '# nuevo' >> "$copia/config/btop/btop.conf"      # Cambia un archivo copiado que nadie ha tocado
  echo 'nuevo' > "$copia/config/hypr/nuevo.conf"        # Aparece un archivo
  rm "$copia/config/fuzzel/fuzzel.ini"                  # Y desaparece otro
  mkdir -p "$HOME/.local/share/nvim/lazy"
  echo 'versiones nuevas' > "$copia/config/nvim/lazy-lock.json"
  de_copia
  comprobar "los enlaces apuntan a la carpeta nueva" test "$(readlink "$HOME/.config/hypr/hyprland.lua")" = "$copia/config/hypr/hyprland.lua"
  comprobar "actualiza el archivo copiado" grep -qx '# nuevo' "$HOME/.config/btop/btop.conf"
  comprobar "avisa de que hay otras versiones de los plugins" salida "nvim-versiones volver"
  # Neovim cambia la lista, la guardas en el repositorio y más tarde llega otra de GitHub.
  echo 'las mías' | tee "$HOME/.config/nvim/lazy-lock.json" > "$copia/config/nvim/lazy-lock.json"; de_copia
  echo 'otras' > "$copia/config/nvim/lazy-lock.json"; de_copia
  comprobar "lo que guardaste en el repositorio se sigue actualizando" grep -qx 'otras' "$HOME/.config/nvim/lazy-lock.json"
  rm -r "$HOME/.local/share"
  comprobar "enlaza el archivo nuevo" test -L "$HOME/.config/hypr/nuevo.conf"
  comprobar "devuelve el original del que desaparece" grep -qx 'mi fuzzel' "$HOME/.config/fuzzel/fuzzel.ini"
  comprobar "sin copias innecesarias" test ! -e "$HOME/.local/state/dotfiles/reemplazado"
  de_copia --deshacer
  comprobar "deshacer lo devuelve todo" igual "$antes" "$(foto sin-estado)"
}

# --- Principal ----------------------------------------------
if (( $# == 1 )); then
  "caso_$1"
  exit $(( FALLOS > 0 ))
fi
if (( $# )); then TODOS=("$@"); fi
declare -A PID=()
for n in "${TODOS[@]}"; do
  bash "${BASH_SOURCE[0]}" "$n" > "$TMP/caso-$n" 2>&1 &
  PID[$n]=$!
done
for n in "${TODOS[@]}"; do
  if ! wait "${PID[$n]}"; then FALLOS=$(( FALLOS + 1 )); fi
  cat "$TMP/caso-$n"; echo
done
if (( FALLOS )); then echo "Han fallado $FALLOS casos."; exit 1; fi
echo "Todo bien."
