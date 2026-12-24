# bash jugar_auto.sh <copia> <log> <segundos> <velocidad>
cd "$(dirname "$0")"; VEL=$4 SILENCIO=60 python -I rapido.py "$(cygpath -w "$PWD/$1")" $2.log $3 -game:99_TowerDefense.ini -nomenu -zlog:1,s > $2.sal 2>&1
grep -v transparentes $2.sal; python -I - $2 <<'P'
import re,sys
s=open(sys.argv[1]+'.sal').read(); m=re.search(r'transparentes por segundo:(.*)',s)
v=[int(x.split(':')[1]) for x in m[1].split()] if m else [0]; print('transparentes: maximo',max(v))
r=[]
for l in open(sys.argv[1]+'.log',encoding='utf-8',errors='replace'):
    k=re.search(r'^\[([\d.]+)\].*?AUTO (.*?)"',l)
    if k and (not r or r[-1][1]!=k[2]): r.append((k[1],k[2]))
    if re.search(r'Fatal|Fault|alphapoly',l): print('ERROR',l[:160])
open(sys.argv[1]+'.txt','w').write('\n'.join(f'{a:>7} {b}' for a,b in r))
print('\n'.join(f'{a:>7} {b}' for a,b in r if not b.startswith('COMPRA ') or 'OLEADA' in b)[-3800:])
P
