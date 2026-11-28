#!/usr/bin/env python3
"""Los bancos 0-3 del desensamblado de Nemesis de la serie (NEMESIS_DISAM: p00-p03, en 0x4000-0xBFFF)
juntos en un listado, unas notas, un trazado y una ROM de 32 KB (work/nemesis_0_3/), para cotejar con
ellos, como con un cartucho de 32 KB, los dos Nemesis del Vol. 3: el del disco (0x300-0x32B) y el que se
carga en el cartucho de sonido (sus bancos 0-3, 0x210-0x24F).

Uso: nemesis_0_3.py
"""
import json
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
N = os.path.join(AQUI, "..", "..", "NEMESIS_DISAM")
O = os.path.join(AQUI, "..", "work", "nemesis_0_3")
os.makedirs(O, exist_ok=True)
asm, notes, bl, en = [], [], [], []
for p in ["00", "01", "02", "03"]:
    asm.append(open(os.path.join(N, "src", "nemesis_p%s.asm" % p), encoding="utf-8").read())
    notes.append(open(os.path.join(N, "src", "p%s.notes" % p), encoding="utf-8").read())
    t = json.load(open(os.path.join(N, "work", "p%s.trace.json" % p)))
    bl += t["blocks"]
    en += t.get("entries", [])
open(os.path.join(O, "nemesis_0_3.asm"), "w", encoding="utf-8").write("\n".join(asm))
open(os.path.join(O, "nemesis_0_3.notes"), "w", encoding="utf-8").write("\n".join(notes))
# sus .entries (las directivas `!tabla` y `!tabla_n` de las despachadoras: traza.py las lleva al disco)
open(os.path.join(O, "nemesis_0_3.entries"), "w", encoding="utf-8").write(
    "\n".join(open(os.path.join(N, "src", "p%s.entries" % p), encoding="utf-8").read() for p in ["00", "01", "02", "03"]))
json.dump({"blocks": bl, "entries": en}, open(os.path.join(O, "nemesis_0_3.trace.json"), "w"))
open(os.path.join(O, "nemesis_0_3.rom"), "wb").write(open(os.path.join(N, "nemesis.rom"), "rb").read()[:0x8000])
print("work/nemesis_0_3: %d bloques, %d entradas" % (len(bl), len(en)))
