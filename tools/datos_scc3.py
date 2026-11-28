#!/usr/bin/env python3
"""Las lineas D de los datos de una imagen SCC del Vol. 3, donde el orden de los datos NO es el del
Vol. 2 (tools/datos_scc.py): en Super Cobra y Sky Jaguar la tabla de ondas va primero y las musicas
despues; en TwinBee la tabla de musicas empieza pegada al codigo. Aqui cada bloque sale de su puntero
en el codigo y de lo medido ejecutando el motor (work/<disco>_<modulo>.lecturas.json):

  tabla_ondas   el `ld de,TABLA` de la orden 0xF8 (la entrada A de la tabla); tantos punteros como
                caben antes de la primera onda
  ondas         de la primera onda a la ultima + 32
  tabla_musicas el `ld hl,TABLA` de empieza_musica; la entrada 0 no se pide (el numero lleva el
                bit 7 y 0x80 no llega), asi que se cuenta desde TABLA + 2 hasta la primera cabecera
  cabeceras     de la primera cabecera a la ultima + 18
  envolventes   el `ld hl,N` de tabla_b2_0 hasta el bloque siguiente
  efectos       el `ld de,N` de "la tabla de los efectos" (el motor PSG del cartucho), y su tabla de
                duraciones si la hay (`ld hl,N` de lee_la_duracion_y_el_semitono)
Lo que queda entre bloques se parte por quien lo lee (motor SCC o efectos PSG), como datos_scc.py;
lo que nadie lee se junta con el bloque de delante y se cuenta.

Uso: datos_scc3.py <disco> <modulo>   (saca las lineas para el .notes por la salida)
"""
import json
import os
import re
import struct
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def main():
    disco, modulo = sys.argv[1:3]
    img = open(os.path.join(RAIZ, "work", "%s_%s.bin" % (disco, modulo)), "rb").read()
    asm = open(os.path.join(RAIZ, "src", "%s_%s.asm" % (disco, modulo)), encoding="utf-8").read()
    lec = {int(k, 16): v for k, v in json.load(open(os.path.join(
        RAIZ, "work", "%s_%s.lecturas.json" % (disco, modulo)))).items()}
    w = lambda a: struct.unpack_from("<H", img, a - 0x4000)[0]  # noqa: E731
    fin_img = 0x4000 + len(img)
    ultimo = max(i for i in range(len(img)) if img[i]) + 0x4000 + 1

    def tras(etiqueta, patron):
        """el valor de la primera instruccion `patron` (ld hl,0NNNNh...) desde la etiqueta"""
        m = re.search(r"^%s:.*?\n(?:(?!^\w+:).*\n)*?\t%s0([0-9a-f]{4})h" % (etiqueta, patron), asm, re.M)
        return int(m.group(1), 16) if m else None

    musica0 = int(re.search(r"^\tld hl,0d28[12]h\t+;([0-9a-f]{4})", asm, re.M).group(1), 16)
    tm = int(re.search(r"\tld hl,0([0-9a-f]{4})h\t+;[0-9a-f]{4}\s*;\s*la tabla de las musicas", asm).group(1), 16)
    f8 = int(re.search(r"\tld de,0([0-9a-f]{4})h\t+;[0-9a-f]{4}\s*;\s*la entrada A de la tabla de 0x", asm).group(1), 16)
    env = tras("tabla_b2_0", "ld hl,")
    m = re.search(r"\tld de,0([0-9a-f]{4})h\t+;[0-9a-f]{4}\s*;\s*la tabla de los efectos", asm)
    efe = int(m.group(1), 16) if m else None
    m = re.search(r"\tld hl,0([0-9a-f]{4})h\t+;[0-9a-f]{4}\s*;\s*la tabla de las ocho duraciones", asm)
    dur = int(m.group(1), 16) if m else None

    ondas = []
    a = f8
    while not ondas or a < min(ondas):
        ondas.append(w(a))
        a += 2
    bl = [(f8, a, "tabla_ondas", "%d punteros a las ondas (orden 0xF8)" % len(ondas), "w8"),
          (min(ondas), max(ondas) + 32, "ondas", "las formas de onda del SCC: 32 muestras desde cada puntero "
           "(los punteros van de 32 en 32 y alguno se solapa)", "16")]
    cab = []
    a = tm + 2
    while not cab or a < min(cab):
        cab.append(w(a))
        a += 2
    bl.append((tm + 2, a, "tabla_musicas", "%d punteros, uno por musica (A and 0x7F) desde la 1, a su cabecera: "
               "empieza_musica lee en 0x%04X + 2A y la entrada 0 no se pide" % (len(cab), tm), "w8"))
    bl.append((min(cab), max(cab) + 18, "cabeceras_musicas", "las cabeceras: empieza_musica copia 18 bytes de "
               "cada una (canales, prioridad y una direccion por canal); se solapan", None))
    siguientes = sorted(x for x in [efe, dur, f8, min(ondas), tm + 2, min(cab)] if x and x > env)
    bl.append((env, siguientes[0] if siguientes else ultimo, "envolventes", "las tablas de envolventes de "
               "volumen (tabla_b2_0 a tabla_b4, segun +9 bits 2-4) y sus pasos", None))
    if efe:
        # la entrada 0 no se pide (0xFF63/0xFF64: basura); de la 1 en adelante, hasta el primer guion apuntado
        n, prim = 1, fin_img
        while efe + 2 * n < min(prim, dur or fin_img):
            v = w(efe + 2 * n)
            if efe < v < prim:
                prim = v
            n += 1
        bl.append((efe, efe + 2 * n, "tabla_efectos", "la tabla de los efectos del cartucho (su motor PSG): %d "
                   "punteros a sus guiones; la entrada 0 no se pide" % n, "w8"))
    if dur:
        bl.append((dur, dur + 8, "duraciones", "las ocho duraciones de nota del motor de efectos del cartucho", None))
    bl.sort()
    for k in range(len(bl) - 1):          # la ultima cabecera sigue en las envolventes: se corta alli
        a, b, nom, txt, f = bl[k]
        if b > bl[k + 1][0]:
            bl[k] = (a, bl[k + 1][0], nom, txt + " (la ultima sigue en %s)" % bl[k + 1][2], f)
    # los huecos entre bloques: por quien lo lee
    out, pos = [], bl[0][0]
    hechos = []
    for a, b, nom, txt, f in bl:
        if a > pos:
            hechos += huecos(pos, a, lec, musica0)
        if a < pos:
            raise SystemExit("se pisan: %s en 0x%04X (va por 0x%04X)" % (nom, a, pos))
        hechos.append((a, b, nom, txt, f))
        pos = b
    hechos += huecos(pos, ultimo, lec, musica0)
    leidos = lambda a, b: sum(1 for x in range(a, b) if x in lec)  # noqa: E731
    for a, b, nom, txt, f in hechos:
        out.append("D 0x%04X 0x%04X %s  %s; leidos %d de %d bytes con todas las piezas y efectos que pide el "
                   "juego (tools/lee_datos_scc.py)" % (a, b, nom, txt, leidos(a, b), b - a))
        if f:
            out.append("F 0x%04X %s" % (a, f))
    if ultimo < fin_img:
        out.append("D 0x%04X 0x%04X ceros  a cero hasta el final de la imagen" % (ultimo, fin_img))
    print("\n".join(out))


def huecos(a, b, lec, musica0):
    clase = {x: ("musica" if any(q >= musica0 for q in lec[x]) else "efectos") for x in range(a, b) if x in lec}
    out, cur = [], None
    for x in range(a, b):
        c = clase.get(x)
        if cur is None or (c is not None and c != cur[2]):
            cur = [x, x + 1, c or "sin_leer"]
            out.append(cur)
        else:
            cur[1] = x + 1
    r = []
    for x, y, c in out:
        if c == "musica":
            r.append((x, y, "partituras_%04X" % x, "partituras de la musica (las leen las rutinas del motor de la "
                      "imagen)", None))
        elif c == "efectos":
            r.append((x, y, "efectos_%04X" % x, "datos de los efectos del cartucho (los lee su motor de efectos "
                      "por el PSG)", None))
        else:
            r.append((x, y, "sin_leer_%04X" % x, "bytes que no lee nada de lo que pide el juego", None))
    return r


if __name__ == "__main__":
    main()
