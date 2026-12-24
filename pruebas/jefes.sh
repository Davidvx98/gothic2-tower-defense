cd "$(dirname "$0")"; g=${1:-g2_edificios}; B=$(cygpath -w "$(command -v bash)")
python -I montar.py $g >/dev/null; python -I jefes.py $g; python -I oculto.py b "$B" comp.sh $g < /dev/null | tail -2
VEL=4 SILENCIO=60 python -I oculto.py b "$(cygpath -w "$(command -v python)")" -I rapido.py "$(cygpath -w "$PWD/$g")" jefes.log 75 -game:99_TowerDefense.ini -nomenu -zlog:9,s < /dev/null > jefes.sal 2>&1
grep -aoE 'MIDE [^"]*|AUTO FIN[^"]*' jefes.log | awk '!v[$0]++'
