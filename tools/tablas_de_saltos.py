#!/usr/bin/env python3
"""Los tramos "DATOS sin identificar" que empiezan justo detras de un `call` a una despachadora (las
rutinas declaradas `!tabla` en el .entries del trazado): son su tabla de saltos. Se cuentan los punteros
seguidos que caen en codigo trazado (con `!tabla_n` para ese `call`, como mucho esos) y sale una linea D
por tabla; lo que sobra del tramo se deja sin tocar.

Uso: tablas_de_saltos.py <disco> <modulo>     (escribe work/<disco>_<modulo>.saltos.notes)
"""
import json
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.join(AQUI, "..")


def main():
    disco, mod = sys.argv[1:3]
    base = os.path.join(RAIZ, "work", "%s_%s" % (disco, mod))
    asm = open(os.path.join(RAIZ, "src", "%s_%s.asm" % (disco, mod)), encoding="utf-8").read()
    tr = json.load(open(base + ".trace.json"))
    codigo = set()
    for k, a, b in tr["blocks"]:
        if k == "c":
            codigo.update(range(a, b))
    desp, topes = set(), {}
    for ln in open(base + ".entries"):
        ln = ln.split("#")[0].strip()
        if ln.lower().startswith("!tabla_n"):
            _, a, n = ln.split()[:3]
            topes[int(a, 0)] = int(n, 0)
        elif ln.lower().startswith("!tabla"):
            desp.add(int(ln.split()[1], 0))
    img = open(base + ".bin", "rb").read()
    org = tr.get("org")
    if org is None:
        org = min(a for _, a, _ in tr["blocks"])
    lineas = asm.splitlines()
    out = []
    for i, ln in enumerate(lineas):
        mo = re.search(r"DATOS sin identificar\s+0x([0-9a-f]+)\.\.0x([0-9a-f]+)", ln)
        if not mo:
            continue
        a, b = int(mo.group(1), 16), int(mo.group(2), 16)
        c = a - 3
        if not (org <= c and img[c - org] == 0xCD):
            continue
        destino = img[c - org + 1] | (img[c - org + 2] << 8)
        if destino not in desp:
            continue
        ptr = []
        x = a
        # mas alla del tramo si hace falta (un bloque D heredado puede partir la tabla), pero nunca sobre
        # codigo trazado ni pasado el numero de entradas del `!tabla_n`
        while x + 1 - org < len(img) and x not in codigo and x + 1 not in codigo:
            p = img[x - org] | (img[x - org + 1] << 8)
            if p not in codigo or len(ptr) >= topes.get(c, 999):
                break
            ptr.append(p)
            x += 2
        if not ptr:
            continue
        out.append("D 0x%04X 0x%04X tabla_de_saltos_%04x  Tabla de saltos de la despachadora 0x%04X tras el call de 0x%04X: "
                   "%d punteros a rutinas (%s)" % (a, a + 2 * len(ptr), a, destino, c, len(ptr),
                                                   ", ".join("0x%04X" % p for p in ptr)))
    open(base + ".saltos.notes", "w", encoding="utf-8").write("\n".join(out) + "\n")
    print("%s %s: %d tablas" % (disco, mod, len(out)))


if __name__ == "__main__":
    main()
