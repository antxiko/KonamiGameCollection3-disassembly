# El disco

*Konami Game Collection Vol. 3* (Konami, 1989; RA008, "Shooting Series") es un disco de 720 KB para MSX con cinco cartuchos de Konami: TwinBee, Super Cobra, Sky Jaguar, Time Pilot y Nemesis. No lleva MSX-DOS ni ficheros: el sector 0 arranca un cargador propio que lee sectores sueltos con la BDOS del Disk BASIC.

## Cómo arranca

El Disk BASIC lee el sector 0 en 0xC000 y llama a 0xC01E dos veces. La primera, con el acarreo a cero, el sector vuelve sin hacer nada (`ret nc`), como el de MSX-DOS. La segunda pone la pila en 0xD7F0, la RAM en las páginas 1 y 2 (las ranuras de RAMAD1 y RAMAD2) y lee el **cargador** (sectores 1-8, en 0xC100) y el **módulo de gráficos** (sectores 0x10-0x1F, en 0xA000). Si el primer byte del cargador es 0xE5 (un disco recién formateado) se queda parado.

El arranque no es el de los volúmenes 1 y 2: aquellos copiaban un `jp` al gancho H.STKE y arrancaban desde allí, y leían los gráficos desde el sector 0x20.

## El cargador (0xC100)

Es el mismo cargador de los otros volúmenes, con sus diferencias. Prepara la RAM y el VDP, busca un **cartucho de sonido SCC con RAM** en las cuatro ranuras (escribe y relee sus ocho bancos) y deja el menú andando por el gancho de interrupción H.KEYI:

1. **La portada**: el logotipo de "Game Collection" se descubre línea a línea.
2. **El título**: ©KONAMI 1989, "Game Collection Vol.3" y un **PUSH SPACE KEY** que parpadea (32 cuadros encendido, 32 apagado).
3. **El menú**: los cinco juegos en katakana, con un cursor de tres sprites. Con el espacio o el disparo suena el sonido 2, se espera 64 cuadros, se calla el sonido y se carga el juego.

![El título](../imagenes/vol3_titulo.png) ![El menú](../imagenes/vol3_menu.png)

En un MSX2, el cargador quita además el bit 5 (TP) del registro 8 del VDP, para que el color 0 sea transparente como en un MSX1.

### La protección que no protege

El cargador llama dos veces a una rutina de protección: al arrancar y al elegir juego. Prepara los registros para leer el **sector 14** con PHYDIO (unidad 0, un sector, 720 KB, a 0x8000), pero un `jr` salta el sitio de la llamada y la rutina devuelve siempre A = 4: "pasada". En este disco el sector 14 **no se lee nunca**. En el Vol. 2 la misma rutina sí lo lee y busca la firma "HPR-0006".

### Cómo se carga cada juego

| Juego | Imagen del juego | Gancho (0xC800) | Imagen SCC |
|---|---|---|---|
| TwinBee | 0x020-0x05F, 32 KB en 0x4000-0xBFFF | 0x200 | 0x060-0x09F (32 KB) |
| Super Cobra | 0x0A0-0x0AF, 8 KB en 0x4000 | 0x201 | 0x0B0-0x0EF (32 KB) |
| Sky Jaguar | 0x0F0-0x117, 20 KB en 0x4000-0x8FFF | 0x202 | 0x120-0x13F (16 KB, bancos 0 y 1) |
| Time Pilot | 0x150-0x16F, 16 KB en 0x4000 | ninguno (el sector 0x203 está sin escribir) | ninguna |
| Nemesis | ver [Los dos Nemesis](LOS-NEMESIS.html) | 0x204 (solo con el cartucho de sonido) | 0x250-0x28F (en la RAM) |

Con el cartucho de sonido, la imagen SCC se copia a su RAM y queda como un cartucho de Konami con los bancos 0-3 en 0x5000, 0x7000, 0x9000 y 0xB000. Antes de saltar al juego, el cargador llama al H.TIMI del disco **256 veces** con las interrupciones cerradas. Quería 0x200 (BC = 0x200), pero el bucle mira solo C (`ld a,c / or c`) y sale en cuanto C vuelve a cero.

**Time Pilot no tiene música SCC**: no hay imagen ni gancho para él, y el cargador lee igualmente el sector 0x203, que está sin escribir (0xE5).

## El mapa de sectores

Sacado **ejecutando el disco** (tools/mapa.py): el cargador con cada juego elegido, con y sin el cartucho de sonido, y los dos Nemesis ya en marcha, cargando sus fases. Ningún sector con datos queda sin dueño.

| Sectores | Qué es |
|---|---|
| 0x000 | el arranque |
| 0x001-0x008 | el cargador (0xC100) |
| 0x010-0x01F | los gráficos del título y del menú (0xA000) |
| 0x020-0x05F | TwinBee |
| 0x060-0x09F | la imagen SCC de TwinBee |
| 0x0A0-0x0AF | Super Cobra |
| 0x0B0-0x0EF | la imagen SCC de Super Cobra |
| 0x0F0-0x117 | Sky Jaguar |
| 0x118-0x11F | nadie los lee: más bytes de Sky Jaguar (205 de sus 256 trozos de 16 bytes están en la ROM) |
| 0x120-0x13F | la imagen SCC de Sky Jaguar |
| 0x150-0x16F | Time Pilot |
| 0x200-0x202 | los ganchos de TwinBee, Super Cobra y Sky Jaguar |
| 0x203 | el "gancho" de Time Pilot: sin escribir |
| 0x204 | el cargador del Nemesis del cartucho de sonido |
| 0x210-0x24F, 0x2D0-0x2EF | el Nemesis del cartucho de sonido: sus bancos 0-3, 6 y 7 |
| 0x250-0x28F | el motor SCC y las músicas de ese Nemesis, en la RAM |
| 0x290-0x2CF, 0x2F0-0x2FF | lo que ese Nemesis lee ya jugando: sus bancos 4 y 5 de cada fase |
| 0x300-0x32B | el Nemesis del disco |
| 0x330-0x450 | lo que el Nemesis del disco lee ya jugando, fase a fase |

Los sectores 0x290-0x2FF se daban por "restos" en el mapa del principio: los lee el Nemesis del cartucho cuando cambia de fase (sus rutinas de 0x408A, 0x40A0 y 0x40C1).
