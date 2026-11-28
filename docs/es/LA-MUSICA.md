# La música

Con el **cartucho de sonido SCC con RAM** de Konami enchufado, el disco carga una imagen de sonido para TwinBee, Super Cobra y Sky Jaguar en la RAM del cartucho, y para Nemesis su motor SCC con todas sus músicas en la RAM del ordenador. Time Pilot no tiene sonido SCC: suena por el PSG como en su cartucho.

Las imágenes no son iguales. En **TwinBee** y en **Nemesis** todo el sonido del juego pasa por el motor de la imagen, en ocho canales (tres del PSG y cinco del SCC), con su pausa. En **Super Cobra** y **Sky Jaguar** los efectos siguen sonando por el PSG con el motor del propio cartucho, que va dentro de la imagen, y unos pocos números arrancan además una música SCC.

## Cómo se han grabado

Cada MP3 sale de **ejecutar el motor de la imagen SCC del disco** (tools/musica.py, con tools/motor_musica.py): se le pide la pieza y se le deja correr cuadro a cuadro, a 60 por segundo; el SCC y el PSG se sintetizan a partir de lo que escribe en cada cuadro. Nemesis, con sus entradas: cada cuadro 0x4003 y después la salida al SCC de 0x4000, como hace su interrupción (0xD649).

Ese motor se ha comparado con openMSX y su cartucho SCC+ (tools/omsx_scc.tcl): con la música 0x89 de Super Cobra forzada salen **9.206 de 9.206** escrituras en el SCC iguales y en el mismo orden; con TwinBee, las **108** de su arranque. Lo comprueba tests/test_scc_openmsx.py.

Solo hay músicas; los efectos no se publican. Dos piezas largas no tienen MP3: la 0x96 de TwinBee y la 0x98 de Nemesis no vuelven a empezar en cuatro minutos: la de TwinBee es un tono del PSG que sube, sin melodía (un efecto); la de Nemesis queda sin identificar. El número es el de la pieza en la tabla de la imagen (la música A and 0x7F); en Super Cobra y Sky Jaguar, el que pide el juego.

## TwinBee

### 0x98 (0:35)

Dura 35,4 s y vuelve a empezar en el segundo 14,0.

<audio controls preload="none" src="../audio/vol3_twinbee_0x98.mp3"></audio>

### 0x9A (0:07)

Dura 6,5 s y vuelve a empezar.

<audio controls preload="none" src="../audio/vol3_twinbee_0x9A.mp3"></audio>

### 0x9C (0:35)

Dura 34,8 s y vuelve a empezar en el segundo 13,4.

<audio controls preload="none" src="../audio/vol3_twinbee_0x9C.mp3"></audio>

### 0x9E (0:43)

Dura 43,1 s y vuelve a empezar en el segundo 27,5.

<audio controls preload="none" src="../audio/vol3_twinbee_0x9E.mp3"></audio>

### 0xA0 (0:33)

Dura 33,1 s y vuelve a empezar en el segundo 17,5.

<audio controls preload="none" src="../audio/vol3_twinbee_0xA0.mp3"></audio>

### 0xA2 (0:07)

Dura 7,0 s.

<audio controls preload="none" src="../audio/vol3_twinbee_0xA2.mp3"></audio>

### 0xA5 (0:03)

Dura 3,2 s.

<audio controls preload="none" src="../audio/vol3_twinbee_0xA5.mp3"></audio>

### 0xA8 (0:02)

Dura 1,9 s.

<audio controls preload="none" src="../audio/vol3_twinbee_0xA8.mp3"></audio>

### 0xAB (0:02)

Dura 1,6 s.

<audio controls preload="none" src="../audio/vol3_twinbee_0xAB.mp3"></audio>

### 0xAE (0:04)

Dura 3,7 s.

<audio controls preload="none" src="../audio/vol3_twinbee_0xAE.mp3"></audio>

### 0xB1 (0:01)

Dura 1,3 s.

<audio controls preload="none" src="../audio/vol3_twinbee_0xB1.mp3"></audio>

### 0xB4 (0:05)

Dura 5,2 s.

<audio controls preload="none" src="../audio/vol3_twinbee_0xB4.mp3"></audio>


## Super Cobra

### 0x89 (0:04)

La pide ESTADO_08_DEMO (0x479B), en la demostración. Dura 4,4 s.

<audio controls preload="none" src="../audio/vol3_supercobra_0x89.mp3"></audio>

### 0x8B (0:05)

La piden LA_NAVE_SE_PARA (0x5065) y MARCA_EL_TRAMO_FINAL (0x5346). Dura 4,6 s.

<audio controls preload="none" src="../audio/vol3_supercobra_0x8B.mp3"></audio>


## Sky Jaguar

### 0x88 (0:03)

El 0x88, que la petición trata aparte (con él suena la música aunque no lleve el bit 4); ningún `ld a,0x88` va delante de una llamada al gancho. Dura 3,2 s.

<audio controls preload="none" src="../audio/vol3_skyjaguar_0x88.mp3"></audio>

### 0x91 (0:03)

La pide MONTA_GIGANTE (0x68DC), al salir un enemigo grande. Dura 2,7 s.

<audio controls preload="none" src="../audio/vol3_skyjaguar_0x91.mp3"></audio>

### 0x93 (0:05)

La pide ESTADO_3 (0x410E). Dura 4,8 s.

<audio controls preload="none" src="../audio/vol3_skyjaguar_0x93.mp3"></audio>

### 0x96 (0:04)

La pide GIGANTE_SUENA_UNA_VEZ (0x6911). Dura 4,3 s.

<audio controls preload="none" src="../audio/vol3_skyjaguar_0x96.mp3"></audio>

### 0x99 (0:05)

La pide FIN_DE_PARTIDA (0x4185). Dura 4,8 s.

<audio controls preload="none" src="../audio/vol3_skyjaguar_0x99.mp3"></audio>


## Nemesis

### 0x96 (0:29)

Dura 29,2 s y vuelve a empezar en el segundo 6,8.

<audio controls preload="none" src="../audio/vol3_nemesis_0x96.mp3"></audio>

### 0x9A (0:34)

Dura 33,6 s y vuelve a empezar en el segundo 12,8.

<audio controls preload="none" src="../audio/vol3_nemesis_0x9A.mp3"></audio>

### 0x9C (0:35)

Dura 34,9 s y vuelve a empezar en el segundo 16,9.

<audio controls preload="none" src="../audio/vol3_nemesis_0x9C.mp3"></audio>

### 0x9E (1:08)

Dura 68,0 s y vuelve a empezar en el segundo 34,0.

<audio controls preload="none" src="../audio/vol3_nemesis_0x9E.mp3"></audio>

### 0xA0 (0:47)

Dura 47,4 s y vuelve a empezar en el segundo 23,7.

<audio controls preload="none" src="../audio/vol3_nemesis_0xA0.mp3"></audio>

### 0xA2 (0:41)

Dura 40,5 s y vuelve a empezar en el segundo 17,4.

<audio controls preload="none" src="../audio/vol3_nemesis_0xA2.mp3"></audio>

### 0xA4 (1:29)

Dura 88,9 s y vuelve a empezar en el segundo 56,9.

<audio controls preload="none" src="../audio/vol3_nemesis_0xA4.mp3"></audio>

### 0xA6 (0:22)

Dura 21,6 s.

<audio controls preload="none" src="../audio/vol3_nemesis_0xA6.mp3"></audio>

### 0xA9 (0:14)

Dura 14,2 s y vuelve a empezar en el segundo 3,5.

<audio controls preload="none" src="../audio/vol3_nemesis_0xA9.mp3"></audio>

### 0xAC (0:41)

Dura 40,8 s y vuelve a empezar en el segundo 23,7.

<audio controls preload="none" src="../audio/vol3_nemesis_0xAC.mp3"></audio>

### 0xAF (0:41)

Dura 41,2 s y vuelve a empezar en el segundo 20,4.

<audio controls preload="none" src="../audio/vol3_nemesis_0xAF.mp3"></audio>

### 0xB2 (0:02)

Dura 1,9 s.

<audio controls preload="none" src="../audio/vol3_nemesis_0xB2.mp3"></audio>

### 0xB5 (0:11)

Dura 11,0 s y vuelve a empezar en el segundo 4,6.

<audio controls preload="none" src="../audio/vol3_nemesis_0xB5.mp3"></audio>

### 0xB8 (0:05)

Dura 4,8 s y vuelve a empezar.

<audio controls preload="none" src="../audio/vol3_nemesis_0xB8.mp3"></audio>

### 0xBB (0:02)

Dura 1,8 s.

<audio controls preload="none" src="../audio/vol3_nemesis_0xBB.mp3"></audio>

### 0xBE (0:05)

Dura 4,8 s.

<audio controls preload="none" src="../audio/vol3_nemesis_0xBE.mp3"></audio>

