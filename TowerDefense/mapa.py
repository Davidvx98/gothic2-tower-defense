"""Convierte el dibujo MAPA en la malla (.3ds) y el mundo sin compilar (.zen) de Gothic 2.

Uso:  python mapa.py      (escribe los archivos y los comprueba)

  #  ladera      .  hierba      =  camino       T  base de torre
  ,  hierba sin ondular            +  suelo de piedra de la base
  W  muralla entre el campo de batalla (izquierda) y la base (derecha)       X  torreon de la puerta
  S  boca de la cueva de los orcos        N  meta, junto al lider
Los personajes y los edificios van en PUNTOS.
"""
import collections
import functools
import math
import re
import runpy
import struct
import sys
from pathlib import Path

MAPA = """
#######################
#.,.S,,,,,..,,,.W,,,,,#
#.===.,,,,T.,,,.W,,,,,#
#.=.T.======.T..W,+++,#
#.=====.T..=....X,+++,#
#...T.T....=T=N,+++++,#
#.==========.=..X,+++,#
#.=.T...T...T=..W,+++,#
#.=====...T..=.,W,,,,,#
#...T.========.,W,,,,,#
#######################
""".split()

CELDA = 400          # cm por casilla: es lo que mide de ancho el camino
PASO = 100           # cm entre vertices en las curvas del camino y en la muralla
LOSA = 200           # y en lo demas. No mas fino: por cada hechizo que vuela, el motor repasa todos los trozos de suelo cercanos
ALTURA_TORRE, LADO_TORRE = 200, 200
ALTURA_MURO, ALTURA_TORREON = 400, 600      # mas las almenas, de 100
# El motor saca a un NPC al mundo a menos de RADIO_SALIR del jugador y lo retira a mas de RADIO_IA. De fabrica son 4500 y
# 5000, y con eso no cabe la base aparte: los sube TD_AmpliarMundo (TowerDefense.d) con la ayuda de parchear.py.
RADIO_SALIR, RADIO_IA = 12000, 12500
LIMBO = -2000        # altura de un suelo enterrado bajo el campo, donde esconder a un NPC sin alejarlo

# material: (color RGB en mapa.svg, textura original del juego)
MATERIAL = {
    "TD_HIERBA": ((86, 98, 42), "TD_NW_NATURE_WALDBODEN_03.TGA"),
    "TD_HIERBA_PIEDRAS": ((86, 98, 42), "TD_NW_NATURE_PATH_07.TGA"),
    "TD_HIERBA_ROCA": ((86, 98, 42), "TD_NW_NATURE_WBODEN_VAR_03.TGA"),
    "TD_CAMINO": ((130, 105, 80), "TD_NW_NATURE_PATH_06.TGA"),
    "TD_CAMINO_FIN": ((130, 105, 80), "TD_NW_NATURE_PATH_06_END.TGA"),
    "TD_TORRE": ((120, 120, 130), "TD_NW_HARBOUR_WALL_TEST_02.TGA"),
    "TD_TORRE_SUELO": ((120, 120, 130), "TD_NW_CITY_STONEGROUND_01.TGA"),
    "TD_ROCA": ((85, 80, 75), "TD_NW_NATURE_STEIN_08.TGA"),
    "TD_ROCA_ALTA": ((85, 80, 75), "TD_NW_SEQ_NATURE_WALLTRANS_04_XL.TGA"),
    "TD_MONTE": ((60, 80, 50), "TD_NW_SEQ_MOUNTAIN_02_XL.TGA"),
    "TD_VALLA": ((140, 110, 80), "NW_MISC_WOODBAR_01.TGA"),
    "TD_NEGRO": ((0, 0, 0), "BLACK.TGA"),
    "TD_CUEVA": ((130, 105, 80), "TD_NW_NATURE_PATH_07.TGA"),
}
DE_CASILLA = {"#": "TD_ROCA", "W": "TD_TORRE", "X": "TD_TORRE", "+": "TD_TORRE_SUELO", "T": "TD_TORRE", "=": "TD_CAMINO", "S": "TD_CAMINO", "N": "TD_CAMINO"}
BLOQUE = 400         # cm que cubre la textura de hierba; sus variantes ocupan casillas enteras y casan por los bordes
VUELTAS = 48         # repeticiones de la textura de roca alrededor del campo

# Laderas: anillos alrededor del campo, de dentro afuera. Distancia al campo y altura (cada una con
# su variacion), material de la franja que llega hasta el anillo y cm que cubre su textura (0 = pared).
ANILLOS = (
    (55, 40, 10, 10, "TD_HIERBA", BLOQUE),
    (150, 20, 380, 50, "TD_ROCA", 0),
    (240, 50, 720, 90, "TD_ROCA_ALTA", 0),
    (700, 150, 900, 150, "TD_HIERBA", BLOQUE),
    (1800, 300, 1200, 200, "TD_HIERBA", BLOQUE),
    (4000, 600, 1800, 400, "TD_MONTE", 3500),
    (8000, 1000, 2900, 900, "TD_MONTE", 3500),
)

X_CAMPO, Y_CAMPO = 4200, 1800       # medio ancho y medio alto del campo (lo comprueba comprobar())
BOCAMINA = 3700, 4000     # x del trozo de pared del norte que se pinta de negro: el hueco tras el porche de la mina
CUEVAS = {1: (-3200, -2400), -1: (1400, 1800)}     # lado (1 norte, -1 sur): x de la boca. La de los orcos y el corral
CHOZAS = {"TD_CUARTEL": -1600, "TD_CASA_MAGOS": 700}       # x de cada una; las dos, medio metidas en la ladera del norte
FONDO = 800               # lo que se mete la cueva en la ladera

# Puntos de fuera del dibujo: x, y, altura del suelo y el punto al que se une (CAMINO: el mas cercano del camino)
PUNTOS = {
    "TD_INICIO": (-2800, 2350, 0, "TD_CUEVA_BOCA"),
    "TD_CORRAL": (1600, -2300, 0, "TD_CORRAL_BOCA"), "TD_CORRAL_BOCA": (1600, -1650, 0, "CAMINO"),
    # Los guardaespaldas patrullan detras del lider; se unen lejos de el para no pasarle por delante
    "TD_GUARDIA_01": (1700, 650, 0, "TD_GUARDIA_02"), "TD_GUARDIA_02": (1640, 390, 0, "TD_GUARDIA_03"),
    "TD_GUARDIA_03": (1640, -390, 0, "TD_GUARDIA_04"), "TD_GUARDIA_04": (1700, -650, 0, "TD_CAMINO_13"),
    "TD_GUARDIAN": (1400, 0, 0, None), "TD_CHAMAN": (-3600, 1600, 0, None),
    # La base
    "TD_PLAZA": (2600, 0, 0, None), "TD_CAMPO": (1250, 520, 0, None),      # adonde lleva la runa: la muralla, a la mitad
    "TD_MAESTRO": (3050, 0, 0, None), "TD_HERRERO": (3900, 500, 0, None),
    "TD_INVESTIGADOR": (3900, -700, 0, None), "TD_MINERO": (4100, 1500, 0, None),
    "TD_LIMBO": (0, 0, LIMBO, None),
}
for _n, _x in CHOZAS.items():
    PUNTOS |= {_n: (_x + 332, Y_CAMPO, 15, _n + "_BOCA"), _n + "_BOCA": (_x + 332, Y_CAMPO - 480, 0, "CAMINO")}
MIRA = {"TD_PLAZA": (1, 0), "TD_CAMPO": (-0.9, -0.44)}       # hacia donde queda mirando el que salta a ellos; los demas, al norte
JUGADOR = 2600, 0, 90       # donde empieza, y hacia donde mira: al maestro
SALIDAS = "TD_GUARDIA_01", "TD_INICIO", "TD_CORRAL", "TD_CUARTEL", "TD_CASA_MAGOS"      # donde aparecen NPC

RAIZ = Path(__file__).resolve().parent
DATA = RAIZ / "_work" / "Data"
FILAS, COLS = len(MAPA), len(MAPA[0])


def casillas(simbolo):
    return [(f, c) for f in range(FILAS) for c in range(COLS) if MAPA[f][c] == simbolo]


def centro(f, c):
    """Centro de la casilla en ejes de Blender/3DS: x derecha, y arriba en el dibujo."""
    return (c - COLS / 2 + 0.5) * CELDA, (FILAS / 2 - f - 0.5) * CELDA


# ---------------------------------------------------------------- trazado
def trazar_camino():
    """Casillas de S a N en orden. Exige un camino de una casilla de ancho y sin cruces."""
    inicio, meta = casillas("S")[0], casillas("N")[0]
    ruta = [inicio]
    while ruta[-1] != meta:
        f, c = ruta[-1]
        sig = [p for p in ((f + 1, c), (f - 1, c), (f, c + 1), (f, c - 1))
               if MAPA[p[0]][p[1]] in "=N" and p not in ruta]
        assert len(sig) == 1, f"El camino se corta o se bifurca en fila {f}, columna {c}: {sig}"
        ruta.append(sig[0])
    assert len(ruta) == len(casillas("=")) + 2, "Hay casillas '=' que no forman parte del camino"
    return ruta


def waypoints():
    """(puntos, tramos). Un punto es (nombre, x, y, altura del suelo); los del camino y las salidas van conectados.

    Hay un punto en cada casilla del camino: el motor busca la ruta desde el punto mas cercano, y si
    solo los hubiera en las esquinas, a mitad de un tramo seria el de una torre, que no lleva a nada."""
    ruta = trazar_camino()
    esquinas = [b for a, b, d in zip(ruta, ruta[1:], ruta[2:])
                if (b[0] - a[0], b[1] - a[1]) != (d[0] - b[0], d[1] - b[1])]
    nombre = {ruta[0]: "TD_CUEVA_BOCA", ruta[-1]: "TD_NUCLEO"}
    nombre |= {p: f"TD_CAMINO_{i:02}" for i, p in enumerate(esquinas, 1)}
    camino = [(nombre.get(p, f"TD_PASO_{i:02}"), p) for i, p in enumerate(ruta)]
    libres = [(f"TD_TORRE_{i:02}", p) for i, p in enumerate(casillas("T"), 1)]
    puntos = [(n, *centro(*p), ALTURA_TORRE if MAPA[p[0]][p[1]] == "T" else 0) for n, p in camino + libres]
    puntos += [(n, *datos[:3]) for n, datos in PUNTOS.items()]
    tramos = [(i, i + 1) for i in range(len(camino) - 1)]
    lugar = {n: i for i, (n, *_) in enumerate(puntos)}
    for n, (x, y, _, a) in PUNTOS.items():
        if a == "CAMINO":
            tramos.append((lugar[n], min(range(len(camino)), key=lambda i: math.dist((x, y), puntos[i][1:3]))))
        elif a:
            tramos.append((lugar[n], lugar[a]))
    return puntos, tramos


# ---------------------------------------------------------------- malla .3ds
def altura_vertice(x, y):
    """Vertice del campo: a cero junto a camino, torres y personajes; el resto de la hierba ondula."""
    vecinas = {MAPA[int(FILAS / 2 - (y + dy) / CELDA)][int((x + dx) / CELDA + COLS / 2)]
               for dx in (-1, 1) for dy in (-1, 1)}
    return 0 if vecinas - set(".#") else 15 + 15 * math.sin(x / 210 + 1) * math.sin(y / 260)


def borde_campo():
    """El campo va de -X a X y de -Y a Y."""
    return (COLS - 2) * CELDA // 2, (FILAS - 2) * CELDA // 2


def altura_cuadro(x, y):
    """Lo que levanta el cuadro de PASO x PASO con centro en ese punto: bases de torre y muralla. 0 en lo demas."""
    f, c = int(FILAS / 2 - y / CELDA), int(x / CELDA + COLS / 2)
    if not (0 < f < FILAS - 1 and 0 < c < COLS - 1):
        return 0
    s, (cx, cy) = MAPA[f][c], centro(f, c)
    if s == "T":
        return ALTURA_TORRE if max(abs(x - cx), abs(y - cy)) < LADO_TORRE / 2 else 0
    almena = 100 * int(y // PASO % 2)
    if s == "W":
        return ALTURA_MURO + (almena if x < cx else 0) if abs(x - cx) < PASO else 0      # almenas, del lado de los orcos
    if s == "X":
        return ALTURA_TORREON + (almena if abs(x - cx) > PASO else 0)
    return 0


def anillo(k):
    """Vertices del anillo k en sentido antihorario; el 0 es el borde del campo."""
    X, Y = borde_campo()
    borde = [(x, -Y) for x in range(-X, X, LOSA)] + [(X, y) for y in range(-Y, Y, LOSA)]
    borde += [(-x, -y) for x, y in borde]
    if k == 0:
        return [(x, y, altura_vertice(x, y)) for x, y in borde]
    d, dvar, h, hvar = ANILLOS[k - 1][:4]

    def ruido(a, fase):
        return sum(math.sin(n * (a + fase)) for n in (3, 7, 13, 23)) / 4   # entre -1 y 1, cierra la vuelta

    puntos, w = [], min(1, d / 1800)
    for i, (x, y) in enumerate(borde):
        a = i * math.tau / len(borde)
        fuera = d + dvar * ruido(a, k)
        # al pie de la ladera, derecho hacia fuera (las cuevas no se tuercen); los montes del fondo, en abanico
        dx, dy = (p / q * (1 if abs(p) == q else w) for p, q in ((x, X), (y, Y)))
        puntos.append((x + dx * fuera, y + dy * fuera, h + hvar * ruido(a, k + 0.5)))
    return puntos


def en_cueva(borde, i):
    """Si el tramo i del borde del campo es la boca de una cueva."""
    a, b = borde[i], borde[(i + 1) % len(borde)]
    return any(a[1] == b[1] == lado * borde_campo()[1] and x0 <= min(a[0], b[0]) and max(a[0], b[0]) <= x1
               for lado, (x0, x1) in CUEVAS.items())


def uv_camino(ruta, i):
    """UV de la casilla i del camino: u a lo ancho, v a lo largo, girando con la curva."""
    def paso(j):
        (f0, c0), (f1, c1) = ruta[j], ruta[j + 1]
        return c1 - c0, f0 - f1

    cx, cy = centro(*ruta[i])
    ex, ey = paso(max(i - 1, 0))
    sx, sy = paso(min(i, len(ruta) - 2))
    giro = ex * sy - ey * sx    # 1 izquierda, -1 derecha, 0 recto

    def uv(x, y):
        largo = ((x - cx) * ex + (y - cy) * ey) / CELDA + 0.5
        ancho = ((x - cx) * ey - (y - cy) * ex) / CELDA + 0.5
        if not giro:
            return ancho, 1 - largo
        radio = ancho if giro > 0 else 1 - ancho    # el eje de la curva es la esquina interior
        v = 1 - math.atan2(largo, radio) / (math.pi / 2)
        radio = min(math.hypot(largo, radio), 1)
        return (radio if giro > 0 else 1 - radio), v
    return uv


def triangulos():
    """(material, 3 vertices (x, y, z), 3 uv) en sentido antihorario visto desde fuera."""
    def llano(mat, t, escala=BLOQUE):
        # la textura arranca en la esquina del campo, para que los bloques coincidan con las casillas
        return mat, t, [((x + X) / escala, (y + Y) / escala) for x, y, _ in t]

    def hierba(f, c):
        """Variante de hierba, solo en casillas despejadas: a medias se notaria el corte."""
        libre = MAPA[f][c] in ".,"
        return {0: "TD_HIERBA_PIEDRAS", 3: "TD_HIERBA_ROCA"}.get((f * 3 + c * 4) % 7 if libre else 1, "TD_HIERBA")

    def partir(a, b, c, d):
        return (a, b, c), (a, c, d)

    ruta, m, (X, Y) = trazar_camino(), CELDA / 2, borde_campo()
    curvas = {b for a, b, d in zip(ruta, ruta[1:], ruta[2:]) if a[0] != d[0] and a[1] != d[1]}

    def fina(px, py):
        """Si en ese punto las baldosas son de PASO y no de LOSA."""
        return (int(FILAS / 2 - py / CELDA), int(px / CELDA + COLS / 2)) in curvas

    for f in range(1, FILAS - 1):
        for c in range(1, COLS - 1):
            x, y = centro(f, c)
            camino, lado = uv_camino(ruta, ruta.index((f, c))) if (f, c) in ruta else None, PASO if (f, c) in curvas else LOSA
            for i, j in ((x - m + a * lado, y - m + b * lado) for a in range(CELDA // lado) for b in range(CELDA // lado)):
                q = [(i, j), (i + lado, j), (i + lado, j + lado), (i, j + lado)]
                g, k = i + lado / 2, j + lado / 2
                if lado == LOSA:            # donde toca con una casilla fina, un vertice mas a mitad del borde
                    medios = ((g, j), (i + lado, k), (g, j + lado), (i, k))
                    q = [v for e, (px, py) in zip(q, medios) for v in (e, *([(px, py)] if fina(px + (px - g) / 9, py + (py - k) / 9) else []))]
                q = [(px, py, altura_vertice(px, py)) for px, py in q]
                if len(q) > 4:
                    trozos = [((g, k, altura_vertice(g, k)), a, b) for a, b in zip(q, q[1:] + q[:1])]
                else:                       # diagonales en rombo: redondean las curvas del camino
                    trozos = partir(*(q[1:] + q[:1] if (i < x) != (j < y) else q))
                for t in trozos:
                    if MAPA[f][c] == "+":
                        yield llano("TD_TORRE_SUELO", t, 200)
                    elif camino:
                        # un pelo hacia dentro: en el eje de la curva el angulo no esta definido
                        e = [sum(p[n] for p in t) / 3 for n in (0, 1)]
                        uv = [camino(*(p[n] + (e[n] - p[n]) / 100 for n in (0, 1))) for p in t]
                        if {u for u, _ in uv} in ({0}, {1}):
                            yield llano("TD_HIERBA", t)     # la punta exterior de la curva
                        else:
                            yield "TD_CAMINO_FIN" if (f, c) == ruta[-1] else "TD_CAMINO", t, uv
                    else:
                        yield llano(hierba(f, c), t)

    borde = dentro = anillo(0)
    base, medio, techo = (anillo(k) for k in range(3))
    for k, (*_, mat, escala) in enumerate(ANILLOS, 1):
        fuera, n = anillo(k), len(dentro)
        for i in range(n):
            if k < 3 and en_cueva(borde, i):
                continue
            j, a, b = (i + 1) % n, i * VUELTAS / n, (i + 1) * VUELTAS / n
            mina = k == 2 and all(p[1] == Y and BOCAMINA[0] <= p[0] <= BOCAMINA[1] for p in (borde[i], borde[j]))
            medio_x, medio_y = ((dentro[i][n] + dentro[j][n]) / 2 for n in (0, 1))
            if k == 1 and fina(medio_x * 0.99, medio_y * 0.99):
                e = medio_x, medio_y, altura_vertice(medio_x, medio_y)
                for t in ((dentro[i], fuera[i], e), (e, fuera[i], fuera[j]), (e, fuera[j], dentro[j])):
                    yield llano(mat, t, escala)
                continue
            for t, uv in zip(partir(dentro[i], fuera[i], fuera[j], dentro[j]),
                             partir((a, 0), (a, 1), (b, 1), (b, 0))):
                yield llano(mat, t, escala) if escala else ("TD_NEGRO" if mina else mat, t, uv)
        dentro = fuera

    # Cuevas: donde faltan los dos primeros anillos, un tunel de paredes negras
    def atras(p, z):
        return p[0], p[1] + math.copysign(FONDO, p[1]), z

    n = len(borde)
    for i in range(n):
        if not en_cueva(borde, i):
            continue
        j = (i + 1) % n
        q, qj, t, tj = atras(base[i], 0), atras(base[j], 0), atras(base[i], techo[i][2]), atras(base[j], techo[j][2])
        for s in partir(base[i], q, qj, base[j]):
            yield llano("TD_CUEVA", s)
        negras = [*partir(techo[i], techo[j], tj, t), *partir(qj, q, t, tj)]
        if not en_cueva(borde, i - 1):
            negras += [(q, base[i], medio[i]), (q, medio[i], techo[i]), (q, techo[i], t)]
        if not en_cueva(borde, j):
            negras += [(qj, tj, techo[j]), (qj, techo[j], medio[j]), (qj, medio[j], base[j])]
        for s in negras:
            yield llano("TD_NEGRO", s)

    for t in partir(*((x, y, LIMBO) for x, y in ((-X, -Y), (X, -Y), (X, Y), (-X, Y)))):
        yield llano("TD_CUEVA", t)


def altos():
    """Bases de torre y muralla, como piezas posadas en el suelo: (material, 3 vertices, 3 uv), igual que triangulos()."""
    for f, c in ((f, c) for f in range(FILAS) for c in range(COLS) if MAPA[f][c] in "TWX"):
        x, y = centro(f, c)
        for g, k in ((x - 150 + a * PASO, y - 150 + b * PASO) for a in range(4) for b in range(4)):
            h, m = altura_cuadro(g, k), PASO / 2
            if not h:
                continue
            q = [(g - m, k - m, h), (g + m, k - m, h), (g + m, k + m, h), (g - m, k + m, h)]
            for t in (q[:3], (q[0], *q[2:])):
                yield "TD_TORRE_SUELO", tuple(t), [(px / 200 + .5, py / 200 + .5) for px, py, _ in t]
            # las caras, en tramos de PASO: asi casan las almenas
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                p, q = ((g + m * (dx - dy * s), k + m * (dy + dx * s)) for s in (-1, 1))
                for z in range(altura_cuadro(g + dx * PASO, k + dy * PASO), h, PASO):
                    a = (p[0] * -dy + p[1] * dx + PASO) / 200
                    b, z0, z1 = a + PASO / 200, z / 200, (z + PASO) / 200
                    v, uv = ((*p, z), (*q, z), (*q, z + PASO), (*p, z + PASO)), ((a, z0), (b, z0), (b, z1), (a, z1))
                    for n in ((0, 1, 2), (0, 2, 3)):
                        yield "TD_TORRE", tuple(v[i] for i in n), [uv[i] for i in n]


# ---------------------------------------------------------------- vallas del camino
# Empalizada baja a los dos lados: orcos y luchadores no se salen del camino peleando, y se dispara por encima.
VALLA_SEPARA, VALLA_ALTO, VALLA_GRUESO = 40, 72, 12      # cm; separacion desde el borde del camino
PUERTA = 170         # cm a cada lado del paso de las tropas que salen de sus edificios


def lineas_valla():
    """Tramos rectos (p, q) de la valla: el contorno del camino, apartado VALLA_SEPARA y abierto en los pasos."""
    ruta = trazar_camino()[1:-2]          # la boca de la cueva y la explanada del lider, abiertas
    en_ruta, m, s = set(ruta), CELDA / 2, VALLA_SEPARA
    lados = {}                              # (lado, coordenada fija) -> tramos [desde, hasta] a lo largo del otro eje
    for f, c in ruta:
        x, y = centro(f, c)
        for df, dc in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            v = f + df, c + dc
            if v in en_ruta or MAPA[v[0]][v[1]] in "=SN#":
                continue                    # sigue el camino, o ya hay una torre o la ladera
            fijo, eje = (x + dc * (m + s), y) if dc else (y - df * (m + s), x)
            ini, fin = eje - m, eje + m
            for signo in (-1, 1):           # en las esquinas: por fuera se alarga hasta la otra valla, por dentro se acorta
                w = (f - signo, c) if dc else (f, c + signo)
                diagonal = (w[0] + df, w[1] + dc)
                if w not in en_ruta and MAPA[w[0]][w[1]] not in "=SN#":
                    d = s
                elif MAPA[diagonal[0]][diagonal[1]] in "=SN":
                    d = -s
                else:
                    d = 0
                if signo < 0:
                    ini -= d
                else:
                    fin += d
            lados.setdefault((dc != 0, df + dc, round(fijo)), []).append([ini, fin])

    puntos, tramos = waypoints()
    pasos = [(puntos[a][1:3], puntos[b][1:3]) for a, b in tramos if puntos[a][0] in PUNTOS or puntos[b][0] in PUNTOS]
    for (vertical, _, fijo), trozos in sorted(lados.items()):
        unidos = []
        for ini, fin in sorted(trozos):
            if unidos and ini <= unidos[-1][1] + 1:
                unidos[-1][1] = max(fin, unidos[-1][1])
            else:
                unidos.append([ini, fin])
        for a, b in pasos:                  # donde un paso cruza esta linea, una abertura
            i = 0 if vertical else 1
            if (a[i] - fijo) * (b[i] - fijo) < 0:
                k = a[1 - i] + (b[1 - i] - a[1 - i]) * (fijo - a[i]) / (b[i] - a[i])
                unidos = [t for ini, fin in unidos for t in ([ini, min(fin, k - PUERTA)], [max(ini, k + PUERTA), fin])]
        for ini, fin in unidos:
            if fin - ini > 30:
                yield ((fijo, ini), (fijo, fin)) if vertical else ((ini, fijo), (fin, fijo))


def vallas():
    """Los tramos como cajas cerradas de troncos: (material, 3 vertices, 3 uv), igual que triangulos()."""
    g, z0, z1 = VALLA_GRUESO / 2, -15, VALLA_ALTO
    for (ax, ay), (bx, by) in lineas_valla():
        n = max(1, round(math.dist((ax, ay), (bx, by)) / 250))
        for i in range(n):                  # a trozos: el motor ilumina por vertices
            (px, py), (qx, qy) = ((ax + (bx - ax) * k / n, ay + (by - ay) * k / n) for k in (i, i + 1))
            x0, x1, y0, y1 = min(px, qx), max(px, qx), min(py, qy), max(py, qy)
            x0, x1, y0, y1 = (x0 - g, x1 + g, y0, y1) if px == qx else (x0, x1, y0 - g, y1 + g)
            v = [(x, y, z) for z in (z0, z1) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))]
            for a, b, c, d in ((0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7), (4, 5, 6, 7), (3, 2, 1, 0)):
                for t in ((v[a], v[b], v[c]), (v[a], v[c], v[d])):
                    yield "TD_VALLA", t, [((x + y) / 130, (z / 90 if a < 4 and c > 3 else (x - y) / 130)) for x, y, z in t]


@functools.lru_cache(None)
def rejilla():
    """Triangulos vistos desde arriba, repartidos en cuadros de BLOQUE cm para encontrarlos rapido."""
    cuadros = collections.defaultdict(list)
    for _, (a, b, c), _ in [*triangulos(), *altos()]:
        det = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
        if abs(det) < 1:
            continue    # pared vertical
        (x0, x1), (y0, y1) = ((int(min(v) // BLOQUE), int(max(v) // BLOQUE)) for v in list(zip(a, b, c))[:2])
        for i in range(x0, x1 + 1):
            for j in range(y0, y1 + 1):
                cuadros[i, j].append((a, b, c, det))
    return cuadros


def altura_suelo(x, y):
    """Altura (cm) del suelo en un punto cualquiera, en los mismos ejes que centro(). Fuera del mundo, 0."""
    alturas = [0]
    for a, b, c, det in rejilla().get((x // BLOQUE, y // BLOQUE), ()):
        u = ((x - a[0]) * (c[1] - a[1]) - (y - a[1]) * (c[0] - a[0])) / det
        v = ((b[0] - a[0]) * (y - a[1]) - (b[1] - a[1]) * (x - a[0])) / det
        if min(u, v, 1 - u - v) > -1e-6:
            alturas.append(a[2] + u * (b[2] - a[2]) + v * (c[2] - a[2]))
    return max(alturas)


def chunk(ident, *partes):
    cuerpo = b"".join(partes)
    return struct.pack("<HI", ident, 6 + len(cuerpo)) + cuerpo


def texto(s):
    return s.encode("ascii") + b"\0"


def malla_3ds(trozos=None, material=MATERIAL, objeto="TOWERDEFENSE"):
    """Bytes de un .3ds con esos trozos, (material, 3 vertices, 3 uv); si no se dicen, los del mapa entero."""
    indice, caras, por_mat = {}, [], {m: [] for m in material}
    for mat, t, uv in trozos or [*triangulos(), *altos(), *vallas()]:
        por_mat[mat].append(len(caras))
        caras.append([indice.setdefault((*p, *q), len(indice)) for p, q in zip(t, uv)])
    assert len(indice) < 65536, "Demasiados vertices para un solo objeto .3ds"
    verts, uvs = [v[:3] for v in indice], [v[3:] for v in indice]

    materiales = b"".join(
        chunk(0xAFFF, chunk(0xA000, texto(nombre)),
              chunk(0xA020, chunk(0x0011, bytes(rgb))),
              *([chunk(0xA200, chunk(0xA300, texto(tex)))] if tex else []))
        for nombre, (rgb, tex) in material.items())
    grupos = b"".join(
        chunk(0x4130, texto(nombre), struct.pack(f"<H{len(ids)}H", len(ids), *ids))
        for nombre, ids in por_mat.items() if ids)
    malla = chunk(0x4100,
                   chunk(0x4110, struct.pack("<H", len(verts)), *(struct.pack("<3f", *v) for v in verts)),
                   chunk(0x4140, struct.pack("<H", len(uvs)), *(struct.pack("<2f", *t) for t in uvs)),
                   chunk(0x4120, struct.pack("<H", len(caras)), *(struct.pack("<4H", *t, 7) for t in caras), grupos))
    return chunk(0x4D4D, chunk(0x0002, struct.pack("<I", 3)),
                 chunk(0x3D3D, chunk(0x3D3E, struct.pack("<I", 3)), materiales,
                       chunk(0x0100, struct.pack("<f", 1.0)),
                       chunk(0x4000, texto(objeto), malla)))


def mata_3ds():
    """Mata de hierba: tres planos cruzados, por las dos caras. La textura la dibuja hierba.py."""
    trozos, a, h = [], 95, 80
    for giro in (0, 60, 120):
        dx, dy = a * math.cos(math.radians(giro)), a * math.sin(math.radians(giro))
        for s in (1, -1):
            p, q = (-dx * s, -dy * s), (dx * s, dy * s)
            v = (*p, -6), (*q, -6), (*q, h), (*p, h)
            for t, uv in (((v[0], v[1], v[2]), ((0, 0), (1, 0), (1, 1))), ((v[0], v[2], v[3]), ((0, 0), (1, 1), (0, 1)))):
                trozos.append(("TD_MATA", t, uv))
    return malla_3ds(trozos, {"TD_MATA": ((86, 98, 42), "TD_MATA.TGA")}, "TD_MATA")


# ---------------------------------------------------------------- mundo .zen
def mundo_zen():
    lineas, nivel, objetos = [], 0, 0

    def linea(s):
        lineas.append("\t" * nivel + s)

    def abrir(nombre, clase="%", version=0):
        nonlocal nivel, objetos
        indice = 0
        if clase != "%":
            indice, objetos = objetos, objetos + 1
        linea(f"[{nombre} {clase} {version} {indice}]")
        nivel += 1
        return indice

    def cerrar():
        nonlocal nivel
        nivel -= 1
        linea("[]")

    def vob(clase, nombre, visual, pos, estatico, clase_visual="zCMesh", giro=0, ver=False, choca=False, extra=(),
            version=52224, calca=(), lejos=1):
        """giro en grados sobre la vertical; extra: lineas propias de la clase, detras de las de zCVob; calca: de zCDecal."""
        s, c = math.sin(math.radians(giro)), math.cos(math.radians(giro))
        abrir("%", clase if clase == "zCVob" else f"{clase}:zCVob", version)
        for s in ("pack=int:0", "presetName=string:", "bbox3DWS=rawFloat:" + "0 " * 6,
                  "trafoOSToWSRot=raw:" + struct.pack("<9f", c, 0, s, 0, 1, 0, -s, 0, c).hex(),
                  "trafoOSToWSPos=vec3:%g %g %g" % pos, f"vobName=string:{nombre}",
                  f"visual=string:{visual}", f"showVisual=bool:{int(ver)}", "visualCamAlign=enum:0",
                  "visualAniMode=enum:0", "visualAniModeStrength=float:0", f"vobFarClipZScale=float:{lejos:g}",
                  f"cdStatic=bool:{int(choca)}", f"cdDyn=bool:{int(choca)}", f"staticVob=bool:{int(estatico)}",
                  "dynShadow=enum:0", "zbias=int:0", "isAmbient=bool:0"):
            linea(s)
        abrir("visual", *((clase_visual, 64513 if calca else 0) if visual else ()))
        for s in calca:
            linea(s)
        cerrar()
        abrir("ai")
        cerrar()
        for s in extra:
            linea(s)
        cerrar()

    def en_motor(x, y, suelo):
        """El motor usa Y como altura: intercambia los ejes Y y Z del .3ds."""
        # Fuera de las aristas: si el punto cae justo en una, el motor no ve el suelo y deja al NPC al lado.
        return x + 20, suelo + 100, y + 10

    puntos, tramos = waypoints()
    abrir("%", "oCWorld:zCWorld", 64513)
    decorado = runpy.run_path(str(RAIZ / "decorado.py"))["objetos"](sys.modules[__name__])
    abrir("VobTree")
    linea(f"childs0=int:{2 + len(decorado)}")
    vob("zCVobLevelCompo", "LEVEL-VOB", "TOWERDEFENSE.3DS", (0, 0, 0), True)
    linea("childs1=int:0")
    vob("zCVobStartpoint", "START", "", en_motor(*JUGADOR[:2], 0), False, giro=JUGADOR[2])
    linea("childs2=int:0")
    for i, d in enumerate(decorado, 3):
        vob(**d)
        linea(f"childs{i}=int:0")
    cerrar()
    abrir("WayNet")
    abrir("%", "zCWayNet")
    linea("waynetVersion=int:1")
    linea(f"numWaypoints=int:{len(puntos)}")
    indices = []
    for i, (nombre, *lugar) in enumerate(puntos):
        indices.append(abrir(f"waypoint{i}", "zCWaypoint"))
        for s in (f"wpName=string:{nombre}", "waterDepth=int:0", "underWater=bool:0",
                  "position=vec3:%g %g %g" % en_motor(*lugar), "direction=vec3:%g 0 %g" % MIRA.get(nombre, (0, 1))):
            linea(s)
        cerrar()
    linea(f"numWays=int:{len(tramos)}")
    for i, (a, b) in enumerate(tramos):
        for lado, p in (("l", a), ("r", b)):
            linea(f"[way{lado}{i} \u00a7 0 {indices[p]}]")
            linea("[]")
    cerrar()
    cerrar()
    abrir("EndMarker")
    cerrar()
    cerrar()

    cabecera = ["ZenGin Archive", "ver 1", "zCArchiverGeneric", "ASCII", "saveGame 0",
                "date 1.1.2026 12:0:0", "user mapa", "END", f"objects {objetos:<9}", "END", ""]
    return "\n".join(cabecera + lineas) + "\n"


# ---------------------------------------------------------------- vista previa
def vista_svg():
    e = 40
    color = {nombre: "rgb(%d,%d,%d)" % rgb for nombre, (rgb, _) in MATERIAL.items()}
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {COLS * e} {FILAS * e}" '
         'font-family="sans-serif" font-size="11" text-anchor="middle" fill="white">']
    for f in range(FILAS):
        for c in range(COLS):
            mat = color[DE_CASILLA.get(MAPA[f][c], "TD_HIERBA")]
            s.append(f'<rect x="{c * e}" y="{f * e}" width="{e}" height="{e}" fill="{mat}" stroke="#0003"/>')
    puntos, tramos = waypoints()
    px = [((x / CELDA + COLS / 2) * e, (FILAS / 2 - y / CELDA) * e) for _, x, y, _ in puntos]
    for a, b in tramos:
        s.append('<line x1="%g" y1="%g" x2="%g" y2="%g" stroke="#ffd24a" stroke-width="3"/>' % (*px[a], *px[b]))
    marcas = [(n.replace("TD_", "").replace("CAMINO_", "").replace("TORRE_", "T"), p) for (n, *_), p in zip(puntos, px)
              if "PASO" not in n and "LIMBO" not in n]
    for nombre, (x, y) in marcas + [("JUGADOR", ((JUGADOR[0] / CELDA + COLS / 2) * e, (FILAS / 2 - JUGADOR[1] / CELDA) * e))]:
        s.append(f'<circle cx="{x}" cy="{y}" r="5" fill="#222"/><text x="{x}" y="{y - 9}">{nombre}</text>')
    return "\n".join(s + ["</svg>"])


# ---------------------------------------------------------------- comprobaciones
def comprobar(ruta_3ds, ruta_zen):
    assert all(len(fila) == COLS for fila in MAPA), "Todas las filas deben medir lo mismo"
    borde = MAPA[0] + MAPA[-1] + "".join(f[0] + f[-1] for f in MAPA)
    assert set(borde) == {"#"}, "El borde debe ser todo ladera"
    assert borde_campo() == (X_CAMPO, Y_CAMPO)
    for s in "SN":
        assert len(casillas(s)) == 1, f"Debe haber exactamente una {s}"
    lejos = {}
    for nombre, x, y, h in waypoints()[0]:
        for a in (1, -1):
            for b in (1, -1):       # el jugador, en cada esquina del campo
                menor, medio, mayor = sorted((abs(x - a * borde_campo()[0]), abs(y - b * borde_campo()[1]), abs(h)))
                # la distancia aproximada que calcula el motor
                lejos[nombre] = max(lejos.get(nombre, 0), mayor * 15 / 16 + (medio + menor) * 3 / 8)
    dormido = {n: round(d) for n, d in lejos.items() if d > (RADIO_SALIR if n in SALIDAS else RADIO_IA)}
    assert not dormido, f"Demasiado lejos de una esquina del campo, el motor dormiria a los NPC: {dormido}"

    script = "".join(p.read_text("ascii") for p in (DATA / "Scripts/Content/Story").glob("T*D*.d"))
    alcance = int(re.search(r"TD_DIST_CONTRATO\s*=\s*(\d+)", script)[1])
    torres = [centro(*p) for p in casillas("T")]
    for i, a in enumerate(torres):
        for b in torres[:i]:
            assert math.dist(a, b) > alcance, f"Dos bases de torre demasiado juntas: {a} {b}"
    zona = int(re.search(r"TD_ZONA_PALADIN\s*=\s*(\d+)", script)[1])
    meta, lider = centro(*casillas("N")[0]), PUNTOS["TD_GUARDIAN"][:2]
    assert math.dist(meta, lider) < zona, "Los orcos no verian al lider desde la meta"
    for p in trazar_camino()[:-3]:
        for s in (meta, lider):
            assert math.dist(centro(*p), s) > zona, f"El camino pasa demasiado cerca del paladin en {p}"
    nombres = {n for n, *_ in waypoints()[0] if "PASO" not in n}
    usados = set(re.findall(r'"(TD_[A-Z0-9_]+)"', script))
    # "TD_GUARDIA_0" y similares: el script les anade el numero
    usados -= {u for u in usados - nombres if u[-1] in "_0" and any(n.startswith(u) for n in nombres)}
    usados = {n for n in usados if not n.endswith("_")}      # TD_Control.d compone el numero de TD_PASO_nn
    assert usados <= nombres, f"El script usa puntos que no estan en el mapa: {usados - nombres}"
    assert nombres - set(PUNTOS) <= usados, f"Faltan puntos del mapa en el script: {nombres - usados}"

    # .3ds: tamanos coherentes, indices validos y normales correctas, releido desde disco
    datos, verts, caras = ruta_3ds.read_bytes(), [], []

    def leer(pos, fin):
        nonlocal verts, caras
        while pos < fin:
            ident, tam = struct.unpack_from("<HI", datos, pos)
            assert 6 <= tam <= fin - pos, f"Chunk {ident:#x} con tamano incorrecto"
            p = pos + 6
            if ident in (0x4D4D, 0x3D3D, 0x4100):
                leer(p, pos + tam)
            elif ident == 0x4000:
                leer(datos.index(b"\0", p) + 1, pos + tam)
            elif ident == 0x4110:
                n, = struct.unpack_from("<H", datos, p)
                verts = [struct.unpack_from("<3f", datos, p + 2 + 12 * i) for i in range(n)]
            elif ident == 0x4120:
                n, = struct.unpack_from("<H", datos, p)
                caras = [struct.unpack_from("<3H", datos, p + 2 + 8 * i) for i in range(n)]
                leer(p + 2 + 8 * n, pos + tam)
            pos += tam

    leer(0, len(datos))
    assert caras and max(map(max, caras)) < len(verts)
    aristas = collections.Counter()
    suelto = len([*triangulos()])       # de aqui en adelante, torres, muralla y vallas: piezas aparte
    materiales = [m for m, *_ in [*triangulos(), *altos(), *vallas()]]
    for cara, (t, mat) in enumerate(zip(caras, materiales, strict=True)):
        a, b, c = t = [verts[i] for i in t]
        if cara < suelto:
            aristas.update(((a, b), (b, c), (c, a)))
        u, v = [b[i] - a[i] for i in range(3)], [c[i] - a[i] for i in range(3)]
        n = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
        largo = math.hypot(*n)
        assert largo > 1, "Triangulo degenerado"
        if mat in ("TD_CUEVA", "TD_NEGRO", "TD_VALLA"):
            continue    # las dos primeras tienen ladera encima y las vallas no cuentan como suelo; que miren bien lo asegura que compartan las aristas
        # un poco hacia fuera de la cara tiene que haber aire, y hacia dentro solido
        g = [sum(p[i] for p in t) / 3 for i in range(3)]
        if cara < suelto and g[2] < 50 < altura_suelo(*g[:2]) - 40:
            continue        # el suelo de debajo de una torre o de la muralla
        for signo, aire in ((1, True), (-1, False)):
            x, y, z = (g[i] + signo * n[i] / largo for i in range(3))
            assert (z > altura_suelo(x, y)) == aire, f"Cara mirando al lado equivocado en {g}"
        # entre el campo y lo alto de la ladera no hay donde pisar: a partir de 50 grados se resbala
        assert mat == "TD_TORRE_SUELO" or not 60 < g[2] < 600 or n[2] / largo < math.cos(math.radians(50)), f"Ladera escalable en {g}"
    # cada arista la comparten dos caras en sentidos opuestos (ni grietas ni vertices en T), salvo el borde del mundo
    sueltas = [a for (a, b), veces in aristas.items() if veces > 1 or (b, a) not in aristas]
    sueltas = [a for a in sueltas if a[2] != LIMBO]
    assert len(sueltas) == len(anillo(0)), "Hay grietas o caras repetidas en la malla"
    assert min(math.hypot(x, y) for x, y, _ in sueltas) > 2 * X_CAMPO, "Hay un agujero dentro del mundo"
    for f in range(1, FILAS - 1):
        for c in range(1, COLS - 1):
            x, y = centro(f, c)
            alturas = {altura_suelo(x + i, y + j) for i in range(-199, 200, 66) for j in range(-199, 200, 66)}
            s = MAPA[f][c]
            if s == ".":
                assert 0 <= min(alturas) and max(alturas) <= 40, f"Hierba demasiado ondulada en fila {f}, columna {c}"
            elif s not in "WX":
                assert alturas == ({0, ALTURA_TORRE} if s == "T" else {0}), f"La casilla {s} de fila {f}, columna {c} no es plana"

    # la runa sabe en que lado esta el jugador comparando distancias al lider y a la plaza
    muro = centro(*casillas("W")[0])[0]
    assert (PUNTOS["TD_PLAZA"][0] + lider[0]) / 2 == muro and PUNTOS["TD_PLAZA"][1] == lider[1], "La muralla no esta a medio camino"

    # vallas: ninguna se mete en el camino ni en el paso de las tropas
    ruta = [centro(*p) for p in trazar_camino()]
    for (ax, ay), (bx, by) in lineas_valla():
        for k in range(21):
            x, y = ax + (bx - ax) * k / 20, ay + (by - ay) * k / 20
            cerca = min(max(abs(x - cx), abs(y - cy)) for cx, cy in ruta)
            assert cerca >= CELDA / 2 + VALLA_SEPARA - 1, f"Una valla corta el camino en {x:.0f}, {y:.0f}"

    # .zen: corchetes equilibrados y referencias a waypoints existentes
    zen = ruta_zen.read_text("latin-1")
    abiertos = len(re.findall(r"^\t*\[[^\]]+\]$", zen, re.M))
    assert abiertos == len(re.findall(r"^\t*\[\]$", zen, re.M)), "Objetos del .zen sin cerrar"
    wps = set(re.findall(r"\[waypoint\d+ zCWaypoint 0 (\d+)\]", zen))
    refs = set(re.findall(r"\[way[lr]\d+ \u00a7 0 (\d+)\]", zen))
    assert refs and refs <= wps
    metros = (len(trazar_camino()) - 1) * CELDA / 100
    print(f"OK: {len(verts)} vertices, {len(caras)} triangulos, {len(wps)} waypoints, "
          f"{len(torres)} torres, camino de {metros:.0f} m, lo mas lejano a {max(lejos.values()) / 100:.0f} m")


if __name__ == "__main__":
    ruta_3ds = DATA / "Meshes" / "Level" / "TowerDefense.3ds"
    ruta_zen = DATA / "Worlds" / "TowerDefense.zen"
    for ruta in (ruta_3ds, ruta_zen):
        ruta.parent.mkdir(parents=True, exist_ok=True)
    ruta_3ds.write_bytes(malla_3ds())
    (DATA / "Meshes" / "TD_MATA.3DS").write_bytes(mata_3ds())
    ruta_zen.write_bytes(mundo_zen().encode("latin-1"))
    (RAIZ / "mapa.svg").write_text(vista_svg(), "utf-8")
    comprobar(ruta_3ds, ruta_zen)
    print("El mapa esta sin compilar: ahora toca compilar_mapa.py")
