# Konami Game Collection Vol. 3 - desensamblado

*(Also [in English](README.md).)*

El desensamblado de **Konami Game Collection Vol. 3** (Konami, 1989; RA008, "Shooting Series") para MSX: un disco
de 720 KB con un cargador propio de Konami y sin MSX-DOS, y cinco cartuchos: TwinBee, Super Cobra, Sky Jaguar,
Time Pilot y Nemesis. Nemesis viene dos veces: entero en la RAM del cartucho de sonido SCC, o sin la BIOS en 64 KB
de RAM, leyendo del disco lo de cada fase.

- Los **26 módulos** se reensamblan byte a byte y con ellos sale **el disco entero** (`make verify`, sha1).
- **53.530 instrucciones**, el 34,5 % comentadas; lo nuevo del disco, al 40 % o más por módulo, sin rutinas flojas y
  sin datos sin identificar; los juegos y el código de Nemesis llevado a otro sitio, no por debajo del listado de su
  cartucho en la serie.
- Cada juego comparado con su cartucho: cada byte que cambia, explicado.
- El título y el menú, dibujados ejecutando el propio disco y comparados byte a byte con la memoria de vídeo de
  openMSX; las 35 músicas SCC, tocadas por el motor del propio disco.

## Las páginas

- [El disco](docs/es/EL-DISCO.md) · [Los juegos](docs/es/LOS-JUEGOS.md) · [Los dos Nemesis](docs/es/LOS-NEMESIS.md) ·
  [La música](docs/es/LA-MUSICA.md) · [Los textos](docs/es/LOS-TEXTOS.md) · [Los dibujos](docs/es/LOS-DIBUJOS.md)
- [Curiosidades](docs/es/CURIOSIDADES.md)
- [Por dentro](docs/es/POR-DENTRO.md)

## Reproducirlo

La imagen del disco no se distribuye. Pon la tuya en `disk/vol3.dsk` (sha1 en `disk/SHA1SUMS`), el desensamblado
de Nemesis de la serie al lado (`../NEMESIS_DISAM`) y ejecuta `make trace listado verify`. El detalle, en
[Por dentro](docs/es/POR-DENTRO.md).

## Legal

Los juegos son de Konami y de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los
comentarios, el análisis y la documentación de aquí.
