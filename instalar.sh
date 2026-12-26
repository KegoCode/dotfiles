#!/usr/bin/env bash
# ============================================================
#  Pone estos dotfiles en tu carpeta personal.
#
#  Cada archivo de config/ queda enlazado en la misma ruta de
#  ~/.config, y ~/.bashrc carga config/bash/terminal.bash.
#  Lo que hubiera antes se guarda en ~/.local/state/dotfiles.
#  Se puede ejecutar las veces que haga falta.
# ============================================================
# shellcheck disable=SC2034  # APARTADO y GUARDADO también se leen por su nombre, en dentro_de
set -Eeuo pipefail

ayuda() {
  cat <<'EOF'
Uso: ./instalar.sh [opciones]

  (sin opciones)   Enlaza la configuración. Antes guarda una copia de lo que haya
  --ver            Muestra qué haría, sin cambiar nada. Vale con las demás opciones
  --paquetes       Instala también los programas de paquetes.txt y paquetes-aur.txt
  --deshacer       Quita los dotfiles y deja todo como estaba
  --ayuda          Muestra esta ayuda
EOF
}

REPO=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)
ESTADO=$HOME/.local/state/dotfiles
REGISTRO=$ESTADO/registro             # Lo que ha puesto este script, para poder quitarlo
FECHA=$(date +%Y-%m-%d_%H-%M-%S)

# Se copian en vez de enlazarse, porque los programas los reescriben por su cuenta:
# btop al cerrarse, nwg-look al cambiar el tema, el sistema al elegir con qué programa se abre un
# archivo, LazyVim al enseñar sus novedades y Neovim al actualizar los plugins. Con un enlace, el repositorio tendría siempre
# cambios sin commit.
COPIAS=(btop/btop.conf gtk-3.0/settings.ini gtk-4.0/settings.ini mimeapps.list nvim/lazy-lock.json nvim/lazyvim.json)

# Si ya existen, se apartan enteras: Neovim carga todos los archivos de su carpeta y
# mezclaría los de otra configuración con estos.
ENTERAS=(nvim)

# Bloque que se añade a ~/.bashrc.
INICIO='# >>> dotfiles >>>'
FIN='# <<< dotfiles <<<'
BLOQUE="$INICIO
# Lo añade instalar.sh. Prompt, alias y herramientas de la terminal.
if [[ -r ~/.config/bash/terminal.bash ]]; then . ~/.config/bash/terminal.bash; fi
$FIN"

# El instalador de karch añade esas mismas líneas dentro de ~/.bashrc: se sustituyen por el bloque.
KARCH_INICIO='# --- karch: herramientas de la terminal ---'
KARCH_FIN='escribe:  primer-arranque"'

declare -A TIPO=() DATO=() GUARDADO=() CARPETA=() APARTADO=()
VER=0 PAQUETES=0 DESHACER=0
CAMBIOS=0 IGUALES=0

# --- Utilidades ---------------------------------------------
decir() { printf '%s\n' "$*"; }
aviso() { printf 'Aviso: %s\n' "$*" >&2; }
morir() { printf 'Error: %s\n' "$*" >&2; exit 1; }
hacer() { if (( ! VER )); then "$@"; fi; }          # Con --ver no ejecuta nada
suma()  { local s; s=$(sha256sum < "$1"); printf '%s\n' "${s%% *}"; }
lista() { sed 's/#.*//; s/[[:space:]]//g; /^$/d' "$1"; }

# anotar tipo ruta [dato]  -> se anota antes de actuar: si algo se corta, --deshacer sabe qué revisar.
anotar() {
  case $1 in
    guardado) GUARDADO[$2]=1 ;;
    devuelto) unset "GUARDADO[$2]" ;;
    carpeta)  CARPETA[$2]=1 ;;
    quitado)  unset "TIPO[$2]" "DATO[$2]" ;;
    *)        TIPO[$2]=$1 DATO[$2]=${3:-} ;;
  esac
  if (( ! VER )); then
    mkdir -p "$ESTADO"
    printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}" >> "$REGISTRO"
  fi
}

leer_registro() {
  local tipo ruta dato
  [[ -f $REGISTRO ]] || return 0
  while IFS=$'\t' read -r tipo ruta dato; do
    case $tipo in
      guardado) GUARDADO[$ruta]=1 ;;
      devuelto) unset "GUARDADO[$ruta]" ;;
      carpeta)  CARPETA[$ruta]=1 ;;
      quitado)  unset "TIPO[$ruta]" "DATO[$ruta]" ;;
      *)        TIPO[$ruta]=$tipo DATO[$ruta]=$dato ;;
    esac
  done < "$REGISTRO"
}

# dentro_de ruta MAPA  -> la ruta, o alguna carpeta que la contiene, está en ese mapa.
dentro_de() {
  local ruta=$1
  local -n mapa=$2
  while :; do
    if [[ -n ${mapa[$ruta]:-} ]]; then return 0; fi
    if [[ $ruta != */* ]]; then return 1; fi
    ruta=${ruta%/*}
  done
}

# hay ruta  -> existe en la carpeta personal, aunque sea un enlace roto, y no se ha apartado ya.
hay() {
  if dentro_de "$1" APARTADO; then return 1; fi
  [[ -e $HOME/$1 || -L $HOME/$1 ]]
}

# mover_a carpeta ruta  -> aparta ~/ruta en esa carpeta, conservando la ruta.
mover_a() {
  local destino=$1/$2
  hacer mkdir -p "${destino%/*}"
  hacer mv -- "$HOME/$2" "$destino"
  APARTADO[$2]=1
}

# guardar ruta  -> lo que había antes de la primera instalación va a original/, y es lo que
# devuelve --deshacer. Lo que aparezca después en el mismo sitio, a reemplazado/<fecha>/.
guardar() {
  local ruta=$1 copia=$ESTADO/original
  if [[ -n ${TIPO[$ruta]:-} || -e $copia/$ruta || -L $copia/$ruta ]] || dentro_de "${ruta%/*}" GUARDADO; then
    copia=$ESTADO/reemplazado/$FECHA
  else
    anotar guardado "$ruta"
  fi
  decir "  guardar   ~/$ruta  ->  ${copia/#"$HOME"/\~}/$ruta"
  mover_a "$copia" "$ruta"
}

# --- Instalar -----------------------------------------------
# crear_carpeta ruta  -> con las que la contienen. Un enlace a otra carpeta se guarda y se
# sustituye: si no, se escribiría dentro de esa otra carpeta. ~/.config sí puede ser un enlace.
crear_carpeta() {
  local ruta=$1
  if [[ $ruta == */* ]]; then crear_carpeta "${ruta%/*}"; fi
  if hay "$ruta"; then
    if [[ -d $HOME/$ruta && ( ! -L $HOME/$ruta || $ruta == .config ) ]]; then return 0; fi
    guardar "$ruta"
  fi
  if (( VER )) || [[ ! -d $HOME/$ruta ]]; then
    if [[ -z ${CARPETA[$ruta]:-} ]]; then anotar carpeta "$ruta"; fi
    hacer mkdir "$HOME/$ruta"
  fi
}

enlazar() {
  local ruta=.config/$1 origen=$REPO/config/$1 actual
  crear_carpeta "${ruta%/*}"
  if hay "$ruta"; then
    actual=
    if [[ -L $HOME/$ruta ]]; then actual=$(readlink "$HOME/$ruta"); fi
    if [[ $actual == "$origen" ]]; then
      if [[ ${DATO[$ruta]:-} != "$origen" ]]; then anotar enlace "$ruta" "$origen"; fi
      IGUALES=$(( IGUALES + 1 ))
      return 0
    elif [[ -n $actual && ${TIPO[$ruta]:-} == enlace && $actual == "${DATO[$ruta]}" ]]; then
      hacer rm -- "$HOME/$ruta"       # Enlace nuestro: has movido el repositorio de carpeta
    else
      guardar "$ruta"
    fi
  fi
  decir "  enlazar   ~/$ruta"
  anotar enlace "$ruta" "$origen"
  hacer ln -s -- "$origen" "$HOME/$ruta"
  CAMBIOS=$(( CAMBIOS + 1 ))
}

copiar() {
  local ruta=.config/$1 origen=$REPO/config/$1 nueva actual
  nueva=$(suma "$origen")
  crear_carpeta "${ruta%/*}"
  if hay "$ruta"; then
    if [[ ${TIPO[$ruta]:-} == copia && -f $HOME/$ruta && ! -L $HOME/$ruta ]]; then
      actual=$(suma "$HOME/$ruta")
      if [[ $actual == "$nueva" || $actual != "${DATO[$ruta]}" ]]; then
        if [[ $actual != "$nueva" && $nueva != "${DATO[$ruta]}" ]]; then
          decir "  conservar ~/$ruta: ha cambiado desde que se copió. Para usar el del repositorio, bórralo y repite."
        elif [[ $actual == "$nueva" && $nueva != "${DATO[$ruta]}" ]]; then
          anotar copia "$ruta" "$nueva"     # Lo has llevado tú al repositorio: vuelve a ser una copia sin cambios
        fi
        IGUALES=$(( IGUALES + 1 ))
        return 0
      fi
      hacer rm -- "$HOME/$ruta"       # Nadie lo ha tocado: se actualiza
    elif [[ ${TIPO[$ruta]:-} == enlace && -L $HOME/$ruta && $(readlink "$HOME/$ruta") == "${DATO[$ruta]}" ]]; then
      hacer rm -- "$HOME/$ruta"       # Enlace nuestro: antes se enlazaba y ahora se copia
    else
      guardar "$ruta"
    fi
  fi
  decir "  copiar    ~/$ruta"
  anotar copia "$ruta" "$nueva"
  hacer cp -- "$origen" "$HOME/$ruta"
  CAMBIOS=$(( CAMBIOS + 1 ))
  if [[ $1 == nvim/lazy-lock.json && -d $HOME/.local/share/nvim/lazy ]]; then
    decir "            Son otras versiones de los plugins de Neovim. Para ponerlas:  nvim-versiones volver"
  fi
}

# Archivos que puso una versión anterior y que ya no están en el repositorio.
retirar_sobrantes() {
  local ruta
  for ruta in "${!TIPO[@]}"; do
    if [[ ${TIPO[$ruta]} != bloque && ! -e $REPO/config/${ruta#.config/} ]]; then
      quitar "$ruta"
      if [[ -n ${GUARDADO[$ruta]:-} ]]; then devolver "$ruta"; fi
      CAMBIOS=$(( CAMBIOS + 1 ))
    fi
  done
}

# sin_bloque archivo inicio fin última  -> el archivo sin las líneas que van de "inicio" a "última",
# que es la primera línea igual a ese texto a partir de la que contiene "fin".
sin_bloque() {
  awk -v inicio="$2" -v fin="$3" -v ultima="$4" '
    !dentro && $0 == inicio { dentro = 1 }
    !dentro { print }
    dentro && index($0, fin) { cerca = 1 }
    dentro && cerca && $0 == ultima { dentro = cerca = 0 }
  ' "$1"
}

# escribir_bashrc  -> sustituye ~/.bashrc por lo que llega por la entrada, de una vez.
escribir_bashrc() {
  local tmp
  tmp=$(mktemp "$HOME/.bashrc.XXXXXX")
  cat > "$tmp"
  if [[ -f $HOME/.bashrc ]]; then chmod --reference="$HOME/.bashrc" "$tmp"; else chmod 644 "$tmp"; fi
  mv -- "$tmp" "$HOME/.bashrc"
}

poner_bloque() {
  local f=$HOME/.bashrc copia=$ESTADO/original texto=
  if [[ -f $f ]]; then
    if grep -qxF -- "$INICIO" "$f"; then IGUALES=$(( IGUALES + 1 )); return 0; fi
    if grep -qxF -- "$KARCH_INICIO" "$f"; then
      if ! grep -qF -- "$KARCH_FIN" "$f"; then
        aviso "Tu ~/.bashrc tiene un bloque de karch que no reconozco. No lo cambio: quítalo y repite."
        return 0
      fi
      decir "  sustituir el bloque de karch de ~/.bashrc por ~/.config/bash/terminal.bash"
    fi
    texto=$(sin_bloque "$f" "$KARCH_INICIO" "$KARCH_FIN" "fi")
    if [[ -n $texto ]]; then texto+=$'\n\n'; fi
  elif [[ -e $f ]]; then
    aviso "Tu ~/.bashrc no es un archivo. No lo cambio."
    return 0
  fi
  decir "  añadir    ~/.bashrc: cargar ~/.config/bash/terminal.bash"
  CAMBIOS=$(( CAMBIOS + 1 ))
  if (( VER )); then return 0; fi

  if [[ -n ${TIPO[.bashrc]:-} ]]; then copia=$ESTADO/reemplazado/$FECHA; fi
  mkdir -p "$copia"
  if [[ -e $f || -L $f ]]; then cp -a -- "$f" "$copia/.bashrc"; fi
  # La suma sirve para saber, al deshacer, si has cambiado el archivo. Solo cuenta la primera vez.
  if [[ -z ${TIPO[.bashrc]:-} ]]; then anotar bloque .bashrc "$(printf '%s%s\n' "$texto" "$BLOQUE" | sha256sum | cut -d' ' -f1)"; fi
  printf '%s%s\n' "$texto" "$BLOQUE" | escribir_bashrc
}

instalar() {
  local rel c
  decir "Dotfiles de $REPO en $HOME"
  retirar_sobrantes
  for c in "${ENTERAS[@]}"; do
    # Si ya hay algo nuestro dentro, es de una instalación anterior.
    if hay ".config/$c" && [[ " ${!TIPO[*]} " != *" .config/$c/"* ]]; then guardar ".config/$c"; fi
  done
  while IFS= read -r rel; do
    if [[ " ${COPIAS[*]} " == *" $rel "* ]]; then copiar "$rel"; else enlazar "$rel"; fi
  done < <(cd "$REPO/config" && find . -type f -printf '%P\n' | sort)
  poner_bloque

  if (( CAMBIOS == 0 )); then
    decir "Todo estaba ya en su sitio ($IGUALES archivos)."
  elif (( VER )); then
    decir "Se cambiarían $CAMBIOS archivos; $IGUALES ya están en su sitio."
  else
    decir "Listo: $CAMBIOS archivos nuevos o cambiados; $IGUALES ya estaban en su sitio."
    decir "Para verlo, cierra la sesión y vuelve a entrar. Para volver atrás:  ./instalar.sh --deshacer"
  fi
}

# --- Deshacer -----------------------------------------------
# quitar ruta  -> solo borra lo que sigue siendo nuestro.
quitar() {
  local ruta=$1 f=$HOME/$1
  if [[ ${TIPO[$ruta]} == enlace ]]; then
    if [[ -L $f && $(readlink "$f") == "${DATO[$ruta]}" ]]; then
      decir "  quitar    ~/$ruta"
      hacer rm -- "$f"
      APARTADO[$ruta]=1
    elif hay "$ruta" && [[ -z ${GUARDADO[$ruta]:-} ]]; then
      decir "  dejar     ~/$ruta: ya no es un enlace a este repositorio"
    fi
  elif [[ -f $f ]]; then
    if [[ $(suma "$f") == "${DATO[$ruta]}" ]]; then
      decir "  quitar    ~/$ruta"
      hacer rm -- "$f"
      APARTADO[$ruta]=1
    else
      decir "  quitar    ~/$ruta: ha cambiado, así que se guarda una copia"
      mover_a "$ESTADO/reemplazado/$FECHA" "$ruta"
    fi
  fi
  anotar quitado "$ruta"
}

# devolver ruta  -> pone en su sitio lo que había antes de instalar.
devolver() {
  local ruta=$1 original=$ESTADO/original/$1 destino=$HOME/$1
  if [[ -e $original || -L $original ]]; then
    # Con --ver no se puede saber: depende de lo que quede después de quitar lo demás.
    if (( ! VER )) && [[ -e $HOME/$ruta || -L $HOME/$ruta ]]; then
      decir "  guardar   ~/$ruta: tiene archivos que no son de este repositorio"
      mover_a "$ESTADO/reemplazado/$FECHA" "$ruta"
    fi
    decir "  devolver  ~/$ruta"
    hacer mkdir -p "${destino%/*}"
    hacer mv -- "$original" "$destino"
  fi
  anotar devuelto "$ruta"
}

quitar_bloque() {
  local f=$HOME/.bashrc original=$ESTADO/original/.bashrc
  if [[ ${TIPO[.bashrc]:-} != bloque ]]; then return 0; fi
  if [[ -f $f && $(suma "$f") == "${DATO[.bashrc]}" ]]; then
    if [[ -e $original || -L $original ]]; then
      decir "  devolver  ~/.bashrc"
      hacer mv -f -- "$original" "$f"
    else
      decir "  quitar    ~/.bashrc"
      hacer rm -- "$f"
    fi
  elif [[ -f $f ]] && grep -qxF -- "$INICIO" "$f" && grep -qxF -- "$FIN" "$f"; then
    decir "  quitar    el bloque de ~/.bashrc. Lo demás se queda, porque lo has cambiado después de instalar"
    if (( ! VER )); then
      sin_bloque "$f" "$INICIO" "$FIN" "$FIN" | escribir_bashrc
      if [[ -e $original || -L $original ]]; then
        mkdir -p "$ESTADO/reemplazado/$FECHA"
        mv -- "$original" "$ESTADO/reemplazado/$FECHA/.bashrc"
      fi
    fi
  fi
  anotar quitado .bashrc
}

deshacer() {
  local ruta
  if [[ ! -f $REGISTRO ]]; then decir "No hay nada que deshacer."; return 0; fi
  decir "Quitando los dotfiles de $HOME"
  quitar_bloque
  while IFS= read -r ruta; do
    if [[ -n $ruta ]]; then quitar "$ruta"; fi
  done < <(printf '%s\n' "${!TIPO[@]}" | sort)
  # De dentro afuera. Las que tengan algo más se quedan.
  while IFS= read -r ruta; do
    if [[ -n $ruta && -d $HOME/$ruta ]]; then hacer rmdir --ignore-fail-on-non-empty -- "$HOME/$ruta"; fi
  done < <(printf '%s\n' "${!CARPETA[@]}" | sort -r)
  while IFS= read -r ruta; do
    if [[ -n $ruta ]]; then devolver "$ruta"; fi
  done < <(printf '%s\n' "${!GUARDADO[@]}" | sort)

  if (( VER )); then return 0; fi
  rm -f -- "$REGISTRO"
  find "$ESTADO" -depth -type d -empty -delete
  decir "Listo: todo está como antes de instalar."
  if [[ -d $ESTADO ]]; then decir "Quedan copias de archivos que cambiaste en ${ESTADO/#"$HOME"/\~}."; fi
}

# --- Paquetes -----------------------------------------------
# faltan archivo  -> los paquetes de esa lista que no están instalados.
faltan() {
  local paquetes
  mapfile -t paquetes < <(lista "$1")
  pacman -T -- "${paquetes[@]}" || true
}

instalar_paquetes() {
  local paquetes ayudante=
  command -v pacman >/dev/null || morir "--paquetes necesita Arch Linux (pacman)."
  mapfile -t paquetes < <(faltan "$REPO/paquetes.txt")
  if (( ${#paquetes[@]} )); then
    decir "Paquetes que faltan: ${paquetes[*]}"
    # Con -yu, porque Arch no admite instalar paquetes nuevos sobre un sistema sin actualizar.
    hacer sudo pacman -Syu --needed -- "${paquetes[@]}"
  else
    decir "Los paquetes de paquetes.txt ya están instalados."
  fi

  mapfile -t paquetes < <(faltan "$REPO/paquetes-aur.txt")
  if (( ${#paquetes[@]} == 0 )); then return 0; fi
  if command -v paru >/dev/null; then ayudante=paru; elif command -v yay >/dev/null; then ayudante=yay; fi
  decir "Paquetes del AUR que faltan: ${paquetes[*]}"
  if [[ -n $ayudante ]]; then
    hacer "$ayudante" -S --needed -- "${paquetes[@]}"
  else
    aviso "Los del AUR necesitan paru o yay. Sin ellos, sus atajos no abren nada."
  fi
}

# Lo que haría que el escritorio no funcione del todo en un equipo distinto.
revisar_equipo() {
  local paquetes idioma
  if command -v pacman >/dev/null && (( ! PAQUETES )); then
    mapfile -t paquetes < <(faltan "$REPO/paquetes.txt")
    if (( ${#paquetes[@]} )); then
      aviso "Faltan ${#paquetes[@]} paquetes: ${paquetes[*]}"
      aviso "Para instalarlos:  ./instalar.sh --paquetes"
    fi
  fi
  idioma=$(sed -n 's/.*"locale": *"\([^"]*\)".*/\1/p' "$REPO/config/waybar/config.jsonc")
  if [[ -n $idioma ]] && command -v locale >/dev/null \
    && ! grep -qixF -- "${idioma/UTF-8/utf8}" <<<"$(locale -a 2>/dev/null)"; then
    aviso "Falta el idioma $idioma: sin él no sale el reloj de la barra. Mira \"En otro equipo\" en el README."
  fi
}

# --- Principal ----------------------------------------------
for opcion in "$@"; do
  case $opcion in
    --ver)         VER=1 ;;
    --paquetes)    PAQUETES=1 ;;
    --deshacer)    DESHACER=1 ;;
    --ayuda | -h | --help) ayuda; exit 0 ;;
    *)             ayuda >&2; morir "No conozco la opción \"$opcion\"." ;;
  esac
done
if (( DESHACER && PAQUETES )); then morir "--deshacer no quita paquetes: úsalo sin --paquetes."; fi
if (( EUID == 0 )); then morir "Ejecútalo con tu usuario, sin sudo: los dotfiles van en tu carpeta personal."; fi

leer_registro
if (( DESHACER )); then
  deshacer
else
  if (( PAQUETES )); then instalar_paquetes; fi
  instalar
  revisar_equipo
fi
if (( VER )); then decir "Solo era una prueba (--ver): no se ha cambiado nada."; fi
