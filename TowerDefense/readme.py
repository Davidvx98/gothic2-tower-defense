"""python readme.py <carpeta del repositorio>: el README de GitHub, a partir de las descripciones del Workshop (workshop_en.txt y workshop_es.txt)."""
import re
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
STEAM = "https://steamcommunity.com/sharedfiles/filedetails/?id=3862063439"
GITHUB = "https://github.com/Davidvx98/gothic2-tower-defense"


def md(idioma, *cambios):
    """Del BBCode de Steam a Markdown."""
    t = (AQUI / f"workshop_{idioma}.txt").read_text("utf-8").strip()
    t = re.sub(r"\[h1\](.*?)\[/h1\]", r"\n### \1\n", t)
    t = re.sub(r"\[url=(.*?)\](.*?)\[/url\]", r"[\2](\1)", t)
    t = re.sub(r"\[/?list\]\n?", "", re.sub(r"\[/?b\]", "**", t)).replace("[*]", "- ")

    def tabla(m):
        filas = [re.findall(r"\[t[hd]\](.*?)\[/t[hd]\]", f) for f in m[1].strip().split("\n")]
        filas.insert(1, ["---"] * len(filas[0]))
        return "\n" + "\n".join("| " + " | ".join(f) + " |" for f in filas) + "\n"

    t = re.sub(r"\[table\](.*?)\[/table\]", tabla, t, flags=re.S)
    assert not re.search(r"\[/?(b|h1|list|table|t[rhd]|url)[\]=]", t), "Queda BBCode sin convertir"
    for a, b in cambios:
        assert t.count(a) == 1, a
        t = t.replace(a, b)
    return re.sub(r"\n{3,}", "\n\n", t)


en = md("en", ("Full guide with every price and number (in Spanish) and source code: " + GITHUB, "Full guide with every price and number, in Spanish: [GUIA.md](TowerDefense/GUIA.md)"),
        ("Subscribe, open the launcher", f"[Subscribe on the Workshop]({STEAM}), open the launcher"),
        ("please tell us in the comments", "please open an issue or tell us in the Workshop comments"))
es = md("es", ("Guía completa, con todos los precios y números, y código fuente: " + GITHUB, "Guía completa, con todos los precios y números: [GUIA.md](TowerDefense/GUIA.md)"),
        ("Suscríbete, abre el launcher", f"[Suscríbete en el Workshop]({STEAM}), abre el launcher"),
        ("cuéntalo en los comentarios", "abre una *issue* o cuéntalo en los comentarios del Workshop"))
(Path(sys.argv[1]) / "README.md").write_text(f"""# Tower Defense: Protect your Leader

![Tower Defense](TowerDefense/galeria/1_portada.jpg)

**[English](#english) · [Español](#español) · [Steam Workshop]({STEAM})**

![El campo de batalla / The battlefield](TowerDefense/galeria/2_campo.jpg)
![Una oleada / A wave](TowerDefense/galeria/3_batalla.jpg)

## English

{en}

### This repository

It holds the source, not a ready-to-play package: scripts, map, pictures, translations and the tools that build and test the mod. How to build it, in Spanish: [LEEME.md](LEEME.md). You need Windows, the game, Python with Pillow, and Git Bash. A few scripts are modified versions of the game's own and belong to its owners. `TowerDefense_Graficos/cargador` is the loader of the graphics mod, under GPL-3.0.

## Español

{es}

### Este repositorio

Aquí está el código, no un paquete listo para jugar: scripts, mapa, imágenes, traducciones y los programas que construyen y prueban el mod. Cómo construirlo: [LEEME.md](LEEME.md). Hace falta Windows, el juego, Python con Pillow, y Git Bash. Algunos scripts son versiones modificadas de los del juego y son de sus dueños. `TowerDefense_Graficos/cargador` es el cargador del mod de gráficos, con licencia GPL-3.0.
""", "utf-8", newline="\n")
