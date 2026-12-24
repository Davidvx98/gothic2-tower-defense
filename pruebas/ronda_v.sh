# como ronda.sh, pero en ventana normal, con la tarjeta grafica
cd "$(dirname "$0")"; python -I montar.py $1 >/dev/null; python -I auto.py $1 $3 $4 || exit 1
python -I oculto.py r "$(cygpath -w "$(command -v bash)")" comp.sh $1 < /dev/null | tail -1
bash jugar_auto.sh $1 $2 ${LIM:-800} ${5:-5} < /dev/null > /dev/null 2>&1
echo "== $2 $3 faccion $4 (ventana) cierres $(grep -ac UNHANDLED $2.log) sin grafica $(grep -ac NODIRECTDRAWHW $2.log)"; tail -1 $2.txt | cut -c1-150
