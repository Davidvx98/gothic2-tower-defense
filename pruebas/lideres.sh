cd "$(dirname "$0")"; B=$(cygpath -w "$(command -v bash)"); [ "$1" = nocomp ] || python -I oculto.py l "$B" comp.sh g2_lider < /dev/null | tail -1
VEL=${VEL:-4} SILENCIO=60 python -I oculto.py l "$(cygpath -w "$(command -v python)")" -I rapido.py "$(cygpath -w "$PWD/g2_lider")" lideres.log ${SEG:-90} -game:99_TowerDefense.ini -nomenu -zlog:9,s < /dev/null > lideres.sal 2>&1
grep -aoE 'MIDE [^"]*' lideres.log | awk '!v[$0]++ {printf "%-26s %7d en %2d s  %2d seg. con golpe  por s %6.0f\n", $2" "$3" "$4" "$5, $8, $6, $7, $8/($6?$6:1)}'
