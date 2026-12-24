# bash abre.sh <copia> [argumentos del juego]: abre UNA partida para muchas pruebas; se le mandan ordenes con orden.sh y se cierra con "fin"
# Con banco.py puesto en la copia obedece ademas "banco N". La ventana va detras de todas y no se puede tocar.
cd "$(dirname "$0")"; rm -f pv.*; : > pv.txt; g=$1; shift; export ORDENES=pv.txt FPS=1 SILENCIO=5000
python -I rapido.py "$(cygpath -w "$PWD/$g")" pv.log 3000 -game:99_TowerDefense.ini -zlog:9,s "$@" > pv.sal 2>&1
