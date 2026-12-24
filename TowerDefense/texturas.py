"""Copias aclaradas de las texturas del terreno: en nuestro mundo el motor solo les da entre un 30 y un 60 % de luz.

Uso:  python texturas.py     (lee las originales de la instalacion de Gothic 2, escribe _work/Data/Textures/_compiled/TD_*-C.TEX)
Necesita Pillow. mapa.py usa estas texturas con el prefijo TD_.
"""
import io
import os
import re
import struct
from pathlib import Path

from PIL import Image, ImageStat

RAIZ = Path(__file__).resolve().parent
JUEGO = Path(os.environ.get("GOTHIC2", "D:/SteamLibrary/steamapps/common/Gothic II")) / "Data"
SALIDA = RAIZ / "_work/Data/Textures/_compiled"
BRILLO = {"STEIN": 1.75, "WALLTRANS": 1.75, "MOUNTAIN": 1.5, "WALL_TEST": 1.45}     # el suelo, POR_DEFECTO
POR_DEFECTO = 1.6


def del_vdf(nombre):
    """La textura compilada, de Textures.vdf o su ampliacion."""
    for vdf in ("Textures.vdf", "Textures_Addon.vdf"):
        with open(JUEGO / vdf, "rb") as f:
            f.seek(272)
            n, _, _, _, raiz, tam = struct.unpack("<6I", f.read(24))
            f.seek(raiz)
            tabla = f.read(n * tam)
            for i in range(n):
                nom, pos, largo, tipo, _ = struct.unpack_from("<64s4I", tabla, i * tam)
                if nom.decode("latin1").rstrip() == nombre and not tipo & 0x80000000:
                    f.seek(pos)
                    return f.read(largo)
    raise FileNotFoundError(nombre)


def aclarar(base):
    b = del_vdf(f"{base}-C.TEX")
    fmt, w, h = struct.unpack_from("<3I", b, 8)
    assert fmt == 10, f"{base}: no es DXT1"
    n = w * h // 2
    dds = b"DDS " + struct.pack("<7I44x", 124, 0x81007, h, w, n, 0, 1) + struct.pack("<2I4s5I", 32, 4, b"DXT1", 0, 0, 0, 0, 0)
    im = Image.open(io.BytesIO(dds + struct.pack("<4I4x", 0x1000, 0, 0, 0) + b[-n:])).convert("RGB")   # el nivel grande va al final
    k = next((v for c, v in BRILLO.items() if c in base), POR_DEFECTO)
    im = im.point([round(255 * (1 - (1 - i / 255) ** k) * 0.35 + min(255, i * k) * 0.65) for i in range(256)] * 3)   # sin quemar los claros
    niveles, x = [], im
    while min(x.size) >= 4:
        s = io.BytesIO()
        x.save(s, "DDS", pixel_format="DXT1")
        niveles.append(s.getvalue()[128:128 + max(1, x.width // 4) * max(1, x.height // 4) * 8])
        x = x.resize((x.width // 2, x.height // 2), Image.Resampling.BOX)
    media = bytes(round(c) for c in ImageStat.Stat(im).mean)
    cab = struct.pack("<4s7I", b"ZTEX", 0, 10, w, h, len(niveles), w, h) + bytes((media[2], media[1], media[0], 255))
    (SALIDA / f"TD_{base}-C.TEX").write_bytes(cab + b"".join(reversed(niveles)))
    return tuple(media)


if __name__ == "__main__":
    SALIDA.mkdir(parents=True, exist_ok=True)
    usadas = sorted(set(re.findall(r'"TD_(N\w+)\.TGA"', (RAIZ / "mapa.py").read_text("utf-8"))))
    assert usadas, "mapa.py no usa ninguna textura TD_"
    for u in usadas:
        print("TD_" + u, "color medio", aclarar(u))
