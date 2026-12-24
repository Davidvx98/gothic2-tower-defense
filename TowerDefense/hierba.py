"""Dibuja la mata de hierba del mapa (TD_MATA en mapa.py). La del juego son cuatro briznas negras.

Uso:  python hierba.py     (escribe TD_MATA-C.TEX en Textures/_compiled y, al doble, en Textures/hd)
"""
import random

from PIL import Image, ImageDraw

import texturas
import texturas_hd

ANCHO, ALTO, FINO = 1024, 512, 2        # se dibuja a FINO veces y se reduce: bordes limpios

if __name__ == "__main__":
    azar = random.Random(7)
    w, h = ANCHO * FINO, ALTO * FINO
    color, forma = Image.new("RGB", (w, h), (98, 112, 40)), Image.new("L", (w, h))      # el fondo, verde: si no, los bordes salen negros
    dc, df = ImageDraw.Draw(color), ImageDraw.Draw(forma)
    briznas = 210
    for i in range(briznas):
        x = w * (0.06 + 0.88 * azar.random())
        centro = 1 - abs(x / w - 0.5) * 1.5
        largo = h * azar.uniform(0.35, 0.97) * (0.45 + 0.55 * centro)
        cae, grueso = azar.gauss(0, 0.16) * w * largo / h + (x - w / 2) * 0.12, azar.uniform(9, 17) * FINO / 2
        r, g, b = azar.choice(((92, 118, 34), (120, 138, 46), (146, 156, 62), (150, 138, 66), (76, 100, 30)))
        luz = 0.62 + 0.45 * i / briznas         # las de detras, mas oscuras
        pasos = 14
        p = [(x + cae * (k / pasos) ** 2, h - largo * k / pasos * (1 - 0.12 * (k / pasos) ** 2)) for k in range(pasos + 1)]
        for k in range(pasos):
            (x0, y0), (x1, y1) = p[k], p[k + 1]
            a0, a1 = (grueso * (1 - (k + d) / pasos) ** 0.8 for d in (0, 1))
            t = luz * (0.55 + 0.6 * k / pasos)
            q = [(x0 - a0, y0 + 1), (x0 + a0, y0 + 1), (x1 + a1, y1), (x1 - a1, y1)]
            dc.polygon(q, fill=tuple(min(255, round(c * t)) for c in (r, g, b)))
            df.polygon(q, fill=255)
    im = color.resize((ANCHO, ALTO), Image.Resampling.LANCZOS)
    im.putalpha(forma.resize((ANCHO, ALTO), Image.Resampling.LANCZOS))
    texturas_hd.HD.mkdir(parents=True, exist_ok=True)
    (texturas_hd.HD / "TD_MATA-C.TEX").write_bytes(texturas_hd.escribir(im, 12))
    (texturas.SALIDA / "TD_MATA-C.TEX").write_bytes(texturas_hd.escribir(im.resize((ANCHO // 2, ALTO // 2), Image.Resampling.BOX), 12))
    vista = Image.new("RGBA", im.size, (90, 100, 40, 255))
    vista.alpha_composite(im)
    print("TD_MATA", im.size)
