#!/usr/bin/env python3
"""Las rutinas flojas de la imagen de un juego (tools/densidad.py), con los comentarios de la misma rutina del
cartucho: su sitio en el cartucho sale del mapa byte a byte (tools/diferencias.py) o, si no casa, de buscar la
forma de sus cinco primeras instrucciones (direcciones tapadas) en el codigo del cartucho, donde este una sola vez.
Desde ahi se recorren las dos a la vez mientras las instrucciones tengan la misma forma y se lleva cada comentario
(los que nombran direcciones de 4 cifras, con "(direcciones del cartucho)" detras) y el nombre de la rutina si en
el disco solo tiene uno de L_xxxx.

Uso: comenta_flojas.py <disco> <n>     (las lineas para el .notes por la salida)
"""
import json
import os
import re
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import diferencias                       # noqa: E402
import juegos                            # noqa: E402
import lee_cambios                       # noqa: E402
from colecciones import cartucho         # noqa: E402
from comenta_cambios import forma        # noqa: E402

RAIZ = os.path.join(AQUI, "..")


def notas(p):
    L, C = {}, {}
    for ln in open(p, encoding="utf-8"):
        t = ln.rstrip("\n").split(None, 3)
        if len(t) >= 2 and t[0] == "L" and t[1].startswith("0x"):
            L[int(t[1], 16)] = (t[2], t[3] if len(t) > 3 else "")
        elif len(t) >= 2 and t[0] == "C" and t[1].startswith("0x"):
            C[int(t[1], 16)] = ln.rstrip("\n").split(None, 2)[2] if len(ln.split(None, 2)) > 2 else ""
    return L, C


def main():
    disco, i = sys.argv[1], int(sys.argv[2])
    asm = os.path.join(RAIZ, "src", "%s_juego_j%d.asm" % (disco, i))
    r = subprocess.run([sys.executable, os.path.join(AQUI, "densidad.py"), asm], capture_output=True, text=True)
    flojas = [int(m.group(1), 16) for m in re.finditer(r"^\s+\S+\s+0x([0-9A-F]{4})\s+\d+ instr", r.stdout, re.M)]
    img = juegos.imagen(disco, i)[0]
    rom = juegos.rom(disco, i)
    cart = cartucho(disco, i)
    lleva = diferencias.mapa_bytes(disco, i)
    inv = {}
    for c in range(0x4000, 0x4000 + len(rom)):
        x = lleva(c)
        if x is not None:
            inv.setdefault(x, c)
    code = set()
    for k, a, b in json.load(open(cart["trace"]))["blocks"]:
        if k == "c":
            code.update(range(a, b))
    ya_L, ya_C = notas(os.path.join(RAIZ, "src", "%s_juego_j%d.notes" % (disco, i)))
    cL, cC = notas(cart["notes"])
    out = []
    for a in flojas:
        f = lambda b, o, n: [forma(t) for t in lee_cambios.dasm(b[o - 0x4000:o - 0x4000 + 4 * n], o)[:n]]  # noqa
        c = inv.get(a)
        if c is None or f(rom, c, 3) != f(img, a, 3):
            fa = f(img, a, 5)
            cand = [x for x in range(0x4000, 0x4000 + len(rom) - 20) if x in code and rom[x - 0x4000] == img[a - 0x4000]
                    and f(rom, x, 5) == fa]
            c = cand[0] if len(cand) == 1 else None
        if c is None:
            continue
        di = lee_cambios.dasm(img[a - 0x4000:a - 0x4000 + 200], a)
        ci = lee_cambios.dasm(rom[c - 0x4000:c - 0x4000 + 200], c)
        n = 0
        for td, tc in zip(di, ci):
            if forma(td) != forma(tc):
                break
            xd, xc = int(td.split(";")[-1], 16), int(tc.split(";")[-1], 16)
            if xc in cC and xd not in ya_C and cC[xc]:
                t = cC[xc]
                if re.search(r"0x[0-9A-Fa-f]{4}", t):
                    t += " (direcciones del cartucho)"
                out.append("C 0x%04X %s" % (xd, t))
                n += 1
            if td.split(";")[0].strip().startswith(("ret", "jp ")) and not td.split(";")[0].strip().startswith("jp (") \
                    and "," not in td.split(";")[0]:
                break
        if c in cL and (a not in ya_L or ya_L[a][0].startswith("L_")):
            nom, txt = cL[c]
            out.append("L 0x%04X %s  %s" % (a, nom, txt + (" (en el cartucho, 0x%04X)" % c)))
        if n:
            print("# 0x%04X <- cartucho 0x%04X: %d comentarios" % (a, c, n), file=sys.stderr)
    print("\n".join(out))


if __name__ == "__main__":
    main()
