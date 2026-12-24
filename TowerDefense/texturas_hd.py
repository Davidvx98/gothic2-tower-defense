"""Amplia hasta 2048 px las texturas que salen en el mod (texturas_hd.json y las TD_ del suelo) con Real-ESRGAN.

Uso:  python texturas_hd.py <realesrgan-ncnn-vulkan.exe> [carpeta de trabajo]
Escribe _work/Data/Textures/hd/*-C.TEX; empaquetar.py las mete en TowerDefense_HD.mod. Si se corta, sigue por donde iba.
El modelo pequeno va bien con el aire pintado de Gothic y cabe en una grafica integrada; los grandes, no.
Real-ESRGAN (BSD-3) esta en https://github.com/xinntao/Real-ESRGAN/releases; necesita Pillow.
"""
import io
import json
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageStat

import texturas

HD = texturas.RAIZ / "_work/Data/Textures/hd"
MAXIMO, AUMENTO, MARGEN = 2048, 4, 32       # el margen, que es la propia textura repetida, evita juntas donde se repite
TIPO = {10: (b"DXT1", 8), 11: (b"DXT3", 16), 12: (b"DXT3", 16)}


def leer(b):
    """Imagen RGBA y formato de una textura compilada (ZTEX)."""
    fmt, w, h = struct.unpack_from("<3I", b, 8)
    cc, bloque = TIPO[fmt]
    n = ((w + 3) // 4) * ((h + 3) // 4) * bloque
    dds = b"DDS " + struct.pack("<7I44x", 124, 0x81007, h, w, n, 0, 1) + struct.pack("<2I4s5I", 32, 4, cc, 0, 0, 0, 0, 0)
    return Image.open(io.BytesIO(dds + struct.pack("<4I4x", 0x1000, 0, 0, 0) + b[-n:])).convert("RGBA"), fmt


def escribir(im, fmt):
    cc, bloque = TIPO[fmt]
    im = im if bloque == 16 or im.getextrema()[3][0] < 255 else im.convert("RGB")
    niveles, x = [], im
    while min(x.size) >= 4:
        s = io.BytesIO()
        x.save(s, "DDS", pixel_format=cc.decode())
        niveles.append(s.getvalue()[128:128 + (x.width // 4) * (x.height // 4) * bloque])
        x = x.resize((x.width // 2, x.height // 2), Image.Resampling.BOX)
    m = [round(c) for c in ImageStat.Stat(im.convert("RGB")).mean]
    return struct.pack("<4s7I", b"ZTEX", 0, fmt, *im.size, len(niveles), *im.size) + bytes((m[2], m[1], m[0], 255)) + b"".join(reversed(niveles))


def con_margen(im):
    w, h = im.size
    x = Image.new(im.mode, (w + 2 * MARGEN, h + 2 * MARGEN))
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            x.paste(im, (MARGEN + i * w, MARGEN + j * h))
    return x


if __name__ == "__main__":
    exe = Path(sys.argv[1]).resolve()
    obra = Path(sys.argv[2] if len(sys.argv) > 2 else tempfile.mkdtemp())
    (obra / "a").mkdir(parents=True, exist_ok=True), (obra / "b").mkdir(exist_ok=True), HD.mkdir(parents=True, exist_ok=True)
    originales = {n: texturas.del_vdf(f"{n}-C.TEX") for n in json.loads((texturas.RAIZ / "texturas_hd.json").read_text())}
    originales |= {f.name[:-6]: f.read_bytes() for f in texturas.SALIDA.glob("TD_*-C.TEX")}
    faltan = {n: b for n, b in originales.items() if not (HD / f"{n}-C.TEX").exists()}
    for n, b in faltan.items():
        if not (obra / "b" / f"{n}.png").exists():
            con_margen(leer(b)[0].convert("RGB")).save(obra / "a" / f"{n}.png")
    if any((obra / "a").iterdir()):
        subprocess.run([str(exe), "-i", str(obra / "a"), "-o", str(obra / "b"), "-n", "realesr-animevideov3", "-s", str(AUMENTO), "-t", "128"], check=True, cwd=exe.parent)
    for n, b in faltan.items():
        im, fmt = leer(b)
        g = Image.open(obra / "b" / f"{n}.png").convert("RGB")
        m = MARGEN * AUMENTO
        g = g.crop((m, m, g.width - m, g.height - m))
        assert g.size == (im.width * AUMENTO, im.height * AUMENTO), n
        k = min(1, MAXIMO / max(g.size))
        g = g.resize((round(g.width * k), round(g.height * k)), Image.Resampling.LANCZOS)
        g.putalpha(im.getchannel("A").resize(g.size, Image.Resampling.BICUBIC))
        dato = escribir(g, fmt)
        ida, _ = leer(dato)         # se relee, y en pequeno tiene que ser la de antes
        dif = max(abs(p - q) for p, q in zip(ImageStat.Stat(ida.convert("RGB")).mean, ImageStat.Stat(im.convert("RGB")).mean))
        assert ida.size == g.size and dif < 12, (n, dif)
        (HD / f"{n}-C.TEX").write_bytes(dato)
    pesos = [f.stat().st_size for f in HD.glob("*-C.TEX")]
    print(f"OK: {len(pesos)} texturas, {sum(pesos) / 1e6:.0f} MB")
