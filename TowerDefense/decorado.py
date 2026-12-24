"""Luces y decorado del mapa. mapa.py llama a objetos() y escribe cada uno en el .zen."""
import math
import random

# Holguras (cm) que respeta todo lo que esta a la altura del campo
LIBRE_CAMINO, LIBRE_TORRE, LIBRE_NPC = 260, 60, 100
HIERBA_LEJOS = 0.15      # parte de lo que alcanza la vista a la que deja de dibujarse la hierba: unos 25 m
EN_ALTO = 400       # lo apoyado por encima de esta altura (lo alto de las laderas) no estorba

# malla del juego: (x0, x1, z0, z1, alza, pie, choca). x0..z1 es la planta que ocupa; alza, lo que se
# sube su origen sobre el suelo; pie, radio en el que se busca el suelo mas bajo para que no flote.
MALLAS = {
    # arboles
    "NW_NATURE_TANNE_100P": (-575, 532, -560, 567, -15, 0, True),
    "NW_NATURE_HOHETANNE_91P": (-333, 314, -341, 318, 150, 0, True),
    "NW_NATURE_HOHETANNE_MIDDLE_59P": (-415, 356, -368, 366, 230, 0, True),
    "OW_LOB_TREE_V9": (-449, 708, -562, 454, -25, 0, True),
    "OW_LOB_DEADTREE_04": (-264, 347, -332, 320, 170, 60, True),
    # rocas
    "NW_NATURE_STONE_BIGHIGH_02": (-284, 324, -247, 353, -20, 280, True),
    "MIN_LOB_STONE_V2_30": (-273, 410, -266, 263, -20, 250, True),
    "MIN_LOB_STONE_V1_30": (-162, 194, -176, 174, -30, 100, True),
    "NW_NATURE_STONE_BIGFLAT_02": (-529, 553, -520, 545, 0, 0, True),
    "MIN_COB_STONE_V1_10": (-40, 45, -41, 43, -15, 20, False),
    "MIN_COB_STONE_V3_10": (-54, 65, -60, 57, -25, 20, False),
    # matas
    "NW_NATURE_BUSH_120P": (-185, 185, -372, 372, 120, 50, False),
    "NW_NATURE_BUSH_60P": (-76, 76, -104, 104, 70, 20, False),
    "NW_NATURE_FARN_SMALL_102P": (-220, 216, -224, 200, 25, 30, False),
    "OW_LOB_BUSH_V8": (-176, 150, -61, 106, -2, 40, False),
    "OW_MUSHROOM_V1": (-60, 60, -110, 110, 5, 20, False),
    # herreria, gremio de magos y mina
    "BSANVIL_OC": (-45, 83, -41, 41, 0, 20, True),
    "BSFIRE_OC": (-99, 92, -132, 82, 0, 60, True),
    "OC_WEAPON_SHELF_NEW_V1": (-50, 50, -20, 23, 0, 20, True),
    "OC_WEAPON_SHELF_NEW_V2": (-55, 54, -22, 23, 0, 20, True),
    "BOOK_BLUE": (-40, 40, 25, 81, 0, 20, True),
    "RMAKER_1": (-62, 62, -62, 62, 0, 20, True),
    "LAB_PSI": (-92, 92, -40, 62, 0, 20, True),
    "NW_MISC_MINE_ENTRANCE_01": (-219, 210, -365, 365, 0, 0, True),
    "ORE_GROUND_GOLD": (-45, 46, -32, 72, 0, 0, False),
    "NW_CITY_CART_01": (-92, 92, -196, 103, 46, 20, True),
    # cuartel y casa de los magos: la puerta, en x 255 a 405 y mirando a -z; dentro hay suelo hasta z 465
    "OW_LONEHUT": (-350, 552, -281, 581, 15, 0, True),
    "NW_NATURE_FENCE_01": (-160, 160, -10, 39, -10, 20, False),
    "OC_LOB_LIGHTER_HUGE3": (-22, 23, -20, 20, -65, 0, False),
    # orcos
    "ORC_STANDING_LAMP_LARGE": (-78, 48, -77, 77, 95, 20, True),
    "OW_ORCS_TOTEM_01_200P": (-259, 235, -46, 137, 0, 60, True),
    "OW_ORCS_TOTEM_02_1000P": (-139, 141, -57, 40, 10, 30, True),
    "NW_MORPH_ORC_STANDART_01": (-98, 98, -39, 39, 150, 0, False),
    "OW_PALISSADE": (-244, 240, -48, 237, -30, 100, True),
    "OW_ORCTENT_SMALL_01": (-423, 394, -411, 426, 250, 100, True),
    "ORC_SKULLSONFLOOR": (-43, 43, -41, 41, 12, 20, False),
    # paladin
    "NW_MISC_DECO_INNOS_LARGE_01": (-165, 165, -134, 134, 505, 60, True),
    "NW_MISC_BIG_TENT_430P": (-443, 485, -616, 420, 130, 150, True),
    "ADDON_MISC_FLAGMAST_01": (-6, 6, -6, 6, 200, 0, False),
    "OC_LOB_FLAG_SMALL": (-50, 50, -14, 1, 30, 0, False),
    "NW_HARBOUR_CRATE_01": (-60, 60, -50, 50, 48, 10, True),
}

# Los que ademas se usan (el herrero martillea, el mago lee, el minero pica): modelo y objeto que pone en la mano.
MUEBLES = {
    "BSANVIL_OC": ("MDS", "ITMISWORDRAWHOT"), "BSFIRE_OC": ("MDS", ""), "BOOK_BLUE": ("MDS", ""),
    "RMAKER_1": ("MDS", ""), "LAB_PSI": ("ASC", ""), "ORE_GROUND_GOLD": ("ASC", ""),
}


def objetos(mapa):
    """Lista de argumentos para vob() de mapa.py. pos va en ejes del motor: (x, altura, y)."""
    azar, lista, ocupado = random.Random(2), [], []
    ruta = [mapa.centro(*p) for p in mapa.trazar_camino()]
    torres = [mapa.centro(*p) for p in mapa.casillas("T")]
    npcs = [mapa.centro(*mapa.casillas(s)[0]) for s in "SN"] + [mapa.JUGADOR[:2]]
    npcs += [(x, y) for n, (x, y, h, _) in mapa.PUNTOS.items() if h == 0 and abs(y) < mapa.Y_CAMPO]
    X, Y = mapa.borde_campo()
    muro = mapa.centro(*mapa.casillas("W")[0])[0]       # x de la muralla: de ahi a la derecha, la base

    def suelo(malla, x, y):
        pie = MALLAS[malla][5]
        return min(mapa.altura_suelo(x + dx * pie, y + dy * pie)
                   for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)))

    def cabe(malla, x, y, giro, npcs=npcs):
        """Si la planta de la malla respeta las holguras (o queda en lo alto de la ladera)."""
        if suelo(malla, x, y) >= EN_ALTO:
            return True
        x0, x1, z0, z1 = MALLAS[malla][:4]
        s, c = math.sin(math.radians(giro)), math.cos(math.radians(giro))
        for i in range(25):
            a, b = x0 + (x1 - x0) * (i % 5) / 4, z0 + (z1 - z0) * (i // 5) / 4
            px, py = x + a * c + b * s, y - a * s + b * c
            for (ax, ay), (bx, by) in zip(ruta, ruta[1:]):      # tramos rectos: basta recortar a su caja
                q = min(max(px, min(ax, bx)), max(ax, bx)), min(max(py, min(ay, by)), max(ay, by))
                if math.dist((px, py), q) < LIBRE_CAMINO:
                    return False
            m = mapa.LADO_TORRE / 2
            if any(math.hypot(max(abs(px - tx) - m, 0), max(abs(py - ty) - m, 0)) < LIBRE_TORRE for tx, ty in torres):
                return False
            if any(math.dist((px, py), n) < LIBRE_NPC for n in npcs):
                return False
        return True

    def poner(malla, x, y, giro=None, alto=None, suyo=False):
        """Apoya la malla en el suelo; sin giro, mira al centro del campo. Devuelve la altura de su origen.

        alto: altura fija, sin mirar el suelo. suyo: del personaje que tiene al lado, no le guarda distancia."""
        *planta, alza, _, choca = MALLAS[malla]
        giro = math.degrees(math.atan2(x, y)) if giro is None else giro
        assert cabe(malla, x, y, giro, () if suyo else npcs), f"{malla} estorba en {x:.0f}, {y:.0f}"
        h = alza + suelo(malla, x, y) if alto is None else alto
        ocupado.append((x, y, max(map(abs, planta))))
        if malla in MUEBLES:        # sin nombre: el jugador no puede apuntar a ellos ni usarlos
            tipo, objeto = MUEBLES[malla]
            lista.append(dict(clase="oCMobInter:oCMOB", nombre="", visual=f"{malla}.{tipo}", pos=(x, h, y),
                              estatico=True, clase_visual="zCModel", giro=giro, ver=True, choca=choca, version=35585,
                              extra=["focusName=string:", "hitpoints=int:10", "damage=int:0", "moveable=bool:0",
                                     "takeable=bool:0", "focusOverride=bool:0", "soundMaterial=enum:0",
                                     "visualDestroyed=string:", "owner=string:", "ownerGuild=string:",
                                     "isDestroyed=bool:0", "stateNum=int:1", "triggerTarget=string:",
                                     f"useWithItem=string:{objeto}", "conditionFunc=string:", "onStateFunc=string:",
                                     "rewind=bool:0"]))
            return h
        animada = "MORPH" in malla
        lista.append(dict(clase="zCVobAnimate" if animada else "zCVob", nombre="",
                          visual=malla + (".MMS" if animada else ".3DS"), pos=(x, h, y), estatico=not animada,
                          clase_visual="zCMorphMesh" if animada else "zCProgMeshProto", giro=giro, ver=True,
                          choca=choca, extra=["startOn=bool:1"] if animada else []))
        return h

    def telon(x, y, giro, ancho, alto):
        """Un trozo de negro sin choque: los NPC salen a traves de el y nadie los ve aparecer detras."""
        lista.append(dict(clase="zCVob", nombre="", visual="BLACK.TGA", pos=(x, alto / 2, y), estatico=True,
                          clase_visual="zCDecal", giro=giro, ver=True,
                          calca=["name=string:BLACK.TGA", f"decalDim=rawFloat:{ancho / 2:g} {alto / 2:g} ",
                                 "decalOffset=rawFloat:0 0 ", "decal2Sided=bool:1", "decalAlphaFunc=enum:1",
                                 "decalTexAniFPS=float:0", "decalAlphaWeight=int:255", "ignoreDayLight=bool:0"]))

    def casa(x, y, giro):
        """Choza con las ventanas y la puerta tapadas por dentro."""
        poner("OW_LONEHUT", x, y, giro, suyo=True)
        s, c = math.sin(math.radians(giro)), math.cos(math.radians(giro))
        telon(x + 95 * c + 38 * s, y - 95 * s + 38 * c, giro, 720, 250)

    def efecto(clase, x, h, y, extra, nombre=""):
        lista.append(dict(clase=clase, nombre=nombre, visual="", pos=(x, h, y), estatico=True, extra=extra))

    def fuego(malla, x, y, alto, alcance, viva=False, llama="FIRE_MEDIUM", **donde):
        """Malla con llama y luz a `alto` cm de su origen. viva: luz dinamica que parpadea, humo y chisporroteo."""
        h = poner(malla, x, y, **donde) + alto
        for pfx in (llama, "FIRE_SMOKE")[:1 + viva]:
            lista.append(dict(clase="zCVob", nombre="", visual=pfx + ".PFX", pos=(x, h, y), estatico=True,
                              clase_visual="zCParticleFX", ver=True))
        luz(x, h + 40, y, alcance, "225 160 90", viva)
        if viva:
            efecto("zCVobSound", x, h, y, sonido("FIRE_MEDIUM", 80, 900))

    def luz(x, h, y, alcance, color, viva=False):
        efecto("zCVobLight", x, h, y, [
            "lightPresetInUse=string:", "lightType=enum:0", f"range=float:{alcance}", f"color=color:{color} 255",
            "spotConeAngle=float:0", f"lightStatic=bool:{int(not viva)}", "lightQuality=enum:2", "lensflareFX=string:"]
            + viva * ["turnedOn=bool:1", "rangeAniScale=string:", "rangeAniFPS=float:0", "rangeAniSmooth=bool:1",
                      "colorAniList=string:(211 147 107) (223 173 117) (225 197 100) (211 147 107) (227 209 106) ",
                      "colorAniFPS=float:9", "colorAniSmooth=bool:1", "canMove=bool:0"])

    def sonido(nombre, volumen, radio):
        return [f"sndVolume=float:{volumen}", "sndMode=enum:0", "sndRandDelay=float:5", "sndRandDelayVar=float:2",
                "sndStartOn=bool:1", "sndAmbient3D=bool:0", "sndObstruction=bool:0", "sndConeAngle=float:0",
                "sndVolType=enum:0", f"sndRadius=float:{radio}", f"sndName=string:{nombre}"]

    def sembrar(cuantos, desde, hasta, junto, mallas):
        """Reparte al azar mallas entre `desde` y `hasta` cm del borde del campo (negativo: hacia dentro)."""
        for _ in range(cuantos * 60):
            x, y = (azar.uniform(-b - hasta, b + hasta) for b in (X, Y))
            malla, giro = azar.choice(mallas), azar.uniform(0, 360)
            r = max(map(abs, MALLAS[malla][:4]))
            if x > muro - 300 and max(abs(x) - X, abs(y) - Y) < 0:
                continue                # la base, a mano
            if desde <= max(abs(x) - X, abs(y) - Y) <= hasta and cabe(malla, x, y, giro) \
                    and all(math.dist((x, y), (a, b)) > junto * (r + q) for a, b, q in ocupado):
                poner(malla, x, y, giro)
                cuantos -= 1
                if not cuantos:
                    return

    # Zonas de todo el mundo: niebla que funde los montes del fondo y musica del Valle de las Minas
    efecto("zCZoneZFogDefault:zCZoneZFog", 0, 0, 0, ["fogRangeCenter=float:14000", "innerRangePerc=float:0.5",
           "fogColor=color:120 120 120 255", "fadeOutSky=bool:0", "overrideColor=bool:0"])
    # Todo se ve desde cualquier sitio. Los objetos que estan justo en el limite de vision se dibujan transparentes
    # con todos sus poligonos, y con mas de 2048 el juego se para: asi ese limite cae fuera del mapa.
    efecto("zCZoneVobFarPlaneDefault:zCZoneVobFarPlane", 0, 0, 0, ["vobFarPlaneZ=float:100000", "innerRangePerc=float:1"])
    efecto("oCZoneMusicDefault:oCZoneMusic", 0, 0, 0, ["enabled=bool:1", "priority=int:0", "ellipsoid=bool:0",
           "reverbLevel=float:-3.219", "volumeLevel=float:1", "loop=bool:1"], "TOWERDEFENSE_TDF")
    efecto("zCVobSoundDaytime:zCVobSound", 0, 300, 0, [
        s.replace("Ambient3D=bool:0", "Ambient3D=bool:1") for s in sonido("WOOD_NEARWATER1", 40, 5000)]
        + ["sndStartTime=float:6", "sndEndTime=float:20", "sndName2=string:INSECTS_AND_NIGHTINGALES"])

    # Antorchas en una esquina de cada dos del camino, por fuera de la curva
    esquinas = [q for q in zip(ruta, ruta[1:], ruta[2:]) if q[0][0] != q[2][0] and q[0][1] != q[2][1]]
    for a, b, d in esquinas[1::2]:
        x, y = (b[i] + 285 * ((b[i] > a[i]) - (b[i] < a[i]) - (d[i] > b[i]) + (d[i] < b[i])) for i in (0, 1))
        fuego("OC_LOB_LIGHTER_HUGE3", min(max(x, 30 - X), X - 30), min(max(y, 30 - Y), Y - 30), 325, 1000)

    # Cueva de los orcos (arriba) y corral (abajo): nada crece en la boca
    for lado, (x0, x1) in mapa.CUEVAS.items():
        x = (x0 + x1) / 2
        ocupado.append((x, lado * (Y + 100), 300))
        telon(x, lado * (Y + 190), 0, x1 - x0 + 60, 420)
        poner("NW_NATURE_STONE_BIGFLAT_02", x, lado * (Y + 455 + 25 * lado), 90 - 90 * lado, alto=375)     # visera
        for a in (x0 - 150, x1 + 150):
            poner("MIN_LOB_STONE_V1_30", a, lado * (Y + 90), 0, suyo=True)
    boca = sum(mapa.CUEVAS[1]) / 2
    fuego("ORC_STANDING_LAMP_LARGE", boca + 480, Y + 10, 285, 1500, viva=True, llama="FIRE", giro=0)
    fuego("ORC_STANDING_LAMP_LARGE", boca - 480, Y - 40, 285, 1500, viva=True, llama="FIRE", giro=0)
    for x in (-660, 660):
        poner("NW_MORPH_ORC_STANDART_01", boca + x, Y + 95, 0, suyo=True)
    for x in (-690, -230, 230, 690):
        poner("OW_PALISSADE", boca + x, Y + 400, 0)
    poner("OW_ORCS_TOTEM_01_200P", boca - 1100, Y + 500)
    for x in (-650, 550):
        poner("OW_ORCTENT_SMALL_01", boca + x, Y + 1100)
    poner("ORC_SKULLSONFLOOR", boca + 340, Y - 210)
    poner("NW_NATURE_FENCE_01", mapa.CUEVAS[-1][0] - 110, 90 - Y, 90)

    # Cuartel y casa de los magos (arriba), medio metidos en la ladera
    for x in mapa.CHOZAS.values():
        casa(x, Y - 250, 0)

    # La puerta de la base: antorchas a los dos lados y banderas en los torreones. Delante, sitio para los guardaespaldas
    ocupado.extend((muro - 350, y, 600) for y in (-400, 400))
    for y in (-1, 1):
        fuego("OC_LOB_LIGHTER_HUGE3", muro - 260, y * 270, 325, 1200, viva=y > 0)
        fuego("OC_LOB_LIGHTER_HUGE3", muro + 260, y * 270, 325, 1200)
        poner("ADDON_MISC_FLAGMAST_01", muro, y * 400, alto=mapa.ALTURA_TORREON + 200)
        poner("OC_LOB_FLAG_SMALL", muro + 54, y * 400, 180, alto=mapa.ALTURA_TORREON + 30)
        poner("MIN_LOB_STONE_V1_30", muro, y * (Y + 90), 0, suyo=True)       # donde la muralla topa con la ladera

    # La base (derecha de la muralla): Innos, la tienda y las provisiones; el maestro, en medio de la plaza
    poner("NW_MISC_DECO_INNOS_LARGE_01", 2850, 1250, 180)
    poner("NW_MISC_BIG_TENT_430P", 2900, -1250, 0)
    for x, y, giro in ((2330, 650, 5), (2340, 780, -12), (2330, -640, 8), (3650, -1640, 0), (3790, -1610, 14)):
        poner("NW_HARBOUR_CRATE_01", x, y, giro)
    for x, y in ((3420, 850), (3420, -1050), (2450, 1650), (4080, -1650)):
        fuego("OC_LOB_LIGHTER_HUGE3", x, y, 325, 1200)
    poner("NW_NATURE_FENCE_01", X - 140, 80, 0)       # entre la herreria y el gremio

    # Herreria: el herrero, de espaldas a la fragua, mira a la plaza por encima del yunque
    x, y = mapa.PUNTOS["TD_HERRERO"][:2]
    poner("BSANVIL_OC", x - 48, y + 110, -90, suyo=True)
    fuego("BSFIRE_OC", x + 240, y + 80, 95, 1200, viva=True, giro=90, suyo=True)
    poner("OC_WEAPON_SHELF_NEW_V1", x + 295, y + 240, 90)
    poner("OC_WEAPON_SHELF_NEW_V2", x + 295, y + 360, 90)

    # Gremio: el mago lee en su atril entre la mesa de alquimia y la de runas
    x, y = mapa.PUNTOS["TD_INVESTIGADOR"][:2]
    poner("BOOK_BLUE", x + 20, y + 110, -90, suyo=True)
    poner("LAB_PSI", x + 260, y + 250, 90, suyo=True)
    poner("RMAKER_1", x + 200, y - 50, 90, suyo=True)

    # Mina (esquina de arriba a la derecha): porche contra la pared pintada de negro y vetas de oro
    poner("NW_MISC_MINE_ENTRANCE_01", X - 240, Y + 300, 0, alto=195)
    poner("ORE_GROUND_GOLD", X + 46, Y - 190, 90, alto=98, suyo=True)
    poner("ORE_GROUND_GOLD", X + 55, Y - 360, 90, alto=75)
    poner("NW_CITY_CART_01", X - 170, Y - 560, 60)

    # Hierba, solo en lo que es hierba. Es lo unico que no se ve desde lejos, y el ajuste "Hierba" del menu multiplica esa
    # distancia, del 20 al 300 % (es el zVobFarClipZScale del motor, que a los demas objetos no les llega a afectar).
    macizos, puestas = [(x, y, r) for x, y, r in ocupado], []
    for _ in range(9000):
        x, y = azar.uniform(60 - X, X - 60), azar.uniform(60 - Y, Y - 60)
        if all(mapa.MAPA[int(mapa.FILAS / 2 - b / mapa.CELDA)][int(a / mapa.CELDA + mapa.COLS / 2)] in ".,T" and not mapa.altura_cuadro(a, b)
               for a in (x - 60, x + 60) for b in (y - 60, y + 60)) \
                and all(math.dist((x, y), (min(max(x, min(a[0], b[0])), max(a[0], b[0])), min(max(y, min(a[1], b[1])), max(a[1], b[1])))) > 310
                        for a, b in zip(ruta, ruta[1:])) \
                and all(math.dist((x, y), (a, b)) > 0.75 * q for a, b, q in macizos) \
                and all(math.dist((x, y), q) > 150 for q in puestas) and all(math.dist((x, y), q) > 90 for q in npcs):
            puestas.append((x, y))
            lista.append(dict(clase="zCVob", nombre="", visual="TD_MATA.3DS", pos=(x, suelo("OW_MUSHROOM_V1", x, y), y), estatico=True,
                              clase_visual="zCProgMeshProto", giro=azar.uniform(0, 360), ver=True, lejos=HIERBA_LEJOS))
    print(len(puestas), "matas de hierba")

    # Vegetacion y rocas: dentro solo cosas bajas; al pie de la ladera, matas y pedruscos; arriba, bosque
    sembrar(28, -1800, -60, 0.6, ["NW_NATURE_FARN_SMALL_102P", "OW_LOB_BUSH_V8"])
    sembrar(40, -1800, -30, 0.8, ["MIN_COB_STONE_V1_10", "MIN_COB_STONE_V3_10", "OW_MUSHROOM_V1", "OW_LOB_BUSH_V8"])
    sembrar(26, 0, 70, 0.7, ["NW_NATURE_BUSH_60P", "NW_NATURE_BUSH_60P", "MIN_LOB_STONE_V1_30"])
    sembrar(20, 320, 600, 0.6, ["NW_NATURE_BUSH_120P"])
    sembrar(20, 620, 1500, 0.6, ["NW_NATURE_STONE_BIGHIGH_02", "MIN_LOB_STONE_V2_30"])
    sembrar(130, 380, 3000, 0.5, ["NW_NATURE_TANNE_100P", "NW_NATURE_TANNE_100P", "NW_NATURE_HOHETANNE_91P",
                                 "NW_NATURE_HOHETANNE_MIDDLE_59P", "OW_LOB_TREE_V9", "OW_LOB_DEADTREE_04"])
    return lista
