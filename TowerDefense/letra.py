"""Letra clara (Lato, licencia OFL) y piezas de las barras de vida, en el formato de Gothic 2.

Uso:  python letra.py     (escribe _work/Data/Textures/_compiled y los comprueba; necesita Pillow y Lato instalada)

Sustituye a las letras blancas originales, que usan los menus, los dialogos, el inventario y los avisos,
para los idiomas que no usan Windows-1252, empaquetar.py pide las suyas con fabricar(); y crea FONT_TD_BARRA: una "letra" cuyos caracteres son trozos de barra de 1, 2, 4, 8 y 16 segmentos.
"""
import json
import os
import struct
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SALIDA = Path(__file__).resolve().parent / "_work/Data/Textures/_compiled"
LATO = Path(os.environ["LOCALAPPDATA"]) / "Microsoft/Windows/Fonts"
CLARO, DORADO = (255, 252, 240), (255, 205, 90)
# nombre: archivo de Lato, tamano, alto de linea, color y ancho de la textura
LETRAS = {
    "FONT_DEFAULT": ("LatoWeb-Bold.ttf", 16, 20, CLARO, 512),      # el nombre de a quien enfocas
    "FONT_OLD_10_WHITE": ("LatoWeb-Bold.ttf", 16, 20, CLARO, 512),
    "FONT_OLD_10_WHITE_HI": ("LatoWeb-Bold.ttf", 16, 20, DORADO, 512),
    "FONT_OLD_20_WHITE": ("LatoWeb-Bold.ttf", 25, 32, CLARO, 1024),
    "FONT_OLD_20_WHITE_HI": ("LatoWeb-Bold.ttf", 25, 32, DORADO, 1024),
    "FONT_TD_TITULO": ("LatoWeb-Bold.ttf", 68, 84, DORADO, 1024),   # solo lleva las letras de TITULOS
}
TITULOS = "VICTORIA", "DERROTA", "TOWER DEFENSE"
UNIDAD, ALTO_BARRA = 8, 22          # px; la barra entera son 31 segmentos
# primera letra de cada color: lleno verde (lider), rojo (jefe orco) y vacio
BARRAS = {"A": (70, 165, 70), "G": (190, 40, 30), "M": (35, 30, 28)}


def archivos(nombre, imagen, alto, cajas):
    """{nombre de archivo: bytes}. cajas: {codigo: (x, y, ancho)}. Textura ARGB de 4 bits por canal y tabla .FNT."""
    w, h = imagen.size
    px = imagen.convert("RGBA").tobytes()
    datos = bytearray()
    for i in range(0, len(px), 4):
        r, g, b, a = (min(15, (c + 8) // 17) for c in px[i:i + 4])
        datos += struct.pack("<H", a << 12 | r << 8 | g << 4 | b)
    textura = struct.pack("<4s8I", b"ZTEX", 0, 6, w, h, 1, w, h, 0xFFFFFFFF) + bytes(datos)
    anchos, uv1, uv2 = bytearray(256), [0.0] * 512, [0.0] * 512
    for c, (x, y, ancho) in cajas.items():
        anchos[c] = ancho
        uv1[2 * c:2 * c + 2] = x / w, y / h
        uv2[2 * c:2 * c + 2] = (x + ancho) / w, (y + alto) / h
    fnt = f"1\n{nombre}.TGA\n".encode() + struct.pack("<2I", alto, 256) + bytes(anchos) + struct.pack("<1024f", *uv1, *uv2)
    return {f"{nombre}-C.TEX": textura, f"{nombre}.FNT": fnt}


def letra(nombre, ttf, tamano, alto, color, ancho_tex, mapa, raros=None):
    """mapa: {codigo: caracter}. raros: archivo de letra para los codigos altos, si no es Lato."""
    f = ImageFont.truetype(str(LATO / ttf), tamano)
    g = ImageFont.truetype(str(raros), tamano + 1) if raros else f
    sube, baja = f.getmetrics()
    base = (alto + sube - baja) // 2
    im = Image.new("RGBA", (ancho_tex, ancho_tex // 2))
    d = ImageDraw.Draw(im)
    x, y, cajas = 1, 1, {}
    for c, t in sorted(mapa.items()):
        fuente = g if c > 127 else f
        ancho = max(1, round(fuente.getlength(t)))       # el motor deja 1 px entre letras
        if x + ancho + 3 > ancho_tex:
            x, y = 1, y + alto + 2 + alto // 8          # las tildes de las mayusculas asoman por arriba
        assert y + alto < im.height, f"{nombre} no cabe"
        d.text((x, y + base), t, font=fuente, fill=color, anchor="ls", stroke_width=1, stroke_fill=(0, 0, 0))
        cajas[c] = x, y, ancho
        x += ancho + 4                                  # hueco: el borde de una no asoma en la siguiente
    assert all(cajas[c][2] > 2 for c, t in mapa.items() if t.isalpha()), nombre
    return archivos(nombre, im, alto, cajas)


def fabricar(altos, raros=None):
    """Los archivos de las letras de texto. altos: {codigo de 128 a 255: caracter}; por debajo, ASCII."""
    mapa = {c: chr(c) for c in range(32, 127)} | {c: t for c, t in altos.items() if t}
    dichos = [json.loads(f.read_text("utf-8")) for f in (Path(__file__).resolve().parent / "idiomas").glob("??.json")]
    grandes = set(" ".join([*TITULOS, *(d.get(t, "") for d in dichos for t in TITULOS)]))
    return {n: b for nombre, v in LETRAS.items() for n, b in
            letra(nombre, *v, {c: t for c, t in mapa.items() if nombre != "FONT_TD_TITULO" or t in grandes}, raros).items()}


def barra():
    im = Image.new("RGBA", (512, 256))
    d = ImageDraw.Draw(im)
    cajas, y = {}, 1
    for primera, (r, g, b) in BARRAS.items():
        x = 1
        for bit in range(5):
            ancho = (UNIDAD << bit) - 1                 # el hueco del final lo pone el motor, entre letras
            for j in range(ALTO_BARRA):                 # borde oscuro arriba y abajo y brillo en la mitad superior
                k = 0 if j in (0, 1, ALTO_BARRA - 2, ALTO_BARRA - 1) else 1.25 - 0.6 * j / ALTO_BARRA
                for i in range(1 << bit):
                    d.line((x + i * UNIDAD, y + j, x + i * UNIDAD + UNIDAD - 2, y + j),
                           fill=tuple(min(255, int(c * k)) for c in (r, g, b)) + (235,))
            cajas[ord(primera) + bit] = x, y, ancho
            x += ancho + 4
        y += ALTO_BARRA + 4
    return archivos("FONT_TD_BARRA", im, ALTO_BARRA, cajas)


if __name__ == "__main__":
    SALIDA.mkdir(parents=True, exist_ok=True)
    todos = fabricar({c: bytes([c]).decode("cp1252", "ignore") for c in range(128, 256)}) | barra()
    for n, b in todos.items():
        if n.endswith(".TEX"):
            assert len(b) == 36 + 2 * struct.unpack_from("<I", b, 12)[0] * struct.unpack_from("<I", b, 16)[0], n
        else:
            assert len(b) == b.index(b"\n", 2) + 1 + 8 + 256 + 4096, n
        (SALIDA / n).write_bytes(b)
    print("OK:", ", ".join(sorted(todos)))
