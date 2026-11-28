#!/usr/bin/env python3
"""Hereda comentarios y etiquetas de un listado de la serie a otro que lleva el MISMO codigo por bloques
corridos (el disco 2 del Vol. 1 trae el motor de King's Valley corrido 0x1417 bytes, con la RAM en otra
zona), donde hereda_notas.py, que alinea el fichero entero de una vez, no casa.

1. Los desplazamientos: trozos de 6 bytes de la imagen destino que estan una sola vez en la ROM fuente;
   los que se repiten al menos MIN_TROZOS veces.
2. Con cada desplazamiento d, el comentario (o la etiqueta) de la direccion a de la fuente va a a + d si
   alli no hay nada y las TRES instrucciones desde a y desde a + d tienen la misma forma (mnemonico y
   registros; los numeros de 16 bits tapados).
3. Los numeros de 4 cifras del texto se traducen con las parejas de los operandos casados (como en
   hereda_notas); si uno no tiene pareja, ese comentario no se lleva. Los numeros fuera de la zona del
   modulo (BIOS, VRAM) se dejan igual.

Uso: hereda_por_desplazamiento.py <destino.asm> <destino.bin> <org> <destino.notes> <salida.notes>
                                  <fuente.asm> <fuente.rom> <fuente.org> <fuente.notes>
"""
import collections
import re
import sys

import hereda_notas as hn

MIN_TROZOS = 8


def main():
    dasm, dbin, dorg, dnotes, salida, sasm, srom, sorg, snotes = sys.argv[1:10]
    dorg, sorg = int(dorg, 0), int(sorg, 0)
    dimg, simg = open(dbin, "rb").read(), open(srom, "rb").read()
    cuenta = collections.Counter()
    for k in range(0, len(dimg) - 6):
        t = dimg[k:k + 6]
        if len(set(t)) < 3:
            continue
        p = simg.find(t)
        if p >= 0 and simg.find(t, p + 1) < 0:
            cuenta[(dorg + k) - (sorg + p)] += 1
    desps = [d for d, n in cuenta.most_common() if n >= MIN_TROZOS]
    dst, _ = hn.lee(dasm)
    src, _ = hn.lee(sasm)
    dpos = {a: i for i, (a, *_r) in enumerate(dst)}
    spos = {a: i for i, (a, *_r) in enumerate(src)}
    c_d, l_d = hn.lee_notas(dnotes)
    c_s, l_s = hn.lee_notas(snotes)
    ocupado = set(c_d) | set(l_d)
    # las parejas de numeros: de los operandos de las instrucciones casadas, con todos los desplazamientos
    parejas = collections.defaultdict(collections.Counter)
    casadas = {}
    for d in desps:
        for a, i in spos.items():
            j = dpos.get(a + d)
            if j is None or i + 2 >= len(src) or j + 2 >= len(dst):
                continue
            if all(src[i + k][1] == dst[j + k][1] for k in range(3)):
                casadas.setdefault(a, a + d)
                for va, vb in zip(src[i][2], dst[j][2]):
                    parejas[va][vb] += 1
    tr = {a: c.most_common(1)[0][0] for a, c in parejas.items()}
    fuera = lambda v: not dorg <= v < dorg + len(dimg)
    out, n_c, n_l, salt = [], 0, 0, 0
    for a, b in sorted(casadas.items()):
        if b in ocupado:
            continue
        for tipo, tabla in (("C", c_s), ("L", l_s)):
            if a not in tabla:
                continue
            if tipo == "C":
                texto = tabla[a]
            else:
                texto = (tabla[a][0] + "  " + tabla[a][1]).strip()
            nums = {int(h, 16): int(h, 16) for h in re.findall(r"0x([0-9A-Fa-f]{4})\b", texto) if fuera(int(h, 16))}
            t2 = hn.traduce(texto, {**nums, **tr})
            if t2 is None:
                salt += 1
                continue
            out.append("%s 0x%04X %s" % (tipo, b, t2))
            if tipo == "C":
                n_c += 1
            else:
                n_l += 1
    open(salida, "w", encoding="utf-8").write("\n".join(out) + "\n")
    print("desplazamientos %s; heredados %d comentarios y %d etiquetas; %d saltados por numero sin pareja" % (
        " ".join("%+d" % d for d in desps[:8]), n_c, n_l, salt))


if __name__ == "__main__":
    main()
