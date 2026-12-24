# python hoja4.py <log> seg... -> <log>.png con las capturas en dos columnas
import sys
from PIL import Image
f=[Image.open(f'{sys.argv[1]}.log.{s}.png').convert('RGB') for s in sys.argv[2:]]
h=Image.new('RGB',(1036,390*((len(f)+1)//2)))
for i,x in enumerate(f): h.paste(x.resize((517,389)),(518*(i%2),390*(i//2)))
h.save(sys.argv[1]+'.png')
