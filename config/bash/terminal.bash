# shellcheck shell=bash
# karch: herramientas de la terminal. instalar.sh hace que ~/.bashrc cargue este archivo.
# Solo configura los programas que estén instalados.
[[ $- == *i* ]] || return 0                       # Solo en terminales, no en scripts ni en scp

if command -v nvim >/dev/null; then
    export EDITOR=nvim VISUAL=nvim
    alias vi=nvim vim=nvim
fi
if command -v eza >/dev/null; then
    alias ls='eza --icons=auto --group-directories-first'
    alias ll='ls -l --git' la='ls -la --git' lt='ls --tree --level=2'
fi
if command -v bat >/dev/null; then
    export BAT_THEME=ansi                         # Los colores de la terminal. También en delta (Git)
    alias cat='bat --paging=never'                # Con colores; por una tubería, igual que siempre
fi
# Ctrl+R busca en el historial, Ctrl+T busca archivos y Alt+C entra en una carpeta.
if command -v fzf >/dev/null; then eval "$(fzf --bash)"; fi
# Prompt con la rama de Git. En las terminales de texto (Ctrl+Alt+F2) no hay iconos.
if command -v starship >/dev/null && [[ $TERM != linux ]]; then eval "$(starship init bash)"; fi
# "z parte-del-nombre" salta a una carpeta que ya hayas visitado.
if command -v zoxide >/dev/null; then eval "$(zoxide init bash)"; fi

# SDK de Android, si lo preparaste con primer-arranque: lo usan ./gradlew y el móvil virtual.
if [[ -z ${ANDROID_HOME:-} && -d ~/Android/Sdk ]]; then
    export ANDROID_HOME=~/Android/Sdk
    export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/emulator
fi

# Atajos
alias cls=clear                                   # Como en Windows
alias ..='cd ..' ...='cd ../..'
mkcd() { mkdir -p -- "$1" && cd -- "$1" || return; }   # Crea una carpeta y entra en ella
abrir() { (setsid xdg-open "${1:-.}" &>/dev/null &); }   # Con su programa; "abrir ." abre la carpeta
alias copiar=wl-copy pegar=wl-paste               # cat archivo | copiar
alias lg=lazygit gst='git status' gd='git diff' gl='git log --oneline --graph --decorate -20'
alias dcu='docker compose up -d' dcd='docker compose down' dps='docker ps'
alias actualizar='paru -Syu'                      # Sistema y AUR. En karch hace más: mira abajo
alias puertos='sudo ss -tulpn'                    # Qué programa ocupa cada puerto
alias nvim-versiones='bash ~/.config/bash/nvim-versiones.sh'   # Volver atrás si un plugin de Neovim falla

# Solo en karch: cambios de karch y de estos dotfiles, programas nuevos y sistema.
if [[ -e ~/karch/instalador/actualizar.sh ]]; then alias actualizar='bash ~/karch/instalador/actualizar.sh'; fi
# Copias de seguridad cifradas: "copias" dice cómo están y qué se puede hacer.
if [[ -e ~/karch/instalador/copias.sh ]]; then alias copias='bash ~/karch/instalador/copias.sh'; fi
# Snapshots: "volver" los enseña y devuelve el sistema a uno de ellos.
if [[ -e ~/karch/instalador/volver.sh ]]; then alias volver='bash ~/karch/instalador/volver.sh'; fi
# El asistente que termina de configurar el sistema.
if [[ -e ~/karch/instalador/primer-arranque.sh ]]; then
    alias primer-arranque='bash ~/karch/instalador/primer-arranque.sh'
    if [[ ! -e ~/.local/state/karch/primer-arranque ]]; then
        echo "Para terminar de configurar el sistema, escribe:  primer-arranque"
    fi
fi
