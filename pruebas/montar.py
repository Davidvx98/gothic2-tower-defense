"""TD=<carpeta TowerDefense> python -I montar.py <copia g2...> [archivo propio que no se debe traer...]
Trae a la copia de prueba los scripts y el mapa del proyecto, menos los propios que se nombren."""
import os, pathlib, sys
S = pathlib.Path(__file__).parent
P = pathlib.Path(os.environ.get("TD", S.parent / "TowerDefense")) / "_work/Data"
g = S / sys.argv[1] / "_work/Data"; mios = {x.lower() for x in sys.argv[2:]}
assert g.is_dir()
fs = [p for d in ("Scripts/Content", "Scripts/System", "Worlds", "Meshes", "Sound", "Textures") for p in (P / d).rglob("*") if p.is_file() and p.parent.name != "hd"]
for f in fs:
    if f.name.lower() in mios: print("NO traido", f.name); continue
    d = g / f.relative_to(P); d.parent.mkdir(parents=True, exist_ok=True); t = d.with_name(d.name + ".tmp")
    t.write_bytes(f.read_bytes()); os.replace(t, d)      # nunca escribir sobre un enlace duro
ini = P.parents[1] / "System/TowerDefense.ini"
t = S / sys.argv[1] / "system/99_TowerDefense.ini"; t.write_bytes(ini.read_bytes())
print(len(fs), "archivos del proyecto en", sys.argv[1])
