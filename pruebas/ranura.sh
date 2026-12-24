cd "$(dirname "$0")"; g=${1:-g2_edificios}; B=$(cygpath -w "$(command -v bash)")
python -I montar.py $g >/dev/null; python -I ranura.py $g; python -I oculto.py b "$B" comp.sh $g < /dev/null | tail -2
VEL=3 SILENCIO=60 python -I oculto.py b "$(cygpath -w "$(command -v python)")" -I rapido.py "$(cygpath -w "$PWD/$g")" ranura.log 35 -game:99_TowerDefense.ini -nomenu -zlog:9,s < /dev/null > ranura.sal 2>&1
grep -aoE 'MIDE [^"]*|AUTO FIN[^"]*' ranura.log | awk '!v[$0]++'
