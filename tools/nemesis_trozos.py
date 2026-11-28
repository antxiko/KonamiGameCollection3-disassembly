#!/usr/bin/env python3
"""Los trozos que los dos Nemesis del Vol. 3 leen del disco YA JUGANDO, fase a fase, contra la ROM del cartucho:
de donde de la ROM sale cada uno (banco y direccion) y cuantos bytes son iguales.

Las lecturas salen de EJECUTAR el disco (tools/mapa.py: el Nemesis del disco con cada fase 1-9 por sus rutinas de
carga, y el del cartucho de sonido por sus tres cargas de los bancos 4 y 5). Cada trozo se casa con la ROM por su
desplazamiento mas comun (trozos de 16 bytes que estan una sola vez en la ROM) y se cuentan los bytes iguales
con ese desplazamiento; si el trozo lleva dos o tres partes de sitios distintos de la ROM, se dan las tres primeras.

Uso: nemesis_trozos.py            la tabla
     nemesis_trozos.py json       work/vol3_nemesis_trozos.json
"""
import collections
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import mapa                                  # noqa: E402
from kgc_run import lee_disco               # noqa: E402

ROM = os.path.join(AQUI, "..", "..", "NEMESIS_DISAM", "nemesis.rom")


def trozos():
    """[(quien, sector, n, destino)] sin repetir, de lo que se lee jugando."""
    vistos, out = set(), []
    for d, s, n, dst in mapa.lecturas("vol3"):
        if d in ("j4+juego", "j4+scc+juego") and (s, n) not in vistos:
            vistos.add((s, n))
            out.append(("disco" if d == "j4+juego" else "cartucho", s, n, dst))
    return sorted(out, key=lambda x: x[1])


def casa(trozo, rom, idx):
    cuenta = collections.Counter()
    for j in range(0, len(trozo) - 16, 16):
        h = idx.get(trozo[j:j + 16])
        if h is not None:
            cuenta[h - j] += 1
    partes = []
    for d, _ in cuenta.most_common(3):
        iguales = sum(1 for j in range(len(trozo)) if 0 <= d + j < len(rom) and rom[d + j] == trozo[j])
        partes.append(dict(rom=d, banco=d // 0x2000 if d >= 0 else None, iguales=iguales))
    return partes


def main():
    dsk = lee_disco("vol3")
    rom = open(ROM, "rb").read()
    idx = {}
    for i in range(len(rom) - 16):
        k = rom[i:i + 16]
        idx[k] = None if k in idx else i
    idx = {k: v for k, v in idx.items() if v is not None}
    out = []
    for quien, s, n, dst in trozos():
        t = dsk[s * 512:(s + n) * 512]
        out.append(dict(nemesis=quien, sector=s, sectores=n, destino=dst, bytes=len(t),
                        ceros=sum(1 for x in t if x == 0), partes=casa(t, rom, idx)))
    if sys.argv[1:] == ["json"]:
        json.dump(out, open(os.path.join(AQUI, "..", "work", "vol3_nemesis_trozos.json"), "w"), indent=1)
    for x in out:
        p = "; ".join("ROM 0x%05X (banco %s): %d iguales" % (q["rom"], q["banco"], q["iguales"]) for q in x["partes"])
        print("%-8s 0x%03X x%2d -> 0x%04X  %5d B  %s" % (x["nemesis"], x["sector"], x["sectores"], x["destino"],
                                                         x["bytes"], p or "nada de la ROM"))


if __name__ == "__main__":
    main()
