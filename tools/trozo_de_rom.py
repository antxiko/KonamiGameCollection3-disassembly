#!/usr/bin/env python3
"""Cada tramo "DATOS sin identificar" de un modulo del Nemesis del Vol. 3, contra la ROM de Nemesis entera: el
desplazamiento mas comun de sus trozos de 16 bytes que estan una sola vez en la ROM, cuantos bytes son iguales con
el, y los bloques D del desensamblado de Nemesis (src/pNN.notes, con el org de cada banco) que caen alli. Saca una
linea D por tramo. Si nada casa, lo dice (bytes a cero, 0xFF o sin sitio en la ROM).

Uso: trozo_de_rom.py <disco> <modulo>     (las lineas D por la salida)
"""
import collections
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from colecciones import DISCOS            # noqa: E402

N = os.path.join(AQUI, "..", "..", "NEMESIS_DISAM")
ORG = [0x4000, 0x6000, 0x8000, 0xA000, 0x6000, 0x8000, 0xA000, 0x8000, 0xA000, 0x8000, 0xA000, 0x8000,
       0xA000, 0x8000, 0x8000, 0x8000]    # el org de cada banco (su Makefile)


def bloques():
    out = []
    for b in range(16):
        p = os.path.join(N, "src", "p%02d.notes" % b)
        for ln in open(p, encoding="utf-8"):
            m = re.match(r"^D (0x[0-9A-Fa-f]+) (0x[0-9A-Fa-f]+) (\S+)\s+(.*)$", ln.rstrip("\n"))
            if m:
                a, z = int(m.group(1), 16), int(m.group(2), 16)
                out.append((b * 0x2000 + a - ORG[b], b * 0x2000 + z - ORG[b], b, a, m.group(3), m.group(4)))
    return out


def main():
    disco, mod = sys.argv[1:3]
    org = [o for m, s0, n, o in DISCOS[disco]["modulos"] if m == mod][0]
    img = open(os.path.join(AQUI, "..", "work", "%s_%s.bin" % (disco, mod)), "rb").read()
    asm = open(os.path.join(AQUI, "..", "src", "%s_%s.asm" % (disco, mod)), encoding="utf-8").read()
    rom = open(os.path.join(N, "nemesis.rom"), "rb").read()
    idx = {}
    for i in range(len(rom) - 16):
        k = rom[i:i + 16]
        idx[k] = None if k in idx else i
    bl = bloques()
    for a, z in re.findall(r"; DATOS sin identificar  0x([0-9a-f]+)\.\.0x([0-9a-f]+)", asm):
        a, z = int(a, 16), int(z, 16)
        t = img[a - org:z - org]
        if set(t) <= {0}:
            print("D 0x%04X 0x%04X ceros  a cero (%d bytes)" % (a, z, len(t)))
            continue
        if set(t) <= {0xFF}:
            print("D 0x%04X 0x%04X relleno  0xFF (%d bytes)" % (a, z, len(t)))
            continue
        c = collections.Counter()
        for j in range(0, len(t) - 16):
            h = idx.get(t[j:j + 16])
            if h is not None:
                c[h - j] += 1
        if not c:
            print("D 0x%04X 0x%04X sin_rom_%04X  %d bytes que no salen de la ROM de Nemesis (ni un trozo de 16 bytes "
                  "en comun)" % (a, z, a, len(t)))
            continue
        d = c.most_common(1)[0][0]
        igual = sum(1 for j in range(len(t)) if 0 <= d + j < len(rom) and rom[d + j] == t[j])
        b = d // 0x2000
        nombres = [x[4] for x in bl if x[0] < d + len(t) and x[1] > d]
        print("D 0x%04X 0x%04X rom_%05X  de la ROM de Nemesis, 0x%05X-0x%05X (banco %d, en el cartucho p%02d:%04X): "
              "%d de %d bytes iguales%s" % (a, z, d, d, d + len(t), b, b, d - b * 0x2000 + ORG[b], igual, len(t),
                                             ("; alli, " + ", ".join(nombres[:6])) if nombres else ""))


if __name__ == "__main__":
    main()
