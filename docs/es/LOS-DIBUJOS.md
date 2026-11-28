# Los dibujos

Todo lo que se ve aquí sale de **ejecutar el disco**: el cargador corre en un Z80 escrito para esto (tools/kgc_run.py), con su interrupción cuadro a cuadro, y la memoria de vídeo se pinta en SCREEN 2 con la paleta del MSX1 (tools/pantallas.py). El título y el menú se han comparado con la memoria de vídeo de openMSX en un Philips NMS 8250: los colores, los patrones y la tabla de nombres salen iguales byte a byte; en el menú solo cambian los atributos de los sprites del cursor, que la interrupción sube a la VRAM en otro momento.

## La portada

El logotipo de "Game Collection" se descubre línea a línea, una cada dos cuadros: pinta_logotipo (0xC88B) sube sus patrones con el color a cero y descubre_linea (0xC8B9) le va poniendo el color, fila a fila, desde las tablas comprimidas del cargador (0xC911 y 0xCAC8).

![La portada](../imagenes/vol3_portada.gif)

## El título

pinta_titulo (0xA000, en el módulo de gráficos) pone la fuente, los patrones y colores de los tercios 0 y 1 (comprimidos en 0xA33C, 0xA6CE, 0xA9A3 y 0xAE2B) y la tabla de nombres (0xA03C, tal cual). El PUSH SPACE KEY lo escribe y lo borra el cargador.

![El título](../imagenes/vol3_titulo.png)

## El menú

pinta_menu (0xC6F5) pone los patrones y colores del menú en los tres tercios (comprimidos en 0xB23B y 0xB5BB), la tabla de nombres (0xB671) y el cursor: tres sprites de 16x16 (0xC748) con sus atributos de 0xC73C. La interrupción los sube a la VRAM cada cuadro empezando por uno distinto (vuelca_sprites, 0xC845), para que los que caen en la misma línea se turnen en vez de desaparecer.

![El menú](../imagenes/vol3_menu.png)

Los tres sprites del cursor, uno a uno y juntos:

![El cursor](../imagenes/vol3_flecha.png)

## La fuente

43 caracteres (los números, el ©, el guion y las letras), comprimidos en el cargador (0xCE89). pinta_fuente (0xCE51) los pone desde el carácter 0x10 en los tres tercios, en blanco. Con ellos se escribe el PUSH SPACE KEY. Aquí, tal como quedan en el tercio 2 (en los otros dos, el título los pisa):

![La fuente](../imagenes/vol3_fuente.png)

## En los juegos

Los gráficos de los juegos son los de sus cartuchos (ver sus desensamblados en la serie), con tres cambios:

- **Sky Jaguar** lleva los patrones de los sprites y de los dos enemigos grandes **sin comprimir** (0x70ED, 0x83C2, 0x85AA, 0x8792 y 0x897A).
- **Super Cobra** trae **otro logotipo de Konami** (0x4CC7): 27 caracteres en vez de 26.
- **Time Pilot** redibuja los caracteres del rótulo del título. Las dos pantallas, cartucho y disco:

![Time Pilot, cartucho](../imagenes/vol3_timepilot_cartucho.png) ![Time Pilot, disco](../imagenes/vol3_timepilot_disco.png)
