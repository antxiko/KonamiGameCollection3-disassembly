; ==========================================================================
; Konami Game Collection - vol3 - juego_j4 (se ejecuta en 0x4000)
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
L_4E34:	equ 0x04e34
L_55F2:	equ 0x055f2
L_5F83:	equ 0x05f83
L_8560:	equ 0x08560

; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l4f11h:	equ 0x04f11
l685bh:	equ 0x0685b
l7084h:	equ 0x07084
l7631h:	equ 0x07631
l8a06h:	equ 0x08a06
l8c11h:	equ 0x08c11
l92dfh:	equ 0x092df

; ======================================================================
; CODIGO 0x4000..0x40a0  (160 bytes)
; ======================================================================


L_4000:
	jp arranca_disco		;4000   ; DISCO: donde el cartucho lleva su cabecera ("AB" y su INIT), un salto a la entrada del disco (0x4017): el cargador salta a 0x4000
suma_a_a_hl:		; HL += A, con el acarreo bien puesto. La llaman 48 sitios.
	add a,l			;4003   ; HL = HL + A, arreglando H si hay acarreo.
	ld l,a			;4004
	ret nc			;4005
	inc h			;4006
	ret			;4007
suma_a_a_de:		; DE += A. La llaman 26 sitios.
	add a,e			;4008   ; DE = DE + A, lo mismo.
	ld e,a			;4009
	ret nc			;400a
	inc d			;400b
	ret			;400c

; ----------------------------------------------------------------------
; EL DESPACHADOR DE KONAMI
; ----------------------------------------------------------------------
despachador:		; El despachador de Konami: la tabla de destinos va PEGADA detras del `call`.
	pop hl			;400d   ; `pop hl` saca la direccion de RETORNO, que es donde empieza la tabla.
	add a,a			;400e   ; Cada entrada son dos bytes, asi que el indice se dobla.
	call suma_a_a_hl		;400f
	ld e,(hl)			;4012   ; DISCO: 552 bytes distintos del cartucho, con bytes de mas o de menos (tras despachador) | La palabra de la tabla es el destino...
	inc hl			;4013
	ld d,(hl)			;4014
	ex de,hl			;4015
	jp (hl)			;4016   ; ...y aqui se salta. Quien llama NO vuelve: la tabla se come el retorno.
arranca_disco:		; pila en 0xD1F0, el error de disco y la interrupcion (0x440 a 0xD300); escribe `jp 0x404B` en 0x0200 de la RAM de la pagina 0 (WRSLT, ranura de 0xF341) y salta alli por CALSLT: desde ahi, la pagina 0 es RAM
	di			;4017
	ld sp,0d1f0h		;4018   ; pila bajo 0xD1F0
	call L_408A		;401b   ; el error de disco
	call carga_interrupcion		;401e   ; la interrupcion, del sector 0x440 a 0xD300
	ld hl,00200h		;4021   ; 0x0200 de la RAM de la pagina 0...
	ld a,(0f341h)		;4024
	ld e,0c3h		;4027   ; ...0xC3 (jp)
	call 00014h		;4029   ; BIOS WRSLT - Writes a value to an address in another slot | WRSLT
	inc hl			;402c
	ld a,(0f341h)		;402d
	ld de,arranca_sin_bios		;4030   ; ...0x404B
	push de			;4033
	call 00014h		;4034   ; BIOS WRSLT - Writes a value to an address in another slot | el byte bajo
	pop de			;4037
	ld e,d			;4038
	inc hl			;4039
	ld a,(0f341h)		;403a
	call 00014h		;403d   ; BIOS WRSLT - Writes a value to an address in another slot | y el alto
	ld iy,(0f340h)		;4040
	ld ix,00200h		;4044
	call 0001ch		;4048   ; BIOS CALSLT - Executes inter-slot call
arranca_sin_bios:		; ya con RAM en la pagina 0: interrupcion en 0x0038 = jp 0xD300, la RAM del juego (0xC000-0xCFFF) a cero y las marcas de dentro
	di			;404b   ; sin interrupciones
	im 1		;404c
	ld sp,0d1f0h		;404e   ; pila bajo 0xD1F0
	ld a,0c3h		;4051   ; 0x0038 = jp...
	ld (00038h),a		;4053
	ld hl,0d300h		;4056   ; ...0xD300
	ld (00039h),hl		;4059
	ld hl,0c000h		;405c   ; 0xC000-0xCFFF a cero
	ld de,0c001h		;405f
	ld bc,00fffh		;4062
	ld (hl),000h		;4065
	ldir		;4067
	xor a			;4069   ; 0xD1F8 = 0: no se esta leyendo el disco
	ld (0d1f8h),a		;406a
	inc a			;406d
	ld (0c005h),a		;406e
	ld (0d1f5h),a		;4071   ; 0xD1F5 y 0xC006 a 1: el cerrojo puesto mientras se arranca.
	ld (0c006h),a		;4074
	call carga_sonido		;4077
	call arranca_la_maquina		;407a
	xor a			;407d
	ld (0c005h),a		;407e
	ld (0d1f5h),a		;4081
	call 0d3c0h		;4084
	ei			;4087
L_4088:
	jr L_4088		;4088
L_408A:
	ld hl,0d1fah		;408a
	ld (0f323h),hl		;408d
	ld hl,error_disco		;4090
	ld (0d1fah),hl		;4093
	ret			;4096
error_disco:		; el error de disco: C = 1 (reintentar) salvo con el codigo 0 o 1
	ld a,c			;4097
	and 0feh		;4098   ; sin el bit 0
	ld c,001h		;409a   ; reintentar...
	ret nz			;409c
	ld c,000h		;409d   ; ...o no
	ret			;409f

; ----------------------------------------------------------------------
; DATOS salta_sonido: `jp 0xAC00`: un salto a la peticion del motor de sonido
;   del disco (nem_sonido); ningun modulo del disco lo nombra
;   0x40a0..0x40a3  (3 bytes)
DATA_salta_sonido:
	defb 0c3h,000h,0ach	; 40a0

; ======================================================================
; CODIGO 0x40a3..0x4152  (175 bytes)
; ======================================================================


carga_guion_de_fase:		; el guion de la fase (0xC061): el sector 0x447 + fase, a 0x3800
	ld de,03800h		;40a3   ; a 0x3800
	ld c,01ah		;40a6
	call bdos		;40a8
	ld a,(0c061h)		;40ab   ; la fase
	ld de,00447h		;40ae   ; el sector 0x447...
	call suma_a_a_de		;40b1   ; ...+ la fase
	ld hl,00100h		;40b4   ; un sector
	ld c,02fh		;40b7
	call bdos		;40b9
	ret			;40bc
carga_interrupcion:		; el sector 0x440 a 0xD300: la interrupcion y las rutinas de la BIOS
	ld de,0d300h		;40bd   ; a 0xD300
	ld c,01ah		;40c0
	call bdos		;40c2
	ld de,00440h		;40c5   ; el sector 0x440
	ld hl,00100h		;40c8   ; uno
	ld c,02fh		;40cb
	call bdos		;40cd
	ret			;40d0
carga_final:		; tras pedir el sonido 0xCD: la musica de 0x41C a 0xBC00 y los graficos de 0x354 (cuatro sectores) a 0x0200
	call L_41EB		;40d1   ; pide el sonido 0xCD y espera una interrupcion (0x41EB)
	ld de,0bc00h		;40d4   ; a 0xBC00
	ld c,01ah		;40d7
	call bdos		;40d9
	ld de,0041ch		;40dc   ; dos sectores desde 0x41C
	ld hl,00200h		;40df
	ld c,02fh		;40e2
	call bdos		;40e4
	ld de,00200h		;40e7   ; a 0x0200
	ld c,01ah		;40ea
	call bdos		;40ec
	ld de,00354h		;40ef   ; cuatro sectores desde 0x354
	ld hl,00400h		;40f2
	ld c,02fh		;40f5
	call bdos		;40f7
	ret			;40fa
carga_graficos_330:		; 0x1B sectores desde 0x330 a 0x0200
	ld de,00200h		;40fb   ; a 0x0200
	ld c,01ah		;40fe
	call bdos		;4100
	ld de,00330h		;4103   ; desde 0x330
	ld hl,01b00h		;4106   ; 0x1B sectores
	ld c,02fh		;4109
	call bdos		;410b
	ret			;410e
carga_graficos_370:		; 0x18 sectores desde 0x370 a 0x0200
	ld de,00200h		;410f   ; a 0x0200
	ld c,01ah		;4112
	call bdos		;4114
	ld de,00370h		;4117   ; desde 0x370
	ld hl,01800h		;411a   ; 0x18 sectores
	ld c,02fh		;411d
	call bdos		;411f
	ret			;4122
carga_fase:		; tras pedir el sonido 0xCD: la musica de la fase y, de la fase 3 a la 8, su codigo a 0x9800 por la tabla de 0x4152
	call L_41EB		;4123   ; pide el sonido 0xCD y espera una interrupcion (0x41EB)
	call carga_musica		;4126   ; la musica de la fase
	ld a,(0c061h)		;4129   ; la fase
	cp 009h		;412c   ; de la 9 en adelante...
	ret nc			;412e   ; ...nada mas
	sub 003h		;412f   ; menos 3...
	ret c			;4131   ; ...de la 1 a la 2, nada mas
	push af			;4132
	ld de,09800h		;4133   ; a 0x9800
	ld c,01ah		;4136
	call bdos		;4138
	pop af			;413b
	ld c,a			;413c
	add a,a			;413d
	add a,c			;413e
	ld hl,04152h		;413f   ; tres bytes por fase: sector y cuantos
	call suma_a_a_hl		;4142
	ld e,(hl)			;4145
	inc hl			;4146
	ld d,(hl)			;4147
	inc hl			;4148
	ld h,(hl)			;4149
	ld l,000h		;414a
	ld c,02fh		;414c
	call bdos		;414e
	ret			;4151

; ----------------------------------------------------------------------
; DATOS tabla_codigo_de_fase: el codigo de fase que 0x4123 lee a 0x9800 para
;   las fases 3 a 8 (0xC061 - 3): tres bytes por fase, el sector y cuantos:
;   0x394 x4, 0x398 x4, 0x39C x8, 0x3A4 x8, 0x3AC x4, 0x3B0 x8 (los modulos
;   nem_394 a nem_3b0)
;   0x4152..0x4164  (18 bytes)
DATA_tabla_codigo_de_fase:
	defb 094h,003h,004h,098h,003h,004h,09ch,003h,008h,0a4h,003h,008h,0ach,003h,004h,0b0h	; 4152  ................
	defb 003h,008h	; 4162

; ======================================================================
; CODIGO 0x4164..0x4188  (36 bytes)
; ======================================================================


carga_musica:		; la musica de la fase (de la 9 en adelante, la 9) a 0xBC00: dos sectores desde el de la tabla de 0x4186
	ld de,0bc00h		;4164   ; a 0xBC00
	ld c,01ah		;4167
	call bdos		;4169
	ld a,(0c061h)		;416c   ; la fase...
	cp 009h		;416f   ; ...como mucho la 9
	jr c,L_4175		;4171
	ld a,009h		;4173
L_4175:
	add a,a			;4175
	ld hl,04186h		;4176   ; la tabla (0x4186 + 2 x fase)
	call suma_a_a_hl		;4179
	ld e,(hl)			;417c
	inc hl			;417d
	ld d,(hl)			;417e
	ld hl,00200h		;417f   ; dos sectores
	ld c,02fh		;4182
	call bdos		;4184
	ret			;4187

; ----------------------------------------------------------------------
; DATOS tabla_musica_de_fase: el sector de la musica de cada fase (1 a 9), dos
;   sectores a 0xBC00, que lee 0x4164 en 0x4186 + 2 x fase (de la 9 en
;   adelante, la 9): 0x408, 0x40A, 0x40C, 0x40E, 0x410, 0x412, 0x414, 0x416,
;   0x418
;   0x4188..0x419a  (18 bytes)
DATA_tabla_musica_de_fase:
	defb 008h,004h,00ah,004h,00ch,004h,00eh,004h,010h,004h,012h,004h,014h,004h,016h,004h	; 4188  ................
	defb 018h,004h	; 4198

; ======================================================================
; CODIGO 0x419a..0x42b9  (287 bytes)
; ======================================================================


carga_sonido:		; el motor de sonido: 8 sectores desde 0x400 a 0xAC00
	ld de,0ac00h		;419a   ; a 0xAC00
	ld c,01ah		;419d
	call bdos		;419f
	ld de,00400h		;41a2   ; desde 0x400
	ld hl,00800h		;41a5   ; ocho sectores
	ld c,02fh		;41a8
	call bdos		;41aa
	ret			;41ad
L_41AE:
	call L_41EB		;41ae
carga_ultima:		; la musica de 0x41A, 0x11 sectores de graficos desde 0x358 a 0x0200 y el codigo de 0x390 a 0x9800
	ld de,0bc00h		;41b1   ; a 0xBC00
	ld c,01ah		;41b4
	call bdos		;41b6
	ld de,0041ah		;41b9   ; desde 0x41A
	ld hl,00200h		;41bc
	ld c,02fh		;41bf
	call bdos		;41c1
	ld de,00200h		;41c4   ; a 0x0200
	ld c,01ah		;41c7
	call bdos		;41c9
	ld de,00358h		;41cc   ; 0x11 sectores desde 0x358
	ld hl,01100h		;41cf
	ld c,02fh		;41d2
	call bdos		;41d4
	ld de,09800h		;41d7   ; a 0x9800
	ld c,01ah		;41da
	call bdos		;41dc
	ld de,00390h		;41df   ; cuatro sectores desde 0x390
	ld hl,00400h		;41e2
	ld c,02fh		;41e5
	call bdos		;41e7
	ret			;41ea
L_41EB:
	ld a,0cdh		;41eb
	call 0ac00h		;41ed
	xor a			;41f0
	ld (0d1f9h),a		;41f1
L_41F4:
	ld a,(0d1f9h)		;41f4
	and a			;41f7
	jr z,L_41F4		;41f8
	ret			;41fa
bdos:		; la BDOS con 0xD1F8 = 1 mientras dura (la interrupcion solo llama al H.TIMI del disco)
	ld a,001h		;41fb   ; 0xD1F8 = 1: leyendo
	ld (0d1f8h),a		;41fd
	call 0f37dh		;4200   ; la BDOS
	xor a			;4203   ; 0xD1F8 = 0
	ld (0d1f8h),a		;4204
	ret			;4207
L_4208:
	ld a,001h		;4208
	ld (0c12ah),a		;420a
	ret			;420d
L_420E:
	xor a			;420e
	ld (0c151h),a		;420f
	ld (0c107h),a		;4212
	call carga_fase		;4215
	call carga_graficos_330		;4218
	call carga_los_graficos_de_la_fase		;421b
	call escribe_los_rotulos		;421e
	xor a			;4221
	ld (0c071h),a		;4222
	ld (0c12ah),a		;4225   ; 0xC12A a cero: la cuenta de mejoras
	ld hl,00000h		;4228   ; 0xC108, 0xC063 y 0xC127 a cero de dos en dos bytes
	ld (0c108h),hl		;422b
	ld (0c063h),hl		;422e
	ld (0c127h),hl		;4231
	ld hl,0c300h		;4234   ; Los 0x900 bytes de la tabla de objetos, a cero
	ld de,0c301h		;4237
	ld bc,008ffh		;423a
	ld (hl),000h		;423d
	ldir		;423f
	call carga_graficos_370		;4241   ; DISCO: 11 bytes distintos del cartucho, con bytes de mas o de menos (tras arranca_la_partida)
	call carga_los_datos_de_la_fase		;4244   ; Y los datos de la fase que toque
	jp arranca_el_desplazamiento		;4247
monta_la_fase_que_toque:		; NO sube la fase: con 0xC061 a cero la pone a uno, y de la novena en adelante la cambia por la que diga la tabla de 0x42B9; luego la monta
	ld hl,0c061h		;424a
	ld a,(hl)			;424d   ; Con la fase a cero, se arranca por la primera
	and a			;424e
	jr nz,L_4253		;424f
	ld (hl),001h		;4251
L_4253:
	ld a,(hl)			;4253
	sub 009h		;4254   ; Por debajo de la nueve la fase se monta tal cual
	jr c,L_426F		;4256   ; DISCO: 36 bytes distintos del cartucho, con bytes de mas o de menos (tras monta_la_fase_que_toque)
	ld de,042b9h		;4258   ; La tabla de 0x42B9, indexada por la fase menos nueve: solo tiene cuatro entradas
	call suma_a_a_de		;425b
	ld a,(de)			;425e
	ld (0c061h),a		;425f
	xor a			;4262   ; Y la cuenta de mejoras y el marcador de la fase, a cero
	ld (0c071h),a		;4263
	ld (0c107h),a		;4266
	ld hl,00000h		;4269
	ld (0c063h),hl		;426c
L_426F:
	call carga_fase		;426f
arranca_la_fase:		; Borra los 0xE00 bytes de 0xC100, apaga los 128 sprites, carga los datos de la fase y espera 0x3C cuadros
	call carga_los_graficos_de_la_fase		;4272
	ld hl,0c100h		;4275   ; Los 0xE00 bytes de 0xC100 en adelante, a cero
	ld de,0c101h		;4278
	ld bc,00dffh		;427b
	ld (hl),000h		;427e
	ldir		;4280
	ld hl,0cc80h		;4282   ; DISCO: 52 bytes distintos del cartucho, con bytes de mas o de menos (tras arranca_la_fase) | 0xE0 en las 128 Y del buffer de sprites: ninguno se dibuja
	ld de,0cc81h		;4285
	ld (hl),0e0h		;4288
	ld c,07fh		;428a
	ldir		;428c
	call carga_los_datos_de_la_fase		;428e
	call dificultad_de_la_fase		;4291
	ld bc,00010h		;4294   ; Dieciseis bytes de 0x42BD a 0xC200
	ld de,0c200h		;4297
	ld hl,042bdh		;429a
	ldir		;429d
	call marca_si_hay_dos_jugadores		;429f
	ld a,03ch		;42a2   ; 0x3C cuadros de espera antes de empezar
	ld (0c10fh),a		;42a4
	call carga_graficos_370		;42a7
	jp arranca_el_desplazamiento		;42aa
marca_si_hay_dos_jugadores:		; 0xC130 a uno si 0xC06B no esta a cero
	ld a,(0c06bh)		;42ad
	or a			;42b0
	jr z,L_42B5		;42b1
	ld a,001h		;42b3
L_42B5:
	ld (0c130h),a		;42b5
	ret			;42b8

; ----------------------------------------------------------------------
; DATOS fases_por_ronda: Solo CUATRO bytes utiles, de 0x42B9 a 0x42BC: 0x03,
;   0x04, 0x05 y 0x08. Los indexa 0x4137 del cartucho con `ld de,0x42B9` +
;   0x4008 y el indice es (0xE061 menos 9), asi que dicen por que fase se
;   sigue despues de la 9, la 10, la 11 y la 12. NO hay una quinta entrada: el
;   byte de 0x42BD ya es el primero de los DIECISEIS que 0x416D del cartucho
;   copia a 0xE200 (la ficha con la que arranca la nave).
;   0x42b9..0x42cd  (20 bytes)
DATA_fases_por_ronda:
	defb 003h,004h,005h,008h	; 42b9
	defb 001h,000h,000h,000h	; 42bd
	defb 04ah,000h,050h,000h	; 42c1
	defb 008h,000h,008h,000h	; 42c5
	defb 002h,000h,000h,000h	; 42c9

; ======================================================================
; CODIGO 0x42cd..0x4340  (115 bytes)
; ======================================================================


dificultad_de_la_fase:		; 0xC111 sale de la ronda por cuatro mas la fase, topado en 0x0F; pasada la novena, de 0xC066
	ld a,(0c061h)		;42cd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 009h		;42d0   ; De la novena en adelante, la dificultad la manda 0xC066
	jr nc,L_42E6		;42d2
	dec a			;42d4
	ld b,a			;42d5
	ld a,(0c06ah)		;42d6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La ronda por cuatro
	add a,a			;42d9
	add a,a			;42da
	add a,b			;42db
	cp 00fh		;42dc   ; Topada en 0x0F
	jr c,L_42E2		;42de
	ld a,00fh		;42e0
L_42E2:
	ld (0c111h),a		;42e2   ; DISCO: 45 bytes distintos del cartucho, con bytes de mas o de menos (tras dificultad_de_la_fase)
	ret			;42e5
L_42E6:
	ld a,(0c066h)		;42e6
	ld (0c111h),a		;42e9
	ret			;42ec
carga_los_datos_de_la_fase:		; Seis bytes de la tabla de 0x456C a 0xC101 -donde empieza y donde acaba el guion del mapa-, y de la de 0x433E el punto de control con el que se compara el marcador
	ld a,(0c061h)		;42ed
	add a,a			;42f0   ; Por seis: seis bytes por fase
	ld c,a			;42f1
	add a,a			;42f2
	add a,c			;42f3
	ld hl,0456ch		;42f4
	call suma_a_a_hl		;42f7
	ld de,0c101h		;42fa   ; A 0xC101
	ld bc,00006h		;42fd
	ldir		;4300
	ld a,(0c061h)		;4302
	ld hl,0433eh		;4305   ; La otra tabla, la de los puntos de control
	call dame_palabra		;4308
	ld hl,(0c063h)		;430b
	call 0d360h		;430e
	jr nc,pon_los_contadores_de_la_fase		;4311
	ld de,00020h		;4313
pon_los_contadores_de_la_fase:		; Deja a cero la docena de contadores de la fase, 0xC062 a uno y 0xC129 a 0x40
	ld (0c063h),de		;4316   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La distancia con la que arranca la fase
	xor a			;431a
	ld (0c150h),a		;431b
	ld (0c151h),a		;431e
	ld (0c065h),a		;4321
	ld (0c155h),a		;4324
	ld (0c113h),a		;4327
	ld (0c10ah),a		;432a
	ld (0c044h),a		;432d
	ld (0c114h),a		;4330
	ld (0c126h),a		;4333
	inc a			;4336   ; 0xC062 a uno
	ld (0c062h),a		;4337
	ld a,040h		;433a   ; 0xC129 arranca en 0x40
	ld (0c129h),a		;433c
	ret			;433f

; ----------------------------------------------------------------------
; DATOS puntos_de_control_4340: parte (0x4214-0x422A del cartucho) de
;   puntos_de_control: ONCE palabras, de 0x4340 a 0x4356: el PUNTO DE CONTROL
;   de cada fase. La lee 0x41DB del cartucho con `ld hl,0x4212 del cartucho` y
;   0x484F, que suma DOS VECES la fase, asi que la fase 1 lee la de 0x4340 y
;   la 11 la de 0x4354. Al montar la fase, 0x41E1 del cartucho compara la
;   distancia ya recorrida con este numero; si la habias pasado, la fase
;   vuelve a arrancar justo ahi, y si no, en 0x20. Son 0xF8, 0x100, 0xF2,
;   0x100, 0x100, 0x100, 0xF8, 0x100, 0x100, 0x100 y 0x100. OJO: LA FASE 12 SE
;   SALE DE LA TABLA. Su lectura cae en 0x4356, que son los dos primeros bytes
;   del `call 0x50FA` de 0x4356, y le da 0xBACD del cartucho = 47821; como la
;   distancia nunca llega ni de lejos, la fase 12 siempre arranca en 0x20.
;   0x4340..0x4356  (22 bytes)
DATA_puntos_de_control_4340:
	defb 0f8h,000h,000h,001h,0f2h,000h,000h,001h,000h,001h,000h,001h,0f8h,000h,000h,001h	; 4340  ................
	defb 000h,001h,000h,001h,000h,001h	; 4350

; ======================================================================
; CODIGO 0x4356..0x439e  (72 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LOS GRAFICOS DE CADA FASE
; El cartucho no guarda las pantallas dibujadas: guarda bloques comprimidos
; en los bancos 4, 5 y 6, y al empezar una fase los descomprime a la VRAM.
; Con los graficos ya puestos, 0x441B fabrica ADEMAS los caracteres al
; reves: 0x43F2 del cartucho le da la vuelta a los bits de cada byte -espejo
; horizontal- y 0x43C6 del cartucho le da la vuelta al orden de los ocho bytes -espejo
; vertical-. Asi un dibujo y su reflejo ocupan un solo bloque en la ROM.
; ----------------------------------------------------------------------
carga_los_graficos_de_la_fase:		; Mete los bancos 4, 5 y 6, descomprime lo que le toca a la fase y devuelve el reparto de siempre
	call carga_la_fuente_de_la_fase		;4356
	call carga_los_caracteres_de_la_fase		;4359   ; DISCO: 24 bytes distintos del cartucho, con bytes de mas o de menos (tras carga_los_graficos_de_la_fase)
	ld hl,01800h		;435c   ; El bloque de 0x261F a la VRAM 0x1800: los patrones de sprite
	ld de,0261fh		;435f
	call descomprime		;4362
	ld a,(0c061h)		;4365   ; La fase por seis: dos grupos de tres bytes en la tabla de 0x4398
	add a,a			;4368
	ld b,a			;4369
	add a,a			;436a
	add a,b			;436b
	ld hl,04398h		;436c
	call suma_a_a_hl		;436f
	ld b,002h		;4372   ; Dos bloques por fase
descomprime_los_dos_bloques:		; Por cada grupo: el origen en DE y, en C, el caracter donde empieza; la VRAM sale de C por ocho mas 0x1800
	push bc			;4374
	ld e,(hl)			;4375
	inc hl			;4376
	ld d,(hl)			;4377
	inc hl			;4378
	ld c,(hl)			;4379   ; El tercer byte es el caracter donde empieza
	inc hl			;437a
	push hl			;437b
	ld l,c			;437c   ; Por ocho: cada caracter son ocho bytes
	ld h,000h		;437d
	add hl,hl			;437f
	add hl,hl			;4380
	add hl,hl			;4381
	ld bc,01800h		;4382   ; Y desde la VRAM 0x1800
	add hl,bc			;4385
	call descomprime		;4386
	pop hl			;4389   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop bc			;438a
	djnz descomprime_los_dos_bloques		;438b
	ld a,(0c061h)		;438d
	cp 005h		;4390   ; La fase 5 lleva ademas el bloque de 0x2F2F en la VRAM 0x1D00
	jr nz,L_439D		;4392
	ld hl,01d00h		;4394
	ld de,02f2fh		;4397   ; DISCO: 128 bytes distintos del cartucho, con bytes de mas o de menos (tras descomprime_los_dos_bloques)
	call descomprime		;439a
L_439D:
	ret			;439d

; ----------------------------------------------------------------------
; DATOS graficos_por_fase: seis bytes por fase, dos grupos de (origen del
;   bloque comprimido, indice del caracter): los del cartucho (p00:42B3), con
;   los origenes en la RAM de 0x0200 en adelante, donde este disco lee los
;   graficos de la fase
;   0x439e..0x43e6  (72 bytes)
DATA_graficos_por_fase:
	defb 0afh,02dh,0bch,0f0h,029h,0cch,0afh,02dh,0bch,0f0h,029h,0cch,082h,02bh,0dch,02eh	; 439e  .-..)..-..)..+..
	defb 02eh,0bch,02eh,02eh,0bch,0f0h,029h,0cch,02eh,02eh,0bch,09ch,02fh,0cch,02eh,02eh	; 43ae  ......)...../...
	defb 0bch,0f0h,029h,0cch,08bh,02ch,0dch,0afh,02dh,0bch,0afh,02dh,0bch,0f0h,029h,0cch	; 43be  ..)..,..-..-..).
	defb 0a2h,02eh,0e0h,0e6h,043h,0ffh,0a2h,02eh,0e0h,0e6h,043h,0ffh,0a2h,02eh,0e0h,0e6h	; 43ce  ....C.....C.....
	defb 043h,0ffh,0a2h,02eh,0e0h,0e6h,043h,0ffh	; 43de  C.....C.

; ----------------------------------------------------------------------
; DATOS bloque_vacio: un solo 0x00: el flujo vacio de las fases sin segundo
;   bloque (p00:42FB del cartucho)
;   0x43e6..0x43e7  (1 bytes)
DATA_bloque_vacio:
	defb 000h	; 43e6

; ======================================================================
; CODIGO 0x43e7..0x4572  (395 bytes)
; ======================================================================


carga_los_caracteres_de_la_fase:		; Las fichas de 0x317D y las que le tocan a la fase, y ademas las dos tandas de espejos
	ld ix,0317dh		;43e7   ; Las fichas de 0x317D: las que llevan todas las fases
	call carga_fichas		;43eb
	ld a,(0c061h)		;43ee
	ld hl,03133h		;43f1   ; Y la tabla de 0x3133, indexada por la fase
	call dame_palabra		;43f4
	push de			;43f7
	pop ix		;43f8
	call carga_fichas		;43fa
	xor a			;43fd
	ld (0c100h),a		;43fe   ; 0xC100 a cero: la tanda que se voltea por bits
	ld hl,0314bh		;4401
	call recorre_las_fichas		;4404
	ld hl,0c100h		;4407
	inc (hl)			;440a   ; Y a uno: la que se voltea por bytes
	ld hl,03163h		;440b
	call recorre_las_fichas		;440e
	ret			;4411
recorre_las_fichas:		; Saca de la tabla de HL la lista que le toca a la fase y la recorre
	ld a,(0c061h)		;4412
	call dame_palabra		;4415
	push de			;4418
	pop ix		;4419
monta_un_espejo:		; Por cada ficha de cuatro bytes: la desdobla, le da la vuelta y la sube a los tercios que digan sus bits
	ld a,(ix+000h)		;441b   ; El primer byte a cero acaba la lista
	and a			;441e
	ret z			;441f
	ld l,(ix+003h)		;4420   ; El cuarto byte es el caracter; por ocho, los bytes que ocupa
	ld h,000h		;4423
	add hl,hl			;4425
	add hl,hl			;4426
	add hl,hl			;4427
	ld (0c101h),hl		;4428   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call baja_el_caracter_a_la_ram		;442b
	ld a,(0c100h)		;442e   ; 0xC100 dice de que espejo se trata
	and a			;4431
	push af			;4432
	call z,voltea_los_bits		;4433   ; A cero, el espejo por bits: horizontal
	pop af			;4436
	call nz,voltea_los_bytes		;4437   ; Y a uno, el de bytes: vertical
	call sube_el_espejo		;443a
	ld de,00004h		;443d   ; Cuatro bytes por ficha
	add ix,de		;4440
	jr monta_un_espejo		;4442
carga_fichas:		; Recorre fichas de seis bytes y le pasa a 0x4A2B los patrones y los colores de cada una.
	ld a,(ix+000h)		;4444
	and a			;4447
	ret z			;4448
	rra			;4449   ; Bit 0: el tercer tercio, en la VRAM 0x1000
	ld de,01000h		;444a
	call c,descomprime_patrones_y_colores		;444d
	bit 1,(ix+000h)		;4450   ; Bit 1: el de en medio, en la 0x0800
	ld de,00800h		;4454
	call nz,descomprime_patrones_y_colores		;4457
	bit 2,(ix+000h)		;445a   ; Y bit 2: el primero, en la 0x0000
	ld de,00000h		;445e
	call nz,descomprime_patrones_y_colores		;4461
	ld de,00006h		;4464   ; Seis bytes por ficha
	add ix,de		;4467
	jr carga_fichas		;4469
descomprime_patrones_y_colores:		; El caracter por ocho mas el tercio: los patrones van 0x2000 mas arriba y los colores a pelo
	ld l,(ix+003h)		;446b   ; El caracter por ocho, mas el tercio que toque
	ld h,000h		;446e
	add hl,hl			;4470
	add hl,hl			;4471
	add hl,hl			;4472
	add hl,de			;4473
	push hl			;4474
	ld de,02000h		;4475   ; Los patrones viven 0x2000 por encima de los colores
	add hl,de			;4478
	ld e,(ix+001h)		;4479   ; El puntero de los patrones, en la ficha
	ld d,(ix+002h)		;447c
	push ix		;447f
	call descomprime		;4481
	pop ix		;4484
	pop hl			;4486
	ld de,00000h		;4487
	add hl,de			;448a
	ld e,(ix+004h)		;448b   ; Y el de los colores, tres bytes mas alla
	ld d,(ix+005h)		;448e
	push ix		;4491
	call descomprime		;4493
	pop ix		;4496   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;4498
voltea_los_bytes:		; Espejo VERTICAL: cambia el orden de los ocho bytes del caracter, en los dos buffers de 0xC300 y 0xC700
	ld hl,0c300h		;4499   ; El buffer de patrones...
	ld de,0c307h		;449c
	call L_44A8		;449f
	ld hl,0c700h		;44a2   ; ...y el de colores
	ld de,0c707h		;44a5
L_44A8:
	exx			;44a8
	ld b,(ix+003h)		;44a9   ; Tantos caracteres como diga la ficha
L_44AC:
	exx			;44ac
	ld b,004h		;44ad   ; Cuatro cambios: los ocho bytes al reves
cambia_ocho_bytes:		; Los ocho bytes del caracter, cambiados de dos en dos hacia dentro: eso es el espejo vertical
	ld c,(hl)			;44af   ; Uno sube y el otro baja
	ld a,(de)			;44b0
	ld (hl),a			;44b1
	ld a,c			;44b2
	ld (de),a			;44b3
	inc hl			;44b4
	dec de			;44b5
	djnz cambia_ocho_bytes		;44b6
	inc hl			;44b8   ; Cuatro mas: el caracter siguiente
	inc hl			;44b9
	inc hl			;44ba
	inc hl			;44bb
	ld a,00ch		;44bc   ; 0x0C: el caracter siguiente, contando hacia atras
	call suma_a_a_de		;44be
	exx			;44c1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	djnz L_44AC		;44c2
	ret			;44c4
voltea_los_bits:		; Espejo HORIZONTAL: le da la vuelta a los ocho bits de cada byte con `rr (hl)` y `adc a,a`
	ld hl,0c300h		;44c5
	ld de,(0c101h)		;44c8
L_44CC:
	ld b,008h		;44cc   ; Ocho bits por byte
L_44CE:
	rr (hl)		;44ce   ; Sale por abajo y entra por arriba: el byte al reves
	adc a,a			;44d0
	djnz L_44CE		;44d1
	ld (hl),a			;44d3
	inc hl			;44d4
	dec de			;44d5   ; Tantos bytes como diga 0xC101
	ld a,d			;44d6
	or e			;44d7
	jr nz,L_44CC		;44d8
	ret			;44da
sube_el_espejo:		; Los bits 3, 4 y 5 del segundo byte dicen a que tercios sube el caracter volteado
	bit 3,(ix+002h)		;44db   ; Bit 3: el tercer tercio
	ld de,01000h		;44df
	call nz,sube_el_espejo_a_la_vram		;44e2
	bit 4,(ix+002h)		;44e5   ; Bit 4: el de en medio
	ld de,00800h		;44e9
	call nz,sube_el_espejo_a_la_vram		;44ec
	bit 5,(ix+002h)		;44ef   ; Y bit 5: el primero
	ld de,00000h		;44f3
	ret z			;44f6
sube_el_espejo_a_la_vram:		; El caracter volteado vuelve a la VRAM: los patrones desde 0xC300 y los colores desde 0xC700
	push ix		;44f7
	ld l,(ix+001h)		;44f9   ; El segundo byte de la ficha es el caracter de destino
	ld h,000h		;44fc
	add hl,hl			;44fe   ; Por ocho, mas el tercio que traiga DE
	add hl,hl			;44ff
	add hl,hl			;4500
	add hl,de			;4501
	push hl			;4502
	ld de,02000h		;4503   ; Los patrones, 0x2000 por encima
	add hl,de			;4506
	ld de,0c300h		;4507   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld bc,(0c101h)		;450a   ; Y tantos bytes como diga 0xC101
	call L_49CF		;450e
	pop hl			;4511
	ld de,00000h		;4512   ; Los colores van a pelo, sin el 0x2000
	add hl,de			;4515
	ld de,0c700h		;4516   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld bc,(0c101h)		;4519
	call L_49CF		;451d
	pop ix		;4520
	ret			;4522
baja_el_caracter_a_la_ram:		; Se trae de la VRAM a 0xC300 y 0xC700 el caracter que hay que voltear: para hacer el espejo hay que leer lo que ya se subio
	ld bc,(0c101h)		;4523
	ld l,(ix+000h)		;4527   ; El primer byte de la ficha: el caracter de origen
	ld h,000h		;452a
	add hl,hl			;452c
	add hl,hl			;452d
	add hl,hl			;452e
	push hl			;452f
	ld de,02000h		;4530
	bit 2,(ix+002h)		;4533   ; Bit 2: el primer tercio, en 0x2000
	jr nz,L_4543		;4537
	ld d,028h		;4539   ; Bit 1: el de en medio, en 0x2800
	bit 1,(ix+002h)		;453b
	jr nz,L_4543		;453f
	ld d,030h		;4541   ; Y si no, el tercero, en 0x3000
L_4543:
	add hl,de			;4543
	ld de,0c300h		;4544   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push ix		;4547
	call 0d3a9h		;4549
	pop ix		;454c
	pop hl			;454e
	ld de,00000h		;454f
	bit 2,(ix+002h)		;4552   ; Los mismos tres tercios para los colores: 0x0000, 0x0800 y 0x1000
	jr nz,L_4562		;4556
	ld d,008h		;4558
	bit 1,(ix+002h)		;455a
	jr nz,L_4562		;455e
	ld d,010h		;4560
L_4562:
	add hl,de			;4562
	ld de,0c700h		;4563   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld bc,(0c101h)		;4566
	push ix		;456a
	call 0d3a9h		;456c
	pop ix		;456f
	ret			;4571

; ----------------------------------------------------------------------
; DATOS posiciones_de_fase: Filas de seis bytes que 0x41CA del cartucho copia
;   a 0xE101 con la base 0x4499 del cartucho, otra vez seis bytes por delante
;   de donde empieza el rango.
;   0x4572..0x45ba  (72 bytes)
DATA_posiciones_de_fase:
	defb 080h,000h,0a0h,001h,09fh,001h	; 4572
	defb 080h,000h,0a0h,001h,0cfh,001h	; 4578
	defb 0ffh,0ffh,0ffh,0ffh,09fh,001h	; 457e
	defb 080h,000h,0a0h,001h,09fh,001h	; 4584
	defb 080h,000h,0e0h,001h,0dfh,001h	; 458a
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4590
	defb 080h,000h,080h,001h,07fh,001h	; 4596
	defb 040h,000h,0c0h,001h,081h,001h	; 459c
	defb 020h,000h,000h,001h,01fh,001h	; 45a2
	defb 020h,000h,000h,001h,01fh,001h	; 45a8
	defb 020h,000h,0c0h,000h,0dfh,000h	; 45ae
	defb 020h,000h,080h,001h,09fh,001h	; 45b4

; ======================================================================
; CODIGO 0x45ba..0x4827  (621 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA PAUSA
; ----------------------------------------------------------------------
mira_la_tecla_de_pausa:		; Con la partida en marcha, mira el bit 5 de la fila 6 del teclado y, al pulsarlo, cambia entre pausa y juego
	ld a,(0c002h)		;45ba   ; DISCO: 361 bytes distintos del cartucho, con bytes de mas o de menos (tras mira_la_tecla_de_pausa) | Bit 6 de 0xC002: solo con la partida en marcha
	and 040h		;45bd
	jr z,un_cuadro_de_juego		;45bf
	ld a,(0c1d0h)		;45c1   ; Y con 0xC1D0 a cero
	and a			;45c4
	jr nz,un_cuadro_de_juego		;45c5
	ld a,006h		;45c7
	call 0d422h		;45c9   ; SNSMAT de la fila 6; el bit 5 es la tecla GRAPH
	cpl			;45cc   ; Un cpl: en el teclado lo pulsado es un cero
	and 020h		;45cd
	ld hl,0c10ch		;45cf   ; 0xC10C guarda lo de antes, para cazar la pulsacion nueva
	ld c,(hl)			;45d2
	ld (hl),a			;45d3
	xor c			;45d4   ; Lo que ha cambiado y esta puesto: acaba de bajar
	and (hl)			;45d5
	dec hl			;45d6
	jr z,L_45E8		;45d7
	inc (hl)			;45d9   ; 0xC10B cuenta las pulsaciones: par juego, impar pausa
	bit 0,(hl)		;45da
	ld de,00000h		;45dc
	jr z,L_45E4		;45df
	ld de,00101h		;45e1   ; Y en pausa, 0x0101
L_45E4:
	ld (0c047h),de		;45e4
L_45E8:
	bit 0,(hl)		;45e8
	jr z,un_cuadro_de_juego		;45ea
	ld a,(0c200h)		;45ec   ; 0xC200 en negativo: la pausa se despacha por otro lado
	and a			;45ef
	jp m,sube_los_sprites_rotando		;45f0
	call L_7FE1		;45f3   ; Tres rutinas de los bancos 2 y 3, con la partida parada
	call anima_las_opciones		;45f6
	call sube_las_fichas_de_la_nave		;45f9
	jp sube_los_sprites_rotando		;45fc
un_cuadro_de_juego:		; La tira de llamadas que hace un cuadro entero: el desplazamiento, los enemigos, los disparos, los choques y el marcador
	ld a,(0c009h)		;45ff   ; 0xC009 se copia a 0xC10D: el mando, tal como quedo
	ld (0c10dh),a		;4602
	call sube_los_sprites_rotando		;4605
	call reparte_por_la_fase		;4608
	ld a,(0c12ah)		;460b   ; Con 0xC1D0 puesto hay explosion en marcha
	and a			;460e
	ret nz			;460f
	ld a,(0c1d0h)		;4610
	and a			;4613
	call nz,09cf3h		;4614
	ld a,(0c1d1h)		;4617   ; Y con 0xC1D1 puesto, el cuadro se corta aqui
	and a			;461a
	ret nz			;461b
	call L_941D		;461c
	xor a			;461f
	ld (0c112h),a		;4620   ; 0xC112 a cero
	call corre_el_mapa_una_columna		;4623
	ld a,(0c061h)		;4626
	cp 008h		;4629
	jr nz,L_4633		;462b
	call 0991ah		;462d
	call 09944h		;4630
L_4633:
	call coloca_la_nave		;4633
	call coge_la_mejora		;4636
	call corre_las_opciones		;4639
	call corre_los_nueve_disparos		;463c
	call mira_si_se_dispara		;463f
	call sube_las_fichas_de_la_nave		;4642
	call corre_los_doce_objetos		;4645
	call suelta_los_enemigos_del_tramo		;4648
	call cae_una_piedra		;464b
	call corre_los_diez_de_e500		;464e
	call suelta_lo_que_toque		;4651
	call suelta_los_enemigos_con_columna		;4654
	call corre_los_objetos_del_fondo		;4657
	ld a,(0c061h)		;465a
	cp 005h		;465d
	call z,09800h		;465f   ; en la fase 5, el codigo de fase de 0x9800
	call suelta_los_del_fondo_con_columna		;4662
	call corre_los_cuatro_de_e800		;4665
	call despacha_el_paso_del_jefe		;4668
	call corre_la_tanda_de_enemigos		;466b
	call corre_las_cinco_piezas		;466e
	call mira_los_choques_con_el_jefe		;4671
	call dibuja_los_disparos		;4674
	call corre_los_cuatro_de_e800_y_ea80		;4677
	call corre_los_de_e780_y_ea00		;467a
	call apunta_las_casillas_de_las_cinco		;467d
	call despacha_el_paso_del_jefe_2		;4680
	call pinta_los_del_fondo_o_el_banco3		;4683
	call dibuja_las_cinco		;4686
	ld a,(0c061h)		;4689
	cp 005h		;468c
	call z,09aech		;468e
	call corre_la_nave		;4691
	call borra_los_disparos		;4694
	call apunta_las_casillas_de_todos		;4697
	call corre_los_sprites		;469a
	call parpadea_dos_caracteres		;469d
	call sube_la_pantalla		;46a0
	call pinta_todo_lo_del_cuadro		;46a3
	ld a,(0c003h)		;46a6   ; Uno de cada ocho cuadros
	and 007h		;46a9
	dec a			;46ab
	ret nz			;46ac
	jp pinta_los_marcadores		;46ad   ; ...toca refrescar el marcador
arranca_el_desplazamiento:		; Retrasa 0x20 el marcador de distancia y deja el puntero de pantalla en 0xCD00, con 0x20 pasos por dar
	xor a			;46b0
	ld (0cc04h),a		;46b1   ; 0xCC04 a cero
	ld hl,(0c063h)		;46b4   ; 0x20 menos en la distancia recorrida
	ld de,00020h		;46b7
	sbc hl,de		;46ba
	ld (0c063h),hl		;46bc
	ld hl,0cd00h		;46bf   ; 0xCD00: por donde empieza a leer la pantalla
	ld (0cc00h),hl		;46c2
	ld b,020h		;46c5   ; Treinta y dos pasos
da_los_pasos_del_scroll:		; B pasos de desplazamiento; en cada uno mete los bancos 11 y 12 para leer el guion, y luego cuatro rutinas mas
	push bc			;46c7
	call lee_la_columna_nueva		;46c8
	call suelta_los_enemigos		;46cb
	call suelta_los_del_fondo		;46ce
	ld a,(0c061h)		;46d1
	cp 007h		;46d4
	call z,098dah		;46d6
	ld a,(0c061h)		;46d9
	cp 005h		;46dc
	call z,09f02h		;46de
	ld hl,(0cc00h)		;46e1   ; 0xCC00 avanza una casilla
	inc hl			;46e4
	ld (0cc00h),hl		;46e5
	ld hl,0cc04h		;46e8   ; 0xCC04, ocho puntos por paso
	ld a,(hl)			;46eb
	add a,008h		;46ec
	ld (hl),a			;46ee
	ld hl,(0c063h)		;46ef   ; Y la distancia recorrida, una unidad
	inc hl			;46f2
	ld (0c063h),hl		;46f3
	pop bc			;46f6
	djnz da_los_pasos_del_scroll		;46f7
	ld hl,(0c063h)		;46f9   ; Al salir se devuelve el ultimo paso: el bucle se pasa por uno
	dec hl			;46fc
	ld (0c063h),hl		;46fd
	ret			;4700
marca_que_no_toca:		; 0xC107 a uno: en este paso no entra columna nueva
	ld a,001h		;4701
	ld (0c107h),a		;4703
	ret			;4706
corre_el_mapa_una_columna:		; Si toca desplazarse, sube la distancia y corre las veintidos filas de 0xCD00 una casilla a la izquierda
	xor a			;4707
	ld (0c100h),a		;4708
	ld (0c107h),a		;470b
	ld de,(0c105h)		;470e   ; 0xC105 es hasta donde llega el desplazamiento de la fase
	ld hl,(0c063h)		;4712
	call 0d360h		;4715
	jr nc,marca_que_no_toca		;4718
	ld a,(0c1c0h)		;471a   ; 0xC1C0 manda la velocidad: a uno, quieto
	dec a			;471d
	ret z			;471e
	dec a			;471f   ; A dos, se corre en todos los pasos
	jr z,L_472B		;4720
	ld de,0c062h		;4722   ; Y si no, un paso si y otro no, con el bit que va rotando en 0xC062
	ld a,(de)			;4725
	rlca			;4726
	ld (de),a			;4727
	and 001h		;4728
	ret z			;472a
L_472B:
	inc hl			;472b   ; La distancia sube
	ld (0c063h),hl		;472c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,001h		;472f   ; 0xC100 a uno: en este paso si hay columna nueva
	ld (0c100h),a		;4731
	ld hl,0cd01h		;4734   ; De 0xCD01 a 0xCD00: todo el mapa, una casilla a la izquierda
	ld de,0cd00h		;4737
	ld b,016h		;473a   ; Veintidos filas
L_473C:
	push bc			;473c
	ld bc,0001fh		;473d   ; Treinta y una casillas por fila
	ldir		;4740
	pop bc			;4742
	inc hl			;4743   ; Y la casilla que sobra al saltar de fila
	inc de			;4744
	djnz L_473C		;4745
	ld hl,0cd1fh		;4747   ; DISCO: 21 bytes distintos del cartucho, con bytes de mas o de menos (tras corre_el_mapa_una_columna) | 0xCC00 apunta a la columna de la derecha, la que hay que rellenar
	ld (0cc00h),hl		;474a
lee_la_columna_nueva:		; Con la distancia dentro del tramo, saca del guion de la fase la pieza que toca y deja su direccion en 0xCC02
	ld hl,(0c063h)		;474d   ; La distancia recorrida...
	ld de,(0c103h)		;4750   ; ...contra el final del tramo
	call 0d360h		;4754
	ccf			;4757
	jr c,pinta_la_columna_de_estrellas		;4758
	ld de,(0c101h)		;475a   ; Y contra donde empieza
	and a			;475e
	sbc hl,de		;475f
	jr c,pinta_la_columna_de_estrellas		;4761
	push hl			;4763
	ld hl,019deh		;4764   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tabla de guiones de 0x19DE, indexada por la fase
	ld a,(0c061h)		;4767
	call dame_palabra		;476a
	pop hl			;476d
	ld a,l			;476e
	srl h		;476f   ; La distancia entre dos: cada pieza son cuatro casillas de ancho
	rra			;4771
	and 0feh		;4772
	ld l,a			;4774
	ld c,l			;4775
	ld b,h			;4776
	add hl,hl			;4777   ; Por tres y sumada: por seis, que es lo que ocupa un renglon del guion
	add hl,bc			;4778
	add hl,de			;4779
	ld (0cc02h),hl		;477a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC02 se queda con donde esta la pieza
	ld hl,(0cc00h)		;477d
	ld b,006h		;4780
mete_la_columna_nueva:		; Copia en la columna de la derecha del mapa las cuatro casillas que le tocan a la pieza, saltando de fila en fila
	push bc			;4782
	push hl			;4783
	ld hl,(0cc02h)		;4784   ; El guion va soltando numeros de pieza
	ld a,(hl)			;4787
	inc hl			;4788
	ld (0cc02h),hl		;4789
	ld l,a			;478c
	ld h,000h		;478d
	add hl,hl			;478f   ; Por dieciseis: cada pieza son cuatro por cuatro caracteres
	add hl,hl			;4790
	add hl,hl			;4791
	add hl,hl			;4792
	ld de,011f0h		;4793   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las fases 5, 9, 10 y 12 usan el otro juego de piezas, el de 0x11F0
	ld a,(0c061h)		;4796
	cp 005h		;4799
	jr z,L_47AC		;479b
	cp 009h		;479d
	jr z,L_47AC		;479f
	cp 00ah		;47a1
	jr z,L_47AC		;47a3
	cp 00ch		;47a5
	jr z,L_47AC		;47a7
	ld de,00200h		;47a9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_47AC:
	add hl,de			;47ac
	ex de,hl			;47ad
	ld a,(0c063h)		;47ae   ; Los dos bits bajos de la distancia: cual de las cuatro columnas de la pieza toca
	and 003h		;47b1
	call suma_a_a_de		;47b3
	pop hl			;47b6
	dec b			;47b7
	ld bc,00020h		;47b8   ; 0x20: de una fila del mapa a la de abajo
	jr z,media_pieza		;47bb
	ld a,(de)			;47bd
	ld (hl),a			;47be
	add hl,bc			;47bf
	inc de			;47c0   ; Y cuatro bytes: la misma columna, una fila mas abajo de la pieza
	inc de			;47c1
	inc de			;47c2
	inc de			;47c3
	ld a,(de)			;47c4
	ld (hl),a			;47c5
	add hl,bc			;47c6
	inc de			;47c7
	inc de			;47c8
	inc de			;47c9
	inc de			;47ca
media_pieza:		; Las otras dos casillas de la pieza, cuando la columna que entra es la segunda mitad
	ld a,(de)			;47cb   ; El tercer byte de la pieza
	ld (hl),a			;47cc
	add hl,bc			;47cd   ; Cuatro bytes: la fila de abajo de la pieza
	inc de			;47ce
	inc de			;47cf
	inc de			;47d0
	inc de			;47d1
	ld a,(de)			;47d2
	ld (hl),a			;47d3
	add hl,bc			;47d4   ; Y 0x20: la fila de abajo del mapa
	pop bc			;47d5
	djnz mete_la_columna_nueva		;47d6
	ret			;47d8

; ----------------------------------------------------------------------
; LAS ESTRELLAS SALEN DEL REGISTRO R
; Cuando la fase no tiene guion que leer, la columna que entra es cielo: un
; solo caracter encendido en la fila que diga la tabla de 0x482F, y el
; resto a cero. Cual de los dos dibujos de estrella se pone lo decide
; `ld a,r`, el registro de refresco del Z80, que va contando solo con cada
; instruccion. Es lo mas parecido a un azar que hay en el cartucho, y solo
; se usa para que las estrellas no parpadeen todas igual.
; ----------------------------------------------------------------------
pinta_la_columna_de_estrellas:		; Rellena de cero la columna que entra, menos una casilla: la estrella, en la fila que diga la tabla de 0x482F
	ld a,(0c063h)		;47d9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los cinco bits bajos de la distancia indexan la tabla
	and 01fh		;47dc
	ld hl,0482fh		;47de
	call suma_a_a_hl		;47e1
	ld c,(hl)			;47e4   ; C dice en que fila cae la estrella
	ld b,016h		;47e5   ; Veintidos filas
	ld de,00020h		;47e7
	ld hl,(0cc00h)		;47ea   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_47ED:
	xor a			;47ed
	dec c			;47ee
	jr nz,L_47F7		;47ef
	ld a,r		;47f1   ; El registro R del Z80: lo unico que hace de azar aqui
	and 001h		;47f3
	add a,0f6h		;47f5   ; 0xF6 o 0xF7: los dos dibujos de estrella
L_47F7:
	ld (hl),a			;47f7
	add hl,de			;47f8
	djnz L_47ED		;47f9
	ret			;47fb
parpadea_dos_caracteres:		; Cada dos cuadros apaga o enciende los patrones de 0x27B0 y 0x27B8, en los tres tercios
	ld a,(0c003h)		;47fc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Dos bits del contador de cuadros: cuatro pasos
	and 006h		;47ff
	ld hl,04827h		;4801   ; La tabla de mascaras de 0x4827
	ld e,a			;4804
	ld d,000h		;4805
	add hl,de			;4807
	ld c,(hl)			;4808
	inc hl			;4809
	ld b,(hl)			;480a
	ld hl,027b0h		;480b   ; El caracter de la VRAM 0x27B0...
	call L_4815		;480e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,b			;4811
	ld hl,027b8h		;4812   ; ...y el de la 0x27B8
L_4815:
	ld a,(0c062h)		;4815   ; 0xC062, el bit que va rotando
	and c			;4818
	call 0d3f7h		;4819
	ld de,00800h		;481c
	add hl,de			;481f
	call 0d3f7h		;4820
	add hl,de			;4823
	jp 0d3f7h		;4824

; ----------------------------------------------------------------------
; DATOS parpadeo: Cuatro palabras que 0x4760 del cartucho indexa con (0xE003
;   AND 6).
;   0x4827..0x482f  (8 bytes)
DATA_parpadeo:
	defw 000ffh,0ffffh	; 4827
	defw 0ff00h,0ffffh	; 482b

; ----------------------------------------------------------------------
; DATOS fila_de_la_estrella: Treinta y dos bytes que 0x473D del cartucho
;   indexa con (0xE063 AND 0x1F): en cual de las veintidos filas cae la
;   estrella de la columna que entra. Los valores van del 1 al 0x14, asi que
;   siempre cae dentro.
;   0x482f..0x484f  (32 bytes)
DATA_fila_de_la_estrella:
	defb 002h,00fh,005h,013h,00ah,001h,00dh,006h,011h,008h,00bh,002h,010h,007h,00dh,005h,012h,00ch,002h,012h,009h,00eh,014h,011h,002h,005h,00dh,00ah,013h,006h,00fh,009h	; 482f  ................................

; ======================================================================
; CODIGO 0x484f..0x4b22  (723 bytes)
; ======================================================================


dame_palabra:		; DE = la palabra que hay en HL + 2*A. La llaman 36 sitios.
	add a,a			;484f   ; Por dos: la tabla es de palabras
	ld e,a			;4850
	ld d,000h		;4851
	add hl,de			;4853
	ld e,(hl)			;4854
	inc hl			;4855
	ld d,(hl)			;4856
	ret			;4857
corre_los_sprites:		; Cuatro pasadas: dos rutinas de los bancos 1 y 3, el segundo grupo de objetos y el motor de sprites
	call pinta_los_de_e800		;4858
	call escribe_el_laser		;485b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call monta_el_segundo_grupo		;485e
	jp L_48C8		;4861
sube_los_sprites:		; Saca los 128 bytes de 0xCC80 por el puerto de datos del VDP con `outi`: 32 sprites de cuatro bytes, de una tacada.
	ld hl,0cc80h		;4864
	ld b,080h		;4867
L_4869:
	outi		;4869   ; `outi` con B=0x80: los 128 bytes de la tabla de atributos sin pasar por la BIOS.
	jp nz,L_4869		;486b
	ret			;486e
sube_los_sprites_rotando:		; Sube el buffer a la tabla de atributos empezando cada cuadro por otro sitio: asi el parpadeo se reparte
	ld hl,03b00h		;486f   ; La tabla de atributos de sprite, en la VRAM 0x3B00
	call pon_escritura_vram		;4872
	exx			;4875
	ld a,(0c200h)		;4876
	inc a			;4879
	jr z,sube_los_sprites		;487a
	ld hl,0c17fh		;487c
	ld a,(hl)			;487f
	add a,01ch		;4880   ; 0x1C mas cada cuadro, dando la vuelta en 0x7C
	and 07ch		;4882
	ld (hl),a			;4884
	ld e,a			;4885
	ld d,020h		;4886   ; Treinta y dos fichas de cuatro bytes
L_4888:
	ld a,e			;4888
	ld hl,0cc80h		;4889   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,l			;488c
	ld l,a			;488d
	ld b,004h		;488e
L_4890:
	outi		;4890   ; Los cuatro bytes de una ficha, por el puerto de datos
	jp nz,L_4890		;4892
	ld a,e			;4895
	add a,00ch		;4896   ; Y a la ficha 0x0C mas alla, dando la vuelta
	and 07ch		;4898
	ld e,a			;489a
	dec d			;489b
	jr nz,L_4888		;489c
	ret			;489e
sube_la_pantalla:		; Los 704 bytes del mapa de 0xCD00 a la tabla de nombres, con `outi` y sin pasar por la BIOS
	ld hl,03800h		;489f   ; La tabla de nombres, en la VRAM 0x3800
	call pon_escritura_vram		;48a2   ; DISCO: 44 bytes distintos del cartucho, con bytes de mas o de menos (tras sube_la_pantalla)
	exx			;48a5
	ld hl,0cd00h		;48a6
	ld b,000h		;48a9   ; B a cero: 256 bytes de una tacada
L_48AB:
	outi		;48ab
	jp nz,L_48AB		;48ad
L_48B0:
	outi		;48b0
	jp nz,L_48B0		;48b2
	ld b,0c0h		;48b5   ; Y los ultimos 192: veintidos filas de treinta y dos
L_48B7:
	outi		;48b7
	jp nz,L_48B7		;48b9
	ret			;48bc
monta_el_segundo_grupo:		; Los otros diez objetos, los de 0xC500, al buffer de 0xCCD8
	ld ix,0c500h		;48bd   ; 0xC500: el segundo grupo de objetos
	ld de,0ccd8h		;48c1
	ld b,00ah		;48c4   ; Diez objetos
	jr recorre_los_objetos		;48c6
L_48C8:
	ld ix,0c300h		;48c8   ; 0xC300 es la tabla de objetos, y 0xCCA8 el buffer de atributos
	ld de,0cca8h		;48cc
	ld b,00ch		;48cf
recorre_los_objetos:		; Por cada ranura viva, pone su ficha de atributo; y si esta escondida, la saca de la pantalla
	push bc			;48d1
	ld a,(ix+000h)		;48d2   ; Con el primer byte a cero, la ranura esta vacia
	and a			;48d5
	jr z,ranura_vacia		;48d6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 019h		;48d8   ; Y el 0x19 tambien la da por vacia
	jr z,ranura_vacia		;48da
	ld a,(ix+00bh)		;48dc   ; El byte 11 dice si el objeto esta escondido
	and a			;48df
	push af			;48e0
	call z,pon_atributo		;48e1
	pop af			;48e4
	call nz,esconde_el_sprite		;48e5
objeto_siguiente:		; Pasa al objeto de al lado y, al acabar los doce, devuelve el reparto de siempre
	exx			;48e8
	ld de,00020h		;48e9   ; Treinta y dos bytes por objeto
	add ix,de		;48ec
	exx			;48ee
	pop bc			;48ef
	djnz recorre_los_objetos		;48f0   ; Los doce
	ret			;48f2
ranura_vacia:		; 0xE0 en la Y: el VDP no dibuja nada por debajo de esa altura
	ld a,0e0h		;48f3   ; 0xE0 en la Y y las otras tres casillas sin tocar
	ld (de),a			;48f5
	inc e			;48f6
	inc e			;48f7
	inc e			;48f8
	inc e			;48f9
	jr objeto_siguiente		;48fa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
pon_atributo:		; Copia al buffer la Y, la X, el numero de patron y el color del objeto (IX+4, IX+6, IX+0C, IX+0D).
	ld a,(ix+004h)		;48fc   ; El byte 4 del objeto es la Y...
	ld (de),a			;48ff
	inc e			;4900
	ld a,(ix+006h)		;4901   ; ...el 6 la X...
	ld (de),a			;4904
	inc e			;4905
	ld a,(ix+00ch)		;4906   ; ...el 12 el numero de patron...
	ld (de),a			;4909
	inc e			;490a
	ld a,(ix+00dh)		;490b   ; ...y el 13 el color
	ld (de),a			;490e
	inc e			;490f
	ret			;4910
esconde_el_sprite:		; Mete 0xE0 en la Y, que es la altura con la que el VDP no lo dibuja, y descarta el objeto si se sale por abajo o por la derecha.
	ld a,0e0h		;4911
	ld (de),a			;4913
	inc e			;4914
	inc e			;4915
	inc e			;4916
	inc e			;4917
	ld a,(ix+004h)		;4918   ; Por debajo de la Y 0xB8 y de la X 0xF8 se sigue; si no, no se dibuja de caracteres
	cp 0b8h		;491b
	ret nc			;491d
	ld a,(ix+006h)		;491e
	cp 0f8h		;4921
	ret nc			;4923
	exx			;4924
	ld l,(ix+01eh)		;4925   ; Los bytes 30 y 31 dicen en que casilla de la pantalla cae
	ld h,(ix+01fh)		;4928
	ld a,(ix+00bh)		;492b   ; El byte 11: si vale uno son cuatro caracteres, y si no, dos
	dec a			;492e
	jr nz,dos_caracteres		;492f
	ex de,hl			;4931
dos_por_dos:		; Coge de la tabla 0x2DE0 los cuatro caracteres del objeto y los escribe en la tabla de nombres en dos filas, separadas 0x1E.
	ld a,(ix+00ch)		;4932   ; El numero de patron por cuatro: cuatro caracteres por dibujo
	add a,a			;4935
	ld l,a			;4936
	ld h,000h		;4937
	add hl,hl			;4939
	ld bc,02de0h		;493a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add hl,bc			;493d
	ldi		;493e   ; Los dos de arriba...
	ldi		;4940
	ld a,01eh		;4942   ; ...y 0x1E mas alla, los dos de abajo, que es la fila siguiente
	add a,e			;4944
	ld e,a			;4945
	jr nc,L_4949		;4946
	inc d			;4948
L_4949:
	ldi		;4949
	ldi		;494b
	exx			;494d
	ret			;494e
dos_caracteres:		; Los objetos que no son de cuatro caracteres se pintan con dos seguidos, y cual empieza lo dice el byte 11
	ld c,0a1h		;494f   ; Byte 11 a dos: los caracteres 0xA1 y 0xA2
	dec a			;4951
	jr z,L_4960		;4952
	ld c,0bfh		;4954   ; A tres: 0xBF y 0xC0
	dec a			;4956
	jr z,L_4960		;4957
	ld c,058h		;4959   ; A cuatro: 0x58 y 0x59
	dec a			;495b
	jr z,L_4960		;495c
	ld c,060h		;495e   ; Y si no, 0x60 y 0x61
L_4960:
	ld (hl),c			;4960   ; El segundo caracter va pegado al primero
	inc hl			;4961
	inc c			;4962
	ld (hl),c			;4963
	exx			;4964
	ret			;4965
borra_un_rectangulo:		; B casillas de ancho por C de alto, a cero, recortando lo que se salga por la derecha
	call recorta_por_la_derecha		;4966   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,b			;4969
L_496A:
	push hl			;496a
	ld b,e			;496b
	xor a			;496c   ; Cero: la casilla vacia
L_496D:
	ld (hl),a			;496d
	inc hl			;496e
	djnz L_496D		;496f
	pop hl			;4971
	ld a,020h		;4972   ; 0x20: la fila de abajo
	call suma_a_a_hl		;4974
	dec c			;4977   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr nz,L_496A		;4978
	ret			;497a
copia_un_rectangulo:		; Lo mismo pero copiando de DE: B de ancho por C de alto, saltando en el origen lo que se haya recortado
	push bc			;497b
	call recorta_por_la_derecha		;497c
	pop af			;497f
	sub b			;4980   ; Lo que se ha recortado, para saltarlo tambien en el origen
	exx			;4981
	ld c,a			;4982
	exx			;4983
L_4984:
	push hl			;4984
	push bc			;4985
copia_una_fila:		; B bytes de DE a HL: una fila del rectangulo
	ld a,(de)			;4986   ; Byte a byte
	ld (hl),a			;4987
	inc hl			;4988
	inc de			;4989
	djnz copia_una_fila		;498a
	pop bc			;498c
	pop hl			;498d
	ld a,020h		;498e   ; 0x20: la fila de abajo del mapa
	call suma_a_a_hl		;4990
	exx			;4993   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,c			;4994
	exx			;4995
	call suma_a_a_de		;4996
	dec c			;4999
	jr nz,L_4984		;499a
	ret			;499c
recorta_por_la_derecha:		; Si el rectangulo se sale de la fila, le quita a B las casillas que sobran
	call casilla_a_direccion_de_ram		;499d
	ld a,l			;49a0
	and 01fh		;49a1   ; En que columna cae
	add a,b			;49a3
	sub 020h		;49a4   ; Y cuanto se pasa de las treinta y dos
	ret c			;49a6
	neg		;49a7   ; B se queda con lo que cabe
	add a,b			;49a9
	ld b,a			;49aa
	ret			;49ab
borra_la_pantalla:		; Llama a 0x4DE8 y llena de ceros los 768 bytes de la tabla de nombres (VRAM 0x3800) con FILVRM.
	call quita_los_sprites_de_la_pantalla		;49ac
	ld hl,03800h		;49af   ; Las 768 casillas de la tabla de nombres
	ld bc,00300h		;49b2
	xor a			;49b5
	jp L_49D3		;49b6   ; DISCO: 39 bytes distintos del cartucho, con bytes de mas o de menos (tras borra_la_pantalla)
pon_escritura_vram:		; SETWRT y se guarda el puerto de datos del VDP en C'. (en el cartucho, 0x494A)
	ex af,af'			;49b9
	call 0d366h		;49ba
	exx			;49bd
	ld a,(0d1f7h)		;49be   ; 0x0007 guarda el puerto de datos del VDP de esta maquina (direcciones del cartucho)
	ld c,a			;49c1
	exx			;49c2
	ex af,af'			;49c3
	ret			;49c4
L_49C5:
	call 0d397h		;49c5
	exx			;49c8
	ld a,(0d1f6h)		;49c9   ; 0x0007 guarda el puerto de datos del VDP de esta maquina (direcciones del cartucho)
	ld c,a			;49cc
	exx			;49cd
	ret			;49ce
L_49CF:
	ex de,hl			;49cf
	jp 0d3c8h		;49d0
L_49D3:
	jp 0d3e0h		;49d3
vuelca_tres_tercios:		; Tres LDIRVM seguidos, sumando 0x800 cada vez: los tres tercios de la pantalla.
	exx			;49d6
	ld b,003h		;49d7   ; Tres tercios
L_49D9:
	exx			;49d9   ; Un tercio cada vez
	push bc			;49da
	push de			;49db
	call L_49CF		;49dc
	ld de,00800h		;49df   ; 0x800: el tercio siguiente
	add hl,de			;49e2
	pop de			;49e3
	pop bc			;49e4
	exx			;49e5
	djnz L_49D9		;49e6
	ret			;49e8
llena_tres_tercios:		; Tres FILVRM, uno por tercio.
	ld d,003h		;49e9   ; Tres tercios
L_49EB:
	push bc			;49eb
	push de			;49ec
	call L_49D3		;49ed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,00800h		;49f0
	add hl,de			;49f3
	pop de			;49f4
	pop bc			;49f5
	dec d			;49f6
	jr nz,L_49EB		;49f7
	ret			;49f9
descomprime_tres_tercios:		; Tres veces 0x4A2B, uno por tercio.
	ld b,003h		;49fa   ; Tres tercios
tercio_siguiente:		; 0x800 mas: el tercio de abajo
	push bc			;49fc   ; Un tercio cada vez
	push de			;49fd
	call descomprime		;49fe
	ld de,00800h		;4a01   ; 0x800: el tercio siguiente
	add hl,de			;4a04
	pop de			;4a05
	pop bc			;4a06
	djnz tercio_siguiente		;4a07
	ret			;4a09
escribe_caracteres:		; Lee del flujo la direccion de VRAM y va escribiendo caracteres con WRTVRM: 0xFE = viene otra direccion, 0xFF = fin. Es el hermano sencillo de 0x4A2B, sin comprimir.
	ld c,0ffh		;4a0a   ; C a 0xFF: el `and c` de abajo deja el caracter tal cual
L_4A0C:
	ex de,hl			;4a0c
	ld e,(hl)			;4a0d   ; Los dos primeros bytes son la casilla de la VRAM
	inc hl			;4a0e
	ld d,(hl)			;4a0f
	ex de,hl			;4a10
	inc de			;4a11
L_4A12:
	ld a,(de)			;4a12
	inc de			;4a13
	ld b,a			;4a14
	inc b			;4a15   ; 0xFF acaba el rotulo
	ret z			;4a16
	inc b			;4a17   ; Y 0xFE lo sigue en otra casilla
	jr z,L_4A0C		;4a18
	and c			;4a1a   ; Aqui es donde C decide entre escribir el caracter o un cero
	call 0d3f7h		;4a1b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc hl			;4a1e
	jr L_4A12		;4a1f
borra_caracteres:		; Lo mismo que 0x4A0A pero con C=0, de modo que el `and c` deja todos los caracteres en cero: sirve para borrar el texto que 0x4A0A escribio.
	ld c,000h		;4a21
	jr L_4A0C		;4a23
descomprime_con_destino:		; Entra en el descompresor leyendo antes la direccion de VRAM del propio flujo.
	ex de,hl			;4a25   ; Los dos primeros bytes del flujo son la VRAM de destino
	ld e,(hl)			;4a26
	inc hl			;4a27
	ld d,(hl)			;4a28
	ex de,hl			;4a29
	inc de			;4a2a
descomprime:		; El descompresor de graficos. Ver tools/rle.py.
	call pon_escritura_vram		;4a2b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | HL trae la direccion de VRAM y DE el flujo comprimido.
L_4A2E:
	ld a,(de)			;4a2e   ; Byte de mando.
	and a			;4a2f
	ret z			;4a30   ; El 0x00 acaba el bloque.
	inc de			;4a31
	ld b,a			;4a32
	and 07fh		;4a33   ; Se separa el bit 7, que es el que dice si viene literal o repeticion.
	cp b			;4a35
	jr z,L_4A46		;4a36   ; Bit 7 a cero: repetir el byte siguiente.
	and a			;4a38
	jr z,descomprime_con_destino		;4a39   ; El mando 0x80 (bit 7 y nada mas) cambia la direccion de VRAM.
	ld b,a			;4a3b
L_4A3C:
	ld a,(de)			;4a3c   ; Copia literal: B bytes tal cual, sacandolos por el puerto del VDP.
	inc de			;4a3d
	exx			;4a3e
	out (c),a		;4a3f
	exx			;4a41
	djnz L_4A3C		;4a42
	jr L_4A2E		;4a44
L_4A46:
	ld a,(de)			;4a46   ; Repeticion: el mismo byte B veces.
	inc de			;4a47
L_4A48:
	exx			;4a48
	out (c),a		;4a49
	exx			;4a4b
	djnz L_4A48		;4a4c
	jr L_4A2E		;4a4e
L_4A50:
	ld ix,02ef4h		;4a50   ; DISCO: 25 bytes distintos del cartucho, con bytes de mas o de menos (tras mira_si_hay_sonido)
	call carga_fichas		;4a54
	ld a,001h		;4a57
	ld (0c100h),a		;4a59
	ld ix,02f01h		;4a5c
	call monta_un_espejo		;4a60
	ld hl,0c300h		;4a63   ; Y los 0x180 bytes de objetos, a cero
	ld de,0c301h		;4a66
	ld bc,007ffh		;4a69   ; 0x800 bytes
	ld (hl),000h		;4a6c
	ldir		;4a6e
	ret			;4a70
L_4A71:
	ld hl,0c780h		;4a71   ; DISCO: 3 bytes distintos del cartucho, con bytes de mas o de menos (tras despacha_el_final_de_la_nave)
	ld de,00010h		;4a74
L_4A77:
	ld a,(hl)			;4a77   ; Con el primer byte a cero, la ranura esta libre
	or a			;4a78
	ret z			;4a79
	add hl,de			;4a7a
	djnz L_4A77		;4a7b
	ret			;4a7d
L_4A7E:
	ld hl,0c780h		;4a7e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,00010h		;4a81
L_4A84:
	ld a,(hl)			;4a84   ; Con el primer byte distinto de cero, queda alguna viva
	or a			;4a85
	ret nz			;4a86
	add hl,de			;4a87
	djnz L_4A84		;4a88
	ret			;4a8a
L_4A8B:
	ld hl,0c800h		;4a8b   ; DISCO: al gancho en vez de `ld hl,0e800h`
	ld de,00008h		;4a8e
	ld b,004h		;4a91   ; Cuatro
L_4A93:
	ld a,(hl)			;4a93   ; Con el primer byte distinto de cero, queda alguna explosion
	or a			;4a94
	ret nz			;4a95
	add hl,de			;4a96
	djnz L_4A93		;4a97
	ret			;4a99
posicion_de_la_ficha:		; Saca de la ficha la X y la Y
	inc l			;4a9a   ; Los bytes 3 y 5
	inc l			;4a9b
	inc l			;4a9c
	ld e,(hl)			;4a9d
	inc l			;4a9e
	inc l			;4a9f
	ld d,(hl)			;4aa0
	ret			;4aa1
L_4AA2:
	xor a			;4aa2   ; DISCO: 18 bytes distintos del cartucho, con bytes de mas o de menos (tras despacha_el_paso_del_jefe_3)
	ld (0c009h),a		;4aa3
	ld (0c007h),a		;4aa6
	inc a			;4aa9
	ld (0c05fh),a		;4aaa
	ld hl,0c006h		;4aad
	ld a,(hl)			;4ab0
	ld (0c061h),a		;4ab1
	inc a			;4ab4
	cp 009h		;4ab5   ; Ocho fases y vuelta a la primera
	jr c,L_4ABB		;4ab7
	ld a,001h		;4ab9
L_4ABB:
	ld (hl),a			;4abb
	ld hl,00020h		;4abc   ; 0x20 de distancia recorrida
	ld (0c063h),hl		;4abf   ; DISCO: 61 bytes distintos del cartucho, con bytes de mas o de menos (tras arranca_la_demo)
	ld hl,00001h		;4ac2
	ld (0c00bh),hl		;4ac5
	xor a			;4ac8
	ld (0c00dh),a		;4ac9
	ld (0c06ah),a		;4acc
	call monta_la_fase_que_toque		;4acf
	call carga_guion_de_fase		;4ad2
	call clave_de_todo		;4ad5
	jp escribe_los_rotulos		;4ad8
corre_la_demo:		; Mientras dure, va sacando de la grabacion el valor del mando y se lo pasa al juego como si lo hubiera pulsado alguien (en el cartucho, 0x5CBE)
	ld a,(0c064h)		;4adb   ; Con 0xE064 puesto, la demo se corta (direcciones del cartucho)
	and a			;4ade
	jr z,L_4AE6		;4adf
	xor a			;4ae1
	ld (0c05fh),a		;4ae2
	ret			;4ae5
L_4AE6:
	ld hl,0c00bh		;4ae6
	dec (hl)			;4ae9
	jr z,L_4AF7		;4aea
L_4AEC:
	ld a,(0c00ch)		;4aec
	or 010h		;4aef
	ld (0c009h),a		;4af1
	jp mira_la_tecla_de_pausa		;4af4
L_4AF7:
	inc hl			;4af7
	inc hl			;4af8
	ld c,(hl)			;4af9
	inc (hl)			;4afa
	ld de,03800h		;4afb
	ld l,c			;4afe
	ld h,000h		;4aff
	add hl,hl			;4b01   ; Por dos: cada paso son dos bytes
	add hl,de			;4b02
	ld a,(hl)			;4b03
	ld (0c00bh),a		;4b04   ; DISCO: 238 bytes distintos del cartucho, con bytes de mas o de menos (tras siguiente_paso_de_la_grabacion)
	inc hl			;4b07
	ld a,(hl)			;4b08
	ld (0c00ch),a		;4b09
	jr L_4AEC		;4b0c
L_4B0E:
	ld hl,0c003h		;4b0e   ; 0xC003 cuenta las vueltas de la interrupcion.
	inc (hl)			;4b11
	ld hl,04d32h		;4b12   ; Esta es la direccion a la que va a volver el estado...
	ld bc,(0c000h)		;4b15
	ld a,c			;4b19
	cp 003h		;4b1a
	jr nc,L_4B1F		;4b1c
	push hl			;4b1e   ; ...y se mete en la pila SOLO si 0xC000 es menor que 3.
L_4B1F:
	call despachador		;4b1f   ; Ocho estados, y la tabla va aqui mismo detras.

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_4b22: Tabla de saltos de la despachadora 0x400D tras
;   el call de 0x4B1F: 9 punteros a rutinas (0x4B34, 0x4B68, 0x4B72, 0x4BC5,
;   0x4BF9, 0x4C7D, 0x4C92, 0x4CBD, 0x4D16)
;   0x4b22..0x4b34  (18 bytes)
DATA_tabla_de_saltos_4b22:
	defb 034h,04bh,068h,04bh,072h,04bh,0c5h,04bh,0f9h,04bh,07dh,04ch,092h,04ch,0bdh,04ch	; 4b22  4KhKrK.K.K}L.L.L
	defb 016h,04dh	; 4b32

; ======================================================================
; CODIGO 0x4b34..0x4dc6  (658 bytes)
; ======================================================================


estado_0:		; Tres subestados: el rotulo de 0x4FFD, la espera de 0xC004 y el montaje de la pantalla del titulo
	djnz L_4B49		;4b34   ; Al subestado 1 si no es el 0
	ld a,(0c003h)		;4b36
	rra			;4b39
	ret nc			;4b3a
	call 09822h		;4b3b
	ret nz			;4b3e
	ld de,04ffdh		;4b3f
	call descomprime_con_destino		;4b42
	xor a			;4b45
	jp L_4BBD		;4b46
L_4B49:
	djnz L_4B57		;4b49   ; Al subestado 2 si no es el 1
	ld hl,0c004h		;4b4b   ; 0xC004: los cuadros que quedan de espera
	dec (hl)			;4b4e
	ret nz			;4b4f
	call 09909h		;4b50   ; Y se monta la pantalla del titulo
	xor a			;4b53
	jp L_4BE9		;4b54
L_4B57:
	call L_41AE		;4b57   ; La cortinilla, la pantalla limpia y el marcador
	call L_4F89		;4b5a
	call borra_la_pantalla		;4b5d
	call carga_el_marcador		;4b60
	call 09800h		;4b63
	jr sube_el_subestado		;4b66
estado_1:		; Agota 0xC004 y se va a la presentacion
	ld hl,0c004h		;4b68
	dec (hl)			;4b6b
	jp nz,09933h		;4b6c
	jp espera_treinta_y_dos_y_estado		;4b6f
estado_2:		; Mete los bancos 9 y 10 para una llamada, y reparte en cuatro subestados
	djnz estado_2_sub1		;4b72
	call 09a44h		;4b74
	call sube_los_sprites_rotando		;4b77
	call 09c5dh		;4b7a
	ld a,(0c003h)		;4b7d   ; El bit 5 de 0xE002 dice si hay dos jugadores (direcciones del cartucho)
	rra			;4b80
	ret nc			;4b81
	ld a,(0c012h)		;4b82   ; Mientras el canal de 0xC012 suene, se espera
	and a			;4b85
	ret nz			;4b86
	jr espera_treinta_y_dos		;4b87
estado_2_sub1:		; Espera al mando y arranca lo de 0x40FB
	djnz estado_2_sub2		;4b89
	call baja_la_cortinilla		;4b8b   ; Con el mando sin tocar, se sale por p
	ret p			;4b8e   ; Con el mando sin tocar se sale por p
	call carga_graficos_330		;4b8f
	call L_4AA2		;4b92
	jr sube_el_subestado		;4b95
estado_2_sub2:		; Espera al mando y, si no hay aviso en 0xC05F, vuelve al estado 0
	djnz estado_2_sub3		;4b97
	call corre_la_demo		;4b99   ; Un paso de la demo
	ld a,(0c05fh)		;4b9c
	or a			;4b9f
	ret nz			;4ba0
	ld a,0cdh		;4ba1
	call 0ac00h		;4ba3
vuelve_al_estado_0:		; Estado 0, subestado 0 y 0x20 cuadros de espera
	xor a			;4ba6
L_4BA7:
	ld (0c000h),a		;4ba7
	ld a,020h		;4baa
	ld (0c004h),a		;4bac
	jr L_4BF0		;4baf
estado_2_sub3:		; Espera al mando y arranca lo de 0x9958
	call baja_la_cortinilla		;4bb1   ; Otra vez el mando
	ret p			;4bb4
	call 09958h		;4bb5
	xor a			;4bb8
	jr L_4BBD		;4bb9
espera_treinta_y_dos:		; 0x20 cuadros en 0xC004 y al subestado siguiente
	ld a,020h		;4bbb
L_4BBD:
	ld (0c004h),a		;4bbd   ; Los cuadros de espera que traiga A
sube_el_subestado:		; 0xC001 + 1
	ld hl,0c001h		;4bc0
	inc (hl)			;4bc3
	ret			;4bc4
estado_3:		; Hace parpadear el rotulo de 0x5048 o el de 0x5052 -segun el bit 5 de 0xC002- escribiendolo y borrandolo
	djnz estado_3_sub1		;4bc5
	ld hl,0c004h		;4bc7
	dec (hl)			;4bca
	jr z,sube_el_subestado		;4bcb
	ld a,(0c002h)		;4bcd   ; El bit 5 de 0xC002 elige entre los dos rotulos
	bit 5,a		;4bd0
	ld de,05048h		;4bd2
	jr z,L_4BDA		;4bd5
	ld de,05052h		;4bd7
L_4BDA:
	bit 2,(hl)		;4bda   ; Un bit del contador: se escribe y se borra, y eso es el parpadeo
	jp z,escribe_caracteres		;4bdc
	jp borra_caracteres		;4bdf
estado_3_sub1:		; Llama a 0x4D96 y se va al estado siguiente
	djnz estado_3_sub2		;4be2
	call L_4D96		;4be4
espera_treinta_y_dos_y_estado:		; 0x20 cuadros y al estado siguiente
	ld a,020h		;4be7
L_4BE9:
	ld (0c004h),a		;4be9
estado_siguiente:		; 0xC000 + 1 y el subestado a cero
	ld hl,0c000h		;4bec
	inc (hl)			;4bef
L_4BF0:
	xor a			;4bf0
	ld (0c001h),a		;4bf1
	ret			;4bf4
estado_3_sub2:		; 0x50 cuadros de espera
	ld a,050h		;4bf5
	jr L_4BBD		;4bf7
estado_4:		; Borra el rotulo de 0x5060, pasa a la fase siguiente y enciende el aviso de 0xC05F
	djnz estado_4_sub1		;4bf9   ; Al subestado 1 si no es el 0
	ld hl,0c004h		;4bfb   ; DISCO: 214 bytes distintos del cartucho, con bytes de mas o de menos (tras estado_4)
	dec (hl)			;4bfe
	ret nz			;4bff
	ld de,05060h		;4c00
	call borra_caracteres		;4c03
	call monta_la_fase_que_toque		;4c06
	ld a,001h		;4c09
	ld (0c05fh),a		;4c0b
	jr estado_siguiente		;4c0e
estado_4_sub1:		; Quita una nave en BCD, mete los bancos 4/5/6 y descomprime los seis bloques de la pantalla de fase
	call baja_la_cortinilla		;4c10
	ret p			;4c13
	ld hl,0c060h		;4c14   ; 0xC060 son las naves, en BCD
	ld a,(hl)			;4c17
	sub 001h		;4c18
	daa			;4c1a
	ld (hl),a			;4c1b
	call carga_la_fuente_de_la_fase		;4c1c
	call carga_graficos_330		;4c1f
	ld hl,03058h		;4c22   ; Tres bloques de patrones: 0x3058, 0x30A8 y 0x3160
	ld de,00579h		;4c25
	call descomprime		;4c28
	ld hl,030a8h		;4c2b
	ld de,004c7h		;4c2e
	call descomprime		;4c31
	ld hl,03160h		;4c34
	ld de,004c7h		;4c37
	call descomprime		;4c3a
	ld hl,01058h		;4c3d   ; Y sus tres de colores: 0x1058, 0x10A8 y 0x1160
	ld de,01993h		;4c40
	call descomprime		;4c43
	ld hl,010a8h		;4c46
	ld de,01874h		;4c49
	call descomprime		;4c4c
	ld hl,01160h		;4c4f
	ld de,01903h		;4c52
	call descomprime		;4c55
	ld b,006h		;4c58   ; Seis bytes de 0xC131, a cero
	ld hl,0c131h		;4c5a
L_4C5D:
	ld (hl),000h		;4c5d
	inc hl			;4c5f
	djnz L_4C5D		;4c60
	call marca_si_hay_dos_jugadores		;4c62
	call escribe_los_rotulos		;4c65
	call carga_el_marcador_en_dos_tercios		;4c68
	ld a,(0c002h)		;4c6b   ; El bit 5 de 0xC002 dice si hay dos jugadores
	and 020h		;4c6e
	ld a,010h		;4c70   ; A uno solo, 0x10 cuadros
	jp z,L_4BBD		;4c72
	call escribe_el_turno		;4c75
	ld a,078h		;4c78   ; Y a dos, 0x78: da tiempo a leer de quien es el turno
	jp L_4BBD		;4c7a
estado_5:		; El fotograma de juego con la pausa; mientras el aviso de 0xC05F este puesto, no se sale
	call mira_la_tecla_de_pausa		;4c7d
	ld a,(0c05fh)		;4c80   ; la pausa (0xC05F)
	or a			;4c83
	jp z,espera_treinta_y_dos_y_estado		;4c84
	ld a,(0c12ah)		;4c87   ; 0xC12A
	and a			;4c8a
	ret z			;4c8b
	ld a,008h		;4c8c   ; al estado 8
	ld (0c000h),a		;4c8e
	ret			;4c91
estado_6:		; Sin naves se pide el sonido 0xCA; si el otro jugador aun tiene, se cambia el turno
	ld a,(0c060h)		;4c92   ; 0xC060 son las naves del que juega
	or a			;4c95
	jr z,L_4CB5		;4c96
	ld a,(0c090h)		;4c98   ; Y 0xC090 las del otro
	or a			;4c9b
	jr z,L_4CB0		;4c9c
cambia_de_jugador:		; Intercambia los 0x30 bytes de 0xC060 con los de 0xC090 y da la vuelta al bit del turno
	ld hl,0c060h		;4c9e   ; Se cambian los 0x30 bytes de estado de los dos jugadores
	ld de,0c090h		;4ca1
	ld b,030h		;4ca4
	call cambia_b_bytes		;4ca6
	ld hl,0c002h		;4ca9
	ld a,(hl)			;4cac
	xor 080h		;4cad   ; Y el bit 7 de 0xC002 se invierte: cambia el turno
	ld (hl),a			;4caf
L_4CB0:
	ld a,004h		;4cb0   ; Estado 4: a montar la fase
	jp L_4BA7		;4cb2
L_4CB5:
	ld a,0cah		;4cb5   ; El sonido 0xCA: el final de la partida
	call 0ac00h		;4cb7
	jp espera_treinta_y_dos_y_estado		;4cba
estado_7:		; El final: espera al sonido y, si se ha pedido continuar, devuelve tres naves y sigue
	djnz estado_7_sub1		;4cbd
	call mira_si_se_pide_continuar		;4cbf
	ld a,(0c012h)		;4cc2   ; Hasta que 0xC012 no calle, no se sigue
	or a			;4cc5
	ret nz			;4cc6
	ld a,(0c06fh)		;4cc7   ; 0xC06F: se ha pedido continuar
	and a			;4cca
	jr z,L_4CE6		;4ccb
	ld hl,0c05bh		;4ccd
	ld a,(0c002h)		;4cd0   ; El bit 7 de 0xC002 dice de que jugador es el marcador
	and 080h		;4cd3
	jr z,L_4CD9		;4cd5
	ld l,057h		;4cd7
L_4CD9:
	xor a			;4cd9   ; Los cuatro bytes del marcador, a cero
	ld (hl),a			;4cda
	inc l			;4cdb
	ld (hl),a			;4cdc
	inc l			;4cdd
	ld (hl),a			;4cde
	inc l			;4cdf
	ld (hl),a			;4ce0
	ld a,003h		;4ce1   ; Y tres naves otra vez
	ld (0c060h),a		;4ce3   ; DISCO: 104 bytes distintos del cartucho, con bytes de mas o de menos (tras estado_7)
L_4CE6:
	ld a,(0c090h)		;4ce6   ; Si al otro jugador le quedan, se cambia el turno
	or a			;4ce9
	jr nz,cambia_de_jugador		;4cea
	ld a,(0c06fh)		;4cec
	and a			;4cef
	jr nz,L_4CB0		;4cf0
	ld hl,0c002h		;4cf2   ; Y si no, se apaga el bit 6 de 0xC002 y a la presentacion
	ld a,(hl)			;4cf5
	and 0bfh		;4cf6
	ld (hl),a			;4cf8
	jp vuelve_al_estado_0		;4cf9
estado_7_sub1:		; Escribe el rotulo de 0x5076 y se queda esperando a que se pida continuar
	call baja_la_cortinilla		;4cfc   ; Con el mando sin tocar, se sale por p
	ret p			;4cff
	call carga_el_marcador_en_dos_tercios		;4d00
	ld de,05076h		;4d03
	call escribe_caracteres		;4d06
	call escribe_el_turno		;4d09
	call escribe_los_rotulos		;4d0c
	xor a			;4d0f
	ld (0c06fh),a		;4d10
	jp L_4BBD		;4d13
L_4D16:
	call L_420E		;4d16
	ld a,005h		;4d19
	ld (0c000h),a		;4d1b
	ret			;4d1e
mira_si_se_pide_continuar:		; El bit 1 de la fila 7 del teclado: al pulsarlo, 0xC06F a uno y se borra el rotulo de 0x5083
	ld a,007h		;4d1f
	call 0d422h		;4d21   ; SNSMAT de la fila 7
	bit 1,a		;4d24   ; Sin pulsar, el bit esta a uno
	ret nz			;4d26
	ld a,001h		;4d27
	ld (0c06fh),a		;4d29
	ld de,05083h		;4d2c
	jp borra_caracteres		;4d2f
vuelta_de_los_estados:		; Aqui vuelven los estados: 0x4B12 mete esta direccion en la pila antes del despacho.
	call lee_el_mando_sin_guardar		;4d32
	ld hl,0c051h		;4d35   ; 0xC051 y 0xC052: lo que se ha pulsado en la presentacion
	call lo_recien_pulsado		;4d38
	or a			;4d3b
	ret z			;4d3c
	ld hl,0c004h		;4d3d
	ld (hl),000h		;4d40
	ld l,(hl)			;4d42
	ld de,0c052h		;4d43
	ld b,(hl)			;4d46
	djnz L_4D62		;4d47
	and 030h		;4d49   ; Los bits 4 y 5: uno o dos jugadores
	jr z,L_4D7E		;4d4b
	ld a,(de)			;4d4d   ; A un jugador, 0x40 en 0xC002; a dos, 0x60
	or a			;4d4e
	ld a,040h		;4d4f
	jr z,L_4D55		;4d51
	ld a,060h		;4d53
L_4D55:
	ld (0c002h),a		;4d55   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),003h		;4d58   ; Estado 3
	inc hl			;4d5a
	ld c,000h		;4d5b
	ld (hl),c			;4d5d
	dec c			;4d5e
	jp 0993dh		;4d5f   ; DISCO: 57 bytes distintos del cartucho, con bytes de mas o de menos (tras vuelta_de_los_estados)
L_4D62:
	ld a,(0c000h)		;4d62
	cp 002h		;4d65   ; en el estado 2...
	jr nz,L_4D71		;4d67
	ld a,(0c001h)		;4d69
	cp 002h		;4d6c
	call nc,L_41AE		;4d6e   ; ...la ultima carga
L_4D71:
	ld a,001h		;4d71   ; estado 1
	ld (0c000h),a		;4d73
	ld a,0cdh		;4d76   ; el sonido 0xCD
	call 0ac00h		;4d78   ; al motor de sonido
	jp 09909h		;4d7b   ; al codigo de fase de 0x9800
L_4D7E:
	ld a,(de)			;4d7e   ; Y el bit de 0xC052 se invierte: cambia lo elegido
	xor 001h		;4d7f
	ld (de),a			;4d81
	ret			;4d82
escribe_el_turno:		; Con dos jugadores, el rotulo de 0x5060 o el de 0x506B segun de quien sea el turno
	ld a,(0c002h)		;4d83
	bit 5,a		;4d86   ; Bit 5 de 0xC002: solo con dos jugadores
	ret z			;4d88
	ld de,05060h		;4d89
	and 080h		;4d8c   ; Y el bit 7 dice cual de los dos
	jr z,L_4D93		;4d8e
	ld de,0506bh		;4d90
L_4D93:
	jp escribe_caracteres		;4d93
L_4D96:
	ld hl,0c057h		;4d96   ; Los 0xFA9 bytes desde 0xC057, a cero
	ld bc,00fa9h		;4d99
	ld d,h			;4d9c
	ld e,l			;4d9d
	inc e			;4d9e
	ld (hl),000h		;4d9f
	ldir		;4da1
	ld hl,04dc6h		;4da3   ; Tres naves y el aviso, de 0x4DC6
	ld de,0c060h		;4da6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld bc,00002h		;4da9
	ldir		;4dac
	ld hl,00010h		;4dae   ; 0x0010 en 0xE067: el primer premio de nave
	ld (0c067h),hl		;4db1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c002h)		;4db4   ; Con dos jugadores...
	and 020h		;4db7
	ret z			;4db9
	ld hl,0c060h		;4dba   ; ...los 0x30 bytes de estado se copian tambien al segundo
	ld de,0c090h		;4dbd
	ld bc,00030h		;4dc0
	ldir		;4dc3
	ret			;4dc5

; ----------------------------------------------------------------------
; DATOS dos_bytes_a_e060: Dos bytes (0x03, 0x01) que 0x4DA3 copia a 0xE060 con
;   LDIR.
;   0x4dc6..0x4dc8  (2 bytes)
DATA_dos_bytes_a_e060:
	defb 003h,001h	; 4dc6

; ======================================================================
; CODIGO 0x4dc8..0x4f19  (337 bytes)
; ======================================================================


baja_la_cortinilla:		; Baja 0xC004 y, por cada cuadro, borra una fila de la pantalla de abajo arriba; sale con signo cuando se acaba
	ld hl,0c004h		;4dc8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec (hl)			;4dcb   ; Al llegar por debajo de cero, se acabo la cortinilla
	ret m			;4dcc
	ld a,(hl)			;4dcd
	ld h,038h		;4dce   ; La fila sale de 0xC004 al reves: 0x1F menos la cuenta
	xor 01fh		;4dd0
	ld l,a			;4dd2
	ld b,016h		;4dd3   ; Veintidos filas de alto
	ld a,(0c000h)		;4dd5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En el estado 2 son veinticuatro
	cp 002h		;4dd8
	jr nz,L_4DDE		;4dda
	ld b,018h		;4ddc
L_4DDE:
	xor a			;4dde
	ld de,00020h		;4ddf   ; 0x20: la fila siguiente
L_4DE2:
	call 0d3f7h		;4de2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add hl,de			;4de5
	djnz L_4DE2		;4de6
quita_los_sprites_de_la_pantalla:		; Escribe 0xD0 en la VRAM 0x3B00: el atributo que le dice al VDP que ahi se acaban los sprites.
	ld hl,03b00h		;4de8
	ld a,0d0h		;4deb
	call 0d3f7h		;4ded   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	xor a			;4df0
	ret			;4df1
suma_a_la_puntuacion:		; Suma en BCD (lleva `daa`) sobre el marcador del jugador que dice 0xC002.
	ld a,(0c002h)		;4df2   ; El bit 6 de 0xC002 dice si hay partida
	add a,a			;4df5
	ret p			;4df6
	ld hl,0c05ch		;4df7
	jr nc,L_4DFE		;4dfa
	ld l,058h		;4dfc
L_4DFE:
	ld a,(hl)			;4dfe
	add a,e			;4dff
	daa			;4e00   ; El `daa`: la puntuacion va en BCD, tres bytes
	ld (hl),a			;4e01
	inc l			;4e02
	ld a,(hl)			;4e03
	adc a,d			;4e04
	daa			;4e05
	ld (hl),a			;4e06
	inc hl			;4e07
	ld a,(hl)			;4e08
	adc a,000h		;4e09
	daa			;4e0b
	ld (hl),a			;4e0c
	jr nc,L_4E19		;4e0d
	ld hl,09999h		;4e0f   ; Pasados los seis nueves, se clava en 999999
	ld (0c054h),hl		;4e12   ; DISCO: 15 bytes distintos del cartucho, con bytes de mas o de menos (tras suma_a_la_puntuacion)
	ld (0c055h),hl		;4e15
	ret			;4e18
L_4E19:
	ld d,(hl)			;4e19
	dec l			;4e1a
	ld e,(hl)			;4e1b
	ld hl,(0c067h)		;4e1c   ; 0xC067 es el proximo premio de nave
	ex de,hl			;4e1f
	call 0d360h		;4e20
	jr c,L_4E38		;4e23
	ld a,010h		;4e25   ; 0x1000 mas en BCD: el premio siguiente
	add a,e			;4e27
	daa			;4e28
	ld e,a			;4e29
	ld a,d			;4e2a
	adc a,000h		;4e2b
	daa			;4e2d
	ld d,a			;4e2e
	jr c,$+5		;4e2f
	ld (0c067h),de		;4e31   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call regala_una_nave		;4e35
L_4E38:
	ld a,(0c002h)		;4e38   ; Y de aqui abajo, el record
	add a,a			;4e3b
	ld hl,0c05eh		;4e3c
	jr nc,L_4E43		;4e3f
	ld l,05ah		;4e41
L_4E43:
	ld b,003h		;4e43   ; Tres bytes, del mas alto al mas bajo
	ld de,0c056h		;4e45   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,l			;4e48
L_4E49:
	ld a,(de)			;4e49   ; Si la puntuacion pasa al record...
	sub (hl)			;4e4a
	jr c,L_4E53		;4e4b
	ret nz			;4e4d
	dec l			;4e4e
	dec e			;4e4f
	djnz L_4E49		;4e50
	ret			;4e52
L_4E53:
	ld l,c			;4e53   ; ...el record se copia entero
	ld bc,00003h		;4e54
	ld e,056h		;4e57
	lddr		;4e59
	ret			;4e5b
regala_una_nave:		; Sube una nave en BCD, y si no hay explosion en marcha suena el aviso
	ld hl,0c060h		;4e5c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;4e5f   ; Una mas, en BCD
	add a,001h		;4e60
	daa			;4e62
	ret c			;4e63   ; Pasadas las noventa y nueve no se regala nada
	ld (hl),a			;4e64
	ld a,(0c1d0h)		;4e65   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con explosion en marcha, no suena
	and a			;4e68
	ret nz			;4e69
	ld a,015h		;4e6a   ; El sonido 0x15
	call 0ac00h		;4e6c
	jp pinta_las_naves		;4e6f
escribe_los_rotulos:		; Escribe con 0x4A0A los mensajes de 0x500E, 0x5021 y 0x5026.
	ld de,0500eh		;4e72
	call escribe_caracteres		;4e75
	ld a,(0c002h)		;4e78   ; El bit 7 de 0xC002 elige entre el rotulo 1P y el 2P
	ld de,05021h		;4e7b
	add a,a			;4e7e
	jr nc,L_4E84		;4e7f
	ld de,05026h		;4e81
L_4E84:
	call escribe_caracteres		;4e84
	call pinta_las_naves		;4e87
	call pinta_el_medidor_de_mejoras		;4e8a
pinta_los_marcadores:		; El record en la fila 23 y el marcador del jugador que toque, tres bytes en BCD cada uno
	ld de,0c056h		;4e8d   ; 0xC056: el record
	ld hl,03af6h		;4e90   ; Fila 23, columna 22
	call L_4EA4		;4e93
	ld a,(0c002h)		;4e96   ; Y el marcador del jugador de turno
	ld hl,03aeah		;4e99
	ld de,0c05eh		;4e9c
	add a,a			;4e9f
	jr nc,L_4EA4		;4ea0
	ld e,05ah		;4ea2   ; 0xE05A si es el segundo
L_4EA4:
	ld b,003h		;4ea4
	jr escribe_las_cifras		;4ea6
pinta_las_naves:		; La cifra de las naves; con menos de diez se apaga la de las decenas
	ld hl,03ae3h		;4ea8   ; Fila 23, columna 3
	ld de,0c060h		;4eab   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(de)			;4eae
	ld b,001h		;4eaf
	and 0f0h		;4eb1   ; Con el nibble alto a cero solo se pinta una cifra
	jr nz,escribe_las_cifras		;4eb3   ; Fila 23, columna 3: la cifra de las naves
	call pon_escritura_vram		;4eb5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	exx			;4eb8
	ld a,c			;4eb9   ; El puerto de datos, que 0x49B9 dejo en el C alternativo
	exx			;4eba
	ld c,a			;4ebb
	xor a			;4ebc
	out (c),a		;4ebd
	inc hl			;4ebf
	jr L_4ED3		;4ec0
escribe_las_cifras:		; Saca los digitos BCD por el puerto de datos, del mas bajo al mas alto y de dos en dos por byte
	call pon_escritura_vram		;4ec2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	exx			;4ec5
	ld a,c			;4ec6
	exx			;4ec7   ; Y la misma cuenta para las cifras del marcador
	ld c,a			;4ec8
L_4EC9:
	ld a,(de)			;4ec9   ; El nibble alto...
	rra			;4eca
	rra			;4ecb
	rra			;4ecc
	rra			;4ecd
	and 00fh		;4ece
	inc a			;4ed0
	out (c),a		;4ed1
L_4ED3:
	ld a,(de)			;4ed3   ; ...y el bajo
	and 00fh		;4ed4
	inc a			;4ed6   ; Mas uno: el caracter del cero no es el 0
	out (c),a		;4ed7
	dec de			;4ed9
	djnz L_4EC9		;4eda
	ret			;4edc
pinta_el_medidor_de_mejoras:		; Las seis casillas del medidor de la fila 22, cada una con sus cuatro caracteres
	ld hl,03ac4h		;4edd   ; Fila 22, columna 4
	call pon_escritura_vram		;4ee0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,0c131h		;4ee3   ; Seis casillas desde 0xC131
	ld bc,00601h		;4ee6
L_4EE9:
	push bc			;4ee9   ; Seis casillas del medidor
	call pinta_una_casilla_del_medidor		;4eea
	pop bc			;4eed
	inc c			;4eee
	djnz L_4EE9		;4eef
	ret			;4ef1
pinta_una_casilla_del_medidor:		; Los cuatro caracteres de esa casilla, apagados o encendidos, y en otro juego si es la elegida
	ld a,c			;4ef2
	add a,a			;4ef3   ; Por ocho: ocho bytes por casilla
	add a,a			;4ef4
	add a,a			;4ef5
	ld de,l4f11h		;4ef6
	call suma_a_a_de		;4ef9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;4efc
	inc hl			;4efd
	and a			;4efe   ; Con el byte a cero, la casilla va apagada
	jr z,L_4F04		;4eff
	ld de,04f49h		;4f01
L_4F04:
	ld a,(0c130h)		;4f04   ; Y 0xC130 dice cual esta elegida: esa lleva los otros cuatro
	cp c			;4f07
	jr nz,L_4F0E		;4f08
	inc de			;4f0a
	inc de			;4f0b
	inc de			;4f0c
	inc de			;4f0d
L_4F0E:
	ld b,004h		;4f0e   ; Cuatro caracteres por casilla
L_4F10:
	ld a,(de)			;4f10
L_4F11:
	exx			;4f11   ; El caracter, por el puerto de datos
	out (c),a		;4f12
	exx			;4f14
	inc de			;4f15
	djnz L_4F10		;4f16
	ret			;4f18

; ----------------------------------------------------------------------
; DATOS pares_de_5709 (tramo): Filas de ocho bytes que 0x4EF6 indexa con el
;   valor por ocho.
;   0x4f19..0x4f49  (48 bytes)  de 0x4f11..0x4f49 (56 bytes)
DATA_pares_de_5709_4F19:
	defb 015h,016h,017h,018h,02ch,02dh,02eh,02fh	; 4f19  ....,-./
	defb 019h,01ah,01bh,01ch,030h,031h,032h,033h	; 4f21  ....0123
	defb 01dh,01eh,01fh,020h,034h,035h,036h,037h	; 4f29  ... 4567
	defb 021h,022h,023h,024h,038h,039h,03ah,03bh	; 4f31  !"#$89:.
	defb 025h,026h,027h,028h,03ch,03dh,03eh,03fh	; 4f39  %&'(<=>?
	defb 02bh,029h,02ah,02bh,042h,040h,041h,042h	; 4f41  +)*+B@AB

; ----------------------------------------------------------------------
; DATOS fila_alternativa: La fila de ocho bytes a la que 0x56C1 del cartucho
;   cambia cuando el byte anterior no es cero.
;   0x4f49..0x4f51  (8 bytes)
DATA_fila_alternativa:
	defb 02bh,02bh,02bh,00ch,042h,042h,042h,042h	; 4f49  +++.BBBB

; ======================================================================
; CODIGO 0x4f51..0x4f9a  (73 bytes)
; ======================================================================


cambia_b_bytes:		; Intercambia B bytes entre HL y DE, uno a uno
	ld c,(hl)			;4f51   ; B bytes, uno a uno
	ld a,(de)			;4f52
	ld (hl),a			;4f53
	ld a,c			;4f54
	ld (de),a			;4f55
	inc hl			;4f56
	inc de			;4f57
	djnz cambia_b_bytes		;4f58
	ret			;4f5a
casilla_a_direccion_de_ram:		; De la casilla de pantalla que hay en HL saca la direccion del mapa en RAM: fila por 0x20 mas columna, sobre 0xCD00
	ld a,l			;4f5b
	rra			;4f5c
	rra			;4f5d
	rra			;4f5e
	rra			;4f5f
	rr h		;4f60   ; Cuatro desplazamientos de HL entero: se parte por dieciseis
	rra			;4f62
	rr h		;4f63
	rra			;4f65
	rr h		;4f66
	ld l,h			;4f68
	and 003h		;4f69   ; Los dos bits que quedan...
	add a,0cdh		;4f6b   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `add a,0edh` -> `add a,0cdh`; `ld (0e043h),a` -> `ld (0c043h),a`; `call 00093h` -> `call 0d411h`; `call 049e9h` -> `call 0ac00h`
	ld h,a			;4f6d
	ret			;4f6e
arranca_la_maquina:		; Calla el PSG, pide el sonido 0xCD, borra los 16 KB de VRAM y programa los ocho registros
	ld a,0b8h		;4f6f   ; 0xB8 en el registro 7 del PSG: los tres canales callados
	ld (0c043h),a		;4f71
	ld e,a			;4f74
	ld a,007h		;4f75
	call 0d411h		;4f77
	ld a,0cdh		;4f7a
	call 0ac00h		;4f7c
	ld hl,00000h		;4f7f   ; Los 0x4000 del cartucho bytes de la VRAM, a cero
	ld bc,04000h		;4f82
	xor a			;4f85
	call L_49D3		;4f86   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_4F89:
	ld hl,04f9ah		;4f89
	ld d,008h		;4f8c
	ld c,000h		;4f8e
L_4F90:
	ld b,(hl)			;4f90
	call 0d379h		;4f91   ; WRTVDP de 0xD300 (sin BIOS)
	inc hl			;4f94
	inc c			;4f95
	dec d			;4f96   ; los D registros
	jr nz,L_4F90		;4f97
	ret			;4f99

; ----------------------------------------------------------------------
; DATOS registros_del_vdp: Los ocho valores con los que 0x5749 del cartucho
;   programa los registros 0 a 7 del VDP, uno detras de otro, llamando a
;   WRTVDP (0x0047) con B = el valor y C = el numero de registro. Salen de
;   ahi: patrones en 0x2000, colores en 0x0000, nombres en 0x3800, atributos
;   de sprite en 0x3B00 y patrones de sprite en 0x1800.
;   0x4f9a..0x4fa2  (8 bytes)
DATA_registros_del_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0e4h	; 4f9a  .....v..

; ======================================================================
; CODIGO 0x4fa2..0x4ffd  (91 bytes)
; ======================================================================


pon_el_color_del_borde:		; Escribe B en el registro 7 del VDP: el color del borde y del fondo
	ld c,007h		;4fa2
	jp 0d35dh		;4fa4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
lee_el_mando:		; Junta joystick y teclado en 0xC009 y deja en 0xC008 lo que acaba de pulsarse
	call junta_joystick_y_teclado		;4fa7
	ld hl,0c009h		;4faa
lo_recien_pulsado:		; Guarda lo de ahora y, con un xor y un and, deja en el byte de al lado solo lo que acaba de bajar
	ld c,(hl)			;4fad   ; Lo que ha cambiado y esta puesto: lo recien pulsado
	ld (hl),a			;4fae
	xor c			;4faf
	and (hl)			;4fb0
	dec hl			;4fb1
	ld (hl),a			;4fb2
	ret			;4fb3
lee_el_mando_sin_guardar:		; Lo mismo pero sin apuntarlo: se usa desde la vuelta de los estados
	ld e,08fh		;4fb4
	call lee_el_joystick		;4fb6
	and 03fh		;4fb9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los seis bits bajos: cuatro flechas y dos disparos
	jr L_4FC4		;4fbb
junta_joystick_y_teclado:		; Lee el joystick del puerto 1 por el PSG y le suma las teclas de las filas 4 y 8, corridas hasta los mismos bits
	ld e,08fh		;4fbd
	call lee_el_joystick		;4fbf
	and 03fh		;4fc2
L_4FC4:
	push af			;4fc4
	ld a,004h		;4fc5
	call 0d422h		;4fc7   ; SNSMAT de la fila 4
	cpl			;4fca
	and 00ch		;4fcb   ; Sus bits 2 y 3
L_4FCD:
	ld e,a			;4fcd
	jr z,junta_la_fila_ocho		;4fce
	ld e,020h		;4fd0
junta_la_fila_ocho:		; Coge de la fila 8 del teclado las flechas y el espacio y las corre hasta los bits del joystick
	ld a,008h		;4fd2   ; SNSMAT de la fila 8
	call 0d422h		;4fd4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y la fila 8, la de las flechas y el espacio
	cpl			;4fd7
	rrca			;4fd8   ; Corrida dos veces: los bits caen donde el joystick
	rrca			;4fd9
	ld b,a			;4fda
	and 004h		;4fdb   ; El bit del espacio
	or e			;4fdd
	ld c,a			;4fde
	ld a,b			;4fdf
	rrca			;4fe0
	rrca			;4fe1
	ld b,a			;4fe2
	and 018h		;4fe3   ; Las dos flechas de en medio
	or c			;4fe5
	ld c,a			;4fe6
	ld a,b			;4fe7
	rrca			;4fe8
	and 003h		;4fe9   ; Y las otras dos
	or c			;4feb
	pop bc			;4fec
	or b			;4fed
	ret			;4fee
lee_el_joystick:		; El registro 15 del PSG elige el puerto y el 14 lo lee; llega al reves, y por eso el cpl
	ld a,00fh		;4fef
	call 0d411h		;4ff1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,00eh		;4ff4
	di			;4ff6
	call 0d41bh		;4ff7
	ei			;4ffa
	cpl			;4ffb   ; Un cpl: en el PSG lo pulsado es un cero
	ret			;4ffc

; ----------------------------------------------------------------------
; DATOS mensajes: Los textos de la pantalla, con SUS PROPIOS CODIGOS DE
;   CARACTER: 0x00 es el espacio, 0x10 a 0x19 son las cifras 0 a 9 y 0x21 a
;   0x3A las letras (o sea, ASCII menos 0x20). Se leen con dos rutinas
;   distintas, y las dos empiezan cogiendo del propio flujo la direccion de
;   VRAM: 0x4A0A escribe caracter a caracter (0xFE = viene otra direccion,
;   0xFF = fin) y 0x4A25 los descomprime con el formato de 0x4A2B. Por ahi
;   salen "software", "konami", "1986", "play select", "1 player", "2
;   players", "player 1", "player 2", "game over" y "continue". Cada mensaje
;   empieza donde lo pide su llamador: 0x4FFD (0x52E2 del cartucho,
;   comprimido), 0x500E (0x5632 del cartucho), 0x5021 (0x563B del cartucho),
;   0x5026 (0x5641 del cartucho), 0x502B (0x5BCA del cartucho), 0x5048 (0x538A
;   del cartucho), 0x5052 (0x538F del cartucho), 0x505D (0x5BF1 del cartucho),
;   0x5060 (0x53B8 del cartucho y 0x554B del cartucho), 0x506B (0x5552 del
;   cartucho) y 0x5076 (0x54E0 del cartucho).
;   0x4ffd..0x5091  (148 bytes)
DATA_mensajes:
	defb 04ah,039h,00ch,05ah,080h,06ch,039h,088h,033h,02fh,026h,034h,037h,021h,032h,025h	; 4ffd  J9.Z.l9.3/&47!2%
	defb 000h,0f3h,03ah,00eh,00fh,0feh,0e2h,03ah,00bh,0feh,0f0h,03ah,001h,001h,0feh,0fch	; 500d  ..:....:...:....
	defb 03ah,001h,001h,0ffh,0e7h,03ah,002h,012h,0ffh,0e7h,03ah,003h,012h,0ffh,04ah,039h	; 501d  :....:....:...J9
	defb 01ah,02bh,02fh,02eh,021h,02dh,029h,000h,011h,019h,018h,016h,0feh,0cbh,039h,030h	; 502d  .+/.!-).......90
	defb 02ch,021h,039h,000h,033h,025h,02ch,025h,023h,034h,0feh,02dh,03ah,011h,030h,02ch	; 503d  ,!9.3%,%#4.-:.0,
	defb 021h,039h,025h,032h,0ffh,06dh,03ah,012h,030h,02ch,021h,039h,025h,032h,033h,0ffh	; 504d  !9%2.m:.0,!9%23.
	defb 01bh,01ch,0ffh,00ch,039h,030h,02ch,021h,039h,025h,032h,000h,011h,0ffh,00ch,039h	; 505d  ....90,!9%2....9
	defb 030h,02ch,021h,039h,025h,032h,000h,012h,0ffh,04bh,039h,027h,021h,02dh,025h,000h	; 506d  0,!9%2...K9'!-%.
	defb 000h,02fh,036h,025h,032h,0feh,08bh,039h,023h,02fh,02eh,034h,029h,02eh,035h,025h	; 507d  ./6%2..9#/.4).5%
	defb 000h,026h,015h,0ffh	; 508d

; ======================================================================
; CODIGO 0x5091..0x513d  (172 bytes)
; ======================================================================


carga_el_marcador:		; Vuelca en la VRAM 0x2080 y 0x2100 los patrones de 0x5146 y 0x51AE, por los tres tercios.
	ld de,05146h		;5091   ; Los 104 bytes de 0x5146: las cifras y las letras del marcador
	ld hl,02080h		;5094   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld bc,00068h		;5097
	call vuelca_tres_tercios		;509a
	ld de,051aeh		;509d   ; Y los 216 de 0x51AE, que son el resto de la fuente
	ld hl,02100h		;50a0
	ld bc,000d8h		;50a3
	call vuelca_tres_tercios		;50a6
	ld a,0f0h		;50a9   ; 0xF0 en 0x158 casillas de color: blanco sobre transparente
	ld hl,00080h		;50ab
	ld bc,00158h		;50ae
	jp llena_tres_tercios		;50b1
carga_el_marcador_en_dos_tercios:		; Lo mismo que 0x49AC pero solo en el primero y el segundo tercio, y esta vez de uno en uno
	ld de,05146h		;50b4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,02080h		;50b7
	ld bc,00068h		;50ba
	call L_49CF		;50bd
	ld de,051aeh		;50c0
	ld hl,02100h		;50c3
	ld bc,000d8h		;50c6
	call L_49CF		;50c9
	ld a,0f0h		;50cc
	ld hl,00080h		;50ce
	ld bc,00158h		;50d1
	call L_49D3		;50d4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,05146h		;50d7   ; Y otra vez en el segundo tercio, en 0x2880
	ld hl,02880h		;50da
	ld bc,00068h		;50dd
	call L_49CF		;50e0
	ld de,051aeh		;50e3
	ld hl,02900h		;50e6
	ld bc,000d8h		;50e9
	call L_49CF		;50ec
	ld a,0f0h		;50ef
	ld hl,00880h		;50f1
	ld bc,00158h		;50f4
	jp L_49D3		;50f7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
carga_la_fuente_de_la_fase:		; Deja en blanco 0x90 casillas de color del tercer tercio y sube ahi las cifras y los nueve caracteres de 0x513D
	ld hl,01008h		;50fa   ; 0x50 casillas de color a blanco...
	ld bc,00050h		;50fd
	ld a,0f0h		;5100
	call L_49D3		;5102   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,01068h		;5105   ; ...y 0x40 mas
	ld bc,00040h		;5108
	ld a,0f0h		;510b
	call L_49D3		;510d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,05146h		;5110   ; Las cifras, en la VRAM 0x3008
	ld hl,03008h		;5113
	ld bc,00050h		;5116
	call L_49CF		;5119
	ld hl,03068h		;511c   ; Y de aqui abajo, los caracteres sueltos de la lista de 0x513D
	call pon_escritura_vram		;511f
	exx			;5122
	ld hl,0513dh		;5123
sube_los_caracteres_sueltos:		; Por cada numero de la lista, sus ocho bytes de 0x51AE; el 0x00 la acaba
	ld a,(hl)			;5126
	inc hl			;5127
	and a			;5128   ; El 0x00 acaba la lista
	ret z			;5129
	add a,a			;512a   ; Por ocho: ocho bytes por caracter
	add a,a			;512b
	add a,a			;512c
	ld de,051aeh		;512d
	call suma_a_a_de		;5130   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,008h		;5133   ; Ocho bytes por el puerto de datos
L_5135:
	ld a,(de)			;5135
	inc de			;5136
	out (c),a		;5137
	djnz L_5135		;5139
	jr sube_los_caracteres_sueltos		;513b

; ----------------------------------------------------------------------
; DATOS orden_de_dibujo: Nueve bytes que 0x58E3 del cartucho recorre despues
;   de poner la VRAM en 0x3068.
;   0x513d..0x5146  (9 bytes)
DATA_orden_de_dibujo:
	defb 007h,008h,009h,00dh,00fh,010h,012h,016h,000h	; 513d  .........

; ----------------------------------------------------------------------
; DATOS patrones_2080: Ciento cuatro bytes en crudo que 0x585A del cartucho
;   pasa a 0x4964 del cartucho con HL=0x2080: se copian a los tres tercios.
;   0x5146..0x51ae  (104 bytes)
DATA_patrones_2080:
	defb 000h,01ch,022h,063h,063h,063h,022h,01ch	; 5146  .."ccc".
	defb 000h,018h,038h,018h,018h,018h,018h,07eh	; 514e  ..8....~
	defb 000h,03eh,063h,003h,00eh,03ch,070h,07fh	; 5156  .>c..<p.
	defb 000h,03eh,063h,003h,00eh,003h,063h,03eh	; 515e  .>c...c>
	defb 000h,00eh,01eh,036h,066h,066h,07fh,006h	; 5166  ...6ff..
	defb 000h,07fh,060h,07eh,063h,003h,063h,03eh	; 516e  ..`~c.c>
	defb 000h,03eh,063h,060h,07eh,063h,063h,03eh	; 5176  .>c`~cc>
	defb 000h,07fh,063h,006h,00ch,018h,018h,018h	; 517e  ..c.....
	defb 000h,03eh,063h,063h,03eh,063h,063h,03eh	; 5186  .>cc>cc>
	defb 000h,03eh,063h,063h,03fh,003h,063h,03eh	; 518e  .>cc?.c>
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; 5196  <B....B<
	defb 0c0h,060h,078h,07eh,0bfh,0bfh,07fh,0f0h	; 519e  .`x~....
	defb 000h,000h,000h,000h,0e0h,0feh,080h,000h	; 51a6  ........

; ----------------------------------------------------------------------
; DATOS patrones_2100: Doscientos diecisiete bytes en crudo que 0x5866 del
;   cartucho pasa a 0x4964 del cartucho con HL=0x2100.
;   0x51ae..0x5286  (216 bytes)
DATA_patrones_2100:
	defb 000h,000h,000h,000h,07eh,000h,000h,000h	; 51ae  ....~...
	defb 000h,01ch,036h,063h,063h,07fh,063h,063h	; 51b6  ..6cc.cc
	defb 000h,07eh,063h,063h,07eh,063h,063h,07eh	; 51be  .~cc~cc~
	defb 000h,03eh,063h,060h,060h,060h,063h,03eh	; 51c6  .>c```c>
	defb 000h,07ch,066h,063h,063h,063h,066h,07ch	; 51ce  .|fcccf|
	defb 000h,07fh,060h,060h,07eh,060h,060h,07fh	; 51d6  ..``~``.
	defb 000h,07fh,060h,060h,07eh,060h,060h,060h	; 51de  ..``~```
	defb 000h,03eh,063h,060h,067h,063h,063h,03fh	; 51e6  .>c`gcc?
	defb 000h,063h,063h,063h,07fh,063h,063h,063h	; 51ee  .ccc.ccc
	defb 000h,03ch,018h,018h,018h,018h,018h,03ch	; 51f6  .<.....<
	defb 000h,01fh,006h,006h,006h,006h,066h,03ch	; 51fe  ......f<
	defb 000h,063h,066h,06ch,078h,07ch,06eh,067h	; 5206  .cflx|ng
	defb 000h,060h,060h,060h,060h,060h,060h,07fh	; 520e  .``````.
	defb 000h,063h,077h,07fh,07fh,06bh,063h,063h	; 5216  .cw..kcc
	defb 000h,063h,073h,07bh,07fh,06fh,067h,063h	; 521e  .cs{.ogc
	defb 000h,03eh,063h,063h,063h,063h,063h,03eh	; 5226  .>ccccc>
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h	; 522e  .~ccc~``
	defb 000h,03eh,063h,063h,063h,06fh,066h,03dh	; 5236  .>cccof=
	defb 000h,07eh,063h,063h,062h,07ch,066h,063h	; 523e  .~ccb|fc
	defb 000h,03eh,063h,060h,03eh,003h,063h,03eh	; 5246  .>c`>.c>
	defb 000h,07eh,018h,018h,018h,018h,018h,018h	; 524e  .~......
	defb 000h,063h,063h,063h,063h,063h,063h,03eh	; 5256  .cccccc>
	defb 000h,063h,063h,063h,063h,036h,01ch,008h	; 525e  .cccc6..
	defb 000h,063h,063h,06bh,06bh,07fh,077h,022h	; 5266  .cckk.w"
	defb 000h,063h,076h,03ch,01ch,01eh,037h,063h	; 526e  .cv<..7c
	defb 000h,066h,066h,07eh,03ch,018h,018h,018h	; 5276  .ff~<...
	defb 000h,07fh,007h,00eh,01ch,038h,070h,07fh	; 527e  .....8p.

; ======================================================================
; CODIGO 0x5286..0x532e  (168 bytes)
; ======================================================================


L_5286:
	ld a,(0c061h)		;5286   ; DISCO: 72 bytes distintos del cartucho, con bytes de mas o de menos (tras arranca_la_cortinilla_del_logo)
	cp 009h		;5289
	ret c			;528b
	call suelta_uno		;528c
	jr z,L_5286		;528f
	ret c			;5291
	ld hl,0c127h		;5292
	inc (hl)			;5295
	jr L_5286		;5296
suelta_lo_que_toque:		; De la fase novena en adelante, y solo en los pasos con columna nueva, va soltando lo que diga el guion hasta que se acaba
	ld a,(0c061h)		;5298
	cp 009h		;529b   ; Por debajo de la novena, no
	ret c			;529d
	ld a,(0c100h)		;529e   ; Y solo en los pasos que meten columna
	and a			;52a1
	ret z			;52a2
	ld a,0f8h		;52a3   ; 0xF8 en 0xCC04
	ld (0cc04h),a		;52a5
L_52A8:
	call suelta_uno		;52a8
	jr z,L_52A8		;52ab
	ret			;52ad
suelta_uno:		; Mira si toca soltar algo aqui; si si, saca del guion la posicion y el tipo y llama al motor del banco 1
	call L_52D8		;52ae
	ret nz			;52b1
	ld hl,0c127h		;52b2   ; 0xC127 avanza al renglon siguiente del guion
	inc (hl)			;52b5
	ld a,c			;52b6
	and 0f8h		;52b7   ; Los cinco bits altos: la Y
	ld e,a			;52b9
	ld a,(0cc04h)		;52ba
	ld d,a			;52bd
	ld a,c			;52be
	and 003h		;52bf
	bit 2,c		;52c1   ; El bit 2 reparte entre dos tipos
	jp z,L_52D0		;52c3
	add a,003h		;52c6
	ld c,a			;52c8
	add a,013h		;52c9
L_52CB:
	call saca_un_objeto		;52cb
	xor a			;52ce
	ret			;52cf
L_52D0:
	add a,003h		;52d0
	ld c,a			;52d2
	ld a,019h		;52d3
	jp L_52CB		;52d5   ; DISCO: 48 bytes distintos del cartucho, con bytes de mas o de menos (tras suelta_uno)
L_52D8:
	ld hl,02a66h		;52d8   ; La tabla de 0x2A66, indexada por la fase
	ld a,(0c061h)		;52db
	call dame_palabra		;52de
	push de			;52e1
	ld a,(0c127h)		;52e2   ; 0xC127: por que renglon del guion va
	ld h,a			;52e5
	ld e,003h		;52e6   ; Tres bytes por renglon
	call multiplica_h_por_e		;52e8
	pop de			;52eb
	add hl,de			;52ec
	ld c,(hl)			;52ed   ; El primero, el tipo; los otros dos, la distancia
	inc hl			;52ee
	ld e,(hl)			;52ef
	inc hl			;52f0
	ld d,(hl)			;52f1
	ld hl,(0c063h)		;52f2
	call 0d360h		;52f5
	ret			;52f8
corre_los_doce_objetos:		; Los doce objetos de 0xC300, de 0x20 en 0x20 bytes: a cada uno su motor y luego 0x5497
	ld ix,0c300h		;52f9
	ld b,00ch		;52fd   ; Doce objetos
L_52FF:
	push bc			;52ff
	call despacha_el_motor_del_objeto		;5300
	call mira_si_el_objeto_se_ha_ido		;5303
	pop bc			;5306
	ld de,00020h		;5307   ; Treinta y dos bytes por objeto
	add ix,de		;530a
	djnz L_52FF		;530c
	ret			;530e
despacha_el_motor_del_objeto:		; El primer byte dice de que es el objeto; con la pantalla parada (0xC1C0) hay tres casos, y si no, la tabla de treinta y uno
	ld c,(ix+000h)		;530f
	ld a,(0c1c0h)		;5312   ; DISCO: cambia en despacha_el_motor_del_objeto; en el cartucho, `ld a,(0e1c0h) / and a / jp z,L_5DF6` | 0xC1C0 distinto de cero: la pantalla esta parada
	and a			;5315
	jp z,L_5327		;5316
	ld a,c			;5319
	cp 001h		;531a
	jp z,apunta_el_canon		;531c
	cp 015h		;531f
	jp z,anima_cuatro_dibujos		;5321
	jp se_corre_con_el_scroll_ocho		;5324
L_5327:
	ld a,c			;5327
	and a			;5328
	ret z			;5329   ; El tipo 0 es la ranura vacia
	dec a			;532a
	call despachador		;532b

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_5DFA: Treinta y una palabras pegadas detras del
;   `call 0x400D` de 0x5DFA del cartucho. Es la tabla mas grande del cartucho,
;   y casi todos sus destinos estan en OTRO banco: manda a 0x8000 del cartucho
;   y a 0xA000 del cartucho, o sea a los bancos 2 y 3. (con 62 bytes distintos
;   del cartucho)
;   0x532e..0x536c  (62 bytes)
DATA_tabla_del_despachador_5DFA:
	defb 068h,077h,014h,08fh,098h,08eh,0c5h,08eh,05dh,090h,0bch,08fh,018h,054h,021h,093h	; 532e  hw......]....T!.
	defb 097h,093h,0f6h,093h,075h,09bh,007h,09ch,0bah,099h,080h,054h,0f5h,066h,0f8h,066h	; 533e  ....u......T.f.f
	defb 06ch,053h,06ch,053h,06ch,053h,0f9h,053h,06fh,053h,06ch,053h,03bh,08eh,03bh,08eh	; 534e  lSlSlS.SoSlS....	DISCO: datos distintos del cartucho (datos tabla_del_despachador_5DFA) (desde 0x534E, 6 bytes)
	defb 06ch,053h,041h,08eh,0d4h,09fh,080h,054h,0beh,0a0h,0a2h,0a3h,03ch,0a4h	; 535e  lSA....T....<.

; ======================================================================
; CODIGO 0x536c..0x538e  (34 bytes)
; ======================================================================


L_536C:
	jp se_corre_con_el_scroll_ocho		;536c   ; DISCO: cambia en datos tabla_del_despachador_5DFA; en el cartucho, `jp 09251h / ld a,(ix+002h) / inc (ix+002h)`
anima_cuatro_dibujos:		; Los diecisis primeros cuadros del objeto van cambiando entre los cuatro pares de caracter y color de 0x538E
	ld a,(ix+002h)		;536f
	inc (ix+002h)		;5372   ; Un cuadro mas para este objeto
	cp 010h		;5375   ; Pasados dieciseis, se acaba la animacion
	jr nc,$+31		;5377
	rra			;5379   ; Un bit de por medio: cada dibujo dura dos cuadros
	and 006h		;537a
	ld hl,0538eh		;537c
	call suma_a_a_hl		;537f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;5382
	ld (ix+00ch),a		;5383   ; El caracter en el byte 12 y el color en el 13
	inc hl			;5386
	ld a,(hl)			;5387
	ld (ix+00dh),a		;5388
	jp se_corre_con_el_scroll_ocho		;538b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)

; ----------------------------------------------------------------------
; DATOS caracteres_de_5E4B: Ocho bytes que 0x537C indexa con (A AND 6) y mete
;   en (IX+0x0C).
;   0x538e..0x5396  (8 bytes)
DATA_caracteres_de_5E4B:
	defb 078h,00fh,07ch,009h,080h,006h,084h,00dh	; 538e  x.|.....

; ======================================================================
; CODIGO 0x5396..0x5414  (126 bytes)
; ======================================================================


objeto_a_explosion:		; Convierte el objeto en explosion: le pone el tipo 0x12 o 0x13, su caracter, y le cuadra la X y la Y a la rejilla
	ld a,(ix+011h)		;5396   ; El byte 17 dice si el objeto pertenece a un grupo
	and a			;5399
	jr z,L_53B9		;539a
	ld a,(ix+012h)		;539c
	call busca_el_grupo		;539f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Se busca el grupo en la tabla de 0xC900
	jp c,apaga_el_objeto		;53a2
	ld a,(hl)			;53a5
	inc l			;53a6
	inc l			;53a7
	dec (hl)			;53a8   ; Baja la cuenta del grupo; hasta que no llega a cero, no revienta
	jp nz,apaga_el_objeto		;53a9
	dec l			;53ac
	dec l			;53ad
	ld (hl),000h		;53ae
	and 007h		;53b0
	ld a,012h		;53b2
	jr nz,L_53C6		;53b4
	inc a			;53b6
	jr L_53C6		;53b7
L_53B9:
	ld a,(ix+00eh)		;53b9   ; Sin grupo, manda el byte 14
	and a			;53bc
	jp z,apaga_el_objeto		;53bd
	dec a			;53c0
	ld a,012h		;53c1
	jr z,L_53C6		;53c3
	inc a			;53c5
L_53C6:
	ld (ix+000h),a		;53c6   ; Tipo 0x12 o 0x13: los dos tamanos de explosion
	add a,00fh		;53c9
	ld (ix+00ch),a		;53cb
	ld (ix+00bh),001h		;53ce   ; El byte 11 a uno: se dibuja con caracteres
	ld (ix+01bh),001h		;53d2
	ld a,(ix+004h)		;53d6   ; La Y, cuadrada a ocho y mas cuatro
	and 0f8h		;53d9
	add a,004h		;53db
	ld (ix+004h),a		;53dd
	ld a,(ix+006h)		;53e0   ; Y la X, cuadrada a ocho
	and 0f8h		;53e3
	ld (ix+006h),a		;53e5
	jp se_corre_con_el_scroll_ocho		;53e8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
busca_el_grupo:		; Recorre las cuatro fichas de tres bytes de 0xC900 buscando el grupo de A; sale con acarreo si no esta
	ld hl,0c900h		;53eb
	ld b,004h		;53ee   ; Cuatro grupos
L_53F0:
	cp (hl)			;53f0
	ret z			;53f1
	inc l			;53f2   ; Tres bytes por grupo
	inc l			;53f3
	inc l			;53f4
	djnz L_53F0		;53f5
	scf			;53f7
	ret			;53f8
anima_cuatro_caracteres:		; Los dieciseis primeros cuadros, un caracter de 0x5414 cada cuatro; pasados, el objeto revienta
	ld a,(ix+002h)		;53f9
	inc (ix+002h)		;53fc
	cp 010h		;53ff   ; Pasados dieciseis, a explotar
	jr nc,objeto_a_explosion		;5401
	rra			;5403   ; Dos bits de por medio: cada dibujo dura cuatro cuadros
	rra			;5404
	and 003h		;5405
	ld hl,05414h		;5407   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call suma_a_a_hl		;540a
	ld a,(hl)			;540d
	ld (ix+00ch),a		;540e
	jp se_corre_con_el_scroll_ocho		;5411

; ----------------------------------------------------------------------
; DATOS caracteres_de_5ED6: Cuatro bytes (0xF0, 0xF4, 0xF8, 0xFC) que 0x5407
;   indexa con (A AND 3).
;   0x5414..0x5418  (4 bytes)
DATA_caracteres_de_5ED6:
	defb 0f0h,0f4h,0f8h,0fch	; 5414

; ======================================================================
; CODIGO 0x5418..0x5478  (96 bytes)
; ======================================================================


mueve_el_bicho_de_la_escotilla:		; Cada cuatro cuadros cambia de dibujo, se corre con la pantalla y, cuando la nave le cruza la fila, se gira
	ld a,(0c003h)		;5418
	and 003h		;541b   ; Uno de cada cuatro cuadros
	jr nz,L_5431		;541d
	inc (ix+002h)		;541f
	ld a,(ix+002h)		;5422
	and 007h		;5425   ; Ocho dibujos en redondo
	ld hl,05478h		;5427
	call suma_a_a_hl		;542a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;542d
	ld (ix+00ch),a		;542e
L_5431:
	ld a,(ix+001h)		;5431
	and a			;5434
	ret nz			;5435
	ld a,(0c100h)		;5436   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En los pasos con columna nueva, se corre ocho puntos a la izquierda
	and a			;5439
	jr z,L_5444		;543a
	ld a,(ix+006h)		;543c
	sub 008h		;543f
	ld (ix+006h),a		;5441
L_5444:
	ld a,(0c204h)		;5444   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC204 es la fila de la nave, y el bit 7 del byte 8 el signo de su velocidad vertical
	bit 7,(ix+008h)		;5447
	jr nz,L_5453		;544b
	cp (ix+004h)		;544d
	ret nc			;5450
	jr el_bicho_se_gira		;5451
L_5453:
	cp (ix+004h)		;5453
	ret c			;5456
el_bicho_se_gira:		; Para de subir o bajar -la velocidad de los bytes 7 y 8 a cero- y toma 0xFC00 en la horizontal: se lanza hacia la nave
	inc (ix+001h)		;5457
	xor a			;545a
	ld (ix+007h),a		;545b
	ld (ix+008h),a		;545e
	ld hl,0fc00h		;5461   ; 0xFC00 en los bytes 9 y 10: cuatro puntos por cuadro hacia la izquierda
	ld (ix+009h),l		;5464
	ld (ix+00ah),h		;5467
	ld a,(0c066h)		;546a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC066 son las fases jugadas: de la segunda vuelta en adelante, al girarse dispara
	and a			;546d
	ret z			;546e
	ld e,(ix+004h)		;546f
	ld d,(ix+006h)		;5472
	jp dispara_el_enemigo		;5475

; ----------------------------------------------------------------------
; DATOS animacion_de_5EF6: Ocho bytes (4,5,6,7,8,7,6,5) que 0x5427 indexa con
;   el contador (IX+2) AND 7: la ida y vuelta de una animacion.
;   0x5478..0x5480  (8 bytes)
DATA_animacion_de_5EF6:
	defb 004h,005h,006h,007h,008h,007h,006h,005h	; 5478  ........

; ======================================================================
; CODIGO 0x5480..0x55af  (303 bytes)
; ======================================================================


mira_si_choca_con_el_mapa:		; Le pasa al banco 2 la X y la Y del objeto, con ocho de correccion segun el bit 0 del byte 8
	ld l,(ix+004h)		;5480
	ld h,(ix+006h)		;5483
	bit 0,(ix+008h)		;5486   ; El bit 0 del byte 8 dice si hay que correr la Y
	jr nz,L_5490		;548a
	ld a,008h		;548c
	add a,l			;548e
	ld l,a			;548f
L_5490:
	call choca_con_el_mapa		;5490   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret nc			;5493
	jp apaga_el_objeto		;5494
mira_si_el_objeto_se_ha_ido:		; Los tipos del 2 al 0x10 y del 0x1B al 0x1D suman su velocidad y, si se salen de la pantalla, se apagan
	ld a,(ix+000h)		;5497
	cp 002h		;549a   ; Los tipos 0 y 1 no se mueven asi
	ret c			;549c
	cp 01eh		;549d   ; Y el 0x1E tampoco
	ret z			;549f
	cp 011h		;54a0   ; Del 0x11 al 0x1A, tampoco
	jr c,L_54A7		;54a2
	cp 01bh		;54a4
	ret c			;54a6
L_54A7:
	call suma_la_velocidad		;54a7
	jr nc,apaga_el_objeto		;54aa
	ret			;54ac
suma_la_velocidad:		; Le suma al objeto sus dos velocidades de 16 bits y devuelve si sigue dentro de la pantalla
	push ix		;54ad
	pop hl			;54af
	inc l			;54b0   ; Los bytes 3 y 4: la Y de 16 bits
	inc l			;54b1
	inc l			;54b2
	ld d,h			;54b3
	ld e,l			;54b4
	inc e			;54b5   ; Y los 7 y 8: su velocidad
	inc e			;54b6
	inc e			;54b7
	inc e			;54b8
	call suma_una_palabra		;54b9
	call suma_una_palabra		;54bc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+004h)		;54bf   ; Pasada la Y 0xB0 o la X 0xF9, el objeto se ha ido
	cp 0b0h		;54c2
	ret nc			;54c4
	ld a,(ix+006h)		;54c5
	cp 0f9h		;54c8
	ret			;54ca
suma_una_palabra:		; Suma dos bytes de DE sobre los dos de HL, con acarreo
	ld a,(de)			;54cb   ; El byte bajo...
	add a,(hl)			;54cc
	ld (hl),a			;54cd
	inc l			;54ce
	inc e			;54cf
	ld a,(de)			;54d0   ; ...y el alto con el acarreo
	adc a,(hl)			;54d1
	ld (hl),a			;54d2
	inc l			;54d3
	inc e			;54d4
	ret			;54d5
apaga_el_objeto:		; Libera la ranura y baja la cuenta de objetos vivos; si iba en grupo, baja tambien la del grupo
	ld a,(ix+000h)		;54d6
	cp 01eh		;54d9   ; El tipo 0x1E ocupa tres ranuras
	jr z,apaga_las_tres_ranuras		;54db
	ld hl,0c126h		;54dd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC126 lleva la cuenta de objetos vivos
	dec (hl)			;54e0
	xor a			;54e1
	ld (ix+000h),a		;54e2
	ld (ix+01bh),a		;54e5
	bit 0,(ix+011h)		;54e8   ; El bit 0 del byte 17: pertenece a un grupo
	ret z			;54ec   ; El bit 0 del byte 17: el objeto iba en un grupo
	ld a,(ix+012h)		;54ed
	call busca_el_grupo		;54f0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Se busca su grupo en la tabla de 0xC900
	ret c			;54f3
	inc l			;54f4   ; Baja la cuenta del grupo
	dec (hl)			;54f5
	ret nz			;54f6
	dec l			;54f7
	ld (hl),000h		;54f8   ; Y al llegar a cero, el grupo se cierra
	ret			;54fa
apaga_las_tres_ranuras:		; El objeto grande de tipo 0x1E ocupa tres ranuras seguidas: se apagan las tres y bajan tres de la cuenta
	ld hl,0c126h		;54fb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec (hl)			;54fe
	dec (hl)			;54ff
	dec (hl)			;5500
	push ix		;5501
	pop iy		;5503
	ld de,00020h		;5505   ; Treinta y dos bytes: la ranura siguiente
	ld b,003h		;5508   ; Tres ranuras
	xor a			;550a
L_550B:
	ld (iy+000h),a		;550b
	ld (iy+01bh),a		;550e
	add iy,de		;5511
	djnz L_550B		;5513
corre_los_objetos_del_fondo:		; La fase 5 tiene su propio motor en el banco 3; las demas recorren ocho o dos objetos de 0xC700
	ld a,(0c061h)		;5515   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 005h		;5518   ; La fase 5 va por otro lado
	jp z,09965h		;551a
	ld ix,0c700h		;551d
	ld a,(0c061h)		;5521
	cp 003h		;5524   ; La fase 3 lleva ocho; las demas, dos
	ld b,008h		;5526
	jr z,L_552C		;5528
	ld b,002h		;552a
L_552C:
	push bc			;552c
	call anda_objeto		;552d
	pop bc			;5530

; ----------------------------------------------------------------------
; EL BANCO EMPIEZA A MEDIO BUCLE
; ----------------------------------------------------------------------
fin_del_bucle_del_banco_0:		; Aqui acaba el bucle que empieza en 0x552C. El codigo cruza la frontera del banco.
	ld de,00008h		;5531
	add ix,de		;5534
	djnz L_552C		;5536
	ret			;5538

; ----------------------------------------------------------------------
; LOS MOTORES DE LOS ENEMIGOS
; Este banco es el que mueve a los bichos. p00:5FFC llama a 0x5539 una vez
; por objeto, con IX apuntando a su ranura, y de ahi sale un reparto por
; el tipo (IX+0) y por el paso en el que va (IX+1): cada enemigo es una
; maquinita de estados diminuta con su contador de cuadros en (IX+4).
; ----------------------------------------------------------------------
anda_objeto:		; La llama 0x552D una vez por objeto: si la ranura esta viva, le da un paso a su motor
	ld a,(ix+000h)		;5539   ; El primer byte a cero: la ranura esta libre
	and a			;553c
	ret z			;553d
	push ix		;553e
	call paso_del_motor		;5540
	pop ix		;5543   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
se_corre_con_el_scroll:		; En los pasos con columna nueva, el objeto se corre ocho puntos a la izquierda; al salirse por el borde, la ranura se libera
	ld a,(0c100h)		;5545   ; Solo en los pasos que meten columna
	and a			;5548
	ret z			;5549
	ld a,(ix+003h)		;554a
	sub 008h		;554d   ; Ocho puntos a la izquierda por paso
	jr c,L_5555		;554f
	ld (ix+003h),a		;5551
	ret			;5554
L_5555:
	ld (ix+000h),000h		;5555   ; Y al salirse, la ranura se libera
	ret			;5559
paso_del_motor:		; Con la pantalla parada no se mueve nada; los tipos 1 y 2 disparan, y del 3 en adelante reparte por (IX+1)
	ld a,(0c1c0h)		;555a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1C0 distinto de cero: la pantalla esta parada
	and a			;555d
	ret nz			;555e
	ld a,(ix+000h)		;555f   ; El tipo se apunta en 0xC123
	ld (0c123h),a		;5562
	cp 003h		;5565   ; Del tipo 3 en adelante, el otro reparto
	jr nc,L_5592		;5567
	ld a,(ix+007h)		;5569
	and a			;556c
	ret z			;556d
	dec (ix+004h)		;556e   ; Un cuadro menos para el disparo siguiente
	ret nz			;5571
	ld (ix+004h),008h		;5572   ; Ocho cuadros entre bicho y bicho
	dec (ix+007h)		;5576
	ld a,(ix+002h)		;5579
	ld c,0f8h		;557c   ; El bit 0 del tipo: el 1 los suelta por arriba y el 2 por abajo
	bit 0,(ix+000h)		;557e
	jr nz,L_5586		;5582
	ld c,018h		;5584
L_5586:
	add a,c			;5586
	ld e,a			;5587
	ld d,(ix+003h)		;5588
	ld c,000h		;558b
	ld a,007h		;558d   ; El tipo 7: el bicho que sale de la escotilla
	jp saca_un_objeto		;558f
L_5592:
	ld a,(ix+001h)		;5592
	dec a			;5595
	jr z,$+33		;5596
	dec a			;5598
	jr z,$+103		;5599
	dec a			;559b
	jp z,muere_al_agotarse		;559c
	ld a,(0c206h)		;559f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La X y la Y de la nave, que los motores necesitan
	ld b,a			;55a2
	ld a,(0c204h)		;55a3
	ld c,a			;55a6
	ld a,(ix+000h)		;55a7
	sub 003h		;55aa   ; Menos tres: los tipos 3, 4, 5 y 6
	call despachador		;55ac

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_55af: Tabla de saltos de la despachadora 0x400D tras
;   el call de 0x55AC: 4 punteros a rutinas (0x563F, 0x5662, 0x567B, 0x568C)
;   0x55af..0x55b7  (8 bytes)
DATA_tabla_de_saltos_55af:
	defb 03fh,056h,062h,056h,07bh,056h,08ch,056h	; 55af  ?VbV{V.V

; ======================================================================
; CODIGO 0x55b7..0x55f8  (65 bytes)
; ======================================================================


motor_de_espera:		; Baja el contador y, cada cuatro cuadros, suelta un disparo del tipo 0x0E desde la posicion del bicho
	ld a,(ix+003h)		;55b7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 018h		;55ba   ; A menos de 0x18 del borde izquierdo ya no dispara
	jp c,L_5633		;55bc
	dec (ix+004h)		;55bf
	jr nz,$+109		;55c2
	ld (ix+004h),004h		;55c4   ; Cuatro cuadros entre disparo y disparo
	dec (ix+007h)		;55c8
	jr z,acaba_la_tanda		;55cb
	ld a,(ix+000h)		;55cd
	ld hl,055f2h		;55d0   ; La tabla de 0x55F2: donde le sale el disparo a cada tipo
	call dame_palabra		;55d3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La tabla de 0x55F2
	ld a,(ix+002h)		;55d6
	add a,e			;55d9
	ld e,a			;55da
	ld a,(ix+003h)		;55db
	add a,d			;55de
	ret c			;55df
	ld d,a			;55e0
	ld c,000h		;55e1
	ld a,00eh		;55e3   ; El tipo 0x0E: el disparo con puntera
	jp saca_un_objeto		;55e5
acaba_la_tanda:		; Se agotaron los disparos: la espera hasta la tanda siguiente sale de la dificultad
	dec (ix+001h)		;55e8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c111h)		;55eb   ; 0xC111 por dos, restado de 0x40: a mas dificultad, menos espera
	add a,a			;55ee
	neg		;55ef
	add a,040h		;55f1
	ld (ix+004h),a		;55f3
	jr $+61		;55f6

; ----------------------------------------------------------------------
; DATOS desplazamientos_60C1: Ocho bytes que 0x55D0 indexa con la base 0x55F2,
;   que cae dentro del codigo.
;   0x55f8..0x5600  (8 bytes)
DATA_desplazamientos_60C1:
	defb 010h,014h,010h,034h,018h,034h,0f8h,030h	; 55f8  ...4.4.0

; ======================================================================
; CODIGO 0x5600..0x561e  (30 bytes)
; ======================================================================


siguiente_paso:		; Corre el objeto lo que diga la tabla de 0x5618 y le deja 0x0D cuadros
	inc (ix+001h)		;5600
	ld a,(ix+000h)		;5603
	add a,a			;5606   ; Por dos: dos bytes por tipo
	ld hl,05618h		;5607
	call suma_a_a_hl		;560a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;560d
	add a,(ix+002h)		;560e
	ld (ix+002h),a		;5611
	inc hl			;5614
	ld a,(hl)			;5615
	ld (ix+006h),a		;5616
	ld (ix+004h),00dh		;5619   ; Trece cuadros
	ret			;561d

; ----------------------------------------------------------------------
; DATOS desplazamientos_60E7: Ocho bytes que 0x5607 indexa con la base 0x5618.
;   0x561e..0x5626  (8 bytes)
DATA_desplazamientos_60E7:
	defb 018h,00ch,018h,00ch,000h,00dh,000h,00ch	; 561e  ........

; ======================================================================
; CODIGO 0x5626..0x56b0  (138 bytes)
; ======================================================================


muere_al_agotarse:		; Cuando el contador llega a cero, la ranura se libera
	dec (ix+004h)		;5626
	ret nz			;5629
	ld (ix+000h),000h		;562a
	ret			;562e
pon_el_dibujo:		; El dibujo sale del tipo por dos, mas uno si se pide la variante
	ld c,001h		;562f
	jr L_5635		;5631
L_5633:
	ld c,000h		;5633
L_5635:
	ld a,(ix+000h)		;5635   ; El tipo menos uno, por dos
	dec a			;5638
	add a,a			;5639
	add a,c			;563a
	ld (ix+006h),a		;563b
	ret			;563e
mira_si_pasa_por_delante:		; Espera a que la nave este a menos de 0x40 en X y 0x14 en Y, y entonces arranca
	dec (ix+004h)		;563f
	ret nz			;5642
	ld (ix+004h),001h		;5643
	ld a,(ix+002h)		;5647   ; 0x40 de margen en X
	add a,040h		;564a
	cp c			;564c
	ret c			;564d
	ld a,(ix+003h)		;564e   ; Y 0x14 en Y
	add a,014h		;5651
	cp b			;5653
	ret c			;5654
arranca_la_tanda:		; 0x10 cuadros y 0x10 disparos, y al paso siguiente
	ld (ix+004h),010h		;5655
	ld (ix+007h),010h		;5659
	inc (ix+001h)		;565d
	jr pon_el_dibujo		;5660
mira_si_pasa_por_debajo:		; Lo mismo pero mirando 0x34 por debajo
	dec (ix+004h)		;5662   ; Un cuadro menos
	ret nz			;5665
	ld (ix+004h),001h		;5666
	ld a,(ix+002h)		;566a
	add a,040h		;566d   ; 0x40 de margen en X
	cp c			;566f
	ret c			;5670
	ld a,(ix+003h)		;5671
	sub 034h		;5674   ; Y 0x34 por debajo
	ret c			;5676
	cp b			;5677
	ret nc			;5678
	jr arranca_la_tanda		;5679
mira_si_esta_delante:		; Solo mira la X, con 0x18 de margen
	dec (ix+004h)		;567b   ; Un cuadro menos
	ret nz			;567e
	ld (ix+004h),001h		;567f
	ld a,(ix+002h)		;5683
	add a,018h		;5686   ; 0x18 de margen en X
	cp c			;5688
	ret nc			;5689
	jr arranca_la_tanda		;568a
mira_si_ya_paso:		; Arranca en cuanto la nave se queda detras
	dec (ix+004h)		;568c   ; Un cuadro menos
	ret nz			;568f
	ld (ix+004h),001h		;5690
	ld a,(ix+002h)		;5694
	cp c			;5697
	ret c			;5698
	jr arranca_la_tanda		;5699
corre_los_cuatro_de_e800:		; Los cuatro objetos de 0xC800, de ocho bytes cada uno
	ld ix,0c800h		;569b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,004h		;569f   ; Cuatro objetos
L_56A1:
	ld a,(ix+000h)		;56a1
	and a			;56a4
	call nz,paso_del_objeto_de_e800		;56a5
	ld de,00008h		;56a8   ; Ocho bytes por objeto
	add ix,de		;56ab
	djnz L_56A1		;56ad
	ret			;56af

; ----------------------------------------------------------------------
; DATOS llamada_muerta: Tres bytes que son `call 0x6014 del cartucho`. Nadie
;   llega a 0x56B0: la instruccion de delante acaba en `ret` y ninguna tabla
;   apunta aqui. (con 2 bytes distintos del cartucho)
;   0x56b0..0x56b3  (3 bytes)
DATA_llamada_muerta:
	defb 0cdh,045h,055h	; 56b0

; ======================================================================
; CODIGO 0x56b3..0x57ac  (249 bytes)
; ======================================================================


paso_del_objeto_de_e800:		; Se corre con el scroll y, cada cuatro cuadros, gasta una unidad de (IX+6); al agotarse, se apaga
	call se_corre_con_el_scroll		;56b3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec (ix+001h)		;56b6
	ret nz			;56b9
	ld (ix+001h),004h		;56ba   ; Cuatro cuadros por unidad
	dec (ix+006h)		;56be   ; El byte 6 se gasta de uno en uno
	ret p			;56c1   ; Cuatro cuadros por unidad
	ld (ix+000h),000h		;56c2
	ret			;56c6
borra_los_de_e800:		; Recorre los cuatro objetos de 0xC800 borrando su dibujo de la pantalla
	xor a			;56c7
	jr L_56CC		;56c8
pinta_los_de_e800:		; Lo mismo, pintandolos
	ld a,0ffh		;56ca
L_56CC:
	ld ix,0c800h		;56cc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,004h		;56d0
	jr recorre_los_de_e700		;56d2
pinta_los_del_fondo:		; En las fases 3 y 5 no toca; en las demas, pinta los objetos de 0xC700
	ld a,(0c061h)		;56d4   ; Las fases 3 y 5 tienen su propio motor
	cp 003h		;56d7
	ret z			;56d9
	cp 005h		;56da
	ret z			;56dc
	xor a			;56dd
	jr L_56EA		;56de
pinta_los_del_fondo_o_el_banco3:		; La fase 5 se la lleva el banco 3; las demas pintan ocho objetos si es la 3, y dos si no
	ld a,(0c061h)		;56e0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 005h		;56e3
	jp z,09a8dh		;56e5   ; La fase 5, al banco 3
	ld a,0ffh		;56e8
L_56EA:
	ex af,af'			;56ea
	ld ix,0c700h		;56eb
	ld a,(0c061h)		;56ef
	cp 003h		;56f2   ; La fase 3 lleva ocho objetos; las demas, dos
	ld b,008h		;56f4
	jr z,L_56FA		;56f6
	ld b,002h		;56f8
L_56FA:
	ex af,af'			;56fa
recorre_los_de_e700:		; 0xCC00 dice si se pinta o se borra, y luego pasa por los B objetos
	ld (0cc00h),a		;56fb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_56FE:
	push bc			;56fe
	call dibuja_un_objeto_del_fondo		;56ff
	pop bc			;5702
	ld de,00008h		;5703   ; Ocho bytes por objeto
	add ix,de		;5706
	djnz L_56FE		;5708
	ret			;570a
borra_los_del_fondo:		; Lo mismo pero borrando; la fase 5 tambien se la lleva el banco 3
	ld a,(0c061h)		;570b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fase 5 se la lleva el banco 3
	cp 005h		;570e   ; La fase 5 se la lleva el banco 3
	jp z,09acbh		;5710
	xor a			;5713
	ld (0cc00h),a		;5714
	jr pinta_el_rectangulo		;5717
dibuja_un_objeto_del_fondo:		; Saca de la tabla que le toque el rectangulo de caracteres del objeto y lo pinta o lo borra
	ld a,(ix+000h)		;5719
	and a			;571c
	ret z			;571d
	ld c,(ix+006h)		;571e
	cp 020h		;5721   ; El tipo 0x20 usa la tabla de 0x586B
	ld hl,0586bh		;5723
	jr z,L_573A		;5726   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,058a1h		;5728   ; Los demas, la de 0x58A1
	ld a,(0c061h)		;572b
	cp 002h		;572e   ; Y en la fase 2, del dibujo 2 en adelante se salta doce
	jr nz,L_573A		;5730
	ld a,c			;5732
	cp 002h		;5733
	jr c,L_573A		;5735
	add a,00ch		;5737
	ld c,a			;5739
L_573A:
	ld a,c			;573a
	call dame_palabra		;573b
pinta_el_rectangulo:		; Cuatro por cuatro caracteres en la casilla del objeto: 0x4966 los borra y 0x497B los copia
	ld bc,00404h		;573e   ; Cuatro de ancho por cuatro de alto
	ld l,(ix+002h)		;5741   ; La casilla donde cae
	ld h,(ix+003h)		;5744
	ld a,(ix+000h)		;5747
	sub 003h		;574a   ; Los tipos 3, 4, 5 y 6 llevan trozos de varios tamanos
	cp 004h		;574c
	jr c,pinta_por_trozos		;574e
	ld a,(0cc00h)		;5750   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC00 decide: borrar o copiar
	and a			;5753
	jp z,borra_un_rectangulo		;5754
	jp copia_un_rectangulo		;5757
pinta_por_trozos:		; Los tipos grandes se pintan por trozos: la tabla de 0x57B4 da el ancho, el alto y el desplazamiento de cada uno
	ld a,(ix+006h)		;575a
	ld c,a			;575d
	add a,a			;575e   ; Por tres: tres bytes por trozo
	add a,c			;575f
	push hl			;5760
	ld hl,057b4h		;5761
	call suma_a_a_hl		;5764   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,(hl)			;5767   ; El ancho, el alto y donde cae
	inc hl			;5768
	ld b,(hl)			;5769
	inc hl			;576a
	ld a,(hl)			;576b
	pop hl			;576c
	and a			;576d   ; El bit 7 del tercer byte corre el trozo media casilla
	jp p,L_5777		;576e
	ex af,af'			;5771
	ld a,008h		;5772
	add a,l			;5774
	ld l,a			;5775
	ex af,af'			;5776
L_5777:
	and 07fh		;5777   ; El bit 7 del tercer byte corre el trozo media casilla
	add a,h			;5779
	ld h,a			;577a
	jr c,pinta_el_trozo_ancho		;577b
	ld a,(0cc00h)		;577d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and a			;5780
	jp z,borra_un_rectangulo		;5781
	call copia_un_rectangulo		;5784
pinta_el_trozo_ancho:		; Un rectangulo de diez por uno, con el origen sacado de las dos tablas de 0x57A4 y 0x5A05
	ld a,(ix+006h)		;5787
	add a,a			;578a   ; Por dos: dos bytes por dibujo
	ld de,057a4h		;578b   ; La tabla de 0x57A4
	call suma_a_a_de		;578e
	ld a,(de)			;5791
	add a,(ix+002h)		;5792
	ld l,a			;5795
	ld h,(ix+003h)		;5796
	inc de			;5799
	ld a,(de)			;579a
	ld de,05a05h		;579b
	add a,a			;579e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Por diez: diez caracteres por fila
	ld c,a			;579f
	add a,a			;57a0
	add a,a			;57a1
	add a,c			;57a2
	call suma_a_a_de		;57a3
	ld bc,00a01h		;57a6   ; Diez de ancho por uno de alto
	jp copia_un_rectangulo		;57a9

; ----------------------------------------------------------------------
; DATOS tabla_6273: Ocho bytes que 0x625A del cartucho indexa con la base
;   0x6273 del cartucho.
;   0x57ac..0x57b4  (8 bytes)
DATA_tabla_6273:
	defb 028h,000h,028h,000h,028h,000h,028h,000h	; 57ac  (.(.(.(.

; ----------------------------------------------------------------------
; DATOS tabla_6283: Cuarenta y dos bytes que lee 0x5761.
;   0x57b4..0x57de  (42 bytes)
DATA_tabla_6283:
	defb 000h,001h,000h,001h,010h,002h,010h,002h	; 57b4  ........
	defb 010h,000h,000h,003h,005h,007h,010h,005h	; 57bc  ........
	defb 007h,010h,005h,007h,008h,005h,007h,008h	; 57c4  ........
	defb 002h,008h,090h,002h,008h,090h,002h,008h	; 57cc  ........
	defb 010h,002h,008h,010h,002h,006h,010h,002h	; 57d4  ........
	defb 006h,090h	; 57dc

; ======================================================================
; CODIGO 0x57de..0x586b  (141 bytes)
; ======================================================================


suelta_los_del_fondo:		; Va sacando objetos de fondo mientras el guion tenga renglones para esta distancia
	ld a,(0c061h)		;57de   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 005h		;57e1   ; La fase 5 se la lleva el banco 3
	jp z,09b59h		;57e3
	call mira_el_guion_del_fondo		;57e6
	jr z,suelta_los_del_fondo		;57e9
	ret c			;57eb
	ld hl,0c109h		;57ec
	inc (hl)			;57ef   ; 0xC109 avanza al renglon siguiente
	jr suelta_los_del_fondo		;57f0
suelta_los_del_fondo_con_columna:		; Lo mismo, pero solo en los pasos que meten columna nueva
	ld a,(0c100h)		;57f2   ; Solo en los pasos con columna
	and a			;57f5
	ret z			;57f6
	ld a,(0c061h)		;57f7
	cp 005h		;57fa
	jp z,09b65h		;57fc
	ld a,0f8h		;57ff   ; 0xF8 en 0xCC04
	ld (0cc04h),a		;5801
L_5804:
	call mira_el_guion_del_fondo		;5804
	jr z,L_5804		;5807
	ret			;5809
mira_el_guion_del_fondo:		; Consulta el guion de 0x5A2B con la rutina del banco 2 y, si toca, monta el objeto en la primera ranura libre de 0xC700
	ld a,(0c109h)		;580a
	ld hl,05a2bh		;580d
	call renglon_del_guion		;5810   ; La rutina del banco 2 que compara la distancia
	ret nz			;5813
	ld hl,0c109h		;5814
	inc (hl)			;5817
	ld hl,0c700h		;5818   ; Las ocho ranuras de 0xC700
	ld b,008h		;581b
	ld de,00008h		;581d   ; Ocho bytes por ranura
	xor a			;5820
L_5821:
	cp (hl)			;5821   ; La primera ranura libre
	jr z,monta_el_objeto_del_fondo		;5822   ; Ocho bytes por ranura
	add hl,de			;5824   ; Ocho bytes: la ranura siguiente
	djnz L_5821		;5825
	xor a			;5827
	ret			;5828
monta_el_objeto_del_fondo:		; Rellena la ranura: tipo, contador, la X por ocho, la Y, y los dos bytes que dependen de si viene de arriba o de abajo
	call tipo_del_objeto_del_fondo		;5829
	ld (hl),a			;582c
	push af			;582d
	inc l			;582e
	ld (hl),000h		;582f
	inc l			;5831
	ld a,c			;5832
	and 01fh		;5833   ; Los cinco bits bajos por ocho: la columna
	add a,a			;5835
	add a,a			;5836
	add a,a			;5837
	ld (hl),a			;5838
	inc l			;5839
	ld a,(0cc04h)		;583a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fila, de 0xCC04
	ld (hl),a			;583d
	inc l			;583e
	cp 0f8h		;583f   ; Con la fila 0xF8 se pone 0x18, y si no 0xFF
	ld a,018h		;5841
	jr z,L_5847		;5843
	ld a,0ffh		;5845
L_5847:
	ld (hl),a			;5847   ; 0xF8 o 0xFF segun de donde venga
	inc l			;5848
	ld (hl),00fh		;5849   ; Quince
	inc l			;584b   ; 0xC1FF a cero
	pop af			;584c   ; 0xC109: por que renglon del guion va
	dec a			;584d
	add a,a			;584e
	ld (hl),a			;584f
	inc l			;5850
	ld (hl),006h		;5851
	xor a			;5853
	ret			;5854
tipo_del_objeto_del_fondo:		; En la fase 3 el tipo sale de otra cuenta; en las demas, el bit 7 elige entre el 1 y el 2
	ld a,(0c061h)		;5855   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 003h		;5858   ; La fase 3 va por otro lado
	jr z,L_5863		;585a
	ld a,001h		;585c
	bit 7,c		;585e   ; El bit 7: uno de los dos tipos
	ret z			;5860
	inc a			;5861
	ret			;5862
L_5863:
	ld a,c			;5863   ; Dos bits de C: uno de cuatro tipos
	rlca			;5864
	rlca			;5865
	and 003h		;5866
	add a,003h		;5868
	ret			;586a

; ----------------------------------------------------------------------
; DATOS tabla_633A: Tres palabras (0x5871, 0x5881, 0x5891) que lee 0x5723.
;   (con sus punteros recolocados)
;   0x586b..0x5871  (6 bytes)
DATA_tabla_633A:
	defb 071h,058h,081h,058h,091h,058h	; 586b

; ----------------------------------------------------------------------
; DATOS formaciones: Cuarenta y ocho bytes a los que apunta la tabla de
;   arriba, y que ademas pide p00:4B9F con `ld de,0x5871`.
;   0x5871..0x58a1  (48 bytes)
DATA_formaciones:
	defb 000h,000h,000h,000h,000h,09dh,09eh,000h,000h,09fh,0a0h,000h,000h,000h,000h,000h	; 5871  ................
	defb 000h,000h,093h,094h,000h,095h,096h,097h,000h,098h,099h,09ah,000h,09bh,09ch,000h	; 5881  ................
	defb 083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh,08fh,090h,091h,092h	; 5891  ................

; ----------------------------------------------------------------------
; DATOS trayectorias: Lo que lee 0x61F7 del cartucho con `ld hl,0x6370 del
;   cartucho`, seguido. (con sus punteros recolocados)
;   0x58a1..0x5a05  (356 bytes)
DATA_trayectorias:
	defb 0e1h,058h,0f1h,058h,0c1h,058h,0d1h,058h,044h,059h,021h,059h,08ah,059h,067h,059h	; 58a1  .X.X.X.XDY!Y.YgY
	defb 0bdh,059h,0adh,059h,0ddh,059h,0cdh,059h,0edh,059h,0f9h,059h,001h,059h,011h,059h	; 58b1  .Y.Y.Y.Y.Y.Y.Y.Y
	defb 066h,067h,06ch,06bh,064h,065h,06ah,069h,063h,000h,000h,068h,07fh,000h,000h,080h	; 58c1  fglkdejic..h....
	defb 070h,071h,076h,075h,06eh,06fh,074h,073h,06dh,000h,000h,072h,081h,000h,000h,082h	; 58d1  pqvunotsm..r....
	defb 07fh,000h,000h,080h,063h,000h,000h,068h,064h,065h,06ah,069h,066h,067h,06ch,06bh	; 58e1  ....c..hdejifglk
	defb 081h,000h,000h,082h,06dh,000h,000h,072h,06eh,06fh,074h,073h,070h,071h,076h,075h	; 58f1  ....m..rnotspqvu
	defb 053h,054h,059h,058h,051h,052h,057h,056h,050h,000h,000h,055h,0a6h,000h,000h,0a7h	; 5901  STYXQRWVP..U....
	defb 05dh,05eh,033h,062h,05bh,05ch,061h,060h,05ah,000h,000h,05fh,0a8h,000h,000h,0a9h	; 5911  ]^3b[\a`Z.._....
	defb 000h,000h,000h,000h,0d2h,044h,0d3h,000h,000h,0d4h,045h,0d6h,046h,0d5h,000h,000h	; 5921  .....D....E.F...
	defb 047h,0d7h,0d8h,048h,000h,000h,000h,04ah,0d9h,049h,000h,000h,04bh,04ch,0dah,04dh	; 5931  G..H...J.I..KL.M
	defb 000h,000h,000h,000h,000h,000h,000h,0d2h,044h,0d3h,000h,000h,0d4h,045h,0d6h,046h	; 5941  ........D....E.F
	defb 0d5h,000h,000h,047h,0d7h,0d8h,048h,000h,000h,04eh,0dbh,0d9h,049h,000h,000h,050h	; 5951  ...G..H..N..I..P
	defb 04fh,0dah,04dh,000h,000h,000h,0bdh,051h,0bch,000h,000h,000h,000h,0bfh,053h,0c0h	; 5961  O.M....Q......S.
	defb 052h,0beh,000h,000h,000h,055h,0c2h,0c1h,054h,000h,000h,000h,000h,056h,0c3h,057h	; 5971  R....U..T....V.W
	defb 000h,000h,000h,000h,000h,05ah,0c4h,059h,058h,0bdh,051h,0bch,000h,000h,000h,000h	; 5981  .....Z.YX.Q.....
	defb 0bfh,053h,0c0h,052h,0beh,000h,000h,000h,055h,0c2h,0c1h,054h,000h,000h,000h,000h	; 5991  .S.R....U..T....
	defb 056h,0c3h,0c5h,05bh,000h,000h,000h,000h,05ah,0c4h,05ch,05dh,032h,033h,034h,022h	; 59a1  V..[....Z.\]234"
	defb 023h,035h,036h,021h,000h,01dh,01eh,02fh,030h,01fh,031h,020h,032h,033h,034h,022h	; 59b1  #56!.../0.1 234"
	defb 023h,035h,036h,021h,000h,01dh,01eh,02fh,030h,037h,038h,020h,000h,0dfh,0e0h,067h	; 59c1  #56!.../078 ...g
	defb 068h,0e1h,069h,0e2h,06ah,06bh,06ch,0e4h,0e5h,06dh,06eh,0e3h,000h,0dfh,0e0h,067h	; 59d1  h.i.jkl..mn....g
	defb 068h,06fh,070h,0e2h,06ah,06bh,06ch,0e4h,0e5h,06dh,06eh,0e3h,000h,000h,0dch,0ddh	; 59e1  hop.jkl..mn.....
	defb 000h,000h,05eh,05fh,060h,061h,062h,0deh,026h,027h,028h,029h,02ah,01ch,000h,000h	; 59f1  ..^_`ab.&'()*...
	defb 01ah,01bh,000h,000h	; 5a01

; ----------------------------------------------------------------------
; DATOS tabla_64D4: Treinta y ocho bytes que lee 0x579B.
;   0x5a05..0x5a2b  (38 bytes)
DATA_tabla_64D4:
	defb 072h,073h,074h,075h,076h,0a1h,0a2h,0a3h	; 5a05  rstuv...
	defb 0a4h,0a5h,03ah,03bh,03ch,03dh,03eh,03fh	; 5a0d  ..:.<=>?
	defb 039h,041h,042h,043h,072h,073h,074h,075h	; 5a15  9ABCrstu
	defb 076h,0a1h,071h,0a3h,0a4h,0a5h,03ah,03bh	; 5a1d  v.q...:.
	defb 03ch,03dh,03eh,03fh,02bh,02ch	; 5a25

; ----------------------------------------------------------------------
; DATOS tabla_64D4_5A2B: parte (0x64F8-0x64FA del cartucho) de tabla_64D4:
;   Treinta y ocho bytes que lee 0x579B. (con 2 bytes distintos del cartucho)
;   0x5a2b..0x5a2d  (2 bytes)
DATA_tabla_64D4_5A2B:
	defb 02dh,02eh	; 5a2b

; ----------------------------------------------------------------------
; DATOS rom_024FA: de la ROM de Nemesis, 0x024FA-0x025DC (banco 1, en el
;   cartucho p01:64FA): 202 de 226 bytes iguales; alli, tabla_64FA
;   0x5a2d..0x5b0f  (226 bytes)
DATA_rom_024FA:
	defb 045h,05ah,059h,05ah,067h,05ah,0edh,05ah,0f9h,05ah,0fbh,05ah,0fdh,05ah,005h,05bh	; 5a2d  EZYZgZ.Z.Z.Z.Z.[
	defb 00dh,05bh,00dh,05bh,00dh,05bh,00dh,05bh,0b4h,000h,010h,0d8h,000h,010h,010h,001h	; 5a3d  .[.[.[.[........	DISCO: datos distintos del cartucho (datos tabla_64FA) (desde 0x5A43, 2 bytes)
	defb 081h,028h,001h,010h,040h,001h,081h,05ch,001h,010h,0ffh,0ffh,0b8h,000h,08eh,0e4h	; 5a4d  .(..@..\........
	defb 000h,00bh,01ch,001h,00ch,038h,001h,08eh,0ffh,0ffh,080h,000h,004h,080h,000h,010h	; 5a5d  .....8..........
	defb 090h,000h,008h,09eh,000h,08dh,0a4h,000h,007h,0a6h,000h,080h,0a8h,000h,08dh,0b0h	; 5a6d  ................
	defb 000h,080h,0b4h,000h,010h,0beh,000h,089h,0c0h,000h,003h,0c6h,000h,050h,0cah,000h	; 5a7d  .............P..
	defb 043h,0cah,000h,089h,0e2h,000h,088h,0e2h,000h,050h,0e6h,000h,042h,0eeh,000h,088h	; 5a8d  C........P..B...
	defb 0f0h,000h,010h,0f4h,000h,002h,0feh,000h,0c5h,0feh,000h,088h,006h,001h,0d3h,00ah	; 5a9d  ................
	defb 001h,088h,00ch,001h,002h,010h,001h,0d3h,01eh,001h,089h,020h,001h,003h,026h,001h	; 5aad  ........... ..&.
	defb 050h,02ah,001h,043h,02ah,001h,089h,042h,001h,088h,042h,001h,050h,046h,001h,042h	; 5abd  P*.C*..B..B.PF.B
	defb 04eh,001h,088h,050h,001h,010h,054h,001h,002h,060h,001h,047h,060h,001h,08dh,062h	; 5acd  N..P..T..`.G`..b
	defb 001h,080h,06ah,001h,007h,06ah,001h,08dh,074h,001h,010h,076h,001h,080h,0ffh,0ffh	; 5add  ..j..j..t..v....
	defb 0a8h,000h,081h,0bch,000h,010h,002h,001h,010h,090h,001h,081h,0ffh,0ffh,0ffh,0ffh	; 5aed  ................
	defb 086h,000h,00eh,01eh,001h,00eh,0ffh,0ffh,029h,001h,083h,033h,001h,083h,0ffh,0ffh	; 5afd  ........)..3....
	defb 0ffh,0ffh	; 5b0d

; ======================================================================
; CODIGO 0x5b0f..0x5c82  (371 bytes)
; ======================================================================


corre_los_diez_de_e500:		; Los diez objetos de 0xC500: les suma la velocidad, mira si chocan y apaga a los que se salen
	ld ix,0c500h		;5b0f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,00ah		;5b13   ; Diez objetos
L_5B15:
	ld a,(ix+000h)		;5b15
	and a			;5b18
	jr z,L_5B3E		;5b19
	call suma_la_velocidad		;5b1b   ; Les suma su velocidad, y devuelve si siguen dentro
	jr c,L_5B24		;5b1e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+000h),000h		;5b20
L_5B24:
	call choca_con_el_mapa_del_objeto		;5b24   ; Y el banco 2 mira si han chocado con algo
	jr c,L_5B37		;5b27
	ld a,(ix+004h)		;5b29   ; Pasada la Y 0xB0 o la X 0xF0, se van
	cp 0b0h		;5b2c
	jr nc,L_5B37		;5b2e
	ld a,(ix+006h)		;5b30
	cp 0f0h		;5b33
	jr c,L_5B3E		;5b35
L_5B37:
	xor a			;5b37
	ld (ix+000h),a		;5b38
	ld (ix+01bh),a		;5b3b
L_5B3E:
	ld de,00020h		;5b3e   ; Treinta y dos bytes: el objeto siguiente
	add ix,de		;5b41
	djnz L_5B15		;5b43
	ret			;5b45
dispara_el_enemigo:		; Monta un disparo hacia la nave: la velocidad sale de la dificultad, topada en 0x60
	ld a,(0c1c0h)		;5b46   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada no se dispara
	and a			;5b49
	ret nz			;5b4a
	ld a,e			;5b4b
	add a,008h		;5b4c
	ld e,a			;5b4e
	ld a,(0c111h)		;5b4f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La dificultad por dos mas 0x50...
	add a,a			;5b52
	add a,050h		;5b53
	cp 060h		;5b55   ; ...topada en 0x60
	jr c,L_5B5B		;5b57   ; Topada en 0x60
	ld a,060h		;5b59
L_5B5B:
	ld (0c110h),a		;5b5b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push de			;5b5e
	call apunta_a_la_nave		;5b5f
	pop de			;5b62
	ld a,(0c115h)		;5b63
	and a			;5b66
	ret nz			;5b67
	ld hl,0c500h		;5b68   ; Las diez ranuras de 0xC500
	ld b,00ah		;5b6b
L_5B6D:
	ld a,(hl)			;5b6d
	and a			;5b6e
	jr z,monta_el_disparo		;5b6f
	ld a,020h		;5b71
	call suma_a_a_hl		;5b73   ; Treinta y dos bytes: la siguiente
	djnz L_5B6D		;5b76
	ret			;5b78
monta_el_disparo:		; Rellena la ranura del disparo con su posicion y las dos velocidades que dejo 0x5BAA en 0xCC12 y 0xCC14
	ld a,001h		;5b79   ; 0xC112 a uno: hay disparo nuevo
	ld (0c112h),a		;5b7b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC112 a uno: hay disparo nuevo
	ld (hl),a			;5b7e
	inc l			;5b7f
	inc l			;5b80
	inc l			;5b81
	xor a			;5b82   ; Los contadores, a cero
	ld (hl),a			;5b83
	inc l			;5b84
	ld (hl),e			;5b85
	inc l			;5b86
	ld (hl),a			;5b87
	inc l			;5b88
	ld (hl),d			;5b89
	inc l			;5b8a
	ld de,(0cc12h)		;5b8b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La velocidad vertical...
	ld (hl),e			;5b8f
	inc l			;5b90
	ld (hl),d			;5b91
	ld de,(0cc14h)		;5b92   ; ...y la horizontal
	inc l			;5b96
	ld (hl),e			;5b97
	inc l			;5b98
	ld (hl),d			;5b99
	inc l			;5b9a
	ld (hl),000h		;5b9b   ; El patron y el color
	inc l			;5b9d
	ld (hl),088h		;5b9e   ; El patron 0x88 y el color 9
	inc l			;5ba0
	ld (hl),009h		;5ba1
	ld de,0000eh		;5ba3   ; Catorce bytes mas alla, la marca de vivo
	add hl,de			;5ba6
	ld (hl),001h		;5ba7
	ret			;5ba9

; ----------------------------------------------------------------------
; LA PUNTERIA DEL ENEMIGO EMPEORA A PROPOSITO... CON EL REGISTRO R
; De la dificultad 7 en adelante, el disparo del enemigo NO va derecho a la
; nave: se le mete un error sacado del registro R del Z80, cuatro bits, que
; unas veces se suma y otras se resta segun el bit 6 de esa misma lectura.
; Por debajo de la dificultad 7 el tiro va limpio. Es la cuarta vez que el
; cartucho usa el registro de refresco como generador de numeros.
; ----------------------------------------------------------------------
apunta_a_la_nave:		; Calcula hacia donde sale el disparo; de la dificultad 7 en adelante le mete un error del registro R
	call mide_la_distancia_a_la_nave		;5baa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0cc17h)		;5bad
	ld e,a			;5bb0
	ld a,(0c111h)		;5bb1   ; Por debajo de la dificultad 7, sin error
	cp 007h		;5bb4
	jr c,saca_las_dos_velocidades		;5bb6
	ld a,r		;5bb8   ; El registro R: cuatro bits de error
	ld b,a			;5bba
	and 00fh		;5bbb
	bit 6,b		;5bbd   ; Y su bit 6 decide si se suma o se resta
	jr z,L_5BCA		;5bbf   ; El bit 6 decide el signo del error
	ld b,a			;5bc1
	ld a,c			;5bc2
	sub b			;5bc3
	jr nc,L_5BC7		;5bc4
	xor a			;5bc6
L_5BC7:
	ld e,a			;5bc7
	jr saca_las_dos_velocidades		;5bc8
L_5BCA:
	add a,e			;5bca
	cp 03fh		;5bcb   ; Topado en 0x3F
	jr c,L_5BD1		;5bcd
	ld a,03fh		;5bcf
L_5BD1:
	ld e,a			;5bd1

; ----------------------------------------------------------------------
; EL SENO Y EL COSENO SALEN DE LA MISMA TABLA
; Para saber hacia donde sale el disparo hace falta el seno y el coseno del
; angulo, y el cartucho no guarda dos tablas: guarda UNA, la de 0x5D86, y
; la lee dos veces. Una con el indice tal cual y otra con 0x3F menos el
; indice, que es justo el angulo complementario. Con eso saca las dos
; componentes, las multiplica por la velocidad (0x5C64, con la
; multiplicacion de ocho por ocho hecha a mano de 0x5C76) y les pone el
; signo que toque con el complemento a dos de 0x5C5C.
; ----------------------------------------------------------------------
saca_las_dos_velocidades:		; Lee la tabla de 0x5D86 por los dos lados -el indice y su complemento a 0x3F- y de ahi salen las dos velocidades, la vertical y la horizontal
	ld d,000h		;5bd2
	ld a,e			;5bd4
	sub 03fh		;5bd5   ; 0x3F menos el indice: el angulo complementario
	neg		;5bd7
	ld hl,05d86h		;5bd9   ; La tabla de 0x5D86, leida por los dos extremos
	push hl			;5bdc   ; La tabla, por los dos extremos
	add hl,de			;5bdd
	ld c,(hl)			;5bde
	pop hl			;5bdf
	ld e,a			;5be0
	add hl,de			;5be1
	ld a,(hl)			;5be2
	ld (0cc16h),a		;5be3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld e,c			;5be6
	call por_la_velocidad		;5be7   ; Por la velocidad
	ld a,(0cc10h)		;5bea   ; 0xCC10 dice si la X va hacia el otro lado
	and a			;5bed
	call nz,cambia_el_signo		;5bee
	ld (0cc12h),de		;5bf1   ; 0xCC12: la velocidad vertical, la de la diferencia de filas
	ld a,(0cc16h)		;5bf5
	ld e,a			;5bf8
	call por_la_velocidad		;5bf9
	ld a,(0cc11h)		;5bfc
	and a			;5bff
	call nz,cambia_el_signo		;5c00
	ld (0cc14h),de		;5c03   ; Y 0xCC14: la horizontal
	ret			;5c07
mide_la_distancia_a_la_nave:		; Saca las dos diferencias en valor absoluto, apunta sus signos en 0xCC10 y 0xCC11, y de la pareja saca el angulo
	ld hl,0cc10h		;5c08
	ld (hl),000h		;5c0b
	ld a,(0c204h)		;5c0d   ; 0xC204: la fila de la nave
	sub e			;5c10
	jr nc,L_5C16		;5c11
	neg		;5c13   ; En negativo, se apunta el signo
	inc (hl)			;5c15
L_5C16:
	inc hl			;5c16
	ld (hl),000h		;5c17
	and 0f0h		;5c19
	ld e,a			;5c1b
	ld a,(0c206h)		;5c1c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC206: su columna
	sub d			;5c1f
	jr nc,L_5C25		;5c20
	neg		;5c22
	inc (hl)			;5c24
L_5C25:
	ld d,a			;5c25
	ld hl,0c115h		;5c26   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),000h		;5c29
	add a,e			;5c2b   ; Con la suma de las dos por debajo de 0x30, la nave esta pegada
	jr c,L_5C33		;5c2c
	cp 030h		;5c2e
	jr nc,L_5C33		;5c30
	inc (hl)			;5c32
L_5C33:
	ld a,d			;5c33
	rra			;5c34   ; El nibble alto de una y la otra: el indice de la tabla de 0x5C86
	rra			;5c35
	rra			;5c36
	rra			;5c37
	and 00fh		;5c38
	add a,e			;5c3a
	ld hl,05c86h		;5c3b
	call suma_a_a_hl		;5c3e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;5c41
	ld (0cc17h),a		;5c42   ; 0xCC17 se queda con el angulo
	ld c,a			;5c45
	ld hl,(0cc10h)		;5c46
	ld a,h			;5c49
	ld b,000h		;5c4a
	and a			;5c4c
	jr z,L_5C51		;5c4d
	ld b,080h		;5c4f
L_5C51:
	cp l			;5c51   ; Y 0xCC18 con el cuadrante, que sale de los dos signos
	ld a,c			;5c52
	jr z,L_5C57		;5c53
	neg		;5c55
L_5C57:
	add a,b			;5c57
	ld (0cc18h),a		;5c58   ; DISCO: al gancho en vez de `ld (0ec18h),a`
	ret			;5c5b
cambia_el_signo:		; Complemento a dos de DE
	ld a,d			;5c5c   ; Complemento a dos: el otro sentido
	cpl			;5c5d
	ld d,a			;5c5e
	ld a,e			;5c5f
	cpl			;5c60
	ld e,a			;5c61
	inc de			;5c62
	ret			;5c63
por_la_velocidad:		; Multiplica la componente por la velocidad de 0xC110 y se queda con la parte alta, corrida tres bits
	ld a,(0c110h)		;5c64   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC110: la velocidad del disparo
	ld h,a			;5c67
	call multiplica_h_por_e		;5c68
	xor a			;5c6b
	add hl,hl			;5c6c   ; Tres veces por dos, quedandose con el acarreo
	adc a,a			;5c6d   ; Y otra vez por dos
	add hl,hl			;5c6e
	adc a,a			;5c6f
	add hl,hl			;5c70
	adc a,a			;5c71
	ld l,h			;5c72
	ld h,a			;5c73
	ex de,hl			;5c74
	ret			;5c75
multiplica_h_por_e:		; Multiplicacion de 8 por 8 hecha a mano: ocho `add hl,hl` sumando DE cuando sale acarreo. Devuelve el producto en HL.
	ld b,008h		;5c76   ; Ocho vueltas de desplazar y sumar: el clasico
	ld l,000h		;5c78
	ld d,l			;5c7a
L_5C7B:
	add hl,hl			;5c7b
	jr nc,L_5C7F		;5c7c
	add hl,de			;5c7e
L_5C7F:
	djnz L_5C7B		;5c7f
	ret			;5c81

; ----------------------------------------------------------------------
; DATOS tabla_674F: Cuatro bytes por delante de la base 0x5C86.
;   0x5c82..0x5c86  (4 bytes)
DATA_tabla_674F:
	defb 040h,000h,080h,0c0h	; 5c82

; ----------------------------------------------------------------------
; DATOS angulos: Doscientos cincuenta y seis bytes que 0x5C3B indexa con el
;   nibble alto de una diferencia y el de la otra: de la pareja (dx, dy) sale
;   el angulo con el que luego se lee el cuarto de seno de 0x5D86.
;   0x5c86..0x5d86  (256 bytes)
DATA_angulos:
	defb 020h,00dh,008h,006h,004h,004h,003h,003h,002h,002h,002h,002h,001h,001h,001h,001h	; 5c86   ...............
	defb 033h,020h,016h,010h,00dh,00bh,009h,008h,007h,006h,006h,005h,005h,004h,004h,004h	; 5c96  3 ..............
	defb 038h,02ah,020h,019h,015h,011h,00fh,00dh,00ch,00ah,009h,009h,008h,007h,007h,006h	; 5ca6  8* .............
	defb 03ah,02fh,027h,020h,01bh,017h,014h,012h,010h,00eh,00dh,00ch,00bh,00ah,00ah,009h	; 5cb6  :/' ............
	defb 03bh,033h,02bh,025h,020h,01ch,019h,016h,014h,012h,010h,00fh,00eh,00dh,00ch,00bh	; 5cc6  .3+% ...........
	defb 03ch,035h,02eh,029h,024h,020h,01ch,01ah,017h,015h,014h,012h,011h,010h,00fh,00eh	; 5cd6  <5.)$ ..........
	defb 03dh,037h,031h,02ch,027h,023h,020h,01dh,01ah,018h,016h,015h,013h,012h,011h,010h	; 5ce6  =71,'# .........
	defb 03dh,038h,033h,02eh,02ah,026h,023h,020h,01dh,01bh,019h,017h,016h,015h,013h,012h	; 5cf6  =83.*&# ........
	defb 03dh,039h,034h,030h,02ch,028h,025h,022h,020h,01eh,01ch,01ah,018h,017h,015h,014h	; 5d06  =940,(%" .......
	defb 03eh,039h,035h,031h,02eh,02ah,027h,025h,022h,020h,01eh,01ch,01ah,019h,017h,016h	; 5d16  >951.*'%" ......
	defb 03eh,03ah,036h,033h,02fh,02ch,029h,027h,024h,022h,020h,01eh,01ch,01bh,019h,018h	; 5d26  >:63/,)'$" .....
	defb 03eh,03bh,037h,034h,031h,02eh,02bh,028h,026h,024h,022h,020h,01eh,01dh,01bh,01ah	; 5d36  >.741.+(&$" ....
	defb 03eh,03bh,038h,035h,032h,02fh,02ch,02ah,028h,025h,023h,022h,020h,01eh,01dh,01ch	; 5d46  >.852/,*(%#" ...
	defb 03eh,03bh,038h,036h,033h,030h,02eh,02bh,029h,027h,025h,023h,021h,020h,01eh,01dh	; 5d56  >.8630.+)'%#! ..
	defb 03eh,03ch,039h,036h,034h,031h,02fh,02ch,02ah,028h,026h,025h,023h,021h,020h,01eh	; 5d66  ><9641/,*(&%#! .
	defb 03fh,03ch,039h,037h,034h,032h,030h,02dh,02bh,029h,028h,026h,024h,023h,021h,020h	; 5d76  ?<97420-+)(&$#!

; ----------------------------------------------------------------------
; DATOS cuarto_de_seno: Sesenta y cuatro bytes que son UN CUARTO DE SENO, de 0
;   a 255: comparados con 255*sen(k/63*90) el error maximo es de 1,9. 0x5BD9
;   los lee DOS veces, una con el indice y otra con 0x3F menos el indice, y
;   asi saca el seno y el coseno del mismo angulo de una sola tabla; la
;   comprobacion pitagorica -t[k]^2 mas t[63-k]^2- da entre 0,98 y 1,00 veces
;   255 al cuadrado.
;   0x5d86..0x5dc6  (64 bytes)
DATA_cuarto_de_seno:
	defb 000h,006h,00ch,012h,019h,01fh,026h,02ch,032h,038h,03eh,044h,04ah,050h,056h,05ch	; 5d86  ......&,28>DJPV\
	defb 062h,068h,06dh,073h,079h,07eh,084h,089h,08eh,093h,099h,09eh,0a2h,0a7h,0ach,0b1h	; 5d96  bhmsy~..........
	defb 0b5h,0b9h,0beh,0c2h,0c6h,0cah,0ceh,0d1h,0d5h,0d8h,0dch,0dfh,0e2h,0e5h,0e7h,0eah	; 5da6  ................
	defb 0edh,0efh,0f1h,0f3h,0f5h,0f7h,0f8h,0fah,0fbh,0fch,0fdh,0feh,0feh,0ffh,0ffh,0ffh	; 5db6  ................

; ======================================================================
; CODIGO 0x5dc6..0x607e  (696 bytes)
; ======================================================================


apunta_las_casillas_de_todos:		; Le calcula a cada objeto la casilla de pantalla en la que cae, para los doce de 0xC300 y los diez de 0xC500
	call los_doce_de_e300		;5dc6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call guarda_lo_de_debajo_del_laser		;5dc9   ; Y una rutina del banco 3
	call los_de_e500_si_toca		;5dcc
	call hay_algo_en_e151		;5dcf   ; Y los diez de 0xC500
	ret c			;5dd2
los_diez_de_e500:		; Los diez objetos de 0xC500
	ld ix,0c500h		;5dd3
	ld b,00ah		;5dd7
	jr L_5DE8		;5dd9
los_de_e500_si_toca:		; Solo con 0xC1B0 puesto
	ld a,(0c1b0h)		;5ddb
	or a			;5dde
	ret z			;5ddf
	jr los_diez_de_e500		;5de0
los_doce_de_e300:		; Los doce objetos de 0xC300
	ld ix,0c300h		;5de2   ; Las doce ranuras de 0xC300
	ld b,00ch		;5de6
L_5DE8:
	push bc			;5de8   ; Doce
	call casilla_del_objeto		;5de9
	pop bc			;5dec
	ld de,00020h		;5ded   ; Treinta y dos bytes: el objeto siguiente
	add ix,de		;5df0
	djnz L_5DE8		;5df2
	ret			;5df4
casilla_del_objeto:		; De la X y la Y del objeto saca la casilla del mapa y la guarda en los bytes 30 y 31, y copia dos bytes mas
	ld a,(ix+000h)		;5df5
	and a			;5df8
	ret z			;5df9
	ld a,(ix+00bh)		;5dfa   ; El byte 11 a cero: no se dibuja con caracteres
	and a			;5dfd
	ret z			;5dfe
	ld l,(ix+004h)		;5dff   ; La Y y la X
	ld h,(ix+006h)		;5e02
	call casilla_a_direccion_de_ram		;5e05   ; La rutina del banco 0 que convierte casilla en direccion de RAM
	ld (ix+01eh),l		;5e08   ; Los bytes 30 y 31: donde cae
	ld (ix+01fh),h		;5e0b
	push ix		;5e0e
	pop de			;5e10
	ld a,013h		;5e11   ; Trece bytes mas alla
	add a,e			;5e13   ; Trece bytes mas alla, la pareja de caracteres
	ld e,a			;5e14
	ldi		;5e15
	ldi		;5e17
	ld bc,0001eh		;5e19
	add hl,bc			;5e1c
	ldi		;5e1d
	ldi		;5e1f
	ret			;5e21
hay_algo_en_e151:		; Devuelve acarreo si 0xC151 esta a cero o si 0xC152 no lo esta
	ld hl,(0c151h)		;5e22   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con 0xC151 a cero no hay jefe
	ld a,l			;5e25   ; 0xC152 a cero: no hay jefe
	and a			;5e26
	scf			;5e27
	ret z			;5e28
	ld a,h			;5e29
	and a			;5e2a
	ret z			;5e2b
	scf			;5e2c
	ret			;5e2d
corre_los_cuatro_de_e800_y_ea80:		; Con 0xC151 puesto y 0xC152 en 1 o en 4-5, recorre los cuatro pares de ranuras
	ld hl,0c151h		;5e2e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin jefe no hay nada que guardar
	ld a,(hl)			;5e31
	or a			;5e32
	ret z			;5e33
	inc l			;5e34   ; 0xC152: el paso del jefe
	ld a,(hl)			;5e35
	dec a			;5e36
	jp z,L_5E3F		;5e37
	sub 004h		;5e3a
	cp 002h		;5e3c
	ret nc			;5e3e
L_5E3F:
	ld ix,0c800h		;5e3f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC800 y su pareja en 0xCA80
	ld iy,0ca80h		;5e43
	ld b,004h		;5e47   ; Cuatro
L_5E49:
	push bc			;5e49
	call L_5E5B		;5e4a
	ld de,00008h		;5e4d   ; Ocho bytes en una tabla y dieciseis en la otra
	add ix,de		;5e50
	ld de,00010h		;5e52
	add iy,de		;5e55
	pop bc			;5e57
	djnz L_5E49		;5e58
	ret			;5e5a
L_5E5B:
	ld a,(ix+000h)		;5e5b   ; La ranura a cero esta libre
	or a			;5e5e   ; La posicion del objeto
	ret z			;5e5f
	ld l,(ix+002h)		;5e60
	ld h,(ix+003h)		;5e63
	jp L_5EA2		;5e66
corre_los_de_e780_y_ea00:		; Ocho pares, o uno solo si 0xC152 vale 6
	ld hl,0c151h		;5e69   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;5e6c
	or a			;5e6d
	ret z			;5e6e
	ld b,008h		;5e6f   ; Ocho pares
	inc l			;5e71
	ld a,(hl)			;5e72
	dec a			;5e73
	jp z,L_5E80		;5e74   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sub 004h		;5e77   ; Con 0xC152 en 5 tambien
	jp z,L_5E80		;5e79
	dec a			;5e7c
	ret nz			;5e7d
	ld b,001h		;5e7e   ; Y en el 6, uno solo
L_5E80:
	ld ix,0c780h		;5e80
	ld iy,0ca00h		;5e84
L_5E88:
	push bc			;5e88
	call guarda_lo_que_habia		;5e89
	ld de,00010h		;5e8c   ; Dieciseis bytes cada una
	add ix,de		;5e8f   ; Dieciseis bytes cada una
	add iy,de		;5e91   ; Dieciseis bytes cada una
	pop bc			;5e93
	djnz L_5E88		;5e94
	ret			;5e96
guarda_lo_que_habia:		; Se guarda en la tabla espejo el rectangulo de 4x4 caracteres que hay debajo del objeto, para poder devolverlo
	ld a,(ix+000h)		;5e97
	or a			;5e9a
	ret z			;5e9b
	ld l,(ix+003h)		;5e9c
	ld h,(ix+005h)		;5e9f
L_5EA2:
	call casilla_a_direccion_de_ram		;5ea2   ; La casilla del mapa donde cae
	push iy		;5ea5
	pop de			;5ea7
	ld a,004h		;5ea8   ; Cuatro filas
L_5EAA:
	ld bc,00004h		;5eaa   ; Cuatro caracteres por fila
	ldir		;5ead
	ld c,01ch		;5eaf   ; 0x1C: lo que falta hasta la fila de abajo
	add hl,bc			;5eb1   ; Cuatro caracteres por fila
	dec a			;5eb2   ; 0x1C: lo que falta hasta la fila de abajo
	jr nz,L_5EAA		;5eb3
	ret			;5eb5
pinta_todo_lo_del_cuadro:		; La tira de dibujado: los objetos, el fondo, los de 0xC800 y los de 0xC780, cada uno con su rutina
	call devuelve_lo_de_debajo		;5eb6
	call dibuja_los_de_e300		;5eb9   ; DISCO: 72 bytes distintos del cartucho, con bytes de mas o de menos (tras pinta_todo_lo_del_cuadro)
	call borra_las_cinco		;5ebc
	call dibuja_los_de_e500		;5ebf
	call pinta_los_del_fondo		;5ec2
	ld a,(0c061h)		;5ec5
	cp 005h		;5ec8
	call z,09ae9h		;5eca
	call despacha_el_dibujo_del_jefe		;5ecd
	call dibuja_los_de_e500_si_toca		;5ed0
	ld hl,0c151h		;5ed3   ; 0xC151 dice si hay jefe en pantalla
	ld a,(hl)			;5ed6
	or a			;5ed7
	jp z,borra_los_de_e800		;5ed8
	inc l			;5edb
	ld a,(hl)			;5edc
	dec a			;5edd   ; Y 0xC152 en que paso va
	jp z,guarda_lo_de_los_cuatro		;5ede
	inc a			;5ee1
	cp 005h		;5ee2   ; Sin jefe, se borran los cuatro de 0xC800
	jp nc,guarda_lo_de_los_cuatro		;5ee4
	jp borra_los_de_e800		;5ee7
dibuja_los_de_e500_si_toca:		; Solo si hay algo en 0xC151
	call hay_algo_en_e151		;5eea
	ret c			;5eed
L_5EEE:
	ld ix,0c500h		;5eee   ; Las diez ranuras de 0xC500
	ld b,00ah		;5ef2
	jr dibuja_dos_por_dos		;5ef4
dibuja_los_de_e500:		; Solo con 0xC1B0 puesto
	ld a,(0c1b0h)		;5ef6
	or a			;5ef9
	ret z			;5efa
	jr L_5EEE		;5efb
dibuja_los_de_e300:		; Los doce objetos
	ld ix,0c300h		;5efd   ; Y las doce de 0xC300
	ld b,00ch		;5f01
dibuja_dos_por_dos:		; Escribe en el mapa los cuatro caracteres del objeto: dos arriba y dos en la fila de abajo
	ld a,(ix+000h)		;5f03
	and a			;5f06
	jr z,L_5F33		;5f07
	ld a,(ix+00bh)		;5f09   ; El byte 11 a cero: este no se dibuja asi
	and a			;5f0c
	jr z,L_5F33		;5f0d
	ld a,(ix+006h)		;5f0f   ; Pasada la X 0xF8, tampoco
	cp 0f8h		;5f12
	jr nc,L_5F33		;5f14
	ld l,(ix+01eh)		;5f16   ; La casilla, de los bytes 30 y 31
	ld h,(ix+01fh)		;5f19
	ld a,(ix+013h)		;5f1c   ; Los bytes 19 y 20: los dos caracteres de arriba
	ld (hl),a			;5f1f
	inc hl			;5f20
	ld a,(ix+014h)		;5f21
	ld (hl),a			;5f24
	ld a,01fh		;5f25   ; 0x1F: la fila de abajo
	call suma_a_a_hl		;5f27
	ld a,(ix+015h)		;5f2a   ; Y los bytes 21 y 22: los dos de abajo
	ld (hl),a			;5f2d
	inc hl			;5f2e
	ld a,(ix+016h)		;5f2f
	ld (hl),a			;5f32
L_5F33:
	ld de,00020h		;5f33   ; Treinta y dos bytes: el objeto siguiente
	add ix,de		;5f36
	djnz dibuja_dos_por_dos		;5f38
	ret			;5f3a
guarda_lo_de_los_cuatro:		; Los cuatro de 0xC800, con su tabla espejo en 0xCA80
	ld ix,0c800h		;5f3b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld iy,0ca80h		;5f3f
	ld b,004h		;5f43
L_5F45:
	push bc			;5f45   ; Cuatro objetos
	call guarda_lo_de_uno		;5f46
	ld de,00008h		;5f49   ; Ocho bytes en una tabla y dieciseis en la otra
	add ix,de		;5f4c
	ld de,00010h		;5f4e
	add iy,de		;5f51
	pop bc			;5f53
	djnz L_5F45		;5f54
	ret			;5f56
guarda_lo_de_uno:		; La casilla de ese objeto, y a copiar
	ld a,(ix+000h)		;5f57   ; La ranura a cero esta libre
	or a			;5f5a   ; La ranura a cero esta libre
	ret z			;5f5b   ; La posicion del objeto
	ld l,(ix+002h)		;5f5c
	ld h,(ix+003h)		;5f5f
	jr copia_cuatro_por_cuatro		;5f62
guarda_lo_de_e780:		; Un solo objeto de 0xC780
	ld ix,0c780h		;5f64   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld iy,0ca00h		;5f68
	jp guarda_uno_de_e780		;5f6c
guarda_lo_de_los_ocho:		; Los ocho de 0xC780, con su espejo en 0xCA00
	ld b,008h		;5f6f
	ld ix,0c780h		;5f71
	ld iy,0ca00h		;5f75
L_5F79:
	push bc			;5f79   ; Dieciseis bytes cada una
	call guarda_uno_de_e780		;5f7a
	ld de,00010h		;5f7d   ; Dieciseis bytes: la pieza siguiente
	add ix,de		;5f80
	add iy,de		;5f82
	pop bc			;5f84
	djnz L_5F79		;5f85
	ret			;5f87
guarda_uno_de_e780:		; Igual, pero con la posicion en los bytes 3 y 5
	ld a,(ix+000h)		;5f88
	or a			;5f8b
	ret z			;5f8c
	ld l,(ix+003h)		;5f8d   ; La posicion de la pieza
	ld h,(ix+005h)		;5f90
copia_cuatro_por_cuatro:		; Copia el rectangulo de cuatro por cuatro caracteres de la pantalla a la tabla espejo
	call casilla_a_direccion_de_ram		;5f93   ; La casilla del mapa donde cae
	push iy		;5f96
	pop de			;5f98
	ex de,hl			;5f99
	ld a,004h		;5f9a   ; Cuatro filas
L_5F9C:
	ld bc,00004h		;5f9c   ; Cuatro caracteres por fila
	ldir		;5f9f
	ld c,01ch		;5fa1   ; Y 0x1C hasta la fila siguiente
	ex de,hl			;5fa3
	add hl,bc			;5fa4
	ex de,hl			;5fa5
	dec a			;5fa6
	jr nz,L_5F9C		;5fa7
	ret			;5fa9

; ----------------------------------------------------------------------
; SACAR UN OBJETO NUEVO A LA PANTALLA
; Esta es la rutina mas llamada del banco: la usan todos los motores de
; enemigo para soltar un disparo, una explosion o un enemigo nuevo. Se le
; entra con A = el tipo, DE = donde va y C = un ajuste, y ella busca una
; ranura libre en la tabla de objetos, la rellena con la ficha que le toca
; al tipo -cuatro bytes de la tabla de 0x60DB- y sube la cuenta de vivos.
; Tres tipos se salen de lo normal: el 0x1E necesita TRES ranuras seguidas
; (por eso 0x5FD9 busca tres huecos consecutivos y suma dos a la cuenta),
; el 0x0E va a otra tabla -la de 0xE460, de ocho ranuras de 0x20 bytes
; contando hacia atras- y los demas a la de 0xE300, doce ranuras.
; ----------------------------------------------------------------------
saca_un_objeto:		; Busca ranura libre y monta ahi un objeto del tipo A, en la posicion DE
	ld (0cc19h),de		;5faa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Donde va, apuntado en 0xCC19
	ld (0c120h),a		;5fae   ; Y el tipo, en 0xC120
	xor a			;5fb1
	ld (0c124h),a		;5fb2
	ld a,c			;5fb5
	ld (0c121h),a		;5fb6
	ld a,(0c120h)		;5fb9
	cp 01eh		;5fbc   ; El tipo 0x1E ocupa tres ranuras
	jp z,busca_tres_ranuras_seguidas		;5fbe
	sub 00eh		;5fc1   ; Y el 0x0E va a la otra tabla
	jr z,busca_en_la_otra_tabla		;5fc3
	ld hl,0c300h		;5fc5   ; Las doce ranuras de 0xC300, de 0x20 en 0x20
	ld b,00ch		;5fc8
	ld de,00020h		;5fca
	xor a			;5fcd
	jr busca_ranura_libre		;5fce
busca_tres_ranuras_seguidas:		; El objeto grande necesita tres huecos consecutivos; si no los hay, no sale
	ld hl,0c300h		;5fd0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,00ch		;5fd3
	ld de,00020h		;5fd5
	xor a			;5fd8
L_5FD9:
	ld b,003h		;5fd9   ; Tres seguidos
L_5FDB:
	cp (hl)			;5fdb   ; Tres huecos seguidos
	add hl,de			;5fdc   ; Se compara con cero: ranura libre
	jr nz,L_5FE6		;5fdd   ; Treinta y dos bytes: la ranura siguiente
	dec b			;5fdf
	jr z,L_5FEA		;5fe0
	dec c			;5fe2
	jr nz,L_5FDB		;5fe3
	ret			;5fe5
L_5FE6:
	dec c			;5fe6
	jr nz,L_5FD9		;5fe7
	ret			;5fe9
L_5FEA:
	ld de,0ffa0h		;5fea   ; Se retrocede a la primera de las tres
L_5FED:
	add hl,de			;5fed
	exx			;5fee
	ld hl,0c126h		;5fef   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y dos mas en la cuenta de vivos: son tres ranuras
	inc (hl)			;5ff2
	inc (hl)			;5ff3
	exx			;5ff4
	jr monta_el_objeto		;5ff5
busca_en_la_otra_tabla:		; El tipo 0x0E vive en 0xC460, ocho ranuras contadas hacia atras
	ld de,0ffe0h		;5ff7   ; El tipo 0x0E va a la tabla de 0xE460
	ld b,008h		;5ffa
	ld hl,0c460h		;5ffc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Ocho ranuras contando hacia atras
busca_ranura_libre:		; La primera con el primer byte a cero
	cp (hl)			;5fff
	jr z,monta_el_objeto		;6000
	add hl,de			;6002
	djnz busca_ranura_libre		;6003
	ret			;6005
monta_el_objeto:		; Rellena la ranura: tipo, contadores a cero, la posicion, y los cuatro bytes de la tabla de 0x60DB
	ld de,(0cc19h)		;6006   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La posicion, que se aparco en 0xCC19
	exx			;600a
	ld hl,0c126h		;600b   ; Una mas en la cuenta de objetos vivos
	inc (hl)			;600e
	exx			;600f
	push hl			;6010
	pop ix		;6011
	ld a,(0c120h)		;6013
	ld (0c124h),a		;6016
	ld (ix+01bh),003h		;6019   ; El byte 27 a tres
	ld (hl),a			;601d
	inc l			;601e
	xor a			;601f
	ld (hl),a			;6020
	inc l			;6021
	ld (hl),a			;6022
	inc l			;6023
	inc l			;6024
	ld (hl),e			;6025   ; La Y va al byte 4...
	inc l			;6026
	inc l			;6027
	ld (hl),d			;6028   ; ...y la X al 6
	ld de,00005h		;6029
	add hl,de			;602c
	ld de,060dbh		;602d   ; La tabla de 0x60DB: cuatro bytes por tipo
	ld a,(0c120h)		;6030   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,a			;6033   ; Por cuatro
	add a,a			;6034
	add a,e			;6035
	ld e,a			;6036
	jr nc,L_603A		;6037
	inc d			;6039
L_603A:
	ex de,hl			;603a   ; Tres bytes de la ficha del tipo
	ldi		;603b
	ldi		;603d
	ldi		;603f
	ld a,(0c121h)		;6041   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (de),a			;6044   ; El byte 13: ocho, o seis si es el tipo 0x0D
	and a			;6045   ; El tipo 0x0D lleva seis
	jr z,L_6056		;6046
	ld b,008h		;6048
	ld a,(0c120h)		;604a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 00dh		;604d
	jr nz,L_6053		;604f
	ld b,006h		;6051
L_6053:
	ld (ix+00dh),b		;6053
L_6056:
	inc e			;6056
	ldi		;6057
	call velocidad_del_disparo		;6059   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La velocidad, que sale de la dificultad y del registro R
	ld (de),a			;605c
	inc de			;605d
	xor a			;605e
	ld (de),a			;605f
	ld a,(0c120h)		;6060
	cp 002h		;6063   ; El tipo, otra vez
	jr z,L_606F		;6065
	cp 00ah		;6067
	jr z,L_606F		;6069
	cp 00ch		;606b
	jr nz,L_6077		;606d
L_606F:
	ld a,001h		;606f
	ld (de),a			;6071
	inc de			;6072
	ld a,(0c166h)		;6073   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC166
	ld (de),a			;6076
L_6077:
	ld a,(0c120h)		;6077   ; Y cada tipo remata su ficha por su cuenta: treinta y una salidas
	dec a			;607a
	call despachador		;607b

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_6B43: Treinta y una palabras pegadas detras del
;   `call 0x400D` de 0x6B43 del cartucho. Casi todos los destinos caen en el
;   banco 3 (0xA000 del cartucho-0xBFFF del cartucho). (con 62 bytes distintos
;   del cartucho)
;   0x607e..0x60bc  (62 bytes)
DATA_tabla_del_despachador_6B43:
	defb 05bh,061h,00bh,08fh,083h,08eh,0b9h,08eh,036h,090h,099h,08fh,077h,061h,013h,093h	; 607e  [a......6...wa..	DISCO: datos distintos del cartucho (datos tabla_del_despachador_6B43) (desde 0x6080, 4 bytes)
	defb 08bh,093h,0d2h,093h,049h,09bh,0f3h,09bh,092h,099h,08fh,061h,0afh,061h,0ech,061h	; 608e  ....I......a.a.a	DISCO: datos distintos del cartucho (datos tabla_del_despachador_6B43) (desde 0x608E, 16 bytes)
	defb 0deh,061h,0ceh,060h,0ceh,060h,0ceh,060h,0ceh,060h,01bh,08eh,022h,08eh,02dh,08eh	; 609e  .a.`.`.`.`..".-.
	defb 038h,08eh,0ceh,060h,099h,09fh,08bh,061h,080h,0a0h,0b0h,0a2h,0ceh,060h	; 60ae  8..`...a.....`

; ======================================================================
; CODIGO 0x60bc..0x60cf  (19 bytes)
; ======================================================================


velocidad_del_disparo:		; El escalon de velocidad que diga la dificultad, mas cero a siete del registro R
	push hl			;60bc   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `ld a,(0e111h)` -> `ld a,(0c111h)`; `ld hl,06b97h` -> `ld hl,060cfh`
	ld a,(0c111h)		;60bd   ; 0xC111 es la dificultad
	ld hl,060cfh		;60c0
	add a,l			;60c3
	ld l,a			;60c4
	jr nc,L_60C8		;60c5
	inc h			;60c7
L_60C8:
	ld a,r		;60c8   ; El registro R: tres bits de desigualdad
	and 007h		;60ca
	add a,(hl)			;60cc
	pop hl			;60cd
L_60CE:
	ret			;60ce

; ----------------------------------------------------------------------
; DATOS velocidades_por_dificultad: Doce escalones de velocidad, uno por nivel
;   de dificultad (0xE111), en cuesta abajo: 0x80, 0x70, 0x68, 0x60, 0x48,
;   0x40, 0x38, 0x30, 0x28, 0x24, 0x20 y 0x1C. Cuanto mas bajo el numero, mas
;   rapido va el disparo. Los lee 0x6B88 del cartucho, que ademas le suma tres
;   bits del registro R.
;   0x60cf..0x60db  (12 bytes)
DATA_velocidades_por_dificultad:
	defb 080h,070h,068h,060h,048h,040h,038h,030h,028h,024h,020h,01ch	; 60cf  .ph`H@80($ .

; ----------------------------------------------------------------------
; DATOS fichas_por_tipo: Cuatro bytes por tipo de objeto, que 0x602D copia tal
;   cual a la ranura recien montada: es la ficha de arranque de cada bicho.
;   Treinta y dos tipos.
;   0x60db..0x615b  (128 bytes)
DATA_fichas_por_tipo:
	defb 01ah,018h,014h,010h	; 60db
	defb 001h,000h,000h,001h	; 60df
	defb 001h,000h,000h,001h	; 60e3
	defb 000h,08ch,00eh,001h	; 60e7
	defb 000h,0b0h,002h,001h	; 60eb
	defb 000h,0e8h,00ah,001h	; 60ef
	defb 000h,0a4h,005h,001h	; 60f3
	defb 001h,004h,000h,001h	; 60f7
	defb 000h,0bch,004h,001h	; 60fb
	defb 000h,0dch,00ah,001h	; 60ff
	defb 000h,0bch,002h,001h	; 6103
	defb 000h,0ech,002h,0ffh	; 6107
	defb 001h,029h,000h,001h	; 610b
	defb 000h,0e0h,004h,005h	; 610f
	defb 000h,0fch,008h,001h	; 6113
	defb 000h,0cch,000h,001h	; 6117
	defb 000h,088h,008h,001h	; 611b
	defb 001h,000h,000h,005h	; 611f
	defb 000h,000h,000h,000h	; 6123
	defb 000h,000h,000h,000h	; 6127
	defb 000h,000h,000h,000h	; 612b
	defb 000h,000h,000h,000h	; 612f	DISCO: datos distintos del cartucho (datos gm_marca) (desde 0x612F, 5 bytes)
	defb 001h,037h,000h,001h	; 6133
	defb 001h,038h,000h,001h	; 6137
	defb 001h,038h,000h,001h	; 613b
	defb 001h,000h,000h,001h	; 613f
	defb 001h,000h,000h,001h	; 6143
	defb 000h,0f0h,00fh,00ah	; 6147
	defb 000h,0cch,009h,001h	; 614b
	defb 000h,0a0h,006h,001h	; 614f
	defb 000h,0d0h,007h,005h	; 6153
	defb 000h,0e8h,007h,001h	; 6157

; ======================================================================
; CODIGO 0x615b..0x620f  (180 bytes)
; ======================================================================


remata_el_tipo_1:		; Le pone la velocidad partida por dos y el dibujo que digan los bits 5 y 6 de 0xC122
	call espera_hasta_el_disparo_siguiente		;615b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sra a		;615e   ; Partida por dos, con el signo
	ld (ix+010h),a		;6160
	ld a,(0c122h)		;6163
	ld c,a			;6166
	xor a			;6167
	bit 5,c		;6168   ; El bit 5 de 0xC122...
	jr z,L_616E		;616a
	ld a,002h		;616c
L_616E:
	bit 6,c		;616e   ; ...y el bit 6: entre los dos eligen uno de cuatro dibujos
	jr nz,L_6173		;6170
	inc a			;6172
L_6173:
	ld (ix+017h),a		;6173
	ret			;6176
remata_el_tipo_7:		; El bicho de la escotilla: sale hacia un lado o hacia el otro, segun el bit 0 del tipo de quien lo suelta, y sin velocidad vertical
	ld a,(0c123h)		;6177   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,00400h		;617a   ; 0x0400 hacia la derecha...
	rra			;617d
	jr nc,L_6183		;617e
	ld de,0fc00h		;6180   ; ...o 0xFC00 hacia la izquierda
L_6183:
	call pon_la_velocidad_vertical		;6183
	ld de,00000h		;6186
	jr pon_la_velocidad_horizontal		;6189
remata_con_punteria_lenta:		; Velocidad base 0x50 mas dos veces la dificultad
	ld c,050h		;618b
	jr L_6191		;618d
remata_con_punteria:		; Lo mismo pero con base 0x60
	ld c,060h		;618f
L_6191:
	ld a,(0c111h)		;6191   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La dificultad por dos, sumada a la base
	add a,a			;6194
	add a,c			;6195
	ld (0c110h),a		;6196
apunta_desde_donde_esta:		; Con la posicion del objeto, calcula las dos velocidades hacia la nave y se las guarda
	ld e,(ix+004h)		;6199
	ld d,(ix+006h)		;619c
	call apunta_a_la_nave		;619f
	ld de,(0cc12h)		;61a2   ; La velocidad vertical...
	call pon_la_velocidad_vertical		;61a6
	ld de,(0cc14h)		;61a9   ; ...y la horizontal
	jr pon_la_velocidad_horizontal		;61ad
remata_el_tipo_15:		; Copia las velocidades de 0xC142 y 0xC144, y le pone de seis a ocho de contador con el registro R
	ld hl,(0c142h)		;61af   ; La velocidad que lleva el fondo
	ld (ix+007h),l		;61b2
	ld (ix+008h),h		;61b5
	ld hl,(0c144h)		;61b8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (ix+009h),l		;61bb
	ld (ix+00ah),h		;61be
	ld a,(0c061h)		;61c1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En la fase 4 el desplazamiento va al reves
	cp 004h		;61c4
	ld hl,00088h		;61c6
	jr nz,L_61CE		;61c9
	ld hl,0ff78h		;61cb
L_61CE:
	ld (ix+017h),l		;61ce
	ld (ix+018h),h		;61d1
	ld a,r		;61d4   ; El registro R otra vez: seis u ocho
	and 002h		;61d6
	add a,006h		;61d8
	ld (ix+00dh),a		;61da
	ret			;61dd
remata_el_tipo_16:		; El dibujo sale de 0xCC1B y no lleva velocidad
	ld a,(0cc1bh)		;61de   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (ix+00ch),a		;61e1   ; El dibujo, del byte 12
	ld de,00000h		;61e4
	call pon_la_velocidad_vertical		;61e7   ; Sin velocidad
	jr pon_la_velocidad_horizontal		;61ea
pon_las_dos_velocidades:		; Las dos velocidades, cruzadas: primero la de Y y luego la de X
	ld de,(0cc14h)		;61ec
	call pon_la_velocidad_horizontal		;61f0   ; Primero la de Y...
	ld de,(0cc12h)		;61f3   ; ...y luego la de X
pon_la_velocidad_vertical:		; La velocidad vertical del objeto, en los bytes 7 y 8
	ld (ix+007h),e		;61f7
	ld (ix+008h),d		;61fa
	ret			;61fd
pon_la_velocidad_horizontal:		; Y la horizontal, en los bytes 9 y 10
	ld (ix+009h),e		;61fe   ; Los bytes 9 y 10
	ld (ix+00ah),d		;6201
	ret			;6204
reparte_por_la_fase:		; Doce salidas, una por fase
	call mira_que_musica_toca		;6205   ; DISCO: 27 bytes distintos del cartucho, con bytes de mas o de menos (tras reparte_por_la_fase)
	ld a,(0c061h)		;6208
	dec a			;620b
	call despachador		;620c

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_620f: Tabla de saltos de la despachadora 0x400D tras
;   el call de 0x620C: 12 punteros a rutinas (0x6227, 0x62A0, 0x62E1, 0x6351,
;   0x63E8, 0x6430, 0x645B, 0x6485, 0x64DB, 0x64E4, 0x64ED, 0x64F6)
;   0x620f..0x6227  (24 bytes)
DATA_tabla_de_saltos_620f:
	defb 027h,062h,0a0h,062h,0e1h,062h,051h,063h,0e8h,063h,030h,064h,05bh,064h,085h,064h	; 620f  'b.b.bQc.c0d[d.d
	defb 0dbh,064h,0e4h,064h,0edh,064h,0f6h,064h	; 621f  .d.d.d.d

; ======================================================================
; CODIGO 0x6227..0x659e  (887 bytes)
; ======================================================================


final_de_la_fase_1:		; Espera a la distancia 0x165, enciende el aviso de 0xC140 y deja el limite en 0x1C2
	ld a,(0c065h)		;6227   ; DISCO: 140 bytes distintos del cartucho, con bytes de mas o de menos (tras final_de_la_fase_1) | 0xC065: el paso del final de fase
	dec a			;622a   ; 0xC065: el paso del final de fase
	jr z,espera_a_que_muera		;622b
	dec a			;622d
	jr z,enciende_al_jefe		;622e
	dec a			;6230
	jr z,acaba_la_fase		;6231
	ld a,(0c1b0h)		;6233
	and a			;6236
	jr nz,apaga_el_jefe		;6237
	ld hl,(0c063h)		;6239   ; La distancia recorrida...
	ld de,00165h		;623c   ; ...contra 0x165
	call 0d360h		;623f
	jp z,monta_las_cinco_piezas		;6242
	ld a,(0c107h)		;6245   ; Solo en los pasos con columna nueva
	and a			;6248
	ret z			;6249
	ld a,001h		;624a
	ld (0c140h),a		;624c
	ld hl,001c2h		;624f   ; Y el desplazamiento se para en 0x1C2
	ld (0c148h),hl		;6252
sube_el_paso_del_final:		; 0xC065 + 1
	ld hl,0c065h		;6255
	inc (hl)			;6258
	ret			;6259
apaga_el_jefe:		; Con 0xC150 puesto, apaga la bandera y el aviso de 0xC1B0
	ld hl,0c150h		;625a   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;625d
	and a			;625e
	ret z			;625f
	xor a			;6260
	ld (hl),a			;6261
	ld (0c1b0h),a		;6262
	ret			;6265
espera_a_que_muera:		; Hasta que 0xC150 no se ponga, no se sigue; luego suelta el desplazamiento hasta 0x1C0
	ld hl,0c150h		;6266   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6269   ; 0xC150: hasta que no muera, no
	and a			;626a
	ret z			;626b
	xor a			;626c
	ld (0c140h),a		;626d
	ld hl,001c0h		;6270   ; El desplazamiento llega hasta 0x1C0
	ld (0c105h),hl		;6273
	jr sube_el_paso_del_final		;6276
enciende_al_jefe:		; 0xC151 a uno: el jefe entra en pantalla
	ld a,(0c107h)		;6278
	and a			;627b
	ret z			;627c
L_627D:
	xor a			;627d   ; 0xC150 a cero y 0xC114 a uno
	ld (0c150h),a		;627e
	inc a			;6281
	ld (0c114h),a		;6282   ; 0xC114 a uno
	ld hl,00001h		;6285   ; Y 0xC151 y 0xC152: el jefe en su primer paso
	ld (0c151h),hl		;6288
	jr sube_el_paso_del_final		;628b
acaba_la_fase:		; Apaga al jefe y, si la nave sigue viva, sube la fase en uno
	ld a,(0c150h)		;628d
	and a			;6290
	ret z			;6291
	ld hl,00000h		;6292
	ld (0c151h),hl		;6295
	ld a,(0c200h)		;6298   ; Con 0xC200 en negativo la nave esta muerta
	and a			;629b
	ret m			;629c
	jp pasa_a_la_fase_siguiente		;629d
final_de_la_fase_2:		; Con la pantalla parada SALTA A LA FASE 9; si no, sigue el guion de cuatro pasos y acaba en la 3
	ld a,(0c1c0h)		;62a0   ; 0xC1C0: la pantalla esta parada
	and a			;62a3
	jr z,L_62B0		;62a4
	ld a,(0c107h)		;62a6
	and a			;62a9
	ret z			;62aa
	ld a,009h		;62ab   ; La fase 9
	jp salta_a_la_fase		;62ad
L_62B0:
	ld a,(0c065h)		;62b0   ; 0xC065: el paso del final de fase
	dec a			;62b3
	jr z,espera_a_que_muera_y_borra		;62b4
	dec a			;62b6
	jr z,enciende_al_jefe_2		;62b7
	dec a			;62b9
	jr z,acaba_la_fase		;62ba
	ld a,(0c107h)		;62bc   ; DISCO: 301 bytes distintos del cartucho, con bytes de mas o de menos (tras final_de_la_fase_2) | Solo en los pasos con columna
	and a			;62bf
	ret z			;62c0
	call arranca_la_lluvia		;62c1
	jr sube_el_paso_del_final		;62c4
espera_a_que_muera_y_borra:		; Igual, y ademas borra 0xC972
	ld hl,0c150h		;62c6   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;62c9
	and a			;62ca
	ret z			;62cb
	xor a			;62cc
	ld (hl),a			;62cd
	ld (0c972h),a		;62ce
	ld hl,001dfh		;62d1   ; El desplazamiento llega hasta 0x1DF
	ld (0c105h),hl		;62d4
	jp sube_el_paso_del_final		;62d7
enciende_al_jefe_2:		; Lo mismo que 0x6278
	ld a,(0c107h)		;62da
	and a			;62dd
	ret z			;62de
	jr L_627D		;62df
final_de_la_fase_3:		; Como el anterior, pero la fase a la que salta es la 10
	ld a,(0c1c0h)		;62e1   ; 0xC1C0: la pantalla esta parada
	and a			;62e4   ; Solo en los pasos con columna
	jr z,L_62F1		;62e5
	ld a,(0c107h)		;62e7
	and a			;62ea
	ret z			;62eb
	ld a,00ah		;62ec   ; La fase 10
	jp salta_a_la_fase		;62ee
L_62F1:
	ld a,(0c065h)		;62f1   ; 0xC065: el paso del final de fase
	dec a			;62f4
	jr z,espera_y_suelta_el_scroll		;62f5
	dec a			;62f7
	jr z,enciende_al_jefe_3		;62f8
	dec a			;62fa
	jp z,acaba_la_fase		;62fb
	ld a,(0c151h)		;62fe   ; 0xC151: si ya hay jefe en pantalla
	or a			;6301
	jr nz,espera_y_apaga		;6302
	ld hl,(0c063h)		;6304   ; La distancia recorrida...
	ld de,00060h		;6307   ; ...contra 0x60
	call 0d360h		;630a
	jr z,el_otro_jefe		;630d
	ld a,(0c107h)		;630f
	and a			;6312
	ret z			;6313
	ld hl,00101h		;6314   ; 0x0101 en 0xC151: el jefe, en su primer paso
	ld (0c151h),hl		;6317
	jp sube_el_paso_del_final		;631a
el_otro_jefe:		; Con 0xC06A puesto sale el jefe 6 en vez del 1
	ld a,(0c06ah)		;631d   ; 0xC06A: la vuelta que va
	or a			;6320
	ret z			;6321
	ld hl,00601h		;6322
	ld (0c151h),hl		;6325
	ret			;6328
espera_y_apaga:		; Al morir el jefe, apaga las dos banderas
	ld hl,0c150h		;6329   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;632c
	and a			;632d
	ret z			;632e
	xor a			;632f
	ld (hl),a			;6330
	ld (0c151h),a		;6331
	ret			;6334
espera_y_suelta_el_scroll:		; Al morir el jefe, apaga las banderas y deja el desplazamiento correr hasta 0x1AF
	ld hl,0c150h		;6335   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6338   ; 0xC150 a cero
	and a			;6339
	ret z			;633a
	xor a			;633b
	ld (hl),a			;633c
	ld (0c151h),a		;633d
	ld hl,001afh		;6340   ; El desplazamiento llega hasta 0x1AF
	ld (0c105h),hl		;6343
	jp sube_el_paso_del_final		;6346
enciende_al_jefe_3:
	ld a,(0c107h)		;6349
	and a			;634c
	ret z			;634d
	jp L_627D		;634e
final_de_la_fase_4:		; Con la pantalla parada SALTA A LA FASE 11; si no, cinco pasos con dos jefes
	ld a,(0c1c0h)		;6351   ; 0xC1C0: la pantalla esta parada
	and a			;6354
	jr z,L_6361		;6355
	ld a,(0c107h)		;6357   ; Solo en los pasos con columna
	and a			;635a
	ret z			;635b
	ld a,00bh		;635c   ; La fase 11
	jp salta_a_la_fase		;635e
L_6361:
	ld a,(0c065h)		;6361
	dec a			;6364   ; 0xC065: el paso del final de fase
	jr z,el_jefe_de_la_mitad		;6365
	dec a			;6367
	jr z,espera_y_suelta_hasta_1C0		;6368
	dec a			;636a
	jr z,enciende_al_jefe_4		;636b
	dec a			;636d
	jp z,acaba_la_fase		;636e
	ld a,(0c140h)		;6371   ; 0xC140: el aviso de que hay algo esperando
	and a			;6374
	jr nz,espera_al_primero		;6375
	ld hl,(0c063h)		;6377   ; La distancia...
	ld de,00128h		;637a   ; ...contra 0x128
	call 0d360h		;637d
	ret nz			;6380
	ld a,002h		;6381   ; 0xC140 a dos, el limite en 0xB4 y 0xD0 en 0xC141
	ld (0c140h),a		;6383
	ld hl,000b4h		;6386
	ld (0c148h),hl		;6389
	ld a,0d0h		;638c
	ld (0c141h),a		;638e
	ret			;6391
espera_al_primero:		; Al morir el primero, apaga el aviso y pasa al paso siguiente
	ld hl,0c150h		;6392   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6395   ; 0xC150: hasta que no muera, no
	and a			;6396   ; 0xC150: hasta que no muera, no
	ret z			;6397
	xor a			;6398
	ld (hl),a			;6399
	ld (0c140h),a		;639a
	jp sube_el_paso_del_final		;639d
el_jefe_de_la_mitad:		; A la distancia 0x171 llama al banco 2; si no, saca el jefe 5
	ld a,(0c1b0h)		;63a0
	and a			;63a3
	jr nz,espera_al_de_la_mitad		;63a4
	ld hl,(0c063h)		;63a6
	ld de,00171h		;63a9   ; La distancia 0x171
	call 0d360h		;63ac
	jp z,monta_las_cinco_piezas		;63af
	ld a,(0c107h)		;63b2
	and a			;63b5
	ret z			;63b6
	ld hl,00501h		;63b7   ; 0x0501 en 0xC151: el jefe 5
	ld (0c151h),hl		;63ba
	jp sube_el_paso_del_final		;63bd
espera_al_de_la_mitad:		; Al morir, apaga 0xC1B0
	ld hl,0c150h		;63c0   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;63c3
	and a			;63c4
	ret z			;63c5
	xor a			;63c6
	ld (hl),a			;63c7
	ld (0c1b0h),a		;63c8
	ret			;63cb
espera_y_suelta_hasta_1C0:		; Al morir el jefe, el desplazamiento llega hasta 0x1C0
	ld hl,0c150h		;63cc   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;63cf
	and a			;63d0
	ret z			;63d1
	xor a			;63d2
	ld (hl),a			;63d3
	ld (0c151h),a		;63d4
	ld hl,001c0h		;63d7   ; El desplazamiento llega hasta 0x1C0
	ld (0c105h),hl		;63da
	jp sube_el_paso_del_final		;63dd
enciende_al_jefe_4:
	ld a,(0c107h)		;63e0   ; Solo en los pasos con columna
	and a			;63e3
	ret z			;63e4
	jp L_627D		;63e5
final_de_la_fase_5:		; Cuatro pasos, con dos llamadas al banco 3 y el desplazamiento soltado hasta 0x1FF
	ld a,(0c065h)		;63e8
	dec a			;63eb   ; 0xC065: el paso del final de fase
	jr z,espera_y_llama_al_banco3		;63ec
	dec a			;63ee
	jr z,espera_y_suelta_hasta_1FF		;63ef
	dec a			;63f1   ; Al paso 4, que acaba la fase
	jr z,enciende_al_jefe_5		;63f2
	dec a			;63f4
	jp z,acaba_la_fase		;63f5   ; DISCO: 215 bytes distintos del cartucho, con bytes de mas o de menos (tras final_de_la_fase_5)
	ld a,(0c107h)		;63f8   ; Solo en los pasos con columna
	and a			;63fb
	ret z			;63fc
	call 0a005h		;63fd   ; Una rutina del banco 3 monta lo que toque
	jp sube_el_paso_del_final		;6400
espera_y_llama_al_banco3:		; Al morir, borra 0xC988 y llama otra vez al banco 3
	ld hl,0c150h		;6403   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6406
	and a			;6407
	ret z			;6408
	xor a			;6409
	ld (hl),a			;640a
	ld (0c988h),a		;640b
	call 0a254h		;640e
	jp sube_el_paso_del_final		;6411
espera_y_suelta_hasta_1FF:		; Al morir, borra 0xC990 y el desplazamiento llega hasta 0x1FF
	ld hl,0c150h		;6414   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;6417
	and a			;6418
	ret z			;6419
	xor a			;641a
	ld (hl),a			;641b   ; Al morir, el desplazamiento llega hasta 0x1FF
	ld (0c990h),a		;641c
	ld hl,001ffh		;641f
	ld (0c105h),hl		;6422
	jp sube_el_paso_del_final		;6425
enciende_al_jefe_5:
	ld a,(0c107h)		;6428   ; Solo en los pasos con columna
	and a			;642b
	ret z			;642c
	jp L_627D		;642d
final_de_la_fase_6:		; Pasada la distancia 0xA0 saca el jefe 2, y al morir deja el limite donde este
	ld a,(0c065h)		;6430   ; 0xC065: el paso del final de fase
	dec a			;6433
	jr z,espera_y_para_donde_este		;6434
	dec a			;6436
	jp z,acaba_la_fase		;6437
	ld hl,(0c063h)		;643a
	ld de,000a0h		;643d   ; La distancia 0xA0
	call 0d360h		;6440
	ret c			;6443
	ld hl,00201h		;6444   ; 0x0201 en 0xC151: el jefe 2
	ld (0c151h),hl		;6447
	jp sube_el_paso_del_final		;644a
espera_y_para_donde_este:		; Al morir el jefe, el limite se queda en la distancia actual
	ld a,(0c150h)		;644d   ; 0xC150: hasta que no muera, no
	and a			;6450
	ret z			;6451
	ld hl,(0c063h)		;6452
	ld (0c105h),hl		;6455
	jp L_627D		;6458
final_de_la_fase_7:		; Con la pantalla parada SALTA A LA FASE 12; si no, saca el jefe 3
	ld a,(0c1c0h)		;645b   ; 0xC1C0: la pantalla esta parada
	and a			;645e
	jr z,L_646B		;645f
	ld a,(0c107h)		;6461   ; Solo en los pasos con columna
	and a			;6464
	ret z			;6465
	ld a,00ch		;6466   ; La fase 12
	jp salta_a_la_fase		;6468
L_646B:
	ld a,(0c065h)		;646b
	dec a			;646e   ; 0xC065: el paso del final de fase
	jp z,acaba_la_fase		;646f
	ld a,(0c107h)		;6472
	and a			;6475
	ret z			;6476
	ld a,001h		;6477   ; 0xC114 a uno
	ld (0c114h),a		;6479
	ld hl,00301h		;647c   ; 0x0301 en 0xC151: el jefe 3
	ld (0c151h),hl		;647f
	jp sube_el_paso_del_final		;6482
final_de_la_fase_8:		; A la distancia 0x16E saca el jefe 4 y, al matarlo, arranca la explosion del final
	ld a,(0c065h)		;6485
	dec a			;6488
	jr z,arranca_el_final_del_juego		;6489
	dec a			;648b
	jp z,acaba_el_final		;648c
	ld hl,(0c063h)		;648f
	ld de,0016eh		;6492   ; La distancia 0x16E
	call 0d360h		;6495
	ret nz			;6498
	ld hl,00401h		;6499   ; 0x0401 en 0xC151: el jefe 4
	ld (0c151h),hl		;649c   ; 0x0401 en 0xC151: el jefe 4
	jp sube_el_paso_del_final		;649f
arranca_el_final_del_juego:		; Muerto el ultimo jefe, y con la nave viva, enciende 0xC1D0: la secuencia final
	ld a,(0c150h)		;64a2
	and a			;64a5
	ret z			;64a6
	ld hl,00000h		;64a7
	ld (0c151h),hl		;64aa
	xor a			;64ad
	ld (0c150h),a		;64ae
	ld a,(0c200h)		;64b1   ; Con 0xC200 en negativo, la nave ya estaba muerta
	and a			;64b4
	ret m			;64b5
	ld hl,00001h		;64b6   ; 0xC1D0 a uno: arranca la explosion del final
	ld (0c1d0h),hl		;64b9
	ld hl,00300h		;64bc   ; 0x0300 en 0xC1D3
	ld (0c1d3h),hl		;64bf
	ld a,041h		;64c2   ; El sonido 0x41
	call 0ac00h		;64c4
	jp sube_el_paso_del_final		;64c7
acaba_el_final:		; Apaga 0xC1D0 y pasa de fase
	ld hl,0c150h		;64ca   ; 0xC150: hasta que no muera, no
	ld a,(hl)			;64cd   ; 0xC150: hasta que no muera, no
	and a			;64ce   ; 0xC150: hasta que no muera, no
	ret z			;64cf
	ld (hl),000h		;64d0
	ld hl,00000h		;64d2
	ld (0c1d0h),hl		;64d5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp pasa_a_la_fase_siguiente		;64d8
final_de_la_fase_9:		; Acabado el interludio, se vuelve a la fase 3
	ld a,(0c107h)		;64db
	and a			;64de
	ret z			;64df
	ld a,003h		;64e0   ; La fase 3, no un objeto
	jr salta_a_la_fase		;64e2
final_de_la_fase_10:		; Se vuelve a la fase 4
	ld a,(0c107h)		;64e4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo en los pasos con columna
	and a			;64e7
	ret z			;64e8
	ld a,004h		;64e9   ; La fase 4
	jr salta_a_la_fase		;64eb
final_de_la_fase_11:		; Se vuelve a la fase 5
	ld a,(0c107h)		;64ed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo en los pasos con columna
	and a			;64f0
	ret z			;64f1
	ld a,005h		;64f2   ; La fase 5
	jr salta_a_la_fase		;64f4
final_de_la_fase_12:		; Se vuelve a la fase 8, la ultima
	ld a,(0c107h)		;64f6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo en los pasos con columna
	and a			;64f9
	ret z			;64fa
	ld a,008h		;64fb   ; La fase 8
salta_a_la_fase:		; Le mete a 0xC061 la fase que traiga A, borra los contadores y arranca por 0x4208; se come la direccion de retorno con un `pop hl`
	ld (0c061h),a		;64fd
	xor a			;6500
	ld (0c107h),a		;6501   ; 0xC107, 0xC065 y 0xC1C0 a cero
	ld (0c065h),a		;6504
	ld (0c1c0h),a		;6507
	call L_4208		;650a
	ld a,01fh		;650d   ; 0x1F de distancia recorrida
	ld (0c063h),a		;650f
	pop hl			;6512   ; Se tira el retorno: de aqui no se vuelve
	ret			;6513
pasa_a_la_fase_siguiente:		; Sube la fase; pasada la octava vuelve a la primera, baja cuatro escalones de dificultad y sube la vuelta
	call sube_la_dificultad		;6514
	xor a			;6517
	ld (0c065h),a		;6518
	ld hl,0c066h		;651b   ; 0xC066 cuenta las fases jugadas
	inc (hl)			;651e
	ld hl,0c061h		;651f
	ld a,(hl)			;6522
	inc a			;6523
	ld (hl),a			;6524
	cp 009h		;6525   ; Pasada la octava, se vuelve a la primera
	jp c,L_4208		;6527
	ld (hl),001h		;652a
	ld hl,0c111h		;652c   ; Y la dificultad baja cuatro escalones
	ld a,(hl)			;652f
	sub 004h		;6530
	jr nc,L_6535		;6532
	xor a			;6534
L_6535:
	ld (hl),a			;6535
	ld hl,00000h		;6536   ; 0xE06C y 0xE06D a cero
	ld (0c06ch),hl		;6539   ; DISCO: 71 bytes distintos del cartucho, con bytes de mas o de menos (tras pasa_a_la_fase_siguiente)
	ld hl,0c06ah		;653c   ; 0xC06A: la vuelta que va
	inc (hl)			;653f
	jp nz,L_4208		;6540
	dec (hl)			;6543
	jp L_4208		;6544
mira_que_musica_toca:		; Busca en la lista de la fase el tramo de distancia en el que se esta y, si la musica es otra, la apunta
	ld a,(0c200h)		;6547   ; Con la nave muerta, no
	and a			;654a
	ret m			;654b
	ld a,(0c1c0h)		;654c   ; Ni con la pantalla parada
	and a			;654f
	ret nz			;6550
	ld a,(0c114h)		;6551   ; Ni con 0xC114 puesto
	and a			;6554
	ret nz			;6555
	ld hl,0c113h		;6556   ; 0xC113: ya hay un cambio de musica pendiente
	ld a,(hl)			;6559
	and a			;655a
	jr nz,arranca_la_musica_apuntada		;655b
	ld a,(0c061h)		;655d
	ld hl,0659ch		;6560   ; La tabla de 0x659C: una lista por fase
	call dame_palabra		;6563
	ld c,e			;6566
	ld b,d			;6567
	ld hl,(0c063h)		;6568   ; La distancia recorrida
L_656B:
	ld a,(bc)			;656b   ; Cada renglon: dos bytes de distancia y uno de musica
	ld e,a			;656c
	inc bc			;656d
	ld a,(bc)			;656e
	ld d,a			;656f
	inc bc			;6570
	call 0d360h		;6571
	jr c,L_6579		;6574
	inc bc			;6576
	jr L_656B		;6577
L_6579:
	ld a,(bc)			;6579
	ld hl,0c012h		;657a   ; Si es la que ya suena, no se toca nada
	cp (hl)			;657d
	ret z			;657e
	ld (0c113h),a		;657f   ; Y si no, se apunta en 0xC113
	ld a,(hl)			;6582
	and a			;6583
	ret z			;6584
	ld hl,06001h		;6585
	ld (0c044h),hl		;6588   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	xor a			;658b
	ld (0c046h),a		;658c
	ret			;658f
arranca_la_musica_apuntada:		; Cuando el canal calla, lanza la musica que se aparco en 0xC113; el 0xFF solo la borra
	ld a,(0c012h)		;6590   ; Hasta que el canal no calle, no se cambia
	and a			;6593
	ret nz			;6594
	ld a,(hl)			;6595
	cp 0ffh		;6596   ; El 0xFF quiere decir silencio
	ld (hl),000h		;6598
	ret z			;659a
	jp 0ac00h		;659b   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `jp 049deh` -> `jp 0ac00h`

; ----------------------------------------------------------------------
; DATOS tabla_7056_659E: parte (0x7058-0x70CA del cartucho) de tabla_7056:
;   Palabras que 0x701C del cartucho indexa con la base 0x7056 del cartucho:
;   0x65B6, 0x65BF, 0x65C8, 0x65D1, ... todas de este mismo banco. (con sus
;   punteros recolocados)
;   0x659e..0x6610  (114 bytes)
DATA_tabla_7056_659E:
	defb 0b6h,065h,0bfh,065h,0c8h,065h,0d1h,065h,0dah,065h,0e3h,065h,0ech,065h,0f5h,065h	; 659e  .e.e.e.e.e.e.e.e
	defb 0feh,065h,0feh,065h,004h,066h,00ah,066h,064h,000h,0ach,080h,001h,0afh,0ffh,0ffh	; 65ae  .e.e.f.fd.......
	defb 0b5h,064h,000h,0ach,0a7h,001h,096h,0ffh,0ffh,0b5h,060h,000h,0ach,07ch,001h,098h	; 65be  .d........`..|..
	defb 0ffh,0ffh,0b5h,064h,000h,0ach,07fh,001h,09ah,0ffh,0ffh,0b5h,064h,000h,0ach,0b7h	; 65ce  ...d........d...
	defb 001h,0a2h,0ffh,0ffh,0b5h,080h,000h,0ach,058h,001h,09ch,0ffh,0ffh,0b5h,064h,000h	; 65de  ........X.....d.
	defb 0ach,059h,001h,09eh,0ffh,0ffh,0b5h,038h,000h,0ach,07ah,001h,0a0h,0ffh,0ffh,0b5h	; 65ee  .Y.....8..z.....
	defb 0f7h,000h,0a4h,0ffh,0ffh,0ffh,0b7h,000h,0a4h,0ffh,0ffh,0ffh,077h,001h,0a4h,0ffh	; 65fe  ............w...
	defb 0ffh,0ffh	; 660e

; ======================================================================
; CODIGO 0x6610..0x66d1  (193 bytes)
; ======================================================================


sube_la_dificultad:		; Un escalon mas en 0xC111, hasta el 0x0F
	ld c,001h		;6610
	ld hl,0c111h		;6612   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;6615
	add a,c			;6616
	cp 010h		;6617   ; Dieciseis escalones como mucho
	ret nc			;6619
	ld (hl),a			;661a
	ret			;661b
corre_la_tanda_de_enemigos:		; Con 0xC140 puesto, va soltando enemigos del tipo 0x0F cada dos cuadros hasta agotar la cuenta de 0xC148
	ld a,(0c1c0h)		;661c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;661f
	ret nz			;6620
	ld a,(0c140h)		;6621   ; 0xC140: la tanda en marcha
	dec a			;6624
	ret m			;6625
	jr z,L_6637		;6626
	ld hl,0c141h		;6628
	ld a,(0c100h)		;662b   ; En los pasos con columna, la tanda se corre ocho puntos a la izquierda
	and a			;662e
	ld a,(hl)			;662f
	jr z,L_6637		;6630
	sub 008h		;6632
	ld (hl),a			;6634
	jr c,acaba_la_tanda_de_enemigos		;6635
L_6637:
	ld a,(0c003h)		;6637   ; DISCO: 114 bytes distintos del cartucho, con bytes de mas o de menos (tras corre_la_tanda_de_enemigos) | Uno de cada dos cuadros
	and 001h		;663a
	ret nz			;663c
	ld hl,(0c148h)		;663d   ; 0xC148: los que quedan por salir
	dec hl			;6640
	ld (0c148h),hl		;6641
	ld a,l			;6644
	or h			;6645
	jr z,acaba_la_tanda_de_enemigos		;6646
	call suena_al_llegar		;6648
	call pon_donde_sale		;664b
	call velocidad_de_la_tanda		;664e
	ld de,(0c146h)		;6651   ; Y sale un enemigo del tipo 0x0F
	ld a,00fh		;6655   ; El objeto 0x0F: el enemigo de la tanda
	ld c,000h		;6657   ; Sin ajuste
	jp saca_un_objeto		;6659
acaba_la_tanda_de_enemigos:		; 0xC150 a uno: la tanda esta agotada
	ld a,001h		;665c
	ld (0c150h),a		;665e
	ret			;6661
pon_donde_sale:		; Con 0xC140 en uno, alterna entre las dos posiciones de 0x66D1 segun el bit 0 de la cuenta
	ld a,(0c140h)		;6662
	dec a			;6665
	jr nz,pon_donde_sale_por_altura		;6666
	ld hl,066d1h		;6668
	ld a,(0c148h)		;666b   ; El bit 0 de la cuenta: una vez arriba y otra abajo
	and 001h		;666e   ; El bit 0: una vez arriba y otra abajo
	call dame_palabra		;6670
	ld (0c146h),de		;6673
	ret			;6677
pon_donde_sale_por_altura:		; Con 0xC140 en dos, la posicion sale de la altura de 0xC141 y la columna 0x20
	ld a,(0c141h)		;6678
	ld h,a			;667b
	ld l,020h		;667c
	ld (0c146h),hl		;667e
	ret			;6681
velocidad_de_la_tanda:		; El registro R elige una de las ocho parejas de velocidad de 0x66D5; en la fase 1 se le da la vuelta, y a media tanda se parte por dos
	ld a,r		;6682   ; El registro R: una de ocho parejas
	and 007h		;6684
	add a,a			;6686   ; Por dos: dos palabras por pareja
	ld hl,066d5h		;6687
	call dame_palabra		;668a
	inc hl			;668d
	ld c,(hl)			;668e
	inc hl			;668f
	ld b,(hl)			;6690
	ld a,(0c061h)		;6691
	dec a			;6694   ; En la fase 1, al reves
	call z,cambia_el_signo		;6695
	ld hl,(0c148h)		;6698
	push de			;669b
	ld de,001a4h		;669c   ; Pasada la mitad de la tanda...
	ld a,(0c140h)		;669f
	dec a			;66a2
	jr z,L_66A8		;66a3
	ld de,000a5h		;66a5
L_66A8:
	call 0d360h		;66a8
	pop de			;66ab
	jr c,L_66B6		;66ac
	sra d		;66ae   ; ...la velocidad se parte por dos
	rr e		;66b0
	sra b		;66b2
	rr c		;66b4
L_66B6:
	ld (0c142h),de		;66b6   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos (tras monta_el_trozo_de_metralla) | 0xC142: la velocidad vertical del fondo
	ld e,c			;66ba
	ld d,b			;66bb
	ld a,(0c140h)		;66bc
	dec a			;66bf
	ld c,002h		;66c0
	jr z,L_66C5		;66c2
	dec c			;66c4
L_66C5:
	ld a,(0c148h)		;66c5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y un bit de la cuenta le da la vuelta a la horizontal: los enemigos salen alternos
	and c			;66c8
	call nz,cambia_el_signo		;66c9
	ld (0c144h),de		;66cc   ; Y 0xC144: la horizontal
	ret			;66d0

; ----------------------------------------------------------------------
; DATOS tabla_7189: Cuatro bytes que lee 0x7122 del cartucho.
;   0x66d1..0x66d5  (4 bytes)
DATA_tabla_7189:
	defb 07fh,0bch,07fh,03ch	; 66d1

; ----------------------------------------------------------------------
; DATOS tabla_718D: Treinta y dos bytes que lee 0x7141 del cartucho.
;   0x66d5..0x66f5  (32 bytes)
DATA_tabla_718D:
	defb 000h,00bh,080h,001h	; 66d5
	defb 080h,00ah,000h,002h	; 66d9
	defb 080h,00bh,000h,004h	; 66dd
	defb 000h,00ah,090h,001h	; 66e1
	defb 080h,00ah,0b0h,001h	; 66e5
	defb 040h,00bh,000h,003h	; 66e9
	defb 070h,00ah,080h,002h	; 66ed
	defb 060h,00ah,040h,002h	; 66f1

; ======================================================================
; CODIGO 0x66f5..0x685c  (359 bytes)
; ======================================================================


mira_si_choca_con_el_mapa_2:		; Le pasa al banco 2 la posicion del objeto, con 0x10 de correccion si el bit 7 del byte 8 esta a cero
	call suma_la_aceleracion_vertical		;66f5
L_66F8:
	ld l,(ix+004h)		;66f8   ; La posicion del objeto
	ld h,(ix+006h)		;66fb   ; La posicion del objeto
	bit 7,(ix+008h)		;66fe   ; El bit 7 del byte 8 dice si se corre 0x10
	jr nz,L_6708		;6702
	ld a,l			;6704
	add a,010h		;6705
	ld l,a			;6707
L_6708:
	call choca_con_el_mapa		;6708   ; DISCO: 95 bytes distintos del cartucho, con bytes de mas o de menos (tras mira_si_choca_con_el_mapa_2) | Y el banco 2 responde
	ret nc			;670b
	jp revienta_el_enemigo		;670c
suena_al_llegar:		; En la fase 1, a la cuenta 0x1C1 suena el 0x32; en las demas, a la 0xB3 suena el 0x13
	ld hl,(0c148h)		;670f
	ld a,(0c061h)		;6712
	dec a			;6715
	jr nz,L_6728		;6716
	ld de,001c1h		;6718   ; En la fase 1, a la cuenta 0x1C1
	call 0d360h		;671b
	ret nz			;671e
	xor a			;671f
	ld (0c044h),a		;6720
	ld a,032h		;6723   ; El sonido 0x32
	jp 0ac00h		;6725
L_6728:
	ld de,000b3h		;6728   ; Y en las demas, a la 0xB3
	call 0d360h		;672b
	ret nz			;672e
	ld a,013h		;672f   ; El sonido 0x13
	jp 0ac00h		;6731
corre_la_nave:		; La tira de rutinas que mueven a la nave, sus disparos y sus opciones
	ld a,(0c1c0h)		;6734   ; Con la pantalla parada, la nave no se mueve
	and a			;6737
	ret nz			;6738
	call mira_los_choques		;6739   ; Primero, los disparos de la nave contra todo lo que hay
	call mira_los_choques_de_eb00		;673c
	call mira_los_choques_con_el_fondo		;673f
	call mira_los_choques_de_la_fase_5		;6742
	call mira_si_la_nave_choca_con_el_mapa		;6745   ; Y los choques con el mapa y con los enemigos
	call mira_si_la_nave_choca_con_un_enemigo_2		;6748
	call mira_si_la_nave_choca_con_un_enemigo		;674b
	call mira_si_la_opcion_toca_algo		;674e
	jp mira_si_la_nave_choca_con_un_disparo		;6751
mira_los_choques_de_eb00:		; Los cinco objetos de 0xCB00, solo si 0xC1B0 esta puesto
	ld a,(0c1b0h)		;6754   ; Sin 0xC1B0 no hay nada que mirar
	or a			;6757
	ret z			;6758
	ld ix,0cb00h		;6759
	ld b,005h		;675d
	jp L_6768		;675f
mira_los_choques:		; Los doce enemigos de 0xC300 contra los nueve disparos de la nave
	ld b,00ch		;6762   ; Doce enemigos
	ld ix,0c300h		;6764
L_6768:
	push bc			;6768
	ld a,(ix+000h)		;6769
	and a			;676c
	jr z,L_678D		;676d
	bit 1,(ix+01bh)		;676f   ; El bit 1 del byte 27: este se puede tocar
	jr z,L_678D		;6773
	ld hl,0c260h		;6775   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,009h		;6778
L_677A:
	ld (0cc00h),hl		;677a   ; La ranura del disparo se aparca en 0xCC00
	ld a,(hl)			;677d
	and a			;677e
	call nz,mira_un_disparo		;677f
	jr c,L_678D		;6782
	ld hl,(0cc00h)		;6784
	ld a,010h		;6787   ; Dieciseis bytes: el disparo siguiente
	add a,l			;6789
	ld l,a			;678a
	djnz L_677A		;678b
L_678D:
	pop bc			;678d
	ld de,00020h		;678e   ; Treinta y dos bytes: el enemigo siguiente
	add ix,de		;6791
	djnz L_6768		;6793
	ret			;6795
mira_un_disparo:		; Mira si el disparo cae en la caja del enemigo: 0x12 de ancho por 0x20 de alto
	cp 003h		;6796   ; El tipo 3 -el laser- se mide aparte
	jr z,mira_el_laser		;6798
	inc l			;679a
	inc l			;679b
	inc l			;679c
	ld a,(ix+004h)		;679d
	sub (hl)			;67a0
	add a,010h		;67a1   ; 0x12 de ancho
	cp 012h		;67a3
	ret nc			;67a5
	inc l			;67a6
	inc l			;67a7
	ld a,(hl)			;67a8
	cp 0f0h		;67a9   ; Pasada la Y 0xF0, el disparo se ha ido
	ret nc			;67ab
	sub (ix+006h)		;67ac
	add a,010h		;67af
	cp 020h		;67b1   ; Y 0x20 de alto
	ret nc			;67b3
	ld hl,(0cc00h)		;67b4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El disparo se gasta
	ld (hl),000h		;67b7
	ld a,(ix+000h)		;67b9
	cp 00bh		;67bc   ; Los tipos 0x0B, 0x1B y 0x1E aguantan
	jp z,solo_suena		;67be
	cp 01bh		;67c1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp z,solo_suena		;67c3
	cp 01eh		;67c6
	jp z,solo_suena		;67c8
	cp 019h		;67cb
	jp z,empieza_a_explotar		;67cd
	dec (ix+00fh)		;67d0   ; Y a los demas les baja un punto de vida el byte 15
	ret nz			;67d3
	jp cobra_el_enemigo		;67d4
mira_el_laser:		; El laser mide distinto: la altura sale de su propia ficha, multiplicada por ocho
	inc l			;67d7
	inc l			;67d8
	inc l			;67d9
	ld a,(ix+004h)		;67da
	sub (hl)			;67dd
	add a,010h		;67de   ; 0x12 de ancho, igual
	cp 012h		;67e0   ; 0x12 de ancho
	ret nc			;67e2
	inc l			;67e3
	inc l			;67e4
	ld a,(ix+006h)		;67e5
	sub (hl)			;67e8
	cp 0f0h		;67e9
	jr nc,L_67FA		;67eb
	ex af,af'			;67ed
	ld a,007h		;67ee   ; Siete bytes mas alla: el largo del laser
	add a,l			;67f0
	ld l,a			;67f1
	ld a,(hl)			;67f2
	add a,a			;67f3   ; Por ocho
	add a,a			;67f4
	add a,a			;67f5
	ld c,a			;67f6
	ex af,af'			;67f7
	cp c			;67f8
	ret nc			;67f9
L_67FA:
	ld a,(ix+000h)		;67fa   ; Los tipos 0x0B, 0x1B y 0x1E aguantan
	cp 00bh		;67fd   ; Los tipos 0x0B, 0x1B y 0x1E aguantan
	jr z,solo_suena		;67ff   ; Los tipos que aguantan
	cp 01bh		;6801
	jr z,solo_suena		;6803
	cp 01eh		;6805
	jr z,solo_suena		;6807
	cp 019h		;6809
	jp z,empieza_a_explotar		;680b
cobra_el_enemigo:		; Un punto, o cinco si es del tipo 0x1F
	ld de,00001h		;680e
	ld a,(ix+000h)		;6811
	cp 01fh		;6814   ; El tipo 0x1F paga cinco
	jr nz,L_681B		;6816
	ld de,00005h		;6818
L_681B:
	call suma_a_la_puntuacion		;681b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
revienta_el_enemigo:		; Suena lo que diga la tabla de 0x685B para ese tipo, y el objeto pasa a ser explosion del tipo 0x15
	ld d,000h		;681e
	ld e,(ix+000h)		;6820
	ld hl,l685bh		;6823   ; La tabla de 0x685B: que sonido lleva cada tipo
	add hl,de			;6826
	ld a,(hl)			;6827
	call 0ac00h		;6828
	ld bc,01578h		;682b   ; Tipo 0x15, dibujo 0x78
	ld a,(ix+000h)		;682e
	cp 00dh		;6831   ; El tipo 0x0D lleva otro dibujo
	jr nz,L_6838		;6833
	ld bc,014f0h		;6835
L_6838:
	ld (ix+000h),b		;6838
	ld (ix+00ch),c		;683b
	ld a,(ix+00bh)		;683e   ; Si se dibujaba con caracteres, quince cuadros de explosion
	ld (ix+00bh),000h		;6841
	and a			;6845
	jr z,L_684C		;6846
	ld (ix+00dh),00fh		;6848
L_684C:
	xor a			;684c
	ld (ix+002h),a		;684d
	ld (ix+01bh),a		;6850
	scf			;6853   ; Sale con acarreo: se ha reventado
	ret			;6854
solo_suena:		; Los que aguantan el impacto solo hacen sonar el 6
	ld a,006h		;6855
	call 0ac00h		;6857   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	scf			;685a
L_685B:
	ret			;685b

; ----------------------------------------------------------------------
; DATOS tabla_730F (tramo): Treinta y dos bytes que lee 0x72D7 del cartucho
;   con la base 0x685B.
;   0x685c..0x687b  (31 bytes)  de 0x685b..0x687b (32 bytes)
DATA_tabla_730F_685C:
	defb 00ah,008h,008h,008h,00ah,00ah,008h,008h,008h,008h,008h,008h,009h,00dh,00dh,00dh	; 685c  ................
	defb 00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00bh,00dh,00dh,00dh	; 686c  ...............

; ======================================================================
; CODIGO 0x687b..0x6aaf  (564 bytes)
; ======================================================================


mira_si_la_nave_choca_con_el_mapa:		; Le pregunta al banco 2; si choca, la nave muere
	ld a,(0c200h)		;687b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc a			;687e
	ret z			;687f
	call choca_la_nave		;6880
	ret nc			;6883
	jp la_nave_ha_muerto		;6884
mira_si_la_nave_choca_con_un_disparo:		; Los diez de 0xC500 contra la nave, con caja de dos por dos
	ld a,(0c200h)		;6887
	inc a			;688a
	ret z			;688b
	ld ix,0c500h		;688c   ; Los diez disparos enemigos
	ld l,00ah		;6890
	ld bc,00202h		;6892   ; Dos de ancho por dos de alto
	call hay_alguno_encima		;6895
	ret nc			;6898
	xor a			;6899
	ld (ix+000h),a		;689a
	ld (ix+01bh),a		;689d
	jp la_nave_ha_muerto		;68a0
hay_alguno_encima:		; Recorre las ranuras buscando alguno cuya caja pille el punto (0xC204+4, 0xC206+1)
	ld a,(0c204h)		;68a3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fila de la nave mas cuatro
	add a,004h		;68a6
	ld e,a			;68a8
	ld a,(0c206h)		;68a9   ; Y su columna mas uno
	inc a			;68ac
	ld d,a			;68ad
	exx			;68ae
	ld de,00020h		;68af   ; Treinta y dos bytes por ranura
	ld bc,00c08h		;68b2   ; La caja: 0x0C de alto por 8 de ancho
	exx			;68b5
L_68B6:
	ld a,(ix+000h)		;68b6   ; La ranura a cero esta libre
	or a			;68b9
	jr z,L_68D8		;68ba
	bit 0,(ix+01bh)		;68bc   ; El bit 0 del byte 27: este puede tocar a la nave
	jr z,L_68D8		;68c0   ; Treinta y dos bytes por ranura
	ld a,(ix+004h)		;68c2
	sub e			;68c5
	exx			;68c6
	cp c			;68c7
	exx			;68c8
	jr c,L_68CE		;68c9
	add a,c			;68cb
	jr nc,L_68D8		;68cc
L_68CE:
	ld a,(ix+006h)		;68ce   ; Y la Y
	sub d			;68d1
	exx			;68d2
	cp b			;68d3
	exx			;68d4
	ret c			;68d5
	add a,b			;68d6
	ret c			;68d7
L_68D8:
	exx			;68d8   ; Treinta y dos bytes: la ranura siguiente
	add ix,de		;68d9
	exx			;68db
	dec l			;68dc
	jr nz,L_68B6		;68dd
	xor a			;68df
	ret			;68e0
mira_si_la_nave_choca_con_un_enemigo:		; Con el escudo por debajo de 2, los diez de 0xC500 pueden matarla
	ld a,(0c200h)		;68e1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC200 por debajo de dos: sin escudo
	cp 002h		;68e4
	ret m			;68e6
	ld ix,0c500h		;68e7
	ld b,00ah		;68eb   ; Diez disparos
	ld a,(0c204h)		;68ed   ; La fila de la nave y su columna mas doce
	ld l,a			;68f0
	ld a,(0c206h)		;68f1
	add a,00ch		;68f4
	ld h,a			;68f6
	ld de,00020h		;68f7   ; Treinta y dos bytes por ranura
L_68FA:
	ld a,(ix+000h)		;68fa
	and a			;68fd
	jp z,L_691E		;68fe
	ld c,00bh		;6901   ; La caja es de 0x0B de alto, o de 0x19 si el disparo se dibuja con caracteres
	ld a,(ix+00bh)		;6903
	and a			;6906
	jr z,L_690B		;6907
	ld c,019h		;6909
L_690B:
	ld a,l			;690b
	sub (ix+004h)		;690c
	add a,010h		;690f   ; 0x13 de ancho
	cp 013h		;6911
	jr nc,L_691E		;6913
	ld a,h			;6915   ; 0x13 de ancho
	sub (ix+006h)		;6916
	add a,00ch		;6919   ; Pasada la caja, el disparo no toca
	cp c			;691b
	jr c,la_nave_toca_algo		;691c
L_691E:
	add ix,de		;691e
	djnz L_68FA		;6920
	ret			;6922
la_nave_toca_algo:		; Si lo tocado se dibuja con caracteres, la nave revienta; si no, solo pierde escudo
	ld a,(ix+00bh)		;6923   ; El byte 11: si se dibuja con caracteres
	and a			;6926
	jr nz,muere_la_nave		;6927
	call baja_el_escudo		;6929   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
apaga_la_ranura:		; Deja la ranura libre
	xor a			;692c
	ld (ix+000h),a		;692d   ; La ranura queda libre
	ld (ix+01bh),a		;6930
	ret			;6933
muere_la_nave:		; 0xC200 a uno y 0xC201 a cero: la nave se acabo
	ld hl,00001h		;6934
	ld (0c200h),hl		;6937   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y la nave se acabo
	call apaga_la_ranura		;693a
	jp refresca_el_medidor		;693d
quita_escudo_y_cobra:		; Baja el escudo y, segun el tipo, revienta al enemigo o cobra sus puntos
	call baja_el_escudo		;6940
	ld a,(ix+000h)		;6943
	cp 01eh		;6946   ; El tipo 0x1E: el grande
	call z,cobra_el_objeto_grande		;6948
	cp 019h		;694b
	jp z,empieza_a_explotar		;694d
	sub 012h		;6950   ; Los tipos del 0x12 al 0x1A son explosiones: no cobran
	cp 009h		;6952
	ret c			;6954
	jp cobra_el_enemigo		;6955
baja_el_escudo:		; 0xC201 baja; con menos de dos queda el escudo flojo, y al llegar a cero se apaga
	ld b,001h		;6958
	ld hl,0c201h		;695a
	dec (hl)			;695d   ; Un punto menos de escudo
	jr z,L_6967		;695e
	ld a,(hl)			;6960
	cp 002h		;6961   ; Por debajo de dos, el escudo va justo
	jr c,L_6966		;6963
	inc b			;6965
L_6966:
	inc b			;6966
L_6967:
	dec l			;6967
	ld (hl),b			;6968
	jp refresca_el_medidor		;6969   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
mira_si_la_nave_choca_con_un_enemigo_2:		; Los doce de 0xC300, con caja de 0x21 por 0x15
	ld a,(0c200h)		;696c   ; 0xC200 por debajo de dos: sin escudo
	cp 002h		;696f
	ret m			;6971
	ld ix,0c300h		;6972
	ld b,00ch		;6976   ; Doce enemigos
	ld a,(0c204h)		;6978   ; La fila de la nave y su columna mas doce
	ld l,a			;697b
	ld a,(0c206h)		;697c
	add a,00ch		;697f
	ld h,a			;6981
	ld de,00020h		;6982
L_6985:
	ld a,(ix+000h)		;6985
	and a			;6988
	jr z,L_69A5		;6989
	bit 1,(ix+01bh)		;698b   ; El bit 1 del byte 27: este se puede tocar
	jr z,L_69A5		;698f
	ld a,l			;6991
	sub (ix+004h)		;6992
	add a,010h		;6995
	cp 021h		;6997   ; 0x21 de ancho...
	jr nc,L_69A5		;6999
	ld a,h			;699b
	sub (ix+006h)		;699c
	add a,00ch		;699f
	cp 015h		;69a1   ; ...y 0x15 de alto
	jr c,quita_escudo_y_cobra		;69a3   ; 0x15 de alto
L_69A5:
	add ix,de		;69a5
	djnz L_6985		;69a7
	ret			;69a9
mira_si_la_opcion_toca_algo:		; La misma cuenta pero para las opciones, con caja de 0x0C por 0x0C
	ld a,(0c200h)		;69aa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc a			;69ad
	ret z			;69ae
	ld ix,0c300h		;69af
	ld l,00ch		;69b3
	ld bc,00c0ch		;69b5   ; Doce de ancho por doce de alto
	call hay_alguno_sobre_la_nave		;69b8
	ret nc			;69bb
	ld a,(ix+000h)		;69bc
	sub 012h		;69bf   ; Los tipos del 0x12 al 0x1A son explosiones
	jp c,cobra_y_muere		;69c1
	cp 009h		;69c4
	jp c,reparte_por_el_tipo_tocado		;69c6
	cp 00ch		;69c9
	call z,cobra_el_objeto_grande		;69cb
cobra_y_muere:		; Cobra el enemigo y la nave se va
	call cobra_el_enemigo		;69ce
	jp la_nave_ha_muerto		;69d1
cobra_el_objeto_grande:		; El objeto de tres ranuras: se retrocede a la primera, se avisa al banco 3 y se cobran 0x10 puntos
	push ix		;69d4
	ld a,(ix+013h)		;69d6   ; El byte 19 dice cual de las tres ranuras es
	or a			;69d9
	jr z,L_69E6		;69da
	ld de,0ffe0h		;69dc   ; 0x20 o 0x40 bytes hacia atras: la primera
	dec a			;69df
	jr z,L_69E4		;69e0
	ld e,0c0h		;69e2
L_69E4:
	add ix,de		;69e4
L_69E6:
	call 0a3f2h		;69e6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,00010h		;69e9   ; Diez puntos en BCD
	call suma_a_la_puntuacion		;69ec
	pop ix		;69ef
	ret			;69f1
reparte_por_el_tipo_tocado:		; Segun el tipo, la opcion se lleva una mejora, una nave o un premio
	or a			;69f2   ; El tipo 0 es la mejora del medidor
	jp z,recoge_la_mejora_del_medidor		;69f3
	dec a			;69f6   ; El 1, la bomba
	jp z,recoge_la_bomba		;69f7   ; El tipo 4 es la nave de regalo
	sub 003h		;69fa
	jr z,recoge_una_nave		;69fc
	dec a			;69fe   ; Los tipos 5 y 6, la capsula
	jr z,recoge_una_capsula		;69ff
	dec a			;6a01
	jr z,recoge_una_capsula		;6a02
	dec a			;6a04   ; Y el 7, la explosion
	jr z,empieza_a_explotar		;6a05
	ret			;6a07
recoge_una_nave:		; Convierte el objeto en el 0x1A, le pone el dibujo 0xE0, suena el 0x11 y regala una nave
	call convierte_en_premio		;6a08
	ld (ix+00dh),002h		;6a0b
	ld (ix+00ch),0e0h		;6a0f
	ld a,011h		;6a13   ; El sonido 0x11
	call 0ac00h		;6a15   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp regala_una_nave		;6a18   ; Y una nave mas
recoge_una_capsula:		; Lo mismo, con el dibujo sacado de 0xC128 y el sonido 0x10
	call convierte_en_premio		;6a1b
	ld (ix+00dh),008h		;6a1e
	call cobra_la_capsula		;6a22
	ld a,(0c128h)		;6a25   ; 0xC128: cuantas capsulas seguidas van
	add a,a			;6a28
	add a,a			;6a29
	add a,0e0h		;6a2a
	ld (ix+00ch),a		;6a2c
	ld a,010h		;6a2f   ; El sonido 0x10
	jp 0ac00h		;6a31   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
empieza_a_explotar:		; El objeto pasa a ser explosion: tipo (byte 14) mas 0x13, deja de poder tocarse y se borra su dibujo de la pantalla
	ld a,(ix+00eh)		;6a34   ; El byte 14 dice de que tipo era
	ld b,a			;6a37
	add a,013h		;6a38   ; Mas 0x13: los tipos de explosion
	ld (ix+000h),a		;6a3a   ; El tipo de explosion que le toca
	ld a,b			;6a3d
	sub 003h		;6a3e
	ld b,037h		;6a40   ; El dibujo 0x37, o el 0x38 con su color
	jr z,L_6A4F		;6a42
	inc b			;6a44
	ld c,001h		;6a45
	dec a			;6a47
	jr z,L_6A4C		;6a48
	ld c,008h		;6a4a
L_6A4C:
	ld (ix+017h),c		;6a4c
L_6A4F:
	ld (ix+00ch),b		;6a4f
	res 1,(ix+01bh)		;6a52   ; Se apaga el bit 1: ya no choca con nada
	xor a			;6a56
	ld (ix+013h),a		;6a57   ; Los cuatro caracteres del objeto, a cero
	ld (ix+014h),a		;6a5a
	ld (ix+015h),a		;6a5d
	ld (ix+016h),a		;6a60
	ld l,(ix+004h)		;6a63   ; La casilla donde estaba
	ld h,(ix+006h)		;6a66   ; El byte 15 se queda con el tipo
	call casilla_a_direccion_de_ram		;6a69
	xor a			;6a6c
	ld (hl),a			;6a6d   ; Los dos caracteres de arriba...
	inc hl			;6a6e
	ld (hl),a			;6a6f
	ld bc,0001fh		;6a70   ; ...y los dos de abajo
	add hl,bc			;6a73
	ld (hl),a			;6a74
	inc hl			;6a75
	ld (hl),a			;6a76
	scf			;6a77
	ret			;6a78
convierte_en_premio:		; El objeto se guarda su tipo en el byte 24 y pasa a ser el 0x1A, el que sube flotando
	ld a,(ix+000h)		;6a79   ; El byte 24 se queda con el tipo de antes
	ld (ix+018h),a		;6a7c   ; Los cuatro caracteres del objeto, a cero
	ld (ix+000h),01ah		;6a7f
	ld (ix+002h),00ah		;6a83
	ld a,(ix+004h)		;6a87
	ld (ix+019h),a		;6a8a   ; El byte 25 se queda con la X
	ld (ix+00bh),000h		;6a8d   ; Y deja de dibujarse y de chocar
	ld (ix+01bh),000h		;6a91   ; Y la marca de vivo, a cero
	ret			;6a95
cobra_la_capsula:		; Sube la cuenta de capsulas y paga lo que diga la tabla de 0x6AAD
	call sube_la_cuenta_de_capsulas		;6a96   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,L_6AAD		;6a99
	call dame_palabra		;6a9c
	jp suma_a_la_puntuacion		;6a9f
sube_la_cuenta_de_capsulas:		; 0xC128 sube hasta siete y ahi se queda
	ld hl,0c128h		;6aa2
	ld a,(hl)			;6aa5
	inc a			;6aa6
	cp 008h		;6aa7   ; Siete es el tope
	jr c,L_6AAD		;6aa9
	ld a,007h		;6aab
L_6AAD:
	ld (hl),a			;6aad
	ret			;6aae

; ----------------------------------------------------------------------
; DATOS puntos_de_la_capsula (tramo): Ocho palabras en BCD, cada una el doble
;   o el quintuplo de la anterior: lo que paga la capsula numero N, con N
;   contando en 0xE128 y topando en siete. Las lee 0x754D del cartucho.
;   0x6aaf..0x6abd  (14 bytes)  de 0x6aad..0x6abd (16 bytes)
DATA_6AAF:
	defw 00001h	; 6aaf
	defw 00002h	; 6ab1
	defw 00005h	; 6ab3
	defw 00010h	; 6ab5
	defw 00020h	; 6ab7
	defw 00050h	; 6ab9
	defw 00100h	; 6abb

; ======================================================================
; CODIGO 0x6abd..0x6bc0  (259 bytes)
; ======================================================================


recoge_la_mejora_del_medidor:		; Avanza la casilla del medidor de mejoras -de una a seis, en redondo-, cobra cinco puntos y suena el 0x11
	ld hl,0c130h		;6abd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;6ac0
	inc a			;6ac1
	cp 007h		;6ac2   ; Seis casillas, y de la sexta vuelve a la primera
	jr c,L_6AC8		;6ac4
	ld a,001h		;6ac6
L_6AC8:
	ld (hl),a			;6ac8
	call apaga_el_objeto		;6ac9
	ld de,00005h		;6acc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Cinco puntos
	call suma_a_la_puntuacion		;6acf
	ld a,011h		;6ad2   ; El sonido 0x11
	call 0ac00h		;6ad4
	jp refresca_el_medidor		;6ad7
recoge_la_bomba:		; Suena el 0x12 y revienta de golpe todo lo que hay en las dos tablas
	call apaga_el_objeto		;6ada
	ld a,012h		;6add   ; El sonido 0x12
	call 0ac00h		;6adf
revienta_todo:		; Los doce de 0xC460 y los cinco de 0xCB80, contados hacia atras
	ld ix,0c460h		;6ae2
	ld b,00ch		;6ae6   ; Doce ranuras
	call L_6AF1		;6ae8
	ld ix,0cb80h		;6aeb
	ld b,005h		;6aef   ; Y cinco mas
L_6AF1:
	push bc			;6af1
	ld a,(ix+000h)		;6af2
	dec a			;6af5
	cp 00fh		;6af6   ; Los tipos del 1 al 0x0F: los que cobran
	call c,cobra_el_enemigo		;6af8
	pop bc			;6afb
	ld de,0ffe0h		;6afc   ; Treinta y dos bytes hacia atras
	add ix,de		;6aff
	djnz L_6AF1		;6b01
	ret			;6b03
hay_alguno_sobre_la_nave:		; Como 0x68A3, pero con IX ya puesto: recorre L ranuras buscando la que pille el punto de la nave
	ld a,(0c204h)		;6b04   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fila de la nave mas cuatro y su columna mas uno
	add a,004h		;6b07
	ld e,a			;6b09
	ld a,(0c206h)		;6b0a
	inc a			;6b0d
	ld d,a			;6b0e
	exx			;6b0f
	ld de,00020h		;6b10   ; Treinta y dos bytes por ranura
	ld bc,00c08h		;6b13   ; La caja: 0x0C de alto por 8 de ancho
	exx			;6b16
L_6B17:
	bit 0,(ix+01bh)		;6b17   ; El bit 0 del byte 27: este puede tocar a la nave
	jr z,L_6B33		;6b1b   ; El bit 0 del byte 27
	ld a,(ix+004h)		;6b1d
	sub e			;6b20
	exx			;6b21
	cp c			;6b22
	exx			;6b23
	jr c,L_6B29		;6b24
	add a,c			;6b26
	jr nc,L_6B33		;6b27
L_6B29:
	ld a,(ix+006h)		;6b29   ; Y la Y
	sub d			;6b2c
	exx			;6b2d
	cp b			;6b2e
	exx			;6b2f
	ret c			;6b30
	add a,b			;6b31
	ret c			;6b32
L_6B33:
	exx			;6b33   ; Treinta y dos bytes: la ranura siguiente
	add ix,de		;6b34   ; Treinta y dos bytes: la ranura siguiente
	exx			;6b36
	dec l			;6b37
	jr nz,L_6B17		;6b38
	xor a			;6b3a
	ret			;6b3b
la_nave_ha_muerto:		; Borra el mando, suena el 0x47 y se lo lleva el banco 2
	nop			;6b3c
	xor a			;6b3d
	ld (0c044h),a		;6b3e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,047h		;6b41   ; El sonido 0x47
	call 0ac00h		;6b43
	jp mata_la_nave		;6b46
cae_dentro_de_la_caja:		; Mira si el punto de HL cae dentro de la caja de BC alrededor de DE
	ld a,l			;6b49   ; La X contra la caja
	sub e			;6b4a
	exx			;6b4b
	cp c			;6b4c
	exx			;6b4d
	jr c,L_6B52		;6b4e
	add a,c			;6b50
	ret nc			;6b51
L_6B52:
	ld a,h			;6b52   ; Y la Y
	sub d			;6b53
	exx			;6b54
	cp b			;6b55
	exx			;6b56
	ret c			;6b57
	add a,b			;6b58
	ret			;6b59
mira_los_choques_con_el_jefe:		; Los nueve disparos de la nave contra las piezas del jefe, mientras 0xC155 este a cero
	ld a,(0c151h)		;6b5a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin jefe no hay nada que mirar
	and a			;6b5d
	ret z			;6b5e
	ld a,(0c155h)		;6b5f
	and a			;6b62
	ret nz			;6b63
	ld hl,0c260h		;6b64
	ld b,009h		;6b67
L_6B69:
	ld (0cc00h),hl		;6b69   ; Cada uno se aparca en 0xCC00
	push bc			;6b6c   ; Cada disparo se aparca en 0xCC00
	call mira_un_disparo_contra_el_jefe		;6b6d
	pop bc			;6b70
	ld hl,(0cc00h)		;6b71
	ld de,00010h		;6b74   ; Dieciseis bytes: el siguiente
	add hl,de			;6b77
	djnz L_6B69		;6b78
	ret			;6b7a
mira_un_disparo_contra_el_jefe:		; Recorre las piezas del jefe de 0xC780; cuantas hay lo dice la tabla de 0x1874, indexada por el paso 0xC152
	ld a,(hl)			;6b7b
	and a			;6b7c
	ret z			;6b7d
	exx			;6b7e
	ld de,00010h		;6b7f   ; Dieciseis bytes por pieza
	ld bc,01002h		;6b82   ; La caja: 0x10 de alto por 2 de ancho
	exx			;6b85   ; Dieciseis bytes por pieza
	inc l			;6b86
	inc l			;6b87
	inc l			;6b88
	ld e,(hl)			;6b89
	inc l			;6b8a
	inc l			;6b8b
	ld d,(hl)			;6b8c
	ld ix,0c780h		;6b8d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 003h		;6b91   ; El disparo 3 -el laser- se mide aparte
	call z,alto_del_laser		;6b93
	ld a,(0c152h)		;6b96
	ld hl,06bc0h		;6b99   ; La tabla de 0x1874: cuantas piezas tiene el jefe en cada paso
	add a,l			;6b9c
	ld l,a			;6b9d
	jr nc,L_6BA1		;6b9e
	inc h			;6ba0
L_6BA1:
	ld b,(hl)			;6ba1
L_6BA2:
	ld a,(ix+000h)		;6ba2   ; La ranura a cero esta libre
	and a			;6ba5   ; La posicion de la pieza
	jr z,L_6BB9		;6ba6
	ld l,(ix+003h)		;6ba8
	ld h,(ix+005h)		;6bab
	push bc			;6bae
	call caja_de_la_pieza		;6baf
	call cae_dentro_de_la_caja		;6bb2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop bc			;6bb5
	jp c,le_da_al_jefe		;6bb6
L_6BB9:
	exx			;6bb9   ; Dieciseis bytes: la pieza siguiente
	add ix,de		;6bba
	exx			;6bbc
	djnz L_6BA2		;6bbd
	ret			;6bbf

; ----------------------------------------------------------------------
; DATOS tabla_7674: Siete bytes que lee 0x764D del cartucho.
;   0x6bc0..0x6bc7  (7 bytes)
DATA_tabla_7674:
	defb 001h,008h,007h,001h,002h,008h,001h	; 6bc0

; ======================================================================
; CODIGO 0x6bc7..0x6c3b  (116 bytes)
; ======================================================================


alto_del_laser:		; El laser mide lo que diga su ficha, mas uno y por ocho
	ld a,007h		;6bc7   ; Siete bytes mas alla: el largo
	add a,l			;6bc9
	ld l,a			;6bca
	ld a,(hl)			;6bcb
	inc a			;6bcc
	add a,a			;6bcd   ; Mas uno y por ocho
	add a,a			;6bce
	add a,a			;6bcf
	exx			;6bd0
	ld b,a			;6bd1
	exx			;6bd2
	ret			;6bd3
caja_de_la_pieza:		; Cada pieza del jefe tiene su propia caja, y las de los tipos 4 y 7 salen de la tabla de 0x6C3B
	ld a,(ix+000h)		;6bd4   ; El tipo de pieza manda
	dec a			;6bd7
	jr z,L_6BEC		;6bd8
	dec a			;6bda   ; El tipo 1
	jr z,L_6C21		;6bdb
	dec a			;6bdd   ; El tipo 2
	jr z,L_6BF0		;6bde
	dec a			;6be0   ; El tipo 3
	jr z,L_6C04		;6be1
	dec a			;6be3   ; El tipo 4
	jr z,L_6C00		;6be4
	dec a			;6be6   ; Y el tipo 5
	jr z,L_6C37		;6be7
	dec a			;6be9
	jr z,L_6C25		;6bea
L_6BEC:
	ld bc,05840h		;6bec   ; 0x58 de alto por 0x40 de ancho
	ret			;6bef
L_6BF0:
	ld bc,02020h		;6bf0   ; 0x20 por 0x20, o mas pequena segun el paso
	ld a,(ix+001h)		;6bf3
	dec a			;6bf6
	ret m			;6bf7
	ld bc,01010h		;6bf8
	ret z			;6bfb
	ld bc,00810h		;6bfc
	ret			;6bff
L_6C00:
	ld bc,01010h		;6c00   ; 0x10 por 0x10
	ret			;6c03
L_6C04:
	push de			;6c04
	ld de,06c3bh		;6c05   ; La tabla de 0x6C3B, indexada por la Y
	ld a,(ix+006h)		;6c08   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call corre_el_centro		;6c0b
	pop de			;6c0e
	ld bc,01008h		;6c0f
	ret			;6c12
corre_el_centro:		; Suma a HL la pareja de la tabla, mas seis en la X
	add a,a			;6c13   ; Por dos: dos bytes por entrada
	call suma_a_a_de		;6c14
	ld a,(de)			;6c17
	add a,l			;6c18
	add a,006h		;6c19   ; Y seis mas en la X
	ld l,a			;6c1b
	inc de			;6c1c
	ld a,(de)			;6c1d
	add a,h			;6c1e
	ld h,a			;6c1f
	ret			;6c20
L_6C21:
	ld bc,02020h		;6c21   ; 0x20 por 0x20
	ret			;6c24
L_6C25:
	ld bc,00808h		;6c25   ; 8 por 8, y el centro sale de otra tabla del banco 2
	push de			;6c28
	ld de,06c3bh		;6c29
	ld de,09aa2h		;6c2c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(ix+00ah)		;6c2f
	call corre_el_centro		;6c32
	pop de			;6c35
	ret			;6c36
L_6C37:
	ld bc,02018h		;6c37   ; 0x18 de ancho por 0x20 de alto
	ret			;6c3a

; ----------------------------------------------------------------------
; DATOS tabla_76EF: Ochenta bytes que leen 0x6C05 y 0x6C29.
;   0x6c3b..0x6c8b  (80 bytes)
DATA_tabla_76EF:
	defb 013h,009h,014h,004h,014h,00ah,014h,000h,00ch,004h,004h,00eh,000h,011h,0fch,010h	; 6c3b  ................
	defb 0feh,019h,002h,019h,014h,008h,013h,005h,014h,00ah,013h,000h,013h,004h,014h,00eh	; 6c4b  ................
	defb 00fh,010h,00bh,010h,009h,018h,006h,018h,014h,008h,014h,00ch,014h,006h,014h,010h	; 6c5b  ................
	defb 013h,014h,013h,01bh,01fh,018h,00bh,018h,00ah,018h,005h,018h,014h,008h,014h,00ch	; 6c6b  ................
	defb 015h,007h,014h,011h,00ch,014h,004h,01ah,0ffh,01ah,0fch,018h,0feh,018h,002h,019h	; 6c7b  ................

; ======================================================================
; CODIGO 0x6c8b..0x708a  (1023 bytes)
; ======================================================================


le_da_al_jefe:		; Gasta el disparo -uno si es laser, cuatro si no-, le quita vida a la pieza y mira si se acabo
	ld a,(ix+000h)		;6c8b
	dec a			;6c8e
	jp z,golpe_al_nucleo		;6c8f
	ld hl,(0cc00h)		;6c92   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El disparo que ha dado
	ld c,001h		;6c95
	ld a,(hl)			;6c97
	cp 003h		;6c98   ; El tipo 3 -el laser- no se gasta: solo quita uno
	jr z,L_6CA0		;6c9a
	ld c,004h		;6c9c   ; Los demas quitan cuatro y desaparecen
	ld (hl),000h		;6c9e
L_6CA0:
	ld b,(ix+000h)		;6ca0
	ld a,(ix+009h)		;6ca3   ; El byte 9 es la vida de la pieza
	sub c			;6ca6
	ld (ix+009h),a		;6ca7
	dec b			;6caa
	dec b			;6cab
	jr z,golpe_a_la_pieza_1		;6cac   ; Cada tipo de pieza remata su golpe por su lado
	dec b			;6cae
	jp z,golpe_a_la_pieza_2		;6caf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec b			;6cb2
	jr z,L_6D29		;6cb3   ; El tipo 4
	dec b			;6cb5
	jr z,revienta_sin_explosion		;6cb6   ; El tipo 5
	dec b			;6cb8
	jr z,golpe_a_la_pieza_5		;6cb9   ; El tipo 6
	dec b			;6cbb
	jr z,revienta_la_pieza_grande		;6cbc   ; Y el tipo 7
	ret			;6cbe
golpe_a_la_pieza_5:		; Con vida de sobra suena el 6; si no, cobra 0x10 puntos
	ld de,00010h		;6cbf
	dec a			;6cc2
	jp m,L_6CE0		;6cc3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;6cc6   ; El sonido 6: el golpe que aguanta
	jp 0ac00h		;6cc8
golpe_a_la_pieza_1:		; Igual, y al agotarse baja la cuenta de piezas de 0xC15B
	dec a			;6ccb
	jp m,L_6CD4		;6ccc
	ld a,006h		;6ccf
	jp 0ac00h		;6cd1
L_6CD4:
	ld a,(ix+00eh)		;6cd4   ; El byte 14 dice de que grupo es
	ld hl,0c15bh		;6cd7   ; 0xC15B: cuantas piezas de ese grupo quedan
	add a,l			;6cda
	ld l,a			;6cdb
	dec (hl)			;6cdc
	ld de,00030h		;6cdd   ; 0x30 puntos
L_6CE0:
	jp revienta_y_cobra		;6ce0
revienta_la_pieza_grande:		; Al agotarse pone el submodo en 1, suena el 0x0E, cobra 0x10 y monta la explosion
	dec a			;6ce3
	ld a,006h		;6ce4
	jp p,0ac00h		;6ce6
	ld (ix+00ch),001h		;6ce9
	ld a,001h		;6ced   ; 0xC10A a uno
	ld (0c10ah),a		;6cef   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,00eh		;6cf2   ; El sonido 0x0E
	call 0ac00h		;6cf4
	ld de,00010h		;6cf7   ; Diez puntos
	call suma_a_la_puntuacion		;6cfa
	ld e,(ix+003h)		;6cfd
	ld d,(ix+005h)		;6d00
	jp monta_la_explosion_del_fondo		;6d03
revienta_sin_explosion:		; Libera la ranura, cobra 0x30 y suena el 0x0E
	dec a			;6d06   ; La ranura queda libre
	ret p			;6d07
	ld (ix+000h),000h		;6d08
	ld de,00030h		;6d0c
	ld a,00eh		;6d0f
	jp 0ac00h		;6d11   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
revienta_y_cobra:		; Suena el 0x0E, cobra lo que traiga DE, libera la ranura y monta la explosion
	ld a,00eh		;6d14   ; El sonido 0x0E
	call 0ac00h		;6d16
L_6D19:
	call suma_a_la_puntuacion		;6d19   ; Cobra lo que traiga DE
	ld (ix+000h),000h		;6d1c
	ld d,(ix+005h)		;6d20
	ld e,(ix+003h)		;6d23
	jp monta_la_explosion_del_fondo		;6d26
L_6D29:
	dec a			;6d29   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp p,L_6D52		;6d2a
	ld a,00eh		;6d2d
	call 0ac00h		;6d2f
revienta_esta_pieza:		; Avisa al banco 2 y cobra 0x10
	ld a,(ix+000h)		;6d32   ; La ranura a cero ya esta libre
	and a			;6d35
	ret z			;6d36
	call 09b2ah		;6d37
	ld de,00010h		;6d3a
	jr L_6D19		;6d3d
golpe_a_la_pieza_2:		; Segun la vida que le quede, cambia el dibujo -tres estados- y suena el 0x0D
	dec a			;6d3f
	jp m,revienta_las_tres_piezas		;6d40
	ld c,002h		;6d43
	cp 010h		;6d45   ; Por debajo de 0x10, el ultimo dibujo
	jr c,L_6D4F		;6d47
	dec c			;6d49
	cp 020h		;6d4a   ; Y por debajo de 0x20, el de en medio
	jr c,L_6D4F		;6d4c
	dec c			;6d4e
L_6D4F:
	ld (ix+001h),c		;6d4f
L_6D52:
	ld a,00dh		;6d52   ; El sonido 0x0D
	jp 0ac00h		;6d54   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
revienta_las_tres_piezas:		; Cobra 0x50 por esta y revienta ademas las dos ranuras siguientes
	call 09b2ah		;6d57
	ld de,00050h		;6d5a   ; Cincuenta puntos
	call revienta_y_cobra		;6d5d
	ld de,00010h		;6d60   ; Dieciseis bytes: la pieza siguiente
	add ix,de		;6d63   ; Dieciseis bytes: la pieza siguiente
	push ix		;6d65
	call revienta_esta_pieza		;6d67   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop ix		;6d6a
	ld de,00010h		;6d6c
	add ix,de		;6d6f
	jr revienta_esta_pieza		;6d71
golpe_al_nucleo:		; Solo los disparos impares cuentan, y solo por delante: monta la explosion en 0xC300 y le quita vida al nucleo
	ld hl,(0cc00h)		;6d73   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;6d76
	rra			;6d77   ; El bit 0 del tipo: solo la mitad de los disparos valen
	ret nc			;6d78
	ld a,(ix+006h)		;6d79
	and a			;6d7c
	jr nz,solo_suena_el_seis		;6d7d
	ld a,(0c155h)		;6d7f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC155: con el nucleo ya reventado, no
	and a			;6d82
	jr nz,solo_suena_el_seis		;6d83
	inc l			;6d85
	inc l			;6d86
	inc l			;6d87
	ld a,(ix+003h)		;6d88
	add a,01ch		;6d8b   ; 0x1C por delante y ocho de margen
	sub (hl)			;6d8d
	add a,008h		;6d8e
	jr nc,solo_suena_el_seis		;6d90
	ld a,015h		;6d92   ; Tipo 0x15: la explosion
	ld (0c300h),a		;6d94   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(ix+003h)		;6d97   ; 0x18 mas abajo y 0x0C a la derecha
	add a,018h		;6d9a   ; 0x18 mas abajo y 0x0C a la derecha
	ld (0c304h),a		;6d9c   ; 0x18 mas abajo
	ld a,(ix+005h)		;6d9f
	add a,00ch		;6da2
	ld (0c306h),a		;6da4
	xor a			;6da7
	ld (0c302h),a		;6da8
	ld (0c31bh),a		;6dab
	ld hl,(0cc00h)		;6dae
	ld a,(hl)			;6db1
	ld a,(hl)			;6db2
	cp 003h		;6db3   ; El laser no se gasta
	jr z,L_6DB9		;6db5
	ld (hl),000h		;6db7
L_6DB9:
	dec (ix+009h)		;6db9   ; El byte 9 es la vida del nucleo
	jr nz,L_6DC5		;6dbc
	ld a,001h		;6dbe   ; 0xC155 a uno: el nucleo esta muerto
	ld (0c155h),a		;6dc0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr L_6D52		;6dc3
L_6DC5:
	ld a,(ix+009h)		;6dc5   ; Y cada tres golpes, cinco puntos
	and 003h		;6dc8
	cp 003h		;6dca
	jp nz,L_6D52		;6dcc
	ld de,00005h		;6dcf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call suma_a_la_puntuacion		;6dd2
	jp L_6D52		;6dd5
solo_suena_el_seis:		; Al nucleo por detras no se le hace nada
	ld hl,(0cc00h)		;6dd8   ; Solo el laser suena
	ld a,(hl)			;6ddb
	cp 003h		;6ddc
	ret nz			;6dde
	ld a,006h		;6ddf
	jp 0ac00h		;6de1
mira_los_choques_con_el_fondo:		; Los nueve disparos de la nave contra los objetos del fondo de 0xC700; las fases 3 y 5 van por su lado
	ld hl,0c260h		;6de4
	ld b,009h		;6de7   ; Nueve disparos
	ld a,(0c061h)		;6de9
	cp 003h		;6dec   ; La fase 3 tiene su propia cuenta
	jp z,choques_del_fondo_fase_3		;6dee
	cp 005h		;6df1   ; Y la fase 5 tambien
	jp z,choques_del_fondo_fase_5		;6df3
L_6DF6:
	ld (0cc00h),hl		;6df6
	push bc			;6df9
	call mira_un_disparo_contra_el_fondo		;6dfa
	pop bc			;6dfd
	ld hl,(0cc00h)		;6dfe
	ld de,00010h		;6e01   ; Dieciseis bytes: el disparo siguiente
	add hl,de			;6e04
	djnz L_6DF6		;6e05
	ret			;6e07
mira_un_disparo_contra_el_fondo:		; Recorre los dos objetos de fondo y mira si el disparo cae dentro
	ld a,(hl)			;6e08
	and a			;6e09
	ret z			;6e0a
	ld c,a			;6e0b
	exx			;6e0c
	ld de,00008h		;6e0d   ; Ocho bytes por objeto
	exx			;6e10
	inc l			;6e11   ; La posicion del disparo
	inc l			;6e12   ; El tipo del disparo
	inc l			;6e13
	ld e,(hl)			;6e14
	inc l			;6e15
	inc l			;6e16
	ld d,(hl)			;6e17
	ld ix,0c700h		;6e18   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;6e1c
	ld c,008h		;6e1d
	cp 003h		;6e1f   ; El laser se mide aparte
	call z,alto_del_laser_por_ocho		;6e21
	ld b,002h		;6e24   ; Dos objetos
L_6E26:
	ld a,(ix+000h)		;6e26
	and a			;6e29
	jr z,L_6E47		;6e2a
	ld a,e			;6e2c
	sub (ix+002h)		;6e2d
	add a,002h		;6e30
	cp 022h		;6e32   ; 0x22 de ancho
	jr nc,L_6E47		;6e34
	ld a,(ix+003h)		;6e36
	cp 0e8h		;6e39   ; Pasada la Y 0xE8, el objeto se ha ido
	jr nc,L_6E47		;6e3b
	sub d			;6e3d
	cp c			;6e3e
	jp c,le_da_al_objeto_del_fondo		;6e3f
	add a,020h		;6e42   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y 0x20 de alto
	jp c,le_da_al_objeto_del_fondo		;6e44
L_6E47:
	exx			;6e47
	add ix,de		;6e48   ; Ocho bytes: el objeto siguiente
	exx			;6e4a
	djnz L_6E26		;6e4b
	ret			;6e4d
choques_del_fondo_fase_3:		; La fase 3 tiene ocho objetos de fondo y su propia tabla de posiciones
	xor a			;6e4e
	ld (0c1ffh),a		;6e4f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1FF a cero
	ld (0cc00h),hl		;6e52
	push bc			;6e55
	call un_disparo_contra_el_fondo_3		;6e56
	pop bc			;6e59
	ld hl,(0cc00h)		;6e5a
	ld de,00010h		;6e5d   ; Dieciseis bytes: el disparo siguiente
	add hl,de			;6e60
	djnz choques_del_fondo_fase_3		;6e61
	ret			;6e63
un_disparo_contra_el_fondo_3:		; Ocho objetos, cada uno con su desplazamiento sacado de la tabla de 0x7084
	ld a,(hl)			;6e64
	and a			;6e65
	ret z			;6e66
	ld c,a			;6e67
	exx			;6e68
	ld de,00008h		;6e69   ; Ocho bytes por objeto
	exx			;6e6c   ; La posicion del disparo
	inc l			;6e6d   ; El tipo del disparo
	inc l			;6e6e
	inc l			;6e6f
	ld e,(hl)			;6e70
	inc l			;6e71
	inc l			;6e72
	ld d,(hl)			;6e73
	ld ix,0c700h		;6e74   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;6e78
	ld c,008h		;6e79
	cp 003h		;6e7b   ; El laser se mide aparte
	call z,alto_del_laser_por_ocho		;6e7d
	ld b,008h		;6e80   ; Ocho objetos
L_6E82:
	ld a,(ix+001h)		;6e82   ; Solo los que van por el paso 1
	dec a			;6e85
	jr nz,L_6EB5		;6e86
	ld a,(ix+000h)		;6e88
	and a			;6e8b
	jr z,L_6EB5		;6e8c
	ld hl,l7084h		;6e8e   ; La tabla de 0x7084: el centro de cada tipo
	add a,a			;6e91
	add a,l			;6e92
	ld l,a			;6e93
	jr nc,L_6E97		;6e94
	inc h			;6e96
L_6E97:
	ld a,(hl)			;6e97
	add a,(ix+002h)		;6e98
	sub e			;6e9b
	add a,010h		;6e9c   ; 0x10 de ancho
	jr nc,L_6EB5		;6e9e
	inc hl			;6ea0
	ld a,(hl)			;6ea1
	add a,(ix+003h)		;6ea2
	jr c,L_6EB5		;6ea5
	cp 0f0h		;6ea7   ; Pasada la Y 0xF0, se ha ido
	jr nc,L_6EB5		;6ea9
	sub d			;6eab
	cp c			;6eac
	jp c,le_da_al_objeto_de_la_fase_3		;6ead
	add a,010h		;6eb0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y 0x10 de alto
	jp c,le_da_al_objeto_de_la_fase_3		;6eb2   ; 0x10 de alto
L_6EB5:
	exx			;6eb5   ; 0x10 de alto
	add ix,de		;6eb6
	exx			;6eb8
	djnz L_6E82		;6eb9
	ret			;6ebb
choques_del_fondo_fase_5:		; Lo mismo para la fase 5
	ld (0cc00h),hl		;6ebc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push bc			;6ebf
	call un_disparo_contra_el_fondo_5		;6ec0
	pop bc			;6ec3
	ld hl,(0cc00h)		;6ec4
	ld de,00010h		;6ec7   ; Dieciseis bytes: el disparo siguiente
	add hl,de			;6eca
	djnz choques_del_fondo_fase_5		;6ecb
	ret			;6ecd
un_disparo_contra_el_fondo_5:		; Ocho objetos, y solo los tipos por debajo de 5 que vayan por el paso 2
	ld a,(hl)			;6ece
	and a			;6ecf
	ret z			;6ed0
	ld c,a			;6ed1
	exx			;6ed2
	ld de,00008h		;6ed3   ; Ocho bytes por objeto
	exx			;6ed6
	inc l			;6ed7
	inc l			;6ed8
	inc l			;6ed9
	ld e,(hl)			;6eda   ; La posicion del disparo
	inc l			;6edb
	inc l			;6edc
	ld d,(hl)			;6edd
	ld ix,0c700h		;6ede   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;6ee2
	ld c,008h		;6ee3
	cp 003h		;6ee5   ; El laser se mide aparte
	call z,alto_del_laser_por_ocho		;6ee7
	ld b,008h		;6eea
L_6EEC:
	ld a,(ix+000h)		;6eec
	and a			;6eef
	jr z,L_6F1E		;6ef0
	cp 005h		;6ef2   ; Del tipo 5 en adelante se acaba la cuenta
	jr nc,un_disparo_contra_los_muros		;6ef4
	ld a,(ix+001h)		;6ef6
	cp 002h		;6ef9   ; Solo los del paso 2
	jr nz,L_6F1E		;6efb
	ld a,010h		;6efd
	add a,(ix+002h)		;6eff
	sub e			;6f02
	add a,010h		;6f03   ; 0x10 de ancho
	jr nc,L_6F1E		;6f05
	ld a,0f8h		;6f07
	bit 0,(ix+000h)		;6f09   ; El bit 0 del tipo dice si mira arriba o abajo
	jr nz,L_6F11		;6f0d
	ld a,020h		;6f0f
L_6F11:
	add a,(ix+003h)		;6f11
	sub d			;6f14
	cp c			;6f15
	jp c,le_da_al_muro_de_la_fase_5		;6f16   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	add a,010h		;6f19   ; Y 0x10 de alto
	jp c,le_da_al_muro_de_la_fase_5		;6f1b   ; Y 0x10 de alto
L_6F1E:
	exx			;6f1e   ; Ocho bytes: el objeto siguiente
	add ix,de		;6f1f
	exx			;6f21
	djnz L_6EEC		;6f22
	ret			;6f24
un_disparo_contra_los_muros:		; Los tipos por debajo de 9 de la fase 5 se miden con tres cajas distintas segun el tipo
	ld hl,(0cc00h)		;6f25   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;6f28
	jr c,L_6F1E		;6f29
	ld a,(ix+000h)		;6f2b
	cp 009h		;6f2e   ; Del tipo 9 en adelante, nada
	jr nc,L_6F1E		;6f30
	cp 007h		;6f32   ; Los tipos 7 y 8 llevan otra caja
	jr nc,caja_de_los_tipos_7_y_8		;6f34
	cp 006h		;6f36   ; Y el 6, otra
	jr z,caja_del_tipo_6		;6f38
	ld a,e			;6f3a
	sub (ix+002h)		;6f3b
	add a,008h		;6f3e
	cp 010h		;6f40   ; 0x10 de ancho
	jr nc,L_6F1E		;6f42
	ld a,(ix+003h)		;6f44
	cp 0c8h		;6f47   ; Pasada la Y 0xC8, se ha ido
	jr nc,L_6F1E		;6f49
	sub d			;6f4b
	cp c			;6f4c
	jp c,le_da_al_muro		;6f4d
	add a,020h		;6f50   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0x20 de alto
	jp c,le_da_al_muro		;6f52
	jr L_6F1E		;6f55
caja_del_tipo_6:		; Ocho de ancho, corrida 0x12
	ld a,e			;6f57   ; Ocho de ancho
	sub (ix+002h)		;6f58
	sub 012h		;6f5b
	cp 008h		;6f5d
	jr nc,L_6F1E		;6f5f
	ld a,(ix+003h)		;6f61   ; Pasada la Y 0xC8, se ha ido
	cp 0c8h		;6f64
	jr nc,L_6F1E		;6f66
	sub d			;6f68
	cp c			;6f69
	jp c,le_da_al_muro		;6f6a
	add a,020h		;6f6d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp c,le_da_al_muro		;6f6f
	jr L_6F1E		;6f72
caja_de_los_tipos_7_y_8:		; 0x10 de ancho y con el tope de Y en 0xE8
	ld a,e			;6f74   ; 0x10 de ancho
	sub (ix+002h)		;6f75
	add a,008h		;6f78
	cp 010h		;6f7a
	jr nc,L_6F1E		;6f7c
	ld a,(ix+003h)		;6f7e   ; Pasada la Y 0xE8, se ha ido
	cp 0e8h		;6f81
	jr nc,L_6F1E		;6f83
	sub d			;6f85
	cp c			;6f86
	jp c,le_da_al_muro		;6f87
	add a,020h		;6f8a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp c,le_da_al_muro		;6f8c
	jr L_6F1E		;6f8f
alto_del_laser_por_ocho:		; El largo del laser, sacado de su ficha y multiplicado por ocho
	ld a,007h		;6f91   ; Siete bytes mas alla: el largo
	add a,l			;6f93   ; Siete bytes mas alla: el largo del laser
	ld l,a			;6f94   ; Por ocho
	ld a,(hl)			;6f95
	add a,a			;6f96
	add a,a			;6f97
	add a,a			;6f98
	ld c,a			;6f99
	ret			;6f9a
le_da_al_muro:		; Le quita tres de vida si es laser y cinco si no; al agotarse cobra 0x10 y monta la explosion
	ld hl,(0cc00h)		;6f9b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,003h		;6f9e
	ld a,(hl)			;6fa0
	cp 003h		;6fa1   ; El laser quita tres y no se gasta
	jr z,L_6FA9		;6fa3
	ld c,005h		;6fa5   ; Los demas quitan cinco y desaparecen
	ld (hl),000h		;6fa7
L_6FA9:
	ld a,(ix+005h)		;6fa9   ; El byte 5 es la vida del muro
	sub c			;6fac
	ld (ix+005h),a		;6fad
	dec a			;6fb0
	jp m,L_6FB9		;6fb1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;6fb4   ; El sonido 6: aun aguanta
	jp 0ac00h		;6fb6
L_6FB9:
	ld de,00010h		;6fb9   ; Diez puntos
	call suma_a_la_puntuacion		;6fbc
	ld a,00eh		;6fbf   ; El sonido 0x0E
	call 0ac00h		;6fc1
	ld a,(ix+000h)		;6fc4
	add a,004h		;6fc7   ; El tipo sube cuatro: el muro roto
	ld (ix+000h),a		;6fc9
	cp 00bh		;6fcc
	ld a,(ix+002h)		;6fce
	jr nz,L_6FD5		;6fd1
	sub 018h		;6fd3   ; El tipo 0x0B se corre 0x18
L_6FD5:
	ld e,a			;6fd5
	ld d,(ix+003h)		;6fd6
	jp monta_la_explosion_del_fondo		;6fd9
le_da_al_muro_de_la_fase_5:		; La misma cuenta con el dibujo 0x0F
	ld hl,(0cc00h)		;6fdc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El laser quita tres y no se gasta
	ld c,003h		;6fdf
	ld a,(hl)			;6fe1
	cp 003h		;6fe2
	jr z,L_6FEA		;6fe4
	ld c,005h		;6fe6
	ld (hl),000h		;6fe8
L_6FEA:
	ld a,(ix+005h)		;6fea   ; El byte 5 es la vida
	sub c			;6fed
	ld (ix+005h),a		;6fee
	dec a			;6ff1
	ld a,00fh		;6ff2
	jp m,borra_y_cobra		;6ff4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;6ff7
	jp 0ac00h		;6ff9
le_da_al_objeto_del_fondo:		; Le pone el dibujo por dos menos uno, le quita vida y, al agotarse, suena el 0x0E y lo borra
	ld a,(ix+000h)		;6ffc
	add a,a			;6fff   ; El tipo por dos menos uno: el dibujo tocado
	dec a			;7000
	ld (ix+006h),a		;7001
	ld hl,(0cc00h)		;7004   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,003h		;7007
	ld a,(hl)			;7009
	cp 003h		;700a   ; El laser quita tres y no se gasta
	jr z,L_7012		;700c
	ld c,005h		;700e
	ld (hl),000h		;7010
L_7012:
	ld a,(ix+005h)		;7012   ; El byte 5 es la vida
	sub c			;7015
	ld (ix+005h),a		;7016
	dec a			;7019
	jp m,L_7022		;701a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;701d   ; El sonido 6: aun aguanta
	jp 0ac00h		;701f
L_7022:
	ld a,00eh		;7022
borra_y_cobra:		; Suena, borra el objeto de la pantalla, cobra 0x10 y monta la explosion
	call 0ac00h		;7024
	call borra_los_del_fondo		;7027
	ld de,00010h		;702a   ; Diez puntos
	call suma_a_la_puntuacion		;702d
	ld e,(ix+002h)		;7030
	ld d,(ix+003h)		;7033
	ld (ix+000h),000h		;7036
	jr $+96		;703a
le_da_al_objeto_de_la_fase_3:		; Igual, pero enciende 0xC1FF, lo deja en el paso 2 y corre la explosion con la tabla de 0x708C
	ld a,001h		;703c   ; 0xC1FF a uno
	ld (0c1ffh),a		;703e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1FF a uno
	ld hl,(0cc00h)		;7041
	ld c,003h		;7044
	ld a,(hl)			;7046
	cp 003h		;7047
	jr z,L_704F		;7049
	ld c,005h		;704b
	ld (hl),000h		;704d
L_704F:
	ld a,(ix+005h)		;704f   ; El byte 5 es la vida
	sub c			;7052
	ld (ix+005h),a		;7053
	dec a			;7056
	jp m,L_705F		;7057   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;705a   ; El sonido 6
	jp 0ac00h		;705c
L_705F:
	call borra_los_del_fondo		;705f
	ld de,00010h		;7062   ; Diez puntos
	call suma_a_la_puntuacion		;7065
	ld a,00fh		;7068   ; El sonido 0x0F
	call 0ac00h		;706a
	ld e,(ix+002h)		;706d
	ld d,(ix+003h)		;7070
	ld (ix+001h),002h		;7073   ; El objeto pasa al paso 2
	ld a,(ix+000h)		;7077
	add a,a			;707a
	ld hl,0708ch		;707b   ; La tabla de 0x708C: donde cae la explosion de cada tipo
	call suma_a_a_hl		;707e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La tabla de 0x708C: donde cae la explosion
	ld a,(hl)			;7081   ; Y la Y
	add a,e			;7082
	ld e,a			;7083
L_7084:
	inc hl			;7084
	ld a,(hl)			;7085
	add a,d			;7086
	ld d,a			;7087
	jr $+18		;7088

; ----------------------------------------------------------------------
; DATOS tabla_7B38: Los dos ultimos bytes de la tabla de ocho que 0x6E8E
;   declara con la base 0x7084: los seis primeros caen encima del codigo, o
;   sea que solo se usan los indices altos.
;   0x708a..0x708c  (2 bytes)
DATA_tabla_7B38:
	defb 018h,018h	; 708a

; ----------------------------------------------------------------------
; DATOS tabla_7B40: Catorce bytes que lee 0x707B.
;   0x708c..0x709a  (14 bytes)
DATA_tabla_7B40:
	defb 018h,028h	; 708c
	defb 008h,038h	; 708e
	defb 008h,038h	; 7090
	defb 008h,020h	; 7092
	defb 008h,010h	; 7094
	defb 010h,028h	; 7096
	defb 0f0h,028h	; 7098

; ======================================================================
; CODIGO 0x709a..0x718d  (243 bytes)
; ======================================================================


monta_la_explosion_del_fondo:		; Busca hueco en las cuatro ranuras de 0xC800 y monta ahi la explosion, con su espejo de 0xCA80 a cero
	ld hl,0c800h		;709a   ; DISCO: al gancho en vez de `ld hl,0e800h`
	ld b,004h		;709d   ; Cuatro ranuras
L_709F:
	ld a,(hl)			;709f
	and a			;70a0
	jr z,L_70AC		;70a1
	ld a,008h		;70a3   ; Ocho bytes por ranura
	add a,l			;70a5
	ld l,a			;70a6
	djnz L_709F		;70a7
	and 00fh		;70a9
	ret			;70ab
L_70AC:
	ld (0cc1ch),hl		;70ac   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),020h		;70af   ; Tipo 0x20 y contador 4
	inc l			;70b1   ; Tipo 0x20 y contador 4: la explosion
	ld (hl),004h		;70b2
	inc l			;70b4
	ld (hl),e			;70b5   ; Donde cae
	inc l			;70b6
	ld (hl),d			;70b7
	inc l			;70b8
	inc l			;70b9
	inc l			;70ba
	ld (hl),002h		;70bb
	ld a,(0c061h)		;70bd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 006h		;70c0   ; La fase 6 no lleva espejo
	ret z			;70c2
	ld a,b			;70c3   ; Cuatro menos la ranura, por dieciseis: su hueco en 0xCA80
	sub 004h		;70c4   ; 0xCC1E se queda con el hueco del espejo
	neg		;70c6   ; Por dieciseis: su hueco en el espejo
	add a,a			;70c8
	add a,a			;70c9
	add a,a			;70ca
	add a,a			;70cb
	ld hl,0ca80h		;70cc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,l			;70cf
	ld l,a			;70d0
	ld (0cc1eh),hl		;70d1
	ld b,010h		;70d4   ; Dieciseis bytes a cero
L_70D6:
	ld (hl),000h		;70d6
	inc l			;70d8
	djnz L_70D6		;70d9
	xor a			;70db
	ret			;70dc
mira_los_choques_de_la_fase_5:		; Solo en la fase 5: los nueve disparos contra las cuatro piezas de 0xC880
	ld a,(0c061h)		;70dd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Solo la fase 5
	cp 005h		;70e0
	ret nz			;70e2
	ld hl,0c260h		;70e3
	ld b,009h		;70e6   ; Nueve disparos
L_70E8:
	ld (0cc00h),hl		;70e8
	push bc			;70eb
	call un_disparo_contra_las_piezas		;70ec
	pop bc			;70ef
	ld hl,(0cc00h)		;70f0
	ld de,00010h		;70f3   ; Dieciseis bytes: el disparo siguiente
	add hl,de			;70f6   ; Dieciseis bytes: el disparo siguiente
	djnz L_70E8		;70f7
	ret			;70f9
un_disparo_contra_las_piezas:		; Cuatro piezas de ocho bytes, con caja de 0x22 por 0x20
	ld a,(hl)			;70fa
	and a			;70fb
	ret z			;70fc
	ld c,a			;70fd
	exx			;70fe
	ld de,00008h		;70ff   ; Ocho bytes por pieza
	exx			;7102
	inc l			;7103   ; La posicion del disparo
	inc l			;7104   ; El tipo del disparo
	inc l			;7105
	ld e,(hl)			;7106
	inc l			;7107
	inc l			;7108
	ld d,(hl)			;7109
	ld ix,0c880h		;710a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;710e
	ld c,008h		;710f
	cp 003h		;7111   ; El laser se mide aparte
	call z,alto_del_laser_por_ocho		;7113
	ld b,004h		;7116   ; Cuatro piezas
L_7118:
	ld a,(ix+000h)		;7118
	and a			;711b
	jr z,L_713B		;711c
	ld a,(ix+006h)		;711e   ; El byte 6 a cero: esta pieza no cuenta
	and a			;7121
	jr z,L_713B		;7122
	ld a,e			;7124
	sub (ix+002h)		;7125
	add a,002h		;7128
	cp 022h		;712a   ; 0x22 de ancho
	jr nc,L_713B		;712c
	ld a,(ix+003h)		;712e
	sub d			;7131
	cp c			;7132
	jp c,le_da_a_la_pieza_de_la_fase_5		;7133
	add a,020h		;7136   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y 0x20 de alto
	jp c,le_da_a_la_pieza_de_la_fase_5		;7138
L_713B:
	exx			;713b
	add ix,de		;713c
	exx			;713e
	djnz L_7118		;713f
	ret			;7141
le_da_a_la_pieza_de_la_fase_5:		; Le pone el dibujo tocado, le quita vida y, al agotarse, cobra 0x10 y monta la explosion
	ld a,(ix+000h)		;7142
	add a,a			;7145   ; El tipo por dos menos uno
	dec a			;7146
	ld (ix+006h),a		;7147
	ld hl,(0cc00h)		;714a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,003h		;714d
	ld a,(hl)			;714f
	cp 003h		;7150   ; El laser quita tres
	jr z,L_7158		;7152
	ld c,005h		;7154
	ld (hl),000h		;7156
L_7158:
	ld a,(ix+005h)		;7158   ; El byte 5 es la vida
	sub c			;715b
	ld (ix+005h),a		;715c
	dec a			;715f
	jp m,L_7168		;7160   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,006h		;7163   ; El sonido 6
	jp 0ac00h		;7165
L_7168:
	ld de,00010h		;7168   ; Diez puntos
	call suma_a_la_puntuacion		;716b
	ld a,00fh		;716e   ; El sonido 0x0F
	call 0ac00h		;7170
	ld e,(ix+002h)		;7173
	ld d,(ix+003h)		;7176
	ld (ix+000h),000h		;7179
	jp monta_la_explosion_del_fondo		;717d
despacha_el_paso_del_jefe:		; 0xC151 dice si hay jefe y 0xC152 en que paso va: siete salidas
	ld hl,0c151h		;7180   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con 0xC151 a cero no hay jefe
	ld a,(hl)			;7183
	dec a			;7184
	ret m			;7185
	jr z,$+21		;7186
	inc hl			;7188
	ld a,(hl)			;7189
	call despachador		;718a

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_7C3E: Siete palabras pegadas detras del `call
;   0x400D` de 0x718A.
;   0x718d..0x719b  (14 bytes)
DATA_tabla_del_despachador_7C3E:
	defb 0d9h,071h,000h,098h,000h,098h,000h,098h,000h,098h,000h,098h,006h,098h	; 718d  .q............

; ======================================================================
; CODIGO 0x719b..0x71b1  (22 bytes)
; ======================================================================


arranca_el_jefe:		; Sube el paso, pone 0xC190 a cero y deja 0x1E cuadros en 0xC153
	inc (hl)			;719b   ; DISCO: cambia en datos tabla_del_despachador_7C3E; en el cartucho, `inc (hl) / xor a / ld (0e190h),a`
	xor a			;719c
	ld (0c190h),a		;719d
	ld a,01eh		;71a0   ; 0x1E cuadros
	ld (0c153h),a		;71a2
	ret			;71a5
despacha_el_paso_del_jefe_2:		; Otra tabla de siete, indexada por el mismo 0xC152
	ld hl,0c151h		;71a6   ; Con 0xC151 a cero no hay jefe
	ld a,(hl)			;71a9
	and a			;71aa
	ret z			;71ab
	inc hl			;71ac
	ld a,(hl)			;71ad
	call despachador		;71ae

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_71b1: tabla de saltos de la despachadora 0x400D tras
;   el call de 0x71AE: 7 punteros, cuatro al codigo de fase de 0x9800: 0x73C0,
;   0x9AFE, 0x9B0F, 0x71BF, 0x9A30, 0x994E, 0x9AF8
;   0x71b1..0x71bf  (14 bytes)
DATA_tabla_de_saltos_71b1:
	defb 0c0h,073h,0feh,09ah,00fh,09bh,0bfh,071h,030h,09ah,04eh,099h,0f8h,09ah	; 71b1  .s.....q0.N...

; ======================================================================
; CODIGO 0x71bf..0x71cb  (12 bytes)
; ======================================================================


no_hace_nada:		; Un `ret` suelto: el hueco de las tablas que no tienen nada que hacer en ese paso
	ret			;71bf
despacha_el_dibujo_del_jefe:		; La tercera tabla de siete: quien guarda lo que hay debajo del jefe
	ld hl,0c151h		;71c0   ; Con 0xC151 a cero no hay jefe
	ld a,(hl)			;71c3
	and a			;71c4
	ret z			;71c5
	inc hl			;71c6
	ld a,(hl)			;71c7
	call despachador		;71c8

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_71cb: tabla de saltos de la despachadora 0x400D tras
;   el call de 0x71C8: 7 punteros, dos al codigo de fase de 0x9800: 0x7418,
;   0x5F6F, 0x9B0C, 0x71BF, 0x99F2, 0x5F6F, 0x5F64
;   0x71cb..0x71d9  (14 bytes)
DATA_tabla_de_saltos_71cb:
	defb 018h,074h,06fh,05fh,00ch,09bh,0bfh,071h,0f2h,099h,06fh,05fh,064h,05fh	; 71cb  .to_...q..o_d_

; ======================================================================
; CODIGO 0x71d9..0x71df  (6 bytes)
; ======================================================================


despacha_el_paso_del_nucleo:		; Cinco pasos, contados en 0xC190
	ld a,(0c190h)		;71d9   ; DISCO: cambia en despacha_el_paso_del_nucleo; en el cartucho, `ld a,(0e190h) / call 04067h / ld hl,0e153h`
	call despachador		;71dc

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_71df: Tabla de saltos de la despachadora 0x400D tras
;   el call de 0x71DC: 5 punteros a rutinas (0x71E9, 0x722B, 0x7248, 0x7285,
;   0x72AF)
;   0x71df..0x71e9  (10 bytes)
DATA_tabla_de_saltos_71df:
	defb 0e9h,071h,02bh,072h,048h,072h,085h,072h,0afh,072h	; 71df  .q+rHr.r.r

; ======================================================================
; CODIGO 0x71e9..0x7353  (362 bytes)
; ======================================================================


espera_a_que_no_quede_nadie:		; Hasta que no se vacien las veintidos ranuras, el jefe no entra; entonces carga sus graficos y monta la primera pieza
	ld hl,0c153h		;71e9
	dec (hl)			;71ec
	ret nz			;71ed
	ld hl,0c300h		;71ee   ; Las doce ranuras de 0xC300...
	ld de,00020h		;71f1
	ld b,00ch		;71f4
L_71F6:
	ld a,(hl)			;71f6
	and a			;71f7
	jr nz,espera_un_cuadro_mas		;71f8
	add hl,de			;71fa
	djnz L_71F6		;71fb
	ld hl,0c500h		;71fd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...y las diez de 0xC500
	ld b,00ah		;7200
L_7202:
	ld a,(hl)			;7202
	and a			;7203
	jr nz,espera_un_cuadro_mas		;7204
	add hl,de			;7206
	djnz L_7202		;7207
	call L_4A50		;7209   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los graficos de la explosion
	xor a			;720c
	ld (0c155h),a		;720d   ; 0xC155 a cero: el nucleo aun vive
	ld de,0c780h		;7210   ; Los trece bytes de 0x7429 a 0xC780: la primera pieza
	ld hl,07429h		;7213
	ld bc,0000dh		;7216
	ldir		;7219
	ld a,03ch		;721b   ; 0x3C cuadros
	ld (0c153h),a		;721d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
paso_siguiente_del_nucleo:		; 0xC190 + 1
	ld hl,0c190h		;7220
	inc (hl)			;7223
	ret			;7224
espera_un_cuadro_mas:		; Aun queda algo vivo: se vuelve a mirar al cuadro siguiente
	ld a,001h		;7225
	ld (0c153h),a		;7227
	ret			;722a
entra_el_nucleo:		; Cada ocho cuadros lo corre ocho puntos a la izquierda hasta la columna 0x98, y ahi se queda 0x2D0 cuadros
	ld a,(0c003h)		;722b   ; Uno de cada ocho cuadros
	and 007h		;722e
	ret nz			;7230
	ld hl,0c785h		;7231
	ld a,(hl)			;7234
	sub 008h		;7235   ; Ocho puntos a la izquierda
	ld (hl),a			;7237
	cp 098h		;7238   ; Hasta la columna 0x98
	ret nz			;723a
	ld hl,002d0h		;723b   ; 0x2D0 cuadros parado
	ld (0c153h),hl		;723e   ; DISCO: 53 bytes distintos del cartucho, con bytes de mas o de menos (tras entra_el_nucleo)
	ld a,001h		;7241
	ld (0c786h),a		;7243
	jr paso_siguiente_del_nucleo		;7246
el_nucleo_espera:		; Mientras viva, dispara y cambia de cara segun los cuadros que le queden: a los 0x258 una, a los 0x78 otra
	ld a,(0c155h)		;7248   ; 0xC155 puesto: el nucleo ya esta muerto
	and a			;724b
	jr nz,el_nucleo_se_va		;724c
	call mueve_al_jefe		;724e
	call el_nucleo_dispara		;7251
	ld hl,(0c153h)		;7254
	dec hl			;7257
	ld (0c153h),hl		;7258
	ld de,00258h		;725b   ; A falta de 0x258 cuadros, la primera cara
	call 0d360h		;725e
	jr nz,L_7268		;7261
	xor a			;7263
	ld (0c786h),a		;7264
	ret			;7267
L_7268:
	ld de,00078h		;7268
	call 0d360h		;726b   ; DCOMPR
	jr nz,L_7276		;726e
	ld a,001h		;7270
	ld (0c786h),a		;7272
	ret			;7275
L_7276:
	ld a,l			;7276   ; Con la cuenta agotada, el nucleo se va
	or h			;7277
	ret nz			;7278
el_nucleo_se_va:		; Cara 2, 0x28 cuadros y al paso siguiente
	ld a,002h		;7279
	ld (0c786h),a		;727b   ; DISCO: cambia en el_nucleo_se_va; en el cartucho, `ld (0e786h),a / ld a,028h / ld (0e153h),a`
	ld a,028h		;727e   ; 0x28 cuadros
	ld (0c153h),a		;7280
	jr paso_siguiente_del_nucleo		;7283
revienta_el_nucleo:		; Lo borra, monta la explosion, suena el 0x3B y, si estaba vivo, cobra 0x100
	ld hl,0c153h		;7285
	dec (hl)			;7288   ; 0xC153: los cuadros que faltan
	ret nz			;7289
	xor a			;728a
	ld (0c780h),a		;728b   ; 0xC780 a cero: la pieza se va
	ld de,01808h		;728e
	call casilla_del_jefe		;7291
	ex de,hl			;7294
	call monta_la_explosion_del_fondo		;7295
	ld a,03bh		;7298   ; El sonido 0x3B
	call 0ac00h		;729a
	ld de,00100h		;729d   ; Cien puntos, y solo si el nucleo seguia vivo
	ld a,(0c155h)		;72a0
	and a			;72a3
	call nz,suma_a_la_puntuacion		;72a4
	ld a,078h		;72a7   ; 0x78 cuadros
	ld (0c153h),a		;72a9   ; 0x78 cuadros
	jp paso_siguiente_del_nucleo		;72ac
acaba_el_jefe:		; Al agotarse la cuenta, 0xC150 a uno: la fase puede seguir
	ld hl,0c153h		;72af
	dec (hl)			;72b2
	ret nz			;72b3
marca_que_el_jefe_murio:		; 0xC150 a uno
	ld a,001h		;72b4
	ld (0c150h),a		;72b6
	ret			;72b9
el_nucleo_dispara:		; De la segunda vuelta en adelante: cada seis disparos del jugador suelta uno apuntado, con velocidad 0x60
	ld a,(0c06ah)		;72ba   ; Solo de la segunda vuelta en adelante
	and a			;72bd
	ret z			;72be
	ld hl,0c78ch		;72bf   ; 0xC78C: los que le quedan por soltar
	ld a,(hl)			;72c2
	and a			;72c3
	jr nz,L_72CF		;72c4
	ld a,(0c008h)		;72c6   ; El bit 4 de lo recien pulsado: el disparo del jugador
	and 010h		;72c9
	ret z			;72cb
	ld (hl),006h		;72cc   ; Seis de una tacada
	ret			;72ce
L_72CF:
	dec (hl)			;72cf
	ld a,(0c783h)		;72d0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sale 0x1C por debajo del nucleo y ocho a su derecha
	add a,01ch		;72d3
	ld e,a			;72d5
	ld a,(0c785h)		;72d6
	add a,008h		;72d9
	ld d,a			;72db
	ld a,060h		;72dc   ; Velocidad 0x60
	ld (0c110h),a		;72de
	push de			;72e1
	call apunta_a_la_nave		;72e2
	pop de			;72e5
	ld hl,0c580h		;72e6   ; Las seis ranuras de 0xC580
	ld b,006h		;72e9
L_72EB:
	ld a,(hl)			;72eb
	and a			;72ec
	jp z,monta_el_disparo		;72ed
	ld a,020h		;72f0   ; Treinta y dos bytes: la siguiente
	call suma_a_a_hl		;72f2   ; Treinta y dos bytes: la ranura siguiente
	djnz L_72EB		;72f5
	ret			;72f7
suelta_cuatro_disparos:		; Monta las cuatro ranuras de 0xC500 con los cuatro disparos, cada uno con su desplazamiento de la tabla de 0x7353
	ld a,(0c783h)		;72f8
	ld e,a			;72fb
	ld a,(0c785h)		;72fc
	ld d,a			;72ff
	exx			;7300
	ld hl,07353h		;7301   ; La tabla de 0x7353: donde sale cada uno
	exx			;7304
	ld hl,0c500h		;7305
	ld b,004h		;7308   ; Cuatro disparos
monta_uno_de_los_cuatro:		; Rellena la ranura y le pone la velocidad, que sale de la dificultad: cuanto mayor, mas rapido
	push de			;730a
	ld (hl),001h		;730b   ; La ranura queda ocupada
	inc l			;730d   ; Cuatro bytes mas alla
	inc l			;730e
	inc l			;730f
	inc l			;7310
	exx			;7311
	ld a,(hl)			;7312
	inc hl			;7313
	exx			;7314
	add a,e			;7315   ; La X de partida...
	ld (hl),a			;7316   ; La X, y el byte de al lado a cero
	inc l			;7317
	ld (hl),000h		;7318
	inc l			;731a
	exx			;731b
	ld a,(hl)			;731c
	inc hl			;731d
	exx			;731e
	add a,d			;731f   ; ...y la Y
	ld (hl),a			;7320
	inc l			;7321
	xor a			;7322   ; Los contadores, a cero
	ld (hl),a			;7323
	inc l			;7324
	ld (hl),a			;7325
	inc l			;7326
	push hl			;7327
	ld a,(0c111h)		;7328   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La dificultad, en negativo
	inc a			;732b
	neg		;732c
	ld l,a			;732e
	ld h,0ffh		;732f
	add hl,hl			;7331   ; Por 0x20
	add hl,hl			;7332
	add hl,hl			;7333
	add hl,hl			;7334
	add hl,hl			;7335
	ld de,0fa00h		;7336   ; Sumada a 0xFA00: la velocidad
	add hl,de			;7339
	ex de,hl			;733a
	pop hl			;733b
	ld (hl),e			;733c
	inc l			;733d
	ld (hl),d			;733e
	inc l			;733f
	ld a,b			;7340   ; El bit 0 del contador: uno de dos dibujos
	and 001h		;7341
	add a,002h		;7343
	ld (hl),a			;7345
	ld de,00010h		;7346   ; Dieciseis bytes mas alla, la marca
	add hl,de			;7349
	ld (hl),001h		;734a   ; Y la marca de vivo
	ld e,005h		;734c   ; Cinco bytes mas: la ranura siguiente
	add hl,de			;734e
	pop de			;734f
	djnz monta_uno_de_los_cuatro		;7350
	ret			;7352

; ----------------------------------------------------------------------
; DATOS tabla_7E03: Ocho bytes que lee 0x7DB1 del cartucho.
;   0x7353..0x735b  (8 bytes)
DATA_tabla_7E03:
	defb 000h,010h	; 7353
	defb 010h,0f0h	; 7355
	defb 028h,0f0h	; 7357
	defb 038h,010h	; 7359

; ======================================================================
; CODIGO 0x735b..0x7429  (206 bytes)
; ======================================================================


mueve_al_jefe:		; Elige un dibujo con el registro R, decide hacia que lado va segun donde este la nave, y va dando pasos
	ld hl,0c781h		;735b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC781: si ya esta en marcha
	ld a,(hl)			;735e
	and a			;735f
	jr nz,da_un_paso_el_jefe		;7360
	inc (hl)			;7362
	ld a,r		;7363   ; El registro R: uno de cuatro dibujos
	and 003h		;7365
	ld (0c78bh),a		;7367   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c783h)		;736a   ; 0x18 a la derecha del jefe
	add a,018h		;736d
	ld c,a			;736f
	ld a,(0c204h)		;7370   ; La fila de la nave: hacia ese lado va
	cp c			;7373
	ld a,000h		;7374
	jr c,L_7379		;7376
	inc a			;7378
L_7379:
	ld (0c787h),a		;7379   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp suelta_cuatro_disparos		;737c
da_un_paso_el_jefe:		; Cada tantos cuadros -menos cuantos mas difícil- se corre ocho puntos, y a los once pasos se para
	ld hl,0c78ah		;737f   ; 0xC78A: los cuadros que faltan para el paso siguiente
	dec (hl)			;7382
	ret nz			;7383
	ld a,(0c111h)		;7384   ; La dificultad: cinco, cuatro o tres cuadros por paso
	ld c,005h		;7387   ; La dificultad manda los cuadros por paso
	cp 004h		;7389
	jr c,L_7393		;738b
	dec c			;738d
	cp 00ah		;738e
	jr c,L_7393		;7390
	dec c			;7392
L_7393:
	ld (hl),c			;7393   ; Y se apunta para el paso siguiente
	inc l			;7394
	inc (hl)			;7395
	ld a,(hl)			;7396
	cp 00bh		;7397   ; Once pasos y se para
	jr nz,L_73A0		;7399
	xor a			;739b
	ld (0c781h),a		;739c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;739f
L_73A0:
	ld a,(0c787h)		;73a0   ; 0xC787 dice hacia que lado
	ld b,a			;73a3
	ld c,0f8h		;73a4   ; Ocho a la izquierda o a la derecha
	and a			;73a6   ; Ocho a un lado o al otro
	jr z,L_73AB		;73a7
	ld c,008h		;73a9
L_73AB:
	ld hl,0c783h		;73ab   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;73ae
	add a,c			;73af
	ld (hl),a			;73b0
	ld c,001h		;73b1
	cp 010h		;73b3   ; Por debajo de la X 0x10 se da la vuelta
	jr c,L_73BB		;73b5
	dec c			;73b7
	cp 078h		;73b8   ; Y por encima de la 0x78, tambien
	ret c			;73ba   ; Se apunta hacia que lado va
L_73BB:
	ld a,c			;73bb   ; Y se guarda el lado
	ld (0c787h),a		;73bc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;73bf
dibuja_al_jefe:		; Pinta las tres partes: el cuerpo de 0x0B por 8 caracteres, el ojo y la boca, cada una con su tabla
	ld a,(0c780h)		;73c0
	dec a			;73c3
	ret nz			;73c4
	ld de,00000h		;73c5
	call casilla_del_jefe		;73c8
	jr c,L_73D6		;73cb
	ld bc,00b08h		;73cd   ; 0x0B de ancho por 8 de alto: el cuerpo
	ld de,07436h		;73d0
	call copia_un_rectangulo		;73d3
L_73D6:
	ld de,00818h		;73d6
	call casilla_del_jefe		;73d9
	jr c,L_73F3		;73dc
	ld de,0748eh		;73de
	ld a,(0c789h)		;73e1   ; 0xC789 elige uno de los dibujos del ojo
	rra			;73e4
	and 00eh		;73e5
	ld c,a			;73e7
	add a,a			;73e8
	add a,c			;73e9   ; Por tres: tres caracteres por dibujo
	call suma_a_a_de		;73ea
	ld bc,00302h		;73ed   ; Tres de ancho por dos de alto
	call copia_un_rectangulo		;73f0
L_73F3:
	ld de,02018h		;73f3   ; Y la boca, 0x20 a la derecha
	call casilla_del_jefe		;73f6
	ret c			;73f9
	ld de,074b2h		;73fa
	ld a,(0c786h)		;73fd   ; 0xC786: la cara que toca
	add a,a			;7400
	ld c,a			;7401
	add a,a			;7402
	add a,c			;7403
	call suma_a_a_de		;7404
	ld bc,00302h		;7407
	jp copia_un_rectangulo		;740a
casilla_del_jefe:		; La posicion del jefe mas el desplazamiento que traiga DE
	ld a,(0c783h)		;740d   ; La fila del jefe -0xC783- y su columna -0xC785-, mas lo que traiga DE
	add a,e			;7410
	ld l,a			;7411
	ld a,(0c785h)		;7412
	add a,d			;7415
	ld h,a			;7416
	ret			;7417
borra_al_jefe:		; Borra el rectangulo de 0x0B por 8 del cuerpo
	ld a,(0c780h)		;7418   ; Solo con 0xC780 en uno
	dec a			;741b
	ret nz			;741c
	ld de,00000h		;741d
	call casilla_del_jefe		;7420
	ld bc,00b08h		;7423   ; Cuatro de ancho por tres de alto
	jp borra_un_rectangulo		;7426

; ----------------------------------------------------------------------
; DATOS primera_pieza_del_jefe: Los trece bytes que 0x7CC7 del cartucho copia
;   a 0xE780 cuando el jefe entra: la ficha de arranque de su primera pieza.
;   0x7429..0x7436  (13 bytes)
DATA_primera_pieza_del_jefe:
	defb 001h,000h,000h,040h,000h,0f8h,001h,000h,010h,016h,001h,000h,000h	; 7429  ...@.........

; ----------------------------------------------------------------------
; DATOS dibujo_del_cuerpo: Los 88 caracteres del cuerpo del jefe, 0x0B de
;   ancho por 8 de alto, que 0x7E80 del cartucho copia al mapa con 0x490C del
;   cartucho.
;   0x7436..0x748e  (88 bytes)
DATA_dibujo_del_cuerpo:
	defb 000h,000h,000h,000h,0a3h,044h,045h,046h,047h,048h,000h	; 7436  .....DEFGH.
	defb 000h,000h,0a4h,049h,04ah,04bh,0a7h,0a8h,0a9h,04ch,04dh	; 7441  ...IJK...LM
	defb 0a5h,04eh,04fh,050h,0aah,0abh,0ach,0adh,0aeh,0afh,051h	; 744c  .NOP......Q
	defb 0a6h,000h,000h,000h,000h,000h,000h,0b4h,0b5h,0b6h,052h	; 7457  ..........R
	defb 0c4h,000h,000h,000h,000h,000h,000h,0d2h,0d3h,0d4h,064h	; 7462  ..........d
	defb 0c3h,060h,061h,062h,0c8h,0c9h,0cah,0cbh,0cch,0cdh,063h	; 746d  .`ab......c
	defb 000h,000h,0c2h,05bh,05ch,05dh,0c5h,0c6h,0c7h,05eh,05fh	; 7478  ...[\]...^_
	defb 000h,000h,000h,000h,0c1h,056h,057h,058h,059h,05ah,000h	; 7483  .....VWXYZ.

; ----------------------------------------------------------------------
; DATOS tabla_7F3E: Treinta y seis bytes que lee 0x7E8E del cartucho.
;   0x748e..0x74b2  (36 bytes)
DATA_tabla_7F3E:
	defb 055h,055h,0bah,067h,067h,0d8h,055h,055h	; 748e  UU.gg.UU
	defb 0b0h,067h,067h,0ceh,055h,054h,0b0h,067h	; 7496  .gg.UT.g
	defb 066h,0ceh,055h,053h,0b0h,067h,065h,0ceh	; 749e  f.US.ge.
	defb 054h,053h,0b0h,066h,065h,0ceh,053h,053h	; 74a6  TS.fe.SS
	defb 0b0h,065h,065h,0ceh	; 74ae

; ----------------------------------------------------------------------
; DATOS tabla_7F62: Dieciocho bytes que lee 0x7EAA del cartucho.
;   0x74b2..0x74c4  (18 bytes)
DATA_tabla_7F62:
	defb 0b7h,0b8h,0b9h,0d5h,0d6h,0d7h,0b1h,0b2h	; 74b2  ........
	defb 0b3h,0cfh,0d0h,0d1h,0bbh,0bch,0bdh,0d9h	; 74ba  ........
	defb 0dah,0dbh	; 74c2

; ======================================================================
; CODIGO 0x74c4..0x7507  (67 bytes)
; ======================================================================


monta_las_cinco_piezas:		; Enciende 0xC1B0 y monta las cinco ranuras de 0xCB00 con las posiciones de 0x7507; el ritmo sale de la dificultad
	ld hl,0c1b0h		;74c4   ; DISCO: 3 bytes distintos del cartucho, con bytes de mas o de menos (tras paso_del_jefe_de_la_fase_5)
	ld (hl),001h		;74c7
	inc l			;74c9
	inc l			;74ca
	ld (hl),0f8h		;74cb   ; 0xF8 en 0xC1B2
	ld a,(0c111h)		;74cd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0x5C menos cuatro veces la dificultad: los cuadros entre pasos
	add a,a			;74d0   ; La tabla de 0x9AA2
	add a,a			;74d1   ; La tabla de 0x9AA2
	sub 05ch		;74d2
	neg		;74d4
	inc l			;74d6
	inc l			;74d7
	ld (hl),a			;74d8
	inc l			;74d9
	ld (hl),a			;74da
	ld hl,07507h		;74db
	ld de,0cb00h		;74de   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	exx			;74e1
	ld b,005h		;74e2   ; Cinco piezas
L_74E4:
	exx			;74e4
	ld a,001h		;74e5
	ld (de),a			;74e7
	ld a,004h		;74e8
	add a,e			;74ea
	ld e,a			;74eb
	ldi		;74ec   ; La X y la Y de la tabla
	inc e			;74ee
	ldi		;74ef
	ld a,008h		;74f1
	add a,e			;74f3
	ld e,a			;74f4
	ld a,00ah		;74f5   ; Diez
	ld (de),a			;74f7
	ld a,00ch		;74f8
	add a,e			;74fa
	ld e,a			;74fb
	ld a,003h		;74fc   ; Y tres
	ld (de),a			;74fe
	ld a,005h		;74ff   ; 0x20 bytes en total: la ranura siguiente
	add a,e			;7501
	ld e,a			;7502
	exx			;7503
	djnz L_74E4		;7504
	ret			;7506

; ----------------------------------------------------------------------
; DATOS posiciones_de_las_cinco: Cinco parejas (X, Y) con las que arrancan las
;   cinco piezas de 0xEB00. Las lee 0x74DB.
;   0x7507..0x7511  (10 bytes)
DATA_posiciones_de_las_cinco:
	defb 04ch,0f0h	; 7507
	defb 054h,0f0h	; 7509
	defb 05eh,0e8h	; 750b
	defb 068h,0f0h	; 750d
	defb 070h,0f0h	; 750f

; ======================================================================
; CODIGO 0x7511..0x76a9  (408 bytes)
; ======================================================================


corre_las_cinco_piezas:		; Las corre con el scroll, les da un paso a cada una y las anima
	ld a,(0c1b0h)		;7511   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin 0xC1B0 no hay nada
	or a			;7514
	ret z			;7515
	call corre_el_grupo		;7516
	jp c,marca_que_el_jefe_murio		;7519
	call recorre_las_cinco		;751c
	call L_7584		;751f
	ret			;7522
corre_el_grupo:		; En los pasos con columna, ocho puntos a la izquierda
	ld a,(0c100h)		;7523   ; Solo en los pasos con columna
	or a			;7526
	ret z			;7527
	ld hl,0c1b2h		;7528
	ld a,(hl)			;752b
	sub 008h		;752c   ; Ocho puntos a la izquierda
	ld (hl),a			;752e
	ret			;752f
recorre_las_cinco:		; Las cinco ranuras de 0xCB00, de 0x20 en 0x20 bytes
	ld hl,0cb00h		;7530
	ld a,005h		;7533   ; Cinco
	ld (0c1b6h),a		;7535
L_7538:
	push hl			;7538
	call paso_de_una_de_las_cinco		;7539
	ld hl,0c1b6h		;753c
	dec (hl)			;753f
	pop hl			;7540
	ld de,00020h		;7541   ; Treinta y dos bytes: la siguiente
	add hl,de			;7544   ; Cinco piezas
	jr nz,L_7538		;7545   ; Cinco piezas
	ret			;7547
paso_de_una_de_las_cinco:		; La corre con el scroll y, si es del tipo 0x15, le cambia el dibujo cada cuatro cuadros
	ld a,(hl)			;7548
	or a			;7549
	ret z			;754a
	ld a,(0c100h)		;754b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	or a			;754e
	call nz,corre_esta_pieza		;754f
	ld a,(hl)			;7552
	or a			;7553
	ret z			;7554
	cp 015h		;7555   ; Solo el tipo 0x15 se anima
	ret nz			;7557
	inc l			;7558
	inc l			;7559
	inc (hl)			;755a
	ld a,(hl)			;755b
	cp 004h		;755c   ; Cuatro cuadros por dibujo
	ret c			;755e
	ld (hl),000h		;755f
	ld a,00ah		;7561
	add a,l			;7563
	ld l,a			;7564
	inc (hl)			;7565
	ld a,(hl)			;7566
	cp 07ch		;7567   ; Pasado el dibujo 0x7C, vuelve a empezar
	ret c			;7569
	ld a,l			;756a
	sub 00ch		;756b
	ld l,a			;756d
	ld (hl),000h		;756e
	ret			;7570
corre_esta_pieza:		; Ocho puntos a la izquierda; al salirse por el borde, la ranura se libera
	ld a,006h		;7571   ; Seis bytes mas alla: la columna
	add a,l			;7573
	ld l,a			;7574
	ld a,(hl)			;7575
	sub 008h		;7576
	ld (hl),a			;7578
	push af			;7579
	ld a,l			;757a   ; Y de vuelta al principio de la ficha
	sub 006h		;757b
	ld l,a			;757d
	pop af			;757e
	jr nc,L_7583		;757f
	ld (hl),000h		;7581
L_7583:
	ret			;7583
L_7584:
	ld a,(0c1c0h)		;7584   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;7587
	ret nz			;7588
	ld hl,0c1b4h		;7589   ; 0xC1B4: los cuadros que faltan
	dec (hl)			;758c
	ret nz			;758d
	inc l			;758e
	ld a,(hl)			;758f
	dec l			;7590
	ld (hl),a			;7591
	ld hl,0cb00h		;7592   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,005h		;7595   ; Cinco piezas
	ld (0c1b6h),a		;7597
L_759A:
	push hl			;759a
	call suelta_la_pieza		;759b
	ld hl,0c1b6h		;759e
	dec (hl)			;75a1
	pop hl			;75a2
	ld de,00020h		;75a3   ; Treinta y dos bytes: la siguiente
	add hl,de			;75a6
	jr nz,L_759A		;75a7
	ret			;75a9
suelta_la_pieza:		; Si la ranura esta en el paso 1 y por debajo de la Y 0x30, busca hueco en 0xC500 y monta ahi un objeto que cae
	ld a,(hl)			;75aa   ; Solo las que van por el paso 1
	dec a			;75ab
	ret nz			;75ac
	ld a,004h		;75ad
	add a,l			;75af
	ld l,a			;75b0
	ld e,(hl)			;75b1   ; Su X y su Y
	inc l			;75b2
	inc l			;75b3
	ld d,(hl)			;75b4
	ld a,d			;75b5
	cp 030h		;75b6   ; Por encima de la Y 0x30, no
	ret c			;75b8
	call hay_hueco_en_e500		;75b9
	ret c			;75bc
	ld (hl),001h		;75bd   ; La ranura pasa al paso 1
	ld a,004h		;75bf
	add a,l			;75c1
	ld l,a			;75c2
	ld (hl),e			;75c3
	inc l			;75c4
	inc l			;75c5
	ld a,d			;75c6
	sub 018h		;75c7   ; 0x18 por encima
	ld d,a			;75c9   ; 0x18 por encima
	ld (hl),d			;75ca   ; Ahi cae
	inc l			;75cb
	ld (hl),000h		;75cc
	inc l			;75ce
	ld (hl),000h		;75cf
	inc l			;75d1
	ld (hl),000h		;75d2
	inc l			;75d4
	ld (hl),0fch		;75d5   ; Velocidad 0xFC
	inc l			;75d7
	ld a,(0c1b6h)		;75d8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las dos ultimas llevan el dibujo 5, y las demas el 4
	cp 003h		;75db
	ld a,004h		;75dd
	jr nc,L_75E2		;75df
	inc a			;75e1
L_75E2:
	ld (hl),a			;75e2
	ld a,010h		;75e3   ; Dieciseis bytes mas alla, la marca de vivo
	add a,l			;75e5
	ld l,a			;75e6
	ld (hl),001h		;75e7
	ret			;75e9
hay_hueco_en_e500:		; Devuelve en HL la primera de las diez ranuras de 0xC500 que este libre; con acarreo, no hay
	ld hl,0c500h		;75ea   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,00ah		;75ed   ; Diez ranuras
L_75EF:
	ld a,(hl)			;75ef
	or a			;75f0
	ret z			;75f1
	ld a,020h		;75f2   ; Treinta y dos bytes: la siguiente
	add a,l			;75f4   ; Treinta y dos bytes: la siguiente
	ld l,a			;75f5   ; Treinta y dos bytes
	jr nc,L_75F9		;75f6
	inc h			;75f8
L_75F9:
	djnz L_75EF		;75f9
	scf			;75fb
	ret			;75fc
apunta_las_casillas_de_las_cinco:		; A cada una de las cinco le calcula la casilla del mapa donde cae
	ld a,(0c1b0h)		;75fd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	or a			;7600
	ret z			;7601
	ld hl,0cb00h		;7602
	ld a,005h		;7605   ; Cinco
	ld (0c1b6h),a		;7607
L_760A:
	push hl			;760a
	call casilla_de_una_de_las_cinco		;760b
	ld hl,0c1b6h		;760e
	dec (hl)			;7611
	pop hl			;7612
	ld de,00020h		;7613   ; Treinta y dos bytes: la siguiente
	add hl,de			;7616   ; Treinta y dos bytes: la siguiente
	jr nz,L_760A		;7617   ; Treinta y dos bytes
	ret			;7619
casilla_de_una_de_las_cinco:		; La posicion pasa a casilla de mapa, y la tercera pieza guarda ademas la fila de abajo
	ld a,(hl)			;761a
	or a			;761b
	ret z			;761c
	ld a,004h		;761d
	add a,l			;761f
	ld l,a			;7620
	ld e,(hl)			;7621   ; Su X y su Y
	inc l			;7622
	inc l			;7623
	ld d,(hl)			;7624
	push hl			;7625
	ex de,hl			;7626
	call casilla_a_direccion_de_ram		;7627   ; El banco 0 convierte posicion en casilla
	ex de,hl			;762a
	pop hl			;762b
	ld a,018h		;762c   ; Se guarda 0x18 bytes mas alla
	add a,l			;762e   ; 0x18 bytes mas alla
	ld l,a			;762f   ; Ahi se guarda la casilla
	ld (hl),e			;7630
L_7631:
	inc l			;7631
	ld (hl),d			;7632
	ld a,l			;7633
	sub 00ch		;7634
	ld l,a			;7636
	ex de,hl			;7637
	ldi		;7638
	ldi		;763a
	ld a,(0c1b6h)		;763c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tercera lleva ademas la fila de abajo
	cp 003h		;763f
	ret nz			;7641
	ld bc,0001eh		;7642   ; 0x1E: la fila de abajo del mapa
	add hl,bc			;7645   ; 0x1E: la fila de abajo
	ldi		;7646
	ldi		;7648
	ret			;764a
dibuja_las_cinco:		; Escribe en el mapa los caracteres de cada una de las cinco
	ld a,(0c1b0h)		;764b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	or a			;764e
	ret z			;764f
	ld hl,0cb00h		;7650
	ld a,005h		;7653   ; Cinco
	ld (0c1b6h),a		;7655
L_7658:
	push hl			;7658
	call dibuja_una_de_las_cinco		;7659
	ld hl,0c1b6h		;765c
	dec (hl)			;765f
	pop hl			;7660
	ld de,00020h		;7661   ; Treinta y dos bytes: la siguiente
	add hl,de			;7664
	jr nz,L_7658		;7665
	ret			;7667
dibuja_una_de_las_cinco:		; Las que van por el paso 1 llevan pareja de caracteres de la tabla de 0x76A9; las demas, uno solo
	ld a,(hl)			;7668
	or a			;7669
	ret z			;766a
	ld b,a			;766b
	ld a,01eh		;766c   ; La casilla, 0x1E bytes mas alla
	add a,l			;766e
	ld l,a			;766f
	ld e,(hl)			;7670
	inc l			;7671
	ld d,(hl)			;7672
	dec b			;7673   ; Solo el paso 1 lleva dos caracteres
	jr nz,dibuja_uno_solo		;7674
	ld a,(0c1b6h)		;7676   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,a			;7679   ; Por cuatro: dos parejas por pieza
	add a,a			;767a   ; Por cuatro: dos parejas
	ld hl,076a9h		;767b
	add a,l			;767e
	ld l,a			;767f
	jr nc,L_7683		;7680
	inc h			;7682
L_7683:
	ldi		;7683
	ldi		;7685
	ld a,(0c1b6h)		;7687   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tercera pinta ademas la fila de abajo
	cp 003h		;768a   ; La tercera lleva la fila de abajo
	ret nz			;768c   ; 0x1E: la fila de abajo
	ld a,01eh		;768d
	add a,e			;768f
	ld e,a			;7690
	jr nc,L_7694		;7691
	inc d			;7693
L_7694:
	ldi		;7694
	ldi		;7696
	ret			;7698
dibuja_uno_solo:		; Un caracter, sacado de la tabla que empieza en 0x7631
	ld a,l			;7699   ; 0x13 bytes atras: el dibujo
	sub 013h		;769a
	ld l,a			;769c
	ld a,(hl)			;769d
	ld hl,l7631h		;769e   ; La tabla que empieza en 0x7631
	add a,l			;76a1
	ld l,a			;76a2
	jr nc,L_76A6		;76a3
	inc h			;76a5
L_76A6:
	ldi		;76a6
	ret			;76a8

; ----------------------------------------------------------------------
; DATOS caracteres_905C: Veinticuatro bytes que lee 0x902E del cartucho, en
;   parejas.
;   0x76a9..0x76c1  (24 bytes)
DATA_caracteres_905C:
	defb 068h,069h,068h,069h	; 76a9
	defb 062h,063h,000h,000h	; 76ad
	defb 064h,065h,000h,000h	; 76b1
	defb 05eh,05fh,066h,067h	; 76b5
	defb 05ch,05dh,000h,000h	; 76b9
	defb 05ah,05bh,000h,000h	; 76bd

; ======================================================================
; CODIGO 0x76c1..0x7814  (339 bytes)
; ======================================================================


borra_las_cinco:		; Devuelve al mapa lo que habia debajo de cada una de las cinco piezas
	ld a,(0c1b0h)		;76c1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	or a			;76c4
	ret z			;76c5
	ld hl,0cb00h		;76c6
	ld a,005h		;76c9   ; Cinco
	ld (0c1b6h),a		;76cb
L_76CE:
	push hl			;76ce
	call borra_una_de_las_cinco		;76cf
	ld hl,0c1b6h		;76d2
	dec (hl)			;76d5
	pop hl			;76d6
	ld de,00020h		;76d7   ; Treinta y dos bytes: la siguiente
	add hl,de			;76da
	jr nz,L_76CE		;76db
	ret			;76dd
borra_una_de_las_cinco:		; Copia de vuelta los dos caracteres guardados, y la tercera ademas los de la fila de abajo
	ld a,(hl)			;76de
	or a			;76df
	ret z			;76e0
	ld a,01eh		;76e1   ; La casilla, 0x1E bytes mas alla
	add a,l			;76e3   ; 0x1E bytes mas alla: la casilla
	ld l,a			;76e4   ; Doce bytes atras
	ld e,(hl)			;76e5
	inc l			;76e6
	ld d,(hl)			;76e7
	ld a,l			;76e8
	sub 00ch		;76e9
	ld l,a			;76eb
	ldi		;76ec
	ldi		;76ee
	ld a,(0c1b6h)		;76f0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tercera lleva ademas la fila de abajo
	cp 003h		;76f3
	ret nz			;76f5
	ld a,01eh		;76f6   ; 0x1E: la fila de abajo del mapa
	add a,e			;76f8   ; 0x1E: la fila de abajo
	ld e,a			;76f9   ; 0x1E: la fila de abajo
	jr nc,L_76FD		;76fa
	inc d			;76fc
L_76FD:
	ldi		;76fd
	ldi		;76ff
	ret			;7701
suelta_los_enemigos:		; Va sacando enemigos mientras el guion tenga renglones para esta distancia
	call mira_el_guion_de_enemigos		;7702   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,suelta_los_enemigos		;7705
	ret c			;7707
	ld hl,0c108h		;7708
	inc (hl)			;770b   ; 0xC108: por que renglon del guion va
	jr suelta_los_enemigos		;770c
suelta_los_enemigos_con_columna:		; Lo mismo, pero solo en los pasos que meten columna nueva
	ld a,(0c100h)		;770e   ; Solo en los pasos con columna
	and a			;7711
	ret z			;7712
	ld a,0f8h		;7713   ; 0xF8 en 0xCC04
	ld (0cc04h),a		;7715
L_7718:
	call mira_el_guion_de_enemigos		;7718
	jr z,L_7718		;771b
	ret			;771d
mira_el_guion_de_enemigos:		; Consulta el guion de 0x78B1 y, si toca, saca un enemigo del tipo 1 en la fila y con la variante que diga
	ld a,(0c108h)		;771e
	ld hl,078b1h		;7721   ; El guion de 0x78B1
	call renglon_del_guion		;7724
	ret nz			;7727
	ld hl,0c108h		;7728
	inc (hl)			;772b   ; Se avanza al renglon siguiente
	ld a,c			;772c
	ld (0c122h),a		;772d   ; El byte se guarda entero en 0xC122
	and 01fh		;7730   ; Los cinco bits bajos por ocho: la columna
	add a,a			;7732
	add a,a			;7733
	add a,a			;7734
	ld e,a			;7735
	ld a,(0cc04h)		;7736   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y la fila, de 0xCC04
	ld d,a			;7739
	xor a			;773a
	bit 6,c		;773b   ; Los bits 6 y 7: la variante
	jr z,L_7745		;773d
	inc a			;773f
	bit 7,c		;7740
	jr z,L_7745		;7742
	inc a			;7744
L_7745:
	ld c,a			;7745
	ld a,001h		;7746   ; Tipo 1
	call saca_un_objeto		;7748
	xor a			;774b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;774c
renglon_del_guion:		; Saca de la tabla de HL la lista de la fase y compara la distancia recorrida con el renglon que toca
	push af			;774d
	ld a,(0c061h)		;774e   ; La lista que le toca a la fase
	call dame_palabra		;7751
	pop af			;7754
	ld c,a			;7755
	add a,a			;7756   ; Por tres: tres bytes por renglon
	add a,c			;7757
	call suma_a_a_de		;7758
	ex de,hl			;775b
	ld e,(hl)			;775c   ; La distancia del renglon...
	inc hl			;775d
	ld d,(hl)			;775e
	inc hl			;775f
	ld c,(hl)			;7760   ; ...y el byte de datos
	ld hl,(0c063h)		;7761   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos (tras renglon_del_guion)
	call 0d360h		;7764
	ret			;7767
apunta_el_canon:		; Mide el angulo hasta la nave y con el elige el dibujo del canon, sacado de la tabla de 0x7854 segun la fase
	call se_corre_con_el_scroll_ocho		;7768
	ret c			;776b
	ld e,(ix+004h)		;776c   ; La posicion del enemigo
	ld d,(ix+006h)		;776f
	call mide_la_distancia_a_la_nave		;7772   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El banco 1 mide el angulo
	ld a,(0cc18h)		;7775
	cp 080h		;7778   ; Por encima de 0x80, el angulo se refleja
	jr c,L_777E		;777a
	neg		;777c
L_777E:
	ld bc,00505h		;777e
L_7781:
	sub 015h		;7781   ; Cinco tramos de 0x15
	jr c,L_7788		;7783   ; Cinco tramos de 0x15
	dec c			;7785   ; Cinco tramos
	djnz L_7781		;7786
L_7788:
	ld a,(ix+017h)		;7788
	add a,a			;778b
	add a,a			;778c
	ld e,a			;778d
	add a,a			;778e
	add a,e			;778f
	ld hl,07854h		;7790   ; La tabla de 0x7854
	call suma_a_a_hl		;7793   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c061h)		;7796   ; Y dentro de ella, la fila de la fase
	dec a			;7799   ; Y dentro, la fila de la fase
	call suma_a_a_hl		;779a
	ld a,(hl)			;779d
	add a,c			;779e
	ld (ix+00ch),a		;779f
	ld a,(0cc18h)		;77a2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	bit 1,(ix+017h)		;77a5
	jr nz,L_77B2		;77a9
	sub 010h		;77ab   ; El bit 1 del byte 23 elige el arco de tiro
	cp 060h		;77ad
	ret c			;77af
	jr este_enemigo_dispara		;77b0
L_77B2:
	sub 090h		;77b2
	cp 060h		;77b4
	ret c			;77b6
este_enemigo_dispara:		; Con la nave dentro de su arco y sin otro disparo en marcha, suelta uno y recalcula la espera
	dec (ix+010h)		;77b7   ; 0xC110: los cuadros que faltan para disparar
	ret nz			;77ba
	ld hl,0c112h		;77bb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC112: si ya hay un disparo saliendo, se espera un cuadro
	ld a,(hl)			;77be
	and a			;77bf
	jr z,L_77C7		;77c0
	ld (ix+010h),001h		;77c2
	ret			;77c6
L_77C7:
	ld e,(ix+004h)		;77c7   ; La posicion del enemigo, y el banco 1 monta el disparo
	ld d,(ix+006h)		;77ca
	call dispara_el_enemigo		;77cd
espera_hasta_el_disparo_siguiente:		; La espera sale de la rampa de 0x7814, mas la dificultad y la vuelta, con suelo en 0x0C cuadros
	ld hl,07814h		;77d0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c066h)		;77d3   ; En la primera vuelta la dificultad se topa en 2
	dec a			;77d6
	ld a,(0c111h)		;77d7
	jr nz,L_77E2		;77da
	cp 002h		;77dc
	jr c,L_77E2		;77de
	ld a,002h		;77e0
L_77E2:
	add a,a			;77e2   ; Por cuatro: cuatro valores por escalon
	add a,a			;77e3
	call suma_a_a_hl		;77e4
	ld a,(ix+018h)		;77e7   ; El byte 24 va rotando entre los cuatro
	inc (ix+018h)		;77ea
	and 003h		;77ed
	call suma_a_a_hl		;77ef
	ld a,(0c200h)		;77f2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con el escudo en 3, cuatro cuadros menos
	cp 003h		;77f5
	ld a,(hl)			;77f7
	jr nz,L_77FC		;77f8
	sub 004h		;77fa
L_77FC:
	ld c,a			;77fc
	ld a,(0c066h)		;77fd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La vuelta partida por cuatro tambien resta
	srl a		;7800
	srl a		;7802
	ld b,a			;7804
	ld a,c			;7805
	sub b			;7806
	jr nc,L_780A		;7807
	xor a			;7809
L_780A:
	cp 00ch		;780a   ; Nunca menos de doce cuadros
	jr nc,L_7810		;780c
	ld a,00ch		;780e
L_7810:
	ld (ix+010h),a		;7810
	ret			;7813

; ----------------------------------------------------------------------
; DATOS espera_entre_disparos: Tres escalones de cuatro valores: los cuadros
;   que un enemigo espera entre disparo y disparo, segun la dificultad y por
;   que sitio de la rueda vaya. Los lee 0x9181 del cartucho, que ademas les
;   resta la vuelta y les pone un suelo de doce.
;   0x7814..0x7820  (12 bytes)
DATA_espera_entre_disparos:
	defb 060h,060h,060h,0c0h	; 7814
	defb 050h,050h,050h,0a0h	; 7818
	defb 040h,040h,040h,080h	; 781c

; ----------------------------------------------------------------------
; DATOS tabla_91D1: Cincuenta y dos bytes que p00:48CB mete en BC con `ld
;   bc,0x7820`. Ojo: con el reparto por defecto en 0x8000 del cartucho esta el
;   banco 2, pero 0x493A corre con el reparto 4/5/6, o sea que lo que lee de
;   verdad es el banco 5. Aqui queda como dato de este banco porque nadie mas
;   lo apunta.
;   0x7820..0x7854  (52 bytes)
DATA_tabla_91D1:
	defb 030h,030h,030h,060h	; 7820
	defb 028h,028h,028h,050h	; 7824
	defb 026h,026h,026h,04ch	; 7828
	defb 024h,024h,024h,048h	; 782c
	defb 022h,022h,022h,044h	; 7830
	defb 020h,020h,020h,040h	; 7834
	defb 01eh,01eh,01eh,03ch	; 7838
	defb 01ch,01ch,01ch,038h	; 783c
	defb 01ah,01ah,01ah,034h	; 7840
	defb 018h,018h,018h,030h	; 7844
	defb 016h,016h,016h,02ch	; 7848
	defb 014h,014h,014h,028h	; 784c
	defb 012h,012h,012h,024h	; 7850

; ----------------------------------------------------------------------
; DATOS dibujos_del_canon: Cuatro filas -una por fase- de doce dibujos: el que
;   ensena el canon segun el tramo de angulo en el que este la nave. Los lee
;   0x7790.
;   0x7854..0x7884  (48 bytes)
DATA_dibujos_del_canon:
	defb 009h,023h,00fh,000h,03fh,000h,009h,009h,023h,023h,023h,023h	; 7854  .#..?...####
	defb 00fh,009h,000h,00fh,03fh,000h,00fh,00fh,009h,009h,009h,009h	; 7860  ....?.......
	defb 000h,015h,015h,000h,039h,000h,01bh,02dh,015h,015h,015h,015h	; 786c  ....9..-....
	defb 01bh,01bh,01bh,01bh,039h,000h,01bh,01bh,01bh,01bh,01bh,01bh	; 7878  ....9.......

; ======================================================================
; CODIGO 0x7884..0x78b3  (47 bytes)
; ======================================================================


dispara_sin_apuntar:		; Cuando la cuenta llega a cero suelta el disparo y calcula la velocidad con la rutina del banco 1
	dec (ix+010h)		;7884   ; 0xC110: los cuadros que faltan
	ret nz			;7887
L_7888:
	ld hl,0c112h		;7888   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC112: si ya hay uno saliendo, se espera
	ld a,(hl)			;788b
	and a			;788c
	jr z,L_7894		;788d
	ld (ix+010h),001h		;788f
	ret			;7893
L_7894:
	ld e,(ix+004h)		;7894   ; La posicion, y el banco 1 lo monta
	ld d,(ix+006h)		;7897
	call dispara_el_enemigo		;789a
	jp velocidad_del_disparo		;789d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
se_corre_con_el_scroll_ocho:		; En los pasos con columna nueva se corre ocho puntos a la izquierda; al salirse por el borde, la ranura se libera y sale con acarreo
	ld a,(0c100h)		;78a0   ; Solo en los pasos con columna
	and a			;78a3
	ret z			;78a4
	ld a,(ix+006h)		;78a5
	sub 008h		;78a8   ; Ocho puntos
	ld (ix+006h),a		;78aa
	ret nc			;78ad
	call apaga_el_objeto		;78ae   ; Y al pasarse, la ranura se apaga
	scf			;78b1   ; DISCO: al gancho en vez de `scf`
	ret			;78b2

; ----------------------------------------------------------------------
; DATOS tabla_9264: Palabras que 0x90D4 del cartucho indexa con 0x484F
;   (0x78CB, 0x7903, 0x7989, 0x79B5, ...) y, detras, lo que apuntan. (con sus
;   punteros recolocados)
;   0x78b3..0x7b5f  (684 bytes)
DATA_tabla_9264:
	defb 0cbh,078h,003h,079h,089h,079h,0b5h,079h,0d8h,079h,004h,07ah,006h,07ah,035h,07ah	; 78b3  .x.y.y.y.y.z.z5z
	defb 094h,07ah,0e1h,07ah,028h,07bh,048h,07bh,08eh,000h,021h,090h,000h,021h,092h,000h	; 78c3  .z.z({H{..!..!..
	defb 021h,0aeh,000h,012h,0b0h,000h,012h,0c0h,000h,021h,0c2h,000h,021h,0d2h,000h,012h	; 78d3  !........!..!...
	defb 0d4h,000h,012h,004h,001h,052h,006h,001h,052h,00ah,001h,021h,00ch,001h,021h,022h	; 78e3  .....R..R..!..!"
	defb 001h,012h,024h,001h,012h,03ah,001h,021h,03ch,001h,021h,058h,001h,052h,0ffh,0ffh	; 78f3  ..$..:.!<.!X.R..
	defb 084h,000h,006h,085h,000h,02ah,086h,000h,002h,086h,000h,02fh,089h,000h,001h,08ch	; 7903  .....*...../....
	defb 000h,002h,08ch,000h,02fh,08dh,000h,02ah,08eh,000h,006h,0a1h,000h,013h,0a3h,000h	; 7913  ..../..*........
	defb 013h,0a4h,000h,023h,0ach,000h,02eh,0aeh,000h,04ah,0afh,000h,005h,0b1h,000h,001h	; 7923  ...#.....J......
	defb 0b3h,000h,005h,0b6h,000h,04ah,0c0h,000h,027h,0c2h,000h,043h,0c8h,000h,003h,0c9h	; 7933  .....J..'..C....
	defb 000h,011h,0d2h,000h,005h,0d2h,000h,011h,0d4h,000h,005h,0ech,000h,0c6h,0f2h,000h	; 7943  ................
	defb 043h,0f2h,000h,02dh,0fch,000h,06eh,0feh,000h,003h,004h,001h,006h,005h,001h,02ah	; 7953  C..-..n........*
	defb 006h,001h,002h,006h,001h,02fh,00eh,001h,006h,01ah,001h,013h,01eh,001h,023h,021h	; 7963  ...../........#!
	defb 001h,013h,024h,001h,023h,02ch,001h,06eh,02eh,001h,04ah,02fh,001h,045h,031h,001h	; 7973  ..$.#,.n..J/.E1.
	defb 041h,033h,001h,045h,0ffh,0ffh,084h,000h,06ah,094h,000h,06eh,0a0h,000h,04bh,0a2h	; 7983  A3.E....j..n..K.
	defb 000h,04bh,0c6h,000h,053h,0e2h,000h,053h,0e6h,000h,045h,0feh,000h,069h,014h,001h	; 7993  .K..S..S..E..i..
	defb 045h,014h,001h,068h,042h,001h,053h,046h,001h,045h,05ch,001h,045h,072h,001h,04ah	; 79a3  E..hB.SF.E\.Er.J
	defb 0ffh,0ffh,096h,000h,012h,098h,000h,012h,09ah,000h,012h,0a2h,000h,021h,0a4h,000h	; 79b3  .............!..
	defb 021h,0b6h,000h,012h,0b8h,000h,012h,0d6h,000h,021h,0d8h,000h,021h,0fah,000h,012h	; 79c3  !........!..!...
	defb 0feh,000h,012h,0ffh,0ffh,0a8h,000h,052h,0aeh,000h,061h,0ceh,000h,061h,0d4h,000h	; 79d3  .......R..a..a..
	defb 052h,0e4h,000h,061h,0e6h,000h,061h,0eah,000h,052h,0f4h,000h,052h,0f6h,000h,061h	; 79e3  R..a..a..R..R..a
	defb 0fch,000h,052h,00ah,001h,052h,01ch,001h,061h,052h,001h,052h,054h,001h,052h,0ffh	; 79f3  ..R..R..aR.RT.R.
	defb 0ffh,0ffh,0ffh,096h,000h,010h,098h,000h,010h,0a0h,000h,024h,0b6h,000h,010h,0b8h	; 7a03  ...........$....
	defb 000h,010h,0f7h,000h,024h,0f9h,000h,024h,04dh,001h,024h,04eh,001h,050h,04fh,001h	; 7a13  ....$..$M.$N.PO.
	defb 024h,050h,001h,050h,05ch,001h,068h,05ch,001h,04ch,05eh,001h,068h,05eh,001h,04ch	; 7a23  $P.P\.h\.L^.h^.L
	defb 0ffh,0ffh,041h,000h,023h,043h,000h,023h,047h,000h,00fh,049h,000h,00fh,054h,000h	; 7a33  ..A.#C.#G..I..T.
	defb 065h,056h,000h,025h,05bh,000h,011h,05fh,000h,011h,075h,000h,00fh,077h,000h,00fh	; 7a43  eV.%[.._..u..w..
	defb 07ch,000h,023h,07eh,000h,023h,09fh,000h,023h,09fh,000h,051h,0b5h,000h,00fh,0b7h	; 7a53  |.#~.#..#..Q....
	defb 000h,00fh,0bch,000h,023h,0beh,000h,023h,0dbh,000h,04dh,0ddh,000h,0e3h,0f5h,000h	; 7a63  ....#..#..M.....
	defb 00fh,0f7h,000h,00fh,0fdh,000h,023h,0ffh,000h,063h,00eh,001h,06bh,00eh,001h,04dh	; 7a73  ......#..c..k..M
	defb 010h,001h,06bh,010h,001h,04dh,041h,001h,023h,050h,001h,063h,058h,001h,023h,0ffh	; 7a83  ..k..MA.#P.cX.#.
	defb 0ffh,023h,000h,013h,024h,000h,062h,026h,000h,062h,029h,000h,06ah,02ch,000h,062h	; 7a93  .#..$.b&.b).j,.b
	defb 02dh,000h,04dh,02fh,000h,046h,02fh,000h,04dh,031h,000h,069h,038h,000h,06eh,039h	; 7aa3  -.M/.F/.M1.i8.n9
	defb 000h,045h,03bh,000h,045h,05dh,000h,030h,085h,000h,031h,08dh,000h,031h,08fh,000h	; 7ab3  .E..E].0..1..1..
	defb 031h,096h,000h,013h,0afh,000h,011h,0d8h,000h,04eh,0ddh,000h,045h,0e2h,000h,045h	; 7ac3  1........N..E..E
	defb 0f9h,000h,013h,0fbh,000h,021h,0fbh,000h,013h,0fdh,000h,021h,0ffh,0ffh,024h,000h	; 7ad3  .....!.....!..$.
	defb 062h,025h,000h,00fh,025h,000h,032h,026h,000h,062h,02ah,000h,010h,02fh,000h,061h	; 7ae3  b%..%.2&.b*../.a
	defb 031h,000h,061h,035h,000h,010h,039h,000h,00fh,039h,000h,032h,03bh,000h,062h,043h	; 7af3  1.a5..9..9.2..bC
	defb 000h,030h,050h,000h,065h,053h,000h,04dh,059h,000h,030h,071h,000h,031h,073h,000h	; 7b03  .0P.eS.MY.0q.1s.
	defb 031h,075h,000h,013h,085h,000h,04dh,085h,000h,013h,08fh,000h,04dh,094h,000h,012h	; 7b13  1u....M.....M...
	defb 0a7h,000h,031h,0ffh,0ffh,02ah,000h,026h,066h,000h,02eh,068h,000h,02eh,088h,000h	; 7b23  ..1..*.&f..h....
	defb 013h,094h,000h,02eh,098h,000h,026h,0abh,000h,02dh,0afh,000h,005h,0b1h,000h,031h	; 7b33  ......&..-.....1
	defb 0bah,000h,006h,0ffh,0ffh,009h,001h,043h,00bh,001h,06eh,00dh,001h,042h,011h,001h	; 7b43  .......C..n..B..
	defb 042h,013h,001h,06eh,015h,001h,043h,07dh,001h,013h,0ffh,0ffh	; 7b53  B..n..C}....

; ======================================================================
; CODIGO 0x7b5f..0x7b78  (25 bytes)
; ======================================================================


pon_la_velocidad_a_cero:		; Las dos velocidades del objeto, a cero
	xor a			;7b5f
	ld d,a			;7b60
	ld e,a			;7b61
	call pon_la_velocidad_horizontal		;7b62   ; Las dos velocidades a cero
	jp pon_la_velocidad_vertical		;7b65   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
pon_la_aceleracion_al_reves:		; Complemento a dos de la aceleracion vertical y a guardarla
	ld e,(ix+017h)		;7b68
	ld d,(ix+018h)		;7b6b
	call cambia_el_signo		;7b6e
pon_la_aceleracion_vertical:		; Los bytes 23 y 24
	ld (ix+017h),e		;7b71
	ld (ix+018h),d		;7b74
	ret			;7b77

; ----------------------------------------------------------------------
; DATOS fragmento_muerto: Siete bytes que son `ld (ix+0x19),e / ld (ix+0x1A),d
;   / ret`. Nadie llega: ni un salto ni una tabla apuntan a 0x7B78.
;   0x7b78..0x7b7f  (7 bytes)
DATA_fragmento_muerto:
	defb 0ddh,073h,019h,0ddh,072h,01ah,0c9h	; 7b78

; ======================================================================
; CODIGO 0x7b7f..0x7cac  (301 bytes)
; ======================================================================


pon_la_aceleracion_horizontal:		; Los bytes 25 y 26; si viene en negativo, se le da la vuelta
	ld a,d			;7b7f
	or a			;7b80
	call m,cambia_el_signo		;7b81
L_7B84:
	ld (ix+019h),e		;7b84
	ld (ix+01ah),d		;7b87
	ret			;7b8a
suma_la_aceleracion_vertical:		; Los bytes 23 y 24 se le suman a la velocidad de los bytes 7 y 8
	ld l,(ix+007h)		;7b8b   ; La velocidad vertical...
	ld h,(ix+008h)		;7b8e
	ld e,(ix+017h)		;7b91   ; ...mas su aceleracion
	ld d,(ix+018h)		;7b94
	add hl,de			;7b97
	ld (ix+007h),l		;7b98
	ld (ix+008h),h		;7b9b
	ret			;7b9e
suma_la_aceleracion_horizontal:		; Y lo mismo con los bytes 25 y 26 sobre los 9 y 10
	ld l,(ix+009h)		;7b9f   ; La velocidad horizontal...
	ld h,(ix+00ah)		;7ba2
	ld e,(ix+019h)		;7ba5   ; ...mas su aceleracion
	ld d,(ix+01ah)		;7ba8
	add hl,de			;7bab
	ld (ix+009h),l		;7bac
	ld (ix+00ah),h		;7baf
	ret			;7bb2
compara_velocidad_y_aceleracion:		; La velocidad vertical, en valor absoluto, contra la aceleracion horizontal
	ld e,(ix+007h)		;7bb3   ; La velocidad vertical, en valor absoluto
	ld d,(ix+008h)		;7bb6
	ld a,d			;7bb9
	or a			;7bba
	call m,cambia_el_signo		;7bbb
	ld l,(ix+019h)		;7bbe   ; DISCO: 9 bytes distintos del cartucho, con bytes de mas o de menos (tras compara_velocidad_y_aceleracion) | Contra la aceleracion horizontal
	ld h,(ix+01ah)		;7bc1
	call 0d360h		;7bc4
	ret			;7bc7
pon_la_velocidad_horizontal_desde_la_aceleracion:
	ld e,(ix+019h)		;7bc8
	ld d,(ix+01ah)		;7bcb
	jp pon_la_velocidad_vertical		;7bce
cambia_el_signo_de_la_velocidad_horizontal:
	ld e,(ix+009h)		;7bd1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Los bytes 9 y 10, del reves
	ld d,(ix+00ah)		;7bd4
	call cambia_el_signo		;7bd7
	ld (ix+009h),e		;7bda
	ld (ix+00ah),d		;7bdd
	ret			;7be0
cambia_el_signo_de_la_velocidad_vertical:
	ld e,(ix+007h)		;7be1   ; Los bytes 7 y 8, del reves
	ld d,(ix+008h)		;7be4   ; DCOMPR: contra la distancia recorrida
	call cambia_el_signo		;7be7
	ld (ix+007h),e		;7bea
	ld (ix+008h),d		;7bed
	ret			;7bf0
uno_de_cada_treinta_y_dos:		; Los cinco bits bajos del contador de cuadros
	ld a,(0c003h)		;7bf1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and 01fh		;7bf4
	ret			;7bf6
le_toca_moverse:		; Cada 0x20 cuadros baja el byte 28; al llegar a cero, sale con acarreo
	call uno_de_cada_treinta_y_dos		;7bf7   ; Uno de cada 0x20 cuadros
	jr nz,ha_llegado_al_final		;7bfa
	dec (ix+01ch)		;7bfc   ; El byte 28 baja
	jr nz,ha_llegado_al_final		;7bff
	scf			;7c01
	ret			;7c02
ha_llegado_al_final:		; Compara la distancia recorrida con el final del tramo; en la fase 1 con 0x10 de margen
	ld a,(0c061h)		;7c03   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `ld a,(0e061h)` -> `ld a,(0c061h)`; `jr nz,$+17` -> `jr nz,L_7C1A`; `ld hl,(0e103h)` -> `ld hl,(0c103h)`
	dec a			;7c06   ; La fase 1 lleva 0x10 de margen
	jr nz,L_7C1A		;7c07
	ld hl,(0c103h)		;7c09
	ld de,00010h		;7c0c
	or a			;7c0f
	sbc hl,de		;7c10
	ld de,(0c063h)		;7c12   ; DISCO: 20 bytes distintos del cartucho, con bytes de mas o de menos (tras ha_llegado_al_final)
	call 0d360h		;7c16
	ret			;7c19
L_7C1A:
	ld hl,(0c103h)		;7c1a
	dec hl			;7c1d
	ld de,(0c063h)		;7c1e
	call 0d360h		;7c22
	ret			;7c25
anima_en_redondo:		; Cada tantos cuadros -mascara en B- avanza el dibujo en redondo hasta C y lo saca de la tabla de HL
	ld a,(0c003h)		;7c26   ; La mascara de B: cada cuantos cuadros
	and b			;7c29
	ret nz			;7c2a
	ld a,(ix+01dh)		;7c2b   ; El byte 29: por que dibujo va
	inc a			;7c2e
	cp c			;7c2f   ; Al llegar a C, vuelta a empezar
	jr c,L_7C33		;7c30   ; Al llegar a C, vuelta a empezar
	xor a			;7c32   ; Se apunta el dibujo
L_7C33:
	ld (ix+01dh),a		;7c33
	add a,l			;7c36
	ld l,a			;7c37
	jr nc,L_7C3B		;7c38
	inc h			;7c3a
L_7C3B:
	ld a,(hl)			;7c3b
	ld (ix+00ch),a		;7c3c
	ret			;7c3f

; ----------------------------------------------------------------------
; LA ACELERACION HACIA LA NAVE SALE DE UNA TABLA DE 256 PALABRAS
; Para que un objeto se vaya curvando hacia la nave hace falta la
; aceleracion vertical y la horizontal, y aqui no se calculan: se miran. Se cogen las dos
; diferencias en valor absoluto, se junta el nibble alto de una con el alto
; de la otra en un solo byte, y ese byte -por dos- indexa la tabla de
; 0x7CAC, que son 256 palabras. Se lee dos veces, cruzando los nibbles, y
; con eso salen las dos componentes; el signo lo pone el complemento a dos.
; ----------------------------------------------------------------------
apunta_la_aceleracion:		; Las dos diferencias hasta la nave, en valor absoluto, dan el indice de la tabla de 0x7CAC: de ahi salen las dos aceleraciones
	ld b,000h		;7c40
	ld a,(0c206h)		;7c42   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC206: la columna de la nave
	ld d,a			;7c45
	ld a,(ix+006h)		;7c46
	sub d			;7c49
	jr nc,L_7C4F		;7c4a
	neg		;7c4c   ; En negativo, se apunta el signo
	inc b			;7c4e
L_7C4F:
	ld h,a			;7c4f
	ld c,000h		;7c50
	ld a,(0c204h)		;7c52   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y 0xC204: su fila
	ld d,a			;7c55
	ld a,(ix+004h)		;7c56
	sub d			;7c59
	jr nc,L_7C5F		;7c5a
	neg		;7c5c
	inc c			;7c5e
L_7C5F:
	ld l,a			;7c5f
	rra			;7c60   ; El nibble alto de una y el alto de la otra
	rra			;7c61   ; El nibble alto de la distancia en X
	rra			;7c62   ; Los cuatro bits altos
	rra			;7c63
	and 00fh		;7c64
	ld e,a			;7c66
	ld a,h			;7c67
	and 0f0h		;7c68
	or e			;7c6a
	ld e,a			;7c6b
	ld d,000h		;7c6c
	sla e		;7c6e
	rl d		;7c70
	push hl			;7c72
	ld hl,07cach		;7c73   ; La tabla de 0x7CAC, por dos
	add hl,de			;7c76   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;7c77
	inc hl			;7c78
	ld d,(hl)			;7c79
	bit 0,b		;7c7a   ; Y el signo, con el complemento a dos
	call z,cambia_el_signo		;7c7c
	ld (ix+019h),e		;7c7f   ; Los bytes 25 y 26: la aceleracion horizontal
	ld (ix+01ah),d		;7c82
	pop hl			;7c85
	ld a,h			;7c86   ; Ahora al reves: los nibbles cruzados
	rra			;7c87   ; Los nibbles cruzados
	rra			;7c88   ; El nibble alto de una y el bajo de la otra
	rra			;7c89
	rra			;7c8a
	and 00fh		;7c8b
	ld e,a			;7c8d
	ld a,l			;7c8e
	and 0f0h		;7c8f
	or e			;7c91
	ld e,a			;7c92
	ld d,000h		;7c93
	sla e		;7c95
	rl d		;7c97
	ld hl,07cach		;7c99
	add hl,de			;7c9c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;7c9d
	inc hl			;7c9e
	ld d,(hl)			;7c9f
	bit 0,c		;7ca0
	call z,cambia_el_signo		;7ca2
	ld (ix+017h),e		;7ca5   ; Y los bytes 23 y 24: la vertical
	ld (ix+018h),d		;7ca8
	ret			;7cab

; ----------------------------------------------------------------------
; DATOS aceleracion_hacia_la_nave: Doscientas cincuenta y seis palabras que
;   0x7C73 y 0x7C99 indexan con los nibbles altos de las dos distancias a la
;   nave: la aceleracion con la que un objeto se curva hacia ella. Con una
;   sola tabla se sacan las dos componentes, leyendola dos veces con los
;   nibbles cruzados.
;   0x7cac..0x7eac  (512 bytes)
DATA_aceleracion_hacia_la_nave:
	defw 000c0h,00000h	; 7cac
	defw 00000h,00000h	; 7cb0
	defw 00000h,00000h	; 7cb4
	defw 00000h,00000h	; 7cb8
	defw 00000h,00000h	; 7cbc
	defw 00000h,00000h	; 7cc0
	defw 00000h,00000h	; 7cc4
	defw 00000h,00000h	; 7cc8	DISCO: datos distintos del cartucho (datos alfabeto) (desde 0x7CCB, 1 bytes)
	defw 000c0h,00060h	; 7ccc
	defw 00026h,00013h	; 7cd0
	defw 0000bh,00007h	; 7cd4
	defw 00005h,00003h	; 7cd8
	defw 00002h,00002h	; 7cdc
	defw 00001h,00001h	; 7ce0
	defw 00001h,00001h	; 7ce4
	defw 00000h,00000h	; 7ce8
	defw 00030h,00026h	; 7cec
	defw 00018h,0000eh	; 7cf0
	defw 00009h,00006h	; 7cf4
	defw 00004h,00003h	; 7cf8
	defw 00002h,00002h	; 7cfc
	defw 00001h,00001h	; 7d00
	defw 00001h,00001h	; 7d04
	defw 00000h,00000h	; 7d08
	defw 00015h,00013h	; 7d0c
	defw 0000eh,0000ah	; 7d10
	defw 00007h,00005h	; 7d14
	defw 00004h,00003h	; 7d18
	defw 00002h,00002h	; 7d1c
	defw 00001h,00001h	; 7d20
	defw 00001h,00001h	; 7d24
	defw 00000h,00000h	; 7d28
	defw 0000ch,0000bh	; 7d2c
	defw 00009h,00007h	; 7d30
	defw 00006h,00004h	; 7d34
	defw 00003h,00002h	; 7d38
	defw 00002h,00001h	; 7d3c
	defw 00001h,00001h	; 7d40
	defw 00001h,00001h	; 7d44
	defw 00000h,00000h	; 7d48
	defw 00007h,00007h	; 7d4c
	defw 00006h,00005h	; 7d50
	defw 00004h,00003h	; 7d54
	defw 00003h,00002h	; 7d58
	defw 00002h,00001h	; 7d5c
	defw 00001h,00001h	; 7d60
	defw 00001h,00000h	; 7d64
	defw 00000h,00000h	; 7d68
	defw 00005h,00005h	; 7d6c
	defw 00004h,00004h	; 7d70
	defw 00003h,00003h	; 7d74
	defw 00002h,00002h	; 7d78
	defw 00001h,00001h	; 7d7c
	defw 00001h,00001h	; 7d80
	defw 00001h,00000h	; 7d84
	defw 00000h,00000h	; 7d88
	defw 00003h,00003h	; 7d8c
	defw 00003h,00003h	; 7d90
	defw 00002h,00002h	; 7d94
	defw 00002h,00001h	; 7d98
	defw 00001h,00001h	; 7d9c
	defw 00001h,00001h	; 7da0
	defw 00000h,00000h	; 7da4
	defw 00000h,00000h	; 7da8	DISCO: datos distintos del cartucho (maquina_de_estados) (desde 0x7DAB, 1 bytes)
	defw 00003h,00002h	; 7dac
	defw 00002h,00002h	; 7db0
	defw 00002h,00002h	; 7db4
	defw 00001h,00001h	; 7db8
	defw 00001h,00001h	; 7dbc
	defw 00001h,00001h	; 7dc0
	defw 00000h,00000h	; 7dc4
	defw 00000h,00000h	; 7dc8
	defw 00002h,00002h	; 7dcc
	defw 00002h,00002h	; 7dd0
	defw 00001h,00001h	; 7dd4
	defw 00001h,00001h	; 7dd8
	defw 00001h,00001h	; 7ddc
	defw 00001h,00000h	; 7de0
	defw 00000h,00000h	; 7de4
	defw 00000h,00000h	; 7de8	DISCO: datos distintos del cartucho (datos aceleracion_hacia_la_nave) (desde 0x7DEA, 2 bytes)
	defw 00001h,00001h	; 7dec
	defw 00001h,00001h	; 7df0
	defw 00001h,00001h	; 7df4
	defw 00001h,00001h	; 7df8
	defw 00001h,00001h	; 7dfc
	defw 00000h,00000h	; 7e00
	defw 00000h,00000h	; 7e04
	defw 00000h,00000h	; 7e08
	defw 00001h,00001h	; 7e0c
	defw 00001h,00001h	; 7e10
	defw 00001h,00001h	; 7e14
	defw 00001h,00001h	; 7e18
	defw 00001h,00000h	; 7e1c	DISCO: datos distintos del cartucho (datos aceleracion_hacia_la_nave) (desde 0x7E1E, 1 bytes)
	defw 00000h,00000h	; 7e20
	defw 00000h,00000h	; 7e24
	defw 00000h,00000h	; 7e28
	defw 00001h,00001h	; 7e2c
	defw 00001h,00001h	; 7e30
	defw 00001h,00001h	; 7e34
	defw 00001h,00000h	; 7e38
	defw 00000h,00000h	; 7e3c
	defw 00000h,00000h	; 7e40
	defw 00000h,00000h	; 7e44
	defw 00000h,00000h	; 7e48
	defw 00001h,00001h	; 7e4c	DISCO: datos distintos del cartucho (datos fichas_por_tipo) (desde 0x7E4D, 7 bytes)
	defw 00001h,00001h	; 7e50
	defw 00001h,00000h	; 7e54
	defw 00000h,00000h	; 7e58
	defw 00000h,00000h	; 7e5c
	defw 00000h,00000h	; 7e60
	defw 00000h,00000h	; 7e64	DISCO: datos distintos del cartucho (datos dibujos_de_la_pieza) (desde 0x7E65, 8 bytes)
	defw 00000h,00000h	; 7e68
	defw 00000h,00000h	; 7e6c
	defw 00000h,00000h	; 7e70
	defw 00000h,00000h	; 7e74
	defw 00000h,00000h	; 7e78
	defw 00000h,00000h	; 7e7c	DISCO: datos distintos del cartucho (datos dibujos_de_la_pieza) (desde 0x7E7D, 12 bytes)
	defw 00000h,00000h	; 7e80
	defw 00000h,00000h	; 7e84
	defw 00000h,00000h	; 7e88
	defw 00000h,00000h	; 7e8c
	defw 00000h,00000h	; 7e90
	defw 00000h,00000h	; 7e94
	defw 00000h,00000h	; 7e98
	defw 00000h,00000h	; 7e9c
	defw 00000h,00000h	; 7ea0
	defw 00000h,00000h	; 7ea4
	defw 00000h,00000h	; 7ea8

; ======================================================================
; CODIGO 0x7eac..0x803a  (398 bytes)
; ======================================================================


choca_con_el_mapa:		; Mira el caracter de la casilla y el de al lado; devuelve acarreo si alguno es pared
	call casilla_a_direccion_de_ram		;7eac   ; DISCO: 10 bytes distintos del cartucho, con bytes de mas o de menos (tras datos dibujos_de_la_pieza) | De la posicion sale la casilla del mapa
	ex de,hl			;7eaf
	call L_7EB9		;7eb0
	ret c			;7eb3
	inc de			;7eb4   ; Y la casilla de al lado, si no se sale de la fila
	ld a,e			;7eb5
	and 01fh		;7eb6
	ret z			;7eb8
L_7EB9:
	ld a,(de)			;7eb9
	and a			;7eba
	ret z			;7ebb
	cp 077h		;7ebc   ; Por debajo del 0x77 es fondo
	ret c			;7ebe
	ld c,a			;7ebf
	ld a,(0c061h)		;7ec0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En la fase 1 chocan solo dos caracteres
	dec a			;7ec3
	jp z,pared_de_la_fase_1		;7ec4
	sub 002h		;7ec7   ; Y en la 3, un tramo entero
	jp z,pared_de_la_fase_3		;7ec9
	xor a			;7ecc
	ret			;7ecd
choca_con_el_mapa_2:		; Igual, pero solo la fase 4 tiene pared
	call casilla_a_direccion_de_ram		;7ece   ; De la posicion sale la casilla
	ex de,hl			;7ed1
	call L_7EDB		;7ed2
	ret c			;7ed5
	inc de			;7ed6
	ld a,e			;7ed7
	and 01fh		;7ed8
	ret z			;7eda
L_7EDB:
	ld a,(de)			;7edb   ; El caracter de la casilla
	and a			;7edc
L_7EDD:
	ret z			;7edd
	cp 077h		;7ede   ; Por debajo del 0x77 es fondo
	ret c			;7ee0
	ld c,a			;7ee1
	ld a,(0c061h)		;7ee2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sub 003h		;7ee5
	jp z,pared_de_la_fase_3		;7ee7
	xor a			;7eea
	ret			;7eeb
choca_con_el_mapa_3:		; Igual, pero ninguna fase tiene pared: solo mira que no sea fondo
	call casilla_a_direccion_de_ram		;7eec   ; De la posicion sale la casilla
	ex de,hl			;7eef
	call L_7EF9		;7ef0
	ret c			;7ef3
	inc de			;7ef4
	ld a,e			;7ef5
	and 01fh		;7ef6
	ret z			;7ef8
L_7EF9:
	ld a,(de)			;7ef9   ; El caracter de la casilla
	and a			;7efa
	ret z			;7efb
	cp 077h		;7efc   ; Por debajo del 0x77 es fondo
	ret c			;7efe
	xor a			;7eff
	ret			;7f00
choca_con_el_mapa_del_objeto:		; Lo mismo tomando la posicion del objeto que apunte IX
	ld l,(ix+004h)		;7f01   ; La posicion del objeto
	ld h,(ix+006h)		;7f04
	call casilla_a_direccion_de_ram		;7f07   ; De ahi sale la casilla del mapa
	ex de,hl			;7f0a   ; El caracter de la casilla
	ld a,(de)			;7f0b   ; El caracter de la casilla
	and a			;7f0c
	ret z			;7f0d
	cp 077h		;7f0e
	ret c			;7f10
	ld c,a			;7f11
	ld a,(0c061h)		;7f12   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec a			;7f15
	jr z,pared_de_la_fase_1		;7f16
	sub 002h		;7f18
	jr z,pared_de_la_fase_3		;7f1a
	xor a			;7f1c
	ret			;7f1d
choca_en_esta_casilla:		; La casilla ya viene en DE
	ld a,(de)			;7f1e   ; El caracter de la casilla
	and a			;7f1f
	ret z			;7f20
	cp 077h		;7f21   ; Por debajo del 0x77 es fondo
	ret c			;7f23
	ld c,a			;7f24
	ld a,(0c061h)		;7f25   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sub 003h		;7f28
	jp z,pared_de_la_fase_3		;7f2a
	xor a			;7f2d
	ret			;7f2e
choca_la_nave:		; Mira las dos casillas por las que pasa la nave: la de su punto y la de al lado
	ld ix,0c200h		;7f2f   ; 0xC200: la ficha de la nave
	ld a,(ix+004h)		;7f33   ; Ocho a la derecha de su X
	add a,008h		;7f36
	ld l,a			;7f38
	ld a,(ix+006h)		;7f39
	ld h,a			;7f3c
	and 007h		;7f3d   ; Los tres bits bajos de la Y: si esta a caballo de dos filas
	cp 004h		;7f3f   ; Los tres bits bajos de la Y
	push af			;7f41   ; A caballo de dos filas
	call casilla_a_direccion_de_ram		;7f42
	ex de,hl			;7f45   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop af			;7f46
	jr nc,L_7F4D		;7f47
	call L_7F54		;7f49
	ret c			;7f4c
L_7F4D:
	inc de			;7f4d
	call L_7F54		;7f4e
	ret c			;7f51
	xor a			;7f52
	ret			;7f53
L_7F54:
	ld a,(de)			;7f54   ; La casilla del mapa
	and a			;7f55
	ret z			;7f56
	cp 077h		;7f57
	ret c			;7f59
	ld c,a			;7f5a   ; El caracter se guarda en C
	ld a,(0c061h)		;7f5b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	sub 003h		;7f5e
	jr z,pared_de_la_fase_4		;7f60
	dec a			;7f62
	jr z,pared_de_la_fase_5		;7f63
	xor a			;7f65
	ret			;7f66
pared_de_la_fase_1:		; Solo los caracteres 0xA2 y 0xA5
	ld a,c			;7f67   ; El caracter 0xA2...
	cp 0a2h		;7f68
	scf			;7f6a
	ret z			;7f6b
	cp 0a5h		;7f6c   ; ...y el 0xA5
	scf			;7f6e   ; El caracter 0xA5
	ret z			;7f6f   ; Ninguno mas
	xor a			;7f70
	ret			;7f71
pared_de_la_fase_4:		; Del 0xA1 al 0xBB
	ld a,c			;7f72
	sub 0a1h		;7f73
	cp 01bh		;7f75
	ret			;7f77
pared_de_la_fase_3:		; Del 0xA1 al 0xA5
	ld a,c			;7f78
	sub 0a1h		;7f79
	cp 005h		;7f7b
	ret			;7f7d
pared_de_la_fase_5:		; Del 0xBA al 0xC5
	ld a,c			;7f7e
	sub 0bah		;7f7f
	cp 00ch		;7f81
	ret			;7f83
es_casilla_especial:		; En las fases 2, 7 y de la 9 en adelante hay caracteres que no son pared pero cuentan: devuelve cual en C
	ld a,(0c061h)		;7f84   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC061: la fase
	cp 002h		;7f87   ; La fase 2 lleva un grupo
	jr z,L_7F95		;7f89
	cp 007h		;7f8b
	jr z,L_7FA2		;7f8d
	cp 009h		;7f8f
	jr nc,L_7F95		;7f91
	xor a			;7f93
	ret			;7f94
L_7F95:
	ld a,(0c151h)		;7f95   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con el jefe en pantalla, no
	and a			;7f98
	ret nz			;7f99
	ld c,005h		;7f9a   ; El grupo 5: los caracteres 0x44 y 0x45
	ld a,(de)			;7f9c
	sub 044h		;7f9d
	cp 001h		;7f9f
	ret			;7fa1
L_7FA2:
	ld c,004h		;7fa2   ; Y el grupo 4: del 0x61 al 0x63
	ld a,(de)			;7fa4
	sub 061h		;7fa5
	cp 002h		;7fa7
	ret			;7fa9

; ----------------------------------------------------------------------
; EL DIBUJO DE LA NAVE SALE DE LO QUE SE ESTA PULSANDO
; La nave no tiene animacion: su dibujo es una funcion de los dos bits
; bajos del mando -arriba y abajo-, que indexan una tabla de fichas de
; cuatro bytes. Y hay tres tablas distintas segun con quien se juegue: la
; normal, y otras dos que solo se usan si 0xF0F4 esta puesto, o sea si al
; arrancar se encontro el otro cartucho de Konami en la maquina.
; ----------------------------------------------------------------------
coloca_la_nave:		; Pone la ficha de sprite de la nave: la posicion, y el dibujo que le toque a lo que se este pulsando
	ld a,(0c1c0h)		;7faa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;7fad
	ret nz			;7fae
	ld a,(0c200h)		;7faf   ; 0xC200 a cero o en negativo: no hay nave
	or a			;7fb2
	ret z			;7fb3
	jp m,pasa_al_estado_siguiente_de_la_nave		;7fb4
	ld a,(0c1d0h)		;7fb7   ; Con explosion en marcha, la posicion sale de 0xC1D3
	and a			;7fba
	jr z,L_7FC9		;7fbb
	ld de,(0c1d3h)		;7fbd
	ld hl,0c205h		;7fc1
	call suma_de_a_la_palabra		;7fc4
	jr L_7FE1		;7fc7
L_7FC9:
	call velocidad_del_mando		;7fc9   ; La velocidad del mando, los escalones y la posicion nueva
	call por_los_escalones_de_velocidad		;7fcc
	ld hl,0c203h		;7fcf   ; Los topes de la pantalla
	call suma_de_a_la_palabra		;7fd2   ; La posicion nueva
	call topa_la_y_de_la_nave		;7fd5
	inc l			;7fd8
	ld d,b			;7fd9
	ld e,c			;7fda
	call suma_de_a_la_palabra		;7fdb
	call topa_la_x_de_la_nave		;7fde
L_7FE1:
	ld a,(0d1f4h)		;7fe1   ; 0xD1F4: con el otro cartucho puesto, otras tablas
	or a			;7fe4
	ld hl,08038h		;7fe5
	jr z,L_7FF6		;7fe8
	ld a,(0c002h)		;7fea   ; Y el bit 7 de 0xC002 elige entre las dos
	add a,a			;7fed
	ld hl,0807ah		;7fee
	jr nc,L_7FF6		;7ff1
	ld hl,080bch		;7ff3
L_7FF6:
	ld a,(0c200h)		;7ff6   ; 0xC200: el estado de la nave
	call dame_palabra		;7ff9
	ex de,hl			;7ffc
	ld de,0c207h		;7ffd
	ld bc,0c009h		;8000   ; 0xC009 es el mando; en pausa, 0xC10D
	ld a,(0c10bh)		;8003
	rra			;8006
	jr nc,L_800C		;8007
	ld bc,0c10dh		;8009
L_800C:
	ld a,(bc)			;800c
	and 003h		;800d   ; Los dos bits bajos: arriba y abajo
	cp 003h		;800f
	jp nz,L_8015		;8011
	xor a			;8014
L_8015:
	add a,a			;8015   ; Por cuatro: cuatro bytes por ficha
	add a,a			;8016
	ex af,af'			;8017
	ld a,(0c200h)		;8018
	dec a			;801b
	jp z,L_802B		;801c
	ld a,(0c003h)		;801f   ; Con la nave recien salida, parpadea cada cuatro cuadros
	and 004h		;8022   ; Un bit del contador: parpadea
	jp z,L_802B		;8024   ; Uno de cada cuatro cuadros
	ex af,af'			;8027
	add a,00ch		;8028
	ex af,af'			;802a
L_802B:
	ex af,af'			;802b
	add a,l			;802c
	ld l,a			;802d
	jr nc,L_8031		;802e
	inc h			;8030
L_8031:
	ldi		;8031   ; Los cuatro bytes de la ficha de sprite
	ldi		;8033
	ldi		;8035
	ldi		;8037
	ret			;8039

; ----------------------------------------------------------------------
; DATOS tabla_99E3 (tramo): Sesenta y seis bytes que lee 0x9990 del cartucho.
;   0x803a..0x807a  (64 bytes)  de 0x8038..0x807a (66 bytes)
DATA_tabla_99E3_803A:
	defb 040h,080h,04ch,080h,064h,080h,000h,00fh,004h,008h,010h,00fh,014h,005h,008h,00fh	; 803a  @.L.d...........
	defb 00ch,008h,000h,00fh,03ch,006h,000h,00fh,03ch,006h,008h,00fh,034h,006h,000h,00fh	; 804a  ....<...<...4...
	defb 040h,009h,000h,00fh,040h,009h,008h,00fh,038h,009h,000h,00fh,02ch,00fh,000h,00fh	; 805a  @...@...8...,...
	defb 02ch,00fh,008h,00fh,024h,00fh,000h,00fh,030h,007h,000h,00fh,030h,007h,008h,00fh	; 806a  ,...$...0...0...

; ----------------------------------------------------------------------
; DATOS tabla_9A25: Sesenta y seis bytes que lee 0x9999 del cartucho.
;   0x807a..0x80bc  (66 bytes)
DATA_tabla_9A25:
	defb 028h,007h,082h,080h,08eh,080h,0a6h,080h,000h,007h,004h,00bh,000h,007h,004h,00bh	; 807a  (...............
	defb 000h,007h,004h,00bh,008h,007h,03ch,00bh,008h,007h,03ch,00bh,008h,007h,034h,00bh	; 808a  ......<...<...4.
	defb 008h,007h,040h,00fh,008h,007h,040h,00fh,008h,007h,038h,00fh,008h,007h,02ch,00bh	; 809a  ..@...@...8...,.
	defb 008h,007h,02ch,00bh,008h,007h,024h,00bh,008h,007h,030h,00fh,008h,007h,030h,00fh	; 80aa  ..,...$...0...0.
	defb 008h,007h	; 80ba

; ----------------------------------------------------------------------
; DATOS tabla_9A67: Sesenta y ocho bytes que lee 0x999E del cartucho.
;   0x80bc..0x8100  (68 bytes)
DATA_tabla_9A67:
	defb 028h,00fh,0c4h,080h,0d0h,080h,0e8h,080h,000h,00dh,004h,00bh,000h,00dh,004h,00bh	; 80bc  (...............
	defb 000h,00dh,004h,00bh,008h,00dh,03ch,00bh,008h,00dh,03ch,00bh,008h,00dh,034h,00bh	; 80cc  ......<...<...4.
	defb 008h,00dh,040h,00fh,008h,00dh,040h,00fh,008h,00dh,038h,00fh,008h,00dh,02ch,00bh	; 80dc  ..@...@...8...,.
	defb 008h,00dh,02ch,00bh,008h,00dh,024h,00bh,008h,00dh,030h,00fh,008h,00dh,030h,00fh	; 80ec  ..,...$...0...0.
	defb 008h,00dh,028h,00fh	; 80fc

; ======================================================================
; CODIGO 0x8100..0x8162  (98 bytes)
; ======================================================================


topa_la_x_de_la_nave:		; La X se queda entre 0x08 y 0xD8
	cp 008h		;8100   ; Por la izquierda, 0x08
	jp nc,L_8107		;8102   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,008h		;8105
L_8107:
	cp 0d9h		;8107   ; Y por la derecha, 0xD8
	jp c,L_810E		;8109
	ld a,0d8h		;810c
L_810E:
	ld (hl),a			;810e
	ret			;810f
topa_la_y_de_la_nave:		; La Y se queda entre 0x13 y 0xB5, salvo en las fases 2, 6 y de la 9 en adelante, que empiezan en 0x10
	add a,010h		;8110
	ex af,af'			;8112
	ld a,(0c061h)		;8113   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las fases 2, 6 y de la 9 en adelante llevan otro techo
	cp 002h		;8116   ; Las fases 2, 6 y de la 9 en adelante
	jp z,L_8138		;8118
	cp 006h		;811b
	jp z,L_8138		;811d
	cp 009h		;8120
	jp nc,L_8138		;8122
	ex af,af'			;8125
	cp 013h		;8126   ; Por arriba, 0x13
	jp nc,L_812D		;8128
	ld a,013h		;812b
L_812D:
	cp 0b6h		;812d   ; Y por abajo, 0xB5
	jp c,L_8134		;812f
	ld a,0b5h		;8132
L_8134:
	sub 010h		;8134
	ld (hl),a			;8136
	ret			;8137
L_8138:
	ex af,af'			;8138
	cp 010h		;8139   ; En las otras fases, el techo es 0x10
	jp nc,L_8140		;813b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,010h		;813e
L_8140:
	jp L_812D		;8140
suma_de_a_la_palabra:		; Suma DE a la palabra de 16 bits que hay en HL
	ld a,(hl)			;8143   ; El byte bajo...
	add a,e			;8144
	ld (hl),a			;8145
	inc l			;8146
	ld a,(hl)			;8147   ; ...y el alto con el acarreo
	adc a,d			;8148
	ld (hl),a			;8149
	ret			;814a

; ----------------------------------------------------------------------
; LAS DIECISEIS DIRECCIONES DEL MANDO, EN UNA TABLA
; Los cuatro bits de direccion del mando no se leen uno a uno: los dieciseis
; valores posibles indexan la tabla de 0x8162, cuatro bytes cada uno, y de
; ahi salen las dos velocidades de la nave ya hechas. Asi las diagonales no
; cuestan ni una instruccion mas que las rectas.
; ----------------------------------------------------------------------
velocidad_del_mando:		; Los cuatro bits de direccion indexan la tabla de 0x8162: de ahi salen las dos velocidades de la nave
	ld a,(0c009h)		;814b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los cuatro bits de direccion
	and 00fh		;814e
	add a,a			;8150   ; Por cuatro: cuatro bytes por direccion
	add a,a			;8151
	ld hl,08162h		;8152
	add a,l			;8155
	ld l,a			;8156
	jr nc,L_815A		;8157
	inc h			;8159
L_815A:
	ld e,(hl)			;815a   ; La velocidad vertical...
	inc hl			;815b
	ld d,(hl)			;815c
	inc hl			;815d
	ld c,(hl)			;815e   ; ...y la horizontal
	inc hl			;815f
	ld b,(hl)			;8160
	ret			;8161

; ----------------------------------------------------------------------
; DATOS velocidades_del_mando: Dieciseis fichas de cuatro bytes, una por cada
;   combinacion de los cuatro bits de direccion del mando: las dos velocidades
;   de 16 bits con las que se mueve la nave. Las lee 0x9AFD del cartucho.
;   0x8162..0x81a2  (64 bytes)
DATA_velocidades_del_mando:
	defb 000h,000h,000h,000h	; 8162
	defb 080h,0ffh,000h,000h	; 8166
	defb 080h,000h,000h,000h	; 816a
	defb 000h,000h,000h,000h	; 816e
	defb 000h,000h,080h,0ffh	; 8172
	defb 080h,0ffh,080h,0ffh	; 8176
	defb 080h,000h,080h,0ffh	; 817a
	defb 000h,000h,080h,0ffh	; 817e
	defb 000h,000h,080h,000h	; 8182
	defb 080h,0ffh,080h,000h	; 8186
	defb 080h,000h,080h,000h	; 818a
	defb 000h,000h,080h,000h	; 818e
	defb 000h,000h,000h,000h	; 8192
	defb 080h,0ffh,000h,000h	; 8196
	defb 080h,000h,000h,000h	; 819a
	defb 000h,000h,000h,000h	; 819e

; ======================================================================
; CODIGO 0x81a2..0x8227  (133 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA VELOCIDAD DE LA NAVE ES UNA SUMA REPETIDA
; La mejora de velocidad no multiplica: coge la velocidad de una unidad y
; la SUMA a si misma tantas veces como escalones lleve (0xE202, topado en
; siete) mas tres. Ocho escalones de velocidad, y ni una multiplicacion.
; ----------------------------------------------------------------------
por_los_escalones_de_velocidad:		; Suma las dos velocidades a si mismas 3 + (0xC202) veces: eso es la mejora de velocidad
	ld a,(0c202h)		;81a2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC202: los escalones de velocidad
	cp 008h		;81a5   ; Siete como mucho
	jp c,L_81AC		;81a7
	ld a,007h		;81aa
L_81AC:
	add a,003h		;81ac   ; Mas tres: la velocidad de partida
	ld h,a			;81ae
	ex af,af'			;81af
	ld a,h			;81b0
	ld l,c			;81b1
	ld h,b			;81b2
L_81B3:
	add hl,bc			;81b3   ; La velocidad horizontal, sumada a si misma
	dec a			;81b4   ; Los escalones mas tres
	jp nz,L_81B3		;81b5
	ld c,l			;81b8
	ld b,h			;81b9
	ld l,e			;81ba
	ld h,d			;81bb
	ex af,af'			;81bc
L_81BD:
	add hl,de			;81bd   ; Y la de Y
	dec a			;81be   ; Y la vertical
	jp nz,L_81BD		;81bf   ; La vertical, ya multiplicada
	ld e,l			;81c2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld d,h			;81c3
	ret			;81c4
acaba_la_partida:		; Copia 0xC130 a 0xC06B y apaga el aviso de 0xC05F
	ld a,(0c130h)		;81c5
	ld (0c06bh),a		;81c8
	xor a			;81cb
	ld (0c05fh),a		;81cc
	ret			;81cf
mata_la_nave:		; Deja 0xFF en la nave y en sus dos opciones y pone los escalones de velocidad a cero
	ld hl,0c200h		;81d0
	ld a,(hl)			;81d3
	or a			;81d4
	ret m			;81d5
	ld de,00020h		;81d6   ; Treinta y dos bytes: la ficha siguiente
	ld b,003h		;81d9   ; La nave y sus dos opciones
L_81DB:
	ld (hl),0ffh		;81db
	add hl,de			;81dd
	djnz L_81DB		;81de
	xor a			;81e0
	ld (0c202h),a		;81e1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC202 a cero: se pierde la velocidad
	jr monta_la_ficha_de_la_nave		;81e4
pasa_al_estado_siguiente_de_la_nave:		; Baja el contador y, al agotarse, sube el estado; pasado el 4 se acaba la partida
	ld hl,0c201h		;81e6
	dec (hl)			;81e9   ; 0xC201: los cuadros que quedan en este estado
	ret nz			;81ea
	inc l			;81eb
	inc (hl)			;81ec
	ld a,(hl)			;81ed
	cp 004h		;81ee   ; Cuatro estados
	jr nc,acaba_la_partida		;81f0
monta_la_ficha_de_la_nave:		; Saca de la tabla de 0x8227 los cuadros que dura el estado y la ficha de sprite de la nave y de sus dos opciones
	ld hl,08227h		;81f2   ; La tabla de 0x8227, indexada por el estado
	call dame_palabra		;81f5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ex de,hl			;81f8
	ld a,(hl)			;81f9
	ld (0c201h),a		;81fa   ; Los cuadros que dura
	inc hl			;81fd
	ld de,0c207h		;81fe
	ldi		;8201   ; Los cuatro bytes de la ficha
L_8203:
	ldi		;8203
	ldi		;8205
	ldi		;8207
	ld de,0c224h		;8209   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y las dos opciones, 0xC224 y 0xC244
	call monta_la_opcion		;820c
	ld de,0c244h		;820f
monta_la_opcion:		; La opcion va en la fila de la nave y en su columna mas el desplazamiento de la tabla
	ld a,(0c204h)		;8212   ; La fila de la nave
	ld (de),a			;8215
	inc e			;8216
	inc e			;8217
	ld a,(0c206h)		;8218   ; Y su columna mas el desplazamiento
	add a,(hl)			;821b
	ld (de),a			;821c
	ld a,006h		;821d   ; Seis bytes mas alla, el patron y el color
	add a,e			;821f
	ld e,a			;8220
	inc hl			;8221
	ldi		;8222
	ldi		;8224
	ret			;8226

; ----------------------------------------------------------------------
; DATOS tabla_9BD2: Cuarenta y un bytes que lee 0x81F2. (con sus punteros
;   recolocados)
;   0x8227..0x8250  (41 bytes)
DATA_tabla_9BD2:
	defb 045h,082h,02fh,082h,03ah,082h,045h,082h,014h,05ch,009h,060h,00fh,0f8h,058h,006h	; 8227  E./.:.E..\.`..X.
	defb 008h,074h,006h,00ah,050h,009h,054h,00fh,0f8h,04ch,006h,008h,070h,006h,00ah,064h	; 8237  .t..P.T..L..p..d
	defb 006h,068h,009h,000h,06ch,00fh,000h,06ch,00fh	; 8247  .h..l..l.

; ======================================================================
; CODIGO 0x8250..0x830f  (191 bytes)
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
	ld a,(0c20bh)		;8250   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC20B: cuantas opciones hay
	dec a			;8253
	ld hl,0c204h		;8254   ; Con una, la posicion sale de la nave; con dos, de la primera opcion
	ld de,0c220h		;8257
	jr z,L_8262		;825a
	ld hl,0c224h		;825c
	ld de,0c240h		;825f
L_8262:
	ld a,001h		;8262
	ld (de),a			;8264
	ld c,(hl)			;8265   ; La X y la Y
	inc l			;8266   ; La X y la Y
	inc l			;8267   ; La Y
	ld b,(hl)			;8268
	ld a,004h		;8269
	add a,e			;826b
	ld e,a			;826c
	ld a,c			;826d
	ld (de),a			;826e
	inc e			;826f
	inc e			;8270
	ld a,b			;8271
	ld (de),a			;8272
	ld a,005h		;8273
	add a,e			;8275
	ld e,a			;8276
	ex de,hl			;8277
	ld (hl),000h		;8278   ; El patron 0x44 y el color 0x0A
	inc l			;827a   ; El patron 0x44
	ld (hl),044h		;827b
	inc l			;827d
	ld (hl),00ah		;827e
	ld a,013h		;8280
	add a,l			;8282
	ld l,a			;8283
	ld iy,00000h		;8284   ; Se guarda el puntero de pila...
	add iy,sp		;8288
	di			;828a
	ld sp,hl			;828b   ; ...se apunta a la cola...
	ld a,008h		;828c
L_828E:
	push bc			;828e   ; ...ocho `push`: dieciseis bytes de una tacada...
	dec a			;828f
	jr nz,L_828E		;8290
	ld sp,iy		;8292   ; ...y se devuelve
	ei			;8294
	ret			;8295
corre_las_opciones:		; Cada dos cuadros mete la posicion de la nave en la cola y las opciones van saliendo por el otro extremo
	ld a,(0c1c0h)		;8296   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;8299
	ret nz			;829a
	ld a,(0c200h)		;829b
	dec a			;829e
	ret m			;829f
	ld a,(0c20bh)		;82a0   ; Sin opciones, tampoco
	or a			;82a3   ; Sin opciones, no
	ret z			;82a4
	exx			;82a5
	ld b,a			;82a6
	exx			;82a7
	call anima_las_opciones		;82a8
	exx			;82ab
	ld a,(0c009h)		;82ac   ; Con el mando quieto o en diagonal justa, la cola no avanza
	and 00fh		;82af   ; Los cuatro bits de direccion
	ret z			;82b1   ; Con el mando quieto, la cola no avanza
	cp 003h		;82b2
	ret z			;82b4
	cp 00ch		;82b5
	ret z			;82b7
	cp 00fh		;82b8
	ret z			;82ba
	dec b			;82bb   ; Con dos opciones, las dos
	jr z,corre_una_cola		;82bc   ; Ni en diagonal justa
	call corre_una_cola		;82be   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,0c250h		;82c1
	ld de,0c244h		;82c4
	jr L_82CF		;82c7
corre_una_cola:		; Empuja la posicion nueva por delante y corre los dieciseis bytes de la cola
	ld hl,0c230h		;82c9
	ld de,0c224h		;82cc
L_82CF:
	push hl			;82cf   ; La posicion nueva, por delante
	ldi		;82d0
	inc e			;82d2
	ldi		;82d3
	pop de			;82d5
	ld bc,0000eh		;82d6   ; Catorce bytes: el resto de la cola
	ldir		;82d9
	ld a,l			;82db   ; Y la de hace dieciseis cuadros, al final
	sub 03ch		;82dc   ; 0x3C bytes atras
	ld l,a			;82de
	ldi		;82df
	inc l			;82e1
	ldi		;82e2
	ret			;82e4
anima_las_opciones:		; Cada dos cuadros avanza el dibujo de las opciones, cuatro en redondo, de la tabla de 0x830F
	ld b,a			;82e5
	ld hl,0c182h		;82e6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC182: uno de cada dos cuadros
	inc (hl)			;82e9
	ld a,(hl)			;82ea
	cp 002h		;82eb
	ret c			;82ed
	ld (hl),000h		;82ee
	inc l			;82f0
	inc (hl)			;82f1   ; 0xC183: por que dibujo van
	dec b			;82f2   ; Con dos opciones, las dos
	jr z,L_82FB		;82f3
	ld de,0c24ch		;82f5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_82FE		;82f8
L_82FB:
	ld de,0c22ch		;82fb
L_82FE:
	ld hl,0830fh		;82fe
	ld a,(0c183h)		;8301
	and 003h		;8304   ; Cuatro dibujos en redondo
	add a,a			;8306
	call suma_a_a_hl		;8307
	ldi		;830a
	ldi		;830c
	ret			;830e

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_opcion: Cuatro parejas (patron, color) con las que
;   parpadea la opcion. Las lee 0x9CA9 del cartucho.
;   0x830f..0x8317  (8 bytes)
DATA_dibujos_de_la_opcion:
	defb 044h,00ah	; 830f
	defb 044h,009h	; 8311
	defb 048h,008h	; 8313
	defb 048h,006h	; 8315

; ======================================================================
; CODIGO 0x8317..0x8423  (268 bytes)
; ======================================================================


suelta_el_disparo:		; 0xC180 a cero: el boton se ha soltado
	ld (hl),000h		;8317
	ret			;8319
mira_si_se_dispara:		; Con el boton recien pulsado, o mantenido quince cuadros, dispara la nave y sus dos opciones
	ld a,(0c1c0h)		;831a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;831d
	ret nz			;831e
	ld a,(0c200h)		;831f   ; Ni con la nave muerta
	dec a			;8322
	ret m			;8323
	ld hl,0c180h		;8324
	ld a,(0c008h)		;8327   ; El bit 4 de lo recien pulsado: el disparo
	and 010h		;832a
	jr nz,disparan_los_tres		;832c
	ld a,(0c009h)		;832e   ; Y el bit 4 del mando: mantenido
	and 010h		;8331
	jr z,suelta_el_disparo		;8333
	inc (hl)			;8335
	ld a,(hl)			;8336
	cp 00fh		;8337   ; Quince cuadros seguidos y se dispara solo
	ret c			;8339
disparan_los_tres:		; La nave y sus dos opciones, de 0x20 en 0x20 bytes
	call suelta_el_disparo		;833a
	ld iy,0c200h		;833d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC200: la nave
	ld de,00300h		;8341   ; Tres fichas
L_8344:
	exx			;8344   ; La ficha que toque
	ld a,(iy+000h)		;8345
	or a			;8348
	call nz,dispara_esta_ficha		;8349
	ld bc,00020h		;834c   ; Treinta y dos bytes: la siguiente
	add iy,bc		;834f
	exx			;8351
	ld a,e			;8352   ; Treinta y dos bytes: la siguiente
	add a,020h		;8353
	ld e,a			;8355
	dec d			;8356
	jr nz,L_8344		;8357
	ret			;8359
dispara_esta_ficha:		; Cuatro armas, una por byte: el disparo de siempre, el doble, el laser y el misil
	ld ix,0c200h		;835a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(ix+00ch)		;835e   ; El byte 12: el disparo normal
	or a			;8361
	call nz,L_837B		;8362
	ld a,(ix+00dh)		;8365   ; El 13: el doble
	or a			;8368
	call nz,dispara_el_doble		;8369
	ld a,(ix+00eh)		;836c   ; El 14: el laser
	or a			;836f
	call nz,dispara_el_laser		;8370
	ld a,(ix+00fh)		;8373   ; Y el 15: el misil
	or a			;8376
	call nz,dispara_el_misil		;8377
	ret			;837a
L_837B:
	dec a			;837b
	jr z,dispara_el_normal		;837c
	ld hl,0c260h		;837e   ; Las nueve ranuras de disparo de 0xC260
	call hay_hueco_en_esta_tabla		;8381   ; Las nueve ranuras
	jr z,L_83AE		;8384   ; Sin hueco, no
	ld hl,0c270h		;8386
	call hay_hueco_en_esta_tabla		;8389
	jr z,L_83AE		;838c
	ret			;838e
marca_que_no_cabe:		; 0xC184 a uno: no queda hueco para el disparo doble
	ld a,001h		;838f
	jr L_8395		;8391
marca_que_si_cabe:		; 0xC184 a cero
	ld a,000h		;8393
L_8395:
	ld (0c184h),a		;8395   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;8398
dispara_el_normal:		; Busca hueco entre las nueve ranuras y monta el disparo de siempre, ocho a la derecha y 0x10 por debajo
	ld hl,0c260h		;8399   ; Las nueve ranuras
	call hay_hueco_en_esta_tabla		;839c
	jr nz,marca_que_no_cabe		;839f
	push hl			;83a1
	ld bc,00010h		;83a2   ; Dieciseis bytes: la de al lado
	add hl,bc			;83a5   ; Dieciseis bytes: la de al lado
	ld a,(hl)			;83a6   ; Y la de al lado tambien libre
	or a			;83a7
	pop hl			;83a8
	jr nz,marca_que_no_cabe		;83a9
	call marca_que_si_cabe		;83ab
L_83AE:
	ld (hl),001h		;83ae   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc l			;83b0
	ld de,00810h		;83b1
	call pon_la_posicion_del_disparo		;83b4
	and 0f8h		;83b7   ; La Y, cuadrada a ocho
	ld (hl),a			;83b9
	ld d,0f8h		;83ba   ; Velocidad 0xF8: hacia arriba
	call pon_la_x_cuadrada		;83bc
	ld a,001h		;83bf   ; El sonido 1
	jp 0ac00h		;83c1
dispara_el_doble:		; El disparo doble, que sale hacia arriba con velocidad 0x18
	ld a,(0c184h)		;83c4   ; Sin hueco para el, no
	or a			;83c7   ; Sin hueco, no se dispara
	ret nz			;83c8   ; Sin hueco, no
	ld hl,0c270h		;83c9
	call hay_hueco_en_esta_tabla		;83cc
	ret nz			;83cf
	ld (hl),002h		;83d0
	inc l			;83d2
	ld de,00008h		;83d3
	call pon_la_posicion_del_disparo		;83d6
	inc l			;83d9
	ld (hl),018h		;83da   ; Velocidad 0x18 y color 0x0F
	inc l			;83dc
	ld (hl),00fh		;83dd
	ld a,002h		;83df   ; El sonido 2
	jp 0ac00h		;83e1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
dispara_el_laser:		; Monta el laser, que se queda pegado a la nave: guarda en su ficha el puntero a quien lo dispara
	ld hl,0c260h		;83e4
	call hay_hueco_en_esta_tabla		;83e7
	ret nz			;83ea
	ld (hl),003h		;83eb   ; Tipo 3: el laser
	inc l			;83ed
	ld (hl),000h		;83ee
	ld de,00810h		;83f0   ; Ocho a la derecha y 0x10 mas abajo
	call pon_la_posicion_del_disparo		;83f3
	and 0f8h		;83f6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (hl),a			;83f8
	ld d,0fch		;83f9   ; Velocidad 0xFC
	call pon_la_x_cuadrada		;83fb
	inc l			;83fe
	inc l			;83ff
	push iy		;8400   ; Se guarda de quien es el laser
	pop bc			;8402   ; Se guarda de quien es
	ld (hl),c			;8403   ; Se guarda el puntero
	inc l			;8404
	ld (hl),b			;8405
	inc l			;8406
	inc l			;8407
	inc l			;8408
	ld (hl),000h		;8409
	inc l			;840b
	exx			;840c
	ld c,(ix+00eh)		;840d
	ld b,000h		;8410
	ld hl,08422h		;8412
	add hl,bc			;8415
	ld a,(hl)			;8416
	exx			;8417
	ld (hl),a			;8418
	inc l			;8419
	inc l			;841a
	inc l			;841b
	ld (hl),000h		;841c
	ld a,003h		;841e   ; El sonido 3
	jp 0ac00h		;8420   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)

; ----------------------------------------------------------------------
; DATOS tabla_9DCD_8423: parte (0x9DCE-0x9DD0 del cartucho) de tabla_9DCD:
;   Tres bytes que lee 0x8412 con `ld hl,0x9DCD del cartucho`.
;   0x8423..0x8425  (2 bytes)
DATA_tabla_9DCD_8423:
	defb 008h,00fh	; 8423

; ======================================================================
; CODIGO 0x8425..0x8481  (92 bytes)
; ======================================================================


dispara_el_misil:		; El misil va a la tabla de 0x2C0, con una ranura por cada dos fichas
	ld hl,0c2c0h		;8425   ; La tabla de misiles de 0xC2C0
	exx			;8428
	ld a,e			;8429
	exx			;842a
	sra a		;842b   ; Una ranura por cada dos fichas
	add a,l			;842d   ; Con el primer byte a cero, hay hueco
	ld l,a			;842e
	jr nc,L_8432		;842f
	inc h			;8431
L_8432:
	ld a,(hl)			;8432
	or a			;8433
	ret nz			;8434
	ld (hl),004h		;8435   ; Tipo 4: el misil
	inc l			;8437
	ld de,00808h		;8438
	call pon_la_posicion_del_disparo		;843b
	inc l			;843e
	ld (hl),020h		;843f   ; Patron 0x20 y color 0x0A
	inc l			;8441
	ld (hl),00ah		;8442
	ret			;8444
hay_hueco_en_esta_tabla:		; Devuelve el primer hueco de la tabla que traiga HL, saltando por la ficha que toque
	exx			;8445   ; El salto que toque
	ld a,e			;8446
	exx			;8447
	add a,l			;8448
	ld l,a			;8449
	jr nc,L_844D		;844a
	inc h			;844c
L_844D:
	ld a,(hl)			;844d   ; Con el primer byte a cero, la ranura esta libre
	or a			;844e
	ret			;844f
pon_la_posicion_del_disparo:		; Le pone al disparo la posicion de quien lo dispara mas el desplazamiento de DE
	ld a,(iy+004h)		;8450   ; La X del que dispara
	add a,d			;8453
	inc l			;8454
	inc l			;8455
	ld (hl),a			;8456
	ld a,(iy+006h)		;8457   ; Y su Y
	add a,e			;845a
	inc l			;845b
	inc l			;845c
	ld (hl),a			;845d
	ret			;845e
pon_la_x_cuadrada:		; La X del que dispara, cuadrada a cuatro y mas D
	ld a,(iy+004h)		;845f   ; La X del que dispara
	rra			;8462
	and 003h		;8463   ; Cuadrada a cuatro
	add a,d			;8465
	inc l			;8466
	ld (hl),a			;8467
	ret			;8468
corre_los_nueve_disparos:		; Las nueve ranuras de 0xC260, cada una por su tipo: cuatro salidas
	ld ix,0c260h		;8469   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	exx			;846d
	ld b,009h		;846e   ; Nueve ranuras
L_8470:
	exx			;8470
	ld a,(ix+000h)		;8471
	dec a			;8474
	jp m,disparo_siguiente		;8475
	ld de,08489h		;8478   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Se empuja 0x8489: al volver, sigue por ahi
	push de			;847b
	push ix		;847c
	call despachador		;847e

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_9E29: Cuatro palabras pegadas detras del `call
;   0x400D` de 0x9E29 del cartucho. (con sus punteros recolocados)
;   0x8481..0x8489  (8 bytes)
DATA_tabla_del_despachador_9E29:
	defb 092h,084h,0a4h,084h,0bbh,084h,035h,085h	; 8481  ......5.

; ======================================================================
; CODIGO 0x8489..0x85ef  (358 bytes)
; ======================================================================


disparo_siguiente:		; Dieciseis bytes y vuelta al bucle de las nueve ranuras
	ld de,00010h		;8489   ; Dieciseis bytes: la ranura siguiente
	add ix,de		;848c   ; La ranura siguiente
	exx			;848e
	djnz $-31		;848f
	ret			;8491
corre_el_disparo_normal:		; Doce puntos a la derecha por cuadro; al salirse de la pantalla, se apaga
	pop hl			;8492
	ld a,004h		;8493
	add a,l			;8495
	ld l,a			;8496
	ld de,00c00h		;8497   ; 0x0C00: doce puntos por cuadro
L_849A:
	ld a,(hl)			;849a   ; Doce puntos a la derecha
	add a,e			;849b
	ld (hl),a			;849c
	inc l			;849d
	ld a,(hl)			;849e
	adc a,d			;849f
	jr c,apaga_el_disparo		;84a0   ; Al salirse, se apaga
	ld (hl),a			;84a2
	ret			;84a3
corre_el_disparo_doble:		; Seis puntos hacia arriba y doce a la derecha
	pop hl			;84a4   ; Se saca el retorno: el disparo no vuelve por aqui
	inc l			;84a5
	inc l			;84a6
	ld de,00600h		;84a7   ; 0x0600 hacia arriba
	ld a,(hl)			;84aa   ; La Y menos seis
	sub e			;84ab   ; La Y menos seis
	ld (hl),a			;84ac   ; Y avanza doce
	inc l			;84ad
	ld a,(hl)			;84ae
	sbc a,d			;84af
	jr c,apaga_el_disparo		;84b0
	ld (hl),a			;84b2
	inc l			;84b3
	jr L_849A		;84b4
apaga_el_disparo:		; La ranura queda libre
	ld (ix+000h),000h		;84b6
	ret			;84ba
corre_el_laser:		; Se pega a quien lo dispara, va creciendo y se corta al llegar al mapa
	pop hl			;84bb
	inc l			;84bc
	ld a,(hl)			;84bd
	dec a			;84be
	jr z,el_laser_avanza		;84bf
	jp p,el_laser_se_encoge		;84c1
	ld c,(ix+008h)		;84c4   ; Los bytes 8 y 9: de quien es el laser
	ld b,(ix+009h)		;84c7
	push bc			;84ca
	pop iy		;84cb
	ld de,00810h		;84cd   ; Ocho a la derecha y 0x10 mas abajo
	call pon_la_posicion_del_disparo		;84d0
	and 0f8h		;84d3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (hl),a			;84d5
	ld d,0fch		;84d6   ; Velocidad 0xFC
	call pon_la_x_cuadrada		;84d8
	ld a,006h		;84db
	add a,l			;84dd
	ld l,a			;84de
	ld b,004h		;84df   ; Cuatro pasos de crecimiento
L_84E1:
	inc (hl)			;84e1   ; El largo sube...
	inc l			;84e2
	dec (hl)			;84e3   ; ...y la cuenta baja
	jr z,el_laser_ya_esta_largo		;84e4
	dec l			;84e6
	djnz L_84E1		;84e7
	jr recorta_el_laser		;84e9
el_laser_ya_esta_largo:		; El byte 1 sube: pasa a la fase siguiente
	inc (ix+001h)		;84eb
	jr recorta_el_laser		;84ee
el_laser_avanza:		; Corre 0x20 puntos y, si el largo llega a cero, se apaga
	call corre_el_laser_veinte		;84f0   ; 0x20 puntos a la derecha
	jr c,apaga_el_disparo		;84f3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call recorta_el_laser		;84f5
	ld a,(ix+00ch)		;84f8   ; Y si el largo llega a cero, se acabo
	or a			;84fb
	ret nz			;84fc
	jr apaga_el_disparo		;84fd
el_laser_se_encoge:		; Corre y le quita cinco al largo; al agotarse, se va
	call corre_el_laser_veinte		;84ff   ; 0x20 puntos a la derecha
	jr c,apaga_el_disparo		;8502
	ld a,(ix+00ch)		;8504   ; Cinco de largo menos
	sub 005h		;8507
	jr c,apaga_el_disparo		;8509
	inc a			;850b
	ld (ix+00ch),a		;850c
	ret			;850f
corre_el_laser_veinte:		; 0x20 puntos a la derecha
	ld a,004h		;8510   ; Cuatro bytes mas alla: la X
	add a,l			;8512
	ld l,a			;8513
	ld a,020h		;8514   ; 0x20 puntos
	add a,(hl)			;8516
	ld (hl),a			;8517
	ret			;8518
recorta_el_laser:		; Si el laser se sale de la pantalla por arriba, se le acorta el largo justo lo que sobra
	ld a,(ix+00ch)		;8519   ; El largo por ocho
	add a,a			;851c   ; El largo por ocho
	add a,a			;851d
	add a,a			;851e
	neg		;851f
	sub (ix+005h)		;8521
	ret nc			;8524
	neg		;8525
	rra			;8527   ; Lo que se sale, en casillas
	rra			;8528   ; Lo que se sale, en casillas
	rra			;8529   ; En valor absoluto
	and 01fh		;852a
	sub (ix+00ch)		;852c
	neg		;852f
	ld (ix+00ch),a		;8531
	ret			;8534
corre_el_misil:		; Va pegado al suelo: mira el mapa delante y debajo, y sube o baja segun lo que encuentre
	call parpadea_el_misil		;8535
	pop hl			;8538   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call posicion_del_misil		;8539
	ld a,l			;853c
	add a,008h		;853d   ; Ocho a la derecha: lo que tiene delante
	ld l,a			;853f
	call choca_con_el_mapa		;8540
	jr nc,baja_el_misil		;8543
	call posicion_del_misil		;8545
	ld a,h			;8548   ; Y ocho por debajo
	add a,008h		;8549   ; Ocho por debajo
	ld h,a			;854b   ; Ocho a la derecha
	ld a,l			;854c
	add a,008h		;854d
	ld l,a			;854f
	call choca_con_el_mapa		;8550   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr nc,sube_el_misil		;8553
	call posicion_del_misil		;8555
	ld a,h			;8558
	add a,008h		;8559
	ld h,a			;855b
	call choca_con_el_mapa		;855c   ; Si tambien choca ahi, el misil se estrella
	jp c,apaga_el_disparo		;855f
	jr anda_el_misil		;8562
sube_el_misil:		; El suelo sube: el misil trepa el escalon
	call L_8579		;8564
	jr anda_el_misil		;8567
baja_el_misil:		; No hay suelo delante: el misil cae, mas deprisa si lleva la mejora doble
	ld a,(0c20fh)		;8569   ; 0xC20F en dos: el misil mejorado cae mas rapido
	cp 002h		;856c
	ld de,00100h		;856e
	jr c,L_8576		;8571
	ld de,00180h		;8573
L_8576:
	call avanza_el_misil		;8576   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_8579:
	ld (ix+006h),020h		;8579   ; Dibujo 0x20: el misil cayendo
	ld a,(0c20fh)		;857d
	cp 002h		;8580
	ld de,00400h		;8582
	jr c,L_858A		;8585
	ld de,00600h		;8587
L_858A:
	ld a,(ix+002h)		;858a   ; Y avanza a la vez
	add a,e			;858d   ; Y avanza a la vez
	ld (ix+002h),a		;858e   ; La X sube
	ld a,(ix+003h)		;8591   ; ...y el alto con el acarreo
	adc a,d			;8594
	cp 0a0h		;8595   ; DISCO: 5 bytes distintos del cartucho, con bytes de mas o de menos (tras suma_de_a_la_fila)
	jp nc,apaga_el_disparo		;8597
	ld (ix+003h),a		;859a
	ret			;859d
anda_el_misil:		; Va pegado al suelo, con dibujo 0x1C
	ld (ix+006h),01ch		;859e   ; Dibujo 0x1C: el misil rodando
	ld a,(0c20fh)		;85a2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 002h		;85a5
	ld de,00400h		;85a7
	jr c,avanza_el_misil		;85aa
	ld de,00600h		;85ac
avanza_el_misil:		; Le suma DE a la X; si se sale de la pantalla, se apaga
	ld a,(ix+004h)		;85af   ; Le suma DE a la X
	add a,e			;85b2
	ld (ix+004h),a		;85b3
	ld a,(ix+005h)		;85b6
	adc a,d			;85b9
	jp c,apaga_el_disparo		;85ba   ; Al salirse, se apaga
	ld (ix+005h),a		;85bd
	ret			;85c0
posicion_del_misil:		; La X y la Y del misil, en HL
	ld h,(ix+005h)		;85c1
	ld l,(ix+003h)		;85c4
	ret			;85c7
parpadea_el_misil:		; El color alterna entre 0x0A y 0x0B cada dos cuadros
	ld hl,0c003h		;85c8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Un bit del contador
	ld a,00ah		;85cb   ; 0x0A o 0x0B segun el cuadro
	bit 1,(hl)		;85cd   ; Un bit del contador
	jr z,L_85D2		;85cf
	inc a			;85d1
L_85D2:
	ld (ix+007h),a		;85d2
	ret			;85d5
dibuja_los_disparos:		; 0xCC1A a uno: los disparos se pintan
	ld a,001h		;85d6
	jr L_85DB		;85d8
borra_los_disparos:		; 0xCC1A a cero: se borran
	xor a			;85da
L_85DB:
	ld (0cc1ah),a		;85db   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld ix,0c260h		;85de
	ld b,009h		;85e2   ; Nueve ranuras
	push bc			;85e4
	ld bc,085f9h		;85e5   ; Se empuja 0x85F9: al volver, sigue por ahi
	push bc			;85e8
	ld a,(ix+000h)		;85e9
	call despachador		;85ec

; ----------------------------------------------------------------------
; DATOS tabla_del_despachador_9F97: Cinco palabras pegadas detras del `call
;   0x400D` de 0x9F97 del cartucho. (con 10 bytes distintos del cartucho)
;   0x85ef..0x85f9  (10 bytes)
DATA_tabla_del_despachador_9F97:
	defb 001h,086h,002h,086h,002h,086h,03bh,086h,002h,086h	; 85ef  ..........	DISCO: datos distintos del cartucho (datos tabla_del_despachador_9F97) (desde 0x85F5, 2 bytes)

; ----------------------------------------------------------------------
; DATOS tabla_9FA4: Ocho bytes que 0x9F90 del cartucho mete en BC con `ld
;   bc,0x85F9`.
;   0x85f9..0x8601  (8 bytes)
DATA_tabla_9FA4:
	defb 001h,010h,000h,0ddh,009h,0c1h,010h,0e3h	; 85f9  ........

; ======================================================================
; CODIGO 0x8601..0x86e9  (232 bytes)
; ======================================================================


el_misil_no_choca:		; El misil no se mira contra el mapa: ya va pegado a el
	ret			;8601
mira_si_el_disparo_choca:		; Solo al borrar: si el disparo ha dado en el mapa, se apaga; y si la casilla era de las especiales, se rompe
	ld a,(0cc1ah)		;8602   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC1A: esto solo se hace en el paso de borrado
	and a			;8605
	ret nz			;8606
	ld h,(ix+005h)		;8607
	ld l,(ix+003h)		;860a
	call choca_con_el_mapa_2		;860d
	ret nc			;8610
	ld a,(ix+000h)		;8611   ; El misil se salta la casilla especial
	cp 004h		;8614
	jr z,L_861D		;8616
	call es_casilla_especial		;8618
	jr c,rompe_la_casilla		;861b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_861D:
	ld hl,(0c151h)		;861d   ; Con el jefe en pantalla, el disparo se traga sin sonar
	ld a,l			;8620
	and a			;8621
	jp z,apaga_el_disparo		;8622
	ld a,h			;8625
	and a			;8626
	jp nz,apaga_el_disparo		;8627
	ld a,006h		;862a   ; El sonido 6: el disparo ha chocado
	call 0ac00h		;862c   ; El sonido 6
	jp apaga_el_disparo		;862f
rompe_la_casilla:		; La casilla especial se borra del mapa y suena lo que diga su grupo
	xor a			;8632
	ld (de),a			;8633
	ld a,c			;8634
	call 0ac00h		;8635
	jp apaga_el_disparo		;8638
mira_el_laser_contra_el_mapa:		; Solo al pintar: recorre las casillas que ocupa el laser y lo corta donde encuentre pared
	ld a,(0cc1ah)		;863b   ; Solo en el paso de pintado
	and a			;863e
	ret z			;863f
	ld h,(ix+005h)		;8640
	ld l,(ix+003h)		;8643
	call casilla_a_direccion_de_ram		;8646   ; La casilla del mapa donde empieza
	ex de,hl			;8649
	ld a,(ix+00ch)		;864a   ; El byte 12: cuantas casillas mide
	or a			;864d
	ret z			;864e
	ld b,a			;864f
L_8650:
	call choca_en_esta_casilla		;8650
	jr nc,L_8660		;8653   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call es_casilla_especial		;8655
	jr nc,el_laser_se_corta		;8658
	xor a			;865a
	ld (de),a			;865b   ; La casilla, borrada
	ld a,c			;865c
	call 0ac00h		;865d
L_8660:
	inc de			;8660   ; Y las que queden de la tira
	djnz L_8650		;8661
	ret			;8663
el_laser_se_corta:		; El laser choca con el mapa: se le recorta el largo y, si se queda en nada, se apaga
	ld (ix+001h),002h		;8664   ; El paso 2: el laser ya no crece
	ld a,(ix+00ch)		;8668   ; El byte 12: las casillas que mide
	inc b			;866b
	sub b			;866c
	jp c,apaga_el_disparo		;866d   ; Sin casillas, el laser se apaga
	jp z,apaga_el_disparo		;8670   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (ix+00ch),a		;8673
	ret			;8676
apunta_lo_que_ya_lleva:		; Deja en 0xC131 a 0xC136 que mejoras tiene ya la nave, para pintar el medidor
	ld hl,0c200h		;8677
	xor a			;867a
	ld b,a			;867b
	ld c,a			;867c
	ld d,a			;867d
	ld a,(hl)			;867e
	or a			;867f
	ret z			;8680
	dec a			;8681
	ld (0c136h),a		;8682   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC136: el escudo
	inc l			;8685
	inc l			;8686
	ld a,(hl)			;8687
	cp 008h		;8688   ; El byte 2 por encima de 8: ya lleva velocidad
	jr c,L_868D		;868a
	inc b			;868c
L_868D:
	ld a,b			;868d
	ld (0c131h),a		;868e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC131: la velocidad
	ld a,009h		;8691
	add a,l			;8693
	ld l,a			;8694
	ld a,(hl)			;8695
	cp 002h		;8696   ; El byte 11 en dos o mas: ya lleva misil
	jr c,L_869B		;8698
	inc c			;869a
L_869B:
	ld a,c			;869b
	ld (0c135h),a		;869c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC135: el misil
	inc l			;869f
	inc l			;86a0
	ld a,(hl)			;86a1
	ld (0c133h),a		;86a2   ; 0xC133: el disparo doble
	inc l			;86a5
	ld a,(hl)			;86a6
	cp 002h		;86a7   ; El byte 13 en dos o mas: ya lleva laser
	jr c,L_86AC		;86a9
	inc d			;86ab
L_86AC:
	ld a,d			;86ac
	ld (0c134h),a		;86ad   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC134: el laser
	inc l			;86b0
	ld a,(hl)			;86b1
	cp 002h		;86b2   ; Y el byte 14: las opciones
	ld a,000h		;86b4
	jr c,L_86B9		;86b6
	inc a			;86b8
L_86B9:
	ld (0c132h),a		;86b9   ; DISCO: cambia en apunta_lo_que_ya_lleva; en el cartucho, `ld (0e132h),a / ret / ld a,(0e200h)`
	ret			;86bc
coge_la_mejora:		; Con el boton, si la casilla elegida del medidor no esta ya puesta, se la lleva y suena el 0x14
	ld a,(0c200h)		;86bd
	dec a			;86c0
	ret m			;86c1
	ld a,(0c008h)		;86c2   ; El bit 5 de lo recien pulsado: el otro boton
	and 020h		;86c5
	ret z			;86c7
	ld a,(0c130h)		;86c8   ; 0xC130: la casilla elegida
	or a			;86cb
	ret z			;86cc
	ld c,a			;86cd
	ld b,000h		;86ce
	ld hl,0c130h		;86d0
	add hl,bc			;86d3
	ld a,(hl)			;86d4   ; Si esa mejora ya esta, no se hace nada
	and a			;86d5
	ret nz			;86d6
	xor a			;86d7
	ld (0c130h),a		;86d8   ; El medidor vuelve a cero
	ld hl,087a8h		;86db
	push hl			;86de
	ld a,014h		;86df   ; El sonido 0x14
	call 0ac00h		;86e1
	ld a,c			;86e4
	dec a			;86e5
	call despachador		;86e6

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_86e9: Tabla de saltos de la despachadora 0x400D tras
;   el call de 0x86E6: 6 punteros a rutinas (0x86F5, 0x86FA, 0x8701, 0x870C,
;   0x8716, 0x8720)
;   0x86e9..0x86f5  (12 bytes)
DATA_tabla_de_saltos_86e9:
	defb 0f5h,086h,0fah,086h,001h,087h,00ch,087h,016h,087h,020h,087h	; 86e9  .......... .

; ======================================================================
; CODIGO 0x86f5..0x8743  (78 bytes)
; ======================================================================


mejora_velocidad:		; Un escalon mas de velocidad
	ld hl,0c202h		;86f5   ; DISCO: cambia en datos tabla_del_despachador_A091; en el cartucho, `ld hl,0e202h / inc (hl) / ret`
	inc (hl)			;86f8
	ret			;86f9
mejora_misil:		; Sube el misil y sube la dificultad
	ld hl,0c20fh		;86fa
	inc (hl)			;86fd
	jp sube_la_dificultad		;86fe
mejora_doble:		; Deja el disparo doble y quita el laser
	xor a			;8701   ; 0xC20E a cero: se queda sin laser
	ld hl,0c20eh		;8702
	ld (hl),a			;8705
	inc a			;8706
	dec l			;8707
	ld (hl),a			;8708   ; Y 0xE20C y 0xE20D a uno: el doble puesto
	dec l			;8709
	ld (hl),a			;870a
	ret			;870b
mejora_laser:		; Deja el laser y quita el doble
	xor a			;870c   ; 0xE20C y 0xE20D a cero: se queda sin doble
	ld hl,0c20ch		;870d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),a			;8710
	inc l			;8711
	ld (hl),a			;8712
	inc l			;8713
	inc (hl)			;8714   ; Y 0xC20E arriba: el laser puesto
	ret			;8715
mejora_opcion:		; Una opcion mas y sube la dificultad
	ld hl,0c20bh		;8716   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc (hl)			;8719
	call monta_una_opcion		;871a
	jp sube_la_dificultad		;871d
mejora_escudo:		; 0xC200 a 3 y 0xC201 a 0x0A: el escudo puesto
	ld hl,0c200h		;8720   ; 0xC200 a tres y 0xC201 a 0x0A
	ld (hl),003h		;8723
	inc l			;8725
	ld (hl),00ah		;8726
	ld c,002h		;8728   ; Y 0x6610 sube la dificultad
	jp sube_la_dificultad		;872a
clave_de_todo:		; HYPER y el nombre de la fase: escudo, velocidad, laser, misil y opcion, las cinco seguidas
	call pon_el_escudo		;872d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las cinco de golpe: escudo...
	call sube_la_velocidad		;8730   ; ...velocidad, laser, misil...
	call L_877E		;8733
	call pon_el_misil		;8736
	call anade_una_opcion		;8739   ; ...y una opcion
	jr $+108		;873c
clave_shield:		; Solo el escudo
	call pon_el_escudo		;873e
	jr $+103		;8741

; ----------------------------------------------------------------------
; DATOS trozo_muerto: doce bytes que desensamblan como codigo (ld hl,0xC202 /
;   ld a,(hl) / cp 7 / ret nc / call / jr) y a los que no llega nadie: los
;   mismos que trozo_muerto_A0EE del cartucho (p03:A0EE), entre clave_shield y
;   clave_down
;   0x8743..0x874f  (12 bytes)
DATA_trozo_muerto:
	defb 021h,002h,0c2h,07eh,0feh,007h,0d0h,0cdh,073h,087h,018h,059h	; 8743  !..~....s..Y

; ======================================================================
; CODIGO 0x874f..0x8773  (36 bytes)
; ======================================================================


clave_down:		; 0xC202 a cero: le quita a la nave lo que 0x8778 le sube
	ld hl,0c202h		;874f
	ld (hl),000h		;8752
	jr $+84		;8754
clave_laser:		; Solo el laser
	call L_877E		;8756
	jr $+79		;8759
clave_missile:		; Solo el misil
	call pon_el_misil		;875b
	jr $+74		;875e
clave_double:		; Solo el disparo doble
	call L_878F		;8760
	jr $+69		;8763
clave_option:		; Solo las opciones, hasta las dos que caben
	call anade_una_opcion		;8765
	jr $+64		;8768
pon_el_escudo:		; 0xC200 a 3 y 0xC201 a 0x0A: el escudo puesto
	ld hl,0c200h		;876a
	ld (hl),003h		;876d
	inc l			;876f
	ld (hl),00ah		;8770
	ret			;8772

; ----------------------------------------------------------------------
; DATOS trozo_muerto_A11E: Cinco bytes que son `ld hl,0xE202 / inc (hl) /
;   ret`. El unico que los llama es el trozo muerto de 0xA0EE del cartucho,
;   asi que tampoco se ejecutan nunca. (con 1 bytes distintos del cartucho)
;   0x8773..0x8778  (5 bytes)
DATA_trozo_muerto_A11E:
	defb 021h,002h,0c2h,034h,0c9h	; 8773

; ======================================================================
; CODIGO 0x8778..0x8a08  (656 bytes)
; ======================================================================


sube_la_velocidad:		; 0xC202 a uno
	ld hl,0c202h		;8778   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),001h		;877b
	ret			;877d
L_877E:
	ld hl,0c20ch		;877e
	xor a			;8781
	ld (hl),a			;8782
	inc l			;8783
	ld (hl),a			;8784
	inc l			;8785
	ld (hl),002h		;8786   ; ...y 0xC20E a dos: el laser
	ret			;8788
pon_el_misil:		; 0xC20F a dos
	ld hl,0c20fh		;8789   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),002h		;878c
	ret			;878e
L_878F:
	ld hl,0c20ch		;878f
	ld a,001h		;8792
	ld (hl),a			;8794
	inc l			;8795
	ld (hl),a			;8796
	dec a			;8797
	inc l			;8798
	ld (hl),a			;8799   ; ...y 0xC20E a cero: el doble
	ret			;879a
anade_una_opcion:		; Sube 0xC20B hasta dos y, por cada una, llama a 0x8250
	ld hl,0c20bh		;879b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;879e
	cp 002h		;879f   ; Dos opciones como mucho
	ret nc			;87a1
	inc (hl)			;87a2
	call monta_una_opcion		;87a3
	jr anade_una_opcion		;87a6
refresca_el_medidor:		; Vuelve a apuntar lo que lleva la nave y repinta el medidor
	call apunta_lo_que_ya_lleva		;87a8
	jp pinta_el_medidor_de_mejoras		;87ab
sube_cuatro_fichas_vacias:		; Cuatro fichas apagadas: la nave no esta
	ld b,004h		;87ae
L_87B0:
	call ficha_apagada		;87b0
	djnz L_87B0		;87b3
	jr L_8818		;87b5
sube_la_ficha_de_la_explosion:		; Con la nave muerta, las fichas salen de otro sitio
	inc l			;87b7   ; Con la nave reventada, la ficha sale cuatro bytes mas alla
	inc l			;87b8
	inc l			;87b9
	inc l			;87ba
	ldi		;87bb   ; La fila y la columna de la explosion...
	inc l			;87bd
	ldi		;87be
	ldi		;87c0
	ldi		;87c2
	ld hl,0c204h		;87c4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...y el resto de la ficha, de la nave
	ldi		;87c7
	inc l			;87c9
	ldi		;87ca
	inc l			;87cc
	inc l			;87cd
	ldi		;87ce   ; Los dibujos y los colores
	ldi		;87d0
	jr L_880C		;87d2
sube_las_fichas_de_la_nave:		; Copia al buffer de sprites las fichas de la nave, sus dos opciones y sus disparos
	ld de,0cc80h		;87d4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCC80: el buffer de atributos de sprite
	ld hl,0c200h		;87d7
	ld a,(hl)			;87da   ; Con 0xC200 a cero no hay nave, y con el bit 7 esta reventada
	or a			;87db
	jr z,sube_cuatro_fichas_vacias		;87dc
	jp m,sube_la_ficha_de_la_explosion		;87de
	ld hl,0c204h		;87e1
	ldi		;87e4
	inc l			;87e6
	ldi		;87e7
	ldi		;87e9
	ldi		;87eb
	ld hl,0c204h		;87ed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c200h)		;87f0
	dec a			;87f3   ; Con la nave en el estado 1, la ficha va tal cual
	jr z,L_8801		;87f4
	ldi		;87f6
	inc l			;87f8
	ld a,(hl)			;87f9
	add a,008h		;87fa   ; Y si no, ocho puntos mas abajo
	ld (de),a			;87fc
	inc e			;87fd
	inc l			;87fe
	jr L_8806		;87ff
L_8801:
	ldi		;8801
	inc l			;8803
	ldi		;8804
L_8806:
	inc l			;8806
	inc l			;8807
	ldi		;8808
	ldi		;880a
L_880C:
	ld hl,0c220h		;880c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las dos opciones, 0xC220 y 0xC240
	call sube_la_ficha_de_la_opcion		;880f
	ld hl,0c240h		;8812
	call sube_la_ficha_de_la_opcion		;8815
L_8818:
	ld hl,0c270h		;8818   ; Y las tablas de disparos: 0xC270, 0xC290, 0xC2B0...
	call sube_la_ficha_del_disparo		;881b
	ld hl,0c290h		;881e
	call sube_la_ficha_del_disparo		;8821
	ld hl,0c2b0h		;8824
	call sube_la_ficha_del_disparo		;8827
	ld hl,0c2c0h		;882a
	ld b,003h		;882d   ; Tres misiles
sube_los_tres_misiles:		; Los tres misiles de 0xC2C0; el hueco vacio se apaga
	ld a,(hl)			;882f   ; Tres misiles, de ocho en ocho bytes
	or a			;8830
	jr z,misil_apagado		;8831
	inc l			;8833
	inc l			;8834
	inc l			;8835   ; Sin misil, ficha apagada
	ldi		;8836
	inc l			;8838
	ldi		;8839
	ldi		;883b
	ldi		;883d
	ld a,008h		;883f   ; Ocho bytes: el siguiente
	call suma_a_a_hl		;8841
	djnz sube_los_tres_misiles		;8844   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret			;8846
misil_apagado:		; Ficha vacia y a por el siguiente
	call ficha_apagada		;8847
	ld a,010h		;884a   ; Dieciseis bytes: el siguiente
	call suma_a_a_hl		;884c
	djnz sube_los_tres_misiles		;884f
	ret			;8851
sube_la_ficha_de_la_opcion:		; Si la opcion esta, su posicion, patron y color al buffer
	ld a,(hl)			;8852   ; Con la opcion puesta, su fila, su columna, su dibujo y su color
	or a			;8853
	jr z,ficha_apagada		;8854
	ld a,004h		;8856
	add a,l			;8858
	ld l,a			;8859
	ldi		;885a
	inc l			;885c   ; Cuatro bytes de ficha
	ldi		;885d
	ld a,005h		;885f
	add a,l			;8861
	ld l,a			;8862
	ldi		;8863
	ldi		;8865
	ret			;8867
sube_la_ficha_del_disparo:		; Solo los del tipo 2 -el doble- suben ficha de sprite
	ld a,(hl)			;8868   ; Los del tipo 2 -el doble- son los unicos que suben ficha
	cp 002h		;8869
	jr nz,ficha_apagada		;886b
	inc l			;886d
	inc l			;886e
	inc l			;886f
	ldi		;8870   ; Su fila y su columna
	inc l			;8872
	ldi		;8873
	ldi		;8875
	ldi		;8877
	ret			;8879
ficha_apagada:		; 0xE0 en la Y: el VDP no la dibuja
	ld a,0e0h		;887a   ; 0xE0 en la fila: el VDP no dibuja el sprite
	ld (de),a			;887c
	inc de			;887d
	inc de			;887e   ; Y los otros tres bytes, a cero
	inc de			;887f
	inc de			;8880
	ret			;8881

; ----------------------------------------------------------------------
; EL LASER SE PINTA EN LA TABLA DE NOMBRES, NO CON SPRITES
; El disparo normal es un sprite, pero el laser no: es una TIRA DE
; CARACTERES escrita en el mapa. 0x8882 guarda lo que hay debajo -su
; casilla y su largo- y luego escribe la tira; 0xA27F del cartucho la borra devolviendo
; los caracteres. Por eso el laser puede tapar el terreno mientras pasa.
; ----------------------------------------------------------------------
guarda_lo_de_debajo_del_laser:		; Recorre las seis ranuras y, para el laser, se guarda donde empieza y cuantas casillas ocupa
	ld hl,0c260h		;8882   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	exx			;8885
	ld b,006h		;8886   ; Seis ranuras
L_8888:
	exx			;8888
	push hl			;8889
	ld a,(hl)			;888a
	dec a			;888b   ; El tipo 1: el disparo normal
	jr z,guarda_lo_del_disparo		;888c
	sub 002h		;888e   ; Y el 3: el laser
	jr z,guarda_lo_del_laser		;8890
L_8892:
	pop hl			;8892
	ld a,010h		;8893   ; Dieciseis bytes: la siguiente
	call suma_a_a_hl		;8895
	exx			;8898   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	djnz L_8888		;8899
	ret			;889b
guarda_lo_del_disparo:		; La casilla donde cae, y el caracter que habia
	call casilla_del_disparo		;889c   ; La casilla donde cae el disparo...
	inc l			;889f
	inc l			;88a0
	inc l			;88a1
	ld a,(de)			;88a2   ; ...y el caracter que habia alli
	ld (hl),a			;88a3
	jr L_8892		;88a4
guarda_lo_del_laser:		; Se apunta la casilla en los bytes 14 y 15 y copia la tira de caracteres que va a tapar
	push hl			;88a6
	pop ix		;88a7
	ld a,(ix+00ch)		;88a9   ; El byte 12: cuantas casillas mide
	or a			;88ac
	jr z,L_88C5		;88ad
	call casilla_del_disparo		;88af
	ld (ix+00eh),e		;88b2
	ld (ix+00fh),d		;88b5
	ld a,00ch		;88b8
	add a,l			;88ba
	ld l,a			;88bb
	ld c,(ix+00ch)		;88bc
	ld b,000h		;88bf
	ex de,hl			;88c1
	ldir		;88c2   ; Se copia lo que habia debajo
	ex de,hl			;88c4
L_88C5:
	jr L_8892		;88c5
casilla_del_disparo:		; De la posicion del disparo sale su casilla en el mapa
	inc l			;88c7   ; De la fila y la columna sale la casilla del mapa
	inc l			;88c8
	inc l			;88c9
	ld e,(hl)			;88ca
	inc l			;88cb
	inc l			;88cc
	ld d,(hl)			;88cd
	ex de,hl			;88ce   ; 0x4F5B: la casilla que le toca
	call casilla_a_direccion_de_ram		;88cf
	ex de,hl			;88d2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;88d3
escribe_el_laser:		; Escribe en el mapa el caracter del disparo, y para el laser toda su tira
	ld hl,0c260h		;88d4
	exx			;88d7
	ld b,006h		;88d8   ; Seis ranuras
L_88DA:
	exx			;88da   ; El byte 1 dice de que es cada ranura
	push hl			;88db
	ld a,(hl)			;88dc
	dec a			;88dd
	jr z,escribe_el_disparo		;88de
	sub 002h		;88e0
	jr z,escribe_la_tira_del_laser		;88e2
L_88E4:
	pop hl			;88e4
	ld a,010h		;88e5   ; Dieciseis bytes: la siguiente
	call suma_a_a_hl		;88e7
	exx			;88ea
	djnz L_88DA		;88eb
	ret			;88ed
escribe_el_disparo:		; Un solo caracter en su casilla
	inc l			;88ee   ; La fila y la columna del disparo
	inc l			;88ef
	inc l			;88f0
	ld e,(hl)			;88f1
	inc l			;88f2
	inc l			;88f3
	ld d,(hl)			;88f4
	ex de,hl			;88f5
	call casilla_a_direccion_de_ram		;88f6   ; De ahi sale su casilla en el mapa
	ex de,hl			;88f9
	inc l			;88fa
	ld a,(hl)			;88fb   ; Y ahi se escribe su caracter
	ld (de),a			;88fc
	jr L_88E4		;88fd
escribe_la_tira_del_laser:		; Repite el caracter del laser tantas casillas como mida
	push hl			;88ff
	pop ix		;8900
	ld a,(ix+00ch)		;8902   ; El byte 12: cuantas casillas
	or a			;8905
	jr z,L_891A		;8906
	ld a,006h		;8908   ; Seis bytes mas alla: el caracter
	add a,l			;890a
	ld l,a			;890b
	ld a,(hl)			;890c
	ld b,(ix+00ch)		;890d
	ld e,(ix+00eh)		;8910   ; Los bytes 14 y 15: donde empieza la tira
	ld d,(ix+00fh)		;8913
L_8916:
	ld (de),a			;8916   ; El mismo caracter, tantas veces
	inc de			;8917
	djnz L_8916		;8918
L_891A:
	jr L_88E4		;891a
devuelve_lo_de_debajo:		; Borra el disparo del mapa devolviendo el caracter que habia guardado, y el laser toda su tira
	ld hl,0c260h		;891c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	exx			;891f
	ld b,006h		;8920   ; Seis ranuras
L_8922:
	exx			;8922
	push hl			;8923
	ld a,(hl)			;8924
	dec a			;8925   ; El tipo 1: el disparo normal
	jr z,devuelve_lo_del_disparo		;8926
	sub 002h		;8928   ; Y el 3: el laser
	jr z,devuelve_lo_del_laser		;892a
L_892C:
	pop hl			;892c
	ld a,010h		;892d   ; Dieciseis bytes: la siguiente
	call suma_a_a_hl		;892f
	exx			;8932
	djnz L_8922		;8933
	ret			;8935
devuelve_lo_del_disparo:		; El caracter guardado vuelve a su casilla
	inc l			;8936   ; La casilla que se habia apuntado...
	inc l			;8937
	inc l			;8938
	ld e,(hl)			;8939
	inc l			;893a
	inc l			;893b
	ld d,(hl)			;893c
	ex de,hl			;893d
	call casilla_a_direccion_de_ram		;893e   ; ...y el caracter que habia debajo
	ex de,hl			;8941
	inc l			;8942
	inc l			;8943
	inc l			;8944
	ld a,(hl)			;8945   ; Vuelto a su sitio
	ld (de),a			;8946
	jr L_892C		;8947
devuelve_lo_del_laser:		; Copia de vuelta la tira entera que el laser tapaba
	push hl			;8949
	pop ix		;894a
	ld a,(ix+00ch)		;894c   ; El byte 12: cuantas casillas
	or a			;894f
	jr z,L_8963		;8950
	ld e,(ix+00eh)		;8952   ; Los bytes 14 y 15: donde empezaba
	ld d,(ix+00fh)		;8955
	ld a,011h		;8958
	add a,l			;895a
	ld l,a			;895b
	ld c,(ix+00ch)		;895c
	ld b,000h		;895f
	ldir		;8961
L_8963:
	jr L_892C		;8963

; ----------------------------------------------------------------------
; QUE ENEMIGOS SALEN: UN BYTE DE BITS POR TRAMO DE PANTALLA
; La distancia recorrida, partida por 0x20, indexa una lista por fase
; (0xA3A6 del cartucho): sale UN BYTE cuyos seis bits bajos dicen que grupos de
; enemigos estan activos en ese tramo. 0xA359 del cartucho lo va rotando bit a bit y
; llama a la rutina de cada grupo que este encendido. Asi cada trozo de
; fase tiene su mezcla de bichos sin necesidad de un guion largo.
; ----------------------------------------------------------------------
suelta_los_enemigos_del_tramo:		; Con el byte de bits del tramo, llama a la rutina de cada grupo de enemigos que este encendido
	ld hl,0c129h		;8965   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC129: los cuadros que faltan para la tanda siguiente
	ld a,(hl)			;8968
	and a			;8969
	jr z,L_896E		;896a
	dec (hl)			;896c
	ret			;896d
L_896E:
	ld a,(0c1c0h)		;896e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con la pantalla parada, no
	and a			;8971
	ret nz			;8972
	ld a,(0c061h)		;8973   ; De la fase novena en adelante, tampoco
	cp 009h		;8976
	ret nc			;8978
	ld a,(0c140h)		;8979   ; Ni con una tanda ya en marcha
	and a			;897c
	ret nz			;897d
	ld a,(0c064h)		;897e   ; Ni con 0xC064 en dos o mas
	cp 002h		;8981
	ret nc			;8983
	ld hl,(0c151h)		;8984   ; Con el jefe en pantalla solo salen en algunos pasos
	ld a,l			;8987
	and a			;8988
	jr z,L_899A		;8989
	ld a,h			;898b
	sub 005h		;898c
	cp 002h		;898e
	jr c,L_899A		;8990
	ld a,(0c160h)		;8992   ; DISCO: 101 bytes distintos del cartucho, con bytes de mas o de menos (tras suelta_los_enemigos_del_tramo)
	and a			;8995
	jp nz,corre_la_tanda		;8996
	ret			;8999
L_899A:
	call corre_la_tanda		;899a
	ld a,(0c124h)		;899d   ; 0xC124: si acaba de salir uno
	and a			;89a0
	jr z,L_89AE		;89a1
	ld hl,0c126h		;89a3
	ld a,00bh		;89a6   ; Con once objetos menos los vivos por debajo de 0xC162, se espera
	sub (hl)			;89a8
	ld hl,0c162h		;89a9
	cp (hl)			;89ac
	ret c			;89ad
L_89AE:
	call bits_del_tramo		;89ae   ; El byte de bits del tramo
	rra			;89b1   ; Bit 0: el primer grupo
	push af			;89b2
	call c,suelta_la_pareja		;89b3
	pop af			;89b6
	rra			;89b7   ; Bit 1
	push af			;89b8
	call c,suelta_el_reguero		;89b9
	pop af			;89bc
	rra			;89bd   ; Bit 2
	push af			;89be
	call c,suelta_los_de_la_izquierda		;89bf
	pop af			;89c2
	rra			;89c3   ; Bit 3
	push af			;89c4
	call c,suelta_los_cuatro_de_abajo		;89c5
	pop af			;89c8
	rra			;89c9   ; Bit 4
	push af			;89ca
	call c,suelta_la_bandada		;89cb
	pop af			;89ce
	rra			;89cf   ; Y bit 5
	call c,suelta_los_ocho_mezclados		;89d0
	call mira_si_toca_pared		;89d3   ; Y detras, los cinco motores que corren siempre
	ld a,(0c061h)		;89d6
	cp 007h		;89d9
	call z,098eeh		;89db
	ld a,(0c061h)		;89de
	cp 005h		;89e1
	ret nz			;89e3
	call 09f16h		;89e4
	call 0a025h		;89e7
	jp 0a275h		;89ea
bits_del_tramo:		; La distancia partida por 0x20 indexa la lista de la fase y devuelve el byte de bits
	ld a,(0c061h)		;89ed
	ld hl,l8a06h		;89f0   ; La tabla de 0x8A06: una lista por fase
	call dame_palabra		;89f3
	ld hl,(0c063h)		;89f6   ; La distancia recorrida
	ld a,l			;89f9
	rr h		;89fa   ; Partida por 0x20: el tramo
	rra			;89fc
	rra			;89fd
	rra			;89fe
	rra			;89ff
	rra			;8a00
	and 00fh		;8a01
	call suma_a_a_de		;8a03
L_8A06:
	ld a,(de)			;8a06   ; DISCO: al gancho en vez de `ld a,(de)`
	ret			;8a07

; ----------------------------------------------------------------------
; DATOS tabla_A3A6 (tramo): Palabras que lee 0xA390 del cartucho con la base
;   0xA3A6 del cartucho (0x8A18, 0x8A28, 0x8A38, ...) y, detras, lo que
;   apuntan.
;   0x8a08..0x8a98  (144 bytes)  de 0x8a06..0x8a98 (146 bytes)
DATA_tabla_A3A6_8A08:
	defb 018h,08ah,028h,08ah,038h,08ah,048h,08ah,058h,08ah,068h,08ah,078h,08ah,088h,08ah	; 8a08  ..(.8.H.X.h.x...	DISCO: datos distintos del cartucho (datos tabla_A3A6) (desde 0x8A14, 4 bytes)
	defb 000h,000h,000h,002h,001h,004h,006h,00ah,003h,00ah,005h,00eh,000h,000h,000h,000h	; 8a18  ................
	defb 000h,001h,001h,001h,000h,002h,002h,000h,000h,002h,000h,000h,000h,000h,000h,000h	; 8a28  ................
	defb 000h,010h,010h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a38  ................
	defb 001h,001h,002h,002h,001h,005h,006h,00eh,003h,005h,00fh,006h,020h,000h,000h,000h	; 8a48  ............ ...
	defb 000h,001h,003h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a58  ................
	defb 000h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a68  ................
	defb 001h,003h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a78  ................	DISCO: datos distintos del cartucho (datos aceleracion_hacia_la_nave) (desde 0x8A78, 4 bytes)
	defb 001h,003h,002h,004h,004h,004h,004h,004h,004h,004h,006h,002h,000h,000h,000h,000h	; 8a88  ................

; ======================================================================
; CODIGO 0x8a98..0x8b06  (110 bytes)
; ======================================================================


suelta_la_pareja:		; Cada 0x70 cuadros menos el doble de la dificultad saca dos bichos del tipo 3, uno por la fila 0x30 y otro por la 0x60
	ld hl,0c96ch		;8a98   ; DISCO: al gancho en vez de `ld hl,0e96ch` | 0xC96C: los cuadros que faltan
	ld a,(hl)			;8a9b
	and a			;8a9c
	jr z,L_8AA1		;8a9d
	dec (hl)			;8a9f
	ret nz			;8aa0
L_8AA1:
	ld a,(0c126h)		;8aa1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Con once objetos vivos o mas, se deja para luego
	cp 00bh		;8aa4
	ret nc			;8aa6
	call espera_por_la_dificultad		;8aa7   ; Se recarga la espera para la pareja siguiente
	call marca_o_no_al_siguiente		;8aaa
	ld a,c			;8aad
	ld b,c			;8aae
	cp 002h		;8aaf   ; Con el ajuste a dos, cada uno se lleva el suyo
	jr nz,L_8ABC		;8ab1
	ld a,r		;8ab3   ; El registro R: la unica moneda al aire del cartucho
	and 001h		;8ab5
	inc a			;8ab7
	ld c,a			;8ab8
	xor 003h		;8ab9   ; Uno saca 1 y el otro 2, o al reves
	ld b,a			;8abb
L_8ABC:
	ld a,003h		;8abc
	ld de,0f030h		;8abe   ; La X 0xF0 y la Y 0x30: entra por la derecha, arriba
	push bc			;8ac1
	call saca_un_objeto		;8ac2
	pop bc			;8ac5
	ld c,b			;8ac6
	ld de,0f060h		;8ac7   ; Y el segundo por la 0x60, mas abajo
	ld a,003h		;8aca
	jp saca_un_objeto		;8acc
suelta_el_reguero:		; Una fila de bichos del tipo 4, uno cada ocho cuadros, entrando por cuatro alturas que se van turnando
	ld hl,0c960h		;8acf   ; DISCO: al gancho en vez de `ld hl,0e960h` | 0xC960: cuantos quedan por salir
	ld a,(hl)			;8ad2
	and a			;8ad3
	jr z,arranca_otro_reguero		;8ad4
	inc l			;8ad6   ; 0xE961: los cuadros hasta el siguiente
	dec (hl)			;8ad7
	ret nz			;8ad8
	ld (hl),008h		;8ad9   ; Ocho cuadros entre bicho y bicho
	dec l			;8adb
	dec (hl)			;8adc   ; Uno menos por salir
	ld a,(hl)			;8add
	and 003h		;8ade   ; Los dos bits bajos de la cuenta: la altura le toca por turno
	ld hl,08b06h		;8ae0
	call suma_a_a_hl		;8ae3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;8ae6
	ld d,0f0h		;8ae7   ; Siempre por la derecha
	ld c,000h		;8ae9
	ld a,004h		;8aeb
	jp saca_un_objeto		;8aed
arranca_otro_reguero:		; Se acabo la fila: la dificultad dice cuantos trae la siguiente
	ld a,(0c111h)		;8af0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC111, la dificultad, indexa la cuesta de 0x8B0A
	ld de,08b0ah		;8af3
	call suma_a_a_de		;8af6
	ld a,(de)			;8af9
	ld (hl),a			;8afa
	inc l			;8afb
espera_por_la_dificultad:		; 0x70 menos el doble de la dificultad: cuanto mas dura la fase, menos se espera
	ld a,(0c111h)		;8afc
	add a,a			;8aff   ; La dificultad por dos, restada de 0x70
	sub 070h		;8b00
	neg		;8b02
	ld (hl),a			;8b04
	ret			;8b05

; ----------------------------------------------------------------------
; DATOS tabla_A4A6: Cuatro bytes (0x20, 0x80, 0x40, 0x70) que lee 0x8AE0.
;   0x8b06..0x8b0a  (4 bytes)
DATA_tabla_A4A6:
	defb 020h,080h,040h,070h	; 8b06

; ----------------------------------------------------------------------
; DATOS rampa_A4AA: Dieciseis bytes en cuesta que lee 0xA493 del cartucho con
;   `ld de,0x8B0A`.
;   0x8b0a..0x8b1a  (16 bytes)
DATA_rampa_A4AA:
	defb 003h,003h,003h,004h,004h,005h,005h,006h,006h,006h,007h,007h,007h,008h,008h,008h	; 8b0a  ................

; ======================================================================
; CODIGO 0x8b1a..0x8c12  (248 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA TANDA QUE ENTRA EN FILA
; Seis bichos del mismo tipo entrando en fila por la derecha. La tanda se
; apunta en una de las cuatro fichas de grupo de 0xE900 con su cuenta, y
; p00:0x5396 la va bajando segun caen; al caer el ultimo, el grupo se cierra
; y ese ultimo revienta con otro dibujo. La fase manda que tipo sale: el byte
; de 0x8C11 trae DOS tipos, uno en cada mitad, y se alternan tanda a tanda.
; ----------------------------------------------------------------------
corre_la_tanda:		; Los tres pasos de la tanda: sin empezar, esperando sitio, y soltando un bicho cada pocos cuadros
	ld hl,0c160h		;8b1a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC160: por que paso va la tanda
	ld a,(hl)			;8b1d
	and a			;8b1e
	jr z,monta_la_tanda		;8b1f
	dec a			;8b21   ; El paso 1: esperando a que haya sitio
	jr z,espera_a_que_haya_sitio		;8b22
	inc l			;8b24   ; 0xE161: los cuadros hasta el siguiente
	dec (hl)			;8b25
	ret nz			;8b26
	ld a,(0c163h)		;8b27   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC163, el tipo, dice cada cuanto salen
	ld b,004h		;8b2a
	cp 002h		;8b2c   ; El tipo 2 va de cuatro en cuatro
	jr z,L_8B41		;8b2e
	ld b,010h		;8b30
	cp 00ch		;8b32   ; Y el 0x0C, de dieciseis en dieciseis
	jr z,L_8B41		;8b34
	ld b,004h		;8b36
	ld a,(0c162h)		;8b38   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los demas se emparejan: cuatro y uno, cuatro y uno
	bit 0,a		;8b3b
	jr nz,L_8B41		;8b3d
	ld b,001h		;8b3f
L_8B41:
	ld (hl),b			;8b41   ; La espera, recargada
	inc l			;8b42
	dec (hl)			;8b43   ; Uno menos de los seis
	jr nz,L_8B4A		;8b44
	dec l			;8b46
	dec l			;8b47
	ld (hl),000h		;8b48   ; Y con el ultimo fuera, la tanda se acaba
L_8B4A:
	ld a,(0c165h)		;8b4a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC165: la altura por la que entra toda la tanda
	ld e,a			;8b4d
	ld d,0f0h		;8b4e   ; La X 0xF0: por el borde derecho
	ld a,(0c163h)		;8b50
	ld c,000h		;8b53
	call saca_un_objeto		;8b55
	ld a,(0c124h)		;8b58   ; 0xC124 se queda a cero si no habia ranura libre
	and a			;8b5b
	ret nz			;8b5c
	ld hl,0c162h		;8b5d   ; Sin sitio, el bicho se devuelve a la cuenta...
	inc (hl)			;8b60
	dec l			;8b61
	dec l			;8b62
	ld (hl),001h		;8b63   ; ...y la tanda vuelve al paso 1
	ret			;8b65
espera_a_que_haya_sitio:		; Con siete objetos vivos o menos, la tanda arranca
	ld a,(0c126h)		;8b66   ; DISCO: 29 bytes distintos del cartucho, con bytes de mas o de menos (tras espera_a_que_haya_sitio)
	cp 007h		;8b69
	ret nc			;8b6b
	inc (hl)			;8b6c
	ret			;8b6d
monta_la_tanda:		; Cada ocho pasos de la fase monta una tanda nueva, con su tipo, su altura y su ficha de grupo
	ld a,(0c100h)		;8b6e   ; Solo en los pasos que meten columna
	and a			;8b71
	ret z			;8b72
	ld hl,(0c063h)		;8b73   ; La distancia recorrida
	ld de,00080h		;8b76   ; Las tandas solo salen antes del paso 0x80...
	ld a,(0c061h)		;8b79
	cp 008h		;8b7c
	jr nz,L_8B82		;8b7e
	ld e,040h		;8b80   ; ...y en la octava fase, antes del 0x40
L_8B82:
	call 0d360h		;8b82
	ret nc			;8b85
	ld a,l			;8b86   ; Una tanda cada ocho pasos
	and 007h		;8b87
	ret nz			;8b89
	ld hl,00101h		;8b8a   ; 0xE160 a uno y 0xE161 a uno: la tanda empieza
	ld (0c160h),hl		;8b8d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c061h)		;8b90   ; La fase indexa la lista de 0x8C11
	ld hl,l8c11h		;8b93
	add a,l			;8b96
	ld l,a			;8b97
	jr nc,L_8B9B		;8b98
	inc h			;8b9a
L_8B9B:
	ld c,(hl)			;8b9b
	ld hl,0c166h		;8b9c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC166 sube uno por tanda, saltandose el cero
	ld a,(hl)			;8b9f
	inc a			;8ba0
	jr nz,L_8BA4		;8ba1
	inc a			;8ba3
L_8BA4:
	ld (hl),a			;8ba4
	rra			;8ba5   ; Su bit 0 elige mitad: una tanda cada tipo
	ld a,c			;8ba6
	ld b,c			;8ba7
	jr nc,L_8BAE		;8ba8
	rrca			;8baa
	rrca			;8bab
	rrca			;8bac
	rrca			;8bad
L_8BAE:
	and 00fh		;8bae   ; El tipo de esta tanda, a 0xC163
	ld (0c163h),a		;8bb0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,a			;8bb3
	ld a,(hl)			;8bb4   ; Los dos bits bajos: 0xC164 a cero o a uno
	and 003h		;8bb5
	jr z,L_8BBB		;8bb7
	ld a,001h		;8bb9
L_8BBB:
	ld (0c164h),a		;8bbb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call altura_de_la_tanda		;8bbe   ; La altura por la que entran
	ld (0c165h),a		;8bc1
	ld a,006h		;8bc4   ; Seis bichos por tanda
	ld (0c162h),a		;8bc6
	xor a			;8bc9   ; Se busca una ficha de grupo libre en 0xC900
	call busca_el_grupo		;8bca
	jr nc,apunta_el_grupo		;8bcd
	xor a			;8bcf   ; Sin ficha libre no hay tanda
	ld (0c160h),a		;8bd0
	ret			;8bd3
apunta_el_grupo:		; La ficha de 0xC900 se queda con el numero de tanda y, dos veces, con los seis que trae
	ld a,(0c166h)		;8bd4   ; El numero de tanda, en la ficha de grupo
	ld (hl),a			;8bd7
	inc l			;8bd8
	ld a,(0c162h)		;8bd9   ; Y los seis que trae, dos veces
	ld (hl),a			;8bdc
	inc l			;8bdd
	ld (hl),a			;8bde
	ret			;8bdf
altura_de_la_tanda:		; Por donde entra: arriba o abajo para casi todos, y los tipos 0x0A y 0x0C tienen la suya
	ld a,c			;8be0
	cp 00ah		;8be1   ; El tipo 0x0A entra por 0x40 o por 0x80
	jr z,L_8C02		;8be3
	cp 00ch		;8be5   ; Y el 0x0C, por 6 o por 0x98
	jr z,L_8C0A		;8be7
	ld a,b			;8be9   ; Las dos mitades del byte de la fase...
	and 00fh		;8bea
	ld c,a			;8bec
	ld a,b			;8bed
	rra			;8bee
	rra			;8bef
	rra			;8bf0
	rra			;8bf1
	and 00fh		;8bf2
	cp c			;8bf4   ; ...y si son iguales, se mira otro bit
	ld c,(hl)			;8bf5
	jr z,L_8BFA		;8bf6
	rr c		;8bf8
L_8BFA:
	ld a,008h		;8bfa   ; La fila 8: por arriba
	bit 0,c		;8bfc
	ret z			;8bfe
	ld a,098h		;8bff   ; O la 0x98: por abajo
	ret			;8c01
L_8C02:
	ld a,040h		;8c02
	bit 1,(hl)		;8c04
	ret z			;8c06
	ld a,080h		;8c07
	ret			;8c09
L_8C0A:
	ld a,006h		;8c0a
	bit 1,(hl)		;8c0c
	ret z			;8c0e
	ld a,098h		;8c0f
L_8C11:
	ret			;8c11

; ----------------------------------------------------------------------
; DATOS tabla_A5AF (tramo): Nueve bytes que lee 0xA531 del cartucho con la
;   base 0x8C11.
;   0x8c12..0x8c1a  (8 bytes)  de 0x8c11..0x8c1a (9 bytes)
DATA_tabla_A5AF_8C12:
	defb 022h,022h,02ah,02ah,02ah,0cah,022h,022h	; 8c12  ""***.""

; ======================================================================
; CODIGO 0x8c1a..0x8c29  (15 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; UNO DE CADA CUATRO SALE MARCADO
; El ajuste que se le pasa a saca_un_objeto es la marca del bicho: con el
; a cero sale como los demas, y distinto de cero p01:0x6045 le pone el
; color 8 -el rojo- y p00:0x53B9 le cambia lo que deja al morir. La tabla
; de 0x8C29 la reparte en redondo: tres a cero y uno marcado, y una vez de
; cada dieciseis la marca es 2 en vez de 1.
; ----------------------------------------------------------------------
marca_o_no_al_siguiente:		; Un contador en redondo por la tabla de 0x8C29: tres bichos de cada cuatro salen sin marca
	ld hl,0c125h		;8c1a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC125: cuantos bichos van pedidos
	ld a,(hl)			;8c1d
	and 00fh		;8c1e   ; Los cuatro bits bajos: dieciseis casillas
	inc (hl)			;8c20   ; Y uno mas para el siguiente
	ld hl,08c29h		;8c21
	call suma_a_a_hl		;8c24
	ld c,(hl)			;8c27
	ret			;8c28

; ----------------------------------------------------------------------
; DATOS tabla_A5C7: Dieciseis bytes que lee 0xA5BF del cartucho, en grupos de
;   cuatro.
;   0x8c29..0x8c39  (16 bytes)
DATA_tabla_A5C7:
	defb 000h,000h,000h,001h	; 8c29
	defb 000h,000h,000h,001h	; 8c2d
	defb 000h,000h,000h,002h	; 8c31
	defb 000h,000h,000h,001h	; 8c35

; ======================================================================
; CODIGO 0x8c39..0x8ca2  (105 bytes)
; ======================================================================


suelta_la_bandada:		; Ocho bichos del tipo 9, uno cada siete cuadros: los cuatro primeros por abajo y los cuatro ultimos por arriba
	ld hl,0c962h		;8c39   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC962: cuantos quedan de la bandada
	ld a,(hl)			;8c3c
	and a			;8c3d
	jp z,espera_a_la_bandada		;8c3e
	inc l			;8c41   ; 0xE963: los cuadros hasta el siguiente
	dec (hl)			;8c42
	ret nz			;8c43
	ld (hl),007h		;8c44   ; Siete cuadros entre bicho y bicho
	dec l			;8c46
	dec (hl)			;8c47   ; Uno menos de los ocho
	jp nz,L_8C4F		;8c48
	inc l			;8c4b
	ld (hl),03ch		;8c4c   ; Con la bandada fuera, 0x3C cuadros hasta la siguiente
	dec l			;8c4e
L_8C4F:
	ld a,(hl)			;8c4f   ; De cuatro en adelante...
	cp 004h		;8c50
	ld e,088h		;8c52   ; ...la fila 0x88, por abajo
	jp nc,L_8C59		;8c54
	ld e,018h		;8c57   ; Y los cuatro ultimos por la 0x18
L_8C59:
	ld d,0f0h		;8c59   ; Los ocho entran por la derecha
	ld c,000h		;8c5b
	ld a,009h		;8c5d
	jp saca_un_objeto		;8c5f
espera_a_la_bandada:		; Cuando se agota la cuenta atras, la bandada siguiente se monta con ocho
	inc l			;8c62   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;8c63
	or a			;8c64
	jp z,L_8C6A		;8c65
	dec (hl)			;8c68
	ret nz			;8c69
L_8C6A:
	inc (hl)			;8c6a
	dec l			;8c6b
	ld (hl),008h		;8c6c   ; Ocho por bandada
	ret			;8c6e
suelta_los_de_la_izquierda:		; Ocho bichos del tipo 5 que entran por el borde IZQUIERDO, turnandose entre la fila 8 y la 0x90
	ld hl,0c966h		;8c6f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC966: cuantos quedan
	ld a,(hl)			;8c72
	and a			;8c73
	jp z,monta_los_de_la_izquierda		;8c74
	inc l			;8c77   ; 0xE967: los cuadros hasta el siguiente
	dec (hl)			;8c78
	ret nz			;8c79
	ld a,(0c111h)		;8c7a   ; La dificultad por cuatro, restada de 0x70: la espera
	add a,a			;8c7d
	add a,a			;8c7e
	sub 070h		;8c7f
	neg		;8c81
	ld (hl),a			;8c83
	dec l			;8c84
	dec (hl)			;8c85   ; Uno menos
	ld a,(hl)			;8c86
	and 007h		;8c87   ; Los tres bits bajos: la fila le toca por turno
	ld hl,08ca2h		;8c89
	add a,l			;8c8c
	ld l,a			;8c8d
	jr nc,L_8C91		;8c8e
	inc h			;8c90
L_8C91:
	ld e,(hl)			;8c91
	ld d,000h		;8c92   ; La X a cero: estos entran por la IZQUIERDA
	call marca_o_no_al_siguiente		;8c94   ; Con su marca, si le toca
	ld a,005h		;8c97   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp saca_un_objeto		;8c99
monta_los_de_la_izquierda:		; Otros ocho, y el primero al cuadro siguiente
	ld (hl),008h		;8c9c
	inc l			;8c9e
	ld (hl),001h		;8c9f
	ret			;8ca1

; ----------------------------------------------------------------------
; DATOS tabla_A640: Ocho bytes que lee 0x8C89.
;   0x8ca2..0x8caa  (8 bytes)
DATA_tabla_A640:
	defb 008h,090h,008h,008h,090h,008h,090h,090h	; 8ca2  ........

; ======================================================================
; CODIGO 0x8caa..0x8eb1  (519 bytes)
; ======================================================================


suelta_los_cuatro_de_abajo:		; Cuatro bichos del tipo 6 por la fila 0x8F: los tres primeros por la derecha y el ultimo por la izquierda
	ld hl,0c96ah		;8caa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC96A: cuantos quedan de los cuatro
	ld a,(hl)			;8cad
	and a			;8cae
	jp z,monta_los_cuatro_de_abajo		;8caf
	inc l			;8cb2   ; 0xE96B: los cuadros hasta el siguiente
	dec (hl)			;8cb3
	ret nz			;8cb4
	ld a,(0c111h)		;8cb5   ; La dificultad por cuatro, restada de 0x60: la espera
	add a,a			;8cb8
	add a,a			;8cb9
	sub 060h		;8cba
	neg		;8cbc
	ld (hl),a			;8cbe
	dec l			;8cbf
	dec (hl)			;8cc0   ; Uno menos
	ld a,(hl)			;8cc1
	and 003h		;8cc2
	ld e,08fh		;8cc4   ; Todos por la fila 0x8F
	ld d,0f0h		;8cc6   ; Por la derecha...
	jp nz,L_8CCD		;8cc8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld d,000h		;8ccb   ; ...menos el ultimo, que entra por la izquierda
L_8CCD:
	call marca_o_no_al_siguiente		;8ccd   ; Con su marca, si le toca
	ld a,006h		;8cd0
	jp saca_un_objeto		;8cd2
monta_los_cuatro_de_abajo:		; Otros cuatro, y el primero al cuadro siguiente
	ld (hl),004h		;8cd5
	inc l			;8cd7
	ld (hl),001h		;8cd8
	ret			;8cda
suelta_los_ocho_mezclados:		; Ocho bichos: los cuatro primeros del tipo 5 por el lado contrario a la nave, y los cuatro ultimos del tipo 6 turnandose de lado
	ld hl,0c96ah		;8cdb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC96A: la misma cuenta que 0x8CAA
	ld a,(hl)			;8cde
	and a			;8cdf
	jp z,monta_los_ocho_mezclados		;8ce0
	inc l			;8ce3
	dec (hl)			;8ce4
	ret nz			;8ce5
	ld a,(0c111h)		;8ce6   ; La dificultad por cuatro, restada de 0x50
	add a,a			;8ce9
	add a,a			;8cea
	sub 050h		;8ceb
	neg		;8ced
	ld (hl),a			;8cef
	dec l			;8cf0
	dec (hl)			;8cf1
	ld a,(hl)			;8cf2
	cp 004h		;8cf3   ; Los cuatro primeros van por otro sitio
	jr nc,entra_por_el_lado_contrario		;8cf5
	bit 0,a		;8cf7   ; El bit 0 de la cuenta: un lado y el otro
	ld d,0f0h		;8cf9
	jr nz,L_8CFF		;8cfb
	ld d,000h		;8cfd
L_8CFF:
	ld e,090h		;8cff   ; Los del tipo 6, por la fila 0x90
	ld c,000h		;8d01
	ld a,006h		;8d03
	jp saca_un_objeto		;8d05
entra_por_el_lado_contrario:		; Mira por que mitad va la nave y suelta el bicho por la otra
	ld a,(0c204h)		;8d08   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC204: la fila de la nave
	cp 058h		;8d0b   ; Por encima de la mitad de la pantalla...
	ld e,090h		;8d0d
	jr c,L_8D13		;8d0f
	ld e,008h		;8d11   ; ...el bicho entra por arriba, y si no por abajo
L_8D13:
	ld d,000h		;8d13   ; Los del tipo 5, siempre por la izquierda
	ld c,000h		;8d15
	ld a,005h		;8d17
	jp saca_un_objeto		;8d19
monta_los_ocho_mezclados:		; Otros ocho, y el primero al cuadro siguiente
	ld (hl),008h		;8d1c
	inc l			;8d1e
	ld (hl),001h		;8d1f
	ret			;8d21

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
	ld hl,0c1a0h		;8d22   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC1A0: por que paso va el apagado
	ld a,(hl)			;8d25
	dec a			;8d26
	jr z,come_los_patrones		;8d27
	dec a			;8d29
	jr z,limpia_el_buffer		;8d2a
	dec a			;8d2c
	jp z,avisa_de_que_ya_esta		;8d2d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c1d0h)		;8d30   ; Si no suena ya otra cosa, el sonido 0x3E
	and a			;8d33
	ld a,03eh		;8d34
	call z,0ac00h		;8d36
	xor a			;8d39   ; 0xC1A3 a cero: aun no ha acabado
	ld (0c1a3h),a		;8d3a
	inc l			;8d3d   ; 0xC1A1 a cero: por la primera fila
	ld (hl),a			;8d3e
	inc l			;8d3f
	ld (hl),0f0h		;8d40   ; 0xC1A2: la mascara empieza en 0xF0
come_los_colores_de_fondo:		; Una pasada entera por la tabla de colores, de 0x40 en 0x40 filas
	ld a,(0c1a1h)		;8d42   ; 0xC1A1: por que fila va
	cp 040h		;8d45   ; El primer tercio no llega al 0x1000
	jr c,L_8D55		;8d47
	cp 080h		;8d49
	jr nc,L_8D4F		;8d4b
	ld a,044h		;8d4d
L_8D4F:
	ld de,01000h		;8d4f   ; El tercer tercio de colores
	call come_un_trozo		;8d52
L_8D55:
	ld de,00800h		;8d55   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El segundo...
	call trozo_con_la_mascara_de_ahora		;8d58
	ld de,00000h		;8d5b   ; ...y el primero
	call trozo_con_la_mascara_de_ahora		;8d5e
	ld hl,0c1a1h		;8d61
	ld a,(hl)			;8d64
	add a,040h		;8d65   ; 0x40 filas mas
	ld (hl),a			;8d67
	jr nz,come_los_colores_de_fondo		;8d68
	dec l			;8d6a
	inc (hl)			;8d6b   ; Dada la vuelta, el paso 1
	inc l			;8d6c
	inc l			;8d6d
	ld (hl),0feh		;8d6e   ; Y la mascara de patrones empieza en 0xFE
	ret			;8d70
come_los_patrones:		; La misma pasada, pero por la tabla de patrones y quitando un bit mas cada vuelta
	ld a,(0c1a1h)		;8d71   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp 040h		;8d74   ; Por debajo de la fila 0x40, solo dos tercios
	jr c,L_8D84		;8d76
	cp 080h		;8d78   ; Y la fila 0x44 se lleva menos bytes
	jr nc,L_8D7E		;8d7a
	ld a,044h		;8d7c
L_8D7E:
	ld de,03000h		;8d7e   ; El tercer tercio de patrones
	call come_un_trozo		;8d81
L_8D84:
	ld de,02800h		;8d84   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El segundo...
	call trozo_con_la_mascara_de_ahora		;8d87
	ld de,02000h		;8d8a   ; ...y el primero
	call trozo_con_la_mascara_de_ahora		;8d8d
	ld hl,0c1a1h		;8d90
	ld a,(hl)			;8d93
	add a,040h		;8d94
	ld (hl),a			;8d96
	ret nz			;8d97   ; Hasta dar la vuelta entera, nada
	inc l			;8d98
	ld a,(hl)			;8d99
	and a			;8d9a
	jr z,L_8DA0		;8d9b
	sla (hl)		;8d9d   ; Un bit menos en la mascara
	ret			;8d9f
L_8DA0:
	ld a,002h		;8da0   ; Con la mascara a cero ya esta todo negro: el paso 2
	ld (0c1a0h),a		;8da2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;8da5
limpia_el_buffer:		; Los 0x2C0 bytes de 0xCD00 a cero, y al paso 3
	ld hl,0cd00h		;8da6   ; 0xCD00 en adelante...
	ld de,0cd01h		;8da9
	ld bc,002bfh		;8dac   ; ...0x2C0 bytes a cero
	ld (hl),000h		;8daf
	ldir		;8db1
	ld a,003h		;8db3   ; Y el paso 3
	ld (0c1a0h),a		;8db5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;8db8
avisa_de_que_ya_esta:		; Cuando calla el sonido, 0xC1A3 se pone y el banco 2 da al jefe por muerto
	ld a,(0c012h)		;8db9   ; 0xC012: hasta que no calla el sonido, no
	and a			;8dbc
	ret nz			;8dbd
	ld a,001h		;8dbe   ; 0xC1A3 a uno: el banco 2 ya puede seguir
	ld (0c1a3h),a		;8dc0
	ret			;8dc3
trozo_con_la_mascara_de_ahora:		; Entra con la fila que toca en 0xC1A1
	ld a,(0c1a1h)		;8dc4
come_un_trozo:		; Baja 0x200 bytes de la VRAM a 0xCA00, les pasa la mascara y los vuelve a subir
	ld bc,00200h		;8dc7   ; Medio kilobyte de una vez
	cp 044h		;8dca   ; Dos filas se llevan menos: la 0x44...
	jr nz,L_8DD1		;8dcc
	ld bc,001e0h		;8dce
L_8DD1:
	cp 0c0h		;8dd1   ; ...y la 0xC0
	jr nz,L_8DD8		;8dd3
	ld bc,001b0h		;8dd5
L_8DD8:
	ld l,a			;8dd8   ; La fila por ocho: el byte donde empieza
	ld h,000h		;8dd9
	add hl,hl			;8ddb
	add hl,hl			;8ddc
	add hl,hl			;8ddd
	add hl,de			;8dde
	push hl			;8ddf
	ld de,0ca00h		;8de0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xCA00: el trozo se baja aqui
	push bc			;8de3
	call 0d3a9h		;8de4
	pop bc			;8de7
	push bc			;8de8
	ld hl,0ca00h		;8de9
	ld a,(0c1a2h)		;8dec   ; 0xC1A2: la mascara de esta vuelta
	ld e,a			;8def
	call pasa_la_mascara		;8df0
	pop bc			;8df3
	pop hl			;8df4
	ld de,0ca00h		;8df5
	jp L_49CF		;8df8   ; Y el trozo, mordido, vuelve a la VRAM
pasa_la_mascara:		; En el primer paso la mascara es la misma para todos los bytes; en los demas gira tres bits por byte
	ld a,(0c1a0h)		;8dfb
	and a			;8dfe
	jr nz,mascara_que_gira		;8dff
mascara_quieta:		; AND con la misma mascara byte a byte
	ld a,(hl)			;8e01   ; AND con la mascara, byte a byte
	and e			;8e02
	ld (hl),a			;8e03
	inc hl			;8e04
	dec bc			;8e05   ; Medio kilobyte
	ld a,b			;8e06
	or c			;8e07
	jr nz,mascara_quieta		;8e08
	ret			;8e0a
mascara_que_gira:		; Tres bits de giro por byte: el negro entra desmigado
	ld a,(hl)			;8e0b   ; La misma mascara, girada tres bits...
	and e			;8e0c
	ld (hl),a			;8e0d
	inc hl			;8e0e
	rrc e		;8e0f
	rrc e		;8e11
	rrc e		;8e13
	dec bc			;8e15   ; ...en cada byte del trozo
	ld a,b			;8e16
	or c			;8e17
	jr nz,mascara_que_gira		;8e18
	ret			;8e1a

; ----------------------------------------------------------------------
; CADA TIPO DE BICHO TIENE DOS RUTINAS, Y CASI TODAS ESTAN AQUI
; Un objeto se resume en un numero, su tipo, del 1 al 0x1F. Ese numero
; manda en dos tablas: la de p00:0x5DFD del cartucho, que dice quien lo mueve cada
; cuadro, y la de p01:0x6B46 del cartucho, que dice quien acaba de montarlo al nacer.
; De los treinta y un tipos, VEINTE tienen aqui al menos una de sus dos
; rutinas, y DIECISEIS las dos; por eso 0x8E1B..0xB537 del cartucho es el trozo de codigo
; mas largo del cartucho.
; ----------------------------------------------------------------------
L_8E1B:
	res 1,(ix+01bh)		;8e1b
	jp pon_la_velocidad_a_cero		;8e1f
remata_el_tipo_17:		; Igual, y el byte 23 a uno
	res 1,(ix+01bh)		;8e22
	ld (ix+017h),001h		;8e26
	jp pon_la_velocidad_a_cero		;8e2a
remata_el_tipo_18:		; Igual, y el byte 23 a ocho
	res 1,(ix+01bh)		;8e2d
	ld (ix+017h),008h		;8e31
	jp pon_la_velocidad_a_cero		;8e35
remata_el_tipo_19:		; Solo las velocidades a cero
	jp pon_la_velocidad_a_cero		;8e38   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
mueve_los_tipos_17_y_18:		; Se corren con el scroll y, al salirse, cortan la cadena de capsulas
	call se_corre_con_el_scroll_ocho		;8e3b
	ret nc			;8e3e
	jr L_8E7E		;8e3f
mueve_el_tipo_1A:		; Se corre con el scroll y, al agotarse su cuenta, se convierte en el tipo que lleva apuntado en el byte 24
	call se_corre_con_el_scroll_ocho		;8e41   ; Se corre con el scroll
	jp c,se_fue_sin_cobrarse		;8e44   ; Al salirse por el borde, por otro lado
	ld a,(ix+004h)		;8e47
	or a			;8e4a
	jp z,L_8E51		;8e4b
	dec (ix+004h)		;8e4e
L_8E51:
	dec (ix+002h)		;8e51   ; El byte 2: los cuadros que le quedan asi
	ret nz			;8e54
	ld a,(ix+018h)		;8e55   ; El byte 24 dice en que se convierte
	cp 016h		;8e58   ; Con el 0x16 no se convierte: se apaga
	jp z,apaga_el_objeto		;8e5a
	dec (ix+017h)		;8e5d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y el byte 23 cuenta las veces que puede
	jp z,apaga_el_objeto		;8e60
	ld (ix+000h),a		;8e63   ; El tipo nuevo, en su sitio
	ld (ix+00bh),001h		;8e66   ; El byte 11 a uno: se dibuja con caracteres
	ld (ix+00ch),038h		;8e6a   ; Y el caracter 0x38
	set 0,(ix+01bh)		;8e6e
	ld a,(ix+019h)		;8e72   ; El byte 25 recarga la cuenta
	ld (ix+004h),a		;8e75
	ret			;8e78
se_fue_sin_cobrarse:		; Al irse por el borde, la cadena de capsulas vuelve a empezar
	ld a,(ix+017h)		;8e79
	dec a			;8e7c
	ret z			;8e7d
L_8E7E:
	xor a			;8e7e
	ld (0c128h),a		;8e7f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC128 a cero: la capsula siguiente vuelve a pagar un punto
	ret			;8e82
remata_el_tipo_3:		; Baja cuatro, va dos a la izquierda y se le curva la trayectoria
	ld de,00400h		;8e83   ; Cuatro puntos por cuadro hacia abajo
	call pon_la_velocidad_vertical		;8e86
	call pon_la_aceleracion_horizontal		;8e89   ; Y esa misma cifra, de aceleracion horizontal
	ld de,0fe00h		;8e8c   ; Dos a la izquierda
	call pon_la_velocidad_horizontal		;8e8f
	ld de,0ff80h		;8e92   ; Con medio punto de aceleracion vertical
	jp pon_la_aceleracion_vertical		;8e95
mueve_el_tipo_3:		; Dispara, cambia de dibujo y se va curvando hasta que la velocidad iguala a la aceleracion
	call dispara_sin_apuntar		;8e98   ; Dispara sin apuntar
	call anima_el_tipo_3		;8e9b   ; Cambia de dibujo
	call suma_la_aceleracion_vertical		;8e9e   ; Y la curva: aceleracion mas velocidad
	call compara_velocidad_y_aceleracion		;8ea1
	call z,pon_la_aceleracion_al_reves		;8ea4
	ret			;8ea7
anima_el_tipo_3:		; Ocho dibujos, uno cada ocho cuadros, en ida y vuelta
	ld bc,00708h		;8ea8
	ld hl,08eb1h		;8eab
	jp anima_en_redondo		;8eae

; ----------------------------------------------------------------------
; DATOS tabla_A84F: Ocho bytes que lee 0xA849 del cartucho: una ida y vuelta
;   (0x8C, 0x90, 0x94, 0x98, 0x9C, 0x98, 0x94, 0x90).
;   0x8eb1..0x8eb9  (8 bytes)
DATA_tabla_A84F:
	defb 08ch,090h,094h,098h,09ch,098h,094h,090h	; 8eb1  ........

; ======================================================================
; CODIGO 0x8eb9..0x8f95  (220 bytes)
; ======================================================================


remata_el_tipo_4:		; Sin velocidad vertical y punto y medio a la izquierda
	ld de,00000h		;8eb9
	call pon_la_velocidad_vertical		;8ebc
	ld de,0fe80h		;8ebf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp pon_la_velocidad_horizontal		;8ec2
mueve_el_tipo_4:		; Se pone a la altura de la nave y se inclina hacia donde va
	call dispara_sin_apuntar		;8ec5
	ld a,(0c204h)		;8ec8   ; La fila de la nave menos la suya
	sub (ix+004h)		;8ecb
	push af			;8ece
	add a,003h		;8ecf
	cp 007h		;8ed1   ; A menos de siete ya esta en su fila
	jr c,L_8EEC		;8ed3
	pop af			;8ed5
	jr c,L_8EE2		;8ed6
	ld a,0b8h		;8ed8   ; La nave por debajo: dibujo 0xB8 y punto y medio hacia abajo
	ld de,0fe80h		;8eda
	ld bc,00180h		;8edd
	jr L_8F00		;8ee0
L_8EE2:
	ld a,0b4h		;8ee2   ; Por encima: dibujo 0xB4 y punto y medio hacia arriba
	ld de,0fe80h		;8ee4
	ld bc,0fe80h		;8ee7
	jr L_8F00		;8eea
L_8EEC:
	pop af			;8eec
	ld a,(0c206h)		;8eed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | En su fila ya: se mira la columna
	sub (ix+006h)		;8ef0
	ld de,0fd00h		;8ef3   ; Con la nave por delante, tres puntos a la izquierda
	jr c,L_8EFB		;8ef6
	ld de,0fe80h		;8ef8   ; Y si no, punto y medio
L_8EFB:
	ld bc,00000h		;8efb   ; Sin velocidad vertical: dibujo 0xB0
	ld a,0b0h		;8efe
L_8F00:
	ld (ix+00ch),a		;8f00   ; El dibujo elegido, al byte 12
	call pon_la_velocidad_horizontal		;8f03
	ld d,b			;8f06   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld e,c			;8f07
	jp pon_la_velocidad_vertical		;8f08
remata_el_tipo_2:		; Quieto y cuatro puntos a la izquierda
	call pon_la_velocidad_a_cero		;8f0b
	ld de,0fc00h		;8f0e
	jp pon_la_velocidad_horizontal		;8f11
mueve_el_tipo_2:		; Los cuatro pasos de la vuelta: hasta 0x81, atras hasta 0x9F, hasta 0x51, y de frente al ponerse a la altura de la nave
	ld a,(0c111h)		;8f14   ; De la dificultad 8 en adelante, ademas dispara
	cp 008h		;8f17
	call nc,dispara_sin_apuntar		;8f19
	call anima_el_tipo_2		;8f1c   ; Cuatro dibujos, uno cada cuatro cuadros
	ld a,(ix+001h)		;8f1f   ; El byte 1: por que paso va
	dec a			;8f22
	jr z,vuelve_hasta_la_columna_9F		;8f23
	dec a			;8f25
	jr z,otra_vez_hasta_la_51		;8f26
	dec a			;8f28
	jr z,ya_esta_a_la_altura_de_la_nave		;8f29
	dec a			;8f2b
	ret z			;8f2c
	ld bc,0817fh		;8f2d   ; El tope del paso 0: 0x81 arriba y 0x7F abajo
L_8F30:
	ld a,(ix+004h)		;8f30   ; Por encima de la fila 0x50...
	cp 050h		;8f33
	jr c,L_8F38		;8f35
	ld b,c			;8f37   ; ...y por debajo, el otro tope
L_8F38:
	ld a,(ix+006h)		;8f38   ; Hasta llegar al tope, de frente
	cp b			;8f3b
	ret nc			;8f3c
	inc (ix+001h)		;8f3d
	ld de,00400h		;8f40   ; Cuatro hacia abajo si va por arriba...
	ld a,(ix+004h)		;8f43
	cp 050h		;8f46
	jr c,L_8F4D		;8f48
	ld de,0fc00h		;8f4a   ; ...o cuatro hacia arriba si va por abajo
L_8F4D:
	call pon_la_velocidad_vertical		;8f4d
	ld de,00400h		;8f50   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y cuatro a la derecha: se vuelve
	jp pon_la_velocidad_horizontal		;8f53
vuelve_hasta_la_columna_9F:		; Al llegar a la 0x9F cuadra la fila a ocho y vuelve a tirar hacia la izquierda
	ld a,(ix+006h)		;8f56
	cp 09fh		;8f59
	ret c			;8f5b
	ld a,(ix+004h)		;8f5c   ; La fila, cuadrada a ocho
	and 0f8h		;8f5f
	ld (ix+004h),a		;8f61
	inc (ix+001h)		;8f64
	jp remata_el_tipo_2		;8f67
otra_vez_hasta_la_51:		; El mismo paso, con el tope en 0x51
	ld bc,0514fh		;8f6a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp L_8F30		;8f6d
ya_esta_a_la_altura_de_la_nave:		; A menos de nueve de su fila deja de subir y bajar y sigue de frente
	ld a,(0c204h)		;8f70   ; La fila de la nave menos la suya
	sub (ix+004h)		;8f73
	add a,004h		;8f76
	cp 009h		;8f78
	ret nc			;8f7a
	inc (ix+001h)		;8f7b
	ld a,(ix+004h)		;8f7e
	and 0f8h		;8f81
	ld (ix+004h),a		;8f83
	xor a			;8f86   ; Sin velocidad vertical
	ld d,a			;8f87
	ld e,a			;8f88
	jp pon_la_velocidad_vertical		;8f89
anima_el_tipo_2:		; Cuatro dibujos, uno cada cuatro cuadros
	ld bc,00304h		;8f8c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,08f95h		;8f8f
	jp anima_en_redondo		;8f92

; ----------------------------------------------------------------------
; DATOS tabla_A933: Cuatro bytes (0, 1, 2, 3) que lee 0xA92D del cartucho.
;   0x8f95..0x8f99  (4 bytes)
DATA_tabla_A933:
	defb 000h,001h,002h,003h	; 8f95

; ======================================================================
; CODIGO 0x8f99..0x9032  (153 bytes)
; ======================================================================


remata_el_tipo_6:		; Sale disparado hacia arriba y hacia el centro de la pantalla, con 0x78 cuadros de cuerda
	ld (ix+01ch),078h		;8f99   ; El byte 28: 0x78 cuadros de cuerda
	ld de,00060h		;8f9d   ; 0x60 de aceleracion vertical...
	call pon_la_aceleracion_vertical		;8fa0
	ld de,0fa00h		;8fa3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | ...contra seis puntos por cuadro hacia arriba
	call pon_la_velocidad_vertical		;8fa6
	call L_7B84		;8fa9
	ld de,0fe00h		;8fac
	bit 7,(ix+006h)		;8faf   ; Por la mitad derecha, dos puntos a la izquierda...
	jp nz,pon_la_velocidad_horizontal		;8fb3
	ld de,00200h		;8fb6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...y por la izquierda, dos a la derecha
	jp pon_la_velocidad_horizontal		;8fb9
mueve_el_tipo_6:		; Sube hasta que se le acaba la cuerda o encuentra suelo, y entonces se lanza hacia la columna de la nave
	call dispara_sin_apuntar		;8fbc   ; Dispara sin apuntar
	call anima_el_tipo_6		;8fbf   ; Cuatro dibujos, uno cada cuatro cuadros
	ld a,(ix+001h)		;8fc2   ; El byte 1: por que paso va
	dec a			;8fc5
	jr z,paso_1_del_tipo_6		;8fc6
	jp p,paso_2_del_tipo_6		;8fc8
	dec (ix+01ch)		;8fcb   ; Se le acaba la cuerda...
	jr z,pasa_de_paso		;8fce
	call le_toca_moverse		;8fd0   ; ...o le toca moverse
	jr c,pasa_de_paso		;8fd3
L_8FD5:
	call tiene_suelo_debajo		;8fd5
	jp nc,suma_la_aceleracion_vertical		;8fd8
	ld de,00200h		;8fdb   ; Dos puntos hacia la columna de la nave
	ld a,(0c206h)		;8fde   ; 0xC206: la columna de la nave
	sub (ix+006h)		;8fe1
	jr nc,L_8FE9		;8fe4
	ld de,0fe00h		;8fe6
L_8FE9:
	call pon_la_velocidad_horizontal		;8fe9
	jp pon_la_velocidad_horizontal_desde_la_aceleracion		;8fec   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
pasa_de_paso:		; Un paso mas y a seguir
	inc (ix+001h)		;8fef
	jp L_8FD5		;8ff2
paso_1_del_tipo_6:		; Al pillar suelo, dos puntos a la izquierda y a plantarse
	call tiene_suelo_debajo		;8ff5   ; Con suelo debajo, se planta
	jp nc,suma_la_aceleracion_vertical		;8ff8
	inc (ix+001h)		;8ffb
	ld de,0fe00h		;8ffe   ; Dos puntos a la izquierda
	call pon_la_velocidad_horizontal		;9001
	jp pon_la_velocidad_horizontal_desde_la_aceleracion		;9004
paso_2_del_tipo_6:		; Ya solo se deja llevar por la aceleracion
	call tiene_suelo_debajo		;9007   ; Ya solo se deja llevar
	jp nc,suma_la_aceleracion_vertical		;900a
	jp pon_la_velocidad_horizontal_desde_la_aceleracion		;900d
tiene_suelo_debajo:		; Subiendo no; bajando, y entre las filas 0x58 y 0x9F, mira si el mapa tiene pared 0x10 mas abajo
	ld a,(ix+008h)		;9010   ; El byte 8: subiendo, no hay nada que mirar
	or a			;9013
	ret m			;9014
	ld a,(ix+004h)		;9015   ; Por encima de la fila 0x58 tampoco...
	cp 058h		;9018
	ccf			;901a
	ret nc			;901b
	cp 09fh		;901c   ; ...ni por debajo de la 0x9F
	ccf			;901e
	ret c			;901f
	add a,010h		;9020   ; 0x10 mas abajo: ahi se mira el mapa
	ld l,a			;9022
	ld h,(ix+006h)		;9023
	jp choca_con_el_mapa_3		;9026
anima_el_tipo_6:		; Cuatro dibujos, uno cada cuatro cuadros
	ld bc,00304h		;9029   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,09032h		;902c
	jp anima_en_redondo		;902f

; ----------------------------------------------------------------------
; DATOS tabla_A9D0: Cuatro bytes (0xA0, 0xA4, 0xA8, 0xAC) que lee 0xA9CA del
;   cartucho.
;   0x9032..0x9036  (4 bytes)
DATA_tabla_A9D0:
	defb 0a0h,0a4h,0a8h,0ach	; 9032

; ======================================================================
; CODIGO 0x9036..0x91ba  (388 bytes)
; ======================================================================


remata_el_tipo_5:		; Segun caiga por arriba o por abajo, un dibujo u otro, y dos puntos a la derecha
	ld a,(ix+004h)		;9036   ; El bit 7 de la fila: por que mitad entra
	or a			;9039
L_903A:
	ld b,000h		;903a   ; Por arriba, el dibujo 0xF8...
	ld c,0f8h		;903c
	jp p,L_9044		;903e
	inc b			;9041   ; ...y por abajo, el 0xE8
	ld c,0e8h		;9042
L_9044:
	ld (ix+013h),b		;9044   ; El byte 19 se apunta por donde entro
	ld (ix+00ch),c		;9047
	ld (ix+01ch),00ah		;904a   ; Diez cuadros de cuerda
	call cuanto_anda_este		;904e
	ld de,00000h		;9051   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sin velocidad vertical
	call pon_la_velocidad_vertical		;9054
	ld de,00200h		;9057   ; Y dos puntos a la derecha
	jp pon_la_velocidad_horizontal		;905a
mueve_el_tipo_5:		; Anda pegado al terreno hasta que se le acaba la cuenta; entonces se planta, dispara y se va
	ld a,(ix+001h)		;905d   ; El byte 1: por que paso va
	dec a			;9060
	jr z,el_tipo_5_esta_plantado		;9061
	jp p,el_tipo_5_ya_se_va		;9063
	call le_toca_moverse		;9066   ; Si le toca moverse, se larga
	jr c,el_tipo_5_se_larga		;9069
	dec (ix+002h)		;906b   ; El byte 2: los cuadros que le quedan andando
	jr z,el_tipo_5_se_planta		;906e
	call un_escalon_por_cuadro		;9070   ; Un escalon de terreno por cuadro
	jp anima_el_tipo_5		;9073   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
el_tipo_5_se_planta:		; Se encaja del todo en el terreno, se queda 0x5A cuadros y deja de avanzar
	inc (ix+001h)		;9076
	ld (ix+002h),05ah		;9079   ; 0x5A cuadros plantado
	call mira_hacia_la_nave		;907d
	call encajate_del_todo		;9080   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call cuando_vuelve_a_disparar		;9083
	ld de,00000h		;9086   ; Sin velocidad horizontal: quieto
	jp pon_la_velocidad_horizontal		;9089
el_tipo_5_se_larga:		; Paso 2 y dos puntos a la izquierda
	ld (ix+001h),002h		;908c
	ld de,0fe00h		;9090
	jp pon_la_velocidad_horizontal		;9093
el_tipo_5_esta_plantado:		; Aguanta los 0x5A cuadros y luego echa a andar hacia la columna de la nave
	call le_toca_moverse		;9096   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr c,el_tipo_5_se_larga		;9099
	dec (ix+002h)		;909b   ; Los cuadros que le quedan plantado
	jr z,L_90A6		;909e
	call dispara_si_la_nave_le_cae_en_el_arco		;90a0
	jp se_corre_con_el_scroll_ocho		;90a3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_90A6:
	dec (ix+001h)		;90a6   ; Se vuelve al paso de andar
	call cuanto_anda_este		;90a9
	ld a,(0c206h)		;90ac   ; 0xC206: la columna de la nave
	cp (ix+006h)		;90af
	ld de,00200h		;90b2   ; Dos puntos hacia ese lado
	jr nc,L_90BA		;90b5
	ld de,0fe00h		;90b7
L_90BA:
	jp pon_la_velocidad_horizontal		;90ba
el_tipo_5_ya_se_va:		; Sigue pegado al terreno mientras se aleja
	call anima_el_tipo_5		;90bd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr un_escalon_por_cuadro		;90c0
encajate_del_todo:		; 0xC969 a uno: se busca el terreno hasta encajar en el mismo cuadro
	ld a,001h		;90c2
	jr L_90C7		;90c4
un_escalon_por_cuadro:		; 0xC969 a cero: solo un escalon de ocho puntos por cuadro
	xor a			;90c6
L_90C7:
	ld (0c969h),a		;90c7   ; DISCO: al gancho en vez de `ld (0e969h),a`
	bit 0,(ix+013h)		;90ca   ; El bit 0 del byte 19: si entro por arriba anda por el suelo, y si no, por el techo
	jr z,busca_el_techo		;90ce
busca_el_suelo:		; Mira el mapa 0x10 por debajo: sin pared baja ocho, y con pared sube hasta encajar
	ld h,(ix+006h)		;90d0   ; 0x10 por debajo de sus pies
	ld a,(ix+004h)		;90d3
	add a,010h		;90d6
	ld l,a			;90d8
	call choca_con_el_mapa_3		;90d9   ; Ahi se le pregunta al mapa
	jr nc,baja_hasta_el_suelo		;90dc
sube_hasta_encajar:		; Con pared ocho puntos mas abajo, se sube ocho
	ld h,(ix+006h)		;90de
	ld a,(ix+004h)		;90e1
	add a,008h		;90e4   ; Ocho por debajo
	ld l,a			;90e6
	call choca_con_el_mapa_3		;90e7
	ret nc			;90ea
	ld a,(ix+004h)		;90eb
	sub 008h		;90ee   ; Ocho puntos mas arriba
	ld (ix+004h),a		;90f0
	ld a,(0c969h)		;90f3   ; DISCO: al gancho en vez de `ld a,(0e969h)` | Con 0xC969 a cero, solo un escalon por cuadro
	or a			;90f6
	ret z			;90f7
	jr sube_hasta_encajar		;90f8
baja_hasta_el_suelo:		; Sin nada debajo, baja de ocho en ocho hasta la fila 0x90
	ld a,(ix+004h)		;90fa
	cp 090h		;90fd   ; Por debajo de la fila 0x90 ya no
	ret nc			;90ff
	add a,008h		;9100
	ld (ix+004h),a		;9102
	ld a,(0c969h)		;9105   ; DISCO: al gancho en vez de `ld a,(0e969h)`
	or a			;9108
	ret z			;9109
	jr busca_el_suelo		;910a
busca_el_techo:		; El mismo baile, pero al reves: se pega por arriba
	ld h,(ix+006h)		;910c
	ld l,(ix+004h)		;910f
	call choca_con_el_mapa_3		;9112   ; Ahi se le pregunta al mapa
	jr nc,sube_hasta_el_techo		;9115
	ld a,(ix+004h)		;9117
	add a,008h		;911a   ; Sin techo donde esta, baja ocho
	ld (ix+004h),a		;911c
	ld a,(0c969h)		;911f   ; DISCO: al gancho en vez de `ld a,(0e969h)`
	or a			;9122
	ret z			;9123
	jr busca_el_techo		;9124
sube_hasta_el_techo:		; Mientras haya sitio ocho mas arriba, sube, y no pasa de la fila 9
	ld h,(ix+006h)		;9126   ; Ocho puntos por encima
	ld a,(ix+004h)		;9129
	sub 008h		;912c
	ld l,a			;912e
	call choca_con_el_mapa_3		;912f   ; Ahi se le pregunta al mapa
	ret c			;9132
	ld a,(ix+004h)		;9133
	cp 009h		;9136   ; Por encima de la fila 9 ya no
	ret c			;9138
	ld a,(ix+004h)		;9139
	sub 008h		;913c   ; Ocho puntos mas arriba
	ld (ix+004h),a		;913e
	ld a,(0c969h)		;9141   ; DISCO: al gancho en vez de `ld a,(0e969h)`
	or a			;9144
	ret z			;9145
	jr sube_hasta_el_techo		;9146
cuanto_anda_este:		; Entre 0x2D y 0x4C cuadros andando, echados a suertes con el registro R
	ld a,r		;9148   ; El registro R, la moneda al aire del cartucho
	and 01fh		;914a
	add a,02dh		;914c
	ld (ix+002h),a		;914e
	ret			;9151
cuando_vuelve_a_disparar:		; 0x3C cuadros menos el doble de la dificultad
	ld a,(0c111h)		;9152   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La dificultad por dos...
	add a,a			;9155
	sub 03ch		;9156   ; ...restada de 0x3C
	neg		;9158
	ld (ix+010h),a		;915a
	ret			;915d
dispara_si_la_nave_le_cae_en_el_arco:		; Al agotarse la espera mide el angulo hasta la nave y solo dispara si la tiene delante
	dec (ix+010h)		;915e   ; El byte 16: los cuadros hasta el disparo
	ret nz			;9161
	call cuando_vuelve_a_disparar		;9162   ; Recargada la espera
	call mira_hacia_la_nave		;9165   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y el dibujo, hacia donde este la nave
	bit 0,(ix+013h)		;9168   ; El bit 0 del byte 19: si anda por el suelo...
	jr z,L_9177		;916c
	ld a,(0c204h)		;916e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...la nave tiene que quedarle por encima
	cp (ix+004h)		;9171
	ret nc			;9174
	jr L_917E		;9175
L_9177:
	ld a,(0c204h)		;9177   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y si anda por el techo, por debajo
	cp (ix+004h)		;917a
	ret c			;917d
L_917E:
	ld e,(ix+004h)		;917e
	ld d,(ix+006h)		;9181
	call mide_la_distancia_a_la_nave		;9184   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | De ahi sale el angulo hasta la nave, en 0xCC18
	ld a,(0cc18h)		;9187
	cp 080h		;918a   ; Doblado a media vuelta...
	jr c,L_9190		;918c
	neg		;918e
L_9190:
	cp 040h		;9190   ; ...y a un cuarto
	jr c,L_9196		;9192
	sub 040h		;9194
L_9196:
	sub 008h		;9196   ; Solo dispara si le cae dentro de 0x30
	cp 030h		;9198
	ret nc			;919a
	jp L_7888		;919b
anima_el_tipo_5:		; Dos dibujos, uno cada cuatro cuadros; el par sale de si sube o baja y de si anda por el suelo o por el techo
	ld a,(ix+00ah)		;919e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El byte 10: subiendo o bajando
	or a			;91a1
	ld hl,091bah		;91a2
	jp p,L_91AA		;91a5
	inc hl			;91a8
	inc hl			;91a9
L_91AA:
	bit 0,(ix+013h)		;91aa   ; Y por el suelo o por el techo: cuatro pares en total
	jr z,L_91B4		;91ae
	ld bc,00004h		;91b0
	add hl,bc			;91b3
L_91B4:
	ld bc,00302h		;91b4   ; Dos dibujos, uno cada cuatro cuadros
	jp anima_en_redondo		;91b7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)

; ----------------------------------------------------------------------
; DATOS tabla_AB58: Ocho bytes que lee 0xAB40 del cartucho.
;   0x91ba..0x91c2  (8 bytes)
DATA_tabla_AB58:
	defb 0f4h,0f8h,0d0h,0d4h,0e8h,0ech,0dch,0e0h	; 91ba  ........

; ======================================================================
; CODIGO 0x91c2..0x9235  (115 bytes)
; ======================================================================


mira_hacia_la_nave:		; El dibujo cambia segun la nave le quede a un lado o al otro
	bit 0,(ix+013h)		;91c2   ; El bit 0 del byte 19: suelo o techo
	jr z,L_91D8		;91c6
	ld b,0f0h		;91c8   ; Andando por el suelo, el 0xF0...
	ld a,(0c206h)		;91ca   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp (ix+006h)		;91cd
	jr nc,L_91D4		;91d0
	ld b,0e4h		;91d2   ; ...o el 0xE4 si la nave va por delante
L_91D4:
	ld (ix+00ch),b		;91d4
	ret			;91d7
L_91D8:
	ld b,0fch		;91d8   ; Y por el techo, el 0xFC...
	ld a,(0c206h)		;91da   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	cp (ix+006h)		;91dd
	jr nc,L_91E4		;91e0
	ld b,0d8h		;91e2   ; ...o el 0xD8
L_91E4:
	ld (ix+00ch),b		;91e4
	ret			;91e7

; ----------------------------------------------------------------------
; LA LLUVIA DE PIEDRAS
; Un cronometro de 0x384 cuadros -quince segundos- durante el cual cada
; pocos cuadros cae una piedra del tipo 8. De donde sale cada una lo echa
; a suertes el registro R entre las dieciseis posiciones de 0x9235, y cada
; cuanto cae lo manda la dificultad: 0x14 cuadros menos 0xE111. Al agotarse
; el cronometro se llama a p01:0x7D64 del cartucho y la fase sigue.
; ----------------------------------------------------------------------
arranca_la_lluvia:		; El cronometro a 0x384 cuadros y la cadencia a 0x14 menos la dificultad
	ld hl,0c970h		;91e8   ; DISCO: al gancho en vez de `ld hl,0e970h` | 0xC970: el cronometro, 0x384 cuadros
	ld bc,00384h		;91eb
	ld (hl),c			;91ee
	inc l			;91ef
	ld (hl),b			;91f0
	ld a,001h		;91f1   ; 0xC972 a uno: la lluvia esta en marcha
	inc l			;91f3
	ld (hl),a			;91f4
	inc l			;91f5
	ld a,(0c111h)		;91f6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0x14 menos la dificultad: los cuadros entre piedra y piedra
	sub 014h		;91f9
	neg		;91fb
	inc l			;91fd
	ld hl,0c974h		;91fe
	ld (hl),a			;9201
	inc l			;9202
	ld (hl),a			;9203
	ret			;9204
cae_una_piedra:		; Baja el cronometro y, cada pocos cuadros, suelta una piedra por una de las dieciseis puertas de 0x9235
	ld a,(0c1c0h)		;9205   ; Con la pantalla parada, no
	and a			;9208
	ret nz			;9209
	ld a,(0c972h)		;920a   ; 0xC972: solo si la lluvia esta en marcha
	or a			;920d
	ret z			;920e
	ld hl,(0c970h)		;920f   ; Un cuadro menos de lluvia
	dec hl			;9212
	ld (0c970h),hl		;9213
	ld a,l			;9216
	or h			;9217
	jp z,marca_que_el_jefe_murio		;9218   ; Agotado el cronometro, la fase sigue
	ld hl,0c974h		;921b   ; 0xC974: los cuadros hasta la piedra siguiente
	dec (hl)			;921e
	ret nz			;921f
	inc l			;9220
	ld a,(hl)			;9221   ; Recargados desde 0xE975
	dec l			;9222
	ld (hl),a			;9223
	ld a,r		;9224   ; El registro R elige una de las dieciseis puertas
	and 00fh		;9226
	ld hl,09235h		;9228
	call dame_palabra		;922b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_922E:
	ld c,000h		;922e
	ld a,008h		;9230   ; El tipo 8: la piedra
	jp saca_un_objeto		;9232

; ----------------------------------------------------------------------
; DATOS tabla_ABD3: Treinta y dos bytes que lee 0x9228, en parejas.
;   0x9235..0x9255  (32 bytes)
DATA_tabla_ABD3:
	defb 008h,010h	; 9235
	defb 098h,010h	; 9237
	defb 020h,030h	; 9239
	defb 048h,030h	; 923b
	defb 070h,048h	; 923d
	defb 048h,060h	; 923f
	defb 030h,080h	; 9241
	defb 098h,080h	; 9243
	defb 008h,090h	; 9245
	defb 028h,0a8h	; 9247
	defb 080h,0a8h	; 9249
	defb 018h,0c0h	; 924b
	defb 060h,0c0h	; 924d
	defb 008h,0d8h	; 924f
	defb 008h,0f0h	; 9251
	defb 098h,0f0h	; 9253

; ======================================================================
; CODIGO 0x9255..0x92e0  (139 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LAS PAREDES DE PIEDRAS DE LAS FASES 2 Y 8
; Aqui no hay guion de tiempo: hay una lista de DISTANCIAS. Cada paso con
; columna nueva se recorre la lista de la fase -0x92E5 para la segunda y
; 0x92F1 para la octava- y se compara cada distancia con la recorrida; al
; caer justo, se suelta una pared de cinco piedras (tres en la octava) por
; una columna o por la otra, una por cuadro. El bit 7 de la distancia, que
; se aparta antes de comparar, es el que dice por que lado entran.
; ----------------------------------------------------------------------
mira_si_toca_pared:		; Compara la distancia recorrida con la lista de la fase y, al coincidir, monta una pared de piedras
	ld a,(0c978h)		;9255   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC978: con una pared en marcha, a soltarla
	or a			;9258
	jp nz,suelta_la_pared		;9259
	ld a,(0c100h)		;925c   ; Solo en los pasos con columna nueva
	or a			;925f
	ret z			;9260
	ld a,(0c061h)		;9261   ; La fase segunda tiene su lista...
	cp 002h		;9264
	jp z,L_9275		;9266
	cp 008h		;9269   ; ...y la octava la suya; las demas no llevan
	ret nz			;926b
	ld hl,092f1h		;926c   ; Diecisiete distancias, y las paredes de tres
	ld bc,01101h		;926f
	jp L_927B		;9272
L_9275:
	ld hl,092e5h		;9275   ; Seis distancias, y las paredes de cinco
	ld bc,00600h		;9278
L_927B:
	ld (0cc00h),hl		;927b   ; La lista y la cuenta, aparcadas en 0xCC00
	ld (0cc02h),bc		;927e
recorre_las_distancias:		; Una por una, contra la distancia recorrida
	push bc			;9282
	ld a,(0cc03h)		;9283   ; De la cuenta sale el indice
	sub b			;9286
	ld hl,(0cc00h)		;9287
	call dame_palabra		;928a   ; La palabra que toca de la lista
	ld a,d			;928d
	exx			;928e   ; El byte alto se guarda entero...
	ld d,a			;928f
	exx			;9290
	and 07fh		;9291   ; ...y se compara sin su bit 7
	ld d,a			;9293
	ld hl,(0c063h)		;9294   ; DISCO: 52 bytes distintos del cartucho, con bytes de mas o de menos (tras recorre_las_distancias) | DCOMPR contra la distancia recorrida
	call 0d360h		;9297
	pop bc			;929a
	jp z,monta_la_pared		;929b   ; Justo esta: pared
	djnz recorre_las_distancias		;929e
	ret			;92a0
monta_la_pared:		; El bit 7 de la distancia elige la columna, y la fase cuantas piedras trae
	exx			;92a1
	rl d		;92a2   ; El bit 7 apartado antes: por que lado entran
	ld a,0c0h		;92a4   ; La columna 0xC0...
	jp nc,L_92AB		;92a6
	ld a,040h		;92a9   ; ...o la 0x40
L_92AB:
	ld (0c97ah),a		;92ab   ; 0xC97A: por ahi caen todas
	ld hl,00501h		;92ae   ; Cinco piedras, una por cuadro...
	ld a,(0cc02h)		;92b1
	or a			;92b4
	jp z,L_92BB		;92b5
	ld hl,00302h		;92b8   ; ...o tres de dos en dos cuadros
L_92BB:
	ld (0c978h),hl		;92bb
	ret			;92be
suelta_la_pared:		; Una piedra por cuadro, cada una en su fila, hasta agotar la cuenta
	ld hl,l92dfh		;92bf   ; La base de la tabla cae sobre el `ret` de aqui al lado: nunca se lee, porque el indice nunca vale cero
	dec a			;92c2
	jp z,L_92C7		;92c3
	inc hl			;92c6
L_92C7:
	ld a,(0c979h)		;92c7   ; 0xC979: cual toca
	add a,l			;92ca
	ld l,a			;92cb
	jr nc,L_92CF		;92cc
	inc h			;92ce
L_92CF:
	ld e,(hl)			;92cf
	ld a,(0c97ah)		;92d0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Todas por la misma columna
	ld d,a			;92d3
	call L_922E		;92d4   ; El tipo 8: la piedra
	ld hl,0c979h		;92d7
	dec (hl)			;92da   ; Una menos
	ret nz			;92db
	dec l			;92dc
	ld (hl),000h		;92dd   ; Y con la ultima, la pared se acaba
L_92DF:
	ret			;92df

; ----------------------------------------------------------------------
; DATOS tabla_AC7B (tramo): Seis bytes que lee 0xAC5B del cartucho con la base
;   0x92DF.
;   0x92e0..0x92e5  (5 bytes)  de 0x92df..0x92e5 (6 bytes)
DATA_tabla_AC7B_92E0:
	defb 08ch,06ch,04ch,02ch,00ch	; 92e0

; ----------------------------------------------------------------------
; DATOS tabla_AC81: Doce bytes que lee 0xAC13 del cartucho.
;   0x92e5..0x92f1  (12 bytes)
DATA_tabla_AC81:
	defb 044h,001h	; 92e5
	defb 04ch,001h	; 92e7
	defb 070h,001h	; 92e9
	defb 078h,001h	; 92eb
	defb 080h,001h	; 92ed
	defb 088h,001h	; 92ef

; ----------------------------------------------------------------------
; DATOS tabla_AC8D: Treinta y cuatro bytes que lee 0xAC0A del cartucho, en
;   parejas.
;   0x92f1..0x9313  (34 bytes)
DATA_tabla_AC8D:
	defb 088h,000h	; 92f1
	defb 090h,000h	; 92f3
	defb 0c8h,000h	; 92f5
	defb 0d0h,000h	; 92f7
	defb 004h,001h	; 92f9
	defb 01ch,001h	; 92fb
	defb 024h,001h	; 92fd
	defb 050h,001h	; 92ff
	defb 058h,001h	; 9301
	defb 060h,001h	; 9303
	defb 062h,081h	; 9305
	defb 068h,001h	; 9307
	defb 06ah,081h	; 9309
	defb 070h,001h	; 930b
	defb 072h,081h	; 930d
	defb 078h,001h	; 930f
	defb 07ah,081h	; 9311

; ======================================================================
; CODIGO 0x9313..0x937c  (105 bytes)
; ======================================================================


remata_el_tipo_8:		; Contadores a cero, diez cuadros en el byte 2 y quieta
	xor a			;9313
	ld (ix+01bh),a		;9314
	ld (ix+01dh),a		;9317
	ld (ix+002h),00ah		;931a   ; Diez cuadros
	jp pon_la_velocidad_a_cero		;931e
mueve_el_tipo_8:		; La piedra crece en tres pasos de diez cuadros y, ya crecida, se queda quieta disparando
	ld a,(ix+001h)		;9321   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El byte 1: si ya ha crecido
	or a			;9324
	jr nz,la_piedra_dispara		;9325
	call se_corre_con_el_scroll_ocho		;9327   ; Mientras crece se corre con el scroll
	dec (ix+002h)		;932a   ; Diez cuadros por paso
	ret nz			;932d
	inc (ix+01dh)		;932e   ; Un paso mas de los tres
	ld a,(ix+01dh)		;9331
	cp 003h		;9334
	jr nc,L_933E		;9336
	ld (ix+002h),00ah		;9338   ; Otros diez cuadros
	jr dibujo_de_la_piedra		;933c
L_933E:
	ld (ix+01bh),003h		;933e   ; El byte 27 a tres: ya esta crecida
	inc (ix+001h)		;9342
	call dibujo_de_la_piedra		;9345   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El dibujo grande
	call velocidad_de_sus_disparos		;9348   ; Y la velocidad de sus disparos
	jp apunta_desde_donde_esta		;934b
la_piedra_dispara:		; Ya crecida, cada ocho cuadros suelta un disparo
	ld a,(0c06ah)		;934e   ; 0xC06A: en la primera vuelta no dispara
	dec a			;9351
	ret m			;9352
	jr nz,L_9360		;9353
	ld a,(0c200h)		;9355   ; Con la nave a medio explotar, tampoco
	cp 003h		;9358
	ret c			;935a
	ld a,(0c20eh)		;935b
	or a			;935e
	ret z			;935f
L_9360:
	ld a,(0c008h)		;9360   ; El bit 4 de 0xC008
	and 010h		;9363
	ret z			;9365
	ld a,(0c003h)		;9366   ; Uno de cada ocho cuadros
	and 007h		;9369
	ret nz			;936b
	jp L_7888		;936c
dibujo_de_la_piedra:		; Del par de 0x937A salen el caracter y el color: 0xC0 en 5, 0xC4 en 7 y 0xC8 en 0x0F
	ld hl,0937ah		;936f   ; La tabla de 0x937A, en parejas
	call dame_palabra		;9372
	ld (ix+00ch),d		;9375   ; El caracter al byte 12 y el color al 13
	ld (ix+00dh),e		;9378
	ret			;937b

; ----------------------------------------------------------------------
; DATOS tabla_AD16 (tramo): Ocho bytes que lee 0xAD0B del cartucho con la base
;   0x937A, en parejas.
;   0x937c..0x9382  (6 bytes)  de 0x937a..0x9382 (8 bytes)
DATA_tabla_AD16_937C:
	defb 005h,0c0h	; 937c
	defb 007h,0c4h	; 937e
	defb 00fh,0c8h	; 9380

; ======================================================================
; CODIGO 0x9382..0x93cc  (74 bytes)
; ======================================================================


velocidad_de_sus_disparos:		; 0x40 mas la dificultad
	ld a,(0c111h)		;9382   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,040h		;9385
	ld (0c110h),a		;9387
	ret			;938a
remata_el_tipo_9:		; Sin velocidad vertical y tres puntos a la izquierda
	ld de,00000h		;938b
	call pon_la_velocidad_vertical		;938e
	ld de,0fd00h		;9391
	jp pon_la_velocidad_horizontal		;9394
mueve_el_tipo_9:		; Cruza recto y, pasada la mitad de la pantalla, se pone a la altura de la nave
	call dispara_sin_apuntar		;9397   ; Dispara sin apuntar
	ld bc,00306h		;939a   ; Seis dibujos, uno cada cuatro cuadros
	ld hl,093cch		;939d
	call anima_en_redondo		;93a0
	ld a,(ix+006h)		;93a3   ; Hasta la columna 0x80 va recto
	cp 080h		;93a6
	ret nc			;93a8
	ld a,(0c204h)		;93a9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La fila de la nave menos la suya
	sub (ix+004h)		;93ac
	push af			;93af
	add a,003h		;93b0
	cp 007h		;93b2   ; A menos de siete ya esta en su fila
	jr c,ya_esta_en_la_fila_de_la_nave		;93b4
	pop af			;93b6
	jr c,sube_hacia_la_nave		;93b7
	ld de,00100h		;93b9   ; La nave por debajo: un punto por cuadro hacia abajo
	jp pon_la_velocidad_vertical		;93bc
sube_hacia_la_nave:		; Un punto por cuadro hacia arriba
	ld de,0ff00h		;93bf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Por encima: uno hacia arriba
	jp pon_la_velocidad_vertical		;93c2
ya_esta_en_la_fila_de_la_nave:		; Se queda a esa altura
	pop af			;93c5
	ld de,00000h		;93c6   ; Y en su fila, ni sube ni baja
	jp pon_la_velocidad_vertical		;93c9

; ----------------------------------------------------------------------
; DATOS tabla_AD68: Seis bytes que lee 0xAD39 del cartucho: una ida y vuelta
;   (0xEC, 0xF0, 0xF4, 0xF8, 0xF4, 0xF0).
;   0x93cc..0x93d2  (6 bytes)
DATA_tabla_AD68:
	defb 0ech,0f0h,0f4h,0f8h,0f4h,0f0h	; 93cc

; ======================================================================
; CODIGO 0x93d2..0x9417  (69 bytes)
; ======================================================================


remata_el_tipo_0A:		; Los de la tanda se curvan alternandose: uno hacia arriba y el siguiente hacia abajo
	ld de,00080h		;93d2
	ld bc,0fc00h		;93d5
	ld a,(0c162h)		;93d8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xC162: cuantos quedan de la tanda
	bit 0,a		;93db   ; Su bit 0 decide hacia donde se curva este
	jr nz,L_93E5		;93dd
	ld de,0ff80h		;93df
	ld bc,00400h		;93e2
L_93E5:
	call pon_la_aceleracion_vertical		;93e5
	ld d,b			;93e8   ; DISCO: 195 bytes distintos del cartucho, con bytes de mas o de menos (tras remata_el_tipo_0A)
	ld e,c			;93e9
	call pon_la_velocidad_vertical		;93ea
	call pon_la_aceleracion_horizontal		;93ed
	ld de,0fd00h		;93f0   ; Tres puntos a la izquierda
	jp pon_la_velocidad_horizontal		;93f3
mueve_el_tipo_0A:		; Se va curvando y, al llegar a la columna 0x30, da la vuelta y se vuelve por donde vino
	call dispara_sin_apuntar		;93f6   ; Dispara sin apuntar
	call anima_el_tipo_0A		;93f9   ; Seis dibujos, uno cada cuatro cuadros
	call suma_la_aceleracion_vertical		;93fc   ; La curva: la aceleracion se suma a la velocidad
	call compara_velocidad_y_aceleracion		;93ff
	call z,pon_la_aceleracion_al_reves		;9402
	ld a,(ix+006h)		;9405   ; Pasada la columna 0x30...
	cp 030h		;9408
	call c,cambia_el_signo_de_la_velocidad_horizontal		;940a   ; ...se le da la vuelta y se vuelve
	ret			;940d
anima_el_tipo_0A:		; Seis dibujos en ida y vuelta, uno cada cuatro cuadros
	ld bc,00306h		;940e
	ld hl,09417h		;9411
	jp anima_en_redondo		;9414

; ----------------------------------------------------------------------
; DATOS tabla_ADB3: Seis bytes que lee 0xADAD: otra ida y vuelta (0xBC, 0xC0,
;   0xC4, 0xC8, 0xC4, 0xC0).; en el cartucho, 0xADB3: los mismos bytes, -6556
;   0x9417..0x941d  (6 bytes)
DATA_tabla_ADB3:
	defb 0bch,0c0h,0c4h,0c8h,0c4h,0c0h	; 9417

; ======================================================================
; CODIGO 0x941d..0x952c  (271 bytes)
; ======================================================================


L_941D:
	ld a,(0c200h)		;941d   ; 0xC06A: de la segunda vuelta en adelante, otra tabla
	dec a			;9420
	ret m			;9421
	ld a,(0c1c0h)		;9422   ; 0xC1C0: la pantalla esta parada
	and a			;9425
	jr z,L_9437		;9426
	ld hl,0c1c5h		;9428   ; 0xC1C5: los cuadros que faltan
	dec (hl)			;942b
	ret nz			;942c
	ld a,002h		;942d   ; 0xC1C0 a dos y el sonido 0x41
	ld (0c1c0h),a		;942f
	ld a,041h		;9432
	jp 0ac00h		;9434
L_9437:
	call saca_el_blanco_si_toca		;9437
	ld a,(0c1c1h)		;943a   ; 0xC1C1: solo si el blanco esta puesto
	and a			;943d
	ret z			;943e
	call mira_si_la_nave_lo_toca		;943f
	jp corre_el_blanco		;9442
saca_el_blanco_si_toca:		; Cada fase tiene su distancia y su fila; las que no estan en la lista no llevan blanco
	ld a,(0c100h)		;9445   ; Solo en los pasos con columna nueva
	and a			;9448
	ret z			;9449
	ld a,(0c061h)		;944a   ; La fase y la distancia recorrida
	ld hl,(0c063h)		;944d
	dec a			;9450
	jr z,blanco_de_la_fase_1		;9451
	dec a			;9453
	jr z,L_946E		;9454
	dec a			;9456
	jr z,L_9479		;9457
	dec a			;9459
	jr z,L_9484		;945a
	cp 003h		;945c   ; Y la septima, con cuatro restas ya hechas
	jr z,L_949D		;945e
	ret			;9460
blanco_de_la_fase_1:		; A la distancia 0xFC, por la fila 0x88
	ld de,000fch		;9461   ; A la distancia 0xFC...
	call 0d360h		;9464
	ret nz			;9467
	ld e,088h		;9468   ; ...por la fila 0x88
	ld c,002h		;946a
	jr L_94A8		;946c
L_946E:
	ld de,00190h		;946e
	call 0d360h		;9471
	ret nz			;9474
	ld e,088h		;9475
	jr pon_el_blanco		;9477
L_9479:
	ld de,0012ah		;9479
	call 0d360h		;947c
	ret nz			;947f
	ld e,030h		;9480
	jr pon_el_blanco		;9482
L_9484:
	ld de,000c0h		;9484
	call 0d360h		;9487   ; DCOMPR de 0xD300 (sin BIOS)
	ld e,010h		;948a
	ld c,003h		;948c
	jr z,L_94A8		;948e
	ld de,00104h		;9490
	call 0d360h		;9493   ; DCOMPR
	ret nz			;9496
	ld e,010h		;9497
	ld c,004h		;9499
	jr L_94A8		;949b
L_949D:
	ld de,00177h		;949d
	call 0d360h		;94a0
	ret nz			;94a3
	ld e,038h		;94a4
pon_el_blanco:		; Tipo, fila y columna en 0xC1C1, 0xC1C2 y 0xC1C3
	ld c,001h		;94a6
L_94A8:
	ld hl,0c1c1h		;94a8
	ld (hl),c			;94ab
	inc l			;94ac
	ld (hl),e			;94ad
	inc l			;94ae
	ld (hl),0f0h		;94af   ; Siempre entra por la columna 0xF0
	ret			;94b1
corre_el_blanco:		; Ocho puntos a la izquierda por cada columna nueva; al salirse, se quita
	ld a,(0c100h)		;94b2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and a			;94b5
	ret z			;94b6
	ld hl,0c1c3h		;94b7
	ld a,(hl)			;94ba
	sub 008h		;94bb   ; Ocho puntos a la izquierda
	ld (hl),a			;94bd
	ret nc			;94be
	dec l			;94bf
	dec l			;94c0
	ld (hl),000h		;94c1   ; Fuera de pantalla, el blanco se quita
	ret			;94c3
mira_si_la_nave_lo_toca:		; Con la nave a menos de 0x10 en fila y en columna, se acaba el tramo
	ld hl,0c1c2h		;94c4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0c204h)		;94c7   ; La fila de la nave contra la del blanco
	sub (hl)			;94ca
	add a,008h		;94cb
	cp 010h		;94cd   ; Margen de 0x10
	ret nc			;94cf
	inc l			;94d0
	ld a,(0c206h)		;94d1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y lo mismo con la columna
	sub (hl)			;94d4
	cp 010h		;94d5
	ret nc			;94d7
	ld a,(0c061h)		;94d8   ; Las fases 2, 3 y 6 tienen su limite propio
	sub 002h		;94db
	jr z,limite_de_la_fase_2		;94dd
	dec a			;94df
	jr z,limite_de_la_fase_3		;94e0
	cp 004h		;94e2
	jr z,limite_de_la_fase_6		;94e4
	ld hl,0c06ch		;94e6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y en las demas se lleva la cuenta en 0xC06C
	ld a,(0c1c1h)		;94e9
	cp (hl)			;94ec   ; Si es del mismo tipo que el ultimo, no cuenta
	ret z			;94ed
	ld (hl),a			;94ee
	xor a			;94ef
	ld (0c1c1h),a		;94f0
	inc hl			;94f3
	inc (hl)			;94f4   ; Una vez mas, y a la tercera distinta...
	ld a,(hl)			;94f5
	cp 003h		;94f6
	ret nz			;94f8
	ld (hl),000h		;94f9
	ld hl,001c0h		;94fb   ; ...el limite es el 0x1C0
	jr cierra_el_tramo		;94fe
limite_de_la_fase_6:		; El scroll se topa en 0x1A0
	ld hl,001a0h		;9500
	jr cierra_el_tramo		;9503
limite_de_la_fase_2:		; En 0x1CF
	ld hl,001cfh		;9505
	jr cierra_el_tramo		;9508
limite_de_la_fase_3:		; En 0x19F
	ld hl,0019fh		;950a
cierra_el_tramo:		; Para el scroll en su limite, borra el renglon del guion, revienta todo y suena el 0xCD
	ld (0c105h),hl		;950d   ; DISCO: 29 bytes distintos del cartucho, con bytes de mas o de menos (tras cierra_el_tramo) | 0xC105: hasta donde llega el scroll
	ld a,040h		;9510   ; 0x40 cuadros parada
	ld (0c1c5h),a		;9512
	ld a,001h		;9515   ; 0xC1C0 a uno: la pantalla se para, y de ahi cuelga la fase de bonus
	ld (0c1c0h),a		;9517
	ld hl,00000h		;951a   ; El renglon del guion, a cero
	ld (0c127h),hl		;951d
	xor a			;9520
	ld (0c1c1h),a		;9521
	call revienta_todo		;9524   ; Y todo lo que hay en pantalla, reventado
	ld a,0cdh		;9527   ; El sonido 0xCD
	jp 0ac00h		;9529

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta 0x9800, donde se lee el codigo de cada fase
;   0x952c..0x9800  (724 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 952c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 953c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 954c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 955c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 956c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 957c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 958c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 959c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 95ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 95bc  ................	DISCO: datos distintos del cartucho (datos tabla_B537) (desde 0x95BC, 4 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 95cc  ................	DISCO: datos distintos del cartucho (datos tabla_B537) (desde 0x95D0, 9 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 95dc  ................	DISCO: datos distintos del cartucho (datos tabla_B537) (desde 0x95E4, 94 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 95ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 95fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 960c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 961c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 962c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 963c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 964c  ................	DISCO: datos distintos del cartucho (datos tabla_B537) (desde 0x9657, 9 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 965c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 966c  ................	DISCO: datos distintos del cartucho (datos tabla_B537) (desde 0x9670, 14 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 967c  ................	DISCO: datos distintos del cartucho (datos tabla_B537) (desde 0x9689, 80 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 968c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 969c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96ec  ................	DISCO: datos distintos del cartucho (datos tabla_B537) (desde 0x96EE, 9 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96fc  ................	DISCO: datos distintos del cartucho (datos tabla_B537) (desde 0x9706, 15 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 970c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 971c  ................	DISCO: datos distintos del cartucho (datos tabla_B537) (desde 0x971F, 225 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 972c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 973c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 974c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 975c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 976c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 977c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 978c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 979c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97ec  ................
	defb 000h,000h,000h,000h	; 97fc
