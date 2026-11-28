#!/usr/bin/env python3
"""Los tramos "DATOS sin identificar" de la imagen de un juego, llevados a su sitio en el cartucho por
los bytes casados de alrededor (diferencias.mapa_bytes, al reves), y lo que son alli:

  - si en el cartucho son CODIGO (su trazado): una semilla para el trazado del disco (se escribe
    en src/<disco>_juego_jN.entries con su motivo, solo con --escribe);
  - si caen en un bloque D de las notas del cartucho: ese bloque, con su texto (las direcciones de
    4 cifras llevadas al disco; las que no casan, marcadas "del cartucho"). Si los bytes no son los
    mismos se mira palabra a palabra: si cada diferencia es una palabra del cartucho que, llevada
    por el mapa, da la del disco, se dice "con sus punteros recolocados"; si no, "con N bytes
    distintos del cartucho";
  - si no casan los dos lados con el mismo largo, o en el cartucho no hay nada: se lista para leerlo.

Uso: hereda_tramos.py <disco> <n> [--escribe]   (las lineas D van a work/<disco>_juego_j<n>.tramos.notes)
"""
import json
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import diferencias  # noqa: E402
import juegos  # noqa: E402
from colecciones import cartucho  # noqa: E402

RAIZ = os.path.join(AQUI, "..")


def main():
    nombre, i = sys.argv[1], int(sys.argv[2])
    escribe = "--escribe" in sys.argv
    m = "juego_j%d" % i
    asm = open(os.path.join(RAIZ, "src", "%s_%s.asm" % (nombre, m)), encoding="utf-8").read()
    img = juegos.imagen(nombre, i)[0]
    cart = cartucho(nombre, i)
    rom_c = open(cart["rom"], "rb").read()
    lleva = diferencias.mapa_bytes(nombre, i)
    inv = {}
    for c in range(0x4000, 0x4000 + len(rom_c)):
        d = lleva(c)
        if d is not None:
            inv[d] = c
    codigo = [(a, b) for k, a, b in json.load(open(cart["trace"]))["blocks"] if k == "c"]
    bloques = []
    for ln in open(cart["notes"], encoding="utf-8"):
        mo = re.match(r"^D 0x([0-9A-Fa-f]{4}) 0x([0-9A-Fa-f]{4}) (\S+)\s*(.*)$", ln.rstrip("\n"))
        if mo:
            bloques.append((int(mo.group(1), 16), int(mo.group(2), 16), mo.group(3), mo.group(4)))

    def numeros(t):
        def f(mo):
            v = int(mo.group(1), 16)
            if not 0x4000 <= v < 0xC000:
                return mo.group(0)
            w = lleva(v)
            return "0x%04X" % w if w is not None else "0x%04X del cartucho" % v
        return re.sub(r"0x([0-9A-Fa-f]{4})\b", f, t)

    def ancla(a, b):
        for k in range(1, 9):
            if a - k in inv:
                c0 = inv[a - k] + k
                break
        else:
            c0 = None
        for k in range(0, 8):
            if b + k in inv:
                c1 = inv[b + k] - k
                break
        else:
            c1 = None
        if c0 is not None and c1 is not None and c1 - c0 == b - a:
            return c0
        if c0 is not None and c1 is None:
            return c0
        if c1 is not None and c0 is None:
            return c1 - (b - a)
        return None

    out, semillas, leer = [], [], []
    for a, b in ((int(x, 16), int(y, 16)) for x, y in re.findall(
            r"DATOS sin identificar\s+0x([0-9a-f]+)\.\.0x([0-9a-f]+)", asm)):
        c = ancla(a, b)
        if c is None:
            # sin vecinos casados (codigo recolocado alrededor): trozos de 6 bytes del propio tramo que
            # esten una sola vez en la ROM del cartucho, y el desplazamiento que mas se repite
            from collections import Counter
            cuenta = Counter()
            for k in range(a, b - 6):
                s = img[k - 0x4000:k - 0x4000 + 6]
                if len(set(s)) < 3:
                    continue
                p = rom_c.find(s)
                if p >= 0 and rom_c.find(s, p + 1) < 0:
                    cuenta[0x4000 + p - k] += 1
            if cuenta and cuenta.most_common(1)[0][1] >= 2:
                c = a + cuenta.most_common(1)[0][0]
        if c is None or not 0x4000 <= c or c + (b - a) > 0x4000 + len(rom_c):
            leer.append((a, b, "sin sitio en el cartucho"))
            continue
        if any(x <= c < y for x, y in codigo):
            semillas.append((a, c))
            continue
        hit = [bl for bl in bloques if bl[0] <= c < bl[1]]
        if not hit:
            leer.append((a, b, "cartucho 0x%04X: ni codigo ni bloque D" % c))
            continue
        x, y, nom, texto = hit[0]
        if c + (b - a) > y:
            # el tramo se pasa del bloque: el D solo hasta su final, y lo de detras, si en el cartucho es
            # codigo, una semilla (si no, se queda para la vuelta siguiente)
            corte = a + (y - c)
            if any(p <= y < q for p, q in codigo):
                semillas.append((corte, y))
            b = corte
        d0, d1 = img[a - 0x4000:b - 0x4000], rom_c[c - 0x4000:c + (b - a) - 0x4000]
        if d0 == d1:
            como = ""
        else:
            dif = [k for k in range(len(d0)) if d0[k] != d1[k]]
            puntero = 0
            for k in dif:
                for j in (k - 1, k):
                    if 0 <= j and j + 1 < len(d0):
                        w = d1[j] | (d1[j + 1] << 8)
                        if 0x4000 <= w < 0xC000 and lleva(w) == (d0[j] | (d0[j + 1] << 8)):
                            puntero += 1
                            break
            como = (" (con sus punteros recolocados)" if puntero == len(dif) else
                    " (con %d bytes distintos del cartucho)" % len(dif))
        entero = (x == c and y == c + (b - a))
        nombre_d = nom if entero else "%s_%04X" % (nom, a)
        pre = "" if entero else "parte (0x%04X-0x%04X del cartucho) de %s: " % (c, c + (b - a), nom)
        out.append("D 0x%04X 0x%04X %s  %s%s%s" % (a, b, nombre_d, pre, numeros(texto), como))
    p = os.path.join(RAIZ, "work", "%s_%s.tramos.notes" % (nombre, m))
    open(p, "w", encoding="utf-8").write("\n".join(out) + "\n")
    print("%d bloques D -> %s; %d semillas de codigo; %d para leer" % (len(out), p, len(semillas), len(leer)))
    for a, c in semillas:
        print("  codigo: 0x%04X (en el cartucho, 0x%04X)" % (a, c))
    for a, b, por in leer:
        print("  leer: 0x%04X-0x%04X (%s)" % (a, b, por))
    if escribe and semillas:
        e = os.path.join(RAIZ, "src", "%s_%s.entries" % (nombre, m))
        with open(e, "a", encoding="utf-8") as f:
            f.write("# codigo en el cartucho, llevado por los bytes casados de alrededor (tools/hereda_tramos.py)\n")
            for a, c in semillas:
                f.write("0x%04X   # en el cartucho, 0x%04X\n" % (a, c))


if __name__ == "__main__":
    main()
