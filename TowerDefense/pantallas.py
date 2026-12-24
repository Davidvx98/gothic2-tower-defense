"""Pantallas completas: las de imagenes/ (menu, carga, victoria y derrota) y, de los creditos del juego, el barco y la musica.

Uso:  python pantallas.py [realesrgan-ncnn-vulkan.exe]
Necesita Pillow y ffmpeg. Con Real-ESRGAN (ver texturas_hd.py) amplia el barco, que en el video mide 640x360.
"""
import io
import struct
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

from PIL import Image, ImageChops, ImageStat

import texturas

RAIZ = texturas.RAIZ
VIDEO = texturas.JUEGO.parent / "_work/Data/Video/Credits_Extro.bik"
MUSICA = RAIZ / "_work/Data/Sound/SFX/TD_CREDITOS.wav"
TAMANO = 2048, 1024
# STARTSCREEN y LOADING son los nombres que busca el motor
PANTALLAS = {"TD_MENU": "STARTSCREEN", "TD_CARGA": "LOADING", "TD_VICTORIA": "TD_VICTORIA", "TD_DERROTA": "TD_DERROTA"}


def guardar(im, nombre):
    """DXT1 sin copias reducidas: siempre se ve a toda pantalla."""
    im = im.convert("RGB")
    s = io.BytesIO()
    im.resize(TAMANO, Image.Resampling.LANCZOS).save(s, "DDS", pixel_format="DXT1")
    w, h = TAMANO
    datos = s.getvalue()[128:128 + w * h // 2]
    m = [round(c) for c in ImageStat.Stat(im).mean]
    (texturas.SALIDA / f"{nombre}-C.TEX").write_bytes(struct.pack("<4s7I", b"ZTEX", 0, 10, w, h, 1, w, h) + bytes((m[2], m[1], m[0], 255)) + datos)
    print(nombre, im.size)


def barco(exe):
    """El video sin sus nombres: la mitad derecha, de antes de que salgan; la izquierda, de cuando ya se ve el barco entero."""
    with tempfile.TemporaryDirectory() as t:
        t = Path(t)
        for n, seg in ("vacio", 0), ("barco", 8):
            subprocess.run(["ffmpeg", "-v", "error", "-i", VIDEO, "-ss", str(seg), "-frames:v", "1", t / f"{n}.png"], check=True)
        a, b = (Image.open(t / f"{n}.png").convert("RGB") for n in ("barco", "vacio"))
        franja = Image.linear_gradient("L").rotate(90).resize((40, a.height))      # 0 a 255 de izquierda a derecha
        mascara = Image.new("L", a.size, 255)
        mascara.paste(0, (0, 0, 240, a.height))
        mascara.paste(franja, (240, 0))
        a.paste(b, (0, 0), mascara)
        if exe:
            a.save(t / "a.png")
            subprocess.run([Path(exe).resolve(), "-i", t / "a.png", "-o", t / "b.png", "-n", "realesr-animevideov3", "-s", "4"],
                           check=True, stderr=subprocess.DEVNULL, cwd=Path(exe).resolve().parent)
            a = Image.open(t / "b.png").convert("RGB")
        def oscuro(v):                      # de nada, en el 59 % del ancho (acabado el sol), a lo mas en el 85 %
            x = max(0, min(1, (v / 255 - 0.59) / 0.26))
            return 255 - 160 * x * x * (3 - 2 * x)
        sombra = Image.linear_gradient("L").rotate(90).point(oscuro)
        return ImageChops.multiply(a, sombra.resize(a.size).convert("RGB"))       # a la derecha van los nombres


def musica():
    dura = 49
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", VIDEO, "-vn", "-t", str(dura), "-af", f"afade=t=out:st={dura - 4}:d=4",
                    "-ac", "2", "-ar", "44100", "-c:a", "pcm_s16le", "-map_metadata", "-1", "-fflags", "+bitexact", MUSICA], check=True)
    with wave.open(str(MUSICA)) as w:
        assert w.getnframes() / w.getframerate() > dura - 1, "La musica de los creditos sale corta"
    print(MUSICA.name, dura, "s")


if __name__ == "__main__":
    for origen, nombre in PANTALLAS.items():
        guardar(Image.open(RAIZ / f"imagenes/{origen}.png"), nombre)
    guardar(barco(sys.argv[1] if len(sys.argv) > 1 else None), "TD_CREDITOS")
    musica()
