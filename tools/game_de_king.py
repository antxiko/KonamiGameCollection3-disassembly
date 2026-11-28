#!/usr/bin/env python3
"""GAME.USR (disco 2 del Vol. 1) es la cola de KING.USR byte a byte: de 0xB92D a 0xCED7 los dos ficheros
son iguales (lo comprueba este guion antes de nada). Sus notas son las de src/vol1_d2_king.notes en ese
tramo, copiadas; delante se queda lo propio de GAME.USR (todo lo que hay en src/vol1_d2_game.notes antes
de la linea "# --- COPIADO DE KING.USR").

Uso: game_de_king.py
"""
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.join(AQUI, "..")
LO, HI = 0xB92D, 0xCED8
MARCA = "# --- COPIADO DE KING.USR (tools/game_de_king.py): sus notas de 0xB92D a 0xCED7; no editar aqui ---"


def main():
    k = open(os.path.join(RAIZ, "work", "vol1_d2_king.bin"), "rb").read()
    g = open(os.path.join(RAIZ, "work", "vol1_d2_game.bin"), "rb").read()
    n = HI - LO
    if g[7:7 + n] != k[LO - 0x7FF9:LO - 0x7FF9 + n]:
        sys.exit("GAME.USR ya no es la cola de KING.USR")
    p = os.path.join(RAIZ, "src", "vol1_d2_game.notes")
    propio = open(p, encoding="utf-8").read().split("\n" + MARCA)[0].rstrip("\n")
    copia = []
    for ln in open(os.path.join(RAIZ, "src", "vol1_d2_king.notes"), encoding="utf-8").read().split("\n"):
        m = re.match(r"^[CLDBF] 0x([0-9A-Fa-f]{4})", ln)
        if m and LO <= int(m.group(1), 16) < HI:
            copia.append(ln)
    open(p, "w", encoding="utf-8").write(propio + "\n" + MARCA + "\n" + "\n".join(copia) + "\n")
    print("GAME.USR: %d notas copiadas de KING.USR" % len(copia))


if __name__ == "__main__":
    main()
