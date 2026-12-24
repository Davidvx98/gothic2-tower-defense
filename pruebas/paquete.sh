# TD=... bash paquete.sh <idioma> [segundos de las capturas]: pone el paquete de Content/ en la copia limpia como hace el launcher y lo arranca
cd "$(dirname "$0")"; D=g2_paquete; l=$1; CAP="${2:-9 16}"
rm -f $D/Data/*.mod $D/system/99_TowerDefense.ini
python -I - "${TD:=$(cygpath -m "$PWD/../TowerDefense")}/Content/Data/ModVDF" $D/Data $l <<'P'
import sys,struct,pathlib
o,d=map(pathlib.Path,sys.argv[1:3])
for n in ('TowerDefense.mod','TowerDefense_HD.mod',f'TowerDefense_{sys.argv[3]}.mod'):
    b=bytearray((o/n).read_bytes()); struct.pack_into('<I',b,280,2005974902); (d/n).write_bytes(b)      # la fecha, como el launcher: que gane a todo
P
cp "${TD:=$(cygpath -m "$PWD/../TowerDefense")}/Content/System/TowerDefense_$l.ini" $D/system/99_TowerDefense.ini
u=$(echo $CAP | awk '{print $NF+2}')
SINLOG=1 CAP="$CAP" python -I rapido.py "$(cygpath -w "$PWD/$D")" pq_$l.log $u -game:99_TowerDefense.ini $NOMENU > pq_$l.sal 2>&1; grep -v transpar pq_$l.sal
