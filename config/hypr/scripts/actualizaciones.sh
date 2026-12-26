#!/bin/sh
# karch: actualizaciones pendientes. La barra lo ejecuta cada 5 minutos y enseña el número; sin
# ninguna, no se ve nada. Si llevas más de dos semanas sin actualizar, avisa una vez al día.
#   actualizaciones.sh          lo que lee la barra
#   actualizaciones.sh abrir    actualiza, en una terminal
DIAS_AVISO=14
registro=${KARCH_REGISTRO:-/var/log/pacman.log}
lista=${XDG_CACHE_HOME:-$HOME/.cache}/actualizaciones
avisado=$lista.avisado

abrir() {
    exec alacritty -T Actualizar -e bash -ic 'actualizar; pkill -RTMIN+8 -x waybar; read -rp "Pulsa Enter para cerrar. "'
}

# Lo que espera en los repositorios y en el AUR. Falla si no hay internet.
buscar() {
    nuevas=$(checkupdates --nocolor 2>/dev/null) || [ $? -eq 2 ] || return 1     # 2: no hay ninguna
    if command -v paru >/dev/null; then aur=$(timeout 60 paru -Qua --color never 2>/dev/null); fi
    printf '%s\n%s\n' "$nuevas" "$aur" | grep . > "$lista"
    return 0
}

# Días desde la última actualización completa o, si no hay ninguna, desde que se instaló el sistema.
dias_sin_actualizar() {
    ultima=$(awk -F'[][]' '
        NR == 1 { ultima = $2 }
        /\[PACMAN\] Running/ { empezada = 0 }
        /\[PACMAN\] starting full system upgrade/ { empezada = 1 }
        /\[ALPM\] transaction completed/ && empezada { ultima = $2 }
        END { print ultima }' "$registro")
    echo $(( ($(date +%s) - $(date -d "$ultima" +%s)) / 86400 ))
}

avisar() {
    sleep "${KARCH_ESPERA:-10}"      # Al entrar, las notificaciones aún no están listas
    r=$(notify-send -a karch -t 20000 -A default=Actualizar "Llevas $1 días sin actualizar" \
        "Actualizaciones pendientes: $2. Pulsa aquí para ponerte al día.")
    if [ "$r" = default ]; then abrir; fi
}

if [ "$1" = abrir ]; then abrir; fi
command -v checkupdates >/dev/null || exit 0
mkdir -p "${lista%/*}"
# Con dos pantallas hay dos barras: la segunda espera y aprovecha lo que encontró la primera.
exec 9> "$lista.bloqueo"
flock 9
# Pregunta cada 6 horas y, además, después de instalar o actualizar algo. Sin internet se queda con lo
# último que supo y lo vuelve a intentar a los 5 minutos.
if [ ! -e "$lista" ] || [ "$registro" -nt "$lista" ] || [ -n "$(find "$lista" -mmin +360)" ]; then buscar; fi

cuantas=$(grep -c . "$lista" 2>/dev/null)
if [ "${cuantas:-0}" -eq 0 ]; then exit 0; fi
dias=$(dias_sin_actualizar)
case $dias in
    0) cuando="hoy" ;;
    1) cuando="ayer" ;;
    *) cuando="hace $dias días" ;;
esac
clase=
if [ "$dias" -gt "$DIAS_AVISO" ]; then
    clase=atrasado
    if [ -z "$(find "$avisado" -mmin -1440 2>/dev/null)" ]; then
        touch "$avisado"
        avisar "$dias" "$cuantas" >/dev/null 2>&1 9>&- &
    fi
fi
printf '{"text": "󰚰  %s", "tooltip": "Actualizaciones pendientes: %s\\nÚltima vez: %s\\nClic para actualizar", "class": "%s"}\n' \
    "$cuantas" "$cuantas" "$cuando" "$clase"
