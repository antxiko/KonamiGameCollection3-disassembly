#!/usr/bin/env python3
"""Lleva los bloques de datos (lineas D, B y F de las notas) de un modulo ya comentado a otro con
el mismo codigo en otras direcciones (el Vol. 2 -> el Vol. 1). Para cada bloque de la fuente:

  1. sus BYTES: si aparecen una sola vez en la imagen del destino (y son 4 o mas, no todo un mismo
     byte), el bloque va alli, con el mismo largo;
  2. si no, su PUNTERO: la pareja direccion de la fuente -> direccion del destino que dan los
     operandos de las instrucciones casadas (hereda_notas.casa). Solo se lleva si el bloque entero
     cae dentro de un tramo "DATOS sin identificar" del destino (no pisa codigo ni otros datos), y
     se marca "(por su puntero; largo de la fuente)".

Los numeros de 4 cifras del texto que caen dentro del modulo se traducen como en hereda_notas; si
alguno no tiene pareja, ese bloque no se lleva (los de fuera -RAM, VRAM, BIOS- se dejan igual). Lo que ya tiene un D/B/F en el destino no se toca.

Uso: hereda_datos.py <destino.asm> <destino.bin> <org> <destino.notes> <salida.notes> fuente.asm:fuente.bin:fuente.notes[:org] ...
"""
import re
import sys

import hereda_notas as hn

DIAG = "--diag" in sys.argv
if DIAG:
    sys.argv.remove("--diag")


def tramos_sin_identificar(asm):
    return [(int(a, 16), int(b, 16)) for a, b in re.findall(
        r"DATOS sin identificar\s+0x([0-9a-f]+)\.\.0x([0-9a-f]+)", open(asm, encoding="utf-8").read())]


def main():
    dasm, dbin, org, dnotes, salida = sys.argv[1:6]
    org = int(org, 0)
    dimg = open(dbin, "rb").read()
    dst, _ = hn.lee(dasm)
    libres = tramos_sin_identificar(dasm)
    ya = set()
    for ln in open(dnotes, encoding="utf-8"):
        m = re.match(r"^[DBF] 0x([0-9A-Fa-f]{4})", ln)
        if m:
            ya.add(int(m.group(1), 16))
    out, por_bytes, por_puntero, saltados = [], 0, 0, 0
    for arg in sys.argv[6:]:
        partes = arg.split(":")
        sasm, sbin, snotes = partes[:3]
        sorg = int(partes[3], 0) if len(partes) > 3 else org     # el org de la fuente (por defecto, el del destino)
        simg = open(sbin, "rb").read()
        src, _ = hn.lee(sasm)
        _, parejas = hn.casa(dst, src)
        tr = {a: c.most_common(1)[0][0] for a, c in parejas.items()}
        for ln in open(snotes, encoding="utf-8").read().splitlines():
            m = re.match(r"^([DBF]) 0x([0-9A-Fa-f]{4})(?: 0x([0-9A-Fa-f]{4}))?(.*)$", ln)
            if not m:
                continue
            t, a = m.group(1), int(m.group(2), 16)
            b = int(m.group(3), 16) if m.group(3) else None
            resto = m.group(4)
            nuevo, como = None, ""
            if b is not None and b - a >= 4:
                trozo = simg[a - sorg:b - sorg]
                if len(set(trozo)) > 1 and dimg.count(trozo) == 1:
                    nuevo = org + dimg.find(trozo)
                    como = "bytes"
            if nuevo is None and a in tr:
                c = tr[a]
                fin = c + (b - a if b is not None else 1)
                if any(x <= c and fin <= y for x, y in libres):
                    nuevo, como = c, "puntero"
            if nuevo is None or nuevo in ya:
                saltados += 1
                if DIAG:
                    print("  no: 0x%04X %s (%s)" % (a, resto.split()[0] if resto.split() else "", "ya hay uno" if nuevo in ya else "sin sitio"))
                continue
            # los numeros fuera del modulo (RAM, VRAM, BIOS) son los mismos en los dos discos
            fuera = {int(h, 16): int(h, 16) for h in re.findall(r"0x([0-9A-Fa-f]{4})\b", resto)
                     if not org <= int(h, 16) < org + len(dimg) and not sorg <= int(h, 16) < sorg + len(simg)}
            if sorg != org:
                # otra imagen (un cartucho): sus direcciones que no tienen pareja se dicen "del cartucho"
                tabla = {**tr, a: nuevo}

                def lleva_o_marca(mo):
                    v = int(mo.group(1), 16)
                    if v in tabla:                  # tambien la RAM, que en el disco puede estar en otro sitio
                        return "0x%04X" % tabla[v]
                    if v in fuera:
                        return mo.group(0)
                    return "0x%04X del cartucho" % v
                texto = re.sub(r"0x([0-9A-Fa-f]{4})\b", lleva_o_marca, resto)
                texto = re.sub(r"\bL_([0-9a-f]{4})\b", lambda mo: "0x%s del cartucho" % mo.group(1).upper(), texto)
            else:
                texto = hn.traduce(resto, {**fuera, **tr, a: nuevo})
            if texto is None:
                saltados += 1
                if DIAG:
                    print("  no: 0x%04X %s (un numero sin pareja)" % (a, resto.split()[0] if resto.split() else ""))
                continue
            if como == "puntero":
                texto += " (por su puntero; largo de la fuente)"
                por_puntero += 1
            else:
                por_bytes += 1
            fin = "" if b is None else " 0x%04X" % (nuevo + b - a)
            out.append("%s 0x%04X%s%s" % (t, nuevo, fin, texto))
            ya.add(nuevo)
    open(salida, "w", encoding="utf-8").write("\n".join(out) + "\n")
    print("bloques: %d por sus bytes, %d por su puntero; %d no llevados" % (por_bytes, por_puntero, saltados))


if __name__ == "__main__":
    main()
