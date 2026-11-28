; ==========================================================================
; Konami Game Collection - vol3 - juego_j5 (se ejecuta en 0x4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Etiquetas que no caen en ninguna posicion emitida del listado
; (destinos fuera del binario o dentro de una instruccion).
; ----------------------------------------------------------------------
L_5710:	equ 0x05710
L_613F:	equ 0x0613f
L_7EDD:	equ 0x07edd
L_856C:	equ 0x0856c
L_9032:	equ 0x09032
L_A18C:	equ 0x0a18c
L_AF34:	equ 0x0af34

; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l57edh:	equ 0x057ed
l5dbdh:	equ 0x05dbd
l77bbh:	equ 0x077bb
l7fe8h:	equ 0x07fe8
l9069h:	equ 0x09069
la42bh:	equ 0x0a42b
la634h:	equ 0x0a634
lad00h:	equ 0x0ad00

; ======================================================================
; CODIGO 0x4000..0x417b  (379 bytes)
; ======================================================================


L_4000:
	jp presentacion		;4000   ; DISCO: donde el cartucho lleva su cabecera ("AB" y su INIT), un salto a la presentacion (0x5B7F); el cargador del cartucho de sonido entra por 0x401A, detras de la tabla de saltos
L_4003:
	jp 00047h		;4003   ; BIOS WRTVDP - Writes data in the VDP-register | y un salto a WRTVDP de la BIOS: la cabecera del cartucho ya no hace falta y su sitio se usa para esto
suma_a_a_hl:		; HL += A, con el acarreo bien puesto. La llaman 48 sitios.
	add a,l			;4006   ; HL = HL + A, arreglando H si hay acarreo.
	ld l,a			;4007
	ret nc			;4008
	inc h			;4009
	ret			;400a
suma_a_a_de:		; DE += A. La llaman 26 sitios.
	add a,e			;400b   ; DE = DE + A, lo mismo.
	ld e,a			;400c
	ret nc			;400d
	inc d			;400e
	ret			;400f

; ----------------------------------------------------------------------
; EL DESPACHADOR DE KONAMI
; ----------------------------------------------------------------------
despachador:		; El despachador de Konami: la tabla de destinos va PEGADA detras del `call`.
	pop hl			;4010   ; `pop hl` saca la direccion de RETORNO, que es donde empieza la tabla.
	add a,a			;4011   ; Cada entrada son dos bytes, asi que el indice se dobla.
	call suma_a_a_hl		;4012
	ld e,(hl)			;4015   ; La palabra de la tabla es el destino...
	inc hl			;4016
	ld d,(hl)			;4017
	ex de,hl			;4018
	jp (hl)			;4019   ; ...y aqui se salta. Quien llama NO vuelve: la tabla se come el retorno.

; ----------------------------------------------------------------------
; INIT: EL ARRANQUE
; ----------------------------------------------------------------------
arranca_scc:		; la entrada (la de carga_nemesis, 0xD518): H.KEYI = jp 0xD610 (la interrupcion de carga_nemesis), pila, 0xD701 y 0xD70F a cero, la RAM del juego (0xC000-0xCFFF) a cero y el error de disco
	di			;401a   ; sin interrupciones
	im 1		;401b
	ld a,0c3h		;401d   ; DISCO: 235 bytes distintos del cartucho, con bytes de mas o de menos (tras INIT)
	ld (0fd9ah),a		;401f
	ld hl,0d610h		;4022   ; ...0xD610
	ld (0fd9bh),hl		;4025
	ld sp,0d1f0h		;4028   ; pila bajo 0xD1F0
	xor a			;402b   ; 0xD701 y 0xD70F a cero
	ld (0d701h),a		;402c
	ld (0d70fh),a		;402f
	ld hl,0c000h		;4032   ; 0xC000-0xCFFF a cero
	ld de,0c001h		;4035
	ld bc,00fffh		;4038
	ld (hl),000h		;403b
	ldir		;403d
	call 0d5fah		;403f   ; el error de disco (0xD5FA)
	ld a,001h		;4042
	ld (0c005h),a		;4044
	ld (0c006h),a		;4047
	call L_584B		;404a
	xor a			;404d
	ld (0c005h),a		;404e
	call 0013eh		;4051   ; BIOS RDVDP - Reads VDP status register
	ei			;4054
L_4055:
	jr L_4055		;4055
L_4057:
	push af			;4057
	ld a,004h		;4058
	jr pon_bancos		;405a
L_405C:
	push af			;405c
	ld a,004h		;405d
	jr pon_bancos		;405f
L_4061:
	push af			;4061
	ld a,006h		;4062
	jr pon_bancos		;4064
pon_banco_5:		; el banco 5 en 0xA000 (registro 0xB000), apuntado en 0xD1F3
	push af			;4066
	ld a,005h		;4067   ; banco 5
	di			;4069
	ld (0b000h),a		;406a   ; en 0xA000
	ld (0d1f3h),a		;406d   ; apuntado
	ei			;4070
	pop af			;4071
	ret			;4072
L_4073:
	push af			;4073
	ld a,002h		;4074
pon_bancos:		; el banco A en 0x8000 (0x9000) y el A + 1 en 0xA000 (0xB000), apuntados en 0xD1F2 y 0xD1F3
	di			;4076
	ld (09000h),a		;4077   ; en 0x8000
	ld (0d1f2h),a		;407a   ; apuntado
	inc a			;407d
	ld (0b000h),a		;407e   ; el siguiente en 0xA000
	ld (0d1f3h),a		;4081   ; apuntado
	ei			;4084
	pop af			;4085
	ret			;4086
L_4087:
	jp mira_si_hay_sonido		;4087
carga_banco_5_2f0:		; el banco 5 del cartucho desde el sector 0x2F0 (8 KB)
	ld a,005h		;408a   ; banco 5, escribible
	call 0d5eah		;408c
	ld de,002f0h		;408f   ; desde 0x2F0
	call 0d5beh		;4092   ; lee_banco (carga_nemesis)
	ld a,020h		;4095   ; 0xBFFE = 0x20
	ld (0bffeh),a		;4097
	call 0d5d1h		;409a   ; las 256 llamadas al H.TIMI del disco
	jp L_4073		;409d   ; los bancos 2 y 3 otra vez
L_40A0:
	ld a,004h		;40a0
	call 0d5eah		;40a2
	ld de,00290h		;40a5
	call 0d5beh		;40a8
carga_banco_5_2a0:		; el banco 5 desde el sector 0x2A0 (sigue a la carga del banco 4 desde 0x290)
	ld a,005h		;40ab   ; banco 5
	call 0d5eah		;40ad
	ld de,002a0h		;40b0   ; desde 0x2A0
	call 0d5beh		;40b3   ; lee_banco
	ld a,020h		;40b6
	call 0d5d1h		;40b8   ; las 256 llamadas al H.TIMI
	ld (0bffeh),a		;40bb   ; 0xBFFE = 0x20
	jp L_4073		;40be   ; los bancos 2 y 3 otra vez
carga_bancos_2b0:		; espera una interrupcion (0xD708) y lee los bancos 4 y 5 desde 0x2B0 y 0x2C0
	ld a,(0d708h)		;40c1   ; 0xD708: la pone la interrupcion
	and a			;40c4
	jr z,carga_bancos_2b0		;40c5   ; espera
	ld a,004h		;40c7   ; banco 4
	call 0d5eah		;40c9
	ld de,002b0h		;40cc   ; desde 0x2B0
	call 0d5beh		;40cf
	ld a,005h		;40d2   ; banco 5
	call 0d5eah		;40d4
	ld de,002c0h		;40d7   ; desde 0x2C0
	call 0d5beh		;40da
	ld a,020h		;40dd   ; 0xBFFE = 0x20
	ld (0bffeh),a		;40df
	call 0d5d1h		;40e2   ; las 256 llamadas al H.TIMI
	xor a			;40e5   ; 0xD708 a cero
	ld (0d708h),a		;40e6
	jp L_4073		;40e9
arranca_la_partida:		; Deja el marcador a cero, borra los 0x900 bytes de objetos de 0xC300 y carga los datos de la fase
	call carga_los_graficos_de_la_fase		;40ec   ; Los rotulos del marcador
	call escribe_los_rotulos		;40ef
	xor a			;40f2
	ld (0c071h),a		;40f3   ; 0xC071 a cero: la cuenta de mejoras
	ld hl,00000h		;40f6   ; 0xC108, 0xC063 y 0xC127 a cero de dos en dos bytes
	ld (0c108h),hl		;40f9
	ld (0c063h),hl		;40fc
	ld (0c127h),hl		;40ff
	ld hl,0c300h		;4102   ; Los 0x900 bytes de la tabla de objetos, a cero
	ld de,0c301h		;4105
	ld bc,008ffh		;4108
	ld (hl),000h		;410b
	ldir		;410d
	call carga_los_datos_de_la_fase		;410f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y los datos de la fase que toque
	jp arranca_el_desplazamiento		;4112
monta_la_fase_que_toque:		; NO sube la fase: con 0xC061 a cero la pone a uno, y de la novena en adelante la cambia por la que diga la tabla de 0x417B; luego la monta
	ld hl,0c061h		;4115
	ld a,(hl)			;4118   ; Con la fase a cero, se arranca por la primera
	and a			;4119
	jr nz,L_411E		;411a
	ld (hl),001h		;411c
L_411E:
	ld a,(hl)			;411e
	sub 009h		;411f   ; Por debajo de la nueve la fase se monta tal cual
	jr c,arranca_la_fase		;4121
	ld de,0417bh		;4123   ; La tabla de 0x417B, indexada por la fase menos nueve: solo tiene cuatro entradas
	call suma_a_a_de		;4126   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(de)			;4129
	ld (0c061h),a		;412a
	xor a			;412d   ; Y la cuenta de mejoras y el marcador de la fase, a cero
	ld (0c071h),a		;412e
	ld hl,00000h		;4131
	ld (0c063h),hl		;4134
arranca_la_fase:		; Borra los 0xE00 bytes de 0xC100, apaga los 128 sprites, carga los datos de la fase y espera 0x3C cuadros
	call carga_los_graficos_de_la_fase		;4137
	ld hl,0c100h		;413a   ; Los 0xE00 bytes de 0xC100 en adelante, a cero
	ld de,0c101h		;413d
	ld bc,00dffh		;4140
	ld (hl),000h		;4143
	ldir		;4145
	ld hl,0cc80h		;4147   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xE0 en las 128 Y del buffer de sprites: ninguno se dibuja
	ld de,0cc81h		;414a
	ld (hl),0e0h		;414d
	ld c,07fh		;414f
	ldir		;4151
	call carga_los_datos_de_la_fase		;4153
	call dificultad_de_la_fase		;4156
	ld bc,00010h		;4159   ; Dieciseis bytes de 0x417F a 0xC200
	ld de,0c200h		;415c
	ld hl,0417fh		;415f
	ldir		;4162
	call marca_si_hay_dos_jugadores		;4164
	ld a,03ch		;4167   ; 0x3C cuadros de espera antes de empezar
	ld (0c10fh),a		;4169
	jp arranca_el_desplazamiento		;416c
marca_si_hay_dos_jugadores:		; 0xC130 a uno si 0xC06B no esta a cero
	ld a,(0c06bh)		;416f
	or a			;4172
	jr z,L_4177		;4173
	ld a,001h		;4175
L_4177:
	ld (0c130h),a		;4177
	ret			;417a

; ----------------------------------------------------------------------
; DATOS fases_por_ronda: Solo CUATRO bytes utiles, de 0x417B a 0x417E: 0x03,
;   0x04, 0x05 y 0x08. Los indexa 0x4123 con `ld de,0x417B` + 0x400B y el
;   indice es (0xE061 menos 9), asi que dicen por que fase se sigue despues de
;   la 9, la 10, la 11 y la 12. NO hay una quinta entrada: el byte de 0x417F
;   ya es el primero de los DIECISEIS que 0x416D del cartucho copia a 0xE200
;   (la ficha con la que arranca la nave).
;   0x417b..0x418f  (20 bytes)
DATA_fases_por_ronda:
	defb 003h,004h,005h,008h	; 417b
	defb 001h,000h,000h,000h	; 417f
	defb 04ah,000h,050h,000h	; 4183
	defb 008h,000h,008h,000h	; 4187
	defb 002h,000h,000h,000h	; 418b

; ======================================================================
; CODIGO 0x418f..0x4200  (113 bytes)
; ======================================================================


dificultad_de_la_fase:		; 0xC111 sale de la ronda por cuatro mas la fase, topado en 0x0F; pasada la novena, de 0xC066
	ld a,(0c061h)		;418f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 009h		;4192   ; De la novena en adelante, la dificultad la manda 0xC066
	jr nc,L_41A8		;4194
	dec a			;4196
	ld b,a			;4197
	ld a,(0c06ah)		;4198   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La ronda por cuatro
	add a,a			;419b
	add a,a			;419c
	add a,b			;419d
	cp 00fh		;419e   ; Topada en 0x0F
	jr c,L_41A4		;41a0
	ld a,00fh		;41a2
L_41A4:
	ld (0c111h),a		;41a4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;41a7
L_41A8:
	ld a,(0c066h)		;41a8
	ld (0c111h),a		;41ab
	ret			;41ae
carga_los_datos_de_la_fase:		; Seis bytes de la tabla de 0x4432 a 0xC101 -donde empieza y donde acaba el guion del mapa-, y de la de 0x41FE el punto de control con el que se compara el marcador
	ld a,(0c061h)		;41af
	add a,a			;41b2   ; Por seis: seis bytes por fase
	ld c,a			;41b3
	add a,a			;41b4
	add a,c			;41b5
	ld hl,04432h		;41b6
	call suma_a_a_hl		;41b9
	ld de,0c101h		;41bc   ; A 0xC101
	ld bc,00006h		;41bf
	ldir		;41c2
	ld a,(0c061h)		;41c4
	ld hl,041feh		;41c7   ; La otra tabla, la de los puntos de control
	call dame_palabra		;41ca
	ld hl,(0c063h)		;41cd
	rst 20h			;41d0   ; DCOMPR: si ya habias pasado del punto de control, se arranca ahi; y si no, en 0x20
	jr nc,pon_los_contadores_de_la_fase		;41d1
	ld de,00020h		;41d3
pon_los_contadores_de_la_fase:		; Deja a cero la docena de contadores de la fase, 0xC062 a uno y 0xC129 a 0x40
	ld (0c063h),de		;41d6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La distancia con la que arranca la fase
	xor a			;41da
	ld (0c150h),a		;41db
	ld (0c151h),a		;41de
	ld (0c065h),a		;41e1
	ld (0c155h),a		;41e4
	ld (0c113h),a		;41e7
	ld (0c10ah),a		;41ea
	ld (0c044h),a		;41ed
	ld (0c114h),a		;41f0
	ld (0c126h),a		;41f3
	inc a			;41f6   ; 0xC062 a uno
	ld (0c062h),a		;41f7
	ld a,040h		;41fa   ; 0xC129 arranca en 0x40
	ld (0c129h),a		;41fc
	ret			;41ff

; ----------------------------------------------------------------------
; DATOS puntos_de_control_4200: parte (0x4214-0x422A del cartucho) de
;   puntos_de_control: ONCE palabras, de 0x4200 a 0x4216: el PUNTO DE CONTROL
;   de cada fase. La lee 0x41DB del cartucho con `ld hl,0x4212 del cartucho` y
;   0x470E, que suma DOS VECES la fase, asi que la fase 1 lee la de 0x4200 y
;   la 11 la de 0x4214. Al montar la fase, 0x41E1 del cartucho compara la
;   distancia ya recorrida con este numero; si la habias pasado, la fase
;   vuelve a arrancar justo ahi, y si no, en 0x20. Son 0xF8, 0x100, 0xF2,
;   0x100, 0x100, 0x100, 0xF8, 0x100, 0x100, 0x100 y 0x100. OJO: LA FASE 12 SE
;   SALE DE LA TABLA. Su lectura cae en 0x4216, que son los dos primeros bytes
;   del `call 0x59E5` de 0x4216, y le da 0xBB52 = 47821; como la distancia
;   nunca llega ni de lejos, la fase 12 siempre arranca en 0x20.
;   0x4200..0x4216  (22 bytes)
DATA_puntos_de_control_4200:
	defb 0f8h,000h,000h,001h,0f2h,000h,000h,001h,000h,001h,000h,001h,0f8h,000h,000h,001h	; 4200  ................
	defb 000h,001h,000h,001h,000h,001h	; 4210

; ======================================================================
; CODIGO 0x4216..0x4264  (78 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LOS GRAFICOS DE CADA FASE
; El cartucho no guarda las pantallas dibujadas: guarda bloques comprimidos
; en los bancos 4, 5 y 6, y al empezar una fase los descomprime a la VRAM.
; Con los graficos ya puestos, 0x42E1 fabrica ADEMAS los caracteres al
; reves: 0x43F2 del cartucho le da la vuelta a los bits de cada byte -espejo
; horizontal- y 0x43C6 del cartucho le da la vuelta al orden de los ocho bytes -espejo
; vertical-. Asi un dibujo y su reflejo ocupan un solo bloque en la ROM.
; ----------------------------------------------------------------------
carga_los_graficos_de_la_fase:		; Mete los bancos 4, 5 y 6, descomprime lo que le toca a la fase y devuelve el reparto de siempre
	call carga_la_fuente_de_la_fase		;4216
	call L_4057		;4219   ; DISCO: 27 bytes distintos del cartucho, con bytes de mas o de menos (tras carga_los_graficos_de_la_fase)
	call carga_los_caracteres_de_la_fase		;421c
	ld hl,01800h		;421f   ; El bloque de 0xA6BB a la VRAM 0x1800: los patrones de sprite
	ld de,0a6bbh		;4222
	call descomprime		;4225
	ld a,(0c061h)		;4228   ; La fase por seis: dos grupos de tres bytes en la tabla de 0x425E
	add a,a			;422b
	ld b,a			;422c
	add a,a			;422d
	add a,b			;422e
	ld hl,0425eh		;422f
	call suma_a_a_hl		;4232
	ld b,002h		;4235   ; Dos bloques por fase
descomprime_los_dos_bloques:		; Por cada grupo: el origen en DE y, en C, el caracter donde empieza; la VRAM sale de C por ocho mas 0x1800
	push bc			;4237
	ld e,(hl)			;4238
	inc hl			;4239
	ld d,(hl)			;423a
	inc hl			;423b
	ld c,(hl)			;423c   ; El tercer byte es el caracter donde empieza
	inc hl			;423d
	push hl			;423e
	ld l,c			;423f   ; Por ocho: cada caracter son ocho bytes
	ld h,000h		;4240
	add hl,hl			;4242
	add hl,hl			;4243
	add hl,hl			;4244
	ld bc,01800h		;4245   ; Y desde la VRAM 0x1800
	add hl,bc			;4248
	call descomprime		;4249
	pop hl			;424c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop bc			;424d
	djnz descomprime_los_dos_bloques		;424e
	ld a,(0c061h)		;4250
	cp 005h		;4253   ; La fase 5 lleva ademas el bloque de 0xAFCB en la VRAM 0x1D00
	jr nz,L_4260		;4255
	ld hl,01d00h		;4257
	ld de,0afcbh		;425a   ; DISCO: 129 bytes distintos del cartucho, con bytes de mas o de menos (tras descomprime_los_dos_bloques)
	call descomprime		;425d
L_4260:
	call L_4073		;4260
	ret			;4263

; ----------------------------------------------------------------------
; DATOS sin_rom_4264: 44 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x4264..0x4290  (44 bytes)
DATA_sin_rom_4264:
	defb 04bh,0aeh,0bch,08ch,0aah,0cch,04bh,0aeh,0bch,08ch,0aah,0cch,01eh,0ach,0dch,0cah	; 4264  K.....K.........
	defb 0aeh,0bch,0cah,0aeh,0bch,08ch,0aah,0cch,0cah,0aeh,0bch,038h,0b0h,0cch,0cah,0aeh	; 4274  ...........8....
	defb 0bch,08ch,0aah,0cch,027h,0adh,0dch,04bh,0aeh,0bch,04bh,0aeh	; 4284  ....'..K..K.

; ----------------------------------------------------------------------
; DATOS sin_rom_4290: 29 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun) y que ninguna instruccion nombra: siguen a los de
;   0x4264, con grupos de seis bytes que se repiten (3E AF E0 AC 42 FF)
;   0x4290..0x42ad  (29 bytes)
DATA_sin_rom_4290:
	defb 0bch,08ch,0aah,0cch,03eh,0afh,0e0h,0ach,042h,0ffh,03eh,0afh,0e0h,0ach,042h,0ffh	; 4290  ....>...B.>...B.
	defb 03eh,0afh,0e0h,0ach,042h,0ffh,03eh,0afh,0e0h,0ach,042h,0ffh,000h	; 42a0  >...B.>...B..

; ======================================================================
; CODIGO 0x42ad..0x4438  (395 bytes)
; ======================================================================


carga_los_caracteres_de_la_fase:		; Las fichas de 0xB32D y las que le tocan a la fase, y ademas las dos tandas de espejos
	ld ix,0b32dh		;42ad   ; Las fichas de 0xB32D: las que llevan todas las fases
	call carga_fichas		;42b1
	ld a,(0c061h)		;42b4
	ld hl,0b2e3h		;42b7   ; Y la tabla de 0xB2E3, indexada por la fase
	call dame_palabra		;42ba
	push de			;42bd
	pop ix		;42be
	call carga_fichas		;42c0
	xor a			;42c3
	ld (0c100h),a		;42c4   ; 0xC100 a cero: la tanda que se voltea por bits
	ld hl,0b2fbh		;42c7
	call recorre_las_fichas		;42ca
	ld hl,0c100h		;42cd
	inc (hl)			;42d0   ; Y a uno: la que se voltea por bytes
	ld hl,0b313h		;42d1
	call recorre_las_fichas		;42d4
	ret			;42d7
recorre_las_fichas:		; Saca de la tabla de HL la lista que le toca a la fase y la recorre
	ld a,(0c061h)		;42d8
	call dame_palabra		;42db
	push de			;42de
	pop ix		;42df
monta_un_espejo:		; Por cada ficha de cuatro bytes: la desdobla, le da la vuelta y la sube a los tercios que digan sus bits
	ld a,(ix+000h)		;42e1   ; El primer byte a cero acaba la lista
	and a			;42e4
	ret z			;42e5
	ld l,(ix+003h)		;42e6   ; El cuarto byte es el caracter; por ocho, los bytes que ocupa
	ld h,000h		;42e9
	add hl,hl			;42eb
	add hl,hl			;42ec
	add hl,hl			;42ed
	ld (0c101h),hl		;42ee   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call baja_el_caracter_a_la_ram		;42f1
	ld a,(0c100h)		;42f4   ; 0xC100 dice de que espejo se trata
	and a			;42f7
	push af			;42f8
	call z,voltea_los_bits		;42f9   ; A cero, el espejo por bits: horizontal
	pop af			;42fc
	call nz,voltea_los_bytes		;42fd   ; Y a uno, el de bytes: vertical
	call sube_el_espejo		;4300
	ld de,00004h		;4303   ; Cuatro bytes por ficha
	add ix,de		;4306
	jr monta_un_espejo		;4308
carga_fichas:		; Recorre fichas de seis bytes y le pasa a 0x48ED los patrones y los colores de cada una.
	ld a,(ix+000h)		;430a
	and a			;430d
	ret z			;430e
	rra			;430f   ; Bit 0: el tercer tercio, en la VRAM 0x1000
	ld de,01000h		;4310
	call c,descomprime_patrones_y_colores		;4313
	bit 1,(ix+000h)		;4316   ; Bit 1: el de en medio, en la 0x0800
	ld de,00800h		;431a
	call nz,descomprime_patrones_y_colores		;431d
	bit 2,(ix+000h)		;4320   ; Y bit 2: el primero, en la 0x0000
	ld de,00000h		;4324
	call nz,descomprime_patrones_y_colores		;4327
	ld de,00006h		;432a   ; Seis bytes por ficha
	add ix,de		;432d
	jr carga_fichas		;432f
descomprime_patrones_y_colores:		; El caracter por ocho mas el tercio: los patrones van 0x2000 mas arriba y los colores a pelo
	ld l,(ix+003h)		;4331   ; El caracter por ocho, mas el tercio que toque
	ld h,000h		;4334
	add hl,hl			;4336
	add hl,hl			;4337
	add hl,hl			;4338
	add hl,de			;4339
	push hl			;433a
	ld de,02000h		;433b   ; Los patrones viven 0x2000 por encima de los colores
	add hl,de			;433e
	ld e,(ix+001h)		;433f   ; El puntero de los patrones, en la ficha
	ld d,(ix+002h)		;4342
	push ix		;4345
	call descomprime		;4347
	pop ix		;434a
	pop hl			;434c
	ld de,00000h		;434d
	add hl,de			;4350
	ld e,(ix+004h)		;4351   ; Y el de los colores, tres bytes mas alla
	ld d,(ix+005h)		;4354
	push ix		;4357
	call descomprime		;4359
	pop ix		;435c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;435e
voltea_los_bytes:		; Espejo VERTICAL: cambia el orden de los ocho bytes del caracter, en los dos buffers de 0xC300 y 0xC700
	ld hl,0c300h		;435f   ; El buffer de patrones...
	ld de,0c307h		;4362
	call L_436E		;4365
	ld hl,0c700h		;4368   ; ...y el de colores
	ld de,0c707h		;436b
L_436E:
	exx			;436e
	ld b,(ix+003h)		;436f   ; Tantos caracteres como diga la ficha
L_4372:
	exx			;4372
	ld b,004h		;4373   ; Cuatro cambios: los ocho bytes al reves
cambia_ocho_bytes:		; Los ocho bytes del caracter, cambiados de dos en dos hacia dentro: eso es el espejo vertical
	ld c,(hl)			;4375   ; Uno sube y el otro baja
	ld a,(de)			;4376
	ld (hl),a			;4377
	ld a,c			;4378
	ld (de),a			;4379
	inc hl			;437a
	dec de			;437b
	djnz cambia_ocho_bytes		;437c
	inc hl			;437e   ; Cuatro mas: el caracter siguiente
	inc hl			;437f
	inc hl			;4380
	inc hl			;4381
	ld a,00ch		;4382   ; 0x0C: el caracter siguiente, contando hacia atras
	call suma_a_a_de		;4384
	exx			;4387   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	djnz L_4372		;4388
	ret			;438a
voltea_los_bits:		; Espejo HORIZONTAL: le da la vuelta a los ocho bits de cada byte con `rr (hl)` y `adc a,a`
	ld hl,0c300h		;438b
	ld de,(0c101h)		;438e
L_4392:
	ld b,008h		;4392   ; Ocho bits por byte
L_4394:
	rr (hl)		;4394   ; Sale por abajo y entra por arriba: el byte al reves
	adc a,a			;4396
	djnz L_4394		;4397
	ld (hl),a			;4399
	inc hl			;439a
	dec de			;439b   ; Tantos bytes como diga 0xC101
	ld a,d			;439c
	or e			;439d
	jr nz,L_4392		;439e
	ret			;43a0
sube_el_espejo:		; Los bits 3, 4 y 5 del segundo byte dicen a que tercios sube el caracter volteado
	bit 3,(ix+002h)		;43a1   ; Bit 3: el tercer tercio
	ld de,01000h		;43a5
	call nz,sube_el_espejo_a_la_vram		;43a8
	bit 4,(ix+002h)		;43ab   ; Bit 4: el de en medio
	ld de,00800h		;43af
	call nz,sube_el_espejo_a_la_vram		;43b2
	bit 5,(ix+002h)		;43b5   ; Y bit 5: el primero
	ld de,00000h		;43b9
	ret z			;43bc
sube_el_espejo_a_la_vram:		; El caracter volteado vuelve a la VRAM: los patrones desde 0xC300 y los colores desde 0xC700
	push ix		;43bd
	ld l,(ix+001h)		;43bf   ; El segundo byte de la ficha es el caracter de destino
	ld h,000h		;43c2
	add hl,hl			;43c4   ; Por ocho, mas el tercio que traiga DE
	add hl,hl			;43c5
	add hl,hl			;43c6
	add hl,de			;43c7
	push hl			;43c8
	ld de,02000h		;43c9   ; Los patrones, 0x2000 por encima
	add hl,de			;43cc
	ld de,0c300h		;43cd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld bc,(0c101h)		;43d0   ; Y tantos bytes como diga 0xC101
	call vuelca_a_vram		;43d4
	pop hl			;43d7
	ld de,00000h		;43d8   ; Los colores van a pelo, sin el 0x2000
	add hl,de			;43db
	ld de,0c700h		;43dc
	ld bc,(0c101h)		;43df
	call vuelca_a_vram		;43e3
	pop ix		;43e6
	ret			;43e8
baja_el_caracter_a_la_ram:		; Se trae de la VRAM a 0xC300 y 0xC700 el caracter que hay que voltear: para hacer el espejo hay que leer lo que ya se subio
	ld bc,(0c101h)		;43e9
	ld l,(ix+000h)		;43ed   ; El primer byte de la ficha: el caracter de origen
	ld h,000h		;43f0
	add hl,hl			;43f2
	add hl,hl			;43f3
	add hl,hl			;43f4
	push hl			;43f5
	ld de,02000h		;43f6
	bit 2,(ix+002h)		;43f9   ; Bit 2: el primer tercio, en 0x2000
	jr nz,L_4409		;43fd
	ld d,028h		;43ff   ; Bit 1: el de en medio, en 0x2800
	bit 1,(ix+002h)		;4401
	jr nz,L_4409		;4405
	ld d,030h		;4407   ; Y si no, el tercero, en 0x3000
L_4409:
	add hl,de			;4409
	ld de,0c300h		;440a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push ix		;440d
	call 00059h		;440f   ; BIOS LDIRMV - Block transfers to memory from VRAM | LDIRMV: de la VRAM a la RAM, al reves que LDIRVM
	pop ix		;4412
	pop hl			;4414
	ld de,00000h		;4415
	bit 2,(ix+002h)		;4418   ; Los mismos tres tercios para los colores: 0x0000, 0x0800 y 0x1000
	jr nz,L_4428		;441c
	ld d,008h		;441e
	bit 1,(ix+002h)		;4420
	jr nz,L_4428		;4424
	ld d,010h		;4426
L_4428:
	add hl,de			;4428
	ld de,0c700h		;4429   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld bc,(0c101h)		;442c
	push ix		;4430
	call 00059h		;4432   ; BIOS LDIRMV - Block transfers to memory from VRAM
	pop ix		;4435
	ret			;4437

; ----------------------------------------------------------------------
; DATOS posiciones_de_fase: Filas de seis bytes que 0x41CA del cartucho copia
;   a 0xE101 con la base 0x4432, otra vez seis bytes por delante de donde
;   empieza el rango.
;   0x4438..0x4480  (72 bytes)
DATA_posiciones_de_fase:
	defb 080h,000h,0a0h,001h,09fh,001h	; 4438
	defb 080h,000h,0a0h,001h,0cfh,001h	; 443e
	defb 0ffh,0ffh,0ffh,0ffh,09fh,001h	; 4444
	defb 080h,000h,0a0h,001h,09fh,001h	; 444a
	defb 080h,000h,0e0h,001h,0dfh,001h	; 4450
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4456
	defb 080h,000h,080h,001h,07fh,001h	; 445c
	defb 040h,000h,0c0h,001h,081h,001h	; 4462
	defb 020h,000h,000h,001h,01fh,001h	; 4468
	defb 020h,000h,000h,001h,01fh,001h	; 446e
	defb 020h,000h,0c0h,000h,0dfh,000h	; 4474
	defb 020h,000h,080h,001h,09fh,001h	; 447a

; ======================================================================
; CODIGO 0x4480..0x46e6  (614 bytes)
; ======================================================================


L_4480:
	call L_4525		;4480   ; DISCO: 358 bytes distintos del cartucho, con bytes de mas o de menos (tras mira_la_tecla_de_pausa)
	ret c			;4483
un_cuadro_de_juego:		; La tira de llamadas que hace un cuadro entero: el desplazamiento, los enemigos, los disparos, los choques y el marcador
	ld a,(0c009h)		;4484   ; 0xC009 se copia a 0xC10D: el mando, tal como quedo
	ld (0c10dh),a		;4487
	call sube_los_sprites_rotando		;448a
	call reparte_por_la_fase		;448d
	ld a,(0c1d0h)		;4490   ; Con 0xC1D0 puesto hay explosion en marcha
	and a			;4493
	call nz,L_4BE1		;4494
	ld a,(0c1d1h)		;4497   ; Y con 0xC1D1 puesto, el cuadro se corta aqui
	and a			;449a
	ret nz			;449b
	call mira_el_blanco_del_tramo		;449c
	xor a			;449f
	ld (0c112h),a		;44a0   ; 0xC112 a cero
	call L_4061		;44a3
	call corre_el_mapa_una_columna		;44a6
	call L_4073		;44a9
	call corre_la_pieza_de_e9a0		;44ac
	call dibuja_la_pieza_de_e9a0		;44af
	call coloca_la_nave		;44b2
	call coge_la_mejora		;44b5
	call corre_las_opciones		;44b8
	call corre_los_nueve_disparos		;44bb
	call mira_si_se_dispara		;44be
	call sube_las_fichas_de_la_nave		;44c1
	call corre_los_doce_objetos		;44c4
	call suelta_los_enemigos_del_tramo		;44c7
	call cae_una_piedra		;44ca
	call corre_los_diez_de_e500		;44cd
	call suelta_lo_que_toque		;44d0
	call suelta_los_enemigos_con_columna		;44d3
	call corre_los_objetos_del_fondo		;44d6
	call corre_los_cuatro_de_e880		;44d9
	call suelta_los_del_fondo_con_columna		;44dc
	call corre_los_cuatro_de_e800		;44df
	call despacha_el_paso_del_jefe		;44e2
	call corre_la_tanda_de_enemigos		;44e5
	call corre_las_cinco_piezas		;44e8
	call mira_los_choques_con_el_jefe		;44eb
	call dibuja_los_disparos		;44ee
	call corre_los_cuatro_de_e800_y_ea80		;44f1
	call corre_los_de_e780_y_ea00		;44f4
	call apunta_las_casillas_de_las_cinco		;44f7
	call despacha_el_paso_del_jefe_2		;44fa
	call pinta_los_del_fondo_o_el_banco3		;44fd
	call dibuja_las_cinco		;4500
	call pinta_las_torretas		;4503
	call corre_la_nave		;4506
	call borra_los_disparos		;4509
	call apunta_las_casillas_de_todos		;450c
	call corre_los_sprites		;450f
	call parpadea_dos_caracteres		;4512
	call sube_la_pantalla		;4515
	call pinta_todo_lo_del_cuadro		;4518
	ld a,(0c003h)		;451b   ; Uno de cada ocho cuadros
	and 007h		;451e
	dec a			;4520
	ret nz			;4521
	jp pinta_los_marcadores		;4522   ; ...toca refrescar el marcador
L_4525:
	ld a,(0c002h)		;4525   ; jugando (bit 6 de 0xC002)
	and 040h		;4528   ; bit 6
	ret z			;452a   ; no: nada
	ld a,(0c1d0h)		;452b   ; 0xC1D0
	and a			;452e
	ret nz			;452f
	call tecla_de_pausa		;4530   ; la tecla de pausa (0x4564)
	jr nz,conmuta_pausa		;4533
	ld a,(0c047h)		;4535   ; en pausa (0xC047)
	and a			;4538
	jr nz,en_pausa		;4539   ; si: solo los sprites
	ret			;453b
conmuta_pausa:		; la pausa se conmuta (0xC047) y, al ponerla, el sonido 0xD3
	ld hl,0c047h		;453c   ; la pausa
	ld a,(hl)			;453f
	xor 001h		;4540   ; se conmuta
	ld (hl),a			;4542
	jr nz,L_454B		;4543
	ld a,0d3h		;4545   ; al ponerla, el 0xD3
	call mira_si_hay_sonido		;4547   ; pedido
	ret			;454a
L_454B:
	ld a,0d4h		;454b
	call mira_si_hay_sonido		;454d
en_pausa:		; en pausa solo los sprites de las opciones y de la nave
	ld a,(0c200h)		;4550   ; 0xC200
	add a,a			;4553
	jr c,L_455F		;4554
	call L_9A11		;4556   ; 0x9A11
	call anima_las_opciones		;4559
	call sube_las_fichas_de_la_nave		;455c
L_455F:
	call sube_los_sprites_rotando		;455f
	scf			;4562
	ret			;4563
tecla_de_pausa:		; la fila 6 del teclado; con 0x20 (F1) solo, lo recien pulsado en 0xC10C
	ld a,006h		;4564   ; fila 6
	call 00141h		;4566   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cpl			;4569   ; a 1 lo pulsado
	cp 020h		;456a   ; F1
	jr z,recien_pulsado		;456c
	xor a			;456e
recien_pulsado:		; 0xC10C = A; A = lo que esta pulsado y no lo estaba
	ld hl,0c10ch		;456f   ; lo de antes
	ld c,(hl)			;4572
	ld (hl),a			;4573
	xor c			;4574   ; lo que cambio...
	and (hl)			;4575   ; ...y esta pulsado
	ret			;4576
arranca_el_desplazamiento:		; Retrasa 0x20 el marcador de distancia y deja el puntero de pantalla en 0xCD00, con 0x20 pasos por dar
	xor a			;4577
	ld (0cc04h),a		;4578   ; 0xCC04 a cero
	ld hl,(0c063h)		;457b   ; 0x20 menos en la distancia recorrida
	ld de,00020h		;457e
	sbc hl,de		;4581
	ld (0c063h),hl		;4583
	ld hl,0cd00h		;4586   ; 0xCD00: por donde empieza a leer la pantalla
	ld (0cc00h),hl		;4589
	ld b,020h		;458c   ; Treinta y dos pasos
da_los_pasos_del_scroll:		; B pasos de desplazamiento; en cada uno mete los bancos 11 y 12 para leer el guion, y luego cuatro rutinas mas
	push bc			;458e
	call L_4061		;458f
	call lee_la_columna_nueva		;4592
	call L_4073		;4595
	call suelta_los_enemigos		;4598
	call suelta_los_del_fondo		;459b
	call adelanta_el_guion		;459e
	call adelanta_el_guion_de_los_1B		;45a1
	ld hl,(0cc00h)		;45a4   ; 0xCC00 avanza una casilla
	inc hl			;45a7
	ld (0cc00h),hl		;45a8
	ld hl,0cc04h		;45ab   ; 0xCC04, ocho puntos por paso
	ld a,(hl)			;45ae
	add a,008h		;45af
	ld (hl),a			;45b1
	ld hl,(0c063h)		;45b2   ; Y la distancia recorrida, una unidad
	inc hl			;45b5
	ld (0c063h),hl		;45b6
	pop bc			;45b9
	djnz da_los_pasos_del_scroll		;45ba
	ld hl,(0c063h)		;45bc   ; Al salir se devuelve el ultimo paso: el bucle se pasa por uno
	dec hl			;45bf
	ld (0c063h),hl		;45c0
	ret			;45c3
marca_que_no_toca:		; 0xC107 a uno: en este paso no entra columna nueva
	ld a,001h		;45c4
	ld (0c107h),a		;45c6
	ret			;45c9
corre_el_mapa_una_columna:		; Si toca desplazarse, sube la distancia y corre las veintidos filas de 0xCD00 una casilla a la izquierda
	xor a			;45ca
	ld (0c100h),a		;45cb
	ld (0c107h),a		;45ce
	ld de,(0c105h)		;45d1   ; 0xC105 es hasta donde llega el desplazamiento de la fase
	ld hl,(0c063h)		;45d5
	rst 20h			;45d8   ; DCOMPR: compara la distancia con el limite
	jr nc,marca_que_no_toca		;45d9
	ld a,(0c1c0h)		;45db   ; 0xC1C0 manda la velocidad: a uno, quieto
	dec a			;45de
	ret z			;45df
	dec a			;45e0   ; A dos, se corre en todos los pasos
	jr z,L_45EC		;45e1
	ld de,0c062h		;45e3   ; Y si no, un paso si y otro no, con el bit que va rotando en 0xC062
	ld a,(de)			;45e6
	rlca			;45e7
	ld (de),a			;45e8
	and 001h		;45e9
	ret z			;45eb
L_45EC:
	inc hl			;45ec   ; La distancia sube
	ld (0c063h),hl		;45ed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,001h		;45f0   ; 0xC100 a uno: en este paso si hay columna nueva
	ld (0c100h),a		;45f2
	ld hl,0cd01h		;45f5   ; De 0xCD01 a 0xCD00: todo el mapa, una casilla a la izquierda
	ld de,0cd00h		;45f8
	ld b,016h		;45fb   ; Veintidos filas
L_45FD:
	push bc			;45fd
	ld bc,0001fh		;45fe   ; Treinta y una casillas por fila
	ldir		;4601
	pop bc			;4603
	inc hl			;4604   ; Y la casilla que sobra al saltar de fila
	inc de			;4605
	djnz L_45FD		;4606
	ld hl,0cd1fh		;4608   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC00 apunta a la columna de la derecha, la que hay que rellenar
	ld (0cc00h),hl		;460b
lee_la_columna_nueva:		; Con la distancia dentro del tramo, saca del guion de la fase la pieza que toca y deja su direccion en 0xCC02
	ld hl,(0c063h)		;460e   ; La distancia recorrida...
	ld de,(0c103h)		;4611   ; ...contra el final del tramo
	rst 20h			;4615
	ccf			;4616
	jr c,pinta_la_columna_de_estrellas		;4617
	ld de,(0c101h)		;4619   ; Y contra donde empieza
	and a			;461d
	sbc hl,de		;461e
	jr c,pinta_la_columna_de_estrellas		;4620
	push hl			;4622
	ld hl,097deh		;4623   ; La tabla de guiones de 0x97DE, indexada por la fase
	ld a,(0c061h)		;4626   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call dame_palabra		;4629
	pop hl			;462c
	ld a,l			;462d
	srl h		;462e   ; La distancia entre dos: cada pieza son cuatro casillas de ancho
	rra			;4630
	and 0feh		;4631
	ld l,a			;4633
	ld c,l			;4634
	ld b,h			;4635
	add hl,hl			;4636   ; Por tres y sumada: por seis, que es lo que ocupa un renglon del guion
	add hl,bc			;4637
	add hl,de			;4638
	ld (0cc02h),hl		;4639   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC02 se queda con donde esta la pieza
	ld hl,(0cc00h)		;463c
	ld b,006h		;463f
mete_la_columna_nueva:		; Copia en la columna de la derecha del mapa las cuatro casillas que le tocan a la pieza, saltando de fila en fila
	push bc			;4641
	push hl			;4642
	ld hl,(0cc02h)		;4643   ; El guion va soltando numeros de pieza
	ld a,(hl)			;4646
	inc hl			;4647
	ld (0cc02h),hl		;4648
	ld l,a			;464b
	ld h,000h		;464c
	add hl,hl			;464e   ; Por dieciseis: cada pieza son cuatro por cuatro caracteres
	add hl,hl			;464f
	add hl,hl			;4650
	add hl,hl			;4651
	ld de,08ff0h		;4652   ; Las fases 5, 9, 10 y 12 usan el otro juego de piezas, el de 0x8FF0
	ld a,(0c061h)		;4655   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 005h		;4658
	jr z,L_466B		;465a
	cp 009h		;465c
	jr z,L_466B		;465e
	cp 00ah		;4660
	jr z,L_466B		;4662
	cp 00ch		;4664
	jr z,L_466B		;4666
	ld de,08000h		;4668
L_466B:
	add hl,de			;466b
	ex de,hl			;466c
	ld a,(0c063h)		;466d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los dos bits bajos de la distancia: cual de las cuatro columnas de la pieza toca
	and 003h		;4670
	call suma_a_a_de		;4672
	pop hl			;4675
	dec b			;4676
	ld bc,00020h		;4677   ; 0x20: de una fila del mapa a la de abajo
	jr z,media_pieza		;467a
	ld a,(de)			;467c
	ld (hl),a			;467d
	add hl,bc			;467e
	inc de			;467f   ; Y cuatro bytes: la misma columna, una fila mas abajo de la pieza
	inc de			;4680
	inc de			;4681
	inc de			;4682
	ld a,(de)			;4683
	ld (hl),a			;4684
	add hl,bc			;4685
	inc de			;4686
	inc de			;4687
	inc de			;4688
	inc de			;4689
media_pieza:		; Las otras dos casillas de la pieza, cuando la columna que entra es la segunda mitad
	ld a,(de)			;468a   ; El tercer byte de la pieza
	ld (hl),a			;468b
	add hl,bc			;468c   ; Cuatro bytes: la fila de abajo de la pieza
	inc de			;468d
	inc de			;468e
	inc de			;468f
	inc de			;4690
	ld a,(de)			;4691
	ld (hl),a			;4692
	add hl,bc			;4693   ; Y 0x20: la fila de abajo del mapa
	pop bc			;4694
	djnz mete_la_columna_nueva		;4695
	ret			;4697

; ----------------------------------------------------------------------
; LAS ESTRELLAS SALEN DEL REGISTRO R
; Cuando la fase no tiene guion que leer, la columna que entra es cielo: un
; solo caracter encendido en la fila que diga la tabla de 0x46EE, y el
; resto a cero. Cual de los dos dibujos de estrella se pone lo decide
; `ld a,r`, el registro de refresco del Z80, que va contando solo con cada
; instruccion. Es lo mas parecido a un azar que hay en el cartucho, y solo
; se usa para que las estrellas no parpadeen todas igual.
; ----------------------------------------------------------------------
pinta_la_columna_de_estrellas:		; Rellena de cero la columna que entra, menos una casilla: la estrella, en la fila que diga la tabla de 0x46EE
	ld a,(0c063h)		;4698   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los cinco bits bajos de la distancia indexan la tabla
	and 01fh		;469b
	ld hl,046eeh		;469d
	call suma_a_a_hl		;46a0
	ld c,(hl)			;46a3   ; C dice en que fila cae la estrella
	ld b,016h		;46a4   ; Veintidos filas
	ld de,00020h		;46a6
	ld hl,(0cc00h)		;46a9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_46AC:
	xor a			;46ac
	dec c			;46ad
	jr nz,L_46B6		;46ae
	ld a,r		;46b0   ; El registro R del Z80: lo unico que hace de azar aqui
	and 001h		;46b2
	add a,0f6h		;46b4   ; 0xF6 o 0xF7: los dos dibujos de estrella
L_46B6:
	ld (hl),a			;46b6
	add hl,de			;46b7
	djnz L_46AC		;46b8
	ret			;46ba
parpadea_dos_caracteres:		; Cada dos cuadros apaga o enciende los patrones de 0x27B0 y 0x27B8, en los tres tercios
	ld a,(0c003h)		;46bb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Dos bits del contador de cuadros: cuatro pasos
	and 006h		;46be
	ld hl,046e6h		;46c0   ; La tabla de mascaras de 0x46E6
	ld e,a			;46c3
	ld d,000h		;46c4
	add hl,de			;46c6
	ld c,(hl)			;46c7
	inc hl			;46c8
	ld b,(hl)			;46c9
	ld hl,027b0h		;46ca   ; El caracter de la VRAM 0x27B0...
	call L_46D4		;46cd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,b			;46d0
	ld hl,027b8h		;46d1   ; ...y el de la 0x27B8
L_46D4:
	ld a,(0c062h)		;46d4   ; 0xC062, el bit que va rotando
	and c			;46d7
	call 0004dh		;46d8   ; BIOS WRTVRM - Writes data in VRAM
	ld de,00800h		;46db   ; Los tres tercios, de 0x800 en 0x800
	add hl,de			;46de
	call 0004dh		;46df   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;46e2
	jp 0004dh		;46e3   ; BIOS WRTVRM - Writes data in VRAM

; ----------------------------------------------------------------------
; DATOS parpadeo: Cuatro palabras que 0x4760 del cartucho indexa con (0xE003
;   AND 6).
;   0x46e6..0x46ee  (8 bytes)
DATA_parpadeo:
	defw 000ffh,0ffffh	; 46e6
	defw 0ff00h,0ffffh	; 46ea

; ----------------------------------------------------------------------
; DATOS fila_de_la_estrella: Treinta y dos bytes que 0x473D del cartucho
;   indexa con (0xE063 AND 0x1F): en cual de las veintidos filas cae la
;   estrella de la columna que entra. Los valores van del 1 al 0x14, asi que
;   siempre cae dentro.
;   0x46ee..0x470e  (32 bytes)
DATA_fila_de_la_estrella:
	defb 002h,00fh,005h,013h,00ah,001h,00dh,006h,011h,008h,00bh,002h,010h,007h,00dh,005h,012h,00ch,002h,012h,009h,00eh,014h,011h,002h,005h,00dh,00ah,013h,006h,00fh,009h	; 46ee  ................................

; ======================================================================
; CODIGO 0x470e..0x488a  (380 bytes)
; ======================================================================


dame_palabra:		; DE = la palabra que hay en HL + 2*A. La llaman 36 sitios.
	add a,a			;470e   ; Por dos: la tabla es de palabras
	ld e,a			;470f
	ld d,000h		;4710
	add hl,de			;4712
	ld e,(hl)			;4713
	inc hl			;4714
	ld d,(hl)			;4715
	ret			;4716
corre_los_sprites:		; Cuatro pasadas: dos rutinas de los bancos 1 y 3, el segundo grupo de objetos y el motor de sprites
	call pinta_los_de_e800		;4717
	call escribe_el_laser		;471a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call monta_el_segundo_grupo		;471d
	jp L_4787		;4720
sube_los_sprites:		; Saca los 128 bytes de 0xCC80 por el puerto de datos del VDP con `outi`: 32 sprites de cuatro bytes, de una tacada.
	ld hl,0cc80h		;4723
	ld b,080h		;4726
L_4728:
	outi		;4728   ; `outi` con B=0x80: los 128 bytes de la tabla de atributos sin pasar por la BIOS.
	jp nz,L_4728		;472a
	ret			;472d
sube_los_sprites_rotando:		; Sube el buffer a la tabla de atributos empezando cada cuadro por otro sitio: asi el parpadeo se reparte
	ld hl,03b00h		;472e   ; La tabla de atributos de sprite, en la VRAM 0x3B00
	call pon_escritura_vram		;4731
	exx			;4734
	ld a,(0c200h)		;4735
	inc a			;4738
	jr z,sube_los_sprites		;4739
	ld hl,0c17fh		;473b
	ld a,(hl)			;473e
	add a,01ch		;473f   ; 0x1C mas cada cuadro, dando la vuelta en 0x7C
	and 07ch		;4741
	ld (hl),a			;4743
	ld e,a			;4744
	ld d,020h		;4745   ; Treinta y dos fichas de cuatro bytes
L_4747:
	ld a,e			;4747
	ld hl,0cc80h		;4748   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,l			;474b
	ld l,a			;474c
	ld b,004h		;474d
L_474F:
	outi		;474f   ; Los cuatro bytes de una ficha, por el puerto de datos
	jp nz,L_474F		;4751
	ld a,e			;4754
	add a,00ch		;4755   ; Y a la ficha 0x0C mas alla, dando la vuelta
	and 07ch		;4757
	ld e,a			;4759
	dec d			;475a
	jr nz,L_4747		;475b
	ret			;475d
sube_la_pantalla:		; Los 704 bytes del mapa de 0xCD00 a la tabla de nombres, con `outi` y sin pasar por la BIOS
	ld hl,03800h		;475e   ; La tabla de nombres, en la VRAM 0x3800
	call pon_escritura_vram		;4761
	exx			;4764   ; DISCO: 45 bytes distintos del cartucho, con bytes de mas o de menos (tras sube_la_pantalla)
	ld hl,0cd00h		;4765
	ld b,000h		;4768   ; B a cero: 256 bytes de una tacada
L_476A:
	outi		;476a
	jp nz,L_476A		;476c
L_476F:
	outi		;476f
	jp nz,L_476F		;4771
	ld b,0c0h		;4774   ; Y los ultimos 192: veintidos filas de treinta y dos
L_4776:
	outi		;4776
	jp nz,L_4776		;4778
	ret			;477b
monta_el_segundo_grupo:		; Los otros diez objetos, los de 0xC500, al buffer de 0xCCD8
	ld ix,0c500h		;477c   ; 0xC500: el segundo grupo de objetos
	ld de,0ccd8h		;4780
	ld b,00ah		;4783   ; Diez objetos
	jr recorre_los_objetos		;4785
L_4787:
	call L_4057		;4787
	ld ix,0c300h		;478a   ; 0xC300 es la tabla de objetos, y 0xCCA8 el buffer de atributos
	ld de,0cca8h		;478e
	ld b,00ch		;4791
recorre_los_objetos:		; Por cada ranura viva, pone su ficha de atributo; y si esta escondida, la saca de la pantalla
	push bc			;4793
	ld a,(ix+000h)		;4794   ; Con el primer byte a cero, la ranura esta vacia
	and a			;4797
	jr z,ranura_vacia		;4798   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 019h		;479a   ; Y el 0x19 tambien la da por vacia
	jr z,ranura_vacia		;479c
	ld a,(ix+00bh)		;479e   ; El byte 11 dice si el objeto esta escondido
	and a			;47a1
	push af			;47a2
	call z,pon_atributo		;47a3
	pop af			;47a6
	call nz,esconde_el_sprite		;47a7
objeto_siguiente:		; Pasa al objeto de al lado y, al acabar los doce, devuelve el reparto de siempre
	exx			;47aa
	ld de,00020h		;47ab   ; Treinta y dos bytes por objeto
	add ix,de		;47ae
	exx			;47b0
	pop bc			;47b1
	djnz recorre_los_objetos		;47b2   ; Los doce
	call L_4073		;47b4   ; DISCO: al gancho en vez de el cartucho
	ret			;47b7
ranura_vacia:		; 0xE0 en la Y: el VDP no dibuja nada por debajo de esa altura
	ld a,0e0h		;47b8   ; 0xE0 en la Y y las otras tres casillas sin tocar
	ld (de),a			;47ba
	inc e			;47bb
	inc e			;47bc
	inc e			;47bd
	inc e			;47be
	jr objeto_siguiente		;47bf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
pon_atributo:		; Copia al buffer la Y, la X, el numero de patron y el color del objeto (IX+4, IX+6, IX+0C, IX+0D).
	ld a,(ix+004h)		;47c1   ; El byte 4 del objeto es la Y...
	ld (de),a			;47c4
	inc e			;47c5
	ld a,(ix+006h)		;47c6   ; ...el 6 la X...
	ld (de),a			;47c9
	inc e			;47ca
	ld a,(ix+00ch)		;47cb   ; ...el 12 el numero de patron...
	ld (de),a			;47ce
	inc e			;47cf
	ld a,(ix+00dh)		;47d0   ; ...y el 13 el color
	ld (de),a			;47d3
	inc e			;47d4
	ret			;47d5
esconde_el_sprite:		; Mete 0xE0 en la Y, que es la altura con la que el VDP no lo dibuja, y descarta el objeto si se sale por abajo o por la derecha.
	ld a,0e0h		;47d6
	ld (de),a			;47d8
	inc e			;47d9
	inc e			;47da
	inc e			;47db
	inc e			;47dc
	ld a,(ix+004h)		;47dd   ; Por debajo de la Y 0xB8 y de la X 0xF8 se sigue; si no, no se dibuja de caracteres
	cp 0b8h		;47e0
	ret nc			;47e2
	ld a,(ix+006h)		;47e3
	cp 0f8h		;47e6
	ret nc			;47e8
	exx			;47e9
	ld l,(ix+01eh)		;47ea   ; Los bytes 30 y 31 dicen en que casilla de la pantalla cae
	ld h,(ix+01fh)		;47ed
	ld a,(ix+00bh)		;47f0   ; El byte 11: si vale uno son cuatro caracteres, y si no, dos
	dec a			;47f3
	jr nz,dos_caracteres		;47f4
	ex de,hl			;47f6
dos_por_dos:		; Coge de la tabla 0xB1D1 los cuatro caracteres del objeto y los escribe en la tabla de nombres en dos filas, separadas 0x1E.
	ld a,(ix+00ch)		;47f7   ; El numero de patron por cuatro: cuatro caracteres por dibujo
	add a,a			;47fa
	ld l,a			;47fb
	ld h,000h		;47fc
	add hl,hl			;47fe
	ld bc,0b1d1h		;47ff   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add hl,bc			;4802
	ldi		;4803   ; Los dos de arriba...
	ldi		;4805
	ld a,01eh		;4807   ; ...y 0x1E mas alla, los dos de abajo, que es la fila siguiente
	add a,e			;4809
	ld e,a			;480a
	jr nc,L_480E		;480b
	inc d			;480d
L_480E:
	ldi		;480e
	ldi		;4810
	exx			;4812
	ret			;4813
dos_caracteres:		; Los objetos que no son de cuatro caracteres se pintan con dos seguidos, y cual empieza lo dice el byte 11
	ld c,0a1h		;4814   ; Byte 11 a dos: los caracteres 0xA1 y 0xA2
	dec a			;4816
	jr z,L_4825		;4817
	ld c,0bfh		;4819   ; A tres: 0xBF y 0xC0
	dec a			;481b
	jr z,L_4825		;481c
	ld c,058h		;481e   ; A cuatro: 0x58 y 0x59
	dec a			;4820
	jr z,L_4825		;4821
	ld c,060h		;4823   ; Y si no, 0x60 y 0x61
L_4825:
	ld (hl),c			;4825   ; El segundo caracter va pegado al primero
	inc hl			;4826
	inc c			;4827
	ld (hl),c			;4828
	exx			;4829
	ret			;482a
borra_un_rectangulo:		; B casillas de ancho por C de alto, a cero, recortando lo que se salga por la derecha
	call recorta_por_la_derecha		;482b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,b			;482e
L_482F:
	push hl			;482f
	ld b,e			;4830
	xor a			;4831   ; Cero: la casilla vacia
L_4832:
	ld (hl),a			;4832
	inc hl			;4833
	djnz L_4832		;4834
	pop hl			;4836
	ld a,020h		;4837   ; 0x20: la fila de abajo
	call suma_a_a_hl		;4839
	dec c			;483c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr nz,L_482F		;483d
	ret			;483f
copia_un_rectangulo:		; Lo mismo pero copiando de DE: B de ancho por C de alto, saltando en el origen lo que se haya recortado
	push bc			;4840
	call recorta_por_la_derecha		;4841
	pop af			;4844
	sub b			;4845   ; Lo que se ha recortado, para saltarlo tambien en el origen
	exx			;4846
	ld c,a			;4847
	exx			;4848
L_4849:
	push hl			;4849
	push bc			;484a
copia_una_fila:		; B bytes de DE a HL: una fila del rectangulo
	ld a,(de)			;484b   ; Byte a byte
	ld (hl),a			;484c
	inc hl			;484d
	inc de			;484e
	djnz copia_una_fila		;484f
	pop bc			;4851
	pop hl			;4852
	ld a,020h		;4853   ; 0x20: la fila de abajo del mapa
	call suma_a_a_hl		;4855
	exx			;4858   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,c			;4859
	exx			;485a
	call suma_a_a_de		;485b
	dec c			;485e
	jr nz,L_4849		;485f
	ret			;4861
recorta_por_la_derecha:		; Si el rectangulo se sale de la fila, le quita a B las casillas que sobran
	call casilla_a_direccion_de_ram		;4862
	ld a,l			;4865
	and 01fh		;4866   ; En que columna cae
	add a,b			;4868
	sub 020h		;4869   ; Y cuanto se pasa de las treinta y dos
	ret c			;486b
	neg		;486c   ; B se queda con lo que cabe
	add a,b			;486e
	ld b,a			;486f
	ret			;4870
borra_la_pantalla:		; Llama a 0x56C6 y llena de ceros los 768 bytes de la tabla de nombres (VRAM 0x3800) con FILVRM.
	call quita_los_sprites_de_la_pantalla		;4871
	ld hl,03800h		;4874   ; Las 768 casillas de la tabla de nombres
	ld bc,00300h		;4877
	xor a			;487a
	jp 00056h		;487b   ; BIOS FILVRM - Fills VRAM with value
pon_escritura_vram:		; SETWRT y se guarda el puerto de datos del VDP en C'.
	ex af,af'			;487e
	call 00053h		;487f   ; BIOS SETWRT - Enables VDP to write
	exx			;4882
	ld a,(00007h)		;4883   ; 0x0007 guarda el puerto de datos del VDP de esta maquina
	ld c,a			;4886
	exx			;4887
	ex af,af'			;4888
	ret			;4889

; ----------------------------------------------------------------------
; DATOS lectura_de_vram_muerta: Diez bytes que son `call SETRD / exx / ld
;   a,(0x0006) / ld c,a / exx / ret`: la gemela de 0x487E para LEER de la
;   VRAM. Nadie la llama.
;   0x488a..0x4894  (10 bytes)
pon_lectura_vram:		; SETRD y se guarda el puerto de lectura en C'. Nadie la llama: es la gemela muerta de 0x487E.
	defb 0cdh,050h,000h,0d9h,03ah,006h,000h,04fh,0d9h,0c9h	; 488a  .P..:..O..

; ======================================================================
; CODIGO 0x4894..0x4a29  (405 bytes)
; ======================================================================


vuelca_a_vram:		; LDIRVM con DE y HL cambiados.
	ex de,hl			;4894
	jp 0005ch		;4895   ; BIOS LDIRVM - Block transfers to VRAM from memory
vuelca_tres_tercios:		; Tres LDIRVM seguidos, sumando 0x800 cada vez: los tres tercios de la pantalla.
	exx			;4898
	ld b,003h		;4899   ; Tres tercios
L_489B:
	exx			;489b   ; Un tercio cada vez
	push bc			;489c
	push de			;489d
	call vuelca_a_vram		;489e
	ld de,00800h		;48a1   ; 0x800: el tercio siguiente
	add hl,de			;48a4
	pop de			;48a5
	pop bc			;48a6
	exx			;48a7
	djnz L_489B		;48a8
	ret			;48aa
llena_tres_tercios:		; Tres FILVRM, uno por tercio.
	ld d,003h		;48ab   ; Tres tercios
L_48AD:
	push bc			;48ad   ; FILVRM...
	push de			;48ae
	call 00056h		;48af   ; BIOS FILVRM - Fills VRAM with value | de la BIOS
	ld de,00800h		;48b2   ; el tercio siguiente
	add hl,de			;48b5
	pop de			;48b6
	pop bc			;48b7
	dec d			;48b8   ; tres
	jr nz,L_48AD		;48b9
	ret			;48bb
descomprime_tres_tercios:		; Tres veces 0x48ED, uno por tercio.
	ld b,003h		;48bc   ; Tres tercios
tercio_siguiente:		; 0x800 mas: el tercio de abajo
	push bc			;48be   ; Un tercio cada vez
	push de			;48bf
	call descomprime		;48c0
	ld de,00800h		;48c3   ; 0x800: el tercio siguiente
	add hl,de			;48c6
	pop de			;48c7
	pop bc			;48c8
	djnz tercio_siguiente		;48c9
	ret			;48cb
escribe_caracteres:		; Lee del flujo la direccion de VRAM y va escribiendo caracteres con WRTVRM: 0xFE = viene otra direccion, 0xFF = fin. Es el hermano sencillo de 0x48ED, sin comprimir.
	ld c,0ffh		;48cc   ; C a 0xFF: el `and c` de abajo deja el caracter tal cual
L_48CE:
	ex de,hl			;48ce
	ld e,(hl)			;48cf   ; Los dos primeros bytes son la casilla de la VRAM
	inc hl			;48d0
	ld d,(hl)			;48d1
	ex de,hl			;48d2
	inc de			;48d3
L_48D4:
	ld a,(de)			;48d4
	inc de			;48d5
	ld b,a			;48d6
	inc b			;48d7   ; 0xFF acaba el rotulo
	ret z			;48d8
	inc b			;48d9   ; Y 0xFE lo sigue en otra casilla
	jr z,L_48CE		;48da
	and c			;48dc   ; Aqui es donde C decide entre escribir el caracter o un cero
	call 0004dh		;48dd   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;48e0
	jr L_48D4		;48e1
borra_caracteres:		; Lo mismo que 0x48CC pero con C=0, de modo que el `and c` deja todos los caracteres en cero: sirve para borrar el texto que 0x48CC escribio.
	ld c,000h		;48e3
	jr L_48CE		;48e5
descomprime_con_destino:		; Entra en el descompresor leyendo antes la direccion de VRAM del propio flujo.
	ex de,hl			;48e7   ; Los dos primeros bytes del flujo son la VRAM de destino
	ld e,(hl)			;48e8
	inc hl			;48e9
	ld d,(hl)			;48ea
	ex de,hl			;48eb
	inc de			;48ec
descomprime:		; El descompresor de graficos. Ver tools/rle.py.
	call pon_escritura_vram		;48ed   ; HL trae la direccion de VRAM y DE el flujo comprimido.
L_48F0:
	ld a,(de)			;48f0   ; Byte de mando.
	and a			;48f1
	ret z			;48f2   ; El 0x00 acaba el bloque.
	inc de			;48f3
	ld b,a			;48f4
	and 07fh		;48f5   ; Se separa el bit 7, que es el que dice si viene literal o repeticion.
	cp b			;48f7
	jr z,L_4908		;48f8   ; Bit 7 a cero: repetir el byte siguiente.
	and a			;48fa
	jr z,descomprime_con_destino		;48fb   ; El mando 0x80 (bit 7 y nada mas) cambia la direccion de VRAM.
	ld b,a			;48fd
L_48FE:
	ld a,(de)			;48fe   ; Copia literal: B bytes tal cual, sacandolos por el puerto del VDP.
	inc de			;48ff
	exx			;4900
	out (c),a		;4901
	exx			;4903
	djnz L_48FE		;4904
	jr L_48F0		;4906
L_4908:
	ld a,(de)			;4908   ; Repeticion: el mismo byte B veces.
	inc de			;4909
L_490A:
	exx			;490a
	out (c),a		;490b
	exx			;490d
	djnz L_490A		;490e
	jr L_48F0		;4910
mira_si_hay_sonido:		; Comprueba el bit 6 de 0xC002 antes de caer en el disparador de sonidos.
	di			;4912   ; sin interrupciones
	push hl			;4913
	push de			;4914   ; DISCO: 278 bytes distintos del cartucho, con bytes de mas o de menos (tras mira_si_hay_sonido)
	push bc			;4915
	push ix		;4916
	push iy		;4918
	push af			;491a
	ld a,080h		;491b   ; 0x80 en el registro del banco 3: los registros del SCC+ en 0xB800
	ld (0b000h),a		;491d
	ld bc,(0d1f2h)		;4920   ; los bancos de 0xD1F2
	ld (0d1f3h),a		;4924   ; apuntado
	pop af			;4927
	push af			;4928
	push bc			;4929
	call L_493F		;492a   ; la peticion
	di			;492d
	pop af			;492e
	ld (0b000h),a		;492f
	ld (0d1f3h),a		;4932
	pop af			;4935
	pop iy		;4936
	pop ix		;4938
	pop bc			;493a
	pop de			;493b
	pop hl			;493c
	ei			;493d
	ret			;493e
L_493F:
	ld c,a			;493f
	cp 0d0h		;4940
	jp z,L_4A65		;4942
	cp 0d1h		;4945
	jp z,L_4A6C		;4947
	cp 0d2h		;494a
	jp z,L_4A77		;494c
	cp 0d3h		;494f
	jp z,quita_pausa		;4951
	cp 0d4h		;4954
	call z,pausa		;4956
	and 07fh		;4959
	ld c,a			;495b
	ld hl,0d481h		;495c   ; 0xD481: la musica
	ld (hl),c			;495f   ; el sonido que arranca
	ld hl,05186h		;4960   ; la tabla de las musicas
	ld a,c			;4963   ; 2 bytes por musica
	add a,c			;4964
	ld e,a			;4965
	ld d,000h		;4966
	add hl,de			;4968
	ld e,(hl)			;4969   ; la direccion de su cabecera
	inc hl			;496a
	ld d,(hl)			;496b
	ex de,hl			;496c   ; HL = la cabecera
	ld de,0d482h		;496d   ; a 0xD482
	ld bc,00012h		;4970   ; 18 bytes: los canales, la prioridad y 8 direcciones
	ldir		;4973
	ld ix,0d484h		;4975   ; IX = la primera direccion
	ld hl,0d482h		;4979   ; bit 7: el canal 0x3000
	bit 7,(hl)		;497c   ; bit 7: el canal 1 (0x3000)
	jr z,L_498C		;497e
	inc hl			;4980   ; la prioridad
	ld a,(hl)			;4981
	ld hl,0d201h		;4982   ; el canal
	call pon_canal		;4985   ; lo pone en marcha
	inc ix		;4988   ; la direccion siguiente
	inc ix		;498a
L_498C:
	ld hl,0d482h		;498c   ; bit 6: el canal 0x2800
	bit 6,(hl)		;498f   ; bit 6: el canal 2 (0x2800)
	jr z,L_499F		;4991
	inc hl			;4993
	ld a,(hl)			;4994
	ld hl,0d241h		;4995
	call pon_canal		;4998   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4A29
	inc ix		;499b
	inc ix		;499d
L_499F:
	ld hl,0d482h		;499f   ; bit 5: el canal 0x2000
	bit 5,(hl)		;49a2
	jr z,L_49B2		;49a4
	inc hl			;49a6
	ld a,(hl)			;49a7
	ld hl,0d281h		;49a8
	call pon_canal		;49ab   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4A29
	inc ix		;49ae
	inc ix		;49b0
L_49B2:
	ld hl,0d482h		;49b2   ; bit 4: el canal 0xD2C0
	bit 4,(hl)		;49b5   ; bit 4: el canal 4 (0xD2C0)
	jr z,L_49C5		;49b7
	inc hl			;49b9
	ld a,(hl)			;49ba
	ld hl,0d2c1h		;49bb
	call pon_canal		;49be   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4A29
	inc ix		;49c1
	inc ix		;49c3
L_49C5:
	ld hl,0d482h		;49c5
	bit 3,(hl)		;49c8
	jr z,L_49D8		;49ca
	inc hl			;49cc
	ld a,(hl)			;49cd
	ld hl,0d301h		;49ce
	call pon_canal		;49d1   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4A29
	inc ix		;49d4
	inc ix		;49d6
L_49D8:
	ld hl,0d482h		;49d8
	bit 2,(hl)		;49db
	jr z,L_49EB		;49dd
	inc hl			;49df
	ld a,(hl)			;49e0
	ld hl,0d341h		;49e1
	call pon_canal		;49e4   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4A29
	inc ix		;49e7
	inc ix		;49e9
L_49EB:
	ld hl,0d482h		;49eb
	bit 1,(hl)		;49ee
	jr z,L_49FE		;49f0
	inc hl			;49f2
	ld a,(hl)			;49f3
	ld hl,0d381h		;49f4
	call pon_canal		;49f7   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4A29
	inc ix		;49fa
	inc ix		;49fc
L_49FE:
	ld hl,0d482h		;49fe   ; el canal 8 (bit 0 de las marcas de la cabecera)
	bit 0,(hl)		;4a01
	ret z			;4a03
	inc hl			;4a04
	ld a,(hl)			;4a05
	ld hl,0d3c1h		;4a06   ; el canal 0xD3C1
pon_canal:		; el canal HL (+1) con la prioridad A: si la que tiene es mayor, nada; si no, la musica, la prioridad, la direccion (IX) y el resto como en 0x4A29
	ld b,(hl)			;4a09   ; la prioridad de ahora
	cp b			;4a0a   ; la nueva es menor...
	ret c			;4a0b   ; ...nada
	ex de,hl			;4a0c   ; DE = el canal + 1
	ld (de),a			;4a0d   ; +1: la prioridad
	dec de			;4a0e   ; el byte de antes...
	ld hl,0d481h		;4a0f   ; la musica...
	ld a,(hl)			;4a12   ; ...el numero de sonido
	ld (de),a			;4a13   ; ...+0
	inc de			;4a14   ; el canal + 2
	inc de			;4a15
	ld a,(ix+000h)		;4a16   ; +2 y +3: la direccion de sus notas
	ld (de),a			;4a19
	inc de			;4a1a
	ld a,(ix+001h)		;4a1b   ; alto
	ld (de),a			;4a1e
	inc de			;4a1f
	ld hl,04a29h		;4a20   ; el resto del canal...
	ld bc,0003ch		;4a23   ; ...60 bytes
	ldir		;4a26
	ret			;4a28

; ----------------------------------------------------------------------
; DATOS plantilla: los 60 bytes que pon_canal (0x4A20) copia a cada canal
;   nuevo: un 1 y ceros (como la del motor de la RAM, 0x40D6)
;   0x4a29..0x4a65  (60 bytes)
DATA_plantilla:
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4a29  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4a39  ................	DISCO: datos distintos del cartucho (datos alfabeto) (desde 0x4A45, 24 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4a49  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4a59  ............

; ======================================================================
; CODIGO 0x4a65..0x4beb  (390 bytes)
; ======================================================================


L_4A65:
	ld hl,0d480h		;4a65   ; DISCO: 371 bytes distintos del cartucho, con bytes de mas o de menos (tras maquina_de_estados)
	res 0,(hl)		;4a68
	jr L_4A86		;4a6a
L_4A6C:
	ld hl,0d494h		;4a6c
	ld (hl),043h		;4a6f
	inc hl			;4a71
	ld (hl),007h		;4a72
	jp pon_bit_0		;4a74
L_4A77:
	ld hl,0d494h		;4a77
	ld (hl),043h		;4a7a
	inc hl			;4a7c
	ld (hl),007h		;4a7d
pon_bit_0:		; bit 0 de 0xD480 puesto, bit 4 a cero
	ld hl,0d480h		;4a7f   ; 0xD480
	set 0,(hl)		;4a82   ; bit 0
	res 4,(hl)		;4a84   ; bit 4 fuera
L_4A86:
	ld hl,0d496h		;4a86   ; 0xD496
	xor a			;4a89   ; cero
	ld (hl),a			;4a8a
	inc hl			;4a8b
	ld (hl),a			;4a8c
	ret			;4a8d   ; vuelta
quita_pausa:		; 0xD3: el canal 0xD2C0 otra vez desde la copia de 0xD400 (quita el bit 1 de 0xD480; el bit 3 vuelve a ser el 0), los volumenes de los canales del PSG y los canales del SCC+ (0xB8AF) como estaban
	ld hl,0d480h		;4a8e   ; 0xD480
	bit 1,(hl)		;4a91   ; bit 1: en pausa
	ld b,000h		;4a93   ; B = 0 si lo estaba...
	jr nz,quita_pausa_b		;4a95
	ld b,001h		;4a97   ; ...1 si no
quita_pausa_b:		; los bits de 0xD480
	res 1,(hl)		;4a99   ; bit 1 fuera
	bit 3,(hl)		;4a9b   ; el bit 3 (el 0 guardado)...
	jr z,devuelve_canal		;4a9d   ; no
	res 3,(hl)		;4a9f   ; ...fuera...
	set 0,(hl)		;4aa1   ; ...y otra vez el bit 0
devuelve_canal:		; el canal 0xD2C0 desde 0xD400 (64 bytes) y los bits bajos guardados de los volumenes del PSG
	ld hl,0d400h		;4aa3   ; de la copia...
	ld de,0d2c0h		;4aa6   ; ...al canal 0xD2C0
	call L_4B86		;4aa9   ; 64 bytes
	ld a,(0d440h)		;4aac
	ld iy,(0f341h)		;4aaf
	ld ix,L_4BBA		;4ab3
	call 0d67dh		;4ab7
	ld a,(0d20dh)		;4aba
	ld e,a			;4abd
	ld a,(0d4bah)		;4abe   ; ...con los 4 bits bajos de 0xD4BA
	and 00fh		;4ac1
	or e			;4ac3
	ld (0d20dh),a		;4ac4   ; de vuelta
	ld a,(0d24dh)		;4ac7   ; el del canal 0x2800 (PSG B)...
	ld e,a			;4aca
	ld a,(0d4bah)		;4acb   ; ...con los 4 altos de 0xD4BA
	and 0f0h		;4ace
	rrca			;4ad0
	rrca			;4ad1
	rrca			;4ad2
	rrca			;4ad3
	or e			;4ad4
	ld (0d24dh),a		;4ad5   ; de vuelta
	ld a,(0d28dh)		;4ad8   ; el del canal 0x2000 (PSG C)...
	ld e,a			;4adb
	ld a,(0d4bbh)		;4adc   ; ...con 0xD4BB
	and 00fh		;4adf
	or e			;4ae1
	ld (0d28dh),a		;4ae2   ; de vuelta
	ld a,(0d4b1h)		;4ae5
	ld (0b8afh),a		;4ae8
	ld a,0ffh		;4aeb
	ld hl,0d4a0h		;4aed
	ld (hl),a			;4af0
	inc hl			;4af1
	ld (hl),a			;4af2
	ld iy,(0f341h)		;4af3
	ld ix,0632eh		;4af7
	call 0d67dh		;4afb
	ret			;4afe
pausa:		; 0xD4 (la pide 0x4956): el canal 0xD2C0 copiado a 0xD400, los volumenes del PSG apartados y el SCC+ callado (sin el canal 0 y los 4 volumenes a cero); vuelve con C = 0x15 si ya estaba en pausa
	ld hl,0d480h		;4aff   ; 0xD480
	bit 1,(hl)		;4b02   ; bit 1: ya en pausa
	ld b,000h		;4b04   ; B = 0 si no...
	jr z,pausa_b		;4b06
	ld b,001h		;4b08   ; ...1 si ya
pausa_b:
	set 1,(hl)		;4b0a   ; bit 1: en pausa
	bit 0,(hl)		;4b0c   ; el bit 0...
	jr z,guarda_canal		;4b0e   ; no
	res 0,(hl)		;4b10   ; ...pasa al bit 3
	set 3,(hl)		;4b12
guarda_canal:
	ld hl,0d2c0h		;4b14   ; el canal 0xD2C0...
	ld de,0d400h		;4b17   ; ...a la copia de 0xD400
	call L_4B86		;4b1a   ; 64 bytes
	ld a,(0d20dh)		;4b1d
	ld d,a			;4b20
	and 00fh		;4b21   ; sus 4 bits bajos a 0xD4BA
	ld (0d4bah),a		;4b23
	ld a,d			;4b26
	and 0f0h		;4b27   ; y los altos se quedan
	ld (0d20dh),a		;4b29
	ld a,(0d24dh)		;4b2c   ; el del canal 0x2800...
	ld d,a			;4b2f
	and 00fh		;4b30   ; sus 4 bajos...
	rlca			;4b32   ; ...arriba
	rlca			;4b33
	rlca			;4b34
	rlca			;4b35
	ld e,a			;4b36
	ld a,(0d4bah)		;4b37   ; en 0xD4BA
	and e			;4b3a
	ld (0d4bah),a		;4b3b
	ld a,d			;4b3e
	and 0f0h		;4b3f
	ld (0d24dh),a		;4b41   ; los altos se quedan
	ld a,(0d28dh)		;4b44   ; el del canal 0x2000...
	ld d,a			;4b47
	and 00fh		;4b48   ; sus 4 bajos a 0xD4BB
	ld (0d4bbh),a		;4b4a
	ld a,d			;4b4d
	and 0f0h		;4b4e
	ld (0d28dh),a		;4b50   ; los altos se quedan
	ld a,(0d20ch)		;4b53
	res 4,a		;4b56
	ld (0d20ch),a		;4b58
	ld a,(0d24ch)		;4b5b   ; el del 0x2800
	res 4,a		;4b5e
	ld (0d24ch),a		;4b60
	ld a,(0d28ch)		;4b63   ; el del 0x2000
	res 4,a		;4b66
	ld (0d28ch),a		;4b68
	ld a,(0d4b1h)		;4b6b   ; los canales...
	and 0feh		;4b6e   ; ...sin el 0
	ld (0b8afh),a		;4b70   ; a 0xB8AF
	xor a			;4b73   ; los volumenes de los canales 1-4 del SCC+...
	ld (0b8abh),a		;4b74
	ld (0b8ach),a		;4b77   ; ...a cero
	ld (0b8adh),a		;4b7a
	ld (0b8aeh),a		;4b7d
	ld a,b			;4b80
	or a			;4b81
	ret nz			;4b82
	ld a,0ceh		;4b83
	ret			;4b85
L_4B86:
	ld bc,00040h		;4b86
	ldir		;4b89
	ret			;4b8b
arranca_sonido:		; pide el 0xCD, las marcas de los registros del SCC (0xD4A0, 0xD4A1) a 0xFF, los 16 de 0xD4A3 a 1 y los escribe en el SCC por el motor de la RAM (0x632E, por CALSLT)
	ld a,0cdh		;4b8c   ; 0xCD
	call L_493F		;4b8e   ; pedido
	ld a,0ffh		;4b91   ; 0xFF...
	ld hl,0d4a0h		;4b93
	ld (hl),a			;4b96
	inc hl			;4b97
	ld (hl),a			;4b98
	inc hl			;4b99
	ld de,0d4a3h		;4b9a
	ld (hl),001h		;4b9d   ; ...a 1
	ld bc,0000fh		;4b9f
	ldir		;4ba2
	ld iy,(0f341h)		;4ba4
	ld ix,0632eh		;4ba8   ; escribe_marcados, en la RAM
	call 0d67dh		;4bac   ; por CALSLT (0xD67D)
	ld a,0bfh		;4baf
	ld (0d498h),a		;4bb1
	ld e,a			;4bb4
	ld a,007h		;4bb5
	jp 00093h		;4bb7   ; BIOS WRTPSG - Writes data to PSG-register
L_4BBA:
	call L_4057		;4bba
	ld ix,0b889h		;4bbd   ; Las fichas de 0xB889
	call carga_fichas		;4bc1
	ld a,001h		;4bc4
	ld (0c100h),a		;4bc6   ; 0xC100 a uno: el espejo por bytes
	ld ix,0b896h		;4bc9   ; Y el espejo de 0xB896
	call monta_un_espejo		;4bcd
	call L_4073		;4bd0
	ld hl,0c300h		;4bd3   ; Y los 0x800 bytes de objetos, a cero
	ld de,0c301h		;4bd6
	ld bc,007ffh		;4bd9   ; 0x800 bytes
	ld (hl),000h		;4bdc
	ldir		;4bde
	ret			;4be0
L_4BE1:
	ld hl,(0c1d0h)		;4be1   ; DISCO: 141 bytes distintos del cartucho, con bytes de mas o de menos (tras despacha_el_final_de_la_nave) | 0xC1D0 el paso y 0xC1D1 el submodo
	ld a,l			;4be4
	and a			;4be5
	ret z			;4be6   ; Con el paso a cero no hay explosion
	ld a,h			;4be7
	call despachador		;4be8

; ----------------------------------------------------------------------
; DATOS sin_rom_4BEB: 22 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x4beb..0x4c01  (22 bytes)
DATA_sin_rom_4BEB:
	defb 001h,04ch,022h,04ch,078h,04ch,09ah,04ch,0f0h,04ch,02eh,04dh,043h,04dh,07ah,04dh	; 4beb  .L"LxL.L.L.MCMzM
	defb 087h,04dh,093h,04dh,0ach,04dh	; 4bfb

; ======================================================================
; CODIGO 0x4c01..0x4d29  (296 bytes)
; ======================================================================


explosion_paso_0:		; Sube 0x40 el contador de 0xC1D3 y, pasada la Y 0xF0, borra la pantalla y apaga los sprites
	ld hl,(0c1d3h)		;4c01
	ld de,00040h		;4c04   ; 0x40 mas cada cuadro
	add hl,de			;4c07
	ld (0c1d3h),hl		;4c08
	ld hl,00800h		;4c0b   ; 0x0800 en 0xC008
	ld (0c008h),hl		;4c0e
	ld a,(0c206h)		;4c11   ; Y hasta que 0xC206 no pase de 0xF0, no se borra nada
	cp 0f0h		;4c14
	ret c			;4c16
	call borra_la_pantalla		;4c17
	call apaga_los_sprites		;4c1a
sube_el_submodo:		; 0xC1D1 + 1: el paso siguiente de la explosion
	ld hl,0c1d1h		;4c1d
	inc (hl)			;4c20
	ret			;4c21
explosion_paso_1:		; Espera a que calle el canal, carga desde el banco 10 los graficos del final, apaga los sprites y pone el dibujo de 4x4
	ld a,(0d200h)		;4c22   ; Hasta que el canal de 0xD200 no calle, no se sigue
	and a			;4c25
	ret nz			;4c26
	call carga_banco_5_2f0		;4c27
	call carga_el_marcador		;4c2a
	call pon_banco_5		;4c2d
	ld hl,02418h		;4c30   ; Tres tercios de patrones en la VRAM 0x2418...
	ld de,0a000h		;4c33
	call descomprime_tres_tercios		;4c36
	ld hl,00418h		;4c39   ; ...y tres de colores en la 0x0418
	ld de,0a319h		;4c3c
	call descomprime_tres_tercios		;4c3f
	ld hl,01800h		;4c42   ; Y los patrones de sprite, en la 0x1800
	ld de,0a5a8h		;4c45
	call descomprime		;4c48
	call L_4073		;4c4b
	call apaga_los_sprites		;4c4e
	ld de,050e0h		;4c51   ; El dibujo de cuatro por cuatro de 0x50E0
	call escribe_caracteres		;4c54
	xor a			;4c57
	ld (0c1d2h),a		;4c58
	ld hl,000c0h		;4c5b
	ld (0c1d5h),hl		;4c5e
	ld a,003h		;4c61
	ld (0c1d7h),a		;4c63
	ld a,038h		;4c66   ; El sonido 0x38
	call mira_si_hay_sonido		;4c68
	jr sube_el_submodo		;4c6b
apaga_los_sprites:		; Deja los 128 bytes de 0xCC80 a 0xE0, que es la Y con la que un sprite no se ve.
	ld hl,0cc80h		;4c6d
	ld b,080h		;4c70   ; Los 128 bytes de la tabla de atributos
L_4C72:
	ld (hl),0e0h		;4c72
	inc hl			;4c74
	djnz L_4C72		;4c75
	ret			;4c77
explosion_paso_2:		; Mueve los objetos hasta que 0xC1D5 llega a cero, y entonces arranca el parpadeo del dibujo
	call suelta_metralla		;4c78
	call mueve_la_metralla		;4c7b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call anima_la_metralla		;4c7e
	call sube_la_metralla_al_buffer		;4c81
	ld a,(0c1d5h)		;4c84   ; 0xC1D5 baja por otro lado; hasta que no llega a cero, no se sigue
	or a			;4c87
	ret nz			;4c88
	ld a,010h		;4c89   ; 0x10 cuadros por paso del dibujo
	ld (0c1d2h),a		;4c8b
	xor a			;4c8e
	ld (0c1d9h),a		;4c8f
	ld a,03bh		;4c92   ; El sonido 0x3B
	call mira_si_hay_sonido		;4c94
	jp sube_el_submodo		;4c97
explosion_paso_3:		; Cada 0x10 cuadros cambia el dibujo de 4x4 por el siguiente de 0x63BE; al tercero, lo borra y espera 0x40 cuadros
	call mueve_la_metralla		;4c9a
	call anima_la_metralla		;4c9d
	call sube_la_metralla_al_buffer		;4ca0
	ld hl,0c1d2h		;4ca3   ; 0xC1D2 cuenta los cuadros de cada dibujo
	dec (hl)			;4ca6
	jr nz,L_4CB4		;4ca7
	ld (hl),010h		;4ca9
	ld hl,0c1d9h		;4cab   ; 0xC1D9 dice por que dibujo va
	inc (hl)			;4cae
	ld a,(hl)			;4caf
	cp 003h		;4cb0   ; Tres dibujos y se acaba
	jr z,L_4CD9		;4cb2
L_4CB4:
	ld a,(0c1d9h)		;4cb4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,063beh		;4cb7   ; La tira de 0x63BE, en el banco 1
	add a,a			;4cba   ; Por dieciseis: cuatro por cuatro caracteres
	add a,a			;4cbb
	add a,a			;4cbc
	add a,a			;4cbd
	call suma_a_a_de		;4cbe
	ld c,004h		;4cc1
	ld hl,038aeh		;4cc3   ; Fila 5, columna 14
L_4CC6:
	ld b,004h		;4cc6
L_4CC8:
	ld a,(de)			;4cc8
	call 0004dh		;4cc9   ; BIOS WRTVRM - Writes data in VRAM
	inc de			;4ccc
	inc hl			;4ccd
	djnz L_4CC8		;4cce
	ld a,01ch		;4cd0   ; 0x1C: la fila de abajo, restando lo ya andado
	call suma_a_a_hl		;4cd2
	dec c			;4cd5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr nz,L_4CC6		;4cd6
	ret			;4cd8
L_4CD9:
	ld de,050fch		;4cd9   ; Y el borrado
	call escribe_caracteres		;4cdc
	xor a			;4cdf
	ld (0c1d9h),a		;4ce0
	ld a,040h		;4ce3   ; 0x40 cuadros de espera
	ld (0c1d2h),a		;4ce5
	ld a,044h		;4ce8   ; El sonido 0x44
	call mira_si_hay_sonido		;4cea
	jp sube_el_submodo		;4ced
explosion_paso_4:		; Va encendiendo las seis casillas del medidor de mejoras, cada una mas deprisa que la anterior
	call mueve_la_metralla		;4cf0
	call anima_la_metralla		;4cf3
	call sube_la_metralla_al_buffer		;4cf6
	ld hl,0c1d2h		;4cf9   ; 0xC1D2 cuenta los cuadros de esta casilla
	dec (hl)			;4cfc
	jr nz,L_4D12		;4cfd
	ld hl,0c1d9h		;4cff   ; 0xC1D9 dice por que casilla va
	inc (hl)			;4d02
	ld a,(hl)			;4d03
	cp 006h		;4d04   ; Seis casillas y se acaba
	jr z,acaba_el_medidor		;4d06
	ld de,04d28h		;4d08   ; 0x4D28 es la tabla de velocidades, y su primer byte cae encima del codigo.
	call suma_a_a_de		;4d0b
	ld a,(de)			;4d0e   ; Cada casilla dura menos: 0x28, 0x28, 0x10, 0x0C, 0x08 y 0x04 cuadros
	ld (0c1d2h),a		;4d0f
L_4D12:
	ld a,(0c1d9h)		;4d12
dibuja_el_medidor:		; Coge de 0xC1D9 la casilla encendida del medidor de mejoras y escribe su dibujo con 0x48CC.
	ld hl,05008h		;4d15   ; 0xC1D9 dice que casilla del medidor esta encendida.
	call dame_palabra		;4d18
	jp escribe_caracteres		;4d1b   ; Y se dibuja: 0x48CC escribe caracteres, no ejecuta nada.
acaba_el_medidor:		; Apaga los sprites y deja 0x20 cuadros para el paso siguiente
	call apaga_los_sprites		;4d1e
	ld a,020h		;4d21
	ld (0c1d2h),a		;4d23
	jp sube_el_submodo		;4d26

; ----------------------------------------------------------------------
; DATOS velocidades: Seis bytes que 0x4BF0 indexa con 0x4062 y guarda en
;   0xE1D2: 0x28, 0x28, 0x10, 0x0C, 0x08, 0x04.; en el cartucho, 0x4C11: los
;   mismos bytes, +280 (de 0x4C11 a 0x4C16 del bloque del cartucho)
;   0x4d29..0x4d2e  (5 bytes)
DATA_velocidades:
	defb 028h,010h,00ch,008h,004h	; 4d29

; ======================================================================
; CODIGO 0x4d2e..0x4e6c  (318 bytes)
; ======================================================================


explosion_paso_5:		; Espera los cuadros de 0xC1D2 y luego pide el trozo de pantalla 0
	call elige_el_color_del_borde		;4d2e
	ld hl,0c1d2h		;4d31
	dec (hl)			;4d34
	ret nz			;4d35
	ld b,000h		;4d36   ; Borde negro
	call pon_el_color_del_borde		;4d38
	ld a,028h		;4d3b   ; Y otros 0x28 cuadros
	ld (0c1d2h),a		;4d3d
	jp sube_el_submodo		;4d40
explosion_paso_6:		; Borra la pantalla, sube el numero de vuelta de 0xC070 dando la vuelta a las cinco, y escribe el rotulo que toque
	call borra_la_pantalla		;4d43
	call carga_el_marcador		;4d46
	ld hl,0c070h		;4d49   ; 0xC070 es la vuelta: cinco y otra vez a cero
	ld c,(hl)			;4d4c
	ld a,c			;4d4d
	inc a			;4d4e
	cp 005h		;4d4f
	jr c,L_4D54		;4d51
	xor a			;4d53
L_4D54:
	ld (hl),a			;4d54
	ld a,c			;4d55
	cp 004h		;4d56   ; Solo en la quinta vuelta se mira la maquina
	jr nz,L_4D68		;4d58
	ld a,(0002bh)		;4d5a   ; El nibble bajo de 0x002B: el juego de caracteres. A cero, japonesa
	and 00fh		;4d5d
	ld a,004h		;4d5f
	jr z,L_4D68		;4d61
	ld hl,0515ch		;4d63   ; En cualquier otra maquina, CONGRATULATIONS
	jr L_4D6F		;4d66   ; DISCO: 120 bytes distintos del cartucho, con bytes de mas o de menos (tras explosion_paso_6)
L_4D68:
	ld hl,05118h		;4d68   ; Y si no, el rotulo de la vuelta: GOOD, NICE, FINE, GREAT o el japones
	call dame_palabra		;4d6b
	ex de,hl			;4d6e
L_4D6F:
	call arranca_el_rotulo_lento		;4d6f
	ld a,0a9h		;4d72   ; El sonido 0xA9
	call mira_si_hay_sonido		;4d74
	jp sube_el_submodo		;4d77
L_4D7A:
	call escribe_una_letra		;4d7a
	ret nz			;4d7d
	ld hl,0516eh		;4d7e
	call arranca_el_rotulo_lento		;4d81
	jp sube_el_submodo		;4d84
L_4D87:
	call escribe_una_letra		;4d87
	ret nz			;4d8a
	ld a,096h		;4d8b
	ld (0c004h),a		;4d8d
	jp sube_el_submodo		;4d90
L_4D93:
	ld a,(0c003h)		;4d93   ; el submodo (bits 0-2 de 0xC003)
	and 007h		;4d96
	ret z			;4d98
	ld hl,0c004h		;4d99
	dec (hl)			;4d9c   ; la cuenta
	ret nz			;4d9d
	ld a,0d1h		;4d9e   ; el 0xD1
	call mira_si_hay_sonido		;4da0
	ld de,00500h		;4da3
	call suma_a_la_puntuacion		;4da6   ; 500 puntos
	jp sube_el_submodo		;4da9
explosion_paso_9:		; Espera a que calle el canal, borra la pantalla y deja los dos guiones apuntando a 0x504A
	ld a,(0d200h)		;4dac   ; Hasta que 0xD200 no calle, no se sigue
	and a			;4daf
	ret nz			;4db0
	ld a,0d0h		;4db1
	call mira_si_hay_sonido		;4db3
	call borra_la_pantalla		;4db6
	call carga_banco_5_2a0		;4db9
	ld a,001h		;4dbc
	ld (0c150h),a		;4dbe   ; 0xC150 a uno
	ld de,0504ah		;4dc1   ; 0x504A: el guion con el que arrancan las dos listas
	ld a,e			;4dc4
	ld (0c204h),a		;4dc5
	ld a,d			;4dc8
	ld (0c206h),a		;4dc9
	ld hl,0c224h		;4dcc   ; Las dos tablas de punteros, la de 0xC224...
	call apunta_todas_las_ranuras		;4dcf
	ld hl,0c244h		;4dd2   ; ...y la de 0xC244
	call apunta_todas_las_ranuras		;4dd5
	ld hl,0c300h		;4dd8   ; Y los 0x180 bytes de objetos, a cero
	ld de,0c301h		;4ddb
	ld bc,0017fh		;4dde
	ld (hl),000h		;4de1
	ldir		;4de3
	ret			;4de5
apunta_todas_las_ranuras:		; Deja el mismo puntero en la primera ranura y en las ocho de detras
	ld (hl),e			;4de6
	inc l			;4de7
	inc l			;4de8
	ld (hl),d			;4de9
	ld bc,0000ah		;4dea   ; Diez bytes: la ranura siguiente
	add hl,bc			;4ded
	ld b,008h		;4dee   ; Ocho ranuras mas, ya de dos en dos
L_4DF0:
	ld (hl),e			;4df0   ; Las ocho ranuras de dos bytes
	inc l			;4df1
	ld (hl),d			;4df2
	inc l			;4df3
	djnz L_4DF0		;4df4
	ret			;4df6

; ----------------------------------------------------------------------
; LA METRALLA DE LA EXPLOSION, Y EL REGISTRO R OTRA VEZ
; Cuando la nave revienta, cada tres cuadros sale un trozo de metralla, y
; todo lo que tiene de azar sale del REGISTRO R del Z80, el del refresco de
; la memoria, leido cuatro veces seguidas: uno de sus bits elige entre los
; dos dibujos, otros cuatro eligen una de las dieciseis direcciones de la
; tabla de 0x4E6C, y las dos ultimas lecturas le suman un pellizco a la X y
; a la Y para que dos trozos con la misma direccion no vayan pegados.
; En este modo, 0xE300 NO es la tabla de objetos de siempre: son treinta y
; dos ranuras de dieciseis bytes.
; ----------------------------------------------------------------------
suelta_metralla:		; Cada tres cuadros suelta un trozo de metralla en la primera ranura libre, con dibujo, direccion y empujon sacados del registro R
	ld hl,0c1d7h		;4df7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1D7: un trozo cada tres cuadros
	dec (hl)			;4dfa
	ret nz			;4dfb
	ld (hl),003h		;4dfc
	ld hl,(0c1d5h)		;4dfe   ; 0xC1D5 es lo que queda de explosion
	ld a,l			;4e01
	or h			;4e02
	ret z			;4e03
	dec hl			;4e04
	ld (0c1d5h),hl		;4e05
	ld a,r		;4e08   ; El registro R: un bit para elegir entre los dos dibujos
	rra			;4e0a
	ld c,001h		;4e0b
	jr nc,L_4E10		;4e0d
	inc c			;4e0f
L_4E10:
	ld hl,0c300h		;4e10   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las treinta y dos ranuras de metralla
	ld b,020h		;4e13
	xor a			;4e15
	ld de,00010h		;4e16   ; Dieciseis bytes por ranura
L_4E19:
	cp (hl)			;4e19   ; La primera que este a cero
	jr z,monta_el_trozo_de_metralla		;4e1a
	add hl,de			;4e1c
	djnz L_4E19		;4e1d
	ret			;4e1f
monta_el_trozo_de_metralla:		; Rellena la ranura: dibujo, la Y 0x38, la X 0x80, y la direccion que saque del registro R
	ld (hl),c			;4e20
	inc l			;4e21
	ld (hl),000h		;4e22
	inc l			;4e24
	inc l			;4e25
	ld (hl),038h		;4e26   ; La Y de partida, 0x38
	inc l			;4e28
	inc l			;4e29
	ld (hl),080h		;4e2a   ; Y la X, 0x80: el centro
	inc l			;4e2c
	ld a,r		;4e2d   ; Otra vez el registro R: cuatro bits, una de las dieciseis direcciones
	and 00fh		;4e2f
	add a,a			;4e31   ; Por cuatro: dos palabras por direccion
	add a,a			;4e32
	push hl			;4e33
	ld hl,04e6ch		;4e34
	call suma_a_a_hl		;4e37   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;4e3a
	inc hl			;4e3b
	ld d,(hl)			;4e3c
	inc hl			;4e3d
	ld a,(hl)			;4e3e
	inc hl			;4e3f
	ld b,(hl)			;4e40
	pop hl			;4e41
	dec c			;4e42   ; Con el otro dibujo, la velocidad se parte por dos
	ld c,a			;4e43
	jr z,L_4E4E		;4e44
	sra d		;4e46   ; Desplazando con el signo: sirve para las direcciones negativas
	rr e		;4e48
	sra b		;4e4a
	rr c		;4e4c
L_4E4E:
	ld a,r		;4e4e   ; Y el registro R una vez mas, para desperdigar la X...
	call suma_a_a_de		;4e50
	ld (hl),e			;4e53
	inc l			;4e54
	ld (hl),d			;4e55
	ld a,r		;4e56   ; ...y otra para la Y
	ld e,c			;4e58
	ld d,b			;4e59
	call suma_a_a_de		;4e5a
	inc l			;4e5d
	ld (hl),e			;4e5e
	inc l			;4e5f
	ld (hl),d			;4e60
	inc l			;4e61
	ld (hl),02ch		;4e62   ; 0x2C y 0x07: el patron y el color
	inc l			;4e64
	ld (hl),007h		;4e65
	ld hl,0c1d8h		;4e67   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1D8 lleva la cuenta de trozos vivos
	inc (hl)			;4e6a
	ret			;4e6b

; ----------------------------------------------------------------------
; DATOS direcciones_de_la_metralla: Dieciseis direcciones, dos palabras cada
;   una: el paso en X y el paso en Y, en coma fija de 8.8 -el 0x0200 son dos
;   puntos por cuadro-. Las indexa 0x4E34 con cuatro bits del registro R por
;   cuatro. Son las dieciseis direcciones de la rosa, con sus signos.
;   0x4e6c..0x4eac  (64 bytes)
DATA_direcciones_de_la_metralla:
	defw 00000h,00200h	; 4e6c
	defw 000c4h,001d9h	; 4e70
	defw 0016ah,0016ah	; 4e74
	defw 001d9h,000c4h	; 4e78
	defw 00200h,00000h	; 4e7c
	defw 001d9h,0ff3ch	; 4e80
	defw 0016ah,0fe96h	; 4e84
	defw 000c4h,0fe27h	; 4e88
	defw 00000h,0fe00h	; 4e8c
	defw 0ff3ch,0fe27h	; 4e90
	defw 0fe96h,0fe96h	; 4e94
	defw 0fe27h,0ff3ch	; 4e98
	defw 0fe00h,00000h	; 4e9c
	defw 0fe27h,000c4h	; 4ea0
	defw 0fe96h,0016ah	; 4ea4
	defw 0ff3ch,001d9h	; 4ea8

; ======================================================================
; CODIGO 0x4eac..0x4f69  (189 bytes)
; ======================================================================


mueve_la_metralla:		; Recorre las treinta y dos ranuras de dieciseis bytes y le suma a cada trozo su velocidad; el que se sale de la pantalla, se apaga
	ld ix,0c300h		;4eac   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,020h		;4eb0
L_4EB2:
	ld a,(ix+000h)		;4eb2   ; La ranura a cero esta libre
	and a			;4eb5
	jr z,L_4EEC		;4eb6
	ld a,(ix+002h)		;4eb8   ; La X de 16 bits mas su velocidad
	add a,(ix+006h)		;4ebb
	ld (ix+002h),a		;4ebe
	ld a,(ix+003h)		;4ec1
	adc a,(ix+007h)		;4ec4
	cp 0c0h		;4ec7   ; Pasada la X 0xC0, el trozo se ha ido
	jr nc,L_4EE4		;4ec9
	ld (ix+003h),a		;4ecb
	ld a,(ix+004h)		;4ece   ; Y lo mismo con la Y
	add a,(ix+008h)		;4ed1
	ld (ix+004h),a		;4ed4
	ld a,(ix+005h)		;4ed7
	adc a,(ix+009h)		;4eda
	ld (ix+005h),a		;4edd
	cp 0f8h		;4ee0   ; Y el tope de abajo, 0xF8
	jr c,L_4EEC		;4ee2
L_4EE4:
	ld (ix+000h),000h		;4ee4   ; La ranura se libera...
	ld hl,0c1d8h		;4ee8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...y baja la cuenta de trozos vivos
	dec (hl)			;4eeb
L_4EEC:
	ld de,00010h		;4eec   ; Dieciseis bytes: la ranura siguiente
	add ix,de		;4eef
	djnz L_4EB2		;4ef1
	ret			;4ef3
sube_la_metralla_al_buffer:		; Las treinta y dos ranuras al buffer de atributos: la Y, la X, el patron y el color; la ranura libre va a 0xE0
	ld ix,0c300h		;4ef4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,0cc80h		;4ef8
	ld b,020h		;4efb
L_4EFD:
	ld c,(ix+003h)		;4efd   ; El byte 3 es la Y
	ld a,(ix+000h)		;4f00
	and a			;4f03
	jr nz,L_4F08		;4f04
	ld c,0e0h		;4f06   ; Con la ranura libre, 0xE0: fuera de la pantalla
L_4F08:
	ld (hl),c			;4f08
	inc hl			;4f09
	ld a,(ix+005h)		;4f0a   ; El byte 5 es la X
	ld (hl),a			;4f0d
	inc hl			;4f0e
	ld a,(ix+00ah)		;4f0f   ; Y los bytes 10 y 11, el patron y el color
	ld (hl),a			;4f12
	inc hl			;4f13
	ld a,(ix+00bh)		;4f14
	ld (hl),a			;4f17
	inc hl			;4f18
	ld de,00010h		;4f19   ; Dieciseis bytes: la ranura siguiente
	add ix,de		;4f1c
	djnz L_4EFD		;4f1e
	ret			;4f20
anima_la_metralla:		; Sube el contador de cada trozo y le cambia el patron segun lleve mas o menos cuadros en el aire
	ld b,020h		;4f21
	ld ix,0c300h		;4f23   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_4F27:
	ld a,(ix+000h)		;4f27
	and a			;4f2a
	jr z,L_4F39		;4f2b
	inc (ix+001h)		;4f2d   ; Un cuadro mas para ese trozo
	dec a			;4f30   ; El primer dibujo lleva cuatro fases; el otro, dos
	push af			;4f31
	call z,cuatro_fases		;4f32
	pop af			;4f35   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call nz,dos_fases		;4f36
L_4F39:
	ld de,00010h		;4f39
	add ix,de		;4f3c
	djnz L_4F27		;4f3e
	ret			;4f40
cuatro_fases:		; Cambia de patron a los 0x0C, 0x18 y 0x24 cuadros: 0x2C, 0x30, 0x34 y 0x38
	ld a,(ix+001h)		;4f41   ; Los cuadros que lleva el trozo en el aire
	ld c,02ch		;4f44   ; Por debajo de 0x0C, el primer patron
	cp 00ch		;4f46
	jr c,L_4F58		;4f48
	ld c,030h		;4f4a
	cp 018h		;4f4c   ; Y luego el 0x30, el 0x34 y el 0x38
	jr c,L_4F58		;4f4e
	ld c,034h		;4f50
	cp 024h		;4f52
	jr c,L_4F58		;4f54
	ld c,038h		;4f56
L_4F58:
	ld (ix+00ah),c		;4f58
	ret			;4f5b
dos_fases:		; El otro dibujo solo cambia una vez, a los 0x60 cuadros
	ld a,(ix+001h)		;4f5c   ; Los cuadros que lleva el trozo en el aire
	ld c,02ch		;4f5f
	cp 060h		;4f61
	jr c,L_4F58		;4f63
	ld c,030h		;4f65
	jr L_4F58		;4f67

; ----------------------------------------------------------------------
; DATOS codigo_al_que_no_llega_nadie: Ochenta y tres bytes que desensamblan
;   como codigo -empiezan con `ld a,(0xE1D2) / dec a / ld hl,0x4FB0`- pero a
;   los que no llega ningun camino: la instruccion de delante acaba en `ret` y
;   ninguna instruccion ni tabla del cartucho apunta a 0x4F69. Se listan como
;   bytes para no decir que son codigo vivo.
;   0x4f69..0x4fbc  (83 bytes)
DATA_codigo_al_que_no_llega_nadie:
	defb 03ah,0d2h,0c1h,03dh,021h,0b0h,04fh,028h,011h,021h,0a4h,04fh,0feh,009h,038h,00ah	; 4f69  :..=!.O(.!.O..8.	DISCO: datos distintos del cartucho (datos codigo_al_que_no_llega_nadie) (desde 0x4F6B, 27 bytes)
	defb 021h,098h,04fh,0feh,013h,038h,003h,021h,08ch,04fh,011h,080h,0cch,001h,00ch,000h	; 4f79  !.O..8.!.O......
	defb 0edh,0b0h,0c9h,040h,060h,000h,004h,040h,070h,004h,005h,040h,080h,024h,006h,040h	; 4f89  ...@`..@p..@.$.@
	defb 060h,00ch,004h,040h,070h,010h,004h,040h,080h,028h,006h,040h,070h,018h,006h,040h	; 4f99  `..@p..@.(.@p..@
	defb 070h,01ch,005h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4fa9  p...............
	defb 000h,000h,000h	; 4fb9

; ======================================================================
; CODIGO 0x4fbc..0x5008  (76 bytes)
; ======================================================================


elige_el_color_del_borde:		; Un bit de 0xC1D2 elige entre el color 3 y el 9 para el borde
	ld a,(0c1d2h)		;4fbc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Un bit de 0xC1D2
	rra			;4fbf
	rra			;4fc0
	ld b,003h		;4fc1
	jr c,L_4FC7		;4fc3
	ld b,009h		;4fc5
L_4FC7:
	jp pon_el_color_del_borde		;4fc7
arranca_el_rotulo_lento:		; Guarda en 0xC1DB la casilla de VRAM y en 0xC1DD el texto: el rotulo se va a escribir letra a letra
	ld e,(hl)			;4fca   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los dos primeros bytes son la casilla
	inc hl			;4fcb
	ld d,(hl)			;4fcc
	inc hl			;4fcd
	ld (0c1dbh),de		;4fce   ; La casilla en 0xC1DB y el texto en 0xC1DD
	ld (0c1ddh),hl		;4fd2
	ld a,001h		;4fd5   ; 0xC1DA a uno: la primera letra entra ya
	ld (0c1dah),a		;4fd7
	ret			;4fda
escribe_una_letra:		; Cada seis cuadros escribe UNA letra del rotulo; el 0xFF lo acaba y el 0xFE lo sigue en otra casilla
	ld hl,0c1dah		;4fdb   ; 0xC1DA: una letra cada seis cuadros
	dec (hl)			;4fde
	ret nz			;4fdf
	ld (hl),006h		;4fe0
	ld hl,(0c1dbh)		;4fe2   ; Por donde va la casilla y por donde va el texto
	ld de,(0c1ddh)		;4fe5
	ld a,(de)			;4fe9
	cp 0ffh		;4fea   ; 0xFF: el rotulo esta entero
	ret z			;4fec
	cp 0feh		;4fed   ; Y 0xFE: se sigue en otra casilla
	jr nz,L_4FF9		;4fef
	inc de			;4ff1
	ex de,hl			;4ff2
	ld e,(hl)			;4ff3
	inc hl			;4ff4
	ld d,(hl)			;4ff5
	ex de,hl			;4ff6
	inc de			;4ff7
	ld a,(de)			;4ff8
L_4FF9:
	inc de			;4ff9
	ld (0c1ddh),de		;4ffa   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `ld (0e1ddh),de` -> `ld (0c1ddh),de`; `ld (0e1dbh),hl` -> `ld (0c1dbh),hl`
	call 0004dh		;4ffe   ; BIOS WRTVRM - Writes data in VRAM | La letra, a la VRAM
	inc hl			;5001
	ld (0c1dbh),hl		;5002
	or 0ffh		;5005   ; Sale con 0xFF: aun queda rotulo
	ret			;5007

; ----------------------------------------------------------------------
; DATOS tabla_del_medidor: Seis palabras (0x5014, 0x5019, 0x5022, 0x5036,
;   0x5059, 0x5091) que 0x4BFD del cartucho indexa con 0xE1D9, la casilla
;   encendida del medidor de mejoras. NO son rutinas: son los seis dibujos del
;   medidor, y 0x4BFD del cartucho acaba en `jp 0x48CC`, que es el que escribe
;   caracteres. (con sus punteros recolocados)
;   0x5008..0x5014  (12 bytes)
DATA_tabla_del_medidor:
	defb 014h,050h,019h,050h,022h,050h,036h,050h,059h,050h,091h,050h	; 5008  .P.P"P6PYP.P

; ----------------------------------------------------------------------
; DATOS dibujos_del_medidor: Los seis dibujos que apunta la tabla de arriba,
;   en el formato de 0x48CC: dos bytes de direccion de VRAM, y detras los
;   caracteres (0xFE = viene otra direccion, 0xFF = fin). Se cuentan, no se
;   estiman: los seis miden 5, 9, 20, 35, 56 y 79 bytes y encajan exactamente
;   de 0x5014 a 0x50DF. Escriben en la tabla de nombres alrededor de
;   0x38EA-0x390E, que es la fila del medidor.
;   0x5014..0x50e0  (204 bytes)
DATA_dibujos_del_medidor:
	defb 0efh,038h,0a1h,0a2h,0ffh,0cfh,038h,0a3h,0feh,0efh,038h,0a4h,0a5h,0ffh,0ceh,038h	; 5014  .8....8...8....8
	defb 000h,0a6h,0a7h,000h,0feh,0eeh,038h,0a8h,0a9h,0aah,0abh,0feh,00eh,039h,000h,0ach	; 5024  ......8......9..
	defb 0adh,0ffh,0cch,038h,000h,000h,000h,0aeh,0feh,0ech,038h,000h,000h,000h,0afh,0b0h	; 5034  ...8......8.....
	defb 000h,000h,0feh,00ch,039h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,0feh,02ch,039h,000h	; 5044  ....9........,9.
	defb 000h,000h,0b8h,0b9h,0ffh,0cbh,038h,000h,000h,000h,000h,0bah,000h,000h,000h,0feh	; 5054  ......8.........
	defb 0ebh,038h,000h,000h,000h,000h,0bbh,0bch,000h,000h,000h,0feh,00bh,039h,0bdh,0beh	; 5064  .8...........9..
	defb 0bfh,0c0h,0c1h,0c2h,0c3h,0bfh,0c4h,0feh,02bh,039h,000h,0c5h,0c6h,0c7h,0c8h,0c9h	; 5074  ........+9......
	defb 0cah,0cbh,0cch,0feh,04bh,039h,000h,000h,000h,000h,0cdh,0ceh,0ffh,0cah,038h,000h	; 5084  ....K9........8.
	defb 000h,000h,000h,000h,0cfh,000h,000h,000h,0feh,0eah,038h,000h,000h,000h,000h,000h	; 5094  ..........8.....
	defb 0d0h,000h,000h,000h,000h,0feh,00ah,039h,000h,000h,000h,000h,000h,0d1h,0d2h,000h	; 50a4  .......9........
	defb 000h,000h,000h,0feh,02ah,039h,0d3h,0d4h,000h,0d5h,0d6h,0d7h,0d8h,0d9h,0dah,000h	; 50b4  ....*9..........
	defb 0dbh,0dch,0feh,04ah,039h,000h,0ddh,0deh,0dfh,0e0h,0e1h,0e2h,0e3h,0e4h,0e5h,0e6h	; 50c4  ...J9...........
	defb 0feh,06ah,039h,000h,000h,000h,000h,0e7h,0e8h,0e9h,0eah,0ffh	; 50d4  .j9.........

; ----------------------------------------------------------------------
; DATOS dibujo_de_cuatro_por_cuatro: Cuatro filas de cuatro caracteres (del
;   0xEB al 0xF8) en la fila 5 y la columna 14, en el formato de 0x48CC: un
;   dibujo hecho con caracteres en mitad de la pantalla. Lo pide 0x4B39 del
;   cartucho.
;   0x50e0..0x50fc  (28 bytes)
DATA_dibujo_de_cuatro_por_cuatro:
	defb 0aeh,038h,000h,0ebh,0ech,000h,0feh	; 50e0
	defb 0ceh,038h,0edh,0eeh,0efh,0f0h,0feh	; 50e7
	defb 0eeh,038h,0f1h,0f2h,0f3h,0f4h,0feh	; 50ee
	defb 00eh,039h,0f5h,0f6h,0f7h,0f8h,0ffh	; 50f5

; ----------------------------------------------------------------------
; DATOS borra_el_dibujo: El mismo dibujo pero con ceros, o sea el borrado. Lo
;   pide 0x4BC1 del cartucho.
;   0x50fc..0x5118  (28 bytes)
DATA_borra_el_dibujo:
	defb 0aeh,038h,000h,000h,000h,000h,0feh	; 50fc
	defb 0ceh,038h,000h,000h,000h,000h,0feh	; 5103
	defb 0eeh,038h,000h,000h,000h,000h,0feh	; 510a
	defb 00eh,039h,000h,000h,000h,000h,0ffh	; 5111

; ----------------------------------------------------------------------
; DATOS tablas_de_4C4B: Lo que leen 0x4C50 del cartucho (0x4FEA del cartucho),
;   0x4D63 (0x515C), 0x4C70 del cartucho (0x516E) y 0x4C93 del cartucho
;   (0x5178). (con sus punteros recolocados)
;   0x5118..0x5188  (112 bytes)
DATA_tablas_de_4C4B:
	defb 022h,051h,029h,051h,030h,051h,037h,051h,03fh,051h,00eh,039h,027h,02fh,02fh,024h	; 5118  "Q)Q0Q7Q?Q.9'//$
	defb 0ffh,00eh,039h,02eh,029h,023h,025h,0ffh,00eh,039h,026h,029h,02eh,025h,0ffh,00dh	; 5128  ..9.)#%..9&).%..
	defb 039h,027h,032h,025h,021h,034h,0ffh,002h,039h,039h,02fh,032h,02fh,02bh,02fh,02eh	; 5138  9'2%!4..99/2/+/.
	defb 024h,025h,000h,029h,034h,021h,024h,021h,02bh,025h,02dh,021h,033h,028h,029h,034h	; 5148  $%.)4!$!+%-!3()4
	defb 021h,02bh,021h,0ffh,008h,039h,023h,02fh,02eh,027h,032h,021h,034h,035h,02ch,021h	; 5158  !+!..9#/.'2!45,!
	defb 034h,029h,02fh,02eh,033h,0ffh,062h,039h,000h,000h,000h,000h,000h,022h,02fh,02eh	; 5168  4)/.3.b9....."/.
	defb 035h,033h,000h,015h,010h,010h,010h,010h,000h,030h,02fh,029h,02eh,034h,033h,0ffh	; 5178  53.......0/).43.

; ----------------------------------------------------------------------
; DATOS tabla_musicas_scc: 78 punteros, uno por musica SCC (A and 0x7F, desde
;   la 1), a su cabecera: la tabla que usa la peticion de este banco (0x495C:
;   ld hl,0x5186 + 2A); la del motor de la RAM (0x4E01) lleva las mismas
;   cabeceras en otro sitio
;   0x5188..0x5224  (156 bytes)
DATA_tabla_musicas_scc:
	defb 024h,052h,02ah,052h,030h,052h,036h,052h,03ch,052h,042h,052h,048h,052h,04eh,052h	; 5188  $R*R0R6R<RBRHRNR
	defb 054h,052h,05ah,052h,060h,052h,066h,052h,06ch,052h,072h,052h,078h,052h,07eh,052h	; 5198  TRZR`RfRlRrRxR~R
	defb 084h,052h,08ah,052h,090h,052h,096h,052h,09ch,052h,0a2h,052h,0f0h,053h,0b0h,052h	; 51a8  .R.R.R.R.R.R.S.R
	defb 0f0h,053h,0beh,052h,0f0h,053h,0cch,052h,0f0h,053h,0dah,052h,0f0h,053h,0e8h,052h	; 51b8  .S.R.S.R.S.R.S.R
	defb 0f0h,053h,0f6h,052h,0f0h,053h,004h,053h,0f0h,053h,012h,053h,0f0h,053h,0f0h,053h	; 51c8  .S.R.S.S.S.S.S.S
	defb 024h,053h,0f0h,053h,0f0h,053h,036h,053h,0f0h,053h,0f0h,053h,044h,053h,0f0h,053h	; 51d8  $S.S.S6S.S.SDS.S
	defb 0f0h,053h,052h,053h,0f0h,053h,0f0h,053h,064h,053h,0f0h,053h,0f0h,053h,072h,053h	; 51e8  .SRS.S.SdS.S.SrS
	defb 0f0h,053h,0f0h,053h,084h,053h,0f0h,053h,0f0h,053h,096h,053h,0f0h,053h,0f0h,053h	; 51f8  .S.S.S.S.S.S.S.S
	defb 0a8h,053h,0f0h,053h,0f0h,053h,0bah,053h,0f0h,053h,0f0h,053h,0cch,053h,0f0h,053h	; 5208  .S.S.S.S.S.S.S.S
	defb 0f0h,053h,0deh,053h,0f0h,053h,0f0h,053h,0f0h,053h,002h,054h	; 5218  .S.S.S.S.S.T

; ----------------------------------------------------------------------
; DATOS cabeceras_musicas_scc: las cabeceras de las musicas SCC (18 bytes cada
;   una: canales, prioridad y una direccion por canal), las de las 78 musicas,
;   iguales a las del motor de la RAM (0x4E9F) en 77 (la 0xCE no); el bloque
;   mide 0x276 bytes y el de la RAM 0x1E2; sus direcciones apuntan a las
;   partituras de la RAM (0x6510-0xBE85)
;   0x5224..0x549a  (630 bytes)
DATA_cabeceras_musicas_scc:
	defb 030h,001h,010h,065h,061h,065h,030h,001h,010h,065h,061h,065h,030h,002h,0b8h,065h	; 5224  0..eae0..eae0..e
	defb 0ddh,065h,030h,003h,01ch,066h,03dh,066h,030h,004h,06ah,066h,095h,066h,030h,005h	; 5234  .e0..f=f0.jf.f0.
	defb 0c2h,066h,0e7h,066h,030h,006h,044h,069h,089h,069h,030h,007h,00ah,067h,047h,067h	; 5244  .f.f0.Di.i0..gGg
	defb 030h,008h,084h,067h,0cfh,067h,030h,009h,01ch,068h,067h,068h,030h,00ah,0f4h,06eh	; 5254  0..g.g0..hgh0..n
	defb 039h,06fh,030h,00bh,076h,06fh,0f3h,06fh,030h,00ch,0cch,06dh,005h,06eh,030h,00dh	; 5264  9o0.vo.o0..m.n0.
	defb 040h,06eh,089h,06eh,030h,00eh,092h,06bh,029h,06ch,030h,00fh,0b4h,068h,0fbh,068h	; 5274  @n.n0..k)l0..h.h
	defb 030h,010h,044h,069h,089h,069h,030h,011h,064h,06ah,0fbh,06ah,030h,012h,00eh,06dh	; 5284  0.Di.i0.dj.j0..m
	defb 057h,06dh,030h,013h,0cch,069h,017h,06ah,030h,014h,0c2h,06ch,0e7h,06ch,0cfh,015h	; 5294  Wm0..i.j0..l.l..
	defb 0cah,090h,042h,091h,0a2h,091h,092h,092h,015h,093h,0d5h,093h,0cfh,016h,08bh,094h	; 52a4  ..B.............
	defb 0dah,094h,06fh,095h,009h,096h,09ch,096h,022h,097h,0cfh,017h,0a6h,097h,009h,098h	; 52b4  ..o.....".......
	defb 09bh,098h,031h,099h,00dh,09ah,0cdh,09ah,0cfh,018h,0d9h,09bh,01ah,09ch,095h,09ch	; 52c4  ..1.............
	defb 004h,09dh,09bh,09dh,0a1h,09eh,0cfh,019h,07bh,09fh,0beh,09fh,062h,0a0h,08fh,0a1h	; 52d4  ........{...b...
	defb 06dh,0a2h,05fh,0a3h,0cfh,01ah,0bdh,0a4h,012h,0a5h,099h,0a5h,065h,0a6h,034h,0a7h	; 52e4  m._.........e.4.
	defb 015h,0a8h,0cfh,01bh,0f5h,0a8h,070h,0a9h,060h,0aah,0c6h,0abh,0b4h,0ach,0cah,0adh	; 52f4  ......p.`.......
	defb 0cfh,01ch,0a2h,0b1h,04dh,0b2h,07bh,0b4h,029h,0b6h,094h,0b7h,012h,0b8h,0ffh,01dh	; 5304  ....M.{.).......
	defb 00eh,084h,091h,084h,00ch,085h,080h,085h,04ch,086h,0f4h,086h,079h,087h,0fah,087h	; 5314  ........L...y...
	defb 0ffh,01eh,0c3h,0bch,0dah,0bch,0eeh,0bch,036h,0bdh,088h,0bdh,09fh,0bdh,0ddh,0bdh	; 5324  ........6.......
	defb 02fh,0beh,0cfh,01fh,077h,088h,0c6h,088h,086h,089h,029h,08ah,0f0h,08ah,0a7h,08bh	; 5334  /...w.....).....
	defb 0cfh,020h,0d8h,08ch,026h,08dh,0a9h,08dh,064h,08eh,01fh,08fh,004h,090h,0ffh,021h	; 5344  . ..&...d......!
	defb 044h,07fh,093h,07fh,0bah,07fh,0f5h,07fh,074h,080h,027h,081h,078h,081h,027h,082h	; 5354  D.......t.'.x.'.
	defb 0cfh,022h,02ch,0afh,056h,0afh,085h,0afh,0beh,0afh,001h,0b0h,08dh,0b0h,0ffh,023h	; 5364  .",.V..........#
	defb 05ah,082h,07fh,082h,0bch,082h,0e7h,082h,012h,083h,03dh,083h,062h,083h,09fh,083h	; 5374  Z.........=.b...
	defb 0ffh,024h,0d8h,074h,0e2h,074h,0eah,074h,05fh,075h,0e2h,075h,063h,076h,0f2h,076h	; 5384  .$.t.t.t_u.ucv.v
	defb 081h,077h,0ffh,025h,049h,07ah,08eh,07ah,0d5h,07ah,02eh,07bh,091h,07bh,006h,07ch	; 5394  .w.%Iz.z.z.{.{.|
	defb 05fh,07ch,0c6h,07ch,0ffh,026h,03dh,07dh,09ah,07dh,094h,07dh,0dfh,07dh,0e7h,07dh	; 53a4  _|.|.&=}.}.}.}.}
	defb 0f1h,07dh,0f7h,07dh,072h,07eh,0ffh,027h,06dh,078h,0c0h,078h,0e5h,078h,0fch,078h	; 53b4  .}.}r~.'mx.x.x.x
	defb 002h,079h,00ah,079h,077h,079h,0a8h,079h,0ffh,028h,06dh,070h,077h,070h,006h,071h	; 53c4  .y.ywy.y.(mpwp.q
	defb 010h,071h,033h,072h,0cah,072h,067h,073h,0f6h,073h,0ffh,029h,0f6h,0bah,030h,0bbh	; 53d4  .q3r.rgs.s.)..0.
	defb 06dh,0bbh,0a7h,0bbh,0e2h,0bbh,020h,0bch,04dh,0bch,088h,0bch,0ffh,02bh,06ch,070h	; 53e4  m..... .M....+lp
	defb 06ch,070h,06ch,070h,06ch,070h,06ch,070h,06ch,070h,06ch,070h,06ch,070h,010h,02ah	; 53f4  lplplplplplplp.*
	defb 0f8h,083h,021h,003h,0c0h,034h,021h,022h,056h,0edh,04bh,000h,0c0h,079h,0feh,003h	; 5404  ..!..4!"V.K..y..
	defb 030h,001h,0e5h,0cdh,010h,040h,02ah,054h,05bh,054h,065h,054h,0b9h,054h,0f0h,054h	; 5414  0....@*T[TeT.T.T
	defb 077h,055h,08ah,055h,0b6h,055h,010h,013h,03ah,003h,0c0h,01fh,0d0h,0cdh,093h,05bh	; 5424  wU.U.U..:......[
	defb 0c0h,011h,0e8h,058h,0cdh,0e7h,048h,0afh,0c3h,0b1h,054h,010h,00ch,021h,004h,0c0h	; 5434  ...X..H...T..!..
	defb 035h,0c0h,0cdh,087h,05ch,0afh,0c3h,0e0h,054h,0cdh,074h,058h,0cdh,071h,048h,0cdh	; 5444  5...\...T.tX.qH.
	defb 07ch,059h,0cdh,071h,05bh,018h,059h,021h,004h,0c0h,035h,0c2h,0b7h,05ch,0c3h,0deh	; 5454  |Y.q[.Y!..5..\..
	defb 054h,010h,016h,0cdh,05ch,040h,0cdh,010h,0a2h,0cdh,073h,040h,0cdh,02eh,047h,0cdh	; 5464  T...\@....s@..G.
	defb 057h,0beh,03ah,000h,0d3h,0a7h,0c0h,018h,032h,010h,00ch,0cdh,0a6h,056h,0f0h,0cdh	; 5474  W.:.....2....V..
	defb 0a0h,040h,0cdh,04ah,05dh,018h,029h,010h,018h,0cdh,080h,05dh,03ah,05fh,0c0h,0b7h	; 5484  .@.J].)....]:_..
	defb 0c0h,03eh,0cdh,0cdh,012h,049h	; 5494

; ======================================================================
; CODIGO 0x549a..0x54a5  (11 bytes)
; ======================================================================


busca_el_otro_cartucho:		; Recorre las ranuras 0, 0x80, 0x84, 0x88 y 0x8C buscando la marca de Konami del RC-740
	xor a			;549a   ; DISCO: 1092 bytes distintos del cartucho, con bytes de mas o de menos (tras busca_el_otro_cartucho)
L_549B:
	ld (0c000h),a		;549b   ; 0xC000 a cero: de momento no hay compañero
	ld a,020h		;549e
	ld (0c004h),a		;54a0
	jr $+68		;54a3

; ----------------------------------------------------------------------
; DATOS sin_rom_54A5: 12 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x54a5..0x54b1  (12 bytes)
DATA_sin_rom_54A5:
	defb 0cdh,0a6h,056h,0f0h,0cdh,0dch,05ch,0afh,018h,002h,03eh,020h	; 54a5  ..V...\...>

; ======================================================================
; CODIGO 0x54b1..0x54f0  (63 bytes)
; ======================================================================


L_54B1:
	ld (0c004h),a		;54b1   ; Los cuadros de espera que traiga A
sube_el_subestado:		; 0xC001 + 1
	ld hl,0c001h		;54b4
	inc (hl)			;54b7
	ret			;54b8
estado_3:		; Hace parpadear el rotulo de 0x5933 o el de 0x593D -segun el bit 5 de 0xC002- escribiendolo y borrandolo
	djnz estado_3_sub1		;54b9
	ld hl,0c004h		;54bb
	dec (hl)			;54be
	jr z,sube_el_subestado		;54bf
	ld a,(0c002h)		;54c1   ; El bit 5 de 0xC002 elige entre los dos rotulos
	bit 5,a		;54c4
	ld de,05933h		;54c6
	jr z,L_54CE		;54c9
	ld de,0593dh		;54cb
L_54CE:
	bit 2,(hl)		;54ce   ; Un bit del contador: se escribe y se borra, y eso es el parpadeo
	jp z,escribe_caracteres		;54d0
	jp borra_caracteres		;54d3
estado_3_sub1:		; Llama a 0x40A0 y se va al estado siguiente
	djnz estado_3_sub2		;54d6
	call L_40A0		;54d8
	call L_5674		;54db
espera_treinta_y_dos_y_estado:		; 0x20 cuadros y al estado siguiente
	ld a,020h		;54de
	ld (0c004h),a		;54e0
estado_siguiente:		; 0xC000 + 1 y el subestado a cero
	ld hl,0c000h		;54e3
	inc (hl)			;54e6
L_54E7:
	xor a			;54e7
	ld (0c001h),a		;54e8
	ret			;54eb
estado_3_sub2:		; 0x50 cuadros de espera
	ld a,050h		;54ec
	jr L_54B1		;54ee

; ----------------------------------------------------------------------
; DATOS sin_rom_54F0: 166 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x54f0..0x5596  (166 bytes)
DATA_sin_rom_54F0:
	defb 010h,015h,021h,004h,0c0h,035h,0c0h,011h,04bh,059h,0cdh,0e3h,048h,0cdh,015h,041h	; 54f0  ..!..5..KY..H..A
	defb 03eh,001h,032h,05fh,0c0h,018h,0dch,0cdh,0a6h,056h,0f0h,021h,060h,0c0h,07eh,0d6h	; 5500  >.2_.....V.!`.~.
	defb 001h,027h,077h,0cdh,0e5h,059h,0cdh,057h,040h,021h,058h,030h,011h,079h,083h,0cdh	; 5510  .'w..Y.W@!X0.y..
	defb 0edh,048h,021h,0a8h,030h,011h,0c7h,082h,0cdh,0edh,048h,021h,060h,031h,011h,0c7h	; 5520  .H!.0.....H!`1..
	defb 082h,0cdh,0edh,048h,021h,058h,010h,011h,093h,097h,0cdh,0edh,048h,021h,0a8h,010h	; 5530  ...H!X......H!..
	defb 011h,074h,096h,0cdh,0edh,048h,021h,060h,011h,011h,003h,097h,0cdh,0edh,048h,0cdh	; 5540  .t...H!`......H.
	defb 073h,040h,006h,006h,021h,031h,0c1h,036h,000h,023h,010h,0fbh,0cdh,06fh,041h,0cdh	; 5550  s@..!1.6.#...oA.
	defb 04eh,057h,0cdh,09fh,059h,03ah,002h,0c0h,0e6h,020h,03eh,010h,0cah,0b1h,054h,0cdh	; 5560  NW..Y:... >...T.
	defb 061h,056h,03eh,078h,0c3h,0b1h,054h,0cdh,080h,044h,03ah,05fh,0c0h,0b7h,0c0h,03eh	; 5570  aV>x..T..D:_...>
	defb 0cdh,0cdh,012h,049h,0cdh,012h,049h,0c3h,0deh,054h,03ah,060h,0c0h,0b7h,028h,01dh	; 5580  ...I..I..T:`..(.
	defb 03ah,090h,0c0h,0b7h,028h,012h	; 5590

; ======================================================================
; CODIGO 0x5596..0x56a4  (270 bytes)
; ======================================================================


cambia_de_jugador:		; Intercambia los 0x30 bytes de 0xC060 con los de 0xC090 y da la vuelta al bit del turno
	ld hl,0c060h		;5596   ; Se cambian los 0x30 bytes de estado de los dos jugadores
	ld de,0c090h		;5599
	ld b,030h		;559c
	call cambia_b_bytes		;559e
	ld hl,0c002h		;55a1
	ld a,(hl)			;55a4
	xor 080h		;55a5   ; Y el bit 7 de 0xC002 se invierte: cambia el turno
	ld (hl),a			;55a7
L_55A8:
	ld a,004h		;55a8   ; Estado 4: a montar la fase
	jp L_549B		;55aa
L_55AD:
	ld a,0cah		;55ad   ; El sonido 0xCA: el final de la partida
	call mira_si_hay_sonido		;55af
	xor a			;55b2
	jp espera_treinta_y_dos_y_estado		;55b3
estado_7:		; El final: espera al sonido y, si se ha pedido continuar, devuelve tres naves y sigue
	djnz estado_7_sub1		;55b6
	call mira_si_se_pide_continuar		;55b8
	ld a,(0d2c0h)		;55bb   ; Hasta que 0xD200 no calle, no se sigue
	or a			;55be
	ret nz			;55bf
	ld a,(0c06fh)		;55c0   ; 0xC06F: se ha pedido continuar
	and a			;55c3
	jr z,L_55DF		;55c4
	ld hl,0c05bh		;55c6
	ld a,(0c002h)		;55c9   ; El bit 7 de 0xC002 dice de que jugador es el marcador
	and 080h		;55cc
	jr z,L_55D2		;55ce
	ld l,057h		;55d0
L_55D2:
	xor a			;55d2   ; Los cuatro bytes del marcador, a cero
	ld (hl),a			;55d3
	inc l			;55d4
	ld (hl),a			;55d5
	inc l			;55d6
	ld (hl),a			;55d7
	inc l			;55d8
	ld (hl),a			;55d9
	ld a,003h		;55da   ; Y tres naves otra vez
	ld (0c060h),a		;55dc   ; DISCO: cambia en estado_7; en el cartucho, `ld (0e060h),a / ld a,(0e090h) / or a`
L_55DF:
	ld a,(0c090h)		;55df   ; Si al otro jugador le quedan, se cambia el turno
	or a			;55e2
	jr nz,cambia_de_jugador		;55e3
	ld a,(0c06fh)		;55e5
	and a			;55e8
	jr nz,L_55A8		;55e9
	ld hl,0c002h		;55eb   ; Y si no, se apaga el bit 6 de 0xC002 y a la presentacion
	ld a,(hl)			;55ee
	and 0bfh		;55ef
	ld (hl),a			;55f1
	jp busca_el_otro_cartucho		;55f2
estado_7_sub1:		; Escribe el rotulo de 0x5961 y se queda esperando a que se pida continuar
	call baja_la_cortinilla		;55f5   ; Con el mando sin tocar, se sale por p
	ret p			;55f8
	call carga_el_marcador_en_dos_tercios		;55f9
	ld de,05961h		;55fc
	call escribe_caracteres		;55ff
	call escribe_el_turno		;5602
	call escribe_los_rotulos		;5605
	xor a			;5608
	ld (0c06fh),a		;5609
	jp L_54B1		;560c
mira_si_se_pide_continuar:		; El bit 1 de la fila 7 del teclado: al pulsarlo, 0xC06F a uno y se borra el rotulo de 0x596E
	ld a,007h		;560f
	call 00141h		;5611   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT de la fila 7
	bit 1,a		;5614   ; Sin pulsar, el bit esta a uno
	ret nz			;5616
	ld a,001h		;5617
	ld (0c06fh),a		;5619   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,0596eh		;561c
	jp borra_caracteres		;561f
L_5622:
	call lee_el_mando_sin_guardar		;5622
	ld hl,0c051h		;5625   ; 0xC051 y 0xC052: lo que se ha pulsado en la presentacion
	call lo_recien_pulsado		;5628
	or a			;562b
	ret z			;562c
	ld hl,0c004h		;562d
	ld (hl),000h		;5630
	ld l,(hl)			;5632
	ld de,0c052h		;5633
	ld b,(hl)			;5636
	djnz L_5652		;5637
	and 030h		;5639   ; Los bits 4 y 5: uno o dos jugadores
	jr z,L_565C		;563b
	ld a,(de)			;563d   ; A un jugador, 0x40 en 0xC002; a dos, 0x60
	or a			;563e
	ld a,040h		;563f
	jr z,L_5645		;5641
	ld a,060h		;5643
L_5645:
	ld (0c002h),a		;5645   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),003h		;5648   ; Estado 3
	inc hl			;564a
	ld c,000h		;564b
	ld (hl),c			;564d
	dec c			;564e
	jp L_5CC1		;564f
L_5652:
	ld (hl),001h		;5652   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin eleccion, el sonido 0xCD
	ld a,0cdh		;5654
	call mira_si_hay_sonido		;5656
	jp L_5C87		;5659
L_565C:
	ld a,(de)			;565c   ; Y el bit de 0xC052 se invierte: cambia lo elegido
	xor 001h		;565d
	ld (de),a			;565f
	ret			;5660
escribe_el_turno:		; Con dos jugadores, el rotulo de 0x594B o el de 0x5956 segun de quien sea el turno
	ld a,(0c002h)		;5661
	bit 5,a		;5664   ; Bit 5 de 0xC002: solo con dos jugadores
	ret z			;5666
	ld de,0594bh		;5667
	and 080h		;566a   ; Y el bit 7 dice cual de los dos
	jr z,L_5671		;566c
	ld de,05956h		;566e
L_5671:
	jp escribe_caracteres		;5671
L_5674:
	ld hl,0c057h		;5674   ; Los 0xFA9 bytes desde 0xC057, a cero
	ld bc,00fa9h		;5677
	ld d,h			;567a
	ld e,l			;567b
	inc e			;567c
	ld (hl),000h		;567d
	ldir		;567f
	ld hl,056a4h		;5681   ; Tres naves y el aviso, de 0x56A4
	ld de,0c060h		;5684   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld bc,00002h		;5687
	ldir		;568a
	ld hl,00010h		;568c   ; 0x0010 en 0xE067: el primer premio de nave
	ld (0c067h),hl		;568f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c002h)		;5692   ; Con dos jugadores...
	and 020h		;5695
	ret z			;5697
	ld hl,0c060h		;5698   ; ...los 0x30 bytes de estado se copian tambien al segundo
	ld de,0c090h		;569b
	ld bc,00030h		;569e
	ldir		;56a1
	ret			;56a3

; ----------------------------------------------------------------------
; DATOS dos_bytes_a_e060: Dos bytes (0x03, 0x01) que 0x5681 copia a 0xE060 con
;   LDIR.
;   0x56a4..0x56a6  (2 bytes)
DATA_dos_bytes_a_e060:
	defb 003h,001h	; 56a4

; ======================================================================
; CODIGO 0x56a6..0x57f5  (335 bytes)
; ======================================================================


baja_la_cortinilla:		; Baja 0xC004 y, por cada cuadro, borra una fila de la pantalla de abajo arriba; sale con signo cuando se acaba
	ld hl,0c004h		;56a6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec (hl)			;56a9   ; Al llegar por debajo de cero, se acabo la cortinilla
	ret m			;56aa
	ld a,(hl)			;56ab
	ld h,038h		;56ac   ; La fila sale de 0xC004 al reves: 0x1F menos la cuenta
	xor 01fh		;56ae
	ld l,a			;56b0
	ld b,016h		;56b1   ; Veintidos filas de alto
	ld a,(0c000h)		;56b3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En el estado 2 son veinticuatro
	cp 002h		;56b6
	jr nz,L_56BC		;56b8
	ld b,018h		;56ba
L_56BC:
	xor a			;56bc
	ld de,00020h		;56bd   ; 0x20: la fila siguiente
L_56C0:
	call 0004dh		;56c0   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;56c3
	djnz L_56C0		;56c4
quita_los_sprites_de_la_pantalla:		; Escribe 0xD0 en la VRAM 0x3B00: el atributo que le dice al VDP que ahi se acaban los sprites.
	ld hl,03b00h		;56c6
	ld a,0d0h		;56c9
	call 0004dh		;56cb   ; BIOS WRTVRM - Writes data in VRAM
	xor a			;56ce
	ret			;56cf
suma_a_la_puntuacion:		; Suma en BCD (lleva `daa`) sobre el marcador del jugador que dice 0xC002.
	ld a,(0c002h)		;56d0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El bit 6 de 0xC002 dice si hay partida
	add a,a			;56d3
	ret p			;56d4
	ld hl,0c05ch		;56d5
	jr nc,L_56DC		;56d8
	ld l,058h		;56da
L_56DC:
	ld a,(hl)			;56dc
	add a,e			;56dd
	daa			;56de   ; El `daa`: la puntuacion va en BCD, tres bytes
	ld (hl),a			;56df
	inc l			;56e0
	ld a,(hl)			;56e1
	adc a,d			;56e2
	daa			;56e3
	ld (hl),a			;56e4
	inc hl			;56e5
	ld a,(hl)			;56e6
	adc a,000h		;56e7
	daa			;56e9
	ld (hl),a			;56ea
	jr nc,L_56F7		;56eb
	ld hl,09999h		;56ed   ; Pasados los seis nueves, se clava en 999999
	ld (0c054h),hl		;56f0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (0c055h),hl		;56f3
	ret			;56f6
L_56F7:
	ld d,(hl)			;56f7
	dec l			;56f8
	ld e,(hl)			;56f9
	ld hl,(0c067h)		;56fa   ; 0xC067 es el proximo premio de nave
	ex de,hl			;56fd
	rst 20h			;56fe   ; DCOMPR: compara la puntuacion con el premio
	jr c,L_5714		;56ff
	ld a,010h		;5701   ; 0x1000 mas en BCD: el premio siguiente
	add a,e			;5703
	daa			;5704
	ld e,a			;5705
	ld a,d			;5706
	adc a,000h		;5707
	daa			;5709
	ld d,a			;570a
	jr c,$+5		;570b
	ld (0c067h),de		;570d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call regala_una_nave		;5711
L_5714:
	ld a,(0c002h)		;5714   ; Y de aqui abajo, el record
	add a,a			;5717
	ld hl,0c05eh		;5718
	jr nc,L_571F		;571b
	ld l,05ah		;571d
L_571F:
	ld b,003h		;571f   ; Tres bytes, del mas alto al mas bajo
	ld de,0c056h		;5721   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,l			;5724
L_5725:
	ld a,(de)			;5725   ; Si la puntuacion pasa al record...
	sub (hl)			;5726
	jr c,L_572F		;5727
	ret nz			;5729
	dec l			;572a
	dec e			;572b
	djnz L_5725		;572c
	ret			;572e
L_572F:
	ld l,c			;572f   ; ...el record se copia entero
	ld bc,00003h		;5730
	ld e,056h		;5733
	lddr		;5735
	ret			;5737
regala_una_nave:		; Sube una nave en BCD, y si no hay explosion en marcha suena el aviso
	ld hl,0c060h		;5738   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;573b   ; Una mas, en BCD
	add a,001h		;573c
	daa			;573e
	ret c			;573f   ; Pasadas las noventa y nueve no se regala nada
	ld (hl),a			;5740
	ld a,(0c1d0h)		;5741   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con explosion en marcha, no suena
	and a			;5744
	ret nz			;5745
	ld a,015h		;5746   ; El sonido 0x15
	call mira_si_hay_sonido		;5748
	jp pinta_las_naves		;574b
escribe_los_rotulos:		; Escribe con 0x48CC los mensajes de 0x58F9, 0x590C y 0x5911.
	ld de,058f9h		;574e
	call escribe_caracteres		;5751
	ld a,(0c002h)		;5754   ; El bit 7 de 0xC002 elige entre el rotulo 1P y el 2P
	ld de,0590ch		;5757
	add a,a			;575a
	jr nc,L_5760		;575b
	ld de,05911h		;575d
L_5760:
	call escribe_caracteres		;5760
	call pinta_las_naves		;5763
	call pinta_el_medidor_de_mejoras		;5766
pinta_los_marcadores:		; El record en la fila 23 y el marcador del jugador que toque, tres bytes en BCD cada uno
	ld de,0c056h		;5769   ; 0xC056: el record
	ld hl,03af6h		;576c   ; Fila 23, columna 22
	call L_5780		;576f
	ld a,(0c002h)		;5772   ; Y el marcador del jugador de turno
	ld hl,03aeah		;5775
	ld de,0c05eh		;5778
	add a,a			;577b
	jr nc,L_5780		;577c
	ld e,05ah		;577e   ; 0xE05A si es el segundo
L_5780:
	ld b,003h		;5780
	jr escribe_las_cifras		;5782
pinta_las_naves:		; La cifra de las naves; con menos de diez se apaga la de las decenas
	ld hl,03ae3h		;5784   ; Fila 23, columna 3
	ld de,0c060h		;5787   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(de)			;578a
	ld b,001h		;578b
	and 0f0h		;578d   ; Con el nibble alto a cero solo se pinta una cifra
	jr nz,escribe_las_cifras		;578f   ; Fila 23, columna 3: la cifra de las naves
	call pon_escritura_vram		;5791
	exx			;5794
	ld a,c			;5795   ; El puerto de datos, que 0x487E dejo en el C alternativo
	exx			;5796
	ld c,a			;5797
	xor a			;5798
	out (c),a		;5799
	inc hl			;579b
	jr L_57AF		;579c
escribe_las_cifras:		; Saca los digitos BCD por el puerto de datos, del mas bajo al mas alto y de dos en dos por byte
	call pon_escritura_vram		;579e
	exx			;57a1
	ld a,c			;57a2
	exx			;57a3   ; Y la misma cuenta para las cifras del marcador
	ld c,a			;57a4
L_57A5:
	ld a,(de)			;57a5   ; El nibble alto...
	rra			;57a6
	rra			;57a7
	rra			;57a8
	rra			;57a9
	and 00fh		;57aa
	inc a			;57ac
	out (c),a		;57ad
L_57AF:
	ld a,(de)			;57af   ; ...y el bajo
	and 00fh		;57b0
	inc a			;57b2   ; Mas uno: el caracter del cero no es el 0
	out (c),a		;57b3
	dec de			;57b5
	djnz L_57A5		;57b6
	ret			;57b8
pinta_el_medidor_de_mejoras:		; Las seis casillas del medidor de la fila 22, cada una con sus cuatro caracteres
	ld hl,03ac4h		;57b9   ; Fila 22, columna 4
	call pon_escritura_vram		;57bc
	ld hl,0c131h		;57bf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Seis casillas desde 0xC131
	ld bc,00601h		;57c2
L_57C5:
	push bc			;57c5   ; Seis casillas del medidor
	call pinta_una_casilla_del_medidor		;57c6
	pop bc			;57c9
	inc c			;57ca
	djnz L_57C5		;57cb
	ret			;57cd
pinta_una_casilla_del_medidor:		; Los cuatro caracteres de esa casilla, apagados o encendidos, y en otro juego si es la elegida
	ld a,c			;57ce
	add a,a			;57cf   ; Por ocho: ocho bytes por casilla
	add a,a			;57d0
	add a,a			;57d1
	ld de,l57edh		;57d2
	call suma_a_a_de		;57d5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_57D8:
	ld a,(hl)			;57d8
	inc hl			;57d9
	and a			;57da   ; Con el byte a cero, la casilla va apagada
	jr z,L_57E0		;57db
	ld de,05825h		;57dd
L_57E0:
	ld a,(0c130h)		;57e0   ; Y 0xC130 dice cual esta elegida: esa lleva los otros cuatro
	cp c			;57e3
	jr nz,L_57EA		;57e4
	inc de			;57e6
	inc de			;57e7
	inc de			;57e8
	inc de			;57e9
L_57EA:
	ld b,004h		;57ea   ; Cuatro caracteres por casilla
L_57EC:
	ld a,(de)			;57ec
L_57ED:
	exx			;57ed   ; El caracter, por el puerto de datos
	out (c),a		;57ee
	exx			;57f0
	inc de			;57f1
	djnz L_57EC		;57f2
	ret			;57f4

; ----------------------------------------------------------------------
; DATOS pares_de_5709 (tramo): Filas de ocho bytes que 0x57D2 indexa con el
;   valor por ocho.
;   0x57f5..0x5825  (48 bytes)  de 0x57ed..0x5825 (56 bytes)
DATA_pares_de_5709_57F5:
	defb 015h,016h,017h,018h,02ch,02dh,02eh,02fh	; 57f5  ....,-./
	defb 019h,01ah,01bh,01ch,030h,031h,032h,033h	; 57fd  ....0123
	defb 01dh,01eh,01fh,020h,034h,035h,036h,037h	; 5805  ... 4567
	defb 021h,022h,023h,024h,038h,039h,03ah,03bh	; 580d  !"#$89:.
	defb 025h,026h,027h,028h,03ch,03dh,03eh,03fh	; 5815  %&'(<=>?
	defb 02bh,029h,02ah,02bh,042h,040h,041h,042h	; 581d  +)*+B@AB

; ----------------------------------------------------------------------
; DATOS fila_alternativa: La fila de ocho bytes a la que 0x56C1 del cartucho
;   cambia cuando el byte anterior no es cero.
;   0x5825..0x582d  (8 bytes)
DATA_fila_alternativa:
	defb 02bh,02bh,02bh,00ch,042h,042h,042h,042h	; 5825  +++.BBBB

; ======================================================================
; CODIGO 0x582d..0x5885  (88 bytes)
; ======================================================================


cambia_b_bytes:		; Intercambia B bytes entre HL y DE, uno a uno
	ld c,(hl)			;582d   ; B bytes, uno a uno
	ld a,(de)			;582e
	ld (hl),a			;582f
	ld a,c			;5830
	ld (de),a			;5831
	inc hl			;5832
	inc de			;5833
	djnz cambia_b_bytes		;5834
	ret			;5836
casilla_a_direccion_de_ram:		; De la casilla de pantalla que hay en HL saca la direccion del mapa en RAM: fila por 0x20 mas columna, sobre 0xCD00
	ld a,l			;5837
	rra			;5838
	rra			;5839
	rra			;583a
	rra			;583b
	rr h		;583c   ; Cuatro desplazamientos de HL entero: se parte por dieciseis
	rra			;583e
	rr h		;583f
	rra			;5841
	rr h		;5842
	ld l,h			;5844
	and 003h		;5845   ; Los dos bits que quedan...
	add a,0cdh		;5847   ; DISCO: 33 bytes distintos del cartucho, con bytes de mas o de menos (tras casilla_a_direccion_de_ram)
	ld h,a			;5849
	ret			;584a
L_584B:
	ld a,001h		;584b
	ld (0d701h),a		;584d
	ld a,0b8h		;5850
	ld (0c043h),a		;5852
	ld e,a			;5855
	ld a,007h		;5856
	call 00093h		;5858   ; BIOS WRTPSG - Writes data to PSG-register
	call arranca_sonido		;585b
	call L_4073		;585e
	xor a			;5861
	ld (0d701h),a		;5862
	ld a,0cdh		;5865   ; El sonido 0xCD
	call mira_si_hay_sonido		;5867
	ld hl,00000h		;586a   ; Los 0x4000 bytes de la VRAM, a cero
	ld bc,04000h		;586d
	xor a			;5870
	call 00056h		;5871   ; BIOS FILVRM - Fills VRAM with value

; ----------------------------------------------------------------------
; EL CARTUCHO LE DA LA VUELTA AL MAPA DE LA VRAM
; Los ocho bytes de 0x5885 son 0x02, 0xE2, 0x0E, 0x7F, 0x07, 0x76, 0x03 y
; 0xE4, y no dejan la VRAM donde la deja la BIOS. El registro 4 vale 0x07,
; asi que los PATRONES viven en 0x2000; el 3 vale 0x7F, asi que los
; COLORES viven en 0x0000 -justo al reves de lo normal-; el 2 vale 0x0E,
; que pone la tabla de nombres en 0x3800; el 5 vale 0x76, que pone los
; atributos de sprite en 0x3B00, pegados detras de los nombres; y el 6
; vale 0x03, que pone los patrones de sprite en 0x1800. Quien lea las
; direcciones de este listado esperando el reparto de la BIOS se
; equivocara en todas.
; ----------------------------------------------------------------------
programa_el_vdp:		; Los ocho valores de 0x5885 a los registros 0 a 7, con WRTVDP
	ld hl,05885h		;5874
	ld d,008h		;5877   ; Ocho registros
	ld c,000h		;5879
L_587B:
	ld b,(hl)			;587b   ; el valor del registro
	call 00047h		;587c   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	inc hl			;587f
	inc c			;5880   ; el siguiente
	dec d			;5881
	jr nz,L_587B		;5882
	ret			;5884

; ----------------------------------------------------------------------
; DATOS registros_del_vdp: Los ocho valores con los que 0x5874 programa los
;   registros 0 a 7 del VDP, uno detras de otro, llamando a WRTVDP (0x0047)
;   con B = el valor y C = el numero de registro. Salen de ahi: patrones en
;   0x2000, colores en 0x0000, nombres en 0x3800, atributos de sprite en
;   0x3B00 y patrones de sprite en 0x1800.
;   0x5885..0x588d  (8 bytes)
DATA_registros_del_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0e4h	; 5885  .....v..

; ======================================================================
; CODIGO 0x588d..0x58e8  (91 bytes)
; ======================================================================


pon_el_color_del_borde:		; Escribe B en el registro 7 del VDP: el color del borde y del fondo
	ld c,007h		;588d
	jp L_4003		;588f
lee_el_mando:		; Junta joystick y teclado en 0xC009 y deja en 0xC008 lo que acaba de pulsarse
	call junta_joystick_y_teclado		;5892   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,0c009h		;5895
lo_recien_pulsado:		; Guarda lo de ahora y, con un xor y un and, deja en el byte de al lado solo lo que acaba de bajar
	ld c,(hl)			;5898   ; Lo que ha cambiado y esta puesto: lo recien pulsado
	ld (hl),a			;5899
	xor c			;589a
	and (hl)			;589b
	dec hl			;589c
	ld (hl),a			;589d
	ret			;589e
lee_el_mando_sin_guardar:		; Lo mismo pero sin apuntarlo: se usa desde la vuelta de los estados
	ld e,08fh		;589f
	call lee_el_joystick		;58a1
	and 03fh		;58a4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Los seis bits bajos: cuatro flechas y dos disparos
	jr L_58AF		;58a6
junta_joystick_y_teclado:		; Lee el joystick del puerto 1 por el PSG y le suma las teclas de las filas 4 y 8, corridas hasta los mismos bits
	ld e,08fh		;58a8
	call lee_el_joystick		;58aa
	and 03fh		;58ad
L_58AF:
	push af			;58af
	ld a,004h		;58b0
	call 00141h		;58b2   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT de la fila 4
	cpl			;58b5
	and 00ch		;58b6   ; Sus bits 2 y 3
	ld e,a			;58b8
	jr z,junta_la_fila_ocho		;58b9
	ld e,020h		;58bb
junta_la_fila_ocho:		; Coge de la fila 8 del teclado las flechas y el espacio y las corre hasta los bits del joystick
	ld a,008h		;58bd   ; SNSMAT de la fila 8
	call 00141h		;58bf   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | Y la fila 8, la de las flechas y el espacio
	cpl			;58c2
	rrca			;58c3   ; Corrida dos veces: los bits caen donde el joystick
	rrca			;58c4
	ld b,a			;58c5
	and 004h		;58c6   ; El bit del espacio
	or e			;58c8
	ld c,a			;58c9
	ld a,b			;58ca
	rrca			;58cb
	rrca			;58cc
	ld b,a			;58cd
	and 018h		;58ce   ; Las dos flechas de en medio
	or c			;58d0
	ld c,a			;58d1
	ld a,b			;58d2
	rrca			;58d3
	and 003h		;58d4   ; Y las otras dos
	or c			;58d6
	pop bc			;58d7
	or b			;58d8
	ret			;58d9
lee_el_joystick:		; El registro 15 del PSG elige el puerto y el 14 lo lee; llega al reves, y por eso el cpl
	ld a,00fh		;58da
	call 00093h		;58dc   ; BIOS WRTPSG - Writes data to PSG-register | El 15 elige el puerto
	ld a,00eh		;58df
	di			;58e1
	call 00096h		;58e2   ; BIOS RDPSG - Reads value from PSG-register | Y el 14 trae las flechas y los disparos
	ei			;58e5
	cpl			;58e6   ; Un cpl: en el PSG lo pulsado es un cero
	ret			;58e7

; ----------------------------------------------------------------------
; DATOS mensajes: Los textos de la pantalla, con SUS PROPIOS CODIGOS DE
;   CARACTER: 0x00 es el espacio, 0x10 a 0x19 son las cifras 0 a 9 y 0x21 a
;   0x3A las letras (o sea, ASCII menos 0x20). Se leen con dos rutinas
;   distintas, y las dos empiezan cogiendo del propio flujo la direccion de
;   VRAM: 0x48CC escribe caracter a caracter (0xFE = viene otra direccion,
;   0xFF = fin) y 0x48E7 los descomprime con el formato de 0x48ED. Por ahi
;   salen "software", "konami", "1986", "play select", "1 player", "2
;   players", "player 1", "player 2", "game over" y "continue". Cada mensaje
;   empieza donde lo pide su llamador: 0x58E8 (0x52E2 del cartucho,
;   comprimido), 0x58F9 (0x5632 del cartucho), 0x590C (0x563B del cartucho),
;   0x5911 (0x5641 del cartucho), 0x5916 (0x5BCA del cartucho), 0x5933 (0x538A
;   del cartucho), 0x593D (0x538F del cartucho), 0x5948 (0x5BF1 del cartucho),
;   0x594B (0x53B8 del cartucho y 0x554B del cartucho), 0x5956 (0x5552 del
;   cartucho) y 0x5961 (0x54E0 del cartucho).
;   0x58e8..0x597c  (148 bytes)
DATA_mensajes:
	defb 04ah,039h,00ch,05ah,080h,06ch,039h,088h,033h,02fh,026h,034h,037h,021h,032h,025h	; 58e8  J9.Z.l9.3/&47!2%
	defb 000h,0f3h,03ah,00eh,00fh,0feh,0e2h,03ah,00bh,0feh,0f0h,03ah,001h,001h,0feh,0fch	; 58f8  ..:....:...:....
	defb 03ah,001h,001h,0ffh,0e7h,03ah,002h,012h,0ffh,0e7h,03ah,003h,012h,0ffh,04ah,039h	; 5908  :....:....:...J9
	defb 01ah,02bh,02fh,02eh,021h,02dh,029h,000h,011h,019h,018h,016h,0feh,0cbh,039h,030h	; 5918  .+/.!-).......90
	defb 02ch,021h,039h,000h,033h,025h,02ch,025h,023h,034h,0feh,02dh,03ah,011h,030h,02ch	; 5928  ,!9.3%,%#4.-:.0,
	defb 021h,039h,025h,032h,0ffh,06dh,03ah,012h,030h,02ch,021h,039h,025h,032h,033h,0ffh	; 5938  !9%2.m:.0,!9%23.
	defb 01bh,01ch,0ffh,00ch,039h,030h,02ch,021h,039h,025h,032h,000h,011h,0ffh,00ch,039h	; 5948  ....90,!9%2....9
	defb 030h,02ch,021h,039h,025h,032h,000h,012h,0ffh,04bh,039h,027h,021h,02dh,025h,000h	; 5958  0,!9%2...K9'!-%.
	defb 000h,02fh,036h,025h,032h,0feh,08bh,039h,023h,02fh,02eh,034h,029h,02eh,035h,025h	; 5968  ./6%2..9#/.4).5%
	defb 000h,026h,015h,0ffh	; 5978

; ======================================================================
; CODIGO 0x597c..0x5a28  (172 bytes)
; ======================================================================


carga_el_marcador:		; Vuelca en la VRAM 0x2080 y 0x2100 los patrones de 0x5A31 y 0x5A99, por los tres tercios.
	ld de,05a31h		;597c   ; Los 104 bytes de 0x5A31: las cifras y las letras del marcador
	ld hl,02080h		;597f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld bc,00068h		;5982
	call vuelca_tres_tercios		;5985
	ld de,05a99h		;5988   ; Y los 216 de 0x5A99, que son el resto de la fuente
	ld hl,02100h		;598b
	ld bc,000d8h		;598e
	call vuelca_tres_tercios		;5991
	ld a,0f0h		;5994   ; 0xF0 en 0x158 casillas de color: blanco sobre transparente
	ld hl,00080h		;5996
	ld bc,00158h		;5999
	jp llena_tres_tercios		;599c
carga_el_marcador_en_dos_tercios:		; Lo mismo que 0x597C pero solo en el primero y el segundo tercio, y esta vez de uno en uno
	ld de,05a31h		;599f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,02080h		;59a2
	ld bc,00068h		;59a5
	call vuelca_a_vram		;59a8
	ld de,05a99h		;59ab
	ld hl,02100h		;59ae
	ld bc,000d8h		;59b1
	call vuelca_a_vram		;59b4
	ld a,0f0h		;59b7
	ld hl,00080h		;59b9
	ld bc,00158h		;59bc
	call 00056h		;59bf   ; BIOS FILVRM - Fills VRAM with value
	ld de,05a31h		;59c2   ; Y otra vez en el segundo tercio, en 0x2880
	ld hl,02880h		;59c5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld bc,00068h		;59c8
	call vuelca_a_vram		;59cb
	ld de,05a99h		;59ce
	ld hl,02900h		;59d1
	ld bc,000d8h		;59d4
	call vuelca_a_vram		;59d7
	ld a,0f0h		;59da
	ld hl,00880h		;59dc
	ld bc,00158h		;59df
	jp 00056h		;59e2   ; BIOS FILVRM - Fills VRAM with value
carga_la_fuente_de_la_fase:		; Deja en blanco 0x90 casillas de color del tercer tercio y sube ahi las cifras y los nueve caracteres de 0x5A28
	ld hl,01008h		;59e5   ; 0x50 casillas de color a blanco...
	ld bc,00050h		;59e8
	ld a,0f0h		;59eb
	call 00056h		;59ed   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01068h		;59f0   ; ...y 0x40 mas
	ld bc,00040h		;59f3
	ld a,0f0h		;59f6
	call 00056h		;59f8   ; BIOS FILVRM - Fills VRAM with value
	ld de,05a31h		;59fb   ; Las cifras, en la VRAM 0x3008
	ld hl,03008h		;59fe   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld bc,00050h		;5a01
	call vuelca_a_vram		;5a04
	ld hl,03068h		;5a07   ; Y de aqui abajo, los caracteres sueltos de la lista de 0x5A28
	call pon_escritura_vram		;5a0a
	exx			;5a0d
	ld hl,05a28h		;5a0e
sube_los_caracteres_sueltos:		; Por cada numero de la lista, sus ocho bytes de 0x5A99; el 0x00 la acaba
	ld a,(hl)			;5a11
	inc hl			;5a12
	and a			;5a13   ; El 0x00 acaba la lista
	ret z			;5a14
	add a,a			;5a15   ; Por ocho: ocho bytes por caracter
	add a,a			;5a16
	add a,a			;5a17
	ld de,05a99h		;5a18
	call suma_a_a_de		;5a1b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,008h		;5a1e   ; Ocho bytes por el puerto de datos
L_5A20:
	ld a,(de)			;5a20
	inc de			;5a21
	out (c),a		;5a22
	djnz L_5A20		;5a24
	jr sube_los_caracteres_sueltos		;5a26

; ----------------------------------------------------------------------
; DATOS orden_de_dibujo: Nueve bytes que 0x58E3 del cartucho recorre despues
;   de poner la VRAM en 0x3068.
;   0x5a28..0x5a31  (9 bytes)
DATA_orden_de_dibujo:
	defb 007h,008h,009h,00dh,00fh,010h,012h,016h,000h	; 5a28  .........

; ----------------------------------------------------------------------
; DATOS patrones_2080: Ciento cuatro bytes en crudo que 0x585A del cartucho
;   pasa a 0x4898 con HL=0x2080: se copian a los tres tercios.
;   0x5a31..0x5a99  (104 bytes)
DATA_patrones_2080:
	defb 000h,01ch,022h,063h,063h,063h,022h,01ch	; 5a31  .."ccc".
	defb 000h,018h,038h,018h,018h,018h,018h,07eh	; 5a39  ..8....~
	defb 000h,03eh,063h,003h,00eh,03ch,070h,07fh	; 5a41  .>c..<p.
	defb 000h,03eh,063h,003h,00eh,003h,063h,03eh	; 5a49  .>c...c>
	defb 000h,00eh,01eh,036h,066h,066h,07fh,006h	; 5a51  ...6ff..
	defb 000h,07fh,060h,07eh,063h,003h,063h,03eh	; 5a59  ..`~c.c>
	defb 000h,03eh,063h,060h,07eh,063h,063h,03eh	; 5a61  .>c`~cc>
	defb 000h,07fh,063h,006h,00ch,018h,018h,018h	; 5a69  ..c.....
	defb 000h,03eh,063h,063h,03eh,063h,063h,03eh	; 5a71  .>cc>cc>
	defb 000h,03eh,063h,063h,03fh,003h,063h,03eh	; 5a79  .>cc?.c>
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; 5a81  <B....B<
	defb 0c0h,060h,078h,07eh,0bfh,0bfh,07fh,0f0h	; 5a89  .`x~....
	defb 000h,000h,000h,000h,0e0h,0feh,080h,000h	; 5a91  ........

; ----------------------------------------------------------------------
; DATOS patrones_2100: Doscientos diecisiete bytes en crudo que 0x5866 del
;   cartucho pasa a 0x4898 con HL=0x2100.
;   0x5a99..0x5b71  (216 bytes)
DATA_patrones_2100:
	defb 000h,000h,000h,000h,07eh,000h,000h,000h	; 5a99  ....~...
	defb 000h,01ch,036h,063h,063h,07fh,063h,063h	; 5aa1  ..6cc.cc
	defb 000h,07eh,063h,063h,07eh,063h,063h,07eh	; 5aa9  .~cc~cc~
	defb 000h,03eh,063h,060h,060h,060h,063h,03eh	; 5ab1  .>c```c>
	defb 000h,07ch,066h,063h,063h,063h,066h,07ch	; 5ab9  .|fcccf|
	defb 000h,07fh,060h,060h,07eh,060h,060h,07fh	; 5ac1  ..``~``.
	defb 000h,07fh,060h,060h,07eh,060h,060h,060h	; 5ac9  ..``~```
	defb 000h,03eh,063h,060h,067h,063h,063h,03fh	; 5ad1  .>c`gcc?
	defb 000h,063h,063h,063h,07fh,063h,063h,063h	; 5ad9  .ccc.ccc
	defb 000h,03ch,018h,018h,018h,018h,018h,03ch	; 5ae1  .<.....<
	defb 000h,01fh,006h,006h,006h,006h,066h,03ch	; 5ae9  ......f<
	defb 000h,063h,066h,06ch,078h,07ch,06eh,067h	; 5af1  .cflx|ng
	defb 000h,060h,060h,060h,060h,060h,060h,07fh	; 5af9  .``````.
	defb 000h,063h,077h,07fh,07fh,06bh,063h,063h	; 5b01  .cw..kcc
	defb 000h,063h,073h,07bh,07fh,06fh,067h,063h	; 5b09  .cs{.ogc
	defb 000h,03eh,063h,063h,063h,063h,063h,03eh	; 5b11  .>ccccc>
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h	; 5b19  .~ccc~``
	defb 000h,03eh,063h,063h,063h,06fh,066h,03dh	; 5b21  .>cccof=
	defb 000h,07eh,063h,063h,062h,07ch,066h,063h	; 5b29  .~ccb|fc
	defb 000h,03eh,063h,060h,03eh,003h,063h,03eh	; 5b31  .>c`>.c>
	defb 000h,07eh,018h,018h,018h,018h,018h,018h	; 5b39  .~......
	defb 000h,063h,063h,063h,063h,063h,063h,03eh	; 5b41  .cccccc>
	defb 000h,063h,063h,063h,063h,036h,01ch,008h	; 5b49  .cccc6..
	defb 000h,063h,063h,06bh,06bh,07fh,077h,022h	; 5b51  .cckk.w"
	defb 000h,063h,076h,03ch,01ch,01eh,037h,063h	; 5b59  .cv<..7c
	defb 000h,066h,066h,07eh,03ch,018h,018h,018h	; 5b61  .ff~<...
	defb 000h,07fh,007h,00eh,01ch,038h,070h,07fh	; 5b69  .....8p.

; ======================================================================
; CODIGO 0x5b71..0x5bc5  (84 bytes)
; ======================================================================


arranca_la_cortinilla_del_logo:		; 0x0E pasos en 0xC00A y el cursor en la fila 21, columna 10: por ahi empieza a subir el logotipo
	ld a,00eh		;5b71
	ld (0c00ah),a		;5b73   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Catorce filas
	ld hl,03aaah		;5b76   ; Fila 21, columna 10
	ld (0c00eh),hl		;5b79
	jp L_4000		;5b7c
presentacion:		; Descomprime el logotipo de 0x5BC5 en los tres tercios de la VRAM 0x6200 y deja sus 0xD8 colores en blanco
	ld de,05bc5h		;5b7f
	ld hl,06200h		;5b82
	call descomprime_tres_tercios		;5b85
	ld hl,00200h		;5b88
	ld bc,000d8h		;5b8b
	ld a,0f0h		;5b8e   ; 0xF0: blanco sobre transparente
	jp llena_tres_tercios		;5b90
sube_el_logotipo:		; Una fila mas arriba por llamada: pinta las tres tiras de caracteres del logotipo y borra la de debajo
	ld hl,(0c00eh)		;5b93   ; DISCO: cambia en sube_el_logotipo; en el cartucho, `ld hl,(0e00eh) / ld de,0ffe0h / add hl,de`
	ld de,0ffe0h		;5b96
	add hl,de			;5b99
	ld (0c00eh),hl		;5b9a
	ld a,040h		;5b9d   ; Tres caracteres arriba, doce en medio y doce abajo
	ld b,003h		;5b9f
	call tira_de_caracteres		;5ba1
	ld bc,00b0ch		;5ba4
	call tira_de_caracteres		;5ba7
	ld b,c			;5baa
	call tira_de_caracteres		;5bab
	xor a			;5bae
	call 00056h		;5baf   ; BIOS FILVRM - Fills VRAM with value | Y ceros debajo, que borran lo que dejo la vuelta anterior
	ld hl,0c00ah		;5bb2   ; 0xC00A cuenta las catorce filas
	dec (hl)			;5bb5
	ret			;5bb6
tira_de_caracteres:		; B caracteres consecutivos desde A, y luego baja una fila
	push hl			;5bb7
L_5BB8:
	call 0004dh		;5bb8   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;5bbb
	inc a			;5bbc   ; El codigo de caracter sube con la columna
	djnz L_5BB8		;5bbd
	pop de			;5bbf
	ld hl,00020h		;5bc0   ; 0x20: la fila de abajo, para la llamada siguiente
	add hl,de			;5bc3
	ret			;5bc4

; ----------------------------------------------------------------------
; DATOS flujo_6200: Flujo comprimido que 0x5A54 del cartucho -la presentacion-
;   pasa a 0x48BC con HL=0x627E.
;   0x5bc5..0x5c5c  (151 bytes)
DATA_flujo_6200:
	defb 00fh,000h,001h,001h,006h,000h,082h,0ffh,0feh,008h,00fh,084h,0c3h,0c7h,0cfh,0dfh	; 5bc5  ................
	defb 003h,0ffh,089h,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,007h,007h,005h,000h,083h,003h	; 5bd5  ................
	defb 0cfh,0dfh,005h,000h,083h,0e1h,0f9h,07dh,005h,000h,083h,0efh,0ffh,0f7h,005h,000h	; 5be5  .......}........
	defb 083h,007h,08fh,09eh,005h,000h,083h,0f0h,0f8h,078h,005h,000h,083h,0f7h,0ffh,0fbh	; 5bf5  .........x......
	defb 005h,000h,08bh,08fh,0dfh,0f7h,00ch,01eh,01eh,00ch,000h,01eh,09eh,09eh,008h,00fh	; 5c05  ................
	defb 090h,0ffh,0ffh,0dfh,0cfh,0c7h,0c3h,0c1h,0c0h,007h,087h,0c7h,0efh,0ffh,0ffh,0ffh	; 5c15  ................
	defb 0fch,004h,0deh,084h,09eh,09fh,00fh,003h,005h,03dh,083h,07dh,0f9h,0e1h,008h,0e3h	; 5c25  .........=.}....
	defb 090h,0dch,0c0h,0c7h,0deh,0dch,0deh,0cfh,0c3h,03ch,07ch,0fch,03ch,03ch,07ch,0fch	; 5c35  .........<|.<<|.
	defb 0deh,008h,0f1h,008h,0e3h,008h,0deh,088h,038h,044h,0bah,0aah,0b2h,0aah,044h,038h	; 5c45  ........8D....D8
	defb 003h,000h,001h,0ffh,004h,000h,000h	; 5c55

; ======================================================================
; CODIGO 0x5c5c..0x5dbf  (355 bytes)
; ======================================================================


L_5C5C:
	xor a			;5c5c   ; DISCO: 49 bytes distintos del cartucho, con bytes de mas o de menos (tras monta_la_pantalla_del_titulo)
	ld (0d708h),a		;5c5d
	call carga_bancos_2b0		;5c60
	call L_405C		;5c63
	ld b,0e0h		;5c66   ; 0xE0 en el registro 7: borde negro
	call pon_el_color_del_borde		;5c68
	call borra_la_pantalla		;5c6b
	call carga_el_marcador		;5c6e
	ld de,09c57h		;5c71   ; Los patrones del titulo, en la VRAM 0x2468...
	ld hl,02468h		;5c74
	call descomprime_tres_tercios		;5c77
	ld de,09eabh		;5c7a   ; ...y sus colores, en la 0x0468
	ld hl,00468h		;5c7d
	call descomprime_tres_tercios		;5c80
	call L_4073		;5c83
	ret			;5c86
L_5C87:
	call L_5C5C		;5c87
	call L_405C		;5c8a
	ld de,09b3fh		;5c8d   ; ...y el de las demas maquinas
L_5C90:
	ld hl,03882h		;5c90   ; Fila 4, columna 2
	ld b,005h		;5c93   ; Cinco filas
L_5C95:
	push bc			;5c95
	call pon_escritura_vram		;5c96
	ld b,01ch		;5c99   ; Veintiocho caracteres por fila
L_5C9B:
	ld a,(de)			;5c9b   ; Veintiocho caracteres, por el puerto de datos
	inc de			;5c9c
	exx			;5c9d
	out (c),a		;5c9e
	exx			;5ca0
	djnz L_5C9B		;5ca1
	ld a,020h		;5ca3   ; 0x20: la fila de abajo
	call suma_a_a_hl		;5ca5   ; 0x20: la fila de abajo
	pop bc			;5ca8   ; DISCO: 18 bytes distintos del cartucho, con bytes de mas o de menos (tras escribe_el_panel_del_titulo)
	djnz L_5C95		;5ca9
	call L_4073		;5cab
	ld de,05916h		;5cae   ; Y encima, los dos rotulos de 0x5916
	call escribe_caracteres		;5cb1
	jp escribe_caracteres		;5cb4
parpadea_lo_elegido:		; Un bit de 0xC004 apaga y enciende el rotulo de la opcion elegida en la presentacion
	ld hl,0c004h		;5cb7
	bit 3,(hl)		;5cba   ; Bit 3 del contador: encendido y apagado
	ld c,0ffh		;5cbc
	jr nz,L_5CC1		;5cbe
	inc c			;5cc0
L_5CC1:
	ld hl,03a2ah		;5cc1   ; Fila 17, columna 10, y la de 0x40 mas abajo
	ld de,03a6ah		;5cc4
	ld a,(0c052h)		;5cc7   ; DISCO: 109 bytes distintos del cartucho, con bytes de mas o de menos (tras parpadea_lo_elegido) | 0xC052 dice cual de las dos esta elegida
	or a			;5cca
	jr z,L_5CCE		;5ccb
	ex de,hl			;5ccd
L_5CCE:
	push de			;5cce
	call L_5CD5		;5ccf
	pop hl			;5cd2
	ld c,000h		;5cd3
L_5CD5:
	ld de,05948h		;5cd5
	jp L_48D4		;5cd8
L_5CDB:
	nop			;5cdb
	call borra_la_pantalla		;5cdc
	call L_405C		;5cdf
	ld hl,02008h		;5ce2   ; Tres bloques de patrones, en 0x2008, 0x2808 y 0x3008
	ld de,08300h		;5ce5
	call descomprime		;5ce8
	ld hl,02808h		;5ceb
	ld de,087fah		;5cee
	call descomprime		;5cf1
	ld hl,03008h		;5cf4
	ld de,08cb2h		;5cf7
	call descomprime		;5cfa
	ld hl,00008h		;5cfd
	ld de,0917eh		;5d00
	call descomprime		;5d03
	ld hl,00808h		;5d06
	ld de,09515h		;5d09
	call descomprime		;5d0c
	ld hl,01008h		;5d0f
	ld de,0989fh		;5d12
	call descomprime		;5d15
	ld hl,02780h		;5d18   ; Los caracteres del marco, en los tres tercios
	ld de,0a140h		;5d1b
	call descomprime_tres_tercios		;5d1e
	ld hl,00780h		;5d21
	ld de,0a16bh		;5d24
	call descomprime_tres_tercios		;5d27
	ld hl,01800h		;5d2a   ; Y los patrones de sprite
	ld de,0a0dbh		;5d2d
	call descomprime		;5d30
	call L_A18C		;5d33
	ld hl,03800h		;5d36
	ld de,08000h		;5d39   ; 0x8000: 768 caracteres SIN COMPRIMIR, la pantalla entera de una vez
	ld bc,00300h		;5d3c
	call vuelca_a_vram		;5d3f
	call L_4073		;5d42   ; DISCO: 26 bytes distintos del cartucho, con bytes de mas o de menos (tras monta_la_pantalla_de_records)
	ld a,0a6h		;5d45   ; El sonido 0xA6
	jp mira_si_hay_sonido		;5d47
arranca_la_demo:		; Elige la fase que toca -0xC006 da la vuelta a las ocho-, la monta con todas las mejoras y la deja lista para leerse sola
	xor a			;5d4a
	ld (0c009h),a		;5d4b
	ld (0c007h),a		;5d4e
	inc a			;5d51
	ld (0c05fh),a		;5d52   ; 0xC05F a uno: el aviso de que hay demo en marcha
	ld hl,0c006h		;5d55   ; 0xC006 lleva por que fase va la demo
	ld a,(hl)			;5d58
	ld (0c061h),a		;5d59
	inc a			;5d5c
	cp 009h		;5d5d   ; Ocho fases y vuelta a la primera
	jr c,L_5D63		;5d5f
	ld a,001h		;5d61
L_5D63:
	ld (hl),a			;5d63
	ld hl,00020h		;5d64   ; 0x20 de distancia recorrida
	ld (0c063h),hl		;5d67   ; DISCO: 66 bytes distintos del cartucho, con bytes de mas o de menos (tras arranca_la_demo)
	ld hl,00001h		;5d6a   ; 0xC00B a uno: el primer paso de la grabacion entra ya
	ld (0c00bh),hl		;5d6d
	xor a			;5d70
	ld (0c00dh),a		;5d71
	ld (0c06ah),a		;5d74
	call monta_la_fase_que_toque		;5d77
	call clave_de_todo		;5d7a   ; Y todas las mejoras de golpe, como la clave HYPER
	jp escribe_los_rotulos		;5d7d
corre_la_demo:		; Mientras dure, va sacando de la grabacion el valor del mando y se lo pasa al juego como si lo hubiera pulsado alguien
	ld a,(0c064h)		;5d80   ; Con 0xC064 puesto, la demo se corta
	and a			;5d83
	jr z,L_5D8B		;5d84
	xor a			;5d86
	ld (0c05fh),a		;5d87
	ret			;5d8a
L_5D8B:
	ld hl,0c00bh		;5d8b   ; 0xC00B: los cuadros que le quedan a este paso
	dec (hl)			;5d8e
	jr z,siguiente_paso_de_la_grabacion		;5d8f
mete_el_mando_grabado:		; El valor grabado va a 0xC009, con el bit 4 -el disparo- siempre puesto
	ld a,(0c00ch)		;5d91
	or 010h		;5d94   ; El bit 4: en la demo se dispara sin parar
	ld (0c009h),a		;5d96
	jp L_4480		;5d99
siguiente_paso_de_la_grabacion:		; Mete los bancos 11 y 12, saca de la lista de la fase la pareja siguiente y la deja en 0xC00B y 0xC00C
	inc hl			;5d9c
	inc hl			;5d9d
	ld c,(hl)			;5d9e   ; 0xC00D dice por que pareja va
	inc (hl)			;5d9f
	call L_4061		;5da0
	ld a,(0c061h)		;5da3
	ld hl,l5dbdh		;5da6   ; La tabla de 0x5DBD, indexada por la fase
	call dame_palabra		;5da9
	ld l,c			;5dac
	ld h,000h		;5dad
	add hl,hl			;5daf   ; Por dos: cada paso son dos bytes
	add hl,de			;5db0
	ld a,(hl)			;5db1   ; El primero, los cuadros que dura
	ld (0c00bh),a		;5db2   ; DISCO: 11 bytes distintos del cartucho, con bytes de mas o de menos (tras siguiente_paso_de_la_grabacion)
	inc hl			;5db5
	ld a,(hl)			;5db6   ; Y el segundo, lo que vale el mando
	ld (0c00ch),a		;5db7
	call L_4073		;5dba
L_5DBD:
	jr mete_el_mando_grabado		;5dbd

; ----------------------------------------------------------------------
; DATOS rom_01D1F: de la ROM de Nemesis, 0x01D1F-0x01D41 (banco 0, en el
;   cartucho p00:5D1F): 31 de 34 bytes iguales; alli, finales_por_fase
;   0x5dbf..0x5de1  (34 bytes)
DATA_rom_01D1F:
	defb 078h,0a8h,042h,0a9h,092h,0aah,034h,0ach,094h,0adh,054h,0afh,078h,0b0h,03ah,0b1h	; 5dbf  x.B...4...T.x.:.
	defb 03ah,061h,0c0h,0feh,009h,0d8h,0cdh,0f7h,05dh,028h,0f5h,0d8h,021h,027h,0c1h,034h	; 5dcf  :a......](..!'.4
	defb 018h,0eeh	; 5ddf

; ======================================================================
; CODIGO 0x5de1..0x5e7b  (154 bytes)
; ======================================================================


suelta_lo_que_toque:		; De la fase novena en adelante, y solo en los pasos con columna nueva, va soltando lo que diga el guion hasta que se acaba
	ld a,(0c061h)		;5de1   ; DISCO: cambia en datos finales_por_fase; en el cartucho, `ld a,(0e061h) / cp 009h / ret c`
	cp 009h		;5de4   ; Por debajo de la novena, no
	ret c			;5de6
	ld a,(0c100h)		;5de7   ; Y solo en los pasos que meten columna
	and a			;5dea
	ret z			;5deb
	ld a,0f8h		;5dec   ; 0xF8 en 0xCC04
	ld (0cc04h),a		;5dee
L_5DF1:
	call suelta_uno		;5df1
	jr z,L_5DF1		;5df4
	ret			;5df6
suelta_uno:		; Mira si toca soltar algo aqui; si si, saca del guion la posicion y el tipo y llama al motor del banco 1
	call L_5E21		;5df7
	ret nz			;5dfa
	ld hl,0c127h		;5dfb   ; 0xC127 avanza al renglon siguiente del guion
	inc (hl)			;5dfe
	ld a,c			;5dff
	and 0f8h		;5e00   ; Los cinco bits altos: la Y
	ld e,a			;5e02
	ld a,(0cc04h)		;5e03
	ld d,a			;5e06
	ld a,c			;5e07
	and 003h		;5e08
	bit 2,c		;5e0a   ; El bit 2 reparte entre dos tipos
	jp z,L_5E19		;5e0c
	add a,003h		;5e0f
	ld c,a			;5e11
	add a,013h		;5e12
L_5E14:
	call saca_un_objeto		;5e14
	xor a			;5e17
	ret			;5e18
L_5E19:
	add a,003h		;5e19
	ld c,a			;5e1b
	ld a,019h		;5e1c
	jp L_5E14		;5e1e
L_5E21:
	call L_4061		;5e21   ; DISCO: 21 bytes distintos del cartucho, con bytes de mas o de menos (tras mira_el_guion_de_la_fase)
	ld hl,0b2d2h		;5e24   ; La tabla de 0xB2D2, indexada por la fase
	ld a,(0c061h)		;5e27
	call dame_palabra		;5e2a
	push de			;5e2d
	ld a,(0c127h)		;5e2e   ; 0xC127: por que renglon del guion va
	ld h,a			;5e31
	ld e,003h		;5e32   ; Tres bytes por renglon
	call multiplica_h_por_e		;5e34
	pop de			;5e37
	add hl,de			;5e38
	ld c,(hl)			;5e39   ; El primero, el tipo; los otros dos, la distancia
	inc hl			;5e3a
	ld e,(hl)			;5e3b
	inc hl			;5e3c
	ld d,(hl)			;5e3d
	call L_4073		;5e3e   ; DISCO: 20 bytes distintos del cartucho, con bytes de mas o de menos (tras mira_el_guion_de_la_fase)
	ld hl,(0c063h)		;5e41   ; DCOMPR: la distancia recorrida contra la del renglon
	rst 20h			;5e44
	ret			;5e45
corre_los_doce_objetos:		; Los doce objetos de 0xC300, de 0x20 en 0x20 bytes: a cada uno su motor y luego 0x5FE4
	ld ix,0c300h		;5e46
	ld b,00ch		;5e4a   ; Doce objetos
L_5E4C:
	push bc			;5e4c
	call despacha_el_motor_del_objeto		;5e4d
	call mira_si_el_objeto_se_ha_ido		;5e50
	pop bc			;5e53
	ld de,00020h		;5e54   ; Treinta y dos bytes por objeto
	add ix,de		;5e57
	djnz L_5E4C		;5e59
	ret			;5e5b
despacha_el_motor_del_objeto:		; El primer byte dice de que es el objeto; con la pantalla parada (0xC1C0) hay tres casos, y si no, la tabla de treinta y uno
	ld c,(ix+000h)		;5e5c
	ld a,(0c1c0h)		;5e5f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1C0 distinto de cero: la pantalla esta parada
	and a			;5e62
	jp z,L_5E74		;5e63
	ld a,c			;5e66
	cp 001h		;5e67
	jp z,apunta_el_canon		;5e69
	cp 015h		;5e6c
	jp z,anima_cuatro_dibujos		;5e6e
	jp se_corre_con_el_scroll_ocho		;5e71
L_5E74:
	ld a,c			;5e74
	and a			;5e75
	ret z			;5e76   ; El tipo 0 es la ranura vacia
	dec a			;5e77
	call despachador		;5e78

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_5DFA: Treinta y una palabras pegadas detras del
;   `call 0x4010` de 0x5DFA del cartucho. Es la tabla mas grande del cartucho,
;   y casi todos sus destinos estan en OTRO banco: manda a 0x8000 del cartucho
;   y a 0xA000 del cartucho, o sea a los bancos 2 y 3. (con 47 bytes distintos
;   del cartucho)
;   0x5e7b..0x5eb9  (62 bytes)
DATA_tabla_del_despachador_5DFA:
	defb 09eh,091h,037h,0a9h,0bbh,0a8h,0e8h,0a8h,080h,0aah,0dfh,0a9h,065h,05fh,042h,0adh	; 5e7b  ..7.........e_B.	DISCO: datos distintos del cartucho (datos tabla_del_despachador_5DFA) (desde 0x5E7D, 22 bytes)
	defb 0b8h,0adh,017h,0aeh,06ah,0aeh,0a0h,0aeh,042h,0b0h,0cdh,05fh,053h,072h,056h,072h	; 5e8b  ....j...B.._SrVr
	defb 0b9h,05eh,0b9h,05eh,0b9h,05eh,046h,05fh,0bch,05eh,0b9h,05eh,05eh,0a8h,05eh,0a8h	; 5e9b  .^.^.^F_.^.^^.^.	DISCO: datos distintos del cartucho (datos tabla_del_despachador_5DFA) (desde 0x5EA7, 8 bytes)
	defb 0b9h,05eh,064h,0a8h,09ah,0b9h,0cdh,05fh,084h,0bah,068h,0bdh,002h,0beh	; 5eab  .^d...._..h...

; ======================================================================
; CODIGO 0x5eb9..0x5edb  (34 bytes)
; ======================================================================


L_5EB9:
	jp se_corre_con_el_scroll_ocho		;5eb9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
anima_cuatro_dibujos:		; Los diecisis primeros cuadros del objeto van cambiando entre los cuatro pares de caracter y color de 0x5EDB
	ld a,(ix+002h)		;5ebc
	inc (ix+002h)		;5ebf   ; Un cuadro mas para este objeto
	cp 010h		;5ec2   ; Pasados dieciseis, se acaba la animacion
	jr nc,$+31		;5ec4
	rra			;5ec6   ; Un bit de por medio: cada dibujo dura dos cuadros
	and 006h		;5ec7
	ld hl,05edbh		;5ec9
	call suma_a_a_hl		;5ecc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;5ecf
	ld (ix+00ch),a		;5ed0   ; El caracter en el byte 12 y el color en el 13
	inc hl			;5ed3
	ld a,(hl)			;5ed4
	ld (ix+00dh),a		;5ed5
	jp se_corre_con_el_scroll_ocho		;5ed8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)

; ----------------------------------------------------------------------
; DATOS caracteres_de_5E4B: Ocho bytes que 0x5EC9 indexa con (A AND 6) y mete
;   en (IX+0x0C).
;   0x5edb..0x5ee3  (8 bytes)
DATA_caracteres_de_5E4B:
	defb 078h,00fh,07ch,009h,080h,006h,084h,00dh	; 5edb  x.|.....

; ======================================================================
; CODIGO 0x5ee3..0x5f61  (126 bytes)
; ======================================================================


objeto_a_explosion:		; Convierte el objeto en explosion: le pone el tipo 0x12 o 0x13, su caracter, y le cuadra la X y la Y a la rejilla
	ld a,(ix+011h)		;5ee3   ; El byte 17 dice si el objeto pertenece a un grupo
	and a			;5ee6
	jr z,L_5F06		;5ee7
	ld a,(ix+012h)		;5ee9
	call busca_el_grupo		;5eec   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Se busca el grupo en la tabla de 0xC900
	jp c,apaga_el_objeto		;5eef
	ld a,(hl)			;5ef2
	inc l			;5ef3
	inc l			;5ef4
	dec (hl)			;5ef5   ; Baja la cuenta del grupo; hasta que no llega a cero, no revienta
	jp nz,apaga_el_objeto		;5ef6
	dec l			;5ef9
	dec l			;5efa
	ld (hl),000h		;5efb
	and 007h		;5efd
	ld a,012h		;5eff
	jr nz,L_5F13		;5f01
	inc a			;5f03
	jr L_5F13		;5f04
L_5F06:
	ld a,(ix+00eh)		;5f06   ; Sin grupo, manda el byte 14
	and a			;5f09
	jp z,apaga_el_objeto		;5f0a
	dec a			;5f0d
	ld a,012h		;5f0e
	jr z,L_5F13		;5f10
	inc a			;5f12
L_5F13:
	ld (ix+000h),a		;5f13   ; Tipo 0x12 o 0x13: los dos tamanos de explosion
	add a,00fh		;5f16
	ld (ix+00ch),a		;5f18
	ld (ix+00bh),001h		;5f1b   ; El byte 11 a uno: se dibuja con caracteres
	ld (ix+01bh),001h		;5f1f
	ld a,(ix+004h)		;5f23   ; La Y, cuadrada a ocho y mas cuatro
	and 0f8h		;5f26
	add a,004h		;5f28
	ld (ix+004h),a		;5f2a
	ld a,(ix+006h)		;5f2d   ; Y la X, cuadrada a ocho
	and 0f8h		;5f30
	ld (ix+006h),a		;5f32
	jp se_corre_con_el_scroll_ocho		;5f35   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
busca_el_grupo:		; Recorre las cuatro fichas de tres bytes de 0xC900 buscando el grupo de A; sale con acarreo si no esta
	ld hl,0c900h		;5f38
	ld b,004h		;5f3b   ; Cuatro grupos
L_5F3D:
	cp (hl)			;5f3d
	ret z			;5f3e
	inc l			;5f3f   ; Tres bytes por grupo
	inc l			;5f40
	inc l			;5f41
	djnz L_5F3D		;5f42
	scf			;5f44
	ret			;5f45
anima_cuatro_caracteres:		; Los dieciseis primeros cuadros, un caracter de 0x5F61 cada cuatro; pasados, el objeto revienta
	ld a,(ix+002h)		;5f46
	inc (ix+002h)		;5f49
	cp 010h		;5f4c   ; Pasados dieciseis, a explotar
	jr nc,objeto_a_explosion		;5f4e
	rra			;5f50   ; Dos bits de por medio: cada dibujo dura cuatro cuadros
	rra			;5f51
	and 003h		;5f52
	ld hl,05f61h		;5f54   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call suma_a_a_hl		;5f57
	ld a,(hl)			;5f5a
	ld (ix+00ch),a		;5f5b
	jp se_corre_con_el_scroll_ocho		;5f5e

; ----------------------------------------------------------------------
; DATOS caracteres_de_5ED6: Cuatro bytes (0xF0, 0xF4, 0xF8, 0xFC) que 0x5F54
;   indexa con (A AND 3).
;   0x5f61..0x5f65  (4 bytes)
DATA_caracteres_de_5ED6:
	defb 0f0h,0f4h,0f8h,0fch	; 5f61

; ======================================================================
; CODIGO 0x5f65..0x5fc5  (96 bytes)
; ======================================================================


mueve_el_bicho_de_la_escotilla:		; Cada cuatro cuadros cambia de dibujo, se corre con la pantalla y, cuando la nave le cruza la fila, se gira
	ld a,(0c003h)		;5f65
	and 003h		;5f68   ; Uno de cada cuatro cuadros
	jr nz,L_5F7E		;5f6a
	inc (ix+002h)		;5f6c
	ld a,(ix+002h)		;5f6f
	and 007h		;5f72   ; Ocho dibujos en redondo
	ld hl,05fc5h		;5f74
	call suma_a_a_hl		;5f77   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;5f7a
	ld (ix+00ch),a		;5f7b
L_5F7E:
	ld a,(ix+001h)		;5f7e
	and a			;5f81
	ret nz			;5f82
L_5F83:
	ld a,(0c100h)		;5f83   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En los pasos con columna nueva, se corre ocho puntos a la izquierda
	and a			;5f86
	jr z,L_5F91		;5f87
	ld a,(ix+006h)		;5f89
	sub 008h		;5f8c
	ld (ix+006h),a		;5f8e
L_5F91:
	ld a,(0c204h)		;5f91   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC204 es la fila de la nave, y el bit 7 del byte 8 el signo de su velocidad vertical
	bit 7,(ix+008h)		;5f94
	jr nz,L_5FA0		;5f98
	cp (ix+004h)		;5f9a
	ret nc			;5f9d
	jr el_bicho_se_gira		;5f9e
L_5FA0:
	cp (ix+004h)		;5fa0
	ret c			;5fa3
el_bicho_se_gira:		; Para de subir o bajar -la velocidad de los bytes 7 y 8 a cero- y toma 0xFC00 en la horizontal: se lanza hacia la nave
	inc (ix+001h)		;5fa4
	xor a			;5fa7
	ld (ix+007h),a		;5fa8
	ld (ix+008h),a		;5fab
	ld hl,0fc00h		;5fae   ; 0xFC00 en los bytes 9 y 10: cuatro puntos por cuadro hacia la izquierda
	ld (ix+009h),l		;5fb1
	ld (ix+00ah),h		;5fb4
	ld a,(0c066h)		;5fb7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC066 son las fases jugadas: de la segunda vuelta en adelante, al girarse dispara
	and a			;5fba
	ret z			;5fbb
	ld e,(ix+004h)		;5fbc
	ld d,(ix+006h)		;5fbf
	jp dispara_el_enemigo		;5fc2

; ----------------------------------------------------------------------
; DATOS animacion_de_5EF6: Ocho bytes (4,5,6,7,8,7,6,5) que 0x5F74 indexa con
;   el contador (IX+2) AND 7: la ida y vuelta de una animacion.
;   0x5fc5..0x5fcd  (8 bytes)
DATA_animacion_de_5EF6:
	defb 004h,005h,006h,007h,008h,007h,006h,005h	; 5fc5  ........

; ======================================================================
; CODIGO 0x5fcd..0x60fc  (303 bytes)
; ======================================================================


mira_si_choca_con_el_mapa:		; Le pasa al banco 2 la X y la Y del objeto, con ocho de correccion segun el bit 0 del byte 8
	ld l,(ix+004h)		;5fcd
	ld h,(ix+006h)		;5fd0
	bit 0,(ix+008h)		;5fd3   ; El bit 0 del byte 8 dice si hay que correr la Y
	jr nz,L_5FDD		;5fd7
	ld a,008h		;5fd9
	add a,l			;5fdb
	ld l,a			;5fdc
L_5FDD:
	call choca_con_el_mapa		;5fdd
	ret nc			;5fe0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp apaga_el_objeto		;5fe1
mira_si_el_objeto_se_ha_ido:		; Los tipos del 2 al 0x10 y del 0x1B al 0x1D suman su velocidad y, si se salen de la pantalla, se apagan
	ld a,(ix+000h)		;5fe4
	cp 002h		;5fe7   ; Los tipos 0 y 1 no se mueven asi
	ret c			;5fe9
	cp 01eh		;5fea   ; Y el 0x1E tampoco
	ret z			;5fec
L_5FED:
	cp 011h		;5fed   ; Del 0x11 al 0x1A, tampoco
	jr c,L_5FF4		;5fef
	cp 01bh		;5ff1
	ret c			;5ff3
L_5FF4:
	call suma_la_velocidad		;5ff4
	jr nc,apaga_el_objeto		;5ff7
	ret			;5ff9
suma_la_velocidad:		; Le suma al objeto sus dos velocidades de 16 bits y devuelve si sigue dentro de la pantalla
	push ix		;5ffa
	pop hl			;5ffc
	inc l			;5ffd   ; Los bytes 3 y 4: la Y de 16 bits
	inc l			;5ffe
	inc l			;5fff
	ld d,h			;6000
	ld e,l			;6001
	inc e			;6002   ; Y los 7 y 8: su velocidad
	inc e			;6003
	inc e			;6004
	inc e			;6005
	call suma_una_palabra		;6006
	call suma_una_palabra		;6009   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+004h)		;600c   ; Pasada la Y 0xB0 o la X 0xF9, el objeto se ha ido
	cp 0b0h		;600f
	ret nc			;6011
	ld a,(ix+006h)		;6012
	cp 0f9h		;6015
	ret			;6017
suma_una_palabra:		; Suma dos bytes de DE sobre los dos de HL, con acarreo
	ld a,(de)			;6018   ; El byte bajo...
	add a,(hl)			;6019
	ld (hl),a			;601a
	inc l			;601b
	inc e			;601c
	ld a,(de)			;601d   ; ...y el alto con el acarreo
	adc a,(hl)			;601e
	ld (hl),a			;601f
	inc l			;6020
	inc e			;6021
	ret			;6022
apaga_el_objeto:		; Libera la ranura y baja la cuenta de objetos vivos; si iba en grupo, baja tambien la del grupo
	ld a,(ix+000h)		;6023
	cp 01eh		;6026   ; El tipo 0x1E ocupa tres ranuras
	jr z,apaga_las_tres_ranuras		;6028
	ld hl,0c126h		;602a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC126 lleva la cuenta de objetos vivos
	dec (hl)			;602d
	xor a			;602e
	ld (ix+000h),a		;602f
	ld (ix+01bh),a		;6032
	bit 0,(ix+011h)		;6035   ; El bit 0 del byte 17: pertenece a un grupo
	ret z			;6039   ; El bit 0 del byte 17: el objeto iba en un grupo
	ld a,(ix+012h)		;603a
	call busca_el_grupo		;603d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Se busca su grupo en la tabla de 0xC900
	ret c			;6040
	inc l			;6041   ; Baja la cuenta del grupo
	dec (hl)			;6042
	ret nz			;6043
	dec l			;6044
	ld (hl),000h		;6045   ; Y al llegar a cero, el grupo se cierra
	ret			;6047
apaga_las_tres_ranuras:		; El objeto grande de tipo 0x1E ocupa tres ranuras seguidas: se apagan las tres y bajan tres de la cuenta
	ld hl,0c126h		;6048   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec (hl)			;604b
	dec (hl)			;604c
	dec (hl)			;604d
	push ix		;604e
	pop iy		;6050
	ld de,00020h		;6052   ; Treinta y dos bytes: la ranura siguiente
	ld b,003h		;6055   ; Tres ranuras
	xor a			;6057
L_6058:
	ld (iy+000h),a		;6058
	ld (iy+01bh),a		;605b
	add iy,de		;605e
	djnz L_6058		;6060
corre_los_objetos_del_fondo:		; La fase 5 tiene su propio motor en el banco 3; las demas recorren ocho o dos objetos de 0xC700
	ld a,(0c061h)		;6062   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 005h		;6065   ; La fase 5 va por otro lado
	jp z,corre_el_fondo_de_la_fase_5		;6067
	ld ix,0c700h		;606a
	ld a,(0c061h)		;606e
	cp 003h		;6071   ; La fase 3 lleva ocho; las demas, dos
	ld b,008h		;6073
	jr z,L_6079		;6075
	ld b,002h		;6077
L_6079:
	push bc			;6079
	call anda_objeto		;607a
	pop bc			;607d

; ----------------------------------------------------------------------
; EL BANCO EMPIEZA A MEDIO BUCLE
; ----------------------------------------------------------------------
fin_del_bucle_del_banco_0:		; Aqui acaba el bucle que empieza en 0x6079. El codigo cruza la frontera del banco.
	ld de,00008h		;607e
	add ix,de		;6081
	djnz L_6079		;6083
	ret			;6085

; ----------------------------------------------------------------------
; LOS MOTORES DE LOS ENEMIGOS
; Este banco es el que mueve a los bichos. p00:5FFC llama a 0x6086 una vez
; por objeto, con IX apuntando a su ranura, y de ahi sale un reparto por
; el tipo (IX+0) y por el paso en el que va (IX+1): cada enemigo es una
; maquinita de estados diminuta con su contador de cuadros en (IX+4).
; ----------------------------------------------------------------------
anda_objeto:		; La llama 0x607A una vez por objeto: si la ranura esta viva, le da un paso a su motor
	ld a,(ix+000h)		;6086   ; El primer byte a cero: la ranura esta libre
	and a			;6089
	ret z			;608a
	push ix		;608b
	call paso_del_motor		;608d
	pop ix		;6090   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
se_corre_con_el_scroll:		; En los pasos con columna nueva, el objeto se corre ocho puntos a la izquierda; al salirse por el borde, la ranura se libera
	ld a,(0c100h)		;6092   ; Solo en los pasos que meten columna
	and a			;6095
	ret z			;6096
	ld a,(ix+003h)		;6097
	sub 008h		;609a   ; Ocho puntos a la izquierda por paso
	jr c,L_60A2		;609c
	ld (ix+003h),a		;609e
	ret			;60a1
L_60A2:
	ld (ix+000h),000h		;60a2   ; Y al salirse, la ranura se libera
	ret			;60a6
paso_del_motor:		; Con la pantalla parada no se mueve nada; los tipos 1 y 2 disparan, y del 3 en adelante reparte por (IX+1)
	ld a,(0c1c0h)		;60a7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1C0 distinto de cero: la pantalla esta parada
	and a			;60aa
	ret nz			;60ab
	ld a,(ix+000h)		;60ac   ; El tipo se apunta en 0xC123
	ld (0c123h),a		;60af
	cp 003h		;60b2   ; Del tipo 3 en adelante, el otro reparto
	jr nc,L_60DF		;60b4
	ld a,(ix+007h)		;60b6
	and a			;60b9
	ret z			;60ba
	dec (ix+004h)		;60bb   ; Un cuadro menos para el disparo siguiente
	ret nz			;60be
	ld (ix+004h),008h		;60bf   ; Ocho cuadros entre bicho y bicho
	dec (ix+007h)		;60c3
	ld a,(ix+002h)		;60c6
	ld c,0f8h		;60c9   ; El bit 0 del tipo: el 1 los suelta por arriba y el 2 por abajo
	bit 0,(ix+000h)		;60cb
	jr nz,L_60D3		;60cf
	ld c,018h		;60d1
L_60D3:
	add a,c			;60d3
	ld e,a			;60d4
	ld d,(ix+003h)		;60d5
	ld c,000h		;60d8
	ld a,007h		;60da   ; El tipo 7: el bicho que sale de la escotilla
	jp saca_un_objeto		;60dc
L_60DF:
	ld a,(ix+001h)		;60df
	dec a			;60e2
	jr z,$+33		;60e3
	dec a			;60e5
	jr z,$+103		;60e6
	dec a			;60e8
	jp z,muere_al_agotarse		;60e9
	ld a,(0c206h)		;60ec   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La X y la Y de la nave, que los motores necesitan
	ld b,a			;60ef
	ld a,(0c204h)		;60f0
	ld c,a			;60f3
	ld a,(ix+000h)		;60f4
	sub 003h		;60f7   ; Menos tres: los tipos 3, 4, 5 y 6
	call despachador		;60f9

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_607B: Cuatro palabras pegadas detras del `call
;   0x4010` de 0x607B del cartucho (0x618C, 0x61AF, 0x61C8, 0x61D9). El indice
;   es (IX+0) menos tres. (con sus punteros recolocados)
;   0x60fc..0x6104  (8 bytes)
DATA_tabla_del_despachador_607B:
	defb 08ch,061h,0afh,061h,0c8h,061h,0d9h,061h	; 60fc  .a.a.a.a

; ======================================================================
; CODIGO 0x6104..0x6145  (65 bytes)
; ======================================================================


motor_de_espera:		; Baja el contador y, cada cuatro cuadros, suelta un disparo del tipo 0x0E desde la posicion del bicho
	ld a,(ix+003h)		;6104   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 018h		;6107   ; A menos de 0x18 del borde izquierdo ya no dispara
	jp c,L_6180		;6109
	dec (ix+004h)		;610c
	jr nz,$+109		;610f
	ld (ix+004h),004h		;6111   ; Cuatro cuadros entre disparo y disparo
	dec (ix+007h)		;6115
	jr z,acaba_la_tanda		;6118
	ld a,(ix+000h)		;611a
	ld hl,0613fh		;611d   ; La tabla de 0x613F: donde le sale el disparo a cada tipo
	call dame_palabra		;6120   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La tabla de 0x613F
	ld a,(ix+002h)		;6123
	add a,e			;6126
	ld e,a			;6127
	ld a,(ix+003h)		;6128
	add a,d			;612b
	ret c			;612c
	ld d,a			;612d
	ld c,000h		;612e
	ld a,00eh		;6130   ; El tipo 0x0E: el disparo con puntera
	jp saca_un_objeto		;6132
acaba_la_tanda:		; Se agotaron los disparos: la espera hasta la tanda siguiente sale de la dificultad
	dec (ix+001h)		;6135   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c111h)		;6138   ; 0xC111 por dos, restado de 0x40: a mas dificultad, menos espera
	add a,a			;613b
	neg		;613c
	add a,040h		;613e
	ld (ix+004h),a		;6140
	jr $+61		;6143

; ----------------------------------------------------------------------
; DATOS desplazamientos_60C1: Ocho bytes que 0x611D indexa con la base 0x613F,
;   que cae dentro del codigo.
;   0x6145..0x614d  (8 bytes)
DATA_desplazamientos_60C1:
	defb 010h,014h,010h,034h,018h,034h,0f8h,030h	; 6145  ...4.4.0

; ======================================================================
; CODIGO 0x614d..0x616b  (30 bytes)
; ======================================================================


siguiente_paso:		; Corre el objeto lo que diga la tabla de 0x6165 y le deja 0x0D cuadros
	inc (ix+001h)		;614d
	ld a,(ix+000h)		;6150
	add a,a			;6153   ; Por dos: dos bytes por tipo
	ld hl,06165h		;6154
	call suma_a_a_hl		;6157   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;615a
	add a,(ix+002h)		;615b
	ld (ix+002h),a		;615e
	inc hl			;6161
	ld a,(hl)			;6162
	ld (ix+006h),a		;6163
	ld (ix+004h),00dh		;6166   ; Trece cuadros
	ret			;616a

; ----------------------------------------------------------------------
; DATOS desplazamientos_60E7: Ocho bytes que 0x6154 indexa con la base 0x6165.
;   0x616b..0x6173  (8 bytes)
DATA_desplazamientos_60E7:
	defb 018h,00ch,018h,00ch,000h,00dh,000h,00ch	; 616b  ........

; ======================================================================
; CODIGO 0x6173..0x61fd  (138 bytes)
; ======================================================================


muere_al_agotarse:		; Cuando el contador llega a cero, la ranura se libera
	dec (ix+004h)		;6173
	ret nz			;6176
	ld (ix+000h),000h		;6177
	ret			;617b
pon_el_dibujo:		; El dibujo sale del tipo por dos, mas uno si se pide la variante
	ld c,001h		;617c
	jr L_6182		;617e
L_6180:
	ld c,000h		;6180
L_6182:
	ld a,(ix+000h)		;6182   ; El tipo menos uno, por dos
	dec a			;6185
	add a,a			;6186
	add a,c			;6187
	ld (ix+006h),a		;6188
	ret			;618b
mira_si_pasa_por_delante:		; Espera a que la nave este a menos de 0x40 en X y 0x14 en Y, y entonces arranca
	dec (ix+004h)		;618c
	ret nz			;618f
	ld (ix+004h),001h		;6190
	ld a,(ix+002h)		;6194   ; 0x40 de margen en X
	add a,040h		;6197
	cp c			;6199
	ret c			;619a
	ld a,(ix+003h)		;619b   ; Y 0x14 en Y
	add a,014h		;619e
	cp b			;61a0
	ret c			;61a1
arranca_la_tanda:		; 0x10 cuadros y 0x10 disparos, y al paso siguiente
	ld (ix+004h),010h		;61a2
	ld (ix+007h),010h		;61a6
	inc (ix+001h)		;61aa
	jr pon_el_dibujo		;61ad
mira_si_pasa_por_debajo:		; Lo mismo pero mirando 0x34 por debajo
	dec (ix+004h)		;61af   ; Un cuadro menos
	ret nz			;61b2
	ld (ix+004h),001h		;61b3
	ld a,(ix+002h)		;61b7
	add a,040h		;61ba   ; 0x40 de margen en X
	cp c			;61bc
	ret c			;61bd
	ld a,(ix+003h)		;61be
	sub 034h		;61c1   ; Y 0x34 por debajo
	ret c			;61c3
	cp b			;61c4
	ret nc			;61c5
	jr arranca_la_tanda		;61c6
mira_si_esta_delante:		; Solo mira la X, con 0x18 de margen
	dec (ix+004h)		;61c8   ; Un cuadro menos
	ret nz			;61cb
	ld (ix+004h),001h		;61cc
	ld a,(ix+002h)		;61d0
	add a,018h		;61d3   ; 0x18 de margen en X
	cp c			;61d5
	ret nc			;61d6
	jr arranca_la_tanda		;61d7
mira_si_ya_paso:		; Arranca en cuanto la nave se queda detras
	dec (ix+004h)		;61d9   ; Un cuadro menos
	ret nz			;61dc
	ld (ix+004h),001h		;61dd
	ld a,(ix+002h)		;61e1
	cp c			;61e4
	ret c			;61e5
	jr arranca_la_tanda		;61e6
corre_los_cuatro_de_e800:		; Los cuatro objetos de 0xC800, de ocho bytes cada uno
	ld ix,0c800h		;61e8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,004h		;61ec   ; Cuatro objetos
L_61EE:
	ld a,(ix+000h)		;61ee
	and a			;61f1
	call nz,paso_del_objeto_de_e800		;61f2
	ld de,00008h		;61f5   ; Ocho bytes por objeto
	add ix,de		;61f8
	djnz L_61EE		;61fa
	ret			;61fc

; ----------------------------------------------------------------------
; DATOS llamada_muerta: Tres bytes que son `call 0x6014 del cartucho`. Nadie
;   llega a 0x61FD: la instruccion de delante acaba en `ret` y ninguna tabla
;   apunta aqui. (con 1 bytes distintos del cartucho)
;   0x61fd..0x6200  (3 bytes)
DATA_llamada_muerta:
	defb 0cdh,092h,060h	; 61fd

; ======================================================================
; CODIGO 0x6200..0x62f9  (249 bytes)
; ======================================================================


paso_del_objeto_de_e800:		; Se corre con el scroll y, cada cuatro cuadros, gasta una unidad de (IX+6); al agotarse, se apaga
	call se_corre_con_el_scroll		;6200   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec (ix+001h)		;6203
	ret nz			;6206
	ld (ix+001h),004h		;6207   ; Cuatro cuadros por unidad
	dec (ix+006h)		;620b   ; El byte 6 se gasta de uno en uno
	ret p			;620e   ; Cuatro cuadros por unidad
	ld (ix+000h),000h		;620f
	ret			;6213
borra_los_de_e800:		; Recorre los cuatro objetos de 0xC800 borrando su dibujo de la pantalla
	xor a			;6214
	jr L_6219		;6215
pinta_los_de_e800:		; Lo mismo, pintandolos
	ld a,0ffh		;6217
L_6219:
	ld ix,0c800h		;6219   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,004h		;621d
	jr recorre_los_de_e700		;621f
pinta_los_del_fondo:		; En las fases 3 y 5 no toca; en las demas, pinta los objetos de 0xC700
	ld a,(0c061h)		;6221   ; Las fases 3 y 5 tienen su propio motor
	cp 003h		;6224
	ret z			;6226
	cp 005h		;6227
	ret z			;6229
	xor a			;622a
	jr L_6237		;622b
pinta_los_del_fondo_o_el_banco3:		; La fase 5 se la lleva el banco 3; las demas pintan ocho objetos si es la 3, y dos si no
	ld a,(0c061h)		;622d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 005h		;6230
	jp z,pinta_el_fondo_de_la_fase_5		;6232   ; La fase 5, al banco 3
	ld a,0ffh		;6235
L_6237:
	ex af,af'			;6237
	ld ix,0c700h		;6238
	ld a,(0c061h)		;623c
	cp 003h		;623f   ; La fase 3 lleva ocho objetos; las demas, dos
	ld b,008h		;6241
	jr z,L_6247		;6243
	ld b,002h		;6245
L_6247:
	ex af,af'			;6247
recorre_los_de_e700:		; 0xCC00 dice si se pinta o se borra, y luego pasa por los B objetos
	ld (0cc00h),a		;6248   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_624B:
	push bc			;624b
	call dibuja_un_objeto_del_fondo		;624c
	pop bc			;624f
	ld de,00008h		;6250   ; Ocho bytes por objeto
	add ix,de		;6253
	djnz L_624B		;6255
	ret			;6257
borra_los_del_fondo:		; Lo mismo pero borrando; la fase 5 tambien se la lleva el banco 3
	ld a,(0c061h)		;6258   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fase 5 se la lleva el banco 3
	cp 005h		;625b   ; La fase 5 se la lleva el banco 3
	jp z,borra_el_fondo_de_la_fase_5		;625d
	xor a			;6260
	ld (0cc00h),a		;6261
	jr pinta_el_rectangulo		;6264
dibuja_un_objeto_del_fondo:		; Saca de la tabla que le toque el rectangulo de caracteres del objeto y lo pinta o lo borra
	ld a,(ix+000h)		;6266
	and a			;6269
	ret z			;626a
	ld c,(ix+006h)		;626b
	cp 020h		;626e   ; El tipo 0x20 usa la tabla de 0x63B8
	ld hl,063b8h		;6270
	jr z,L_6287		;6273   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,063eeh		;6275   ; Los demas, la de 0x63EE
	ld a,(0c061h)		;6278
	cp 002h		;627b   ; Y en la fase 2, del dibujo 2 en adelante se salta doce
	jr nz,L_6287		;627d
	ld a,c			;627f
	cp 002h		;6280
	jr c,L_6287		;6282
	add a,00ch		;6284
	ld c,a			;6286
L_6287:
	ld a,c			;6287
	call dame_palabra		;6288
pinta_el_rectangulo:		; Cuatro por cuatro caracteres en la casilla del objeto: 0x482B los borra y 0x4840 los copia
	ld bc,00404h		;628b   ; Cuatro de ancho por cuatro de alto
	ld l,(ix+002h)		;628e   ; La casilla donde cae
	ld h,(ix+003h)		;6291
	ld a,(ix+000h)		;6294
	sub 003h		;6297   ; Los tipos 3, 4, 5 y 6 llevan trozos de varios tamanos
	cp 004h		;6299
	jr c,pinta_por_trozos		;629b
	ld a,(0cc00h)		;629d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC00 decide: borrar o copiar
	and a			;62a0
	jp z,borra_un_rectangulo		;62a1
	jp copia_un_rectangulo		;62a4
pinta_por_trozos:		; Los tipos grandes se pintan por trozos: la tabla de 0x6301 da el ancho, el alto y el desplazamiento de cada uno
	ld a,(ix+006h)		;62a7
	ld c,a			;62aa
	add a,a			;62ab   ; Por tres: tres bytes por trozo
	add a,c			;62ac
	push hl			;62ad
	ld hl,06301h		;62ae
	call suma_a_a_hl		;62b1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,(hl)			;62b4   ; El ancho, el alto y donde cae
	inc hl			;62b5
	ld b,(hl)			;62b6
	inc hl			;62b7
	ld a,(hl)			;62b8
	pop hl			;62b9
	and a			;62ba   ; El bit 7 del tercer byte corre el trozo media casilla
	jp p,L_62C4		;62bb
	ex af,af'			;62be
	ld a,008h		;62bf
	add a,l			;62c1
	ld l,a			;62c2
	ex af,af'			;62c3
L_62C4:
	and 07fh		;62c4   ; El bit 7 del tercer byte corre el trozo media casilla
	add a,h			;62c6
	ld h,a			;62c7
	jr c,pinta_el_trozo_ancho		;62c8
	ld a,(0cc00h)		;62ca   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and a			;62cd
	jp z,borra_un_rectangulo		;62ce
	call copia_un_rectangulo		;62d1
pinta_el_trozo_ancho:		; Un rectangulo de diez por uno, con el origen sacado de las dos tablas de 0x62F1 y 0x6552
	ld a,(ix+006h)		;62d4
	add a,a			;62d7   ; Por dos: dos bytes por dibujo
	ld de,062f1h		;62d8   ; La tabla de 0x62F1
	call suma_a_a_de		;62db
	ld a,(de)			;62de
	add a,(ix+002h)		;62df
	ld l,a			;62e2
	ld h,(ix+003h)		;62e3
	inc de			;62e6
	ld a,(de)			;62e7
	ld de,06552h		;62e8
	add a,a			;62eb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Por diez: diez caracteres por fila
	ld c,a			;62ec
	add a,a			;62ed
	add a,a			;62ee
	add a,c			;62ef
	call suma_a_a_de		;62f0
	ld bc,00a01h		;62f3   ; Diez de ancho por uno de alto
	jp copia_un_rectangulo		;62f6

; ----------------------------------------------------------------------
; DATOS tabla_6273: Ocho bytes que 0x625A del cartucho indexa con la base
;   0x6273 del cartucho.
;   0x62f9..0x6301  (8 bytes)
DATA_tabla_6273:
	defb 028h,000h,028h,000h,028h,000h,028h,000h	; 62f9  (.(.(.(.

; ----------------------------------------------------------------------
; DATOS tabla_6283: Cuarenta y dos bytes que lee 0x62AE.
;   0x6301..0x632b  (42 bytes)
DATA_tabla_6283:
	defb 000h,001h,000h,001h,010h,002h,010h,002h	; 6301  ........
	defb 010h,000h,000h,003h,005h,007h,010h,005h	; 6309  ........
	defb 007h,010h,005h,007h,008h,005h,007h,008h	; 6311  ........
	defb 002h,008h,090h,002h,008h,090h,002h,008h	; 6319  ........
	defb 010h,002h,008h,010h,002h,006h,010h,002h	; 6321  ........
	defb 006h,090h	; 6329

; ======================================================================
; CODIGO 0x632b..0x63b8  (141 bytes)
; ======================================================================


suelta_los_del_fondo:		; Va sacando objetos de fondo mientras el guion tenga renglones para esta distancia
	ld a,(0c061h)		;632b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 005h		;632e   ; La fase 5 se la lleva el banco 3
	jp z,adelanta_el_guion_del_fondo		;6330
	call mira_el_guion_del_fondo		;6333
	jr z,suelta_los_del_fondo		;6336
	ret c			;6338
	ld hl,0c109h		;6339
	inc (hl)			;633c   ; 0xC109 avanza al renglon siguiente
	jr suelta_los_del_fondo		;633d
suelta_los_del_fondo_con_columna:		; Lo mismo, pero solo en los pasos que meten columna nueva
	ld a,(0c100h)		;633f   ; Solo en los pasos con columna
	and a			;6342
	ret z			;6343
	ld a,(0c061h)		;6344
	cp 005h		;6347
	jp z,L_B52F		;6349
	ld a,0f8h		;634c   ; 0xF8 en 0xCC04
	ld (0cc04h),a		;634e
L_6351:
	call mira_el_guion_del_fondo		;6351
	jr z,L_6351		;6354
	ret			;6356
mira_el_guion_del_fondo:		; Consulta el guion de 0x6578 con la rutina del banco 2 y, si toca, monta el objeto en la primera ranura libre de 0xC700
	ld a,(0c109h)		;6357
	ld hl,06578h		;635a
	call renglon_del_guion		;635d   ; La rutina del banco 2 que compara la distancia
	ret nz			;6360
	ld hl,0c109h		;6361
	inc (hl)			;6364
	ld hl,0c700h		;6365   ; Las ocho ranuras de 0xC700
	ld b,008h		;6368
	ld de,00008h		;636a   ; Ocho bytes por ranura
	xor a			;636d
L_636E:
	cp (hl)			;636e   ; La primera ranura libre
	jr z,monta_el_objeto_del_fondo		;636f   ; Ocho bytes por ranura
	add hl,de			;6371   ; Ocho bytes: la ranura siguiente
	djnz L_636E		;6372
	xor a			;6374
	ret			;6375
monta_el_objeto_del_fondo:		; Rellena la ranura: tipo, contador, la X por ocho, la Y, y los dos bytes que dependen de si viene de arriba o de abajo
	call tipo_del_objeto_del_fondo		;6376
	ld (hl),a			;6379
	push af			;637a
	inc l			;637b
	ld (hl),000h		;637c
	inc l			;637e
	ld a,c			;637f
	and 01fh		;6380   ; Los cinco bits bajos por ocho: la columna
	add a,a			;6382
	add a,a			;6383
	add a,a			;6384
	ld (hl),a			;6385
	inc l			;6386
	ld a,(0cc04h)		;6387   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fila, de 0xCC04
	ld (hl),a			;638a
	inc l			;638b
	cp 0f8h		;638c   ; Con la fila 0xF8 se pone 0x18, y si no 0xFF
	ld a,018h		;638e
	jr z,L_6394		;6390
	ld a,0ffh		;6392
L_6394:
	ld (hl),a			;6394   ; 0xF8 o 0xFF segun de donde venga
	inc l			;6395
	ld (hl),00fh		;6396   ; Quince
	inc l			;6398   ; 0xC1FF a cero
	pop af			;6399   ; 0xC109: por que renglon del guion va
	dec a			;639a
	add a,a			;639b
	ld (hl),a			;639c
	inc l			;639d
	ld (hl),006h		;639e
	xor a			;63a0
	ret			;63a1
tipo_del_objeto_del_fondo:		; En la fase 3 el tipo sale de otra cuenta; en las demas, el bit 7 elige entre el 1 y el 2
	ld a,(0c061h)		;63a2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 003h		;63a5   ; La fase 3 va por otro lado
	jr z,L_63B0		;63a7
	ld a,001h		;63a9
	bit 7,c		;63ab   ; El bit 7: uno de los dos tipos
	ret z			;63ad
	inc a			;63ae
	ret			;63af
L_63B0:
	ld a,c			;63b0   ; Dos bits de C: uno de cuatro tipos
	rlca			;63b1
	rlca			;63b2
	and 003h		;63b3
	add a,003h		;63b5
	ret			;63b7

; ----------------------------------------------------------------------
; DATOS tabla_633A: Tres palabras (0x63BE, 0x63CE, 0x63DE) que lee 0x6270.
;   (con sus punteros recolocados)
;   0x63b8..0x63be  (6 bytes)
DATA_tabla_633A:
	defb 0beh,063h,0ceh,063h,0deh,063h	; 63b8

; ----------------------------------------------------------------------
; DATOS formaciones: Cuarenta y ocho bytes a los que apunta la tabla de
;   arriba, y que ademas pide p00:4B9F con `ld de,0x63BE`.
;   0x63be..0x63ee  (48 bytes)
DATA_formaciones:
	defb 000h,000h,000h,000h,000h,09dh,09eh,000h,000h,09fh,0a0h,000h,000h,000h,000h,000h	; 63be  ................
	defb 000h,000h,093h,094h,000h,095h,096h,097h,000h,098h,099h,09ah,000h,09bh,09ch,000h	; 63ce  ................
	defb 083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh,08fh,090h,091h,092h	; 63de  ................

; ----------------------------------------------------------------------
; DATOS trayectorias: Lo que lee 0x61F7 del cartucho con `ld hl,0x6370 del
;   cartucho`, seguido. (con sus punteros recolocados)
;   0x63ee..0x6552  (356 bytes)
DATA_trayectorias:
	defb 02eh,064h,03eh,064h,00eh,064h,01eh,064h,091h,064h,06eh,064h,0d7h,064h,0b4h,064h	; 63ee  .d>d.d.d.dnd.d.d
	defb 00ah,065h,0fah,064h,02ah,065h,01ah,065h,03ah,065h,046h,065h,04eh,064h,05eh,064h	; 63fe  .e.d*e.e:eFeNd^d
	defb 066h,067h,06ch,06bh,064h,065h,06ah,069h,063h,000h,000h,068h,07fh,000h,000h,080h	; 640e  fglkdejic..h....
	defb 070h,071h,076h,075h,06eh,06fh,074h,073h,06dh,000h,000h,072h,081h,000h,000h,082h	; 641e  pqvunotsm..r....
	defb 07fh,000h,000h,080h,063h,000h,000h,068h,064h,065h,06ah,069h,066h,067h,06ch,06bh	; 642e  ....c..hdejifglk
	defb 081h,000h,000h,082h,06dh,000h,000h,072h,06eh,06fh,074h,073h,070h,071h,076h,075h	; 643e  ....m..rnotspqvu
	defb 053h,054h,059h,058h,051h,052h,057h,056h,050h,000h,000h,055h,0a6h,000h,000h,0a7h	; 644e  STYXQRWVP..U....
	defb 05dh,05eh,033h,062h,05bh,05ch,061h,060h,05ah,000h,000h,05fh,0a8h,000h,000h,0a9h	; 645e  ]^3b[\a`Z.._....
	defb 000h,000h,000h,000h,0d2h,044h,0d3h,000h,000h,0d4h,045h,0d6h,046h,0d5h,000h,000h	; 646e  .....D....E.F...
	defb 047h,0d7h,0d8h,048h,000h,000h,000h,04ah,0d9h,049h,000h,000h,04bh,04ch,0dah,04dh	; 647e  G..H...J.I..KL.M
	defb 000h,000h,000h,000h,000h,000h,000h,0d2h,044h,0d3h,000h,000h,0d4h,045h,0d6h,046h	; 648e  ........D....E.F
	defb 0d5h,000h,000h,047h,0d7h,0d8h,048h,000h,000h,04eh,0dbh,0d9h,049h,000h,000h,050h	; 649e  ...G..H..N..I..P
	defb 04fh,0dah,04dh,000h,000h,000h,0bdh,051h,0bch,000h,000h,000h,000h,0bfh,053h,0c0h	; 64ae  O.M....Q......S.
	defb 052h,0beh,000h,000h,000h,055h,0c2h,0c1h,054h,000h,000h,000h,000h,056h,0c3h,057h	; 64be  R....U..T....V.W
	defb 000h,000h,000h,000h,000h,05ah,0c4h,059h,058h,0bdh,051h,0bch,000h,000h,000h,000h	; 64ce  .....Z.YX.Q.....
	defb 0bfh,053h,0c0h,052h,0beh,000h,000h,000h,055h,0c2h,0c1h,054h,000h,000h,000h,000h	; 64de  .S.R....U..T....
	defb 056h,0c3h,0c5h,05bh,000h,000h,000h,000h,05ah,0c4h,05ch,05dh,032h,033h,034h,022h	; 64ee  V..[....Z.\]234"
	defb 023h,035h,036h,021h,000h,01dh,01eh,02fh,030h,01fh,031h,020h,032h,033h,034h,022h	; 64fe  #56!.../0.1 234"
	defb 023h,035h,036h,021h,000h,01dh,01eh,02fh,030h,037h,038h,020h,000h,0dfh,0e0h,067h	; 650e  #56!.../078 ...g
	defb 068h,0e1h,069h,0e2h,06ah,06bh,06ch,0e4h,0e5h,06dh,06eh,0e3h,000h,0dfh,0e0h,067h	; 651e  h.i.jkl..mn....g
	defb 068h,06fh,070h,0e2h,06ah,06bh,06ch,0e4h,0e5h,06dh,06eh,0e3h,000h,000h,0dch,0ddh	; 652e  hop.jkl..mn.....
	defb 000h,000h,05eh,05fh,060h,061h,062h,0deh,026h,027h,028h,029h,02ah,01ch,000h,000h	; 653e  ..^_`ab.&'()*...
	defb 01ah,01bh,000h,000h	; 654e

; ----------------------------------------------------------------------
; DATOS tabla_64D4: Treinta y ocho bytes que lee 0x62E8.
;   0x6552..0x6578  (38 bytes)
DATA_tabla_64D4:
	defb 072h,073h,074h,075h,076h,0a1h,0a2h,0a3h	; 6552  rstuv...
	defb 0a4h,0a5h,03ah,03bh,03ch,03dh,03eh,03fh	; 655a  ..:.<=>?
	defb 039h,041h,042h,043h,072h,073h,074h,075h	; 6562  9ABCrstu
	defb 076h,0a1h,071h,0a3h,0a4h,0a5h,03ah,03bh	; 656a  v.q...:.
	defb 03ch,03dh,03eh,03fh,02bh,02ch	; 6572

; ----------------------------------------------------------------------
; DATOS tabla_64D4_6578: parte (0x64F8-0x64FA del cartucho) de tabla_64D4:
;   Treinta y ocho bytes que lee 0x62E8. (con 2 bytes distintos del cartucho)
;   0x6578..0x657a  (2 bytes)
DATA_tabla_64D4_6578:
	defb 02dh,02eh	; 6578

; ----------------------------------------------------------------------
; DATOS rom_024FA: de la ROM de Nemesis, 0x024FA-0x025DC (banco 1, en el
;   cartucho p01:64FA): 204 de 226 bytes iguales; alli, tabla_64FA
;   0x657a..0x665c  (226 bytes)
DATA_rom_024FA:
	defb 092h,065h,0a6h,065h,0b4h,065h,03ah,066h,046h,066h,048h,066h,04ah,066h,052h,066h	; 657a  .e.e.e:fFfHfJfRf
	defb 05ah,066h,05ah,066h,05ah,066h,05ah,066h,0b4h,000h,010h,0d8h,000h,010h,010h,001h	; 658a  ZfZfZfZf........	DISCO: datos distintos del cartucho (datos tabla_64FA) (desde 0x6590, 2 bytes)
	defb 081h,028h,001h,010h,040h,001h,081h,05ch,001h,010h,0ffh,0ffh,0b8h,000h,08eh,0e4h	; 659a  .(..@..\........
	defb 000h,00bh,01ch,001h,00ch,038h,001h,08eh,0ffh,0ffh,080h,000h,004h,080h,000h,010h	; 65aa  .....8..........
	defb 090h,000h,008h,09eh,000h,08dh,0a4h,000h,007h,0a6h,000h,080h,0a8h,000h,08dh,0b0h	; 65ba  ................
	defb 000h,080h,0b4h,000h,010h,0beh,000h,089h,0c0h,000h,003h,0c6h,000h,050h,0cah,000h	; 65ca  .............P..
	defb 043h,0cah,000h,089h,0e2h,000h,088h,0e2h,000h,050h,0e6h,000h,042h,0eeh,000h,088h	; 65da  C........P..B...
	defb 0f0h,000h,010h,0f4h,000h,002h,0feh,000h,0c5h,0feh,000h,088h,006h,001h,0d3h,00ah	; 65ea  ................
	defb 001h,088h,00ch,001h,002h,010h,001h,0d3h,01eh,001h,089h,020h,001h,003h,026h,001h	; 65fa  ........... ..&.
	defb 050h,02ah,001h,043h,02ah,001h,089h,042h,001h,088h,042h,001h,050h,046h,001h,042h	; 660a  P*.C*..B..B.PF.B
	defb 04eh,001h,088h,050h,001h,010h,054h,001h,002h,060h,001h,047h,060h,001h,08dh,062h	; 661a  N..P..T..`.G`..b
	defb 001h,080h,06ah,001h,007h,06ah,001h,08dh,074h,001h,010h,076h,001h,080h,0ffh,0ffh	; 662a  ..j..j..t..v....
	defb 0a8h,000h,081h,0bch,000h,010h,002h,001h,010h,090h,001h,081h,0ffh,0ffh,0ffh,0ffh	; 663a  ................
	defb 086h,000h,00eh,01eh,001h,00eh,0ffh,0ffh,029h,001h,083h,033h,001h,083h,0ffh,0ffh	; 664a  ........)..3....
	defb 0ffh,0ffh	; 665a

; ======================================================================
; CODIGO 0x665c..0x67cf  (371 bytes)
; ======================================================================


corre_los_diez_de_e500:		; Los diez objetos de 0xC500: les suma la velocidad, mira si chocan y apaga a los que se salen
	ld ix,0c500h		;665c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,00ah		;6660   ; Diez objetos
L_6662:
	ld a,(ix+000h)		;6662
	and a			;6665
	jr z,L_668B		;6666
	call suma_la_velocidad		;6668   ; Les suma su velocidad, y devuelve si siguen dentro
	jr c,L_6671		;666b
	ld (ix+000h),000h		;666d
L_6671:
	call choca_con_el_mapa_del_objeto		;6671   ; Y el banco 2 mira si han chocado con algo
	jr c,L_6684		;6674
	ld a,(ix+004h)		;6676   ; Pasada la Y 0xB0 o la X 0xF0, se van
	cp 0b0h		;6679
	jr nc,L_6684		;667b
	ld a,(ix+006h)		;667d
	cp 0f0h		;6680
	jr c,L_668B		;6682
L_6684:
	xor a			;6684
	ld (ix+000h),a		;6685
	ld (ix+01bh),a		;6688
L_668B:
	ld de,00020h		;668b   ; Treinta y dos bytes: el objeto siguiente
	add ix,de		;668e
	djnz L_6662		;6690
	ret			;6692
dispara_el_enemigo:		; Monta un disparo hacia la nave: la velocidad sale de la dificultad, topada en 0x60
	ld a,(0c1c0h)		;6693   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada no se dispara
	and a			;6696
	ret nz			;6697
	ld a,e			;6698
	add a,008h		;6699
	ld e,a			;669b
	ld a,(0c111h)		;669c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La dificultad por dos mas 0x50...
	add a,a			;669f
	add a,050h		;66a0
	cp 060h		;66a2   ; ...topada en 0x60
	jr c,L_66A8		;66a4   ; Topada en 0x60
	ld a,060h		;66a6
L_66A8:
	ld (0c110h),a		;66a8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push de			;66ab
	call apunta_a_la_nave		;66ac
	pop de			;66af
	ld a,(0c115h)		;66b0
	and a			;66b3
	ret nz			;66b4
	ld hl,0c500h		;66b5   ; Las diez ranuras de 0xC500
	ld b,00ah		;66b8
L_66BA:
	ld a,(hl)			;66ba
	and a			;66bb
	jr z,monta_el_disparo		;66bc
	ld a,020h		;66be
	call suma_a_a_hl		;66c0   ; Treinta y dos bytes: la siguiente
	djnz L_66BA		;66c3
	ret			;66c5
monta_el_disparo:		; Rellena la ranura del disparo con su posicion y las dos velocidades que dejo 0x66F7 en 0xCC12 y 0xCC14
	ld a,001h		;66c6   ; 0xC112 a uno: hay disparo nuevo
	ld (0c112h),a		;66c8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC112 a uno: hay disparo nuevo
	ld (hl),a			;66cb
	inc l			;66cc
	inc l			;66cd
	inc l			;66ce
	xor a			;66cf   ; Los contadores, a cero
	ld (hl),a			;66d0
	inc l			;66d1
	ld (hl),e			;66d2
	inc l			;66d3
	ld (hl),a			;66d4
	inc l			;66d5
	ld (hl),d			;66d6
	inc l			;66d7
	ld de,(0cc12h)		;66d8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La velocidad vertical...
	ld (hl),e			;66dc
	inc l			;66dd
	ld (hl),d			;66de
	ld de,(0cc14h)		;66df   ; ...y la horizontal
	inc l			;66e3
	ld (hl),e			;66e4
	inc l			;66e5
	ld (hl),d			;66e6
	inc l			;66e7
	ld (hl),000h		;66e8   ; El patron y el color
	inc l			;66ea
	ld (hl),088h		;66eb   ; El patron 0x88 y el color 9
	inc l			;66ed
	ld (hl),009h		;66ee
	ld de,0000eh		;66f0   ; Catorce bytes mas alla, la marca de vivo
	add hl,de			;66f3
	ld (hl),001h		;66f4
	ret			;66f6

; ----------------------------------------------------------------------
; LA PUNTERIA DEL ENEMIGO EMPEORA A PROPOSITO... CON EL REGISTRO R
; De la dificultad 7 en adelante, el disparo del enemigo NO va derecho a la
; nave: se le mete un error sacado del registro R del Z80, cuatro bits, que
; unas veces se suma y otras se resta segun el bit 6 de esa misma lectura.
; Por debajo de la dificultad 7 el tiro va limpio. Es la cuarta vez que el
; cartucho usa el registro de refresco como generador de numeros.
; ----------------------------------------------------------------------
apunta_a_la_nave:		; Calcula hacia donde sale el disparo; de la dificultad 7 en adelante le mete un error del registro R
	call mide_la_distancia_a_la_nave		;66f7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0cc17h)		;66fa
	ld e,a			;66fd
	ld a,(0c111h)		;66fe   ; Por debajo de la dificultad 7, sin error
	cp 007h		;6701
	jr c,saca_las_dos_velocidades		;6703
	ld a,r		;6705   ; El registro R: cuatro bits de error
	ld b,a			;6707
	and 00fh		;6708
	bit 6,b		;670a   ; Y su bit 6 decide si se suma o se resta
	jr z,L_6717		;670c   ; El bit 6 decide el signo del error
	ld b,a			;670e
	ld a,c			;670f
	sub b			;6710
	jr nc,L_6714		;6711
	xor a			;6713
L_6714:
	ld e,a			;6714
	jr saca_las_dos_velocidades		;6715
L_6717:
	add a,e			;6717
	cp 03fh		;6718   ; Topado en 0x3F
	jr c,L_671E		;671a
	ld a,03fh		;671c
L_671E:
	ld e,a			;671e

; ----------------------------------------------------------------------
; EL SENO Y EL COSENO SALEN DE LA MISMA TABLA
; Para saber hacia donde sale el disparo hace falta el seno y el coseno del
; angulo, y el cartucho no guarda dos tablas: guarda UNA, la de 0x68D3, y
; la lee dos veces. Una con el indice tal cual y otra con 0x3F menos el
; indice, que es justo el angulo complementario. Con eso saca las dos
; componentes, las multiplica por la velocidad (0x67B1, con la
; multiplicacion de ocho por ocho hecha a mano de 0x67C3) y les pone el
; signo que toque con el complemento a dos de 0x67A9.
; ----------------------------------------------------------------------
saca_las_dos_velocidades:		; Lee la tabla de 0x68D3 por los dos lados -el indice y su complemento a 0x3F- y de ahi salen las dos velocidades, la vertical y la horizontal
	ld d,000h		;671f
	ld a,e			;6721
	sub 03fh		;6722   ; 0x3F menos el indice: el angulo complementario
	neg		;6724
	ld hl,068d3h		;6726   ; La tabla de 0x68D3, leida por los dos extremos
	push hl			;6729   ; La tabla, por los dos extremos
	add hl,de			;672a
	ld c,(hl)			;672b
	pop hl			;672c
	ld e,a			;672d
	add hl,de			;672e
	ld a,(hl)			;672f
	ld (0cc16h),a		;6730   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld e,c			;6733
	call por_la_velocidad		;6734   ; Por la velocidad
	ld a,(0cc10h)		;6737   ; 0xCC10 dice si la X va hacia el otro lado
	and a			;673a
	call nz,cambia_el_signo		;673b
	ld (0cc12h),de		;673e   ; 0xCC12: la velocidad vertical, la de la diferencia de filas
	ld a,(0cc16h)		;6742
	ld e,a			;6745
	call por_la_velocidad		;6746
	ld a,(0cc11h)		;6749
	and a			;674c
	call nz,cambia_el_signo		;674d
	ld (0cc14h),de		;6750   ; Y 0xCC14: la horizontal
	ret			;6754
mide_la_distancia_a_la_nave:		; Saca las dos diferencias en valor absoluto, apunta sus signos en 0xCC10 y 0xCC11, y de la pareja saca el angulo
	ld hl,0cc10h		;6755
	ld (hl),000h		;6758
	ld a,(0c204h)		;675a   ; 0xC204: la fila de la nave
	sub e			;675d
	jr nc,L_6763		;675e
	neg		;6760   ; En negativo, se apunta el signo
	inc (hl)			;6762
L_6763:
	inc hl			;6763
	ld (hl),000h		;6764
	and 0f0h		;6766
	ld e,a			;6768
	ld a,(0c206h)		;6769   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC206: su columna
	sub d			;676c
	jr nc,L_6772		;676d
	neg		;676f
	inc (hl)			;6771
L_6772:
	ld d,a			;6772
	ld hl,0c115h		;6773   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),000h		;6776
	add a,e			;6778   ; Con la suma de las dos por debajo de 0x30, la nave esta pegada
	jr c,L_6780		;6779
	cp 030h		;677b
	jr nc,L_6780		;677d
	inc (hl)			;677f
L_6780:
	ld a,d			;6780
	rra			;6781   ; El nibble alto de una y la otra: el indice de la tabla de 0x67D3
	rra			;6782
	rra			;6783
	rra			;6784
	and 00fh		;6785
	add a,e			;6787
	ld hl,067d3h		;6788
	call suma_a_a_hl		;678b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;678e
	ld (0cc17h),a		;678f   ; 0xCC17 se queda con el angulo
	ld c,a			;6792
	ld hl,(0cc10h)		;6793
	ld a,h			;6796
	ld b,000h		;6797
	and a			;6799
	jr z,L_679E		;679a
	ld b,080h		;679c
L_679E:
	cp l			;679e   ; Y 0xCC18 con el cuadrante, que sale de los dos signos
	ld a,c			;679f
	jr z,L_67A4		;67a0
	neg		;67a2
L_67A4:
	add a,b			;67a4
	ld (0cc18h),a		;67a5   ; DISCO: al gancho en vez de `ld (0ec18h),a`
	ret			;67a8
cambia_el_signo:		; Complemento a dos de DE
	ld a,d			;67a9   ; Complemento a dos: el otro sentido
	cpl			;67aa
	ld d,a			;67ab
	ld a,e			;67ac
	cpl			;67ad
	ld e,a			;67ae
	inc de			;67af
	ret			;67b0
por_la_velocidad:		; Multiplica la componente por la velocidad de 0xC110 y se queda con la parte alta, corrida tres bits
	ld a,(0c110h)		;67b1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC110: la velocidad del disparo
	ld h,a			;67b4
	call multiplica_h_por_e		;67b5
	xor a			;67b8
	add hl,hl			;67b9   ; Tres veces por dos, quedandose con el acarreo
	adc a,a			;67ba   ; Y otra vez por dos
	add hl,hl			;67bb
	adc a,a			;67bc
	add hl,hl			;67bd
	adc a,a			;67be
	ld l,h			;67bf
	ld h,a			;67c0
	ex de,hl			;67c1
	ret			;67c2
multiplica_h_por_e:		; Multiplicacion de 8 por 8 hecha a mano: ocho `add hl,hl` sumando DE cuando sale acarreo. Devuelve el producto en HL.
	ld b,008h		;67c3   ; Ocho vueltas de desplazar y sumar: el clasico
	ld l,000h		;67c5
	ld d,l			;67c7
L_67C8:
	add hl,hl			;67c8
	jr nc,L_67CC		;67c9
	add hl,de			;67cb
L_67CC:
	djnz L_67C8		;67cc
	ret			;67ce

; ----------------------------------------------------------------------
; DATOS tabla_674F: Cuatro bytes por delante de la base 0x67D3.
;   0x67cf..0x67d3  (4 bytes)
DATA_tabla_674F:
	defb 040h,000h,080h,0c0h	; 67cf

; ----------------------------------------------------------------------
; DATOS angulos: Doscientos cincuenta y seis bytes que 0x6788 indexa con el
;   nibble alto de una diferencia y el de la otra: de la pareja (dx, dy) sale
;   el angulo con el que luego se lee el cuarto de seno de 0x68D3.
;   0x67d3..0x68d3  (256 bytes)
DATA_angulos:
	defb 020h,00dh,008h,006h,004h,004h,003h,003h,002h,002h,002h,002h,001h,001h,001h,001h	; 67d3   ...............
	defb 033h,020h,016h,010h,00dh,00bh,009h,008h,007h,006h,006h,005h,005h,004h,004h,004h	; 67e3  3 ..............
	defb 038h,02ah,020h,019h,015h,011h,00fh,00dh,00ch,00ah,009h,009h,008h,007h,007h,006h	; 67f3  8* .............
	defb 03ah,02fh,027h,020h,01bh,017h,014h,012h,010h,00eh,00dh,00ch,00bh,00ah,00ah,009h	; 6803  :/' ............
	defb 03bh,033h,02bh,025h,020h,01ch,019h,016h,014h,012h,010h,00fh,00eh,00dh,00ch,00bh	; 6813  .3+% ...........
	defb 03ch,035h,02eh,029h,024h,020h,01ch,01ah,017h,015h,014h,012h,011h,010h,00fh,00eh	; 6823  <5.)$ ..........
	defb 03dh,037h,031h,02ch,027h,023h,020h,01dh,01ah,018h,016h,015h,013h,012h,011h,010h	; 6833  =71,'# .........
	defb 03dh,038h,033h,02eh,02ah,026h,023h,020h,01dh,01bh,019h,017h,016h,015h,013h,012h	; 6843  =83.*&# ........
	defb 03dh,039h,034h,030h,02ch,028h,025h,022h,020h,01eh,01ch,01ah,018h,017h,015h,014h	; 6853  =940,(%" .......
	defb 03eh,039h,035h,031h,02eh,02ah,027h,025h,022h,020h,01eh,01ch,01ah,019h,017h,016h	; 6863  >951.*'%" ......
	defb 03eh,03ah,036h,033h,02fh,02ch,029h,027h,024h,022h,020h,01eh,01ch,01bh,019h,018h	; 6873  >:63/,)'$" .....
	defb 03eh,03bh,037h,034h,031h,02eh,02bh,028h,026h,024h,022h,020h,01eh,01dh,01bh,01ah	; 6883  >.741.+(&$" ....
	defb 03eh,03bh,038h,035h,032h,02fh,02ch,02ah,028h,025h,023h,022h,020h,01eh,01dh,01ch	; 6893  >.852/,*(%#" ...
	defb 03eh,03bh,038h,036h,033h,030h,02eh,02bh,029h,027h,025h,023h,021h,020h,01eh,01dh	; 68a3  >.8630.+)'%#! ..
	defb 03eh,03ch,039h,036h,034h,031h,02fh,02ch,02ah,028h,026h,025h,023h,021h,020h,01eh	; 68b3  ><9641/,*(&%#! .
	defb 03fh,03ch,039h,037h,034h,032h,030h,02dh,02bh,029h,028h,026h,024h,023h,021h,020h	; 68c3  ?<97420-+)(&$#!

; ----------------------------------------------------------------------
; DATOS cuarto_de_seno: Sesenta y cuatro bytes que son UN CUARTO DE SENO, de 0
;   a 255: comparados con 255*sen(k/63*90) el error maximo es de 1,9. 0x6726
;   los lee DOS veces, una con el indice y otra con 0x3F menos el indice, y
;   asi saca el seno y el coseno del mismo angulo de una sola tabla; la
;   comprobacion pitagorica -t[k]^2 mas t[63-k]^2- da entre 0,98 y 1,00 veces
;   255 al cuadrado.
;   0x68d3..0x6913  (64 bytes)
DATA_cuarto_de_seno:
	defb 000h,006h,00ch,012h,019h,01fh,026h,02ch,032h,038h,03eh,044h,04ah,050h,056h,05ch	; 68d3  ......&,28>DJPV\
	defb 062h,068h,06dh,073h,079h,07eh,084h,089h,08eh,093h,099h,09eh,0a2h,0a7h,0ach,0b1h	; 68e3  bhmsy~..........
	defb 0b5h,0b9h,0beh,0c2h,0c6h,0cah,0ceh,0d1h,0d5h,0d8h,0dch,0dfh,0e2h,0e5h,0e7h,0eah	; 68f3  ................
	defb 0edh,0efh,0f1h,0f3h,0f5h,0f7h,0f8h,0fah,0fbh,0fch,0fdh,0feh,0feh,0ffh,0ffh,0ffh	; 6903  ................

; ======================================================================
; CODIGO 0x6913..0x6bc6  (691 bytes)
; ======================================================================


apunta_las_casillas_de_todos:		; Le calcula a cada objeto la casilla de pantalla en la que cae, para los doce de 0xC300 y los diez de 0xC500
	call los_doce_de_e300		;6913   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call guarda_lo_de_debajo_del_laser		;6916   ; Y una rutina del banco 3
	call los_de_e500_si_toca		;6919
	call hay_algo_en_e151		;691c   ; Y los diez de 0xC500
	ret c			;691f
los_diez_de_e500:		; Los diez objetos de 0xC500
	ld ix,0c500h		;6920
	ld b,00ah		;6924
	jr L_6935		;6926
los_de_e500_si_toca:		; Solo con 0xC1B0 puesto
	ld a,(0c1b0h)		;6928
	or a			;692b
	ret z			;692c
	jr los_diez_de_e500		;692d
los_doce_de_e300:		; Los doce objetos de 0xC300
	ld ix,0c300h		;692f   ; Las doce ranuras de 0xC300
	ld b,00ch		;6933
L_6935:
	push bc			;6935   ; Doce
	call casilla_del_objeto		;6936
	pop bc			;6939
	ld de,00020h		;693a   ; Treinta y dos bytes: el objeto siguiente
	add ix,de		;693d
	djnz L_6935		;693f
	ret			;6941
casilla_del_objeto:		; De la X y la Y del objeto saca la casilla del mapa y la guarda en los bytes 30 y 31, y copia dos bytes mas
	ld a,(ix+000h)		;6942
	and a			;6945
	ret z			;6946
	ld a,(ix+00bh)		;6947   ; El byte 11 a cero: no se dibuja con caracteres
	and a			;694a
	ret z			;694b
	ld l,(ix+004h)		;694c   ; La Y y la X
	ld h,(ix+006h)		;694f
	call casilla_a_direccion_de_ram		;6952   ; La rutina del banco 0 que convierte casilla en direccion de RAM
	ld (ix+01eh),l		;6955   ; Los bytes 30 y 31: donde cae
	ld (ix+01fh),h		;6958
	push ix		;695b
	pop de			;695d
	ld a,013h		;695e   ; Trece bytes mas alla
	add a,e			;6960   ; Trece bytes mas alla, la pareja de caracteres
	ld e,a			;6961
	ldi		;6962
	ldi		;6964
	ld bc,0001eh		;6966
	add hl,bc			;6969
	ldi		;696a
	ldi		;696c
	ret			;696e
hay_algo_en_e151:		; Devuelve acarreo si 0xC151 esta a cero o si 0xC152 no lo esta
	ld hl,(0c151h)		;696f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con 0xC151 a cero no hay jefe
	ld a,l			;6972   ; 0xC152 a cero: no hay jefe
	and a			;6973
	scf			;6974
	ret z			;6975
	ld a,h			;6976
	and a			;6977
	ret z			;6978
	scf			;6979
	ret			;697a
corre_los_cuatro_de_e800_y_ea80:		; Con 0xC151 puesto y 0xC152 en 1 o en 4-5, recorre los cuatro pares de ranuras
	ld hl,0c151h		;697b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin jefe no hay nada que guardar
	ld a,(hl)			;697e
	or a			;697f
	ret z			;6980
	inc l			;6981   ; 0xC152: el paso del jefe
	ld a,(hl)			;6982
	dec a			;6983
	jp z,L_698C		;6984
	sub 004h		;6987
	cp 002h		;6989
	ret nc			;698b
L_698C:
	ld ix,0c800h		;698c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC800 y su pareja en 0xCA80
	ld iy,0ca80h		;6990
	ld b,004h		;6994   ; Cuatro
L_6996:
	push bc			;6996
	call L_69A8		;6997
	ld de,00008h		;699a   ; Ocho bytes en una tabla y dieciseis en la otra
	add ix,de		;699d
	ld de,00010h		;699f
	add iy,de		;69a2
	pop bc			;69a4
	djnz L_6996		;69a5
	ret			;69a7
L_69A8:
	ld a,(ix+000h)		;69a8   ; La ranura a cero esta libre
	or a			;69ab   ; La posicion del objeto
	ret z			;69ac
	ld l,(ix+002h)		;69ad
	ld h,(ix+003h)		;69b0
	jp L_69EF		;69b3
corre_los_de_e780_y_ea00:		; Ocho pares, o uno solo si 0xC152 vale 6
	ld hl,0c151h		;69b6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;69b9
	or a			;69ba
	ret z			;69bb
	ld b,008h		;69bc   ; Ocho pares
	inc l			;69be
	ld a,(hl)			;69bf
	dec a			;69c0
	jp z,L_69CD		;69c1
	sub 004h		;69c4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Con 0xC152 en 5 tambien
	jp z,L_69CD		;69c6
	dec a			;69c9
	ret nz			;69ca
	ld b,001h		;69cb   ; Y en el 6, uno solo
L_69CD:
	ld ix,0c780h		;69cd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld iy,0ca00h		;69d1
L_69D5:
	push bc			;69d5
	call guarda_lo_que_habia		;69d6
	ld de,00010h		;69d9   ; Dieciseis bytes cada una
	add ix,de		;69dc   ; Dieciseis bytes cada una
	add iy,de		;69de   ; Dieciseis bytes cada una
	pop bc			;69e0
	djnz L_69D5		;69e1
	ret			;69e3
guarda_lo_que_habia:		; Se guarda en la tabla espejo el rectangulo de 4x4 caracteres que hay debajo del objeto, para poder devolverlo
	ld a,(ix+000h)		;69e4
	or a			;69e7
	ret z			;69e8
	ld l,(ix+003h)		;69e9
	ld h,(ix+005h)		;69ec
L_69EF:
	call casilla_a_direccion_de_ram		;69ef   ; La casilla del mapa donde cae
	push iy		;69f2
	pop de			;69f4
	ld a,004h		;69f5   ; Cuatro filas
L_69F7:
	ld bc,00004h		;69f7   ; Cuatro caracteres por fila
	ldir		;69fa
	ld c,01ch		;69fc   ; 0x1C: lo que falta hasta la fila de abajo
	add hl,bc			;69fe   ; Cuatro caracteres por fila
	dec a			;69ff   ; 0x1C: lo que falta hasta la fila de abajo
	jr nz,L_69F7		;6a00
	ret			;6a02
pinta_todo_lo_del_cuadro:		; La tira de dibujado: los objetos, el fondo, los de 0xC800 y los de 0xC780, cada uno con su rutina
	call devuelve_lo_de_debajo		;6a03
	call dibuja_los_de_e300		;6a06   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call borra_las_cinco		;6a09
	call dibuja_los_de_e500		;6a0c
	call pinta_los_del_fondo		;6a0f
	call borra_las_torretas		;6a12
	call despacha_el_dibujo_del_jefe		;6a15
	call dibuja_los_de_e500_si_toca		;6a18
	ld hl,0c151h		;6a1b   ; 0xC151 dice si hay jefe en pantalla
	ld a,(hl)			;6a1e
	or a			;6a1f
	jp z,borra_los_de_e800		;6a20
	inc l			;6a23
	ld a,(hl)			;6a24
	dec a			;6a25   ; Y 0xC152 en que paso va
	jp z,guarda_lo_de_los_cuatro		;6a26
	inc a			;6a29
	cp 005h		;6a2a   ; Sin jefe, se borran los cuatro de 0xC800
	jp nc,guarda_lo_de_los_cuatro		;6a2c
	jp borra_los_de_e800		;6a2f
dibuja_los_de_e500_si_toca:		; Solo si hay algo en 0xC151
	call hay_algo_en_e151		;6a32
	ret c			;6a35
L_6A36:
	ld ix,0c500h		;6a36   ; Las diez ranuras de 0xC500
	ld b,00ah		;6a3a
	jr dibuja_dos_por_dos		;6a3c
dibuja_los_de_e500:		; Solo con 0xC1B0 puesto
	ld a,(0c1b0h)		;6a3e
	or a			;6a41
	ret z			;6a42
	jr L_6A36		;6a43
dibuja_los_de_e300:		; Los doce objetos
	ld ix,0c300h		;6a45   ; Y las doce de 0xC300
	ld b,00ch		;6a49
dibuja_dos_por_dos:		; Escribe en el mapa los cuatro caracteres del objeto: dos arriba y dos en la fila de abajo
	ld a,(ix+000h)		;6a4b
	and a			;6a4e
	jr z,L_6A7B		;6a4f
	ld a,(ix+00bh)		;6a51   ; El byte 11 a cero: este no se dibuja asi
	and a			;6a54
	jr z,L_6A7B		;6a55
	ld a,(ix+006h)		;6a57   ; Pasada la X 0xF8, tampoco
	cp 0f8h		;6a5a
	jr nc,L_6A7B		;6a5c
	ld l,(ix+01eh)		;6a5e   ; La casilla, de los bytes 30 y 31
	ld h,(ix+01fh)		;6a61
	ld a,(ix+013h)		;6a64   ; Los bytes 19 y 20: los dos caracteres de arriba
	ld (hl),a			;6a67
	inc hl			;6a68
	ld a,(ix+014h)		;6a69
	ld (hl),a			;6a6c
	ld a,01fh		;6a6d   ; 0x1F: la fila de abajo
	call suma_a_a_hl		;6a6f
	ld a,(ix+015h)		;6a72   ; Y los bytes 21 y 22: los dos de abajo
	ld (hl),a			;6a75
	inc hl			;6a76
	ld a,(ix+016h)		;6a77
	ld (hl),a			;6a7a
L_6A7B:
	ld de,00020h		;6a7b   ; Treinta y dos bytes: el objeto siguiente
	add ix,de		;6a7e
	djnz dibuja_dos_por_dos		;6a80
	ret			;6a82
guarda_lo_de_los_cuatro:		; Los cuatro de 0xC800, con su tabla espejo en 0xCA80
	ld ix,0c800h		;6a83   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld iy,0ca80h		;6a87
	ld b,004h		;6a8b
L_6A8D:
	push bc			;6a8d   ; Cuatro objetos
	call guarda_lo_de_uno		;6a8e
	ld de,00008h		;6a91   ; Ocho bytes en una tabla y dieciseis en la otra
	add ix,de		;6a94
	ld de,00010h		;6a96
	add iy,de		;6a99
	pop bc			;6a9b
	djnz L_6A8D		;6a9c
	ret			;6a9e
guarda_lo_de_uno:		; La casilla de ese objeto, y a copiar
	ld a,(ix+000h)		;6a9f   ; La ranura a cero esta libre
	or a			;6aa2   ; La ranura a cero esta libre
	ret z			;6aa3   ; La posicion del objeto
	ld l,(ix+002h)		;6aa4
	ld h,(ix+003h)		;6aa7
	jr copia_cuatro_por_cuatro		;6aaa
guarda_lo_de_e780:		; Un solo objeto de 0xC780
	ld ix,0c780h		;6aac   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld iy,0ca00h		;6ab0
	jp guarda_uno_de_e780		;6ab4
guarda_lo_de_los_ocho:		; Los ocho de 0xC780, con su espejo en 0xCA00
	ld b,008h		;6ab7
	ld ix,0c780h		;6ab9
	ld iy,0ca00h		;6abd
L_6AC1:
	push bc			;6ac1   ; Dieciseis bytes cada una
	call guarda_uno_de_e780		;6ac2
	ld de,00010h		;6ac5   ; Dieciseis bytes: la pieza siguiente
	add ix,de		;6ac8
	add iy,de		;6aca
	pop bc			;6acc
	djnz L_6AC1		;6acd
	ret			;6acf
guarda_uno_de_e780:		; Igual, pero con la posicion en los bytes 3 y 5
	ld a,(ix+000h)		;6ad0
	or a			;6ad3
	ret z			;6ad4
	ld l,(ix+003h)		;6ad5   ; La posicion de la pieza
	ld h,(ix+005h)		;6ad8
copia_cuatro_por_cuatro:		; Copia el rectangulo de cuatro por cuatro caracteres de la pantalla a la tabla espejo
	call casilla_a_direccion_de_ram		;6adb   ; La casilla del mapa donde cae
	push iy		;6ade
	pop de			;6ae0
	ex de,hl			;6ae1
	ld a,004h		;6ae2   ; Cuatro filas
L_6AE4:
	ld bc,00004h		;6ae4   ; Cuatro caracteres por fila
	ldir		;6ae7
	ld c,01ch		;6ae9   ; Y 0x1C hasta la fila siguiente
	ex de,hl			;6aeb
	add hl,bc			;6aec
	ex de,hl			;6aed
	dec a			;6aee
	jr nz,L_6AE4		;6aef
	ret			;6af1

; ----------------------------------------------------------------------
; SACAR UN OBJETO NUEVO A LA PANTALLA
; Esta es la rutina mas llamada del banco: la usan todos los motores de
; enemigo para soltar un disparo, una explosion o un enemigo nuevo. Se le
; entra con A = el tipo, DE = donde va y C = un ajuste, y ella busca una
; ranura libre en la tabla de objetos, la rellena con la ficha que le toca
; al tipo -cuatro bytes de la tabla de 0x6C23- y sube la cuenta de vivos.
; Tres tipos se salen de lo normal: el 0x1E necesita TRES ranuras seguidas
; (por eso 0x6B21 busca tres huecos consecutivos y suma dos a la cuenta),
; el 0x0E va a otra tabla -la de 0xE460, de ocho ranuras de 0x20 bytes
; contando hacia atras- y los demas a la de 0xE300, doce ranuras.
; ----------------------------------------------------------------------
saca_un_objeto:		; Busca ranura libre y monta ahi un objeto del tipo A, en la posicion DE
	ld (0cc19h),de		;6af2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Donde va, apuntado en 0xCC19
	ld (0c120h),a		;6af6   ; Y el tipo, en 0xC120
	xor a			;6af9
	ld (0c124h),a		;6afa
	ld a,c			;6afd
	ld (0c121h),a		;6afe
	ld a,(0c120h)		;6b01
	cp 01eh		;6b04   ; El tipo 0x1E ocupa tres ranuras
	jp z,busca_tres_ranuras_seguidas		;6b06
	sub 00eh		;6b09   ; Y el 0x0E va a la otra tabla
	jr z,busca_en_la_otra_tabla		;6b0b
	ld hl,0c300h		;6b0d   ; Las doce ranuras de 0xC300, de 0x20 en 0x20
	ld b,00ch		;6b10
	ld de,00020h		;6b12
	xor a			;6b15
	jr busca_ranura_libre		;6b16
busca_tres_ranuras_seguidas:		; El objeto grande necesita tres huecos consecutivos; si no los hay, no sale
	ld hl,0c300h		;6b18   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,00ch		;6b1b
	ld de,00020h		;6b1d
	xor a			;6b20
L_6B21:
	ld b,003h		;6b21   ; Tres seguidos
L_6B23:
	cp (hl)			;6b23   ; Tres huecos seguidos
	add hl,de			;6b24   ; Se compara con cero: ranura libre
	jr nz,L_6B2E		;6b25   ; Treinta y dos bytes: la ranura siguiente
	dec b			;6b27
	jr z,L_6B32		;6b28
	dec c			;6b2a
	jr nz,L_6B23		;6b2b
	ret			;6b2d
L_6B2E:
	dec c			;6b2e
	jr nz,L_6B21		;6b2f
	ret			;6b31
L_6B32:
	ld de,0ffa0h		;6b32   ; Se retrocede a la primera de las tres
	add hl,de			;6b35
	exx			;6b36
	ld hl,0c126h		;6b37   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y dos mas en la cuenta de vivos: son tres ranuras
	inc (hl)			;6b3a
	inc (hl)			;6b3b
	exx			;6b3c
	jr monta_el_objeto		;6b3d
busca_en_la_otra_tabla:		; El tipo 0x0E vive en 0xC460, ocho ranuras contadas hacia atras
	ld de,0ffe0h		;6b3f   ; El tipo 0x0E va a la tabla de 0xE460
	ld b,008h		;6b42
	ld hl,0c460h		;6b44   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Ocho ranuras contando hacia atras
busca_ranura_libre:		; La primera con el primer byte a cero
	cp (hl)			;6b47
	jr z,monta_el_objeto		;6b48
	add hl,de			;6b4a
	djnz busca_ranura_libre		;6b4b
	ret			;6b4d
monta_el_objeto:		; Rellena la ranura: tipo, contadores a cero, la posicion, y los cuatro bytes de la tabla de 0x6C23
	ld de,(0cc19h)		;6b4e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La posicion, que se aparco en 0xCC19
	exx			;6b52
	ld hl,0c126h		;6b53   ; Una mas en la cuenta de objetos vivos
	inc (hl)			;6b56
	exx			;6b57
	push hl			;6b58
	pop ix		;6b59
	ld a,(0c120h)		;6b5b
	ld (0c124h),a		;6b5e
	ld (ix+01bh),003h		;6b61   ; El byte 27 a tres
	ld (hl),a			;6b65
	inc l			;6b66
	xor a			;6b67
	ld (hl),a			;6b68
	inc l			;6b69
	ld (hl),a			;6b6a
	inc l			;6b6b
	inc l			;6b6c
	ld (hl),e			;6b6d   ; La Y va al byte 4...
	inc l			;6b6e
	inc l			;6b6f
	ld (hl),d			;6b70   ; ...y la X al 6
	ld de,00005h		;6b71
	add hl,de			;6b74
	ld de,06c23h		;6b75   ; La tabla de 0x6C23: cuatro bytes por tipo
	ld a,(0c120h)		;6b78   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,a			;6b7b   ; Por cuatro
	add a,a			;6b7c
	add a,e			;6b7d
	ld e,a			;6b7e
	jr nc,L_6B82		;6b7f
	inc d			;6b81
L_6B82:
	ex de,hl			;6b82   ; Tres bytes de la ficha del tipo
	ldi		;6b83
	ldi		;6b85
	ldi		;6b87
	ld a,(0c121h)		;6b89   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (de),a			;6b8c   ; El byte 13: ocho, o seis si es el tipo 0x0D
	and a			;6b8d   ; El tipo 0x0D lleva seis
	jr z,L_6B9E		;6b8e
	ld b,008h		;6b90
	ld a,(0c120h)		;6b92   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 00dh		;6b95
	jr nz,L_6B9B		;6b97
	ld b,006h		;6b99
L_6B9B:
	ld (ix+00dh),b		;6b9b
L_6B9E:
	inc e			;6b9e
	ldi		;6b9f
	call velocidad_del_disparo		;6ba1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La velocidad, que sale de la dificultad y del registro R
	ld (de),a			;6ba4
	inc de			;6ba5
	xor a			;6ba6
	ld (de),a			;6ba7
	ld a,(0c120h)		;6ba8
	cp 002h		;6bab   ; El tipo, otra vez
	jr z,L_6BB7		;6bad
	cp 00ah		;6baf
	jr z,L_6BB7		;6bb1
	cp 00ch		;6bb3
	jr nz,L_6BBF		;6bb5
L_6BB7:
	ld a,001h		;6bb7
	ld (de),a			;6bb9
	inc de			;6bba
	ld a,(0c166h)		;6bbb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC166
	ld (de),a			;6bbe
L_6BBF:
	ld a,(0c120h)		;6bbf   ; Y cada tipo remata su ficha por su cuenta: treinta y una salidas
	dec a			;6bc2
	call despachador		;6bc3

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_6B43: Treinta y una palabras pegadas detras del
;   `call 0x4010` de 0x6B43 del cartucho. Casi todos los destinos caen en el
;   banco 3 (0xA000 del cartucho-0xBFFF del cartucho). (con 51 bytes distintos
;   del cartucho)
;   0x6bc6..0x6c04  (62 bytes)
DATA_tabla_del_despachador_6B43:
	defb 0a3h,06ch,02eh,0a9h,0a6h,0a8h,0dch,0a8h,059h,0aah,0bch,0a9h,0bfh,06ch,034h,0adh	; 6bc6  .l......Y....l4.	DISCO: datos distintos del cartucho (datos tabla_del_despachador_6B43) (desde 0x6BC8, 4 bytes)
	defb 0ach,0adh,0f3h,0adh,03eh,0aeh,08ch,0aeh,01ah,0b0h,0d7h,06ch,0f7h,06ch,034h,06dh	; 6bd6  ....>......l.l4m	DISCO: datos distintos del cartucho (datos tabla_del_despachador_6B43) (desde 0x6BD6, 2 bytes)
	defb 026h,06dh,016h,06ch,016h,06ch,016h,06ch,016h,06ch,03eh,0a8h,045h,0a8h,050h,0a8h	; 6be6  &m.l.l.l.l>.E.P.
	defb 05bh,0a8h,016h,06ch,05fh,0b9h,0d3h,06ch,046h,0bah,076h,0bch,016h,06ch	; 6bf6  [..l_..lF.v..l	DISCO: datos distintos del cartucho (datos tabla_del_despachador_6B43) (desde 0x6BF6, 2 bytes)

; ======================================================================
; CODIGO 0x6c04..0x6c17  (19 bytes)
; ======================================================================


velocidad_del_disparo:		; El escalon de velocidad que diga la dificultad, mas cero a siete del registro R
	push hl			;6c04   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c111h)		;6c05   ; 0xC111 es la dificultad
	ld hl,06c17h		;6c08
	add a,l			;6c0b
	ld l,a			;6c0c
	jr nc,L_6C10		;6c0d
	inc h			;6c0f
L_6C10:
	ld a,r		;6c10   ; El registro R: tres bits de desigualdad
	and 007h		;6c12
	add a,(hl)			;6c14
	pop hl			;6c15
L_6C16:
	ret			;6c16

; ----------------------------------------------------------------------
; DATOS velocidades_por_dificultad: Doce escalones de velocidad, uno por nivel
;   de dificultad (0xE111), en cuesta abajo: 0x80, 0x70, 0x68, 0x60, 0x48,
;   0x40, 0x38, 0x30, 0x28, 0x24, 0x20 y 0x1C. Cuanto mas bajo el numero, mas
;   rapido va el disparo. Los lee 0x6B88 del cartucho, que ademas le suma tres
;   bits del registro R.
;   0x6c17..0x6c23  (12 bytes)
DATA_velocidades_por_dificultad:
	defb 080h,070h,068h,060h,048h,040h,038h,030h,028h,024h,020h,01ch	; 6c17  .ph`H@80($ .

; ----------------------------------------------------------------------
; DATOS fichas_por_tipo: Cuatro bytes por tipo de objeto, que 0x6B75 copia tal
;   cual a la ranura recien montada: es la ficha de arranque de cada bicho.
;   Treinta y dos tipos.
;   0x6c23..0x6ca3  (128 bytes)
DATA_fichas_por_tipo:
	defb 01ah,018h,014h,010h	; 6c23
	defb 001h,000h,000h,001h	; 6c27
	defb 001h,000h,000h,001h	; 6c2b
	defb 000h,08ch,00eh,001h	; 6c2f
	defb 000h,0b0h,002h,001h	; 6c33
	defb 000h,0e8h,00ah,001h	; 6c37
	defb 000h,0a4h,005h,001h	; 6c3b
	defb 001h,004h,000h,001h	; 6c3f
	defb 000h,0bch,004h,001h	; 6c43
	defb 000h,0dch,00ah,001h	; 6c47
	defb 000h,0bch,002h,001h	; 6c4b
	defb 000h,0ech,002h,0ffh	; 6c4f
	defb 001h,029h,000h,001h	; 6c53
	defb 000h,0e0h,004h,005h	; 6c57
	defb 000h,0fch,008h,001h	; 6c5b
	defb 000h,0cch,000h,001h	; 6c5f
	defb 000h,088h,008h,001h	; 6c63
	defb 001h,000h,000h,005h	; 6c67
	defb 000h,000h,000h,000h	; 6c6b
	defb 000h,000h,000h,000h	; 6c6f
	defb 000h,000h,000h,000h	; 6c73
	defb 000h,000h,000h,000h	; 6c77
	defb 001h,037h,000h,001h	; 6c7b
	defb 001h,038h,000h,001h	; 6c7f
	defb 001h,038h,000h,001h	; 6c83
	defb 001h,000h,000h,001h	; 6c87
	defb 001h,000h,000h,001h	; 6c8b
	defb 000h,0f0h,00fh,00ah	; 6c8f
	defb 000h,0cch,009h,001h	; 6c93
	defb 000h,0a0h,006h,001h	; 6c97
	defb 000h,0d0h,007h,005h	; 6c9b
	defb 000h,0e8h,007h,001h	; 6c9f

; ======================================================================
; CODIGO 0x6ca3..0x6d57  (180 bytes)
; ======================================================================


remata_el_tipo_1:		; Le pone la velocidad partida por dos y el dibujo que digan los bits 5 y 6 de 0xC122
	call espera_hasta_el_disparo_siguiente		;6ca3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sra a		;6ca6   ; Partida por dos, con el signo
	ld (ix+010h),a		;6ca8
	ld a,(0c122h)		;6cab
	ld c,a			;6cae
	xor a			;6caf
	bit 5,c		;6cb0   ; El bit 5 de 0xC122...
	jr z,L_6CB6		;6cb2
	ld a,002h		;6cb4
L_6CB6:
	bit 6,c		;6cb6   ; ...y el bit 6: entre los dos eligen uno de cuatro dibujos
	jr nz,L_6CBB		;6cb8
	inc a			;6cba
L_6CBB:
	ld (ix+017h),a		;6cbb
	ret			;6cbe
remata_el_tipo_7:		; El bicho de la escotilla: sale hacia un lado o hacia el otro, segun el bit 0 del tipo de quien lo suelta, y sin velocidad vertical
	ld a,(0c123h)		;6cbf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,00400h		;6cc2   ; 0x0400 hacia la derecha...
	rra			;6cc5
	jr nc,L_6CCB		;6cc6
	ld de,0fc00h		;6cc8   ; ...o 0xFC00 hacia la izquierda
L_6CCB:
	call pon_la_velocidad_vertical		;6ccb
	ld de,00000h		;6cce
	jr pon_la_velocidad_horizontal		;6cd1
remata_con_punteria_lenta:		; Velocidad base 0x50 mas dos veces la dificultad
	ld c,050h		;6cd3
	jr L_6CD9		;6cd5
remata_con_punteria:		; Lo mismo pero con base 0x60
	ld c,060h		;6cd7
L_6CD9:
	ld a,(0c111h)		;6cd9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La dificultad por dos, sumada a la base
	add a,a			;6cdc
	add a,c			;6cdd
	ld (0c110h),a		;6cde
apunta_desde_donde_esta:		; Con la posicion del objeto, calcula las dos velocidades hacia la nave y se las guarda
	ld e,(ix+004h)		;6ce1
	ld d,(ix+006h)		;6ce4
	call apunta_a_la_nave		;6ce7
	ld de,(0cc12h)		;6cea   ; La velocidad vertical...
	call pon_la_velocidad_vertical		;6cee
	ld de,(0cc14h)		;6cf1   ; ...y la horizontal
	jr pon_la_velocidad_horizontal		;6cf5
remata_el_tipo_15:		; Copia las velocidades de 0xC142 y 0xC144, y le pone de seis a ocho de contador con el registro R
	ld hl,(0c142h)		;6cf7   ; La velocidad que lleva el fondo
	ld (ix+007h),l		;6cfa
	ld (ix+008h),h		;6cfd
	ld hl,(0c144h)		;6d00   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (ix+009h),l		;6d03
	ld (ix+00ah),h		;6d06
	ld a,(0c061h)		;6d09   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En la fase 4 el desplazamiento va al reves
	cp 004h		;6d0c
	ld hl,00088h		;6d0e
	jr nz,L_6D16		;6d11
	ld hl,0ff78h		;6d13
L_6D16:
	ld (ix+017h),l		;6d16
	ld (ix+018h),h		;6d19
	ld a,r		;6d1c   ; El registro R otra vez: seis u ocho
	and 002h		;6d1e
	add a,006h		;6d20
	ld (ix+00dh),a		;6d22
	ret			;6d25
remata_el_tipo_16:		; El dibujo sale de 0xCC1B y no lleva velocidad
	ld a,(0cc1bh)		;6d26   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (ix+00ch),a		;6d29   ; El dibujo, del byte 12
	ld de,00000h		;6d2c
	call pon_la_velocidad_vertical		;6d2f   ; Sin velocidad
	jr pon_la_velocidad_horizontal		;6d32
pon_las_dos_velocidades:		; Las dos velocidades, cruzadas: primero la de Y y luego la de X
	ld de,(0cc14h)		;6d34
	call pon_la_velocidad_horizontal		;6d38   ; Primero la de Y...
	ld de,(0cc12h)		;6d3b   ; ...y luego la de X
pon_la_velocidad_vertical:		; La velocidad vertical del objeto, en los bytes 7 y 8
	ld (ix+007h),e		;6d3f
	ld (ix+008h),d		;6d42
	ret			;6d45
pon_la_velocidad_horizontal:		; Y la horizontal, en los bytes 9 y 10
	ld (ix+009h),e		;6d46   ; Los bytes 9 y 10
	ld (ix+00ah),d		;6d49
	ret			;6d4c
reparte_por_la_fase:		; Doce salidas, una por fase
	call L_708D		;6d4d   ; DISCO: cambia en reparte_por_la_fase; en el cartucho, `call mira_que_musica_toca / ld a,(0e061h) / dec a`
	ld a,(0c061h)		;6d50
	dec a			;6d53
	call despachador		;6d54

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_6CD4: Doce palabras pegadas detras del `call
;   0x4010` de 0x6CD4 del cartucho. (con 20 bytes distintos del cartucho)
;   0x6d57..0x6d6f  (24 bytes)
DATA_tabla_del_despachador_6CD4:
	defb 06fh,06dh,0e6h,06dh,027h,06eh,095h,06eh,028h,06fh,070h,06fh,099h,06fh,0c3h,06fh	; 6d57  om.m'n.n(opo.o.o
	defb 017h,070h,020h,070h,029h,070h,032h,070h	; 6d67  .p p)p2p

; ======================================================================
; CODIGO 0x6d6f..0x70fe  (911 bytes)
; ======================================================================


final_de_la_fase_1:		; Espera a la distancia 0x165, enciende el aviso de 0xC140 y deja el limite en 0x1C2
	ld a,(0c065h)		;6d6f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC065: el paso del final de fase
	dec a			;6d72   ; 0xC065: el paso del final de fase
	jr z,espera_a_que_muera		;6d73
	dec a			;6d75
	jr z,enciende_al_jefe		;6d76
	dec a			;6d78
	jr z,acaba_la_fase		;6d79
	ld a,(0c1b0h)		;6d7b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and a			;6d7e
	jr nz,apaga_el_jefe		;6d7f
	ld hl,(0c063h)		;6d81   ; La distancia recorrida...
	ld de,00165h		;6d84   ; ...contra 0x165
	rst 20h			;6d87
	jp z,monta_las_cinco_piezas		;6d88
	ld a,(0c107h)		;6d8b   ; Solo en los pasos con columna nueva
	and a			;6d8e
	ret z			;6d8f
	ld a,001h		;6d90
	ld (0c140h),a		;6d92
	ld hl,001c2h		;6d95   ; Y el desplazamiento se para en 0x1C2
	ld (0c148h),hl		;6d98
sube_el_paso_del_final:		; 0xC065 + 1
	ld hl,0c065h		;6d9b
	inc (hl)			;6d9e
	ret			;6d9f
apaga_el_jefe:		; Con 0xC150 puesto, apaga la bandera y el aviso de 0xC1B0
	ld hl,0c150h		;6da0   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6da3
	and a			;6da4
	ret z			;6da5
	xor a			;6da6
	ld (hl),a			;6da7
	ld (0c1b0h),a		;6da8
	ret			;6dab
espera_a_que_muera:		; Hasta que 0xC150 no se ponga, no se sigue; luego suelta el desplazamiento hasta 0x1C0
	ld hl,0c150h		;6dac   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6daf   ; 0xC150: hasta que no muera, no
	and a			;6db0
	ret z			;6db1
	xor a			;6db2
	ld (0c140h),a		;6db3
	ld hl,001c0h		;6db6   ; El desplazamiento llega hasta 0x1C0
	ld (0c105h),hl		;6db9
	jr sube_el_paso_del_final		;6dbc
enciende_al_jefe:		; 0xC151 a uno: el jefe entra en pantalla
	ld a,(0c107h)		;6dbe
	and a			;6dc1
	ret z			;6dc2
L_6DC3:
	xor a			;6dc3   ; 0xC150 a cero y 0xC114 a uno
	ld (0c150h),a		;6dc4
	inc a			;6dc7
	ld (0c114h),a		;6dc8   ; 0xC114 a uno
	ld hl,00001h		;6dcb   ; Y 0xC151 y 0xC152: el jefe en su primer paso
	ld (0c151h),hl		;6dce
	jr sube_el_paso_del_final		;6dd1
acaba_la_fase:		; Apaga al jefe y, si la nave sigue viva, sube la fase en uno
	ld a,(0c150h)		;6dd3
	and a			;6dd6
	ret z			;6dd7
	ld hl,00000h		;6dd8
	ld (0c151h),hl		;6ddb
	ld a,(0c200h)		;6dde   ; Con 0xC200 en negativo la nave esta muerta
	and a			;6de1
	ret m			;6de2
	jp L_7055		;6de3
final_de_la_fase_2:		; Con la pantalla parada SALTA A LA FASE 9; si no, sigue el guion de cuatro pasos y acaba en la 3
	ld a,(0c1c0h)		;6de6   ; 0xC1C0: la pantalla esta parada
	and a			;6de9
	jr z,L_6DF6		;6dea
	ld a,(0c107h)		;6dec
	and a			;6def
	ret z			;6df0
	ld a,009h		;6df1   ; La fase 9
	jp salta_a_la_fase		;6df3
L_6DF6:
	ld a,(0c065h)		;6df6   ; 0xC065: el paso del final de fase
	dec a			;6df9
	jr z,espera_a_que_muera_y_borra		;6dfa
	dec a			;6dfc
	jr z,enciende_al_jefe_2		;6dfd
	dec a			;6dff
	jr z,acaba_la_fase		;6e00
	ld a,(0c107h)		;6e02   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo en los pasos con columna
	and a			;6e05
	ret z			;6e06
	call arranca_la_lluvia		;6e07
	jr sube_el_paso_del_final		;6e0a
espera_a_que_muera_y_borra:		; Igual, y ademas borra 0xC972
	ld hl,0c150h		;6e0c   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6e0f
	and a			;6e10
	ret z			;6e11
	xor a			;6e12
	ld (hl),a			;6e13
	ld (0c972h),a		;6e14
	ld hl,001dfh		;6e17   ; El desplazamiento llega hasta 0x1DF
	ld (0c105h),hl		;6e1a
	jp sube_el_paso_del_final		;6e1d
enciende_al_jefe_2:		; Lo mismo que 0x6DBE
	ld a,(0c107h)		;6e20
	and a			;6e23
	ret z			;6e24
	jr L_6DC3		;6e25
final_de_la_fase_3:		; Como el anterior, pero la fase a la que salta es la 10
	ld a,(0c1c0h)		;6e27   ; 0xC1C0: la pantalla esta parada
	and a			;6e2a   ; Solo en los pasos con columna
	jr z,L_6E37		;6e2b
	ld a,(0c107h)		;6e2d
	and a			;6e30
	ret z			;6e31
	ld a,00ah		;6e32   ; La fase 10
	jp salta_a_la_fase		;6e34
L_6E37:
	ld a,(0c065h)		;6e37   ; 0xC065: el paso del final de fase
	dec a			;6e3a
	jr z,espera_y_suelta_el_scroll		;6e3b
	dec a			;6e3d
	jr z,enciende_al_jefe_3		;6e3e
	dec a			;6e40
	jp z,acaba_la_fase		;6e41   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c151h)		;6e44   ; 0xC151: si ya hay jefe en pantalla
	or a			;6e47
	jr nz,espera_y_apaga		;6e48
	ld hl,(0c063h)		;6e4a   ; La distancia recorrida...
	ld de,00060h		;6e4d   ; ...contra 0x60
	rst 20h			;6e50
	jr z,el_otro_jefe		;6e51
	ld a,(0c107h)		;6e53   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and a			;6e56
	ret z			;6e57
	ld hl,00101h		;6e58   ; 0x0101 en 0xC151: el jefe, en su primer paso
	ld (0c151h),hl		;6e5b
	jp sube_el_paso_del_final		;6e5e
el_otro_jefe:		; Con 0xC06A puesto sale el jefe 6 en vez del 1
	ld a,(0c06ah)		;6e61   ; 0xC06A: la vuelta que va
	or a			;6e64
	ret z			;6e65
	ld hl,00601h		;6e66
	ld (0c151h),hl		;6e69
	ret			;6e6c
espera_y_apaga:		; Al morir el jefe, apaga las dos banderas
	ld hl,0c150h		;6e6d   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6e70
	and a			;6e71
	ret z			;6e72
	xor a			;6e73
	ld (hl),a			;6e74
	ld (0c151h),a		;6e75
	ret			;6e78
espera_y_suelta_el_scroll:		; Al morir el jefe, apaga las banderas y deja el desplazamiento correr hasta 0x1AF
	ld hl,0c150h		;6e79   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6e7c   ; 0xC150 a cero
	and a			;6e7d
	ret z			;6e7e
	xor a			;6e7f
	ld (hl),a			;6e80
	ld (0c151h),a		;6e81
	ld hl,001afh		;6e84   ; El desplazamiento llega hasta 0x1AF
	ld (0c105h),hl		;6e87
	jp sube_el_paso_del_final		;6e8a
enciende_al_jefe_3:
	ld a,(0c107h)		;6e8d
	and a			;6e90
	ret z			;6e91
	jp L_6DC3		;6e92
final_de_la_fase_4:		; Con la pantalla parada SALTA A LA FASE 11; si no, cinco pasos con dos jefes
	ld a,(0c1c0h)		;6e95   ; 0xC1C0: la pantalla esta parada
	and a			;6e98
	jr z,L_6EA5		;6e99
	ld a,(0c107h)		;6e9b   ; Solo en los pasos con columna
	and a			;6e9e
	ret z			;6e9f
	ld a,00bh		;6ea0   ; La fase 11
	jp salta_a_la_fase		;6ea2
L_6EA5:
	ld a,(0c065h)		;6ea5
	dec a			;6ea8   ; 0xC065: el paso del final de fase
	jr z,el_jefe_de_la_mitad		;6ea9
	dec a			;6eab
	jr z,espera_y_suelta_hasta_1C0		;6eac
	dec a			;6eae
	jr z,enciende_al_jefe_4		;6eaf
	dec a			;6eb1
	jp z,acaba_la_fase		;6eb2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c140h)		;6eb5   ; 0xC140: el aviso de que hay algo esperando
	and a			;6eb8
	jr nz,espera_al_primero		;6eb9
	ld hl,(0c063h)		;6ebb   ; La distancia...
	ld de,00128h		;6ebe   ; ...contra 0x128
	rst 20h			;6ec1
	ret nz			;6ec2
	ld a,002h		;6ec3   ; 0xC140 a dos, el limite en 0xB4 y 0xD0 en 0xC141
	ld (0c140h),a		;6ec5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,000b4h		;6ec8
	ld (0c148h),hl		;6ecb
	ld a,0d0h		;6ece
	ld (0c141h),a		;6ed0
	ret			;6ed3
espera_al_primero:		; Al morir el primero, apaga el aviso y pasa al paso siguiente
	ld hl,0c150h		;6ed4   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6ed7   ; 0xC150: hasta que no muera, no
	and a			;6ed8   ; 0xC150: hasta que no muera, no
	ret z			;6ed9
	xor a			;6eda
	ld (hl),a			;6edb
	ld (0c140h),a		;6edc
	jp sube_el_paso_del_final		;6edf
el_jefe_de_la_mitad:		; A la distancia 0x171 llama al banco 2; si no, saca el jefe 5
	ld a,(0c1b0h)		;6ee2
	and a			;6ee5
	jr nz,espera_al_de_la_mitad		;6ee6
	ld hl,(0c063h)		;6ee8
	ld de,00171h		;6eeb   ; La distancia 0x171
	rst 20h			;6eee
	jp z,monta_las_cinco_piezas		;6eef
	ld a,(0c107h)		;6ef2
	and a			;6ef5
	ret z			;6ef6
	ld hl,00501h		;6ef7   ; 0x0501 en 0xC151: el jefe 5
	ld (0c151h),hl		;6efa
	jp sube_el_paso_del_final		;6efd
espera_al_de_la_mitad:		; Al morir, apaga 0xC1B0
	ld hl,0c150h		;6f00   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6f03
	and a			;6f04
	ret z			;6f05
	xor a			;6f06
	ld (hl),a			;6f07
	ld (0c1b0h),a		;6f08
	ret			;6f0b
espera_y_suelta_hasta_1C0:		; Al morir el jefe, el desplazamiento llega hasta 0x1C0
	ld hl,0c150h		;6f0c   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6f0f
	and a			;6f10
	ret z			;6f11
	xor a			;6f12
	ld (hl),a			;6f13
	ld (0c151h),a		;6f14
	ld hl,001c0h		;6f17   ; El desplazamiento llega hasta 0x1C0
	ld (0c105h),hl		;6f1a
	jp sube_el_paso_del_final		;6f1d
enciende_al_jefe_4:
	ld a,(0c107h)		;6f20   ; Solo en los pasos con columna
	and a			;6f23
	ret z			;6f24
	jp L_6DC3		;6f25
final_de_la_fase_5:		; Cuatro pasos, con dos llamadas al banco 3 y el desplazamiento soltado hasta 0x1FF
	ld a,(0c065h)		;6f28
	dec a			;6f2b   ; 0xC065: el paso del final de fase
	jr z,espera_y_llama_al_banco3		;6f2c
	dec a			;6f2e
	jr z,espera_y_suelta_hasta_1FF		;6f2f
	dec a			;6f31   ; Al paso 4, que acaba la fase
	jr z,enciende_al_jefe_5		;6f32
	dec a			;6f34
	jp z,acaba_la_fase		;6f35   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c107h)		;6f38   ; Solo en los pasos con columna
	and a			;6f3b
	ret z			;6f3c
	call arranca_la_bandada_larga		;6f3d   ; Una rutina del banco 3 monta lo que toque
	jp sube_el_paso_del_final		;6f40
espera_y_llama_al_banco3:		; Al morir, borra 0xC988 y llama otra vez al banco 3
	ld hl,0c150h		;6f43   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6f46
	and a			;6f47
	ret z			;6f48
	xor a			;6f49
	ld (hl),a			;6f4a
	ld (0c988h),a		;6f4b
	call arranca_la_bandada_de_los_grandes		;6f4e
	jp sube_el_paso_del_final		;6f51
espera_y_suelta_hasta_1FF:		; Al morir, borra 0xC990 y el desplazamiento llega hasta 0x1FF
	ld hl,0c150h		;6f54   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6f57
	and a			;6f58
	ret z			;6f59
	xor a			;6f5a
	ld (hl),a			;6f5b   ; Al morir, el desplazamiento llega hasta 0x1FF
	ld (0c990h),a		;6f5c
	ld hl,001ffh		;6f5f
	ld (0c105h),hl		;6f62
	jp sube_el_paso_del_final		;6f65
enciende_al_jefe_5:
	ld a,(0c107h)		;6f68   ; Solo en los pasos con columna
	and a			;6f6b
	ret z			;6f6c
	jp L_6DC3		;6f6d
final_de_la_fase_6:		; Pasada la distancia 0xA0 saca el jefe 2, y al morir deja el limite donde este
	ld a,(0c065h)		;6f70   ; 0xC065: el paso del final de fase
	dec a			;6f73
	jr z,espera_y_para_donde_este		;6f74
	dec a			;6f76
	jp z,acaba_la_fase		;6f77
	ld hl,(0c063h)		;6f7a
	ld de,000a0h		;6f7d   ; La distancia 0xA0
	rst 20h			;6f80
	ret c			;6f81
	ld hl,00201h		;6f82   ; 0x0201 en 0xC151: el jefe 2
	ld (0c151h),hl		;6f85   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp sube_el_paso_del_final		;6f88
espera_y_para_donde_este:		; Al morir el jefe, el limite se queda en la distancia actual
	ld a,(0c150h)		;6f8b   ; 0xC150: hasta que no muera, no
	and a			;6f8e
	ret z			;6f8f
	ld hl,(0c063h)		;6f90
	ld (0c105h),hl		;6f93
	jp L_6DC3		;6f96
final_de_la_fase_7:		; Con la pantalla parada SALTA A LA FASE 12; si no, saca el jefe 3
	ld a,(0c1c0h)		;6f99   ; 0xC1C0: la pantalla esta parada
	and a			;6f9c
	jr z,L_6FA9		;6f9d
	ld a,(0c107h)		;6f9f   ; Solo en los pasos con columna
	and a			;6fa2
	ret z			;6fa3
	ld a,00ch		;6fa4   ; La fase 12
	jp salta_a_la_fase		;6fa6
L_6FA9:
	ld a,(0c065h)		;6fa9
	dec a			;6fac   ; 0xC065: el paso del final de fase
	jp z,acaba_la_fase		;6fad
	ld a,(0c107h)		;6fb0
	and a			;6fb3
	ret z			;6fb4
	ld a,001h		;6fb5   ; 0xC114 a uno
	ld (0c114h),a		;6fb7
	ld hl,00301h		;6fba   ; 0x0301 en 0xC151: el jefe 3
	ld (0c151h),hl		;6fbd
	jp sube_el_paso_del_final		;6fc0
final_de_la_fase_8:		; A la distancia 0x16E saca el jefe 4 y, al matarlo, arranca la explosion del final
	ld a,(0c065h)		;6fc3
	dec a			;6fc6
	jr z,arranca_el_final_del_juego		;6fc7
	dec a			;6fc9
	jp z,acaba_el_final		;6fca
	ld hl,(0c063h)		;6fcd
	ld de,0016eh		;6fd0   ; La distancia 0x16E
	rst 20h			;6fd3
	ret nz			;6fd4
	ld hl,00401h		;6fd5   ; 0x0401 en 0xC151: el jefe 4
	ld (0c151h),hl		;6fd8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0x0401 en 0xC151: el jefe 4
	jp sube_el_paso_del_final		;6fdb
arranca_el_final_del_juego:		; Muerto el ultimo jefe, y con la nave viva, enciende 0xC1D0: la secuencia final
	ld a,(0c150h)		;6fde
	and a			;6fe1
	ret z			;6fe2
	ld hl,00000h		;6fe3
	ld (0c151h),hl		;6fe6
	xor a			;6fe9
	ld (0c150h),a		;6fea
	ld a,(0c200h)		;6fed   ; Con 0xC200 en negativo, la nave ya estaba muerta
	and a			;6ff0
	ret m			;6ff1
	ld hl,00001h		;6ff2   ; 0xC1D0 a uno: arranca la explosion del final
	ld (0c1d0h),hl		;6ff5
	ld hl,00300h		;6ff8   ; 0x0300 en 0xC1D3
	ld (0c1d3h),hl		;6ffb
	ld a,041h		;6ffe   ; El sonido 0x41
	call mira_si_hay_sonido		;7000
	jp sube_el_paso_del_final		;7003
acaba_el_final:		; Apaga 0xC1D0 y pasa de fase
	ld hl,0c150h		;7006   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;7009   ; 0xC150: hasta que no muera, no
	and a			;700a   ; 0xC150: hasta que no muera, no
	ret z			;700b
	ld (hl),000h		;700c
	ld hl,00000h		;700e
	ld (0c1d0h),hl		;7011   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp L_7055		;7014
final_de_la_fase_9:		; Acabado el interludio, se vuelve a la fase 3
	ld a,(0c107h)		;7017
	and a			;701a
	ret z			;701b
	ld a,003h		;701c   ; La fase 3, no un objeto
	jr salta_a_la_fase		;701e
final_de_la_fase_10:		; Se vuelve a la fase 4
	ld a,(0c107h)		;7020   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo en los pasos con columna
	and a			;7023
	ret z			;7024
	ld a,004h		;7025   ; La fase 4
	jr salta_a_la_fase		;7027
final_de_la_fase_11:		; Se vuelve a la fase 5
	ld a,(0c107h)		;7029   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo en los pasos con columna
	and a			;702c
	ret z			;702d
	ld a,005h		;702e   ; La fase 5
	jr salta_a_la_fase		;7030
final_de_la_fase_12:		; Se vuelve a la fase 8, la ultima
	ld a,(0c107h)		;7032   ; DISCO: 65 bytes distintos del cartucho, con bytes de mas o de menos (tras final_de_la_fase_12) | Solo en los pasos con columna
	and a			;7035
	ret z			;7036
	ld a,008h		;7037   ; La fase 8
salta_a_la_fase:		; Le mete a 0xC061 la fase que traiga A, borra los contadores y arranca por 0x40EC; se come la direccion de retorno con un `pop hl`
	ld (0c061h),a		;7039   ; la fase
	xor a			;703c
	ld (0c107h),a		;703d   ; 0xC107, 0xC065 y 0xC1C0 a cero
	ld (0c065h),a		;7040
	ld (0c1c0h),a		;7043
	ld a,0cdh		;7046   ; el 0xCD
	call mira_si_hay_sonido		;7048   ; pedido
	call arranca_la_partida		;704b   ; y la partida
	ld a,01fh		;704e
	ld (0c063h),a		;7050
	pop hl			;7053
	ret			;7054
L_7055:
	ld a,0cdh		;7055
	call mira_si_hay_sonido		;7057
pasa_a_la_fase_siguiente:		; Sube la fase; pasada la octava vuelve a la primera, baja cuatro escalones de dificultad y sube la vuelta
	call sube_la_dificultad		;705a
	xor a			;705d
	ld (0c065h),a		;705e
	ld hl,0c066h		;7061   ; 0xC066 cuenta las fases jugadas
	inc (hl)			;7064
	ld hl,0c061h		;7065
	ld a,(hl)			;7068
	inc a			;7069
	ld (hl),a			;706a
	cp 009h		;706b   ; Pasada la octava, se vuelve a la primera
	jp c,arranca_la_partida		;706d
	ld (hl),001h		;7070
	ld hl,0c111h		;7072   ; Y la dificultad baja cuatro escalones
	ld a,(hl)			;7075
	sub 004h		;7076
	jr nc,L_707B		;7078
	xor a			;707a
L_707B:
	ld (hl),a			;707b
	ld hl,00000h		;707c   ; 0xE06C y 0xE06D a cero
	ld (0c06ch),hl		;707f   ; DISCO: 54 bytes distintos del cartucho, con bytes de mas o de menos (tras pasa_a_la_fase_siguiente)
	ld hl,0c06ah		;7082   ; 0xC06A: la vuelta que va
	inc (hl)			;7085
	jp nz,arranca_la_partida		;7086
	dec (hl)			;7089
	jp arranca_la_partida		;708a
L_708D:
	ld a,(0d200h)		;708d
	cp 032h		;7090
	ret z			;7092
mira_que_musica_toca:		; Busca en la lista de la fase el tramo de distancia en el que se esta y, si la musica es otra, la apunta
	ld a,(0c200h)		;7093   ; Con la nave muerta, no
	and a			;7096
	ret m			;7097
	ld a,(0c1c0h)		;7098   ; Ni con la pantalla parada
	and a			;709b
	ret nz			;709c
	ld a,(0c114h)		;709d   ; Ni con 0xC114 puesto
	and a			;70a0
	ret nz			;70a1
	ld hl,0c113h		;70a2   ; 0xC113: ya hay un cambio de musica pendiente
	ld a,(hl)			;70a5
	and a			;70a6
	jr nz,L_70DE		;70a7
	ld a,(0c061h)		;70a9
	ld hl,070fch		;70ac   ; La tabla de 0x70FC: una lista por fase
	call dame_palabra		;70af
	ld c,e			;70b2
	ld b,d			;70b3
	ld hl,(0c063h)		;70b4   ; La distancia recorrida
L_70B7:
	ld a,(bc)			;70b7   ; Cada renglon: dos bytes de distancia y uno de musica
	ld e,a			;70b8
	inc bc			;70b9
	ld a,(bc)			;70ba
	ld d,a			;70bb
	inc bc			;70bc
	rst 20h			;70bd   ; DCOMPR: se busca el tramo
	jr c,L_70C3		;70be
	inc bc			;70c0
	jr L_70B7		;70c1
L_70C3:
	ld a,(bc)			;70c3   ; la musica de la tabla
	and 07fh		;70c4   ; DISCO: 167 bytes distintos del cartucho, con bytes de mas o de menos (tras mira_que_musica_toca)
	ld hl,0d200h		;70c6   ; contra la que suena (0xD200)
	cp (hl)			;70c9
	ret z			;70ca   ; la misma: nada
	or 080h		;70cb   ; con el bit 7...
	ld (0c113h),a		;70cd   ; ...en 0xC113
	ld a,002h		;70d0
	ld (0c119h),a		;70d2
	ld a,(hl)			;70d5
	and a			;70d6
	ret z			;70d7
	ld a,0d1h		;70d8   ; 0xD1
	call mira_si_hay_sonido		;70da   ; pedido
	ret			;70dd
L_70DE:
	ld a,(0d480h)		;70de   ; 0xD480 bit 0
	rra			;70e1
	ret c			;70e2   ; puesto: nada
	ld a,(hl)			;70e3
	cp 0ffh		;70e4   ; 0xFF: nada
	ret z			;70e6
	ld hl,0c119h		;70e7   ; la cuenta de 0xC119
	dec (hl)			;70ea
	jr z,L_70F3		;70eb
	ld a,0d0h		;70ed   ; 0xD0
	call mira_si_hay_sonido		;70ef   ; pedido
	ret			;70f2
L_70F3:
	cp 0ffh		;70f3   ; 0xFF: nada
	ret z			;70f5
	call mira_si_hay_sonido		;70f6   ; pedido
	xor a			;70f9   ; 0xC113 a cero
	ld (0c113h),a		;70fa
	ret			;70fd

; ----------------------------------------------------------------------
; DATOS tabla_7056_70FE: parte (0x7058-0x70CA del cartucho) de tabla_7056:
;   Palabras que 0x701C del cartucho indexa con la base 0x7056 del cartucho:
;   0x7070 del cartucho, 0x7079 del cartucho, 0x7082 del cartucho, 0x708B del
;   cartucho, ... todas de este mismo banco. (con 43 bytes distintos del
;   cartucho)
;   0x70fe..0x7170  (114 bytes)
DATA_tabla_7056_70FE:
	defb 016h,071h,01fh,071h,028h,071h,031h,071h,03ah,071h,043h,071h,04ch,071h,055h,071h	; 70fe  .q.q(q1q:qCqLqUq
	defb 05eh,071h,05eh,071h,064h,071h,06ah,071h,078h,000h,0ach,08ah,001h,0afh,0ffh,0ffh	; 710e  ^q^qdqjqx.......
	defb 0b5h,078h,000h,0ach,0b1h,001h,096h,0ffh,0ffh,0b5h,074h,000h,0ach,08ch,001h,098h	; 711e  .x........t.....
	defb 0ffh,0ffh,0b5h,078h,000h,0ach,08bh,001h,09ah,0ffh,0ffh,0b5h,078h,000h,0ach,0c3h	; 712e  ...x........x...
	defb 001h,0a2h,0ffh,0ffh,0b5h,090h,000h,0ach,068h,001h,09ch,0ffh,0ffh,0b5h,078h,000h	; 713e  ........h.....x.
	defb 0ach,05fh,001h,09eh,0ffh,0ffh,0b5h,044h,000h,0ach,085h,001h,0a0h,0ffh,0ffh,0b5h	; 714e  ._.....D........
	defb 0ffh,000h,0a4h,0ffh,0ffh,0ffh,0bfh,000h,0a4h,0ffh,0ffh,0ffh,07fh,001h,0a4h,0ffh	; 715e  ................
	defb 0ffh,0ffh	; 716e

; ======================================================================
; CODIGO 0x7170..0x722f  (191 bytes)
; ======================================================================


sube_la_dificultad:		; Un escalon mas en 0xC111, hasta el 0x0F
	ld c,001h		;7170
	ld hl,0c111h		;7172   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;7175
	add a,c			;7176
	cp 010h		;7177   ; Dieciseis escalones como mucho
	ret nc			;7179
	ld (hl),a			;717a
	ret			;717b
corre_la_tanda_de_enemigos:		; Con 0xC140 puesto, va soltando enemigos del tipo 0x0F cada dos cuadros hasta agotar la cuenta de 0xC148
	ld a,(0c1c0h)		;717c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;717f
	ret nz			;7180
	ld a,(0c140h)		;7181   ; 0xC140: la tanda en marcha
	dec a			;7184
	ret m			;7185
	jr z,L_7197		;7186
	ld hl,0c141h		;7188
	ld a,(0c100h)		;718b   ; En los pasos con columna, la tanda se corre ocho puntos a la izquierda
	and a			;718e
	ld a,(hl)			;718f
	jr z,L_7197		;7190
	sub 008h		;7192
	ld (hl),a			;7194
	jr c,acaba_la_tanda_de_enemigos		;7195
L_7197:
	ld a,(0c003h)		;7197   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Uno de cada dos cuadros
	and 001h		;719a
	ret nz			;719c
	ld hl,(0c148h)		;719d   ; 0xC148: los que quedan por salir
	dec hl			;71a0
	ld (0c148h),hl		;71a1
	ld a,l			;71a4
	or h			;71a5
	jr z,acaba_la_tanda_de_enemigos		;71a6
	call suena_al_llegar		;71a8
	call pon_donde_sale		;71ab
	call velocidad_de_la_tanda		;71ae
	ld de,(0c146h)		;71b1   ; Y sale un enemigo del tipo 0x0F
	ld a,00fh		;71b5   ; El objeto 0x0F: el enemigo de la tanda
	ld c,000h		;71b7   ; Sin ajuste
	jp saca_un_objeto		;71b9
acaba_la_tanda_de_enemigos:		; 0xC150 a uno: la tanda esta agotada
	ld a,001h		;71bc
	ld (0c150h),a		;71be
	ret			;71c1
pon_donde_sale:		; Con 0xC140 en uno, alterna entre las dos posiciones de 0x722F segun el bit 0 de la cuenta
	ld a,(0c140h)		;71c2
	dec a			;71c5
	jr nz,pon_donde_sale_por_altura		;71c6
	ld hl,0722fh		;71c8
	ld a,(0c148h)		;71cb   ; El bit 0 de la cuenta: una vez arriba y otra abajo
	and 001h		;71ce   ; El bit 0: una vez arriba y otra abajo
	call dame_palabra		;71d0
	ld (0c146h),de		;71d3
	ret			;71d7
pon_donde_sale_por_altura:		; Con 0xC140 en dos, la posicion sale de la altura de 0xC141 y la columna 0x20
	ld a,(0c141h)		;71d8
	ld h,a			;71db
	ld l,020h		;71dc
	ld (0c146h),hl		;71de
	ret			;71e1
velocidad_de_la_tanda:		; El registro R elige una de las ocho parejas de velocidad de 0x7233; en la fase 1 se le da la vuelta, y a media tanda se parte por dos
	ld a,r		;71e2   ; El registro R: una de ocho parejas
	and 007h		;71e4
	add a,a			;71e6   ; Por dos: dos palabras por pareja
	ld hl,07233h		;71e7
	call dame_palabra		;71ea
	inc hl			;71ed
	ld c,(hl)			;71ee
	inc hl			;71ef
	ld b,(hl)			;71f0
	ld a,(0c061h)		;71f1
	dec a			;71f4   ; En la fase 1, al reves
	call z,cambia_el_signo		;71f5
	ld hl,(0c148h)		;71f8
	push de			;71fb
	ld de,001a4h		;71fc   ; Pasada la mitad de la tanda...
	ld a,(0c140h)		;71ff
	dec a			;7202
	jr z,L_7208		;7203
	ld de,000a5h		;7205
L_7208:
	rst 20h			;7208
	pop de			;7209
	jr c,L_7214		;720a
	sra d		;720c   ; ...la velocidad se parte por dos
	rr e		;720e
	sra b		;7210
	rr c		;7212
L_7214:
	ld (0c142h),de		;7214   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC142: la velocidad vertical del fondo
	ld e,c			;7218
	ld d,b			;7219
	ld a,(0c140h)		;721a
	dec a			;721d
	ld c,002h		;721e
	jr z,L_7223		;7220
	dec c			;7222
L_7223:
	ld a,(0c148h)		;7223   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y un bit de la cuenta le da la vuelta a la horizontal: los enemigos salen alternos
	and c			;7226
	call nz,cambia_el_signo		;7227
	ld (0c144h),de		;722a   ; Y 0xC144: la horizontal
	ret			;722e

; ----------------------------------------------------------------------
; DATOS tabla_7189: Cuatro bytes que lee 0x7122 del cartucho.
;   0x722f..0x7233  (4 bytes)
DATA_tabla_7189:
	defb 07fh,0bch,07fh,03ch	; 722f

; ----------------------------------------------------------------------
; DATOS tabla_718D: Treinta y dos bytes que lee 0x7141 del cartucho.
;   0x7233..0x7253  (32 bytes)
DATA_tabla_718D:
	defb 000h,00bh,080h,001h	; 7233
	defb 080h,00ah,000h,002h	; 7237
	defb 080h,00bh,000h,004h	; 723b
	defb 000h,00ah,090h,001h	; 723f
	defb 080h,00ah,0b0h,001h	; 7243
	defb 040h,00bh,000h,003h	; 7247
	defb 070h,00ah,080h,002h	; 724b
	defb 060h,00ah,040h,002h	; 724f

; ======================================================================
; CODIGO 0x7253..0x730f  (188 bytes)
; ======================================================================


mira_si_choca_con_el_mapa_2:		; Le pasa al banco 2 la posicion del objeto, con 0x10 de correccion si el bit 7 del byte 8 esta a cero
	call suma_la_aceleracion_vertical		;7253
L_7256:
	ld l,(ix+004h)		;7256   ; La posicion del objeto
	ld h,(ix+006h)		;7259   ; La posicion del objeto
	bit 7,(ix+008h)		;725c   ; El bit 7 del byte 8 dice si se corre 0x10
	jr nz,L_7266		;7260
	ld a,l			;7262
	add a,010h		;7263
	ld l,a			;7265
L_7266:
	call choca_con_el_mapa		;7266   ; Y el banco 2 responde
	ret nc			;7269   ; DISCO: cambia en mira_si_choca_con_el_mapa_2; en el cartucho, `ret nc / jp revienta_el_enemigo / ld hl,(0e148h)`
	jp revienta_el_enemigo		;726a
suena_al_llegar:		; En la fase 1, a la cuenta 0x1C1 suena el 0x32; en las demas, a la 0xB3 suena el 0x13
	ld hl,(0c148h)		;726d
	ld a,(0c061h)		;7270
	dec a			;7273
	jr nz,L_7289		;7274
	ld de,001c1h		;7276   ; En la fase 1, a la cuenta 0x1C1
	rst 20h			;7279
	ret nz			;727a
	xor a			;727b
	ld (0c044h),a		;727c   ; DISCO: 10 bytes distintos del cartucho, con bytes de mas o de menos (tras suena_al_llegar)
	ld a,0d0h		;727f
	call mira_si_hay_sonido		;7281
	ld a,032h		;7284   ; El sonido 0x32
	jp mira_si_hay_sonido		;7286
L_7289:
	ld de,000b3h		;7289   ; Y en las demas, a la 0xB3
	rst 20h			;728c
	ret nz			;728d
	ld a,013h		;728e   ; El sonido 0x13
	jp mira_si_hay_sonido		;7290
L_7293:
	ld a,(0c190h)		;7293   ; DISCO: 12 bytes distintos del cartucho, con bytes de mas o de menos (tras corre_la_nave)
	dec a			;7296
	jr z,L_72C8		;7297
	dec a			;7299
	jr z,L_72E9		;729a
	ld hl,0c300h		;729c
	ld de,00020h		;729f
	ld b,00ch		;72a2
L_72A4:
	ld a,(hl)			;72a4
	and a			;72a5
	ret nz			;72a6
	add hl,de			;72a7
	djnz L_72A4		;72a8
	ld a,040h		;72aa   ; 0x40 cuadros
	ld (0c153h),a		;72ac   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,00000h		;72af
	ld (0c116h),hl		;72b2
	ld hl,(0c063h)		;72b5
	ld de,000ffh		;72b8   ; La distancia 0xFF
	rst 20h			;72bb
	jr c,L_72C3		;72bc
	ld a,002h		;72be
	ld (0c116h),a		;72c0   ; DISCO: 48 bytes distintos del cartucho, con bytes de mas o de menos (tras paso_del_jefe_de_la_fase_5)
L_72C3:
	ld hl,0c190h		;72c3
	inc (hl)			;72c6
	ret			;72c7
L_72C8:
	call L_4061		;72c8   ; bancos (0x4061)
	call L_72EF		;72cb
	call L_74E6		;72ce
	call L_7411		;72d1
	call L_7384		;72d4
	call L_4073		;72d7   ; los bancos 2 y 3 otra vez (0x4073)
	ld a,(0c117h)		;72da   ; 0xC117
	and a			;72dd
	ret z			;72de
	ld a,(0c790h)		;72df
	ld hl,0c7c0h		;72e2
	or (hl)			;72e5
	ret nz			;72e6
	jr L_72C3		;72e7
L_72E9:
	ld a,001h		;72e9
	ld (0c150h),a		;72eb
	ret			;72ee
L_72EF:
	ld hl,(0c063h)		;72ef
	ld de,001a0h		;72f2   ; La distancia 0x1A0
	rst 20h			;72f5
	jr c,L_72FE		;72f6
	ld a,001h		;72f8
	ld (0c117h),a		;72fa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;72fd
L_72FE:
	ld hl,0c153h		;72fe
	dec (hl)			;7301
	ret nz			;7302
	ld (hl),0c0h		;7303
	ld hl,0c116h		;7305
	ld a,(hl)			;7308
	inc (hl)			;7309
	and 00fh		;730a   ; Dieciseis pasos en redondo
	ld c,a			;730c
	ld b,000h		;730d

; ----------------------------------------------------------------------
; DATOS sin_rom_730F: 3 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x730f..0x7312  (3 bytes)

; ----------------------------------------------------------------------
; LA ULTIMA INSTRUCCION SE PARTE ENTRE ESTE BANCO Y EL SIGUIENTE
; ----------------------------------------------------------------------
DATA_sin_rom_730F:
	defb 021h,052h	; 730f
	defb 073h	; 7311

; ======================================================================
; CODIGO 0x7312..0x7352  (64 bytes)
; ======================================================================


sigue_del_banco_1:		; Aqui continua la instruccion partida que empieza en p01:7FFE. (en el cartucho, 0x8001)
	add hl,bc			;7312   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;7313
	exx			;7314
	ld c,a			;7315   ; El byte se guarda en el C alternativo
	exx			;7316
	ld de,0c790h		;7317   ; 0xE790 y 0xE7C0: si el jefe ya esta montado, no se vuelve a montar (direcciones del cartucho)
	ld a,(de)			;731a
	and a			;731b
	jr z,L_7324		;731c
	ld de,0c7c0h		;731e
	ld a,(de)			;7321
	and a			;7322
	ret nz			;7323
L_7324:
	ld hl,07362h		;7324   ; Diez bytes de 0x8051 a la ficha (direcciones del cartucho)
	ld bc,0000ah		;7327
	ldir		;732a
	ld a,006h		;732c
	call suma_a_a_de		;732e
	exx			;7331   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	bit 0,c		;7332   ; El bit 0 de C: la primera pieza
	exx			;7334
	push de			;7335
	call nz,L_7349		;7336
	pop de			;7339
	ld a,010h		;733a
	call suma_a_a_de		;733c
	exx			;733f
	bit 1,c		;7340   ; Y el bit 1: la segunda
	exx			;7342
	ret z			;7343
	ld hl,07378h		;7344
	jr L_734C		;7347
L_7349:
	ld hl,0736ch		;7349
L_734C:
	ld bc,0000ch		;734c   ; Doce bytes de ficha
	ldir		;734f
	ret			;7351

; ----------------------------------------------------------------------
; DATOS tabla_8041: Cincuenta bytes a los que apunta el `ld hl,0x7352` de la
;   instruccion partida: es lo primero que el codigo carga al entrar en este
;   banco.
;   0x7352..0x7384  (50 bytes)
DATA_tabla_8041:
	defb 002h,001h,001h,002h,003h,002h,001h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 7352  ................
	defb 003h,000h,000h,040h,000h,0f0h,000h,000h,00ah,07fh,004h,000h,000h,000h,000h,000h	; 7362  ...@............
	defb 021h,018h,006h,010h,006h,006h,004h,000h,000h,000h,000h,000h,016h,014h,006h,010h	; 7372  !...............
	defb 020h,020h	; 7382

; ======================================================================
; CODIGO 0x7384..0x73c1  (61 bytes)
; ======================================================================


L_7384:
	ld ix,0c7a0h		;7384   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,005h		;7388   ; Cinco ranuras
L_738A:
	push bc			;738a
	ld a,(ix+000h)		;738b
	cp 004h		;738e
	call z,dispara_la_pieza		;7390
	pop bc			;7393
	ld de,00010h		;7394   ; Dieciseis bytes: la ranura siguiente
	add ix,de		;7397
	djnz L_738A		;7399
	ret			;739b
dispara_la_pieza:		; Cada tantos cuadros -menos cuantos mas dificil- suelta un disparo desde donde diga la tabla de 0x73C1
	dec (ix+007h)		;739c
	ret nz			;739f
	ld a,01bh		;73a0   ; 0x1B menos la dificultad, partido por dos: los cuadros entre disparos
	ld hl,0c111h		;73a2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sub (hl)			;73a5
	sra a		;73a6
	ld (ix+007h),a		;73a8
	ld a,(ix+006h)		;73ab
	ld hl,073c1h		;73ae
	call dame_palabra		;73b1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+003h)		;73b4
	add a,e			;73b7
	ld e,a			;73b8
	ld a,(ix+005h)		;73b9
	add a,d			;73bc
	ld d,a			;73bd
	jp dispara_el_enemigo		;73be

; ----------------------------------------------------------------------
; DATOS tabla_80B0: Ochenta bytes que lee 0x73AE.
;   0x73c1..0x7411  (80 bytes)
DATA_tabla_80B0:
	defb 0f8h,004h,0f8h,00eh,0f8h,00eh,0fch,010h,0fah,018h,002h,028h,003h,028h,000h,028h	; 73c1  ...........(.(.(
	defb 000h,030h,008h,030h,029h,006h,029h,00dh,029h,00dh,024h,00fh,01eh,018h,00eh,028h	; 73d1  .0.0).).).$....(
	defb 006h,028h,000h,028h,000h,030h,0f8h,030h,029h,009h,029h,002h,029h,002h,024h,000h	; 73e1  .(.(.0.0).).).$.
	defb 01eh,000h,00eh,000h,006h,000h,000h,000h,000h,000h,0f8h,000h,0f8h,00ah,0f8h,002h	; 73f1  ................
	defb 0f8h,002h,0fch,000h,0fch,000h,002h,000h,002h,000h,00ch,000h,000h,000h,008h,000h	; 7401  ................

; ======================================================================
; CODIGO 0x7411..0x74be  (173 bytes)
; ======================================================================


L_7411:
	ld ix,0c790h		;7411   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,006h		;7415
L_7417:
	push bc			;7417
	call paso_de_la_pieza		;7418
	pop bc			;741b
	ld de,00010h		;741c   ; Dieciseis bytes: la ranura siguiente
	add ix,de		;741f
	djnz L_7417		;7421
	ret			;7423
paso_de_la_pieza:		; Los tipos 3 y mas: el 3 se retira, y los demas giran hacia el dibujo que les toca
	ld a,(ix+000h)		;7424
	sub 003h		;7427   ; Por debajo del tipo 3 no hace nada
	ret m			;7429
	jr z,retira_la_pieza		;742a   ; El tipo 3 se retira
	dec (ix+008h)		;742c
	ret nz			;742f
	ld a,r		;7430   ; El registro R: de cinco a ocho cuadros por paso
	and 003h		;7432
	add a,005h		;7434
	ld (ix+008h),a		;7436
	ld c,001h		;7439
	ld a,(ix+00ah)		;743b   ; El byte 10 es el dibujo de ahora y el 11 el que quiere alcanzar
	cp (ix+00bh)		;743e
	ret z			;7441
	jr c,L_7446		;7442
	ld c,0ffh		;7444
L_7446:
	add a,c			;7446   ; Un paso hacia el, arriba o abajo
	ld (ix+00ah),a		;7447
	ld hl,074beh		;744a
	call suma_a_a_hl		;744d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;7450
	ld (ix+006h),a		;7451
	ret			;7454
retira_la_pieza:		; Se va subiendo y apartandose de la nave, cambiando de dibujo, hasta salir por arriba
	dec (ix+00ah)		;7455
	bit 4,(ix+00ah)		;7458   ; El bit 4 del contador: alterna el dibujo
	ld c,001h		;745c
	jr nz,L_7461		;745e
	dec c			;7460
L_7461:
	ld a,(ix+001h)		;7461
	cp 002h		;7464   ; Del paso 2 en adelante, sin alternar
	jr c,L_746A		;7466
	ld c,000h		;7468
L_746A:
	add a,a			;746a
	add a,c			;746b
	ld (ix+006h),a		;746c
	dec (ix+008h)		;746f
	ret nz			;7472
	ld (ix+008h),00ah		;7473   ; Diez cuadros por paso
	ld a,(ix+005h)		;7477
	sub 008h		;747a   ; Ocho puntos mas arriba
	cp 010h		;747c   ; Por encima de la Y 0x10 se acaba
	jr c,apaga_la_pieza		;747e
	ld (ix+005h),a		;7480
	ld a,(ix+003h)		;7483
	ld c,a			;7486
	add a,010h		;7487
	ld hl,0c204h		;7489   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp (hl)			;748c
	jr nc,L_74A2		;748d
	ld a,(ix+020h)		;748f   ; El byte 32 dice hasta donde puede irse
	and a			;7492
	ld b,090h		;7493
	jr z,L_7499		;7495
	ld b,04eh		;7497
L_7499:
	ld a,008h		;7499   ; Ocho a la derecha
	add a,c			;749b   ; Ocho a la derecha
	cp b			;749c   ; Con tope por la derecha
	ret nc			;749d
	ld (ix+003h),a		;749e
	ret			;74a1
L_74A2:
	ld a,(ix+010h)		;74a2
	and a			;74a5
	jr z,L_74AA		;74a6
	ld b,038h		;74a8
L_74AA:
	ld a,0f8h		;74aa   ; U ocho a la izquierda
	add a,c			;74ac   ; El byte 16: hasta donde llega
	cp b			;74ad   ; Con tope
	ret c			;74ae
	ld (ix+003h),a		;74af
	ret			;74b2
apaga_la_pieza:		; La ranura y sus dos marcas, a cero
	xor a			;74b3
	ld (ix+000h),a		;74b4
	ld (ix+010h),a		;74b7
	ld (ix+020h),a		;74ba
	ret			;74bd

; ----------------------------------------------------------------------
; DATOS rampa_81AD: Cuarenta bytes que lee 0x744A: una cuesta abajo (0x27,
;   0x26, 0x25, ...) y detras una cuesta arriba.
;   0x74be..0x74e6  (40 bytes)
DATA_rampa_81AD:
	defb 027h,026h,025h,024h,023h,022h,021h,020h,01fh,01eh,000h,001h,002h,003h,004h,005h	; 74be  '&%$#"! ........
	defb 006h,007h,008h,009h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,00bh,00ah,014h,015h	; 74ce  ................
	defb 016h,017h,018h,019h,01ah,01bh,01ch,01dh	; 74de  ........

; ======================================================================
; CODIGO 0x74e6..0x7561  (123 bytes)
; ======================================================================


L_74E6:
	ld ix,0c790h		;74e6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call apunta_una_torreta		;74ea
	ld ix,0c7c0h		;74ed
apunta_una_torreta:		; Mide hacia donde esta la nave y, con el angulo, saca de la tabla el dibujo que le toca a cada torreta
	ld a,(ix+000h)		;74f1
	and a			;74f4
	ret z			;74f5
	ld e,(ix+003h)		;74f6   ; La posicion de la pieza
	ld d,(ix+005h)		;74f9
	call mide_la_distancia_a_la_nave		;74fc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call apunta_la_otra		;74ff
	ld a,(ix+020h)		;7502   ; El byte 32: la segunda torreta
	and a			;7505
	ret z			;7506
	bit 6,(ix+00ah)		;7507   ; El bit 6 del dibujo: si esta girada, no apunta
	jr z,L_751A		;750b
	ld hl,07561h		;750d
	call L_7549		;7510   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+02bh),c		;7513   ; Se guarda el dibujo
	call esta_en_angulo		;7516
	ret nc			;7519
L_751A:
	ld (ix+02bh),01dh		;751a
	ret			;751e
apunta_la_otra:		; Lo mismo para la torreta del byte 16, con la tabla de 0x7581
	ld a,(ix+010h)		;751f
	and a			;7522
	ret z			;7523
	bit 6,(ix+00ah)		;7524
	jr nz,L_7537		;7528
	ld hl,07581h		;752a
	call L_7549		;752d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+01bh),c		;7530
	call esta_en_angulo		;7533
	ret nc			;7536
L_7537:
	ld (ix+01bh),00ah		;7537
	ret			;753b
esta_en_angulo:		; Por encima de la Y 0x40, y con el dibujo entre 0x0A y 0x1E, la torreta puede apuntar
	ld a,(ix+005h)		;753c
	cp 040h		;753f   ; Por encima de la Y 0x40 no
	ret nc			;7541
	ld a,c			;7542
	sub 00ah		;7543   ; Y el dibujo tiene que caer entre 0x0A y 0x1E
	cp 014h		;7545
	ccf			;7547
	ret			;7548
L_7549:
	ld a,(0cc18h)		;7549   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	rra			;754c
	rra			;754d
	rra			;754e
	and 01fh		;754f
	call suma_a_a_hl		;7551
	ld a,r		;7554   ; El registro R otra vez: menos uno, cero o uno de temblor
	and 003h		;7556   ; La tabla, indexada por el angulo
	dec a			;7558
	cp 002h		;7559
	jr nz,L_755E		;755b
	xor a			;755d
L_755E:
	add a,(hl)			;755e
	ld c,a			;755f
	ret			;7560

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_torreta_A: Treinta y dos dibujos, uno por cada octavo de
;   angulo: los que ensena la torreta de 0xE7C0 segun hacia donde apunte. Los
;   lee 0x750D.
;   0x7561..0x7581  (32 bytes)
DATA_dibujos_de_la_torreta_A:
	defb 015h,016h,018h,019h,01ah,01bh,01ch,01ch,01fh,01fh,020h,021h,022h,023h,025h,026h	; 7561  .......... !"#%&
	defb 026h,026h,026h,026h,024h,025h,024h,023h,018h,017h,016h,017h,015h,015h,015h,015h	; 7571  &&&&$%$#........

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_torreta_B: Los otros treinta y dos, los de la torreta
;   del byte 16. Los lee 0x752A.
;   0x7581..0x75a1  (32 bytes)
DATA_dibujos_de_la_torreta_B:
	defb 012h,012h,012h,012h,010h,011h,012h,011h,003h,002h,004h,002h,001h,001h,001h,001h	; 7581  ................
	defb 001h,002h,004h,005h,006h,007h,008h,008h,00bh,00bh,00ch,00dh,00eh,00fh,011h,012h	; 7591  ................

; ======================================================================
; CODIGO 0x75a1..0x766c  (203 bytes)
; ======================================================================


L_75A1:
	xor a			;75a1
	jr L_75A6		;75a2
pinta_al_jefe:		; 0xEC00 a uno: lo que sigue pinta
	ld a,001h		;75a4
L_75A6:
	ld (0cc00h),a		;75a6   ; DISCO: 20 bytes distintos del cartucho, con bytes de mas o de menos (tras dibuja_las_seis_piezas)
	call L_4061		;75a9
	call L_75FD		;75ac
	call L_4073		;75af
	ld ix,0c790h		;75b2
	ld b,006h		;75b6
L_75B8:
	push bc			;75b8
	call dibuja_una_pieza		;75b9
	ld de,00010h		;75bc   ; Dieciseis bytes: la siguiente
	add ix,de		;75bf
	pop bc			;75c1
	djnz L_75B8		;75c2
	ret			;75c4
L_75C5:
	xor a			;75c5
	ld (0cc00h),a		;75c6   ; DISCO: 23 bytes distintos del cartucho, con bytes de mas o de menos (tras borra_una_pieza)
dibuja_una_pieza:		; Saca del banco 10 el ancho, el alto y los caracteres del dibujo, y lo pinta o lo borra (en el cartucho, 0x82C6)
	ld a,(ix+000h)		;75c9
	sub 003h		;75cc   ; Por debajo del tipo 3 no hay nada
	ret m			;75ce
	ld hl,0b64ch		;75cf
	jr z,L_75D7		;75d2
	ld hl,0b656h		;75d4
L_75D7:
	call L_4061		;75d7
	ld a,(ix+006h)		;75da
	call dame_palabra		;75dd
	ex de,hl			;75e0
	ld b,(hl)			;75e1   ; El ancho y el alto
	inc hl			;75e2
	ld c,(hl)			;75e3
	inc hl			;75e4
	inc hl			;75e5
	ex de,hl			;75e6
	ld l,(ix+003h)		;75e7   ; Donde cae
	ld h,(ix+005h)		;75ea
	ld a,(0cc00h)		;75ed   ; DISCO: 25 bytes distintos del cartucho, con bytes de mas o de menos (tras dibuja_una_pieza)
	and a			;75f0
	push af			;75f1
	call z,borra_un_rectangulo		;75f2
	pop af			;75f5
	call nz,copia_un_rectangulo		;75f6
	call L_4073		;75f9
	ret			;75fc
L_75FD:
	ld ix,0c790h		;75fd
	call coloca_las_dos_torretas_de_una		;7601
	ld ix,0c7c0h		;7604
coloca_las_dos_torretas_de_una:		; El ancho del dibujo por ocho da el desplazamiento en X, y la tabla de 0x766C el de Y
	ld a,(ix+000h)		;7608
	and a			;760b
	ret z			;760c
	ld a,(ix+006h)		;760d
	ld hl,0b64ch		;7610   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call dame_palabra		;7613
	ex de,hl			;7616
	inc hl			;7617
	ld a,(hl)			;7618
	add a,a			;7619   ; El ancho por ocho
	add a,a			;761a
	add a,a			;761b
	ld b,a			;761c
	inc hl			;761d
	ld c,(hl)			;761e
	ld a,(ix+010h)		;761f   ; El byte 16: la primera torreta
	and a			;7622
	call nz,L_7644		;7623
	ld a,(ix+020h)		;7626   ; Y el byte 32: la segunda
	and a			;7629
	ret z			;762a
	ld a,(ix+026h)		;762b
	ld hl,0766ch		;762e
	call suma_a_a_hl		;7631   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;7634   ; El desplazamiento en Y
	add a,(ix+005h)		;7635
	add a,c			;7638
	ld (ix+025h),a		;7639
	ld a,(ix+003h)		;763c
	add a,b			;763f
	ld (ix+023h),a		;7640
	ret			;7643
L_7644:
	ld hl,0b656h		;7644   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(ix+016h)		;7647
	call dame_palabra		;764a
	inc de			;764d
	ld a,(de)			;764e
	add a,a			;764f   ; El ancho por ocho
	add a,a			;7650
	add a,a			;7651
	neg		;7652   ; En negativo: la torreta va al otro lado
	add a,(ix+003h)		;7654
	ld (ix+013h),a		;7657
	ld hl,0766ch		;765a
	ld a,(ix+016h)		;765d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_a_hl		;7660
	ld a,(hl)			;7663
	add a,(ix+005h)		;7664
	add a,c			;7667
	ld (ix+015h),a		;7668
	ret			;766b

; ----------------------------------------------------------------------
; DATOS desplazamiento_de_la_torreta: Cuarenta bytes, uno por dibujo: cuanto
;   se corre en Y la torreta respecto al centro de la pieza. Los leen 0x762E y
;   0x765A.
;   0x766c..0x7694  (40 bytes)
DATA_desplazamiento_de_la_torreta:
	defb 0f8h,0f8h,0f8h,000h,000h,000h,000h,000h,000h,000h	; 766c  ..........
	defb 0f8h,0f8h,0f8h,000h,000h,000h,000h,000h,000h,000h	; 7676  ..........
	defb 0f8h,0f8h,0f8h,0f0h,0e8h,0d8h,0d8h,0d8h,0d0h,0d0h	; 7680  ..........
	defb 0f8h,0f8h,0f8h,0f0h,0e8h,0d8h,0d8h,0d8h,0d0h,0d0h	; 768a  ..........

; ======================================================================
; CODIGO 0x7694..0x77bc  (296 bytes)
; ======================================================================


corre_la_nave:		; La tira de rutinas que mueven a la nave, sus disparos y sus opciones
	ld a,(0c1c0h)		;7694   ; DISCO: 52 bytes distintos del cartucho, con bytes de mas o de menos (tras corre_y_dibuja_el_jefe) | Con la pantalla parada, la nave no se mueve
	and a			;7697
	ret nz			;7698
	call mira_los_choques		;7699   ; Primero, los disparos de la nave contra todo lo que hay
	call mira_los_choques_de_eb00		;769c
	call mira_los_choques_con_el_fondo		;769f
	call mira_los_choques_de_la_fase_5		;76a2
	call mira_si_la_nave_choca_con_el_mapa		;76a5   ; Y los choques con el mapa y con los enemigos
	call mira_si_la_nave_choca_con_un_enemigo_2		;76a8
	call mira_si_la_nave_choca_con_un_enemigo		;76ab
	call mira_si_la_opcion_toca_algo		;76ae
	jp mira_si_la_nave_choca_con_un_disparo		;76b1
mira_los_choques_de_eb00:		; Los cinco objetos de 0xCB00, solo si 0xC1B0 esta puesto
	ld a,(0c1b0h)		;76b4   ; Sin 0xC1B0 no hay nada que mirar
	or a			;76b7
	ret z			;76b8
	ld ix,0cb00h		;76b9
	ld b,005h		;76bd
	jp L_76C8		;76bf
mira_los_choques:		; Los doce enemigos de 0xC300 contra los nueve disparos de la nave
	ld b,00ch		;76c2   ; Doce enemigos
	ld ix,0c300h		;76c4
L_76C8:
	push bc			;76c8
	ld a,(ix+000h)		;76c9
	and a			;76cc
	jr z,L_76ED		;76cd
	bit 1,(ix+01bh)		;76cf   ; El bit 1 del byte 27: este se puede tocar
	jr z,L_76ED		;76d3
	ld hl,0c260h		;76d5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,009h		;76d8
L_76DA:
	ld (0cc00h),hl		;76da   ; La ranura del disparo se aparca en 0xCC00
	ld a,(hl)			;76dd
	and a			;76de
	call nz,mira_un_disparo		;76df
	jr c,L_76ED		;76e2
	ld hl,(0cc00h)		;76e4
	ld a,010h		;76e7   ; Dieciseis bytes: el disparo siguiente
	add a,l			;76e9
	ld l,a			;76ea
	djnz L_76DA		;76eb
L_76ED:
	pop bc			;76ed
	ld de,00020h		;76ee   ; Treinta y dos bytes: el enemigo siguiente
	add ix,de		;76f1
	djnz L_76C8		;76f3
	ret			;76f5
mira_un_disparo:		; Mira si el disparo cae en la caja del enemigo: 0x12 de ancho por 0x20 de alto
	cp 003h		;76f6   ; El tipo 3 -el laser- se mide aparte
	jr z,mira_el_laser		;76f8
	inc l			;76fa
	inc l			;76fb
	inc l			;76fc
	ld a,(ix+004h)		;76fd
	sub (hl)			;7700
	add a,010h		;7701   ; 0x12 de ancho
	cp 012h		;7703
	ret nc			;7705
	inc l			;7706
	inc l			;7707
	ld a,(hl)			;7708
	cp 0f0h		;7709   ; Pasada la Y 0xF0, el disparo se ha ido
	ret nc			;770b
	sub (ix+006h)		;770c
	add a,010h		;770f
	cp 020h		;7711   ; Y 0x20 de alto
	ret nc			;7713
	ld hl,(0cc00h)		;7714   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El disparo se gasta
	ld (hl),000h		;7717
	ld a,(ix+000h)		;7719
	cp 00bh		;771c   ; Los tipos 0x0B, 0x1B y 0x1E aguantan
	jp z,solo_suena		;771e
	cp 01bh		;7721   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp z,solo_suena		;7723
	cp 01eh		;7726
	jp z,solo_suena		;7728
	cp 019h		;772b
	jp z,empieza_a_explotar		;772d
	dec (ix+00fh)		;7730   ; Y a los demas les baja un punto de vida el byte 15
	ret nz			;7733
	jp cobra_el_enemigo		;7734
mira_el_laser:		; El laser mide distinto: la altura sale de su propia ficha, multiplicada por ocho
	inc l			;7737
	inc l			;7738
	inc l			;7739
	ld a,(ix+004h)		;773a
	sub (hl)			;773d
	add a,010h		;773e   ; 0x12 de ancho, igual
	cp 012h		;7740   ; 0x12 de ancho
	ret nc			;7742
	inc l			;7743
	inc l			;7744
	ld a,(ix+006h)		;7745
	sub (hl)			;7748
	cp 0f0h		;7749
	jr nc,L_775A		;774b
	ex af,af'			;774d
	ld a,007h		;774e   ; Siete bytes mas alla: el largo del laser
	add a,l			;7750
	ld l,a			;7751
	ld a,(hl)			;7752
	add a,a			;7753   ; Por ocho
	add a,a			;7754
	add a,a			;7755
	ld c,a			;7756
	ex af,af'			;7757
	cp c			;7758
	ret nc			;7759
L_775A:
	ld a,(ix+000h)		;775a   ; Los tipos 0x0B, 0x1B y 0x1E aguantan
	cp 00bh		;775d   ; Los tipos 0x0B, 0x1B y 0x1E aguantan
	jr z,solo_suena		;775f   ; Los tipos que aguantan
	cp 01bh		;7761
	jr z,solo_suena		;7763
	cp 01eh		;7765
	jr z,solo_suena		;7767
	cp 019h		;7769
	jp z,empieza_a_explotar		;776b
cobra_el_enemigo:		; Un punto, o cinco si es del tipo 0x1F
	ld de,00001h		;776e
	ld a,(ix+000h)		;7771
	cp 01fh		;7774   ; El tipo 0x1F paga cinco
	jr nz,L_777B		;7776
	ld de,00005h		;7778
L_777B:
	call suma_a_la_puntuacion		;777b
revienta_el_enemigo:		; Suena lo que diga la tabla de 0x77BB para ese tipo, y el objeto pasa a ser explosion del tipo 0x15
	ld d,000h		;777e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(ix+000h)		;7780
	ld hl,l77bbh		;7783   ; La tabla de 0x77BB: que sonido lleva cada tipo
	add hl,de			;7786
	ld a,(hl)			;7787
	call mira_si_hay_sonido		;7788
	ld bc,01578h		;778b   ; Tipo 0x15, dibujo 0x78
	ld a,(ix+000h)		;778e
	cp 00dh		;7791   ; El tipo 0x0D lleva otro dibujo
	jr nz,L_7798		;7793
	ld bc,014f0h		;7795
L_7798:
	ld (ix+000h),b		;7798
	ld (ix+00ch),c		;779b
	ld a,(ix+00bh)		;779e   ; Si se dibujaba con caracteres, quince cuadros de explosion
	ld (ix+00bh),000h		;77a1
	and a			;77a5
	jr z,L_77AC		;77a6
	ld (ix+00dh),00fh		;77a8
L_77AC:
	xor a			;77ac
	ld (ix+002h),a		;77ad
	ld (ix+01bh),a		;77b0
	scf			;77b3   ; Sale con acarreo: se ha reventado
	ret			;77b4
solo_suena:		; Los que aguantan el impacto solo hacen sonar el 6
	ld a,006h		;77b5
	call mira_si_hay_sonido		;77b7
	scf			;77ba
L_77BB:
	ret			;77bb

; ----------------------------------------------------------------------
; DATOS tabla_730F (tramo): Treinta y dos bytes que lee 0x72D7 del cartucho
;   con la base 0x77BB.
;   0x77bc..0x77db  (31 bytes)  de 0x77bb..0x77db (32 bytes)
DATA_tabla_730F_77BC:
	defb 00ah,008h,008h,008h,00ah,00ah,008h,008h,008h,008h,008h,008h,009h,00dh,00dh,00dh	; 77bc  ................
	defb 00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00bh,00dh,00dh,00dh	; 77cc  ...............

; ======================================================================
; CODIGO 0x77db..0x7a0f  (564 bytes)
; ======================================================================


mira_si_la_nave_choca_con_el_mapa:		; Le pregunta al banco 2; si choca, la nave muere
	ld a,(0c200h)		;77db   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc a			;77de
	ret z			;77df
	call choca_la_nave		;77e0
	ret nc			;77e3
	jp L_7A9C		;77e4
mira_si_la_nave_choca_con_un_disparo:		; Los diez de 0xC500 contra la nave, con caja de dos por dos
	ld a,(0c200h)		;77e7
	inc a			;77ea
	ret z			;77eb
	ld ix,0c500h		;77ec   ; Los diez disparos enemigos
	ld l,00ah		;77f0
	ld bc,00202h		;77f2   ; Dos de ancho por dos de alto
	call hay_alguno_encima		;77f5
	ret nc			;77f8
	xor a			;77f9
	ld (ix+000h),a		;77fa
	ld (ix+01bh),a		;77fd
	jp L_7A9C		;7800
hay_alguno_encima:		; Recorre las ranuras buscando alguno cuya caja pille el punto (0xC204+4, 0xC206+1)
	ld a,(0c204h)		;7803   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fila de la nave mas cuatro
	add a,004h		;7806
	ld e,a			;7808
	ld a,(0c206h)		;7809   ; Y su columna mas uno
	inc a			;780c
	ld d,a			;780d
	exx			;780e
	ld de,00020h		;780f   ; Treinta y dos bytes por ranura
	ld bc,00c08h		;7812   ; La caja: 0x0C de alto por 8 de ancho
	exx			;7815
L_7816:
	ld a,(ix+000h)		;7816   ; La ranura a cero esta libre
	or a			;7819
	jr z,L_7838		;781a
	bit 0,(ix+01bh)		;781c   ; El bit 0 del byte 27: este puede tocar a la nave
	jr z,L_7838		;7820   ; Treinta y dos bytes por ranura
	ld a,(ix+004h)		;7822
	sub e			;7825
	exx			;7826
	cp c			;7827
	exx			;7828
	jr c,L_782E		;7829
	add a,c			;782b
	jr nc,L_7838		;782c
L_782E:
	ld a,(ix+006h)		;782e   ; Y la Y
	sub d			;7831
	exx			;7832
	cp b			;7833
	exx			;7834
	ret c			;7835
	add a,b			;7836
	ret c			;7837
L_7838:
	exx			;7838   ; Treinta y dos bytes: la ranura siguiente
	add ix,de		;7839
	exx			;783b
	dec l			;783c
	jr nz,L_7816		;783d
	xor a			;783f
	ret			;7840
mira_si_la_nave_choca_con_un_enemigo:		; Con el escudo por debajo de 2, los diez de 0xC500 pueden matarla
	ld a,(0c200h)		;7841   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC200 por debajo de dos: sin escudo
	cp 002h		;7844
	ret m			;7846
	ld ix,0c500h		;7847
	ld b,00ah		;784b   ; Diez disparos
	ld a,(0c204h)		;784d   ; La fila de la nave y su columna mas doce
	ld l,a			;7850
	ld a,(0c206h)		;7851
	add a,00ch		;7854
	ld h,a			;7856
	ld de,00020h		;7857   ; Treinta y dos bytes por ranura
L_785A:
	ld a,(ix+000h)		;785a
	and a			;785d
	jp z,L_787E		;785e
	ld c,00bh		;7861   ; La caja es de 0x0B de alto, o de 0x19 si el disparo se dibuja con caracteres
	ld a,(ix+00bh)		;7863
	and a			;7866
	jr z,L_786B		;7867
	ld c,019h		;7869
L_786B:
	ld a,l			;786b
	sub (ix+004h)		;786c
	add a,010h		;786f   ; 0x13 de ancho
	cp 013h		;7871
	jr nc,L_787E		;7873
	ld a,h			;7875   ; 0x13 de ancho
	sub (ix+006h)		;7876
	add a,00ch		;7879   ; Pasada la caja, el disparo no toca
	cp c			;787b
	jr c,la_nave_toca_algo		;787c
L_787E:
	add ix,de		;787e
	djnz L_785A		;7880
	ret			;7882
la_nave_toca_algo:		; Si lo tocado se dibuja con caracteres, la nave revienta; si no, solo pierde escudo
	ld a,(ix+00bh)		;7883   ; El byte 11: si se dibuja con caracteres
	and a			;7886
	jr nz,muere_la_nave		;7887
	call baja_el_escudo		;7889   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
apaga_la_ranura:		; Deja la ranura libre
	xor a			;788c
	ld (ix+000h),a		;788d   ; La ranura queda libre
	ld (ix+01bh),a		;7890
	ret			;7893
muere_la_nave:		; 0xC200 a uno y 0xC201 a cero: la nave se acabo
	ld hl,00001h		;7894
	ld (0c200h),hl		;7897   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y la nave se acabo
	call apaga_la_ranura		;789a
	jp refresca_el_medidor		;789d
quita_escudo_y_cobra:		; Baja el escudo y, segun el tipo, revienta al enemigo o cobra sus puntos
	call baja_el_escudo		;78a0
	ld a,(ix+000h)		;78a3
	cp 01eh		;78a6   ; El tipo 0x1E: el grande
	call z,cobra_el_objeto_grande		;78a8
	cp 019h		;78ab
	jp z,empieza_a_explotar		;78ad
	sub 012h		;78b0   ; Los tipos del 0x12 al 0x1A son explosiones: no cobran
	cp 009h		;78b2
	ret c			;78b4
	jp cobra_el_enemigo		;78b5
baja_el_escudo:		; 0xC201 baja; con menos de dos queda el escudo flojo, y al llegar a cero se apaga
	ld b,001h		;78b8
	ld hl,0c201h		;78ba
	dec (hl)			;78bd   ; Un punto menos de escudo
	jr z,L_78C7		;78be
	ld a,(hl)			;78c0
	cp 002h		;78c1   ; Por debajo de dos, el escudo va justo
	jr c,L_78C6		;78c3
	inc b			;78c5
L_78C6:
	inc b			;78c6
L_78C7:
	dec l			;78c7
	ld (hl),b			;78c8
	jp refresca_el_medidor		;78c9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
mira_si_la_nave_choca_con_un_enemigo_2:		; Los doce de 0xC300, con caja de 0x21 por 0x15
	ld a,(0c200h)		;78cc   ; 0xC200 por debajo de dos: sin escudo
	cp 002h		;78cf
	ret m			;78d1
	ld ix,0c300h		;78d2
	ld b,00ch		;78d6   ; Doce enemigos
	ld a,(0c204h)		;78d8   ; La fila de la nave y su columna mas doce
	ld l,a			;78db
	ld a,(0c206h)		;78dc
	add a,00ch		;78df
	ld h,a			;78e1
	ld de,00020h		;78e2
L_78E5:
	ld a,(ix+000h)		;78e5
	and a			;78e8
	jr z,L_7905		;78e9
	bit 1,(ix+01bh)		;78eb   ; El bit 1 del byte 27: este se puede tocar
	jr z,L_7905		;78ef
	ld a,l			;78f1
	sub (ix+004h)		;78f2
	add a,010h		;78f5
	cp 021h		;78f7   ; 0x21 de ancho...
	jr nc,L_7905		;78f9
	ld a,h			;78fb
	sub (ix+006h)		;78fc
	add a,00ch		;78ff
	cp 015h		;7901   ; ...y 0x15 de alto
	jr c,quita_escudo_y_cobra		;7903   ; 0x15 de alto
L_7905:
	add ix,de		;7905
	djnz L_78E5		;7907
	ret			;7909
mira_si_la_opcion_toca_algo:		; La misma cuenta pero para las opciones, con caja de 0x0C por 0x0C
	ld a,(0c200h)		;790a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc a			;790d
	ret z			;790e
	ld ix,0c300h		;790f
	ld l,00ch		;7913
	ld bc,00c0ch		;7915   ; Doce de ancho por doce de alto
	call hay_alguno_sobre_la_nave		;7918
	ret nc			;791b
	ld a,(ix+000h)		;791c
	sub 012h		;791f   ; Los tipos del 0x12 al 0x1A son explosiones
	jp c,cobra_y_muere		;7921
	cp 009h		;7924
	jp c,reparte_por_el_tipo_tocado		;7926
	cp 00ch		;7929
	call z,cobra_el_objeto_grande		;792b
cobra_y_muere:		; Cobra el enemigo y la nave se va
	call cobra_el_enemigo		;792e
	jp L_7A9C		;7931
cobra_el_objeto_grande:		; El objeto de tres ranuras: se retrocede a la primera, se avisa al banco 3 y se cobran 0x10 puntos
	push ix		;7934
	ld a,(ix+013h)		;7936   ; El byte 19 dice cual de las tres ranuras es
	or a			;7939
	jr z,L_7946		;793a
	ld de,0ffe0h		;793c   ; 0x20 o 0x40 bytes hacia atras: la primera
	dec a			;793f
	jr z,L_7944		;7940
	ld e,0c0h		;7942
L_7944:
	add ix,de		;7944
L_7946:
	call el_1E_se_parte_en_tres		;7946
	ld de,00010h		;7949   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Diez puntos en BCD
	call suma_a_la_puntuacion		;794c
	pop ix		;794f
	ret			;7951
reparte_por_el_tipo_tocado:		; Segun el tipo, la opcion se lleva una mejora, una nave o un premio
	or a			;7952   ; El tipo 0 es la mejora del medidor
	jp z,recoge_la_mejora_del_medidor		;7953
	dec a			;7956   ; El 1, la bomba
	jp z,recoge_la_bomba		;7957   ; El tipo 4 es la nave de regalo
	sub 003h		;795a
	jr z,recoge_una_nave		;795c
	dec a			;795e   ; Los tipos 5 y 6, la capsula
	jr z,recoge_una_capsula		;795f
	dec a			;7961
	jr z,recoge_una_capsula		;7962
	dec a			;7964   ; Y el 7, la explosion
	jr z,empieza_a_explotar		;7965
	ret			;7967
recoge_una_nave:		; Convierte el objeto en el 0x1A, le pone el dibujo 0xE0, suena el 0x11 y regala una nave
	call convierte_en_premio		;7968
	ld (ix+00dh),002h		;796b
	ld (ix+00ch),0e0h		;796f
	ld a,011h		;7973   ; El sonido 0x11
	call mira_si_hay_sonido		;7975
	jp regala_una_nave		;7978   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y una nave mas
recoge_una_capsula:		; Lo mismo, con el dibujo sacado de 0xC128 y el sonido 0x10
	call convierte_en_premio		;797b
	ld (ix+00dh),008h		;797e
	call cobra_la_capsula		;7982
	ld a,(0c128h)		;7985   ; 0xC128: cuantas capsulas seguidas van
	add a,a			;7988
	add a,a			;7989
	add a,0e0h		;798a
	ld (ix+00ch),a		;798c
	ld a,010h		;798f   ; El sonido 0x10
	jp mira_si_hay_sonido		;7991
empieza_a_explotar:		; El objeto pasa a ser explosion: tipo (byte 14) mas 0x13, deja de poder tocarse y se borra su dibujo de la pantalla
	ld a,(ix+00eh)		;7994   ; El byte 14 dice de que tipo era
	ld b,a			;7997
	add a,013h		;7998   ; Mas 0x13: los tipos de explosion
	ld (ix+000h),a		;799a   ; El tipo de explosion que le toca
	ld a,b			;799d
	sub 003h		;799e
	ld b,037h		;79a0   ; El dibujo 0x37, o el 0x38 con su color
	jr z,L_79AF		;79a2
	inc b			;79a4
	ld c,001h		;79a5
	dec a			;79a7
	jr z,L_79AC		;79a8
	ld c,008h		;79aa
L_79AC:
	ld (ix+017h),c		;79ac
L_79AF:
	ld (ix+00ch),b		;79af
	res 1,(ix+01bh)		;79b2   ; Se apaga el bit 1: ya no choca con nada
	xor a			;79b6
	ld (ix+013h),a		;79b7   ; Los cuatro caracteres del objeto, a cero
	ld (ix+014h),a		;79ba
	ld (ix+015h),a		;79bd
	ld (ix+016h),a		;79c0
	ld l,(ix+004h)		;79c3   ; La casilla donde estaba
	ld h,(ix+006h)		;79c6   ; El byte 15 se queda con el tipo
	call casilla_a_direccion_de_ram		;79c9
	xor a			;79cc
	ld (hl),a			;79cd   ; Los dos caracteres de arriba...
	inc hl			;79ce
	ld (hl),a			;79cf
	ld bc,0001fh		;79d0   ; ...y los dos de abajo
	add hl,bc			;79d3
	ld (hl),a			;79d4
	inc hl			;79d5
	ld (hl),a			;79d6
	scf			;79d7
	ret			;79d8
convierte_en_premio:		; El objeto se guarda su tipo en el byte 24 y pasa a ser el 0x1A, el que sube flotando
	ld a,(ix+000h)		;79d9   ; El byte 24 se queda con el tipo de antes
	ld (ix+018h),a		;79dc   ; Los cuatro caracteres del objeto, a cero
	ld (ix+000h),01ah		;79df
	ld (ix+002h),00ah		;79e3
	ld a,(ix+004h)		;79e7
	ld (ix+019h),a		;79ea   ; El byte 25 se queda con la X
	ld (ix+00bh),000h		;79ed   ; Y deja de dibujarse y de chocar
	ld (ix+01bh),000h		;79f1   ; Y la marca de vivo, a cero
	ret			;79f5
cobra_la_capsula:		; Sube la cuenta de capsulas y paga lo que diga la tabla de 0x7A0D
	call sube_la_cuenta_de_capsulas		;79f6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,L_7A0D		;79f9
	call dame_palabra		;79fc
	jp suma_a_la_puntuacion		;79ff
sube_la_cuenta_de_capsulas:		; 0xC128 sube hasta siete y ahi se queda
	ld hl,0c128h		;7a02
	ld a,(hl)			;7a05
	inc a			;7a06
	cp 008h		;7a07   ; Siete es el tope
	jr c,L_7A0D		;7a09
	ld a,007h		;7a0b
L_7A0D:
	ld (hl),a			;7a0d
	ret			;7a0e

; ----------------------------------------------------------------------
; DATOS puntos_de_la_capsula (tramo): Ocho palabras en BCD, cada una el doble
;   o el quintuplo de la anterior: lo que paga la capsula numero N, con N
;   contando en 0xE128 y topando en siete. Las lee 0x754D del cartucho.
;   0x7a0f..0x7a1d  (14 bytes)  de 0x7a0d..0x7a1d (16 bytes)
DATA_7A0F:
	defw 00001h	; 7a0f
	defw 00002h	; 7a11
	defw 00005h	; 7a13
	defw 00010h	; 7a15
	defw 00020h	; 7a17
	defw 00050h	; 7a19
	defw 00100h	; 7a1b

; ======================================================================
; CODIGO 0x7a1d..0x7b24  (263 bytes)
; ======================================================================


recoge_la_mejora_del_medidor:		; Avanza la casilla del medidor de mejoras -de una a seis, en redondo-, cobra cinco puntos y suena el 0x11
	ld hl,0c130h		;7a1d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;7a20
	inc a			;7a21
	cp 007h		;7a22   ; Seis casillas, y de la sexta vuelve a la primera
	jr c,L_7A28		;7a24
	ld a,001h		;7a26
L_7A28:
	ld (hl),a			;7a28
	call apaga_el_objeto		;7a29
	ld de,00005h		;7a2c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Cinco puntos
	call suma_a_la_puntuacion		;7a2f
	ld a,011h		;7a32   ; El sonido 0x11
	call mira_si_hay_sonido		;7a34
	jp refresca_el_medidor		;7a37
recoge_la_bomba:		; Suena el 0x12 y revienta de golpe todo lo que hay en las dos tablas
	call apaga_el_objeto		;7a3a
	ld a,012h		;7a3d   ; El sonido 0x12
	call mira_si_hay_sonido		;7a3f
revienta_todo:		; Los doce de 0xC460 y los cinco de 0xCB80, contados hacia atras
	ld ix,0c460h		;7a42
	ld b,00ch		;7a46   ; Doce ranuras
	call L_7A51		;7a48
	ld ix,0cb80h		;7a4b
	ld b,005h		;7a4f   ; Y cinco mas
L_7A51:
	push bc			;7a51
	ld a,(ix+000h)		;7a52
	dec a			;7a55
	cp 00fh		;7a56   ; Los tipos del 1 al 0x0F: los que cobran
	call c,cobra_el_enemigo		;7a58
	pop bc			;7a5b
	ld de,0ffe0h		;7a5c   ; Treinta y dos bytes hacia atras
	add ix,de		;7a5f
	djnz L_7A51		;7a61
	ret			;7a63
hay_alguno_sobre_la_nave:		; Como 0x7803, pero con IX ya puesto: recorre L ranuras buscando la que pille el punto de la nave
	ld a,(0c204h)		;7a64   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fila de la nave mas cuatro y su columna mas uno
	add a,004h		;7a67
	ld e,a			;7a69
	ld a,(0c206h)		;7a6a
	inc a			;7a6d
	ld d,a			;7a6e
	exx			;7a6f
	ld de,00020h		;7a70   ; Treinta y dos bytes por ranura
	ld bc,00c08h		;7a73   ; La caja: 0x0C de alto por 8 de ancho
	exx			;7a76
L_7A77:
	bit 0,(ix+01bh)		;7a77   ; El bit 0 del byte 27: este puede tocar a la nave
	jr z,L_7A93		;7a7b   ; El bit 0 del byte 27
	ld a,(ix+004h)		;7a7d
	sub e			;7a80
	exx			;7a81
	cp c			;7a82
	exx			;7a83
	jr c,L_7A89		;7a84
	add a,c			;7a86
	jr nc,L_7A93		;7a87
L_7A89:
	ld a,(ix+006h)		;7a89   ; Y la Y
	sub d			;7a8c
	exx			;7a8d
	cp b			;7a8e
	exx			;7a8f
	ret c			;7a90
	add a,b			;7a91
	ret c			;7a92
L_7A93:
	exx			;7a93   ; Treinta y dos bytes: la ranura siguiente
	add ix,de		;7a94   ; Treinta y dos bytes: la ranura siguiente
	exx			;7a96
	dec l			;7a97
	jr nz,L_7A77		;7a98
	xor a			;7a9a
	ret			;7a9b
L_7A9C:
	ld a,0d0h		;7a9c   ; DISCO: 17 bytes distintos del cartucho, con bytes de mas o de menos (tras la_nave_ha_muerto)
	call mira_si_hay_sonido		;7a9e
	xor a			;7aa1
	ld (0c044h),a		;7aa2
	ld a,047h		;7aa5   ; El sonido 0x47
	call mira_si_hay_sonido		;7aa7
	jp mata_la_nave		;7aaa
cae_dentro_de_la_caja:		; Mira si el punto de HL cae dentro de la caja de BC alrededor de DE
	ld a,l			;7aad   ; La X contra la caja
	sub e			;7aae
	exx			;7aaf
	cp c			;7ab0
	exx			;7ab1
	jr c,L_7AB6		;7ab2
	add a,c			;7ab4
	ret nc			;7ab5
L_7AB6:
	ld a,h			;7ab6   ; Y la Y
	sub d			;7ab7
	exx			;7ab8
	cp b			;7ab9
	exx			;7aba
	ret c			;7abb
	add a,b			;7abc
	ret			;7abd
mira_los_choques_con_el_jefe:		; Los nueve disparos de la nave contra las piezas del jefe, mientras 0xC155 este a cero
	ld a,(0c151h)		;7abe   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin jefe no hay nada que mirar
	and a			;7ac1
	ret z			;7ac2
	ld a,(0c155h)		;7ac3
	and a			;7ac6
	ret nz			;7ac7
	ld hl,0c260h		;7ac8
	ld b,009h		;7acb
L_7ACD:
	ld (0cc00h),hl		;7acd   ; Cada uno se aparca en 0xCC00
	push bc			;7ad0   ; Cada disparo se aparca en 0xCC00
	call mira_un_disparo_contra_el_jefe		;7ad1
	pop bc			;7ad4
	ld hl,(0cc00h)		;7ad5
	ld de,00010h		;7ad8   ; Dieciseis bytes: el siguiente
	add hl,de			;7adb
	djnz L_7ACD		;7adc
	ret			;7ade
mira_un_disparo_contra_el_jefe:		; Recorre las piezas del jefe de 0xC780; cuantas hay lo dice la tabla de 0x7B24, indexada por el paso 0xC152
	ld a,(hl)			;7adf
	and a			;7ae0
	ret z			;7ae1
	exx			;7ae2
	ld de,00010h		;7ae3   ; Dieciseis bytes por pieza
	ld bc,01002h		;7ae6   ; La caja: 0x10 de alto por 2 de ancho
	exx			;7ae9   ; Dieciseis bytes por pieza
	inc l			;7aea
	inc l			;7aeb
	inc l			;7aec
	ld e,(hl)			;7aed
	inc l			;7aee
	inc l			;7aef
	ld d,(hl)			;7af0
	ld ix,0c780h		;7af1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 003h		;7af5   ; El disparo 3 -el laser- se mide aparte
	call z,alto_del_laser		;7af7
	ld a,(0c152h)		;7afa
	ld hl,07b24h		;7afd   ; La tabla de 0x7B24: cuantas piezas tiene el jefe en cada paso
	add a,l			;7b00
	ld l,a			;7b01
	jr nc,L_7B05		;7b02
	inc h			;7b04
L_7B05:
	ld b,(hl)			;7b05
L_7B06:
	ld a,(ix+000h)		;7b06   ; La ranura a cero esta libre
	and a			;7b09   ; La posicion de la pieza
	jr z,L_7B1D		;7b0a
	ld l,(ix+003h)		;7b0c
	ld h,(ix+005h)		;7b0f
	push bc			;7b12
	call caja_de_la_pieza		;7b13
	call cae_dentro_de_la_caja		;7b16   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop bc			;7b19
	jp c,le_da_al_jefe		;7b1a
L_7B1D:
	exx			;7b1d   ; Dieciseis bytes: la pieza siguiente
	add ix,de		;7b1e
	exx			;7b20
	djnz L_7B06		;7b21
	ret			;7b23

; ----------------------------------------------------------------------
; DATOS tabla_7674: Siete bytes que lee 0x764D del cartucho.
;   0x7b24..0x7b2b  (7 bytes)
DATA_tabla_7674:
	defb 001h,008h,007h,001h,002h,008h,001h	; 7b24

; ======================================================================
; CODIGO 0x7b2b..0x7b9f  (116 bytes)
; ======================================================================


alto_del_laser:		; El laser mide lo que diga su ficha, mas uno y por ocho
	ld a,007h		;7b2b   ; Siete bytes mas alla: el largo
	add a,l			;7b2d
	ld l,a			;7b2e
	ld a,(hl)			;7b2f
	inc a			;7b30
	add a,a			;7b31   ; Mas uno y por ocho
	add a,a			;7b32
	add a,a			;7b33
	exx			;7b34
	ld b,a			;7b35
	exx			;7b36
	ret			;7b37
caja_de_la_pieza:		; Cada pieza del jefe tiene su propia caja, y las de los tipos 4 y 7 salen de la tabla de 0x7B9F
	ld a,(ix+000h)		;7b38   ; El tipo de pieza manda
	dec a			;7b3b
	jr z,L_7B50		;7b3c
	dec a			;7b3e   ; El tipo 1
	jr z,L_7B85		;7b3f
	dec a			;7b41   ; El tipo 2
	jr z,L_7B54		;7b42
	dec a			;7b44   ; El tipo 3
	jr z,L_7B68		;7b45
	dec a			;7b47   ; El tipo 4
	jr z,L_7B64		;7b48
	dec a			;7b4a   ; Y el tipo 5
	jr z,L_7B9B		;7b4b
	dec a			;7b4d
	jr z,L_7B89		;7b4e
L_7B50:
	ld bc,05840h		;7b50   ; 0x58 de alto por 0x40 de ancho
	ret			;7b53
L_7B54:
	ld bc,02020h		;7b54   ; 0x20 por 0x20, o mas pequena segun el paso
	ld a,(ix+001h)		;7b57
	dec a			;7b5a
	ret m			;7b5b
	ld bc,01010h		;7b5c
	ret z			;7b5f
	ld bc,00810h		;7b60
	ret			;7b63
L_7B64:
	ld bc,01010h		;7b64   ; 0x10 por 0x10
	ret			;7b67
L_7B68:
	push de			;7b68
	ld de,07b9fh		;7b69   ; La tabla de 0x7B9F, indexada por la Y
	ld a,(ix+006h)		;7b6c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call corre_el_centro		;7b6f
	pop de			;7b72
	ld bc,01008h		;7b73
	ret			;7b76
corre_el_centro:		; Suma a HL la pareja de la tabla, mas seis en la X
	add a,a			;7b77   ; Por dos: dos bytes por entrada
	call suma_a_a_de		;7b78
	ld a,(de)			;7b7b
	add a,l			;7b7c
	add a,006h		;7b7d   ; Y seis mas en la X
	ld l,a			;7b7f
	inc de			;7b80
	ld a,(de)			;7b81
	add a,h			;7b82
	ld h,a			;7b83
	ret			;7b84
L_7B85:
	ld bc,02020h		;7b85   ; 0x20 por 0x20
	ret			;7b88
L_7B89:
	ld bc,00808h		;7b89   ; 8 por 8, y el centro sale de otra tabla del banco 2
	push de			;7b8c
	ld de,07b9fh		;7b8d
	ld de,08b18h		;7b90   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+00ah)		;7b93
	call corre_el_centro		;7b96
	pop de			;7b99
	ret			;7b9a
L_7B9B:
	ld bc,02018h		;7b9b   ; 0x18 de ancho por 0x20 de alto
	ret			;7b9e

; ----------------------------------------------------------------------
; DATOS tabla_76EF: Ochenta bytes que leen 0x7B69 y 0x7B8D.
;   0x7b9f..0x7bef  (80 bytes)
DATA_tabla_76EF:
	defb 013h,009h,014h,004h,014h,00ah,014h,000h,00ch,004h,004h,00eh,000h,011h,0fch,010h	; 7b9f  ................
	defb 0feh,019h,002h,019h,014h,008h,013h,005h,014h,00ah,013h,000h,013h,004h,014h,00eh	; 7baf  ................
	defb 00fh,010h,00bh,010h,009h,018h,006h,018h,014h,008h,014h,00ch,014h,006h,014h,010h	; 7bbf  ................
	defb 013h,014h,013h,01bh,01fh,018h,00bh,018h,00ah,018h,005h,018h,014h,008h,014h,00ch	; 7bcf  ................
	defb 015h,007h,014h,011h,00ch,014h,004h,01ah,0ffh,01ah,0fch,018h,0feh,018h,002h,019h	; 7bdf  ................

; ======================================================================
; CODIGO 0x7bef..0x7fee  (1023 bytes)
; ======================================================================


le_da_al_jefe:		; Gasta el disparo -uno si es laser, cuatro si no-, le quita vida a la pieza y mira si se acabo
	ld a,(ix+000h)		;7bef
	dec a			;7bf2
	jp z,golpe_al_nucleo		;7bf3
	ld hl,(0cc00h)		;7bf6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El disparo que ha dado
	ld c,001h		;7bf9
	ld a,(hl)			;7bfb
	cp 003h		;7bfc   ; El tipo 3 -el laser- no se gasta: solo quita uno
	jr z,L_7C04		;7bfe
	ld c,004h		;7c00   ; Los demas quitan cuatro y desaparecen
	ld (hl),000h		;7c02
L_7C04:
	ld b,(ix+000h)		;7c04
	ld a,(ix+009h)		;7c07   ; El byte 9 es la vida de la pieza
	sub c			;7c0a
	ld (ix+009h),a		;7c0b
	dec b			;7c0e
	dec b			;7c0f
	jr z,golpe_a_la_pieza_1		;7c10   ; Cada tipo de pieza remata su golpe por su lado
	dec b			;7c12
	jp z,golpe_a_la_pieza_2		;7c13   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec b			;7c16
	jr z,L_7C8D		;7c17   ; El tipo 4
	dec b			;7c19
	jr z,revienta_sin_explosion		;7c1a   ; El tipo 5
	dec b			;7c1c
	jr z,golpe_a_la_pieza_5		;7c1d   ; El tipo 6
	dec b			;7c1f
	jr z,revienta_la_pieza_grande		;7c20   ; Y el tipo 7
	ret			;7c22
golpe_a_la_pieza_5:		; Con vida de sobra suena el 6; si no, cobra 0x10 puntos
	ld de,00010h		;7c23
	dec a			;7c26
	jp m,L_7C44		;7c27   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;7c2a   ; El sonido 6: el golpe que aguanta
	jp mira_si_hay_sonido		;7c2c
golpe_a_la_pieza_1:		; Igual, y al agotarse baja la cuenta de piezas de 0xC15B
	dec a			;7c2f
	jp m,L_7C38		;7c30
	ld a,006h		;7c33
	jp mira_si_hay_sonido		;7c35
L_7C38:
	ld a,(ix+00eh)		;7c38   ; El byte 14 dice de que grupo es
	ld hl,0c15bh		;7c3b   ; 0xC15B: cuantas piezas de ese grupo quedan
	add a,l			;7c3e
	ld l,a			;7c3f
	dec (hl)			;7c40
	ld de,00030h		;7c41   ; 0x30 puntos
L_7C44:
	jp revienta_y_cobra		;7c44
revienta_la_pieza_grande:		; Al agotarse pone el submodo en 1, suena el 0x0E, cobra 0x10 y monta la explosion
	dec a			;7c47
	ld a,006h		;7c48
	jp p,mira_si_hay_sonido		;7c4a
	ld (ix+00ch),001h		;7c4d
	ld a,001h		;7c51   ; 0xC10A a uno
	ld (0c10ah),a		;7c53   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,00eh		;7c56   ; El sonido 0x0E
	call mira_si_hay_sonido		;7c58
	ld de,00010h		;7c5b   ; Diez puntos
	call suma_a_la_puntuacion		;7c5e
	ld e,(ix+003h)		;7c61
	ld d,(ix+005h)		;7c64
	jp monta_la_explosion_del_fondo		;7c67
revienta_sin_explosion:		; Libera la ranura, cobra 0x30 y suena el 0x0E
	dec a			;7c6a   ; La ranura queda libre
	ret p			;7c6b
	ld (ix+000h),000h		;7c6c
	ld de,00030h		;7c70
	ld a,00eh		;7c73
	jp mira_si_hay_sonido		;7c75
revienta_y_cobra:		; Suena el 0x0E, cobra lo que traiga DE, libera la ranura y monta la explosion
	ld a,00eh		;7c78   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El sonido 0x0E
	call mira_si_hay_sonido		;7c7a
L_7C7D:
	call suma_a_la_puntuacion		;7c7d   ; Cobra lo que traiga DE
	ld (ix+000h),000h		;7c80
	ld d,(ix+005h)		;7c84
	ld e,(ix+003h)		;7c87
	jp monta_la_explosion_del_fondo		;7c8a
L_7C8D:
	dec a			;7c8d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp p,L_7CB6		;7c8e
	ld a,00eh		;7c91
	call mira_si_hay_sonido		;7c93
revienta_esta_pieza:		; Avisa al banco 2 y cobra 0x10
	ld a,(ix+000h)		;7c96   ; La ranura a cero ya esta libre
	and a			;7c99
	ret z			;7c9a
	call L_75C5		;7c9b
	ld de,00010h		;7c9e
	jr L_7C7D		;7ca1
golpe_a_la_pieza_2:		; Segun la vida que le quede, cambia el dibujo -tres estados- y suena el 0x0D
	dec a			;7ca3
	jp m,revienta_las_tres_piezas		;7ca4
	ld c,002h		;7ca7
	cp 010h		;7ca9   ; Por debajo de 0x10, el ultimo dibujo
	jr c,L_7CB3		;7cab
	dec c			;7cad
	cp 020h		;7cae   ; Y por debajo de 0x20, el de en medio
	jr c,L_7CB3		;7cb0
	dec c			;7cb2
L_7CB3:
	ld (ix+001h),c		;7cb3
L_7CB6:
	ld a,00dh		;7cb6   ; El sonido 0x0D
	jp mira_si_hay_sonido		;7cb8
revienta_las_tres_piezas:		; Cobra 0x50 por esta y revienta ademas las dos ranuras siguientes
	call L_75C5		;7cbb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,00050h		;7cbe   ; Cincuenta puntos
	call revienta_y_cobra		;7cc1
	ld de,00010h		;7cc4   ; Dieciseis bytes: la pieza siguiente
	add ix,de		;7cc7   ; Dieciseis bytes: la pieza siguiente
	push ix		;7cc9
	call revienta_esta_pieza		;7ccb
	pop ix		;7cce
	ld de,00010h		;7cd0
	add ix,de		;7cd3
	jr revienta_esta_pieza		;7cd5
golpe_al_nucleo:		; Solo los disparos impares cuentan, y solo por delante: monta la explosion en 0xC300 y le quita vida al nucleo
	ld hl,(0cc00h)		;7cd7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;7cda
	rra			;7cdb   ; El bit 0 del tipo: solo la mitad de los disparos valen
	ret nc			;7cdc
	ld a,(ix+006h)		;7cdd
	and a			;7ce0
	jr nz,solo_suena_el_seis		;7ce1
	ld a,(0c155h)		;7ce3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC155: con el nucleo ya reventado, no
	and a			;7ce6
	jr nz,solo_suena_el_seis		;7ce7
	inc l			;7ce9
	inc l			;7cea
	inc l			;7ceb
	ld a,(ix+003h)		;7cec
	add a,01ch		;7cef   ; 0x1C por delante y ocho de margen
	sub (hl)			;7cf1
	add a,008h		;7cf2
	jr nc,solo_suena_el_seis		;7cf4
	ld a,015h		;7cf6   ; Tipo 0x15: la explosion
	ld (0c300h),a		;7cf8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(ix+003h)		;7cfb   ; 0x18 mas abajo y 0x0C a la derecha
	add a,018h		;7cfe   ; 0x18 mas abajo y 0x0C a la derecha
	ld (0c304h),a		;7d00   ; 0x18 mas abajo
	ld a,(ix+005h)		;7d03
	add a,00ch		;7d06
	ld (0c306h),a		;7d08
	xor a			;7d0b
	ld (0c302h),a		;7d0c
	ld (0c31bh),a		;7d0f
	ld hl,(0cc00h)		;7d12
	ld a,(hl)			;7d15
	ld a,(hl)			;7d16
	cp 003h		;7d17   ; El laser no se gasta
	jr z,L_7D1D		;7d19
	ld (hl),000h		;7d1b
L_7D1D:
	dec (ix+009h)		;7d1d   ; El byte 9 es la vida del nucleo
	jr nz,L_7D29		;7d20
	ld a,001h		;7d22   ; 0xC155 a uno: el nucleo esta muerto
	ld (0c155h),a		;7d24   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr L_7CB6		;7d27
L_7D29:
	ld a,(ix+009h)		;7d29   ; Y cada tres golpes, cinco puntos
	and 003h		;7d2c
	cp 003h		;7d2e
	jp nz,L_7CB6		;7d30
	ld de,00005h		;7d33   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call suma_a_la_puntuacion		;7d36
	jp L_7CB6		;7d39
solo_suena_el_seis:		; Al nucleo por detras no se le hace nada
	ld hl,(0cc00h)		;7d3c   ; Solo el laser suena
	ld a,(hl)			;7d3f
	cp 003h		;7d40
	ret nz			;7d42
	ld a,006h		;7d43
	jp mira_si_hay_sonido		;7d45
mira_los_choques_con_el_fondo:		; Los nueve disparos de la nave contra los objetos del fondo de 0xC700; las fases 3 y 5 van por su lado
	ld hl,0c260h		;7d48
	ld b,009h		;7d4b   ; Nueve disparos
	ld a,(0c061h)		;7d4d
	cp 003h		;7d50   ; La fase 3 tiene su propia cuenta
	jp z,choques_del_fondo_fase_3		;7d52
	cp 005h		;7d55   ; Y la fase 5 tambien
	jp z,choques_del_fondo_fase_5		;7d57
L_7D5A:
	ld (0cc00h),hl		;7d5a
	push bc			;7d5d
	call mira_un_disparo_contra_el_fondo		;7d5e
	pop bc			;7d61
	ld hl,(0cc00h)		;7d62
	ld de,00010h		;7d65   ; Dieciseis bytes: el disparo siguiente
	add hl,de			;7d68
	djnz L_7D5A		;7d69
	ret			;7d6b
mira_un_disparo_contra_el_fondo:		; Recorre los dos objetos de fondo y mira si el disparo cae dentro
	ld a,(hl)			;7d6c
	and a			;7d6d
	ret z			;7d6e
	ld c,a			;7d6f
	exx			;7d70
	ld de,00008h		;7d71   ; Ocho bytes por objeto
	exx			;7d74
	inc l			;7d75   ; La posicion del disparo
	inc l			;7d76   ; El tipo del disparo
	inc l			;7d77
	ld e,(hl)			;7d78
	inc l			;7d79
	inc l			;7d7a
	ld d,(hl)			;7d7b
	ld ix,0c700h		;7d7c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;7d80
	ld c,008h		;7d81
	cp 003h		;7d83   ; El laser se mide aparte
	call z,alto_del_laser_por_ocho		;7d85
	ld b,002h		;7d88   ; Dos objetos
L_7D8A:
	ld a,(ix+000h)		;7d8a
	and a			;7d8d
	jr z,L_7DAB		;7d8e
	ld a,e			;7d90
	sub (ix+002h)		;7d91
	add a,002h		;7d94
	cp 022h		;7d96   ; 0x22 de ancho
	jr nc,L_7DAB		;7d98
	ld a,(ix+003h)		;7d9a
	cp 0e8h		;7d9d   ; Pasada la Y 0xE8, el objeto se ha ido
	jr nc,L_7DAB		;7d9f
	sub d			;7da1
	cp c			;7da2
	jp c,le_da_al_objeto_del_fondo		;7da3
	add a,020h		;7da6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y 0x20 de alto
	jp c,le_da_al_objeto_del_fondo		;7da8
L_7DAB:
	exx			;7dab
	add ix,de		;7dac   ; Ocho bytes: el objeto siguiente
	exx			;7dae
	djnz L_7D8A		;7daf
	ret			;7db1
choques_del_fondo_fase_3:		; La fase 3 tiene ocho objetos de fondo y su propia tabla de posiciones
	xor a			;7db2
	ld (0c1ffh),a		;7db3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1FF a cero
	ld (0cc00h),hl		;7db6
	push bc			;7db9
	call un_disparo_contra_el_fondo_3		;7dba
	pop bc			;7dbd
	ld hl,(0cc00h)		;7dbe
	ld de,00010h		;7dc1   ; Dieciseis bytes: el disparo siguiente
	add hl,de			;7dc4
	djnz choques_del_fondo_fase_3		;7dc5
	ret			;7dc7
un_disparo_contra_el_fondo_3:		; Ocho objetos, cada uno con su desplazamiento sacado de la tabla de 0x7FE8
	ld a,(hl)			;7dc8
	and a			;7dc9
	ret z			;7dca
	ld c,a			;7dcb
	exx			;7dcc
	ld de,00008h		;7dcd   ; Ocho bytes por objeto
	exx			;7dd0   ; La posicion del disparo
	inc l			;7dd1   ; El tipo del disparo
	inc l			;7dd2
	inc l			;7dd3
	ld e,(hl)			;7dd4
	inc l			;7dd5
	inc l			;7dd6
	ld d,(hl)			;7dd7
	ld ix,0c700h		;7dd8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;7ddc
	ld c,008h		;7ddd
	cp 003h		;7ddf   ; El laser se mide aparte
	call z,alto_del_laser_por_ocho		;7de1
	ld b,008h		;7de4   ; Ocho objetos
L_7DE6:
	ld a,(ix+001h)		;7de6   ; Solo los que van por el paso 1
	dec a			;7de9
	jr nz,L_7E19		;7dea
	ld a,(ix+000h)		;7dec
	and a			;7def
	jr z,L_7E19		;7df0
	ld hl,l7fe8h		;7df2   ; La tabla de 0x7FE8: el centro de cada tipo
	add a,a			;7df5
	add a,l			;7df6
	ld l,a			;7df7
	jr nc,L_7DFB		;7df8
	inc h			;7dfa
L_7DFB:
	ld a,(hl)			;7dfb
	add a,(ix+002h)		;7dfc
	sub e			;7dff
	add a,010h		;7e00   ; 0x10 de ancho
	jr nc,L_7E19		;7e02
	inc hl			;7e04
	ld a,(hl)			;7e05
	add a,(ix+003h)		;7e06
	jr c,L_7E19		;7e09
	cp 0f0h		;7e0b   ; Pasada la Y 0xF0, se ha ido
	jr nc,L_7E19		;7e0d
	sub d			;7e0f
	cp c			;7e10
	jp c,le_da_al_objeto_de_la_fase_3		;7e11
	add a,010h		;7e14   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y 0x10 de alto
	jp c,le_da_al_objeto_de_la_fase_3		;7e16   ; 0x10 de alto
L_7E19:
	exx			;7e19   ; 0x10 de alto
	add ix,de		;7e1a
	exx			;7e1c
	djnz L_7DE6		;7e1d
	ret			;7e1f
choques_del_fondo_fase_5:		; Lo mismo para la fase 5
	ld (0cc00h),hl		;7e20   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push bc			;7e23
	call un_disparo_contra_el_fondo_5		;7e24
	pop bc			;7e27
	ld hl,(0cc00h)		;7e28
	ld de,00010h		;7e2b   ; Dieciseis bytes: el disparo siguiente
	add hl,de			;7e2e
	djnz choques_del_fondo_fase_5		;7e2f
	ret			;7e31
un_disparo_contra_el_fondo_5:		; Ocho objetos, y solo los tipos por debajo de 5 que vayan por el paso 2
	ld a,(hl)			;7e32
	and a			;7e33
	ret z			;7e34
	ld c,a			;7e35
	exx			;7e36
	ld de,00008h		;7e37   ; Ocho bytes por objeto
	exx			;7e3a
	inc l			;7e3b
	inc l			;7e3c
	inc l			;7e3d
	ld e,(hl)			;7e3e   ; La posicion del disparo
	inc l			;7e3f
	inc l			;7e40
	ld d,(hl)			;7e41
	ld ix,0c700h		;7e42   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;7e46
	ld c,008h		;7e47
	cp 003h		;7e49   ; El laser se mide aparte
	call z,alto_del_laser_por_ocho		;7e4b
	ld b,008h		;7e4e
L_7E50:
	ld a,(ix+000h)		;7e50
	and a			;7e53
	jr z,L_7E82		;7e54
	cp 005h		;7e56   ; Del tipo 5 en adelante se acaba la cuenta
	jr nc,un_disparo_contra_los_muros		;7e58
	ld a,(ix+001h)		;7e5a
	cp 002h		;7e5d   ; Solo los del paso 2
	jr nz,L_7E82		;7e5f
	ld a,010h		;7e61
	add a,(ix+002h)		;7e63
	sub e			;7e66
	add a,010h		;7e67   ; 0x10 de ancho
	jr nc,L_7E82		;7e69
	ld a,0f8h		;7e6b
	bit 0,(ix+000h)		;7e6d   ; El bit 0 del tipo dice si mira arriba o abajo
	jr nz,L_7E75		;7e71
	ld a,020h		;7e73
L_7E75:
	add a,(ix+003h)		;7e75
	sub d			;7e78
	cp c			;7e79
	jp c,le_da_al_muro_de_la_fase_5		;7e7a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	add a,010h		;7e7d   ; Y 0x10 de alto
	jp c,le_da_al_muro_de_la_fase_5		;7e7f   ; Y 0x10 de alto
L_7E82:
	exx			;7e82   ; Ocho bytes: el objeto siguiente
	add ix,de		;7e83
	exx			;7e85
	djnz L_7E50		;7e86
	ret			;7e88
un_disparo_contra_los_muros:		; Los tipos por debajo de 9 de la fase 5 se miden con tres cajas distintas segun el tipo
	ld hl,(0cc00h)		;7e89   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;7e8c
	jr c,L_7E82		;7e8d
	ld a,(ix+000h)		;7e8f
	cp 009h		;7e92   ; Del tipo 9 en adelante, nada
	jr nc,L_7E82		;7e94
	cp 007h		;7e96   ; Los tipos 7 y 8 llevan otra caja
	jr nc,caja_de_los_tipos_7_y_8		;7e98
	cp 006h		;7e9a   ; Y el 6, otra
	jr z,caja_del_tipo_6		;7e9c
	ld a,e			;7e9e
	sub (ix+002h)		;7e9f
	add a,008h		;7ea2
	cp 010h		;7ea4   ; 0x10 de ancho
	jr nc,L_7E82		;7ea6
	ld a,(ix+003h)		;7ea8
	cp 0c8h		;7eab   ; Pasada la Y 0xC8, se ha ido
	jr nc,L_7E82		;7ead
	sub d			;7eaf
	cp c			;7eb0
	jp c,le_da_al_muro		;7eb1
	add a,020h		;7eb4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0x20 de alto
	jp c,le_da_al_muro		;7eb6
	jr L_7E82		;7eb9
caja_del_tipo_6:		; Ocho de ancho, corrida 0x12
	ld a,e			;7ebb   ; Ocho de ancho
	sub (ix+002h)		;7ebc
	sub 012h		;7ebf
	cp 008h		;7ec1
	jr nc,L_7E82		;7ec3
	ld a,(ix+003h)		;7ec5   ; Pasada la Y 0xC8, se ha ido
	cp 0c8h		;7ec8
	jr nc,L_7E82		;7eca
	sub d			;7ecc
	cp c			;7ecd
	jp c,le_da_al_muro		;7ece
	add a,020h		;7ed1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp c,le_da_al_muro		;7ed3
	jr L_7E82		;7ed6
caja_de_los_tipos_7_y_8:		; 0x10 de ancho y con el tope de Y en 0xE8
	ld a,e			;7ed8   ; 0x10 de ancho
	sub (ix+002h)		;7ed9
	add a,008h		;7edc
	cp 010h		;7ede
	jr nc,L_7E82		;7ee0
	ld a,(ix+003h)		;7ee2   ; Pasada la Y 0xE8, se ha ido
	cp 0e8h		;7ee5
	jr nc,L_7E82		;7ee7
	sub d			;7ee9
	cp c			;7eea
	jp c,le_da_al_muro		;7eeb
	add a,020h		;7eee   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp c,le_da_al_muro		;7ef0
	jr L_7E82		;7ef3
alto_del_laser_por_ocho:		; El largo del laser, sacado de su ficha y multiplicado por ocho
	ld a,007h		;7ef5   ; Siete bytes mas alla: el largo
	add a,l			;7ef7   ; Siete bytes mas alla: el largo del laser
	ld l,a			;7ef8   ; Por ocho
	ld a,(hl)			;7ef9
	add a,a			;7efa
	add a,a			;7efb
	add a,a			;7efc
	ld c,a			;7efd
	ret			;7efe
le_da_al_muro:		; Le quita tres de vida si es laser y cinco si no; al agotarse cobra 0x10 y monta la explosion
	ld hl,(0cc00h)		;7eff   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,003h		;7f02
	ld a,(hl)			;7f04
	cp 003h		;7f05   ; El laser quita tres y no se gasta
	jr z,L_7F0D		;7f07
	ld c,005h		;7f09   ; Los demas quitan cinco y desaparecen
	ld (hl),000h		;7f0b
L_7F0D:
	ld a,(ix+005h)		;7f0d   ; El byte 5 es la vida del muro
	sub c			;7f10
	ld (ix+005h),a		;7f11
	dec a			;7f14
	jp m,L_7F1D		;7f15   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;7f18   ; El sonido 6: aun aguanta
	jp mira_si_hay_sonido		;7f1a
L_7F1D:
	ld de,00010h		;7f1d   ; Diez puntos
	call suma_a_la_puntuacion		;7f20
	ld a,00eh		;7f23   ; El sonido 0x0E
	call mira_si_hay_sonido		;7f25
	ld a,(ix+000h)		;7f28
	add a,004h		;7f2b   ; El tipo sube cuatro: el muro roto
	ld (ix+000h),a		;7f2d
	cp 00bh		;7f30
	ld a,(ix+002h)		;7f32
	jr nz,L_7F39		;7f35
	sub 018h		;7f37   ; El tipo 0x0B se corre 0x18
L_7F39:
	ld e,a			;7f39
	ld d,(ix+003h)		;7f3a
	jp monta_la_explosion_del_fondo		;7f3d
le_da_al_muro_de_la_fase_5:		; La misma cuenta con el dibujo 0x0F
	ld hl,(0cc00h)		;7f40   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El laser quita tres y no se gasta
	ld c,003h		;7f43
	ld a,(hl)			;7f45
	cp 003h		;7f46
	jr z,L_7F4E		;7f48
	ld c,005h		;7f4a
	ld (hl),000h		;7f4c
L_7F4E:
	ld a,(ix+005h)		;7f4e   ; El byte 5 es la vida
	sub c			;7f51
	ld (ix+005h),a		;7f52
	dec a			;7f55
	ld a,00fh		;7f56
	jp m,borra_y_cobra		;7f58   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;7f5b
	jp mira_si_hay_sonido		;7f5d
le_da_al_objeto_del_fondo:		; Le pone el dibujo por dos menos uno, le quita vida y, al agotarse, suena el 0x0E y lo borra
	ld a,(ix+000h)		;7f60
	add a,a			;7f63   ; El tipo por dos menos uno: el dibujo tocado
	dec a			;7f64
	ld (ix+006h),a		;7f65
	ld hl,(0cc00h)		;7f68   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,003h		;7f6b
	ld a,(hl)			;7f6d
	cp 003h		;7f6e   ; El laser quita tres y no se gasta
	jr z,L_7F76		;7f70
	ld c,005h		;7f72
	ld (hl),000h		;7f74
L_7F76:
	ld a,(ix+005h)		;7f76   ; El byte 5 es la vida
	sub c			;7f79
	ld (ix+005h),a		;7f7a
	dec a			;7f7d
	jp m,L_7F86		;7f7e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;7f81   ; El sonido 6: aun aguanta
	jp mira_si_hay_sonido		;7f83
L_7F86:
	ld a,00eh		;7f86
borra_y_cobra:		; Suena, borra el objeto de la pantalla, cobra 0x10 y monta la explosion
	call mira_si_hay_sonido		;7f88
	call borra_los_del_fondo		;7f8b
	ld de,00010h		;7f8e   ; Diez puntos
	call suma_a_la_puntuacion		;7f91
	ld e,(ix+002h)		;7f94
	ld d,(ix+003h)		;7f97
	ld (ix+000h),000h		;7f9a
	jr $+96		;7f9e
le_da_al_objeto_de_la_fase_3:		; Igual, pero enciende 0xC1FF, lo deja en el paso 2 y corre la explosion con la tabla de 0x7FF0
	ld a,001h		;7fa0   ; 0xC1FF a uno
	ld (0c1ffh),a		;7fa2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1FF a uno
	ld hl,(0cc00h)		;7fa5
	ld c,003h		;7fa8
	ld a,(hl)			;7faa
	cp 003h		;7fab
	jr z,L_7FB3		;7fad
	ld c,005h		;7faf
	ld (hl),000h		;7fb1
L_7FB3:
	ld a,(ix+005h)		;7fb3   ; El byte 5 es la vida
	sub c			;7fb6
	ld (ix+005h),a		;7fb7
	dec a			;7fba
	jp m,L_7FC3		;7fbb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;7fbe   ; El sonido 6
	jp mira_si_hay_sonido		;7fc0
L_7FC3:
	call borra_los_del_fondo		;7fc3
	ld de,00010h		;7fc6   ; Diez puntos
	call suma_a_la_puntuacion		;7fc9
	ld a,00fh		;7fcc   ; El sonido 0x0F
	call mira_si_hay_sonido		;7fce
	ld e,(ix+002h)		;7fd1
	ld d,(ix+003h)		;7fd4
	ld (ix+001h),002h		;7fd7   ; El objeto pasa al paso 2
	ld a,(ix+000h)		;7fdb
	add a,a			;7fde
	ld hl,07ff0h		;7fdf   ; La tabla de 0x7FF0: donde cae la explosion de cada tipo
	call suma_a_a_hl		;7fe2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La tabla de 0x7FF0: donde cae la explosion
	ld a,(hl)			;7fe5   ; Y la Y
	add a,e			;7fe6
	ld e,a			;7fe7
L_7FE8:
	inc hl			;7fe8
	ld a,(hl)			;7fe9
	add a,d			;7fea
	ld d,a			;7feb
	jr $+18		;7fec

; ----------------------------------------------------------------------
; DATOS tabla_7B38: Los dos ultimos bytes de la tabla de ocho que 0x7DF2
;   declara con la base 0x7FE8: los seis primeros caen encima del codigo, o
;   sea que solo se usan los indices altos.
;   0x7fee..0x7ff0  (2 bytes)
DATA_tabla_7B38:
	defb 018h,018h	; 7fee

; ----------------------------------------------------------------------
; DATOS tabla_7B40: Catorce bytes que lee 0x7FDF.
;   0x7ff0..0x7ffe  (14 bytes)
DATA_tabla_7B40:
	defb 018h,028h	; 7ff0
	defb 008h,038h	; 7ff2
	defb 008h,038h	; 7ff4
	defb 008h,020h	; 7ff6
	defb 008h,010h	; 7ff8
	defb 010h,028h	; 7ffa
	defb 0f0h,028h	; 7ffc

; ======================================================================
; CODIGO 0x7ffe..0x80f1  (243 bytes)
; ======================================================================


monta_la_explosion_del_fondo:		; Busca hueco en las cuatro ranuras de 0xC800 y monta ahi la explosion, con su espejo de 0xCA80 a cero
	ld hl,0c800h		;7ffe   ; DISCO: al gancho en vez de `ld hl,0e800h`
	ld b,004h		;8001   ; Cuatro ranuras
L_8003:
	ld a,(hl)			;8003
	and a			;8004
	jr z,L_8010		;8005
	ld a,008h		;8007   ; Ocho bytes por ranura
	add a,l			;8009
	ld l,a			;800a
	djnz L_8003		;800b
	and 00fh		;800d
	ret			;800f
L_8010:
	ld (0cc1ch),hl		;8010   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),020h		;8013   ; Tipo 0x20 y contador 4
	inc l			;8015   ; Tipo 0x20 y contador 4: la explosion
	ld (hl),004h		;8016
	inc l			;8018
	ld (hl),e			;8019   ; Donde cae
	inc l			;801a
	ld (hl),d			;801b
	inc l			;801c
	inc l			;801d
	inc l			;801e
	ld (hl),002h		;801f
	ld a,(0c061h)		;8021   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 006h		;8024   ; La fase 6 no lleva espejo
	ret z			;8026
	ld a,b			;8027   ; Cuatro menos la ranura, por dieciseis: su hueco en 0xCA80
	sub 004h		;8028   ; 0xCC1E se queda con el hueco del espejo
	neg		;802a   ; Por dieciseis: su hueco en el espejo
	add a,a			;802c
	add a,a			;802d
	add a,a			;802e
	add a,a			;802f
	ld hl,0ca80h		;8030   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,l			;8033
	ld l,a			;8034
	ld (0cc1eh),hl		;8035
	ld b,010h		;8038   ; Dieciseis bytes a cero
L_803A:
	ld (hl),000h		;803a
	inc l			;803c
	djnz L_803A		;803d
	xor a			;803f
	ret			;8040
mira_los_choques_de_la_fase_5:		; Solo en la fase 5: los nueve disparos contra las cuatro piezas de 0xC880
	ld a,(0c061h)		;8041   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo la fase 5
	cp 005h		;8044
	ret nz			;8046
	ld hl,0c260h		;8047
	ld b,009h		;804a   ; Nueve disparos
L_804C:
	ld (0cc00h),hl		;804c
	push bc			;804f
	call un_disparo_contra_las_piezas		;8050
	pop bc			;8053
	ld hl,(0cc00h)		;8054
	ld de,00010h		;8057   ; Dieciseis bytes: el disparo siguiente
	add hl,de			;805a   ; Dieciseis bytes: el disparo siguiente
	djnz L_804C		;805b
	ret			;805d
un_disparo_contra_las_piezas:		; Cuatro piezas de ocho bytes, con caja de 0x22 por 0x20
	ld a,(hl)			;805e
	and a			;805f
	ret z			;8060
	ld c,a			;8061
	exx			;8062
	ld de,00008h		;8063   ; Ocho bytes por pieza
	exx			;8066
	inc l			;8067   ; La posicion del disparo
	inc l			;8068   ; El tipo del disparo
	inc l			;8069
	ld e,(hl)			;806a
	inc l			;806b
	inc l			;806c
	ld d,(hl)			;806d
	ld ix,0c880h		;806e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;8072
	ld c,008h		;8073
	cp 003h		;8075   ; El laser se mide aparte
	call z,alto_del_laser_por_ocho		;8077
	ld b,004h		;807a   ; Cuatro piezas
L_807C:
	ld a,(ix+000h)		;807c
	and a			;807f
	jr z,L_809F		;8080
	ld a,(ix+006h)		;8082   ; El byte 6 a cero: esta pieza no cuenta
	and a			;8085
	jr z,L_809F		;8086
	ld a,e			;8088
	sub (ix+002h)		;8089
	add a,002h		;808c
	cp 022h		;808e   ; 0x22 de ancho
	jr nc,L_809F		;8090
	ld a,(ix+003h)		;8092
	sub d			;8095
	cp c			;8096
	jp c,le_da_a_la_pieza_de_la_fase_5		;8097
	add a,020h		;809a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y 0x20 de alto
	jp c,le_da_a_la_pieza_de_la_fase_5		;809c
L_809F:
	exx			;809f
	add ix,de		;80a0
	exx			;80a2
	djnz L_807C		;80a3
	ret			;80a5
le_da_a_la_pieza_de_la_fase_5:		; Le pone el dibujo tocado, le quita vida y, al agotarse, cobra 0x10 y monta la explosion
	ld a,(ix+000h)		;80a6
	add a,a			;80a9   ; El tipo por dos menos uno
	dec a			;80aa
	ld (ix+006h),a		;80ab
	ld hl,(0cc00h)		;80ae   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,003h		;80b1
	ld a,(hl)			;80b3
	cp 003h		;80b4   ; El laser quita tres
	jr z,L_80BC		;80b6
	ld c,005h		;80b8
	ld (hl),000h		;80ba
L_80BC:
	ld a,(ix+005h)		;80bc   ; El byte 5 es la vida
	sub c			;80bf
	ld (ix+005h),a		;80c0
	dec a			;80c3
	jp m,L_80CC		;80c4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;80c7   ; El sonido 6
	jp mira_si_hay_sonido		;80c9
L_80CC:
	ld de,00010h		;80cc   ; Diez puntos
	call suma_a_la_puntuacion		;80cf
	ld a,00fh		;80d2   ; El sonido 0x0F
	call mira_si_hay_sonido		;80d4
	ld e,(ix+002h)		;80d7
	ld d,(ix+003h)		;80da
	ld (ix+000h),000h		;80dd
	jp monta_la_explosion_del_fondo		;80e1
despacha_el_paso_del_jefe:		; 0xC151 dice si hay jefe y 0xC152 en que paso va: siete salidas
	ld hl,0c151h		;80e4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con 0xC151 a cero no hay jefe
	ld a,(hl)			;80e7
	dec a			;80e8
	ret m			;80e9
	jr z,$+21		;80ea
	inc hl			;80ec
	ld a,(hl)			;80ed
	call despachador		;80ee

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_7C3E: Siete palabras pegadas detras del `call
;   0x4010` de 0x80EE.
;   0x80f1..0x80ff  (14 bytes)
DATA_tabla_del_despachador_7C3E:
	defb 03dh,081h,024h,084h,093h,072h,09eh,087h,078h,088h,069h,08dh,02ah,084h	; 80f1  =.$..r..x.i.*.

; ======================================================================
; CODIGO 0x80ff..0x8115  (22 bytes)
; ======================================================================


arranca_el_jefe:		; Sube el paso, pone 0xC190 a cero y deja 0x1E cuadros en 0xC153
	inc (hl)			;80ff   ; DISCO: cambia en datos tabla_del_despachador_7C3E; en el cartucho, `inc (hl) / xor a / ld (0e190h),a`
	xor a			;8100
	ld (0c190h),a		;8101
	ld a,01eh		;8104   ; 0x1E cuadros
	ld (0c153h),a		;8106
	ret			;8109
despacha_el_paso_del_jefe_2:		; Otra tabla de siete, indexada por el mismo 0xC152
	ld hl,0c151h		;810a   ; Con 0xC151 a cero no hay jefe
	ld a,(hl)			;810d
	and a			;810e
	ret z			;810f
	inc hl			;8110
	ld a,(hl)			;8111
	call despachador		;8112

; ----------------------------------------------------------------------
; DATOS sin_rom_8115: 14 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x8115..0x8123  (14 bytes)
DATA_sin_rom_8115:
	defb 020h,083h,04bh,087h,0a4h,075h,023h,081h,0a6h,08ah,0b7h,08eh,045h,087h	; 8115   .K..u#.....E.

; ======================================================================
; CODIGO 0x8123..0x812f  (12 bytes)
; ======================================================================


no_hace_nada:		; Un `ret` suelto: el hueco de las tablas que no tienen nada que hacer en ese paso
	ret			;8123
despacha_el_dibujo_del_jefe:		; La tercera tabla de siete: quien guarda lo que hay debajo del jefe
	ld hl,0c151h		;8124   ; Con 0xC151 a cero no hay jefe
	ld a,(hl)			;8127
	and a			;8128
	ret z			;8129
	inc hl			;812a
	ld a,(hl)			;812b
	call despachador		;812c

; ----------------------------------------------------------------------
; DATOS sin_rom_812F: 14 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x812f..0x813d  (14 bytes)
DATA_sin_rom_812F:
	defb 078h,083h,0b7h,06ah,0a1h,075h,023h,081h,068h,08ah,0b7h,06ah,0ach,06ah	; 812f  x..j.u#.h..j.j	DISCO: datos distintos del cartucho (datos tabla_del_despachador_7C7C) (desde 0x8135, 2 bytes)

; ======================================================================
; CODIGO 0x813d..0x8143  (6 bytes)
; ======================================================================


despacha_el_paso_del_nucleo:		; Cinco pasos, contados en 0xC190
	ld a,(0c190h)		;813d   ; DISCO: cambia en despacha_el_paso_del_nucleo; en el cartucho, `ld a,(0e190h) / call 04067h / ld hl,0e153h`
	call despachador		;8140

; ----------------------------------------------------------------------
; DATOS sin_rom_8143: 10 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x8143..0x814d  (10 bytes)
DATA_sin_rom_8143:
	defb 04dh,081h,08fh,081h,0ach,081h,0e5h,081h,00fh,082h	; 8143  M.........

; ======================================================================
; CODIGO 0x814d..0x82b3  (358 bytes)
; ======================================================================


espera_a_que_no_quede_nadie:		; Hasta que no se vacien las veintidos ranuras, el jefe no entra; entonces carga sus graficos y monta la primera pieza
	ld hl,0c153h		;814d
	dec (hl)			;8150
	ret nz			;8151
	ld hl,0c300h		;8152   ; Las doce ranuras de 0xC300...
	ld de,00020h		;8155
	ld b,00ch		;8158
L_815A:
	ld a,(hl)			;815a
	and a			;815b
	jr nz,espera_un_cuadro_mas		;815c
	add hl,de			;815e
	djnz L_815A		;815f
	ld hl,0c500h		;8161   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...y las diez de 0xC500
	ld b,00ah		;8164
L_8166:
	ld a,(hl)			;8166
	and a			;8167
	jr nz,espera_un_cuadro_mas		;8168
	add hl,de			;816a
	djnz L_8166		;816b
	call L_4BBA		;816d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los graficos de la explosion
	xor a			;8170
	ld (0c155h),a		;8171   ; 0xC155 a cero: el nucleo aun vive
	ld de,0c780h		;8174   ; Los trece bytes de 0x8389 a 0xC780: la primera pieza
	ld hl,08389h		;8177
	ld bc,0000dh		;817a
	ldir		;817d
	ld a,03ch		;817f   ; 0x3C cuadros
	ld (0c153h),a		;8181   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
paso_siguiente_del_nucleo:		; 0xC190 + 1
	ld hl,0c190h		;8184
	inc (hl)			;8187
	ret			;8188
espera_un_cuadro_mas:		; Aun queda algo vivo: se vuelve a mirar al cuadro siguiente
	ld a,001h		;8189
	ld (0c153h),a		;818b
	ret			;818e
entra_el_nucleo:		; Cada ocho cuadros lo corre ocho puntos a la izquierda hasta la columna 0x98, y ahi se queda 0x2D0 cuadros
	ld a,(0c003h)		;818f   ; Uno de cada ocho cuadros
	and 007h		;8192
	ret nz			;8194
	ld hl,0c785h		;8195
	ld a,(hl)			;8198
	sub 008h		;8199   ; Ocho puntos a la izquierda
	ld (hl),a			;819b
	cp 098h		;819c   ; Hasta la columna 0x98
	ret nz			;819e
	ld hl,002d0h		;819f   ; 0x2D0 cuadros parado
	ld (0c153h),hl		;81a2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,001h		;81a5
	ld (0c786h),a		;81a7
	jr paso_siguiente_del_nucleo		;81aa
el_nucleo_espera:		; Mientras viva, dispara y cambia de cara segun los cuadros que le queden: a los 0x258 una, a los 0x78 otra
	ld a,(0c155h)		;81ac   ; 0xC155 puesto: el nucleo ya esta muerto
	and a			;81af
	jr nz,el_nucleo_se_va		;81b0
	call mueve_al_jefe		;81b2
	call el_nucleo_dispara		;81b5
	ld hl,(0c153h)		;81b8
	dec hl			;81bb
	ld (0c153h),hl		;81bc
	ld de,00258h		;81bf   ; A falta de 0x258 cuadros, la primera cara
	rst 20h			;81c2
	jr nz,L_81CA		;81c3
	xor a			;81c5
	ld (0c786h),a		;81c6   ; DISCO: al gancho en vez de `ld (0e786h),a`
	ret			;81c9
L_81CA:
	ld de,00078h		;81ca   ; Y a falta de 0x78, la segunda
	rst 20h			;81cd
	jr nz,L_81D6		;81ce
	ld a,001h		;81d0
	ld (0c786h),a		;81d2   ; DISCO: al gancho en vez de `ld (0e786h),a`
	ret			;81d5
L_81D6:
	ld a,l			;81d6   ; Con la cuenta agotada, el nucleo se va
	or h			;81d7
	ret nz			;81d8
el_nucleo_se_va:		; Cara 2, 0x28 cuadros y al paso siguiente
	ld a,002h		;81d9
	ld (0c786h),a		;81db   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,028h		;81de   ; 0x28 cuadros
	ld (0c153h),a		;81e0
	jr paso_siguiente_del_nucleo		;81e3
revienta_el_nucleo:		; Lo borra, monta la explosion, suena el 0x3B y, si estaba vivo, cobra 0x100
	ld hl,0c153h		;81e5
	dec (hl)			;81e8   ; 0xC153: los cuadros que faltan
	ret nz			;81e9
	xor a			;81ea
	ld (0c780h),a		;81eb   ; 0xC780 a cero: la pieza se va
	ld de,01808h		;81ee
	call casilla_del_jefe		;81f1
	ex de,hl			;81f4
	call monta_la_explosion_del_fondo		;81f5
	ld a,03bh		;81f8   ; El sonido 0x3B
	call mira_si_hay_sonido		;81fa
	ld de,00100h		;81fd   ; Cien puntos, y solo si el nucleo seguia vivo
	ld a,(0c155h)		;8200
L_8203:
	and a			;8203
	call nz,suma_a_la_puntuacion		;8204
	ld a,078h		;8207   ; 0x78 cuadros
	ld (0c153h),a		;8209   ; 0x78 cuadros
	jp paso_siguiente_del_nucleo		;820c
acaba_el_jefe:		; Al agotarse la cuenta, 0xC150 a uno: la fase puede seguir
	ld hl,0c153h		;820f
	dec (hl)			;8212
	ret nz			;8213
marca_que_el_jefe_murio:		; 0xC150 a uno
	ld a,001h		;8214
	ld (0c150h),a		;8216
	ret			;8219
el_nucleo_dispara:		; De la segunda vuelta en adelante: cada seis disparos del jugador suelta uno apuntado, con velocidad 0x60
	ld a,(0c06ah)		;821a   ; Solo de la segunda vuelta en adelante
	and a			;821d
	ret z			;821e
	ld hl,0c78ch		;821f   ; 0xC78C: los que le quedan por soltar
	ld a,(hl)			;8222
	and a			;8223
	jr nz,L_822F		;8224
	ld a,(0c008h)		;8226   ; El bit 4 de lo recien pulsado: el disparo del jugador
	and 010h		;8229
	ret z			;822b
	ld (hl),006h		;822c   ; Seis de una tacada
	ret			;822e
L_822F:
	dec (hl)			;822f
	ld a,(0c783h)		;8230   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sale 0x1C por debajo del nucleo y ocho a su derecha
	add a,01ch		;8233
	ld e,a			;8235
	ld a,(0c785h)		;8236
	add a,008h		;8239
	ld d,a			;823b
	ld a,060h		;823c   ; Velocidad 0x60
	ld (0c110h),a		;823e
	push de			;8241
	call apunta_a_la_nave		;8242
	pop de			;8245
	ld hl,0c580h		;8246   ; Las seis ranuras de 0xC580
	ld b,006h		;8249
L_824B:
	ld a,(hl)			;824b
	and a			;824c
	jp z,monta_el_disparo		;824d
	ld a,020h		;8250   ; Treinta y dos bytes: la siguiente
	call suma_a_a_hl		;8252   ; Treinta y dos bytes: la ranura siguiente
	djnz L_824B		;8255
	ret			;8257
suelta_cuatro_disparos:		; Monta las cuatro ranuras de 0xC500 con los cuatro disparos, cada uno con su desplazamiento de la tabla de 0x82B3
	ld a,(0c783h)		;8258
	ld e,a			;825b
	ld a,(0c785h)		;825c
	ld d,a			;825f
	exx			;8260
	ld hl,082b3h		;8261   ; La tabla de 0x82B3: donde sale cada uno
	exx			;8264
	ld hl,0c500h		;8265
	ld b,004h		;8268   ; Cuatro disparos
monta_uno_de_los_cuatro:		; Rellena la ranura y le pone la velocidad, que sale de la dificultad: cuanto mayor, mas rapido
	push de			;826a
	ld (hl),001h		;826b   ; La ranura queda ocupada
	inc l			;826d   ; Cuatro bytes mas alla
	inc l			;826e
	inc l			;826f
	inc l			;8270
	exx			;8271
	ld a,(hl)			;8272
	inc hl			;8273
	exx			;8274
	add a,e			;8275   ; La X de partida...
	ld (hl),a			;8276   ; La X, y el byte de al lado a cero
	inc l			;8277
	ld (hl),000h		;8278
	inc l			;827a
	exx			;827b
	ld a,(hl)			;827c
	inc hl			;827d
	exx			;827e
	add a,d			;827f   ; ...y la Y
	ld (hl),a			;8280
	inc l			;8281
	xor a			;8282   ; Los contadores, a cero
	ld (hl),a			;8283
	inc l			;8284
	ld (hl),a			;8285
	inc l			;8286
	push hl			;8287
	ld a,(0c111h)		;8288   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La dificultad, en negativo
	inc a			;828b
	neg		;828c
	ld l,a			;828e
	ld h,0ffh		;828f
	add hl,hl			;8291   ; Por 0x20
	add hl,hl			;8292
	add hl,hl			;8293
	add hl,hl			;8294
	add hl,hl			;8295
	ld de,0fa00h		;8296   ; Sumada a 0xFA00: la velocidad
	add hl,de			;8299
	ex de,hl			;829a
	pop hl			;829b
	ld (hl),e			;829c
	inc l			;829d
	ld (hl),d			;829e
	inc l			;829f
	ld a,b			;82a0   ; El bit 0 del contador: uno de dos dibujos
	and 001h		;82a1
	add a,002h		;82a3
	ld (hl),a			;82a5
	ld de,00010h		;82a6   ; Dieciseis bytes mas alla, la marca
	add hl,de			;82a9
	ld (hl),001h		;82aa   ; Y la marca de vivo
	ld e,005h		;82ac   ; Cinco bytes mas: la ranura siguiente
	add hl,de			;82ae
	pop de			;82af
	djnz monta_uno_de_los_cuatro		;82b0
	ret			;82b2

; ----------------------------------------------------------------------
; DATOS tabla_7E03: Ocho bytes que lee 0x7DB1 del cartucho.
;   0x82b3..0x82bb  (8 bytes)
DATA_tabla_7E03:
	defb 000h,010h	; 82b3
	defb 010h,0f0h	; 82b5
	defb 028h,0f0h	; 82b7
	defb 038h,010h	; 82b9

; ======================================================================
; CODIGO 0x82bb..0x8389  (206 bytes)
; ======================================================================


mueve_al_jefe:		; Elige un dibujo con el registro R, decide hacia que lado va segun donde este la nave, y va dando pasos
	ld hl,0c781h		;82bb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC781: si ya esta en marcha
	ld a,(hl)			;82be
	and a			;82bf
	jr nz,da_un_paso_el_jefe		;82c0
	inc (hl)			;82c2
	ld a,r		;82c3   ; El registro R: uno de cuatro dibujos
	and 003h		;82c5
	ld (0c78bh),a		;82c7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c783h)		;82ca   ; 0x18 a la derecha del jefe
	add a,018h		;82cd
	ld c,a			;82cf
	ld a,(0c204h)		;82d0   ; La fila de la nave: hacia ese lado va
	cp c			;82d3
	ld a,000h		;82d4
	jr c,L_82D9		;82d6
	inc a			;82d8
L_82D9:
	ld (0c787h),a		;82d9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp suelta_cuatro_disparos		;82dc
da_un_paso_el_jefe:		; Cada tantos cuadros -menos cuantos mas difícil- se corre ocho puntos, y a los once pasos se para
	ld hl,0c78ah		;82df   ; 0xC78A: los cuadros que faltan para el paso siguiente
	dec (hl)			;82e2
	ret nz			;82e3
	ld a,(0c111h)		;82e4   ; La dificultad: cinco, cuatro o tres cuadros por paso
	ld c,005h		;82e7   ; La dificultad manda los cuadros por paso
	cp 004h		;82e9
	jr c,L_82F3		;82eb
	dec c			;82ed
	cp 00ah		;82ee
	jr c,L_82F3		;82f0
	dec c			;82f2
L_82F3:
	ld (hl),c			;82f3   ; Y se apunta para el paso siguiente
	inc l			;82f4
	inc (hl)			;82f5
	ld a,(hl)			;82f6
	cp 00bh		;82f7   ; Once pasos y se para
	jr nz,L_8300		;82f9
	xor a			;82fb
	ld (0c781h),a		;82fc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;82ff
L_8300:
	ld a,(0c787h)		;8300   ; 0xC787 dice hacia que lado
	ld b,a			;8303
	ld c,0f8h		;8304   ; Ocho a la izquierda o a la derecha
	and a			;8306   ; Ocho a un lado o al otro
	jr z,L_830B		;8307
	ld c,008h		;8309
L_830B:
	ld hl,0c783h		;830b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;830e
	add a,c			;830f
	ld (hl),a			;8310
	ld c,001h		;8311
	cp 010h		;8313   ; Por debajo de la X 0x10 se da la vuelta
	jr c,L_831B		;8315
	dec c			;8317
	cp 078h		;8318   ; Y por encima de la 0x78, tambien
	ret c			;831a   ; Se apunta hacia que lado va
L_831B:
	ld a,c			;831b   ; Y se guarda el lado
	ld (0c787h),a		;831c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;831f
dibuja_al_jefe:		; Pinta las tres partes: el cuerpo de 0x0B por 8 caracteres, el ojo y la boca, cada una con su tabla
	ld a,(0c780h)		;8320   ; el estado del jefe (0xC780)
	dec a			;8323
	ret nz			;8324
	ld de,00000h		;8325
	call casilla_del_jefe		;8328   ; su casilla
	jr c,L_8336		;832b
	ld bc,00b08h		;832d
	ld de,08396h		;8330
	call copia_un_rectangulo		;8333   ; su dibujo
L_8336:
	ld de,00818h		;8336
	call casilla_del_jefe		;8339
	jr c,L_8353		;833c
	ld de,083eeh		;833e
	ld a,(0c789h)		;8341   ; 0xC789 elige uno de los dibujos del ojo
	rra			;8344
	and 00eh		;8345
	ld c,a			;8347
	add a,a			;8348
	add a,c			;8349   ; Por tres: tres caracteres por dibujo
	call suma_a_a_de		;834a
	ld bc,00302h		;834d   ; Tres de ancho por dos de alto
	call copia_un_rectangulo		;8350
L_8353:
	ld de,02018h		;8353   ; Y la boca, 0x20 a la derecha
	call casilla_del_jefe		;8356
	ret c			;8359
	ld de,08412h		;835a
	ld a,(0c786h)		;835d   ; 0xC786: la cara que toca
	add a,a			;8360
	ld c,a			;8361
	add a,a			;8362
	add a,c			;8363
	call suma_a_a_de		;8364
	ld bc,00302h		;8367
	jp copia_un_rectangulo		;836a
casilla_del_jefe:		; La posicion del jefe mas el desplazamiento que traiga DE
	ld a,(0c783h)		;836d   ; La fila del jefe -0xC783- y su columna -0xC785-, mas lo que traiga DE
	add a,e			;8370
	ld l,a			;8371
	ld a,(0c785h)		;8372
	add a,d			;8375
	ld h,a			;8376
	ret			;8377
borra_al_jefe:		; Borra el rectangulo de 0x0B por 8 del cuerpo
	ld a,(0c780h)		;8378   ; Solo con 0xC780 en uno
	dec a			;837b
	ret nz			;837c
	ld de,00000h		;837d
	call casilla_del_jefe		;8380
	ld bc,00b08h		;8383
	jp borra_un_rectangulo		;8386

; ----------------------------------------------------------------------
; DATOS primera_pieza_del_jefe: Los trece bytes que 0x7CC7 del cartucho copia
;   a 0xE780 cuando el jefe entra: la ficha de arranque de su primera pieza.
;   0x8389..0x8396  (13 bytes)
DATA_primera_pieza_del_jefe:
	defb 001h,000h,000h,040h,000h,0f8h,001h,000h,010h,016h,001h,000h,000h	; 8389  ...@.........

; ----------------------------------------------------------------------
; DATOS dibujo_del_cuerpo: Los 88 caracteres del cuerpo del jefe, 0x0B de
;   ancho por 8 de alto, que 0x7E80 del cartucho copia al mapa con 0x490C del
;   cartucho.
;   0x8396..0x83ee  (88 bytes)
DATA_dibujo_del_cuerpo:
	defb 000h,000h,000h,000h,0a3h,044h,045h,046h,047h,048h,000h	; 8396  .....DEFGH.
	defb 000h,000h,0a4h,049h,04ah,04bh,0a7h,0a8h,0a9h,04ch,04dh	; 83a1  ...IJK...LM
	defb 0a5h,04eh,04fh,050h,0aah,0abh,0ach,0adh,0aeh,0afh,051h	; 83ac  .NOP......Q
	defb 0a6h,000h,000h,000h,000h,000h,000h,0b4h,0b5h,0b6h,052h	; 83b7  ..........R
	defb 0c4h,000h,000h,000h,000h,000h,000h,0d2h,0d3h,0d4h,064h	; 83c2  ..........d
	defb 0c3h,060h,061h,062h,0c8h,0c9h,0cah,0cbh,0cch,0cdh,063h	; 83cd  .`ab......c
	defb 000h,000h,0c2h,05bh,05ch,05dh,0c5h,0c6h,0c7h,05eh,05fh	; 83d8  ...[\]...^_
	defb 000h,000h,000h,000h,0c1h,056h,057h,058h,059h,05ah,000h	; 83e3  .....VWXYZ.

; ----------------------------------------------------------------------
; DATOS tabla_7F3E: Treinta y seis bytes que lee 0x7E8E del cartucho.
;   0x83ee..0x8412  (36 bytes)
DATA_tabla_7F3E:
	defb 055h,055h,0bah,067h,067h,0d8h,055h,055h	; 83ee  UU.gg.UU
	defb 0b0h,067h,067h,0ceh,055h,054h,0b0h,067h	; 83f6  .gg.UT.g
	defb 066h,0ceh,055h,053h,0b0h,067h,065h,0ceh	; 83fe  f.US.ge.
	defb 054h,053h,0b0h,066h,065h,0ceh,053h,053h	; 8406  TS.fe.SS
	defb 0b0h,065h,065h,0ceh	; 840e

; ----------------------------------------------------------------------
; DATOS tabla_7F62: Dieciocho bytes que lee 0x7EAA del cartucho.
;   0x8412..0x8424  (18 bytes)
DATA_tabla_7F62:
	defb 0b7h,0b8h,0b9h,0d5h,0d6h,0d7h,0b1h,0b2h	; 8412  ........
	defb 0b3h,0cfh,0d0h,0d1h,0bbh,0bch,0bdh,0d9h	; 841a  ........
	defb 0dah,0dbh	; 8422

; ======================================================================
; CODIGO 0x8424..0x84d2  (174 bytes)
; ======================================================================


corre_y_dibuja_el_jefe:		; Un paso del jefe y su dibujo
	call paso_del_jefe		;8424   ; DISCO: 23 bytes distintos del cartucho, con bytes de mas o de menos (tras paso_del_jefe_de_la_fase_5) | Un paso y su dibujo
	jp corre_las_ocho_piezas		;8427
corre_y_dibuja_el_jefe_2:		; Lo mismo con la otra pareja de rutinas
	call arranca_o_acaba_el_jefe		;842a
	jp corre_una_pieza		;842d
arranca_o_acaba_el_jefe:		; En el paso 0 monta la primera pieza, y a partir de ahi espera a que 0xC780 se apague
	ld a,(0c190h)		;8430
	or a			;8433
	jr nz,L_844D		;8434
	ld hl,0c780h		;8436
	call monta_la_ficha_de_la_pieza		;8439   ; Monta la ficha de la pieza
	ld a,004h		;843c   ; Tipo 4
	ld (de),a			;843e
	ld a,e			;843f
	sub 004h		;8440
	ld e,a			;8442
	ld a,0f0h		;8443   ; 0xF0 en la Y
	ld (de),a			;8445
	dec e			;8446
	ld a,03ch		;8447   ; Y 0x3C cuadros
	ld (de),a			;8449
	jp paso_siguiente_del_nucleo		;844a
L_844D:
	ld hl,0c780h		;844d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;8450   ; Con 0xC780 a cero, el jefe se acabo
	or a			;8451
	ret nz			;8452
	jp marca_que_el_jefe_murio		;8453
paso_del_jefe:		; En el paso 0 calcula cuanto dura y cada cuantos cuadros suelta pieza, todo desde la dificultad
	ld a,(0c190h)		;8456
	dec a			;8459
	jr z,suelta_una_pieza		;845a
	jp p,mira_si_se_acabo_el_jefe		;845c
	ld a,(0c111h)		;845f   ; La dificultad mas 0x14...
	add a,014h		;8462
	ld h,a			;8464
	ld e,01eh		;8465   ; ...por 0x1E: los cuadros que dura el jefe
	call multiplica_h_por_e		;8467
	ld (0c153h),hl		;846a
	ld a,(0c111h)		;846d   ; Y 0x3C menos dos veces la dificultad: los cuadros entre pieza y pieza
	add a,a			;8470   ; Los cuadros entre pieza y pieza
	sub 03ch		;8471
	neg		;8473
	ld hl,0c156h		;8475
	ld (hl),a			;8478
	inc l			;8479
	ld (hl),a			;847a
	inc l			;847b
	ld (hl),000h		;847c   ; 0xC158 a cero
	ld hl,00000h		;847e   ; 0xE15B, 0xE15C, 0xE15D y 0xE15E a cero
	ld (0c15bh),hl		;8481   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (0c15dh),hl		;8484
	jp paso_siguiente_del_nucleo		;8487
suelta_una_pieza:		; Baja la cuenta larga y, cada tantos cuadros, busca hueco entre las ocho ranuras y monta una pieza
	ld hl,(0c153h)		;848a   ; 0xC153: los cuadros que le quedan al jefe
	dec hl			;848d
	ld a,h			;848e
	or l			;848f
	jp z,paso_siguiente_del_nucleo		;8490
	ld (0c153h),hl		;8493
	ld hl,0c156h		;8496   ; 0xC156: los cuadros hasta la pieza siguiente
	dec (hl)			;8499
	ret nz			;849a
	inc l			;849b
	ld a,(hl)			;849c
	dec l			;849d
	ld (hl),a			;849e
	ld b,008h		;849f   ; Ocho ranuras
	call hay_alguna_libre		;84a1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret nz			;84a4
	push hl			;84a5
	call elige_altura_de_la_pieza		;84a6
	pop hl			;84a9
	ret c			;84aa
monta_la_ficha_de_la_pieza:		; Copia los once bytes de 0x84D2 y le pone la Y que diga la tabla de 0x84DD
	ld de,084d2h		;84ab   ; Los once bytes de 0x84D2
	ex de,hl			;84ae
	ldi		;84af
	ldi		;84b1
	ldi		;84b3
	ld a,(0c159h)		;84b5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC159: cual de las cuatro alturas
	exx			;84b8
	ld b,a			;84b9
	ld hl,084ddh		;84ba   ; La tabla de 0x84DD: las cuatro alturas
	add a,l			;84bd
	ld l,a			;84be
	jr nc,L_84C2		;84bf
	inc h			;84c1
L_84C2:
	ld a,(hl)			;84c2   ; Ocho bytes mas de ficha
	exx			;84c3
	ld (de),a			;84c4
	inc e			;84c5
	ld bc,00008h		;84c6   ; Ocho bytes mas de ficha
	ldir		;84c9   ; Ocho bytes mas
	inc e			;84cb
	inc e			;84cc
	exx			;84cd
	ld a,b			;84ce
	exx			;84cf
	ld (de),a			;84d0
	ret			;84d1

; ----------------------------------------------------------------------
; DATOS ficha_de_la_pieza: Los once bytes de arranque de una pieza del jefe,
;   que 0x8426 del cartucho copia tal cual a la ranura libre.
;   0x84d2..0x84dd  (11 bytes)
DATA_ficha_de_la_pieza:
	defb 002h,000h,000h,000h,0f8h,000h,000h,001h,028h,01eh,000h	; 84d2  ........(..

; ----------------------------------------------------------------------
; DATOS alturas_de_la_pieza: Las cuatro alturas por las que puede salir una
;   pieza del jefe: 0x08, 0x34, 0x60 y 0x8C. Las lee 0x8435 del cartucho con
;   (0xE159).
;   0x84dd..0x84e1  (4 bytes)
DATA_alturas_de_la_pieza:
	defb 008h,034h,060h,08ch	; 84dd

; ======================================================================
; CODIGO 0x84e1..0x8600  (287 bytes)
; ======================================================================


mira_si_se_acabo_el_jefe:		; Cuando no queda ninguna pieza viva ni ninguna explosion, el jefe se da por muerto
	ld b,008h		;84e1   ; Ocho ranuras de pieza
	call hay_alguna_viva		;84e3
	ret nz			;84e6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call hay_alguna_explosion		;84e7
	ret nz			;84ea
	jp marca_que_el_jefe_murio		;84eb
elige_altura_de_la_pieza:		; El registro R elige una de las cuatro alturas, saltandose la de la vez anterior y las que ya tengan dos piezas
	ld a,(0c158h)		;84ee   ; 0xC158: la altura de la vez anterior
	ld c,a			;84f1
	ld d,004h		;84f2   ; Cuatro intentos
	ld a,r		;84f4   ; El registro R: una de las cuatro alturas
L_84F6:
	and 003h		;84f6
	ld b,a			;84f8
	cp c			;84f9   ; La misma que la anterior, no
	jr z,L_8506		;84fa
	ld hl,0c15bh		;84fc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC15B: cuantas piezas hay ya en esa altura
	add a,l			;84ff
	ld l,a			;8500
	ld a,(hl)			;8501
	cp 002h		;8502   ; Dos por altura como mucho
	jr c,L_850D		;8504
L_8506:
	scf			;8506   ; Se apunta la altura elegida
	dec d			;8507
	ret z			;8508
	ld a,b			;8509
	inc a			;850a
	jr L_84F6		;850b
L_850D:
	inc (hl)			;850d   ; Se apunta la altura elegida
	ld a,b			;850e
	ld (0c159h),a		;850f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (0c158h),a		;8512
	xor a			;8515
	ret			;8516
hay_alguna_libre:		; Devuelve en HL la primera ranura de pieza que este libre
	ld hl,0c780h		;8517
	ld de,00010h		;851a
L_851D:
	ld a,(hl)			;851d   ; Con el primer byte a cero, la ranura esta libre
	or a			;851e
	ret z			;851f
	add hl,de			;8520
	djnz L_851D		;8521
	ret			;8523
hay_alguna_viva:		; Sale con NZ si queda alguna pieza viva
	ld hl,0c780h		;8524   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,00010h		;8527
L_852A:
	ld a,(hl)			;852a   ; Con el primer byte distinto de cero, queda alguna viva
	or a			;852b
	ret nz			;852c
	add hl,de			;852d
	djnz L_852A		;852e
	ret			;8530
hay_alguna_explosion:		; Y lo mismo con las cuatro ranuras de explosion de 0xC800
	ld hl,0c800h		;8531   ; DISCO: al gancho en vez de `ld hl,0e800h`
	ld de,00008h		;8534
	ld b,004h		;8537   ; Cuatro
L_8539:
	ld a,(hl)			;8539   ; Con el primer byte distinto de cero, queda alguna explosion
	or a			;853a
	ret nz			;853b
	add hl,de			;853c
	djnz L_8539		;853d
	ret			;853f
corre_una_pieza:		; Una sola
	ld a,001h		;8540
	jp L_8547		;8542   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
corre_las_ocho_piezas:		; Las ocho ranuras de 0xC780
	ld a,008h		;8545   ; Ocho ranuras
L_8547:
	ld (0c159h),a		;8547
	ld ix,0c780h		;854a
L_854E:
	call paso_de_una_pieza		;854e
	ld de,00010h		;8551   ; Dieciseis bytes: la siguiente
	add ix,de		;8554   ; Dieciseis bytes: la siguiente
	ld hl,0c159h		;8556   ; 0xC159 cuenta las ranuras
	dec (hl)			;8559
	jp nz,L_854E		;855a
	ret			;855d
paso_de_una_pieza:		; Segun el byte 1: entrando, andando, o ya dentro; el byte 14 en 4 la manda por otro camino
	ld a,(ix+000h)		;855e
	or a			;8561
	ret z			;8562
	ld a,(ix+001h)		;8563
	dec a			;8566   ; El paso 1 es el de andar
	jp z,anda_la_pieza		;8567
	jp p,L_859A		;856a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call corre_la_pieza_un_punto		;856d   ; Y el 0: entrando por el borde
	cp 0e1h		;8570   ; Hasta pasar la X 0xE1, sigue entrando
	ret nc			;8572
paso_siguiente_de_la_pieza:		; El byte 1 sube
	inc (ix+001h)		;8573
	ret			;8576
anda_la_pieza:		; Baja el contador del byte 10; al agotarse, apaga el dibujo y pasa al paso siguiente
	dec (ix+00ah)		;8577
	jp nz,L_8584		;857a
	ld (ix+006h),000h		;857d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp paso_siguiente_de_la_pieza		;8581
L_8584:
	call la_pieza_dispara		;8584   ; Se mueve, se acerca y dispara
	ld a,(ix+00eh)		;8587
	cp 004h		;858a   ; El byte 14 en 4 lleva otro motor
	jr z,L_8594		;858c   ; El byte 14 en 4 lleva otro motor
	call persigue_la_fila_de_la_nave		;858e   ; Se mueve y dispara
	jp persigue_la_columna_de_la_nave		;8591   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_8594:
	call persigue_deprisa_la_fila		;8594
	jp persigue_deprisa_la_columna		;8597
L_859A:
	ld a,(ix+00eh)		;859a
	cp 004h		;859d
	jp z,L_86AE		;859f
	call corre_la_pieza_un_punto		;85a2
	ret nc			;85a5
libera_la_altura:		; La pieza se apaga y su altura vuelve a quedar libre en 0xC15B
	ld a,(ix+00eh)		;85a6   ; El byte 14 dice de que altura era
	ld hl,0c15bh		;85a9
	add a,l			;85ac
	ld l,a			;85ad
	dec (hl)			;85ae
	ld (ix+000h),000h		;85af
	ret			;85b3
persigue_la_fila_de_la_nave:		; Cada ocho cuadros se acerca a la FILA de la nave, sin salirse de la banda que le toca por altura; a menos de 0x11 se queda quieta
	ld a,(ix+00ah)		;85b4   ; Uno de cada ocho cuadros
	and 007h		;85b7
	ret nz			;85b9
	ld a,(0c204h)		;85ba   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC204, la fila de la nave, menos la suya
	sub (ix+003h)		;85bd
	push af			;85c0
	add a,008h		;85c1
	cp 011h		;85c3   ; A menos de 0x11 ya esta a su altura
	jp c,L_85FE		;85c5
	pop af			;85c8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp c,L_85E5		;85c9
	ld de,00200h		;85cc   ; Dos puntos hacia abajo
	call suma_de_a_la_fila		;85cf
	ld b,a			;85d2
	ld a,(ix+00eh)		;85d3
	ld hl,08600h		;85d6   ; La tabla de 0x8600: el suelo de su banda
	add a,l			;85d9   ; El byte 14 dice en que banda va
	ld l,a			;85da   ; Con tope
	jr nc,L_85DE		;85db
	inc h			;85dd
L_85DE:
	ld a,(hl)			;85de
	cp b			;85df
	ret nc			;85e0
	ld (ix+003h),a		;85e1
	ret			;85e4
L_85E5:
	ld de,0fe00h		;85e5   ; O dos puntos hacia arriba
	call suma_de_a_la_fila		;85e8
	ld b,a			;85eb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+00eh)		;85ec
	ld hl,08604h		;85ef   ; Y la de 0x8604: el techo de su banda
	add a,l			;85f2   ; El techo de su banda
	ld l,a			;85f3   ; Con tope
	jr nc,L_85F7		;85f4
	inc h			;85f6
L_85F7:
	ld a,(hl)			;85f7
	cp b			;85f8
	ret c			;85f9
	ld (ix+003h),a		;85fa
	ret			;85fd
L_85FE:
	pop af			;85fe
	ret			;85ff

; ----------------------------------------------------------------------
; DATOS suelo_de_la_banda: Hasta que fila puede bajar la pieza, una por banda:
;   0x0B, 0x37, 0x63 y 0x8F. Los lee 0x8551 del cartucho. Con los cuatro
;   techos de 0x8604 salen cuatro carriles de once puntos separados 0x2C.
;   0x8600..0x8604  (4 bytes)
DATA_suelo_de_la_banda:
	defb 00bh,037h,063h,08fh	; 8600

; ----------------------------------------------------------------------
; DATOS techo_de_la_banda: Los cuatro techos: 0x00, 0x2C, 0x58 y 0x84. Los lee
;   0x856A del cartucho.
;   0x8604..0x8608  (4 bytes)
DATA_techo_de_la_banda:
	defb 000h,02ch,058h,084h	; 8604

; ======================================================================
; CODIGO 0x8608..0x8776  (366 bytes)
; ======================================================================


persigue_la_columna_de_la_nave:		; Cada cuatro cuadros se acerca a la COLUMNA de la nave; el margen sale de la dificultad, y al salirse por la izquierda la pieza se va
	ld a,(ix+00ah)		;8608   ; Uno de cada cuatro cuadros
	and 003h		;860b
	dec a			;860d
	ret nz			;860e
	ld a,(0c111h)		;860f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La dificultad por cuatro, restada de 0x60: cuanto se queda por delante
	add a,a			;8612   ; La columna de la pieza, menos ese margen
	add a,a			;8613   ; 0xC206 es la columna de la nave
	sub 060h		;8614
	neg		;8616
	ld b,a			;8618
	ld a,(ix+005h)		;8619
	sub b			;861c
	jp nc,L_8622		;861d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	neg		;8620
L_8622:
	ld c,a			;8622
	ld a,(0c206h)		;8623
	sub c			;8626
	push af			;8627
	add a,008h		;8628
	cp 011h		;862a   ; A menos de 0x11 ya esta en su columna
	jp c,L_85FE		;862c
	pop af			;862f
	jp c,L_8641		;8630
	ld de,0fe00h		;8633   ; Dos puntos a la derecha
	call resta_de_a_la_columna		;8636
	cp 0f0h		;8639   ; Con tope en la columna 0xF0
	ret c			;863b
	ld (ix+005h),0f0h		;863c
	ret			;8640
L_8641:
	ld de,00200h		;8641   ; O dos a la izquierda, y al salirse por ese borde la pieza se va
	call resta_de_a_la_columna		;8644
	ret nc			;8647   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp libera_la_altura		;8648
persigue_deprisa_la_fila:		; Igual pero cada dos cuadros y de cuatro en cuatro puntos, entre las filas 0x00 y 0x90
	bit 0,(ix+00ah)		;864b   ; Uno de cada dos cuadros
	ret nz			;864f   ; La fila de la nave
	ld a,(0c204h)		;8650   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC204: la fila de la nave
	sub (ix+003h)		;8653
	push af			;8656
	add a,008h		;8657
	cp 011h		;8659
	jp c,L_85FE		;865b
	pop af			;865e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp c,L_8671		;865f
	ld de,00400h		;8662   ; Cuatro puntos hacia abajo
	call suma_de_a_la_fila		;8665
	ld b,a			;8668
	ld a,090h		;8669   ; Con tope en la fila 0x90
	cp b			;866b
	ret nc			;866c
	ld (ix+003h),a		;866d
	ret			;8670
L_8671:
	ld de,0fc00h		;8671   ; O cuatro hacia arriba, con tope en la fila 0
	call suma_de_a_la_fila		;8674
	ld b,a			;8677
	ld a,000h		;8678
	cp b			;867a
	ret c			;867b
	ld (ix+003h),a		;867c
	ret			;867f
persigue_deprisa_la_columna:		; Cada dos cuadros se acerca a la columna de la nave de cuatro en cuatro, quedandose 0x40 por delante
	bit 0,(ix+00ah)		;8680   ; Uno de cada dos cuadros
	ret z			;8684
	ld a,(ix+005h)		;8685
	sub 040h		;8688   ; 0x40 por delante de la nave
	jp nc,L_868F		;868a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	neg		;868d
L_868F:
	ld c,a			;868f
	ld a,(0c206h)		;8690
	sub c			;8693
	push af			;8694
	add a,008h		;8695
	cp 011h		;8697   ; A menos de 0x11 ya esta en su columna
	jp c,L_85FE		;8699
	pop af			;869c
	jp c,L_86AE		;869d
	ld de,0fc00h		;86a0   ; Cuatro puntos a la derecha
	call resta_de_a_la_columna		;86a3
	cp 0f0h		;86a6
	ret c			;86a8
	ld (ix+005h),0f0h		;86a9
	ret			;86ad
L_86AE:
	ld de,00400h		;86ae   ; O cuatro a la izquierda, y al salirse se va
	call resta_de_a_la_columna		;86b1
	ret nc			;86b4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp libera_la_altura		;86b5
suma_de_a_la_fila:		; Suma DE a la palabra de 16 bits de (IX+2, IX+3): la fila de la pieza, con su parte decimal.
	ld a,(ix+002h)		;86b8   ; El byte bajo...
	add a,e			;86bb
	ld (ix+002h),a		;86bc
	ld a,(ix+003h)		;86bf   ; ...y el alto con el acarreo
	adc a,d			;86c2
	ld (ix+003h),a		;86c3
	ret			;86c6
corre_la_pieza_un_punto:		; Entra a 0x86CA con DE = 0x0100: un punto a la izquierda.
	ld de,00100h		;86c7
resta_de_a_la_columna:		; Resta DE a la palabra de 16 bits de (IX+4, IX+5): la columna de la pieza, con su parte decimal.
	ld a,(ix+004h)		;86ca   ; El byte bajo...
	sub e			;86cd
	ld (ix+004h),a		;86ce
	ld a,(ix+005h)		;86d1   ; ...y el alto con el acarreo
	sbc a,d			;86d4
	ld (ix+005h),a		;86d5
	ret			;86d8
la_pieza_dispara:		; Cada tantos cuadros -menos cuantos mas dificil- suelta tres disparos del tipo 0x0B, si caben en la pantalla
	ld a,(ix+007h)		;86d9
	dec a			;86dc   ; El byte 7 es el paso del disparo
	jr z,L_86F9		;86dd
	jp p,L_8706		;86df
	dec (ix+008h)		;86e2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret nz			;86e5
	ld a,(0c126h)		;86e6   ; Con diez objetos o mas en pantalla no dispara
	cp 00ah		;86e9
	jr nc,L_8711		;86eb
	ld (ix+00bh),00ah		;86ed   ; Diez cuadros de aviso
	ld (ix+006h),001h		;86f1
paso_siguiente_del_disparo:		; El byte 7 sube
	inc (ix+007h)		;86f5
	ret			;86f8
L_86F9:
	dec (ix+00bh)		;86f9   ; Los diez cuadros, y entonces dispara
	ret nz			;86fc
	ld (ix+00bh),00ah		;86fd
	call suelta_tres_disparos		;8701
	jr paso_siguiente_del_disparo		;8704
L_8706:
	dec (ix+00bh)		;8706   ; Y otros diez para volver al dibujo de siempre
	ret nz			;8709
	xor a			;870a
	ld (ix+006h),a		;870b
	ld (ix+007h),a		;870e
L_8711:
	ld a,(0c111h)		;8711   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0x22 menos dos veces la dificultad: los cuadros hasta la tanda siguiente
	add a,a			;8714
	sub 022h		;8715
	neg		;8717
	ld (ix+008h),a		;8719
	ret			;871c
suelta_tres_disparos:		; Tres del tipo 0x0B, uno detras de otro
	ld a,003h		;871d   ; Tres
	ld (0c15ah),a		;871f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_8722:
	call L_872C		;8722
	ld hl,0c15ah		;8725
	dec (hl)			;8728
	jr nz,L_8722		;8729
	ret			;872b
L_872C:
	ld a,(ix+003h)		;872c   ; Ocho a la derecha
	add a,008h		;872f
	ld e,a			;8731
	ld a,(ix+005h)		;8732   ; Y ocho por encima
	sub 008h		;8735
	ret c			;8737
	ld d,a			;8738
	ld c,000h		;8739
	ld a,00bh		;873b   ; Tipo 0x0B
	push ix		;873d
	call saca_un_objeto		;873f
	pop ix		;8742   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;8744
dibuja_una_pieza_sola:
	ld hl,0c780h		;8745
	jp dibuja_la_pieza		;8748
dibuja_las_ocho_piezas:		; Las ocho ranuras de 0xC780
	ld b,008h		;874b   ; Ocho ranuras
	ld hl,0c780h		;874d
L_8750:
	push bc			;8750
	push hl			;8751
	call dibuja_la_pieza		;8752
	pop hl			;8755
	ld de,00010h		;8756   ; Dieciseis bytes: la siguiente
	add hl,de			;8759   ; El bit 0 del byte 1
	pop bc			;875a   ; Con el primer byte a cero, no hay pieza
	djnz L_8750		;875b
	ret			;875d
dibuja_la_pieza:		; Cuatro por cuatro caracteres, con uno de los dos dibujos de 0x8776 y 0x8786 segun el byte 1
	ld a,(hl)			;875e
	or a			;875f
	ret z			;8760
	call posicion_de_la_ficha		;8761
	inc l			;8764   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;8765
	or a			;8766
	ld hl,08776h		;8767   ; El byte 1 elige entre los dos dibujos
	jr z,L_876F		;876a
	ld hl,08786h		;876c
L_876F:
	ex de,hl			;876f
	ld bc,00404h		;8770   ; Cuatro por cuatro caracteres
	jp copia_un_rectangulo		;8773

; ----------------------------------------------------------------------
; DATOS caracteres_86F1: Dieciseis caracteres que lee 0x86E2 del cartucho.
;   0x8776..0x8786  (16 bytes)
DATA_caracteres_86F1:
	defb 0a6h,0a7h,0a8h,0a9h	; 8776
	defb 0aah,0abh,0ach,0adh	; 877a
	defb 0b6h,0b7h,0b8h,0b9h	; 877e
	defb 0b2h,0b3h,0b4h,0b5h	; 8782

; ----------------------------------------------------------------------
; DATOS caracteres_8701: Dieciseis caracteres que lee 0x86E7 del cartucho.
;   0x8786..0x8796  (16 bytes)
DATA_caracteres_8701:
	defb 0aeh,0a7h,0a8h,0a9h	; 8786
	defb 0afh,0abh,0ach,0adh	; 878a
	defb 0bbh,0b7h,0b8h,0b9h	; 878e
	defb 0bah,0b3h,0b4h,0b5h	; 8792

; ======================================================================
; CODIGO 0x8796..0x87a9  (19 bytes)
; ======================================================================


posicion_de_la_ficha:		; Saca de la ficha la X y la Y
	inc l			;8796   ; Los bytes 3 y 5
	inc l			;8797
	inc l			;8798
	ld e,(hl)			;8799
	inc l			;879a
	inc l			;879b
	ld d,(hl)			;879c
	ret			;879d
despacha_el_paso_del_jefe_3:		; Cuatro pasos, contados en 0xC190
	ld a,(0c1c0h)		;879e   ; DISCO: cambia en despacha_el_paso_del_jefe_3; en el cartucho, `ld a,(0e1c0h) / and a / ret nz` | Con la pantalla parada, no
	and a			;87a1
	ret nz			;87a2
	ld a,(0c190h)		;87a3
	call despachador		;87a6

; ----------------------------------------------------------------------
; DATOS sin_rom_87A9: 8 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x87a9..0x87b1  (8 bytes)
DATA_sin_rom_87A9:
	defb 0b1h,087h,0d7h,087h,05eh,088h,06ah,088h	; 87a9  ....^.j.

; ======================================================================
; CODIGO 0x87b1..0x87cd  (28 bytes)
; ======================================================================


monta_este_jefe:		; 0x258 cuadros, los diez bytes de 0x87CD a la ranura y dos caracteres en la pantalla
	ld hl,00258h		;87b1   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `ld (0e153h),hl` -> `ld (0c153h),hl`; `ld hl,08748h` -> `ld hl,087cdh`; `ld de,0e780h` -> `ld de,0c780h` | 0x258 cuadros
	ld (0c153h),hl		;87b4
	ld hl,087cdh		;87b7   ; Los diez bytes de arranque
	ld de,0c780h		;87ba   ; Los diez bytes de arranque
	ld bc,0000ah		;87bd
	ldir		;87c0
	ld de,03e3fh		;87c2
	call escribe_dos_caracteres		;87c5
paso_siguiente_de_este_jefe:		; 0xC190 + 1
	ld hl,0c190h		;87c8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc (hl)			;87cb
	ret			;87cc

; ----------------------------------------------------------------------
; DATOS tabla_8748: Diez bytes que lee 0x8732 del cartucho.
;   0x87cd..0x87d7  (10 bytes)
DATA_tabla_8748:
	defb 005h,000h,000h,050h,000h,0b7h,000h,000h,000h,040h	; 87cd  ...P.....@

; ======================================================================
; CODIGO 0x87d7..0x8834  (93 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL JEFE QUE ESCUPE DISPAROS: OTRA VEZ EL REGISTRO R
; Este jefe suelta un disparo cada dos cuadros mientras le dura la cuenta,
; y la direccion NO se calcula: se saca de la tabla de 0x8834, dieciseis
; parejas de velocidad, con el indice puesto por cinco bits del registro R.
; Ademas, un bit del contador de cuadros le da la vuelta al signo, asi que
; el abanico sale a los dos lados.
; ----------------------------------------------------------------------
este_jefe_dispara:		; Cada dos cuadros suelta un disparo del tipo 0x10 con una de las dieciseis velocidades de 0x8834
	ld a,(0c789h)		;87d7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC789: hasta que no este montado, no dispara
	and a			;87da
	jr z,cobra_el_jefe		;87db
	ld hl,(0c153h)		;87dd   ; 0xC153: los cuadros que le quedan
	dec hl			;87e0
	ld (0c153h),hl		;87e1
	ld a,l			;87e4
	or h			;87e5
	jr z,se_acaba_la_cuenta		;87e6
	ld a,(0c003h)		;87e8
	ld c,a			;87eb
	rra			;87ec   ; Uno de cada dos cuadros
	ret c			;87ed
	ld a,r		;87ee   ; El registro R: una de las dieciseis parejas
	and 01eh		;87f0
	ld hl,08834h		;87f2
	call suma_a_a_hl		;87f5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;87f8
	inc hl			;87f9
	ld d,(hl)			;87fa
	ld hl,0a440h		;87fb
	bit 1,c		;87fe   ; Y un bit del contador le da la vuelta
	jr z,L_8807		;8800
	ld l,06fh		;8802
	call cambia_el_signo		;8804
L_8807:
	ex de,hl			;8807   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (0cc12h),hl		;8808   ; 0xCC12: la velocidad vertical
	ld hl,0f900h		;880b   ; Y 0xF900 en Y
	ld (0cc14h),hl		;880e
	ld a,010h		;8811   ; Tipo 0x10
	ld c,000h		;8813
	jp saca_un_objeto		;8815
cobra_el_jefe:		; Cien puntos y cambia los dos caracteres
	ld de,00100h		;8818   ; Cien puntos
	call suma_a_la_puntuacion		;881b
	ld de,05f60h		;881e
	jr L_8826		;8821
se_acaba_la_cuenta:		; Cambia los caracteres y deja 0x5A cuadros
	ld de,04041h		;8823
L_8826:
	call escribe_dos_caracteres		;8826
	ld a,05ah		;8829   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (0c153h),a		;882b   ; 0x5A cuadros
	xor a			;882e
	ld (0c1c1h),a		;882f
	jr $-106		;8832

; ----------------------------------------------------------------------
; DATOS velocidades_del_abanico: Dieciseis parejas de velocidad de 16 bits que
;   0x87F2 indexa con cinco bits del registro R: las direcciones con las que
;   este jefe escupe disparos.
;   0x8834..0x8854  (32 bytes)
DATA_velocidades_del_abanico:
	defw 00100h,00280h	; 8834
	defw 00200h,00500h	; 8838
	defw 00340h,00400h	; 883c
	defw 00380h,001a0h	; 8840
	defw 00580h,00240h	; 8844
	defw 00300h,00480h	; 8848
	defw 00600h,00180h	; 884c
	defw 00160h,001a0h	; 8850

; ======================================================================
; CODIGO 0x8854..0x887e  (42 bytes)
; ======================================================================


escribe_dos_caracteres:		; Deja D y E en dos casillas del mapa, una encima de la otra
	ld hl,0ce5bh		;8854   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Dos casillas del mapa, una encima de la otra
	ld (hl),d			;8857
	ld bc,00020h		;8858   ; 0x20: la fila de abajo
	add hl,bc			;885b
	ld (hl),e			;885c
	ret			;885d
espera_a_que_se_vaya:		; Al agotarse la cuenta, apaga 0xC1A0 y pasa al paso siguiente
	ld hl,0c153h		;885e   ; DISCO: cambia en espera_a_que_se_vaya; en el cartucho, `ld hl,0e153h / dec (hl) / ret nz` | 0xC153: los cuadros que faltan
	dec (hl)			;8861
	ret nz			;8862
	xor a			;8863
	ld (0c1a0h),a		;8864   ; 0xC1A0 a cero
	jp z,paso_siguiente_de_este_jefe		;8867
espera_al_banco_10:		; Llama al banco 3 y, cuando 0xC1A3 se pone, da el jefe por muerto
	call apaga_la_pantalla		;886a   ; El banco 3 monta el final
	ld a,(0c1a3h)		;886d   ; 0xC1A3: hasta que no se ponga, no
	and a			;8870
	ret z			;8871
	ld a,001h		;8872
	ld (0c150h),a		;8874
	ret			;8877
despacha_el_paso_del_jefe_4:		; Seis pasos, contados en 0xC190
	ld a,(0c190h)		;8878
	call despachador		;887b

; ----------------------------------------------------------------------
; DATOS sin_rom_887E: 12 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x887e..0x888a  (12 bytes)
DATA_sin_rom_887E:
	defb 08ah,088h,0b4h,088h,0d7h,088h,003h,089h,012h,089h,03dh,089h	; 887e  ..........=.

; ======================================================================
; CODIGO 0x888a..0x8897  (13 bytes)
; ======================================================================


monta_las_dos_piezas:		; Los 0x1D bytes de 0x8897 a 0xC780: las fichas de arranque de dos piezas seguidas
	ld de,0c780h		;888a   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `ld de,0e780h` -> `ld de,0c780h`; `ld hl,08812h` -> `ld hl,08897h`
	ld hl,08897h		;888d
	ld bc,0001dh		;8890
	ldir		;8893
	jr $+120		;8895

; ----------------------------------------------------------------------
; DATOS tabla_8812: Veintinueve bytes que lee 0x8808 del cartucho.
;   0x8897..0x88b4  (29 bytes)
DATA_tabla_8812:
	defb 007h,000h,000h,078h,000h,0f8h,000h,010h,010h,020h,000h,000h,000h,000h,000h,000h	; 8897  ...x..... ......
	defb 007h,001h,000h,020h,000h,0f8h,000h,010h,018h,020h,007h,007h,000h	; 88a7  ... ..... ...

; ======================================================================
; CODIGO 0x88b4..0x88d2  (30 bytes)
; ======================================================================


espera_a_la_distancia_178:		; Pasada la distancia 0x178, deja 0x1E0 cuadros y monta la ficha de 0x88D2 en 0xC9A0
	call corre_las_dos_piezas		;88b4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,(0c063h)		;88b7
	ld de,00178h		;88ba   ; La distancia 0x178
	rst 20h			;88bd
	ret c			;88be
	ld hl,001e0h		;88bf   ; 0x1E0 cuadros
	ld (0c153h),hl		;88c2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,088d2h		;88c5   ; Los cinco bytes de arranque
	ld de,0c9a0h		;88c8
	ld bc,00005h		;88cb
	ldir		;88ce
	jr $+61		;88d0

; ----------------------------------------------------------------------
; DATOS tabla_884D: Cinco bytes que lee 0x8840 del cartucho.
;   0x88d2..0x88d7  (5 bytes)
DATA_tabla_884D:
	defb 001h,038h,0f8h,020h,000h	; 88d2

; ======================================================================
; CODIGO 0x88d7..0x897d  (166 bytes)
; ======================================================================


espera_a_que_la_nave_suba:		; Sigue hasta que se acaba la cuenta, o hasta que la nave pasa de la Y 0xC8, y entonces suelta el limite
	call corre_las_dos_piezas		;88d7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,(0c153h)		;88da   ; 0xC153: los cuadros que quedan
	dec hl			;88dd
	ld (0c153h),hl		;88de
	ld a,l			;88e1
	or h			;88e2
	jr z,L_88F1		;88e3
	ld a,(0c206h)		;88e5   ; O que la nave pase de la columna 0xC8
	cp 0c8h		;88e8
	jr nc,L_88F1		;88ea
	ld a,(0c10ah)		;88ec   ; O que el submodo se ponga
	and a			;88ef
	ret z			;88f0
L_88F1:
	ld hl,0c9a0h		;88f1   ; 0xC9A0 pasa al paso 2
	ld a,(hl)			;88f4
	cp 002h		;88f5
	jr nc,L_88FB		;88f7
	ld (hl),002h		;88f9
L_88FB:
	ld hl,0019fh		;88fb   ; El desplazamiento llega hasta 0x19F
	ld (0c105h),hl		;88fe   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El desplazamiento hasta 0x19F
	jr paso_siguiente_del_jefe		;8901   ; Al paso siguiente
arranca_la_cuenta_larga:		; 0xCC1B a cero y otros 0x1E0 cuadros
	xor a			;8903
	ld (0cc1bh),a		;8904
	ld hl,001e0h		;8907
	ld (0c153h),hl		;890a
paso_siguiente_del_jefe:		; 0xC190 + 1
	ld hl,0c190h		;890d
	inc (hl)			;8910
	ret			;8911
suelta_lo_del_guion:		; En los pasos con columna nueva mira el guion de 0x897D y, al agotarse todo, apaga el aviso
	call corre_las_dos_piezas		;8912
	ld a,(0c100h)		;8915   ; Solo en los pasos con columna
	and a			;8918
	call nz,mira_el_guion_del_jefe		;8919
	ld a,(0c107h)		;891c   ; Y solo en los pasos con columna nueva
	and a			;891f
	ret z			;8920
	ld a,(0c126h)		;8921   ; 0xC126: si no queda ningun objeto vivo, se acaba ya
	and a			;8924   ; Sin objetos vivos, se acaba ya
	jr z,acaba_este_jefe		;8925
	ld hl,(0c153h)		;8927
	dec hl			;892a
	ld (0c153h),hl		;892b
	ld a,h			;892e
	or l			;892f
	ret nz			;8930
acaba_este_jefe:		; 0xC1A0 a cero y 0xC114 a uno
	ld a,03bh		;8931   ; 0xE1A0 a cero y 0xE114 a uno
	xor a			;8933
	ld (0c1a0h),a		;8934   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc a			;8937
	ld (0c114h),a		;8938
	jr paso_siguiente_del_jefe		;893b
espera_al_banco_3:		; Cuando 0xC1A3 se pone, borra los 0x180 bytes de objetos y da el jefe por muerto
	call apaga_la_pantalla		;893d   ; El banco 3 monta el final
	ld a,(0c1a3h)		;8940
	and a			;8943
	ret z			;8944
	ld hl,0c300h		;8945   ; Los 0x180 bytes de objetos, a cero
	ld de,0c301h		;8948
	ld bc,0017fh		;894b
	ld (hl),000h		;894e
	ldir		;8950
	ld a,001h		;8952   ; 0xC150 a uno: el jefe se acabo
	ld (0c150h),a		;8954   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;8957
mira_el_guion_del_jefe:		; Recorre la tabla de tres en tres buscando la distancia exacta; cuando cuadra, suelta un objeto del tipo 0x11
	ld hl,0897dh		;8958
	ld a,(0c063h)		;895b   ; La distancia recorrida
L_895E:
	cp (hl)			;895e
	call z,L_8968		;895f
	ret c			;8962
	inc hl			;8963   ; Tres bytes por renglon
	inc hl			;8964
	inc hl			;8965
	jr L_895E		;8966
L_8968:
	push af			;8968
	push hl			;8969
	inc hl			;896a
	ld e,(hl)			;896b   ; La X y el dibujo
	inc hl			;896c
	ld a,(hl)			;896d
	ld (0cc1bh),a		;896e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld d,0f8h		;8971   ; Sale por la Y 0xF8
	ld c,000h		;8973
	ld a,011h		;8975   ; Tipo 0x11
	call saca_un_objeto		;8977
	pop hl			;897a
	pop af			;897b
	ret			;897c

; ----------------------------------------------------------------------
; DATOS tabla_88F8: Diecinueve bytes que lee 0x88D3 del cartucho, en grupos de
;   tres y con 0xFF al final.
;   0x897d..0x8990  (19 bytes)
DATA_tabla_88F8:
	defb 08ah,010h,033h	; 897d
	defb 08bh,090h,034h	; 8980
	defb 08fh,010h,033h	; 8983
	defb 08fh,090h,034h	; 8986
	defb 093h,090h,036h	; 8989
	defb 095h,010h,035h	; 898c
	defb 0ffh	; 898f

; ======================================================================
; CODIGO 0x8990..0x89d8  (72 bytes)
; ======================================================================


corre_la_pieza_de_e9a0:		; La sube ocho puntos por paso de scroll y, en el paso 2, le va cambiando el dibujo cada 0x20 cuadros
	ld a,(0c9a0h)		;8990   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,a			;8993
	and a			;8994
	ret z			;8995
	ld hl,0c9a2h		;8996
	ld a,(0c100h)		;8999   ; Solo en los pasos con columna
	and a			;899c
	jr z,L_89A5		;899d
	ld a,(hl)			;899f
	sub 008h		;89a0   ; Ocho puntos mas arriba
	ld (hl),a			;89a2
	jr c,acaba_la_pieza_de_e9a0		;89a3
L_89A5:
	ld a,c			;89a5
	cp 002h		;89a6   ; Solo el paso 2 anima
	ret nz			;89a8
	inc hl			;89a9
	dec (hl)			;89aa
	ret nz			;89ab
	ld (hl),020h		;89ac   ; 0x20 cuadros por dibujo
	inc l			;89ae
	inc (hl)			;89af
	ld a,(hl)			;89b0
	cp 006h		;89b1   ; Seis dibujos y se acaba
	ret c			;89b3
acaba_la_pieza_de_e9a0:		; 0xC9A0 al paso 3
	ld a,003h		;89b4
	ld (0c9a0h),a		;89b6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;89b9
dibuja_la_pieza_de_e9a0:		; En el paso 2, un rectangulo de cuatro por seis caracteres, sacado de la tabla de 0x89D8 con el dibujo
	ld a,(0c9a0h)		;89ba
	cp 002h		;89bd   ; Solo en el paso 2
	ret nz			;89bf
	ld hl,(0c9a1h)		;89c0
	ld a,(0c9a4h)		;89c3
	add a,a			;89c6   ; Por veinticuatro: cuatro por seis caracteres
	add a,a			;89c7
	add a,a			;89c8
	ld c,a			;89c9
	add a,a			;89ca
	add a,c			;89cb
	ld bc,00406h		;89cc   ; Cuatro de ancho por seis de alto
	ld de,089d8h		;89cf
	call suma_a_a_de		;89d2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp copia_un_rectangulo		;89d5

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_pieza: Seis dibujos de cuatro por seis caracteres, uno
;   por paso de la animacion. Los lee 0x89CF con (0xE9A4).
;   0x89d8..0x8a68  (144 bytes)
DATA_dibujos_de_la_pieza:
	defb 05dh,05dh,05dh,05dh	; 89d8
	defb 000h,000h,000h,000h	; 89dc
	defb 000h,000h,000h,000h	; 89e0
	defb 000h,000h,000h,000h	; 89e4
	defb 000h,000h,000h,000h	; 89e8
	defb 05bh,05bh,05bh,05bh	; 89ec
	defb 05ch,05ch,05ch,05ch	; 89f0
	defb 000h,000h,000h,000h	; 89f4
	defb 000h,000h,000h,000h	; 89f8
	defb 000h,000h,000h,000h	; 89fc
	defb 000h,000h,000h,000h	; 8a00
	defb 05ah,05ah,05ah,05ah	; 8a04
	defb 05ch,05ch,05ch,05ch	; 8a08
	defb 05dh,05dh,05dh,05dh	; 8a0c
	defb 000h,000h,000h,000h	; 8a10
	defb 000h,000h,000h,000h	; 8a14
	defb 05bh,05bh,05bh,05bh	; 8a18
	defb 05ah,05ah,05ah,05ah	; 8a1c
	defb 05ch,05ch,05ch,05ch	; 8a20
	defb 05ch,05ch,05ch,05ch	; 8a24
	defb 000h,000h,000h,000h	; 8a28
	defb 000h,000h,000h,000h	; 8a2c
	defb 05ch,05ch,05ch,05ch	; 8a30
	defb 05ch,05ch,05ch,05ch	; 8a34
	defb 05ch,05ch,05ch,05ch	; 8a38
	defb 05ch,05ch,05ch,05ch	; 8a3c
	defb 05dh,05dh,05dh,05dh	; 8a40
	defb 05bh,05bh,05bh,05bh	; 8a44
	defb 05ah,05ah,05ah,05ah	; 8a48
	defb 05ah,05ah,05ah,05ah	; 8a4c
	defb 05ch,05ch,05ch,05ch	; 8a50
	defb 05ch,05ch,05ch,05ch	; 8a54
	defb 05ch,05ch,05ch,05ch	; 8a58
	defb 05ah,05ah,05ah,05ah	; 8a5c
	defb 05ah,05ah,05ah,05ah	; 8a60
	defb 05ah,05ah,05ah,05ah	; 8a64

; ======================================================================
; CODIGO 0x8a68..0x8b18  (176 bytes)
; ======================================================================


borra_las_dos_piezas:		; Borra de la pantalla las dos ranuras de 0xC780 y 0xC790
	xor a			;8a68
	ld (0cc00h),a		;8a69   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC00 a cero: se borra
	ld ix,0c780h		;8a6c
	call L_8A77		;8a70
	ld ix,0c790h		;8a73
L_8A77:
	ld a,(ix+000h)		;8a77
	and a			;8a7a
	ret z			;8a7b
	ld a,(ix+00ch)		;8a7c   ; El byte 12 puesto: la pieza esta reventada
	and a			;8a7f
	jr z,pinta_o_borra_la_pieza		;8a80
revienta_esta_pieza_2:		; Borra la pieza y monta la explosion a un lado o a otro segun el bit 0 del byte 1
	ld (ix+000h),000h		;8a82
	dec a			;8a86
	ret nz			;8a87
	call pinta_o_borra_la_pieza		;8a88
	ld (ix+000h),000h		;8a8b
	bit 0,(ix+001h)		;8a8f   ; El bit 0 del byte 1: a la izquierda o a la derecha
	ld a,0f0h		;8a93
	jr z,L_8A99		;8a95
	ld a,010h		;8a97
L_8A99:
	add a,(ix+003h)		;8a99
	ld e,a			;8a9c
	ld a,(ix+005h)		;8a9d
	add a,010h		;8aa0   ; Y 0x10 mas abajo
	ld d,a			;8aa2   ; Y el banco 1 la monta
	jp monta_la_explosion_del_fondo		;8aa3   ; Diez mas abajo
pinta_las_dos_piezas:		; 0xCC00 a uno y a pintar las dos ranuras
	ld a,001h		;8aa6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (0cc00h),a		;8aa8
	ld ix,0c780h		;8aab
	call L_8AB6		;8aaf
	ld ix,0c790h		;8ab2
L_8AB6:
	ld a,(ix+000h)		;8ab6
	and a			;8ab9
	ret z			;8aba
pinta_o_borra_la_pieza:		; La tabla de 0x8BD1 da el desplazamiento y el tamano del rectangulo; 0xCC00 decide si se pinta o se borra
	ld a,(ix+00ah)		;8abb
	ld hl,08bd1h		;8abe   ; La tabla de 0x8BD1, indexada por el dibujo
	call dame_palabra		;8ac1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;8ac4
	ld a,(hl)			;8ac5   ; El desplazamiento en X...
	add a,(ix+003h)		;8ac6
	ld e,a			;8ac9
	inc hl			;8aca
	ld a,(hl)			;8acb   ; ...y en Y
	add a,(ix+005h)		;8acc
	ret c			;8acf
	ld d,a			;8ad0
	inc hl			;8ad1
	ld c,(hl)			;8ad2   ; Y el ancho y el alto
	inc hl			;8ad3
	ld b,(hl)			;8ad4
	inc hl			;8ad5
	ex de,hl			;8ad6
	ld a,(0cc00h)		;8ad7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC00 decide: borrar o pintar
	and a			;8ada   ; La posicion de la pieza
	jp z,borra_un_rectangulo		;8adb   ; La posicion de la pieza
	jp copia_un_rectangulo		;8ade
corre_las_dos_piezas:		; Un paso para cada una de las dos ranuras
	ld ix,0c780h		;8ae1
	call paso_de_esta_pieza		;8ae5
	ld ix,0c790h		;8ae8
paso_de_esta_pieza:		; Se mueve, dispara, y cada 0x10 cuadros cambia de dibujo con la tabla de 0x8B18
	ld a,(ix+000h)		;8aec
	and a			;8aef
	ret z			;8af0
	call sube_la_pieza		;8af1
	call hacia_donde_mira		;8af4
	call gira_la_pieza		;8af7
	dec (ix+008h)		;8afa   ; 0x10 cuadros por dibujo
	ret nz			;8afd
	ld (ix+008h),010h		;8afe
	ld a,(ix+00ah)		;8b02
	ld hl,08b18h		;8b05   ; La tabla de 0x8B18: donde cae cada dibujo
	call dame_palabra		;8b08   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La tabla de 0x8B18
	ld a,(ix+003h)		;8b0b
	add a,e			;8b0e
	ld e,a			;8b0f
	ld a,(ix+005h)		;8b10
	add a,d			;8b13
	ld d,a			;8b14
	jp dispara_el_enemigo		;8b15

; ----------------------------------------------------------------------
; DATOS salida_del_disparo: Catorce parejas (dx, dy) con signo, una por
;   dibujo: por donde le sale el disparo a la pieza segun hacia donde este
;   mirando. Las leen 0x8B05 de este banco y 0x7B4F del banco 1.
;   0x8b18..0x8b34  (28 bytes)
DATA_salida_del_disparo:
	defb 0fch,0feh	; 8b18
	defb 0f4h,0feh	; 8b1a
	defb 0f4h,0feh	; 8b1c
	defb 0e8h,004h	; 8b1e
	defb 0e0h,008h	; 8b20
	defb 0d0h,01ah	; 8b22
	defb 0d0h,020h	; 8b24
	defb 0f8h,0feh	; 8b26
	defb 000h,0feh	; 8b28
	defb 000h,0feh	; 8b2a
	defb 008h,004h	; 8b2c
	defb 012h,00ah	; 8b2e
	defb 020h,01ah	; 8b30
	defb 022h,022h	; 8b32

; ======================================================================
; CODIGO 0x8b34..0x8bb1  (125 bytes)
; ======================================================================


gira_la_pieza:		; Cada seis cuadros da un paso hacia el dibujo que quiere alcanzar, uno arriba o uno abajo
	dec (ix+007h)		;8b34
	ret nz			;8b37
	ld (ix+007h),006h		;8b38   ; Seis cuadros por paso
	ld a,(ix+00ah)		;8b3c   ; El byte 10 es el dibujo de ahora y el 11 el que persigue
	cp (ix+00bh)		;8b3f
	ret z			;8b42
	ld c,001h		;8b43   ; Un paso hacia el
	jr c,L_8B49		;8b45
	ld c,0ffh		;8b47
L_8B49:
	add a,c			;8b49
	ld (ix+00ah),a		;8b4a
	ret			;8b4d
sube_la_pieza:		; En los pasos con columna nueva sube ocho puntos; al llegar a cero se da por reventada
	ld a,(0c100h)		;8b4e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo en los pasos con columna
	and a			;8b51
	ret z			;8b52
	ld a,(ix+005h)		;8b53
	sub 008h		;8b56   ; Ocho puntos mas arriba
	ld (ix+005h),a		;8b58
	ret nz			;8b5b
	ld (ix+00ch),002h		;8b5c   ; Al llegar a cero, el byte 12 a dos
	ret			;8b60
hacia_donde_mira:		; Mide el angulo hasta la nave y de ahi saca el dibujo al que tiene que girar, mas un temblor del registro R
	ld e,(ix+003h)		;8b61
	ld a,(ix+005h)		;8b64   ; 0x38 por debajo de la pieza
	add a,038h		;8b67
	ld d,a			;8b69
	call mide_la_distancia_a_la_nave		;8b6a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El banco 1 mide el angulo
	ld a,(0cc18h)		;8b6d
	bit 0,(ix+001h)		;8b70   ; El bit 0 del byte 1: una de las dos tablas
	jr z,hacia_donde_mira_la_otra		;8b74
	ld c,008h		;8b76
	sub 040h		;8b78   ; Fuera del cuarto de vuelta que alcanza, se queda como esta
	jr c,L_8B8B		;8b7a
	cp 040h		;8b7c
	jr nc,L_8B8B		;8b7e
	ld hl,08bc1h		;8b80   ; La tabla de 0x8BC1
	rra			;8b83   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	rra			;8b84
	and 00fh		;8b85
	call suma_a_a_hl		;8b87
	ld c,(hl)			;8b8a
L_8B8B:
	ld a,r		;8b8b   ; El registro R: menos uno, cero o uno de temblor
	and 003h		;8b8d   ; Cuatro bits del angulo
	dec a			;8b8f
	cp 002h		;8b90
	jr nz,L_8B95		;8b92
	xor a			;8b94
L_8B95:
	add a,c			;8b95
	ld (ix+00bh),a		;8b96
	ret			;8b99
hacia_donde_mira_la_otra:		; Lo mismo con la tabla de 0x8BB1 y el otro cuadrante
	ld c,001h		;8b9a   ; El otro cuadrante
	sub 080h		;8b9c   ; Medio giro
	jr c,L_8B8B		;8b9e
	cp 040h		;8ba0
	jr nc,L_8B8B		;8ba2
	ld hl,08bb1h		;8ba4   ; La tabla de 0x8BB1
	rra			;8ba7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	rra			;8ba8
	and 00fh		;8ba9
	call suma_a_a_hl		;8bab
	ld c,(hl)			;8bae
	jr L_8B8B		;8baf

; ----------------------------------------------------------------------
; DATOS tabla_8B2C: Dieciseis bytes que lee 0x8BA4.
;   0x8bb1..0x8bc1  (16 bytes)
DATA_tabla_8B2C:
	defb 001h,002h,003h,004h,004h,004h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 8bb1  ................

; ----------------------------------------------------------------------
; DATOS tabla_8B3C: Dieciseis bytes que lee 0x8B80.
;   0x8bc1..0x8bd1  (16 bytes)
DATA_tabla_8B3C:
	defb 00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00bh,00ch,00ah,00ah,009h,008h	; 8bc1  ................

; ----------------------------------------------------------------------
; DATOS tabla_8B4C: Lo que lee 0x8ABE con `ld hl,0x8B4C del cartucho`, seguido
;   hasta el codigo de al lado. (con sus punteros recolocados)
;   0x8bd1..0x8d69  (408 bytes)
DATA_tabla_8B4C:
	defb 0edh,08bh,006h,08ch,01fh,08ch,038h,08ch,051h,08ch,06dh,08ch,08fh,08ch,0abh,08ch	; 8bd1  ......8.Q.m.....
	defb 0c4h,08ch,0ddh,08ch,0f6h,08ch,00fh,08dh,02bh,08dh,04dh,08dh,0f8h,000h,003h,007h	; 8be1  ........+.M.....
	defb 000h,000h,000h,000h,070h,070h,000h,06eh,068h,06eh,064h,06fh,06fh,064h,06dh,067h	; 8bf1  ....pp.nhndoodmg
	defb 06dh,000h,000h,000h,000h,0f8h,000h,003h,007h,06eh,070h,000h,000h,000h,000h,000h	; 8c01  m........np.....
	defb 06dh,06fh,06eh,068h,068h,06eh,064h,000h,000h,06dh,067h,067h,06dh,000h,0f8h,000h	; 8c11  monhhnd..mggm...
	defb 003h,007h,06eh,06eh,068h,070h,000h,000h,000h,06dh,06dh,067h,06fh,06eh,068h,064h	; 8c21  ..nnhp...mmgonhd
	defb 000h,000h,000h,000h,06dh,067h,000h,0f0h,000h,003h,007h,065h,066h,000h,000h,000h	; 8c31  ....mg.....ef...
	defb 000h,000h,000h,064h,068h,000h,000h,000h,000h,000h,000h,067h,064h,064h,064h,064h	; 8c41  ...dh......gdddd
	defb 0e8h,008h,004h,006h,069h,06ah,000h,000h,000h,000h,065h,066h,000h,000h,000h,000h	; 8c51  ....ij....ef....
	defb 000h,064h,068h,070h,000h,000h,000h,000h,067h,06fh,064h,064h,0d8h,010h,006h,005h	; 8c61  .dhp....godd....
	defb 000h,069h,06ah,000h,000h,06bh,06ch,000h,000h,000h,06bh,06ch,000h,000h,000h,000h	; 8c71  .ij..kl...kl....
	defb 06eh,000h,000h,000h,000h,06dh,064h,068h,000h,000h,000h,000h,067h,064h,0d8h,018h	; 8c81  n....mdh....gd..
	defb 006h,004h,000h,069h,06ah,000h,06bh,06ch,000h,000h,069h,06ah,000h,000h,065h,066h	; 8c91  ...ij.kl..ij..ef
	defb 000h,000h,000h,064h,070h,000h,000h,000h,06fh,064h,0f8h,000h,003h,007h,030h,028h	; 8ca1  ...dp...od....0(
	defb 030h,000h,000h,000h,000h,02fh,027h,02fh,024h,02eh,02eh,024h,000h,000h,000h,000h	; 8cb1  0..../'/$..$....
	defb 02dh,02dh,000h,0f8h,000h,003h,007h,000h,000h,030h,028h,028h,030h,000h,030h,02eh	; 8cc1  --.......0((0.0.
	defb 02fh,027h,027h,02fh,024h,02fh,02dh,000h,000h,000h,000h,000h,0f8h,000h,003h,007h	; 8cd1  /''/$/-.........
	defb 000h,000h,000h,000h,030h,028h,000h,030h,030h,028h,02eh,02fh,027h,024h,02fh,02fh	; 8ce1  ....0(.00(./'$//
	defb 027h,02dh,000h,000h,000h,000h,000h,003h,007h,000h,000h,028h,024h,024h,024h,024h	; 8cf1  '-.........($$$$
	defb 000h,024h,027h,000h,000h,000h,000h,025h,026h,000h,000h,000h,000h,000h,000h,008h	; 8d01  .$'....%&.......
	defb 004h,006h,000h,000h,028h,02eh,024h,024h,000h,024h,027h,02dh,000h,000h,025h,026h	; 8d11  ....(.$$.$'-..%&
	defb 000h,000h,000h,000h,029h,02ah,000h,000h,000h,000h,000h,010h,006h,005h,000h,000h	; 8d21  ....)*..........
	defb 000h,028h,024h,000h,030h,024h,027h,000h,000h,02fh,000h,000h,000h,02bh,02ch,000h	; 8d31  .($.0$'../...+,.
	defb 000h,000h,06bh,06ch,000h,000h,000h,000h,069h,06ah,000h,000h,000h,018h,006h,004h	; 8d41  ..kl....ij......
	defb 000h,000h,02eh,024h,000h,024h,02dh,000h,025h,026h,000h,000h,029h,02ah,000h,000h	; 8d51  ...$.$-.%&..)*..
	defb 06bh,06ch,000h,000h,000h,069h,06ah,000h	; 8d61  kl...ij.

; ======================================================================
; CODIGO 0x8d69..0x8db4  (75 bytes)
; ======================================================================


corre_y_dibuja_el_jefe_3:		; Un paso de este jefe y su dibujo
	call paso_del_jefe_3		;8d69   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp corre_las_ocho_piezas_3		;8d6c
paso_del_jefe_3:		; En el paso 0 calcula lo que dura y cada cuantos cuadros suelta pieza, y luego las va soltando
	ld a,(0c190h)		;8d6f
	dec a			;8d72
	jr z,suelta_una_pieza_3		;8d73
	jp p,mira_si_se_acabo_el_jefe_3		;8d75
	ld hl,00258h		;8d78   ; 0x258 cuadros
	ld (0c153h),hl		;8d7b
	ld a,(0c111h)		;8d7e   ; 0x48 menos dos veces la dificultad: los cuadros entre pieza y pieza
	add a,a			;8d81   ; 0x48 menos dos veces la dificultad
	sub 048h		;8d82
	neg		;8d84
	ld hl,0c156h		;8d86
	ld (hl),a			;8d89
	inc l			;8d8a
	ld (hl),a			;8d8b
	jp paso_siguiente_del_nucleo		;8d8c
suelta_una_pieza_3:		; Cada tantos cuadros busca hueco entre las ocho ranuras y copia ahi los diez bytes de 0x8DB4
	ld hl,(0c153h)		;8d8f   ; 0xC153: los cuadros que le quedan al jefe
	dec hl			;8d92
	ld a,h			;8d93
	or l			;8d94
	jp z,paso_siguiente_del_nucleo		;8d95
	ld (0c153h),hl		;8d98
	ld hl,0c156h		;8d9b   ; 0xC156: los cuadros hasta la pieza siguiente
	dec (hl)			;8d9e
	ret nz			;8d9f
	inc l			;8da0
	ld a,(hl)			;8da1
	dec l			;8da2
	ld (hl),a			;8da3
	ld b,008h		;8da4   ; Ocho ranuras
	call hay_alguna_libre		;8da6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret nz			;8da9
	ld de,08db4h		;8daa   ; Los diez bytes de arranque
	ex de,hl			;8dad
	ld bc,0000ah		;8dae
	ldir		;8db1
	ret			;8db3

; ----------------------------------------------------------------------
; DATOS ficha_de_la_pieza_3: Los diez bytes de arranque de una pieza de este
;   jefe, que 0x8D25 del cartucho copia tal cual a la ranura libre.
;   0x8db4..0x8dbe  (10 bytes)
DATA_ficha_de_la_pieza_3:
	defb 006h,000h,000h,018h,000h,0f8h,000h,000h,000h,028h	; 8db4  .........(

; ======================================================================
; CODIGO 0x8dbe..0x8de9  (43 bytes)
; ======================================================================


mira_si_se_acabo_el_jefe_3:		; Cuando no queda ninguna pieza ni ninguna explosion, el jefe se da por muerto
	ld b,008h		;8dbe   ; Ocho ranuras de pieza
	call hay_alguna_viva		;8dc0
	ret nz			;8dc3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call hay_alguna_explosion		;8dc4
	ret nz			;8dc7
	jp marca_que_el_jefe_murio		;8dc8
corre_las_ocho_piezas_3:		; Las ocho ranuras de 0xC780, cada una por su paso
	ld ix,0c780h		;8dcb
	ld b,008h		;8dcf   ; Ocho ranuras
L_8DD1:
	push bc			;8dd1
	call paso_de_la_pieza_3		;8dd2
	ld de,00010h		;8dd5   ; Dieciseis bytes: la siguiente
	add ix,de		;8dd8   ; Dieciseis bytes: la siguiente
	pop bc			;8dda   ; Dieciseis bytes
	djnz L_8DD1		;8ddb
	ret			;8ddd
paso_de_la_pieza_3:		; Doce salidas, una por paso, en la tabla de 0x8D64 del cartucho
	ld a,(ix+000h)		;8dde
	or a			;8de1
	ret z			;8de2
	ld a,(ix+001h)		;8de3
	call despachador		;8de6

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_8D61: Doce palabras pegadas detras del `call
;   0x4010` de 0x8DE6.
;   0x8de9..0x8e01  (24 bytes)
DATA_tabla_del_despachador_8D61:
	defb 001h,08eh,00ch,08eh,018h,08eh,023h,08eh,02fh,08eh,03ah,08eh,046h,08eh,051h,08eh	; 8de9  ......#./.:.F.Q.	DISCO: datos distintos del cartucho (datos tabla_del_despachador_8D61) (desde 0x8DE9, 2 bytes)
	defb 05eh,08eh,06ah,08eh,075h,08eh,099h,08eh	; 8df9  ^.j.u...

; ======================================================================
; CODIGO 0x8e01..0x8ee4  (227 bytes)
; ======================================================================


paso_0_dos_a_la_izquierda:		; Dos a la izquierda hasta la X 0xE6
	ld de,000feh		;8e01   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_los_campos_3_y_5		;8e04
	cp 0e6h		;8e07
	ret nz			;8e09
	jr paso_siguiente_del_recorrido		;8e0a
paso_1_en_diagonal:		; Dos a la izquierda y dos abajo hasta la Y 0x30
	ld de,002feh		;8e0c   ; Dos a la izquierda y dos abajo
	call suma_a_los_campos_3_y_5		;8e0f   ; Dos a la izquierda y dos abajo
	ld a,d			;8e12   ; La Y 0x30
	cp 030h		;8e13
	ret nz			;8e15
	jr paso_siguiente_del_recorrido		;8e16
paso_2_dos_a_la_izquierda:		; Hasta la X 0x98
	ld de,000feh		;8e18
	call suma_a_los_campos_3_y_5		;8e1b
	cp 098h		;8e1e
	ret nz			;8e20
	jr paso_siguiente_del_recorrido		;8e21
paso_3_en_diagonal_arriba:		; Dos a la izquierda y dos arriba hasta la Y 0x18
	ld de,0fefeh		;8e23   ; Dos a la izquierda y dos arriba
	call suma_a_los_campos_3_y_5		;8e26   ; Dos a la izquierda y dos arriba
	ld a,d			;8e29   ; La Y 0x18
	cp 018h		;8e2a
	ret nz			;8e2c
	jr paso_siguiente_del_recorrido		;8e2d
paso_4_dos_a_la_izquierda:		; Hasta la X 0x66
	ld de,000feh		;8e2f
	call suma_a_los_campos_3_y_5		;8e32
	cp 066h		;8e35
	ret nz			;8e37
	jr paso_siguiente_del_recorrido		;8e38
paso_5_en_diagonal:		; Hasta la Y 0x30
	ld de,002feh		;8e3a   ; Dos a la izquierda y dos abajo
	call suma_a_los_campos_3_y_5		;8e3d   ; Dos a la izquierda y dos abajo
	ld a,d			;8e40   ; La Y 0x30
	cp 030h		;8e41
	ret nz			;8e43
	jr paso_siguiente_del_recorrido		;8e44
paso_6_dos_a_la_izquierda:		; Hasta la X 0x18
	ld de,000feh		;8e46
	call suma_a_los_campos_3_y_5		;8e49
	cp 018h		;8e4c
	ret nz			;8e4e
	jr paso_siguiente_del_recorrido		;8e4f
paso_7_en_diagonal_arriba:		; Hasta la X 0x08
	ld de,0fefeh		;8e51
	call suma_a_los_campos_3_y_5		;8e54
	cp 008h		;8e57
	ret nz			;8e59
paso_siguiente_del_recorrido:		; El byte 1 sube
	inc (ix+001h)		;8e5a
	ret			;8e5d
paso_8_dos_abajo:		; Hasta la Y 0x78
	ld de,00200h		;8e5e   ; Dos abajo
	call suma_a_los_campos_3_y_5		;8e61   ; Dos abajo
	ld a,d			;8e64   ; La Y 0x78
	cp 078h		;8e65
	ret nz			;8e67
	jr paso_siguiente_del_recorrido		;8e68
paso_9_dos_a_la_derecha:		; Hasta la X 0xE0
	ld de,00002h		;8e6a
	call suma_a_los_campos_3_y_5		;8e6d
	cp 0e0h		;8e70
	ret nz			;8e72
	jr paso_siguiente_del_recorrido		;8e73
paso_10_hacia_la_nave:		; Se acerca a la fila de la nave; a menos de 0x11 o fuera del tramo 0x30-0x88, pasa al siguiente
	ld a,(0c204h)		;8e75   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC204: la fila de la nave
	sub (ix+003h)		;8e78
	push af			;8e7b
	add a,008h		;8e7c
	cp 011h		;8e7e   ; A menos de 0x11 ya esta encima
	jr c,L_8E96		;8e80
	pop af			;8e82
	ld de,0fe00h		;8e83   ; Dos a la izquierda...
	jr c,L_8E8B		;8e86
	ld de,00200h		;8e88   ; ...o dos a la derecha
L_8E8B:
	call suma_a_los_campos_3_y_5		;8e8b   ; Dos a un lado o al otro
	ld a,d			;8e8e
	sub 030h		;8e8f
	cp 058h		;8e91
	ret c			;8e93
	jr paso_siguiente_del_recorrido		;8e94
L_8E96:
	pop af			;8e96
	jr paso_siguiente_del_recorrido		;8e97
paso_11_se_va:		; Dos a la izquierda hasta pasar la X 0xF0, y la ranura se libera
	ld de,000feh		;8e99   ; Dos a la izquierda
	call suma_a_los_campos_3_y_5		;8e9c
	cp 0f0h		;8e9f
	ret c			;8ea1
	ld (ix+000h),000h		;8ea2
	ret			;8ea6
suma_a_los_campos_3_y_5:		; Suma D al byte (IX+3) y E al (IX+5), y devuelve en D lo que quedo en el primero.
	push ix		;8ea7   ; Los bytes 3 y 5: la X y la Y
	pop hl			;8ea9   ; Tres bytes mas alla: la X
	inc l			;8eaa   ; Se le suma D
	inc l			;8eab
	inc l			;8eac
	ld a,(hl)			;8ead
	add a,d			;8eae
	ld (hl),a			;8eaf
	ld d,a			;8eb0
	inc l			;8eb1
	inc l			;8eb2
	ld a,(hl)			;8eb3
	add a,e			;8eb4
	ld (hl),a			;8eb5
	ret			;8eb6
recorre_los_ocho:		; Las ocho fichas de dieciseis bytes desde 0xC780
	ld hl,0c780h		;8eb7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,008h		;8eba   ; Ocho fichas
L_8EBC:
	push bc			;8ebc
	push hl			;8ebd
	call dibuja_la_pieza_parpadeando		;8ebe
	pop hl			;8ec1
	ld de,00010h		;8ec2   ; Dieciseis bytes: la siguiente
	add hl,de			;8ec5   ; 0x10: la fila de abajo
	pop bc			;8ec6
	djnz L_8EBC		;8ec7
	ret			;8ec9
dibuja_la_pieza_parpadeando:		; Cuatro por tres caracteres, alternando cada cuatro cuadros entre los dos dibujos
	ld a,(hl)			;8eca
	or a			;8ecb
	ret z			;8ecc
	call posicion_de_la_ficha		;8ecd
	ld a,(0c003h)		;8ed0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Un bit del contador: los dos dibujos se alternan
	and 004h		;8ed3
	ld hl,08ee4h		;8ed5
	jr z,L_8EDD		;8ed8
	ld hl,08ef0h		;8eda
L_8EDD:
	ex de,hl			;8edd
	ld bc,00403h		;8ede   ; Cuatro de ancho por tres de alto
	jp copia_un_rectangulo		;8ee1

; ----------------------------------------------------------------------
; DATOS caracteres_8E5F: Doce bytes que lee 0x8E50 del cartucho.
;   0x8ee4..0x8ef0  (12 bytes)
DATA_caracteres_8E5F:
	defb 000h,0bah,0bbh,000h	; 8ee4
	defb 0bch,0bdh,0beh,0bfh	; 8ee8
	defb 000h,0c0h,0c1h,000h	; 8eec

; ----------------------------------------------------------------------
; DATOS caracteres_8E6B: Doce bytes que lee 0x8E55 del cartucho.
;   0x8ef0..0x8efc  (12 bytes)
DATA_caracteres_8E6B:
	defb 000h,0bah,0bbh,000h	; 8ef0
	defb 0c2h,0c3h,0c4h,0c5h	; 8ef4
	defb 000h,0c0h,0c1h,000h	; 8ef8

; ======================================================================
; CODIGO 0x8efc..0x8f3f  (67 bytes)
; ======================================================================


monta_las_cinco_piezas:		; Enciende 0xC1B0 y monta las cinco ranuras de 0xCB00 con las posiciones de 0x8F3F; el ritmo sale de la dificultad
	ld hl,0c1b0h		;8efc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),001h		;8eff
	inc l			;8f01
	inc l			;8f02
	ld (hl),0f8h		;8f03   ; 0xF8 en 0xC1B2
	ld a,(0c111h)		;8f05   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0x5C menos cuatro veces la dificultad: los cuadros entre pasos
	add a,a			;8f08   ; La tabla de 0x8B18
	add a,a			;8f09   ; La tabla de 0x8B18
	sub 05ch		;8f0a
	neg		;8f0c
	inc l			;8f0e
	inc l			;8f0f
	ld (hl),a			;8f10
	inc l			;8f11
	ld (hl),a			;8f12
	ld hl,08f3fh		;8f13
	ld de,0cb00h		;8f16   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	exx			;8f19
	ld b,005h		;8f1a   ; Cinco piezas
L_8F1C:
	exx			;8f1c
	ld a,001h		;8f1d
	ld (de),a			;8f1f
	ld a,004h		;8f20
	add a,e			;8f22
	ld e,a			;8f23
	ldi		;8f24   ; La X y la Y de la tabla
	inc e			;8f26
	ldi		;8f27
	ld a,008h		;8f29
	add a,e			;8f2b
	ld e,a			;8f2c
	ld a,00ah		;8f2d   ; Diez
	ld (de),a			;8f2f
	ld a,00ch		;8f30
	add a,e			;8f32
	ld e,a			;8f33
	ld a,003h		;8f34   ; Y tres
	ld (de),a			;8f36
	ld a,005h		;8f37   ; 0x20 bytes en total: la ranura siguiente
	add a,e			;8f39
	ld e,a			;8f3a
	exx			;8f3b
	djnz L_8F1C		;8f3c
	ret			;8f3e

; ----------------------------------------------------------------------
; DATOS posiciones_de_las_cinco: Cinco parejas (X, Y) con las que arrancan las
;   cinco piezas de 0xEB00. Las lee 0x8F13.
;   0x8f3f..0x8f49  (10 bytes)
DATA_posiciones_de_las_cinco:
	defb 04ch,0f0h	; 8f3f
	defb 054h,0f0h	; 8f41
	defb 05eh,0e8h	; 8f43
	defb 068h,0f0h	; 8f45
	defb 070h,0f0h	; 8f47

; ======================================================================
; CODIGO 0x8f49..0x90e1  (408 bytes)
; ======================================================================


corre_las_cinco_piezas:		; Las corre con el scroll, les da un paso a cada una y las anima
	ld a,(0c1b0h)		;8f49   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin 0xC1B0 no hay nada
	or a			;8f4c
	ret z			;8f4d
	call corre_el_grupo		;8f4e
	jp c,marca_que_el_jefe_murio		;8f51
	call recorre_las_cinco		;8f54
	call L_8FBC		;8f57
	ret			;8f5a
corre_el_grupo:		; En los pasos con columna, ocho puntos a la izquierda
	ld a,(0c100h)		;8f5b   ; Solo en los pasos con columna
	or a			;8f5e
	ret z			;8f5f
	ld hl,0c1b2h		;8f60
	ld a,(hl)			;8f63
	sub 008h		;8f64   ; Ocho puntos a la izquierda
	ld (hl),a			;8f66
	ret			;8f67
recorre_las_cinco:		; Las cinco ranuras de 0xCB00, de 0x20 en 0x20 bytes
	ld hl,0cb00h		;8f68
	ld a,005h		;8f6b   ; Cinco
	ld (0c1b6h),a		;8f6d
L_8F70:
	push hl			;8f70
	call paso_de_una_de_las_cinco		;8f71
	ld hl,0c1b6h		;8f74
	dec (hl)			;8f77
	pop hl			;8f78
	ld de,00020h		;8f79   ; Treinta y dos bytes: la siguiente
	add hl,de			;8f7c   ; Cinco piezas
	jr nz,L_8F70		;8f7d   ; Cinco piezas
	ret			;8f7f
paso_de_una_de_las_cinco:		; La corre con el scroll y, si es del tipo 0x15, le cambia el dibujo cada cuatro cuadros
	ld a,(hl)			;8f80
	or a			;8f81
	ret z			;8f82
	ld a,(0c100h)		;8f83   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	or a			;8f86
	call nz,corre_esta_pieza		;8f87
	ld a,(hl)			;8f8a
	or a			;8f8b
	ret z			;8f8c
	cp 015h		;8f8d   ; Solo el tipo 0x15 se anima
	ret nz			;8f8f
	inc l			;8f90
	inc l			;8f91
	inc (hl)			;8f92
	ld a,(hl)			;8f93
	cp 004h		;8f94   ; Cuatro cuadros por dibujo
	ret c			;8f96
	ld (hl),000h		;8f97
	ld a,00ah		;8f99
	add a,l			;8f9b
	ld l,a			;8f9c
	inc (hl)			;8f9d
	ld a,(hl)			;8f9e
	cp 07ch		;8f9f   ; Pasado el dibujo 0x7C, vuelve a empezar
	ret c			;8fa1
	ld a,l			;8fa2
	sub 00ch		;8fa3
	ld l,a			;8fa5
	ld (hl),000h		;8fa6
	ret			;8fa8
corre_esta_pieza:		; Ocho puntos a la izquierda; al salirse por el borde, la ranura se libera
	ld a,006h		;8fa9   ; Seis bytes mas alla: la columna
	add a,l			;8fab
	ld l,a			;8fac
	ld a,(hl)			;8fad
	sub 008h		;8fae
	ld (hl),a			;8fb0
	push af			;8fb1
	ld a,l			;8fb2   ; Y de vuelta al principio de la ficha
	sub 006h		;8fb3
	ld l,a			;8fb5
	pop af			;8fb6
	jr nc,L_8FBB		;8fb7
	ld (hl),000h		;8fb9
L_8FBB:
	ret			;8fbb
L_8FBC:
	ld a,(0c1c0h)		;8fbc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;8fbf
	ret nz			;8fc0
	ld hl,0c1b4h		;8fc1   ; 0xC1B4: los cuadros que faltan
	dec (hl)			;8fc4
	ret nz			;8fc5
	inc l			;8fc6
	ld a,(hl)			;8fc7
	dec l			;8fc8
	ld (hl),a			;8fc9
	ld hl,0cb00h		;8fca   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,005h		;8fcd   ; Cinco piezas
	ld (0c1b6h),a		;8fcf
L_8FD2:
	push hl			;8fd2
	call suelta_la_pieza		;8fd3
	ld hl,0c1b6h		;8fd6
	dec (hl)			;8fd9
	pop hl			;8fda
	ld de,00020h		;8fdb   ; Treinta y dos bytes: la siguiente
	add hl,de			;8fde
	jr nz,L_8FD2		;8fdf
	ret			;8fe1
suelta_la_pieza:		; Si la ranura esta en el paso 1 y por debajo de la Y 0x30, busca hueco en 0xC500 y monta ahi un objeto que cae
	ld a,(hl)			;8fe2   ; Solo las que van por el paso 1
	dec a			;8fe3
	ret nz			;8fe4
	ld a,004h		;8fe5
	add a,l			;8fe7
	ld l,a			;8fe8
	ld e,(hl)			;8fe9   ; Su X y su Y
	inc l			;8fea
	inc l			;8feb
	ld d,(hl)			;8fec
	ld a,d			;8fed
	cp 030h		;8fee   ; Por encima de la Y 0x30, no
	ret c			;8ff0
	call hay_hueco_en_e500		;8ff1
	ret c			;8ff4
	ld (hl),001h		;8ff5   ; La ranura pasa al paso 1
	ld a,004h		;8ff7
	add a,l			;8ff9
	ld l,a			;8ffa
	ld (hl),e			;8ffb
	inc l			;8ffc
	inc l			;8ffd
	ld a,d			;8ffe
	sub 018h		;8fff   ; 0x18 por encima
	ld d,a			;9001   ; 0x18 por encima
	ld (hl),d			;9002   ; Ahi cae
	inc l			;9003
	ld (hl),000h		;9004
	inc l			;9006
	ld (hl),000h		;9007
	inc l			;9009
	ld (hl),000h		;900a
	inc l			;900c
	ld (hl),0fch		;900d   ; Velocidad 0xFC
	inc l			;900f
	ld a,(0c1b6h)		;9010   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las dos ultimas llevan el dibujo 5, y las demas el 4
	cp 003h		;9013
	ld a,004h		;9015
	jr nc,L_901A		;9017
	inc a			;9019
L_901A:
	ld (hl),a			;901a
	ld a,010h		;901b   ; Dieciseis bytes mas alla, la marca de vivo
	add a,l			;901d
	ld l,a			;901e
	ld (hl),001h		;901f
	ret			;9021
hay_hueco_en_e500:		; Devuelve en HL la primera de las diez ranuras de 0xC500 que este libre; con acarreo, no hay
	ld hl,0c500h		;9022   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,00ah		;9025   ; Diez ranuras
L_9027:
	ld a,(hl)			;9027
	or a			;9028
	ret z			;9029
	ld a,020h		;902a   ; Treinta y dos bytes: la siguiente
	add a,l			;902c   ; Treinta y dos bytes: la siguiente
	ld l,a			;902d   ; Treinta y dos bytes
	jr nc,L_9031		;902e
	inc h			;9030
L_9031:
	djnz L_9027		;9031
	scf			;9033
	ret			;9034
apunta_las_casillas_de_las_cinco:		; A cada una de las cinco le calcula la casilla del mapa donde cae
	ld a,(0c1b0h)		;9035   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	or a			;9038
	ret z			;9039
L_903A:
	ld hl,0cb00h		;903a
	ld a,005h		;903d   ; Cinco
	ld (0c1b6h),a		;903f
L_9042:
	push hl			;9042
	call casilla_de_una_de_las_cinco		;9043
	ld hl,0c1b6h		;9046
	dec (hl)			;9049
	pop hl			;904a
	ld de,00020h		;904b   ; Treinta y dos bytes: la siguiente
	add hl,de			;904e   ; Treinta y dos bytes: la siguiente
	jr nz,L_9042		;904f   ; Treinta y dos bytes
	ret			;9051
casilla_de_una_de_las_cinco:		; La posicion pasa a casilla de mapa, y la tercera pieza guarda ademas la fila de abajo
	ld a,(hl)			;9052
	or a			;9053
	ret z			;9054
	ld a,004h		;9055
	add a,l			;9057
	ld l,a			;9058
	ld e,(hl)			;9059   ; Su X y su Y
	inc l			;905a
	inc l			;905b
	ld d,(hl)			;905c
	push hl			;905d
	ex de,hl			;905e
	call casilla_a_direccion_de_ram		;905f   ; El banco 0 convierte posicion en casilla
	ex de,hl			;9062
	pop hl			;9063
	ld a,018h		;9064   ; Se guarda 0x18 bytes mas alla
	add a,l			;9066   ; 0x18 bytes mas alla
	ld l,a			;9067   ; Ahi se guarda la casilla
	ld (hl),e			;9068
L_9069:
	inc l			;9069
	ld (hl),d			;906a
	ld a,l			;906b
	sub 00ch		;906c
	ld l,a			;906e
	ex de,hl			;906f
	ldi		;9070
	ldi		;9072
	ld a,(0c1b6h)		;9074   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tercera lleva ademas la fila de abajo
	cp 003h		;9077
	ret nz			;9079
	ld bc,0001eh		;907a   ; 0x1E: la fila de abajo del mapa
	add hl,bc			;907d   ; 0x1E: la fila de abajo
	ldi		;907e
	ldi		;9080
	ret			;9082
dibuja_las_cinco:		; Escribe en el mapa los caracteres de cada una de las cinco
	ld a,(0c1b0h)		;9083   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	or a			;9086
	ret z			;9087
	ld hl,0cb00h		;9088
	ld a,005h		;908b   ; Cinco
	ld (0c1b6h),a		;908d
L_9090:
	push hl			;9090
	call dibuja_una_de_las_cinco		;9091
	ld hl,0c1b6h		;9094
	dec (hl)			;9097
	pop hl			;9098
	ld de,00020h		;9099   ; Treinta y dos bytes: la siguiente
	add hl,de			;909c
	jr nz,L_9090		;909d
	ret			;909f
dibuja_una_de_las_cinco:		; Las que van por el paso 1 llevan pareja de caracteres de la tabla de 0x90E1; las demas, uno solo
	ld a,(hl)			;90a0
	or a			;90a1
	ret z			;90a2
	ld b,a			;90a3
	ld a,01eh		;90a4   ; La casilla, 0x1E bytes mas alla
	add a,l			;90a6
	ld l,a			;90a7
	ld e,(hl)			;90a8
	inc l			;90a9
	ld d,(hl)			;90aa
	dec b			;90ab   ; Solo el paso 1 lleva dos caracteres
	jr nz,dibuja_uno_solo		;90ac
	ld a,(0c1b6h)		;90ae   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,a			;90b1   ; Por cuatro: dos parejas por pieza
	add a,a			;90b2   ; Por cuatro: dos parejas
	ld hl,090e1h		;90b3
	add a,l			;90b6
	ld l,a			;90b7
	jr nc,L_90BB		;90b8
	inc h			;90ba
L_90BB:
	ldi		;90bb
	ldi		;90bd
	ld a,(0c1b6h)		;90bf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tercera pinta ademas la fila de abajo
	cp 003h		;90c2   ; La tercera lleva la fila de abajo
	ret nz			;90c4   ; 0x1E: la fila de abajo
	ld a,01eh		;90c5
	add a,e			;90c7
	ld e,a			;90c8
	jr nc,L_90CC		;90c9
	inc d			;90cb
L_90CC:
	ldi		;90cc
	ldi		;90ce
	ret			;90d0
dibuja_uno_solo:		; Un caracter, sacado de la tabla que empieza en 0x9069
	ld a,l			;90d1   ; 0x13 bytes atras: el dibujo
	sub 013h		;90d2
	ld l,a			;90d4
	ld a,(hl)			;90d5
	ld hl,l9069h		;90d6   ; La tabla que empieza en 0x9069
	add a,l			;90d9
	ld l,a			;90da
	jr nc,L_90DE		;90db
	inc h			;90dd
L_90DE:
	ldi		;90de
	ret			;90e0

; ----------------------------------------------------------------------
; DATOS caracteres_905C: Veinticuatro bytes que lee 0x902E del cartucho, en
;   parejas.
;   0x90e1..0x90f9  (24 bytes)
DATA_caracteres_905C:
	defb 068h,069h,068h,069h	; 90e1
	defb 062h,063h,000h,000h	; 90e5
	defb 064h,065h,000h,000h	; 90e9
	defb 05eh,05fh,066h,067h	; 90ed
	defb 05ch,05dh,000h,000h	; 90f1
	defb 05ah,05bh,000h,000h	; 90f5

; ======================================================================
; CODIGO 0x90f9..0x924a  (337 bytes)
; ======================================================================


borra_las_cinco:		; Devuelve al mapa lo que habia debajo de cada una de las cinco piezas
	ld a,(0c1b0h)		;90f9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	or a			;90fc
	ret z			;90fd
	ld hl,0cb00h		;90fe
	ld a,005h		;9101   ; Cinco
	ld (0c1b6h),a		;9103
L_9106:
	push hl			;9106
	call borra_una_de_las_cinco		;9107
	ld hl,0c1b6h		;910a
	dec (hl)			;910d
	pop hl			;910e
	ld de,00020h		;910f   ; Treinta y dos bytes: la siguiente
	add hl,de			;9112
	jr nz,L_9106		;9113
	ret			;9115
borra_una_de_las_cinco:		; Copia de vuelta los dos caracteres guardados, y la tercera ademas los de la fila de abajo
	ld a,(hl)			;9116
	or a			;9117
	ret z			;9118
	ld a,01eh		;9119   ; La casilla, 0x1E bytes mas alla
	add a,l			;911b   ; 0x1E bytes mas alla: la casilla
	ld l,a			;911c   ; Doce bytes atras
	ld e,(hl)			;911d
	inc l			;911e
	ld d,(hl)			;911f
	ld a,l			;9120
	sub 00ch		;9121
	ld l,a			;9123
	ldi		;9124
	ldi		;9126
	ld a,(0c1b6h)		;9128   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tercera lleva ademas la fila de abajo
	cp 003h		;912b
	ret nz			;912d
	ld a,01eh		;912e   ; 0x1E: la fila de abajo del mapa
	add a,e			;9130   ; 0x1E: la fila de abajo
	ld e,a			;9131   ; 0x1E: la fila de abajo
	jr nc,L_9135		;9132
	inc d			;9134
L_9135:
	ldi		;9135
	ldi		;9137
	ret			;9139
suelta_los_enemigos:		; Va sacando enemigos mientras el guion tenga renglones para esta distancia
	call mira_el_guion_de_enemigos		;913a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,suelta_los_enemigos		;913d
	ret c			;913f
	ld hl,0c108h		;9140
	inc (hl)			;9143   ; 0xC108: por que renglon del guion va
	jr suelta_los_enemigos		;9144
suelta_los_enemigos_con_columna:		; Lo mismo, pero solo en los pasos que meten columna nueva
	ld a,(0c100h)		;9146   ; Solo en los pasos con columna
	and a			;9149
	ret z			;914a
	ld a,0f8h		;914b   ; 0xF8 en 0xCC04
	ld (0cc04h),a		;914d
L_9150:
	call mira_el_guion_de_enemigos		;9150
	jr z,L_9150		;9153
	ret			;9155
mira_el_guion_de_enemigos:		; Consulta el guion de 0x92E7 y, si toca, saca un enemigo del tipo 1 en la fila y con la variante que diga
	ld a,(0c108h)		;9156
	ld hl,092e7h		;9159   ; El guion de 0x92E7
	call renglon_del_guion		;915c
	ret nz			;915f
	ld hl,0c108h		;9160
	inc (hl)			;9163   ; Se avanza al renglon siguiente
	ld a,c			;9164
	ld (0c122h),a		;9165   ; El byte se guarda entero en 0xC122
	and 01fh		;9168   ; Los cinco bits bajos por ocho: la columna
	add a,a			;916a
	add a,a			;916b
	add a,a			;916c
	ld e,a			;916d
	ld a,(0cc04h)		;916e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y la fila, de 0xCC04
	ld d,a			;9171
	xor a			;9172
	bit 6,c		;9173   ; Los bits 6 y 7: la variante
	jr z,L_917D		;9175
	inc a			;9177
	bit 7,c		;9178
	jr z,L_917D		;917a
	inc a			;917c
L_917D:
	ld c,a			;917d
	ld a,001h		;917e   ; Tipo 1
	call saca_un_objeto		;9180
	xor a			;9183   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;9184
renglon_del_guion:		; Saca de la tabla de HL la lista de la fase y compara la distancia recorrida con el renglon que toca
	push af			;9185
	ld a,(0c061h)		;9186   ; La lista que le toca a la fase
	call dame_palabra		;9189
	pop af			;918c
	ld c,a			;918d
	add a,a			;918e   ; Por tres: tres bytes por renglon
	add a,c			;918f
	call suma_a_a_de		;9190
	ex de,hl			;9193
	ld e,(hl)			;9194   ; La distancia del renglon...
	inc hl			;9195
	ld d,(hl)			;9196
	inc hl			;9197
	ld c,(hl)			;9198   ; ...y el byte de datos
	ld hl,(0c063h)		;9199   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	rst 20h			;919c   ; DCOMPR: contra la distancia recorrida
	ret			;919d
apunta_el_canon:		; Mide el angulo hasta la nave y con el elige el dibujo del canon, sacado de la tabla de 0x928A segun la fase
	call se_corre_con_el_scroll_ocho		;919e
	ret c			;91a1
	ld e,(ix+004h)		;91a2   ; La posicion del enemigo
	ld d,(ix+006h)		;91a5
	call mide_la_distancia_a_la_nave		;91a8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El banco 1 mide el angulo
	ld a,(0cc18h)		;91ab
	cp 080h		;91ae   ; Por encima de 0x80, el angulo se refleja
	jr c,L_91B4		;91b0
	neg		;91b2
L_91B4:
	ld bc,00505h		;91b4
L_91B7:
	sub 015h		;91b7   ; Cinco tramos de 0x15
	jr c,L_91BE		;91b9   ; Cinco tramos de 0x15
	dec c			;91bb   ; Cinco tramos
	djnz L_91B7		;91bc
L_91BE:
	ld a,(ix+017h)		;91be
	add a,a			;91c1
	add a,a			;91c2
	ld e,a			;91c3
	add a,a			;91c4
	add a,e			;91c5
	ld hl,0928ah		;91c6   ; La tabla de 0x928A
	call suma_a_a_hl		;91c9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c061h)		;91cc   ; Y dentro de ella, la fila de la fase
	dec a			;91cf   ; Y dentro, la fila de la fase
	call suma_a_a_hl		;91d0
	ld a,(hl)			;91d3
	add a,c			;91d4
	ld (ix+00ch),a		;91d5
	ld a,(0cc18h)		;91d8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	bit 1,(ix+017h)		;91db
	jr nz,L_91E8		;91df
	sub 010h		;91e1   ; El bit 1 del byte 23 elige el arco de tiro
	cp 060h		;91e3
	ret c			;91e5
	jr este_enemigo_dispara		;91e6
L_91E8:
	sub 090h		;91e8
	cp 060h		;91ea
	ret c			;91ec
este_enemigo_dispara:		; Con la nave dentro de su arco y sin otro disparo en marcha, suelta uno y recalcula la espera
	dec (ix+010h)		;91ed   ; 0xC110: los cuadros que faltan para disparar
	ret nz			;91f0
	ld hl,0c112h		;91f1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC112: si ya hay un disparo saliendo, se espera un cuadro
	ld a,(hl)			;91f4
	and a			;91f5
	jr z,L_91FD		;91f6
	ld (ix+010h),001h		;91f8
	ret			;91fc
L_91FD:
	ld e,(ix+004h)		;91fd   ; La posicion del enemigo, y el banco 1 monta el disparo
	ld d,(ix+006h)		;9200
	call dispara_el_enemigo		;9203
espera_hasta_el_disparo_siguiente:		; La espera sale de la rampa de 0x924A, mas la dificultad y la vuelta, con suelo en 0x0C cuadros
	ld hl,0924ah		;9206   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c066h)		;9209   ; En la primera vuelta la dificultad se topa en 2
	dec a			;920c
	ld a,(0c111h)		;920d
	jr nz,L_9218		;9210
	cp 002h		;9212
	jr c,L_9218		;9214
	ld a,002h		;9216
L_9218:
	add a,a			;9218   ; Por cuatro: cuatro valores por escalon
	add a,a			;9219
	call suma_a_a_hl		;921a
	ld a,(ix+018h)		;921d   ; El byte 24 va rotando entre los cuatro
	inc (ix+018h)		;9220
	and 003h		;9223
	call suma_a_a_hl		;9225
	ld a,(0c200h)		;9228   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con el escudo en 3, cuatro cuadros menos
	cp 003h		;922b
	ld a,(hl)			;922d
	jr nz,L_9232		;922e
	sub 004h		;9230
L_9232:
	ld c,a			;9232
	ld a,(0c066h)		;9233   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La vuelta partida por cuatro tambien resta
	srl a		;9236
	srl a		;9238
	ld b,a			;923a
	ld a,c			;923b
	sub b			;923c
	jr nc,L_9240		;923d
	xor a			;923f
L_9240:
	cp 00ch		;9240   ; Nunca menos de doce cuadros
	jr nc,L_9246		;9242
	ld a,00ch		;9244
L_9246:
	ld (ix+010h),a		;9246
	ret			;9249

; ----------------------------------------------------------------------
; DATOS espera_entre_disparos: Tres escalones de cuatro valores: los cuadros
;   que un enemigo espera entre disparo y disparo, segun la dificultad y por
;   que sitio de la rueda vaya. Los lee 0x9181 del cartucho, que ademas les
;   resta la vuelta y les pone un suelo de doce.
;   0x924a..0x9256  (12 bytes)
DATA_espera_entre_disparos:
	defb 060h,060h,060h,0c0h	; 924a
	defb 050h,050h,050h,0a0h	; 924e
	defb 040h,040h,040h,080h	; 9252

; ----------------------------------------------------------------------
; DATOS tabla_91D1: Cincuenta y dos bytes que p00:48CB mete en BC con `ld
;   bc,0x9256`. Ojo: con el reparto por defecto en 0x8000 del cartucho esta el
;   banco 2, pero 0x47FF corre con el reparto 4/5/6, o sea que lo que lee de
;   verdad es el banco 5. Aqui queda como dato de este banco porque nadie mas
;   lo apunta.
;   0x9256..0x928a  (52 bytes)
DATA_tabla_91D1:
	defb 030h,030h,030h,060h	; 9256
	defb 028h,028h,028h,050h	; 925a
	defb 026h,026h,026h,04ch	; 925e
	defb 024h,024h,024h,048h	; 9262
	defb 022h,022h,022h,044h	; 9266
	defb 020h,020h,020h,040h	; 926a
	defb 01eh,01eh,01eh,03ch	; 926e
	defb 01ch,01ch,01ch,038h	; 9272
	defb 01ah,01ah,01ah,034h	; 9276
	defb 018h,018h,018h,030h	; 927a
	defb 016h,016h,016h,02ch	; 927e
	defb 014h,014h,014h,028h	; 9282
	defb 012h,012h,012h,024h	; 9286

; ----------------------------------------------------------------------
; DATOS dibujos_del_canon: Cuatro filas -una por fase- de doce dibujos: el que
;   ensena el canon segun el tramo de angulo en el que este la nave. Los lee
;   0x91C6.
;   0x928a..0x92ba  (48 bytes)
DATA_dibujos_del_canon:
	defb 009h,023h,00fh,000h,03fh,000h,009h,009h,023h,023h,023h,023h	; 928a  .#..?...####
	defb 00fh,009h,000h,00fh,03fh,000h,00fh,00fh,009h,009h,009h,009h	; 9296  ....?.......
	defb 000h,015h,015h,000h,039h,000h,01bh,02dh,015h,015h,015h,015h	; 92a2  ....9..-....
	defb 01bh,01bh,01bh,01bh,039h,000h,01bh,01bh,01bh,01bh,01bh,01bh	; 92ae  ....9.......

; ======================================================================
; CODIGO 0x92ba..0x92e9  (47 bytes)
; ======================================================================


dispara_sin_apuntar:		; Cuando la cuenta llega a cero suelta el disparo y calcula la velocidad con la rutina del banco 1
	dec (ix+010h)		;92ba   ; 0xC110: los cuadros que faltan
	ret nz			;92bd
L_92BE:
	ld hl,0c112h		;92be   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC112: si ya hay uno saliendo, se espera
	ld a,(hl)			;92c1
	and a			;92c2
	jr z,L_92CA		;92c3
	ld (ix+010h),001h		;92c5
	ret			;92c9
L_92CA:
	ld e,(ix+004h)		;92ca   ; La posicion, y el banco 1 lo monta
	ld d,(ix+006h)		;92cd
	call dispara_el_enemigo		;92d0
	jp velocidad_del_disparo		;92d3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
se_corre_con_el_scroll_ocho:		; En los pasos con columna nueva se corre ocho puntos a la izquierda; al salirse por el borde, la ranura se libera y sale con acarreo
	ld a,(0c100h)		;92d6   ; Solo en los pasos con columna
	and a			;92d9
	ret z			;92da
	ld a,(ix+006h)		;92db
	sub 008h		;92de   ; Ocho puntos
	ld (ix+006h),a		;92e0
	ret nc			;92e3
	call apaga_el_objeto		;92e4   ; Y al pasarse, la ranura se apaga
	scf			;92e7   ; DISCO: al gancho en vez de `scf`
	ret			;92e8

; ----------------------------------------------------------------------
; DATOS tabla_9264: Palabras que 0x90D4 del cartucho indexa con 0x470E
;   (0x9301, 0x9339, 0x93BF, 0x93EB, ...) y, detras, lo que apuntan. (con sus
;   punteros recolocados)
;   0x92e9..0x9595  (684 bytes)
DATA_tabla_9264:
	defb 001h,093h,039h,093h,0bfh,093h,0ebh,093h,00eh,094h,03ah,094h,03ch,094h,06bh,094h	; 92e9  ..9.......:.<.k.
	defb 0cah,094h,017h,095h,05eh,095h,07eh,095h,08eh,000h,021h,090h,000h,021h,092h,000h	; 92f9  ....^.~...!..!..
	defb 021h,0aeh,000h,012h,0b0h,000h,012h,0c0h,000h,021h,0c2h,000h,021h,0d2h,000h,012h	; 9309  !........!..!...
	defb 0d4h,000h,012h,004h,001h,052h,006h,001h,052h,00ah,001h,021h,00ch,001h,021h,022h	; 9319  .....R..R..!..!"
	defb 001h,012h,024h,001h,012h,03ah,001h,021h,03ch,001h,021h,058h,001h,052h,0ffh,0ffh	; 9329  ..$..:.!<.!X.R..
	defb 084h,000h,006h,085h,000h,02ah,086h,000h,002h,086h,000h,02fh,089h,000h,001h,08ch	; 9339  .....*...../....
	defb 000h,002h,08ch,000h,02fh,08dh,000h,02ah,08eh,000h,006h,0a1h,000h,013h,0a3h,000h	; 9349  ..../..*........
	defb 013h,0a4h,000h,023h,0ach,000h,02eh,0aeh,000h,04ah,0afh,000h,005h,0b1h,000h,001h	; 9359  ...#.....J......
	defb 0b3h,000h,005h,0b6h,000h,04ah,0c0h,000h,027h,0c2h,000h,043h,0c8h,000h,003h,0c9h	; 9369  .....J..'..C....
	defb 000h,011h,0d2h,000h,005h,0d2h,000h,011h,0d4h,000h,005h,0ech,000h,0c6h,0f2h,000h	; 9379  ................
	defb 043h,0f2h,000h,02dh,0fch,000h,06eh,0feh,000h,003h,004h,001h,006h,005h,001h,02ah	; 9389  C..-..n........*
	defb 006h,001h,002h,006h,001h,02fh,00eh,001h,006h,01ah,001h,013h,01eh,001h,023h,021h	; 9399  ...../........#!
	defb 001h,013h,024h,001h,023h,02ch,001h,06eh,02eh,001h,04ah,02fh,001h,045h,031h,001h	; 93a9  ..$.#,.n..J/.E1.
	defb 041h,033h,001h,045h,0ffh,0ffh,084h,000h,06ah,094h,000h,06eh,0a0h,000h,04bh,0a2h	; 93b9  A3.E....j..n..K.
	defb 000h,04bh,0c6h,000h,053h,0e2h,000h,053h,0e6h,000h,045h,0feh,000h,069h,014h,001h	; 93c9  .K..S..S..E..i..
	defb 045h,014h,001h,068h,042h,001h,053h,046h,001h,045h,05ch,001h,045h,072h,001h,04ah	; 93d9  E..hB.SF.E\.Er.J
	defb 0ffh,0ffh,096h,000h,012h,098h,000h,012h,09ah,000h,012h,0a2h,000h,021h,0a4h,000h	; 93e9  .............!..
	defb 021h,0b6h,000h,012h,0b8h,000h,012h,0d6h,000h,021h,0d8h,000h,021h,0fah,000h,012h	; 93f9  !........!..!...
	defb 0feh,000h,012h,0ffh,0ffh,0a8h,000h,052h,0aeh,000h,061h,0ceh,000h,061h,0d4h,000h	; 9409  .......R..a..a..
	defb 052h,0e4h,000h,061h,0e6h,000h,061h,0eah,000h,052h,0f4h,000h,052h,0f6h,000h,061h	; 9419  R..a..a..R..R..a
	defb 0fch,000h,052h,00ah,001h,052h,01ch,001h,061h,052h,001h,052h,054h,001h,052h,0ffh	; 9429  ..R..R..aR.RT.R.
	defb 0ffh,0ffh,0ffh,096h,000h,010h,098h,000h,010h,0a0h,000h,024h,0b6h,000h,010h,0b8h	; 9439  ...........$....
	defb 000h,010h,0f7h,000h,024h,0f9h,000h,024h,04dh,001h,024h,04eh,001h,050h,04fh,001h	; 9449  ....$..$M.$N.PO.
	defb 024h,050h,001h,050h,05ch,001h,068h,05ch,001h,04ch,05eh,001h,068h,05eh,001h,04ch	; 9459  $P.P\.h\.L^.h^.L
	defb 0ffh,0ffh,041h,000h,023h,043h,000h,023h,047h,000h,00fh,049h,000h,00fh,054h,000h	; 9469  ..A.#C.#G..I..T.
	defb 065h,056h,000h,025h,05bh,000h,011h,05fh,000h,011h,075h,000h,00fh,077h,000h,00fh	; 9479  eV.%[.._..u..w..
	defb 07ch,000h,023h,07eh,000h,023h,09fh,000h,023h,09fh,000h,051h,0b5h,000h,00fh,0b7h	; 9489  |.#~.#..#..Q....
	defb 000h,00fh,0bch,000h,023h,0beh,000h,023h,0dbh,000h,04dh,0ddh,000h,0e3h,0f5h,000h	; 9499  ....#..#..M.....
	defb 00fh,0f7h,000h,00fh,0fdh,000h,023h,0ffh,000h,063h,00eh,001h,06bh,00eh,001h,04dh	; 94a9  ......#..c..k..M
	defb 010h,001h,06bh,010h,001h,04dh,041h,001h,023h,050h,001h,063h,058h,001h,023h,0ffh	; 94b9  ..k..MA.#P.cX.#.
	defb 0ffh,023h,000h,013h,024h,000h,062h,026h,000h,062h,029h,000h,06ah,02ch,000h,062h	; 94c9  .#..$.b&.b).j,.b
	defb 02dh,000h,04dh,02fh,000h,046h,02fh,000h,04dh,031h,000h,069h,038h,000h,06eh,039h	; 94d9  -.M/.F/.M1.i8.n9
	defb 000h,045h,03bh,000h,045h,05dh,000h,030h,085h,000h,031h,08dh,000h,031h,08fh,000h	; 94e9  .E..E].0..1..1..
	defb 031h,096h,000h,013h,0afh,000h,011h,0d8h,000h,04eh,0ddh,000h,045h,0e2h,000h,045h	; 94f9  1........N..E..E
	defb 0f9h,000h,013h,0fbh,000h,021h,0fbh,000h,013h,0fdh,000h,021h,0ffh,0ffh,024h,000h	; 9509  .....!.....!..$.
	defb 062h,025h,000h,00fh,025h,000h,032h,026h,000h,062h,02ah,000h,010h,02fh,000h,061h	; 9519  b%..%.2&.b*../.a
	defb 031h,000h,061h,035h,000h,010h,039h,000h,00fh,039h,000h,032h,03bh,000h,062h,043h	; 9529  1.a5..9..9.2..bC
	defb 000h,030h,050h,000h,065h,053h,000h,04dh,059h,000h,030h,071h,000h,031h,073h,000h	; 9539  .0P.eS.MY.0q.1s.
	defb 031h,075h,000h,013h,085h,000h,04dh,085h,000h,013h,08fh,000h,04dh,094h,000h,012h	; 9549  1u....M.....M...
	defb 0a7h,000h,031h,0ffh,0ffh,02ah,000h,026h,066h,000h,02eh,068h,000h,02eh,088h,000h	; 9559  ..1..*.&f..h....
	defb 013h,094h,000h,02eh,098h,000h,026h,0abh,000h,02dh,0afh,000h,005h,0b1h,000h,031h	; 9569  ......&..-.....1
	defb 0bah,000h,006h,0ffh,0ffh,009h,001h,043h,00bh,001h,06eh,00dh,001h,042h,011h,001h	; 9579  .......C..n..B..
	defb 042h,013h,001h,06eh,015h,001h,043h,07dh,001h,013h,0ffh,0ffh	; 9589  B..n..C}....

; ======================================================================
; CODIGO 0x9595..0x95ae  (25 bytes)
; ======================================================================


pon_la_velocidad_a_cero:		; Las dos velocidades del objeto, a cero
	xor a			;9595
	ld d,a			;9596
	ld e,a			;9597
	call pon_la_velocidad_horizontal		;9598   ; Las dos velocidades a cero
	jp pon_la_velocidad_vertical		;959b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
pon_la_aceleracion_al_reves:		; Complemento a dos de la aceleracion vertical y a guardarla
	ld e,(ix+017h)		;959e
	ld d,(ix+018h)		;95a1
	call cambia_el_signo		;95a4
pon_la_aceleracion_vertical:		; Los bytes 23 y 24
	ld (ix+017h),e		;95a7
	ld (ix+018h),d		;95aa
	ret			;95ad

; ----------------------------------------------------------------------
; DATOS fragmento_muerto: Siete bytes que son `ld (ix+0x19),e / ld (ix+0x1A),d
;   / ret`. Nadie llega: ni un salto ni una tabla apuntan a 0x95AE.
;   0x95ae..0x95b5  (7 bytes)
DATA_fragmento_muerto:
	defb 0ddh,073h,019h,0ddh,072h,01ah,0c9h	; 95ae

; ======================================================================
; CODIGO 0x95b5..0x96dc  (295 bytes)
; ======================================================================


pon_la_aceleracion_horizontal:		; Los bytes 25 y 26; si viene en negativo, se le da la vuelta
	ld a,d			;95b5
	or a			;95b6
	call m,cambia_el_signo		;95b7
L_95BA:
	ld (ix+019h),e		;95ba
	ld (ix+01ah),d		;95bd
	ret			;95c0
suma_la_aceleracion_vertical:		; Los bytes 23 y 24 se le suman a la velocidad de los bytes 7 y 8
	ld l,(ix+007h)		;95c1   ; La velocidad vertical...
	ld h,(ix+008h)		;95c4
	ld e,(ix+017h)		;95c7   ; ...mas su aceleracion
	ld d,(ix+018h)		;95ca
	add hl,de			;95cd
	ld (ix+007h),l		;95ce
	ld (ix+008h),h		;95d1
	ret			;95d4
suma_la_aceleracion_horizontal:		; Y lo mismo con los bytes 25 y 26 sobre los 9 y 10
	ld l,(ix+009h)		;95d5   ; La velocidad horizontal...
	ld h,(ix+00ah)		;95d8
	ld e,(ix+019h)		;95db   ; ...mas su aceleracion
	ld d,(ix+01ah)		;95de
	add hl,de			;95e1
	ld (ix+009h),l		;95e2
	ld (ix+00ah),h		;95e5
	ret			;95e8
compara_velocidad_y_aceleracion:		; La velocidad vertical, en valor absoluto, contra la aceleracion horizontal
	ld e,(ix+007h)		;95e9   ; La velocidad vertical, en valor absoluto
	ld d,(ix+008h)		;95ec
	ld a,d			;95ef
	or a			;95f0
	call m,cambia_el_signo		;95f1
	ld l,(ix+019h)		;95f4   ; Contra la aceleracion horizontal
	ld h,(ix+01ah)		;95f7
	rst 20h			;95fa
	ret			;95fb
pon_la_velocidad_horizontal_desde_la_aceleracion:
	ld e,(ix+019h)		;95fc
	ld d,(ix+01ah)		;95ff
	jp pon_la_velocidad_vertical		;9602
cambia_el_signo_de_la_velocidad_horizontal:
	ld e,(ix+009h)		;9605   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Los bytes 9 y 10, del reves
	ld d,(ix+00ah)		;9608
	call cambia_el_signo		;960b
	ld (ix+009h),e		;960e
	ld (ix+00ah),d		;9611
	ret			;9614
cambia_el_signo_de_la_velocidad_vertical:
	ld e,(ix+007h)		;9615   ; Los bytes 7 y 8, del reves
	ld d,(ix+008h)		;9618   ; DCOMPR: contra la distancia recorrida
	call cambia_el_signo		;961b
	ld (ix+007h),e		;961e
	ld (ix+008h),d		;9621
	ret			;9624
uno_de_cada_treinta_y_dos:		; Los cinco bits bajos del contador de cuadros
	ld a,(0c003h)		;9625   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and 01fh		;9628
	ret			;962a
le_toca_moverse:		; Cada 0x20 cuadros baja el byte 28; al llegar a cero, sale con acarreo
	call uno_de_cada_treinta_y_dos		;962b   ; Uno de cada 0x20 cuadros
	jr nz,ha_llegado_al_final		;962e
	dec (ix+01ch)		;9630   ; El byte 28 baja
	jr nz,ha_llegado_al_final		;9633
	scf			;9635
	ret			;9636
ha_llegado_al_final:		; Compara la distancia recorrida con el final del tramo; en la fase 1 con 0x10 de margen
	ld a,(0c061h)		;9637   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec a			;963a   ; La fase 1 lleva 0x10 de margen
	jr nz,L_964C		;963b
	ld hl,(0c103h)		;963d
	ld de,00010h		;9640
	or a			;9643
	sbc hl,de		;9644
	ld de,(0c063h)		;9646   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	rst 20h			;964a   ; DCOMPR: contra la distancia recorrida
	ret			;964b
L_964C:
	ld hl,(0c103h)		;964c
	dec hl			;964f
	ld de,(0c063h)		;9650
	rst 20h			;9654
	ret			;9655
anima_en_redondo:		; Cada tantos cuadros -mascara en B- avanza el dibujo en redondo hasta C y lo saca de la tabla de HL
	ld a,(0c003h)		;9656   ; La mascara de B: cada cuantos cuadros
	and b			;9659
	ret nz			;965a
	ld a,(ix+01dh)		;965b   ; El byte 29: por que dibujo va
	inc a			;965e
	cp c			;965f   ; Al llegar a C, vuelta a empezar
	jr c,L_9663		;9660   ; Al llegar a C, vuelta a empezar
	xor a			;9662   ; Se apunta el dibujo
L_9663:
	ld (ix+01dh),a		;9663
	add a,l			;9666
	ld l,a			;9667
	jr nc,L_966B		;9668
	inc h			;966a
L_966B:
	ld a,(hl)			;966b
	ld (ix+00ch),a		;966c
	ret			;966f

; ----------------------------------------------------------------------
; LA ACELERACION HACIA LA NAVE SALE DE UNA TABLA DE 256 PALABRAS
; Para que un objeto se vaya curvando hacia la nave hace falta la
; aceleracion vertical y la horizontal, y aqui no se calculan: se miran. Se cogen las dos
; diferencias en valor absoluto, se junta el nibble alto de una con el alto
; de la otra en un solo byte, y ese byte -por dos- indexa la tabla de
; 0x96DC, que son 256 palabras. Se lee dos veces, cruzando los nibbles, y
; con eso salen las dos componentes; el signo lo pone el complemento a dos.
; ----------------------------------------------------------------------
apunta_la_aceleracion:		; Las dos diferencias hasta la nave, en valor absoluto, dan el indice de la tabla de 0x96DC: de ahi salen las dos aceleraciones
	ld b,000h		;9670
	ld a,(0c206h)		;9672   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC206: la columna de la nave
	ld d,a			;9675
	ld a,(ix+006h)		;9676
	sub d			;9679
	jr nc,L_967F		;967a
	neg		;967c   ; En negativo, se apunta el signo
	inc b			;967e
L_967F:
	ld h,a			;967f
	ld c,000h		;9680
	ld a,(0c204h)		;9682   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y 0xC204: su fila
	ld d,a			;9685
	ld a,(ix+004h)		;9686
	sub d			;9689
	jr nc,L_968F		;968a
	neg		;968c
	inc c			;968e
L_968F:
	ld l,a			;968f
	rra			;9690   ; El nibble alto de una y el alto de la otra
	rra			;9691   ; El nibble alto de la distancia en X
	rra			;9692   ; Los cuatro bits altos
	rra			;9693
	and 00fh		;9694
	ld e,a			;9696
	ld a,h			;9697
	and 0f0h		;9698
	or e			;969a
	ld e,a			;969b
	ld d,000h		;969c
	sla e		;969e
	rl d		;96a0
	push hl			;96a2
	ld hl,096dch		;96a3   ; La tabla de 0x96DC, por dos
	add hl,de			;96a6
	ld e,(hl)			;96a7
	inc hl			;96a8
	ld d,(hl)			;96a9
	bit 0,b		;96aa   ; Y el signo, con el complemento a dos
	call z,cambia_el_signo		;96ac
	ld (ix+019h),e		;96af   ; Los bytes 25 y 26: la aceleracion horizontal
	ld (ix+01ah),d		;96b2
	pop hl			;96b5
	ld a,h			;96b6   ; Ahora al reves: los nibbles cruzados
	rra			;96b7   ; Los nibbles cruzados
	rra			;96b8   ; El nibble alto de una y el bajo de la otra
	rra			;96b9
	rra			;96ba
	and 00fh		;96bb
	ld e,a			;96bd
	ld a,l			;96be
	and 0f0h		;96bf
	or e			;96c1
	ld e,a			;96c2
	ld d,000h		;96c3
	sla e		;96c5
	rl d		;96c7
	ld hl,096dch		;96c9
	add hl,de			;96cc
	ld e,(hl)			;96cd
	inc hl			;96ce
	ld d,(hl)			;96cf
	bit 0,c		;96d0
	call z,cambia_el_signo		;96d2
	ld (ix+017h),e		;96d5   ; Y los bytes 23 y 24: la vertical
	ld (ix+018h),d		;96d8
	ret			;96db

; ----------------------------------------------------------------------
; DATOS aceleracion_hacia_la_nave: Doscientas cincuenta y seis palabras que
;   0x96A3 y 0x96C9 indexan con los nibbles altos de las dos distancias a la
;   nave: la aceleracion con la que un objeto se curva hacia ella. Con una
;   sola tabla se sacan las dos componentes, leyendola dos veces con los
;   nibbles cruzados.
;   0x96dc..0x98dc  (512 bytes)
DATA_aceleracion_hacia_la_nave:
	defw 000c0h,00000h	; 96dc
	defw 00000h,00000h	; 96e0
	defw 00000h,00000h	; 96e4
	defw 00000h,00000h	; 96e8
	defw 00000h,00000h	; 96ec
	defw 00000h,00000h	; 96f0
	defw 00000h,00000h	; 96f4
	defw 00000h,00000h	; 96f8
	defw 000c0h,00060h	; 96fc
	defw 00026h,00013h	; 9700
	defw 0000bh,00007h	; 9704
	defw 00005h,00003h	; 9708
	defw 00002h,00002h	; 970c
	defw 00001h,00001h	; 9710
	defw 00001h,00001h	; 9714
	defw 00000h,00000h	; 9718
	defw 00030h,00026h	; 971c
	defw 00018h,0000eh	; 9720
	defw 00009h,00006h	; 9724
	defw 00004h,00003h	; 9728
	defw 00002h,00002h	; 972c
	defw 00001h,00001h	; 9730
	defw 00001h,00001h	; 9734
	defw 00000h,00000h	; 9738
	defw 00015h,00013h	; 973c
	defw 0000eh,0000ah	; 9740
	defw 00007h,00005h	; 9744
	defw 00004h,00003h	; 9748
	defw 00002h,00002h	; 974c
	defw 00001h,00001h	; 9750
	defw 00001h,00001h	; 9754
	defw 00000h,00000h	; 9758
	defw 0000ch,0000bh	; 975c
	defw 00009h,00007h	; 9760
	defw 00006h,00004h	; 9764
	defw 00003h,00002h	; 9768
	defw 00002h,00001h	; 976c
	defw 00001h,00001h	; 9770
	defw 00001h,00001h	; 9774
	defw 00000h,00000h	; 9778
	defw 00007h,00007h	; 977c
	defw 00006h,00005h	; 9780
	defw 00004h,00003h	; 9784
	defw 00003h,00002h	; 9788
	defw 00002h,00001h	; 978c
	defw 00001h,00001h	; 9790
	defw 00001h,00000h	; 9794
	defw 00000h,00000h	; 9798
	defw 00005h,00005h	; 979c
	defw 00004h,00004h	; 97a0
	defw 00003h,00003h	; 97a4
	defw 00002h,00002h	; 97a8
	defw 00001h,00001h	; 97ac
	defw 00001h,00001h	; 97b0
	defw 00001h,00000h	; 97b4
	defw 00000h,00000h	; 97b8
	defw 00003h,00003h	; 97bc
	defw 00003h,00003h	; 97c0
	defw 00002h,00002h	; 97c4
	defw 00002h,00001h	; 97c8
	defw 00001h,00001h	; 97cc
	defw 00001h,00001h	; 97d0
	defw 00000h,00000h	; 97d4
	defw 00000h,00000h	; 97d8
	defw 00003h,00002h	; 97dc
	defw 00002h,00002h	; 97e0
	defw 00002h,00002h	; 97e4
	defw 00001h,00001h	; 97e8
	defw 00001h,00001h	; 97ec
	defw 00001h,00001h	; 97f0
	defw 00000h,00000h	; 97f4
	defw 00000h,00000h	; 97f8
	defw 00002h,00002h	; 97fc
	defw 00002h,00002h	; 9800
	defw 00001h,00001h	; 9804
	defw 00001h,00001h	; 9808
	defw 00001h,00001h	; 980c
	defw 00001h,00000h	; 9810
	defw 00000h,00000h	; 9814
	defw 00000h,00000h	; 9818
	defw 00001h,00001h	; 981c
	defw 00001h,00001h	; 9820
	defw 00001h,00001h	; 9824
	defw 00001h,00001h	; 9828
	defw 00001h,00001h	; 982c
	defw 00000h,00000h	; 9830
	defw 00000h,00000h	; 9834
	defw 00000h,00000h	; 9838
	defw 00001h,00001h	; 983c
	defw 00001h,00001h	; 9840
	defw 00001h,00001h	; 9844
	defw 00001h,00001h	; 9848
	defw 00001h,00000h	; 984c
	defw 00000h,00000h	; 9850
	defw 00000h,00000h	; 9854
	defw 00000h,00000h	; 9858
	defw 00001h,00001h	; 985c
	defw 00001h,00001h	; 9860
	defw 00001h,00001h	; 9864
	defw 00001h,00000h	; 9868
	defw 00000h,00000h	; 986c
	defw 00000h,00000h	; 9870
	defw 00000h,00000h	; 9874
	defw 00000h,00000h	; 9878
	defw 00001h,00001h	; 987c
	defw 00001h,00001h	; 9880
	defw 00001h,00000h	; 9884
	defw 00000h,00000h	; 9888
	defw 00000h,00000h	; 988c
	defw 00000h,00000h	; 9890
	defw 00000h,00000h	; 9894
	defw 00000h,00000h	; 9898
	defw 00000h,00000h	; 989c
	defw 00000h,00000h	; 98a0
	defw 00000h,00000h	; 98a4
	defw 00000h,00000h	; 98a8
	defw 00000h,00000h	; 98ac
	defw 00000h,00000h	; 98b0
	defw 00000h,00000h	; 98b4
	defw 00000h,00000h	; 98b8
	defw 00000h,00000h	; 98bc
	defw 00000h,00000h	; 98c0
	defw 00000h,00000h	; 98c4
	defw 00000h,00000h	; 98c8
	defw 00000h,00000h	; 98cc
	defw 00000h,00000h	; 98d0
	defw 00000h,00000h	; 98d4
	defw 00000h,00000h	; 98d8

; ======================================================================
; CODIGO 0x98dc..0x9a6a  (398 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; CHOCAR CON EL MAPA ES MIRAR QUE CARACTER HAY DEBAJO
; No hay ninguna lista de paredes: para saber si algo choca con el terreno
; se mira el CARACTER que el mapa tiene en esa casilla. Por debajo del 0x77
; es fondo y no choca; de ahi para arriba, cada fase decide con que tramo
; de caracteres se choca (0x9997, 0x99A2, 0x99A8 y 0x99AE).
; ----------------------------------------------------------------------
choca_con_el_mapa:		; Mira el caracter de la casilla y el de al lado; devuelve acarreo si alguno es pared
	call casilla_a_direccion_de_ram		;98dc   ; De la posicion sale la casilla del mapa
	ex de,hl			;98df   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call L_98E9		;98e0
	ret c			;98e3
	inc de			;98e4   ; Y la casilla de al lado, si no se sale de la fila
	ld a,e			;98e5
	and 01fh		;98e6
	ret z			;98e8
L_98E9:
	ld a,(de)			;98e9
	and a			;98ea
	ret z			;98eb
	cp 077h		;98ec   ; Por debajo del 0x77 es fondo
	ret c			;98ee
	ld c,a			;98ef
	ld a,(0c061h)		;98f0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En la fase 1 chocan solo dos caracteres
	dec a			;98f3
	jp z,pared_de_la_fase_1		;98f4
	sub 002h		;98f7   ; Y en la 3, un tramo entero
	jp z,pared_de_la_fase_3		;98f9
	xor a			;98fc
	ret			;98fd
choca_con_el_mapa_2:		; Igual, pero solo la fase 4 tiene pared
	call casilla_a_direccion_de_ram		;98fe   ; De la posicion sale la casilla
	ex de,hl			;9901
	call L_990B		;9902
	ret c			;9905
	inc de			;9906
	ld a,e			;9907
	and 01fh		;9908
	ret z			;990a
L_990B:
	ld a,(de)			;990b   ; El caracter de la casilla
	and a			;990c
	ret z			;990d
	cp 077h		;990e   ; Por debajo del 0x77 es fondo
	ret c			;9910
	ld c,a			;9911
	ld a,(0c061h)		;9912   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sub 003h		;9915
	jp z,pared_de_la_fase_3		;9917
	xor a			;991a
	ret			;991b
choca_con_el_mapa_3:		; Igual, pero ninguna fase tiene pared: solo mira que no sea fondo
	call casilla_a_direccion_de_ram		;991c   ; De la posicion sale la casilla
	ex de,hl			;991f
	call L_9929		;9920
	ret c			;9923
	inc de			;9924
	ld a,e			;9925
	and 01fh		;9926
	ret z			;9928
L_9929:
	ld a,(de)			;9929   ; El caracter de la casilla
	and a			;992a
	ret z			;992b
	cp 077h		;992c   ; Por debajo del 0x77 es fondo
	ret c			;992e
	xor a			;992f
	ret			;9930
choca_con_el_mapa_del_objeto:		; Lo mismo tomando la posicion del objeto que apunte IX
	ld l,(ix+004h)		;9931   ; La posicion del objeto
	ld h,(ix+006h)		;9934
	call casilla_a_direccion_de_ram		;9937   ; De ahi sale la casilla del mapa
	ex de,hl			;993a   ; El caracter de la casilla
	ld a,(de)			;993b   ; El caracter de la casilla
	and a			;993c
	ret z			;993d
	cp 077h		;993e
	ret c			;9940
	ld c,a			;9941
	ld a,(0c061h)		;9942   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec a			;9945
	jr z,pared_de_la_fase_1		;9946
	sub 002h		;9948
	jr z,pared_de_la_fase_3		;994a
	xor a			;994c
	ret			;994d
choca_en_esta_casilla:		; La casilla ya viene en DE
	ld a,(de)			;994e   ; El caracter de la casilla
	and a			;994f
	ret z			;9950
	cp 077h		;9951   ; Por debajo del 0x77 es fondo
	ret c			;9953
	ld c,a			;9954
	ld a,(0c061h)		;9955   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sub 003h		;9958
	jp z,pared_de_la_fase_3		;995a
	xor a			;995d
	ret			;995e
choca_la_nave:		; Mira las dos casillas por las que pasa la nave: la de su punto y la de al lado
	ld ix,0c200h		;995f   ; 0xC200: la ficha de la nave
	ld a,(ix+004h)		;9963   ; Ocho a la derecha de su X
	add a,008h		;9966
	ld l,a			;9968
	ld a,(ix+006h)		;9969
	ld h,a			;996c
	and 007h		;996d   ; Los tres bits bajos de la Y: si esta a caballo de dos filas
	cp 004h		;996f   ; Los tres bits bajos de la Y
	push af			;9971   ; A caballo de dos filas
	call casilla_a_direccion_de_ram		;9972
	ex de,hl			;9975   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop af			;9976
	jr nc,L_997D		;9977
	call L_9984		;9979
	ret c			;997c
L_997D:
	inc de			;997d
	call L_9984		;997e
	ret c			;9981
	xor a			;9982
	ret			;9983
L_9984:
	ld a,(de)			;9984   ; La casilla del mapa
	and a			;9985
	ret z			;9986
	cp 077h		;9987
	ret c			;9989
	ld c,a			;998a   ; El caracter se guarda en C
	ld a,(0c061h)		;998b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sub 003h		;998e
	jr z,pared_de_la_fase_4		;9990
	dec a			;9992
	jr z,pared_de_la_fase_5		;9993
	xor a			;9995
	ret			;9996
pared_de_la_fase_1:		; Solo los caracteres 0xA2 y 0xA5
	ld a,c			;9997   ; El caracter 0xA2...
	cp 0a2h		;9998
	scf			;999a
	ret z			;999b
	cp 0a5h		;999c   ; ...y el 0xA5
	scf			;999e   ; El caracter 0xA5
	ret z			;999f   ; Ninguno mas
	xor a			;99a0
	ret			;99a1
pared_de_la_fase_4:		; Del 0xA1 al 0xBB
	ld a,c			;99a2
	sub 0a1h		;99a3
	cp 01bh		;99a5
	ret			;99a7
pared_de_la_fase_3:		; Del 0xA1 al 0xA5
	ld a,c			;99a8
	sub 0a1h		;99a9
	cp 005h		;99ab
	ret			;99ad
pared_de_la_fase_5:		; Del 0xBA al 0xC5
	ld a,c			;99ae
	sub 0bah		;99af
	cp 00ch		;99b1
	ret			;99b3
es_casilla_especial:		; En las fases 2, 7 y de la 9 en adelante hay caracteres que no son pared pero cuentan: devuelve cual en C
	ld a,(0c061h)		;99b4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC061: la fase
	cp 002h		;99b7   ; La fase 2 lleva un grupo
	jr z,L_99C5		;99b9
	cp 007h		;99bb
	jr z,L_99D2		;99bd
	cp 009h		;99bf
	jr nc,L_99C5		;99c1
	xor a			;99c3
	ret			;99c4
L_99C5:
	ld a,(0c151h)		;99c5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con el jefe en pantalla, no
	and a			;99c8
	ret nz			;99c9
	ld c,005h		;99ca   ; El grupo 5: los caracteres 0x44 y 0x45
	ld a,(de)			;99cc
	sub 044h		;99cd
	cp 001h		;99cf
	ret			;99d1
L_99D2:
	ld c,004h		;99d2   ; Y el grupo 4: del 0x61 al 0x63
	ld a,(de)			;99d4
	sub 061h		;99d5
	cp 002h		;99d7
	ret			;99d9

; ----------------------------------------------------------------------
; EL DIBUJO DE LA NAVE SALE DE LO QUE SE ESTA PULSANDO
; La nave no tiene animacion: su dibujo es una funcion de los dos bits
; bajos del mando -arriba y abajo-, que indexan una tabla de fichas de
; cuatro bytes. Y hay tres tablas distintas segun con quien se juegue: la
; normal, y otras dos que solo se usan si 0xF0F4 esta puesto, o sea si al
; arrancar se encontro el otro cartucho de Konami en la maquina.
; ----------------------------------------------------------------------
coloca_la_nave:		; Pone la ficha de sprite de la nave: la posicion, y el dibujo que le toque a lo que se este pulsando
	ld a,(0c1c0h)		;99da   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;99dd
	ret nz			;99de
	ld a,(0c200h)		;99df   ; 0xC200 a cero o en negativo: no hay nave
	or a			;99e2
	ret z			;99e3
	jp m,pasa_al_estado_siguiente_de_la_nave		;99e4
	ld a,(0c1d0h)		;99e7   ; Con explosion en marcha, la posicion sale de 0xC1D3
	and a			;99ea
	jr z,L_99F9		;99eb
	ld de,(0c1d3h)		;99ed
	ld hl,0c205h		;99f1
	call suma_de_a_la_palabra		;99f4
	jr L_9A11		;99f7
L_99F9:
	call velocidad_del_mando		;99f9   ; La velocidad del mando, los escalones y la posicion nueva
	call por_los_escalones_de_velocidad		;99fc
	ld hl,0c203h		;99ff   ; Los topes de la pantalla
	call suma_de_a_la_palabra		;9a02   ; La posicion nueva
	call topa_la_y_de_la_nave		;9a05
	inc l			;9a08
	ld d,b			;9a09
	ld e,c			;9a0a
	call suma_de_a_la_palabra		;9a0b
	call topa_la_x_de_la_nave		;9a0e
L_9A11:
	ld a,(0d1f4h)		;9a11   ; 0xC000: con el otro cartucho puesto, otras tablas
	or a			;9a14
	ld hl,09a68h		;9a15
	jr z,L_9A26		;9a18
	ld a,(0c002h)		;9a1a   ; Y el bit 7 de 0xC002 elige entre las dos
	add a,a			;9a1d
	ld hl,09aaah		;9a1e
	jr nc,L_9A26		;9a21
	ld hl,09aech		;9a23
L_9A26:
	ld a,(0c200h)		;9a26   ; 0xC200: el estado de la nave
	call dame_palabra		;9a29
	ex de,hl			;9a2c
	ld de,0c207h		;9a2d
	ld bc,0c009h		;9a30   ; 0xC009 es el mando; en pausa, 0xC10D
	ld a,(0c10bh)		;9a33
	rra			;9a36
	jr nc,L_9A3C		;9a37
	ld bc,0c10dh		;9a39
L_9A3C:
	ld a,(bc)			;9a3c
	and 003h		;9a3d   ; Los dos bits bajos: arriba y abajo
	cp 003h		;9a3f
	jp nz,L_9A45		;9a41
	xor a			;9a44
L_9A45:
	add a,a			;9a45   ; Por cuatro: cuatro bytes por ficha
	add a,a			;9a46
	ex af,af'			;9a47
	ld a,(0c200h)		;9a48
	dec a			;9a4b
	jp z,L_9A5B		;9a4c
	ld a,(0c003h)		;9a4f   ; Con la nave recien salida, parpadea cada cuatro cuadros
	and 004h		;9a52   ; Un bit del contador: parpadea
	jp z,L_9A5B		;9a54   ; Uno de cada cuatro cuadros
	ex af,af'			;9a57
	add a,00ch		;9a58
	ex af,af'			;9a5a
L_9A5B:
	ex af,af'			;9a5b
	add a,l			;9a5c
	ld l,a			;9a5d
	jr nc,L_9A61		;9a5e
	inc h			;9a60
L_9A61:
	ldi		;9a61   ; Los cuatro bytes de la ficha de sprite
	ldi		;9a63
	ldi		;9a65
	ldi		;9a67
	ret			;9a69

; ----------------------------------------------------------------------
; DATOS tabla_99E3 (tramo): Sesenta y seis bytes que lee 0x9990 del cartucho.
;   0x9a6a..0x9aaa  (64 bytes)  de 0x9a68..0x9aaa (66 bytes)
DATA_tabla_99E3_9A6A:
	defb 070h,09ah,07ch,09ah,094h,09ah,000h,00fh,004h,008h,010h,00fh,014h,005h,008h,00fh	; 9a6a  p.|.............
	defb 00ch,008h,000h,00fh,03ch,006h,000h,00fh,03ch,006h,008h,00fh,034h,006h,000h,00fh	; 9a7a  ....<...<...4...
	defb 040h,009h,000h,00fh,040h,009h,008h,00fh,038h,009h,000h,00fh,02ch,00fh,000h,00fh	; 9a8a  @...@...8...,...
	defb 02ch,00fh,008h,00fh,024h,00fh,000h,00fh,030h,007h,000h,00fh,030h,007h,008h,00fh	; 9a9a  ,...$...0...0...

; ----------------------------------------------------------------------
; DATOS tabla_9A25: Sesenta y seis bytes que lee 0x9999 del cartucho.
;   0x9aaa..0x9aec  (66 bytes)
DATA_tabla_9A25:
	defb 028h,007h,0b2h,09ah,0beh,09ah,0d6h,09ah,000h,007h,004h,00bh,000h,007h,004h,00bh	; 9aaa  (...............
	defb 000h,007h,004h,00bh,008h,007h,03ch,00bh,008h,007h,03ch,00bh,008h,007h,034h,00bh	; 9aba  ......<...<...4.
	defb 008h,007h,040h,00fh,008h,007h,040h,00fh,008h,007h,038h,00fh,008h,007h,02ch,00bh	; 9aca  ..@...@...8...,.
	defb 008h,007h,02ch,00bh,008h,007h,024h,00bh,008h,007h,030h,00fh,008h,007h,030h,00fh	; 9ada  ..,...$...0...0.
	defb 008h,007h	; 9aea

; ----------------------------------------------------------------------
; DATOS tabla_9A67: Sesenta y ocho bytes que lee 0x999E del cartucho.
;   0x9aec..0x9b30  (68 bytes)
DATA_tabla_9A67:
	defb 028h,00fh,0f4h,09ah,000h,09bh,018h,09bh,000h,00dh,004h,00bh,000h,00dh,004h,00bh	; 9aec  (...............
	defb 000h,00dh,004h,00bh,008h,00dh,03ch,00bh,008h,00dh,03ch,00bh,008h,00dh,034h,00bh	; 9afc  ......<...<...4.
	defb 008h,00dh,040h,00fh,008h,00dh,040h,00fh,008h,00dh,038h,00fh,008h,00dh,02ch,00bh	; 9b0c  ..@...@...8...,.
	defb 008h,00dh,02ch,00bh,008h,00dh,024h,00bh,008h,00dh,030h,00fh,008h,00dh,030h,00fh	; 9b1c  ..,...$...0...0.
	defb 008h,00dh,028h,00fh	; 9b2c

; ======================================================================
; CODIGO 0x9b30..0x9b92  (98 bytes)
; ======================================================================


topa_la_x_de_la_nave:		; La X se queda entre 0x08 y 0xD8
	cp 008h		;9b30   ; Por la izquierda, 0x08
	jp nc,L_9B37		;9b32   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,008h		;9b35
L_9B37:
	cp 0d9h		;9b37   ; Y por la derecha, 0xD8
	jp c,L_9B3E		;9b39
	ld a,0d8h		;9b3c
L_9B3E:
	ld (hl),a			;9b3e
	ret			;9b3f
topa_la_y_de_la_nave:		; La Y se queda entre 0x13 y 0xB5, salvo en las fases 2, 6 y de la 9 en adelante, que empiezan en 0x10
	add a,010h		;9b40
	ex af,af'			;9b42
	ld a,(0c061h)		;9b43   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las fases 2, 6 y de la 9 en adelante llevan otro techo
	cp 002h		;9b46   ; Las fases 2, 6 y de la 9 en adelante
	jp z,L_9B68		;9b48
	cp 006h		;9b4b
	jp z,L_9B68		;9b4d
	cp 009h		;9b50
	jp nc,L_9B68		;9b52
	ex af,af'			;9b55
	cp 013h		;9b56   ; Por arriba, 0x13
	jp nc,L_9B5D		;9b58
	ld a,013h		;9b5b
L_9B5D:
	cp 0b6h		;9b5d   ; Y por abajo, 0xB5
	jp c,L_9B64		;9b5f
	ld a,0b5h		;9b62
L_9B64:
	sub 010h		;9b64
	ld (hl),a			;9b66
	ret			;9b67
L_9B68:
	ex af,af'			;9b68
	cp 010h		;9b69   ; En las otras fases, el techo es 0x10
	jp nc,L_9B70		;9b6b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,010h		;9b6e
L_9B70:
	jp L_9B5D		;9b70
suma_de_a_la_palabra:		; Suma DE a la palabra de 16 bits que hay en HL
	ld a,(hl)			;9b73   ; El byte bajo...
	add a,e			;9b74
	ld (hl),a			;9b75
	inc l			;9b76
	ld a,(hl)			;9b77   ; ...y el alto con el acarreo
	adc a,d			;9b78
	ld (hl),a			;9b79
	ret			;9b7a

; ----------------------------------------------------------------------
; LAS DIECISEIS DIRECCIONES DEL MANDO, EN UNA TABLA
; Los cuatro bits de direccion del mando no se leen uno a uno: los dieciseis
; valores posibles indexan la tabla de 0x9B92, cuatro bytes cada uno, y de
; ahi salen las dos velocidades de la nave ya hechas. Asi las diagonales no
; cuestan ni una instruccion mas que las rectas.
; ----------------------------------------------------------------------
velocidad_del_mando:		; Los cuatro bits de direccion indexan la tabla de 0x9B92: de ahi salen las dos velocidades de la nave
	ld a,(0c009h)		;9b7b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los cuatro bits de direccion
	and 00fh		;9b7e
	add a,a			;9b80   ; Por cuatro: cuatro bytes por direccion
	add a,a			;9b81
	ld hl,09b92h		;9b82
	add a,l			;9b85
	ld l,a			;9b86
	jr nc,L_9B8A		;9b87
	inc h			;9b89
L_9B8A:
	ld e,(hl)			;9b8a   ; La velocidad vertical...
	inc hl			;9b8b
	ld d,(hl)			;9b8c
	inc hl			;9b8d
	ld c,(hl)			;9b8e   ; ...y la horizontal
	inc hl			;9b8f
	ld b,(hl)			;9b90
	ret			;9b91

; ----------------------------------------------------------------------
; DATOS velocidades_del_mando: Dieciseis fichas de cuatro bytes, una por cada
;   combinacion de los cuatro bits de direccion del mando: las dos velocidades
;   de 16 bits con las que se mueve la nave. Las lee 0x9AFD del cartucho.
;   0x9b92..0x9bd2  (64 bytes)
DATA_velocidades_del_mando:
	defb 000h,000h,000h,000h	; 9b92
	defb 080h,0ffh,000h,000h	; 9b96
	defb 080h,000h,000h,000h	; 9b9a
	defb 000h,000h,000h,000h	; 9b9e
	defb 000h,000h,080h,0ffh	; 9ba2
	defb 080h,0ffh,080h,0ffh	; 9ba6
	defb 080h,000h,080h,0ffh	; 9baa
	defb 000h,000h,080h,0ffh	; 9bae
	defb 000h,000h,080h,000h	; 9bb2
	defb 080h,0ffh,080h,000h	; 9bb6
	defb 080h,000h,080h,000h	; 9bba
	defb 000h,000h,080h,000h	; 9bbe
	defb 000h,000h,000h,000h	; 9bc2
	defb 080h,0ffh,000h,000h	; 9bc6
	defb 080h,000h,000h,000h	; 9bca
	defb 000h,000h,000h,000h	; 9bce

; ======================================================================
; CODIGO 0x9bd2..0x9c57  (133 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA VELOCIDAD DE LA NAVE ES UNA SUMA REPETIDA
; La mejora de velocidad no multiplica: coge la velocidad de una unidad y
; la SUMA a si misma tantas veces como escalones lleve (0xE202, topado en
; siete) mas tres. Ocho escalones de velocidad, y ni una multiplicacion.
; ----------------------------------------------------------------------
por_los_escalones_de_velocidad:		; Suma las dos velocidades a si mismas 3 + (0xC202) veces: eso es la mejora de velocidad
	ld a,(0c202h)		;9bd2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC202: los escalones de velocidad
	cp 008h		;9bd5   ; Siete como mucho
	jp c,L_9BDC		;9bd7
	ld a,007h		;9bda
L_9BDC:
	add a,003h		;9bdc   ; Mas tres: la velocidad de partida
	ld h,a			;9bde
	ex af,af'			;9bdf
	ld a,h			;9be0
	ld l,c			;9be1
	ld h,b			;9be2
L_9BE3:
	add hl,bc			;9be3   ; La velocidad horizontal, sumada a si misma
	dec a			;9be4   ; Los escalones mas tres
	jp nz,L_9BE3		;9be5
	ld c,l			;9be8
	ld b,h			;9be9
	ld l,e			;9bea
	ld h,d			;9beb
	ex af,af'			;9bec
L_9BED:
	add hl,de			;9bed   ; Y la de Y
	dec a			;9bee   ; Y la vertical
	jp nz,L_9BED		;9bef   ; La vertical, ya multiplicada
	ld e,l			;9bf2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld d,h			;9bf3
	ret			;9bf4
acaba_la_partida:		; Copia 0xC130 a 0xC06B y apaga el aviso de 0xC05F
	ld a,(0c130h)		;9bf5
	ld (0c06bh),a		;9bf8
	xor a			;9bfb
	ld (0c05fh),a		;9bfc
	ret			;9bff
mata_la_nave:		; Deja 0xFF en la nave y en sus dos opciones y pone los escalones de velocidad a cero
	ld hl,0c200h		;9c00
	ld a,(hl)			;9c03
	or a			;9c04
	ret m			;9c05
	ld de,00020h		;9c06   ; Treinta y dos bytes: la ficha siguiente
	ld b,003h		;9c09   ; La nave y sus dos opciones
L_9C0B:
	ld (hl),0ffh		;9c0b
	add hl,de			;9c0d
	djnz L_9C0B		;9c0e
	xor a			;9c10
	ld (0c202h),a		;9c11   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC202 a cero: se pierde la velocidad
	jr monta_la_ficha_de_la_nave		;9c14
pasa_al_estado_siguiente_de_la_nave:		; Baja el contador y, al agotarse, sube el estado; pasado el 4 se acaba la partida
	ld hl,0c201h		;9c16
	dec (hl)			;9c19   ; 0xC201: los cuadros que quedan en este estado
	ret nz			;9c1a
	inc l			;9c1b
	inc (hl)			;9c1c
	ld a,(hl)			;9c1d
	cp 004h		;9c1e   ; Cuatro estados
	jr nc,acaba_la_partida		;9c20
monta_la_ficha_de_la_nave:		; Saca de la tabla de 0x9C57 los cuadros que dura el estado y la ficha de sprite de la nave y de sus dos opciones
	ld hl,09c57h		;9c22   ; La tabla de 0x9C57, indexada por el estado
	call dame_palabra		;9c25   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ex de,hl			;9c28
	ld a,(hl)			;9c29
	ld (0c201h),a		;9c2a   ; Los cuadros que dura
	inc hl			;9c2d
	ld de,0c207h		;9c2e
	ldi		;9c31   ; Los cuatro bytes de la ficha
	ldi		;9c33
	ldi		;9c35
	ldi		;9c37
	ld de,0c224h		;9c39   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y las dos opciones, 0xC224 y 0xC244
	call monta_la_opcion		;9c3c
	ld de,0c244h		;9c3f
monta_la_opcion:		; La opcion va en la fila de la nave y en su columna mas el desplazamiento de la tabla
	ld a,(0c204h)		;9c42   ; La fila de la nave
	ld (de),a			;9c45
	inc e			;9c46
	inc e			;9c47
	ld a,(0c206h)		;9c48   ; Y su columna mas el desplazamiento
	add a,(hl)			;9c4b
	ld (de),a			;9c4c
	ld a,006h		;9c4d   ; Seis bytes mas alla, el patron y el color
	add a,e			;9c4f
	ld e,a			;9c50
	inc hl			;9c51
	ldi		;9c52
	ldi		;9c54
	ret			;9c56

; ----------------------------------------------------------------------
; DATOS tabla_9BD2: Cuarenta y un bytes que lee 0x9C22. (con sus punteros
;   recolocados)
;   0x9c57..0x9c80  (41 bytes)
DATA_tabla_9BD2:
	defb 075h,09ch,05fh,09ch,06ah,09ch,075h,09ch,014h,05ch,009h,060h,00fh,0f8h,058h,006h	; 9c57  u._.j.u..\.`..X.
	defb 008h,074h,006h,00ah,050h,009h,054h,00fh,0f8h,04ch,006h,008h,070h,006h,00ah,064h	; 9c67  .t..P.T..L..p..d
	defb 006h,068h,009h,000h,06ch,00fh,000h,06ch,00fh	; 9c77  .h..l..l.

; ======================================================================
; CODIGO 0x9c80..0x9d3f  (191 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA COLA DE LA OPCION SE RELLENA CON LA PILA
; Las opciones siguen a la nave con retraso: hay que guardar sus dieciseis
; ultimas posiciones. Al crearlas, esa cola se rellena de golpe con la
; posicion actual, y para eso el cartucho hace algo que no se ve todos los
; dias: apunta el PUNTERO DE PILA a la cola (`ld sp,hl`), da ocho `push bc`
; seguidos -dieciseis bytes en dieciseis instrucciones- y devuelve el SP,
; todo con las interrupciones cerradas para que nadie use la pila mientras.
; ----------------------------------------------------------------------
monta_una_opcion:		; Copia a la ficha de la opcion la posicion de la nave y rellena su cola de posiciones con `push`
	ld a,(0c20bh)		;9c80   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC20B: cuantas opciones hay
	dec a			;9c83
	ld hl,0c204h		;9c84   ; Con una, la posicion sale de la nave; con dos, de la primera opcion
	ld de,0c220h		;9c87
	jr z,L_9C92		;9c8a
	ld hl,0c224h		;9c8c
	ld de,0c240h		;9c8f
L_9C92:
	ld a,001h		;9c92
	ld (de),a			;9c94
	ld c,(hl)			;9c95   ; La X y la Y
	inc l			;9c96   ; La X y la Y
	inc l			;9c97   ; La Y
	ld b,(hl)			;9c98
	ld a,004h		;9c99
	add a,e			;9c9b
	ld e,a			;9c9c
	ld a,c			;9c9d
	ld (de),a			;9c9e
	inc e			;9c9f
	inc e			;9ca0
	ld a,b			;9ca1
	ld (de),a			;9ca2
	ld a,005h		;9ca3
	add a,e			;9ca5
	ld e,a			;9ca6
	ex de,hl			;9ca7
	ld (hl),000h		;9ca8   ; El patron 0x44 y el color 0x0A
	inc l			;9caa   ; El patron 0x44
	ld (hl),044h		;9cab
	inc l			;9cad
	ld (hl),00ah		;9cae
	ld a,013h		;9cb0
	add a,l			;9cb2
	ld l,a			;9cb3
	ld iy,00000h		;9cb4   ; Se guarda el puntero de pila...
	add iy,sp		;9cb8
	di			;9cba
	ld sp,hl			;9cbb   ; ...se apunta a la cola...
	ld a,008h		;9cbc
L_9CBE:
	push bc			;9cbe   ; ...ocho `push`: dieciseis bytes de una tacada...
	dec a			;9cbf
	jr nz,L_9CBE		;9cc0
	ld sp,iy		;9cc2   ; ...y se devuelve
	ei			;9cc4
	ret			;9cc5
corre_las_opciones:		; Cada dos cuadros mete la posicion de la nave en la cola y las opciones van saliendo por el otro extremo
	ld a,(0c1c0h)		;9cc6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;9cc9
	ret nz			;9cca
	ld a,(0c200h)		;9ccb
	dec a			;9cce
	ret m			;9ccf
	ld a,(0c20bh)		;9cd0   ; Sin opciones, tampoco
	or a			;9cd3   ; Sin opciones, no
	ret z			;9cd4
	exx			;9cd5
	ld b,a			;9cd6
	exx			;9cd7
	call anima_las_opciones		;9cd8
	exx			;9cdb
	ld a,(0c009h)		;9cdc   ; Con el mando quieto o en diagonal justa, la cola no avanza
	and 00fh		;9cdf   ; Los cuatro bits de direccion
	ret z			;9ce1   ; Con el mando quieto, la cola no avanza
	cp 003h		;9ce2
	ret z			;9ce4
	cp 00ch		;9ce5
	ret z			;9ce7
	cp 00fh		;9ce8
	ret z			;9cea
	dec b			;9ceb   ; Con dos opciones, las dos
	jr z,corre_una_cola		;9cec   ; Ni en diagonal justa
	call corre_una_cola		;9cee   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,0c250h		;9cf1
	ld de,0c244h		;9cf4
	jr L_9CFF		;9cf7
corre_una_cola:		; Empuja la posicion nueva por delante y corre los dieciseis bytes de la cola
	ld hl,0c230h		;9cf9
	ld de,0c224h		;9cfc
L_9CFF:
	push hl			;9cff   ; La posicion nueva, por delante
	ldi		;9d00
	inc e			;9d02
	ldi		;9d03
	pop de			;9d05
	ld bc,0000eh		;9d06   ; Catorce bytes: el resto de la cola
	ldir		;9d09
	ld a,l			;9d0b   ; Y la de hace dieciseis cuadros, al final
	sub 03ch		;9d0c   ; 0x3C bytes atras
	ld l,a			;9d0e
	ldi		;9d0f
	inc l			;9d11
	ldi		;9d12
	ret			;9d14
anima_las_opciones:		; Cada dos cuadros avanza el dibujo de las opciones, cuatro en redondo, de la tabla de 0x9D3F
	ld b,a			;9d15
	ld hl,0c182h		;9d16   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC182: uno de cada dos cuadros
	inc (hl)			;9d19
	ld a,(hl)			;9d1a
	cp 002h		;9d1b
	ret c			;9d1d
	ld (hl),000h		;9d1e
	inc l			;9d20
	inc (hl)			;9d21   ; 0xC183: por que dibujo van
	dec b			;9d22   ; Con dos opciones, las dos
	jr z,L_9D2B		;9d23
	ld de,0c24ch		;9d25   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_9D2E		;9d28
L_9D2B:
	ld de,0c22ch		;9d2b
L_9D2E:
	ld hl,09d3fh		;9d2e
	ld a,(0c183h)		;9d31
	and 003h		;9d34   ; Cuatro dibujos en redondo
	add a,a			;9d36
	call suma_a_a_hl		;9d37
	ldi		;9d3a
	ldi		;9d3c
	ret			;9d3e

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_opcion: Cuatro parejas (patron, color) con las que
;   parpadea la opcion. Las lee 0x9CA9 del cartucho.
;   0x9d3f..0x9d47  (8 bytes)
DATA_dibujos_de_la_opcion:
	defb 044h,00ah	; 9d3f
	defb 044h,009h	; 9d41
	defb 048h,008h	; 9d43
	defb 048h,006h	; 9d45

; ======================================================================
; CODIGO 0x9d47..0x9e53  (268 bytes)
; ======================================================================


suelta_el_disparo:		; 0xC180 a cero: el boton se ha soltado
	ld (hl),000h		;9d47
	ret			;9d49
mira_si_se_dispara:		; Con el boton recien pulsado, o mantenido quince cuadros, dispara la nave y sus dos opciones
	ld a,(0c1c0h)		;9d4a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;9d4d
	ret nz			;9d4e
	ld a,(0c200h)		;9d4f   ; Ni con la nave muerta
	dec a			;9d52
	ret m			;9d53
	ld hl,0c180h		;9d54
	ld a,(0c008h)		;9d57   ; El bit 4 de lo recien pulsado: el disparo
	and 010h		;9d5a
	jr nz,disparan_los_tres		;9d5c
	ld a,(0c009h)		;9d5e   ; Y el bit 4 del mando: mantenido
	and 010h		;9d61
	jr z,suelta_el_disparo		;9d63
	inc (hl)			;9d65
	ld a,(hl)			;9d66
	cp 00fh		;9d67   ; Quince cuadros seguidos y se dispara solo
	ret c			;9d69
disparan_los_tres:		; La nave y sus dos opciones, de 0x20 en 0x20 bytes
	call suelta_el_disparo		;9d6a
	ld iy,0c200h		;9d6d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC200: la nave
	ld de,00300h		;9d71   ; Tres fichas
L_9D74:
	exx			;9d74   ; La ficha que toque
	ld a,(iy+000h)		;9d75
	or a			;9d78
	call nz,dispara_esta_ficha		;9d79
	ld bc,00020h		;9d7c   ; Treinta y dos bytes: la siguiente
	add iy,bc		;9d7f
	exx			;9d81
	ld a,e			;9d82   ; Treinta y dos bytes: la siguiente
	add a,020h		;9d83
	ld e,a			;9d85
	dec d			;9d86
	jr nz,L_9D74		;9d87
	ret			;9d89
dispara_esta_ficha:		; Cuatro armas, una por byte: el disparo de siempre, el doble, el laser y el misil
	ld ix,0c200h		;9d8a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(ix+00ch)		;9d8e   ; El byte 12: el disparo normal
	or a			;9d91
	call nz,L_9DAB		;9d92
	ld a,(ix+00dh)		;9d95   ; El 13: el doble
	or a			;9d98
	call nz,dispara_el_doble		;9d99
	ld a,(ix+00eh)		;9d9c   ; El 14: el laser
	or a			;9d9f
	call nz,dispara_el_laser		;9da0
	ld a,(ix+00fh)		;9da3   ; Y el 15: el misil
	or a			;9da6
	call nz,dispara_el_misil		;9da7
	ret			;9daa
L_9DAB:
	dec a			;9dab
	jr z,dispara_el_normal		;9dac
	ld hl,0c260h		;9dae   ; Las nueve ranuras de disparo de 0xC260
	call hay_hueco_en_esta_tabla		;9db1   ; Las nueve ranuras
	jr z,L_9DDE		;9db4   ; Sin hueco, no
	ld hl,0c270h		;9db6
	call hay_hueco_en_esta_tabla		;9db9
	jr z,L_9DDE		;9dbc
	ret			;9dbe
marca_que_no_cabe:		; 0xC184 a uno: no queda hueco para el disparo doble
	ld a,001h		;9dbf
	jr L_9DC5		;9dc1
marca_que_si_cabe:		; 0xC184 a cero
	ld a,000h		;9dc3
L_9DC5:
	ld (0c184h),a		;9dc5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;9dc8
dispara_el_normal:		; Busca hueco entre las nueve ranuras y monta el disparo de siempre, ocho a la derecha y 0x10 por debajo
	ld hl,0c260h		;9dc9   ; Las nueve ranuras
	call hay_hueco_en_esta_tabla		;9dcc
	jr nz,marca_que_no_cabe		;9dcf
	push hl			;9dd1
	ld bc,00010h		;9dd2   ; Dieciseis bytes: la de al lado
	add hl,bc			;9dd5   ; Dieciseis bytes: la de al lado
	ld a,(hl)			;9dd6   ; Y la de al lado tambien libre
	or a			;9dd7
	pop hl			;9dd8
	jr nz,marca_que_no_cabe		;9dd9
	call marca_que_si_cabe		;9ddb
L_9DDE:
	ld (hl),001h		;9dde
	inc l			;9de0
	ld de,00810h		;9de1   ; Ocho a la derecha y 0x10 mas abajo
	call pon_la_posicion_del_disparo		;9de4
	and 0f8h		;9de7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La Y, cuadrada a ocho
	ld (hl),a			;9de9
	ld d,0f8h		;9dea   ; Velocidad 0xF8: hacia arriba
	call pon_la_x_cuadrada		;9dec
	ld a,001h		;9def   ; El sonido 1
	jp mira_si_hay_sonido		;9df1
dispara_el_doble:		; El disparo doble, que sale hacia arriba con velocidad 0x18
	ld a,(0c184h)		;9df4   ; Sin hueco para el, no
	or a			;9df7   ; Sin hueco, no se dispara
	ret nz			;9df8   ; Sin hueco, no
	ld hl,0c270h		;9df9
	call hay_hueco_en_esta_tabla		;9dfc
	ret nz			;9dff
	ld (hl),002h		;9e00
	inc l			;9e02
	ld de,00008h		;9e03
	call pon_la_posicion_del_disparo		;9e06
	inc l			;9e09
	ld (hl),018h		;9e0a   ; Velocidad 0x18 y color 0x0F
	inc l			;9e0c
	ld (hl),00fh		;9e0d
	ld a,002h		;9e0f   ; El sonido 2
	jp mira_si_hay_sonido		;9e11
dispara_el_laser:		; Monta el laser, que se queda pegado a la nave: guarda en su ficha el puntero a quien lo dispara
	ld hl,0c260h		;9e14   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call hay_hueco_en_esta_tabla		;9e17
	ret nz			;9e1a
	ld (hl),003h		;9e1b   ; Tipo 3: el laser
	inc l			;9e1d
	ld (hl),000h		;9e1e
	ld de,00810h		;9e20   ; Ocho a la derecha y 0x10 mas abajo
	call pon_la_posicion_del_disparo		;9e23
	and 0f8h		;9e26   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (hl),a			;9e28
	ld d,0fch		;9e29   ; Velocidad 0xFC
	call pon_la_x_cuadrada		;9e2b
	inc l			;9e2e
	inc l			;9e2f
	push iy		;9e30   ; Se guarda de quien es el laser
	pop bc			;9e32   ; Se guarda de quien es
	ld (hl),c			;9e33   ; Se guarda el puntero
	inc l			;9e34
	ld (hl),b			;9e35
	inc l			;9e36
	inc l			;9e37
	inc l			;9e38
	ld (hl),000h		;9e39
	inc l			;9e3b
	exx			;9e3c
	ld c,(ix+00eh)		;9e3d
	ld b,000h		;9e40
	ld hl,09e52h		;9e42
	add hl,bc			;9e45
	ld a,(hl)			;9e46
	exx			;9e47
	ld (hl),a			;9e48
	inc l			;9e49
	inc l			;9e4a
	inc l			;9e4b
	ld (hl),000h		;9e4c
	ld a,003h		;9e4e   ; El sonido 3
	jp mira_si_hay_sonido		;9e50

; ----------------------------------------------------------------------
; DATOS tabla_9DCD_9E53: parte (0x9DCE-0x9DD0 del cartucho) de tabla_9DCD:
;   Tres bytes que lee 0x9E42 con `ld hl,0x9DCD del cartucho`.
;   0x9e53..0x9e55  (2 bytes)
DATA_tabla_9DCD_9E53:
	defb 008h,00fh	; 9e53

; ======================================================================
; CODIGO 0x9e55..0x9eb1  (92 bytes)
; ======================================================================


dispara_el_misil:		; El misil va a la tabla de 0x2C0, con una ranura por cada dos fichas
	ld hl,0c2c0h		;9e55   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tabla de misiles de 0xC2C0
	exx			;9e58
	ld a,e			;9e59
	exx			;9e5a
	sra a		;9e5b   ; Una ranura por cada dos fichas
	add a,l			;9e5d   ; Con el primer byte a cero, hay hueco
	ld l,a			;9e5e
	jr nc,L_9E62		;9e5f
	inc h			;9e61
L_9E62:
	ld a,(hl)			;9e62
	or a			;9e63
	ret nz			;9e64
	ld (hl),004h		;9e65   ; Tipo 4: el misil
	inc l			;9e67
	ld de,00808h		;9e68
	call pon_la_posicion_del_disparo		;9e6b
	inc l			;9e6e
	ld (hl),020h		;9e6f   ; Patron 0x20 y color 0x0A
	inc l			;9e71
	ld (hl),00ah		;9e72
	ret			;9e74
hay_hueco_en_esta_tabla:		; Devuelve el primer hueco de la tabla que traiga HL, saltando por la ficha que toque
	exx			;9e75   ; El salto que toque
	ld a,e			;9e76
	exx			;9e77
	add a,l			;9e78
	ld l,a			;9e79
	jr nc,L_9E7D		;9e7a
	inc h			;9e7c
L_9E7D:
	ld a,(hl)			;9e7d   ; Con el primer byte a cero, la ranura esta libre
	or a			;9e7e
	ret			;9e7f
pon_la_posicion_del_disparo:		; Le pone al disparo la posicion de quien lo dispara mas el desplazamiento de DE
	ld a,(iy+004h)		;9e80   ; La X del que dispara
	add a,d			;9e83
	inc l			;9e84
	inc l			;9e85
	ld (hl),a			;9e86
	ld a,(iy+006h)		;9e87   ; Y su Y
	add a,e			;9e8a
	inc l			;9e8b
	inc l			;9e8c
	ld (hl),a			;9e8d
	ret			;9e8e
pon_la_x_cuadrada:		; La X del que dispara, cuadrada a cuatro y mas D
	ld a,(iy+004h)		;9e8f   ; La X del que dispara
	rra			;9e92
	and 003h		;9e93   ; Cuadrada a cuatro
	add a,d			;9e95
	inc l			;9e96
	ld (hl),a			;9e97
	ret			;9e98
corre_los_nueve_disparos:		; Las nueve ranuras de 0xC260, cada una por su tipo: cuatro salidas
	ld ix,0c260h		;9e99   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	exx			;9e9d
	ld b,009h		;9e9e   ; Nueve ranuras
L_9EA0:
	exx			;9ea0
	ld a,(ix+000h)		;9ea1
	dec a			;9ea4
	jp m,disparo_siguiente		;9ea5
	ld de,09eb9h		;9ea8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Se empuja 0x9EB9: al volver, sigue por ahi
	push de			;9eab
	push ix		;9eac
	call despachador		;9eae

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_9E29: Cuatro palabras pegadas detras del `call
;   0x4010` de 0x9E29 del cartucho. (con sus punteros recolocados)
;   0x9eb1..0x9eb9  (8 bytes)
DATA_tabla_del_despachador_9E29:
	defb 0c2h,09eh,0d4h,09eh,0ebh,09eh,065h,09fh	; 9eb1  ......e.

; ======================================================================
; CODIGO 0x9eb9..0xa01f  (358 bytes)
; ======================================================================


disparo_siguiente:		; Dieciseis bytes y vuelta al bucle de las nueve ranuras
	ld de,00010h		;9eb9   ; Dieciseis bytes: la ranura siguiente
	add ix,de		;9ebc   ; La ranura siguiente
	exx			;9ebe
	djnz $-31		;9ebf
	ret			;9ec1
corre_el_disparo_normal:		; Doce puntos a la derecha por cuadro; al salirse de la pantalla, se apaga
	pop hl			;9ec2
	ld a,004h		;9ec3
	add a,l			;9ec5
	ld l,a			;9ec6
	ld de,00c00h		;9ec7   ; 0x0C00: doce puntos por cuadro
L_9ECA:
	ld a,(hl)			;9eca   ; Doce puntos a la derecha
	add a,e			;9ecb
	ld (hl),a			;9ecc
	inc l			;9ecd
	ld a,(hl)			;9ece
	adc a,d			;9ecf
	jr c,apaga_el_disparo		;9ed0   ; Al salirse, se apaga
	ld (hl),a			;9ed2
	ret			;9ed3
corre_el_disparo_doble:		; Seis puntos hacia arriba y doce a la derecha
	pop hl			;9ed4   ; Se saca el retorno: el disparo no vuelve por aqui
	inc l			;9ed5
	inc l			;9ed6
	ld de,00600h		;9ed7   ; 0x0600 hacia arriba
	ld a,(hl)			;9eda   ; La Y menos seis
	sub e			;9edb   ; La Y menos seis
	ld (hl),a			;9edc   ; Y avanza doce
	inc l			;9edd
	ld a,(hl)			;9ede
	sbc a,d			;9edf
	jr c,apaga_el_disparo		;9ee0
	ld (hl),a			;9ee2
	inc l			;9ee3
	jr L_9ECA		;9ee4
apaga_el_disparo:		; La ranura queda libre
	ld (ix+000h),000h		;9ee6
	ret			;9eea
corre_el_laser:		; Se pega a quien lo dispara, va creciendo y se corta al llegar al mapa
	pop hl			;9eeb
	inc l			;9eec
	ld a,(hl)			;9eed
	dec a			;9eee
	jr z,el_laser_avanza		;9eef
	jp p,el_laser_se_encoge		;9ef1
	ld c,(ix+008h)		;9ef4   ; Los bytes 8 y 9: de quien es el laser
	ld b,(ix+009h)		;9ef7
	push bc			;9efa
	pop iy		;9efb
	ld de,00810h		;9efd   ; Ocho a la derecha y 0x10 mas abajo
	call pon_la_posicion_del_disparo		;9f00
	and 0f8h		;9f03   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (hl),a			;9f05
	ld d,0fch		;9f06   ; Velocidad 0xFC
	call pon_la_x_cuadrada		;9f08
	ld a,006h		;9f0b
	add a,l			;9f0d
	ld l,a			;9f0e
	ld b,004h		;9f0f   ; Cuatro pasos de crecimiento
L_9F11:
	inc (hl)			;9f11   ; El largo sube...
	inc l			;9f12
	dec (hl)			;9f13   ; ...y la cuenta baja
	jr z,el_laser_ya_esta_largo		;9f14
	dec l			;9f16
	djnz L_9F11		;9f17
	jr recorta_el_laser		;9f19
el_laser_ya_esta_largo:		; El byte 1 sube: pasa a la fase siguiente
	inc (ix+001h)		;9f1b
	jr recorta_el_laser		;9f1e
el_laser_avanza:		; Corre 0x20 puntos y, si el largo llega a cero, se apaga
	call corre_el_laser_veinte		;9f20   ; 0x20 puntos a la derecha
	jr c,apaga_el_disparo		;9f23   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call recorta_el_laser		;9f25
	ld a,(ix+00ch)		;9f28   ; Y si el largo llega a cero, se acabo
	or a			;9f2b
	ret nz			;9f2c
	jr apaga_el_disparo		;9f2d
el_laser_se_encoge:		; Corre y le quita cinco al largo; al agotarse, se va
	call corre_el_laser_veinte		;9f2f   ; 0x20 puntos a la derecha
	jr c,apaga_el_disparo		;9f32
	ld a,(ix+00ch)		;9f34   ; Cinco de largo menos
	sub 005h		;9f37
	jr c,apaga_el_disparo		;9f39
	inc a			;9f3b
	ld (ix+00ch),a		;9f3c
	ret			;9f3f
corre_el_laser_veinte:		; 0x20 puntos a la derecha
	ld a,004h		;9f40   ; Cuatro bytes mas alla: la X
	add a,l			;9f42
	ld l,a			;9f43
	ld a,020h		;9f44   ; 0x20 puntos
	add a,(hl)			;9f46
	ld (hl),a			;9f47
	ret			;9f48
recorta_el_laser:		; Si el laser se sale de la pantalla por arriba, se le acorta el largo justo lo que sobra
	ld a,(ix+00ch)		;9f49   ; El largo por ocho
	add a,a			;9f4c   ; El largo por ocho
	add a,a			;9f4d
	add a,a			;9f4e
	neg		;9f4f
	sub (ix+005h)		;9f51
	ret nc			;9f54
	neg		;9f55
	rra			;9f57   ; Lo que se sale, en casillas
	rra			;9f58   ; Lo que se sale, en casillas
	rra			;9f59   ; En valor absoluto
	and 01fh		;9f5a
	sub (ix+00ch)		;9f5c
	neg		;9f5f
	ld (ix+00ch),a		;9f61
	ret			;9f64
corre_el_misil:		; Va pegado al suelo: mira el mapa delante y debajo, y sube o baja segun lo que encuentre
	call parpadea_el_misil		;9f65
	pop hl			;9f68   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call posicion_del_misil		;9f69
	ld a,l			;9f6c
	add a,008h		;9f6d   ; Ocho a la derecha: lo que tiene delante
	ld l,a			;9f6f
	call choca_con_el_mapa		;9f70
	jr nc,baja_el_misil		;9f73
	call posicion_del_misil		;9f75
	ld a,h			;9f78   ; Y ocho por debajo
	add a,008h		;9f79   ; Ocho por debajo
	ld h,a			;9f7b   ; Ocho a la derecha
	ld a,l			;9f7c
	add a,008h		;9f7d
	ld l,a			;9f7f
	call choca_con_el_mapa		;9f80
	jr nc,sube_el_misil		;9f83   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call posicion_del_misil		;9f85
	ld a,h			;9f88
	add a,008h		;9f89
	ld h,a			;9f8b
	call choca_con_el_mapa		;9f8c   ; Si tambien choca ahi, el misil se estrella
	jp c,apaga_el_disparo		;9f8f
	jr anda_el_misil		;9f92
sube_el_misil:		; El suelo sube: el misil trepa el escalon
	call L_9FA9		;9f94
	jr anda_el_misil		;9f97
baja_el_misil:		; No hay suelo delante: el misil cae, mas deprisa si lleva la mejora doble
	ld a,(0c20fh)		;9f99   ; 0xC20F en dos: el misil mejorado cae mas rapido
	cp 002h		;9f9c
	ld de,00100h		;9f9e
	jr c,L_9FA6		;9fa1
	ld de,00180h		;9fa3
L_9FA6:
	call avanza_el_misil		;9fa6
L_9FA9:
	ld (ix+006h),020h		;9fa9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Dibujo 0x20: el misil cayendo
	ld a,(0c20fh)		;9fad
	cp 002h		;9fb0
	ld de,00400h		;9fb2
	jr c,L_9FBA		;9fb5
	ld de,00600h		;9fb7
L_9FBA:
	ld a,(ix+002h)		;9fba   ; Y avanza a la vez
	add a,e			;9fbd   ; Y avanza a la vez
	ld (ix+002h),a		;9fbe   ; La X sube
	ld a,(ix+003h)		;9fc1
	adc a,d			;9fc4
	cp 0a0h		;9fc5
	jp nc,apaga_el_disparo		;9fc7
	ld (ix+003h),a		;9fca
	ret			;9fcd
anda_el_misil:		; Va pegado al suelo, con dibujo 0x1C
	ld (ix+006h),01ch		;9fce   ; Dibujo 0x1C: el misil rodando
	ld a,(0c20fh)		;9fd2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 002h		;9fd5
	ld de,00400h		;9fd7
	jr c,avanza_el_misil		;9fda
	ld de,00600h		;9fdc
avanza_el_misil:		; Le suma DE a la X; si se sale de la pantalla, se apaga
	ld a,(ix+004h)		;9fdf   ; Le suma DE a la X
	add a,e			;9fe2
	ld (ix+004h),a		;9fe3
	ld a,(ix+005h)		;9fe6
	adc a,d			;9fe9
	jp c,apaga_el_disparo		;9fea   ; Al salirse, se apaga
	ld (ix+005h),a		;9fed
	ret			;9ff0
posicion_del_misil:		; La X y la Y del misil, en HL
	ld h,(ix+005h)		;9ff1
	ld l,(ix+003h)		;9ff4
	ret			;9ff7
parpadea_el_misil:		; El color alterna entre 0x0A y 0x0B cada dos cuadros
	ld hl,0c003h		;9ff8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Un bit del contador
	ld a,00ah		;9ffb   ; 0x0A o 0x0B segun el cuadro
	bit 1,(hl)		;9ffd   ; Un bit del contador
	jr z,L_A002		;9fff
	inc a			;a001
L_A002:
	ld (ix+007h),a		;a002
	ret			;a005
dibuja_los_disparos:		; 0xCC1A a uno: los disparos se pintan
	ld a,001h		;a006
	jr L_A00B		;a008
borra_los_disparos:		; 0xCC1A a cero: se borran
	xor a			;a00a
L_A00B:
	ld (0cc1ah),a		;a00b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld ix,0c260h		;a00e
	ld b,009h		;a012   ; Nueve ranuras
	push bc			;a014
	ld bc,0a029h		;a015   ; Se empuja 0xA029: al volver, sigue por ahi
	push bc			;a018
	ld a,(ix+000h)		;a019
	call despachador		;a01c

; ----------------------------------------------------------------------
; DATOS sin_rom_A01F: 1 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0xa01f..0xa020  (1 bytes)
DATA_sin_rom_A01F:
	defb 031h	; a01f

; ======================================================================
; CODIGO 0xa020..0xa02a  (10 bytes)
; ======================================================================


L_A020:
	and b			;a020
	ld (032a0h),a		;a021
	and b			;a024
	ld l,e			;a025   ; DISCO: cambia en datos tabla_del_despachador_9F97; en el cartucho, `ret / ld a,(0ec1ah) / and a`
	and b			;a026
	ld (001a0h),a		;a027

; ----------------------------------------------------------------------
; DATOS tabla_9FA4 (tramo): Ocho bytes que 0x9F90 del cartucho mete en BC con
;   `ld bc,0xA029`.
;   0xa02a..0xa031  (7 bytes)  de 0xa029..0xa031 (8 bytes)
DATA_tabla_9FA4_A02A:
	defb 010h,000h,0ddh,009h,0c1h,010h,0e3h	; a02a

; ======================================================================
; CODIGO 0xa031..0xa119  (232 bytes)
; ======================================================================


el_misil_no_choca:		; El misil no se mira contra el mapa: ya va pegado a el
	ret			;a031
mira_si_el_disparo_choca:		; Solo al borrar: si el disparo ha dado en el mapa, se apaga; y si la casilla era de las especiales, se rompe
	ld a,(0cc1ah)		;a032   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC1A: esto solo se hace en el paso de borrado
	and a			;a035
	ret nz			;a036
	ld h,(ix+005h)		;a037
	ld l,(ix+003h)		;a03a
	call choca_con_el_mapa_2		;a03d
	ret nc			;a040
	ld a,(ix+000h)		;a041   ; El misil se salta la casilla especial
	cp 004h		;a044
	jr z,L_A04D		;a046
	call es_casilla_especial		;a048
	jr c,rompe_la_casilla		;a04b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_A04D:
	ld hl,(0c151h)		;a04d   ; Con el jefe en pantalla, el disparo se traga sin sonar
	ld a,l			;a050
	and a			;a051
	jp z,apaga_el_disparo		;a052
	ld a,h			;a055
	and a			;a056
	jp nz,apaga_el_disparo		;a057
	ld a,006h		;a05a   ; El sonido 6: el disparo ha chocado
	call mira_si_hay_sonido		;a05c   ; El sonido 6
	jp apaga_el_disparo		;a05f
rompe_la_casilla:		; La casilla especial se borra del mapa y suena lo que diga su grupo
	xor a			;a062
	ld (de),a			;a063
	ld a,c			;a064
	call mira_si_hay_sonido		;a065
	jp apaga_el_disparo		;a068
mira_el_laser_contra_el_mapa:		; Solo al pintar: recorre las casillas que ocupa el laser y lo corta donde encuentre pared
	ld a,(0cc1ah)		;a06b   ; Solo en el paso de pintado
	and a			;a06e
	ret z			;a06f
	ld h,(ix+005h)		;a070
	ld l,(ix+003h)		;a073
	call casilla_a_direccion_de_ram		;a076   ; La casilla del mapa donde empieza
	ex de,hl			;a079
	ld a,(ix+00ch)		;a07a   ; El byte 12: cuantas casillas mide
	or a			;a07d
	ret z			;a07e
	ld b,a			;a07f
L_A080:
	call choca_en_esta_casilla		;a080
	jr nc,L_A090		;a083   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call es_casilla_especial		;a085
	jr nc,el_laser_se_corta		;a088
	xor a			;a08a
	ld (de),a			;a08b   ; La casilla, borrada
	ld a,c			;a08c
	call mira_si_hay_sonido		;a08d
L_A090:
	inc de			;a090   ; Y las que queden de la tira
	djnz L_A080		;a091
	ret			;a093
el_laser_se_corta:		; El laser choca con el mapa: se le recorta el largo y, si se queda en nada, se apaga
	ld (ix+001h),002h		;a094   ; El paso 2: el laser ya no crece
	ld a,(ix+00ch)		;a098   ; El byte 12: las casillas que mide
	inc b			;a09b
	sub b			;a09c
	jp c,apaga_el_disparo		;a09d   ; Sin casillas, el laser se apaga
	jp z,apaga_el_disparo		;a0a0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (ix+00ch),a		;a0a3
	ret			;a0a6
apunta_lo_que_ya_lleva:		; Deja en 0xC131 a 0xC136 que mejoras tiene ya la nave, para pintar el medidor
	ld hl,0c200h		;a0a7
	xor a			;a0aa
	ld b,a			;a0ab
	ld c,a			;a0ac
	ld d,a			;a0ad
	ld a,(hl)			;a0ae
	or a			;a0af
	ret z			;a0b0
	dec a			;a0b1
	ld (0c136h),a		;a0b2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC136: el escudo
	inc l			;a0b5
	inc l			;a0b6
	ld a,(hl)			;a0b7
	cp 008h		;a0b8   ; El byte 2 por encima de 8: ya lleva velocidad
	jr c,L_A0BD		;a0ba
	inc b			;a0bc
L_A0BD:
	ld a,b			;a0bd
	ld (0c131h),a		;a0be   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC131: la velocidad
	ld a,009h		;a0c1
	add a,l			;a0c3
	ld l,a			;a0c4
	ld a,(hl)			;a0c5
	cp 002h		;a0c6   ; El byte 11 en dos o mas: ya lleva misil
	jr c,L_A0CB		;a0c8
	inc c			;a0ca
L_A0CB:
	ld a,c			;a0cb
	ld (0c135h),a		;a0cc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC135: el misil
	inc l			;a0cf
	inc l			;a0d0
	ld a,(hl)			;a0d1
	ld (0c133h),a		;a0d2   ; 0xC133: el disparo doble
	inc l			;a0d5
	ld a,(hl)			;a0d6
	cp 002h		;a0d7   ; El byte 13 en dos o mas: ya lleva laser
	jr c,L_A0DC		;a0d9
	inc d			;a0db
L_A0DC:
	ld a,d			;a0dc
	ld (0c134h),a		;a0dd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC134: el laser
	inc l			;a0e0
	ld a,(hl)			;a0e1
	cp 002h		;a0e2   ; Y el byte 14: las opciones
	ld a,000h		;a0e4
	jr c,L_A0E9		;a0e6
	inc a			;a0e8
L_A0E9:
	ld (0c132h),a		;a0e9   ; DISCO: cambia en apunta_lo_que_ya_lleva; en el cartucho, `ld (0e132h),a / ret / ld a,(0e200h)`
	ret			;a0ec
coge_la_mejora:		; Con el boton, si la casilla elegida del medidor no esta ya puesta, se la lleva y suena el 0x14
	ld a,(0c200h)		;a0ed
	dec a			;a0f0
	ret m			;a0f1
	ld a,(0c008h)		;a0f2   ; El bit 5 de lo recien pulsado: el otro boton
	and 020h		;a0f5
	ret z			;a0f7
	ld a,(0c130h)		;a0f8   ; 0xC130: la casilla elegida
	or a			;a0fb
	ret z			;a0fc
	ld c,a			;a0fd
	ld b,000h		;a0fe
	ld hl,0c130h		;a100
	add hl,bc			;a103
	ld a,(hl)			;a104   ; Si esa mejora ya esta, no se hace nada
	and a			;a105
	ret nz			;a106
	xor a			;a107
	ld (0c130h),a		;a108   ; El medidor vuelve a cero
	ld hl,0a1d8h		;a10b
	push hl			;a10e
	ld a,014h		;a10f   ; El sonido 0x14
	call mira_si_hay_sonido		;a111
	ld a,c			;a114
	dec a			;a115
	call despachador		;a116

; ----------------------------------------------------------------------
; DATOS sin_rom_A119: 12 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0xa119..0xa125  (12 bytes)
DATA_sin_rom_A119:
	defb 025h,0a1h,02ah,0a1h,031h,0a1h,03ch,0a1h,046h,0a1h,050h,0a1h	; a119  %.*.1.<.F.P.

; ======================================================================
; CODIGO 0xa125..0xa173  (78 bytes)
; ======================================================================


mejora_velocidad:		; Un escalon mas de velocidad
	ld hl,0c202h		;a125   ; DISCO: cambia en datos tabla_del_despachador_A091; en el cartucho, `ld hl,0e202h / inc (hl) / ret`
	inc (hl)			;a128
	ret			;a129
mejora_misil:		; Sube el misil y sube la dificultad
	ld hl,0c20fh		;a12a
	inc (hl)			;a12d
	jp sube_la_dificultad		;a12e
mejora_doble:		; Deja el disparo doble y quita el laser
	xor a			;a131   ; 0xC20E a cero: se queda sin laser
	ld hl,0c20eh		;a132
	ld (hl),a			;a135
	inc a			;a136
	dec l			;a137
	ld (hl),a			;a138   ; Y 0xE20C y 0xE20D a uno: el doble puesto
	dec l			;a139
	ld (hl),a			;a13a
	ret			;a13b
mejora_laser:		; Deja el laser y quita el doble
	xor a			;a13c   ; 0xE20C y 0xE20D a cero: se queda sin doble
	ld hl,0c20ch		;a13d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),a			;a140
	inc l			;a141
	ld (hl),a			;a142
	inc l			;a143
	inc (hl)			;a144   ; Y 0xC20E arriba: el laser puesto
	ret			;a145
mejora_opcion:		; Una opcion mas y sube la dificultad
	ld hl,0c20bh		;a146   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc (hl)			;a149
	call monta_una_opcion		;a14a
	jp sube_la_dificultad		;a14d
mejora_escudo:		; 0xC200 a 3 y 0xC201 a 0x0A: el escudo puesto
	ld hl,0c200h		;a150   ; 0xC200 a tres y 0xC201 a 0x0A
	ld (hl),003h		;a153
	inc l			;a155
	ld (hl),00ah		;a156
	ld c,002h		;a158   ; Y 0x7170 sube la dificultad
	jp sube_la_dificultad		;a15a
clave_de_todo:		; HYPER y el nombre de la fase: escudo, velocidad, laser, misil y opcion, las cinco seguidas
	call pon_el_escudo		;a15d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las cinco de golpe: escudo...
	call sube_la_velocidad		;a160   ; ...velocidad, laser, misil...
	call L_A1AE		;a163
	call pon_el_misil		;a166
	call anade_una_opcion		;a169   ; ...y una opcion
	jr $+108		;a16c
clave_shield:		; Solo el escudo
	call pon_el_escudo		;a16e
	jr $+103		;a171

; ----------------------------------------------------------------------
; DATOS trozo_muerto: doce bytes que desensamblan como codigo (ld hl,0xC202 /
;   ld a,(hl) / cp 7 / ret nc / call / jr) y a los que no llega nadie: los
;   mismos que trozo_muerto_A0EE del cartucho (p03:A0EE), entre clave_shield y
;   clave_down
;   0xa173..0xa17f  (12 bytes)
DATA_trozo_muerto:
	defb 021h,002h,0c2h,07eh,0feh,007h,0d0h,0cdh,0a3h,0a1h,018h,059h	; a173  !..~.......Y

; ======================================================================
; CODIGO 0xa17f..0xa1a3  (36 bytes)
; ======================================================================


clave_down:		; 0xC202 a cero: le quita a la nave lo que 0xA1A8 le sube
	ld hl,0c202h		;a17f
	ld (hl),000h		;a182
	jr $+84		;a184
clave_laser:		; Solo el laser
	call L_A1AE		;a186
	jr $+79		;a189
clave_missile:		; Solo el misil
	call pon_el_misil		;a18b
	jr $+74		;a18e
clave_double:		; Solo el disparo doble
	call L_A1BF		;a190
	jr $+69		;a193
clave_option:		; Solo las opciones, hasta las dos que caben
	call anade_una_opcion		;a195
	jr $+64		;a198
pon_el_escudo:		; 0xC200 a 3 y 0xC201 a 0x0A: el escudo puesto
	ld hl,0c200h		;a19a
	ld (hl),003h		;a19d
	inc l			;a19f
	ld (hl),00ah		;a1a0
	ret			;a1a2

; ----------------------------------------------------------------------
; DATOS trozo_muerto_A11E: Cinco bytes que son `ld hl,0xE202 / inc (hl) /
;   ret`. El unico que los llama es el trozo muerto de 0xA0EE del cartucho,
;   asi que tampoco se ejecutan nunca. (con 1 bytes distintos del cartucho)
;   0xa1a3..0xa1a8  (5 bytes)
DATA_trozo_muerto_A11E:
	defb 021h,002h,0c2h,034h,0c9h	; a1a3

; ======================================================================
; CODIGO 0xa1a8..0xa42d  (645 bytes)
; ======================================================================


sube_la_velocidad:		; 0xC202 a uno
	ld hl,0c202h		;a1a8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),001h		;a1ab
	ret			;a1ad
L_A1AE:
	ld hl,0c20ch		;a1ae
	xor a			;a1b1
	ld (hl),a			;a1b2
	inc l			;a1b3
	ld (hl),a			;a1b4
	inc l			;a1b5
	ld (hl),002h		;a1b6   ; ...y 0xC20E a dos: el laser
	ret			;a1b8
pon_el_misil:		; 0xC20F a dos
	ld hl,0c20fh		;a1b9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),002h		;a1bc
	ret			;a1be
L_A1BF:
	ld hl,0c20ch		;a1bf
	ld a,001h		;a1c2
	ld (hl),a			;a1c4
	inc l			;a1c5
	ld (hl),a			;a1c6
	dec a			;a1c7
	inc l			;a1c8
	ld (hl),a			;a1c9   ; ...y 0xC20E a cero: el doble
	ret			;a1ca
anade_una_opcion:		; Sube 0xC20B hasta dos y, por cada una, llama a 0x9C80
	ld hl,0c20bh		;a1cb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;a1ce
	cp 002h		;a1cf   ; Dos opciones como mucho
	ret nc			;a1d1
	inc (hl)			;a1d2
	call monta_una_opcion		;a1d3
	jr anade_una_opcion		;a1d6
refresca_el_medidor:		; Vuelve a apuntar lo que lleva la nave y repinta el medidor
	call apunta_lo_que_ya_lleva		;a1d8
	jp pinta_el_medidor_de_mejoras		;a1db
sube_cuatro_fichas_vacias:		; Cuatro fichas apagadas: la nave no esta
	ld b,004h		;a1de
L_A1E0:
	call ficha_apagada		;a1e0
	djnz L_A1E0		;a1e3
	jr L_A248		;a1e5
sube_la_ficha_de_la_explosion:		; Con la nave muerta, las fichas salen de otro sitio
	inc l			;a1e7   ; Con la nave reventada, la ficha sale cuatro bytes mas alla
	inc l			;a1e8
	inc l			;a1e9
	inc l			;a1ea
	ldi		;a1eb   ; La fila y la columna de la explosion...
	inc l			;a1ed
	ldi		;a1ee
	ldi		;a1f0
	ldi		;a1f2
	ld hl,0c204h		;a1f4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...y el resto de la ficha, de la nave
	ldi		;a1f7
	inc l			;a1f9
	ldi		;a1fa
	inc l			;a1fc
	inc l			;a1fd
	ldi		;a1fe   ; Los dibujos y los colores
	ldi		;a200
	jr L_A23C		;a202
sube_las_fichas_de_la_nave:		; Copia al buffer de sprites las fichas de la nave, sus dos opciones y sus disparos
	ld de,0cc80h		;a204   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC80: el buffer de atributos de sprite
	ld hl,0c200h		;a207
	ld a,(hl)			;a20a   ; Con 0xC200 a cero no hay nave, y con el bit 7 esta reventada
	or a			;a20b
	jr z,sube_cuatro_fichas_vacias		;a20c
	jp m,sube_la_ficha_de_la_explosion		;a20e
	ld hl,0c204h		;a211
	ldi		;a214
	inc l			;a216
	ldi		;a217
	ldi		;a219
	ldi		;a21b
	ld hl,0c204h		;a21d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c200h)		;a220
	dec a			;a223   ; Con la nave en el estado 1, la ficha va tal cual
	jr z,L_A231		;a224
	ldi		;a226
	inc l			;a228
	ld a,(hl)			;a229
	add a,008h		;a22a   ; Y si no, ocho puntos mas abajo
	ld (de),a			;a22c
	inc e			;a22d
	inc l			;a22e
	jr L_A236		;a22f
L_A231:
	ldi		;a231
	inc l			;a233
	ldi		;a234
L_A236:
	inc l			;a236
	inc l			;a237
	ldi		;a238
	ldi		;a23a
L_A23C:
	ld hl,0c220h		;a23c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las dos opciones, 0xC220 y 0xC240
	call sube_la_ficha_de_la_opcion		;a23f
	ld hl,0c240h		;a242
	call sube_la_ficha_de_la_opcion		;a245
L_A248:
	ld hl,0c270h		;a248   ; Y las tablas de disparos: 0xC270, 0xC290, 0xC2B0...
	call sube_la_ficha_del_disparo		;a24b
	ld hl,0c290h		;a24e
	call sube_la_ficha_del_disparo		;a251
	ld hl,0c2b0h		;a254
	call sube_la_ficha_del_disparo		;a257
	ld hl,0c2c0h		;a25a
	ld b,003h		;a25d   ; Tres misiles
sube_los_tres_misiles:		; Los tres misiles de 0xC2C0; el hueco vacio se apaga
	ld a,(hl)			;a25f   ; Tres misiles, de ocho en ocho bytes
	or a			;a260
	jr z,misil_apagado		;a261
	inc l			;a263
	inc l			;a264
	inc l			;a265   ; Sin misil, ficha apagada
	ldi		;a266
	inc l			;a268
	ldi		;a269
	ldi		;a26b
	ldi		;a26d
	ld a,008h		;a26f   ; Ocho bytes: el siguiente
	call suma_a_a_hl		;a271
	djnz sube_los_tres_misiles		;a274   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret			;a276
misil_apagado:		; Ficha vacia y a por el siguiente
	call ficha_apagada		;a277
	ld a,010h		;a27a   ; Dieciseis bytes: el siguiente
	call suma_a_a_hl		;a27c
	djnz sube_los_tres_misiles		;a27f
	ret			;a281
sube_la_ficha_de_la_opcion:		; Si la opcion esta, su posicion, patron y color al buffer
	ld a,(hl)			;a282   ; Con la opcion puesta, su fila, su columna, su dibujo y su color
	or a			;a283
	jr z,ficha_apagada		;a284
	ld a,004h		;a286
	add a,l			;a288
	ld l,a			;a289
	ldi		;a28a
	inc l			;a28c   ; Cuatro bytes de ficha
	ldi		;a28d
	ld a,005h		;a28f
	add a,l			;a291
	ld l,a			;a292
	ldi		;a293
	ldi		;a295
	ret			;a297
sube_la_ficha_del_disparo:		; Solo los del tipo 2 -el doble- suben ficha de sprite
	ld a,(hl)			;a298   ; Los del tipo 2 -el doble- son los unicos que suben ficha
	cp 002h		;a299
	jr nz,ficha_apagada		;a29b
	inc l			;a29d
	inc l			;a29e
	inc l			;a29f
	ldi		;a2a0   ; Su fila y su columna
	inc l			;a2a2
	ldi		;a2a3
	ldi		;a2a5
	ldi		;a2a7
	ret			;a2a9
ficha_apagada:		; 0xE0 en la Y: el VDP no la dibuja
	ld a,0e0h		;a2aa   ; 0xE0 en la fila: el VDP no dibuja el sprite
	ld (de),a			;a2ac
	inc de			;a2ad
	inc de			;a2ae   ; Y los otros tres bytes, a cero
	inc de			;a2af
	inc de			;a2b0
	ret			;a2b1

; ----------------------------------------------------------------------
; EL LASER SE PINTA EN LA TABLA DE NOMBRES, NO CON SPRITES
; El disparo normal es un sprite, pero el laser no: es una TIRA DE
; CARACTERES escrita en el mapa. 0xA2B2 guarda lo que hay debajo -su
; casilla y su largo- y luego escribe la tira; 0xA27F del cartucho la borra devolviendo
; los caracteres. Por eso el laser puede tapar el terreno mientras pasa.
; ----------------------------------------------------------------------
guarda_lo_de_debajo_del_laser:		; Recorre las seis ranuras y, para el laser, se guarda donde empieza y cuantas casillas ocupa
	ld hl,0c260h		;a2b2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	exx			;a2b5
	ld b,006h		;a2b6   ; Seis ranuras
L_A2B8:
	exx			;a2b8
	push hl			;a2b9
	ld a,(hl)			;a2ba
	dec a			;a2bb   ; El tipo 1: el disparo normal
	jr z,guarda_lo_del_disparo		;a2bc
	sub 002h		;a2be   ; Y el 3: el laser
	jr z,guarda_lo_del_laser		;a2c0
L_A2C2:
	pop hl			;a2c2
	ld a,010h		;a2c3   ; Dieciseis bytes: la siguiente
	call suma_a_a_hl		;a2c5
	exx			;a2c8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	djnz L_A2B8		;a2c9
	ret			;a2cb
guarda_lo_del_disparo:		; La casilla donde cae, y el caracter que habia
	call casilla_del_disparo		;a2cc   ; La casilla donde cae el disparo...
	inc l			;a2cf
	inc l			;a2d0
	inc l			;a2d1
	ld a,(de)			;a2d2   ; ...y el caracter que habia alli
	ld (hl),a			;a2d3
	jr L_A2C2		;a2d4
guarda_lo_del_laser:		; Se apunta la casilla en los bytes 14 y 15 y copia la tira de caracteres que va a tapar
	push hl			;a2d6
	pop ix		;a2d7
	ld a,(ix+00ch)		;a2d9   ; El byte 12: cuantas casillas mide
	or a			;a2dc
	jr z,L_A2F5		;a2dd
	call casilla_del_disparo		;a2df
	ld (ix+00eh),e		;a2e2
	ld (ix+00fh),d		;a2e5
	ld a,00ch		;a2e8
	add a,l			;a2ea
	ld l,a			;a2eb
	ld c,(ix+00ch)		;a2ec
	ld b,000h		;a2ef
	ex de,hl			;a2f1
	ldir		;a2f2   ; Se copia lo que habia debajo
	ex de,hl			;a2f4
L_A2F5:
	jr L_A2C2		;a2f5
casilla_del_disparo:		; De la posicion del disparo sale su casilla en el mapa
	inc l			;a2f7   ; De la fila y la columna sale la casilla del mapa
	inc l			;a2f8
	inc l			;a2f9
	ld e,(hl)			;a2fa
	inc l			;a2fb
	inc l			;a2fc
	ld d,(hl)			;a2fd
	ex de,hl			;a2fe   ; 0x5837: la casilla que le toca
	call casilla_a_direccion_de_ram		;a2ff
	ex de,hl			;a302   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;a303
escribe_el_laser:		; Escribe en el mapa el caracter del disparo, y para el laser toda su tira
	ld hl,0c260h		;a304
	exx			;a307
	ld b,006h		;a308   ; Seis ranuras
L_A30A:
	exx			;a30a   ; El byte 1 dice de que es cada ranura
	push hl			;a30b
	ld a,(hl)			;a30c
	dec a			;a30d
	jr z,escribe_el_disparo		;a30e
	sub 002h		;a310
	jr z,escribe_la_tira_del_laser		;a312
L_A314:
	pop hl			;a314
	ld a,010h		;a315   ; Dieciseis bytes: la siguiente
	call suma_a_a_hl		;a317
	exx			;a31a
	djnz L_A30A		;a31b
	ret			;a31d
escribe_el_disparo:		; Un solo caracter en su casilla
	inc l			;a31e   ; La fila y la columna del disparo
	inc l			;a31f
	inc l			;a320
	ld e,(hl)			;a321
	inc l			;a322
	inc l			;a323
	ld d,(hl)			;a324
	ex de,hl			;a325
	call casilla_a_direccion_de_ram		;a326   ; De ahi sale su casilla en el mapa
	ex de,hl			;a329
	inc l			;a32a
	ld a,(hl)			;a32b   ; Y ahi se escribe su caracter
	ld (de),a			;a32c
	jr L_A314		;a32d
escribe_la_tira_del_laser:		; Repite el caracter del laser tantas casillas como mida
	push hl			;a32f
	pop ix		;a330
	ld a,(ix+00ch)		;a332   ; El byte 12: cuantas casillas
	or a			;a335
	jr z,L_A34A		;a336
	ld a,006h		;a338   ; Seis bytes mas alla: el caracter
	add a,l			;a33a
	ld l,a			;a33b
	ld a,(hl)			;a33c
	ld b,(ix+00ch)		;a33d
	ld e,(ix+00eh)		;a340   ; Los bytes 14 y 15: donde empieza la tira
	ld d,(ix+00fh)		;a343
L_A346:
	ld (de),a			;a346   ; El mismo caracter, tantas veces
	inc de			;a347
	djnz L_A346		;a348
L_A34A:
	jr L_A314		;a34a
devuelve_lo_de_debajo:		; Borra el disparo del mapa devolviendo el caracter que habia guardado, y el laser toda su tira
	ld hl,0c260h		;a34c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	exx			;a34f
	ld b,006h		;a350   ; Seis ranuras
L_A352:
	exx			;a352
	push hl			;a353
	ld a,(hl)			;a354
	dec a			;a355   ; El tipo 1: el disparo normal
	jr z,devuelve_lo_del_disparo		;a356
	sub 002h		;a358   ; Y el 3: el laser
	jr z,devuelve_lo_del_laser		;a35a
L_A35C:
	pop hl			;a35c
	ld a,010h		;a35d   ; Dieciseis bytes: la siguiente
	call suma_a_a_hl		;a35f
	exx			;a362
	djnz L_A352		;a363
	ret			;a365
devuelve_lo_del_disparo:		; El caracter guardado vuelve a su casilla
	inc l			;a366   ; La casilla que se habia apuntado...
	inc l			;a367
	inc l			;a368
	ld e,(hl)			;a369
	inc l			;a36a
	inc l			;a36b
	ld d,(hl)			;a36c
	ex de,hl			;a36d
	call casilla_a_direccion_de_ram		;a36e   ; ...y el caracter que habia debajo
	ex de,hl			;a371
	inc l			;a372
	inc l			;a373
	inc l			;a374
	ld a,(hl)			;a375   ; Vuelto a su sitio
	ld (de),a			;a376
	jr L_A35C		;a377
devuelve_lo_del_laser:		; Copia de vuelta la tira entera que el laser tapaba
	push hl			;a379
	pop ix		;a37a
	ld a,(ix+00ch)		;a37c   ; El byte 12: cuantas casillas
	or a			;a37f
	jr z,L_A393		;a380
	ld e,(ix+00eh)		;a382   ; Los bytes 14 y 15: donde empezaba
	ld d,(ix+00fh)		;a385
	ld a,011h		;a388
	add a,l			;a38a
	ld l,a			;a38b
	ld c,(ix+00ch)		;a38c
	ld b,000h		;a38f
	ldir		;a391
L_A393:
	jr L_A35C		;a393

; ----------------------------------------------------------------------
; QUE ENEMIGOS SALEN: UN BYTE DE BITS POR TRAMO DE PANTALLA
; La distancia recorrida, partida por 0x20, indexa una lista por fase
; (0xA3A6 del cartucho): sale UN BYTE cuyos seis bits bajos dicen que grupos de
; enemigos estan activos en ese tramo. 0xA359 del cartucho lo va rotando bit a bit y
; llama a la rutina de cada grupo que este encendido. Asi cada trozo de
; fase tiene su mezcla de bichos sin necesidad de un guion largo.
; ----------------------------------------------------------------------
suelta_los_enemigos_del_tramo:		; Con el byte de bits del tramo, llama a la rutina de cada grupo de enemigos que este encendido
	ld hl,0c129h		;a395   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC129: los cuadros que faltan para la tanda siguiente
	ld a,(hl)			;a398
	and a			;a399
	jr z,L_A39E		;a39a
	dec (hl)			;a39c
	ret			;a39d
L_A39E:
	ld a,(0c1c0h)		;a39e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;a3a1
	ret nz			;a3a2
	ld a,(0c061h)		;a3a3   ; De la fase novena en adelante, tampoco
	cp 009h		;a3a6
	ret nc			;a3a8
	ld a,(0c140h)		;a3a9   ; Ni con una tanda ya en marcha
	and a			;a3ac
	ret nz			;a3ad
	ld a,(0c064h)		;a3ae   ; Ni con 0xC064 en dos o mas
	cp 002h		;a3b1
	ret nc			;a3b3
	ld hl,(0c151h)		;a3b4   ; Con el jefe en pantalla solo salen en algunos pasos
	ld a,l			;a3b7
	and a			;a3b8
	jr z,L_A3CA		;a3b9
	ld a,h			;a3bb
	sub 005h		;a3bc
	cp 002h		;a3be
	jr c,L_A3CA		;a3c0
	ld a,(0c160h)		;a3c2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and a			;a3c5
	jp nz,corre_la_tanda		;a3c6
	ret			;a3c9
L_A3CA:
	call corre_la_tanda		;a3ca
	ld a,(0c124h)		;a3cd   ; 0xC124: si acaba de salir uno
	and a			;a3d0
	jr z,L_A3DE		;a3d1
	ld hl,0c126h		;a3d3
	ld a,00bh		;a3d6   ; Con once objetos menos los vivos por debajo de 0xC162, se espera
	sub (hl)			;a3d8
	ld hl,0c162h		;a3d9
	cp (hl)			;a3dc
	ret c			;a3dd
L_A3DE:
	call bits_del_tramo		;a3de   ; El byte de bits del tramo
	rra			;a3e1   ; Bit 0: el primer grupo
	push af			;a3e2
	call c,suelta_la_pareja		;a3e3
	pop af			;a3e6
	rra			;a3e7   ; Bit 1
	push af			;a3e8
	call c,suelta_el_reguero		;a3e9
	pop af			;a3ec
	rra			;a3ed   ; Bit 2
	push af			;a3ee
	call c,suelta_los_de_la_izquierda		;a3ef
	pop af			;a3f2
	rra			;a3f3   ; Bit 3
	push af			;a3f4
	call c,suelta_los_cuatro_de_abajo		;a3f5
	pop af			;a3f8
	rra			;a3f9   ; Bit 4
	push af			;a3fa
	call c,suelta_la_bandada		;a3fb
	pop af			;a3fe
	rra			;a3ff   ; Y bit 5
	call c,suelta_los_ocho_mezclados		;a400
	call mira_si_toca_pared		;a403   ; Y detras, los cinco motores que corren siempre
	call mira_el_guion		;a406
	call mira_el_guion_de_los_1B		;a409
	call suelta_la_bandada_larga		;a40c
	jp suelta_la_bandada_de_los_grandes		;a40f
bits_del_tramo:		; La distancia partida por 0x20 indexa la lista de la fase y devuelve el byte de bits
	ld a,(0c061h)		;a412
	ld hl,la42bh		;a415   ; La tabla de 0xA42B: una lista por fase
	call dame_palabra		;a418
	ld hl,(0c063h)		;a41b   ; La distancia recorrida
	ld a,l			;a41e
	rr h		;a41f   ; Partida por 0x20: el tramo
	rra			;a421
	rra			;a422
	rra			;a423
	rra			;a424
	rra			;a425
	and 00fh		;a426
	call suma_a_a_de		;a428
L_A42B:
	ld a,(de)			;a42b   ; DISCO: al gancho en vez de `ld a,(de)`
	ret			;a42c

; ----------------------------------------------------------------------
; DATOS tabla_A3A6 (tramo): Palabras que lee 0xA390 del cartucho con la base
;   0xA3A6 del cartucho (0xA43D, 0xA44D, 0xA45D, ...) y, detras, lo que
;   apuntan.
;   0xa42d..0xa4bd  (144 bytes)  de 0xa42b..0xa4bd (146 bytes)
DATA_tabla_A3A6_A42D:
	defb 03dh,0a4h,04dh,0a4h,05dh,0a4h,06dh,0a4h,07dh,0a4h,08dh,0a4h,09dh,0a4h,0adh,0a4h	; a42d  =.M.].m.}.......
	defb 000h,000h,000h,002h,001h,004h,006h,00ah,003h,00ah,005h,00eh,000h,000h,000h,000h	; a43d  ................
	defb 000h,001h,001h,001h,000h,002h,002h,000h,000h,002h,000h,000h,000h,000h,000h,000h	; a44d  ................
	defb 000h,010h,010h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a45d  ................
	defb 001h,001h,002h,002h,001h,005h,006h,00eh,003h,005h,00fh,006h,020h,000h,000h,000h	; a46d  ............ ...
	defb 000h,001h,003h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a47d  ................
	defb 000h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a48d  ................
	defb 001h,003h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a49d  ................
	defb 001h,003h,002h,004h,004h,004h,004h,004h,004h,004h,006h,002h,000h,000h,000h,000h	; a4ad  ................

; ======================================================================
; CODIGO 0xa4bd..0xa52b  (110 bytes)
; ======================================================================


suelta_la_pareja:		; Cada 0x70 cuadros menos el doble de la dificultad saca dos bichos del tipo 3, uno por la fila 0x30 y otro por la 0x60
	ld hl,0c96ch		;a4bd   ; DISCO: al gancho en vez de `ld hl,0e96ch` | 0xC96C: los cuadros que faltan
	ld a,(hl)			;a4c0
	and a			;a4c1
	jr z,L_A4C6		;a4c2
	dec (hl)			;a4c4
	ret nz			;a4c5
L_A4C6:
	ld a,(0c126h)		;a4c6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con once objetos vivos o mas, se deja para luego
	cp 00bh		;a4c9
	ret nc			;a4cb
	call espera_por_la_dificultad		;a4cc   ; Se recarga la espera para la pareja siguiente
	call marca_o_no_al_siguiente		;a4cf
	ld a,c			;a4d2
	ld b,c			;a4d3
	cp 002h		;a4d4   ; Con el ajuste a dos, cada uno se lleva el suyo
	jr nz,L_A4E1		;a4d6
	ld a,r		;a4d8   ; El registro R: la unica moneda al aire del cartucho
	and 001h		;a4da
	inc a			;a4dc
	ld c,a			;a4dd
	xor 003h		;a4de   ; Uno saca 1 y el otro 2, o al reves
	ld b,a			;a4e0
L_A4E1:
	ld a,003h		;a4e1
	ld de,0f030h		;a4e3   ; La X 0xF0 y la Y 0x30: entra por la derecha, arriba
	push bc			;a4e6
	call saca_un_objeto		;a4e7
	pop bc			;a4ea
	ld c,b			;a4eb
	ld de,0f060h		;a4ec   ; Y el segundo por la 0x60, mas abajo
	ld a,003h		;a4ef
	jp saca_un_objeto		;a4f1
suelta_el_reguero:		; Una fila de bichos del tipo 4, uno cada ocho cuadros, entrando por cuatro alturas que se van turnando
	ld hl,0c960h		;a4f4   ; DISCO: al gancho en vez de `ld hl,0e960h` | 0xC960: cuantos quedan por salir
	ld a,(hl)			;a4f7
	and a			;a4f8
	jr z,arranca_otro_reguero		;a4f9
	inc l			;a4fb   ; 0xE961: los cuadros hasta el siguiente
	dec (hl)			;a4fc
	ret nz			;a4fd
	ld (hl),008h		;a4fe   ; Ocho cuadros entre bicho y bicho
	dec l			;a500
	dec (hl)			;a501   ; Uno menos por salir
	ld a,(hl)			;a502
	and 003h		;a503   ; Los dos bits bajos de la cuenta: la altura le toca por turno
	ld hl,0a52bh		;a505
	call suma_a_a_hl		;a508   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;a50b
	ld d,0f0h		;a50c   ; Siempre por la derecha
	ld c,000h		;a50e
	ld a,004h		;a510
	jp saca_un_objeto		;a512
arranca_otro_reguero:		; Se acabo la fila: la dificultad dice cuantos trae la siguiente
	ld a,(0c111h)		;a515   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC111, la dificultad, indexa la cuesta de 0xA52F
	ld de,0a52fh		;a518
	call suma_a_a_de		;a51b
	ld a,(de)			;a51e
	ld (hl),a			;a51f
	inc l			;a520
espera_por_la_dificultad:		; 0x70 menos el doble de la dificultad: cuanto mas dura la fase, menos se espera
	ld a,(0c111h)		;a521
	add a,a			;a524   ; La dificultad por dos, restada de 0x70
	sub 070h		;a525
	neg		;a527
	ld (hl),a			;a529
	ret			;a52a

; ----------------------------------------------------------------------
; DATOS tabla_A4A6: Cuatro bytes (0x20, 0x80, 0x40, 0x70) que lee 0xA505.
;   0xa52b..0xa52f  (4 bytes)
DATA_tabla_A4A6:
	defb 020h,080h,040h,070h	; a52b

; ----------------------------------------------------------------------
; DATOS rampa_A4AA: Dieciseis bytes en cuesta que lee 0xA493 del cartucho con
;   `ld de,0xA52F`.
;   0xa52f..0xa53f  (16 bytes)
DATA_rampa_A4AA:
	defb 003h,003h,003h,004h,004h,005h,005h,006h,006h,006h,007h,007h,007h,008h,008h,008h	; a52f  ................

; ======================================================================
; CODIGO 0xa53f..0xa635  (246 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA TANDA QUE ENTRA EN FILA
; Seis bichos del mismo tipo entrando en fila por la derecha. La tanda se
; apunta en una de las cuatro fichas de grupo de 0xE900 con su cuenta, y
; p00:0x5EE3 la va bajando segun caen; al caer el ultimo, el grupo se cierra
; y ese ultimo revienta con otro dibujo. La fase manda que tipo sale: el byte
; de 0xA634 trae DOS tipos, uno en cada mitad, y se alternan tanda a tanda.
; ----------------------------------------------------------------------
corre_la_tanda:		; Los tres pasos de la tanda: sin empezar, esperando sitio, y soltando un bicho cada pocos cuadros
	ld hl,0c160h		;a53f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC160: por que paso va la tanda
	ld a,(hl)			;a542
	and a			;a543
	jr z,monta_la_tanda		;a544
	dec a			;a546   ; El paso 1: esperando a que haya sitio
	jr z,espera_a_que_haya_sitio		;a547
	inc l			;a549   ; 0xE161: los cuadros hasta el siguiente
	dec (hl)			;a54a
	ret nz			;a54b
	ld a,(0c163h)		;a54c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC163, el tipo, dice cada cuanto salen
	ld b,004h		;a54f
	cp 002h		;a551   ; El tipo 2 va de cuatro en cuatro
	jr z,L_A566		;a553
	ld b,010h		;a555
	cp 00ch		;a557   ; Y el 0x0C, de dieciseis en dieciseis
	jr z,L_A566		;a559
	ld b,004h		;a55b
	ld a,(0c162h)		;a55d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los demas se emparejan: cuatro y uno, cuatro y uno
	bit 0,a		;a560
	jr nz,L_A566		;a562
	ld b,001h		;a564
L_A566:
	ld (hl),b			;a566   ; La espera, recargada
	inc l			;a567
	dec (hl)			;a568   ; Uno menos de los seis
	jr nz,L_A56F		;a569
	dec l			;a56b
	dec l			;a56c
	ld (hl),000h		;a56d   ; Y con el ultimo fuera, la tanda se acaba
L_A56F:
	ld a,(0c165h)		;a56f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC165: la altura por la que entra toda la tanda
	ld e,a			;a572
	ld d,0f0h		;a573   ; La X 0xF0: por el borde derecho
	ld a,(0c163h)		;a575
	ld c,000h		;a578
	call saca_un_objeto		;a57a
	ld a,(0c124h)		;a57d   ; 0xC124 se queda a cero si no habia ranura libre
	and a			;a580
	ret nz			;a581
	ld hl,0c162h		;a582   ; Sin sitio, el bicho se devuelve a la cuenta...
	inc (hl)			;a585
	dec l			;a586
	dec l			;a587
	ld (hl),001h		;a588   ; ...y la tanda vuelve al paso 1
	ret			;a58a
espera_a_que_haya_sitio:		; Con siete objetos vivos o menos, la tanda arranca
	ld a,(0c126h)		;a58b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 007h		;a58e
	ret nc			;a590
	inc (hl)			;a591
	ret			;a592
monta_la_tanda:		; Cada ocho pasos de la fase monta una tanda nueva, con su tipo, su altura y su ficha de grupo
	ld a,(0c100h)		;a593   ; Solo en los pasos que meten columna
	and a			;a596
	ret z			;a597
	ld hl,(0c063h)		;a598   ; La distancia recorrida
	ld de,00080h		;a59b   ; Las tandas solo salen antes del paso 0x80...
	ld a,(0c061h)		;a59e
	cp 008h		;a5a1
	jr nz,L_A5A7		;a5a3
	ld e,040h		;a5a5   ; ...y en la octava fase, antes del 0x40
L_A5A7:
	rst 20h			;a5a7
	ret nc			;a5a8
	ld a,l			;a5a9   ; Una tanda cada ocho pasos
	and 007h		;a5aa
	ret nz			;a5ac
	ld hl,00101h		;a5ad   ; 0xE160 a uno y 0xE161 a uno: la tanda empieza
	ld (0c160h),hl		;a5b0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c061h)		;a5b3   ; La fase indexa la lista de 0xA634
	ld hl,la634h		;a5b6
	add a,l			;a5b9
	ld l,a			;a5ba
	jr nc,L_A5BE		;a5bb
	inc h			;a5bd
L_A5BE:
	ld c,(hl)			;a5be
	ld hl,0c166h		;a5bf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC166 sube uno por tanda, saltandose el cero
	ld a,(hl)			;a5c2
	inc a			;a5c3
	jr nz,L_A5C7		;a5c4
	inc a			;a5c6
L_A5C7:
	ld (hl),a			;a5c7
	rra			;a5c8   ; Su bit 0 elige mitad: una tanda cada tipo
	ld a,c			;a5c9
	ld b,c			;a5ca
	jr nc,L_A5D1		;a5cb
	rrca			;a5cd
	rrca			;a5ce
	rrca			;a5cf
	rrca			;a5d0
L_A5D1:
	and 00fh		;a5d1   ; El tipo de esta tanda, a 0xC163
	ld (0c163h),a		;a5d3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,a			;a5d6
	ld a,(hl)			;a5d7   ; Los dos bits bajos: 0xC164 a cero o a uno
	and 003h		;a5d8
	jr z,L_A5DE		;a5da
	ld a,001h		;a5dc
L_A5DE:
	ld (0c164h),a		;a5de   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call altura_de_la_tanda		;a5e1   ; La altura por la que entran
	ld (0c165h),a		;a5e4
	ld a,006h		;a5e7   ; Seis bichos por tanda
	ld (0c162h),a		;a5e9
	xor a			;a5ec   ; Se busca una ficha de grupo libre en 0xC900
	call busca_el_grupo		;a5ed
	jr nc,apunta_el_grupo		;a5f0
	xor a			;a5f2   ; Sin ficha libre no hay tanda
	ld (0c160h),a		;a5f3
	ret			;a5f6
apunta_el_grupo:		; La ficha de 0xC900 se queda con el numero de tanda y, dos veces, con los seis que trae
	ld a,(0c166h)		;a5f7   ; El numero de tanda, en la ficha de grupo
	ld (hl),a			;a5fa
	inc l			;a5fb
	ld a,(0c162h)		;a5fc   ; Y los seis que trae, dos veces
	ld (hl),a			;a5ff
	inc l			;a600
	ld (hl),a			;a601
	ret			;a602
altura_de_la_tanda:		; Por donde entra: arriba o abajo para casi todos, y los tipos 0x0A y 0x0C tienen la suya
	ld a,c			;a603
	cp 00ah		;a604   ; El tipo 0x0A entra por 0x40 o por 0x80
	jr z,L_A625		;a606
	cp 00ch		;a608   ; Y el 0x0C, por 6 o por 0x98
	jr z,L_A62D		;a60a
	ld a,b			;a60c   ; Las dos mitades del byte de la fase...
	and 00fh		;a60d
	ld c,a			;a60f
	ld a,b			;a610
	rra			;a611
	rra			;a612
	rra			;a613
	rra			;a614
	and 00fh		;a615
	cp c			;a617   ; ...y si son iguales, se mira otro bit
	ld c,(hl)			;a618
	jr z,L_A61D		;a619
	rr c		;a61b
L_A61D:
	ld a,008h		;a61d   ; La fila 8: por arriba
	bit 0,c		;a61f
	ret z			;a621
	ld a,098h		;a622   ; O la 0x98: por abajo
	ret			;a624
L_A625:
	ld a,040h		;a625
	bit 1,(hl)		;a627
	ret z			;a629
	ld a,080h		;a62a
	ret			;a62c
L_A62D:
	ld a,006h		;a62d
	bit 1,(hl)		;a62f
	ret z			;a631
	ld a,098h		;a632
L_A634:
	ret			;a634

; ----------------------------------------------------------------------
; DATOS tabla_A5AF (tramo): Nueve bytes que lee 0xA531 del cartucho con la
;   base 0xA634.
;   0xa635..0xa63d  (8 bytes)  de 0xa634..0xa63d (9 bytes)
DATA_tabla_A5AF_A635:
	defb 022h,022h,02ah,02ah,02ah,0cah,022h,022h	; a635  ""***.""

; ======================================================================
; CODIGO 0xa63d..0xa64c  (15 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; UNO DE CADA CUATRO SALE MARCADO
; El ajuste que se le pasa a saca_un_objeto es la marca del bicho: con el
; a cero sale como los demas, y distinto de cero p01:0x6B8D le pone el
; color 8 -el rojo- y p00:0x5F06 le cambia lo que deja al morir. La tabla
; de 0xA64C la reparte en redondo: tres a cero y uno marcado, y una vez de
; cada dieciseis la marca es 2 en vez de 1.
; ----------------------------------------------------------------------
marca_o_no_al_siguiente:		; Un contador en redondo por la tabla de 0xA64C: tres bichos de cada cuatro salen sin marca
	ld hl,0c125h		;a63d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC125: cuantos bichos van pedidos
	ld a,(hl)			;a640
	and 00fh		;a641   ; Los cuatro bits bajos: dieciseis casillas
	inc (hl)			;a643   ; Y uno mas para el siguiente
	ld hl,0a64ch		;a644
	call suma_a_a_hl		;a647
	ld c,(hl)			;a64a
	ret			;a64b

; ----------------------------------------------------------------------
; DATOS tabla_A5C7: Dieciseis bytes que lee 0xA5BF del cartucho, en grupos de
;   cuatro.
;   0xa64c..0xa65c  (16 bytes)
DATA_tabla_A5C7:
	defb 000h,000h,000h,001h	; a64c
	defb 000h,000h,000h,001h	; a650
	defb 000h,000h,000h,002h	; a654
	defb 000h,000h,000h,001h	; a658

; ======================================================================
; CODIGO 0xa65c..0xa6c5  (105 bytes)
; ======================================================================


suelta_la_bandada:		; Ocho bichos del tipo 9, uno cada siete cuadros: los cuatro primeros por abajo y los cuatro ultimos por arriba
	ld hl,0c962h		;a65c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC962: cuantos quedan de la bandada
	ld a,(hl)			;a65f
	and a			;a660
	jp z,espera_a_la_bandada		;a661
	inc l			;a664   ; 0xE963: los cuadros hasta el siguiente
	dec (hl)			;a665
	ret nz			;a666
	ld (hl),007h		;a667   ; Siete cuadros entre bicho y bicho
	dec l			;a669
	dec (hl)			;a66a   ; Uno menos de los ocho
	jp nz,L_A672		;a66b
	inc l			;a66e
	ld (hl),03ch		;a66f   ; Con la bandada fuera, 0x3C cuadros hasta la siguiente
	dec l			;a671
L_A672:
	ld a,(hl)			;a672   ; De cuatro en adelante...
	cp 004h		;a673
	ld e,088h		;a675   ; ...la fila 0x88, por abajo
	jp nc,L_A67C		;a677
	ld e,018h		;a67a   ; Y los cuatro ultimos por la 0x18
L_A67C:
	ld d,0f0h		;a67c   ; Los ocho entran por la derecha
	ld c,000h		;a67e
	ld a,009h		;a680
	jp saca_un_objeto		;a682
espera_a_la_bandada:		; Cuando se agota la cuenta atras, la bandada siguiente se monta con ocho
	inc l			;a685   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;a686
	or a			;a687
	jp z,L_A68D		;a688
	dec (hl)			;a68b
	ret nz			;a68c
L_A68D:
	inc (hl)			;a68d
	dec l			;a68e
	ld (hl),008h		;a68f   ; Ocho por bandada
	ret			;a691
suelta_los_de_la_izquierda:		; Ocho bichos del tipo 5 que entran por el borde IZQUIERDO, turnandose entre la fila 8 y la 0x90
	ld hl,0c966h		;a692   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC966: cuantos quedan
	ld a,(hl)			;a695
	and a			;a696
	jp z,monta_los_de_la_izquierda		;a697
	inc l			;a69a   ; 0xE967: los cuadros hasta el siguiente
	dec (hl)			;a69b
	ret nz			;a69c
	ld a,(0c111h)		;a69d   ; La dificultad por cuatro, restada de 0x70: la espera
	add a,a			;a6a0
	add a,a			;a6a1
	sub 070h		;a6a2
	neg		;a6a4
	ld (hl),a			;a6a6
	dec l			;a6a7
	dec (hl)			;a6a8   ; Uno menos
	ld a,(hl)			;a6a9
	and 007h		;a6aa   ; Los tres bits bajos: la fila le toca por turno
	ld hl,0a6c5h		;a6ac
	add a,l			;a6af
	ld l,a			;a6b0
	jr nc,L_A6B4		;a6b1
	inc h			;a6b3
L_A6B4:
	ld e,(hl)			;a6b4
	ld d,000h		;a6b5   ; La X a cero: estos entran por la IZQUIERDA
	call marca_o_no_al_siguiente		;a6b7   ; Con su marca, si le toca
	ld a,005h		;a6ba   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp saca_un_objeto		;a6bc
monta_los_de_la_izquierda:		; Otros ocho, y el primero al cuadro siguiente
	ld (hl),008h		;a6bf
	inc l			;a6c1
	ld (hl),001h		;a6c2
	ret			;a6c4

; ----------------------------------------------------------------------
; DATOS tabla_A640: Ocho bytes que lee 0xA6AC.
;   0xa6c5..0xa6cd  (8 bytes)
DATA_tabla_A640:
	defb 008h,090h,008h,008h,090h,008h,090h,090h	; a6c5  ........

; ======================================================================
; CODIGO 0xa6cd..0xa8d4  (519 bytes)
; ======================================================================


suelta_los_cuatro_de_abajo:		; Cuatro bichos del tipo 6 por la fila 0x8F: los tres primeros por la derecha y el ultimo por la izquierda
	ld hl,0c96ah		;a6cd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC96A: cuantos quedan de los cuatro
	ld a,(hl)			;a6d0
	and a			;a6d1
	jp z,monta_los_cuatro_de_abajo		;a6d2
	inc l			;a6d5   ; 0xE96B: los cuadros hasta el siguiente
	dec (hl)			;a6d6
	ret nz			;a6d7
	ld a,(0c111h)		;a6d8   ; La dificultad por cuatro, restada de 0x60: la espera
	add a,a			;a6db
	add a,a			;a6dc
	sub 060h		;a6dd
	neg		;a6df
	ld (hl),a			;a6e1
	dec l			;a6e2
	dec (hl)			;a6e3   ; Uno menos
	ld a,(hl)			;a6e4
	and 003h		;a6e5
	ld e,08fh		;a6e7   ; Todos por la fila 0x8F
	ld d,0f0h		;a6e9   ; Por la derecha...
	jp nz,L_A6F0		;a6eb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld d,000h		;a6ee   ; ...menos el ultimo, que entra por la izquierda
L_A6F0:
	call marca_o_no_al_siguiente		;a6f0   ; Con su marca, si le toca
	ld a,006h		;a6f3
	jp saca_un_objeto		;a6f5
monta_los_cuatro_de_abajo:		; Otros cuatro, y el primero al cuadro siguiente
	ld (hl),004h		;a6f8
	inc l			;a6fa
	ld (hl),001h		;a6fb
	ret			;a6fd
suelta_los_ocho_mezclados:		; Ocho bichos: los cuatro primeros del tipo 5 por el lado contrario a la nave, y los cuatro ultimos del tipo 6 turnandose de lado
	ld hl,0c96ah		;a6fe   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC96A: la misma cuenta que 0xA6CD
	ld a,(hl)			;a701
	and a			;a702
	jp z,monta_los_ocho_mezclados		;a703
	inc l			;a706
	dec (hl)			;a707
	ret nz			;a708
	ld a,(0c111h)		;a709   ; La dificultad por cuatro, restada de 0x50
	add a,a			;a70c
	add a,a			;a70d
	sub 050h		;a70e
	neg		;a710
	ld (hl),a			;a712
	dec l			;a713
	dec (hl)			;a714
	ld a,(hl)			;a715
	cp 004h		;a716   ; Los cuatro primeros van por otro sitio
	jr nc,entra_por_el_lado_contrario		;a718
	bit 0,a		;a71a   ; El bit 0 de la cuenta: un lado y el otro
	ld d,0f0h		;a71c
	jr nz,L_A722		;a71e
	ld d,000h		;a720
L_A722:
	ld e,090h		;a722   ; Los del tipo 6, por la fila 0x90
	ld c,000h		;a724
	ld a,006h		;a726
	jp saca_un_objeto		;a728
entra_por_el_lado_contrario:		; Mira por que mitad va la nave y suelta el bicho por la otra
	ld a,(0c204h)		;a72b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC204: la fila de la nave
	cp 058h		;a72e   ; Por encima de la mitad de la pantalla...
	ld e,090h		;a730
	jr c,L_A736		;a732
	ld e,008h		;a734   ; ...el bicho entra por arriba, y si no por abajo
L_A736:
	ld d,000h		;a736   ; Los del tipo 5, siempre por la izquierda
	ld c,000h		;a738
	ld a,005h		;a73a
	jp saca_un_objeto		;a73c
monta_los_ocho_mezclados:		; Otros ocho, y el primero al cuadro siguiente
	ld (hl),008h		;a73f
	inc l			;a741
	ld (hl),001h		;a742
	ret			;a744

; ----------------------------------------------------------------------
; AL MORIR EL JEFE, LA PANTALLA SE APAGA COMIENDOSE LA VRAM
; El cartucho no borra la pantalla para acabar la fase: se la come. Baja de
; la VRAM trozos de 0x200 bytes a 0xEA00, les hace un AND con una mascara
; y los vuelve a subir. Primero pasa una vez por la tabla de COLORES -que
; en este cartucho vive en la VRAM 0x0000- con la mascara 0xF0, y despues
; repite la pasada OCHO veces por la de PATRONES -la 0x2000- con 0xFE,
; 0xFC, 0xF8... hasta 0x00, y ademas girando la mascara
; tres bits por byte, de modo que el negro entra desmigado y no por filas.
; Lo llama el banco 2 desde dos jefes distintos, y cuando acaba pone 0xE1A3.
; ----------------------------------------------------------------------
apaga_la_pantalla:		; Los cuatro pasos del apagado: comerse los colores, comerse los patrones, limpiar 0xCD00 y avisar
	ld hl,0c1a0h		;a745   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1A0: por que paso va el apagado
	ld a,(hl)			;a748
	dec a			;a749
	jr z,come_los_patrones		;a74a
	dec a			;a74c
	jr z,limpia_el_buffer		;a74d
	dec a			;a74f
	jp z,avisa_de_que_ya_esta		;a750   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c1d0h)		;a753   ; Si no suena ya otra cosa, el sonido 0x3E
	and a			;a756
	ld a,03eh		;a757
	call z,mira_si_hay_sonido		;a759
	xor a			;a75c   ; 0xC1A3 a cero: aun no ha acabado
	ld (0c1a3h),a		;a75d
	inc l			;a760   ; 0xC1A1 a cero: por la primera fila
	ld (hl),a			;a761
	inc l			;a762
	ld (hl),0f0h		;a763   ; 0xC1A2: la mascara empieza en 0xF0
come_los_colores_de_fondo:		; Una pasada entera por la tabla de colores, de 0x40 en 0x40 filas
	ld a,(0c1a1h)		;a765   ; 0xC1A1: por que fila va
	cp 040h		;a768   ; El primer tercio no llega al 0x1000
	jr c,L_A778		;a76a
	cp 080h		;a76c
	jr nc,L_A772		;a76e
	ld a,044h		;a770
L_A772:
	ld de,01000h		;a772   ; El tercer tercio de colores
	call come_un_trozo		;a775
L_A778:
	ld de,00800h		;a778   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El segundo...
	call trozo_con_la_mascara_de_ahora		;a77b
L_A77E:
	ld de,00000h		;a77e   ; ...y el primero
	call trozo_con_la_mascara_de_ahora		;a781
	ld hl,0c1a1h		;a784
	ld a,(hl)			;a787
	add a,040h		;a788   ; 0x40 filas mas
	ld (hl),a			;a78a
	jr nz,come_los_colores_de_fondo		;a78b
	dec l			;a78d
	inc (hl)			;a78e   ; Dada la vuelta, el paso 1
	inc l			;a78f
	inc l			;a790
	ld (hl),0feh		;a791   ; Y la mascara de patrones empieza en 0xFE
	ret			;a793
come_los_patrones:		; La misma pasada, pero por la tabla de patrones y quitando un bit mas cada vuelta
	ld a,(0c1a1h)		;a794   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 040h		;a797   ; Por debajo de la fila 0x40, solo dos tercios
	jr c,L_A7A7		;a799
	cp 080h		;a79b   ; Y la fila 0x44 se lleva menos bytes
	jr nc,L_A7A1		;a79d
	ld a,044h		;a79f
L_A7A1:
	ld de,03000h		;a7a1   ; El tercer tercio de patrones
	call come_un_trozo		;a7a4
L_A7A7:
	ld de,02800h		;a7a7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El segundo...
	call trozo_con_la_mascara_de_ahora		;a7aa
	ld de,02000h		;a7ad   ; ...y el primero
	call trozo_con_la_mascara_de_ahora		;a7b0
	ld hl,0c1a1h		;a7b3
	ld a,(hl)			;a7b6
	add a,040h		;a7b7
	ld (hl),a			;a7b9
	ret nz			;a7ba   ; Hasta dar la vuelta entera, nada
	inc l			;a7bb
	ld a,(hl)			;a7bc
	and a			;a7bd
	jr z,L_A7C3		;a7be
	sla (hl)		;a7c0   ; Un bit menos en la mascara
	ret			;a7c2
L_A7C3:
	ld a,002h		;a7c3   ; Con la mascara a cero ya esta todo negro: el paso 2
	ld (0c1a0h),a		;a7c5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;a7c8
limpia_el_buffer:		; Los 0x2C0 bytes de 0xCD00 a cero, y al paso 3
	ld hl,0cd00h		;a7c9   ; 0xCD00 en adelante...
	ld de,0cd01h		;a7cc
	ld bc,002bfh		;a7cf   ; ...0x2C0 bytes a cero
	ld (hl),000h		;a7d2
	ldir		;a7d4
	ld a,003h		;a7d6   ; Y el paso 3
	ld (0c1a0h),a		;a7d8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;a7db
avisa_de_que_ya_esta:		; Cuando calla el sonido, 0xC1A3 se pone y el banco 2 da al jefe por muerto
	ld a,(0c012h)		;a7dc   ; 0xD200: hasta que no calla el sonido, no
	and a			;a7df
	ret nz			;a7e0
	ld a,001h		;a7e1   ; 0xC1A3 a uno: el banco 2 ya puede seguir
	ld (0c1a3h),a		;a7e3
	ret			;a7e6
trozo_con_la_mascara_de_ahora:		; Entra con la fila que toca en 0xC1A1
	ld a,(0c1a1h)		;a7e7
come_un_trozo:		; Baja 0x200 bytes de la VRAM a 0xCA00, les pasa la mascara y los vuelve a subir
	ld bc,00200h		;a7ea   ; Medio kilobyte de una vez
	cp 044h		;a7ed   ; Dos filas se llevan menos: la 0x44...
	jr nz,L_A7F4		;a7ef
	ld bc,001e0h		;a7f1
L_A7F4:
	cp 0c0h		;a7f4   ; ...y la 0xC0
	jr nz,L_A7FB		;a7f6
	ld bc,001b0h		;a7f8
L_A7FB:
	ld l,a			;a7fb   ; La fila por ocho: el byte donde empieza
	ld h,000h		;a7fc
	add hl,hl			;a7fe
	add hl,hl			;a7ff
	add hl,hl			;a800
	add hl,de			;a801
	push hl			;a802
	ld de,0ca00h		;a803   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCA00: el trozo se baja aqui
	push bc			;a806
	call 00059h		;a807   ; BIOS LDIRMV - Block transfers to memory from VRAM
	pop bc			;a80a
	push bc			;a80b
	ld hl,0ca00h		;a80c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c1a2h)		;a80f   ; 0xC1A2: la mascara de esta vuelta
	ld e,a			;a812
	call pasa_la_mascara		;a813
	pop bc			;a816
	pop hl			;a817
	ld de,0ca00h		;a818
	jp vuelca_a_vram		;a81b   ; Y el trozo, mordido, vuelve a la VRAM
pasa_la_mascara:		; En el primer paso la mascara es la misma para todos los bytes; en los demas gira tres bits por byte
	ld a,(0c1a0h)		;a81e
	and a			;a821
	jr nz,mascara_que_gira		;a822
mascara_quieta:		; AND con la misma mascara byte a byte
	ld a,(hl)			;a824   ; AND con la mascara, byte a byte
	and e			;a825
	ld (hl),a			;a826
	inc hl			;a827
	dec bc			;a828   ; Medio kilobyte
	ld a,b			;a829
	or c			;a82a
	jr nz,mascara_quieta		;a82b
	ret			;a82d
mascara_que_gira:		; Tres bits de giro por byte: el negro entra desmigado
	ld a,(hl)			;a82e   ; La misma mascara, girada tres bits...
	and e			;a82f
	ld (hl),a			;a830
	inc hl			;a831
	rrc e		;a832
	rrc e		;a834
	rrc e		;a836
	dec bc			;a838   ; ...en cada byte del trozo
	ld a,b			;a839
	or c			;a83a
	jr nz,mascara_que_gira		;a83b
	ret			;a83d

; ----------------------------------------------------------------------
; CADA TIPO DE BICHO TIENE DOS RUTINAS, Y CASI TODAS ESTAN AQUI
; Un objeto se resume en un numero, su tipo, del 1 al 0x1F. Ese numero
; manda en dos tablas: la de p00:0x5DFD del cartucho, que dice quien lo mueve cada
; cuadro, y la de p01:0x6B46 del cartucho, que dice quien acaba de montarlo al nacer.
; De los treinta y un tipos, VEINTE tienen aqui al menos una de sus dos
; rutinas, y DIECISEIS las dos; por eso 0xA83E..0xB537 del cartucho es el trozo de codigo
; mas largo del cartucho.
; ----------------------------------------------------------------------
L_A83E:
	res 1,(ix+01bh)		;a83e
	jp pon_la_velocidad_a_cero		;a842
remata_el_tipo_17:		; Igual, y el byte 23 a uno
	res 1,(ix+01bh)		;a845
	ld (ix+017h),001h		;a849
	jp pon_la_velocidad_a_cero		;a84d
remata_el_tipo_18:		; Igual, y el byte 23 a ocho
	res 1,(ix+01bh)		;a850
	ld (ix+017h),008h		;a854
	jp pon_la_velocidad_a_cero		;a858
remata_el_tipo_19:		; Solo las velocidades a cero
	jp pon_la_velocidad_a_cero		;a85b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
mueve_los_tipos_17_y_18:		; Se corren con el scroll y, al salirse, cortan la cadena de capsulas
	call se_corre_con_el_scroll_ocho		;a85e
	ret nc			;a861
	jr L_A8A1		;a862
mueve_el_tipo_1A:		; Se corre con el scroll y, al agotarse su cuenta, se convierte en el tipo que lleva apuntado en el byte 24
	call se_corre_con_el_scroll_ocho		;a864   ; Se corre con el scroll
	jp c,se_fue_sin_cobrarse		;a867   ; Al salirse por el borde, por otro lado
	ld a,(ix+004h)		;a86a
	or a			;a86d
	jp z,L_A874		;a86e
	dec (ix+004h)		;a871
L_A874:
	dec (ix+002h)		;a874   ; El byte 2: los cuadros que le quedan asi
	ret nz			;a877
	ld a,(ix+018h)		;a878   ; El byte 24 dice en que se convierte
	cp 016h		;a87b   ; Con el 0x16 no se convierte: se apaga
	jp z,apaga_el_objeto		;a87d
	dec (ix+017h)		;a880   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y el byte 23 cuenta las veces que puede
	jp z,apaga_el_objeto		;a883
	ld (ix+000h),a		;a886   ; El tipo nuevo, en su sitio
	ld (ix+00bh),001h		;a889   ; El byte 11 a uno: se dibuja con caracteres
	ld (ix+00ch),038h		;a88d   ; Y el caracter 0x38
	set 0,(ix+01bh)		;a891
	ld a,(ix+019h)		;a895   ; El byte 25 recarga la cuenta
	ld (ix+004h),a		;a898
	ret			;a89b
se_fue_sin_cobrarse:		; Al irse por el borde, la cadena de capsulas vuelve a empezar
	ld a,(ix+017h)		;a89c
	dec a			;a89f
	ret z			;a8a0
L_A8A1:
	xor a			;a8a1
	ld (0c128h),a		;a8a2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC128 a cero: la capsula siguiente vuelve a pagar un punto
	ret			;a8a5
remata_el_tipo_3:		; Baja cuatro, va dos a la izquierda y se le curva la trayectoria
	ld de,00400h		;a8a6   ; Cuatro puntos por cuadro hacia abajo
	call pon_la_velocidad_vertical		;a8a9
	call pon_la_aceleracion_horizontal		;a8ac   ; Y esa misma cifra, de aceleracion horizontal
	ld de,0fe00h		;a8af   ; Dos a la izquierda
	call pon_la_velocidad_horizontal		;a8b2
	ld de,0ff80h		;a8b5   ; Con medio punto de aceleracion vertical
	jp pon_la_aceleracion_vertical		;a8b8
mueve_el_tipo_3:		; Dispara, cambia de dibujo y se va curvando hasta que la velocidad iguala a la aceleracion
	call dispara_sin_apuntar		;a8bb   ; Dispara sin apuntar
	call anima_el_tipo_3		;a8be   ; Cambia de dibujo
	call suma_la_aceleracion_vertical		;a8c1   ; Y la curva: aceleracion mas velocidad
	call compara_velocidad_y_aceleracion		;a8c4
	call z,pon_la_aceleracion_al_reves		;a8c7
	ret			;a8ca
anima_el_tipo_3:		; Ocho dibujos, uno cada ocho cuadros, en ida y vuelta
	ld bc,00708h		;a8cb
	ld hl,0a8d4h		;a8ce
	jp anima_en_redondo		;a8d1

; ----------------------------------------------------------------------
; DATOS tabla_A84F: Ocho bytes que lee 0xA849 del cartucho: una ida y vuelta
;   (0x8C, 0x90, 0x94, 0x98, 0x9C, 0x98, 0x94, 0x90).
;   0xa8d4..0xa8dc  (8 bytes)
DATA_tabla_A84F:
	defb 08ch,090h,094h,098h,09ch,098h,094h,090h	; a8d4  ........

; ======================================================================
; CODIGO 0xa8dc..0xa9b8  (220 bytes)
; ======================================================================


remata_el_tipo_4:		; Sin velocidad vertical y punto y medio a la izquierda
	ld de,00000h		;a8dc
	call pon_la_velocidad_vertical		;a8df
	ld de,0fe80h		;a8e2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp pon_la_velocidad_horizontal		;a8e5
mueve_el_tipo_4:		; Se pone a la altura de la nave y se inclina hacia donde va
	call dispara_sin_apuntar		;a8e8
	ld a,(0c204h)		;a8eb   ; La fila de la nave menos la suya
	sub (ix+004h)		;a8ee
	push af			;a8f1
	add a,003h		;a8f2
	cp 007h		;a8f4   ; A menos de siete ya esta en su fila
	jr c,L_A90F		;a8f6
	pop af			;a8f8
	jr c,L_A905		;a8f9
	ld a,0b8h		;a8fb   ; La nave por debajo: dibujo 0xB8 y punto y medio hacia abajo
	ld de,0fe80h		;a8fd
	ld bc,00180h		;a900
	jr L_A923		;a903
L_A905:
	ld a,0b4h		;a905   ; Por encima: dibujo 0xB4 y punto y medio hacia arriba
	ld de,0fe80h		;a907
	ld bc,0fe80h		;a90a
	jr L_A923		;a90d
L_A90F:
	pop af			;a90f
	ld a,(0c206h)		;a910   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En su fila ya: se mira la columna
	sub (ix+006h)		;a913
	ld de,0fd00h		;a916   ; Con la nave por delante, tres puntos a la izquierda
	jr c,L_A91E		;a919
	ld de,0fe80h		;a91b   ; Y si no, punto y medio
L_A91E:
	ld bc,00000h		;a91e   ; Sin velocidad vertical: dibujo 0xB0
	ld a,0b0h		;a921
L_A923:
	ld (ix+00ch),a		;a923   ; El dibujo elegido, al byte 12
	call pon_la_velocidad_horizontal		;a926
	ld d,b			;a929   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld e,c			;a92a
	jp pon_la_velocidad_vertical		;a92b
remata_el_tipo_2:		; Quieto y cuatro puntos a la izquierda
	call pon_la_velocidad_a_cero		;a92e
	ld de,0fc00h		;a931
	jp pon_la_velocidad_horizontal		;a934
mueve_el_tipo_2:		; Los cuatro pasos de la vuelta: hasta 0x81, atras hasta 0x9F, hasta 0x51, y de frente al ponerse a la altura de la nave
	ld a,(0c111h)		;a937   ; De la dificultad 8 en adelante, ademas dispara
	cp 008h		;a93a
	call nc,dispara_sin_apuntar		;a93c
	call anima_el_tipo_2		;a93f   ; Cuatro dibujos, uno cada cuatro cuadros
	ld a,(ix+001h)		;a942   ; El byte 1: por que paso va
	dec a			;a945
	jr z,vuelve_hasta_la_columna_9F		;a946
	dec a			;a948
	jr z,otra_vez_hasta_la_51		;a949
	dec a			;a94b
	jr z,ya_esta_a_la_altura_de_la_nave		;a94c
	dec a			;a94e
	ret z			;a94f
	ld bc,0817fh		;a950   ; El tope del paso 0: 0x81 arriba y 0x7F abajo
L_A953:
	ld a,(ix+004h)		;a953   ; Por encima de la fila 0x50...
	cp 050h		;a956
	jr c,L_A95B		;a958
	ld b,c			;a95a   ; ...y por debajo, el otro tope
L_A95B:
	ld a,(ix+006h)		;a95b   ; Hasta llegar al tope, de frente
	cp b			;a95e
	ret nc			;a95f
	inc (ix+001h)		;a960
	ld de,00400h		;a963   ; Cuatro hacia abajo si va por arriba...
	ld a,(ix+004h)		;a966
	cp 050h		;a969
	jr c,L_A970		;a96b
	ld de,0fc00h		;a96d   ; ...o cuatro hacia arriba si va por abajo
L_A970:
	call pon_la_velocidad_vertical		;a970
	ld de,00400h		;a973   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y cuatro a la derecha: se vuelve
	jp pon_la_velocidad_horizontal		;a976
vuelve_hasta_la_columna_9F:		; Al llegar a la 0x9F cuadra la fila a ocho y vuelve a tirar hacia la izquierda
	ld a,(ix+006h)		;a979
	cp 09fh		;a97c
	ret c			;a97e
	ld a,(ix+004h)		;a97f   ; La fila, cuadrada a ocho
	and 0f8h		;a982
	ld (ix+004h),a		;a984
	inc (ix+001h)		;a987
	jp remata_el_tipo_2		;a98a
otra_vez_hasta_la_51:		; El mismo paso, con el tope en 0x51
	ld bc,0514fh		;a98d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp L_A953		;a990
ya_esta_a_la_altura_de_la_nave:		; A menos de nueve de su fila deja de subir y bajar y sigue de frente
	ld a,(0c204h)		;a993   ; La fila de la nave menos la suya
	sub (ix+004h)		;a996
	add a,004h		;a999
	cp 009h		;a99b
	ret nc			;a99d
	inc (ix+001h)		;a99e
	ld a,(ix+004h)		;a9a1
	and 0f8h		;a9a4
	ld (ix+004h),a		;a9a6
	xor a			;a9a9   ; Sin velocidad vertical
	ld d,a			;a9aa
	ld e,a			;a9ab
	jp pon_la_velocidad_vertical		;a9ac
anima_el_tipo_2:		; Cuatro dibujos, uno cada cuatro cuadros
	ld bc,00304h		;a9af   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,0a9b8h		;a9b2
	jp anima_en_redondo		;a9b5

; ----------------------------------------------------------------------
; DATOS tabla_A933: Cuatro bytes (0, 1, 2, 3) que lee 0xA92D del cartucho.
;   0xa9b8..0xa9bc  (4 bytes)
DATA_tabla_A933:
	defb 000h,001h,002h,003h	; a9b8

; ======================================================================
; CODIGO 0xa9bc..0xaa55  (153 bytes)
; ======================================================================


remata_el_tipo_6:		; Sale disparado hacia arriba y hacia el centro de la pantalla, con 0x78 cuadros de cuerda
	ld (ix+01ch),078h		;a9bc   ; El byte 28: 0x78 cuadros de cuerda
	ld de,00060h		;a9c0   ; 0x60 de aceleracion vertical...
	call pon_la_aceleracion_vertical		;a9c3
	ld de,0fa00h		;a9c6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | ...contra seis puntos por cuadro hacia arriba
	call pon_la_velocidad_vertical		;a9c9
	call L_95BA		;a9cc
	ld de,0fe00h		;a9cf
	bit 7,(ix+006h)		;a9d2   ; Por la mitad derecha, dos puntos a la izquierda...
	jp nz,pon_la_velocidad_horizontal		;a9d6
	ld de,00200h		;a9d9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...y por la izquierda, dos a la derecha
	jp pon_la_velocidad_horizontal		;a9dc
mueve_el_tipo_6:		; Sube hasta que se le acaba la cuerda o encuentra suelo, y entonces se lanza hacia la columna de la nave
	call dispara_sin_apuntar		;a9df   ; Dispara sin apuntar
	call anima_el_tipo_6		;a9e2   ; Cuatro dibujos, uno cada cuatro cuadros
	ld a,(ix+001h)		;a9e5   ; El byte 1: por que paso va
	dec a			;a9e8
	jr z,paso_1_del_tipo_6		;a9e9
	jp p,paso_2_del_tipo_6		;a9eb
	dec (ix+01ch)		;a9ee   ; Se le acaba la cuerda...
	jr z,pasa_de_paso		;a9f1
	call le_toca_moverse		;a9f3   ; ...o le toca moverse
	jr c,pasa_de_paso		;a9f6
L_A9F8:
	call tiene_suelo_debajo		;a9f8
	jp nc,suma_la_aceleracion_vertical		;a9fb
	ld de,00200h		;a9fe   ; Dos puntos hacia la columna de la nave
	ld a,(0c206h)		;aa01   ; 0xC206: la columna de la nave
	sub (ix+006h)		;aa04
	jr nc,L_AA0C		;aa07
	ld de,0fe00h		;aa09
L_AA0C:
	call pon_la_velocidad_horizontal		;aa0c
	jp pon_la_velocidad_horizontal_desde_la_aceleracion		;aa0f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
pasa_de_paso:		; Un paso mas y a seguir
	inc (ix+001h)		;aa12
	jp L_A9F8		;aa15
paso_1_del_tipo_6:		; Al pillar suelo, dos puntos a la izquierda y a plantarse
	call tiene_suelo_debajo		;aa18   ; Con suelo debajo, se planta
	jp nc,suma_la_aceleracion_vertical		;aa1b
	inc (ix+001h)		;aa1e
	ld de,0fe00h		;aa21   ; Dos puntos a la izquierda
	call pon_la_velocidad_horizontal		;aa24
	jp pon_la_velocidad_horizontal_desde_la_aceleracion		;aa27   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
paso_2_del_tipo_6:		; Ya solo se deja llevar por la aceleracion
	call tiene_suelo_debajo		;aa2a   ; Ya solo se deja llevar
	jp nc,suma_la_aceleracion_vertical		;aa2d
	jp pon_la_velocidad_horizontal_desde_la_aceleracion		;aa30
tiene_suelo_debajo:		; Subiendo no; bajando, y entre las filas 0x58 y 0x9F, mira si el mapa tiene pared 0x10 mas abajo
	ld a,(ix+008h)		;aa33   ; El byte 8: subiendo, no hay nada que mirar
	or a			;aa36
	ret m			;aa37
	ld a,(ix+004h)		;aa38   ; Por encima de la fila 0x58 tampoco...
	cp 058h		;aa3b
	ccf			;aa3d
	ret nc			;aa3e
	cp 09fh		;aa3f   ; ...ni por debajo de la 0x9F
	ccf			;aa41
	ret c			;aa42
	add a,010h		;aa43   ; 0x10 mas abajo: ahi se mira el mapa
	ld l,a			;aa45
	ld h,(ix+006h)		;aa46
	jp choca_con_el_mapa_3		;aa49
anima_el_tipo_6:		; Cuatro dibujos, uno cada cuatro cuadros
	ld bc,00304h		;aa4c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,0aa55h		;aa4f
	jp anima_en_redondo		;aa52

; ----------------------------------------------------------------------
; DATOS tabla_A9D0: Cuatro bytes (0xA0, 0xA4, 0xA8, 0xAC) que lee 0xA9CA del
;   cartucho.
;   0xaa55..0xaa59  (4 bytes)
DATA_tabla_A9D0:
	defb 0a0h,0a4h,0a8h,0ach	; aa55

; ======================================================================
; CODIGO 0xaa59..0xabdd  (388 bytes)
; ======================================================================


remata_el_tipo_5:		; Segun caiga por arriba o por abajo, un dibujo u otro, y dos puntos a la derecha
	ld a,(ix+004h)		;aa59   ; El bit 7 de la fila: por que mitad entra
	or a			;aa5c
	ld b,000h		;aa5d   ; Por arriba, el dibujo 0xF8...
	ld c,0f8h		;aa5f
	jp p,L_AA67		;aa61
	inc b			;aa64   ; ...y por abajo, el 0xE8
	ld c,0e8h		;aa65
L_AA67:
	ld (ix+013h),b		;aa67   ; El byte 19 se apunta por donde entro
	ld (ix+00ch),c		;aa6a
	ld (ix+01ch),00ah		;aa6d   ; Diez cuadros de cuerda
	call cuanto_anda_este		;aa71
	ld de,00000h		;aa74   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin velocidad vertical
	call pon_la_velocidad_vertical		;aa77
	ld de,00200h		;aa7a   ; Y dos puntos a la derecha
	jp pon_la_velocidad_horizontal		;aa7d
mueve_el_tipo_5:		; Anda pegado al terreno hasta que se le acaba la cuenta; entonces se planta, dispara y se va
	ld a,(ix+001h)		;aa80   ; El byte 1: por que paso va
	dec a			;aa83
	jr z,el_tipo_5_esta_plantado		;aa84
	jp p,el_tipo_5_ya_se_va		;aa86
	call le_toca_moverse		;aa89   ; Si le toca moverse, se larga
	jr c,el_tipo_5_se_larga		;aa8c
	dec (ix+002h)		;aa8e   ; El byte 2: los cuadros que le quedan andando
	jr z,el_tipo_5_se_planta		;aa91
	call un_escalon_por_cuadro		;aa93   ; Un escalon de terreno por cuadro
	jp anima_el_tipo_5		;aa96   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
el_tipo_5_se_planta:		; Se encaja del todo en el terreno, se queda 0x5A cuadros y deja de avanzar
	inc (ix+001h)		;aa99
	ld (ix+002h),05ah		;aa9c   ; 0x5A cuadros plantado
	call mira_hacia_la_nave		;aaa0
	call encajate_del_todo		;aaa3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call cuando_vuelve_a_disparar		;aaa6
	ld de,00000h		;aaa9   ; Sin velocidad horizontal: quieto
	jp pon_la_velocidad_horizontal		;aaac
el_tipo_5_se_larga:		; Paso 2 y dos puntos a la izquierda
	ld (ix+001h),002h		;aaaf
	ld de,0fe00h		;aab3
	jp pon_la_velocidad_horizontal		;aab6
el_tipo_5_esta_plantado:		; Aguanta los 0x5A cuadros y luego echa a andar hacia la columna de la nave
	call le_toca_moverse		;aab9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr c,el_tipo_5_se_larga		;aabc
	dec (ix+002h)		;aabe   ; Los cuadros que le quedan plantado
	jr z,L_AAC9		;aac1
	call dispara_si_la_nave_le_cae_en_el_arco		;aac3
	jp se_corre_con_el_scroll_ocho		;aac6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_AAC9:
	dec (ix+001h)		;aac9   ; Se vuelve al paso de andar
	call cuanto_anda_este		;aacc
	ld a,(0c206h)		;aacf   ; 0xC206: la columna de la nave
	cp (ix+006h)		;aad2
	ld de,00200h		;aad5   ; Dos puntos hacia ese lado
	jr nc,L_AADD		;aad8
	ld de,0fe00h		;aada
L_AADD:
	jp pon_la_velocidad_horizontal		;aadd
el_tipo_5_ya_se_va:		; Sigue pegado al terreno mientras se aleja
	call anima_el_tipo_5		;aae0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr un_escalon_por_cuadro		;aae3
encajate_del_todo:		; 0xC969 a uno: se busca el terreno hasta encajar en el mismo cuadro
	ld a,001h		;aae5
	jr L_AAEA		;aae7
un_escalon_por_cuadro:		; 0xC969 a cero: solo un escalon de ocho puntos por cuadro
	xor a			;aae9
L_AAEA:
	ld (0c969h),a		;aaea   ; DISCO: al gancho en vez de `ld (0e969h),a`
	bit 0,(ix+013h)		;aaed   ; El bit 0 del byte 19: si entro por arriba anda por el suelo, y si no, por el techo
	jr z,busca_el_techo		;aaf1
busca_el_suelo:		; Mira el mapa 0x10 por debajo: sin pared baja ocho, y con pared sube hasta encajar
	ld h,(ix+006h)		;aaf3   ; 0x10 por debajo de sus pies
	ld a,(ix+004h)		;aaf6
	add a,010h		;aaf9
	ld l,a			;aafb
	call choca_con_el_mapa_3		;aafc   ; Ahi se le pregunta al mapa
	jr nc,baja_hasta_el_suelo		;aaff
sube_hasta_encajar:		; Con pared ocho puntos mas abajo, se sube ocho
	ld h,(ix+006h)		;ab01
	ld a,(ix+004h)		;ab04
	add a,008h		;ab07   ; Ocho por debajo
	ld l,a			;ab09
	call choca_con_el_mapa_3		;ab0a
	ret nc			;ab0d
	ld a,(ix+004h)		;ab0e
	sub 008h		;ab11   ; Ocho puntos mas arriba
	ld (ix+004h),a		;ab13
	ld a,(0c969h)		;ab16   ; DISCO: al gancho en vez de `ld a,(0e969h)` | Con 0xC969 a cero, solo un escalon por cuadro
	or a			;ab19
	ret z			;ab1a
	jr sube_hasta_encajar		;ab1b
baja_hasta_el_suelo:		; Sin nada debajo, baja de ocho en ocho hasta la fila 0x90
	ld a,(ix+004h)		;ab1d
	cp 090h		;ab20   ; Por debajo de la fila 0x90 ya no
	ret nc			;ab22
	add a,008h		;ab23
	ld (ix+004h),a		;ab25
	ld a,(0c969h)		;ab28   ; DISCO: al gancho en vez de `ld a,(0e969h)`
	or a			;ab2b
	ret z			;ab2c
	jr busca_el_suelo		;ab2d
busca_el_techo:		; El mismo baile, pero al reves: se pega por arriba
	ld h,(ix+006h)		;ab2f
	ld l,(ix+004h)		;ab32
	call choca_con_el_mapa_3		;ab35   ; Ahi se le pregunta al mapa
	jr nc,sube_hasta_el_techo		;ab38
	ld a,(ix+004h)		;ab3a
	add a,008h		;ab3d   ; Sin techo donde esta, baja ocho
	ld (ix+004h),a		;ab3f
	ld a,(0c969h)		;ab42   ; DISCO: al gancho en vez de `ld a,(0e969h)`
	or a			;ab45
	ret z			;ab46
	jr busca_el_techo		;ab47
sube_hasta_el_techo:		; Mientras haya sitio ocho mas arriba, sube, y no pasa de la fila 9
	ld h,(ix+006h)		;ab49   ; Ocho puntos por encima
	ld a,(ix+004h)		;ab4c
	sub 008h		;ab4f
	ld l,a			;ab51
	call choca_con_el_mapa_3		;ab52   ; Ahi se le pregunta al mapa
	ret c			;ab55
	ld a,(ix+004h)		;ab56
	cp 009h		;ab59   ; Por encima de la fila 9 ya no
	ret c			;ab5b
	ld a,(ix+004h)		;ab5c
	sub 008h		;ab5f   ; Ocho puntos mas arriba
	ld (ix+004h),a		;ab61
	ld a,(0c969h)		;ab64   ; DISCO: al gancho en vez de `ld a,(0e969h)`
	or a			;ab67
	ret z			;ab68
	jr sube_hasta_el_techo		;ab69
cuanto_anda_este:		; Entre 0x2D y 0x4C cuadros andando, echados a suertes con el registro R
	ld a,r		;ab6b   ; El registro R, la moneda al aire del cartucho
	and 01fh		;ab6d
	add a,02dh		;ab6f
	ld (ix+002h),a		;ab71
	ret			;ab74
cuando_vuelve_a_disparar:		; 0x3C cuadros menos el doble de la dificultad
	ld a,(0c111h)		;ab75   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La dificultad por dos...
	add a,a			;ab78
	sub 03ch		;ab79   ; ...restada de 0x3C
	neg		;ab7b
	ld (ix+010h),a		;ab7d
	ret			;ab80
dispara_si_la_nave_le_cae_en_el_arco:		; Al agotarse la espera mide el angulo hasta la nave y solo dispara si la tiene delante
	dec (ix+010h)		;ab81   ; El byte 16: los cuadros hasta el disparo
	ret nz			;ab84
	call cuando_vuelve_a_disparar		;ab85   ; Recargada la espera
	call mira_hacia_la_nave		;ab88   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y el dibujo, hacia donde este la nave
	bit 0,(ix+013h)		;ab8b   ; El bit 0 del byte 19: si anda por el suelo...
	jr z,L_AB9A		;ab8f
	ld a,(0c204h)		;ab91   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...la nave tiene que quedarle por encima
	cp (ix+004h)		;ab94
	ret nc			;ab97
	jr L_ABA1		;ab98
L_AB9A:
	ld a,(0c204h)		;ab9a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y si anda por el techo, por debajo
	cp (ix+004h)		;ab9d
	ret c			;aba0
L_ABA1:
	ld e,(ix+004h)		;aba1
	ld d,(ix+006h)		;aba4
	call mide_la_distancia_a_la_nave		;aba7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | De ahi sale el angulo hasta la nave, en 0xCC18
	ld a,(0cc18h)		;abaa
	cp 080h		;abad   ; Doblado a media vuelta...
	jr c,L_ABB3		;abaf
	neg		;abb1
L_ABB3:
	cp 040h		;abb3   ; ...y a un cuarto
	jr c,L_ABB9		;abb5
	sub 040h		;abb7
L_ABB9:
	sub 008h		;abb9   ; Solo dispara si le cae dentro de 0x30
	cp 030h		;abbb
	ret nc			;abbd
	jp L_92BE		;abbe
anima_el_tipo_5:		; Dos dibujos, uno cada cuatro cuadros; el par sale de si sube o baja y de si anda por el suelo o por el techo
	ld a,(ix+00ah)		;abc1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El byte 10: subiendo o bajando
	or a			;abc4
	ld hl,0abddh		;abc5
	jp p,L_ABCD		;abc8
	inc hl			;abcb
	inc hl			;abcc
L_ABCD:
	bit 0,(ix+013h)		;abcd   ; Y por el suelo o por el techo: cuatro pares en total
	jr z,L_ABD7		;abd1
	ld bc,00004h		;abd3
	add hl,bc			;abd6
L_ABD7:
	ld bc,00302h		;abd7   ; Dos dibujos, uno cada cuatro cuadros
	jp anima_en_redondo		;abda   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)

; ----------------------------------------------------------------------
; DATOS tabla_AB58: Ocho bytes que lee 0xAB40 del cartucho.
;   0xabdd..0xabe5  (8 bytes)
DATA_tabla_AB58:
	defb 0f4h,0f8h,0d0h,0d4h,0e8h,0ech,0dch,0e0h	; abdd  ........

; ======================================================================
; CODIGO 0xabe5..0xac58  (115 bytes)
; ======================================================================


mira_hacia_la_nave:		; El dibujo cambia segun la nave le quede a un lado o al otro
	bit 0,(ix+013h)		;abe5   ; El bit 0 del byte 19: suelo o techo
	jr z,L_ABFB		;abe9
	ld b,0f0h		;abeb   ; Andando por el suelo, el 0xF0...
	ld a,(0c206h)		;abed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp (ix+006h)		;abf0
	jr nc,L_ABF7		;abf3
	ld b,0e4h		;abf5   ; ...o el 0xE4 si la nave va por delante
L_ABF7:
	ld (ix+00ch),b		;abf7
	ret			;abfa
L_ABFB:
	ld b,0fch		;abfb   ; Y por el techo, el 0xFC...
	ld a,(0c206h)		;abfd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp (ix+006h)		;ac00
	jr nc,L_AC07		;ac03
	ld b,0d8h		;ac05   ; ...o el 0xD8
L_AC07:
	ld (ix+00ch),b		;ac07
	ret			;ac0a

; ----------------------------------------------------------------------
; LA LLUVIA DE PIEDRAS
; Un cronometro de 0x384 cuadros -quince segundos- durante el cual cada
; pocos cuadros cae una piedra del tipo 8. De donde sale cada una lo echa
; a suertes el registro R entre las dieciseis posiciones de 0xAC58, y cada
; cuanto cae lo manda la dificultad: 0x14 cuadros menos 0xE111. Al agotarse
; el cronometro se llama a p01:0x7D64 del cartucho y la fase sigue.
; ----------------------------------------------------------------------
arranca_la_lluvia:		; El cronometro a 0x384 cuadros y la cadencia a 0x14 menos la dificultad
	ld hl,0c970h		;ac0b   ; DISCO: al gancho en vez de `ld hl,0e970h` | 0xC970: el cronometro, 0x384 cuadros
	ld bc,00384h		;ac0e
	ld (hl),c			;ac11
	inc l			;ac12
	ld (hl),b			;ac13
	ld a,001h		;ac14   ; 0xC972 a uno: la lluvia esta en marcha
	inc l			;ac16
	ld (hl),a			;ac17
	inc l			;ac18
	ld a,(0c111h)		;ac19   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0x14 menos la dificultad: los cuadros entre piedra y piedra
	sub 014h		;ac1c
	neg		;ac1e
	inc l			;ac20
	ld hl,0c974h		;ac21
	ld (hl),a			;ac24
	inc l			;ac25
	ld (hl),a			;ac26
	ret			;ac27
cae_una_piedra:		; Baja el cronometro y, cada pocos cuadros, suelta una piedra por una de las dieciseis puertas de 0xAC58
	ld a,(0c1c0h)		;ac28   ; Con la pantalla parada, no
	and a			;ac2b
	ret nz			;ac2c
	ld a,(0c972h)		;ac2d   ; 0xC972: solo si la lluvia esta en marcha
	or a			;ac30
	ret z			;ac31
	ld hl,(0c970h)		;ac32   ; Un cuadro menos de lluvia
	dec hl			;ac35
	ld (0c970h),hl		;ac36
	ld a,l			;ac39
	or h			;ac3a
	jp z,marca_que_el_jefe_murio		;ac3b   ; Agotado el cronometro, la fase sigue
	ld hl,0c974h		;ac3e   ; 0xC974: los cuadros hasta la piedra siguiente
	dec (hl)			;ac41
	ret nz			;ac42
	inc l			;ac43
	ld a,(hl)			;ac44   ; Recargados desde 0xE975
	dec l			;ac45
	ld (hl),a			;ac46
	ld a,r		;ac47   ; El registro R elige una de las dieciseis puertas
	and 00fh		;ac49
	ld hl,0ac58h		;ac4b
	call dame_palabra		;ac4e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_AC51:
	ld c,000h		;ac51
	ld a,008h		;ac53   ; El tipo 8: la piedra
	jp saca_un_objeto		;ac55

; ----------------------------------------------------------------------
; DATOS tabla_ABD3: Treinta y dos bytes que lee 0xAC4B, en parejas.
;   0xac58..0xac78  (32 bytes)
DATA_tabla_ABD3:
	defb 008h,010h	; ac58
	defb 098h,010h	; ac5a
	defb 020h,030h	; ac5c
	defb 048h,030h	; ac5e
	defb 070h,048h	; ac60
	defb 048h,060h	; ac62
	defb 030h,080h	; ac64
	defb 098h,080h	; ac66
	defb 008h,090h	; ac68
	defb 028h,0a8h	; ac6a
	defb 080h,0a8h	; ac6c
	defb 018h,0c0h	; ac6e
	defb 060h,0c0h	; ac70
	defb 008h,0d8h	; ac72
	defb 008h,0f0h	; ac74
	defb 098h,0f0h	; ac76

; ======================================================================
; CODIGO 0xac78..0xad01  (137 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LAS PAREDES DE PIEDRAS DE LAS FASES 2 Y 8
; Aqui no hay guion de tiempo: hay una lista de DISTANCIAS. Cada paso con
; columna nueva se recorre la lista de la fase -0xAD06 para la segunda y
; 0xAD12 para la octava- y se compara cada distancia con la recorrida; al
; caer justo, se suelta una pared de cinco piedras (tres en la octava) por
; una columna o por la otra, una por cuadro. El bit 7 de la distancia, que
; se aparta antes de comparar, es el que dice por que lado entran.
; ----------------------------------------------------------------------
mira_si_toca_pared:		; Compara la distancia recorrida con la lista de la fase y, al coincidir, monta una pared de piedras
	ld a,(0c978h)		;ac78   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC978: con una pared en marcha, a soltarla
	or a			;ac7b
	jp nz,suelta_la_pared		;ac7c
	ld a,(0c100h)		;ac7f   ; Solo en los pasos con columna nueva
	or a			;ac82
	ret z			;ac83
	ld a,(0c061h)		;ac84   ; La fase segunda tiene su lista...
	cp 002h		;ac87
	jp z,L_AC98		;ac89
	cp 008h		;ac8c   ; ...y la octava la suya; las demas no llevan
	ret nz			;ac8e
	ld hl,0ad12h		;ac8f   ; Diecisiete distancias, y las paredes de tres
	ld bc,01101h		;ac92
	jp L_AC9E		;ac95
L_AC98:
	ld hl,0ad06h		;ac98   ; Seis distancias, y las paredes de cinco
	ld bc,00600h		;ac9b
L_AC9E:
	ld (0cc00h),hl		;ac9e   ; La lista y la cuenta, aparcadas en 0xCC00
	ld (0cc02h),bc		;aca1
recorre_las_distancias:		; Una por una, contra la distancia recorrida
	push bc			;aca5
	ld a,(0cc03h)		;aca6   ; De la cuenta sale el indice
	sub b			;aca9
	ld hl,(0cc00h)		;acaa
	call dame_palabra		;acad   ; La palabra que toca de la lista
	ld a,d			;acb0
	exx			;acb1   ; El byte alto se guarda entero...
	ld d,a			;acb2
	exx			;acb3
	and 07fh		;acb4   ; ...y se compara sin su bit 7
	ld d,a			;acb6
	ld hl,(0c063h)		;acb7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | DCOMPR contra la distancia recorrida
	rst 20h			;acba
	pop bc			;acbb
	jp z,monta_la_pared		;acbc   ; Justo esta: pared
	djnz recorre_las_distancias		;acbf
	ret			;acc1
monta_la_pared:		; El bit 7 de la distancia elige la columna, y la fase cuantas piedras trae
	exx			;acc2
	rl d		;acc3   ; El bit 7 apartado antes: por que lado entran
	ld a,0c0h		;acc5   ; La columna 0xC0...
	jp nc,L_ACCC		;acc7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,040h		;acca   ; ...o la 0x40
L_ACCC:
	ld (0c97ah),a		;accc   ; 0xC97A: por ahi caen todas
	ld hl,00501h		;accf   ; Cinco piedras, una por cuadro...
	ld a,(0cc02h)		;acd2
	or a			;acd5
	jp z,L_ACDC		;acd6
	ld hl,00302h		;acd9   ; ...o tres de dos en dos cuadros
L_ACDC:
	ld (0c978h),hl		;acdc
	ret			;acdf
suelta_la_pared:		; Una piedra por cuadro, cada una en su fila, hasta agotar la cuenta
	ld hl,lad00h		;ace0   ; La base de la tabla cae sobre el `ret` de aqui al lado: nunca se lee, porque el indice nunca vale cero
	dec a			;ace3
	jp z,L_ACE8		;ace4
	inc hl			;ace7
L_ACE8:
	ld a,(0c979h)		;ace8   ; 0xC979: cual toca
	add a,l			;aceb
	ld l,a			;acec
	jr nc,L_ACF0		;aced
	inc h			;acef
L_ACF0:
	ld e,(hl)			;acf0
	ld a,(0c97ah)		;acf1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Todas por la misma columna
	ld d,a			;acf4
	call L_AC51		;acf5   ; El tipo 8: la piedra
	ld hl,0c979h		;acf8
	dec (hl)			;acfb   ; Una menos
	ret nz			;acfc
	dec l			;acfd
	ld (hl),000h		;acfe   ; Y con la ultima, la pared se acaba
L_AD00:
	ret			;ad00

; ----------------------------------------------------------------------
; DATOS tabla_AC7B (tramo): Seis bytes que lee 0xAC5B del cartucho con la base
;   0xAD00.
;   0xad01..0xad06  (5 bytes)  de 0xad00..0xad06 (6 bytes)
DATA_tabla_AC7B_AD01:
	defb 08ch,06ch,04ch,02ch,00ch	; ad01

; ----------------------------------------------------------------------
; DATOS tabla_AC81: Doce bytes que lee 0xAC13 del cartucho.
;   0xad06..0xad12  (12 bytes)
DATA_tabla_AC81:
	defb 044h,001h	; ad06
	defb 04ch,001h	; ad08
	defb 070h,001h	; ad0a
	defb 078h,001h	; ad0c
	defb 080h,001h	; ad0e
	defb 088h,001h	; ad10

; ----------------------------------------------------------------------
; DATOS tabla_AC8D: Treinta y cuatro bytes que lee 0xAC0A del cartucho, en
;   parejas.
;   0xad12..0xad34  (34 bytes)
DATA_tabla_AC8D:
	defb 088h,000h	; ad12
	defb 090h,000h	; ad14
	defb 0c8h,000h	; ad16
	defb 0d0h,000h	; ad18
	defb 004h,001h	; ad1a
	defb 01ch,001h	; ad1c
	defb 024h,001h	; ad1e
	defb 050h,001h	; ad20
	defb 058h,001h	; ad22
	defb 060h,001h	; ad24
	defb 062h,081h	; ad26
	defb 068h,001h	; ad28
	defb 06ah,081h	; ad2a
	defb 070h,001h	; ad2c
	defb 072h,081h	; ad2e
	defb 078h,001h	; ad30
	defb 07ah,081h	; ad32

; ======================================================================
; CODIGO 0xad34..0xad9d  (105 bytes)
; ======================================================================


remata_el_tipo_8:		; Contadores a cero, diez cuadros en el byte 2 y quieta
	xor a			;ad34
	ld (ix+01bh),a		;ad35
	ld (ix+01dh),a		;ad38
	ld (ix+002h),00ah		;ad3b   ; Diez cuadros
	jp pon_la_velocidad_a_cero		;ad3f
mueve_el_tipo_8:		; La piedra crece en tres pasos de diez cuadros y, ya crecida, se queda quieta disparando
	ld a,(ix+001h)		;ad42   ; El byte 1: si ya ha crecido
	or a			;ad45
	jr nz,la_piedra_dispara		;ad46
	call se_corre_con_el_scroll_ocho		;ad48   ; Mientras crece se corre con el scroll
	dec (ix+002h)		;ad4b   ; Diez cuadros por paso
	ret nz			;ad4e
	inc (ix+01dh)		;ad4f   ; Un paso mas de los tres
	ld a,(ix+01dh)		;ad52
	cp 003h		;ad55
	jr nc,L_AD5F		;ad57
	ld (ix+002h),00ah		;ad59   ; Otros diez cuadros
	jr dibujo_de_la_piedra		;ad5d
L_AD5F:
	ld (ix+01bh),003h		;ad5f   ; El byte 27 a tres: ya esta crecida
	inc (ix+001h)		;ad63
	call dibujo_de_la_piedra		;ad66   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El dibujo grande
	call velocidad_de_sus_disparos		;ad69   ; Y la velocidad de sus disparos
	jp apunta_desde_donde_esta		;ad6c
la_piedra_dispara:		; Ya crecida, cada ocho cuadros suelta un disparo
	ld a,(0c06ah)		;ad6f   ; 0xC06A: en la primera vuelta no dispara
	dec a			;ad72
	ret m			;ad73
	jr nz,L_AD81		;ad74
	ld a,(0c200h)		;ad76   ; Con la nave a medio explotar, tampoco
	cp 003h		;ad79
	ret c			;ad7b
	ld a,(0c20eh)		;ad7c
	or a			;ad7f
	ret z			;ad80
L_AD81:
	ld a,(0c008h)		;ad81   ; El bit 4 de 0xC008
	and 010h		;ad84
	ret z			;ad86
	ld a,(0c003h)		;ad87   ; Uno de cada ocho cuadros
	and 007h		;ad8a
	ret nz			;ad8c
	jp L_92BE		;ad8d
dibujo_de_la_piedra:		; Del par de 0xAD9B salen el caracter y el color: 0xC0 en 5, 0xC4 en 7 y 0xC8 en 0x0F
	ld hl,0ad9bh		;ad90   ; La tabla de 0xAD9B, en parejas
	call dame_palabra		;ad93
	ld (ix+00ch),d		;ad96   ; El caracter al byte 12 y el color al 13
	ld (ix+00dh),e		;ad99
	ret			;ad9c

; ----------------------------------------------------------------------
; DATOS tabla_AD16 (tramo): Ocho bytes que lee 0xAD0B del cartucho con la base
;   0xAD9B, en parejas.
;   0xad9d..0xada3  (6 bytes)  de 0xad9b..0xada3 (8 bytes)
DATA_tabla_AD16_AD9D:
	defb 005h,0c0h	; ad9d
	defb 007h,0c4h	; ad9f
	defb 00fh,0c8h	; ada1

; ======================================================================
; CODIGO 0xada3..0xaded  (74 bytes)
; ======================================================================


velocidad_de_sus_disparos:		; 0x40 mas la dificultad
	ld a,(0c111h)		;ada3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,040h		;ada6
	ld (0c110h),a		;ada8
	ret			;adab
remata_el_tipo_9:		; Sin velocidad vertical y tres puntos a la izquierda
	ld de,00000h		;adac
	call pon_la_velocidad_vertical		;adaf
	ld de,0fd00h		;adb2
	jp pon_la_velocidad_horizontal		;adb5
mueve_el_tipo_9:		; Cruza recto y, pasada la mitad de la pantalla, se pone a la altura de la nave
	call dispara_sin_apuntar		;adb8   ; Dispara sin apuntar
	ld bc,00306h		;adbb   ; Seis dibujos, uno cada cuatro cuadros
	ld hl,0adedh		;adbe
	call anima_en_redondo		;adc1
	ld a,(ix+006h)		;adc4   ; Hasta la columna 0x80 va recto
	cp 080h		;adc7
	ret nc			;adc9
	ld a,(0c204h)		;adca   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fila de la nave menos la suya
	sub (ix+004h)		;adcd
	push af			;add0
	add a,003h		;add1
	cp 007h		;add3   ; A menos de siete ya esta en su fila
	jr c,ya_esta_en_la_fila_de_la_nave		;add5
	pop af			;add7
	jr c,sube_hacia_la_nave		;add8
	ld de,00100h		;adda   ; La nave por debajo: un punto por cuadro hacia abajo
	jp pon_la_velocidad_vertical		;addd
sube_hacia_la_nave:		; Un punto por cuadro hacia arriba
	ld de,0ff00h		;ade0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Por encima: uno hacia arriba
	jp pon_la_velocidad_vertical		;ade3
ya_esta_en_la_fila_de_la_nave:		; Se queda a esa altura
	pop af			;ade6
	ld de,00000h		;ade7   ; Y en su fila, ni sube ni baja
	jp pon_la_velocidad_vertical		;adea

; ----------------------------------------------------------------------
; DATOS tabla_AD68: Seis bytes que lee 0xAD39 del cartucho: una ida y vuelta
;   (0xEC, 0xF0, 0xF4, 0xF8, 0xF4, 0xF0).
;   0xaded..0xadf3  (6 bytes)
DATA_tabla_AD68:
	defb 0ech,0f0h,0f4h,0f8h,0f4h,0f0h	; aded

; ======================================================================
; CODIGO 0xadf3..0xae38  (69 bytes)
; ======================================================================


remata_el_tipo_0A:		; Los de la tanda se curvan alternandose: uno hacia arriba y el siguiente hacia abajo
	ld de,00080h		;adf3
	ld bc,0fc00h		;adf6
	ld a,(0c162h)		;adf9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC162: cuantos quedan de la tanda
	bit 0,a		;adfc   ; Su bit 0 decide hacia donde se curva este
	jr nz,L_AE06		;adfe
	ld de,0ff80h		;ae00
	ld bc,00400h		;ae03
L_AE06:
	call pon_la_aceleracion_vertical		;ae06
	ld d,b			;ae09   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld e,c			;ae0a
	call pon_la_velocidad_vertical		;ae0b
	call pon_la_aceleracion_horizontal		;ae0e
	ld de,0fd00h		;ae11   ; Tres puntos a la izquierda
	jp pon_la_velocidad_horizontal		;ae14
mueve_el_tipo_0A:		; Se va curvando y, al llegar a la columna 0x30, da la vuelta y se vuelve por donde vino
	call dispara_sin_apuntar		;ae17   ; Dispara sin apuntar
	call anima_el_tipo_0A		;ae1a   ; Seis dibujos, uno cada cuatro cuadros
	call suma_la_aceleracion_vertical		;ae1d   ; La curva: la aceleracion se suma a la velocidad
	call compara_velocidad_y_aceleracion		;ae20
	call z,pon_la_aceleracion_al_reves		;ae23
	ld a,(ix+006h)		;ae26   ; Pasada la columna 0x30...
	cp 030h		;ae29
	call c,cambia_el_signo_de_la_velocidad_horizontal		;ae2b   ; ...se le da la vuelta y se vuelve
	ret			;ae2e
anima_el_tipo_0A:		; Seis dibujos en ida y vuelta, uno cada cuatro cuadros
	ld bc,00306h		;ae2f
	ld hl,0ae38h		;ae32
	jp anima_en_redondo		;ae35

; ----------------------------------------------------------------------
; DATOS tabla_ADB3: Seis bytes que lee 0xADAD del cartucho: otra ida y vuelta
;   (0xBC, 0xC0, 0xC4, 0xC8, 0xC4, 0xC0).
;   0xae38..0xae3e  (6 bytes)
DATA_tabla_ADB3:
	defb 0bch,0c0h,0c4h,0c8h,0c4h,0c0h	; ae38

; ======================================================================
; CODIGO 0xae3e..0xae5e  (32 bytes)
; ======================================================================


remata_el_tipo_0B:		; Las velocidades salen de una tabla indexada por 0xC15A, y en la segunda vuelta van mas rapidas
	ld a,(0c06ah)		;ae3e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC06A: de la segunda vuelta en adelante, otra tabla
	or a			;ae41
	ld bc,0fe00h		;ae42   ; Dos puntos a la izquierda...
	ld hl,0ae5ch		;ae45
	jr z,L_AE50		;ae48
	ld bc,0fd00h		;ae4a   ; ...o tres en la segunda vuelta
	ld hl,0ae62h		;ae4d
L_AE50:
	ld a,(0c15ah)		;ae50   ; 0xC15A dice cual de las parejas le toca
	call dame_palabra		;ae53
	call pon_la_velocidad_vertical		;ae56
	ld d,b			;ae59
	ld e,c			;ae5a
	jp pon_la_velocidad_horizontal		;ae5b

; ----------------------------------------------------------------------
; DATOS tabla_ADD7_AE5E: parte (0xADD9-0xADDD del cartucho) de tabla_ADD7:
;   Seis bytes que lee 0xADC0 del cartucho.
;   0xae5e..0xae62  (4 bytes)
DATA_tabla_ADD7_AE5E:
	defb 000h,0ffh,000h,000h	; ae5e

; ----------------------------------------------------------------------
; DATOS tabla_ADDD: Ocho bytes que lee 0xADC8 del cartucho.
;   0xae62..0xae6a  (8 bytes)
DATA_tabla_ADDD:
	defb 000h,001h	; ae62
	defb 080h,0feh	; ae64
	defb 000h,000h	; ae66
	defb 080h,001h	; ae68

; ======================================================================
; CODIGO 0xae6a..0xae88  (30 bytes)
; ======================================================================


mueve_el_tipo_0B:		; Cuatro dibujos, y de la tercera vuelta en adelante dispara cada 0x20 cuadros
	ld bc,00304h		;ae6a   ; Cuatro dibujos, uno cada cuatro cuadros
	ld hl,0ae88h		;ae6d
	call anima_en_redondo		;ae70   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c06ah)		;ae73   ; 0xC06A: hasta la tercera vuelta no dispara
	cp 002h		;ae76
	ret c			;ae78
	ld a,(0c003h)		;ae79
	and 01fh		;ae7c
	ret nz			;ae7e
	ld a,(0c008h)		;ae7f   ; El bit 4 de 0xC008
	and 010h		;ae82
	ret z			;ae84
	jp L_92BE		;ae85

; ----------------------------------------------------------------------
; DATOS tabla_AE03: Cuatro bytes (0xDC, 0xE0, 0xE4, 0xE8) que lee 0xAE6D.
;   0xae88..0xae8c  (4 bytes)
DATA_tabla_AE03:
	defb 0dch,0e0h,0e4h,0e8h	; ae88

; ======================================================================
; CODIGO 0xae8c..0xaeae  (34 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL BICHO QUE HACE EL OCHO
; El tipo 0x0C no persigue a nadie: lleva un recorrido escrito, nueve
; pasos que se van despachando por el byte 1. Cada paso espera a que la
; columna llegue a un numero -0x41, 9, 0x40, 0xAE, 0xE8, 0xB1- y entonces
; cambia de rumbo. El bit 7 del byte 1 no cuenta para el despacho: es un
; espejo, y hace que los que entran por la mitad de abajo describan el
; mismo recorrido del reves.
; ----------------------------------------------------------------------
remata_el_tipo_0C:		; Entrando por la mitad de abajo, el bit 7 del byte 1 le da la vuelta al recorrido
	ld a,(ix+004h)		;ae8c   ; El bit 7 de la fila: por que mitad entra
	or a			;ae8f
	jp p,L_AE97		;ae90   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (ix+001h),080h		;ae93   ; El bit 7 del byte 1: el recorrido, en espejo
L_AE97:
	call pon_la_velocidad_a_cero		;ae97
	ld de,0fe00h		;ae9a   ; Dos puntos a la izquierda
	jp pon_la_velocidad_horizontal		;ae9d
mueve_el_tipo_0C:		; Nueve pasos de recorrido, despachados por el byte 1 sin su bit 7
	call anima_el_tipo_0C		;aea0   ; Seis dibujos, uno cada ocho cuadros
	call dispara_sin_apuntar		;aea3   ; Dispara sin apuntar
	ld a,(ix+001h)		;aea6
	and 07fh		;aea9   ; El byte 1 sin su bit 7: el paso
	call despachador		;aeab

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_AE26: Nueve palabras pegadas detras del `call
;   0x4010` de 0xAE26 del cartucho. (con 14 bytes distintos del cartucho)
;   0xaeae..0xaec0  (18 bytes)
DATA_tabla_del_despachador_AE26:
	defb 0c0h,0aeh,0deh,0aeh,0f1h,0aeh,0feh,0aeh,00dh,0afh,025h,0afh,038h,0afh,045h,0afh	; aeae  ..........%.8.E.
	defb 054h,0afh	; aebe	DISCO: datos distintos del cartucho (datos tabla_del_despachador_AE26) (desde 0xAEBE, 2 bytes)

; ======================================================================
; CODIGO 0xaec0..0xaf5e  (158 bytes)
; ======================================================================


paso_0_del_ocho:		; En la columna 0x41 empieza a subir -o a bajar, si va en espejo- sin dejar de ir a la izquierda
	ld a,(ix+006h)		;aec0   ; Hasta la columna 0x41, de frente
	cp 041h		;aec3
	ret nc			;aec5
	inc (ix+001h)		;aec6
	ld de,00200h		;aec9
	bit 7,(ix+001h)		;aecc   ; El espejo: hacia abajo o hacia arriba
	jr z,L_AED5		;aed0
	ld de,0fe00h		;aed2
L_AED5:
	call pon_la_velocidad_vertical		;aed5
	ld de,0fe00h		;aed8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp pon_la_velocidad_horizontal		;aedb
paso_1_del_ocho:		; En la columna 9 se para en horizontal y aguanta 0x11 cuadros
	ld a,(ix+006h)		;aede
	cp 009h		;aee1   ; Hasta la columna 9
	ret nc			;aee3
	inc (ix+001h)		;aee4
	ld (ix+002h),011h		;aee7   ; 0x11 cuadros
	ld de,00000h		;aeeb
	jp pon_la_velocidad_horizontal		;aeee
paso_2_del_ocho:		; Agotados los cuadros, dos puntos a la derecha
	dec (ix+002h)		;aef1
	ret nz			;aef4
	inc (ix+001h)		;aef5
	ld de,00200h		;aef8
	jp pon_la_velocidad_horizontal		;aefb
paso_3_del_ocho:		; Pasada la columna 0x40, deja de subir y baja
	ld a,(ix+006h)		;aefe   ; Hasta la columna 0x40, como iba
	cp 040h		;af01
	ret c			;af03
	inc (ix+001h)		;af04
	ld de,00000h		;af07   ; Y ahi deja de subir y bajar
	jp pon_la_velocidad_vertical		;af0a
paso_4_del_ocho:		; En la columna 0xAE se curva al otro lado
	ld a,(ix+006h)		;af0d   ; Hasta la columna 0xAE, como iba
	cp 0aeh		;af10
	ret c			;af12
	inc (ix+001h)		;af13
	ld de,0fe00h		;af16   ; Y ahi se curva al otro lado
	bit 7,(ix+001h)		;af19
	jr z,L_AF22		;af1d
	ld de,00200h		;af1f
L_AF22:
	jp pon_la_velocidad_vertical		;af22
paso_5_del_ocho:		; En la columna 0xE8 se para y aguanta 0x0F cuadros
	ld a,(ix+006h)		;af25
	cp 0e8h		;af28
	ret c			;af2a
	inc (ix+001h)		;af2b
	ld (ix+002h),00fh		;af2e   ; 0x0F cuadros
	ld de,00000h		;af32
	jp pon_la_velocidad_horizontal		;af35
paso_6_del_ocho:		; Y entonces dos puntos a la izquierda otra vez
	dec (ix+002h)		;af38
	ret nz			;af3b
	inc (ix+001h)		;af3c
	ld de,0fe00h		;af3f
	jp pon_la_velocidad_horizontal		;af42
paso_7_del_ocho:		; Pasada la columna 0xB1, deja de subir y bajar
	ld a,(ix+006h)		;af45   ; Hasta la columna 0xB1, como iba
	cp 0b1h		;af48
	ret nc			;af4a
	inc (ix+001h)		;af4b
	ld de,00000h		;af4e   ; Y ahi deja de subir y bajar
	jp pon_la_velocidad_vertical		;af51
paso_8_del_ocho:		; El ultimo paso no hace nada: el bicho sigue como iba
	ret			;af54   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
anima_el_tipo_0C:		; Seis dibujos, uno cada ocho cuadros
	ld bc,00706h		;af55
	ld hl,0af5eh		;af58
	jp anima_en_redondo		;af5b

; ----------------------------------------------------------------------
; DATOS tabla_AED9: Seis bytes que lee 0xAED3 del cartucho.
;   0xaf5e..0xaf64  (6 bytes)
DATA_tabla_AED9:
	defb 029h,02ah,02bh,02ch,02bh,02ah	; af5e

; ======================================================================
; CODIGO 0xaf64..0xafc4  (96 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA FASE 7 VA POR GUION, Y CADA APARICION CABE EN UNA PALABRA
; Las demas fases sueltan bichos por rachas; la septima los tiene
; ESCRITOS uno a uno en la lista de 0xAFC4, cuarenta y tres apariciones en
; ochenta y seis bytes. Cada una es una sola palabra bien apretada: el byte
; bajo y el bit 0 del alto son la distancia -nueve bits- a la que sale, los
; bits 1 y 2 del alto son la variante, y los cinco de arriba, la fila. La
; lista se recorre con un cursor en 0xE968 y acaba en 0xFFFF.
; ----------------------------------------------------------------------
adelanta_el_guion:		; Se salta de golpe todas las apariciones que ya quedan por detras de la distancia recorrida
	ld a,(0c061h)		;af64   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo la fase 7 lleva guion
	cp 007h		;af67
	ret nz			;af69
	call saca_esta_aparicion		;af6a
	jp z,adelanta_el_guion		;af6d   ; Mientras vayan cayendo, se siguen sacando
	ret c			;af70   ; Pasada la distancia de la que toca, se para
	ld hl,0c968h		;af71
	inc (hl)			;af74   ; Y las que quedan detras, se saltan
	jp adelanta_el_guion		;af75
mira_el_guion:		; Cada paso con columna nueva saca todas las apariciones que caigan en esta distancia
	ld a,(0c061h)		;af78   ; Solo la fase 7
	cp 007h		;af7b
	ret nz			;af7d
	ld a,(0c100h)		;af7e   ; Y solo en los pasos con columna nueva
	and a			;af81
	ret z			;af82
	ld a,0f8h		;af83   ; 0xCC04 a 0xF8: todas entran por la derecha
	ld (0cc04h),a		;af85
saca_las_que_toquen:		; Una detras de otra mientras coincidan
	call saca_esta_aparicion		;af88
	jp z,saca_las_que_toquen		;af8b
	ret			;af8e
saca_esta_aparicion:		; Si la distancia de la lista es la de ahora, adelanta el cursor y suelta el bicho
	call esta_es_la_distancia		;af8f   ; Sin coincidir, no hay nada que hacer
	ret nz			;af92
	ld hl,0c968h		;af93
	inc (hl)			;af96   ; Una aparicion menos en la lista
	ld a,c			;af97   ; Los cinco bits de arriba: la fila
	and 0f8h		;af98
	ld e,a			;af9a
	ld a,(0cc04h)		;af9b   ; Con la columna por debajo de 0x80 no se saca nada
	cp 080h		;af9e
	jr nc,saca_el_tipo_0D		;afa0
	xor a			;afa2
	ret			;afa3
saca_el_tipo_0D:		; La columna, la fila y la variante ya desempaquetadas
	ld d,a			;afa4
	ld a,c			;afa5   ; Los bits 1 y 2: la variante
	rra			;afa6
	and 003h		;afa7
	ld c,a			;afa9
	ld a,00dh		;afaa   ; El tipo 0x0D
	call saca_un_objeto		;afac
	xor a			;afaf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;afb0
esta_es_la_distancia:		; Desempaqueta la palabra del guion y compara sus nueve bits de distancia con la recorrida
	ld hl,0afc4h		;afb1   ; La palabra que toca de la lista
	ld a,(0c968h)		;afb4
	call dame_palabra		;afb7
	ld c,d			;afba   ; El byte alto se guarda entero...
	ld a,d			;afbb
	and 001h		;afbc   ; ...y de el solo el bit 0 es distancia
	ld d,a			;afbe
	ld hl,(0c063h)		;afbf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | DCOMPR contra la distancia recorrida
	rst 20h			;afc2
	ret			;afc3

; ----------------------------------------------------------------------
; DATOS tabla_AF3F: Ochenta y seis bytes que lee 0xAF2C del cartucho, en
;   parejas.
;   0xafc4..0xb01a  (86 bytes)
DATA_tabla_AF3F:
	defb 094h,028h	; afc4
	defb 0ach,068h	; afc6
	defb 0b3h,018h	; afc8
	defb 0b5h,028h	; afca
	defb 0b7h,018h	; afcc
	defb 0b9h,03ah	; afce
	defb 0c1h,018h	; afd0
	defb 0c8h,032h	; afd2
	defb 0c9h,070h	; afd4
	defb 0cdh,038h	; afd6
	defb 0cdh,072h	; afd8
	defb 0d5h,03ah	; afda
	defb 0d6h,050h	; afdc
	defb 0d6h,064h	; afde
	defb 0d8h,050h	; afe0
	defb 0d8h,060h	; afe2
	defb 0dbh,068h	; afe4
	defb 0ddh,038h	; afe6
	defb 0e9h,01ah	; afe8
	defb 0eah,030h	; afea
	defb 0eah,040h	; afec
	defb 0ech,030h	; afee
	defb 0ech,040h	; aff0
	defb 0eeh,062h	; aff2
	defb 0f1h,038h	; aff4
	defb 0f3h,068h	; aff6
	defb 001h,009h	; aff8
	defb 006h,055h	; affa
	defb 006h,061h	; affc
	defb 008h,051h	; affe
	defb 008h,063h	; b000
	defb 009h,019h	; b002
	defb 013h,069h	; b004
	defb 015h,079h	; b006
	defb 025h,019h	; b008
	defb 026h,033h	; b00a
	defb 026h,041h	; b00c
	defb 028h,031h	; b00e
	defb 028h,041h	; b010
	defb 029h,07bh	; b012
	defb 03dh,039h	; b014
	defb 05ch,089h	; b016
	defb 0ffh,0ffh	; b018

; ======================================================================
; CODIGO 0xb01a..0xb085  (107 bytes)
; ======================================================================


remata_el_tipo_0D:		; Byte 20 a uno, diez cuadros en el byte 2, el 28 a 0xFF y quieto
	xor a			;b01a
	ld (ix+01dh),a		;b01b
	inc a			;b01e
	ld (ix+014h),a		;b01f
	ld (ix+002h),00ah		;b022   ; Diez cuadros
	ld (ix+01ch),0ffh		;b026
	jp pon_la_velocidad_a_cero		;b02a
el_tipo_0D_se_va:		; Paso 2, dibujo 0xDC en color 0x0D y un punto a la izquierda
	ld (ix+001h),002h		;b02d   ; El paso 2: ya se esta yendo
	ld (ix+00ch),0dch		;b031   ; El dibujo 0xDC en color 0x0D
	ld (ix+00dh),00dh		;b035
	call pon_la_velocidad_a_cero		;b039
	ld de,0ff00h		;b03c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Un punto a la izquierda
	jp pon_la_velocidad_horizontal		;b03f
mueve_el_tipo_0D:		; Se queda en el sitio disparando cada diez cuadros hasta que se le acaban los 0xFF de vida, y entonces se va
	ld a,(ix+001h)		;b042   ; Del paso 2 en adelante ya se esta yendo
	cp 002h		;b045
	ret nc			;b047
	dec (ix+01ch)		;b048   ; El byte 28: 0xFF cuadros de vida
	jr z,el_tipo_0D_se_va		;b04b
	call anima_el_tipo_0D		;b04d   ; El dibujo, que cambia a destiempo
	ld a,(ix+001h)		;b050   ; El byte 1: quieto o disparando
	dec a			;b053
	jr z,el_tipo_0D_descansa		;b054
	dec (ix+002h)		;b056   ; Diez cuadros por paso
	ret nz			;b059
	inc (ix+001h)		;b05a
	ld (ix+002h),00ah		;b05d
	call velocidad_por_la_dificultad		;b061   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La velocidad del disparo, por la dificultad
	jp apunta_desde_donde_esta		;b064
el_tipo_0D_descansa:		; Otros diez cuadros quieto y a volver a disparar
	dec (ix+002h)		;b067
	ret nz			;b06a
	dec (ix+001h)		;b06b
	ld (ix+002h),00ah		;b06e
	jp pon_la_velocidad_a_cero		;b072
velocidad_por_la_dificultad:		; De la cuesta de 0xB085: 0x1A y dos mas por cada escalon de dificultad
	ld a,(0c111h)		;b075   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC111, la dificultad, indexa la cuesta de 0xB085
	ld hl,0b085h		;b078
	add a,l			;b07b
	ld l,a			;b07c
	jr nc,L_B080		;b07d
	inc h			;b07f
L_B080:
	ld a,(hl)			;b080
	ld (0c110h),a		;b081   ; DISCO: al gancho en vez de `ld (0e110h),a` | 0xC110: la velocidad de los disparos
	ret			;b084

; ----------------------------------------------------------------------
; DATOS rampa_B000: Dieciseis bytes de dos en dos (0x1A, 0x1C, 0x1E, ...) que
;   lee 0xAFF3 del cartucho.
;   0xb085..0xb095  (16 bytes)
DATA_rampa_B000:
	defb 01ah,01ch,01eh,020h,022h,024h,026h,028h,02ah,02ch,02eh,030h,032h,034h,036h,038h	; b085  ... "$&(*,.02468

; ======================================================================
; CODIGO 0xb095..0xb0c1  (44 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL PARPADEO A DESTIEMPO SALE DEL REGISTRO R
; Los seis dibujos de este bicho no se turnan a paso fijo: cada vez que
; cambia, el bit 0 del registro R decide si el siguiente dura 0x0F cuadros
; o solo 3. Con la misma tabla de seis dibujos, dos bichos que salgan a la
; vez nunca van sincronizados.
; ----------------------------------------------------------------------
anima_el_tipo_0D:		; Cambia de dibujo cada 0x0F o cada 3 cuadros, a suertes con el registro R
	dec (ix+014h)		;b095   ; El byte 20: los cuadros que le quedan a este dibujo
	ret nz			;b098
	ld b,00fh		;b099
	ld a,r		;b09b   ; El registro R: 0x0F cuadros o solo 3
	and 001h		;b09d
	jr nz,L_B0A3		;b09f
	ld b,003h		;b0a1
L_B0A3:
	ld (ix+014h),b		;b0a3
	inc (ix+01dh)		;b0a6   ; El byte 29: por que dibujo va
	ld a,(ix+01dh)		;b0a9
	cp 006h		;b0ac   ; Seis dibujos en redondo
	jr c,L_B0B4		;b0ae
	xor a			;b0b0
	ld (ix+01dh),a		;b0b1
L_B0B4:
	ld hl,0b0c1h		;b0b4
	add a,l			;b0b7
	ld l,a			;b0b8
	jr nc,L_B0BC		;b0b9
	inc h			;b0bb
L_B0BC:
	ld a,(hl)			;b0bc
	ld (ix+00ch),a		;b0bd
	ret			;b0c0

; ----------------------------------------------------------------------
; DATOS tabla_B03C: Seis bytes que lee 0xB0B4.
;   0xb0c1..0xb0c7  (6 bytes)
DATA_tabla_B03C:
	defb 0e0h,0e4h,0e8h,0ech,0e8h,0e4h	; b0c1

; ======================================================================
; CODIGO 0xb0c7..0xb2ef  (552 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL BLANCO QUE CIERRA EL TRAMO Y ABRE LA FASE DE BONUS
; Cinco fases -la 1, la 2, la 3, la 4 y la 7- llevan escrita una distancia
; a la que aparece un blanco: no es un objeto de los de siempre, sino tres
; bytes sueltos en 0xE1C1..0xE1C3 -tipo, fila y columna- que se corren con
; el scroll. Si la nave le pasa por encima, con margen de 0x10 en las dos
; direcciones, revienta todo lo que hay en pantalla, para el scroll en un
; limite propio de la fase, borra el renglon del guion y suena el 0xCD.
; Y ADEMAS ES LA PUERTA DE LAS FASES DE BONUS. 0xB130 del cartucho es lo UNICO en los
; 128 KB que pone 0xE1C0 distinto de cero, y p01:0x6D66 del cartucho, 0x6DA7 del cartucho, 0x6E15 del cartucho y
; 0x6F19 del cartucho -los finales de las fases 2, 3, 4 y 7- miran justo ese byte: con
; la pantalla parada saltan a las fases 9, 10, 11 y 12, y sin parar siguen
; su guion normal. O sea que tocar el blanco al final de esas cuatro fases
; es lo que abre el interludio. El blanco de la fase 1 no lleva a ninguno.
; ----------------------------------------------------------------------
mira_el_blanco_del_tramo:		; Con la pantalla parada cuenta hasta 0x40 y la suelta; y si no, mira si toca sacar el blanco y si la nave lo ha tocado
	ld a,(0c200h)		;b0c7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin nave no hay nada que mirar
	dec a			;b0ca
	ret m			;b0cb
	ld a,(0c1c0h)		;b0cc   ; 0xC1C0: la pantalla esta parada
	and a			;b0cf
	jr z,L_B0E1		;b0d0
	ld hl,0c1c5h		;b0d2   ; 0xC1C5: los cuadros que faltan
	dec (hl)			;b0d5
	ret nz			;b0d6
	ld a,002h		;b0d7   ; 0xC1C0 a dos y el sonido 0x41
	ld (0c1c0h),a		;b0d9
	ld a,041h		;b0dc
	jp mira_si_hay_sonido		;b0de
L_B0E1:
	call saca_el_blanco_si_toca		;b0e1
	ld a,(0c1c1h)		;b0e4   ; 0xC1C1: solo si el blanco esta puesto
	and a			;b0e7
	ret z			;b0e8
	call mira_si_la_nave_lo_toca		;b0e9
	jp corre_el_blanco		;b0ec
saca_el_blanco_si_toca:		; Cada fase tiene su distancia y su fila; las que no estan en la lista no llevan blanco
	ld a,(0c100h)		;b0ef   ; Solo en los pasos con columna nueva
	and a			;b0f2
	ret z			;b0f3
	ld a,(0c061h)		;b0f4   ; La fase y la distancia recorrida
	ld hl,(0c063h)		;b0f7
	dec a			;b0fa
	jr z,blanco_de_la_fase_1		;b0fb
	dec a			;b0fd
	jr z,blanco_de_la_fase_2		;b0fe
	dec a			;b100
	jr z,blanco_de_la_fase_3		;b101
	dec a			;b103
	jr z,blanco_de_la_fase_4		;b104
	cp 003h		;b106   ; Y la septima, con cuatro restas ya hechas
	jr z,blanco_de_la_fase_7		;b108
	ret			;b10a
blanco_de_la_fase_1:		; A la distancia 0xFC, por la fila 0x88
	ld de,000fch		;b10b   ; A la distancia 0xFC...
	rst 20h			;b10e
	ret nz			;b10f
	ld e,088h		;b110   ; ...por la fila 0x88
	ld c,002h		;b112
	jr L_B146		;b114
blanco_de_la_fase_2:		; A la 0x190, por la misma fila 0x88
	ld de,00190h		;b116
	rst 20h			;b119
	ret nz			;b11a
	ld e,088h		;b11b
	jr pon_el_blanco		;b11d
blanco_de_la_fase_3:		; A la 0x12A, por la fila 0x30
	ld de,0012ah		;b11f
	rst 20h			;b122
	ret nz			;b123
	ld e,030h		;b124
	jr pon_el_blanco		;b126
blanco_de_la_fase_4:		; Dos distancias, la 0xC0 y la 0x104, las dos por la fila 0x10
	ld de,000c0h		;b128   ; A la distancia 0xC0, por la fila 0x10...
	rst 20h			;b12b
	ld e,010h		;b12c
	ld c,003h		;b12e
	jr z,L_B146		;b130
	ld de,00104h		;b132   ; ...y otra vez a la 0x104
	rst 20h			;b135
	ret nz			;b136
	ld e,010h		;b137
	ld c,004h		;b139
	jr L_B146		;b13b
blanco_de_la_fase_7:		; A la 0x177, por la fila 0x38
	ld de,00177h		;b13d
	rst 20h			;b140
	ret nz			;b141
	ld e,038h		;b142
pon_el_blanco:		; Tipo, fila y columna en 0xC1C1, 0xC1C2 y 0xC1C3
	ld c,001h		;b144
L_B146:
	ld hl,0c1c1h		;b146   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),c			;b149
	inc l			;b14a
	ld (hl),e			;b14b
	inc l			;b14c
	ld (hl),0f0h		;b14d   ; Siempre entra por la columna 0xF0
	ret			;b14f
corre_el_blanco:		; Ocho puntos a la izquierda por cada columna nueva; al salirse, se quita
	ld a,(0c100h)		;b150   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and a			;b153
	ret z			;b154
	ld hl,0c1c3h		;b155
	ld a,(hl)			;b158
	sub 008h		;b159   ; Ocho puntos a la izquierda
	ld (hl),a			;b15b
	ret nc			;b15c
	dec l			;b15d
	dec l			;b15e
	ld (hl),000h		;b15f   ; Fuera de pantalla, el blanco se quita
	ret			;b161
mira_si_la_nave_lo_toca:		; Con la nave a menos de 0x10 en fila y en columna, se acaba el tramo
	ld hl,0c1c2h		;b162   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c204h)		;b165   ; La fila de la nave contra la del blanco
	sub (hl)			;b168
	add a,008h		;b169
	cp 010h		;b16b   ; Margen de 0x10
	ret nc			;b16d
	inc l			;b16e
	ld a,(0c206h)		;b16f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y lo mismo con la columna
	sub (hl)			;b172
	cp 010h		;b173
	ret nc			;b175
	ld a,(0c061h)		;b176   ; Las fases 2, 3 y 6 tienen su limite propio
	sub 002h		;b179
	jr z,limite_de_la_fase_2		;b17b
	dec a			;b17d
	jr z,limite_de_la_fase_3		;b17e
	cp 004h		;b180
	jr z,limite_de_la_fase_6		;b182
	ld hl,0c06ch		;b184   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y en las demas se lleva la cuenta en 0xC06C
	ld a,(0c1c1h)		;b187
	cp (hl)			;b18a   ; Si es del mismo tipo que el ultimo, no cuenta
	ret z			;b18b
	ld (hl),a			;b18c
	xor a			;b18d
	ld (0c1c1h),a		;b18e
	inc hl			;b191
	inc (hl)			;b192   ; Una vez mas, y a la tercera distinta...
	ld a,(hl)			;b193
	cp 003h		;b194
	ret nz			;b196
	ld (hl),000h		;b197
	ld hl,001c0h		;b199   ; ...el limite es el 0x1C0
	jr cierra_el_tramo		;b19c
limite_de_la_fase_6:		; El scroll se topa en 0x1A0
	ld hl,001a0h		;b19e
	jr cierra_el_tramo		;b1a1
limite_de_la_fase_2:		; En 0x1CF
	ld hl,001cfh		;b1a3
	jr cierra_el_tramo		;b1a6
limite_de_la_fase_3:		; En 0x19F
	ld hl,0019fh		;b1a8
cierra_el_tramo:		; Para el scroll en su limite, borra el renglon del guion, revienta todo y suena el 0xCD
	ld (0c105h),hl		;b1ab   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC105: hasta donde llega el scroll
	ld a,040h		;b1ae   ; 0x40 cuadros parada
	ld (0c1c5h),a		;b1b0
	ld a,001h		;b1b3   ; 0xC1C0 a uno: la pantalla se para, y de ahi cuelga la fase de bonus
	ld (0c1c0h),a		;b1b5
	ld hl,00000h		;b1b8   ; El renglon del guion, a cero
	ld (0c127h),hl		;b1bb
	xor a			;b1be
	ld (0c1c1h),a		;b1bf
	call revienta_todo		;b1c2   ; Y todo lo que hay en pantalla, reventado
	ld a,0cdh		;b1c5   ; El sonido 0xCD
	jp mira_si_hay_sonido		;b1c7
corre_los_cuatro_de_e880:		; Las cuatro fichas de ocho bytes de 0xC880, una por una
	ld ix,0c880h		;b1ca
	ld b,004h		;b1ce   ; Cuatro fichas
L_B1D0:
	push bc			;b1d0
	ld a,(ix+000h)		;b1d1
	and a			;b1d4
	call nz,paso_de_uno_de_e880		;b1d5
	pop bc			;b1d8
	ld de,00008h		;b1d9   ; Ocho bytes por ficha
	add ix,de		;b1dc
	djnz L_B1D0		;b1de
	ret			;b1e0
paso_de_uno_de_e880:		; Se corre con el scroll y, al salirse, se apaga; si no, le toca su paso
	ld a,(0c100h)		;b1e1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo en los pasos con columna nueva
	and a			;b1e4
	jr z,L_B1F6		;b1e5
	ld a,(ix+003h)		;b1e7
	sub 008h		;b1ea   ; Ocho puntos a la izquierda
	ld (ix+003h),a		;b1ec
	jr nc,L_B1F6		;b1ef
	ld (ix+000h),000h		;b1f1   ; Fuera de pantalla, la ficha se apaga
	ret			;b1f5
L_B1F6:
	ld a,(ix+001h)		;b1f6   ; El byte 1: por que paso va
	dec a			;b1f9
	jr z,paso_1_de_e880		;b1fa
	dec a			;b1fc
	jr z,paso_2_de_e880		;b1fd
	dec a			;b1ff
	jr z,paso_3_de_e880		;b200
	dec (ix+004h)		;b202   ; El byte 4: los cuadros que faltan
	ret nz			;b205
	bit 0,(ix+000h)		;b206   ; El bit 0 del tipo: unos se corren y otros no
	jr z,L_B214		;b20a
	ld a,(ix+002h)		;b20c
	sub 008h		;b20f
	ld (ix+002h),a		;b211
L_B214:
	ld (ix+004h),005h		;b214   ; Cinco cuadros hasta el siguiente
	inc (ix+005h)		;b218   ; El byte 5: tres pasos y cambia
	ld a,(ix+005h)		;b21b
	cp 003h		;b21e
	ret c			;b220
	inc (ix+001h)		;b221
	ret			;b224
paso_1_de_e880:		; Cada cinco cuadros da un paso de ocho puntos, arriba o abajo segun el bit 0 del tipo, y al agotar el byte 7 se para 0x18 cuadros
	dec (ix+004h)		;b225   ; El byte 4: los cuadros hasta el paso siguiente
	ret nz			;b228
	ld (ix+004h),005h		;b229   ; Cinco cuadros por paso
	dec (ix+007h)		;b22d   ; El byte 7: los pasos que le quedan
	jr nz,un_paso_de_ocho		;b230
	inc (ix+001h)		;b232
	ld (ix+004h),018h		;b235   ; 0x18 cuadros parado, y el byte 5 a 0x30
	ld (ix+005h),030h		;b239
	ret			;b23d
un_paso_de_ocho:		; El bit 0 del tipo dice si sube o si baja
	bit 0,(ix+000h)		;b23e   ; El bit 0 del tipo
	jr z,L_B24D		;b242
	ld a,(ix+002h)		;b244   ; Ocho puntos hacia arriba...
	sub 008h		;b247
	ld (ix+002h),a		;b249
	ret			;b24c
L_B24D:
	ld a,(ix+002h)		;b24d   ; ...u ocho hacia abajo
	add a,008h		;b250
	ld (ix+002h),a		;b252
	ret			;b255
paso_2_de_e880:		; El byte 6 a cero y 0x20 cuadros de espera
	ld (ix+006h),000h		;b256   ; El byte 6 a cero: la torreta se mete
	dec (ix+004h)		;b25a   ; 0x20 cuadros dentro
	ret nz			;b25d
	inc (ix+001h)		;b25e
	ld (ix+004h),020h		;b261
	ret			;b265
paso_3_de_e880:		; El byte 6 a uno, y al agotarse la espera suelta el abanico y vuelve al paso 2
	ld (ix+006h),001h		;b266   ; El byte 6 a uno: la torreta asoma
	dec (ix+004h)		;b26a
	ret nz			;b26d
	call suelta_el_abanico		;b26e   ; Y suelta el abanico
	dec (ix+001h)		;b271   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c111h)		;b274   ; La dificultad partida por dos, restada de 0x18: lo que tarda en volver a disparar
	sra a		;b277
	ld c,a			;b279
	ld a,018h		;b27a
	sub c			;b27c
	ld (ix+004h),a		;b27d
	ret			;b280

; ----------------------------------------------------------------------
; EL ABANICO DE TRES DISPAROS
; Este bicho no dispara uno: dispara tres, abiertos en abanico alrededor
; de la nave. Se mide el angulo hasta ella -0xEC18-, se queda con su
; nibble alto, que son dieciseis direcciones en redondo, y se sueltan tres
; disparos con ese numero, con el de al lado y con el de antes. Las dos
; velocidades de cada direccion estan hechas de antemano en la tabla de
; 0xB2EF: cuatro bytes por direccion, dos palabras.
; ----------------------------------------------------------------------
suelta_el_abanico:		; Mide el angulo hasta la nave y suelta tres disparos: el de ese angulo, el de al lado y el de antes
	ld a,(ix+002h)		;b281   ; Su fila y su columna, mas 0x10: del centro del bicho
	add a,010h		;b284
	ld e,a			;b286
	ld a,(ix+003h)		;b287
	add a,010h		;b28a
	ld d,a			;b28c
	call mide_la_distancia_a_la_nave		;b28d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | De ahi sale el angulo hasta la nave, en 0xCC18
	ld c,000h		;b290   ; El de en medio...
	call mete_un_disparo		;b292
	ld c,001h		;b295   ; ...el de al lado...
	call mete_un_disparo		;b297
	ld c,0ffh		;b29a   ; ...y el de antes
mete_un_disparo:		; Busca ranura libre en las diez de 0xC500 y la rellena con la posicion y con la velocidad que le toca a esa direccion
	ld a,(0cc18h)		;b29c   ; El nibble alto del angulo: dieciseis direcciones
	rra			;b29f
	rra			;b2a0
	rra			;b2a1
	rra			;b2a2
	add a,c			;b2a3   ; Mas el desvio del abanico
	and 00fh		;b2a4
	ld (0cc00h),a		;b2a6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,0c500h		;b2a9   ; Las diez ranuras de 0xC500, de 0x20 en 0x20
	ld de,00020h		;b2ac
	ld b,00ah		;b2af
	xor a			;b2b1
L_B2B2:
	cp (hl)			;b2b2   ; La primera con el primer byte a cero
	jr z,L_B2B9		;b2b3
	add hl,de			;b2b5
	djnz L_B2B2		;b2b6
	ret			;b2b8
L_B2B9:
	ld (hl),001h		;b2b9   ; Ocupada
	inc l			;b2bb
	inc l			;b2bc
	inc l			;b2bd
	inc l			;b2be
	ld a,(ix+002h)		;b2bf   ; La fila del bicho mas 0x10
	add a,010h		;b2c2
	ld (hl),a			;b2c4
	inc l			;b2c5
	inc l			;b2c6
	ld a,(ix+003h)		;b2c7   ; Y su columna
	add a,010h		;b2ca
	ld (hl),a			;b2cc
	ld de,0b2efh		;b2cd   ; La tabla de 0xB2EF: cuatro bytes por direccion
	ld a,(0cc00h)		;b2d0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,a			;b2d3
	add a,a			;b2d4
	call suma_a_a_de		;b2d5
	inc l			;b2d8
	ex de,hl			;b2d9
	ld bc,00004h		;b2da
	ldir		;b2dd   ; Las dos velocidades, de un tiron
	ex de,hl			;b2df
	ld (hl),000h		;b2e0
	inc l			;b2e2
	ld (hl),088h		;b2e3   ; El dibujo 0x88 en color 9
	inc l			;b2e5
	ld (hl),009h		;b2e6
	ld de,0000eh		;b2e8
	add hl,de			;b2eb
	ld (hl),001h		;b2ec   ; Y el byte 0x12 a uno
	ret			;b2ee

; ----------------------------------------------------------------------
; DATOS tabla_B26A: Sesenta y cuatro bytes que lee 0xB2CD con `ld de,0xB2EF`,
;   en palabras.
;   0xb2ef..0xb32f  (64 bytes)
DATA_tabla_B26A:
	defw 00000h,00280h	; b2ef
	defw 000f5h,0024fh	; b2f3
	defw 001c5h,001c5h	; b2f7
	defw 0024fh,000f5h	; b2fb
	defw 00280h,00000h	; b2ff
	defw 0024fh,0ff0bh	; b303
	defw 001c5h,0fe3bh	; b307
	defw 000f5h,0fdb1h	; b30b
	defw 00000h,0fd80h	; b30f
	defw 0ff0bh,0fdb1h	; b313
	defw 0fe3bh,0fe3bh	; b317
	defw 0fdb1h,0ff0bh	; b31b
	defw 0fd80h,00000h	; b31f
	defw 0fdb1h,000f5h	; b323
	defw 0fe3bh,001c5h	; b327
	defw 0ff0bh,0024fh	; b32b

; ======================================================================
; CODIGO 0xb32f..0xb3ed  (190 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA FASE 5 TIENE SU PROPIO MOTOR DE FONDO
; Las otras once fases mueven los objetos de fondo con el motor de
; p01:0x6086; la quinta no: p00:0x6062 la desvia aqui. Son las mismas ocho
; fichas de ocho bytes de 0xE700, pero con dos reglas propias: los tipos
; del 1 al 4 sueltan objetos del tipo 0x1C cuando la nave les entra en
; rango, y los del 5 al 8 montan las torretas deslizantes de 0xE880.
; ----------------------------------------------------------------------
corre_el_fondo_de_la_fase_5:		; Las ocho fichas de ocho bytes de 0xC700, una por una
	ld ix,0c700h		;b32f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,008h		;b333   ; Ocho fichas
L_B335:
	push bc			;b335
	call paso_del_fondo_de_la_fase_5		;b336
	pop bc			;b339
	ld de,00008h		;b33a   ; Ocho bytes por ficha
	add ix,de		;b33d
	djnz L_B335		;b33f
	ret			;b341
paso_del_fondo_de_la_fase_5:		; Le da su paso y luego lo corre con el scroll
	ld a,(ix+000h)		;b342   ; La ficha vacia no se toca
	and a			;b345
	ret z			;b346
	call reparte_por_el_tipo_del_fondo		;b347
	ld a,(0c100h)		;b34a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo en los pasos con columna nueva
	and a			;b34d
	ret z			;b34e
	ld a,(ix+003h)		;b34f   ; Ocho puntos a la izquierda
	sub 008h		;b352
	jr nc,L_B35B		;b354
	ld (ix+000h),000h		;b356   ; Fuera de pantalla, la ficha se apaga
	ret			;b35a
L_B35B:
	ld (ix+003h),a		;b35b
	ret			;b35e
reparte_por_el_tipo_del_fondo:		; Del 1 al 4 sueltan bichos; del 5 al 8 montan torretas
	ld a,(ix+000h)		;b35f
	cp 005h		;b362   ; Del tipo 5 en adelante, por otro lado
	jp nc,monta_una_torreta		;b364
	ld a,(ix+001h)		;b367   ; El byte 1: por que paso va
	dec a			;b36a
	jr z,espera_a_la_nave		;b36b
	dec a			;b36d
	jr z,suelta_mientras_este_en_rango		;b36e
	dec (ix+004h)		;b370   ; El byte 4: los cuadros que faltan
	ret nz			;b373
	ld (ix+004h),008h		;b374   ; Ocho cuadros por paso
	inc (ix+006h)		;b378
	inc (ix+007h)		;b37b   ; El byte 7: cuatro pasos y al siguiente
	ld a,(ix+007h)		;b37e
	cp 004h		;b381
	ret c			;b383
pasa_de_paso_el_fondo:		; Un paso mas
	inc (ix+001h)		;b384
	ret			;b387
espera_a_la_nave:		; En cuanto la nave entra en rango, un paso mas y a soltar
	call la_nave_esta_en_rango		;b388
	ret c			;b38b
	inc (ix+006h)		;b38c
	ld (ix+004h),008h		;b38f
	jr pasa_de_paso_el_fondo		;b393
suelta_mientras_este_en_rango:		; Cada ocho cuadros suelta un tipo 0x1C, y en cuanto la nave se sale, se vuelve al paso de antes
	call la_nave_esta_en_rango		;b395
	jr c,la_nave_se_salio		;b398
	dec (ix+004h)		;b39a
	ret nz			;b39d
	ld (ix+004h),008h		;b39e   ; Ocho cuadros entre uno y otro
	push ix		;b3a2
	call suelta_un_tipo_1C		;b3a4
	pop ix		;b3a7
	ret			;b3a9
la_nave_se_salio:		; Se vuelve un paso atras
	dec (ix+006h)		;b3aa
	dec (ix+001h)		;b3ad
	ret			;b3b0
la_nave_esta_en_rango:		; Compara la columna de la nave con la suya, con un margen distinto segun el tipo
	ld d,(ix+003h)		;b3b1   ; Su columna
	ld a,(0c206h)		;b3b4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC206: la columna de la nave
	ld h,a			;b3b7
	ld a,(ix+000h)		;b3b8   ; Los tipos 1 y 3 miden por un lado...
	dec a			;b3bb
	jr z,L_B3CB		;b3bc
	dec a			;b3be
	jr z,L_B3C4		;b3bf
	dec a			;b3c1
	jr z,L_B3CB		;b3c2
L_B3C4:
	ld a,d			;b3c4   ; ...y el 2 por el otro: 0x30 por delante
	add a,030h		;b3c5
	ret c			;b3c7
	sub h			;b3c8
	ccf			;b3c9
	ret			;b3ca
L_B3CB:
	ld a,d			;b3cb   ; 0x20 por detras
	sub 020h		;b3cc
	ret c			;b3ce
	sub h			;b3cf
	ret			;b3d0
suelta_un_tipo_1C:		; La posicion sale de la suya mas el desvio que le toca a su tipo
	ld a,(ix+000h)		;b3d1
	add a,a			;b3d4
	ld hl,0b3ebh		;b3d5   ; La tabla de 0xB3EB: dos bytes por tipo
	call suma_a_a_hl		;b3d8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+002h)		;b3db   ; Su fila mas el desvio...
	add a,(hl)			;b3de
	ld e,a			;b3df
	inc hl			;b3e0
	ld a,(ix+003h)		;b3e1   ; ...y su columna
	add a,(hl)			;b3e4
	ld d,a			;b3e5
	ld c,000h		;b3e6
	ld a,01ch		;b3e8   ; El tipo 0x1C
	jp saca_un_objeto		;b3ea

; ----------------------------------------------------------------------
; DATOS tabla_B366_B3ED: parte (0xB368-0xB370 del cartucho) de tabla_B366:
;   Diez bytes que lee 0xB3D5 con la base 0xB366 del cartucho.
;   0xb3ed..0xb3f5  (8 bytes)
DATA_tabla_B366_B3ED:
	defb 010h,0f0h,010h,028h,010h,0f0h,010h,028h	; b3ed  ...(...(

; ======================================================================
; CODIGO 0xb3f5..0xb44c  (87 bytes)
; ======================================================================


monta_una_torreta:		; Los tipos del 5 al 8 buscan ficha libre en 0xC880 y montan alli una torreta deslizante
	ld a,(ix+000h)		;b3f5
	cp 009h		;b3f8   ; Del tipo 9 en adelante, nada
	ret nc			;b3fa
	ld a,(ix+004h)		;b3fb   ; El byte 4: los cuadros que faltan
	and a			;b3fe
	ret z			;b3ff
	dec (ix+004h)		;b400
	ret nz			;b403
	ld hl,0c880h		;b404   ; DISCO: al gancho en vez de `ld hl,0e880h` | Las cuatro fichas de 0xC880, de ocho en ocho bytes
	ld b,004h		;b407
	ld de,00008h		;b409
	xor a			;b40c
L_B40D:
	cp (hl)			;b40d   ; La primera con el primer byte a cero
	jr z,L_B417		;b40e
	add hl,de			;b410
	djnz L_B40D		;b411
	inc (ix+004h)		;b413   ; Sin ficha libre, se vuelve a intentar al cuadro siguiente
	ret			;b416
L_B417:
	bit 0,(ix+000h)		;b417   ; El bit 0 del tipo: la torreta sube o baja
	ld a,001h		;b41b
	jr nz,L_B420		;b41d
	inc a			;b41f
L_B420:
	ld (hl),a			;b420
	inc l			;b421
	ld (hl),000h		;b422
	inc l			;b424
	ld a,(ix+000h)		;b425   ; La tabla de 0xB44C: dos bytes por tipo
	sub 005h		;b428
	ld de,0b44ch		;b42a
	add a,a			;b42d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_a_de		;b42e
	ld a,(de)			;b431
	inc de			;b432
	add a,(ix+002h)		;b433   ; Su fila mas el desvio...
	ld (hl),a			;b436
	inc l			;b437
	ld a,(de)			;b438   ; ...y su columna
	add a,(ix+003h)		;b439
	ld (hl),a			;b43c
	inc l			;b43d
	ld (hl),005h		;b43e   ; Cinco cuadros para el primer paso
	inc l			;b440
	ld (hl),000h		;b441
	inc l			;b443
	ld (hl),000h		;b444
	inc l			;b446
	ld a,(ix+007h)		;b447
	ld (hl),a			;b44a
	ret			;b44b

; ----------------------------------------------------------------------
; DATOS tabla_B3C7: Once bytes que lee 0xB42A con `ld de,0xB44C`.
;   0xb44c..0xb457  (11 bytes)
DATA_tabla_B3C7:
	defb 000h,008h,018h,008h,0f8h,000h,008h,000h,0afh,018h,002h	; b44c  ...........

; ======================================================================
; CODIGO 0xb457..0xb5bc  (357 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EN LA FASE 5 EL FONDO SE PINTA CON CARACTERES, NO CON SPRITES
; Los objetos del fondo de la quinta fase no llevan ficha de sprite: son
; rectangulos de caracteres escritos en el mapa. Por eso hay dos rutinas
; gemelas que se llaman con un cuadro de por medio: primero se borran
; -0xEC00 a cero, que manda a borra_un_rectangulo- y despues, ya movidos,
; se vuelven a pintar -0xEC00 a 0xFF, que manda a copia_un_rectangulo-.
; La torreta ademas se pinta a medias mientras asoma: se le dibujan solo
; tantas filas como lleve fuera.
; ----------------------------------------------------------------------
pinta_el_fondo_de_la_fase_5:		; Las ocho fichas de 0xC700, pintadas como rectangulos de caracteres
	ld a,0ffh		;b457   ; 0xCC00 a 0xFF: se pinta
	ld ix,0c700h		;b459   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,008h		;b45d   ; Ocho fichas
	ld (0cc00h),a		;b45f
L_B462:
	push bc			;b462
	call pinta_una_del_fondo		;b463
	pop bc			;b466
	ld de,00008h		;b467   ; Ocho bytes por ficha
	add ix,de		;b46a
	djnz L_B462		;b46c
	ret			;b46e
pinta_una_del_fondo:		; Del tipo 1 al 4, un cuadro de cinco por cinco; del 5 en adelante, lo que diga su tabla
	ld a,(ix+000h)		;b46f   ; La ficha vacia no se pinta
	and a			;b472
	ret z			;b473
	cp 005h		;b474   ; Del tipo 5 en adelante, por otro lado
	jp nc,pinta_una_de_las_grandes		;b476   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(ix+006h)		;b479   ; El byte 6 elige el dibujo en la tabla de 0xB5BC
	ld hl,0b5bch		;b47c
	call dame_palabra		;b47f
cinco_por_cinco:		; Los tipos del 1 al 4 miden cinco casillas por cinco
	ld bc,00505h		;b482
pinta_o_borra:		; Con 0xCC00 a cero se borra, y si no se copia
	ld l,(ix+002h)		;b485   ; Su fila y su columna
	ld h,(ix+003h)		;b488
	ld a,(0cc00h)		;b48b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC00 dice si toca pintar o borrar
	and a			;b48e
	jp z,borra_un_rectangulo		;b48f
	jp copia_un_rectangulo		;b492
borra_el_fondo_de_la_fase_5:		; 0xCC00 a cero y a recorrer las mismas ocho fichas
	xor a			;b495
	ld (0cc00h),a		;b496
	jr cinco_por_cinco		;b499
pinta_una_de_las_grandes:		; Los tipos del 5 al 8 traen su medida delante de los caracteres
	ld a,(0cc00h)		;b49b   ; Estos no se borran, solo se pintan
	and a			;b49e
	ret z			;b49f
	ld a,(ix+000h)		;b4a0
	sub 005h		;b4a3
	ld hl,0b7ceh		;b4a5   ; La tabla de 0xB7CE: un puntero por tipo
	call dame_palabra		;b4a8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;b4ab
	ld c,(hl)			;b4ac   ; Los dos primeros bytes son el ancho y el alto
	inc hl			;b4ad
	ld b,(hl)			;b4ae
	inc hl			;b4af
	ex de,hl			;b4b0
	jr pinta_o_borra		;b4b1
borra_las_torretas:		; 0xCC00 a cero
	xor a			;b4b3
	jr L_B4BE		;b4b4
pinta_las_torretas:		; Solo en la fase 5, y con 0xCC00 a 0xFF
	ld a,(0c061h)		;b4b6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo la fase 5 lleva torretas
	cp 005h		;b4b9
	ret nz			;b4bb
	ld a,0ffh		;b4bc
L_B4BE:
	ld (0cc00h),a		;b4be
	ld ix,0c880h		;b4c1
	ld b,004h		;b4c5   ; Cuatro fichas
L_B4C7:
	push bc			;b4c7
	ld a,(ix+000h)		;b4c8
	and a			;b4cb
	call nz,pinta_una_torreta		;b4cc
	pop bc			;b4cf
	ld de,00008h		;b4d0   ; Ocho bytes por ficha
	add ix,de		;b4d3
	djnz L_B4C7		;b4d5
	ret			;b4d7
pinta_una_torreta:		; Ya fuera del todo, cuatro por cuatro; asomando, solo las filas que lleve
	ld a,(ix+001h)		;b4d8   ; El byte 1: si ya ha acabado de asomar
	and a			;b4db
	jr z,la_torreta_asoma		;b4dc
	ld a,(ix+006h)		;b4de   ; El byte 6 elige entre los dos dibujos
	ld de,0b7aeh		;b4e1
	and a			;b4e4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr z,L_B4EA		;b4e5
	ld de,0b7beh		;b4e7
L_B4EA:
	ld bc,00404h		;b4ea   ; Cuatro casillas por cuatro
pinta_o_borra_la_torreta:		; Igual que el fondo: 0xCC00 manda
	ld l,(ix+002h)		;b4ed   ; Su fila y su columna
	ld h,(ix+003h)		;b4f0
	ld a,(0cc00h)		;b4f3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC00 dice si toca pintar o borrar
	and a			;b4f6
	jp z,borra_un_rectangulo		;b4f7
	jp copia_un_rectangulo		;b4fa
la_torreta_asoma:		; Se dibuja solo lo que lleva fuera: el byte 5 dice cuantas filas
	ld a,(ix+000h)		;b4fd
	dec a			;b500
	jr nz,L_B50E		;b501
	ld de,0b7aeh		;b503
	ld b,004h		;b506
	ld c,(ix+005h)		;b508   ; El byte 5: las filas que lleva fuera
	inc c			;b50b
	jr pinta_o_borra_la_torreta		;b50c
L_B50E:
	ld de,0b7aeh		;b50e   ; La tabla de 0xB7AE, leida por el final
	ld a,(ix+005h)		;b511
	ld c,a			;b514
	sub 003h		;b515   ; Tres menos las filas que lleva fuera, por cuatro
	neg		;b517
	add a,a			;b519
	add a,a			;b51a
	call suma_a_a_de		;b51b
	ld b,004h		;b51e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc c			;b520
	jr pinta_o_borra_la_torreta		;b521
adelanta_el_guion_del_fondo:		; Se salta de golpe los renglones que ya quedan detras de la distancia recorrida
	call monta_esta_pieza_de_fondo		;b523
	jr z,adelanta_el_guion_del_fondo		;b526
	ret c			;b528
	ld hl,0c109h		;b529   ; 0xC109: por que renglon va el guion del fondo
	inc (hl)			;b52c
	jr adelanta_el_guion_del_fondo		;b52d
L_B52F:
	ld a,(0c100h)		;b52f   ; Solo en los pasos con columna nueva
	and a			;b532
	ret z			;b533
	ld a,0f8h		;b534   ; 0xCC04 a 0xF8: entran por la derecha
	ld (0cc04h),a		;b536
monta_las_que_toquen:		; Una detras de otra mientras coincidan
	call monta_esta_pieza_de_fondo		;b539
	jr z,monta_las_que_toquen		;b53c
	ret			;b53e
monta_esta_pieza_de_fondo:		; Cuatro bytes por renglon: la distancia, la fila y el tipo; al coincidir, se ocupa una ficha de 0xC700
	ld a,(0c109h)		;b53f   ; La tabla de 0xB844: cuatro bytes por renglon
	add a,a			;b542
	add a,a			;b543
	ld hl,0b844h		;b544
	call suma_a_a_hl		;b547
	ld e,(hl)			;b54a
	inc hl			;b54b
	ld d,(hl)			;b54c
	inc hl			;b54d
	ld c,(hl)			;b54e
	inc hl			;b54f
	ld b,(hl)			;b550
	ld hl,(0c063h)		;b551   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | DCOMPR contra la distancia recorrida
	rst 20h			;b554
	ret nz			;b555
	ld hl,0c109h		;b556
	inc (hl)			;b559   ; Un renglon menos
	ld hl,0c700h		;b55a   ; Las ocho fichas de 0xC700
	ld e,008h		;b55d
	xor a			;b55f
L_B560:
	ld a,(hl)			;b560   ; La primera con el primer byte a cero
	and a			;b561
	jr z,L_B56D		;b562
	ld a,008h		;b564
	add a,l			;b566
	ld l,a			;b567
	dec e			;b568
	jr nz,L_B560		;b569
	xor a			;b56b   ; Sin ficha libre no se monta
	ret			;b56c
L_B56D:
	ld a,b			;b56d   ; El tipo, en el primer byte
	inc a			;b56e
	and 00fh		;b56f
	ld (hl),a			;b571
	cp 005h		;b572   ; Del tipo 5 en adelante, otra ficha
	jr nc,monta_una_grande		;b574
	ld a,(0cc04h)		;b576   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las pequenas solo entran por la derecha
	cp 0f8h		;b579
	jr z,monta_una_pequena		;b57b
	ld (hl),000h		;b57d
	ret			;b57f
monta_una_pequena:		; Fila de la tabla, columna 0xC0, y el sonido 0x0C
	inc l			;b580
	ld (hl),000h		;b581
	inc l			;b583
	ld (hl),c			;b584
	inc l			;b585
	ld (hl),0c0h		;b586   ; La columna 0xC0
	inc l			;b588
	ld (hl),008h		;b589
	inc l			;b58b
	ld (hl),00fh		;b58c
	inc l			;b58e
	ld a,b			;b58f   ; El byte 6 sale del tipo por seis
	add a,a			;b590
	ld e,a			;b591
	add a,a			;b592
	add a,e			;b593
	ld (hl),a			;b594
	inc l			;b595
	ld (hl),000h		;b596
	ld a,00ch		;b598   ; El sonido 0x0C
	call mira_si_hay_sonido		;b59a
	xor a			;b59d
	ret			;b59e
monta_una_grande:		; Fila de la tabla y columna 0xCC04, con el nibble alto del tipo en el byte 7
	inc l			;b59f   ; El byte 1 a cero
	ld (hl),000h		;b5a0
	inc l			;b5a2
	ld (hl),c			;b5a3   ; La fila que traia el renglon
	inc l			;b5a4
	ld a,(0cc04h)		;b5a5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La columna en la que entran todas
	ld (hl),a			;b5a8
	inc l			;b5a9
	ld (hl),030h		;b5aa   ; 0x30 cuadros y el byte 5 a 0x0C
	inc l			;b5ac
	ld (hl),00ch		;b5ad
	inc l			;b5af
	ld (hl),a			;b5b0
	inc l			;b5b1
	ld a,b			;b5b2   ; El nibble alto: la variante
	rra			;b5b3
	rra			;b5b4
	rra			;b5b5
	rra			;b5b6
	and 00fh		;b5b7
	ld (hl),a			;b5b9
	xor a			;b5ba
	ret			;b5bb

; ----------------------------------------------------------------------
; DATOS tabla_B537: Palabras que lee 0xB3F7 del cartucho con `ld hl,0xB537 del
;   cartucho` (0xB5EC, 0xB605, 0xB61E, ...) y, detras, lo que apuntan. (con
;   sus punteros recolocados)
;   0xb5bc..0xb7ae  (498 bytes)
DATA_tabla_B537:
	defb 0ech,0b5h,005h,0b6h,01eh,0b6h,037h,0b6h,050h,0b6h,069h,0b6h,082h,0b6h,082h,0b6h	; b5bc  ......7.P.i.....
	defb 082h,0b6h,082h,0b6h,082h,0b6h,082h,0b6h,082h,0b6h,09bh,0b6h,0b4h,0b6h,0cdh,0b6h	; b5cc  ................
	defb 0e6h,0b6h,0ffh,0b6h,018h,0b7h,031h,0b7h,04ah,0b7h,063h,0b7h,07ch,0b7h,095h,0b7h	; b5dc  ......1.J.c.|...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5ec  ................
	defb 000h,000h,000h,000h,0a1h,044h,0a8h,0a9h,000h,000h,000h,000h,000h,000h,000h,000h	; b5fc  .....D..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0a1h,044h,0a8h,0a9h,000h,045h,0aeh,049h	; b60c  .........D...E.I
	defb 04ah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a1h,044h,0a8h,0a9h	; b61c  J............D..
	defb 000h,045h,0aeh,049h,04ah,000h,0a2h,0a3h,0abh,04bh,0afh,000h,000h,000h,000h,000h	; b62c  .E.IJ....K......
	defb 0a1h,044h,0a8h,0a9h,000h,045h,0aeh,049h,04ah,000h,0a2h,0a3h,0abh,04bh,0afh,0a5h	; b63c  .D...E.IJ....K..
	defb 047h,0ach,0aah,04ch,0a1h,044h,0a8h,0a9h,000h,045h,0aeh,049h,04ah,000h,0a2h,0a3h	; b64c  G..L.D...E.IJ...
	defb 0abh,04bh,0afh,0a5h,047h,0ach,0aah,04ch,0a6h,0a7h,048h,0adh,04dh,0a1h,044h,0a8h	; b65c  .K..G..L..H.M.D.
	defb 0a9h,000h,045h,0aeh,049h,04ah,000h,046h,0a4h,0abh,04bh,0afh,0a5h,047h,0ach,0aah	; b66c  ..E.IJ.F..K..G..
	defb 04ch,0a6h,0a7h,048h,0adh,04dh,0c1h,024h,0c8h,0c9h,000h,000h,000h,000h,000h,000h	; b67c  L..H.M.$........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,025h	; b68c  ...............%
	defb 0ceh,029h,02ah,000h,0c1h,024h,0c8h,0c9h,000h,000h,000h,000h,000h,000h,000h,000h	; b69c  .)*..$..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c2h,0c3h,0cbh,02bh,0cfh,025h,0ceh,029h	; b6ac  ...........+.%.)
	defb 02ah,000h,0c1h,024h,0c8h,0c9h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6bc  *..$............
	defb 000h,0c5h,027h,0cch,0cah,02ch,0c2h,0c3h,0cbh,02bh,0cfh,025h,0ceh,029h,02ah,000h	; b6cc  ..'..,...+.%.)*.
	defb 0c1h,024h,0c8h,0c9h,000h,000h,000h,000h,000h,000h,0c6h,0c7h,028h,0cdh,02dh,0c5h	; b6dc  .$..........(.-.
	defb 027h,0cch,0cah,02ch,0c2h,0c3h,0cbh,02bh,0cfh,025h,0ceh,029h,02ah,000h,0c1h,024h	; b6ec  '..,...+.%.)*..$
	defb 0c8h,0c9h,000h,0c6h,0c7h,028h,0cdh,02dh,0c5h,027h,0cch,0cah,02ch,026h,0c4h,0cbh	; b6fc  .....(.-.'..,&..
	defb 02bh,0cfh,025h,0ceh,029h,02ah,000h,0c1h,024h,0c8h,0c9h,000h,000h,0dah,0d9h,069h	; b70c  +.%.)*..$......i
	defb 0d2h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b71c  ................
	defb 000h,000h,000h,000h,000h,000h,06fh,06eh,0dfh,06ah,000h,0dah,0d9h,069h,0d2h,000h	; b72c  ......on.j...i..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0e0h,070h	; b73c  ...............p
	defb 0dch,0d4h,0d3h,000h,06fh,06eh,0dfh,06ah,000h,0dah,0d9h,069h,0d2h,000h,000h,000h	; b74c  ....on.j...i....
	defb 000h,000h,000h,000h,000h,000h,000h,071h,0dbh,0ddh,06ch,0d6h,0e0h,070h,0dch,0d4h	; b75c  .......q..l..p..
	defb 0d3h,000h,06fh,06eh,0dfh,06ah,000h,0dah,0d9h,069h,0d2h,000h,000h,000h,000h,000h	; b76c  ..on.j...i......
	defb 072h,0deh,06dh,0d8h,0d7h,071h,0dbh,0ddh,06ch,0d6h,0e0h,070h,0dch,0d4h,0d3h,000h	; b77c  r.m..q..l..p....
	defb 06fh,06eh,0dfh,06ah,000h,0dah,0d9h,069h,0d2h,072h,0deh,06dh,0d8h,0d7h,071h,0dbh	; b78c  on.j...i.r.m..q.
	defb 0ddh,06ch,0d6h,0e0h,070h,0dch,0d5h,06bh,000h,06fh,06eh,0dfh,06ah,000h,0dah,0d9h	; b79c  .l..p..k.on.j...
	defb 069h,0d2h	; b7ac

; ----------------------------------------------------------------------
; DATOS tabla_B729: Dieciseis bytes que leen 0xB4E1, 0xB47E del cartucho y
;   0xB50E.
;   0xb7ae..0xb7be  (16 bytes)
DATA_tabla_B729:
	defb 0b2h,04eh,052h,0b5h,0b3h,04fh,053h,0b6h,0b4h,050h,054h,0b7h,000h,051h,055h,000h	; b7ae  .NR..OS..PT..QU.

; ----------------------------------------------------------------------
; DATOS tabla_B739: Dieciseis bytes que lee 0xB462 del cartucho.
;   0xb7be..0xb7ce  (16 bytes)
DATA_tabla_B739:
	defb 0b2h,04eh,052h,0b5h,0b3h,04fh,053h,0b6h,0b4h,056h,057h,0b7h,000h,058h,059h,000h	; b7be  .NR..OS..VW..XY.

; ----------------------------------------------------------------------
; DATOS tabla_B749: Ciento dieciocho bytes que lee 0xB4A5. (con sus punteros
;   recolocados)
;   0xb7ce..0xb844  (118 bytes)
DATA_tabla_B749:
	defb 0deh,0b7h,0f8h,0b7h,012h,0b8h,018h,0b8h,01eh,0b8h,01eh,0b8h,038h,0b8h,03eh,0b8h	; b7ce  ............8.>.
	defb 004h,006h,05ah,000h,000h,000h,000h,05fh,05bh,05ch,05dh,062h,061h,060h,05eh,005h	; b7de  ..Z...._[\]ba`^.
	defb 002h,007h,00ah,063h,000h,006h,004h,009h,00bh,000h,004h,006h,000h,03ch,03ah,03fh	; b7ee  ...c.........<:?
	defb 041h,000h,068h,03bh,038h,03dh,040h,011h,065h,066h,067h,010h,00fh,00eh,064h,000h	; b7fe  A.h.8=@.efg...d.
	defb 000h,000h,000h,00dh,001h,004h,05ch,05dh,062h,061h,001h,004h,066h,067h,010h,00fh	; b80e  ......\]ba..fg..
	defb 004h,006h,0bch,000h,000h,000h,000h,000h,005h,002h,007h,00ah,007h,0bfh,006h,004h	; b81e  ................
	defb 009h,00bh,009h,008h,000h,000h,000h,000h,000h,000h,001h,004h,064h,065h,066h,067h	; b82e  ............defg
	defb 001h,004h,012h,013h,014h,015h	; b83e

; ----------------------------------------------------------------------
; DATOS tabla_B7BF: Ciento treinta y cuatro bytes que lee 0xB4BF del cartucho.
;   0xb844..0xb8ca  (134 bytes)
DATA_tabla_B7BF:
	defb 08dh,000h,078h,000h,096h,000h,008h,002h,099h,000h,058h,002h,0a2h,000h,078h,000h	; b844  ..x.......X...x.
	defb 0a6h,000h,008h,002h,0ach,000h,058h,002h,0b6h,000h,078h,000h,0beh,000h,008h,002h	; b854  ......X...x.....
	defb 0c2h,000h,040h,000h,0c5h,000h,078h,003h,0c9h,000h,008h,003h,0d2h,000h,058h,002h	; b864  ..@...x.......X.
	defb 0deh,000h,078h,000h,0e1h,000h,008h,002h,0e6h,000h,028h,045h,002h,001h,060h,044h	; b874  ..x.......(E..`D
	defb 010h,001h,000h,077h,01ah,001h,040h,025h,022h,001h,040h,024h,02ch,001h,0a0h,036h	; b884  ...w..@%".@$,..6
	defb 036h,001h,048h,015h,038h,001h,000h,027h,087h,001h,078h,000h,08bh,001h,008h,002h	; b894  6.H.8..'..x.....
	defb 093h,001h,078h,000h,095h,001h,008h,003h,0a1h,001h,078h,003h,0a3h,001h,008h,002h	; b8a4  ..x.......x.....
	defb 0abh,001h,078h,000h,0b6h,001h,078h,000h,0b9h,001h,040h,003h,0c2h,001h,078h,000h	; b8b4  ..x...x...@...x.
	defb 0bch,001h,000h,047h,0ffh,0ffh	; b8c4

; ======================================================================
; CODIGO 0xb8ca..0xb923  (89 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL SEGUNDO GUION DE LA FASE 5
; La quinta fase lleva dos listas de distancias: la de 0xB844, que monta
; las piezas de fondo, y esta de 0xB939, que suelta bichos del tipo 0x1B.
; Aqui la palabra va todavia mas apretada que en la fase 7: los bits 0 y 1
; del byte alto son los bits altos de la distancia -diez en total- y los
; cinco de arriba se guardan en 0xE97E, de donde salen luego la banda por
; la que rebota el bicho y su velocidad. La lista acaba en 0xFFFF.
; ----------------------------------------------------------------------
adelanta_el_guion_de_los_1B:		; Se salta los renglones que ya quedan detras
	ld a,(0c061h)		;b8ca   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo la fase 5
	cp 005h		;b8cd
	ret nz			;b8cf
	call suelta_este_1B		;b8d0
	jp z,adelanta_el_guion_de_los_1B		;b8d3
	ret c			;b8d6
	ld hl,0c97dh		;b8d7   ; 0xC97D: por que renglon va
	inc (hl)			;b8da
	jp adelanta_el_guion_de_los_1B		;b8db
mira_el_guion_de_los_1B:		; Cada paso con columna nueva suelta los bichos que caigan en esta distancia
	ld a,(0c061h)		;b8de   ; Solo la fase 5
	cp 005h		;b8e1
	ret nz			;b8e3
	ld a,(0c100h)		;b8e4   ; Y solo en los pasos con columna nueva
	and a			;b8e7
	ret z			;b8e8
	ld a,0f8h		;b8e9   ; 0xCC04 a 0xF8: entran por la derecha
	ld (0cc04h),a		;b8eb
suelta_los_1B_que_toquen:		; Uno detras de otro mientras coincidan
	call suelta_este_1B		;b8ee
	jp z,suelta_los_1B_que_toquen		;b8f1
	ret			;b8f4
suelta_este_1B:		; Desempaqueta el renglon: los cinco bits de arriba a 0xC97E y de ahi sale la fila
	call esta_es_la_distancia_del_1B		;b8f5
	ret nz			;b8f8
	ld hl,0c97dh		;b8f9   ; Un renglon menos
	inc (hl)			;b8fc
	ld a,c			;b8fd   ; Los cinco bits de arriba, a 0xC97E
	rra			;b8fe
	rra			;b8ff
	and 01fh		;b900
	ld (0c97eh),a		;b902   ; DISCO: al gancho en vez de `ld (0e97eh),a`
	rra			;b905   ; Su bit 0: por la fila 8...
	ld e,008h		;b906
	jr nc,L_B916		;b908
	rra			;b90a   ; ...o por una de las tres de 0xB923
	rra			;b90b
	and 003h		;b90c
	ld c,a			;b90e
	ld b,000h		;b90f
	ld hl,0b923h		;b911   ; DISCO: cambia en suelta_este_1B; en el cartucho, `ld hl,0b89eh / add hl,bc / ld e,(hl)`
	add hl,bc			;b914
	ld e,(hl)			;b915
L_B916:
	ld a,(0cc04h)		;b916
	ld d,a			;b919
	ld c,000h		;b91a
	ld a,01bh		;b91c   ; El tipo 0x1B
	call saca_un_objeto		;b91e
	xor a			;b921
	ret			;b922

; ----------------------------------------------------------------------
; DATOS tabla_B89E: Tres bytes (0x90, 0x58, 0x20) que leen 0xB88C y 0xB925.;
;   en el cartucho, 0xB89E: los mismos bytes, +133
;   0xb923..0xb926  (3 bytes)
DATA_tabla_B89E:
	defb 090h,058h,020h	; b923

; ======================================================================
; CODIGO 0xb926..0xb939  (19 bytes)
; ======================================================================


esta_es_la_distancia_del_1B:		; Compara los diez bits de distancia del renglon con la recorrida
	ld hl,0b939h		;b926   ; La palabra que toca de la lista
	ld a,(0c97dh)		;b929
	call dame_palabra		;b92c
	ld c,d			;b92f
	ld a,d			;b930   ; El byte alto se guarda entero...
	and 003h		;b931   ; ...y de el solo dos bits son distancia
	ld d,a			;b933
	ld hl,(0c063h)		;b934   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | DCOMPR contra la distancia recorrida
	rst 20h			;b937
	ret			;b938

; ----------------------------------------------------------------------
; DATOS tabla_B8B4: Treinta y ocho bytes que lee 0xB8A1 del cartucho, en
;   parejas.
;   0xb939..0xb95f  (38 bytes)
DATA_tabla_B8B4:
	defb 042h,001h	; b939
	defb 048h,011h	; b93b
	defb 04eh,009h	; b93d
	defb 053h,015h	; b93f
	defb 058h,005h	; b941
	defb 05dh,00dh	; b943
	defb 061h,001h	; b945
	defb 065h,011h	; b947
	defb 069h,009h	; b949
	defb 06ch,01dh	; b94b
	defb 070h,001h	; b94d
	defb 073h,00dh	; b94f
	defb 076h,011h	; b951
	defb 079h,01dh	; b953
	defb 08ah,035h	; b955
	defb 08dh,035h	; b957
	defb 0aeh,055h	; b959
	defb 0b4h,04dh	; b95b
	defb 0ffh,0ffh	; b95d

; ======================================================================
; CODIGO 0xb95f..0xb98e  (47 bytes)
; ======================================================================


remata_el_tipo_1B:		; De 0xC97E salen la banda por la que rebota y cual de las seis velocidades lleva
	ld a,(0c97eh)		;b95f   ; DISCO: al gancho en vez de `ld a,(0e97eh)` | 0xC97E: lo que traia empaquetado su renglon
	ld b,a			;b962
	rra			;b963
	rra			;b964
	rra			;b965
	and 003h		;b966   ; Dos bits: la banda, al byte 19
	ld (ix+013h),a		;b968
	ld a,b			;b96b
	and 007h		;b96c   ; Y tres: cual de las velocidades
	srl a		;b96e
	push af			;b970
	ld b,a			;b971
	ld a,(0c06ah)		;b972   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | De la segunda vuelta en adelante, dos escalones mas rapido
	or a			;b975
	jr z,L_B97A		;b976
	inc b			;b978
	inc b			;b979
L_B97A:
	ld a,b			;b97a
	ld hl,0b98eh		;b97b   ; La tabla de 0xB98E: seis velocidades
	call dame_palabra		;b97e
	pop af			;b981
	call c,cambia_el_signo		;b982   ; Y el bit que sobraba le pone el signo
	call pon_la_velocidad_vertical		;b985
	ld de,0ff00h		;b988   ; Un punto a la izquierda
	jp pon_la_velocidad_horizontal		;b98b

; ----------------------------------------------------------------------
; DATOS tabla_B909: Doce bytes que lee 0xB8F6 del cartucho, en palabras.
;   0xb98e..0xb99a  (12 bytes)
DATA_tabla_B909:
	defw 00080h,00100h	; b98e
	defw 00180h,00200h	; b992
	defw 00300h,00400h	; b996

; ======================================================================
; CODIGO 0xb99a..0xb9c3  (41 bytes)
; ======================================================================


mueve_el_tipo_1B:		; Rebota entre la fila 8 y el fondo de su banda, dandole la vuelta a la velocidad al llegar
	ld bc,00308h		;b99a   ; Ocho dibujos, uno cada cuatro cuadros
	ld hl,0b9c3h		;b99d
	call anima_en_redondo		;b9a0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,008h		;b9a3   ; El techo, la fila 8
	ld e,(ix+013h)		;b9a5   ; Y el suelo, el de su banda
	ld d,000h		;b9a8
	ld hl,0b923h		;b9aa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add hl,de			;b9ad
	ld b,(hl)			;b9ae
	ld a,(ix+008h)		;b9af   ; El byte 8: subiendo o bajando
	or a			;b9b2
	ld a,(ix+004h)		;b9b3
	jp m,L_B9BE		;b9b6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp b			;b9b9   ; Llegado al suelo, se le da la vuelta
	ret c			;b9ba
	jp cambia_el_signo_de_la_velocidad_vertical		;b9bb
L_B9BE:
	cp c			;b9be   ; Y llegado al techo, tambien
	ret nc			;b9bf
	jp cambia_el_signo_de_la_velocidad_vertical		;b9c0

; ----------------------------------------------------------------------
; DATOS tabla_B93E: Ocho bytes que lee 0xB99D: otra ida y vuelta (0xF0, 0xF4,
;   0xF8, 0xFC, 0xFC, 0xF8, 0xF4, 0xF0).
;   0xb9c3..0xb9cb  (8 bytes)
DATA_tabla_B93E:
	defb 0f0h,0f4h,0f8h,0fch,0fch,0f8h,0f4h,0f0h	; b9c3  ........

; ======================================================================
; CODIGO 0xb9cb..0xbbb6  (491 bytes)
; ======================================================================


arranca_la_bandada_larga:		; Cronometro de 0x1E cuadros por cada escalon de dificultad mas 0x14, y una cadencia de 0x1F menos la dificultad
	ld a,001h		;b9cb   ; 0xC988 a uno: la bandada esta en marcha
	ld (0c988h),a		;b9cd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c111h)		;b9d0   ; 0xC111 mas 0x14, por 0x1E: los cuadros que dura
	add a,014h		;b9d3
	ld h,a			;b9d5
	ld e,01eh		;b9d6
	call multiplica_h_por_e		;b9d8
	ld (0c989h),hl		;b9db
	ld a,(0c111h)		;b9de   ; Y 0x1F menos la dificultad: los que hay entre bicho y bicho
	sub 01fh		;b9e1
	neg		;b9e3
	ld h,a			;b9e5
	ld l,a			;b9e6
	ld (0c98bh),hl		;b9e7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;b9ea
suelta_la_bandada_larga:		; Mientras dure el cronometro, un tipo 0x1D cada pocos cuadros; uno de cada ocho sale por donde este la nave
	ld a,(0c1c0h)		;b9eb   ; Con la pantalla parada, no
	and a			;b9ee
	ret nz			;b9ef
	ld a,(0c988h)		;b9f0   ; 0xC988: solo con la bandada en marcha
	or a			;b9f3
	ret z			;b9f4
	ld hl,(0c989h)		;b9f5   ; Un cuadro menos de bandada
	dec hl			;b9f8
	ld (0c989h),hl		;b9f9
	ld a,l			;b9fc
	or h			;b9fd
	jp z,marca_que_el_jefe_murio		;b9fe   ; Agotado el cronometro, la fase sigue
	ld hl,0c98ch		;ba01   ; 0xC98C: los cuadros hasta el siguiente
	dec (hl)			;ba04
	ret nz			;ba05
	dec l			;ba06
	ld a,(hl)			;ba07   ; Recargados desde 0xC98B
	inc l			;ba08
	ld (hl),a			;ba09
	inc l			;ba0a
	ld a,(hl)			;ba0b   ; 0xE98D: cuantos van
	inc (hl)			;ba0c
	and 007h		;ba0d   ; Uno de cada ocho va por libre
	call z,este_va_por_donde_la_nave		;ba0f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc l			;ba12
	ld (hl),a			;ba13
	jr c,L_BA1C		;ba14
	ld hl,0bbbah		;ba16   ; Y los demas, por la lista de 0xBBBA
	call dame_palabra		;ba19
L_BA1C:
	ld c,000h		;ba1c
	ld a,01dh		;ba1e   ; El tipo 0x1D
	jp saca_un_objeto		;ba20
este_va_por_donde_la_nave:		; Con la nave pegada a un borde, el bicho entra por ese mismo borde y por su columna
	ld b,a			;ba23
	ld a,(0c204h)		;ba24   ; La fila de la nave
	cp 008h		;ba27   ; Pegada arriba...
	jr c,entra_por_arriba		;ba29
	cp 090h		;ba2b   ; ...o pegada abajo
	jr nc,entra_por_abajo		;ba2d
	xor a			;ba2f   ; Y por el medio, el de la lista
	ld a,b			;ba30
	ret			;ba31
entra_por_arriba:		; Por la columna de la nave y la fila 0x0C
	ld a,(0c206h)		;ba32   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC206: la columna de la nave
	ld d,a			;ba35
	ld e,00ch		;ba36   ; Y la fila 0x0C: por arriba del todo
	ld a,008h		;ba38
	scf			;ba3a
	ret			;ba3b
entra_por_abajo:		; Por la columna de la nave y la fila 0x8E
	ld a,(0c206h)		;ba3c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC206: la columna de la nave
	ld d,a			;ba3f
	ld e,08eh		;ba40   ; Y la fila 0x8E: por abajo del todo
	ld a,009h		;ba42
	scf			;ba44
	ret			;ba45
remata_el_tipo_1D:		; De la tabla de 0xBBCA salen el centro de su espiral, su cuenta y su sentido de giro
	ld a,(0c98eh)		;ba46   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC98E: la variante, al byte 19
	ld (ix+013h),a		;ba49
	add a,a			;ba4c
	add a,a			;ba4d
	ld hl,0bbcah		;ba4e   ; La tabla de 0xBBCA: cuatro bytes por variante
	ld e,a			;ba51
	ld d,000h		;ba52
	add hl,de			;ba54
	ld e,(hl)			;ba55
	inc hl			;ba56
	ld d,(hl)			;ba57
	ld a,(0c98eh)		;ba58   ; DISCO: al gancho en vez de `ld a,(0e98eh)` | De la variante 8 en adelante, el centro se le pone a cuatro de donde este
	cp 008h		;ba5b
	jr c,L_BA65		;ba5d
	ld a,(ix+006h)		;ba5f
	sub 004h		;ba62
	ld d,a			;ba64
L_BA65:
	ld (ix+015h),e		;ba65   ; Los bytes 21 y 22: el centro de la espiral
	ld (ix+016h),d		;ba68
	inc hl			;ba6b
	ld a,(hl)			;ba6c
	ld (ix+01ch),a		;ba6d   ; El byte 28: los cuadros de la primera vuelta
	inc hl			;ba70
	ld a,(hl)			;ba71
	ld (ix+01eh),a		;ba72   ; Y el byte 30: hacia que lado gira
	ld (ix+014h),0ffh		;ba75   ; El byte 20 a 0xFF: el radio, entero
	ld (ix+002h),032h		;ba79   ; 0x32 cuadros
	ld (ix+01bh),000h		;ba7d
	jp pon_la_velocidad_a_cero		;ba81
mueve_el_tipo_1D:		; Dispara, se estrella si toca el mapa y, pasada su cuenta, se pone a girar en espiral
	ld bc,00304h		;ba84   ; Cuatro dibujos, uno cada cuatro cuadros
	ld a,(ix+001h)		;ba87
	or a			;ba8a
	jr nz,L_BA8F		;ba8b
	ld b,001h		;ba8d
L_BA8F:
	ld hl,0bbb6h		;ba8f
	call anima_en_redondo		;ba92   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld l,(ix+004h)		;ba95   ; Su fila y su columna...
	ld h,(ix+006h)		;ba98
	call choca_con_el_mapa		;ba9b   ; ...contra el mapa: si choca, revienta
	jp c,revienta_el_enemigo		;ba9e
	ld a,(ix+001h)		;baa1   ; El byte 1: por que paso va
	dec a			;baa4
	jp z,el_1D_empieza_la_espiral		;baa5
	ret p			;baa8
	dec (ix+002h)		;baa9   ; El byte 2: los cuadros que faltan
	jr z,el_1D_aguanta		;baac
	ld a,(ix+002h)		;baae
	cp 01eh		;bab1   ; A falta de 0x1E, empieza a parpadear
	ret nc			;bab3
	ld b,008h		;bab4   ; Color 8, y 9 en los diez ultimos
	cp 00ah		;bab6
	jr nc,L_BABB		;bab8
	inc b			;baba
L_BABB:
	ld (ix+00dh),b		;babb
	ret			;babe
el_1D_aguanta:		; Otros 0x3C cuadros, y el byte 27 a tres
	ld (ix+002h),03ch		;babf
	ld (ix+01bh),003h		;bac3
	inc (ix+001h)		;bac7
	ret			;baca
el_1D_empieza_la_espiral:		; Al agotar el byte 28 toma las dos velocidades que le tocan a su variante
	call el_1D_dispara		;bacb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec (ix+01ch)		;bace   ; El byte 28: lo que le queda de recto
	jp nz,gira_a_un_lado		;bad1
	inc (ix+001h)		;bad4
	ld hl,0bbf2h		;bad7   ; La tabla de 0xBBF2: dos velocidades por variante
	ld a,(ix+013h)		;bada
	add a,a			;badd
	add a,a			;bade
	ld e,a			;badf
	ld d,000h		;bae0
	add hl,de			;bae2
	ld e,(hl)			;bae3   ; la direccion de su secuencia
	inc hl			;bae4
	ld d,(hl)			;bae5
	call pon_la_velocidad_vertical		;bae6
	inc hl			;bae9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld e,(hl)			;baea
	inc hl			;baeb
	ld d,(hl)			;baec
	jp pon_la_velocidad_horizontal		;baed
el_1D_dispara:		; Con el escudo de la nave puesto dispara cada 0x40 o cada 0x20 cuadros; y si no, sin cuenta
	ld a,(0c20bh)		;baf0   ; 0xC20B: el escudo de la nave
	dec a			;baf3
	ld b,03fh		;baf4
	jr z,el_1D_dispara_a_ratos		;baf6
	ld b,01fh		;baf8
	jp p,el_1D_dispara_a_ratos		;bafa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c06ah)		;bafd   ; 0xC06A: de la segunda vuelta en adelante, siempre
	or a			;bb00
	jp nz,dispara_sin_apuntar		;bb01
	ld a,(0c200h)		;bb04   ; Y tambien con la nave a medio salir o a medio explotar
	cp 003h		;bb07
	jp z,dispara_sin_apuntar		;bb09
	ld a,(0c20eh)		;bb0c
	or a			;bb0f
	jp nz,dispara_sin_apuntar		;bb10
	ret			;bb13
el_1D_dispara_a_ratos:		; Cada 0x40 o cada 0x20 cuadros, segun el escudo
	ld a,(0c003h)		;bb14
	and b			;bb17
	ret nz			;bb18
	ld a,(0c008h)		;bb19   ; El bit 4 de 0xC008
	and 010h		;bb1c
	ret z			;bb1e
	jp L_92BE		;bb1f

; ----------------------------------------------------------------------
; LA ESPIRAL NO USA SENOS: SE HACE CON UN OCTAVO Y UNA MULTIPLICACION
; Girar alrededor de un centro sale aqui de una regla de tres lineas: se
; toma la diferencia hasta el centro en una direccion, se parte por ocho
; -tres `sra a`- y se le suma a la otra; y con la otra, al reves. Eso da
; un giro de unos siete grados por paso, sin tocar ninguna tabla de
; senos. El radio se encoge aparte: las dos coordenadas se multiplican por
; el byte 20, que empieza en 0xFF y baja de uno en uno cada 0x3C cuadros,
; asi que la vuelta se va cerrando sola. El bit 0 del byte 30 elige el
; sentido: los dos trozos son el mismo con los signos cambiados.
; ----------------------------------------------------------------------
gira_a_un_lado:		; Unos siete grados por paso alrededor del centro, y el radio encogiendose
	bit 0,(ix+01eh)		;bb22   ; El bit 0 del byte 30: hacia que lado gira
	jr z,gira_al_otro_lado		;bb26
	ld a,(ix+004h)		;bb28   ; La diferencia en fila hasta el centro...
	sub (ix+015h)		;bb2b
	sra a		;bb2e   ; ...partida por ocho...
	sra a		;bb30
	sra a		;bb32
	add a,(ix+006h)		;bb34   ; ...se le suma a la columna
	ld h,a			;bb37
	ld e,(ix+014h)		;bb38   ; Y el byte 20 encoge el radio
	call multiplica_h_por_e		;bb3b
	exx			;bb3e
	ld a,(ix+006h)		;bb3f   ; Lo mismo con la diferencia en columna
	sub (ix+016h)		;bb42
	sra a		;bb45
	sra a		;bb47
	sra a		;bb49
	neg		;bb4b
	add a,(ix+004h)		;bb4d
	ld h,a			;bb50
	ld e,(ix+014h)		;bb51
	call multiplica_h_por_e		;bb54
	ld (ix+004h),h		;bb57
	exx			;bb5a
	ld (ix+006h),h		;bb5b
	dec (ix+002h)		;bb5e   ; El byte 2: cada 0x3C cuadros...
	ret nz			;bb61
	ld (ix+002h),03ch		;bb62
	ld a,(ix+014h)		;bb66   ; ...el radio pierde un escalon
	sub 001h		;bb69
	ld (ix+014h),a		;bb6b
	ret			;bb6e
gira_al_otro_lado:		; El mismo baile con los signos cambiados
	ld a,(ix+004h)		;bb6f   ; La diferencia en fila hasta el centro...
	sub (ix+015h)		;bb72
	sra a		;bb75   ; ...partida por ocho y con el signo cambiado...
	sra a		;bb77
	sra a		;bb79
	neg		;bb7b
	add a,(ix+006h)		;bb7d   ; ...se le suma a la columna
	ld h,a			;bb80
	ld e,(ix+014h)		;bb81   ; Y el byte 20 encoge el radio
	call multiplica_h_por_e		;bb84
	exx			;bb87
	ld a,(ix+006h)		;bb88   ; Lo mismo con la diferencia en columna
	sub (ix+016h)		;bb8b
	sra a		;bb8e
	sra a		;bb90
	sra a		;bb92
	add a,(ix+004h)		;bb94
	ld h,a			;bb97
	ld e,(ix+014h)		;bb98
	call multiplica_h_por_e		;bb9b
	ld (ix+004h),h		;bb9e
	exx			;bba1
	ld (ix+006h),h		;bba2
	dec (ix+002h)		;bba5   ; El byte 2: cada 0x3C cuadros...
	ret nz			;bba8
	ld (ix+002h),03ch		;bba9
	ld a,(ix+014h)		;bbad   ; ...el radio pierde un escalon
	sub 001h		;bbb0
	ld (ix+014h),a		;bbb2
	ret			;bbb5

; ----------------------------------------------------------------------
; DATOS tabla_BB31: Cien bytes que leen 0xBA8F (0xBBB6), 0xB991 del cartucho
;   (0xBBBA), 0xB9C9 del cartucho (0xBBCA) y 0xBA52 del cartucho (0xBBF2).
;   0xbbb6..0xbc1a  (100 bytes)
DATA_tabla_BB31:
	defb 0a0h,0a4h,0a8h,0ach,068h,0c8h,044h,020h,030h,058h,078h,080h,028h,0b0h,070h,090h	; bbb6  ....h.D 0Xx.(.p.
	defb 06ch,018h,040h,0d0h,060h,0b0h,0c0h,000h,04ch,030h,0c0h,000h,038h,050h,0d4h,001h	; bbc6  l.@.`...L0..8P..
	defb 058h,090h,0a6h,001h,030h,0a0h,0b8h,001h,060h,070h,0b2h,000h,064h,020h,090h,000h	; bbd6  X...0...`p..d ..
	defb 030h,0c8h,09ch,001h,01ch,00ch,0ffh,000h,08ah,004h,0ffh,000h,000h,002h,000h,002h	; bbe6  0...............
	defb 000h,000h,000h,0fch,000h,000h,000h,0fch,000h,0feh,000h,003h,080h,001h,080h,004h	; bbf6  ................
	defb 000h,0fdh,000h,003h,0c0h,000h,000h,0fbh,000h,0fbh,0c0h,0ffh,000h,0fch,0c0h,0ffh	; bc06  ................
	defb 000h,004h,0c0h,0ffh	; bc16

; ======================================================================
; CODIGO 0xbc1a..0xbc6e  (84 bytes)
; ======================================================================


arranca_la_bandada_de_los_grandes:		; Otro cronometro como el de 0xB9CB, con la cadencia en 0x28 menos el doble de la dificultad
	ld a,001h		;bc1a   ; 0xC990 a uno: la bandada esta en marcha
	ld (0c990h),a		;bc1c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c111h)		;bc1f   ; 0xC111 mas 0x14, por 0x1E: lo que dura
	add a,014h		;bc22
	ld h,a			;bc24
	ld e,01eh		;bc25
	call multiplica_h_por_e		;bc27
	ld (0c991h),hl		;bc2a
	ld a,(0c111h)		;bc2d   ; Y 0x28 menos el doble de la dificultad, entre uno y otro
	add a,a			;bc30
	sub 028h		;bc31
	neg		;bc33
	ld h,a			;bc35
	ld l,a			;bc36
	ld (0c993h),hl		;bc37   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;bc3a
suelta_la_bandada_de_los_grandes:		; Mientras dure el cronometro, un tipo 0x1E cada pocos cuadros, turnandose las cuatro puertas de 0xBC6E
	ld a,(0c1c0h)		;bc3b   ; Con la pantalla parada, no
	and a			;bc3e
	ret nz			;bc3f
	ld a,(0c990h)		;bc40   ; 0xC990: solo con la bandada en marcha
	or a			;bc43
	ret z			;bc44
	ld hl,(0c991h)		;bc45   ; Un cuadro menos
	dec hl			;bc48
	ld (0c991h),hl		;bc49
	ld a,l			;bc4c
	or h			;bc4d
	jp z,marca_que_el_jefe_murio		;bc4e   ; Agotado el cronometro, la fase sigue
	ld hl,0c994h		;bc51   ; 0xC994: los cuadros hasta el siguiente
	dec (hl)			;bc54
	ret nz			;bc55
	dec l			;bc56
	ld a,(hl)			;bc57
	inc l			;bc58
	ld (hl),a			;bc59
	inc l			;bc5a
	inc (hl)			;bc5b   ; 0xC996: la puerta, de cuatro en redondo
	ld a,(hl)			;bc5c
	and 003h		;bc5d
	inc l			;bc5f
	ld (hl),a			;bc60
	ld hl,0bc6eh		;bc61   ; La tabla de 0xBC6E: cuatro puertas
	call dame_palabra		;bc64   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,000h		;bc67
	ld a,01eh		;bc69   ; El tipo 0x1E
	jp saca_un_objeto		;bc6b

; ----------------------------------------------------------------------
; DATOS tabla_BBE9: Ocho bytes que lee 0xBC61, en parejas.
;   0xbc6e..0xbc76  (8 bytes)
DATA_tabla_BBE9:
	defb 048h,012h	; bc6e
	defb 018h,0deh	; bc70
	defb 048h,0deh	; bc72
	defb 070h,0deh	; bc74

; ======================================================================
; CODIGO 0xbc76..0xbcc8  (82 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL BICHO DE TRES RANURAS
; El tipo 0x1E es el unico que no cabe en una ranura: ocupa TRES seguidas,
; y por eso p01:0x6B18 las busca de tres en tres. Aqui se montan las otras
; dos de un solo `ldir` de 0x40 bytes que se pisa a si mismo -copiando la
; primera sobre la segunda y la segunda sobre la tercera-, y luego se les
; pone la posicion: una 0x10 por debajo y ocho a la izquierda, y la otra
; 0x10 por debajo y ocho a la derecha. Solo la primera se mueve; las otras
; dos la siguen. Al acabarse su cuenta, las tres se convierten en el tipo
; 0x1F y salen despedidas cada una por su lado.
; ----------------------------------------------------------------------
remata_el_tipo_1E:		; Monta las tres ranuras, las coloca en triangulo y les da la velocidad de su puerta
	ld a,(0c996h)		;bc76   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC996: por que puerta ha entrado
	or a			;bc79
	jr nz,L_BC8A		;bc7a
	ld a,(0c204h)		;bc7c   ; Con la nave por debajo de la fila 0x50 entra por arriba, y si no por abajo
	cp 050h		;bc7f
	ld a,018h		;bc81
	jr nc,L_BC87		;bc83
	ld a,078h		;bc85
L_BC87:
	ld (ix+004h),a		;bc87
L_BC8A:
	call pon_la_velocidad_a_cero		;bc8a
	ld (ix+01dh),000h		;bc8d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call copia_las_otras_dos_ranuras		;bc91   ; Las otras dos ranuras, copiadas
	call coloca_las_tres_en_triangulo		;bc94   ; Y colocadas en triangulo
	xor a			;bc97
	call pon_la_terna_de_dibujos		;bc98
	ld (ix+014h),001h		;bc9b   ; El byte 20: los cuadros hasta el cambio de dibujo
	ld (ix+002h),05ah		;bc9f   ; 0x5A cuadros de vida
	ld (ix+013h),000h		;bca3   ; El byte 19 dice cual de las tres es cada una
	ld (ix+033h),001h		;bca7
	ld (ix+053h),002h		;bcab
	ld a,(0c996h)		;bcaf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tabla de 0xBCC8: dos velocidades por puerta
	add a,a			;bcb2
	add a,a			;bcb3
	ld e,a			;bcb4
	ld d,000h		;bcb5
	ld hl,0bcc8h		;bcb7
	add hl,de			;bcba
	ld e,(hl)			;bcbb
	inc hl			;bcbc
	ld d,(hl)			;bcbd
	call pon_la_velocidad_vertical		;bcbe
	inc hl			;bcc1
	ld e,(hl)			;bcc2
	inc hl			;bcc3
	ld d,(hl)			;bcc4
	jp pon_la_velocidad_horizontal		;bcc5

; ----------------------------------------------------------------------
; DATOS tabla_BC43: Dieciseis bytes que lee 0xBC32 del cartucho, en palabras.
;   0xbcc8..0xbcd8  (16 bytes)
DATA_tabla_BC43:
	defw 00000h,00040h	; bcc8
	defw 00000h,0ff40h	; bccc
	defw 00000h,0ffc0h	; bcd0
	defw 00000h,0ff80h	; bcd4

; ======================================================================
; CODIGO 0xbcd8..0xbd08  (48 bytes)
; ======================================================================


parpadea_el_tipo_1E:		; Cambia de terna de dibujos cada 0x0F o cada 5 cuadros, a suertes con el registro R
	dec (ix+014h)		;bcd8
	ret nz			;bcdb
	ld b,00fh		;bcdc
	ld a,r		;bcde   ; El registro R: 0x0F cuadros o solo 5
	and 001h		;bce0
	jr nz,L_BCE6		;bce2
	ld b,005h		;bce4
L_BCE6:
	ld (ix+014h),b		;bce6
	ld a,(ix+01dh)		;bce9   ; El byte 29: una terna o la otra
	xor 001h		;bcec
	ld (ix+01dh),a		;bcee
pon_la_terna_de_dibujos:		; Un caracter para cada una de las tres ranuras
	ld hl,0bd08h		;bcf1
	jr z,L_BCF9		;bcf4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0bd0bh		;bcf6
L_BCF9:
	ld a,(hl)			;bcf9   ; El de la primera ranura...
	ld (ix+00ch),a		;bcfa
	inc hl			;bcfd
	ld a,(hl)			;bcfe   ; ...el de la segunda, 0x20 bytes mas alla...
	ld (ix+02ch),a		;bcff
	inc hl			;bd02
	ld a,(hl)			;bd03   ; ...y el de la tercera
	ld (ix+04ch),a		;bd04
	ret			;bd07

; ----------------------------------------------------------------------
; DATOS tabla_BC83: Seis bytes que leen 0xBCF1 (0xBD08) y 0xBC71 del cartucho
;   (0xBD0B).
;   0xbd08..0xbd0e  (6 bytes)
DATA_tabla_BC83:
	defb 0d0h,0d4h,0d8h	; bd08
	defb 0dch,0e0h,0e4h	; bd0b

; ======================================================================
; CODIGO 0xbd0e..0xbdf6  (232 bytes)
; ======================================================================


pon_el_color_de_las_tres:		; Color 7 o 5, el mismo en las tres ranuras
	bit 2,a		;bd0e
	ld a,007h		;bd10
	jr z,L_BD16		;bd12
	ld a,005h		;bd14
L_BD16:
	ld (ix+00dh),a		;bd16
	ld (ix+02dh),a		;bd19
	ld (ix+04dh),a		;bd1c
	ret			;bd1f
copia_las_otras_dos_ranuras:		; Un `ldir` de 0x40 bytes que se pisa a si mismo: con una sola copia quedan hechas las dos
	push ix		;bd20
	pop hl			;bd22
	ld d,h			;bd23
	ld e,l			;bd24
	ld a,020h		;bd25   ; El destino, 0x20 bytes por delante del origen
	add a,e			;bd27
	ld e,a			;bd28
	jr nc,L_BD2C		;bd29
	inc d			;bd2b
L_BD2C:
	ld bc,00040h		;bd2c   ; 0x40 bytes: las dos ranuras de detras
	ldir		;bd2f
	ret			;bd31
coloca_las_tres_en_triangulo:		; La segunda 0x10 mas abajo y ocho a la izquierda; la tercera, ocho a la derecha
	ld a,(ix+004h)		;bd32
	add a,010h		;bd35   ; 0x10 por debajo de la primera
	ld d,a			;bd37
	ld (ix+024h),d		;bd38
	ld a,(ix+006h)		;bd3b
	sub 008h		;bd3e   ; Y ocho a la izquierda
	ld e,a			;bd40
	ld (ix+026h),e		;bd41
	ld (ix+044h),d		;bd44
	ld a,e			;bd47
	add a,010h		;bd48   ; La tercera, ocho a la derecha
	ld (ix+046h),a		;bd4a
	ret			;bd4d
el_1E_dispara:		; De la segunda vuelta en adelante y con el escudo puesto, cada 0x20 cuadros
	ld a,(0c06ah)		;bd4e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC06A: en la primera vuelta no dispara
	or a			;bd51
	ret z			;bd52
	ld a,(0c20bh)		;bd53   ; 0xC20B: ni sin escudo
	cp 002h		;bd56
	ret c			;bd58
	ld a,(0c003h)		;bd59
	and 01fh		;bd5c
	ret nz			;bd5e
	ld a,(0c008h)		;bd5f
	and 010h		;bd62
	ret z			;bd64
	jp L_92BE		;bd65
mueve_el_tipo_1E:		; Solo la primera ranura se mueve: se acerca a la fila de la nave entre la 0x10 y la 0x70, y arrastra a las otras dos
	ld a,(ix+013h)		;bd68   ; Las ranuras segunda y tercera no se mueven solas
	or a			;bd6b
	ret nz			;bd6c
	dec (ix+002h)		;bd6d   ; El byte 2: los cuadros de vida
	jr z,el_1E_se_parte_en_tres		;bd70
	ld a,(ix+002h)		;bd72
	cp 01eh		;bd75   ; A falta de 0x1E, empieza a parpadear de color
	call c,pon_el_color_de_las_tres		;bd77
	call parpadea_el_tipo_1E		;bd7a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El dibujo, que va a su aire
	call el_1E_dispara		;bd7d
	ld a,(0c204h)		;bd80   ; La fila de la nave menos la suya
	sub (ix+004h)		;bd83
	ld de,00020h		;bd86   ; Un tercio de punto hacia ella
	jr nc,L_BD8E		;bd89
	ld de,0ffe0h		;bd8b
L_BD8E:
	call pon_la_velocidad_vertical		;bd8e
	call suma_la_velocidad		;bd91   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,070h		;bd94   ; Sin pasar de la fila 0x70...
	cp (ix+004h)		;bd96
	jr nc,L_BDA0		;bd99
	ld (ix+004h),a		;bd9b
	jr L_BDAA		;bd9e
L_BDA0:
	ld a,010h		;bda0   ; ...ni subir de la 0x10
	cp (ix+004h)		;bda2
	jr c,L_BDAA		;bda5
	ld (ix+004h),a		;bda7
L_BDAA:
	call coloca_las_tres_en_triangulo		;bdaa   ; Y las otras dos, detras
	ld a,(ix+006h)		;bdad
	sub 010h		;bdb0
	cp 0d0h		;bdb2   ; Pasada la columna 0xD0, se le da la vuelta
	ret c			;bdb4
	jp cambia_el_signo_de_la_velocidad_horizontal		;bdb5
el_1E_se_parte_en_tres:		; Agotada la cuenta, las tres ranuras pasan a ser del tipo 0x1F y salen despedidas cada una por su lado
	ld hl,0bdf6h		;bdb8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La tabla de 0xBDF6: dos velocidades por trozo
	exx			;bdbb
	ld b,003h		;bdbc   ; Las tres ranuras
L_BDBE:
	exx			;bdbe
	ld (ix+000h),01fh		;bdbf   ; El tipo 0x1F y el caracter 0xE8
	ld (ix+00ch),0e8h		;bdc3
	xor a			;bdc7
	ld (ix+002h),a		;bdc8
	ld (ix+01dh),a		;bdcb
	inc a			;bdce
	ld (ix+00fh),a		;bdcf
	inc a			;bdd2
	inc a			;bdd3
	ld (ix+01bh),a		;bdd4
	ld (ix+014h),a		;bdd7
	ld e,(hl)			;bdda
	inc hl			;bddb
	ld d,(hl)			;bddc
	call pon_la_velocidad_vertical		;bddd
	inc hl			;bde0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;bde1
	inc hl			;bde2
	ld d,(hl)			;bde3
	inc hl			;bde4
	call pon_la_velocidad_horizontal		;bde5
	ld bc,00020h		;bde8   ; 0x20 bytes: la ranura siguiente
	add ix,bc		;bdeb
	exx			;bded
	djnz L_BDBE		;bdee
	ld bc,0ffa0h		;bdf0   ; Y de vuelta a la primera
	add ix,bc		;bdf3
	ret			;bdf5

; ----------------------------------------------------------------------
; DATOS tabla_BD71: Doce bytes que lee 0xBD33 del cartucho, en palabras con
;   signo.
;   0xbdf6..0xbe02  (12 bytes)
DATA_tabla_BD71:
	defw 0ff80h,00000h	; bdf6
	defw 00080h,0ff80h	; bdfa
	defw 00080h,00080h	; bdfe

; ======================================================================
; CODIGO 0xbe02..0xbe9e  (156 bytes)
; ======================================================================


mueve_el_tipo_1F:		; Revienta al tocar el mapa, parpadea, y persigue a la nave o busca la fila 0x58 segun este la bandada de los grandes
	call el_1F_toca_el_mapa		;be02
	jp c,revienta_el_enemigo		;be05   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Tocando el mapa, revienta
	call parpadea_el_tipo_1F		;be08   ; El parpadeo
	ld a,(0c990h)		;be0b   ; 0xC990: con la bandada de los grandes en marcha, persigue
	or a			;be0e
	jr z,L_BE1A		;be0f
	call apunta_la_aceleracion		;be11   ; La aceleracion hacia la nave, y las dos sumas
	call suma_la_aceleracion_vertical		;be14
	jp suma_la_aceleracion_horizontal		;be17
L_BE1A:
	ld a,(ix+004h)		;be1a   ; Y si no, se va a la fila 0x58
	cp 058h		;be1d
	ld de,00200h		;be1f   ; Dos puntos hacia abajo...
	jr nc,L_BE27		;be22
	ld de,0fe00h		;be24   ; ...o dos hacia arriba
L_BE27:
	jp pon_la_velocidad_vertical		;be27
el_1F_toca_el_mapa:		; Mira la casilla donde esta y, si va bajando, la de 0x10 mas abajo
	ld l,(ix+004h)		;be2a   ; Su fila y su columna
	ld h,(ix+006h)		;be2d
	bit 7,(ix+008h)		;be30   ; El byte 8: bajando, se mira mas abajo
	jr nz,L_BE3A		;be34
	ld a,l			;be36
	add a,010h		;be37
	ld l,a			;be39
L_BE3A:
	jp choca_con_el_mapa		;be3a
parpadea_el_tipo_1F:		; Le cambia el bit 2 del caracter cada 10 o cada 3 cuadros, a suertes con el registro R
	dec (ix+014h)		;be3d
	ret nz			;be40
	ld b,00ah		;be41
	ld a,r		;be43   ; El registro R: 10 cuadros o solo 3
	and 001h		;be45
	jr nz,L_BE4B		;be47
	ld b,003h		;be49
L_BE4B:
	ld (ix+014h),b		;be4b
	ld a,(ix+00ch)		;be4e
	xor 004h		;be51   ; El bit 2 del caracter: dos dibujos
	ld (ix+00ch),a		;be53
	ret			;be56

; ----------------------------------------------------------------------
; EL FONDO QUE SE MUEVE SIN GASTAR NI UN SPRITE
; Aqui no se mueve ningun objeto: se le cambia el DIBUJO a tres caracteres
; -el 0xF6, el 0xF7 y el 0xF8- reescribiendo sus ocho bytes en la VRAM. La
; tabla de 0xBE9E trae seis dibujos para cada uno, y cada uno va por libre:
; cuanto dura su dibujo lo echa a suertes el registro R, entre 8 y 0x17
; cuadros. Como el fondo esta hecho con esos tres caracteres, todas las
; casillas que los usen se mueven a la vez sin costar nada.
; ----------------------------------------------------------------------
anima_los_tres_caracteres:		; Reescribe en la VRAM los ocho bytes de los caracteres 0xF6, 0xF7 y 0xF8
	call anima_las_siete_casillas		;be57
	ld hl,0c700h		;be5a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El caracter 0xF6, con su cuenta en 0xC700
	ld de,0be9eh		;be5d
	ld c,0f6h		;be60
	call anima_un_caracter		;be62
	ld hl,0c702h		;be65   ; El 0xF7, con la suya en 0xC702
	ld de,0bea4h		;be68
	ld c,0f7h		;be6b
	call anima_un_caracter		;be6d
	ld hl,0c704h		;be70   ; Y el 0xF8, en 0xC704
	ld de,0beaah		;be73
	ld c,0f8h		;be76
anima_un_caracter:		; Al agotarse la cuenta pasa al dibujo siguiente de los seis y lo sube a la VRAM
	dec (hl)			;be78   ; Los cuadros que le quedan a este dibujo
	ret nz			;be79
	ld a,r		;be7a   ; El registro R: entre 8 y 0x17 cuadros
	and 00fh		;be7c
	add a,008h		;be7e
	ld (hl),a			;be80
	dec hl			;be81
	ld a,(hl)			;be82   ; El dibujo siguiente...
	inc a			;be83
	cp 006h		;be84   ; ...de los seis, en redondo
	jr c,L_BE89		;be86
	xor a			;be88
L_BE89:
	ld (hl),a			;be89
	call suma_a_a_de		;be8a
	ld a,(de)			;be8d
	ld l,c			;be8e   ; El numero de caracter por ocho: donde vive en la VRAM
	ld h,000h		;be8f
	add hl,hl			;be91
	add hl,hl			;be92
	add hl,hl			;be93
	ld de,00000h		;be94
	add hl,de			;be97
	ld bc,00008h		;be98   ; Ocho bytes: una fila de caracteres
	jp llena_tres_tercios		;be9b

; ----------------------------------------------------------------------
; DATOS tabla_BE19: Dieciocho bytes que leen 0xBDD8 del cartucho (0xBE9E),
;   0xBDE3 del cartucho (0xBEA4) y 0xBDEE del cartucho (0xBEAA), en grupos de
;   seis.
;   0xbe9e..0xbeb0  (18 bytes)
DATA_tabla_BE19:
	defb 070h,050h,040h,000h,040h,050h	; be9e
	defb 0f0h,0b0h,0a0h,000h,0a0h,0b0h	; bea4
	defb 090h,080h,060h,000h,060h,080h	; beaa

; ======================================================================
; CODIGO 0xbeb0..0xbee7  (55 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Y SIETE CASILLAS QUE CAMBIAN DE CARACTER
; El otro truco del fondo: siete fichas de ocho bytes en 0xE710, cada una
; con la direccion de VRAM de una casilla del mapa. Cada tantos cuadros se
; le escribe encima otro caracter de la lista 0xF0, 0xF2, 0xF4, 0xF2, y el
; de debajo -0x20 bytes mas alla- el siguiente. Dos casillas por ficha, y
; ni un objeto de por medio.
; ----------------------------------------------------------------------
anima_las_siete_casillas:		; Siete fichas de ocho bytes en 0xC710, cada una con su casilla del mapa
	ld b,007h		;beb0   ; Siete fichas
	ld hl,0c710h		;beb2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_BEB5:
	push bc			;beb5
	push hl			;beb6
	call anima_una_casilla		;beb7
	pop hl			;beba
	pop bc			;bebb
	ld de,00008h		;bebc   ; Ocho bytes por ficha
	add hl,de			;bebf
	djnz L_BEB5		;bec0
	ret			;bec2
anima_una_casilla:		; Escribe en su casilla el caracter que toque, y en la de debajo el siguiente
	dec (hl)			;bec3   ; Los cuadros que le quedan
	ret nz			;bec4
	inc hl			;bec5
	ld a,(hl)			;bec6   ; Recargados desde el byte de al lado
	dec hl			;bec7
	ld (hl),a			;bec8
	inc hl			;bec9
	inc hl			;beca
	ld a,(hl)			;becb   ; El dibujo siguiente, de cuatro en redondo
	inc a			;becc
	and 003h		;becd
	ld (hl),a			;becf
	ld de,0bee7h		;bed0   ; La lista de 0xBEE7
	call suma_a_a_de		;bed3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;bed6
	inc hl			;bed7
	ld e,(hl)			;bed8   ; La direccion de VRAM de su casilla
	inc hl			;bed9
	ld d,(hl)			;beda
	ex de,hl			;bedb
	call 0004dh		;bedc   ; BIOS WRTVRM - Writes data in VRAM
	ld de,00020h		;bedf   ; Y 0x20 mas alla, la de debajo
	add hl,de			;bee2
	inc a			;bee3
	jp 0004dh		;bee4   ; BIOS WRTVRM - Writes data in VRAM

; ----------------------------------------------------------------------
; DATOS tabla_BE62: Cuatro bytes (0xF0, 0xF2, 0xF4, 0xF2) que lee 0xBED0 con
;   `ld de,0xBEE7`.
;   0xbee7..0xbeeb  (4 bytes)
DATA_tabla_BE62:
	defb 0f0h,0f2h,0f4h,0f2h	; bee7

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final del banco 3: donde el cartucho rellena
;   con 0xFF (0xBE66-0xBF7B) y lleva su marca de Konami
;   0xbeeb..0xc000  (277 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; beeb  ................	DISCO: datos distintos del cartucho (datos relleno) (desde 0xBEEB, 277 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; befb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf0b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf1b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf2b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf3b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf4b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf5b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf6b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf7b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf8b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf9b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfbb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfcb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfdb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfeb  ................
	defb 000h,000h,000h,000h,000h	; bffb
