# Los juegos

Cada juego del disco se ha comparado con la ROM de su cartucho, el que ya está desensamblado en la serie. tools/diferencias.py busca cada tramo de la imagen del disco en cualquier sitio de la ROM, así que también encuentra el código que Konami cambió de sitio. Lo que no sale de la ROM es un **cambio**, y cada uno lleva en el listado una nota "DISCO:" que dice qué había en el cartucho; un test comprueba que no queda ninguno sin explicar (tests/test_cambios.py).

| Juego | Cartucho | Cambios | Bytes | Llamadas al gancho |
|---|---|---|---|---|
| TwinBee | RC-740 | 274 | 2.615 | 28 |
| Super Cobra | RC-705 | 137 | 1.311 | 12 |
| Sky Jaguar | RC-721 | 155 | 6.152 | 21 |
| Time Pilot | RC-703 | 230 | 3.386 | 0 |
| Nemesis, el del disco | RC-742 (bancos 0-3) | 482 | 8.801 | - |
| Nemesis, el del cartucho de sonido | RC-742 (bancos 0-3) | 648 | 11.653 | - |

Los cinco están **vueltos a ensamblar**: el código es el del cartucho, pero en otro orden y con trozos de más o de menos, así que casi todas las llamadas, saltos y punteros apuntan a otra dirección. La mayoría de los cambios son eso: la misma instrucción que en la ROM con el destino recolocado, comprobado instrucción a instrucción (tools/comenta_cambios.py). Lo que el disco hace distinto en todos: la cabecera "AB" del cartucho ya no está (el cargador salta a 0x4000) y las órdenes de sonido van al gancho de 0xC800, que con cartucho SCC las pasa a la imagen SCC y sin él a la rutina de la ROM, que sigue dentro del juego.

Los dos Nemesis tienen su propia página: [Los dos Nemesis](LOS-NEMESIS.html).

## TwinBee (sectores 0x020-0x05F)

32 KB en 0x4000-0xBFFF. El arranque pone su interrupción en H.KEYI (`jp 0xC800`) y llama al gancho para arrancar la imagen SCC (inicia_scc, desde 0x470B). Sus dos puertas de sonido, pide_un_sonido_si_se_juega y pide_un_sonido, van al gancho por 0xC82B y 0xC877. La tecla de pausa apunta además la pausa en 0xE05F, que la imagen SCC mira para callar y volver la música: aquí **todo** el sonido de TwinBee, música y efectos, pasa por el motor SCC, en sus ocho canales (tres del PSG y cinco del SCC). Las tablas que la herencia no casaba (las parejas de patrones espejados de 0x98DE y las de color de 0x9EF8, el guion de los tramos del mapa de 0x6D7B) son las del cartucho con sus punteros recolocados. El final de la imagen trae 68 bytes de las velocidades del jefe y luego ceros: la marca de Konami del cartucho (0xBFF7) no está.

## Super Cobra (sectores 0x0A0-0x0AF)

8 KB en 0x4000. Una sola puerta de sonido, SUENA_ESTO, va al gancho por 0xC82C. El cambio más grande se ve: el **logotipo de Konami** de la presentación (PINTA_LOGOTIPO, 0x4CC7) es **otro**: descomprimido da 27 caracteres (216 bytes) donde el del cartucho da 26 (208), y por eso le pone 0xD8 bytes de color en vez de 0xD0. Los datos de sonido del final van corridos 0x31 bytes, con los punteros recolocados.

## Sky Jaguar (sectores 0x0F0-0x117)

16 KB del cartucho que en el disco ocupan **20 KB**: los patrones de los sprites (1.536 bytes) y de los dos enemigos grandes (488 bytes de patrones y 488 de color cada uno) van **ya descomprimidos**. Se ha comprobado descomprimiendo aquí los guiones del cartucho con su propio formato (DESC_VRAM): salen byte a byte. CARGA_SPRITES y CARGA_GIGANTE los copian tal cual a la VRAM. Las rutinas de VRAM son las del cartucho más dos nuevas (rellenar y copiar), todas sin la BIOS: escriben en los puertos del VDP. Sus dos órdenes de sonido van al gancho por 0xC82B y 0xC87F; la imagen SCC nunca se arranca (el juego no llama a su 0x4000), y el gancho trae un arranque sin usar en 0xC8FA.

## Time Pilot (sectores 0x150-0x16F)

16 KB en 0x4000, **sin sonido SCC ni gancho**: suena por el PSG como en el cartucho. Lo que cambia es la pantalla de título: el rótulo de TIME PILOT está **redibujado** y el menú pasa de cuatro opciones (uno o dos jugadores, con mando o con teclado) a dos, con una mano que hace de cursor (0x4A10). Las dos pantallas, de la memoria de vídeo de openMSX, a la izquierda el cartucho y a la derecha el disco:

![Time Pilot, cartucho](../imagenes/vol3_timepilot_cartucho.png) ![Time Pilot, disco](../imagenes/vol3_timepilot_disco.png)

Los gráficos de los bichos grandes de las épocas 3 a 5 y de la segunda mitad de la época 5 son los del cartucho tal cual, corridos 0x13 bytes; los caracteres del texto del título cambian en el medio (0x784C-0x7960).
