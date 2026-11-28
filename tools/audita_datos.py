#!/usr/bin/env python3
"""Los bloques de datos (D) heredados de otro disco, contra los bytes: un D del destino con el mismo
nombre que uno de la fuente solo dice la verdad si sus bytes son los mismos. Lista los que no.

Uso: audita_datos.py <destino.notes> <destino.bin> <org> fuente.notes:fuente.bin:org ...
"""
import re
import sys


def bloques(notes):
    out = {}
    for ln in open(notes, encoding="utf-8"):
        m = re.match(r"^D 0x([0-9A-Fa-f]{4}) 0x([0-9A-Fa-f]{4}) (\S+)\s*(.*)$", ln.rstrip("\n"))
        if m:
            out.setdefault(m.group(3), (int(m.group(1), 16), int(m.group(2), 16), m.group(4)))
    return out


def main():
    dn, db, do = sys.argv[1], sys.argv[2], int(sys.argv[3], 0)
    dimg = open(db, "rb").read()
    dst = bloques(dn)
    malos = 0
    for arg in sys.argv[4:]:
        sn, sb, so = arg.split(":")
        so = int(so, 0)
        simg = open(sb, "rb").read()
        for nom, (a, b, t) in bloques(sn).items():
            if nom not in dst:
                continue
            x, y, tt = dst[nom]
            if dimg[x - do:y - do] != simg[a - so:b - so]:
                malos += 1
                print("DISTINTO %-26s 0x%04X-0x%04X (fuente 0x%04X-0x%04X, %d/%d B): %s" % (
                    nom, x, y, a, b, y - x, b - a, tt[:90]))
    print("%d bloques heredados con bytes distintos de la fuente" % malos)


if __name__ == "__main__":
    main()
