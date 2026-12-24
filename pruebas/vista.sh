# bash vista.sh <copia> <log> <segundos> "<capturas>"
cd "$(dirname "$0")"; B=$(cygpath -w "$(command -v bash)"); python -I oculto.py $1 "$B" comp.sh $1 < /dev/null || exit 1
SINLOG=1 CAP="$4" python -I compilar.py "$(cygpath -w "$PWD/$1")" $2.log $3 -game:99_TowerDefense.ini -nomenu | tail -1
python - $2 $4 <<'P'
import sys
from PIL import Image
n=sys.argv[1]; s=sys.argv[2:]
for k in range(0,len(s),9):
    f=[Image.open(f'{n}.log.{x}.png').convert('RGB').resize((517,389)) for x in s[k:k+9]]
    h=Image.new('RGB',(517*3+4,391*((len(f)+2)//3)))
    for i,x in enumerate(f): h.paste(x,(519*(i%3),391*(i//3)))
    h.save(f'{n}_{k//9+1}.png'); print(f'{n}_{k//9+1}.png')
P
