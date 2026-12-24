# python -I hilos.py <trozo de la ruta de la copia> <segundos> [perfil]: CPU de cada hilo, afinidad, y en que funciones esta el hilo principal
import ctypes as C,subprocess,sys,time,struct,re,collections
from ctypes import wintypes as W
k=C.WinDLL('kernel32'); n=C.WinDLL('ntdll')
pid=int(subprocess.run(['powershell','-NoProfile','-Command','(Get-Process Gothic2 | ? { $_.Path -like "**%s*" }).Id'%sys.argv[1]],capture_output=True,text=True).stdout)
seg=float(sys.argv[2]); k.OpenProcess.restype=W.HANDLE; k.OpenThread.restype=W.HANDLE; h=W.HANDLE(k.OpenProcess(0x1F0FFF,False,pid))
a,b=C.c_size_t(),C.c_size_t(); k.GetProcessAffinityMask(h,C.byref(a),C.byref(b)); print('afinidad del proceso',hex(a.value),'del sistema',hex(b.value))
class TE(C.Structure): _fields_=[('s',W.DWORD),('u',W.DWORD),('t',W.DWORD),('o',W.DWORD),('b',W.LONG),('d',W.LONG),('f',W.DWORD)]
def hilos():
    k.CreateToolhelp32Snapshot.restype=W.HANDLE; s=W.HANDLE(k.CreateToolhelp32Snapshot(4,0)); t=TE(); t.s=C.sizeof(t); r=[]; ok=k.Thread32First(s,C.byref(t))
    while ok:
        if t.o==pid: r.append(t.t)
        ok=k.Thread32Next(s,C.byref(t))
    k.CloseHandle(s); return r
def cpu(th):
    f=[C.c_uint64() for _ in range(4)]; return (f[2].value+f[3].value)/1e7 if k.GetThreadTimes(th,*map(C.byref,f)) else 0
T={i:W.HANDLE(k.OpenThread(0x1FFFFF,False,i)) for i in hilos()}
# modulos de 32 bits
P=C.WinDLL('psapi'); m=(W.HMODULE*1024)(); q=W.DWORD(); P.EnumProcessModulesEx(h,m,C.sizeof(m),C.byref(q),1); M=[]
class MI(C.Structure): _fields_=[('b',C.c_void_p),('s',W.DWORD),('e',C.c_void_p)]
for x in m[:q.value//C.sizeof(W.HMODULE)]:
    nm=C.create_unicode_buffer(260); P.GetModuleBaseNameW(h,W.HMODULE(x),nm,260); i=MI(); P.GetModuleInformation(h,W.HMODULE(x),C.byref(i),C.sizeof(i)); M.append((i.b,i.b+i.s,nm.value))
def modulo(e): return next((c for a,b,c in M if a<=e<b),'?')
def inicio(th):
    v=C.c_size_t(); n.NtQueryInformationThread(th,9,C.byref(v),C.sizeof(v),None); return modulo(v.value)
c0={i:cpu(t) for i,t in T.items()}; t0=time.time()
if len(sys.argv)>3:
    b=open('g2/system/Gothic2.exe','rb').read(); pe=struct.unpack_from('<I',b,0x3c)[0]; ns=struct.unpack_from('<H',b,pe+6)[0]; opt=struct.unpack_from('<H',b,pe+20)[0]
    secs=[struct.unpack_from('<8sIIII',b,pe+24+opt+40*i) for i in range(ns)]; F={}
    for x in re.finditer(rb'\?[\w?$]+@[\w@$?]*',b):
        i=x.start()-1; nom=x.group()
        if b[i]!=len(nom): nom=nom[:b[i]]
        if len(nom)<4: continue
        off,seg_=struct.unpack_from('<IH',b,i-6)
        if seg_==1 and off<secs[0][1]: F[0x401000+off]=nom.decode()
    K=sorted(F); import bisect
    time.sleep(.3); pr=max(T,key=lambda i:cpu(T[i])); cu=collections.Counter(); cl=collections.Counter(); mo=collections.Counter(); N=0
    while time.time()-t0<seg:
        ctx=(C.c_uint32*179)(); ctx[0]=0x10003; k.Wow64SuspendThread(T[pr])
        if k.Wow64GetThreadContext(T[pr],ctx):
            e,sp=ctx[46],ctx[49]; mm=modulo(e); mo[mm]+=1; N+=1; pila=C.create_string_buffer(4096); k.ReadProcessMemory(h,C.c_void_p(sp),pila,4096,None)
            vistas=set(); d=e
            if 0x5f0000<=e<0x620000: cl['EIP '+hex(e&~0x3f)]+=1
            if 0x401000<=e<0x82d000: cu[F[K[bisect.bisect_right(K,e)-1]].split('@@')[0]]+=1
            for v in struct.unpack('<1024I',pila.raw):
                if 0x401005<=v<0x82d000 and (b[v-0x400000-5]==0xE8 or b[v-0x400000-6]==0xFF or b[v-0x400000-3]==0xFF or b[v-0x400000-2]==0xFF): vistas.add(F[K[bisect.bisect_right(K,v)-1]].split('@@')[0])
            for x in vistas: cl[x]+=1
        k.ResumeThread(T[pr]); time.sleep(.003)
    print('muestras',N); print('modulos',[(a,f'{100*c/N:.0f}%') for a,c in mo.most_common(8)])
    print('donde esta (Gothic2.exe):'); [print(f'   {100*c/N:5.1f}%  {a}') for a,c in cu.most_common(22)]
    print('dentro de (pila):'); [print(f'   {100*c/N:5.1f}%  {a}') for a,c in cl.most_common(60) if not a.startswith('EIP')]; print('EIP',[(a[4:],f'{100*c/N:.1f}') for a,c in cl.most_common(400) if a.startswith('EIP')][:14])
else: time.sleep(seg)
d=time.time()-t0; r=sorted(((cpu(t)-c0[i])/d*100,i) for i,t in T.items())[::-1]
print(f'hilos {len(T)}; nucleos ocupados en total {sum(x for x,_ in r)/100:.2f}')
for x,i in r[:10]:
    if x>.3: print(f'   {x:5.1f}% de un nucleo  nace en {inicio(T[i])}')
