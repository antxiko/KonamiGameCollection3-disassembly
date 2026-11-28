"""El motor SCC de cada imagen, ejecutado aqui (tools/musica.py, lo que hace los MP3), escribe en
los registros del SCC exactamente lo mismo y en el mismo orden que en openMSX con el cartucho SCC+
(tests/cotejos/scc_jN.txt, grabados con tools/omsx_scc.tcl forzando una musica: Boxing 0xA2,
Billiards 0x88, Hyper Sports 2 0x96)."""
import os
import subprocess
import sys
import unittest

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.join(AQUI, "..")


class TestSccOpenmsx(unittest.TestCase):
    def test_las_tres_imagenes(self):
        casos = [("vol2", n, "scc_j%d.txt" % n) for n in (0, 2, 4)]
        casos += [("vol1_d1", n, "vol1_d1_scc_j%d.txt" % n) for n in range(4)]
        # Vol. 3: Super Cobra con su musica 0x89 forzada (9206 escrituras); TwinBee, el 0x8D (108)
        casos += [("vol3", n, "vol3_scc_j%d.txt" % n) for n in (0, 1)]
        for disco, n, f in casos:
            if not os.path.exists(os.path.join(AQUI, "cotejos", f)):
                continue
            if not os.path.exists(os.path.join(RAIZ, "work", "%s_scc_j%d.bin" % (disco, n))):
                self.skipTest("sin work/%s_scc_j%d.bin (sale del disco con make trace)" % (disco, n))
            r = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "coteja_scc.py"), disco,
                                "scc_j%d" % n, os.path.join(AQUI, "cotejos", f)],
                               capture_output=True, text=True, cwd=RAIZ)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)


if __name__ == "__main__":
    unittest.main()
