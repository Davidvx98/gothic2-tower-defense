# Traducir el mod

- `claves.json`: lista de textos en español (`es`, sin tildes: es como están en los scripts) con una `nota` cuando hace falta contexto.
- `xx.json`: `{texto en español: traducción}`, con TODAS las claves de `claves.json`, incluidas `_titulo` y `_descripcion`. UTF-8.
- Comprobar: `python -I traducir.py xx` desde la carpeta `TowerDefense`. Tiene que decir `bien`.

El juego es Gothic 2: La Noche del Cuervo; el mod, una defensa de torres: contratas luchadores para el camino y arqueros, ballesteros y magos para las torres, y proteges a tu líder de ocho oleadas de orcos. Usa la terminología oficial de Gothic 2 en ese idioma (paladines, mercenarios, magos de fuego, magos de agua, Hermandad del campamento del pantano, Beliar, Innos, huargo, gólem...) y los nombres propios como salen en su versión oficial (Lord Hagen, Lee, Greg, Cor Angar, Pyrokar, Saturas, Vatras, Xardas; en cirílico, transcritos).

Reglas:
- Muchos textos son trozos que el juego pega a otros: la nota dice cómo. Conserva los espacios del principio y del final, los signos (`:` `(` `)`) y los números. Busca una redacción que funcione pegada, sin declinar el nombre que va al lado (si hace falta, cambia la construcción: "Cura del todo a " + nombre + " (500 de oro)").
- Las opciones de diálogo tienen que caber en una línea: como mucho 92 letras, mejor menos de 75. Los textos cortos, cortos: van en un marcador.
- Sin comillas dobles ni saltos de línea. Tono claro y directo, como en los menús de un juego.

`letra_zh.otf` es Noto Sans SC Bold, de https://github.com/notofonts/noto-cjk (licencia SIL OFL 1.1). Solo se usa para dibujar la letra del juego en chino.
