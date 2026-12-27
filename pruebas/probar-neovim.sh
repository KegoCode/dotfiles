#!/usr/bin/env bash
# Instala Neovim con las versiones guardadas de los plugins en una carpeta temporal, comprueba que
# se abre sin errores y prueba nvim-versiones. No toca tu Neovim. Necesita internet, neovim y git.
#   bash pruebas/probar-neovim.sh
set -uo pipefail
ORIGEN=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME
export HOME=$TMP/casa
REPO=$HOME/dotfiles
LISTA=$HOME/.config/nvim/lazy-lock.json
PLUGINS=$HOME/.local/share/nvim/lazy
mkdir -p "$REPO"; cp -R "$ORIGEN/instalar.sh" "$ORIGEN/config" "$ORIGEN"/paquetes*.txt "$REPO/"
FALLOS=0

# comprobar "texto" orden...  -> la orden tiene que terminar bien
comprobar() {
  local salida
  if salida=$("${@:2}" 2>&1); then echo "  bien: $1"
  else echo "  FALLO: $1"; tail -n 15 <<<"$salida" | sed 's/^/    /'; FALLOS=$(( FALLOS + 1 )); fi
}
dice() { local s; s=$("${@:2}" 2>&1); echo "$s"; grep -qF -- "$1" <<<"$s"; }
versiones() { bash "$HOME/.config/bash/nvim-versiones.sh" "$@"; }
# instalados  -> los plugins del disco son los de la lista del repositorio, ni más ni menos
instalados() {
  diff <(sed -nE 's/^ *"([^"]+)":.*"commit": "([0-9a-f]+)".*/\1 \2/p' "$REPO/config/nvim/lazy-lock.json" | sort) \
    <(for d in "$PLUGINS"/*/; do echo "$(basename "$d") $(git -C "$d" rev-parse HEAD)"; done | sort)
}
# Abre un archivo de Lua, espera a que carguen todos los plugins y enseña los errores que haya.
se_abre() {
  local s
  echo 'local uno = 1' > "$TMP/prueba.lua"
  s=$(timeout 60 nvim --headless "$TMP/prueba.lua" "+lua vim.api.nvim_exec_autocmds('User', { pattern = 'VeryLazy' })" \
    "+lua vim.defer_fn(function() io.stdout:write('\ncolores=' .. tostring(vim.g.colors_name) .. ' error=' .. vim.v.errmsg .. '\n'); vim.cmd('qa!') end, 4000)" 2>&1)
  echo "$s"
  grep -q 'colores=tokyonight.* error=$' <<<"$s" && ! grep -qE 'E[0-9]+:|stack traceback' <<<"$s"
}
# Como si :Lazy update hubiera cambiado un plugin. Este commit es el de tokyonight 4.8.0.
cambiar_uno() {
  sed -i -E 's/("tokyonight.nvim".*"commit": ")[0-9a-f]+/\12cd12582c98a3552032824ffa67fd44b4d81184a/' "$LISTA"
  timeout 100 nvim --headless "+Lazy! restore" +qa >/dev/null 2>&1
  [[ $(git -C "$PLUGINS/tokyonight.nvim" rev-parse HEAD) == 2cd12582c98a3552032824ffa67fd44b4d81184a ]]
}

# Un plugin que solo conoce LazyVim, en una versión antigua (nui.nvim 0.4.0): así se nota si al instalar
# se pone la última en lugar de la guardada.
sed -i -E 's/("nui.nvim".*"commit": ")[0-9a-f]+/\1f535005e6ad1016383f24e39559833759453564e/' "$REPO/config/nvim/lazy-lock.json"

nvim --version | head -n 1
bash "$REPO/instalar.sh" >/dev/null 2>&1 || { echo "instalar.sh terminó con error"; exit 1; }
timeout 300 nvim --headless "+Lazy! restore" +qa > "$TMP/restore.log" 2>&1 || { tail -n 15 "$TMP/restore.log"; exit 1; }
comprobar "se instalan las versiones guardadas" instalados
comprobar "Neovim se abre sin errores" se_abre
comprobar "y no cambia la lista" cmp "$LISTA" "$REPO/config/nvim/lazy-lock.json"
comprobar "nvim-versiones dice que todo está igual" dice "Todos los plugins están en la versión guardada" versiones
comprobar "cambia un plugin de versión" cambiar_uno
comprobar "nvim-versiones dice cuál" dice "En otra versión que la guardada: tokyonight.nvim" versiones
comprobar "volver pone la versión guardada" versiones volver
comprobar "en el disco también" instalados
comprobar "cambia otra vez" cambiar_uno
comprobar "guardar la pone en el repositorio" versiones guardar
comprobar "y pasa a ser la guardada" instalados
if (( FALLOS )); then echo "Han fallado $FALLOS."; exit 1; fi
echo "Todo bien."
