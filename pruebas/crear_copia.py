"""Crea una copia de Gothic 2 para compilar y probar el mod, sin tocar la instalacion de Steam.

Uso:  python -I crear_copia.py g2 [g2_otra ...]      (en esta carpeta; ocupan 1,2 GB la primera y casi nada las demas)
GOTHIC2=<carpeta del juego> si no esta en D:/SteamLibrary. El juego de la copia va en ventana y sin sonido (Gothic.ini).
"""
import os
import pathlib
import shutil
import sys
import zipfile

AQUI = pathlib.Path(__file__).resolve().parent
JUEGO = pathlib.Path(os.environ.get("GOTHIC2", "D:/SteamLibrary/steamapps/common/Gothic II"))
ORIGINALES = AQUI.parent / "scripts-es.zip"
PRIMERA = []


def copia(origen, destino):
    """Enlace duro si ya hay otra copia aqui; si no, copia de verdad."""
    destino.parent.mkdir(parents=True, exist_ok=True)
    for otra in PRIMERA:
        gemelo = otra / destino.relative_to(destino_raiz)
        if gemelo.exists():
            os.link(gemelo, destino)
            return
    shutil.copy2(origen, destino)


for nombre in sys.argv[1:]:
    destino_raiz = AQUI / nombre
    assert not destino_raiz.exists(), f"{nombre} ya existe"
    PRIMERA = [p for p in AQUI.glob("g2*") if (p / "Data").is_dir()]
    for f in (JUEGO / "Data").glob("*.vdf"):
        if not f.name.lower().startswith("speech"):
            copia(f, destino_raiz / "Data" / f.name)
    for d in ("Miles", "system"):
        shutil.copytree(JUEGO / d, destino_raiz / d, ignore=shutil.ignore_patterns("GD3D11", "gd3d11", "ddraw.dll", "autorun", "Log.txt", "*.log"))
    shutil.copy2(JUEGO / "vdfs.cfg", destino_raiz / "vdfs.cfg")
    for d in ("Anims", "Meshes", "Music", "Presets", "Textures", "Scripts/_compiled"):
        shutil.copytree(JUEGO / "_work/Data" / d, destino_raiz / "_work/Data" / d)
    shutil.copytree(JUEGO / "_work/tools", destino_raiz / "_work/tools", dirs_exist_ok=True)
    with zipfile.ZipFile(ORIGINALES) as z:              # los scripts originales en espanol
        for n in z.namelist():
            i = n.lower().find("/_work/data/scripts/")
            if i > 0 and not n.endswith("/") and "_compiled" not in n:
                f = destino_raiz / n[i + 1:]
                f.parent.mkdir(parents=True, exist_ok=True)
                f.write_bytes(z.read(n))
    (destino_raiz / "_work/Data/Worlds").mkdir(exist_ok=True), (destino_raiz / "Saves").mkdir(exist_ok=True), (destino_raiz / "Data/ModVDF").mkdir(exist_ok=True)
    shutil.copy2(AQUI / "Gothic.ini", destino_raiz / "system/Gothic.ini")
    print("creada", nombre)
