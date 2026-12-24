"""Crea Content/ con el formato que pide el launcher de Steam Workshop de Gothic 2: un .mod comun y otro por idioma.

Uso:  python empaquetar.py
Necesita los .DAT en _work/Data/Scripts/_compiled (los genera Gothic2.exe -zreparse) y el mapa compilado (mapa.py y luego compilar_mapa.py).
"""
import shutil
import struct
import sys
import time
from pathlib import Path

sys.dont_write_bytecode = True

RAIZ = Path(__file__).resolve().parent
DATA = RAIZ / "_work" / "Data"
MOD = RAIZ / "Content" / "Data" / "ModVDF" / "TowerDefense.mod"
PARIENTES = {"spanish": ("latam",), "schinese": ("tchinese",)}     # otros idiomas de Steam a los que les vale el mismo
CABECERA, ENTRADA = 296, 80
DIR, ULTIMA = 0x80000000, 0x40000000
ARCHIVOS = ["Scripts/_compiled/GOTHIC.DAT", "Scripts/_compiled/MENU.DAT",
            "Scripts/_compiled/MUSIC.DAT", "Scripts/_compiled/SFX.DAT",
            "Worlds/TowerDefense.zen", "Meshes/_compiled/TD_MATA.MRM"]
HD = "Textures/hd"                # las hace texturas_hd.py; sustituyen a las del juego con el mismo nombre
LETRA = "Textures/_compiled"      # la hace letra.py; empaquetada sustituye a la del juego
SONIDO = "Sound/SFX"              # los hace musica/partitura.py


def crear_vdf(destino, archivos):
    """archivos: {ruta dentro del vdf: bytes}. Escribe un volumen PSVDSC_V2.00."""
    arbol = {}
    for ruta, datos in archivos.items():
        *dirs, nombre = ruta.upper().split("/")
        nodo = arbol
        for d in dirs:
            nodo = nodo.setdefault(d, {})
        nodo[nombre] = datos
    # reparte las entradas por carpetas: cada carpeta es un bloque seguido que cierra la marca ULTIMA
    bloques, entradas = [arbol], []
    primera = {id(arbol): 0}
    libre = len(arbol)
    for bloque in bloques:
        for nodo in bloque.values():
            if isinstance(nodo, dict):
                primera[id(nodo)] = libre
                libre += len(nodo)
                bloques.append(nodo)
    pos, cuerpo = CABECERA + libre * ENTRADA, []
    for bloque in bloques:
        for i, (nombre, nodo) in enumerate(bloque.items(), 1):
            fin = ULTIMA if i == len(bloque) else 0
            if isinstance(nodo, dict):
                campos = primera[id(nodo)], 0, DIR | fin, 0
            else:
                campos = pos, len(nodo), fin, 0x20
                cuerpo.append(nodo)
                pos += len(nodo)
            entradas.append(struct.pack("<64s4I", nombre.encode("ascii").ljust(64), *campos))
    t = time.localtime()
    fecha = (t.tm_year - 1980) << 25 | t.tm_mon << 21 | t.tm_mday << 16 | t.tm_hour << 11 | t.tm_min << 5 | t.tm_sec // 2
    cab = b"Tower Defense".ljust(256, b"\x1a") + b"PSVDSC_V2.00\n\r\n\r"
    cab += struct.pack("<6I", len(entradas), len(cuerpo), fecha, sum(map(len, cuerpo)), CABECERA, ENTRADA)
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_bytes(cab + b"".join(entradas) + b"".join(cuerpo))


def leer_vdf(ruta):
    b = ruta.read_bytes()
    n, nf, _, _, raiz, tam = struct.unpack_from("<6I", b, 272)
    def bloque(i, pre=""):
        while True:
            nombre, a, largo, tipo, _ = struct.unpack_from("<64s4I", b, raiz + i * tam)
            nombre = pre + nombre.decode().rstrip()
            if tipo & DIR:
                yield from bloque(a, nombre + "/")
            else:
                yield nombre, b[a:a + largo]
            if tipo & ULTIMA:
                return
            i += 1
    archivos = dict(bloque(0))
    assert len(archivos) == nf
    return archivos


def ini(codigo, mods):
    """El .ini de un idioma: el de System/ con los .mod que le tocan. El launcher ignora los que el .ini no nombra."""
    base = (RAIZ / "System" / "TowerDefense.ini").read_text("ascii")
    assert base.count("VDF=TowerDefense.mod\n") == 1
    return base.replace("VDF=TowerDefense.mod\n", "VDF=" + " ".join(mods) + "\n")


if __name__ == "__main__":
    import letra
    import pantallas
    import parchear
    import traducir

    mundo = (DATA / ARCHIVOS[4]).read_bytes()
    assert b"[MeshAndBsp % 0 0]" in mundo, "El mapa esta sin compilar: ejecuta compilar_mapa.py, o se cerrara con GD3D11"
    for dat, simbolos, carpeta in ((ARCHIVOS[0], (b"TD_MAESTRO", b"TD_TOMARCONTROL", b"TD_VESTIRTROPA", b"TD_OROMINA", b"TD_ORCOCAUDILLO"), "Scripts/Content"),
                                   (ARCHIVOS[1], (b"MENU_TD_PARTIDAS", b"MENUITEM_OPT_AVANZADO"), "Scripts/System/Menu"),
                                   (ARCHIVOS[2], (b"TDF_NGT_STD",), "Scripts/System/Music"),
                                   (ARCHIVOS[3], (b"TD_CAUDILLO_8",), "Scripts/System/SFX")):
        dat = DATA / dat
        for s in simbolos:
            assert s in dat.read_bytes(), f"{dat.name} no lleva {s.decode()}: compilalo con los scripts del proyecto"
        for fuente in (f for f in (DATA / carpeta).rglob("*") if f.is_file()):
            assert dat.stat().st_mtime >= fuente.stat().st_mtime, f"{fuente.name} ha cambiado: vuelve a compilar {dat.name}"

    shutil.rmtree(RAIZ / "Content", ignore_errors=True)         # solo hay lo que escribe este programa
    (RAIZ / "Content" / "System").mkdir(parents=True)
    pesos = {}

    def mod(nombre, archivos):
        """archivos: {ruta dentro de _work/Data: bytes}"""
        archivos = {f"_WORK/DATA/{a.upper()}": b for a, b in archivos.items()}
        ruta = RAIZ / "Content" / "Data" / "ModVDF" / nombre
        crear_vdf(ruta, archivos)
        assert leer_vdf(ruta) == archivos, f"{nombre} no se relee igual"
        pesos[nombre] = ruta.stat().st_size

    # Lo comun a todos los idiomas
    texturas = [f"{LETRA}/{f.name}" for f in (DATA / LETRA).iterdir() if f.name.startswith(("TD_NW_", "TD_MATA", "FONT_TD_BARRA"))]
    assert len(texturas) >= 12, "Faltan texturas: ejecuta letra.py y texturas.py"
    completas = [f"{LETRA}/{n}-C.TEX" for n in (*pantallas.PANTALLAS.values(), "TD_CREDITOS")]
    sonido = [f"{SONIDO}/{f.name}" for f in (DATA / SONIDO).glob("*.wav")]
    assert len(sonido) == 34, "Falta la musica: la hacen musica/partitura.py y pantallas.py"
    grandes = {f"{LETRA}/{f.name}": f.read_bytes() for f in (DATA / HD).glob("*-C.TEX")}
    assert len(grandes) > 100 and all(t in grandes for t in texturas if "/TD_" in t), "Faltan texturas ampliadas: ejecuta texturas_hd.py"
    mod(MOD.name, {a: (DATA / a).read_bytes() for a in ARCHIVOS[2:] + [t for t in texturas if t not in grandes] + completas + sonido})
    mod("TowerDefense_HD.mod", grandes)

    # Y por idioma: los textos, los menus y su letra.
    dat, menu = (traducir.Dat(b) for b in (parchear.parchear((DATA / ARCHIVOS[0]).read_bytes()), (DATA / ARCHIVOS[1]).read_bytes()))
    mapa, hechas = [], {}
    for codigo, (steam, pagina) in traducir.IDIOMAS.items():
        if not (traducir.CARPETA / f"{codigo}.json").exists():
            print("SIN", codigo)
            continue
        textos, altos = traducir.traducir(dat, codigo)
        raros = traducir.CARPETA / "letra_zh.otf" if pagina == "propia" else None
        if raros and not raros.exists():
            print(f"SIN {codigo}: falta {raros.name}")
            continue
        if pagina == "propia" or pagina not in hechas:
            hechas[pagina] = letra.fabricar(altos, raros)
        nombre = f"TowerDefense_{codigo}"
        archivos = {ARCHIVOS[0]: textos, ARCHIVOS[1]: traducir.traducir_menu(menu, codigo)} | {f"{LETRA}/{n}": b for n, b in hechas[pagina].items()}
        mod(f"{nombre}.mod", archivos)
        (RAIZ / "Content" / "System" / f"{nombre}.ini").write_text(ini(codigo, [MOD.name, "TowerDefense_HD.mod", f"{nombre}.mod"]), "ascii")
        mapa += [f"{s}: {nombre}.ini" for s in (steam, *PARIENTES.get(steam, ()))]
    (RAIZ / "idiomas.yaml").write_text("\n".join(mapa) + "\n", "ascii")
    print("OK:", ", ".join(f"{n} {b / 1e6:.1f} MB" for n, b in pesos.items()), f"| total {sum(pesos.values()) / 1e6:.0f} MB")
