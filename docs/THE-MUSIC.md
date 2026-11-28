# The music

With Konami's **SCC sound cartridge with RAM** plugged in, the disk loads a sound image for TwinBee, Super Cobra and Sky Jaguar into the cartridge's RAM, and for Nemesis its SCC driver with all its music into the computer's RAM. Time Pilot has no SCC sound: it plays through the PSG as on its cartridge.

The images are not alike. In **TwinBee** and **Nemesis** all the game's sound goes through the image's driver, on eight channels (three PSG and five SCC), with its pause. In **Super Cobra** and **Sky Jaguar** the effects still play through the PSG with the cartridge's own driver, which sits inside the image, and a few numbers also start an SCC tune.

## How they were recorded

Each MP3 comes from **running the disk's own SCC image driver** (tools/musica.py, with tools/motor_musica.py): the piece is requested and the driver runs frame by frame, 60 per second; the SCC and PSG are synthesised from what it writes each frame. Nemesis, with its own entry points: every frame 0x4003 and then the SCC output at 0x4000, as its interrupt does (0xD649).

That driver has been compared with openMSX and its SCC+ cartridge (tools/omsx_scc.tcl): with Super Cobra's tune 0x89 forced, **9,206 of 9,206** SCC writes are equal and in the same order; with TwinBee, the **108** of its start-up. tests/test_scc_openmsx.py checks it.

Only tunes; the sound effects are not published. Two long pieces have no MP3: TwinBee's 0x96 and Nemesis' 0x98 do not loop within four minutes: TwinBee's is a rising PSG tone with no melody (an effect); Nemesis' is still unidentified. The number is the piece's slot in the image's table (tune A and 0x7F); for Super Cobra and Sky Jaguar, the one the game asks for.

## TwinBee

### 0x98 (0:35)

Lasts 35.4 s and loops back to second 14.0.

<audio controls preload="none" src="audio/vol3_twinbee_0x98.mp3"></audio>

### 0x9A (0:07)

Lasts 6.5 s and starts again.

<audio controls preload="none" src="audio/vol3_twinbee_0x9A.mp3"></audio>

### 0x9C (0:35)

Lasts 34.8 s and loops back to second 13.4.

<audio controls preload="none" src="audio/vol3_twinbee_0x9C.mp3"></audio>

### 0x9E (0:43)

Lasts 43.1 s and loops back to second 27.5.

<audio controls preload="none" src="audio/vol3_twinbee_0x9E.mp3"></audio>

### 0xA0 (0:33)

Lasts 33.1 s and loops back to second 17.5.

<audio controls preload="none" src="audio/vol3_twinbee_0xA0.mp3"></audio>

### 0xA2 (0:07)

Lasts 7.0 s.

<audio controls preload="none" src="audio/vol3_twinbee_0xA2.mp3"></audio>

### 0xA5 (0:03)

Lasts 3.2 s.

<audio controls preload="none" src="audio/vol3_twinbee_0xA5.mp3"></audio>

### 0xA8 (0:02)

Lasts 1.9 s.

<audio controls preload="none" src="audio/vol3_twinbee_0xA8.mp3"></audio>

### 0xAB (0:02)

Lasts 1.6 s.

<audio controls preload="none" src="audio/vol3_twinbee_0xAB.mp3"></audio>

### 0xAE (0:04)

Lasts 3.7 s.

<audio controls preload="none" src="audio/vol3_twinbee_0xAE.mp3"></audio>

### 0xB1 (0:01)

Lasts 1.3 s.

<audio controls preload="none" src="audio/vol3_twinbee_0xB1.mp3"></audio>

### 0xB4 (0:05)

Lasts 5.2 s.

<audio controls preload="none" src="audio/vol3_twinbee_0xB4.mp3"></audio>


## Super Cobra

### 0x89 (0:04)

Requested by ESTADO_08_DEMO (0x479B), in the demo. Lasts 4.4 s.

<audio controls preload="none" src="audio/vol3_supercobra_0x89.mp3"></audio>

### 0x8B (0:05)

Requested by LA_NAVE_SE_PARA (0x5065) and MARCA_EL_TRAMO_FINAL (0x5346). Lasts 4.6 s.

<audio controls preload="none" src="audio/vol3_supercobra_0x8B.mp3"></audio>


## Sky Jaguar

### 0x88 (0:03)

Number 0x88, which the request routine treats apart (it plays music without bit 4); no `ld a,0x88` sits before a call to the hook. Lasts 3.2 s.

<audio controls preload="none" src="audio/vol3_skyjaguar_0x88.mp3"></audio>

### 0x91 (0:03)

Requested by MONTA_GIGANTE (0x68DC), when a big enemy comes out. Lasts 2.7 s.

<audio controls preload="none" src="audio/vol3_skyjaguar_0x91.mp3"></audio>

### 0x93 (0:05)

Requested by ESTADO_3 (0x410E). Lasts 4.8 s.

<audio controls preload="none" src="audio/vol3_skyjaguar_0x93.mp3"></audio>

### 0x96 (0:04)

Requested by GIGANTE_SUENA_UNA_VEZ (0x6911). Lasts 4.3 s.

<audio controls preload="none" src="audio/vol3_skyjaguar_0x96.mp3"></audio>

### 0x99 (0:05)

Requested by FIN_DE_PARTIDA (0x4185). Lasts 4.8 s.

<audio controls preload="none" src="audio/vol3_skyjaguar_0x99.mp3"></audio>


## Nemesis

### 0x96 (0:29)

Lasts 29.2 s and loops back to second 6.8.

<audio controls preload="none" src="audio/vol3_nemesis_0x96.mp3"></audio>

### 0x9A (0:34)

Lasts 33.6 s and loops back to second 12.8.

<audio controls preload="none" src="audio/vol3_nemesis_0x9A.mp3"></audio>

### 0x9C (0:35)

Lasts 34.9 s and loops back to second 16.9.

<audio controls preload="none" src="audio/vol3_nemesis_0x9C.mp3"></audio>

### 0x9E (1:08)

Lasts 68.0 s and loops back to second 34.0.

<audio controls preload="none" src="audio/vol3_nemesis_0x9E.mp3"></audio>

### 0xA0 (0:47)

Lasts 47.4 s and loops back to second 23.7.

<audio controls preload="none" src="audio/vol3_nemesis_0xA0.mp3"></audio>

### 0xA2 (0:41)

Lasts 40.5 s and loops back to second 17.4.

<audio controls preload="none" src="audio/vol3_nemesis_0xA2.mp3"></audio>

### 0xA4 (1:29)

Lasts 88.9 s and loops back to second 56.9.

<audio controls preload="none" src="audio/vol3_nemesis_0xA4.mp3"></audio>

### 0xA6 (0:22)

Lasts 21.6 s.

<audio controls preload="none" src="audio/vol3_nemesis_0xA6.mp3"></audio>

### 0xA9 (0:14)

Lasts 14.2 s and loops back to second 3.5.

<audio controls preload="none" src="audio/vol3_nemesis_0xA9.mp3"></audio>

### 0xAC (0:41)

Lasts 40.8 s and loops back to second 23.7.

<audio controls preload="none" src="audio/vol3_nemesis_0xAC.mp3"></audio>

### 0xAF (0:41)

Lasts 41.2 s and loops back to second 20.4.

<audio controls preload="none" src="audio/vol3_nemesis_0xAF.mp3"></audio>

### 0xB2 (0:02)

Lasts 1.9 s.

<audio controls preload="none" src="audio/vol3_nemesis_0xB2.mp3"></audio>

### 0xB5 (0:11)

Lasts 11.0 s and loops back to second 4.6.

<audio controls preload="none" src="audio/vol3_nemesis_0xB5.mp3"></audio>

### 0xB8 (0:05)

Lasts 4.8 s and starts again.

<audio controls preload="none" src="audio/vol3_nemesis_0xB8.mp3"></audio>

### 0xBB (0:02)

Lasts 1.8 s.

<audio controls preload="none" src="audio/vol3_nemesis_0xBB.mp3"></audio>

### 0xBE (0:05)

Lasts 4.8 s.

<audio controls preload="none" src="audio/vol3_nemesis_0xBE.mp3"></audio>

