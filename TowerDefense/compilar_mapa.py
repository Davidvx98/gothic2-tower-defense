"""Mete en TowerDefense.zen la malla ya compilada por el motor (bloque MeshAndBsp).

Uso:  python compilar_mapa.py <carpeta de una copia de Gothic 2 con el mod dentro, sin compilar>
Sin ese bloque el juego compila el .3ds cada vez que carga el mapa, y con el renderizador GD3D11, que solo prepara la geometria
de los mapas compilados, se cierra. Hay que repetirlo cada vez que se ejecuta mapa.py. No toca la instalacion de Steam.
"""
import ctypes as C
import re
import struct
import subprocess
import sys
import time
from ctypes import wintypes as W
from pathlib import Path

RAIZ = Path(__file__).resolve().parent
ZEN = RAIZ / "_work/Data/Worlds/TowerDefense.zen"
# Direcciones de Gothic2.exe 2.6 (fix)
JUEGO, GUARDAR_MUNDO, BUCLE, LLAMADA_BUCLE = 0xAB0884, 0x77FA50, 0x5053E0, 0x425E35
COMPILADO, CON_VOBS = b"[MeshAndBsp % 0 0]\n", re.compile(rb"^\t*\[VobTree % 0 0\]", re.M)

k = C.WinDLL("kernel32", use_last_error=True)
k.VirtualAllocEx.restype = C.c_void_p
k.VirtualAllocEx.argtypes = [W.HANDLE, C.c_void_p, C.c_size_t, W.DWORD, W.DWORD]
k.WriteProcessMemory.argtypes = [W.HANDLE, C.c_void_p, C.c_char_p, C.c_size_t, C.c_void_p]
k.VirtualProtectEx.argtypes = [W.HANDLE, C.c_void_p, C.c_size_t, W.DWORD, C.POINTER(W.DWORD)]
k.ReadProcessMemory.argtypes = [W.HANDLE, C.c_void_p, C.c_void_p, C.c_size_t, C.c_void_p]


def guardar(copia, nombre, espera=60):
    """Arranca el juego y hace que su propio bucle guarde el mundo compilado. Solo cierra el proceso que ha lanzado."""
    ini = next((copia / "system").glob("*TowerDefense*.ini")).name
    p = subprocess.Popen([str(copia / "system/Gothic2.exe"), f"-game:{ini}", "-nomenu"], cwd=copia / "system", creationflags=4)
    h = W.HANDLE(int(p._handle))
    # Esta parado: se le cambia el nombre del cerrojo con el que no deja que haya otro Gothic abierto, y a correr
    k.WriteProcessMemory(h, 0x89DD50, b"L%04d%%s\0" % (p.pid % 10000), 8, None)
    C.WinDLL("ntdll").NtResumeProcess(h)

    def pon(a, b):
        assert k.WriteProcessMemory(h, a, b, len(b), None), C.get_last_error()

    def lee(a):
        v = C.c_uint32()
        return v.value if k.ReadProcessMemory(h, a, C.byref(v), 4, None) else 0
    try:
        time.sleep(12)                                  # que este ya jugando
        m = k.VirtualAllocEx(h, None, 4096, 0x3000, 0x40)
        texto = nombre.encode("ascii")
        pon(m + 0x201, b"\1" + texto + b"\0")           # el byte de delante cuenta las referencias
        pon(m + 0x100, struct.pack("<5I", 0, 0, m + 0x202, len(texto), len(texto)))     # zSTRING
        salto = lambda destino, desde: struct.pack("<i", destino - (desde + 4))
        c = m + 16
        b = bytearray(b"\x60\xa1" + struct.pack("<I", m) + b"\x83\xf8\x01\x75\x00" + b"\xc7\x05" + struct.pack("<II", m, 2))
        hueco = 10
        b += b"\x6a\x00\x6a\x00\x6a\x01\x68" + struct.pack("<I", m + 0x100)             # (nombre, modo 1: con la malla compilada, texto, 0)
        b += b"\x8b\x0d" + struct.pack("<I", JUEGO) + b"\x8b\x49\x08\xe8"
        b += salto(GUARDAR_MUNDO, c + len(b))
        b += b"\xc7\x05" + struct.pack("<II", m, 3)
        b[hueco] = len(b) - hueco - 1
        b += b"\x61\xe9"
        b += salto(BUCLE, c + len(b))
        pon(c, bytes(b))
        v = W.DWORD()
        k.VirtualProtectEx(h, LLAMADA_BUCLE, 5, 0x40, C.byref(v))
        pon(LLAMADA_BUCLE, b"\xe8" + salto(c, LLAMADA_BUCLE + 1))
        pon(m, struct.pack("<I", 1))
        fin = time.time() + espera
        while lee(m) != 3:
            assert p.poll() is None and time.time() < fin, f"El juego no ha guardado el mundo (paso {lee(m)})"
            time.sleep(0.2)
    finally:
        p.kill()
        p.wait()


if __name__ == "__main__":
    copia = Path(sys.argv[1]).resolve()
    assert "steamapps" not in str(copia).lower(), "Usa una copia, no la instalacion de Steam"
    antes = {f: f.stat().st_mtime for f in copia.rglob("TD_COMPILADO*")}
    guardar(copia, "TD_COMPILADO.ZEN")
    nuevos = [f for f in copia.rglob("TD_COMPILADO*") if f.stat().st_mtime != antes.get(f)]
    assert len(nuevos) == 1, f"No encuentro el mundo guardado: {nuevos}"
    b = nuevos[0].read_bytes()
    i = b.index(COMPILADO)
    j = CON_VOBS.search(b, i).start()
    malla = b[i:j]
    zen = ZEN.read_bytes()
    if COMPILADO in zen:                                # ya tenia una: fuera
        x = zen.index(b"\t" + COMPILADO)
        zen = zen[:x] + zen[CON_VOBS.search(zen, x).start():]
    x = CON_VOBS.search(zen).start()
    ZEN.write_bytes(zen[:x] + b"\t" + malla + zen[x:])
    nuevos[0].unlink()
    # y la mata de hierba (mapa.py), que el juego compila al verla por primera vez: en el paquete va ya compilada
    mata = Path("Meshes/_compiled/TD_MATA.MRM")
    (ZEN.parents[1] / mata.parent).mkdir(parents=True, exist_ok=True)
    (ZEN.parents[1] / mata).write_bytes((copia / "_work/Data" / mata).read_bytes())
    print(f"OK: {len(malla) / 1e6:.1f} MB de malla compilada; el .zen ocupa {ZEN.stat().st_size / 1e6:.1f} MB")
