#!/usr/bin/env python3
"""Corta del disquete cada modulo nuevo (colecciones.py, `modulos`) y traza su flujo.

Semillas de cada modulo:
- su primera direccion (lo que se ejecuta al cargarlo);
- src/<disco>_<modulo>.entries (a mano: tablas, !skip, ...);
- cada direccion de src/<disco>_<modulo>.ejecutado (tools/cobertura.py) que el trazado
  estatico no alcanza: se anaden de una en una (la primera) y se vuelve a trazar;
- en los ganchos de 0xC800, cada call/jp de la imagen de su juego a 0xC800-0xC9FF;
- en las imagenes de los juegos, las instrucciones de su cartucho que casan (diferencias.py).

Salen work/<disco>_<modulo>.bin, .entries (todas las semillas), .blocks y .trace.json.

Uso: traza.py <disco> [modulo...]
"""
import json
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from colecciones import DISCOS             # noqa: E402

RAIZ = os.path.join(AQUI, "..")
SRC = os.path.join(RAIZ, "src")
WORK = os.path.join(RAIZ, "work")
SECTOR = 512


def lee_ejecutado(p):
    out = []
    if os.path.exists(p):
        for ln in open(p):
            ln = ln.split("#")[0].strip()
            if ln:
                out.append(int(ln, 0))
    return out


def llamadas_del_juego(nombre, i, gancho):
    """Destinos en 0xC800-0xC9FF de los `call nn` y `jp nn` de la imagen del juego i (sin SCC).
    Los condicionales no: en los datos del juego salen bytes que lo parecen (0xDC 0x8D 0xC8...);
    y tampoco los que caen en un byte a cero o a 0xFF del gancho (la cola del sector, sin usar: en los
    datos de Yie Ar Kung-Fu, 0x706E, hay un falso `jp 0xC9E1` que cae en el relleno 0xFF)."""
    import juegos
    img = juegos.imagen(nombre, i)[0]
    out = set()
    for j in range(len(img) - 2):
        if img[j] in (0xCD, 0xC3):
            d = img[j + 1] | (img[j + 2] << 8)
            if 0xC800 <= d < 0xCA00 and gancho[d - 0xC800] not in (0x00, 0xFF):
                out.add(d)
    return out


def directivas_del_cartucho(nombre, i):
    """Las directivas `!` del .entries del desensamblado del cartucho (las tablas tras un `call` a su
    despachadora, con su numero de entradas...), con su direccion llevada al disco por el mapa de bytes;
    las que no casan se quedan fuera. Sin esto, en Yie Ar Kung-Fu (Vol. 1) las tablas que van detras de
    `call despacha_por_la_tabla_de_al_lado` se trazaban como codigo."""
    import glob
    import re
    import diferencias
    from colecciones import cartucho
    cart = cartucho(nombre, i)
    if not cart or not cart["asm"]:
        return []
    ent = glob.glob(os.path.join(os.path.dirname(cart["asm"]), "*.entries"))
    if not ent:
        return []
    lleva = diferencias.mapa_bytes(nombre, i)
    import juegos
    img = juegos.imagen(nombre, i)[0]
    out = []
    for ln in open(ent[0], encoding="utf-8", errors="replace"):
        mo = re.match(r"^(![a-z_]+)\s+0x([0-9A-Fa-f]{4})(.*?)(#.*)?$", ln.rstrip("\n"))
        if not mo:
            continue
        a = int(mo.group(2), 16)
        x = lleva(a)
        for k in range(3, 12):
            if x is not None:
                break
            # la tabla (punteros recolocados) no casa: un byte casado de antes, si en el disco el `call`
            # sigue justo delante de la tabla (su destino tambien se recoloca, asi que el `call` no casa)
            y = lleva(a - k)
            if y is not None and 0x4000 <= y + k - 3 < 0x4000 + len(img) and img[y + k - 3 - 0x4000] == 0xCD:
                x = y + k
        if x is not None:
            out.append("%s 0x%04X%s   # del cartucho, 0x%s" % (mo.group(1), x, mo.group(3).rstrip(), mo.group(2).upper()))
        # y la despachadora a la que llama el `call` de delante de la tabla: declarada como rutina, sus
        # tablas se toman en todos los sitios desde donde se la llama
        rom_c = open(cart["rom"], "rb").read()
        o = a - 3 - 0x4000
        if mo.group(1) == "!tabla" and 0 <= o and rom_c[o] == 0xCD:
            t = rom_c[o + 1] | (rom_c[o + 2] << 8)
            d = lleva(t)
            if d is None and x is not None and 0x4000 <= x - 3 < 0x4000 + len(img) and img[x - 3 - 0x4000] == 0xCD:
                # la despachadora no casa por sus bytes (en Knightmare, Vol. 1, el principio de la imagen
                # cambia y 0x406C queda en 0x4046): el destino del `call` del disco, delante de la tabla
                d = img[x - 2 - 0x4000] | (img[x - 1 - 0x4000] << 8)
            if d is not None:
                linea = "!tabla 0x%04X   # despachadora (en el cartucho, 0x%04X)" % (d, t)
                if linea not in out:
                    out.append(linea)
            # con el numero de entradas del cartucho (`!tabla 0xTABLA N` en su .entries), ese `call` lleva
            # N: sin el tope, la tabla se leeria hasta el primer puntero que no casa
            n = re.match(r"\s+(\d+)\b", mo.group(3) or "")
            if n and x is not None and 0x4000 <= x - 3 and img[x - 3 - 0x4000] == 0xCD:
                out.append("!tabla_n 0x%04X %d   # del cartucho, 0x%s" % (x - 3, int(n.group(1)), mo.group(2).upper()))
    return out


def llamadas_del_gancho(nombre, i):
    """Los destinos en el juego (0x4000-0xBFFF) de los `call` y `jp` (tambien condicionales) del codigo
    trazado del gancho del juego i: las rutinas de cada cuadro que llama su interrupcion y las ordenes
    de sonido de la ROM a las que salta sin cartucho. Sin esto, en Antarctic Adventure (Vol. 1) su
    rutina de cada cuadro (0x40A9, con su despachadora) se queda sin trazar."""
    base = os.path.join(WORK, "%s_gancho_j%d" % (nombre, i))
    if not os.path.exists(base + ".trace.json"):
        return set()
    b = open(base + ".bin", "rb").read()
    out = set()
    for k, a, z in json.load(open(base + ".trace.json"))["blocks"]:
        if k != "c":
            continue
        for x in range(a - 0xC800, z - 0xC800 - 2):
            if b[x] in (0xCD, 0xC3, 0xC2, 0xCA, 0xD2, 0xDA, 0xC4, 0xCC, 0xD4, 0xDC):
                d = b[x + 1] | (b[x + 2] << 8)
                if 0x400C <= d < 0xC000:   # 0x4000-0x400B: la tabla de entradas de la imagen SCC, no el juego
                    out.add(d)
    return out


def traza(nombre, m, s0, n, org, dsk):
    base = os.path.join(WORK, "%s_%s" % (nombre, m))
    binp = base + ".bin"
    open(binp, "wb").write(dsk[s0 * SECTOR:(s0 + n) * SECTOR])
    manual = []
    pm = os.path.join(SRC, "%s_%s.entries" % (nombre, m))
    if os.path.exists(pm):
        manual = [ln.rstrip("\n") for ln in open(pm)]
    semillas = {org}
    if m.startswith("juego_j"):
        # la imagen del juego: el trazado de su cartucho llevado al disco (semillas y, en el
        # .nocode, lo que alli son datos); la entrada 0x4000 no: ahi va la cabecera
        import diferencias
        sem, datos = diferencias.trazado_del_cartucho(nombre, int(m[len("juego_j"):]))
        import juegos
        img = juegos.imagen(nombre, int(m[len("juego_j"):]))
        semillas = set(sem) | {img[1]}   # la entrada en el disco
        semillas |= llamadas_del_gancho(nombre, int(m[len("juego_j"):]))
        manual += directivas_del_cartucho(nombre, int(m[len("juego_j"):]))
        # las rutinas que saltan por la tabla que va tras su `call` (`add a,a / pop hl ... jp (hl)`):
        # sin esto el trazado lee la tabla como codigo (sus punteros, reubicados, no casan con el cartucho)
        for k in range(len(img[0]) - 14):
            if img[0][k:k + 2] == b"\x87\xE1" and 0xE9 in img[0][k + 2:k + 14]:
                manual.append("!tabla 0x%04X   # despachadora (traza.py)" % (org + k))
        with open(os.path.join(SRC, "%s_%s.nocode" % (nombre, m)), "w") as f:
            f.write("# tools/traza.py: los datos del trazado del cartucho, llevados al disco (no editar)\n")
            f.write("".join("0x%04X 0x%04X\n" % r for r in datos))
            # y lo que se ha leido que son datos (src/<disco>_<modulo>.nocode_mano: la tabla de musicas del
            # Nemesis del cartucho de sonido del Vol. 3, que el trazado del cartucho daba por codigo)
            pmano = os.path.join(SRC, "%s_%s.nocode_mano" % (nombre, m))
            if os.path.exists(pmano):
                f.write(open(pmano, encoding="utf-8").read())
    if DISCOS[nombre].get("despachadoras") and not m.startswith("juego_j"):
        # las despachadoras de Konami (`add a,a / pop hl ... jp (hl)`, la tabla tras su `call`), como en
        # los juegos; en el disco 2 del Vol. 1 el juego va casi entero por ellas
        img_m = dsk[s0 * SECTOR:(s0 + n) * SECTOR]
        for k in range(len(img_m) - 14):
            if img_m[k:k + 2] == bytes([0x87, 0xE1]) and 0xE9 in img_m[k + 2:k + 14]:
                manual.append("!tabla 0x%04X   # despachadora (traza.py)" % (org + k))
    if m.startswith("gancho_j"):
        semillas |= llamadas_del_juego(nombre, int(m[len("gancho_j"):]), dsk[s0 * SECTOR:(s0 + n) * SECTOR])
    ejec = lee_ejecutado(os.path.join(SRC, "%s_%s.ejecutado" % (nombre, m)))
    nocode = os.path.join(SRC, "%s_%s.nocode" % (nombre, m))
    while True:
        with open(base + ".entries", "w") as f:
            f.write("\n".join(manual + ["0x%04X" % a for a in sorted(semillas)]) + "\n")
        r = subprocess.run([sys.executable, os.path.join(AQUI, "z80trace.py"), binp, hex(org),
                            base + ".entries", base, nocode], capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(r.stdout + r.stderr)
        tr = json.load(open(base + ".trace.json"))
        codigo = set()
        for k, a, b in tr["blocks"]:
            if k == "c":
                codigo.update(range(a, b))
        falta = [a for a in ejec if a not in codigo and a not in semillas]
        if not falta:
            break
        semillas.add(falta[0])
    print("%-10s %s" % (m, r.stdout.strip().splitlines()[2] if r.stdout else ""))
    print("           semillas %d, puntos ciegos %d" % (len(semillas), len(tr["blind"])))


def main():
    nombre = sys.argv[1]
    dsk = open(os.path.join(RAIZ, "disk", nombre + ".dsk"), "rb").read()
    solo = set(sys.argv[2:])     # traza.py <disco> [modulo...]: solo esos
    for m, s0, n, org in DISCOS[nombre]["modulos"]:
        if solo and m not in solo:
            continue
        traza(nombre, m, s0, n, org, dsk)


if __name__ == "__main__":
    main()
