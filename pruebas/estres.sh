# bash estres.sh <nombre> <oculto|visible> <zen>
cd "$(dirname "$0")"; g=g2_decorado; cp "$3" $g/_work/Data/Worlds/TowerDefense.zen
O=""; [ $2 = oculto ] && O="python -I oculto.py e $(cygpath -w "$(command -v python)" | sed 's/\\/\\\\/g') -I"; 
if [ $2 = oculto ]; then VEL=5 SILENCIO=60 python -I oculto.py e "$(cygpath -w "$(command -v python)")" -I rapido.py "$(cygpath -w "$PWD/$g")" es_$1.log 95 -game:99_TowerDefense.ini -nomenu -zlog:9,s < /dev/null > es_$1.sal 2>&1
else VEL=5 SILENCIO=60 python -I rapido.py "$(cygpath -w "$PWD/$g")" es_$1.log 95 -game:99_TowerDefense.ini -nomenu -zlog:9,s < /dev/null > es_$1.sal 2>&1; fi
echo "== $1: $(grep -aoE 'MIDE SALTOS [0-9]+|AUTO FIN' es_$1.log | tail -1) | cierres $(grep -ac 'UNHANDLED' es_$1.log) | sin grafica $(grep -ac NODIRECTDRAWHW es_$1.log)"
