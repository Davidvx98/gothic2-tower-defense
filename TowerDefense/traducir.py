"""Traduce GOTHIC.DAT (textos compilados en espanol sin tildes) a cada idioma de idiomas/xx.json.

Uso:  python traducir.py             comprueba todos los idiomas que haya
      python traducir.py xx          comprueba solo ese
idiomas/claves.json es la lista de textos en espanol; xx.json, {texto en espanol: traduccion}.
"""
import json
import re
import struct
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent
CARPETA = RAIZ / "idiomas"
# codigo: (nombre en Steam, pagina de codigos). El chino no cabe en una: se hace una propia con sus caracteres.
IDIOMAS = {"es": ("spanish", "cp1252"), "en": ("english", "cp1252"), "de": ("german", "cp1252"), "fr": ("french", "cp1252"),
           "it": ("italian", "cp1252"), "pl": ("polish", "cp1250"), "cs": ("czech", "cp1250"), "hu": ("hungarian", "cp1250"),
           "ro": ("romanian", "cp1250"), "ru": ("russian", "cp1251"), "uk": ("ukrainian", "cp1251"), "zh": ("schinese", "propia")}
CLASES = ("paladin", "mercenario", "pirata", "templario", "mago de fuego", "mago de agua", "mago de hielo", "nigromante")
RANGOS = ("recluta", "veterano", "elite")
# La ficha del personaje: el talento de arco, y los que en este mod no existen, en blanco
ARCO = {"es": "Arco", "en": "Bow", "de": "Bogen", "fr": "Arc", "it": "Arco", "pl": "Łuk", "cs": "Luk", "hu": "Íj", "ro": "Arc", "ru": "Лук", "uk": "Лук", "zh": "弓"}
SIN_USO = ("Abrir cerraduras", "Sigilo", "Acrobacias", "Hurtar", "Forjar", "Crear runas", "Alquimia", "Destripar animales",
           "Leer idioma extranjero", "Habilidades voluntad de la espiral")
MAX_OPCION = 92         # letras que caben en una linea de dialogo


class Dat:
    """La tabla de simbolos de un .DAT de Daedalus; al reescribirla solo cambian los textos."""

    def __init__(s, b):
        n, = struct.unpack_from("<I", b, 1)
        i = 5 + 4 * n
        s.cabecera, s.simbolos = b[:i], []
        for _ in range(n):
            ini = i
            con_nombre, = struct.unpack_from("<I", b, i)
            i = b.index(b"\n", i + 4) + 1 if con_nombre else i + 4
            bits, = struct.unpack_from("<I", b, i + 4)
            cuantos, tipo, marcas = bits & 0xFFF, bits >> 12 & 15, bits >> 16 & 63
            i += 28
            a, textos = i, []
            if not marcas & 4:          # los miembros de una clase no llevan contenido
                if tipo == 3:
                    for _ in range(cuantos):
                        f = b.index(b"\n", i)
                        textos.append(b[i:f])
                        i = f + 1
                else:
                    i += 4 * cuantos if tipo in (1, 2) else 4 if tipo in (4, 5, 6, 7) else 0
            s.simbolos.append((b[ini:a], textos, b[i if textos else a:i + 4]))
            i += 4
        s.final = b[i:]
        assert len(s.final) == 4 + struct.unpack_from("<I", s.final)[0], "No es un .DAT de Daedalus"

    def traducido(s, cambios):
        """cambios: {bytes: bytes}. Devuelve (nuevo .DAT, los que se han usado)."""
        usados, partes = set(), [s.cabecera]
        for antes, textos, despues in s.simbolos:
            partes.append(antes)
            for t in textos:
                if t in cambios:
                    usados.add(t)
                partes += [cambios.get(t, t), b"\n"]
            partes.append(despues)
        return b"".join(partes + [s.final]), usados


def codificador(codigo, textos):
    """Funcion texto -> bytes del idioma, y los caracteres de cada codigo de 128 a 255 para hacer su letra."""
    pagina = IDIOMAS[codigo][1]
    if pagina != "propia":
        return lambda t: t.encode(pagina), {c: bytes([c]).decode(pagina, "ignore") for c in range(128, 256)}
    raros = sorted({c for t in textos for c in t if ord(c) > 126})
    assert len(raros) <= 127, f"{codigo}: {len(raros)} caracteres distintos y solo caben 127"
    tabla = {c: 128 + i for i, c in enumerate(raros)}
    return lambda t: bytes(tabla.get(c, ord(c) if ord(c) < 127 else None) for c in t), {n: c for c, n in tabla.items()}


def cargar(codigo):
    """{texto del .DAT: traduccion} de un idioma, con los contratos ya compuestos."""
    claves = json.loads((CARPETA / "claves.json").read_text("utf-8"))
    dic = json.loads((CARPETA / f"{codigo}.json").read_text("utf-8"))
    if codigo == "es":                  # solo lleva lo que cambia: tildes y enes
        dic = {**{k["es"]: k["es"] for k in claves}, **dic}
    faltan = [k["es"] for k in claves if not dic.get(k["es"])]
    assert not faltan, f"{codigo}: faltan {len(faltan)}: {faltan[:6]}"
    sobran = set(dic) - {k["es"] for k in claves}
    assert not sobran, f"{codigo}: sobran {sorted(sobran)[:6]}"
    for k in claves:
        a, b = k["es"], dic[k["es"]]
        assert "\n" not in b and '"' not in b, f"{codigo}: comillas o salto de linea en {b!r}"
        if a.startswith("_"):           # solo van al .ini del launcher
            continue
        assert a.startswith(" ") == b.startswith(" ") and a.endswith(" ") == b.endswith(" "), f"{codigo}: espacios al principio o al final de {b!r}"
        assert re.findall(r"\d+", a) == re.findall(r"\d+", b), f"{codigo}: cambian los numeros de {b!r}"
        assert len(b) <= max(MAX_OPCION if len(a) > 40 else 0, len(a) * 1.7 + 8), f"{codigo}: demasiado largo {b!r}"
    dic["Arco"] = ARCO[codigo]
    dic |= {t: "" for t in SIN_USO}
    for c in CLASES:
        clase = dic["Mago de " + c[8:] if c.startswith("mago de") else c.capitalize()]
        for r in RANGOS:
            rango = dic[r.capitalize()]
            dic[f"Contrato: {c} {r}"] = f"{dic['Contrato']}: {clase} ({rango[0].lower() + rango[1:]})"
    return dic


def traducir(dat, codigo):
    """(bytes del GOTHIC.DAT en ese idioma, caracteres de los codigos altos)."""
    dic = cargar(codigo)
    poner, letras = codificador(codigo, dic.values())
    cambios = {k.encode("cp1252"): poner(v) for k, v in dic.items()}
    nuevo, usados = dat.traducido(cambios)
    faltan = set(cambios) - usados - {k.encode("cp1252") for k in ("Contrato", "_titulo", "_descripcion")}
    assert not faltan, f"No estan en GOTHIC.DAT: {sorted(faltan)[:8]}"
    return nuevo, letras


def traducir_menu(dat, codigo):
    """bytes del MENU.DAT en ese idioma. menu.json: {texto en espanol: {idioma: texto}}, sacado de las versiones oficiales; el
    chino lleva los menus en ingles, que sus 127 caracteres ya estan gastados. Lo que falta se queda como esta."""
    pagina = IDIOMAS[codigo][1]
    menu, de = json.loads((CARPETA / "menu.json").read_text("utf-8")), codigo if pagina != "propia" else "en"
    cambios = {k.encode("cp1252"): v[de].encode("ascii" if pagina == "propia" else pagina) for k, v in menu.items() if de in v}
    nuevo, usados = dat.traducido(cambios)
    faltan = set(cambios) - usados
    assert not faltan, f"No estan en MENU.DAT: {sorted(faltan)[:8]}"
    return nuevo


if __name__ == "__main__":
    for c in sys.argv[1:] or [c for c in IDIOMAS if (CARPETA / f"{c}.json").exists()]:
        d = cargar(c)
        codificador(c, d.values())[0]("".join(d.values()))
        raros = {x for t in d.values() for x in t if ord(x) > 126}
        print(f"{c}: bien, {len(d)} textos, {len(raros)} caracteres fuera del ingles")
