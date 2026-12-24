"""python -I lista_tex.py <copia> <TowerDefense> <salida.json>: texturas que salen en el mod, sacadas de los modelos compilados del juego."""
import sys,struct,re,pathlib,json,collections
g,p=map(pathlib.Path,sys.argv[1:3]); DIR,ULT=0x80000000,0x40000000
idx={}
for v in sorted((g/'Data').glob('*.vdf')):
    if 'letra' in v.name or 'English' in v.name: continue
    f=open(v,'rb'); cab=f.read(296); n,nf,fecha,_,raiz,tam=struct.unpack_from('<6I',cab,272); f.seek(raiz); t=f.read(n*tam)
    for i in range(n):
        nom,a,l,tipo,_=struct.unpack_from('<64s4I',t,i*tam); nom=nom.split(b'\0')[0].decode('latin1').rstrip().upper()
        if not tipo&DIR and (nom not in idx or fecha>=idx[nom][3]): idx[nom]=(v,a,l,fecha)
def lee(n):
    v,a,l,_=idx[n]
    with open(v,'rb') as f: f.seek(a); return f.read(l)
C=g/'_work/Data/Scripts/Content'; T=p/'_work/Data/Scripts/Content/Story'
todo='\n'.join(re.sub(r'//[^\n]*','',f.read_bytes().decode('cp1252')) for f in T.glob('T*.d'))
items={}
for f in (C/'Items').rglob('*.d'):
    t=re.sub(r'/\*.*?\*/','',f.read_bytes().decode('cp1252'),flags=re.S)
    for m in re.finditer(r'(?ims)^\s*instance\s+(\w+)\s*\(C_Item\)\s*\{(.*?)\n\};?',t):
        items[m[1].upper()]=[x.upper() for x in re.findall(r'(?im)^\s*visual(?:_change)?\s*=\s*"([^"]+)"',m[2])]
usa=sorted({x.upper() for x in re.findall(r'\bIt(?:Mw|MW|Rw|Ar|AR)_\w+',todo,flags=re.I)}&set(items))
vis=collections.OrderedDict()
for i in usa:
    for v in items[i]: vis[v]=i
zen=(p/'_work/Data/Worlds/TowerDefense.zen').read_bytes().decode('latin1')
for v in set(re.findall(r'visual=string:([^\r\n]+)',zen)): vis[v.upper()]='mapa'
for v in ('ORC_BODYWARRIOR','ORC_BODYELITE','ORC_BODYSHAMAN','ORC_BODYUNDEADWARRIOR','ORC_HEADWARRIOR','ORC_HEADSHAMAN','ORC_HEADUNDEADWARRIOR','WAR_BODY','STO_BODY','WOL_BODY','SKE_BODY','DEM_BODY','ITMI_GOLD.3DS','ITWR_MAP_01.3DS','ITWR_SCROLL_01.3DS'): vis[v]='criatura'
tex=collections.defaultdict(set); sin=[]
for v,q in vis.items():
    b=v.rsplit('.',1)[0]; hay=False
    for e in ('.MRM','.MDM','.MDL','.MMB','.MSB','.MSH'):
        for n in (b+e,):
            if n in idx:
                hay=True
                for x in re.findall(rb'[A-Za-z0-9_ \-]{3,}\.[Tt][Gg][Aa]',lee(n)): x=x.decode().upper().strip(); base=lambda y: any(k in idx for k in (y[:-4]+'-C.TEX',)); x=next((y for y in (x,x[1:],x[2:]) if base(y)),x[2:] if x.startswith('PB') else x); tex[x].add(q+':'+v)
    if not hay: sin.append(v)
print(len(usa),'objetos',len(vis),'modelos; sin modelo:',sin)
mapa=re.findall(rb'[A-Za-z0-9_]{3,}\.[Tt][Gg][Aa]',(p/'_work/Data/Meshes/Level/TowerDefense.3ds').read_bytes())
res={}; tam=collections.Counter()
for n in sorted(tex):
    c=n[:-4]+'-C.TEX'; vs=[c] if c in idx else []
    # variantes de cuerpo: _V0_C0...
    if not vs or re.search(r'_V\d+(_C\d+)?$',n[:-4]): vs=sorted({k for k in idx if k.endswith('-C.TEX') and re.fullmatch(re.escape(re.sub(r'_V\d+(_C\d+)?$','',n[:-4]))+r'(_V\d+(_C\d+)?)?-C\.TEX',k)}) or vs
    for c in vs:
        b=lee(c)[:36]; _,fmt,w,h,mm=struct.unpack_from('<5I',b,4)[0:5] if False else struct.unpack_from('<IIIII',b,4); res[c]=(fmt,w,h,mm,sorted(tex[n])[:2]); tam[w,h]+=1
    if not vs: print('SIN TEXTURA',n,sorted(tex[n])[:2])
print(len(res),'texturas',tam.most_common()); print('del suelo',sorted({x.decode() for x in mapa}))
json.dump(res,open(sys.argv[3],'w'),indent=0)
