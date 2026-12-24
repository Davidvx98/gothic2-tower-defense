"""Mini zSpy: abre una ventana oculta "[zSpy]", lanza Gothic2.exe y guarda sus mensajes.

python -I compilar.py <carpeta del juego> <log> <segundos> [args extra del juego...]
Termina al agotar el tiempo o si el juego se cierra; solo mata el proceso que ha lanzado.
"""
import atexit
import ctypes as C
import os
import struct
import subprocess
import sys
import time
import zlib
from ctypes import wintypes as W

juego, log, segundos, extra = sys.argv[1], open(sys.argv[2], "w", encoding="utf-8"), float(sys.argv[3]), sys.argv[4:]
u = C.WinDLL("user32", use_last_error=True)
LRESULT = C.c_ssize_t
WNDPROC = C.WINFUNCTYPE(LRESULT, W.HWND, W.UINT, W.WPARAM, W.LPARAM)


class CDS(C.Structure):
    _fields_ = [("dwData", C.c_size_t), ("cbData", W.DWORD), ("lpData", C.c_void_p)]


class WC(C.Structure):
    _fields_ = [("style", W.UINT), ("proc", WNDPROC), ("a", C.c_int), ("b", C.c_int), ("inst", W.HINSTANCE),
                ("icon", W.HANDLE), ("cur", W.HANDLE), ("bg", W.HANDLE), ("menu", W.LPCWSTR), ("name", W.LPCWSTR)]


u.DefWindowProcW.argtypes = [W.HWND, W.UINT, W.WPARAM, W.LPARAM]
u.DefWindowProcW.restype = LRESULT
u.CreateWindowExW.argtypes = [W.DWORD, W.LPCWSTR, W.LPCWSTR, W.DWORD] + [C.c_int] * 4 + [W.HWND, W.HANDLE, W.HINSTANCE, C.c_void_p]
u.CreateWindowExW.restype = W.HWND
n, ultimo = 0, time.time() + 20   # 20 s de margen hasta el primer mensaje


def recibir(h, msg, wp, lp):
    global n, ultimo
    if msg == 0x4A:
        d = C.cast(lp, C.POINTER(CDS)).contents
        log.write(C.string_at(d.lpData, d.cbData).split(b"\0")[0].decode("cp1252", "replace").rstrip("\r\n") + "\n")
        n += 1
        ultimo = time.time()
        if not CAP and any(x in C.string_at(d.lpData, d.cbData) for x in (b"Fatal", b"Opening menu-items")):
            globals()["fin"] = time.time() + 1       # ya ha compilado, o no puede
        return 1
    return u.DefWindowProcW(h, msg, wp, lp)


proc = WNDPROC(recibir)
wc = WC(proc=proc, name="miniSpy")
assert u.RegisterClassW(C.byref(wc))
CAP = [float(x) for x in os.environ.get("CAP", "").split()]   # segundos en los que capturar


def captura(ruta):
    """PNG de la ventana visible mas grande del proceso lanzado (PrintWindow: nada de lo que haya encima)."""
    g = C.WinDLL("gdi32")
    for f, r in ((u.GetDC, W.HANDLE), (g.CreateCompatibleDC, W.HANDLE), (g.CreateCompatibleBitmap, W.HANDLE), (g.SelectObject, W.HANDLE)):
        f.restype = r
    ok = []

    @C.WINFUNCTYPE(W.BOOL, W.HWND, W.LPARAM)
    def ver(h, _):
        pid = W.DWORD()
        u.GetWindowThreadProcessId(W.HWND(h), C.byref(pid))
        if pid.value == p.pid and u.IsWindowVisible(W.HWND(h)):
            r = W.RECT()
            u.GetClientRect(W.HWND(h), C.byref(r))
            ok.append((r.right * r.bottom, h, r.right, r.bottom))
        return True
    u.EnumWindows(ver, 0)
    if not ok or max(ok)[0] == 0:
        return print("sin ventana que capturar")
    _, h, w, a = max(ok)
    dc = W.HANDLE(u.GetDC(W.HWND(h)))
    mem = W.HANDLE(g.CreateCompatibleDC(dc))
    bmp = W.HANDLE(g.CreateCompatibleBitmap(dc, w, a))
    g.SelectObject(mem, bmp)
    u.PrintWindow(W.HWND(h), mem, 3)
    cab = struct.pack("<IiiHHIIiiII", 40, w, -a, 1, 32, 0, 0, 0, 0, 0, 0)
    pix = C.create_string_buffer(w * a * 4)
    g.GetDIBits(mem, bmp, 0, a, pix, cab, 0)
    b = bytearray(pix.raw)
    b[0::4], b[2::4] = b[2::4], b[0::4]
    b[3::4] = b"\xff" * (w * a)
    filas = b"".join(b"\0" + bytes(b[i * w * 4:(i + 1) * w * 4]) for i in range(a))
    ch = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    open(ruta, "wb").write(b"\x89PNG\r\n\x1a\n" + ch(b"IHDR", struct.pack(">IIBBBBB", w, a, 8, 6, 0, 0, 0)) + ch(b"IDAT", zlib.compress(filas, 1)) + ch(b"IEND", b""))
    print("captura", ruta, w, a)


turno = os.path.join(os.path.dirname(os.path.abspath(__file__)), os.environ.get("TURNO", "turno.lock"))
espera = time.time()
while True:
    try:
        os.close(os.open(turno, os.O_CREAT | os.O_EXCL))
        break
    except FileExistsError:
        if time.time() - os.path.getmtime(turno) > 900:   # restos de una prueba interrumpida
            os.remove(turno)
        assert time.time() - espera < 1500, "Otra prueba lleva 5 minutos ocupando el juego"
        time.sleep(1)
atexit.register(lambda: os.path.exists(turno) and os.remove(turno))
SINLOG = "SINLOG" in os.environ
assert SINLOG or u.CreateWindowExW(0, "miniSpy", "[zSpy]", 0, 0, 0, 10, 10, None, None, None, None)
ini = time.time()
ultimo = ini + 20
p = subprocess.Popen([juego + r"\system\Gothic2.exe", *extra], cwd=juego + r"\system", creationflags=4)     # parado
# El juego no se abre dos veces porque da a un cerrojo un nombre fijo, "Lock_%s": a cada uno, el suyo
C.WinDLL("kernel32").WriteProcessMemory(W.HANDLE(int(p._handle)), C.c_void_p(0x89DD50), b"L%04d%%s\0" % (p.pid % 10000), 8, None)
C.WinDLL("ntdll").NtResumeProcess(W.HANDLE(int(p._handle)))
fin, m = time.time() + segundos, W.MSG()
while time.time() < (fin if SINLOG or CAP else min(fin, ultimo + 15)) and p.poll() is None:
    while u.PeekMessageW(C.byref(m), None, 0, 0, 1):
        u.DispatchMessageW(C.byref(m))
    if CAP and time.time() - ini > CAP[0]:
        captura(f"{sys.argv[2]}.{CAP.pop(0):g}.png")
    u.MsgWaitForMultipleObjects(0, None, False, 5, 0x04FF | 0x40)
estado = p.poll()
if estado is None:
    p.kill()
log.close()
print(f"{n} mensajes; el juego", "seguia abierto y lo he cerrado" if estado is None else f"se cerro solo (codigo {estado})")
