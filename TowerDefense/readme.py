"""python readme.py <carpeta del repositorio>: el README de GitHub, a partir de las descripciones del Workshop (workshop_en.txt y workshop_es.txt)."""
import re
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
STEAM = "https://steamcommunity.com/sharedfiles/filedetails/?id=3862063439"


def md(idioma, *cambios):
    """Del BBCode de Steam a Markdown."""
    t = (AQUI / f"workshop_{idioma}.txt").read_text("utf-8").strip()
    t = re.sub(r"\[h2\](.*?)\[/h2\]", r"\n### \1\n", t)
    t = re.sub(r"\[url=(.*?)\](.*?)\[/url\]", r"[\2](\1)", t)
    t = re.sub(r"\[/?list\]\n?", "", re.sub(r"\[/?b\]", "**", t)).replace("[*]", "- ")
    assert not re.search(r"\[/?(b|h\d|list|url)[\]=]", t), "Queda BBCode sin convertir"
    for a, b in cambios:
        assert t.count(a) == 1, a
        t = t.replace(a, b)
    return re.sub(r"\n{3,}", "\n\n", t)


en = md("en", ("Subscribe to both", f"[Subscribe to both]({STEAM})"), ("Tell us about any bug in the comments", "Tell us about any bug in the issues or the Workshop comments"))
es = md("es", ("Suscríbete a los dos", f"[Suscríbete a los dos]({STEAM})"), ("Cuenta cualquier fallo en los comentarios", "Cuenta cualquier fallo en las *issues* o en los comentarios del Workshop"))
(Path(sys.argv[1]) / "README.md").write_text(f"""# Tower Defense: Protect your Leader

![Tower Defense](TowerDefense/galeria/1_portada.jpg)

**[English](#english) · [Español](#español) · [Steam Workshop]({STEAM})**

![El campo de batalla / The battlefield](TowerDefense/galeria/2_campo.jpg)
![Una oleada / A wave](TowerDefense/galeria/3_batalla.jpg)

## English

{en}

### This repository

It holds the source, not a ready-to-play package: scripts, map, pictures, translations and the tools that build and test the mod. How to build it, in Spanish: [LEEME.md](LEEME.md). You need Windows, the game, Python with Pillow, and Git Bash. A few scripts are modified versions of the game's own and belong to its owners. `TowerDefense_Graficos/cargador` is the loader of the graphics mod, under GPL-3.0. **Everything in the game**, with prices and numbers, in Spanish: [GUIA.md](TowerDefense/GUIA.md).

## Español

{es}

### Este repositorio

Aquí está el código, no un paquete listo para jugar: scripts, mapa, imágenes, traducciones y los programas que construyen y prueban el mod. Cómo construirlo: [LEEME.md](LEEME.md). Hace falta Windows, el juego, Python con Pillow, y Git Bash. Algunos scripts son versiones modificadas de los del juego y son de sus dueños. `TowerDefense_Graficos/cargador` es el cargador del mod de gráficos, con licencia GPL-3.0.

**Todo lo que hay en el juego**, con precios y números: [GUIA.md](TowerDefense/GUIA.md).

## Credits / Créditos

- Creator, idea and direction / Creador, idea y dirección: David Poza Salgado. Co-authors / Coautores: Claude, Codex.
- Made with the help of AI: code, map, pictures, music score, upscaled textures and translations. / Hecho con ayuda de IA: código, mapa, imágenes, partitura de la música, texturas ampliadas y traducciones.
- Gothic II, its engine, models, sounds and original scripts, and the ship and music of the credits / Gothic II, su motor, modelos, sonidos y scripts originales, y el barco y la música de los créditos: Piranha Bytes and the owners of Gothic.
- Fonts / Letras: [Lato](https://www.latofonts.com), [Noto Sans SC](https://github.com/notofonts/noto-cjk) (SIL OFL 1.1). Upscaling / Ampliación: [Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN) (BSD-3).

Free, unofficial and non-commercial. / Gratuito, no oficial y no comercial.
""", "utf-8", newline="\n")
