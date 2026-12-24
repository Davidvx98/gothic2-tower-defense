from pathlib import Path

from orquesta import MOD, Pieza


# ============================================================
# MATERIAL MUSICAL
# ============================================================

# Tonica, quinta, nota de friccion, quinta inferior y octava.
ALTURAS = {
    "D":  dict(r=50, q=57, a=51, g=45, o=38),
    "De": dict(r=50, q=57, a=52, g=45, o=38),
    "Eb": dict(r=51, q=58, a=50, g=46, o=39),
    "E":  dict(r=52, q=59, a=53, g=47, o=40),
    "F":  dict(r=53, q=60, a=55, g=48, o=41),
    "G":  dict(r=43, q=50, a=44, g=38, o=55),
    "Ab": dict(r=44, q=51, a=43, g=39, o=56),
    "A":  dict(r=45, q=52, a=46, g=40, o=57),
    "Bb": dict(r=46, q=53, a=48, g=41, o=58),
    "C":  dict(r=48, q=55, a=50, g=43, o=60),
}

BAJOS = {
    "D": 26, "De": 26, "Eb": 27, "E": 28,
    "F": 29, "G": 31, "Ab": 32, "A": 33,
    "Bb": 34, "C": 36,
}

CORO_BAJO = {
    "D": 38, "De": 38, "Eb": 39, "E": 40,
    "F": 41, "G": 43, "Ab": 44, "A": 45,
    "Bb": 46, "C": 36,
}


def frase(p, instrumento, inicio, notas):
    for tiempo, dura, midi, fuerza in notas:
        p.nota(instrumento, inicio + tiempo, dura, midi, fuerza)


def percusion(p, inicio, golpes, intensidad=1.0):
    for tiempo, instrumento, fuerza in golpes:
        p.golpe(instrumento, inicio + tiempo,
                min(0.98, fuerza * intensidad))


def pedal(p, inicio, dura, armonia, fuerza=0.54):
    p.nota("contrabajos", inicio, dura, BAJOS[armonia], fuerza)


def ostinato(p, inicio, armonia, figura, intensidad=0.0):
    """Mayusculas: acentos de arco. Punto: silencio de corchea."""
    alturas = ALTURAS[armonia]

    for paso, simbolo in enumerate(figura):
        if simbolo == ".":
            continue

        acento = simbolo.isupper()
        fuerza = (0.78 if acento else 0.60) + intensidad

        if paso % 4 == 0:
            fuerza += 0.025
        elif paso % 2:
            fuerza -= 0.015

        dura = 0.44 if acento else 0.37 + 0.025 * (paso % 2)

        p.nota(
            "chelos",
            inicio + paso * 0.5,
            dura,
            alturas[simbolo.lower()],
            min(0.90, max(0.55, fuerza)),
        )


CIMAS_REDOBLES = {
    "bombo_crece_corto": 0.75,
    "bombo_crece_medio": 1.30,
    "bombo_crece_largo": 5.50,
    "timbal_crece": 2.30,
    "plato_crece": 1.10,
}


def redoble(p, instrumento, destino, fuerza, tono=0):
    inicio = destino - CIMAS_REDOBLES[instrumento] * p.bpm / 60

    if 0 <= inicio < p.pulsos:
        p.golpe(instrumento, inicio, fuerza, tono=tono)


def tropa(p, destino, grito, fuerza, tono=0):
    inicio = destino - 0.3
    if 0 <= inicio < p.pulsos:
        p.golpe(grito, inicio, fuerza, tono=tono)


# Motivo del General y del Caudillo.
# Segunda menor ascendente, regreso, descenso y segunda mayor.
INTERVALOS_GENERAL = (0, 1, 0, -4, -2)

MOTIVO_MARCHA = (
    (0.0, 2.15, 0.79),
    (2.5, 1.05, 0.76),
    (4.0, 3.20, 0.80),
    (8.0, 2.65, 0.75),
    (12.0, 2.10, 0.73),
)

MOTIVO_MARCHA_VARIADO = (
    (0.0, 2.65, 0.78),
    (3.0, 0.75, 0.82),
    (4.5, 2.65, 0.79),
    (8.5, 2.90, 0.76),
    (12.0, 2.75, 0.77),
)

# Aumentacion ritmica para el compas ternario.
MOTIVO_TERNARIO = (
    (0.0, 2.65, 0.79),
    (3.0, 2.20, 0.77),
    (6.0, 5.25, 0.80),
    (12.0, 4.65, 0.78),
    (18.0, 2.40, 0.77),
)

MOTIVO_TERNARIO_VARIADO = (
    (0.0, 4.65, 0.76),
    (5.0, 0.85, 0.82),
    (6.0, 5.35, 0.79),
    (12.5, 4.15, 0.77),
    (18.0, 3.15, 0.78),
)


def motivo_general(p, instrumento, inicio, tonica,
                   ritmo=MOTIVO_MARCHA, dinamica=0.0):
    for intervalo, (tiempo, dura, fuerza) in zip(
            INTERVALOS_GENERAL, ritmo):
        limite = 0.80 if dura > 2 else 0.90
        p.nota(
            instrumento,
            inicio + tiempo,
            dura,
            tonica + intervalo,
            min(limite, fuerza + dinamica),
        )


# ============================================================
# OLEADA
# 96 BPM - 4/4 - 32 compases
# ============================================================

TAMBORES_OLEADA = (
    (
        (0.0, "taiko_f", 0.81),
        (1.5, "taiko_m", 0.62),
        (3.0, "africa_1", 0.47),
    ),
    (
        (0.0, "tambor_profundo", 0.73),
        (2.0, "taiko_m", 0.70),
        (3.5, "parche_2", 0.43),
    ),
    (
        (0.0, "bombo_f", 0.78),
        (2.5, "taiko_f", 0.75),
        (3.5, "taiko_p", 0.59),
    ),
    (
        (0.0, "taiko_m", 0.77),
        (1.75, "africa_3", 0.50),
        (2.5, "taiko_p", 0.61),
    ),
    (
        (0.0, "tambor_profundo", 0.65),
        (3.0, "madera_2", 0.37),
    ),
    (
        (0.0, "taiko_m", 0.65),
        (2.5, "africa_1", 0.39),
    ),
    (
        (0.0, "bombo2_f", 0.82),
        (1.5, "taiko_m", 0.71),
        (2.75, "taiko_f", 0.82),
    ),
    (
        (0.0, "taiko_f", 0.85),
        (2.0, "bombo_f", 0.81),
        (3.0, "taiko_m", 0.69),
        (3.5, "africa_2", 0.48),
    ),
    (
        (0.0, "taiko_f", 0.79),
        (1.5, "taiko_p", 0.55),
        (2.5, "taiko_m", 0.70),
    ),
)

BLOQUES_OLEADA = (
    # Armonia, arco, tambores, intensidad.
    (
        ("D", "D", "De", "D"),
        ("RrqrRrgq", "RrrqRrAg", "RqrrGrqr", "RrqrRa.r"),
        (0, 1, 3, 2),
        0.00,
    ),
    (
        ("D", "De", "Bb", "Bb"),
        ("RrqRrqGr", "RrqrRr.q", "RrQrRgra", "RqrqGrR."),
        (2, 0, 1, 3),
        0.025,
    ),
    (
        ("D", "D", "Eb", "Eb"),
        ("OrqrRrag", "RrArRrgq", "RrqRrqar", "R.grRrAg"),
        (6, 3, 2, 8),
        0.045,
    ),
    (
        ("Bb", "Bb", "C", "C"),
        ("RrqrGrqr", "RqrrRraq", "RrqRrqGr", "RrQrGr.a"),
        (0, 2, 6, 7),
        0.055,
    ),
    (
        ("D", "D", "D", "D"),
        (None, None, "R.....g.", "O.r.R..."),
        (4, 5, 4, 3),
        -0.025,
    ),
    (
        ("G", "G", "C", "C"),
        ("RrqrRqgr", "R.qrGrra", "RrqrRrgq", "RqrrRaGr"),
        (0, 1, 8, 2),
        0.015,
    ),
    (
        ("D", "D", "Eb", "Eb"),
        ("OrqrRraq", "RrqRrqGr", "RrArRrQg", "RqrrGrAr"),
        (6, 7, 8, 6),
        0.065,
    ),
    (
        ("Bb", "Bb", "C", "C"),
        ("RrqrRrGq", "OqrrGrqr", "RrqRrqar", "RrqrG.r."),
        (7, 2, 0, 8),
        0.025,
    ),
)


def oleada():
    p = Pieza("OLEADA", 96, 4, semilla=11)

    for bloque, (acordes, figuras, tambores, dinamica) in enumerate(
            BLOQUES_OLEADA):
        t = bloque * 16

        for compas, (acorde, figura, tambor) in enumerate(
                zip(acordes, figuras, tambores)):
            b = t + compas * 4

            if figura:
                ostinato(p, b, acorde, figura, dinamica)

            percusion(p, b, TAMBORES_OLEADA[tambor])

            # Pisadas separadas del ataque principal de los tambores.
            for j in range(4):
                if (bloque == 4 and j % 2) or (
                        compas == 3 and j == 3):
                    continue

                p.golpe(
                    "pisada_1" if (j + compas) % 2 == 0
                    else "pisada_2",
                    b + j + 0.25,
                    0.24 + 0.035 * ((j + bloque) % 3),
                    tono=-1 if compas % 2 else 0,
                    suelta=0.027,
                )

        # Graves sostenidos, retirados cuando crecen los bombos.
        if bloque in (0, 1, 3, 5, 7):
            pedal(p, t + 0.70, 6.85, acordes[0], 0.52)
            pedal(p, t + 8.65, 6.25, acordes[2], 0.55)

        elif bloque in (2, 6):
            pedal(p, t + 4.5, 2.85, acordes[1], 0.53)
            pedal(p, t + 12.5, 2.75, acordes[3], 0.51)

    # Metal distante, en frases incompletas.
    frase(p, "trombones_suaves", 16, (
        (1.0, 5.6, 38, 0.58),
        (8.5, 4.8, 34, 0.62),
    ))

    frase(p, "trompas", 32, (
        (2.0, 4.5, 57, 0.70),
        (8.0, 5.5, 58, 0.72),
    ))
    frase(p, "trombones_suaves", 32, (
        (9.5, 4.7, 39, 0.61),
    ))

    frase(p, "ragdung", 48, (
        (0.0, 4.4, 46, 0.65),
        (9.0, 4.7, 48, 0.64),
    ))

    # Parte 5: un paso estrecho entre las paredes del canon.
    frase(p, "pedal_alpino", 64, (
        (0.0, 7.5, 26, 0.57),
        (8.0, 7.1, 26, 0.61),
    ))
    frase(p, "coro_uommm", 64, (
        (3.0, 4.5, 38, 0.43),
        (11.0, 3.8, 45, 0.45),
    ))
    p.golpe("gong_p", 64, 0.48)
    p.golpe("madera_3", 73.5, 0.34)

    frase(p, "trompas", 80, (
        (0.5, 5.9, 55, 0.68),
        (9.0, 4.5, 60, 0.72),
    ))

    # La friccion re-mi bemol invade el registro medio.
    frase(p, "trombones", 96, (
        (0.0, 6.2, 38, 0.75),
        (8.0, 6.7, 39, 0.79),
    ))
    frase(p, "trompas", 96, (
        (2.5, 4.4, 45, 0.70),
        (10.0, 4.5, 46, 0.75),
    ))
    frase(p, "violines_tremolo", 96, (
        (6.0, 3.4, 62, 0.49),
        (9.5, 4.5, 63, 0.56),
    ))
    p.golpe("gong_medio", 96, 0.62)

    # Cadencia si bemol-do-re. El re llega al reiniciar.
    frase(p, "trombones_suaves", 112, (
        (0.0, 5.75, 34, 0.66),
        (8.0, 5.40, 36, 0.67),
    ))
    frase(p, "trompas", 112, (
        (2.0, 4.8, 53, 0.68),
        (9.5, 4.1, 55, 0.70),
    ))

    for destino, instrumento, fuerza in (
        (32, "bombo_crece_medio", 0.60),
        (48, "bombo_crece_corto", 0.69),
        (80, "bombo_crece_medio", 0.56),
        (96, "bombo_crece_largo", 0.74),
        (112, "timbal_crece", 0.63),
        (128, "bombo_crece_corto", 0.62),
    ):
        redoble(p, instrumento, destino, fuerza)

    p.golpe("gong_p", 0, 0.48)
    p.golpe("taiko_p", 79.5, 0.46)
    p.golpe("jauria", 45.0, 0.24)

    return p


# ============================================================
# CHAMAN
# 72 BPM - 4/4 - 24 compases
# ============================================================

RITUAL = (
    (
        (0.0, "tambor_profundo", 0.74),
        (2.5, "tabla_grave", 0.51),
        (4.0, "taiko_p", 0.63),
        (6.5, "tabla_abierta", 0.48),
        (8.0, "tambor_profundo", 0.67),
        (11.0, "parche_1", 0.38),
    ),
    (
        (0.0, "taiko_m", 0.66),
        (3.0, "tabla_dedo", 0.34),
        (4.5, "tabla_grave", 0.54),
        (8.0, "tambor_profundo", 0.69),
        (9.75, "africa_1", 0.43),
        (11.5, "tabla_seca", 0.34),
    ),
    (
        (0.0, "tambor_profundo", 0.72),
        (2.0, "taiko_p", 0.58),
        (4.0, "tabla_grave", 0.52),
        (5.5, "tabla_abierta", 0.44),
        (8.0, "taiko_m", 0.72),
        (10.5, "parche_2", 0.43),
    ),
    (
        (0.0, "taiko_m", 0.78),
        (2.5, "tabla_grave", 0.52),
        (3.5, "tabla_dedo", 0.38),
        (4.0, "tambor_profundo", 0.74),
        (6.5, "africa_3", 0.48),
        (8.0, "taiko_m", 0.77),
        (10.0, "tabla_seca", 0.44),
        (11.5, "taiko_p", 0.59),
    ),
    (
        (0.0, "tambor_profundo", 0.63),
        (4.0, "tabla_grave", 0.39),
        (8.0, "taiko_p", 0.58),
    ),
    (
        (0.0, "taiko_m", 0.70),
        (2.5, "tabla_abierta", 0.49),
        (4.0, "tambor_profundo", 0.70),
        (7.0, "parche_3", 0.35),
        (8.0, "taiko_m", 0.76),
        (10.5, "africa_3", 0.49),
    ),
    (
        (0.0, "bombo_f", 0.75),
        (1.5, "tabla_grave", 0.52),
        (3.0, "taiko_p", 0.63),
        (4.0, "taiko_f", 0.79),
        (6.5, "africa_1", 0.51),
        (8.0, "tambor_profundo", 0.75),
        (9.5, "tabla_abierta", 0.54),
        (11.0, "taiko_m", 0.69),
    ),
    (
        (0.0, "taiko_m", 0.76),
        (3.0, "tabla_grave", 0.44),
        (4.0, "tambor_profundo", 0.69),
        (6.5, "tabla_seca", 0.36),
        (8.0, "taiko_p", 0.61),
        (11.0, "madera_1", 0.34),
    ),
)


def chaman():
    p = Pieza("CHAMAN", 72, 4, semilla=23)

    armonias = (
        ("G", "G", "G"),
        ("G", "G", "Ab"),
        ("G", "G", "Eb"),
        ("G", "Ab", "G"),
        ("Eb", "Eb", "F"),
        ("G", "G", "Ab"),
        ("Eb", "F", "G"),
        ("G", "Ab", "G"),
    )

    for bloque, acordes in enumerate(armonias):
        t = bloque * 12

        percusion(p, t, RITUAL[bloque])

        if acordes[0] == acordes[1]:
            pedal(p, t + 0.6, 6.95, acordes[0], 0.54)
        else:
            pedal(p, t + 0.5, 3.1, acordes[0], 0.52)
            pedal(p, t + 4.3, 3.4, acordes[1], 0.54)

        pedal(p, t + 8.4, 3.0, acordes[2], 0.52)

        # Sonajas de distinta longitud, sin pulso mecanico continuo.
        p.golpe("sonaja_1", t + 1.75, 0.27)
        p.golpe("sonaja_2", t + 5.25, 0.24)

        if bloque != 4:
            p.golpe("sonajero", t + 9.5, 0.43)

        if bloque in (2, 3, 5, 6):
            p.golpe("sonaja_1", t + 7.5, 0.30)

    p.golpe("gong_p", 0, 0.61)
    p.golpe("plato_roce", 10.5, 0.30)
    p.golpe("gong_medio", 36, 0.57)
    p.golpe("gong_p", 48, 0.49)
    p.golpe("gong_f", 72, 0.68)

    # Invocacion. Las voces se incorporan una tras otra.
    frase(p, "coro_uommm", 0, (
        (0.0, 7.25, 43, 0.60),
        (9.0, 2.60, 43, 0.53),
    ))
    frase(p, "coro_huuu", 0, (
        (3.0, 4.80, 38, 0.53),
    ))
    frase(p, "ragdung", 0, (
        (0.0, 4.5, 43, 0.72),
    ))
    frase(p, "coro_grave", 0, (
        (8.0, 2.6, 43, 0.42),
    ))

    frase(p, "coro_uommm", 12, (
        (0.0, 6.8, 43, 0.55),
        (8.0, 3.3, 44, 0.58),
    ))

    # Primera exposicion del lamento del duduk.
    frase(p, "duduk", 12, (
        (1.0, 2.10, 62, 0.76),
        (3.10, 0.22, 63, 0.69),
        (3.32, 0.82, 62, 0.77),
        (4.25, 1.45, 60, 0.73),
        (6.0, 1.80, 58, 0.71),
        (8.5, 0.28, 55, 0.68),
        (8.78, 2.20, 56, 0.75),
    ))

    frase(p, "violines_tremolo", 12, (
        (5.0, 2.75, 67, 0.47),
        (8.0, 3.70, 68, 0.51),
    ))

    # Respuesta de los hombres y el cuerno de ritual.
    frase(p, "ragdung", 24, (
        (0.0, 5.25, 43, 0.68),
        (8.0, 3.25, 39, 0.70),
    ))
    frase(p, "coro_huuu", 24, (
        (1.5, 5.75, 43, 0.56),
        (8.5, 3.0, 39, 0.54),
    ))
    frase(p, "violines_tremolo", 24, (
        (3.5, 4.30, 62, 0.48),
        (8.0, 3.65, 63, 0.54),
    ))

    # Friccion de sol y la bemol.
    frase(p, "coro_uommm", 36, (
        (0.0, 3.65, 43, 0.63),
        (4.0, 3.75, 44, 0.68),
        (8.0, 3.60, 43, 0.65),
    ))
    frase(p, "coro_huuu", 36, (
        (5.5, 2.65, 43, 0.52),
        (9.0, 2.65, 38, 0.56),
    ))
    frase(p, "violines_tremolo", 36, (
        (0.5, 3.45, 67, 0.51),
        (4.0, 3.85, 68, 0.58),
        (8.0, 3.75, 67, 0.63),
    ))
    frase(p, "ragdung", 36, (
        (0.0, 3.7, 43, 0.72),
        (8.0, 3.45, 38, 0.77),
    ))

    # Descanso. La oracion pierde fuerza.
    frase(p, "coro_grave", 48, (
        (0.0, 2.9, 39, 0.41),
        (4.5, 2.6, 46, 0.37),
        (8.0, 2.9, 41, 0.43),
    ))
    frase(p, "coro_huuu", 48, (
        (1.5, 5.6, 39, 0.51),
        (8.75, 2.8, 41, 0.53),
    ))

    frase(p, "duduk", 48, (
        (2.0, 2.45, 63, 0.72),
        (4.75, 0.23, 65, 0.65),
        (4.98, 1.38, 63, 0.74),
        (7.0, 0.85, 62, 0.68),
        (8.5, 2.55, 65, 0.75),
    ))

    # Reaparicion del lamento en registro mas agudo.
    frase(p, "duduk", 60, (
        (0.5, 2.15, 67, 0.77),
        (2.65, 0.20, 68, 0.73),
        (2.85, 0.95, 67, 0.78),
        (4.0, 1.75, 65, 0.75),
        (6.0, 1.55, 62, 0.74),
        (8.5, 2.75, 63, 0.76),
    ))
    frase(p, "coro_uommm", 60, (
        (0.0, 7.45, 43, 0.63),
        (8.0, 3.6, 44, 0.65),
    ))
    frase(p, "violines_tremolo", 60, (
        (4.0, 3.85, 67, 0.52),
        (8.0, 3.50, 68, 0.59),
    ))

    # La ceremonia alcanza su punto mas violento.
    frase(p, "ragdung", 72, (
        (0.0, 3.45, 39, 0.72),
        (4.0, 3.45, 41, 0.76),
        (8.0, 3.70, 43, 0.79),
    ))
    frase(p, "coro_uommm", 72, (
        (0.5, 3.25, 39, 0.69),
        (4.5, 3.25, 41, 0.72),
        (8.0, 3.55, 43, 0.76),
    ))
    frase(p, "coro", 72, (
        (2.0, 1.70, 70, 0.55),
        (5.5, 2.25, 65, 0.61),
        (9.0, 2.60, 67, 0.66),
    ))
    frase(p, "violines_tremolo", 72, (
        (0.0, 3.80, 63, 0.55),
        (4.0, 3.80, 65, 0.60),
        (8.0, 3.45, 68, 0.65),
    ))

    # Ultima respiracion. La bemol cae de nuevo sobre sol.
    frase(p, "duduk", 84, (
        (0.5, 2.45, 62, 0.76),
        (3.25, 0.55, 60, 0.70),
        (4.0, 1.70, 63, 0.73),
        (6.0, 1.45, 56, 0.72),
        (8.0, 3.1, 55, 0.75),
    ))
    frase(p, "coro_huuu", 84, (
        (0.0, 3.8, 43, 0.56),
        (4.5, 3.2, 44, 0.58),
    ))
    frase(p, "coro_uommm", 84, (
        (8.0, 3.50, 43, 0.60),
    ))

    for destino, instrumento, fuerza in (
        (24, "bombo_crece_corto", 0.45),
        (36, "bombo_crece_medio", 0.60),
        (60, "bombo_crece_corto", 0.48),
        (72, "bombo_crece_largo", 0.72),
        (72, "plato_crece", 0.49),
    ):
        redoble(p, instrumento, destino, fuerza)

    return p


# ============================================================
# GENERAL
# 96 BPM - 4/4 - 32 compases
# ============================================================

MARCHAS = (
    (
        (0.0, "bombo_f", 0.85),
        (1.0, "caja_f", 0.52),
        (2.5, "timbal_f", 0.66),
        (3.5, "caja_f", 0.43),
    ),
    (
        (0.0, "timbal_mp", 0.61),
        (1.0, "caja_f", 0.48),
        (2.0, "taiko_m", 0.68),
        (3.0, "caja_f", 0.59),
    ),
    (
        (0.0, "bombo2_f", 0.87),
        (1.5, "caja_f", 0.53),
        (2.0, "timbal_f", 0.74),
        (3.25, "caja_f", 0.39),
        (3.75, "caja_f", 0.47),
    ),
    (
        (0.0, "taiko_f", 0.78),
        (1.0, "caja_f", 0.58),
        (2.5, "timbal_seco", 0.69),
    ),
    (
        (0.0, "tambor_profundo", 0.66),
        (2.0, "caja_f", 0.43),
    ),
    (
        (0.0, "bombo_seco", 0.78),
        (1.5, "timbal_seco", 0.62),
        (3.0, "caja_f", 0.51),
    ),
    (
        (0.0, "bombo_f", 0.90),
        (1.0, "caja_f", 0.60),
        (1.5, "caja_f", 0.42),
        (2.0, "timbal_f", 0.73),
        (3.0, "taiko_m", 0.70),
    ),
    (
        (0.0, "taiko_f", 0.80),
        (1.0, "caja_f", 0.51),
        (2.0, "timbal_f", 0.63),
        (3.5, "caja_f", 0.46),
    ),
)

BLOQUES_GENERAL = (
    (
        ("D", "D", "Bb", "C"),
        ("R.rqRrG.", "RrqrR.gq", "R.rqGrR.", "Rrq.G.q."),
        (0, 1, 2, 3),
        0.01,
    ),
    (
        ("D", "D", "Eb", "Eb"),
        ("Or.Rr.gq", "RrqR.gr.", "RrArR.q.", "Rg.RrA.."),
        (1, 0, 3, 5),
        0.025,
    ),
    (
        ("G", "G", "Eb", "F"),
        ("RrqrR.gq", "R.rqGrR.", "RrqRr.g.", "R.rqRr.q"),
        (2, 1, 7, 3),
        0.035,
    ),
    (
        ("D", "D", "Eb", "Eb"),
        ("OrArRrG.", "RrqR.gr.", "RrQrR.a.", "RrqrGrA."),
        (6, 3, 2, 7),
        0.045,
    ),
    (
        ("D", "D", "D", "D"),
        (None, "O.r.....", None, "R...Gr.."),
        (4, 5, 4, 1),
        -0.02,
    ),
    (
        ("A", "A", "F", "G"),
        ("R.rqRrgq", "RrqrG.r.", "Orq.RrG.", "RrqR.rq."),
        (0, 2, 1, 7),
        0.04,
    ),
    (
        ("D", "D", "Bb", "C"),
        ("OrqrRrGq", "RrqRrqGr", "RrQrRrag", "RrqrG.q."),
        (6, 2, 7, 6),
        0.06,
    ),
    (
        ("D", "D", "Bb", "C"),
        ("RrArRrgq", "RrqRr.G.", "R.rqGrqr", "RrrqG.r."),
        (2, 7, 0, 3),
        0.03,
    ),
)


def general():
    p = Pieza("GENERAL", 96, 4, semilla=37)

    for bloque, (acordes, figuras, marcha, dinamica) in enumerate(
            BLOQUES_GENERAL):
        t = bloque * 16

        for c, (acorde, figura, patron) in enumerate(
                zip(acordes, figuras, marcha)):
            b = t + 4 * c

            if figura:
                ostinato(p, b, acorde, figura, dinamica)

            percusion(p, b, MARCHAS[patron])

        if bloque in (0, 1, 2, 3, 5, 7):
            pedal(p, t + 0.85, 6.5, acordes[0], 0.54)
            pedal(p, t + 8.5, 2.95, acordes[2], 0.54)
            pedal(p, t + 12.5, 2.8, acordes[3], 0.52)

        elif bloque == 6:
            pedal(p, t + 4.5, 2.85, "D", 0.56)

    p.golpe("gong_medio", 0, 0.61)

    # Parte 1. Exposicion de los trombones.
    motivo_general(p, "trombones", 0, 50)
    frase(p, "trompas", 0, (
        (5.5, 2.1, 57, 0.67),
        (13.5, 2.0, 55, 0.72),
    ))

    # Parte 2. Respuesta desde el interior del canon.
    frase(p, "trombones_suaves", 16, (
        (0.0, 6.4, 38, 0.60),
        (8.0, 6.1, 39, 0.67),
    ))
    frase(p, "trompas", 16, (
        (2.0, 2.3, 57, 0.76),
        (4.5, 2.4, 58, 0.80),
        (8.0, 4.0, 58, 0.74),
    ))
    frase(p, "cuerno_africano", 16, (
        (12.0, 3.0, 70, 0.69),
    ))

    # Parte 3. El motivo se transporta a sol.
    motivo_general(
        p, "trombones", 32, 43,
        MOTIVO_MARCHA_VARIADO,
        dinamica=-0.015,
    )
    frase(p, "trompas", 32, (
        (6.0, 2.9, 62, 0.70),
        (10.0, 3.2, 63, 0.73),
        (13.5, 2.0, 60, 0.75),
    ))

    # Parte 4. Fragmentacion del motivo frigio.
    frase(p, "trombones", 48, (
        (0.0, 2.2, 38, 0.78),
        (2.5, 1.2, 39, 0.80),
        (4.0, 3.5, 38, 0.80),
        (8.0, 6.6, 39, 0.78),
    ))
    frase(p, "trompas", 48, (
        (1.0, 5.5, 57, 0.66),
        (10.0, 4.3, 58, 0.73),
    ))
    frase(p, "ragdung", 48, (
        (12.0, 3.3, 39, 0.62),
    ))

    # Parte 5. Marcha desnuda, como si esperara una orden.
    frase(p, "pedal_alpino", 64, (
        (0.0, 7.5, 26, 0.54),
        (8.0, 7.1, 26, 0.58),
    ))
    frase(p, "coro_grave", 64, (
        (0.0, 2.4, 38, 0.42),
        (8.0, 2.7, 38, 0.44),
    ))
    frase(p, "trombones_suaves", 64, (
        (4.0, 3.0, 38, 0.59),
        (11.0, 3.8, 39, 0.64),
    ))

    # Parte 6. Nueva tonalidad modal.
    motivo_general(
        p, "trombones", 80, 45,
        MOTIVO_MARCHA_VARIADO,
    )
    frase(p, "trompas", 80, (
        (4.0, 2.75, 64, 0.69),
        (9.5, 2.8, 60, 0.72),
        (13.0, 2.6, 62, 0.77),
    ))

    # Parte 7. Regreso del motivo principal con mayor peso.
    motivo_general(p, "trombones", 96, 50, dinamica=0.025)
    frase(p, "trompas", 96, (
        (0.75, 2.8, 57, 0.72),
        (5.0, 2.35, 62, 0.76),
        (9.0, 2.7, 58, 0.78),
        (13.0, 2.6, 60, 0.79),
    ))
    frase(p, "coro_uommm", 96, (
        (1.5, 5.6, 38, 0.57),
        (9.0, 2.5, 46, 0.59),
        (12.5, 2.7, 36, 0.61),
    ))
    p.golpe("gong_f", 96, 0.69)

    # Parte 8. El motivo pierde su segunda nota;
    # queda pendiente la resolucion del reinicio.
    frase(p, "trombones", 112, (
        (0.0, 3.2, 50, 0.79),
        (4.0, 3.0, 39, 0.77),
        (8.0, 3.4, 46, 0.76),
        (12.0, 2.8, 48, 0.74),
    ))
    frase(p, "trompas", 112, (
        (2.0, 4.6, 57, 0.71),
        (9.0, 2.7, 53, 0.72),
    ))
    frase(p, "cuerno_africano", 112, (
        (12.0, 3.1, 67, 0.71),
    ))

    # Gritos colectivos, anticipados para que el acento
    # de la grabacion coincida con el paso de la tropa.
    llamadas = (
        (4, "grito_hu", 0.55, -1),
        (12, "grito_ha", 0.52, 0),
        (16, "grito_hu", 0.58, -2),
        (24, "grito_ha", 0.57, 0),
        (32, "grito_hu", 0.59, -1),
        (40, "grito_ha", 0.57, 1),
        (48, "grito_hu", 0.65, -2),
        (54, "grito_ho", 0.52, 0),
        (60, "grito_ha", 0.60, 0),
        (72, "grito_hu", 0.42, -2),
        (80, "grito_ha", 0.61, 0),
        (88, "grito_hu", 0.58, -1),
        (96, "grito_ha", 0.67, -1),
        (102, "grito_hu", 0.61, -2),
        (108, "grito_ha", 0.64, 0),
        (112, "grito_hu", 0.62, -1),
        (124, "grito_ha", 0.57, 0),
    )

    for destino, nombre, fuerza, tono in llamadas:
        tropa(p, destino, nombre, fuerza, tono)

    p.golpe("caja_triple", 30.75, 0.48)
    p.golpe("caja_triple", 62.50, 0.46)
    p.golpe("caja_triple", 94.50, 0.55)
    p.golpe("timbal_triple", 118.75, 0.64)

    for destino, instrumento, fuerza in (
        (32, "timbal_crece", 0.59),
        (48, "bombo_crece_medio", 0.65),
        (80, "bombo_crece_corto", 0.62),
        (96, "bombo_crece_largo", 0.71),
        (96, "plato_crece", 0.53),
        (128, "timbal_crece", 0.60),
    ):
        redoble(p, instrumento, destino, fuerza)

    return p


# ============================================================
# CAUDILLO
# 144 BPM - 3/4 - 64 compases
# ============================================================

# Cada patron contiene dos compases.
# Los acentos 0-2-4 atraviesan la division ternaria 0-3.
TAMBORES_TERNARIOS = (
    (
        (0.0, "taiko_f", 0.88),
        (2.0, "taiko_m", 0.76),
        (3.0, "timbal_f", 0.62),
        (4.0, "taiko_f", 0.82),
    ),
    (
        (0.0, "bombo_f", 0.85),
        (1.5, "africa_1", 0.46),
        (2.0, "taiko_m", 0.72),
        (3.0, "timbal_seco", 0.64),
        (4.0, "taiko_m", 0.74),
        (5.5, "taiko_p", 0.54),
    ),
    (
        (0.0, "taiko_f", 0.86),
        (2.0, "timbal_f", 0.68),
        (3.0, "bombo_seco", 0.72),
        (4.0, "taiko_f", 0.87),
        (5.25, "africa_3", 0.47),
    ),
    (
        (0.0, "tambor_profundo", 0.76),
        (1.5, "taiko_p", 0.60),
        (3.0, "taiko_f", 0.84),
        (5.0, "timbal_f", 0.70),
    ),
    (
        (0.0, "taiko_f", 0.90),
        (1.0, "taiko_m", 0.65),
        (2.0, "bombo_f", 0.81),
        (3.0, "timbal_f", 0.72),
        (4.0, "taiko_f", 0.89),
        (5.5, "taiko_p", 0.64),
    ),
    (
        (0.0, "bombo2_f", 0.86),
        (2.0, "taiko_f", 0.80),
        (3.0, "timbal_seco", 0.69),
        (4.5, "taiko_m", 0.73),
        (5.5, "africa_2", 0.51),
    ),
    (
        (0.0, "taiko_m", 0.77),
        (2.0, "taiko_f", 0.84),
        (3.0, "timbal_f", 0.66),
        (4.0, "bombo_f", 0.82),
    ),
    (
        (0.0, "bombo_f", 0.92),
        (1.5, "taiko_m", 0.72),
        (2.0, "taiko_f", 0.83),
        (3.0, "timbal_f", 0.75),
        (4.0, "taiko_f", 0.91),
        (5.0, "timbal_seco", 0.72),
    ),
    (
        (0.0, "taiko_f", 0.88),
        (2.0, "taiko_f", 0.84),
        (3.0, "bombo_f", 0.84),
        (4.0, "timbal_f", 0.71),
    ),
)



BLOQUES_CAUDILLO = {
    # Armonia, arco, tambores, instrumento e intensidad.
    0: (
        ("D", "D", "Bb", "C"),
        ("R.rqR.qrGr.r", "Orq.Rr.gR.aq",
         "Rr.qGr.rR.qr", "R.qrRr.gR.a."),
        (0, 2, 1, 4),
        "cuerdas_marcato", -0.11,
    ),
    1: (
        ("A", "A", "F", "G"),
        ("Rrq.Rr.gRrqr", "R.qrGr.qRra.",
         "OrqrRr.gR.qr", "Rrq.R.aqGr.r"),
        (3, 5, 0, 6),
        "chelos", -0.16,
    ),
    2: (
        ("G", "G", "Eb", "F"),
        ("R.q.R.r.G.q.", "Rr.qR...Gr.q",
         "R.aqR.g.R.qr", "O.qrGr.rR.a."),
        (6, 1, 5, 2),
        "cuerdas_marcato", -0.13,
    ),
    3: (
        ("D", "D", "Eb", "Eb"),
        ("RrArR.qrGr.q", "Or.rRra.R.qr",
         "RrqrAr.gRr.a", "R.qrGrqrAr.r"),
        (4, 7, 2, 8),
        "cuerdas_marcato", -0.10,
    ),
    6: (
        ("D", "D", "Bb", "C"),
        ("OrqrRrAgRrqr", "RrqrGrqrOr.a",
         "RrQrRragGrqr", "RrqRrqGrRra."),
        (7, 4, 8, 7),
        "cuerdas_marcato", -0.10,
    ),
    7: (
        ("D", "D", "Bb", "C"),
        ("R.rqArqrGr.r", "OrqrRr.gR.qr",
         "RrQrGr.rRrag", "Rrq.R.qrGr.a"),
        (8, 6, 4, 0),
        "cuerdas_marcato", -0.11,
    ),
}


def caudillo():
    p = Pieza("CAUDILLO", 144, 3, semilla=53, segundos=80)

    for bloque, (acordes, figuras, tambores, instrumento,
                 dinamica) in BLOQUES_CAUDILLO.items():
        t = bloque * 24

        for c, (acorde, figura, tambor) in enumerate(
                zip(acordes, figuras, tambores)):
            b = t + c * 6

            percusion(p, b, TAMBORES_TERNARIOS[tambor])
            pedal(p, b + 0.25, 5.45, acorde, 0.56)

            if instrumento == "chelos":
                ostinato(p, b, acorde, figura, dinamica)
            else:
                for paso, simbolo in enumerate(figura):
                    if simbolo == ".":
                        continue

                    midi = ALTURAS[acorde][simbolo.lower()] + 12
                    if midi < 55:
                        midi += 12

                    acento = simbolo.isupper()
                    fuerza = (0.75 if acento else 0.65) + dinamica
                    dura = 0.43 if acento else 0.29

                    p.nota(
                        instrumento,
                        b + paso * 0.5,
                        dura,
                        midi,
                        min(0.65, fuerza),
                    )

    # Parte 1. Exposicion aumentada y canon a la octava.
    motivo_general(
        p, "trombones", 0, 50,
        MOTIVO_TERNARIO, dinamica=0.025,
    )
    motivo_general(
        p, "trompas", 3, 62,
        MOTIVO_TERNARIO,
    )
    frase(p, "coro_uommm", 0, (
        (0.0, 5.5, 38, 0.58),
        (6.0, 5.5, 38, 0.53),
        (12.0, 5.6, 46, 0.59),
        (18.0, 4.9, 36, 0.60),
    ))
    p.golpe("gong_f", 0, 0.75)

    # Parte 2. Transporte a la y cambio del orden del canon.
    motivo_general(
        p, "trompas", 24, 57,
        MOTIVO_TERNARIO_VARIADO, dinamica=0.015,
    )
    motivo_general(
        p, "trombones", 27, 45,
        MOTIVO_TERNARIO,
    )
    frase(p, "coro_grave", 24, (
        (0.5, 5.0, 45, 0.49),
        (9.0, 2.5, 45, 0.52),
        (12.0, 5.5, 41, 0.58),
        (18.0, 5.1, 43, 0.62),
    ))

    # Parte 3. El coro toma el motivo transportado a sol.
    motivo_general(
        p, "trombones", 48, 43,
        MOTIVO_TERNARIO_VARIADO,
    )
    motivo_general(
        p, "coro", 51, 67,
        MOTIVO_TERNARIO, dinamica=-0.04,
    )
    frase(p, "trompas", 48, (
        (1.0, 4.4, 62, 0.54),
        (8.0, 3.0, 62, 0.56),
        (13.5, 4.0, 58, 0.61),
        (20.0, 3.2, 60, 0.63),
    ))

    # Parte 4. Fragmentacion y expansion de la segunda menor.
    frase(p, "trombones", 72, (
        (0.0, 2.45, 50, 0.80),
        (3.0, 2.55, 51, 0.81),
        (6.0, 2.45, 50, 0.80),
        (9.0, 2.55, 51, 0.84),
        (12.0, 5.5, 39, 0.78),
        (18.0, 4.9, 38, 0.79),
    ))
    frase(p, "trompas", 72, (
        (2.0, 2.6, 62, 0.76),
        (6.0, 2.8, 63, 0.80),
        (10.0, 1.65, 62, 0.78),
        (12.0, 5.4, 63, 0.79),
        (18.0, 4.8, 58, 0.76),
    ))
    frase(p, "coro", 72, (
        (0.0, 5.6, 69, 0.56),
        (6.0, 5.4, 70, 0.60),
        (12.0, 5.7, 75, 0.63),
        (18.0, 5.3, 70, 0.65),
    ))

    # Parte 5. Pedal, respiracion del coro y latido.
    pedal(p, 96, 11.65, "D", 0.51)
    pedal(p, 108, 11.65, "D", 0.47)

    frase(p, "coro_uommm", 96, (
        (0.0, 5.4, 38, 0.48),
        (6.0, 5.5, 39, 0.46),
        (12.0, 8.4, 38, 0.50),
    ))
    frase(p, "coro_huuu", 96, (
        (3.0, 5.5, 45, 0.32),
        (15.0, 7.6, 38, 0.36),
    ))

    for tiempo, fuerza in (
        (0, 0.45), (6, 0.41), (12, 0.43), (18, 0.46),
    ):
        p.golpe("bombo_mp", 96 + tiempo, fuerza)
        p.golpe("tambor_profundo", 96 + tiempo + 0.75,
                fuerza * 0.72)

    # Parte 6. El latido se acelera y el coro recupera altura.
    frase(p, "pedal_alpino", 120, (
        (0.0, 11.6, 27, 0.49),
        (12.0, 11.6, 26, 0.56),
    ))
    frase(p, "coro_grave", 120, (
        (0.0, 5.5, 39, 0.45),
        (6.0, 5.5, 39, 0.49),
        (12.0, 5.45, 38, 0.53),
        (18.0, 5.5, 38, 0.58),
    ))
    frase(p, "coro", 120, (
        (3.0, 5.3, 63, 0.38),
        (9.0, 2.5, 64, 0.43),
        (12.0, 5.4, 63, 0.48),
        (18.0, 5.6, 69, 0.58),
    ))

    for tiempo in range(0, 24, 3):
        fuerza = 0.38 + tiempo * 0.009
        p.golpe("bombo_mp", 120 + tiempo, fuerza)
        p.golpe("tambor_profundo", 120 + tiempo + 0.75,
                fuerza * 0.75)

    # Parte 7. Climax. El motivo pasa a las trompetas.
    motivo_general(
        p, "trombones", 144, 50,
        MOTIVO_TERNARIO_VARIADO, dinamica=0.05,
    )
    motivo_general(
        p, "trompetas", 147, 62,
        MOTIVO_TERNARIO, dinamica=0.07,
    )
    frase(p, "coro", 144, (
        (0.0, 5.7, 69, 0.65),
        (6.0, 5.5, 74, 0.63),
        (12.0, 5.6, 70, 0.65),
        (18.0, 5.5, 72, 0.64),
    ))

    p.golpe("gong_f", 144, 0.83)
    p.golpe("plato_choque", 156, 0.76)

    # Parte 8. Regreso del canon y cadencia abierta hacia re.
    motivo_general(
        p, "trombones", 168, 50,
        MOTIVO_TERNARIO_VARIADO, dinamica=0.035,
    )
    motivo_general(
        p, "trompas", 171, 62,
        MOTIVO_TERNARIO, dinamica=0.025,
    )
    frase(p, "coro", 168, (
        (0.0, 5.5, 74, 0.64),
        (6.0, 5.4, 69, 0.60),
        (12.0, 5.6, 70, 0.62),
        (18.0, 5.5, 72, 0.64),
    ))

    for destino, grito, fuerza, tono in (
        (12, "grito_hu", 0.58, -2),
        (24, "grito_ha", 0.62, -1),
        (42, "grito_ho", 0.54, -1),
        (66, "grito_hu", 0.59, -2),
        (78, "grito_ha", 0.65, 0),
        (90, "grito_ho", 0.61, -2),
        (150, "grito_ha", 0.75, -1),
        (162, "grito_hu", 0.70, -2),
        (180, "grito_ha", 0.64, -1),
    ):
        tropa(p, destino, grito, fuerza, tono)

    for destino, instrumento, fuerza in (
        (24, "bombo_crece_corto", 0.58),
        (48, "timbal_crece", 0.61),
        (72, "bombo_crece_medio", 0.64),
        (156, "plato_crece", 0.68),
        (168, "timbal_crece", 0.68),
        (192, "bombo_crece_corto", 0.62),
    ):
        redoble(p, instrumento, destino, fuerza)

    return p


# ============================================================
# ENTRADA
# 96 BPM - 4/4 - 10 segundos
# ============================================================

def entrada():
    p = Pieza("ENTRADA", 96, 4, semilla=71, segundos=10)

    frase(p, "ragdung", 0, (
        (0.0, 3.8, 38, 0.72),
        (4.5, 3.1, 39, 0.76),
        (8.0, 2.7, 38, 0.81),
        (11.0, 2.75, 38, 0.87),
    ))

    frase(p, "trompa_alpina", 0, (
        (1.5, 2.4, 45, 0.53),
        (5.0, 2.5, 46, 0.65),
        (8.5, 2.0, 45, 0.76),
        (11.0, 2.75, 50, 0.85),
    ))

    frase(p, "cuerno_africano", 0, (
        (3.0, 0.8, 69, 0.38),
        (6.0, 1.5, 70, 0.67),
        (9.0, 1.4, 69, 0.77),
        (11.5, 2.2, 74, 0.88),
    ))

    percusion(p, 0, (
        (0.0, "tambor_profundo", 0.43),
        (2.5, "taiko_p", 0.47),
        (4.0, "tambor_profundo", 0.55),
        (6.0, "taiko_m", 0.62),
        (7.5, "timbal_mp", 0.64),
        (8.5, "taiko_m", 0.70),
        (9.5, "taiko_f", 0.74),
        (10.5, "timbal_f", 0.78),
        (11.5, "taiko_f", 0.82),
        (12.5, "timbal_seco", 0.86),
        (13.0, "taiko_f", 0.89),
        (13.5, "taiko_m", 0.90),
    ))

    redoble(p, "bombo_crece_medio", 14, 0.82)

    # Golpe final y silencio.
    p.golpe("bombo_seco", 14, 0.98)

    return p


if __name__ == "__main__":
    carpeta = MOD / "_work/Data/Sound/SFX"
    carpeta.mkdir(parents=True, exist_ok=True)

    for crear, prefijo in (
        (oleada, "TD_OLEADA"),
        (chaman, "TD_CHAMAN"),
        (general, "TD_GENERAL"),
        (caudillo, "TD_CAUDILLO"),
        (entrada, "TD_TAMBORES"),
    ):
        p = crear()
        p.escribir(carpeta, prefijo)
        print(f"{prefijo}: {len(p.notas)} notas")
