"""Completa TD_Leer y TD_Escribir (TD_Memoria.d): el compilador del juego no sabe hacer lo que hacen.

Uso:  python parchear.py <GOTHIC.DAT>      para probarlo; pruebas/comp.sh lo hace al compilar y empaquetar.py al empaquetar
Se puede repetir. Dos cambios en el .DAT, sin mover nada de sitio:
  - TD_Cursor apunta a la variable de Gothic2.exe en la que el interprete guarda la direccion del objeto que esta usando.
  - Donde el codigo diria "ahora uso TD_Destino", un salto a la orden siguiente: usa la direccion que se acaba de escribir.
"""
import struct
import sys
from pathlib import Path

OBJETO_EN_USO = 0xAB6434            # zCPar_Symbol::instance_adr, en Gothic2.exe 2.6
USAR, SALTAR = 0x50, 0x4B           # ordenes del interprete, seguidas de 4 bytes: que simbolo, o adonde


def parchear(dat):
    dat = bytearray(dat)

    def tras(nombre):
        s = b"\1\0\0\0" + nombre + b"\n"
        assert dat.count(s) == 1, f"No encuentro {nombre.decode()} en el .DAT"
        return dat.index(s) + len(s)

    i = tras(b"TD_CURSOR")
    assert struct.unpack_from("<I", dat, i)[0] in (0, OBJETO_EN_USO)
    struct.pack_into("<I", dat, i, OBJETO_EN_USO)

    # la tabla de simbolos, por orden: cual es TD_Destino, y donde empieza el codigo
    n, = struct.unpack_from("<I", dat, 1)
    i, numero = 5 + 4 * n, {}
    for k in range(n):
        con_nombre, = struct.unpack_from("<I", dat, i)
        fin = dat.index(b"\n", i + 4) + 1 if con_nombre else i + 4
        numero[bytes(dat[i + 4:fin - 1])] = k
        bits, = struct.unpack_from("<I", dat, fin + 4)
        cuantos, tipo, marcas = bits & 0xFFF, bits >> 12 & 15, bits >> 16 & 63
        i = fin + 28
        if not marcas & 4:                  # los miembros de una clase no llevan contenido
            if tipo == 3:
                for _ in range(cuantos):
                    i = dat.index(b"\n", i) + 1
            else:
                i += 4 * cuantos if tipo in (1, 2) else 4 if tipo in (4, 5, 6, 7) else 0
        i += 4
    codigo = i + 4
    usar = struct.pack("<BI", USAR, numero[b"TD_DESTINO"])
    for f in (b"TD_LEER", b"TD_ESCRIBIR"):
        a = codigo + struct.unpack_from("<I", dat, tras(f) + 28)[0]
        trozo = bytes(dat[a:a + 80])
        if usar in trozo:
            j = a + trozo.index(usar)
            struct.pack_into("<BI", dat, j, SALTAR, j + 5 - codigo)
        else:
            assert any(trozo[x] == SALTAR and struct.unpack_from("<I", trozo, x + 1)[0] == a + x + 5 - codigo for x in range(75)), f"{f} no es como esperaba"

    # TD_Orcos.d, TD_Tropas.d y TD_Ventajas.d cuentan con que estos van seguidos
    for tandas in (["PALADIN", "MERCENARIO", "PIRATA", "TEMPLARIO"], ["HUARGO", "GOLEM"]):
        ids = [numero[f"TD_{t}{x}".encode()] for t in tandas for x in range(1, 9)]
        assert ids == list(range(ids[0], ids[0] + len(ids))), f"{tandas} no van seguidos"
    for t, cuantos in (("ARQUERO", 12), ("BALLESTERO", 12), ("MAGO", 12), ("ESQUELETO", 15), ("GUARDIA", 15), ("BRUJO", 6), ("ORCO", 10)):
        ids = [numero[f"TD_{t}{x}".encode()] for x in range(1, cuantos + 1)]
        assert ids == list(range(ids[0], ids[0] + cuantos)), f"TD_{t} no van seguidos"
    return bytes(dat)


if __name__ == "__main__":
    ruta = Path(sys.argv[1])
    ruta.write_bytes(parchear(ruta.read_bytes()))
    print("Parcheado", ruta.name)
