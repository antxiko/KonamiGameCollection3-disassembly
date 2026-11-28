#!/usr/bin/env python3
"""Los ficheros de un disquete con sistema de ficheros (FAT12 de MSX-DOS): el directorio, la cadena de
clusters de cada fichero por la FAT, y su contenido. El disco 2 del Vol. 1 es asi.

Uso: fat.py <disco> lista              el directorio, con la cadena de clusters y los sectores
     fat.py <disco> saca <carpeta>     cada fichero a <carpeta>/<NOMBRE.EXT>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.join(AQUI, "..")


def geometria(d):
    g = dict(bps=d[11] | d[12] << 8, spc=d[13], res=d[14] | d[15] << 8, nfat=d[16],
             ndir=d[17] | d[18] << 8, spf=d[22] | d[23] << 8)
    g["dir"] = g["res"] + g["nfat"] * g["spf"]                      # primer sector del directorio
    g["datos"] = g["dir"] + g["ndir"] * 32 // g["bps"]               # primer sector de datos (cluster 2)
    return g


def fat12(d, g, n):
    o = g["res"] * g["bps"] + n * 3 // 2
    v = d[o] | d[o + 1] << 8
    return (v >> 4) if n & 1 else (v & 0xFFF)


def ficheros(d):
    g = geometria(d)
    out = []
    for i in range(g["ndir"]):
        e = d[g["dir"] * g["bps"] + 32 * i:g["dir"] * g["bps"] + 32 * i + 32]
        if e[0] == 0:
            break
        if e[0] == 0xE5:
            continue
        nombre = e[:8].decode("latin1").strip()
        ext = e[8:11].decode("latin1").strip()
        c, talla = e[26] | e[27] << 8, int.from_bytes(e[28:32], "little")
        cadena = []
        while 2 <= c < 0xFF8:
            cadena.append(c)
            c = fat12(d, g, c)
        datos = b"".join(d[(g["datos"] + (k - 2) * g["spc"]) * g["bps"]:
                           (g["datos"] + (k - 1) * g["spc"]) * g["bps"]] for k in cadena)[:talla]
        out.append(dict(nombre=nombre + ("." + ext if ext else ""), talla=talla, clusters=cadena,
                        sectores=[(g["datos"] + (k - 2) * g["spc"]) for k in cadena], datos=datos))
    return g, out


def main():
    nombre, que = sys.argv[1], sys.argv[2]
    d = open(os.path.join(RAIZ, "disk", nombre + ".dsk"), "rb").read()
    g, fs = ficheros(d)
    if que == "lista":
        print("geometria:", {k: v for k, v in g.items()})
        for f in fs:
            seguidos = f["clusters"] == list(range(f["clusters"][0], f["clusters"][0] + len(f["clusters"])))
            print("%-12s %6d B  clusters %d-%d (%d%s)  sectores 0x%03X-" % (
                f["nombre"], f["talla"], f["clusters"][0], f["clusters"][-1], len(f["clusters"]),
                ", seguidos" if seguidos else ", SALTEADOS", f["sectores"][0]))
    elif que == "saca":
        os.makedirs(sys.argv[3], exist_ok=True)
        for f in fs:
            open(os.path.join(sys.argv[3], f["nombre"]), "wb").write(f["datos"])
        print("%d ficheros en %s" % (len(fs), sys.argv[3]))


if __name__ == "__main__":
    main()
