#!/usr/bin/env python3
"""Las etiquetas orden_XX de una imagen SCC contra sus tablas de ordenes (las que salta el motor:
`ld hl,TABLA / add a,a / ld e,a / ld d,0 / add hl,de / ld e,(hl) / inc hl / ld d,(hl) / ex de,hl / jp (hl)`;
0xE0-0xFE por sus 5 bits, 31 entradas, y 0xD0-0xDF por sus 4 bits, 16). Una etiqueta orden_XX que no esta en el
manejador de XX es herencia mal casada. Con --arregla escribe las lineas L buenas (y quita las malas) al final de
las notas.

Uso: coteja_ordenes.py <disco> <modulo> [--arregla]
"""
import os
import re
import struct
import sys

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def tablas(img):
    pat = bytes.fromhex("5f1600195e2356ebe9")
    out = []
    i = 0
    while True:
        i = img.find(pat, i)
        if i < 0:
            break
        if img[i - 4] == 0x21 and img[i - 1] == 0x87:
            out.append(struct.unpack_from("<H", img, i - 3)[0])
        i += 1
    return out


def main():
    disco, modulo = sys.argv[1:3]
    img = open(os.path.join(RAIZ, "work", "%s_%s.bin" % (disco, modulo)), "rb").read()
    w = lambda a: struct.unpack_from("<H", img, a - 0x4000)[0]  # noqa: E731
    t = tablas(img)
    largas = [x for x in t if all(0x4000 <= w(x + 2 * k) < 0xC000 for k in range(31))]
    # la de 31 (0xE0-0xFE) y la de 16 (0xD0-0xDF): la de 16 lleva un 0xD0-0xD5 que van al mismo sitio
    h = {}
    for x in t:
        n = 31 if len(set(w(x + 2 * k) for k in range(6))) > 2 else 16
        base = 0xE0 if n == 31 else 0xD0
        for k in range(n):
            h.setdefault(w(x + 2 * k), []).append(base + k)
    notes = os.path.join(RAIZ, "src", "%s_%s.notes" % (disco, modulo))
    malas = []
    for ln in open(notes, encoding="utf-8"):
        m = re.match(r"^L (0x[0-9A-Fa-f]+) orden_([0-9A-F]{2})(?:_[0-9A-F]{2})*\b", ln)
        if m:
            a, o = int(m.group(1), 16), int(m.group(2), 16)
            if o not in h.get(a, []):
                malas.append((a, o, ln.strip()))
    for a, o, ln in malas:
        print("MAL 0x%04X orden_%02X (alli van: %s)" % (a, o, " ".join("%02X" % x for x in h.get(a, [])) or "ninguna"))
    print("%s %s: tablas %s; %d etiquetas orden_ mal" % (disco, modulo, " ".join("0x%04X" % x for x in t), len(malas)))
    if "--arregla" in sys.argv:
        L = open(notes, encoding="utf-8").read().splitlines()
        quita = {ln for a, o, ln in malas}
        L = [x for x in L if x.strip() not in quita]
        L.append("# --- las etiquetas de las ordenes, por sus tablas (tools/coteja_ordenes.py) ---")
        for a, os_ in sorted(h.items()):
            nom = "orden_" + "_".join("%02X" % x for x in sorted(set(os_)))
            if not any(re.match(r"^L 0x%04X " % a, x) for x in L):
                L.append("L 0x%04X %s  la orden %s de la partitura" % (a, nom, " / ".join("0x%02X" % x for x in sorted(set(os_)))))
        open(notes, "w", encoding="utf-8").write("\n".join(L) + "\n")
    return 1 if malas else 0


if __name__ == "__main__":
    sys.exit(main())
