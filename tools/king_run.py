#!/usr/bin/env python3
"""El disco 2 del Vol. 1 EJECUTADO: KING.USR cargado como lo deja `BLOAD "king.usr",R` (en 0x8000, y
salta a 0x801F), con un BDOS de ficheros minimo encima de la maquina de tools/kgc_run.py:

  0x1A fija la DTA; 0x0F abre (FCB en DE: unidad, nombre 8+3; rellena el tamano en +0x10 y deja a
  cero el registro actual); 0x16 crea; 0x10 cierra; 0x13 borra; 0x27 lee HL registros de +0x0E bytes
  desde el registro aleatorio (+0x21) a la DTA y avanza; 0x26 escribe igual; 0x2F lee sectores.
  Los ficheros salen del disco (tools/fat.py); lo que se escribe se queda en `k.ficheros` (el .dsk no
  se toca). Cada llamada se apunta en `k.llamadas` (funcion, nombre, registros, bytes).

Uso: from king_run import arranca_king; k = arranca_king()
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fat  # noqa: E402
from kgc_run import Kgc, lee_disco  # noqa: E402
from msx2run import ParadaZ80  # noqa: E402


class King(Kgc):
    def __init__(self, dsk):
        super().__init__(dsk)
        _, fs = fat.ficheros(dsk)
        self.ficheros = {f["nombre"]: bytearray(f["datos"]) for f in fs}
        self.llamadas = []
        self.iff = False
        self.CUADRO = 15000          # instrucciones por cuadro (unos 60.000 ciclos a 3,58 MHz)
        self.hasta_cuadro = self.CUADRO
        self.cuadros = 0
        self.guardados = []

    def _fcb_nombre(self, de):
        n = bytes(self.mem[de + 1:de + 9]).decode("latin1").rstrip()
        e = bytes(self.mem[de + 9:de + 12]).decode("latin1").rstrip()
        return n + ("." + e if e else "")

    def bdos(self):
        c, de = self.c, (self.d << 8) | self.e
        hl = (self.h << 8) | self.l
        if c == 0x1A:
            self.dta = de
            self.a = 0
        elif c == 0x2F:
            self.sectores(de, self.h, self.dta)
            self.a = 0
        elif c in (0x0F, 0x16):
            nom = self._fcb_nombre(de)
            if c == 0x16:
                self.ficheros[nom] = bytearray()
            if nom in self.ficheros:
                t = len(self.ficheros[nom])
                self.mem[de + 0x10:de + 0x14] = t.to_bytes(4, "little")
                self.mem[de + 0x0C:de + 0x0E] = b"\x00\x00"
                self.mem[de + 0x0E:de + 0x10] = b"\x80\x00"
                self.mem[de + 0x20] = 0
                self.a = 0
            else:
                self.a = 0xFF
            self.llamadas.append((c, nom, self.a))
        elif c in (0x10, 0x13):
            nom = self._fcb_nombre(de)
            if c == 0x13:
                self.a = 0 if self.ficheros.pop(nom, None) is not None else 0xFF
            else:
                self.a = 0
            self.llamadas.append((c, nom, self.a))
        elif c in (0x27, 0x26):
            nom = self._fcb_nombre(de)
            rs = self.mem[de + 0x0E] | (self.mem[de + 0x0F] << 8)
            rec = int.from_bytes(bytes(self.mem[de + 0x21:de + 0x25]), "little")
            f = self.ficheros.setdefault(nom, bytearray())
            o, n = rec * rs, hl * rs
            if c == 0x27:
                datos = bytes(f[o:o + n])
                self.mem[self.dta:self.dta + len(datos)] = datos
                leidos = (len(datos) + rs - 1) // rs if rs else 0
                self.a = 0 if leidos == hl else 1
                self.h, self.l = leidos >> 8, leidos & 0xFF
                hl2 = leidos
            else:
                datos = bytes(self.mem[self.dta:self.dta + n])
                if len(f) < o:
                    f.extend(bytes(o - len(f)))
                f[o:o + n] = datos
                self.mem[de + 0x10:de + 0x14] = len(f).to_bytes(4, "little")
                self.a = 0
                hl2 = hl
            self.mem[de + 0x21:de + 0x25] = (rec + hl2).to_bytes(4, "little")
            self.llamadas.append((c, nom, rec, hl, rs))
        else:
            raise ParadaZ80("BDOS 0x%02X sin hacer (pc 0x%04X)" % (c, self._leer16(self.sp)))

    def corre(self, desde, tope=60_000_000, hasta=None):
        centinela = 0xFFFE
        if hasta is None:
            self.sp = (self.sp - 2) & 0xFFFF
            self._escribir16(self.sp, centinela)
        self.pc = desde
        self.pasos = 0
        fin = {hasta if hasta is not None else centinela} | self.paradas
        while self.pc not in fin:
            if self.pc == 0xF37D:
                self.bdos()
                self.pc = self._pop()
                continue
            if self.pc < 0x4000:
                if self.pc == 0x0014:
                    pass
                elif self.pc == 0x000C:
                    self.a = 0xFF
                else:
                    self.bios(self.pc)
                self.pc = self._pop()
                continue
            self.pasos += 1
            if self.pasos > tope:
                raise ParadaZ80("mas de %d instrucciones (pc=0x%04X)" % (tope, self.pc))
            op = self.mem[self.pc]
            if op == 0xF3:
                self.iff = False
            elif op == 0xFB:
                self.iff = True
            self._una()
            # la interrupcion del VDP, una vez por cuadro (CUADRO instrucciones): con las interrupciones
            # abiertas, a lo que haya en H.KEYI (el `jp` que pone el juego), como haria la BIOS desde 0x38
            self.hasta_cuadro -= 1
            if self.hasta_cuadro <= 0 and self.iff and self.mem[0xFD9A] == 0xC3:
                # como la BIOS en 0x38: guarda TODOS los registros, llama a H.KEYI y los repone al volver
                # (sin esto, una interrupcion a mitad de un guion le cambiaba HL al dibujo de la tarea)
                self.hasta_cuadro = self.CUADRO
                self.cuadros += 1
                self.iff = False
                self.guardados.append(self._registros())
                self.sp = (self.sp - 2) & 0xFFFF
                self._escribir16(self.sp, self.pc)
                self.sp = (self.sp - 2) & 0xFFFF
                self._escribir16(self.sp, self.VUELTA_INT)
                self.pc = self.mem[0xFD9B] | (self.mem[0xFD9C] << 8)
            if self.pc == self.VUELTA_INT:
                sp = self.sp
                self._pon_registros(self.guardados.pop())
                self.sp = sp
                self.pc = self._pop()
                self.iff = True
        return self.pc

    VUELTA_INT = 0x0039      # en la BIOS, dentro del manejador de 0x38: el juego nunca salta alli

    def _registros(self):
        return (self.a, self.f, self.b, self.c, self.d, self.e, self.h, self.l, self.ix, self.iy,
                self.af_, self.bc_, self.de_, self.hl_)

    def _pon_registros(self, r):
        (self.a, self.f, self.b, self.c, self.d, self.e, self.h, self.l, self.ix, self.iy,
         self.af_, self.bc_, self.de_, self.hl_) = r


def arranca_king(nombre="vol1_d2"):
    k = King(lee_disco(nombre))
    b = k.ficheros["KING.USR"]
    ini, fin = b[1] | b[2] << 8, b[3] | b[4] << 8
    k.mem[ini:fin + 1] = bytes(b[7:7 + fin + 1 - ini])
    k.sp = 0xF000
    return k
