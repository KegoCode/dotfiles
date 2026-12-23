#!/bin/sh
# karch: avisa cuando queda poca batería: al 20 % y, con urgencia, al 10 %.
# Un aviso por nivel, que sustituye al anterior. Sin batería (VM), termina.
base=${KARCH_ENERGIA:-/sys/class/power_supply}
avisado=0
id=0

avisar() { id=$(notify-send -p -r "$id" "$@"); }

while :; do
    bateria=
    for b in "$base"/BAT*; do [ -r "$b/capacity" ] && bateria=$b && break; done
    [ -n "$bateria" ] || exit 0

    carga=$(cat "$bateria/capacity")
    if [ "$(cat "$bateria/status")" != Discharging ]; then
        [ "$avisado" -eq 0 ] || avisar -t 5000 "Cargador conectado" "Batería al $carga %"
        avisado=0
    elif [ "$carga" -le 10 ]; then
        [ "$avisado" -ge 2 ] || avisar -u critical "Batería al $carga %" "Conecta el cargador ya: el portátil se apagará pronto."
        avisado=2
    elif [ "$carga" -le 20 ]; then
        [ "$avisado" -ge 1 ] || avisar "Batería al $carga %" "Conecta el cargador cuando puedas."
        avisado=1
    fi
    sleep "${1:-60}"
done
