"""Ningun bloque de datos (linea D de las notas) cubre una direccion que se ha visto ejecutarse en ese modulo
(src/*.ejecutado, de tools/cobertura.py). Las notas heredadas de otro volumen pueden traer un "suelto" o un
"sin uso" que en este disco es codigo (Vol. 4: 0xC2DA, borra_texto). El arranque no cuenta: de 0xC100 en
adelante lo pisa el cargador, que se ejecuta ahi."""
import glob
import os
import re
import unittest

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.join(AQUI, "..")


class TestDatosEjecutados(unittest.TestCase):
    def test_ningun_dato_se_ejecuta(self):
        malos = []
        for ej in sorted(glob.glob(os.path.join(RAIZ, "src", "*.ejecutado"))):
            base = ej[:-len(".ejecutado")]
            if base.endswith("_arranque") or not os.path.exists(base + ".notes"):
                continue
            pcs = [int(x, 16) for x in open(ej) if x.startswith("0x")]
            for ln in open(base + ".notes", encoding="utf-8"):
                m = re.match(r"^D 0x([0-9A-Fa-f]{4}) 0x([0-9A-Fa-f]{4}) (\S+)", ln)
                if m:
                    a, b = int(m.group(1), 16), int(m.group(2), 16)
                    if any(a <= p < b for p in pcs):
                        malos.append("%s %s 0x%04X" % (os.path.basename(base), m.group(3), a))
        self.assertEqual(malos, [])


if __name__ == "__main__":
    unittest.main()
