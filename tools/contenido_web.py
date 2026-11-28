#!/usr/bin/env python3
"""EL CONTENIDO de la web de este disco: lo unico que es de la Konami Game Collection Vol. 3.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de ningun juego: lo leen de aqui.

Cifras medidas sobre los listados (2026-11-28): MODULOS = los de tools/colecciones.py (vol3: 26); CODIGO = bytes
de codigo de los 26 listados (las cabeceras "CODIGO" de mkasm); BYTES = lo que rehacen los listados (make verify);
INSTRUCCIONES y COMENTARIOS = tools/densidad.py sobre los 26. tests/test_web.py las comprueba.
"""

NOMBRE = "Konami Game Collection Vol. 3"
EDITOR = "Konami"
ANIO = 1989
REPOSITORIO = "https://github.com/antxiko/KonamiGameCollection3-disassembly"
DISCOS = ["vol3"]
SHA1 = {"vol3": "705ce15cab1e13638c7c293f5b0af6e9c90eb644"}    # disk/SHA1SUMS

SECTORES = 1440
MODULOS = 26
BYTES = 287744
CODIGO = 103633
INSTRUCCIONES = 53530
COMENTARIOS = 18491
JUEGOS = 5
MUSICAS = 35


def mil(n, idioma):
    return f"{n:,}".replace(",", "." if idioma == "es" else ",")


def densidad(idioma):
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES) if INSTRUCCIONES else "0"
    return d.replace(".", ",") if idioma == "es" else d


SOPORTE = {"es": ("El disco", "del disco"), "en": ("The disk", "disk")}

CIFRAS = {
    "es": [(str(JUEGOS), "juegos en un disco de 720 KB, y dos Nemesis"),
           (str(MODULOS), "m&oacute;dulos que rehacen el disco byte a byte"),
           (mil(BYTES, "es"), "bytes desensamblados"),
           (mil(CODIGO, "es"), "bytes de c&oacute;digo"),
           (str(MUSICAS), "m&uacute;sicas para el cartucho SCC, en MP3"),
           (densidad("es") + " %", "del listado comentado")],
    "en": [(str(JUEGOS), "games on one 720 KB disk, and two Nemesis"),
           (str(MODULOS), "modules that rebuild the disk byte for byte"),
           (mil(BYTES, "en"), "bytes disassembled"),
           (mil(CODIGO, "en"), "bytes of code"),
           (str(MUSICAS), "tunes for the SCC cartridge, as MP3"),
           (densidad("en") + "%", "of the listing commented")],
}

PIE_LEGAL = {
    "es": "<em>Konami Game Collection Vol. 3</em> es un disco de Konami para MSX, de 1989. Todos los derechos "
          "siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, "
          "y la imagen del disco no se distribuye.",
    "en": "<em>Konami Game Collection Vol. 3</em> is a 1989 Konami disk for the MSX. All rights remain with their "
          "holders. This is preservation, study and documentation work, and the disk image is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Konami Game Collection Vol. 3 - desensamblado comentado",
        claim="Un disquete con cinco matamarcianos de Konami: TwinBee, Super Cobra, Sky Jaguar, Time Pilot y "
              "Nemesis, montados de nuevo para correr en RAM y, con un cartucho de sonido SCC con RAM, con "
              "m&uacute;sica nueva. Nemesis viene dos veces: entero en la RAM del cartucho de sonido, o sin "
              "BIOS en 64 KB de RAM, leyendo del disco lo de cada fase.",
        ficha=["Konami - <b>(c) 1989</b> - RA008", "<b>1 disco</b> de 720 KB", "<b>MSX</b>",
               "Volcado <b>%s</b>" % SHA1["vol3"][:8]],
        aviso="<b>Aqu&iacute; no hay capturas.</b> Las pantallas del disco salen de <b>ejecutar el propio disco</b> "
              "en un Z80 escrito para esto (tools/kgc_run.py) y pintar la memoria de v&iacute;deo con c&oacute;digo "
              "nuestro (tools/pantallas.py), y se han comparado byte a byte con la de openMSX. Las de Time Pilot "
              "salen de la memoria de v&iacute;deo de openMSX, pintada con el mismo c&oacute;digo. Las "
              "m&uacute;sicas salen de ejecutar el motor SCC del propio disco.",
    ),
    "en": dict(
        titulo="Konami Game Collection Vol. 3 - commented disassembly",
        claim="One floppy with five Konami shoot'em ups: TwinBee, Super Cobra, Sky Jaguar, Time Pilot and Nemesis, "
              "rebuilt to run in RAM and, with an SCC sound cartridge with RAM, with new music. Nemesis comes twice: "
              "whole in the sound cartridge's RAM, or without the BIOS in 64 KB of RAM, reading each stage from "
              "the disk.",
        ficha=["Konami - <b>(c) 1989</b> - RA008", "<b>1 disk</b> of 720 KB", "<b>MSX</b>",
               "Dump <b>%s</b>" % SHA1["vol3"][:8]],
        aviso="<b>There are no screenshots here.</b> The disk's screens come from <b>running the disk itself</b> on a "
              "Z80 written for this (tools/kgc_run.py) and painting the video memory with our own code "
              "(tools/pantallas.py), and they have been compared byte for byte with openMSX's. Time Pilot's come "
              "from openMSX's video memory, painted with the same code. The music comes from running the disk's "
              "own SCC sound driver.",
    ),
}

BLOQUES = {"es": ["El juego", "Curiosidades", "Por dentro"], "en": ["The game", "Curiosities", "Under the hood"]}

PAGINAS = [
    [("THE-DISK.html", "EL-DISCO.html", "The disk", "El disco",
      "how it starts, the title, the menu, a protection that does not protect and the sector map",
      "c&oacute;mo arranca, el t&iacute;tulo, el men&uacute;, una protecci&oacute;n que no protege y el mapa de sectores"),
     ("THE-GAMES.html", "LOS-JUEGOS.html", "The games", "Los juegos",
      "the games against their cartridges: every byte that changes and why",
      "los juegos contra sus cartuchos: cada byte que cambia y para qu&eacute;"),
     ("THE-NEMESIS.html", "LOS-NEMESIS.html", "The two Nemesis", "Los dos Nemesis",
      "a 128 KB MegaROM on a 64 KB MSX: in the sound cartridge's RAM, or without the BIOS, stage by stage",
      "un MegaROM de 128 KB en un MSX de 64 KB: en la RAM del cartucho de sonido, o sin BIOS, fase a fase"),
     ("THE-MUSIC.html", "LA-MUSICA.html", "The music", "La m&uacute;sica",
      "the 35 SCC tunes of TwinBee, Super Cobra, Sky Jaguar and Nemesis, played by the disk's own driver",
      "las 35 m&uacute;sicas SCC de TwinBee, Super Cobra, Sky Jaguar y Nemesis, tocadas por el motor del disco"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "every new text on the disk, translated, with who writes it",
      "todos los textos nuevos del disco, traducidos y con qui&eacute;n los escribe"),
     ("THE-PICTURES.html", "LOS-DIBUJOS.html", "The pictures", "Los dibujos",
      "every new graphic on the disk with the routine that puts it on screen",
      "todos los gr&aacute;ficos nuevos del disco con la rutina que los pone en pantalla")],
    [("CURIOSITIES.html", "CURIOSIDADES.html", "Curiosities", "Curiosidades",
      "graphics stored uncompressed, a menu that shrinks, a loop that stops halfway and what is still not known",
      "gr&aacute;ficos sin comprimir, un men&uacute; que encoge, un bucle que se queda a medias y lo que a&uacute;n "
      "no se sabe")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding the disk, the sector map, the 26 modules and the tools",
      "rehacer el disco, el mapa de sectores, los 26 m&oacute;dulos y las herramientas")],
]

VIEJAS = {}

LOGOTIPO = "vol3_titulo.png"
