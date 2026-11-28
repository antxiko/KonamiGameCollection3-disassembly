# Curiosidades

## Sky Jaguar ocupa más en el disco que en su cartucho

El cartucho son 16 KB; en el disco, 20. Los patrones de los sprites y de los dos enemigos grandes van **ya descomprimidos**: 1.536 bytes de sprites y 4 x 488 de los enemigos, donde el cartucho llevaba sus guiones comprimidos (1.049 bytes los sprites). Descomprimidos aquí con el formato del propio cartucho salen byte a byte. El disco los sube a la VRAM con una copia simple que no estaba en el cartucho.

## La protección que siempre pasa

El cargador prepara la lectura del sector 14 para PHYDIO, la de la BIOS del disco, pero un `jr` salta la llamada y la rutina devuelve A = 4, "pasada". En el Vol. 2 la misma rutina lee el sector y busca la firma "HPR-0006". En este disco no se lee nunca.

## Un bucle que se queda en la mitad

Antes de saltar a cada juego, el cargador llama al H.TIMI del disco con BC = 0x200: 512 veces. Pero el final del bucle mira solo C (`ld a,c / or c`, donde iría `or b`) y sale en cuanto C vuelve a cero: a las **256**.

## Time Pilot pierde dos opciones

El menú del cartucho deja elegir uno o dos jugadores con mando o con teclado: cuatro renglones. El del disco solo pregunta por uno o dos jugadores, con una mano de cursor, y redibuja el rótulo de TIME PILOT. Es el único juego del disco sin sonido SCC: el cargador lee igual su "gancho", el sector 0x203, que está sin escribir.

## Super Cobra cambia de logotipo

El logotipo de Konami de su presentación no es el del cartucho: tiene 27 caracteres en vez de 26 y otros dibujos.

## Nemesis sin BIOS

El Nemesis del disco quita la BIOS de la página 0 para tener 64 KB de RAM, y trae en un sector (0x440, en 0xD300) las catorce rutinas de la BIOS que usa, escritas otra vez contra los puertos del VDP, del PSG y del PPI. Incluso RDVRM y su CALSLT, que nadie llama.

## Restos

- En el cargador, un segundo "PUSH SPACE KEY" (0xC87A) que nadie usa, como en el Vol. 1, y las rutinas de VRAM y de espejo de patrones que tampoco llama nadie.
- El paso 3 del menú (0xC801) es la espera del disco B del Vol. 1: con el espacio, `jp 0x0000`. Aquí nada lleva el menú a ese paso.
- El gancho de Sky Jaguar trae un arranque de la imagen SCC (0xC8FA) que el juego no llama: la imagen SCC de Sky Jaguar no se arranca nunca.
- Los dos Nemesis guardan, como el cartucho, doce bytes de código muerto entre dos rutinas de claves (trozo_muerto).
- Los sectores 0x118-0x11F no los lee nadie: son más bytes de Sky Jaguar.

## Lo que aún no se sabe

- La pieza 0x98 del motor SCC de Nemesis no vuelve a empezar en cuatro minutos y no se ha identificado.
- Quién pide en TwinBee cada música de fondo: el juego pasa el número en un registro, no con un `ld a,N` delante del gancho.
- El motor SCC de Sky Jaguar no se ha podido cotejar con openMSX: en los 25 segundos de la demostración no suena ninguna música SCC.
