import sys
from PIL import Image
n,c=sys.argv[1],sys.argv[2].split(); h=Image.new('RGB',(1560,390*((len(c)+2)//3)))
for i,x in enumerate(c):
    try: h.paste(Image.open(f'{n}.log.{x}.png').convert('RGB').resize((517,388)),(520*(i%3),390*(i//3)))
    except Exception as e: print(x,e)
h.save('menus_ver.png')
