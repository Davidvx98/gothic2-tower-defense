# SUELTO=1: con otra copia, a la vez que otras rondas
# bash ronda.sh <copia> <log> <dificultad> <faccion> [velocidad] ; K="CONST=valor ..."  -> partida entera y resumen por oleada
cd "$(dirname "$0")"; python -I montar.py $1 >/dev/null; python -I auto.py $1 $3 $4 || exit 1
B=$(cygpath -w "$(command -v bash)"); python -I oculto.py $1 "$B" comp.sh $1 < /dev/null | tail -1
python -I oculto.py $1 "$B" jugar_auto.sh $1 $2 ${LIM:-600} ${5:-5} < /dev/null > /dev/null 2>&1
echo "== $2 $3 faccion $4 K=$K"; grep -E 'transpar' $2.sal | sed 's/.*: //' | tr ' ' '\n' | cut -d: -f2 | sort -n | tail -1; grep ERROR $2.sal | head -2
grep -E "EMPIEZA|COMPRA OLEADA|FIN|DUELO|ORCO .* JUNTO" $2.txt; tail -1 $2.txt
