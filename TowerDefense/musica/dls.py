"""Lee un .dls (nivel 1/2): instrumentos -> regiones (teclas, muestra, afinacion, bucle)."""
import struct
def trozos(b,i,f):
    while i+8<=f:
        t,n=b[i:i+4],struct.unpack_from('<I',b,i+4)[0]
        if t in(b'LIST',b'RIFF'): yield t+b[i+8:i+12],i+12,i+8+n
        else: yield t,i+8,i+8+n
        i+=8+n+(n&1)
def leer(ruta):
    b=open(ruta,'rb').read(); raiz=next(trozos(b,0,len(b))); T={}
    for t,i,f in trozos(b,raiz[1],raiz[2]): T.setdefault(t,(i,f))
    ondas={}
    base=T[b'LISTwvpl'][0]
    for t,i,f in trozos(b,*T[b'LISTwvpl']):
        w={'n':''}
        for t2,i2,f2 in trozos(b,i,f):
            if t2==b'fmt ': w['fmt']=struct.unpack_from('<HHIIHH',b,i2)
            if t2==b'data': w['pcm']=(i2,f2)
            if t2==b'wsmp': w['wsmp']=wsmp(b,i2)
            if t2==b'LISTINFO':
                for t3,i3,f3 in trozos(b,i2,f2):
                    if t3==b'INAM': w['n']=b[i3:f3].split(b'\0')[0].decode('latin1')
        ondas[i-12-base]=w
    pi,pf=T[b'ptbl']; cb,n=struct.unpack_from('<II',b,pi); cues=struct.unpack_from(f'<{n}I',b,pi+cb)
    orden=[ondas[c] for c in cues]
    ins=[]
    for t,i,f in trozos(b,*T[b'LISTlins']):
        d={'n':'','reg':[],'art':[]}
        for t2,i2,f2 in trozos(b,i,f):
            if t2==b'insh': d['nreg'],d['bank'],d['prog']=struct.unpack_from('<III',b,i2)
            if t2==b'LISTINFO':
                for t3,i3,f3 in trozos(b,i2,f2):
                    if t3==b'INAM': d['n']=b[i3:f3].split(b'\0')[0].decode('latin1')
            if t2 in(b'LISTlart',b'LISTlar2'):
                for t3,i3,f3 in trozos(b,i2,f2): d['art'].append(art(b,i3))
            if t2==b'LISTlrgn':
                for t3,i3,f3 in trozos(b,i2,f2):
                    r={'art':[]}
                    for t4,i4,f4 in trozos(b,i3,f3):
                        if t4==b'rgnh': r['kl'],r['kh'],r['vl'],r['vh'],r['op'],r['grp']=struct.unpack_from('<6H',b,i4)
                        if t4==b'wsmp': r['wsmp']=wsmp(b,i4)
                        if t4==b'wlnk': r['w']=orden[struct.unpack_from('<HHII',b,i4)[3]]
                        if t4 in(b'LISTlart',b'LISTlar2'):
                            for t5,i5,f5 in trozos(b,i4,f4): r['art'].append(art(b,i5))
                    d['reg'].append(r)
        ins.append(d)
    return b,ins
def wsmp(b,i):
    cb,nota,fina,gan,op,nl=struct.unpack_from('<IHhiII',b,i); L=[struct.unpack_from('<4I',b,i+cb+16*k) for k in range(nl)]
    return dict(nota=nota,fina=fina,gan=gan/655360,bucle=[(x[2],x[3]) for x in L])
def art(b,i):
    cb,n=struct.unpack_from('<II',b,i); return [struct.unpack_from('<HHHHi',b,i+cb+12*k) for k in range(n)]
if __name__=='__main__':
    import sys
    for r in sys.argv[1:]:
        try: b,ins=leer(r)
        except Exception as e: print(r.split('/')[-1],'ERROR',repr(e)); continue
        print('##',r.split('/')[-1],len(b)//1024,'KB')
        for d in ins:
            ws={x['w']['n'] for x in d['reg'] if 'w' in x}; f=next((x['w']['fmt'] for x in d['reg'] if 'w' in x),None)
            print('  ',d['prog'],d['n'],'| teclas',min(x['kl'] for x in d['reg']),'-',max(x['kh'] for x in d['reg']),'|',len(d['reg']),'reg |',len(ws),'muestras',f and (f[2],f[1],f[5]))
