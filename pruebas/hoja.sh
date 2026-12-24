# bash hoja.sh <salida.png> <png>... : las junta en una hoja
cd "$(dirname "$0")"; python - "$@" <<'P'
import sys
from PIL import Image
f=[Image.open(x).convert('RGB') for x in sys.argv[2:]]; c=min(3,len(f)); w=1560//c-4; a=w*3//4
h=Image.new('RGB',(1560,(a+4)*((len(f)+c-1)//c)))
for i,x in enumerate(f): h.paste(x.resize((w,a)),((w+4)*(i%c),(a+4)*(i//c)))
h.save(sys.argv[1])
P
