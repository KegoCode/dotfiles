#!/usr/bin/env bash
# karch: las versiones de los plugins de Neovim que sabes que funcionan están en el repositorio, en
# config/nvim/lazy-lock.json. Si una actualización (:Lazy update) estropea algo, se vuelve a ellas.
#   nvim-versiones           qué plugins no están en la versión guardada
#   nvim-versiones volver    pone las versiones guardadas
#   nvim-versiones guardar   guarda en el repositorio las que tienes ahora
set -uo pipefail
REPO=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../.." && pwd)
GUARDADAS=$REPO/config/nvim/lazy-lock.json
AHORA=$HOME/.config/nvim/lazy-lock.json
PLUGINS=$HOME/.local/share/nvim/lazy

# versiones archivo  -> "plugin commit", uno por línea
versiones() { sed -nE 's/^ *"([^"]+)":.*"commit": "([0-9a-f]+)".*/\1 \2/p' "$1" | sort; }

ver() {
  local distintos
  if [[ ! -f $AHORA ]]; then echo "Neovim no ha instalado los plugins todavía: ábrelo una vez con internet."; return 0; fi
  distintos=$(diff <(versiones "$GUARDADAS") <(versiones "$AHORA") | sed -nE 's/^[<>] ([^ ]+) .*/\1/p' | sort -u)
  if [[ -z $distintos ]]; then echo "Todos los plugins están en la versión guardada."; return 0; fi
  echo "En otra versión que la guardada: $(xargs <<<"$distintos")"
  echo "  nvim-versiones volver    pone las guardadas"
  echo "  nvim-versiones guardar   guarda las que tienes ahora, si te funcionan bien"
}

volver() {
  local plugin commit mal=()
  command -v nvim >/dev/null || { echo "Neovim no está instalado." >&2; return 1; }
  echo "Poniendo las versiones guardadas. Si tienes Neovim abierto, ciérralo y ábrelo al terminar."
  cp -- "$GUARDADAS" "$AHORA" || return 1
  timeout 300 nvim --headless "+Lazy! restore" +qa >/dev/null 2>&1
  # Los que están en la lista pero no en el disco son de un lenguaje que ya no usas.
  while read -r plugin commit; do
    if [[ -d $PLUGINS/$plugin && $(git -C "$PLUGINS/$plugin" rev-parse HEAD 2>/dev/null) != "$commit" ]]; then mal+=("$plugin"); fi
  done < <(versiones "$GUARDADAS")
  if (( ${#mal[@]} )); then echo "No se pudieron cambiar: ${mal[*]}. Repite con internet." >&2; return 1; fi
  echo "Hecho."
}

guardar() {
  if [[ ! -f $AHORA ]]; then ver; return 1; fi
  if cmp -s "$AHORA" "$GUARDADAS"; then echo "Ya estaban guardadas."; return 0; fi
  cp -- "$AHORA" "$GUARDADAS" || return 1
  echo "Guardadas en ${GUARDADAS/#"$HOME"/\~}. Falta hacer el commit y subirlo."
}

case ${1:-ver} in
  ver | volver | guardar) "${1:-ver}" ;;
  *) sed -n '4,6s/^# \{0,3\}//p' "$0"; exit 1 ;;
esac
