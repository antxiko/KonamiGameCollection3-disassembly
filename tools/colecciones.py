#!/usr/bin/env python3
"""Los datos del disquete del Vol. 3 (lo que la maquinaria de tools/ lee; nada de esto va en el codigo).

Todo lo que hay aqui esta MEDIDO (2026-11-27):
- `tabla`: donde el cargador hace `ld a,(0xD540)` y salta por la tabla de los juegos
  (call al salto por tabla); `n` entradas.
- `juegos`: el nombre de cada entrada, por el cotejo con la ROM de cartucho (tools/juegos.py:
  trozos de 16 bytes en comun) o, donde no hay ROM, por la lista publicada de la coleccion.
- `rom`: la ROM de cartucho con la que se coteja (en comun/ROMS de DES_ASM), o None.
- `extra`: lecturas que hace el juego ya en marcha (no el cargador): Nemesis lee por fase.
- `restos`: sectores con datos que nada de lo cargado lee (barrido estatico de las llamadas a
  0xF37D); con lo que se ha visto que son.
"""

ROMS = "../../../comun/ROMS/"     # desde tools/

DISCOS = {
    "vol3": dict(
        titulo="Konami Game Collection Vol. 3",
        tabla=0xC7F1, n=5,
        # lo NUEVO del disco y los cuatro primeros juegos, como en el Vol. 1 (Time Pilot sin imagen SCC; la
        # de Sky Jaguar es de 16 KB, sus bancos 0 y 1); la imagen de Sky Jaguar son 20 KB seguidos
        # (0x0F0-0x10F a 0x4000 y 0x110-0x117 a 0x8000)
        modulos=[("arranque", 0x000, 1, 0xC000), ("cargador", 0x001, 8, 0xC100),
                 ("graficos", 0x010, 16, 0xA000),
                 ("gancho_j0", 0x200, 1, 0xC800), ("gancho_j1", 0x201, 1, 0xC800),
                 ("gancho_j2", 0x202, 1, 0xC800),   # el de Time Pilot (0x203) es un sector sin escribir (0xE5)
                 ("scc_j0", 0x060, 64, 0x4000), ("scc_j1", 0x0B0, 64, 0x4000),
                 ("scc_j2", 0x120, 32, 0x4000),
                 ("juego_j0", 0x020, 64, 0x4000), ("juego_j1", 0x0A0, 16, 0x4000),
                 ("juego_j2", 0x0F0, 40, 0x4000), ("juego_j3", 0x150, 32, 0x4000),
                 # Nemesis. Con el cartucho de sonido con RAM: su cargador (el sector 0x204, que se copia a
                 # 0xD500 y se ejecuta alli), el motor SCC que se queda en la RAM (0x4000-0xBFFF) y el juego,
                 # que va al cartucho (bancos 0-3: juego_j5). Sin el: el Nemesis del disco (juego_j4)
                 ("carga_nemesis", 0x204, 1, 0xD500), ("scc_j4", 0x250, 64, 0x4000),
                 ("juego_j4", 0x300, 44, 0x4000), ("juego_j5", 0x210, 64, 0x4000),
                 # del Nemesis del disco, lo que se lee ya jugando y es codigo: su interrupcion (0x440, a 0xD300,
                 # por `jp 0xD300` en 0x0038) y su motor de sonido por el PSG (0x400-0x407, a 0xAC00)
                 ("nem_int", 0x440, 1, 0xD300), ("nem_sonido", 0x400, 8, 0xAC00),
                 # y el codigo que carga por fase en 0x9800 (tools/nemesis_trozos.py: trozos de los bancos 0-3)
                 ("nem_390", 0x390, 4, 0x9800), ("nem_394", 0x394, 4, 0x9800), ("nem_398", 0x398, 4, 0x9800),
                 ("nem_39c", 0x39C, 8, 0x9800), ("nem_3a4", 0x3A4, 8, 0x9800), ("nem_3ac", 0x3AC, 4, 0x9800),
                 ("nem_3b0", 0x3B0, 8, 0x9800)],
        # Nemesis: sus bancos 0-3 (p00-p03 del desensamblado de la serie) juntos en un listado (tools/nemesis_0_3.py)
        desam=["TWINBEE_DISAM", "SUPERCOBRA_DISAM", "SKYJAGUAR_DISAM", "TIMEPILOT_DISAM", dict(dir="work/nemesis_0_3", asm="work/nemesis_0_3/nemesis_0_3.asm", notes="work/nemesis_0_3/nemesis_0_3.notes", rom="work/nemesis_0_3/nemesis_0_3.rom", trace="work/nemesis_0_3/nemesis_0_3.trace.json"), dict(dir="work/nemesis_0_3", asm="work/nemesis_0_3/nemesis_0_3.asm", notes="work/nemesis_0_3/nemesis_0_3.notes", rom="work/nemesis_0_3/nemesis_0_3.rom", trace="work/nemesis_0_3/nemesis_0_3.trace.json")],
        # el 5 no es una entrada del menu: es el Nemesis que se carga en el cartucho de sonido con RAM (sus
        # bancos 0-3, sectores 0x210-0x24F, entra por 0x401A); el 4, el Nemesis del disco (0x300-0x32B). Los
        # dos, contra los bancos 0-3 de la ROM (sus 32 KB, en 0x4000-0xBFFF como en el cartucho)
        juegos=["TwinBee", "Super Cobra", "Sky Jaguar", "Time Pilot", "Nemesis", "Nemesis (cartucho de sonido)"],
        imagen_fija={5: (0x210, 64, 0x401A)},
        # los modulos que son codigo del cartucho de Nemesis llevado a otro sitio (no lo nuevo del disco): como los
        # juegos, su densidad no por debajo de la del listado de la serie de donde salen (menos 1 punto)
        del_cartucho={"nem_sonido": "../NEMESIS_DISAM/src/nemesis_p07.asm",
                      **{m: "work/nemesis_0_3/nemesis_0_3.asm" for m in
                         ("nem_390", "nem_394", "nem_398", "nem_39c", "nem_3a4", "nem_3ac", "nem_3b0")}},
        # las pantallas (tools/pantallas.py): "PUSH SPACE KEY" parpadea en 0x3A48; la fuente la pinta el titulo
        pantallas=dict(pinta_menu=0xC6F5, texto=0x3A48, fuente=(None, 0x10, 0x3B), tercio_fuente=2),
        # el motor SCC del Nemesis del cartucho (en la RAM): lo llama la interrupcion de carga_nemesis (0xD649):
        # 0x4003 un cuadro y 0x4000 la salida al SCC; 0x4006 pide una musica (A con el bit 7)
        scc_entradas={"scc_j4": dict(arranque=[], ordenes=[0x4006], cuadro=[0x4003, 0x4000], sonidos=range(0x80, 0xC0))},
        rom=["Twin Bee (1986)(Konami)(JP)(en)[!][GoodMSX][RC-740].rom",
             "Super Cobra (1983)(Konami)(JP)(en)[!][GoodMSX][RC-705].rom",
             "Sky Jaguar (1984)(Konami)(JP)(en)[!][GoodMSX][RC-721].rom",
             "Time Pilot (1983)(Konami)(JP)(en)[!][GoodMSX][RC-703].rom",
             ("Nemesis. Gradius (1986)(Konami)(JP)(en)[!][GoodMSX][RC-742].rom", 0, 0x8000),
             ("Nemesis. Gradius (1986)(Konami)(JP)(en)[!][GoodMSX][RC-742].rom", 0, 0x8000)],
        # Nemesis (juego 4) en marcha: rutinas 0x40A3-0x41EA, fase en 0xC061 (1-9)
        extra={4: dict(rutinas=[0x40A3, 0x40BD, 0x40D4, 0x40FB, 0x410F, 0x4126, 0x4164,
                                0x419A, 0x41B1],
                       fase=0xC061, fases=range(1, 10), espera=0x41EB)},
        # el Nemesis del cartucho de sonido en marcha: sus tres cargas de los bancos 4 y 5 (en su banco 0,
        # 0x408A, 0x40A0 y 0x40C1, que espera a 0xD708); acaban saltando a 0x4073 (los bancos 2 y 3)
        extra_scc={4: dict(rutinas=[0x408A, 0x40A0, 0x40C1], pon={0xD708: 1}, paradas=[0x4073],
                           sectores={0x4000: (0x210, 16)})},
        restos={(0x118, 0x11F): "cola de Sky Jaguar (205 de 256 trozos de 16 B en su ROM); el juego lee 0x0F0-0x117",
                },
    ),
}


def cartucho(nombre, i):
    """El desensamblado del cartucho del juego i en la serie: {dir, asm, notes, rom, trace}.
    `desam` es el nombre de la carpeta, o dict(dir, sub, rom) si tiene una subcarpeta por version
    (src/<sub>, work/<sub>) o varias ROM (la que verifica su Makefile)."""
    import glob
    import os
    d = DISCOS[nombre]["desam"][i]
    if d is None:
        return None
    if isinstance(d, dict) and d.get("asm"):     # ficheros ya hechos (los bancos 0-3 de Nemesis, juntos)
        r = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
        return {k: os.path.join(r, d[k]) for k in ("asm", "notes", "rom", "trace")} | dict(dir=os.path.join(r, d["dir"]))
    if isinstance(d, str):
        d = dict(dir=d)
    base = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", d["dir"])
    src = os.path.join(base, "src", d["sub"]) if d.get("sub") else os.path.join(base, "src")
    work = os.path.join(base, "work", d["sub"]) if d.get("sub") else os.path.join(base, "work")
    rom = os.path.join(base, d["rom"]) if d.get("rom") else (sorted(glob.glob(os.path.join(base, "*.rom"))) or [None])[0]
    primero = lambda pat: (sorted(glob.glob(pat)) or [None])[0]
    return dict(dir=base, asm=primero(os.path.join(src, "*.asm")), notes=primero(os.path.join(src, "*.notes")),
                rom=rom, trace=primero(os.path.join(work, "*.trace.json")))
