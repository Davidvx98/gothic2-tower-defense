"""Escribe GUIA.md con los numeros que hay ahora mismo en los scripts: asi nunca se queda vieja.

Uso:  python guia.py
"""
import re
from pathlib import Path

import mapa

RAIZ = Path(__file__).resolve().parent
METROS = (len(mapa.trazar_camino()) - 1) * mapa.CELDA // 100
STORY = RAIZ / "_work/Data/Scripts/Content/Story"
TXT = {p.name: re.sub(r"//[^\n]*", "", p.read_text("ascii")) for p in STORY.glob("*.d")}
TODO = "\n".join(TXT.values())
K = {k: int(v) for k, v in re.findall(r"const\s+int\s+(\w+)\s*=\s*(-?\d+)\s*;", TODO)}
DIF = re.findall(r'TD_ElegirDificultad \("(\w+)", (\d+), (\d+), (\d+), (\d+), (\d+)\)', TODO)
BONITO = {"Facil": "Fácil", "Dificil": "Difícil"}
assert [d[0] for d in DIF] in (["Facil", "Normal", "Dificil", "Gothic"], ["Gothic", "Dificil", "Normal", "Facil"])
DIF.sort(key=lambda d: int(d[1]))


def tabla(cabecera, filas):
    filas = [[str(c) for c in f] for f in filas]
    assert all(len(f) == len(cabecera) for f in filas), cabecera
    return "\n".join("| " + " | ".join(f) + " |" for f in [cabecera, ["---"] * len(cabecera), *filas]) + "\n"


def n(x):
    return f"{x:,}".replace(",", ".")


# ---------- tropas ----------
CLASES = {      # clase: (armas, armaduras, habilidad)
    "Paladín": (("Espada ancha basta", "Mandoble de paladín", "Ejecutora sagrada"),
                ("Armadura pesada de milicia", "Armadura de caballero", "Armadura de paladín"),
                "Golpe sagrado: daño extra. Por debajo de media vida se cura solo."),
    "Mercenario": (("Mandoble basto", "Hacha de batalla", "Sajadora de dragones"),
                   ("Armadura intermedia de mercenario", "Armadura intermedia de cazador de dragones", "Armadura pesada de cazador de dragones"),
                   "Furia: 8 segundos con más fuerza, y su golpe especial hace el doble."),
    "Pirata": (("Machete viejo", "Machete", "El Bastardo"), ("Ropa de pirata", "Armadura de pirata", "Ropa de capitán"),
               "Molinete: su golpe especial alcanza también al orco de al lado."),
    "Templario": (("Mandoble herrumbroso", "Poder rúnico", "Mandoble pesado"),
                  ("Túnica de Lester", "Armadura de placas de reptador", "Armadura de Cor Angar"),
                  f"Magia del Durmiente: paraliza al orco {K['TD_PARALIZADO']} s (la mitad a los especiales)."),
}
MAGOS = {
    "Mago de fuego": (("Túnica de novicio", "Túnica de mago de fuego", "Túnica pesada de fuego"),
                      ("Bola de fuego", "+ gran bola de fuego", "+ lluvia de fuego"), "Quema: daño extra cada pocos impactos."),
    "Mago de agua": (("Armadura del Anillo del Agua", "Cota de malla ligera", "Túnica de mago de agua"),
                     ("Puño de agua", "+ rayo", "(más frecuentes)"), "El rayo salta al orco de al lado."),
    "Mago de hielo": (("Cota de malla ligera", "Túnica de mago de agua", "Armadura de Raven"),
                      ("Rayo de hielo", "+ lanza de hielo", "(más frecuentes)"), "Congela unos segundos."),
    "Nigromante": (("Armadura del Anillo del Agua", "Capa oscura de buscador", "Túnica de Xardas"),
                   ("Rayo de muerte", "+ ira de Beliar y un esqueleto aliado", "+ ola de muerte"), "Roba energía: se cura con el daño."),
}
base, mago, n2, n3, rec, fac = (K[k] for k in ("TD_PRECIO_LUCHADOR", "TD_PRECIO_MAGO", "TD_PRECIO_NIVEL_2", "TD_PRECIO_NIVEL_3",
                                               "TD_RECARGO_HECHO", "TD_PCT_FACCION"))


def precio(b, nivel):
    return b if nivel == 1 else (b + 3 * (n2 + (n3 if nivel == 3 else 0))) * rec // 100


def poco_a_poco(b, nivel):
    return b + 3 * (n2 * (nivel > 1) + n3 * (nivel > 2))


def contratos(b):
    return tabla(["Contrato", "Precio", f"Con tu facción principal (-{100 - fac} %)", "Mejorando poco a poco sale por"],
                 [[t, precio(b, i), precio(b, i) * fac // 100, poco_a_poco(b, i)]
                  for i, t in ((1, "Recluta (todo a nivel 1)"), (2, "Veterano (todo a nivel 2)"), (3, "Élite (todo a nivel 3)"))])


vida = lambda b, i: b + K["TD_MAS_VIDA_ARMADURA"] * (i - 1)
o = ["# Guía del Tower Defense de Gothic 2\n",
     "Todo lo que se puede contratar, qué lleva cada uno, cuánto cuesta y de dónde sale el oro. "
     "La genera `guia.py` a partir de los números del mod, así que siempre coincide con el juego.\n",
     "## Qué incluye el mod\n",
     f"- **Dos mini-mapas en uno:** el campo de batalla, con un camino de {METROS} m y {mapa.CELDA // 100} de ancho entre vallas, 12 torres, la cueva de los orcos, el cuartel, "
     "la casa de los magos y el corral; y la base, detrás de una muralla, con el maestro, la herrería, el gremio y la mina. Se va de uno a otro "
     "con la **Runa de viaje** que llevas en el inventario, o andando por la puerta que guarda tu líder.\n"
     f"- **{K['TD_OLEADAS']} oleadas** en cuatro dificultades. Al final de cada una sale su jefe: un orco especial más fuerte o, en la 3, la 5 y la 8, el Gran chamán, el General orco y el Caudillo.\n"
     f"- **Ocho líderes y facciones** a elegir (Hagen, Lee, Greg, Cor Angar, Pyrokar, Saturas, Vatras y Xardas), cada uno con su ventaja y su último recurso.\n"
     "- **Ocho clases de tropa** mejorables, arqueros, ballesteros, huargos y gólems. Puedes tomar el control de un luchador del camino.\n"
     "- **Botín:** mejoras y oro extra de los minijefes, y armas de orco que se cambian por oro.\n"
     "- **Música propia:** cinco temas con los instrumentos del juego.\n"
     "- **Menú propio** de cuatro opciones: Empezar partida, Guardar / Cargar, Configuración y Salir del juego. Es también el de pausa (Esc).\n"
     "- **Final propio:** pantalla de victoria o de derrota y, si ganas, los créditos sobre el barco del final del juego y con su música. Intro o la tecla de acción los pasa, y Esc también.\n"
     f"- **{len(list((RAIZ / '_work/Data/Textures/hd').glob('*.TEX')))} texturas ampliadas hasta 2K:** orcos, armaduras, armas, objetos del mapa y suelo.\n"
     "- **Lluvia y hierba a tu gusto:** en *Configuración > Visualización* eliges si llueve durante las oleadas y hasta dónde se ve la hierba (del 20 al 300 %; menos, más rápido). "
     "*Rendimiento/Calidad* ajusta todo de una vez. Ahí mismo se encienden los **FPS**, que salen debajo del oro.\n"
     "- **Doce idiomas:** español, inglés, alemán, francés, italiano, polaco, checo, húngaro, rumano, ruso, ucraniano y chino simplificado (este, con los menús en inglés).\n"
     "- **Dos aspectos, a elegir en el juego:** en *Configuración > Visualización > Gráficos*, clásicos, para PC modestos, o modernos. Se nota al volver a abrir. "
     "Hace falta nuestro mod «Tower Defense: Graphics» (GD3D11 17.9.7), activado en el launcher. En modernos, la tecla F11 abre sus ajustes: sombras, luces, "
     "antialias y escala de resolución con FSR 1. Si no arrancan en tu PC, mantén pulsada Mayúsculas al abrir el juego. "
     "El trazado de rayos solo está en versiones de prueba de GD3D11, y DLSS no existe para Gothic 2.\n",
     "**Regla de oro:** en el camino, luchadores y criaturas. En las torres, arqueros, ballesteros y magos. "
     "Los que caen vuelven gratis al acabar la oleada, y los demás se curan. Tu líder no: si cae, pierdes.\n",
     "**El duelo:** cuando el jefe de la oleada llega hasta tu líder y pelea con él, **mueren todos los arqueros, ballesteros y magos de las torres**. No sueltan nada, y vuelven "
     "a su torre al acabar la oleada. Desde ahí deciden tu líder y los luchadores del camino: conviene que el jefe llegue ya tocado.\n",
     "**Empezar ya:** los segundos entre oleadas son un máximo. Si acabas antes de comprar, dile al maestro *Que venga la siguiente oleada*, la primera opción de su lista.\n"]

# ---------- oro ----------
OL = K["TD_OLEADAS"]
v8 = lambda i: K["TD_VIDA_ORCO"] + K["TD_VIDA_POR_OLEADA"] * i + K["TD_VIDA_FINAL"] * i * i      # como TD_VidaOrco


def oleada(i):
    """(guerreros, especiales, jefe, vida total, oro) en Normal; las mismas cuentas que TD_Orcos.d."""
    jefe = i in (3, 5, OL)
    vale, jv = K["TD_ESPECIAL_VALE"], K["TD_JEFE_VALE"]
    esp = 3 if i == OL else 1 if i == 1 else min((i + 2) // 2, i - 1) - jv * jefe
    gue = 0 if i == OL else 4 + 2 * i - vale * (esp + jv * jefe)
    v, g = v8(i), K["TD_ORO_ORCO"] + K["TD_ORO_ORCO_OLEADA"] * i
    extra = (K["TD_VIDA_CAUDILLO"], K["TD_ORO_CAUDILLO"]) if i == OL else (v * vale * jv * jefe * K["TD_PCT_JEFE_MENOR"] // 100, g * vale * jv * jefe)
    return gue, esp, {3: "Gran chamán", 5: "General orco", OL: "Caudillo"}.get(i, ""), v * (gue + vale * esp) + (0 if jefe else v * vale * (K["TD_PCT_JEFE_OLEADA"] - 100) // 100) + extra[0], g * (gue + vale * esp) + extra[1]


filas, total = [], 0
for i in range(1, OL + 1):
    gue, esp, jefe, v, g = oleada(i)
    fijo = K["TD_ORO_BASE"] + K["TD_ORO_POR_OLEADA"] * i
    total += fijo + g
    quien = " + ".join(x for x in ((f"{gue} guerreros" + " (uno, chamán)" * bool(i > 1 and any(k % 3 == 0 for k in range(esp + 1, esp + gue + 1)))) * (gue > 0), f"{esp} especial" + "es" * (esp > 1) if esp else "", f"**{jefe}**" * bool(jefe)) if x)
    minis = esp + bool(jefe)
    medio = minis * (K["TD_PLUS_JEFE"] - K["TD_PLUS_MEJORA"] * (1 + K["TD_MEJORAS_MAX"]) // 2)      # con 2 mejoras de media
    total += medio
    filas.append([i, quien, n(v), fijo, g, medio, n(total)])
o += ["## 1. De dónde sale el oro (Normal)\n",
      "Al anunciarse cada oleada recibes un fijo, y el resto lo ganas matando orcos. Aparte van las armas que recojas y las mejoras gratis (apartado 2). "
      f"El último en salir, {K['TD_ANTES_DEL_JEFE']} segundos después del resto, es el jefe de la oleada: si no es uno de los tres grandes, es un especial con un {K['TD_PCT_JEFE_OLEADA'] - 100} % más de vida y {K['TD_MAS_JEFE_OLEADA']} más de fuerza.\n",
      tabla(["Oleada", "Orcos", "Vida total", "Oro al empezar", "Oro por matarlos a todos", "Extra de los minijefes (de media)", "Acumulado"], filas),
      f"- **Mina** (nivel 1 a {K['TD_MINA_MAX']}): +{K['TD_ORO_MINA']} de oro por nivel en cada oleada.\n"
      f"- **Mercenarios como facción principal:** +15 % de oro por orco muerto.\n",
      tabla(["Dificultad", "Espera entre oleadas", "Vida de los orcos", "Fuerza de los orcos", "Oro", "Especiales de más"],
            [[BONITO.get(d, d), "sin límite: la llamas tú" if e == "0" else f"{e} s", f"{v} %", f"{f} %", f"{g} %", x] for d, v, f, g, x, e in DIF])]

# ---------- botin ----------
plus = [K["TD_PLUS_JEFE"] - K["TD_PLUS_MEJORA"] * i for i in range(1, K["TD_MEJORAS_MAX"] + 1)]
o += ["## 2. Botín\n",
      f"**Los minijefes** (los orcos especiales y los tres jefes) llevan de 1 a {K['TD_MEJORAS_MAX']} mejoras al azar en el cuerpo, y pagan un extra "
      "sobre su oro: cuantas menos mejoras llevan, más oro dan. Registra su cuerpo para cogerlas.\n",
      tabla(["Mejoras que lleva", "Oro extra"], [[i + 1, f"+{p}"] for i, p in enumerate(plus)]),
      "Cada mejora (de arma, de armadura o de técnica) sube gratis un nivel a una tropa: habla con ella y elige *Mejorar*. "
      "No pide herrería ni gremio. La de arma vale también para un arquero o un ballestero: úsala junto a su torre.\n",
      f"**Los demás orcos** desaparecen a los {K['TD_SEG_CADAVER']} segundos, pero su arma se queda en el suelo. Recógela y cámbiala por oro en la herrería:\n",
      tabla(["Arma", "La lleva", "Oro"], [["Hacha pesada orca", "Guerrero", K["TD_PRECIO_HACHA"]], ["Hacha brutal orca", "Berserker", K["TD_PRECIO_ARMA_BUENA"]],
                                         ["Espada de guerra orca", "Acorazado y Caudillo", K["TD_PRECIO_ARMA_BUENA"]], ["Hacha de guerra", "General orco", K["TD_PRECIO_ARMA_JEFE"]],
                                         ["Cualquier arma de los tuyos", "Luchadores y guardaespaldas caídos", K["TD_PRECIO_CHATARRA"]]]),
      f"**Los tuyos** desaparecen a los {K['TD_SEG_CAIDO']} segundos y también dejan su arma. Los de las torres no dejan nada.\n"]

# ---------- camino ----------
o += ["## 3. Luchadores del camino\n", "Se colocan en las esquinas del camino. Son los únicos que puedes controlar tú (háblales; con **M** los sueltas): "
      f"ni al líder, ni a sus guardaespaldas, ni a las torres, ni a las criaturas. Caben {K['TD_POR_TIPO']} de cada clase, y {K['TD_POR_TIPO']} de cada criatura.\n",
      contratos(base),
      f"**Subir un nivel** de arma, armadura o técnica, cada una por separado: {n2} de oro del 1 al 2, y {n3} del 2 al 3. "
      f"Hace falta la herrería (arma y armadura) o el gremio (técnica). Comprarlo ya hecho cuesta un {rec - 100} % más, pero no pide edificios.\n",
      "A igual nivel, todas las clases tienen los mismos números; cambian el aspecto y la habilidad:\n",
      tabla(["Nivel", "Daño por golpe (arma)", "Defensa (armadura)", "Vida (armadura)", "Acierto (técnica)", "Golpe especial (técnica)"],
            [[i, K[f"TD_DANO_{i}"], K[f"TD_DEFENSA_{i}"], n(vida(K["TD_VIDA_LUCHADOR"], i)), f"{K[f'TD_PERICIA_{i}']} %",
              f"cada {K['TD_CADA_ESPECIAL'] - i} golpes, +{K['TD_GOLPE_ESPECIAL'] * i}"] for i in (1, 2, 3)]),
      tabla(["Clase", "Arma (niveles 1 / 2 / 3)", "Armadura (niveles 1 / 2 / 3)", "Habilidad"],
            [[f"**{c}**", " / ".join(a), " / ".join(r), h] for c, (a, r, h) in CLASES.items()]),
      "### Criaturas\n",
      tabla(["Criatura", "Precio", "Vida", "Fuerza"], [["Huargo", K["TD_PRECIO_HUARGO"], n(K["TD_VIDA_HUARGO"]), K["TD_FUERZA_HUARGO"]],
                                                     ["Gólem de piedra", K["TD_PRECIO_GOLEM"], n(K["TD_VIDA_GOLEM"]), K["TD_FUERZA_GOLEM"]]])]

# ---------- torres ----------
ARCOS = {"Ballestero": (("Ballesta", 90), ("Ballesta de guerra", 120), ("Ballesta de cazador de dragones", 180)),
         "Arquero": (("Arco compuesto", 65), ("Arco largo", 95), ("Arco de dragón", 160))}     # nombre y daño en el juego
DES = dict(zip(ARCOS, re.findall(r"ATR_DEXTERITY\]\s*=\s*TD_PorNivel \(nivel, (\d+), (\d+), (\d+)\)", TXT["TD_Clases.d"]), strict=True))
tiro = lambda q: " / ".join(str(a[1] + int(d)) for a, d in zip(ARCOS[q], DES[q]))
arcos = lambda q: " / ".join(a[0] for a in ARCOS[q])
o += ["## 4. Tropas de torre\n", "Una por torre. Los orcos no pueden alcanzarlas.\n",
      tabla(["Tirador", "Precio de cada nivel", "Arma (niveles 1 / 2 / 3)", "Daño por disparo", "Alcance"],
            [[q, K[f"TD_PRECIO_{q.upper()}"], arcos(q), tiro(q), f"{K['TD_ALCANCE'] // 100} m"] for q in ("Arquero", "Ballestero")]),
      "Usar otro contrato igual en la misma torre, o una mejora de arma del botín, le sube un nivel (máximo 3).\n",
      "### Magos\n", "Nunca llevan armas: su nivel de arma es el poder de sus hechizos.\n", contratos(mago),
      tabla(["Nivel", "Daño por hechizo (arma)", "Vida (armadura)"], [[i, K[f"TD_HECHIZO_{i}"], n(vida(K["TD_VIDA_MAGO"], i))] for i in (1, 2, 3)]),
      tabla(["Mago", "Ropa (niveles 1 / 2 / 3)", "Hechizos (técnica 1 / 2 / 3)", "Efecto"],
            [[f"**{c}**", " / ".join(r), " / ".join(h), e] for c, (r, h, e) in MAGOS.items()])]

# ---------- lider ----------
o += ["## 5. Tu líder y su facción\n",
      f"Vida {n(K['TD_VIDA_PALADIN'])}, defensa {K['TD_ARMADURA_LIDER']} contra armas y {K['TD_ARMADURA_MAGIA']} contra magia. "
      "Elige el que más te guste: sus armas son distintas, pero todos hacen más o menos el mismo daño, unos 150 por segundo.\n",
      tabla(["Facción", "Líder", "A una mano", "A dos manos", "Ventaja para toda la partida"],
            [["Paladines", "Lord Hagen", "Cólera de Innos", "Ejecutora sagrada", f"{K['TD_VENTAJA_CURA_PCT']} % de los golpes de tus luchadores les curan {K['TD_VENTAJA_CURA']}"],
             ["Mercenarios", "Lee", "Exterminadora de orcos", "Sajadora de dragones", "+15 % de oro por orco"],
             ["Piratas", "Greg", "Betty", "Alfanje", f"{K['TD_VENTAJA_BRUTAL_PCT']} % de los golpes hacen {K['TD_VENTAJA_BRUTAL']} de más"],
             ["Hermandad del pantano", "Cor Angar", "Exterminadora de dragones de mineral", "Exterminadora de dragones grande", f"{K['TD_VENTAJA_VUELVE_PCT']} % de los caídos vuelve al momento con media vida"],
             ["Magos de fuego", "Pyrokar", "magia", "magia", f"Tus torres de mago hacen un {K['TD_VENTAJA_FUEGO']} % más de daño"],
             ["Magos de agua", "Saturas", "magia", "magia", f"Tus tropas recuperan {K['TD_VENTAJA_AGUA']} de vida por segundo"],
             ["Magos de hielo", "Vatras", "magia", "magia", f"Congela cada {K['TD_VENTAJA_HIELO']} s al orco que se le acerca"],
             ["Nigromantes", "Xardas", "magia", "magia", "De tus caídos se levantan esqueletos"]]),
      "Los líderes guerreros eligen además **ballesta de cazador de dragones** o **arco de dragón**.\n",
      f"**Guardaespaldas** (gratis, una vez por partida): {K['TD_GUARDIA_GRUPO']} al bajar de {n(K['TD_GUARDIA_VIDA_1'])} de vida y "
      f"{K['TD_GUARDIA_GRUPO'] * K['TD_GUARDIA_GRUPOS_2']} más al bajar de {n(K['TD_GUARDIA_VIDA_2'])}. Cada grupo: 2 guerreros, 2 magos y 1 tirador.\n"]

# ---------- edificios ----------
t1, ts, m1, ms = K["TD_PRECIO_TALLER"], K["TD_SUBE_TALLER"], K["TD_PRECIO_MINA"], K["TD_SUBE_MINA"]
sube = lambda p, v: " / ".join(str(p * i) for i in range(1, v + 1))
o += ["## 6. Edificios, mejoras y servicios\n",
      tabla(["Qué", "Dónde", "Precio", "Qué hace"],
            [["Herrería", "Maestro de obras", f"{t1} / {t1 + ts}", "Deja subir arma y armadura a nivel 2 / 3"],
             ["Gremio de magos", "Maestro de obras", f"{t1} / {t1 + ts}", "Deja subir la técnica a nivel 2 / 3"],
             ["Mina", "Maestro de obras", f"{m1} / {m1 + ms} / {m1 + 2 * ms}", f"+{K['TD_ORO_MINA']} de oro por nivel y oleada"],
             ["Más vida y fuerza", "Herrero", sube(K["TD_PRECIO_REFUERZO"], 3) + "…", f"Líder: +{n(K['TD_MAS_VIDA_PALADIN'])} de vida y +{K['TD_MAS_FUERZA']} de fuerza. Tropas nuevas: +{K['TD_MAS_VIDA_TROPA']} y +{K['TD_MAS_FUERZA']}"],
             ["Más daño a distancia", "Mago investigador", sube(K["TD_PRECIO_PUNTERIA"], K["TD_PROTECCION_ORCO"] // K["TD_MENOS_PROTECCION"]), f"Los orcos pierden {K['TD_MENOS_PROTECCION']} de protección contra flechas y magia"],
             ["Más alcance", "Mago investigador", sube(K["TD_PRECIO_ALCANCE"], 3) + "…", f"+{K['TD_MAS_ALCANCE'] / 100:g} m a todas las torres".replace(".", ",")],
             ["Curar al líder", "Maestro o herrero", "ver abajo", "Una parte de su vida, o toda una vez por partida"],
             ["Cambiar armas de orco", "Herrero", "te paga él", "Todas las que lleves, por oro (apartado 2)"],
             ["Curar a una tropa", "Hablando con ella", K["TD_PRECIO_CURAR_TROPA"], "La deja entera"],
             ["Grito de guerra", "Maestro de obras", K["TD_PRECIO_GRITO"], f"{K['TD_SEG_GRITO']} s de tropas inmortales, una vez por oleada"]]),
      "### Curar al líder\n", "Es caro, y cuanto más curas de una vez, más barato sale cada punto. El precio sube con la dificultad.\n",
      tabla(["Cura", *(BONITO.get(d[0], d[0]) for d in DIF)],
            [[q, *(p * f // 4 for f in (3, 4, 5, 6))] for q, p in
             [(f"{K[f'TD_CURA_{i}']} de vida", K[f"TD_PRECIO_CURA_{i}"]) for i in (1, 2, 3)] + [("Entera, una sola vez por partida", K["TD_PRECIO_CURA_TOTAL"])]])]

# ---------- orcos ----------
f8 = lambda i: K["TD_FUERZA_ORCO"] + K["TD_FUERZA_POR_OLEADA"] * i
o += ["## 7. Los orcos (Normal)\n", f"Nunca hay más de {K['TD_MAX_VIVOS']} vivos a la vez.\n",
      tabla(["Orco", "Vida (oleada 1 → 8)", "Fuerza (oleada 1 → 8)", "Qué hace"],
            [["Guerrero", f"{n(v8(1))} → {n(v8(8))}", f"{f8(1)} → {f8(8)}", "Pega y avanza"],
             ["Chamán orco (desde la 2)", f"{n(v8(2) * 3 // 4)} → {n(v8(8) * 3 // 4)}", "—", "Lanza bolas de fuego desde lejos"],
             ["Berserker", f"{n(4 * v8(1))} → {n(4 * v8(8))}", f"{f8(1) + K['TD_FUERZA_ESPECIAL']} → {f8(8) + K['TD_FUERZA_ESPECIAL']}", "A media vida entra en furia: más fuerza y golpes más seguidos"],
             ["Acorazado", "igual", "igual", "Aguanta flechas y espadas; débil contra la magia. Va andando"],
             ["Chamán de fuego", "igual", "igual", "Dispara desde lejos y cura a otros orcos"],
             ["Chamán de hielo", "igual", "igual", "Dispara desde lejos y congela 3 s a tus luchadores"],
             ["**Gran chamán** (oleada 3)", n(8 * v8(3)), f8(3) + K["TD_FUERZA_ESPECIAL"] + K["TD_FUERZA_JEFE_MENOR"], f"Rayos, curas y ondas de fuego. Con cada llamada, {K['TD_SEG_ESCUDO']} s invulnerable"],
             ["**General orco** (oleada 5)", n(8 * v8(5)), f8(5) + K["TD_FUERZA_ESPECIAL"] + K["TD_FUERZA_JEFE_MENOR"], f"Su grito le hace más fuerte a él y al orco más cercano. Con cada llamada, +{K['TD_MAS_CORAZA']} de armadura"],
             ["**Caudillo** (oleada 8)", n(K["TD_VIDA_CAUDILLO"]), K["TD_FUERZA_CAUDILLO"], "Furia, y un golpe en el suelo que alcanza a 3 de los tuyos; con cada llamada, otro"]]),
      f"**Refuerzos:** los tres jefes llaman a los suyos dos veces, y aparecen a su lado: {K['TD_REFUERZO_1']} orcos al bajar del {K['TD_REFUERZO_PCT_1']} % de vida "
      f"y {K['TD_REFUERZO_2']} más al bajar del {K['TD_REFUERZO_PCT_2']} %. Uno de cada tres es un chamán. Pagan y sueltan el arma como cualquier otro.\n"]

(RAIZ / "GUIA.md").write_text("\n".join(o), "utf-8")
g = oleada(8)
assert oleada(1)[:2] == (2, 1) and oleada(2)[:2] == (4, 1) and oleada(7)[:2] == (2, 4) and g[1] == 3, "Las oleadas ya no son las de TD_Orcos.d"
print("GUIA.md escrita; oro total en Normal:", n(total))
