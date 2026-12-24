"""python idioma.py <copia> <idioma>: pone en ese idioma los textos y la letra de una copia ya compilada (tambien con el banco)."""
import pathlib, sys
P = pathlib.Path(__file__).resolve().parent.parent / "TowerDefense"
if not P.exists(): P = pathlib.Path.home() / "Desktop/Gothic 2 Tower Defense/TowerDefense"
sys.path.insert(0, str(P)); sys.dont_write_bytecode = True
import empaquetar, letra, traducir
D = pathlib.Path(sys.argv[1]) / "_work/Data"; c = sys.argv[2]
f = D / "Scripts/_compiled/GOTHIC.DAT"
textos, altos = traducir.traducir(traducir.Dat(f.read_bytes()), c)
f.write_bytes(textos)
fuente = letra.fabricar(altos, traducir.CARPETA / "letra_zh.otf" if traducir.IDIOMAS[c][1] == "propia" else None)
# en un .vdf: sueltas pierden contra las de Textures_Fonts_Apostroph.vdf
empaquetar.crear_vdf(D.parent.parent / "Data/zz_letra.vdf", {f"_WORK/DATA/TEXTURES/_COMPILED/{n.upper()}": b for n, b in fuente.items()})
print(c, "puesto")
