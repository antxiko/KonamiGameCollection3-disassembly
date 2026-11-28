# Por dentro

## Rehacer el disco

La imagen del disco no se distribuye. Pon la tuya en `disk/vol3.dsk` (sha1 en `disk/SHA1SUMS`) y ejecuta:

    make nemesis      # junta los bancos 0-3 del desensamblado de Nemesis (../NEMESIS_DISAM)
    make trace        # corta cada módulo del disco y traza su flujo
    make listado      # el listado de cada módulo, con sus notas
    make verify       # reensambla los 26 módulos y rehace el disco por sha1
    make test

Los dos Nemesis se cotejan con el desensamblado de Nemesis de la serie, que tiene que estar al lado (`../NEMESIS_DISAM`, con su `nemesis.rom`); los otros juegos, con sus ROM de cartucho (tools/colecciones.py dice cuáles).

## Los 26 módulos

| Módulo | Sectores | Se ejecuta en | Qué es |
|---|---|---|---|
| arranque | 0x000 | 0xC000 | el sector de arranque |
| cargador | 0x001-0x008 | 0xC100 | el cargador y el menú |
| graficos | 0x010-0x01F | 0xA000 | el título y el menú |
| gancho_j0, gancho_j1, gancho_j2 | 0x200-0x202 | 0xC800 | los ganchos de TwinBee, Super Cobra y Sky Jaguar |
| scc_j0, scc_j1, scc_j2 | 0x060, 0x0B0, 0x120 | 0x4000 | sus imágenes SCC |
| juego_j0 a juego_j3 | 0x020, 0x0A0, 0x0F0, 0x150 | 0x4000 | TwinBee, Super Cobra, Sky Jaguar y Time Pilot |
| carga_nemesis | 0x204 | 0xD500 | el cargador del Nemesis del cartucho de sonido |
| scc_j4 | 0x250-0x28F | 0x4000 | su motor SCC y sus músicas, en la RAM |
| juego_j5 | 0x210-0x24F | 0x4000 | el Nemesis del cartucho de sonido, bancos 0-3 |
| juego_j4 | 0x300-0x32B | 0x4000 | el Nemesis del disco |
| nem_int | 0x440 | 0xD300 | su interrupción y su BIOS |
| nem_sonido | 0x400-0x407 | 0xAC00 | su motor de sonido por el PSG |
| nem_390 a nem_3b0 | 0x390-0x3B7 | 0x9800 | su código de fase |

Lo que no es módulo son datos con su sitio en la ROM de Nemesis (los bancos 6 y 7 y los de fase del Nemesis del cartucho, los gráficos, músicas y guiones de fase del del disco), medidos con tools/nemesis_trozos.py, y los ocho sectores de 0x118, que nadie lee.

## Cómo se ha hecho

1. **El mapa** (tools/mapa.py): ejecutar el cargador con cada juego, con y sin cartucho de sonido, y los dos Nemesis cargando sus fases. Cada sector leído tiene dueño.
2. **La cobertura** (tools/cobertura.py): ejecutar el menú con teclas y cada imagen SCC con todos sus sonidos, apuntando cada instrucción que corre. Siembra el trazado donde el trazado estático no llega.
3. **El trazado** (tools/traza.py) y **el listado** (tools/mkasm.py), con las notas de cada módulo.
4. **La herencia**: lo que es igual a algo ya comentado se trae de allí, instrucción a instrucción (tools/hereda_notas.py) y por bloques de datos (tools/hereda_datos.py, tools/hereda_tramos.py, tools/lleva_bloques.py, tools/trozo_de_rom.py): el cargador de los volúmenes 1 y 2, el motor SCC de sus imágenes, y los desensamblados de cada cartucho.
5. **Cada juego contra su cartucho** (tools/diferencias.py, clasifica_cambios.py y comenta_cambios.py): cada byte que no sale de la ROM lleva su nota "DISCO:".
6. **A mano**: lo nuevo, leído y comentado.

Dos comprobadores nuevos en este volumen: tools/coteja_ordenes.py (las etiquetas de las órdenes de cada motor SCC contra sus tablas: la herencia por forma las corría un manejador en dos imágenes) y tools/check_notas.py (que cada nota cae en una instrucción).

## Las cifras

Todo módulo de lo nuevo del disco tiene al menos el 40 % de sus instrucciones comentadas, sin rutinas flojas ni datos sin identificar (tests/test_densidad.py). Los juegos y el código de Nemesis llevado a otro sitio, no menos que el listado de su cartucho en la serie (tests/test_cambios.py y test_densidad.py).
