#!/usr/bin/env python3
"""Pantallas del disco 2 del Vol. 1 (KING.USR, EDITOR) ejecutando el programa (tools/king_run.py) y pintando
la VRAM (tools/pantallas.py), sincronizadas como tools/omsx_vuelca.tcl: cada tecla cuenta desde la primera
pasada por su direccion (sin ella, por 0x8226: la tarea 1, el MODE SELECT), a 60 cuadros por segundo, y la VRAM se toma la vez N que se
pasa por la direccion dada. Si esta el volcado de openMSX (work/omsx/v1d2/<nombre>.vram), se cotejan.

Uso: king_pantallas.py <salida.png> <nombre> <direccion> <veces> [fila:bit:segundos[:direccion] ...]
"""
import collections
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from king_run import arranca_king  # noqa: E402
from msx2run import ParadaZ80  # noqa: E402
import pantallas  # noqa: E402

RAIZ = os.path.join(AQUI, "..")
INICIO_TECLAS = 0x8226
FIN = 0xFFFE


def main():
    sal, nombre, bp, veces = sys.argv[1], sys.argv[2], int(sys.argv[3], 0), int(sys.argv[4])
    teclas = []
    for t in sys.argv[5:]:
        p = t.split(":")
        teclas.append((int(p[0]), int(p[1]), float(p[2]), int(p[3], 0) if len(p) > 3 else INICIO_TECLAS))
    k = arranca_king()
    k.sp = (k.sp - 2) & 0xFFFF
    k._escribir16(k.sp, FIN)
    pc, vistas, eventos = 0x801F, 0, []
    pendientes = list(teclas)
    k.paradas = {bp} | {d for *_, d in teclas}
    while True:
        try:
            pc = k.corre(pc, tope=50_000, hasta=FIN)
        except ParadaZ80:
            pc = k.pc
        for t in [t for t in pendientes if t[3] == pc]:
            pendientes.remove(t)
            f, b, s, _ = t
            eventos += [(k.cuadros + round(s * 60), f, b, True), (k.cuadros + round((s + 0.2) * 60), f, b, False)]
            eventos.sort()
        while eventos and k.cuadros >= eventos[0][0]:
            _, f, b, abajo = eventos.pop(0)
            v = k.teclas.get(f, 0xFF)
            k.teclas[f] = (v & ~(1 << b)) if abajo else (v | (1 << b))
        if pc == bp:
            vistas += 1
            if vistas == veces:
                break
        if pc in k.paradas:
            k._una()
            pc = k.pc
    pantallas.screen2(k.vdp).save(sal)
    om = os.path.join(RAIZ, "work", "omsx", "v1d2", nombre + ".vram")
    if os.path.exists(om):
        o = open(om, "rb").read()
        d = [i for i in range(0x4000) if k.vdp.vram[i] != o[i]]
        print("%s: %d bytes distintos de openMSX %s" % (nombre, len(d), dict(collections.Counter(i // 0x800 for i in d))))
    print("%s: cuadro %d, tarea %d" % (nombre, k.cuadros, k.mem[0xD800]))


if __name__ == "__main__":
    main()
