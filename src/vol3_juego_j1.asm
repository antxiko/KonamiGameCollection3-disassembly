; ==========================================================================
; Konami Game Collection - vol3 - juego_j1 (se ejecuta en 0x4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x41b8  (440 bytes)
; ======================================================================


L_4000:
	jp INIT		;4000   ; DISCO: 21 bytes distintos del cartucho, con bytes de mas o de menos
L_4003:
	ex de,hl			;4003
	call 0004ah		;4004   ; BIOS RDVRM - Reads the content of VRAM
	ex de,hl			;4007
	ret			;4008
L_4009:
	ex de,hl			;4009
	bit 6,h		;400a
	push af			;400c
	call z,00050h		;400d   ; BIOS SETRD - Enables VDP to read
	pop af			;4010
	call nz,00053h		;4011   ; BIOS SETWRT - Enables VDP to write
	ex de,hl			;4014
	ret			;4015
HL_MAS_A:		; HL = HL + A, sin signo
	add a,l			;4016
	ld l,a			;4017
	ret nc			;4018
	inc h			;4019
	ret			;401a
DE_MAS_A:		; DE = DE + A, sin signo
	add a,e			;401b
	ld e,a			;401c
	ret nc			;401d
	inc d			;401e
	ret			;401f
L_4020:
	ex de,hl			;4020   ; DISCO: 10 bytes distintos del cartucho, con bytes de mas o de menos (tras INTERRUPCION)
	call 0004dh		;4021   ; BIOS WRTVRM - Writes data in VRAM
	ex de,hl			;4024
	ret			;4025
DESPACHA:		; Salta a la entrada A de la tabla que va PEGADA detras del `call`
	add a,a			;4026   ; Dos bytes por entrada
	pop hl			;4027   ; El `pop` no deshace la llamada: coge la direccion de retorno para usarla como base de la tabla. Por eso la tabla va pegada detras del `call` y por eso no se vuelve nunca aqui
	call HL_MAS_A		;4028
	ld e,(hl)			;402b
	inc hl			;402c
	ld d,(hl)			;402d
	ex de,hl			;402e
	jp (hl)			;402f   ; Y se salta a la rutina, sin `call`: lo que quede en la pila manda al `ret`
INTERCAMBIA:		; Cambia entre si los B bytes de HL y los de DE
	ld c,(hl)			;4030   ; El byte de HL se aparta en C mientras entra el de DE
	ld a,(de)			;4031
	ld (hl),a			;4032
	ld a,c			;4033
	ld (de),a			;4034
	inc hl			;4035
	inc de			;4036
	djnz INTERCAMBIA		;4037
	ret			;4039

; ----------------------------------------------------------------------
; El pintor de la pantalla. La misma rutina pinta y borra: lo decide C
; ----------------------------------------------------------------------
BORRA_DIBUJO:		; Recorre el dibujo de HL escribiendo CEROS: lo borra
	ld c,000h		;403a   ; C = 0x00, asi que el `and c` de 0x404C deja siempre 0
	jr PINTA_TRAMO		;403c
PINTA_DIBUJO:		; Vuelca el dibujo de HL en la VRAM
	ld c,0ffh		;403e   ; C = 0xFF, asi que el `and c` de 0x404C deja el byte tal cual
PINTA_TRAMO:		; Toma del flujo la direccion de VRAM y va soltando bytes
	ld e,(hl)			;4040   ; Los dos primeros bytes del tramo son la direccion de la VRAM
	inc hl			;4041
	ld d,(hl)			;4042
	inc hl			;4043
PINTA_SIGUIENTE_BYTE:
	ld a,(hl)			;4044   ; 0xFF cierra el dibujo entero (el `inc b` lo deja a cero)
	inc hl			;4045
	ld b,a			;4046
	inc b			;4047
	ret z			;4048
	inc b			;4049   ; 0xFE cierra el tramo: se vuelve arriba a por otra direccion de VRAM
	jr z,PINTA_TRAMO		;404a
	and c			;404c   ; Aqui esta el truco: `and c` con 0xFF deja el byte y con 0x00 lo borra
	call L_4020		;404d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc de			;4050
	jr PINTA_SIGUIENTE_BYTE		;4051

; ----------------------------------------------------------------------
; INIT: lo que llama la BIOS al encontrar la cabecera AB
; ----------------------------------------------------------------------
INIT:		; Deja la maquina lista y se queda quieto: todo pasa en la interrupcion
	di			;4053
	im 1		;4054
	ld sp,0f300h		;4056   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,0e000h		;4059   ; Borra de 0xE000 a 0xF7FF: toda la RAM que usa el juego, a cero
	ld de,0e001h		;405c
	ld bc,012ffh		;405f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),000h		;4062   ; El cero que se propaga por toda la RAM
	ldir		;4064
	ld a,0c3h		;4066   ; C3 = jp; el gancho H.KEYI queda como `jp 0xC800`
	ld (0fd9ah),a		;4068
	ld hl,0c800h		;406b   ; DISCO: 23 bytes distintos del cartucho, con bytes de mas o de menos (tras INIT) | La direccion de la rutina de interrupcion
	ld (0fd9bh),hl		;406e
	xor a			;4071
	ld (0d507h),a		;4072
	ld a,001h		;4075
	ld (0e005h),a		;4077
	call L_47D6		;407a
	call MONTA_EL_TITULO		;407d
	call 0013eh		;4080   ; BIOS RDVDP - Reads VDP status register
	xor a			;4083
	ld (0e005h),a		;4084
	ei			;4087
AQUI_SE_QUEDA:
	jr AQUI_SE_QUEDA		;4088   ; Y aqui se queda para siempre. El hilo principal no hace nada mas

; ----------------------------------------------------------------------
; Volcar a la VRAM sin perder HL
; ----------------------------------------------------------------------
VPOKE_HL:		; Escribe A en la VRAM HL, dejando DE como estaba
	ex de,hl			;408a
	call L_4020		;408b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ex de,hl			;408e
	ret			;408f
VPEEK_HL:		; Lee en A el byte de la VRAM HL
	ex de,hl			;4090
	call L_4003		;4091
	ex de,hl			;4094
	ret			;4095
MONTA_PANTALLA_TITULO:		; Pinta el rotulo, los colores y los tiles de la pantalla del titulo
	ld hl,04223h		;4096
	call PINTA_ROTULO		;4099
	ld hl,02787h		;409c   ; VRAM 0x2787 y de nueve en nueve: siete retoques sueltos en los patrones
	dec a			;409f
	call VPOKE_HL		;40a0   ; Un byte por retoque
	inc hl			;40a3
	ld b,007h		;40a4   ; Siete retoques
RETOCA_LOS_PATRONES:
	call VPOKE_HL		;40a6
	ld de,00009h		;40a9   ; Y de nueve en nueve bytes en la VRAM
	add hl,de			;40ac
	djnz RETOCA_LOS_PATRONES		;40ad
	ld hl,042ach		;40af   ; Ocho bytes a la VRAM 0x6030: un tile del tercio de abajo
	ld de,06030h		;40b2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,008h		;40b5
	call COPIA_A_VRAM		;40b7
	ld de,04490h		;40ba   ; 0x4490 y 0x4510 son direcciones de la VRAM, no de la ROM: la tabla de color
	ld hl,04402h		;40bd
	call PINTA_SEIS_VECES		;40c0
	ld de,04510h		;40c3
	ld hl,0440ch		;40c6
	call PINTA_SEIS_VECES		;40c9
	call REPITE_TERCIOS		;40cc
	ld a,002h		;40cf
	ld hl,00408h		;40d1   ; VRAM 0x0408, 0x30 bytes del color 2
	ld bc,00030h		;40d4
	call LLENA_VRAM_HL		;40d7
	ld hl,04415h		;40da   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call PINTA_ROTULO		;40dd
	ret			;40e0

; ----------------------------------------------------------------------
; El arranque de una partida: se monta en la RAM el mapa por el que se vuela
; ----------------------------------------------------------------------
MONTA_EL_MAPA:		; Construye en 0xE660 y siguientes el terreno de la fase
	ld a,0f9h		;40e1
	ld hl,0e660h		;40e3   ; 0xE660 en adelante: doce tandas (C) de ocho bytes (B)
	ld c,00ch		;40e6
LLENA_UNA_TANDA:
	ld b,008h		;40e8
LLENA_UN_BYTE:
	ld (hl),a			;40ea   ; Ocho bytes iguales de golpe
	inc hl			;40eb
	djnz LLENA_UN_BYTE		;40ec
	dec c			;40ee   ; Y cuando se acaban las doce tandas, fuera
	jr z,COPIA_LA_RUTINA_A_LA_RAM		;40ef
	ld b,004h		;40f1
	inc a			;40f3   ; El relleno sube de 0xF9 en adelante, y se salta el 0xFB y el 0x05
	jr z,LLENA_UN_BYTE		;40f4
	cp 0fah		;40f6
	jr nz,SALTA_EL_CINCO		;40f8
	ld a,0fch		;40fa
SALTA_EL_CINCO:
	cp 005h		;40fc
	jr nz,SIGUIENTE_TANDA		;40fe
	inc a			;4100
SIGUIENTE_TANDA:
	jr LLENA_UNA_TANDA		;4101
COPIA_LA_RUTINA_A_LA_RAM:
	ld hl,041b8h		;4103   ; Y aqui se copia a 0xE5F8 la rutina que hace `ld (IX+A),B`
	ld de,0e5f8h		;4106
	ld bc,00007h		;4109
	ldir		;410c   ; Siete bytes, que es lo que ocupa la rutina
	ld c,080h		;410e
	ld de,0453bh		;4110
	ld hl,0e8b6h		;4113   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El primer dibujo, arriba
	call DESPLIEGA		;4116   ; El suelo: el dibujo 0x453B en las dos paginas de abajo, 0xE8B6 y 0xEAB6
	ld hl,0eab6h		;4119   ; Y el mismo, mas abajo
	call DESPLIEGA		;411c
	ld hl,0ecbbh		;411f   ; Entre los dos, el suelo raso
	ld de,0ecbch		;4122   ; De 0xECBB a 0xECBC: un `ldir` que se copia a si mismo, otra vez
	ld (hl),c			;4125   ; Y aqui empieza el TECHO: 0x14B bytes de relleno en 0xECBB para asentarlo
	ld bc,0014bh		;4126
	push bc			;4129
	ldir		;412a
	ld de,04545h		;412c
	ld hl,0ecb6h		;412f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El tercer dibujo
	call DESPLIEGA		;4132
	ld de,0453bh		;4135
	ld l,0c9h		;4138
	call DESPLIEGA		;413a
	ld hl,0eebbh		;413d   ; Y el cuarto tramo, en la pagina de al lado
	ld de,0eebch		;4140
	ld (hl),080h		;4143   ; La segunda pagina del techo, 0xEE00, con el relleno puesto a mano
	pop bc			;4145
	ldir		;4146
	ld de,04587h		;4148
	ld hl,0eeb6h		;414b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Los dos ultimos dibujos
	call DESPLIEGA		;414e
	ld de,0457dh		;4151
	ld l,0c9h		;4154
	call DESPLIEGA		;4156
	ld hl,0e800h		;4159   ; El buffer de 0xE800, cuatro tercios de 0xBA bytes
	ld c,004h		;415c
LIMPIA_EL_BUFFER:
	ld b,0bah		;415e
LIMPIA_UNA_PAGINA:
	xor a			;4160   ; La pagina se llena de ceros de ocho en ocho
	ld (hl),a			;4161
	inc hl			;4162
	djnz LIMPIA_UNA_PAGINA		;4163
	ld l,a			;4165
	inc h			;4166   ; Dos `inc h`: de un tercio al siguiente
	inc h			;4167
	dec c			;4168   ; Y las cuatro pasadas que hay que dar
	jr nz,LIMPIA_EL_BUFFER		;4169

; ----------------------------------------------------------------------
; Montar el terreno de la fase leyendo la receta de 0x45C0
; ----------------------------------------------------------------------
MONTA_EL_TERRENO:		; Recorre la receta y va desplegando dibujos en el buffer
	ld de,045c0h		;416b
	ld ix,0eac0h		;416e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
EL_SEGUNDO_RECORRIDO:
	ld hl,045ddh		;4172
	ld a,(de)			;4175
	and 003h		;4176   ; Los dos bits bajos de la receta dicen que clase de tramo es
	ld b,a			;4178
	ld c,a			;4179
	cp 002h		;417a   ; La clase 2 lleva una repeticion mas que las otras
	jr nz,SIN_REPETICIONES		;417c
	inc c			;417e
SIN_REPETICIONES:
	or a			;417f
	jr z,DESPLIEGA_ESTE_TRAMO		;4180
	ld a,00bh		;4182   ; 0x0B y 0x07 de separacion entre uno y otro dentro del buffer
SEPARA_LAS_COPIAS:
	call HL_MAS_A		;4184
	ld a,007h		;4187
	djnz SEPARA_LAS_COPIAS		;4189
DESPLIEGA_ESTE_TRAMO:
	ld a,(de)			;418b
	rra			;418c
	call DESPLIEGA_DESDE_AQUI		;418d   ; 0x4637 es DESPLIEGA por dentro, ya con el buffer y el dibujo puestos
	jr nz,EL_SEGUNDO_RECORRIDO		;4190
	inc de			;4192
	ld ix,0eec2h		;4193   ; Y la receta se recorre OTRA VEZ, ahora sobre 0xEEC2 y con el flujo de 0x45FA: el techo lleva su propio relieve, no es un espejo del suelo
EL_TERCER_RECORRIDO:
	ld hl,045fah		;4197
	ld a,(de)			;419a
	and 003h		;419b
	ld c,a			;419d
	ld a,(de)			;419e
	rra			;419f
	scf			;41a0   ; El `scf` marca la diferencia entre los dos recorridos dentro de 0x4637
	call DESPLIEGA_DESDE_AQUI		;41a1
	jr nz,EL_TERCER_RECORRIDO		;41a4
	ret			;41a6
PINTA_SEIS_VECES:		; El mismo flujo de HL, seis veces, bajando 0x10 en la VRAM cada vez
	ld b,006h		;41a7
PINTA_UNA_DE_LAS_SEIS:
	push hl			;41a9
	push bc			;41aa
	call L_4AA7		;41ab   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop bc			;41ae
	ld a,010h		;41af   ; 0x10 en la VRAM es una fila de ocho pixeles en la tabla de color
	call DE_MAS_A		;41b1
	pop hl			;41b4
	djnz PINTA_UNA_DE_LAS_SEIS		;41b5
	ret			;41b7

; ----------------------------------------------------------------------
; DATOS rutina_para_la_ram: Los siete bytes que 0x4106 copia a 0xE5F8 para
;   poder hacer `ld (IX+A),B` automodificandose el desplazamiento. Son el
;   unico codigo del cartucho que no se ejecuta desde la ROM.
;   0x41b8..0x41bf  (7 bytes)
DATA_rutina_para_la_ram:
	defb 032h,0fdh,0e5h,0ddh,070h,000h,0c9h	; 41b8

; ----------------------------------------------------------------------
; DATOS fichas_de_la_nave: Las cuatro fichas de sprite con las que arranca la
;   nave, que 0x4D9C del cartucho copia a 0xE7D0. Cada una son cuatro bytes
;   -fila, columna, dibujo y color-: (5, 0x10, 0x18, blanco), (5, 0x20, 0x20,
;   blanco), (0x70, 0xDC, 0x28, blanco) y (0x70, 0xDC, 0x2C, rojo).
;   0x41bf..0x41cf  (16 bytes)
DATA_fichas_de_la_nave:
	defb 005h,010h,018h,00fh	; 41bf
	defb 005h,020h,020h,00fh	; 41c3
	defb 070h,0dch,028h,00fh	; 41c7
	defb 070h,0dch,02ch,00bh	; 41cb

; ----------------------------------------------------------------------
; DATOS textos_de_la_intro: Los tres carteles en ASCII, cada uno con su
;   direccion de VRAM delante y 0xFE entre tramo y tramo: INVADE THE BASE AND
;   / CARRY AWAY BOOTY (VRAM 0x3907 y 0x3948, lo pinta 0x4DD6), INVASION
;   SUCCEEDED (0x41F8, desde 0x5C37 y 0x5C7D del cartucho) y ATTACK TO NEXT
;   BASE.
;   0x41cf..0x4223  (84 bytes)
DATA_textos_de_la_intro:
	defb 007h,039h,049h,04eh,056h,041h,044h,045h,000h,054h,048h,045h,000h,042h,041h,053h	; 41cf  .9INVADE.THE.BAS
	defb 045h,000h,041h,04eh,044h,0feh,048h,039h,043h,041h,052h,052h,059h,000h,041h,057h	; 41df  E.AND.H9CARRY.AW
	defb 041h,059h,000h,042h,04fh,04fh,054h,059h,0ffh,0a8h,038h,049h,04eh,056h,041h,053h	; 41ef  AY.BOOTY..8INVAS
	defb 049h,04fh,04eh,000h,053h,055h,043h,043h,045h,045h,044h,045h,044h,0feh,0e8h,038h	; 41ff  ION.SUCCEEDED..8
	defb 041h,054h,054h,041h,043h,04bh,000h,054h,04fh,000h,04eh,045h,058h,054h,000h,042h	; 420f  ATTACK.TO.NEXT.B
	defb 041h,053h,045h,0ffh	; 421f

; ----------------------------------------------------------------------
; DATOS rotulo_del_titulo: El rotulo que 0x40BB del cartucho pasa a
;   PINTA_ROTULO al montar la pantalla del titulo.
;   0x4223..0x42ac  (137 bytes)
DATA_rotulo_del_titulo:
	defb 000h,064h,008h,0ffh,002h,001h,002h,003h,002h,00fh,086h,01fh,07fh,01fh,01fh,03fh	; 4223  .d.............?
	defb 03fh,004h,0ffh,006h,000h,08eh,001h,007h,000h,080h,080h,0c0h,0f0h,0f0h,0f8h,0feh	; 4233  ?...............
	defb 0f0h,0f8h,0f8h,0fch,004h,0ffh,006h,000h,082h,080h,0e0h,006h,0ffh,003h,000h,0a7h	; 4243  ................
	defb 001h,003h,007h,00fh,01fh,03fh,0ffh,000h,000h,080h,0c0h,0fch,0feh,0ffh,0ffh,001h	; 4253  .....?..........
	defb 003h,00fh,01fh,03fh,07fh,0ffh,0ffh,000h,080h,0c0h,0e1h,0f3h,0ffh,0ffh,0ffh,000h	; 4263  ...?............
	defb 000h,080h,0c0h,0e0h,0fch,0feh,0ffh,080h,028h,060h,007h,000h,081h,001h,080h,090h	; 4273  ........(`......
	defb 064h,006h,000h,08ah,040h,060h,033h,01fh,00ah,01fh,07fh,065h,03ah,01fh,008h,000h	; 4283  d...@`3....e:...
	defb 088h,0c0h,0e0h,0b0h,0f8h,0feh,056h,0ach,0f8h,080h,0c0h,064h,006h,000h,0a1h,004h	; 4293  ......V....d....
	defb 006h,003h,001h,000h,001h,007h,006h,003h,001h	; 42a3  .........

; ----------------------------------------------------------------------
; DATOS tiles_del_juego: Dibujos de tile. De aqui 0x40AF sube ocho bytes a la
;   VRAM 0x6030 del cartucho, y el resto entra por los mismos sitios que la
;   fuente. Es tambien donde cae el KONAMI pequeno de 0x4399, los mismos 28
;   bytes que Athletic Land 0x48FA.
;   0x42ac..0x4402  (342 bytes)
DATA_tiles_del_juego:
	defb 0c0h,0e0h,060h,010h,008h,004h,000h,000h,03ch,0ffh,0abh,0ffh,0ffh,055h,0aah,0ffh	; 42ac  ..`.....<....U..
	defb 000h,000h,03fh,004h,00eh,04fh,07fh,003h,000h,085h,080h,0e0h,060h,0c0h,080h,080h	; 42bc  ..?..O......`...
	defb 010h,065h,0a0h,000h,000h,000h,003h,00fh,018h,039h,038h,039h,019h,00fh,00fh,019h	; 42cc  .e.......989....
	defb 01fh,010h,039h,000h,000h,000h,0e0h,0f8h,01ch,0feh,03eh,0feh,0fch,0f8h,0f8h,04ch	; 42dc  ..9.......>....L
	defb 0fch,084h,0ceh,080h,040h,065h,005h,000h,09bh,001h,003h,003h,003h,001h,000h,000h	; 42ec  ....@e..........
	defb 001h,001h,081h,0c3h,000h,000h,000h,03eh,0ffh,081h,09fh,083h,09fh,09fh,0ffh,0ffh	; 42fc  .......>........
	defb 094h,0ffh,008h,09ch,004h,000h,08ch,080h,0c0h,0e0h,0e0h,0e0h,0c0h,080h,080h,0c0h	; 430c  ................
	defb 0c0h,041h,0e3h,080h,090h,065h,004h,000h,084h,020h,020h,070h,020h,004h,070h,002h	; 431c  .A...e...  p .p.
	defb 0f8h,082h,0d8h,088h,080h,0c0h,065h,004h,000h,002h,002h,082h,007h,002h,004h,007h	; 432c  ......e.........
	defb 002h,00fh,082h,00dh,008h,00ch,000h,004h,080h,080h,010h,066h,08eh,05ah,05ah,07eh	; 433c  ...........f.ZZ~
	defb 03ch,03ch,03ch,018h,018h,03ch,018h,03ch,03ch,018h,018h,003h,000h,006h,0ffh,002h	; 434c  <<<..<.<<.......
	defb 000h,006h,0c0h,002h,000h,006h,0f0h,002h,000h,006h,0fch,0a1h,000h,005h,005h,007h	; 435c  ................
	defb 003h,003h,003h,001h,001h,003h,001h,003h,003h,001h,001h,000h,000h,0a0h,0a0h,0e0h	; 436c  ................
	defb 0c0h,0c0h,0c0h,080h,080h,0c0h,080h,0c0h,0c0h,080h,080h,000h,000h,080h,0d0h,061h	; 437c  ...............a
	defb 089h,03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,000h,007h,003h,09ch,01ch,038h,070h	; 438c  .<B....B<.....8p
	defb 0e1h,0cdh,0cdh,0fdh,079h,000h,000h,000h,0eeh,06bh,06bh,06bh,0ebh,000h,000h,000h	; 439c  ....y....kkk....
	defb 073h,01ah,07ah,05ah,07ah,000h,003h,000h,0f3h,004h,05bh,080h,060h,061h,0a0h,000h	; 43ac  s.zZz.....[.`a..
	defb 040h,049h,05ah,073h,052h,059h,000h,000h,000h,092h,052h,0ceh,002h,0dch,000h,000h	; 43bc  @IZsRY....R.....
	defb 002h,000h,08ah,0aah,0aah,0dah,000h,000h,008h,048h,0eeh,04ah,04ah,06ah,000h,080h	; 43cc  .........H.JJj..
	defb 000h,062h,003h,000h,081h,07eh,004h,000h,080h,080h,060h,003h,000h,081h,07eh,004h	; 43dc  .b...~....`...~.
	defb 000h,080h,000h,044h,040h,020h,080h,090h,045h,050h,080h,080h,010h,046h,050h,0a0h	; 43ec  ...D@ ..EP...FP.
	defb 080h,080h,047h,040h,0f0h,000h	; 43fc

; ----------------------------------------------------------------------
; DATOS dibujos_de_color_del_titulo: Dos flujos que 0x40E2 del cartucho y
;   0x40EB del cartucho despliegan seis veces cada uno, separados 0x10, sobre
;   la tabla de color de la VRAM (0x0490 y 0x0510).
;   0x4402..0x4415  (19 bytes)
DATA_dibujos_de_color_del_titulo:
	defb 008h,0f0h,084h,050h,050h,0f0h,050h,004h,040h,000h,008h,0a0h,003h,0a0h,003h,050h	; 4402  ...PP.P.@......P
	defb 002h,040h,000h	; 4412

; ----------------------------------------------------------------------
; DATOS dibujos_de_sprite: El unico flujo del cartucho que escribe en la VRAM
;   0x1800, que es donde R6=0x03 pone la tabla de patrones de SPRITE: 144
;   bytes en 0x1800 y 328 en 0x18A8. Son los dibujos de la nave, de lo que
;   vuela y de las explosiones. Lo pasa 0x40FF del cartucho a PINTA_ROTULO.
;   0x4415..0x453b  (294 bytes)
DATA_dibujos_de_sprite:
	defb 000h,058h,0a0h,008h,004h,004h,003h,083h,044h,02fh,01fh,015h,016h,03fh,025h,043h	; 4415  .X......D/...?%C
	defb 081h,001h,002h,001h,006h,008h,010h,0d8h,0f0h,070h,058h,0ech,0f6h,091h,0b0h,0d0h	; 4425  .........pX.....
	defb 018h,008h,004h,009h,000h,081h,018h,004h,03ch,082h,07eh,05ah,019h,000h,087h,003h	; 4435  ........<.~Z....
	defb 00fh,039h,0ffh,06eh,03bh,011h,009h,000h,08ah,0c0h,0f0h,09ch,0ffh,076h,0dch,088h	; 4445  .9.n.........v..
	defb 05ah,05ah,07eh,003h,03ch,088h,018h,018h,03ch,018h,03ch,03ch,018h,018h,016h,000h	; 4455  ZZ~.<...<.<<....
	defb 084h,020h,020h,070h,020h,004h,070h,084h,0f8h,0f8h,0d8h,0d8h,080h,0a8h,058h,084h	; 4465  .  p .p.......X.
	defb 000h,014h,008h,014h,00bh,000h,089h,001h,06fh,001h,0ffh,01eh,00eh,007h,001h,007h	; 4475  ........o.......
	defb 008h,000h,085h,008h,008h,03fh,008h,008h,00ah,000h,089h,001h,07fh,001h,0ffh,01eh	; 4485  .....?..........
	defb 00eh,007h,001h,007h,008h,000h,088h,0fch,000h,0f0h,088h,08ch,0feh,010h,0feh,018h	; 4495  ................
	defb 000h,088h,0ech,000h,0f0h,088h,08ch,0feh,010h,0feh,014h,000h,084h,0e0h,07eh,07eh	; 44a5  ..............~~
	defb 0e0h,01dh,000h,08bh,0ffh,0c0h,0a0h,091h,08ah,084h,08ah,091h,0a0h,0c0h,0ffh,005h	; 44b5  ................
	defb 000h,083h,0e0h,060h,0a0h,005h,020h,083h,0a0h,060h,0e0h,006h,000h,00ah,0ffh,005h	; 44c5  ...`.. ..`......
	defb 000h,00bh,0e0h,0b0h,004h,002h,001h,000h,041h,033h,00eh,00bh,007h,027h,085h,00fh	; 44d5  ........A3...'..
	defb 012h,020h,020h,040h,000h,000h,018h,0feh,0ffh,077h,0edh,03eh,0d9h,0b7h,0fbh,0efh	; 44e5  .  @.....w.>....
	defb 05eh,0e6h,024h,018h,004h,018h,020h,040h,081h,0c2h,0ech,0b0h,0e0h,064h,0a2h,0f0h	; 44f5  ^.$... @.....d..
	defb 048h,004h,004h,002h,011h,000h,0afh,001h,020h,012h,009h,007h,001h,003h,002h,021h	; 4505  H....... ......!
	defb 013h,00dh,000h,008h,011h,020h,000h,000h,009h,086h,0bfh,0f3h,0efh,0ffh,0beh,0dah	; 4515  ..... ..........
	defb 03fh,062h,008h,028h,021h,010h,000h,040h,000h,008h,090h,024h,0f8h,0e0h,0c0h,070h	; 4525  ?b.(!..@...$...p
	defb 0e0h,080h,040h,020h,030h,008h	; 4535

; ----------------------------------------------------------------------
; DATOS dibujos_del_terreno: Los cuatro dibujos que MONTA_EL_MAPA despliega en
;   el buffer: 0x453B (dos veces, en 0xE8B6 y 0xEAB6), 0x4545, 0x4587 y
;   0x457D.
;   0x453b..0x45c0  (133 bytes)
DATA_dibujos_del_terreno:
	defb 000h,041h,031h,030h,030h,021h,020h,020h,011h,001h,000h,004h,014h,024h,030h,030h	; 453b  .A100!  .....$00
	defb 021h,020h,020h,024h,030h,030h,034h,044h,050h,050h,041h,031h,030h,030h,030h,030h	; 454b  !  $004DPPA10000
	defb 021h,011h,001h,000h,004h,014h,020h,020h,024h,030h,030h,030h,030h,021h,011h,001h	; 455b  !.....  $0000!..
	defb 000h,004h,014h,024h,030h,030h,030h,030h,021h,020h,020h,024h,030h,030h,034h,044h	; 456b  ...$0000!  $004D
	defb 050h,050h,0ffh,043h,03bh,032h,030h,023h,022h,020h,013h,00bh,002h,005h,00eh,01eh	; 457b  PP.C.20#" ......
	defb 026h,030h,023h,022h,020h,025h,026h,030h,035h,03eh,046h,050h,043h,03bh,032h,030h	; 458b  &0#" %&05>FPC.20
	defb 030h,030h,023h,01bh,00bh,002h,005h,00eh,016h,020h,025h,026h,030h,030h,030h,023h	; 459b  00#...... %&000#
	defb 01bh,00bh,002h,005h,00eh,01eh,026h,030h,030h,030h,023h,022h,020h,025h,026h,030h	; 45ab  ......&000#" %&0
	defb 035h,03eh,046h,050h,0ffh	; 45bb

; ----------------------------------------------------------------------
; DATOS receta_del_terreno: Lo que 0x416B va leyendo para saber que dibujo
;   poner y cuantas veces: dos bits dicen la clase y el resto, el sitio.
;   0x45c0..0x45dd  (29 bytes)
DATA_receta_del_terreno:
	defb 009h,014h,035h,040h,04dh,05eh,06dh,075h,094h,0a1h,0a9h,0cdh,0d5h,0e0h,0edh,000h	; 45c0  ..5@M^mu........
	defb 00dh,025h,049h,051h,06ch,079h,081h,0a5h,0adh,0c5h,0e9h,0f4h,000h	; 45d0  .%IQly.......

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_receta: Los dos flujos que la receta despliega: 0x45DD
;   sobre 0xEAC0 y 0x45FA sobre 0xEEC2.
;   0x45dd..0x4601  (36 bytes)
DATA_dibujos_de_la_receta:
	defb 098h,099h,000h,09bh,000h,09dh,092h,093h,000h,095h,0ffh,0b8h,0b9h,000h,0bbh,0b2h	; 45dd  ................
	defb 0b3h,0ffh,0a8h,0a9h,0aah,0abh,0ach,0adh,0a2h,0a3h,0a4h,0a5h,0ffh,0c8h,0c9h,0cah	; 45ed  ................
	defb 0cbh,0c2h,0c3h,0ffh	; 45fd

; ======================================================================
; CODIGO 0x4601..0x4688  (135 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; El desplegador: lee un dibujo comprimido y lo escribe en la RAM
; ----------------------------------------------------------------------
DESPLIEGA:		; Escribe en el buffer de HL el dibujo comprimido de DE
	ld a,005h		;4601   ; IX se queda apuntando cinco bytes mas alla del destino
	call HL_MAS_A		;4603
	push hl			;4606
	pop ix		;4607
	inc de			;4609
	ld a,(de)			;460a   ; 0xFF cierra el dibujo
	cp 0ffh		;460b
	ret z			;460d
	cp 050h		;460e   ; 0x50 es un salto de linea: se vuelve arriba sin escribir nada
	jr z,DESPLIEGA		;4610
	and 007h		;4612
	jr nz,DESPLIEGA_MEDIA_FICHA		;4614
	bit 2,h		;4616
	jr nz,DESPLIEGA_UN_BYTE		;4618
DESPLIEGA_MEDIA_FICHA:
	add a,080h		;461a
DESPLIEGA_UN_BYTE:
	ld b,a			;461c   ; El byte siguiente del dibujo, sin los tres bits bajos
	ld a,(de)			;461d
	and 0f8h		;461e
	rra			;4620   ; Cuatro `rra`: el nibble alto es el dibujo
	rra			;4621
	rra			;4622
	rra			;4623
ESCRIBE_CON_LA_RUTINA_DE_LA_RAM:
	call 0e5f8h		;4624   ; `ld (IX+A),B` por la rutina de la RAM (ver 0x41B8): el Z80 no lo tiene
	jr nc,SIGUIENTE_COLUMNA		;4627
	inc a			;4629
	dec b			;462a
	call 0e5f8h		;462b
SIGUIENTE_COLUMNA:
	ld b,c			;462e
	inc a			;462f
	cp 005h		;4630   ; Cinco por vuelta, que es el ancho de la ficha
	jr z,DESPLIEGA		;4632
	or a			;4634
	jr ESCRIBE_CON_LA_RUTINA_DE_LA_RAM		;4635
DESPLIEGA_DESDE_AQUI:
	push de			;4637
	ex de,hl			;4638
	ld l,003h		;4639
	jr nc,SACA_LA_CUENTA		;463b
	dec l			;463d
SACA_LA_CUENTA:
	rra			;463e   ; Los seis bits bajos son la cuenta
	and 03fh		;463f
	ld b,a			;4641
	ld a,c			;4642   ; C queda con la altura de la ficha
	ld c,l			;4643
	push ix		;4644
	pop hl			;4646
VUELVE_AL_DESTINO:
	call HL_MAS_A		;4647   ; IX vuelve al principio del destino
	ld a,005h		;464a
	djnz VUELVE_AL_DESTINO		;464c
DESPLIEGA_UNA_FILA:
	push hl			;464e
DESPLIEGA_UNA_FICHA:
	ld b,c			;464f
DESPLIEGA_UN_PAR:
	ld a,(de)			;4650   ; 0xFF tambien cierra este tramo
	cp 0ffh		;4651
	jr z,DESPLIEGA_TERMINA		;4653
	ld (hl),a			;4655
	inc de			;4656
	inc hl			;4657
	ld a,(de)			;4658
	ld (hl),a			;4659
	inc de			;465a
	ld a,004h		;465b
	call HL_MAS_A		;465d
	djnz DESPLIEGA_UN_PAR		;4660
	pop hl			;4662
	dec h			;4663   ; Dos veces `dec h`: el buffer sube de dos en dos paginas
	dec h			;4664
	jr DESPLIEGA_UNA_FICHA		;4665
DESPLIEGA_TERMINA:
	pop de			;4667
	inc de			;4668
	ld a,(de)			;4669
	or a			;466a
	ret			;466b

; ----------------------------------------------------------------------
; El paso del juego: un fotograma
; ----------------------------------------------------------------------
UN_PASO:		; Cuenta el fotograma, elige el lector de mandos y despacha por el estado
	ld hl,0e003h		;466c   ; 0xE003 cuenta fotogramas y ademas es el indice del submodo (0x5135)
	inc (hl)			;466f
	ld a,(0e002h)		;4670   ; El bit 6 de 0xE002 es que hay partida en curso
	and 040h		;4673
	ld hl,049b9h		;4675   ; Jugando, 0x49B9: hacer parpadear el rotulo del jugador
	jr nz,DESPACHA_POR_EL_ESTADO		;4678   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,04859h		;467a   ; Y fuera de partida, leer las teclas del menu (0x4859)
DESPACHA_POR_EL_ESTADO:
	ld a,(0e000h)		;467d
	cp 008h		;4680
	jr z,LLAMA_AL_DESPACHADOR		;4682   ; El estado 8 es el unico que se salta el `push`: su `ret` vuelve al llamador
	push hl			;4684   ; Este `push` NO es para el despachador: 0x4026 saca su retorno con `pop` y termina en `jp (hl)`, asi que lo que queda encima de la pila es esta direccion y el `ret` de la rutina del estado aterriza en el lector de mandos
LLAMA_AL_DESPACHADOR:
	call DESPACHA		;4685   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS tabla_de_estados: Las quince palabras del despachador de 0x4050 del
;   cartucho, pegadas detras del `call` de 0x4685. El indice es (0xE000).
;   0x4688..0x46a6  (30 bytes)
DATA_tabla_de_estados:
	defb 0a6h,046h,0b1h,046h,0c3h,046h,0c8h,046h,0cah,046h,0d3h,046h,0dah,046h,0feh,046h	; 4688  .F.F.F.F.F.F.F.F
	defb 08ah,047h,0e2h,046h,009h,047h,024h,047h,02eh,047h,052h,047h,066h,047h	; 4698  .G.F.G$G.GRGfG	DISCO: datos distintos del cartucho (datos tabla_de_estados) (desde 0x469A, 2 bytes)

; ======================================================================
; CODIGO 0x46a6..0x4801  (347 bytes)
; ======================================================================


ESTADO_00_ARRANQUE:		; Sube los registros del VDP y deja la pantalla puesta
	call L_47EF		;46a6   ; DISCO: 27 bytes distintos del cartucho, con bytes de mas o de menos (tras ESTADO_00_ARRANQUE)
	call BORRA_LA_PANTALLA		;46a9
	call L_4C75		;46ac
	jr AVANZA_ESTADO		;46af   ; Y al estado siguiente por 0x471F
ESTADO_01_LOGOTIPO:		; Sube el KONAMI grande una fila cada dos fotogramas
	ld a,(0e003h)		;46b1   ; El bit 0 de 0xE003 al carry: solo se mueve en los fotogramas pares
	rra			;46b4
	ret nc			;46b5
	call L_4C95		;46b6   ; Mientras SUBE_LOGOTIPO no diga que ha terminado, no se sigue
	ret nz			;46b9
	ld hl,04b81h		;46ba   ; Y ya arriba, el rotulo VIDEO CARTRIDGE
	call PINTA_ROTULO		;46bd
	xor a			;46c0
	jr PONE_ESPERA_Y_AVANZA		;46c1
ESTADO_02_ESPERA:		; Descuenta 0xE004 y no hace nada mas
	ld hl,0e004h		;46c3
	dec (hl)			;46c6
	ret nz			;46c7
ESTADO_03_PASA:		; Pasa de largo al estado siguiente
	jr AVANZA_ESTADO		;46c8
ESTADO_04_PANTALLA:		; Limpia y monta la pantalla del titulo
	call BORRA_LA_PANTALLA		;46ca   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_49EA		;46cd
	xor a			;46d0   ; Sin espera: A vale 0 y ese es el temporizador que pone 0x471C
	jr PONE_ESPERA_Y_AVANZA		;46d1
ESTADO_05_ESPERA:		; Otra espera por 0xE004
	ld hl,0e004h		;46d3
	dec (hl)			;46d6
	ret nz			;46d7
	jr AVANZA_ESTADO		;46d8
ESTADO_06_MENU:		; Monta el menu de PLAY SELECT
	call BORRA_LA_PANTALLA		;46da   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call MONTA_EL_MENU		;46dd
	jr AVANZA_ESTADO		;46e0
ESTADO_09_VIDA_NUEVA:		; Descuenta una vida y anuncia de quien es el turno
	call BORRA_LA_PANTALLA		;46e2
	ld hl,0e050h		;46e5
	dec (hl)			;46e8   ; Una vida menos en el marcador del jugador activo
	call PINTA_EL_MARCADOR		;46e9
	ld a,(0e002h)		;46ec   ; El bit 5 de 0xE002 dice si hay dos jugadores; con uno solo no se anuncia
	and 020h		;46ef
	jr z,ESPERA_DEL_ANUNCIO		;46f1
	ld hl,04b76h		;46f3   ; El rotulo PLAYER 1, que 0x47C7 convierte en PLAYER 2 si toca
	call PINTA_ROTULO_DEL_JUGADOR		;46f6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,04fh		;46f9   ; 0x50 fotogramas leyendo el rotulo (0x4F y el `inc a` de 0x46FB)
ESPERA_DEL_ANUNCIO:
	inc a			;46fb
	jr PONE_ESPERA_Y_AVANZA		;46fc
ESTADO_07_ELIGE:		; Espera a que el jugador elija en el menu
	call PASO_DE_LA_INTRO		;46fe
	ld a,(0e00bh)		;4701   ; Hasta que 0xE00B no deja de ser cero, aqui se sigue
	and a			;4704
	ret z			;4705
ELEGIDO_EL_MODO:
	xor a			;4706
	jr PONE_ESTADO_13		;4707   ; Elegido, salta a 0x477C: estado 13 con 0x20 fotogramas por delante
ESTADO_10_EMPIEZA:		; Borra el anuncio y suelta al jugador
	ld hl,0e004h		;4709
	dec (hl)			;470c   ; Hasta que no se acaba la espera del anuncio, nada
	ret nz			;470d
	ld hl,04b76h		;470e   ; BORRA_DIBUJO sobre el mismo rotulo que se pinto: lo quita
	call BORRA_DIBUJO		;4711   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call EMPIEZA_LA_FASE		;4714
	ld hl,0e06fh		;4717   ; 0xE06F distinto de cero mientras el jugador siga vivo
	ld (hl),001h		;471a
PONE_ESPERA_Y_AVANZA:		; Deja A en 0xE004 y pasa al estado siguiente
	ld (0e004h),a		;471c
AVANZA_ESTADO:		; Sube 0xE000: el siguiente fotograma va otra rutina
	ld hl,0e000h		;471f
	inc (hl)			;4722
	ret			;4723
ESTADO_11_JUGANDO:		; El juego. Aqui se esta hasta que 0xE06F se apaga
	call PASO_DE_PARTIDA		;4724   ; 0x508B es un paso de partida entero
	ld a,(0e06fh)		;4727   ; Mientras 0xE06F no sea cero se sigue jugando; a cero, se avanza
	or a			;472a
	ret nz			;472b
	jr AVANZA_ESTADO		;472c
ESTADO_12_MUERTO:		; Mira si al jugador activo le quedan vidas
	ld a,(0e050h)		;472e   ; Si el marcador no esta a cero, aun le quedan: por 0x4748
	or a			;4731
	jr nz,MIRA_AL_OTRO_JUGADOR		;4732
	call BORRA_LA_PANTALLA		;4734   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,04b69h		;4737   ; El rotulo GAME OVER
	call PINTA_ROTULO_DEL_JUGADOR		;473a
	call PINTA_EL_MARCADOR		;473d
	ld a,00dh		;4740
	ld (0e000h),a		;4742
	xor a			;4745
	jr PONE_ESPERA_Y_AVANZA		;4746
MIRA_AL_OTRO_JUGADOR:
	ld a,(0e080h)		;4748
	or a			;474b
	jr nz,AVANZA_ESTADO		;474c
SIGUE_EL_OTRO:
	ld a,009h		;474e
	jr PONE_ESTADO_13		;4750
ESTADO_13_CAMBIA_TURNO:		; Cambia los dos marcadores de sitio y de mando
	ld hl,0e050h		;4752   ; Los 32 bytes de 0xE050 y los de 0xE080 se cambian entre si...
	ld de,0e080h		;4755
	ld b,020h		;4758
	call INTERCAMBIA		;475a
	ld hl,0e002h		;475d
	ld a,(hl)			;4760
	xor 080h		;4761   ; ...y el bit 7 de 0xE002 tambien, que es el joystick que lee 0x4838 del cartucho
	ld (hl),a			;4763
	jr SIGUE_EL_OTRO		;4764
ESTADO_14_FIN:		; Fin de partida, salvo que el otro jugador siga vivo
	ld hl,0e004h		;4766
	dec (hl)			;4769
	ret nz			;476a
	ld a,(0e080h)		;476b   ; Si al otro le quedan vidas, se le devuelve el turno
	or a			;476e
	jr nz,VUELVE_AL_TURNO		;476f
	ld hl,0e002h		;4771
	ld a,(hl)			;4774
	and 0bfh		;4775   ; Se apaga el bit 6 de 0xE002 antes de volver al principio
	ld (hl),a			;4777
	jr ELEGIDO_EL_MODO		;4778
VUELVE_AL_TURNO:		; Estado 13 con 0x20 fotogramas de margen
	ld a,00dh		;477a
PONE_ESTADO_13:
	ld (0e000h),a		;477c
	ld a,020h		;477f
	ld (0e004h),a		;4781
	ret			;4784
ARRANCA_LA_PARTIDA:
	call L_48A9		;4785
	jr AVANZA_ESTADO		;4788
ESTADO_08_DEMO:		; El unico al que se entra sin `push`: su `ret` vuelve al llamador
	ld a,(0e001h)		;478a
	or a			;478d
	jr nz,CUENTA_Y_PARPADEA		;478e
	call BORRA_LA_PANTALLA		;4790   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_49EA		;4793
	ld a,050h		;4796
	ld (0e004h),a		;4798
	ld a,089h		;479b   ; Un sonido antes de arrancar la demostracion
	call 0c82ch		;479d   ; DISCO: al gancho (pide_1) en vez de `call SUENA_ESTO`
	ld hl,0e001h		;47a0   ; 0xE001 lleva la cuenta de por donde va la demostracion
	inc (hl)			;47a3
	ret			;47a4
CUENTA_Y_PARPADEA:		; Descuenta 0xE004 y hace parpadear la linea elegida del menu
	ld hl,0e004h		;47a5
	dec (hl)			;47a8
	jr z,ARRANCA_LA_PARTIDA		;47a9
	ld a,(hl)			;47ab
	and 008h		;47ac   ; El bit 3 del temporizador: ocho fotogramas encendido y ocho apagado
	jp nz,L_49EA		;47ae   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0e002h)		;47b1
	bit 4,a		;47b4
	jr nz,LA_FILA_DEL_MENU		;47b6
	add a,040h		;47b8   ; Sin el bit 4 de 0xE002 se suma 0x40: la otra pareja de lineas del menu
LA_FILA_DEL_MENU:
	and 060h		;47ba
	add a,a			;47bc
	ld e,a			;47bd
	ld d,03ah		;47be   ; VRAM 0x3A00 y pico: la fila del menu, 32 bytes que se borran
	ld bc,00020h		;47c0
	xor a			;47c3
	jp L_4A2C		;47c4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
PINTA_ROTULO_DEL_JUGADOR:		; Pinta el dibujo de HL y, si juega el segundo, le cambia el 1 por el 2
	call PINTA_DIBUJO		;47c7
	ld a,(0e002h)		;47ca
	or a			;47cd
	ret p			;47ce   ; Con el bit 7 de 0xE002 apagado juega el primero y no hay nada que cambiar
	ld a,032h		;47cf   ; 0x32 es el '2' en ASCII, encima del '1' que acaba de pintar
	dec de			;47d1
	call L_4020		;47d2   ; DISCO: 18 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_ROTULO_DEL_JUGADOR)
	ret			;47d5
L_47D6:
	call 0c8a6h		;47d6
	ld a,007h		;47d9
	ld e,0b8h		;47db
	call 00093h		;47dd   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,0d0h		;47e0   ; 0xD0 es el sonido del arranque
	call 0c82ch		;47e2
	ld de,00000h		;47e5   ; 0x4000 bytes a cero: la VRAM entera, de golpe
	ld bc,04000h		;47e8
	xor a			;47eb
	call L_4A2C		;47ec   ; DISCO: 19 bytes distintos del cartucho, con bytes de mas o de menos (tras ARRANCA_EL_SONIDO)
L_47EF:
	ld hl,04801h		;47ef
	ld b,008h		;47f2
	ld c,000h		;47f4
L_47F6:
	push bc			;47f6
	ld b,(hl)			;47f7
	call 00047h		;47f8   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;47fb
	inc c			;47fc
	inc hl			;47fd
	djnz L_47F6		;47fe
	ret			;4800

; ----------------------------------------------------------------------
; DATOS registros_del_vdp: Los ocho registros del VDP. 0x4813 del cartucho los
;   copia a 0xE038 y los escribe uno a uno con `call 0x401A del cartucho`
;   subiendo D de 0x80 a 0x87: R0=0x02, R1=0xE2, R2=0x0E, R3=0x7F, R4=0x07,
;   R5=0x76, R6=0x03, R7=0xE1. Es SCREEN 2 con sprites de 16x16. (con 1 bytes
;   distintos del cartucho)
;   0x4801..0x4809  (8 bytes)
DATA_registros_del_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0e4h	; 4801  .....v..

; ======================================================================
; CODIGO 0x4809..0x4878  (111 bytes)
; ======================================================================


L_4809:
	di			;4809   ; DISCO: 5 bytes distintos del cartucho, con bytes de mas o de menos (tras datos registros_del_vdp)
	ld a,00fh		;480a
	ld e,08fh		;480c
	ld hl,0e002h		;480e
	bit 7,(hl)		;4811
	jr z,L_4817		;4813
	set 6,e		;4815   ; DISCO: 18 bytes distintos del cartucho, con bytes de mas o de menos (tras PUERTO_DEL_JOYSTICK)
L_4817:
	call 00093h		;4817   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e002h)		;481a
	bit 4,a		;481d
	jr nz,L_4833		;481f
	ld a,00eh		;4821
	di			;4823
	call 00096h		;4824   ; BIOS RDPSG - Reads value from PSG-register
	ei			;4827
	cpl			;4828
	and 03fh		;4829   ; Seis bits: cuatro direcciones y dos botones
GUARDA_LO_PULSADO:
	ld hl,0e009h		;482b   ; 0xE009 es lo pulsado ahora; 0xE008, lo del fotograma anterior
	ld c,(hl)			;482e   ; Lo que habia en 0xE009 se aparta antes de pisarlo...
	ld (hl),a			;482f
	dec hl			;4830
	ld (hl),c			;4831   ; ...y baja a 0xE008; asi se puede ver el flanco del boton y no si esta pulsado
	ret			;4832
L_4833:
	ld a,007h		;4833   ; DISCO: 15 bytes distintos del cartucho, con bytes de mas o de menos (tras LEE_TECLADO)
	call 00141h		;4835   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4838
	rrca			;4839
	and 020h		;483a
	ld e,a			;483c
	ld a,008h		;483d
	call 00141h		;483f   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4842
	rrca			;4843   ; Dos `rrca` colocan las flechas donde las pone el joystick
	rrca			;4844
	ld b,a			;4845
	and 004h		;4846   ; IZQUIERDA al bit 2
	or e			;4848
	ld c,a			;4849
	ld a,b			;484a   ; Se guarda lo que se lleva armado
	rrca			;484b
	rrca			;484c
	ld b,a			;484d
	and 018h		;484e   ; DERECHA al bit 3 y ESPACIO al bit 4
	or c			;4850
	ld c,a			;4851
	ld a,b			;4852   ; Y lo que queda por colocar
	rrca			;4853
	and 003h		;4854   ; ARRIBA al bit 0 y ABAJO al bit 1
	or c			;4856
	jr GUARDA_LO_PULSADO		;4857   ; DISCO: 5 bytes distintos del cartucho, con bytes de mas o de menos (tras LEE_TECLADO) | Y a guardar en 0xE009/0xE008 por el mismo sitio que el joystick
L_4859:
	xor a			;4859
	call 00141h		;485a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;485d
	and 01eh		;485e   ; Solo los bits 1 a 4, y se bajan uno: quedan las teclas 1, 2, 3 y 4
	rra			;4860
	dec a			;4861
	cp 008h		;4862   ; De 8 en adelante, nada que hacer
	ret nc			;4864
	ld hl,04878h		;4865   ; Y el numero se traduce por la tabla de 0x4878
	call HL_MAS_A		;4868   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;486b
	or a			;486c
	ret z			;486d
	ld (0e002h),a		;486e
	ld hl,00008h		;4871
	ld (0e000h),hl		;4874
	ret			;4877

; ----------------------------------------------------------------------
; DATOS tabla_de_teclas_de_menu: Las ocho teclas de la fila 0 del teclado,
;   traducidas: 0x4865 entra aqui con la tecla ya reducida a 0-7 y saca de
;   esta tabla lo que devuelve.
;   0x4878..0x4880  (8 bytes)
DATA_tabla_de_teclas_de_menu:
	defb 040h,060h,000h,050h,000h,000h,000h,070h	; 4878  @`.P...p

; ======================================================================
; CODIGO 0x4880..0x48d9  (89 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Montar la pantalla del titulo
; ----------------------------------------------------------------------
MONTA_EL_TITULO:		; Sube la fuente, el logotipo grande y el rotulo de abajo
	ld de,04008h		;4880
	ld a,070h		;4883
	call SUBE_FUENTE_COLOR		;4885
	call PINTA_LOGOTIPO		;4888   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call SUBE_FUENTE		;488b
	call MONTA_PANTALLA_TITULO		;488e
	ld hl,04b92h		;4891   ; VIDEO CARTRIDGE, el rotulo del pie
	call PINTA_ROTULO		;4894
	ld de,04038h		;4897   ; Ocho tandas de 0x1F8 bytes con el mismo 0x60 en la VRAM 0x4038: pinta de un color de golpe toda la tabla de color
	ld bc,001f8h		;489a
	ld a,060h		;489d
PINTA_UN_BYTE_DE_COLOR:
	call L_4020		;489f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Un byte por vuelta, 0x1F8 por tanda
	inc de			;48a2
	dec c			;48a3
	jr nz,PINTA_UN_BYTE_DE_COLOR		;48a4
	djnz PINTA_UN_BYTE_DE_COLOR		;48a6   ; Ocho tandas: la tabla de color entera
	ret			;48a8

; ----------------------------------------------------------------------
; Empezar una partida: borrar la RAM del juego y repartir vidas
; ----------------------------------------------------------------------
L_48A9:
	ld hl,0e043h		;48a9   ; De 0xE043 en adelante: los marcadores y todo lo que hay debajo
	ld bc,007bch		;48ac   ; 0x7BC bytes, o sea hasta 0xE7FF; el record (0xE040) NO se borra
	ld d,h			;48af
	ld e,l			;48b0
	inc e			;48b1
	ld (hl),000h		;48b2
	ldir		;48b4
	ld hl,048d9h		;48b6   ; Los dos bytes de 0x48D9, `03 01`, al marcador del jugador activo: tres vidas
	ld de,0e050h		;48b9
	ld bc,00002h		;48bc
	ldir		;48bf
	call MONTA_EL_MAPA		;48c1
	call REPARTE_LOS_MARCADORES		;48c4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e002h)		;48c7   ; El bit 5 de 0xE002 es que juegan dos...
	and 020h		;48ca
	ret z			;48cc
	ld hl,0e050h		;48cd   ; ...y entonces los 32 bytes del jugador se copian tal cual al segundo
	ld de,0e080h		;48d0
	ld bc,00020h		;48d3
	ldir		;48d6
	ret			;48d8

; ----------------------------------------------------------------------
; DATOS vidas_al_empezar: Los dos bytes con los que arranca cada jugador, `03
;   01`, que 0x48B6 copia a 0xE050: tres vidas y el 1 de la primera zona.
;   0x48d9..0x48db  (2 bytes)
DATA_vidas_al_empezar:
	defb 003h,001h	; 48d9

; ======================================================================
; CODIGO 0x48db..0x4ac3  (488 bytes)
; ======================================================================


MONTA_EL_MENU:
	xor a			;48db
	ld (0e00bh),a		;48dc
	call PINTA_EL_MARCADOR		;48df
	jp EMPIEZA_LA_INTRO		;48e2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
APAGA_LOS_SPRITES:		; Un 0xD0 en la primera ficha: el VDP deja de pintar de ahi para abajo
	ld de,03b00h		;48e5
	ld a,0d0h		;48e8
	jp L_4020		;48ea

; ----------------------------------------------------------------------
; Sumar puntos, dar vidas extra y llevar el record
; ----------------------------------------------------------------------
SUMA_PUNTOS:		; Suma DE al marcador del jugador, en BCD
	ld a,(0e002h)		;48ed   ; El bit 6 de 0xE002, subido al 7 por el `add a,a`: sin el no se puntua, que es lo que pasa mientras corre la demostracion
	add a,a			;48f0
	ret p			;48f1
	ld hl,0e046h		;48f2   ; El acarreo del `add a,a` trae el bit 7: 0xE043 el primer jugador, 0xE046 el segundo
	jr nc,SUMA_EL_BYTE_BAJO		;48f5
	ld l,043h		;48f7
SUMA_EL_BYTE_BAJO:
	ld a,(hl)			;48f9
	add a,e			;48fa   ; Byte bajo, y `daa` porque el marcador es BCD
	daa			;48fb
	ld (hl),a			;48fc
	ld e,a			;48fd
	inc l			;48fe
	ld a,(hl)			;48ff
	adc a,d			;4900   ; Byte de en medio, con el acarreo
	daa			;4901
	ld (hl),a			;4902
	ld d,a			;4903
	inc hl			;4904
	jr nc,MIRA_EL_RECORD		;4905
	ld a,(hl)			;4907   ; Byte alto, que solo recibe el acarreo
	add a,001h		;4908
	daa			;490a
	ld (hl),a			;490b
	jr nc,MIRA_VIDA_EXTRA		;490c   ; Sin acarreo aqui no hay desbordamiento y se sigue por 0x491B
	ld bc,09999h		;490e   ; Pasado el 999999, lo que se planta en el maximo es EL RECORD
	ld (0e040h),bc		;4911   ; (0xE040-0xE042); los puntos del jugador dan la vuelta y siguen
	ld (0e041h),bc		;4915
	jr PINTA_EL_RECORD		;4919
MIRA_VIDA_EXTRA:		; 0xE052 es el proximo escalon: al alcanzarlo, una vida mas
	ld a,(0e052h)		;491b   ; Se compara el byte ALTO del marcador, asi que el escalon son decenas de millar
	cp (hl)			;491e
	jr nc,MIRA_EL_RECORD		;491f
	push de			;4921
	push hl			;4922
	add a,002h		;4923   ; El siguiente escalon, 2 mas en BCD: la vida extra cae cada 20.000 puntos
	daa			;4925
	jr nc,GUARDA_EL_ESCALON		;4926
	ld a,0ffh		;4928   ; Y al pasarse, 0xFF: ya no hay mas vidas extra en esa partida
GUARDA_EL_ESCALON:
	ld (0e052h),a		;492a
	ld hl,0e050h		;492d   ; La vida
	inc (hl)			;4930
	call PINTA_LAS_VIDAS		;4931
	ld a,005h		;4934   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y el sonido de haberla ganado
	call 0c82ch		;4936
	pop hl			;4939
	pop de			;493a
MIRA_EL_RECORD:		; Si el marcador ha pasado al record, lo sustituye
	ld a,(0e042h)		;493b   ; Primero el byte alto de los dos
	ld b,(hl)			;493e
	sub b			;493f
	jr c,EL_RECORD_ES_ESTE		;4940
	jr nz,PINTA_LOS_DEL_JUGADOR		;4942   ; Si es distinto y no hay acarreo, el jugador va por delante y ya esta
	ld hl,(0e040h)		;4944   ; Iguales por arriba, hay que mirar los dos bytes de abajo
	sbc hl,de		;4947
	jr nc,PINTA_LOS_DEL_JUGADOR		;4949
EL_RECORD_ES_ESTE:
	ld (0e040h),de		;494b   ; Y el record pasa a ser el marcador de este jugador
	ld a,b			;494f
	ld (0e042h),a		;4950
	jr PINTA_EL_RECORD		;4953
PINTA_EL_MARCADOR:		; Sube a la pantalla los rotulos HI, ZONE, 1P y 2P
	ld hl,04ac3h		;4955
	call PINTA_DIBUJO		;4958   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
PINTA_MARCADOR_ENTERO:		; Los rotulos, los dos marcadores, el record, la zona y las vidas
	ld a,(0e002h)		;495b
	bit 5,a		;495e   ; El bit 5 de 0xE002: con un solo jugador no se pinta el marcador del otro
	jr z,PINTA_VIDAS_Y_ZONA		;4960
	ld hl,04ad7h		;4962
	call PINTA_DIBUJO		;4965   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e002h)		;4968
	xor 080h		;496b   ; Se le da la vuelta al bit del jugador para pintar el del contrario
	call PINTA_PUNTOS		;496d
PINTA_VIDAS_Y_ZONA:
	call PINTA_LAS_VIDAS		;4970
	call PINTA_LA_ZONA_EN_CURSO		;4973
PINTA_EL_RECORD:
	ld hl,0e042h		;4976   ; El record, 0xE040-0xE042, en la VRAM 0x3AD8
	ld de,03ad8h		;4979
	call PINTA_BCD		;497c
PINTA_LOS_DEL_JUGADOR:
	ld a,(0e002h)		;497f
PINTA_PUNTOS:		; El marcador del jugador que diga el bit 7 de A
	ld de,03ac4h		;4982
	ld hl,0e048h		;4985
	add a,a			;4988   ; El acarreo saca el bit 7: el primero en 0x3AC4, el segundo en 0x3ACE
	jr nc,PINTA_BCD		;4989
	ld e,0ceh		;498b
	ld hl,0e045h		;498d
PINTA_BCD:		; Pinta B bytes BCD de HL hacia atras, en la VRAM DE
	ld b,003h		;4990
	jr L_499C		;4992
PINTA_LA_ZONA_EN_CURSO:
	ld de,03af0h		;4994   ; La zona en curso, un solo byte, en la VRAM 0x3AF0
	ld hl,0e051h		;4997
	ld b,001h		;499a
L_499C:
	ld c,0ffh		;499c   ; DISCO: 28 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_UN_BYTE_BCD)
L_499E:
	ld a,(hl)			;499e
	and 0f0h		;499f
	rra			;49a1
	rra			;49a2
	rra			;49a3
	rra			;49a4
	or 030h		;49a5
	and c			;49a7
	call L_4020		;49a8
	inc de			;49ab
	ld a,(hl)			;49ac
	and 00fh		;49ad
	or 030h		;49af
	call L_4020		;49b1
	dec hl			;49b4   ; Se avanza en la VRAM y se retrocede en la RAM: el BCD va al reves
	inc de			;49b5
	djnz L_499E		;49b6
	ret			;49b8
PARPADEA_EL_JUGADOR:		; Enciende y apaga el rotulo 1P/2P mientras se juega
	ld hl,(0e002h)		;49b9   ; L es 0xE002, las banderas, y H es 0xE003, el contador de fotogramas
	ld a,01fh		;49bc   ; Los cinco bits bajos a cero: esto solo pasa una vez cada 32 fotogramas
	and h			;49be
	ret nz			;49bf
	ld c,a			;49c0
	bit 5,h		;49c1   ; Y el bit 5 del contador decide: C queda a 0 o a 0xFF...
	jr z,ELIGE_EL_ROTULO		;49c3
	dec c			;49c5
ELIGE_EL_ROTULO:
	bit 7,l		;49c6   ; El bit 7 de las banderas dice cual de los dos rotulos, 1P o 2P
	ld hl,04ad1h		;49c8
	jr z,PINTA_O_BORRA		;49cb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,04ad7h		;49cd
PINTA_O_BORRA:
	jp PINTA_TRAMO		;49d0   ; ...y se entra en el pintor por 0x4040, saltandose las dos puertas: con C a 0xFF pinta y con C a 0 borra. El parpadeo es la misma rutina
PINTA_LAS_VIDAS:		; Cinco huecos en la VRAM, de derecha a izquierda
	ld de,03ae7h		;49d3
	ld a,(0e050h)		;49d6   ; Las vidas que le quedan al jugador activo
	ld c,a			;49d9
	ld b,005h		;49da
	ld a,09ch		;49dc   ; 0x9C es el tile de la navecita del marcador
NAVE_O_HUECO:
	dec c			;49de   ; Gastadas las vidas, el resto de los huecos se pintan con el tile 0
	jp p,PINTA_UNA_VIDA		;49df   ; DISCO: 16 bytes distintos del cartucho, con bytes de mas o de menos (tras NAVE_O_HUECO)
	xor a			;49e2
PINTA_UNA_VIDA:
	call L_4020		;49e3
	dec de			;49e6
	djnz NAVE_O_HUECO		;49e7
	ret			;49e9
L_49EA:
	ld bc,0e007h		;49ea
	call 00047h		;49ed   ; BIOS WRTVDP - Writes data in the VDP-register
PINTA_DOS_FILAS:		; Dos filas de tiles seguidos, 0x0F cada una
	ld a,007h		;49f0
	ld de,038a9h		;49f2   ; VRAM 0x38A9, y la segunda en 0x38C9: una fila mas abajo
	ld c,002h		;49f5
LA_SEGUNDA_FILA:
	ld b,00fh		;49f7
PINTA_UN_TILE_DE_LA_FILA:
	call L_4020		;49f9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Un tile por casilla, y el codigo sube con la columna
	inc de			;49fc
	inc a			;49fd
	djnz PINTA_UN_TILE_DE_LA_FILA		;49fe
	dec c			;4a00   ; Hecha la primera fila, la segunda
	ld de,038c9h		;4a01
	jr nz,LA_SEGUNDA_FILA		;4a04
	ld de,038ech		;4a06   ; Y un tile suelto en la VRAM 0x38EC
	call L_4020		;4a09   ; DISCO: 77 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_UN_TILE_DE_LA_FILA)
	ld hl,04addh		;4a0c
	jp PINTA_DIBUJO		;4a0f
VDP_ESCRITURA:		; Como VDP_DIRECCION, pero poniendo el bit 6: para escribir
	ex af,af'			;4a12   ; A se guarda en A' para no pisarlo: la direccion se manda con DE
	set 6,d		;4a13
	call L_4009		;4a15
	res 6,d		;4a18
	ld a,(00007h)		;4a1a
	exx			;4a1d
	ld c,a			;4a1e
	exx			;4a1f
	ex af,af'			;4a20
	ret			;4a21
BORRA_LA_PANTALLA:		; Apaga los sprites y deja a cero la tabla de nombres
	call APAGA_LOS_SPRITES		;4a22
	ld bc,00300h		;4a25   ; 0x300 bytes desde la VRAM 0x7800: las 24 filas de los tres tercios
BORRA_LA_TABLA_DE_NOMBRES:
	ld de,07800h		;4a28
	xor a			;4a2b
L_4A2C:
	call VDP_ESCRITURA		;4a2c
L_4A2F:
	ex af,af'			;4a2f
L_4A30:
	ex af,af'			;4a30
	exx			;4a31
	out (c),a		;4a32
	exx			;4a34
	ex af,af'			;4a35
	dec bc			;4a36   ; BC lleva la cuenta de lo que falta
	ld a,b			;4a37
	or c			;4a38
	jr nz,L_4A30		;4a39
	ei			;4a3b
	ret			;4a3c
VUELCA_VRAM:		; Lo mismo, pero tomando cada byte de HL
	ld a,(hl)			;4a3d
	inc hl			;4a3e
	jr L_4A2F		;4a3f
L_4A41:
	call VDP_ESCRITURA		;4a41
L_4A44:
	ld a,(hl)			;4a44
	exx			;4a45
	out (c),a		;4a46
	exx			;4a48
	inc hl			;4a49
CIERRA_EL_BUCLE_DE_VRAM:		; El final compartido de LLENA_VRAM y VUELCA_VRAM: descuenta BC y devuelve las interrupciones
	dec bc			;4a4a   ; Se descuenta y se sigue mientras quede
	ld a,b			;4a4b
	or c			;4a4c
	jr nz,L_4A44		;4a4d
	ei			;4a4f   ; Las interrupciones vuelven aqui, no antes
	ret			;4a50
COPIA_VRAM_A_VRAM:		; BC bytes de la VRAM DE a la VRAM HL
	call L_4003		;4a51   ; Un byte de la VRAM DE...
	ex de,hl			;4a54
	call L_4020		;4a55   ; ...a la VRAM HL; VPEEK y VPOKE mandan la direccion cada vez
	ex de,hl			;4a58
	inc hl			;4a59
	inc de			;4a5a
	dec bc			;4a5b
	ld a,c			;4a5c
	or b			;4a5d
	jr nz,COPIA_VRAM_A_VRAM		;4a5e
	ret			;4a60
REPITE_LOS_PATRONES:		; Copia el tercio de arriba de la tabla de patrones en los otros dos
	ld de,02000h		;4a61   ; De la VRAM 0x2000 a la 0x2800, y luego de la 0x2800 a la 0x3000
	ld hl,02800h		;4a64
EL_TERCER_TERCIO:
	ld bc,00800h		;4a67
	call COPIA_VRAM_A_VRAM		;4a6a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld bc,00800h		;4a6d
	jr COPIA_VRAM_A_VRAM		;4a70
REPITE_TERCIOS:		; Los patrones y, detras, la tabla de color
	call REPITE_LOS_PATRONES		;4a72
	ld de,00000h		;4a75   ; Y lo mismo con el color, que empieza en la VRAM 0x0000
	ld hl,00800h		;4a78
	jr EL_TERCER_TERCIO		;4a7b

; ----------------------------------------------------------------------
; La fuente de las letras no esta en el cartucho: se copia de la BIOS
; ----------------------------------------------------------------------
SUBE_FUENTE:		; Sube 0x180 bytes de la fuente del MSX y les da color
	ld a,0f0h		;4a7d
	ld de,00180h		;4a7f
	ld c,080h		;4a82
	jr LLENA_EL_COLOR_Y_SUBE		;4a84
SUBE_FUENTE_COLOR:		; Igual, pero con el color y el desplazamiento ya puestos por el llamador
	ld c,088h		;4a86
LLENA_EL_COLOR_Y_SUBE:
	push bc			;4a88
	ld bc,00180h		;4a89   ; Primero el color: 0x180 bytes seguidos desde la VRAM DE
	call L_4A2C		;4a8c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop bc			;4a8f
	ld hl,(00004h)		;4a90   ; La direccion 0x0004 de la ROM del BASIC es CGTBL, el puntero a la fuente del MSX. Las letras y las cifras de este juego son las de la maquina, no dibujos del cartucho
	ld b,001h		;4a93   ; BC queda en 0x0180 o 0x0188: 0x180/8 = 48, o sea el caracter '0'
	add hl,bc			;4a95
	ld a,020h		;4a96   ; Y a D se le suman 0x20: DE pasa de la tabla de color a la de patrones
	add a,d			;4a98
	ld d,a			;4a99
	ld bc,00180h		;4a9a   ; 0x180 bytes son 48 caracteres: del '0' al '_', cifras y mayusculas
	call L_4A41		;4a9d   ; DISCO: 11 bytes distintos del cartucho, con bytes de mas o de menos (tras LLENA_EL_COLOR_Y_SUBE)
	jp REPITE_TERCIOS		;4aa0
PINTA_ROTULO:		; Lee la direccion de VRAM y va soltando tramos hasta el 0x00
	ld e,(hl)			;4aa3   ; Los dos primeros bytes de cada tramo son la direccion de la VRAM
	inc hl			;4aa4
	ld d,(hl)			;4aa5
	inc hl			;4aa6
L_4AA7:
	call VDP_ESCRITURA		;4aa7
LEE_EL_BYTE_DE_MANDO:
	ld a,(hl)			;4aaa   ; Del byte de mando se aparta lo que vale sin el bit 7, que es la cuenta
	and 07fh		;4aab
	ld c,a			;4aad
	ld a,(hl)			;4aae
	inc hl			;4aaf
	jr nz,PINTA_TRAMO_ROTULO		;4ab0   ; DISCO: 18 bytes distintos del cartucho, con bytes de mas o de menos (tras LEE_EL_BYTE_DE_MANDO) | Cuenta distinta de cero: hay tramo que pintar, por 0x4AB6
	cp c			;4ab2
	jr nz,PINTA_ROTULO		;4ab3
	ret			;4ab5
PINTA_TRAMO_ROTULO:		; Con el bit 7, C bytes seguidos de la lista; sin el, C veces el mismo
	ld b,000h		;4ab6
	cp c			;4ab8
	push af			;4ab9
	call nz,L_4A44		;4aba   ; Con el bit 7 puesto se vuelcan C bytes DISTINTOS: 0x4A44 lee uno por vuelta...
	pop af			;4abd
	call z,VUELCA_VRAM		;4abe   ; ...y sin el se repite UNO C veces: 0x4A3D lee el byte una sola vez y 0x4A30 lo suelta en bucle
	jr LEE_EL_BYTE_DE_MANDO		;4ac1

; ----------------------------------------------------------------------
; DATOS rotulos_de_pantalla_4AC3: parte (0x4AED-0x4C8D del cartucho) de
;   rotulos_de_pantalla: Los rotulos con su direccion de VRAM delante: HI,
;   ZONE, 1P, 2P (0x4AC3), PLAY SELECT (0x4ADF), las cuatro lineas del menu en
;   numeros de tile (0x4AEB-0x4B5A), el logotipo pequeno con el ano en VRAM
;   0x390B (0x4B5B), GAME OVER (0x4B6B), PLAYER 1 (0x4B78) y VIDEO CARTRIDGE
;   (0x4BAA del cartucho). Ocho `ld hl,nn` los apuntan. (con 202 bytes
;   distintos del cartucho)
;   0x4ac3..0x4c63  (416 bytes)
DATA_rotulos_de_pantalla_4AC3:
	defb 0d5h,03ah,048h,049h,040h,0feh,0ebh,03ah,05ah,04fh,04eh,045h,040h,0feh,0c1h,03ah	; 4ac3  .:HI@..:ZONE@..:
	defb 031h,050h,040h,0ffh,0cbh,03ah,032h,050h,040h,0ffh,0abh,039h,050h,04ch,041h,059h	; 4ad3  1P@..:2P@..9PLAY
	defb 000h,053h,045h,04ch,045h,043h,054h,0feh,004h,03ah,001h,010h,02ch,02dh,000h,001h	; 4ae3  .SELECT..:..,-..
	defb 020h,01ch,011h,029h,015h,022h,000h,000h,02eh,02fh,000h,01ah,01fh,029h,023h,024h	; 4af3   ..).".../...)#$
	defb 019h,013h,01bh,0feh,044h,03ah,002h,010h,02ch,02dh,000h,002h,020h,01ch,011h,029h	; 4b03  ....D:..,-.. ..)
	defb 015h,022h,023h,000h,02eh,02fh,000h,01ah,01fh,029h,023h,024h,019h,013h,01bh,0feh	; 4b13  ."#../...)#$....
	defb 084h,03ah,003h,010h,02ch,02dh,000h,001h,020h,01ch,011h,029h,015h,022h,000h,000h	; 4b23  .:..,-.. ..)."..
	defb 02eh,02fh,000h,01bh,015h,029h,012h,01fh,011h,022h,014h,0feh,0c4h,03ah,004h,010h	; 4b33  ./...)..."...:..
	defb 02ch,02dh,000h,002h,020h,01ch,011h,029h,015h,022h,023h,000h,02eh,02fh,000h,01bh	; 4b43  ,-.. ..)."#../..
	defb 015h,029h,012h,01fh,011h,022h,014h,0feh,00bh,039h,03ah,03bh,03ch,03dh,03eh,03fh	; 4b53  .)..."...9:.<=>?
	defb 000h,031h,039h,038h,033h,0ffh,06bh,039h,047h,041h,04dh,045h,000h,000h,04fh,056h	; 4b63  .1983.k9GAME..OV
	defb 045h,052h,0feh,02ch,039h,050h,04ch,041h,059h,045h,052h,000h,031h,0ffh,04ah,039h	; 4b73  ER.,9PLAYER.1.J9	DISCO: datos distintos del cartucho (datos rotulos_de_pantalla) (desde 0x4B81, 17 bytes)
	defb 00ch,07ah,080h,06ch,039h,088h,053h,04fh,046h,054h,057h,041h,052h,045h,000h,038h	; 4b83  .z.l9.SOFTWARE.8
	defb 060h,090h,003h,00fh,01fh,01fh,01eh,01fh,01fh,00fh,0e0h,0f8h,0f8h,038h,008h,001h	; 4b93  `............8..
	defb 0c1h,0f1h,005h,000h,003h,0c3h,005h,000h,083h,0bbh,0bfh,0bfh,005h,000h,083h,0c0h	; 4ba3  ................
	defb 0f1h,0f1h,005h,000h,083h,078h,0feh,0ceh,005h,000h,083h,077h,07fh,07fh,008h,000h	; 4bb3  .....x.....w....
	defb 090h,007h,01fh,03fh,07eh,078h,0f8h,0f0h,0f0h,0e0h,0f0h,0f0h,010h,000h,001h,003h	; 4bc3  ...?~x..........
	defb 003h,004h,000h,084h,078h,0feh,0ffh,0cfh,005h,038h,083h,03bh,03fh,03fh,005h,000h	; 4bd3  ....x....8..??..
	defb 083h,0c3h,0f3h,0f3h,005h,000h,083h,0b9h,0f9h,0f8h,005h,000h,083h,0fch,0feh,01eh	; 4be3  ................
	defb 0b1h,003h,000h,000h,010h,01ch,01fh,01fh,00fh,0f9h,07dh,03dh,03dh,07dh,0fch,0f8h	; 4bf3  ..........}==}..
	defb 0e0h,0c3h,0c3h,0c3h,0c3h,0e7h,0ffh,0ffh,03bh,0bch,0b8h,0b8h,0b8h,0bch,0bfh,0bfh	; 4c03  ................
	defb 0bbh,07bh,03bh,03bh,03bh,07bh,0f1h,0f1h,0c0h,087h,0ffh,0ffh,080h,0c1h,0ffh,0ffh	; 4c13  .{...{..........
	defb 07eh,078h,007h,070h,008h,000h,088h,0f0h,0f0h,0f8h,078h,07eh,03fh,01fh,007h,004h	; 4c23  ~x.p......x~?...
	defb 007h,084h,013h,0f3h,0f1h,0e0h,004h,087h,096h,0cfh,0ffh,0feh,078h,0bch,0b8h,0b8h	; 4c33  ............x...
	defb 0b8h,03ch,03fh,03fh,03bh,07bh,03bh,03bh,03bh,07bh,0f3h,0f3h,0c3h,0c0h,081h,005h	; 4c43  .<??.{...{......
	defb 083h,089h,081h,00eh,0feh,0feh,08eh,08eh,0feh,0feh,0efh,005h,038h,003h,000h,000h	; 4c53  ............8...

; ======================================================================
; CODIGO 0x4c63..0x4cc7  (100 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Mas ayudas de VRAM
; ----------------------------------------------------------------------
LLENA_VRAM_HL:		; Como LLENA_VRAM, pero con la direccion en HL
	ex de,hl			;4c63
	call L_4A2C		;4c64   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ex de,hl			;4c67
	ret			;4c68
COPIA_A_VRAM:		; Vuelca B bytes de HL en la VRAM DE y deja DE detras
	ld c,b			;4c69
	ld b,000h		;4c6a
	push bc			;4c6c
	call L_4A41		;4c6d   ; DISCO: 80 bytes distintos del cartucho, con bytes de mas o de menos (tras COPIA_A_VRAM)
	pop bc			;4c70
	ex de,hl			;4c71
	add hl,bc			;4c72   ; DE se queda apuntando al final de lo copiado: se puede encadenar
	ex de,hl			;4c73
	ret			;4c74
L_4C75:
	ld a,00eh		;4c75
	ld (0e00ah),a		;4c77
	ld hl,03aaah		;4c7a
	ld (0e00eh),hl		;4c7d
	ret			;4c80
PINTA_LOGOTIPO:		; Suelta el logotipo comprimido en la VRAM y le da color
	ld hl,04cc7h		;4c81
	ld de,06300h		;4c84   ; VRAM 0x6300: los patrones del tercio de abajo
	call L_4AA7		;4c87
	ld de,00300h		;4c8a   ; Y 0xD0 bytes de color 0xF0 detras
	ld bc,000d8h		;4c8d
	ld a,0f0h		;4c90
	jp L_4A2C		;4c92
L_4C95:
	ld hl,(0e00eh)		;4c95
	ld de,0ffe0h		;4c98
	add hl,de			;4c9b
	ld (0e00eh),hl		;4c9c
	ld a,060h		;4c9f   ; Los 26 tiles del logotipo van seguidos desde el 0x60
	ld b,003h		;4ca1   ; Tres tiles arriba, once en medio y doce abajo: asi esta partido el KONAMI grande
	call L_4CB9		;4ca3
	ld bc,00b0ch		;4ca6
	call L_4CB9		;4ca9
	ld b,c			;4cac
	call L_4CB9		;4cad
	xor a			;4cb0
	call 00056h		;4cb1   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0e00ah		;4cb4
	dec (hl)			;4cb7
	ret			;4cb8
L_4CB9:
	push hl			;4cb9
L_4CBA:
	call 0004dh		;4cba   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4cbd
	inc a			;4cbe   ; El codigo del tile sube con la columna
	djnz L_4CBA		;4cbf
	pop de			;4cc1
	ld hl,00020h		;4cc2   ; Se recupera el principio de la fila y se le suman 32: DE baja una fila
	add hl,de			;4cc5
	ret			;4cc6   ; DISCO: 151 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_UN_TILE_SEGUIDO)

; ----------------------------------------------------------------------
; DATOS logo_konami_grande: el logotipo KONAMI comprimido (PINTA_LOGOTIPO),
;   OTRO que el del cartucho (0x4CFA): descomprimido da 216 bytes de patrones,
;   27 caracteres, donde el del cartucho da 208 (26); por eso PINTA_LOGOTIPO
;   le da 0xD8 bytes de color y no 0xD0
;   0x4cc7..0x4d5e  (151 bytes)
DATA_logo_konami_grande:
	defb 00fh,000h,001h,001h,006h,000h,082h,0ffh,0feh,008h,00fh,084h,0c3h,0c7h,0cfh,0dfh	; 4cc7  ................
	defb 003h,0ffh,089h,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,007h,007h,005h,000h,083h,003h	; 4cd7  ................
	defb 0cfh,0dfh,005h,000h,083h,0e1h,0f9h,07dh,005h,000h,083h,0efh,0ffh,0f7h,005h,000h	; 4ce7  .......}........
	defb 083h,007h,08fh,09eh,005h,000h,083h,0f0h,0f8h,078h,005h,000h,083h,0f7h,0ffh,0fbh	; 4cf7  .........x......
	defb 005h,000h,08bh,08fh,0dfh,0f7h,00ch,01eh,01eh,00ch,000h,01eh,09eh,09eh,008h,00fh	; 4d07  ................
	defb 090h,0ffh,0ffh,0dfh,0cfh,0c7h,0c3h,0c1h,0c0h,007h,087h,0c7h,0efh,0ffh,0ffh,0ffh	; 4d17  ................
	defb 0fch,004h,0deh,084h,09eh,09fh,00fh,003h,005h,03dh,083h,07dh,0f9h,0e1h,008h,0e3h	; 4d27  .........=.}....
	defb 090h,0dch,0c0h,0c7h,0deh,0dch,0deh,0cfh,0c3h,03ch,07ch,0fch,03ch,03ch,07ch,0fch	; 4d37  .........<|.<<|.
	defb 0deh,008h,0f1h,008h,0e3h,008h,0deh,088h,038h,044h,0bah,0aah,0b2h,0aah,044h,038h	; 4d47  ........8D....D8
	defb 003h,000h,001h,0ffh,004h,000h,000h	; 4d57

; ======================================================================
; CODIGO 0x4d5e..0x4f27  (457 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; La pantalla de la introduccion: la nave que llega a la base
; ----------------------------------------------------------------------
EMPIEZA_LA_INTRO:		; Limpia la fila de arriba y pone la nave en su sitio de salida
	ld hl,03a00h		;4d5e   ; VRAM 0x3A00, 0x20 tiles del 0x87: la fila que separa el marcador
	ld bc,00020h		;4d61
	ld a,087h		;4d64
	call LLENA_VRAM_HL		;4d66
	xor a			;4d69   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (0e54bh),a		;4d6a   ; 0xE54B a cero: la nave viene volando
	ld hl,041bfh		;4d6d   ; Las cuatro fichas de 0x41BF al buffer de sprites
	ld de,0e7d0h		;4d70
	ld bc,00010h		;4d73
	ldir		;4d76
	ld a,060h		;4d78   ; 0x60 fotogramas de vuelo antes de que cambie nada
	ld (0e55ah),a		;4d7a
	ret			;4d7d
PASO_DE_LA_INTRO:		; Un fotograma de la llegada: la nave baja sola y avanza
	ld a,(0e003h)		;4d7e
	push af			;4d81
	and 030h		;4d82   ; Dos bits del contador, subidos abajo: el reloj del decorado
	rrca			;4d84
	rrca			;4d85
	rrca			;4d86
	rrca			;4d87
	call PINTA_LAS_ESTRELLAS		;4d88   ; El decorado de la introduccion
	pop af			;4d8b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	and 003h		;4d8c
	call z,MUEVE_LA_LLAMA		;4d8e   ; Y uno de cada cuatro fotogramas, lo de 0x4F71
	ld hl,(0e7d0h)		;4d91   ; La posicion de la nave
	dec l			;4d94   ; Una fila menos: la nave viene bajando
	ld a,(0e54bh)		;4d95
	cp 002h		;4d98   ; Con 0xE54B a 2 la nave ya esta parada y no se mueve mas
	jr z,PINTA_CARTEL_INVADE		;4d9a
	or a			;4d9c
	push af			;4d9d
	jr nz,GUARDA_LA_NAVE_MOVIDA		;4d9e
	inc h			;4da0   ; Volando avanza una columna; en las dos fases baja dos filas
	inc l			;4da1
	inc l			;4da2
GUARDA_LA_NAVE_MOVIDA:
	ld (0e7d0h),hl		;4da3
	ld a,h			;4da6   ; Y la segunda mitad de la nave, 0x10 columnas por detras
	add a,010h		;4da7
	ld h,a			;4da9
	ld (0e7d4h),hl		;4daa
	ld hl,0e7d9h		;4dad   ; Las dos fichas de detras
	pop af			;4db0
	jr z,BAJA_LAS_ACOMPANANTES		;4db1
	dec hl			;4db3
BAJA_LAS_ACOMPANANTES:
	dec (hl)			;4db4   ; Una fila menos tambien
	ld a,l			;4db5
	add a,004h		;4db6
	ld l,a			;4db8
	dec (hl)			;4db9
	call VUELCA_LOS_SPRITES		;4dba   ; Y las fichas suben a la pantalla
	ld hl,0e55ah		;4dbd   ; 0xE55A es lo que dura la fase de la llegada
	dec (hl)			;4dc0
	ret nz			;4dc1
	ld hl,0e54bh		;4dc2   ; Agotada, se pasa a la fase siguiente de 0xE54B
	inc (hl)			;4dc5
	ld a,(hl)			;4dc6   ; La fase nueva
	cp 002h		;4dc7
	jr z,PINTA_CARTEL_INVADE		;4dc9
	ld a,058h		;4dcb   ; La segunda fase dura 0x58 fotogramas
	ld (0e55ah),a		;4dcd
	ld a,004h		;4dd0   ; 0xE7DF a 4: el dibujo del tren de aterrizaje
	ld (0e7dfh),a		;4dd2
	ret			;4dd5
PINTA_CARTEL_INVADE:		; Suelta el cartel INVADE THE BASE AND / CARRY AWAY BOOTY
	ld hl,041cfh		;4dd6   ; El cartel de la introduccion
	call PINTA_DIBUJO		;4dd9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e558h		;4ddc   ; Y 0xE558 lleva lo que dura en pantalla
	dec (hl)			;4ddf
	jr nz,VUELCA_LOS_SPRITES		;4de0
	ld a,001h		;4de2
	ld (0e00bh),a		;4de4
VUELCA_LOS_SPRITES:		; Los 0x10 bytes de fichas de 0xE7D0 a la VRAM 0x3B00
	ld hl,0e7d0h		;4de7   ; Cuatro fichas de cuatro bytes: las dos mitades de la nave y sus dos acompanantes
	ld de,03b00h		;4dea
	ld bc,00010h		;4ded
	jp L_4A41		;4df0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
REINICIA_EL_TERRENO:		; Los cuatro punteros del terreno vuelven al principio del buffer
	ld hl,0e660h		;4df3   ; 0xE660 es donde empieza el terreno montado
	ld (0e540h),hl		;4df6   ; Cuatro punteros a la vez -0xE540, 42, 44 y 46-: cuatro lecturas distintas del mismo terreno
	ld (0e542h),hl		;4df9   ; El segundo
	ld (0e544h),hl		;4dfc   ; El tercero
	ld (0e546h),hl		;4dff   ; Y el cuarto
	xor a			;4e02   ; A cero lo que viene detras
	ld l,020h		;4e03
	ld (hl),a			;4e05   ; En las dos paginas del buffer
	inc h			;4e06
	ld (hl),a			;4e07
	ld (0e51fh),a		;4e08   ; 0xE51F, 0xE50E, 0xE54B y 0xE530 a cero: nada reventando, nave volando
	ld (0e50eh),a		;4e0b
	ld (0e54bh),a		;4e0e
	ld (0e530h),a		;4e11
	ld hl,0e534h		;4e14   ; Cuatro bytes seguidos de 0xE534
	ld (hl),a			;4e17
	inc hl			;4e18
	ld (hl),a			;4e19
	inc hl			;4e1a
	ld (hl),a			;4e1b
	inc hl			;4e1c
	ld (hl),a			;4e1d
	ld l,05fh		;4e1e   ; Y dos mas en 0xE55F
	ld (hl),a			;4e20
	inc hl			;4e21
	ld (hl),a			;4e22
	inc a			;4e23
	ld (0e51eh),a		;4e24   ; 0xE51E y 0xE54F a uno
	ld (0e54fh),a		;4e27   ; 0xE54F a uno: hay que rehacer las fichas
	ld a,003h		;4e2a   ; 0xE519 arranca en 3 y 0xE548 en 4
	ld (0e519h),a		;4e2c
	ld a,004h		;4e2f   ; Y 0xE548, que cuenta lo que puede salir
	ld (0e548h),a		;4e31
	call PINTA_LA_BASE		;4e34   ; DISCO: 6 bytes distintos del cartucho, con bytes de mas o de menos (tras REINICIA_EL_TERRENO) | El rotulo de la zona
	call REPONE_COMBUSTIBLE		;4e37   ; El deposito lleno
	ret			;4e3a
REPARTE_LOS_MARCADORES:		; Deja los dos marcadores y el escalon de la vida extra
	xor a			;4e3b
	ld (0e058h),a		;4e3c
	ld de,0e046h		;4e3f
	ld hl,0e056h		;4e42
	ld (hl),003h		;4e45   ; 0xE056 a 3 y 0xE057 a 0x24
	inc hl			;4e47
	ld (hl),024h		;4e48
	ret			;4e4a
EMPIEZA_LA_FASE:		; Limpia la pantalla, el buffer del terreno y las fichas de sprite
	ld hl,03aa0h		;4e4b   ; VRAM 0x3AA0, 0x20 tiles del 0x87: la fila de separacion
	ld a,087h		;4e4e
	ld bc,00020h		;4e50
	call LLENA_VRAM_HL		;4e53
	call REINICIA_EL_TERRENO		;4e56   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e550h		;4e59   ; Ocho bytes de 0xE550 a cero
	ld b,008h		;4e5c
	xor a			;4e5e
BORRA_UN_BYTE:
	ld (hl),a			;4e5f
	inc hl			;4e60
	djnz BORRA_UN_BYTE		;4e61
	ld hl,000b1h		;4e63   ; 0xE50B arranca en 0xB1: lo que falta para llegar a la base
	ld (0e50bh),hl		;4e66
	ld hl,0e800h		;4e69   ; Los cuatro tercios del buffer, 0xA0 bytes cada uno, a cero
	ld c,004h		;4e6c
BORRA_UN_TERCIO:
	ld b,0a0h		;4e6e
BORRA_UN_BYTE_DEL_BUFFER:
	ld (hl),a			;4e70
	inc hl			;4e71
	djnz BORRA_UN_BYTE_DEL_BUFFER		;4e72
	ld l,a			;4e74
	inc h			;4e75
	inc h			;4e76
	dec c			;4e77
	jr nz,BORRA_UN_TERCIO		;4e78
	ld hl,05005h		;4e7a   ; Los diez y seis primeros bytes de 0x5005 a las fichas de 0xE7C8...
	ld de,0e7c8h		;4e7d
	ld c,010h		;4e80
	ldir		;4e82
	ld a,00ah		;4e84   ; ...y detras, diez tandas de cuatro bytes iguales: los sprites que todavia no se usan quedan todos con la misma ficha
REPITE_UNA_FICHA:
	push hl			;4e86   ; Se guarda el principio de la tanda de cuatro
	ld c,004h		;4e87
	ldir		;4e89
	pop hl			;4e8b
	dec a			;4e8c   ; Diez tandas iguales
	jr nz,REPITE_UNA_FICHA		;4e8d
MONTA_LAS_FICHAS:		; Deja puestas las fichas de sprite del marcador y del suelo
	ld hl,00724h		;4e8f
	ld (0e7eah),hl		;4e92
	ld a,0d1h		;4e95   ; 0xD1 es el tile que se planta en las dos fichas de 0xE7C8 y 0xE7CC
	ld (0e7c8h),a		;4e97
	ld (0e7cch),a		;4e9a
	ld hl,0e7e8h		;4e9d
	ld de,03b18h		;4ea0   ; 0x18 bytes a la VRAM 0x3B18: las seis fichas de la segunda mitad
	ld b,018h		;4ea3
	call COPIA_A_VRAM		;4ea5
	ld hl,0e7c8h		;4ea8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,008h		;4eab
	call COPIA_A_VRAM		;4ead
	ld hl,0e053h		;4eb0   ; 0xE053, la zona, es lo ultimo que se pinta
	jp PONE_FICHAS_DE_ZONA		;4eb3

; ----------------------------------------------------------------------
; Pasar una posicion a una direccion de la VRAM
; ----------------------------------------------------------------------
POSICION_A_NOMBRE:		; H columna y L fila pasan a la direccion de la tabla de nombres
	ld a,l			;4eb6   ; Nueve desplazamientos entre A y H: dividir los dos por ocho a la vez, que es pasar de pixeles a casillas
	rra			;4eb7
	rra			;4eb8
	rra			;4eb9
	rra			;4eba
	rr h		;4ebb
	rra			;4ebd
	rr h		;4ebe
	rra			;4ec0
	rr h		;4ec1
	ld l,h			;4ec3
	and 003h		;4ec4   ; Y el resultado se monta sobre 0x3800, la tabla de nombres
	add a,038h		;4ec6
	ld h,a			;4ec8
	ret			;4ec9
POSICION_A_PATRON:		; La misma posicion, pero como direccion dentro de la tabla de patrones
	ld b,a			;4eca
	and 007h		;4ecb   ; Los tres bits bajos son el pixel dentro de la casilla
	rra			;4ecd
	ld c,a			;4ece
	ld a,l			;4ecf
	jr nc,MEDIA_CASILLA_MENOS		;4ed0
	sub 020h		;4ed2
MEDIA_CASILLA_MENOS:
	dec c			;4ed4
	sub c			;4ed5
	ld l,a			;4ed6
POSICION_A_PIXEL:
	add hl,hl			;4ed7   ; Tres `add hl,hl` es multiplicar por ocho: cada casilla son ocho bytes
	add hl,hl			;4ed8
	add hl,hl			;4ed9
	ld a,h			;4eda
	rla			;4edb
	rla			;4edc
	rla			;4edd
	and 0f8h		;4ede
	ld h,l			;4ee0
	ld l,a			;4ee1
	bit 3,b		;4ee2   ; Con el bit 3 puesto, cuatro filas menos
	ret z			;4ee4
	ld a,h			;4ee5
	sub 004h		;4ee6
	ld h,a			;4ee8
	ret			;4ee9

; ----------------------------------------------------------------------
; El cielo. Las estrellas se encienden y se apagan por lista
; ----------------------------------------------------------------------
MUEVE_LAS_ESTRELLAS:		; Cambia de lista de estrellas cada cuatro veces
	ld a,(0e054h)		;4eea   ; Con techo (0xE054) no hay estrellas: se esta dentro de una cueva, no bajo el cielo
	and a			;4eed
	ret nz			;4eee
	ld hl,0e519h		;4eef   ; 0xE519 cuenta hacia atras de 4 a 1 y vuelve a empezar
	dec (hl)			;4ef2
	ld a,(hl)			;4ef3
	jr nz,PINTA_LAS_ESTRELLAS		;4ef4
	ld (hl),004h		;4ef6
PINTA_LAS_ESTRELLAS:		; Enciende o apaga las estrellas de una de las dos listas
	ld c,005h		;4ef8   ; El tile 5 es la estrella...
	rra			;4efa
	jr nc,LA_PRIMERA_LISTA		;4efb
	ld c,000h		;4efd   ; ...y el 0, el cielo vacio: la misma rutina las pone y las quita
LA_PRIMERA_LISTA:
	ld de,04f27h		;4eff   ; Un bit elige lista: 0x4F27 o 0x4F30
	rra			;4f02   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push af			;4f03
	jr c,DESDE_EL_PRINCIPIO		;4f04
	ld de,04f30h		;4f06
DESDE_EL_PRINCIPIO:
	ld hl,03800h		;4f09   ; Se recorre la tabla de nombres desde el principio
LEE_LA_CUENTA:
	ld a,(de)			;4f0c   ; El primer byte de la lista es cuantas estrellas, y los que siguen, cuanto se avanza hasta cada una
	ld b,a			;4f0d
PON_UNA_ESTRELLA:
	inc de			;4f0e
	ld a,(de)			;4f0f
	call HL_MAS_A		;4f10
	ld a,c			;4f13   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call VPOKE_HL		;4f14   ; Y ahi se planta el tile, estrella o vacio
	djnz PON_UNA_ESTRELLA		;4f17
	ld l,0e0h		;4f19   ; Con H impar ya se ha pasado del tercio: se acabo
	bit 0,h		;4f1b
	ret nz			;4f1d
	pop af			;4f1e
	inc de			;4f1f
	jr c,LEE_LA_CUENTA		;4f20
	ld de,04f27h		;4f22   ; La otra lista, para la segunda pasada
	jr LEE_LA_CUENTA		;4f25

; ----------------------------------------------------------------------
; DATOS listas_de_estrellas: Las dos listas de sitios del cielo que recorre
;   0x4EF8: la de 0x4F27 (desde 0x4EFF y 0x4F22) y la de 0x4F30 (desde 0x4F37
;   del cartucho). El primer byte de cada una dice cuantas estrellas vienen, y
;   los siguientes cuanto se avanza en la tabla de nombres desde la anterior.
;   0x4f27..0x4f3f  (24 bytes)
DATA_listas_de_estrellas:
	defb 008h,001h,017h,035h,02dh,009h,027h,026h,02bh,00eh,00bh,019h,00bh,00ah,013h,010h	; 4f27  ...5-.'&+.......
	defb 006h,018h,019h,00ch,029h,016h,014h,009h	; 4f37  ....)...

; ======================================================================
; CODIGO 0x4f3f..0x5005  (198 bytes)
; ======================================================================


REPONE_COMBUSTIBLE:		; Deja el deposito en 0x1F y suelta la nave
	and 050h		;4f3f   ; Dos bits de A: no en cualquier momento
	ret nz			;4f41
	ld (0e560h),a		;4f42   ; 0xE560 a cero: la nave vuelve a obedecer al mando
	ld hl,0e51ch		;4f45
	ld a,(hl)			;4f48
	ld (hl),01fh		;4f49   ; 0x1F es el deposito lleno
PINTA_COMBUSTIBLE:		; La barra del deposito, en la VRAM 0x3AF6
	ld hl,03af6h		;4f4b
	ld a,(0e51ch)		;4f4e
	ld c,a			;4f51
	rra			;4f52   ; Dividido entre cuatro: cuantas casillas van enteras
	rra			;4f53
	and 007h		;4f54
	jr z,LA_CASILLA_A_MEDIAS		;4f56
	ld b,a			;4f58
	ld a,0c4h		;4f59   ; 0xC4 es la casilla llena del deposito
PINTA_CASILLA_LLENA:
	call VPOKE_HL		;4f5b
	inc hl			;4f5e
	djnz PINTA_CASILLA_LLENA		;4f5f
LA_CASILLA_A_MEDIAS:
	ld a,c			;4f61   ; Y lo que sobra de la division, de 1 a 3, es la casilla a medias: 0xC4 mas el resto da los tres dibujos intermedios
	and 003h		;4f62
	jr z,BORRA_LA_DE_DETRAS		;4f64
	add a,0c4h		;4f66
	call VPOKE_HL		;4f68
	inc hl			;4f6b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
BORRA_LA_DE_DETRAS:
	xor a			;4f6c   ; Detras, una casilla vacia que borra lo que hubiera antes
	call VPOKE_HL		;4f6d
	ret			;4f70
MUEVE_LA_LLAMA:		; Cambia el dibujo de la llama del motor entre dos
	ld hl,0e7d2h		;4f71
	ld de,0141ch		;4f74   ; 0x14 y 0x1C, o 0x18 y 0x20: dos dibujos que se turnan
	ld a,(hl)			;4f77
	cp d			;4f78   ; Si ya esta en el primero, se pone el segundo, y al reves
	jr nz,GUARDA_LA_LLAMA		;4f79
	ld de,01820h		;4f7b
GUARDA_LA_LLAMA:
	ld (hl),d			;4f7e
	ld hl,0e7d6h		;4f7f
	ld (hl),e			;4f82
	ret			;4f83
MONTA_SPRITES_DE_ZONA:		; Rehace las fichas de sprite si ha cambiado la zona
	ld hl,0e54fh		;4f84
	xor a			;4f87   ; 0xE54F puesto es que hay que rehacerlas
	cp (hl)			;4f88
	ret z			;4f89
	ld (hl),a			;4f8a
	ld hl,0e053h		;4f8b
PONE_FICHAS_DE_ZONA:		; Cuatro fichas sacadas de la tabla de 0x5019, segun la clase de zona
	ld a,(hl)			;4f8e
	and 003h		;4f8f   ; Los dos bits bajos de 0xE053: cuatro clases de zona
	push af			;4f91
	add a,a			;4f92   ; Por cuatro, que es lo que ocupa cada juego de fichas
	add a,a			;4f93
	ld de,0e7d8h		;4f94
	ld hl,05019h		;4f97
	call HL_MAS_A		;4f9a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,004h		;4f9d
COPIA_UNA_FICHA:
	push hl			;4f9f
	ld bc,00004h		;4fa0   ; Cuatro fichas de cuatro bytes, una detras de otra
	ldir		;4fa3
	dec a			;4fa5
	pop hl			;4fa6
	jr nz,COPIA_UNA_FICHA		;4fa7
	pop af			;4fa9
	dec a			;4faa   ; En la clase 1, el dibujo de la tercera ficha es el 9
	jr nz,SUBE_LAS_CUATRO		;4fab
	ld a,009h		;4fad
	ld (0e7dbh),a		;4faf
SUBE_LAS_CUATRO:
	ld hl,0e7d8h		;4fb2
	ld de,03b08h		;4fb5   ; Y las cuatro fichas a la VRAM 0x3B08
	ld b,010h		;4fb8
	jp COPIA_A_VRAM		;4fba
APAGA_LAS_FICHAS:		; Deja las catorce fichas de sprite en el dibujo 0xD1
	ld hl,0e7c8h		;4fbd
	ld b,00eh		;4fc0
APAGA_FICHAS_DESDE_HL:
	ld (hl),0d1h		;4fc2   ; 0xD1 de cuatro en cuatro: solo se toca el dibujo de cada ficha
	ld a,004h		;4fc4
	add a,l			;4fc6
	ld l,a			;4fc7
	djnz APAGA_FICHAS_DESDE_HL		;4fc8
	ld hl,0e7c8h		;4fca
	ld de,03b30h		;4fcd
	ld b,008h		;4fd0
	call COPIA_A_VRAM		;4fd2
	ld e,000h		;4fd5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y de la 0x3B30 en adelante, 0x30 bytes mas
	ld b,030h		;4fd7
	jp COPIA_A_VRAM		;4fd9
PINTA_LA_BASE:		; Suelta en el buffer el dibujo de 0x45EF
	ld de,045efh		;4fdc
	jr DESPLIEGA_EN_EL_BUFFER		;4fdf
PINTA_EL_ROTULO_DE_FASE:		; Lo mismo con el rotulo de 0x503C
	ld de,0503ch		;4fe1
DESPLIEGA_EN_EL_BUFFER:
	ld hl,0eb31h		;4fe4   ; 0xEB31 dentro del buffer del decorado
	ld c,003h		;4fe7
	push de			;4fe9
	jp DESPLIEGA_UNA_FILA		;4fea   ; Se entra a DESPLIEGA por dentro, en 0x464E, con la cuenta ya puesta

; ----------------------------------------------------------------------
; Los puntos que se ganan, unos fijos y otros por sorteo
; ----------------------------------------------------------------------
PUNTOS_DE_PREMIO:		; Cincuenta puntos, o una cantidad sorteada
	ld hl,00050h		;4fed   ; 0x0050 son cincuenta puntos en BCD
	and 050h		;4ff0
	jr nz,PREMIO_SORTEADO		;4ff2
	ld a,r		;4ff4   ; El registro R del Z80 -el contador de refresco de la memoria- vale aqui de dado: sus dos bits bajos dan 0, 1, 2 o 3...
	and 003h		;4ff6
	ld h,a			;4ff8   ; ...y eso se sube al byte alto, asi que el premio es 0, 100, 200 o 300
	ld l,000h		;4ff9
PREMIO_SORTEADO:
	ex de,hl			;4ffb
SUMA_ESTE_PREMIO:
	jp SUMA_PUNTOS		;4ffc
PUNTOS_ACUMULADOS:		; Suma lo que se haya ido juntando en 0xE55B
	ld de,(0e55bh)		;4fff
	jr SUMA_ESTE_PREMIO		;5003

; ----------------------------------------------------------------------
; DATOS rotulos_de_fase: Rotulos con direccion de VRAM, entre ellos 900 MILES
;   CLEARED en VRAM 0x3929 (0x5029). Los leen 0x4E7A, 0x5215, 0x4F97, 0x5091
;   del cartucho y 0x5012 del cartucho, y 0x49D5 lee un byte suelto de 0x5009
;   con `ld a,(nn)`.
;   0x5005..0x5047  (66 bytes)
DATA_rotulos_de_fase:
	defb 098h,0ffh,028h,00fh,098h,0ffh,02ch,00bh,040h,004h,014h,00fh,040h,014h,01ch,00fh	; 5005  ..(...,.@...@...
	defb 0d1h,000h,000h,00dh,0d1h,000h,004h,009h,0d1h,000h,008h,00ah,0d1h,000h,00ch,00ah	; 5015  ................
	defb 0d1h,000h,010h,008h,029h,039h,030h,030h,000h,04dh,049h,04ch,045h,053h,000h,043h	; 5025  ....)900.MILES.C
	defb 04ch,045h,041h,052h,045h,044h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5035  LEARED..........
	defb 000h,0ffh	; 5045

; ======================================================================
; CODIGO 0x5047..0x5138  (241 bytes)
; ======================================================================


PINTA_LA_ZONA:		; El numero de zona en la VRAM 0x3927
	ld hl,0e051h		;5047
	ld de,03927h		;504a
	ld b,001h		;504d   ; Un solo byte en BCD
	ld c,000h		;504f   ; DISCO: 16 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_LA_ZONA)
	ld a,(hl)			;5051
	cp 010h		;5052
	jr c,L_5057		;5054
	dec c			;5056
L_5057:
	call L_499E		;5057
EL_ROTULO_DE_LA_ZONA:
	ld hl,05029h		;505a   ; Y el rotulo de 0x5029 al lado
	jp PINTA_DIBUJO		;505d
LA_NAVE_SE_PARA:		; Deja la nave quieta y suena el aviso
	ld a,002h		;5060   ; 0xE54B a 2: MUEVE_LA_NAVE deja de hacer caso al mando
	ld (0e54bh),a		;5062
	ld a,08bh		;5065
	jp 0c82ch		;5067   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
MIRA_SI_ATERRIZA:		; La nave contra el deposito del final
	ld a,(0e54ah)		;506a   ; Con 0xE54A a cero no hay deposito que tocar
	or a			;506d
	jr z,SUBE_LAS_FICHAS_DE_LA_NAVE		;506e
	ld hl,0560fh		;5070   ; Los margenes del deposito
	ld bc,(0e7c8h)		;5073
	call HAY_CHOQUE		;5077
	jr nc,SUBE_LAS_FICHAS_DE_LA_NAVE		;507a
	xor a			;507c
	ld (0e54ah),a		;507d   ; Tocado: 0xE54A se apaga y 0xE54B pasa a 1, que es aterrizando
	inc a			;5080
	ld (0e54bh),a		;5081
	ld a,004h		;5084
	ld (0e7cfh),a		;5086   ; Y la ficha se queda con el dibujo 4
	jr SUBE_LAS_FICHAS_DE_LA_NAVE		;5089

; ----------------------------------------------------------------------
; Un fotograma de partida, de principio a fin
; ----------------------------------------------------------------------
PASO_DE_PARTIDA:		; Mueve la nave, la dibuja, mira los choques y corre el decorado
	ld a,(0e50eh)		;508b   ; 0xE50E distinto de cero es que la nave esta reventando: por 0x5BB9
	and a			;508e
	jp nz,PASO_DEL_REVENTON		;508f
	ld hl,(0e7d0h)		;5092   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0xE7D0 lleva la posicion de la nave: H la columna, L la fila
	call MUEVE_LA_NAVE		;5095
	ld e,l			;5098
	ld d,h			;5099
	ld (0e7d0h),hl		;509a   ; Se guarda ya movida...
	ld a,h			;509d
	add a,010h		;509e
	ld h,a			;50a0
	ld (0e7d4h),hl		;50a1   ; ...y 0xE7D4 es la misma con 0x10 mas en la columna: el segundo sprite, que es la mitad de atras de la nave
	ld a,(0e54bh)		;50a4   ; 0xE54B es en que anda la nave: 0 volando, 1 aterrizando, 2 quieta
	dec a			;50a7
	jp m,MIRA_SI_ATERRIZA		;50a8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp nz,LLEGA_A_LA_BASE		;50ab
	ld de,0fc0ch		;50ae   ; 0xFC0C sumado: doce filas mas arriba y cuatro columnas a la izquierda
	add hl,de			;50b1
	ld (0e7c8h),hl		;50b2
	ld (0e7cch),hl		;50b5
	ld a,079h		;50b8   ; Pasada la columna 0x79 el disparo ya no cabe en pantalla
	cp l			;50ba
	jr nc,LA_NAVE_SE_PARA		;50bb
SUBE_LAS_FICHAS_DE_LA_NAVE:
	ld hl,0e7c8h		;50bd
	ld de,03b30h		;50c0   ; VRAM 0x3B30: las fichas de sprite, ocho bytes por tanda
	ld b,008h		;50c3
	call COPIA_A_VRAM		;50c5
	ld e,b			;50c8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,008h		;50c9
	call COPIA_A_VRAM		;50cb
	ld hl,0e012h		;50ce
	bit 7,(hl)		;50d1   ; El bit 7 de 0xE012 apaga el zumbido del motor
	jr nz,CUENTA_EL_FOTOGRAMA		;50d3
	ld a,(0e51ch)		;50d5   ; Por debajo de 0x10 de combustible (0xE51C), el aviso
	cp 010h		;50d8
	ld a,007h		;50da
	jr c,SUENA_SI_HA_CAMBIADO		;50dc
	ld a,(0e053h)		;50de   ; Los dos bits bajos de 0xE053 reparten el sonido entre fotogramas
	and 003h		;50e1
	cp 001h		;50e3
	ld a,006h		;50e5
	jr z,SUENA_SI_HA_CAMBIADO		;50e7
	ld a,048h		;50e9
SUENA_SI_HA_CAMBIADO:
	cp (hl)			;50eb
	call nz,0c82ch		;50ec   ; DISCO: al gancho (pide_1) en vez de `call nz,SUENA_ESTO` | Solo se manda el sonido si ha CAMBIADO: si no, se estaria reiniciando el mismo efecto sesenta veces por segundo
CUENTA_EL_FOTOGRAMA:
	ld hl,0e514h		;50ef   ; 0xE514 cuenta los fotogramas de la fase
	inc (hl)			;50f2
	ld a,(0e7d0h)		;50f3   ; Entre las columnas 0x99 y 0xA1 no se miran choques: es el paso de fase
	sub 099h		;50f6
	cp 008h		;50f8
	jp c,MIRA_SI_HA_CHOCADO		;50fa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;50fd
	cp 002h		;50fe
	jr c,EL_TERCER_CHOQUE		;5100
	call CHOQUE_CON_EL_DECORADO		;5102   ; Tres comprobaciones de choque en cadena; a la primera que da carry, se corta
	jr c,MIRA_SI_HA_CHOCADO		;5105
	call CHOQUE_CON_LO_QUE_VUELA		;5107
	jr c,MIRA_SI_HA_CHOCADO		;510a
EL_TERCER_CHOQUE:
	call CHOQUE_CON_LO_QUE_DISPARAN		;510c
MIRA_SI_HA_CHOCADO:
	jp c,LA_NAVE_REVIENTA		;510f   ; Con carry, la nave ha chocado: por 0x5BAA
	call DISPARA_O_BOMBEA		;5112
	ld a,(0e003h)		;5115
	rra			;5118
	jr nc,EL_RESTO_DEL_FOTOGRAMA		;5119
	ld hl,0e620h		;511b   ; Los dos buffers del decorado, 0xE620 y 0xE720, uno por fotograma alterno
	call MUEVE_EL_DISPARO		;511e
	ld hl,0e720h		;5121   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call MUEVE_EL_DISPARO		;5124
	call MUEVE_LOS_DISPAROS		;5127
EL_RESTO_DEL_FOTOGRAMA:
	call MUEVE_LA_BOMBA		;512a
	call VUELCA_LAS_EXPLOSIONES		;512d
	ld a,(0e003h)		;5130
	and 007h		;5133   ; Los tres bits bajos del contador de fotogramas: ocho submodos que se van turnando, uno por fotograma
	call DESPACHA		;5135

; ----------------------------------------------------------------------
; DATOS tabla_de_submodos: Las ocho palabras del despachador de 0x4050 del
;   cartucho, pegadas detras del `call` de 0x516C del cartucho. El indice es
;   (0xE003) and 7, o sea que los ocho submodos se turnan uno por fotograma.
;   La tabla acaba en 0x5147: lo que hay en 0x5148 ya es codigo, la rutina que
;   mueve la nave, y la llama 0x50CC del cartucho. (con 10 bytes distintos del
;   cartucho)
;   0x5138..0x5148  (16 bytes)
DATA_tabla_de_submodos:
	defb 0d8h,051h,0ceh,052h,03eh,052h,05ah,052h,041h,052h,07dh,052h,03eh,052h,096h,052h	; 5138  .Q.R>RZRAR}R>R.R	DISCO: datos distintos del cartucho (datos tabla_de_submodos) (desde 0x513E, 2 bytes)

; ======================================================================
; CODIGO 0x5148..0x559e  (1110 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Mover la nave con el mando
; ----------------------------------------------------------------------
MUEVE_LA_NAVE:		; Aplica el mando a HL: H es la columna y L la fila
	ld a,(0e54bh)		;5148   ; Con 0xE54B a 2 la nave esta quieta y el mando no la mueve
	cp 002h		;514b
	ret z			;514d
	ld a,(0e560h)		;514e   ; Y con 0xE560 puesto baja sola, sin mando
	or a			;5151
	jr z,LEE_EL_MANDO		;5152
	inc l			;5154
	ret			;5155
LEE_EL_MANDO:
	ld a,(0e009h)		;5156   ; 0xE009 es lo que se esta pulsando ahora, ya venga del joystick o del teclado
	rra			;5159   ; Bit 0, arriba: una fila menos
	jr nc,MIRA_ABAJO		;515a
	dec l			;515c
MIRA_ABAJO:
	rra			;515d   ; Bit 1, abajo: una fila mas
	jr nc,MIRA_IZQUIERDA		;515e
	inc l			;5160
MIRA_IZQUIERDA:
	rra			;5161   ; Bit 2, izquierda: una columna menos
	jr nc,MIRA_DERECHA		;5162
	dec h			;5164
MIRA_DERECHA:
	rra			;5165   ; Bit 3, derecha: una columna mas
	jr nc,TOPE_DE_COLUMNA		;5166
	inc h			;5168
TOPE_DE_COLUMNA:
	ld a,h			;5169   ; Los topes se ponen deshaciendo el paso que se acaba de dar
	cp 078h		;516a   ; La columna no pasa de 0x77...
	jr c,TOPE_POR_LA_IZQUIERDA		;516c
	dec h			;516e
TOPE_POR_LA_IZQUIERDA:
	cp 003h		;516f   ; ...ni baja de 3
	jr nc,TOPE_DE_FILA		;5171
	inc h			;5173
TOPE_DE_FILA:
	ld a,l			;5174   ; Y la fila nunca llega a 0: en la de arriba esta el marcador
	and a			;5175
	jr nz,LA_NAVE_YA_ESTA_PUESTA		;5176
	inc l			;5178
LA_NAVE_YA_ESTA_PUESTA:
	ret			;5179

; ----------------------------------------------------------------------
; Disparar y soltar la bomba, mirando el FLANCO del boton
; ----------------------------------------------------------------------
DISPARA_O_BOMBEA:		; Suelta el disparo o la bomba cuando se ACABA de pulsar
	ld hl,0e008h		;517a   ; 0xE008 es lo del fotograma anterior y 0xE009 lo de ahora: el `cpl` y los dos `and` dejan pasar solo el fotograma en que el boton pasa de suelto a pulsado. Sin esto, tener el boton apretado dispararia sesenta veces por segundo
	ld a,(hl)			;517d
	inc hl			;517e
	cpl			;517f
	and 010h		;5180
	and (hl)			;5182
	ret z			;5183
	ld hl,0e620h		;5184   ; Se busca hueco en 0xE620 o en la pagina de al lado
	xor a			;5187
	cp (hl)			;5188
	jr z,OCUPA_EL_HUECO		;5189
	inc h			;518b
	cp (hl)			;518c
	jr nz,SUELTA_LA_BOMBA		;518d
OCUPA_EL_HUECO:
	inc (hl)			;518f
	ld a,(0e7d0h)		;5190   ; Los tres bits bajos de la fila deciden hacia donde sale
	and 007h		;5193
	ld de,00043h		;5195   ; 0x43 o 0x23 de alcance, segun hacia donde salga
	jr nz,EL_DIBUJO_DEL_DISPARO		;5198
	ld e,023h		;519a
EL_DIBUJO_DEL_DISPARO:
	add a,0f0h		;519c   ; 0xF0 mas eso: el dibujo del disparo
	inc hl			;519e
	ld (hl),a			;519f   ; El dibujo, en el segundo byte del hueco
	push hl			;51a0
	ld hl,(0e7d0h)		;51a1   ; La posicion de la nave
	call POSICION_A_NOMBRE		;51a4   ; Se mira el tile de donde iria a parar
	add hl,de			;51a7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call VPEEK_HL		;51a8   ; Se lee el tile de donde iria
	ex de,hl			;51ab
	pop hl			;51ac
	cp 006h		;51ad   ; Por debajo del tile 6 es cielo: el disparo cabe
	jr nc,DEJA_EL_HUECO_LIBRE		;51af
	inc hl			;51b1
	ld (hl),e			;51b2   ; Y ahi se guarda, en los dos bytes del hueco
	inc hl			;51b3
	ld (hl),d			;51b4
	ld a,(0e7d0h)		;51b5   ; Quince pixeles por delante de la nave
	add a,00fh		;51b8
	inc hl			;51ba
	ld (hl),a			;51bb
	ld a,041h		;51bc   ; 0x41 es el sonido de disparar
	call 0c82ch		;51be   ; DISCO: al gancho (pide_1) en vez de `call SUENA_ESTO`
	jr SUELTA_LA_BOMBA		;51c1
DEJA_EL_HUECO_LIBRE:
	dec hl			;51c3   ; Y si no cabe, el hueco se deja libre
	ld (hl),000h		;51c4
SUELTA_LA_BOMBA:		; Da de alta la bomba, doce pixeles por delante de la nave
	ld hl,0e51fh		;51c6   ; 0xE51F puesto es que ya hay una bomba cayendo
	ld a,(hl)			;51c9
	or a			;51ca
	ret nz			;51cb
	inc (hl)			;51cc
	ld hl,(0e7d4h)		;51cd   ; Doce pixeles por delante de la segunda mitad de la nave
	ld de,0000ch		;51d0
	add hl,de			;51d3
	ld (0e7e8h),hl		;51d4
	ret			;51d7
SUBMODO_0_VUELCA:		; Cambia de buffer y sube el decorado a la pantalla
	call SUBMODO_4		;51d8
	ld hl,0e50dh		;51db   ; 0xE50D es que buffer toca: se le da la vuelta cada vez
	ld a,(hl)			;51de   ; Se le da la vuelta al bit
	xor 001h		;51df
	ld (hl),a			;51e1
	add a,a			;51e2   ; 0 da 0xE800 y 1 da 0xEA00: la pagina del buffer que ahora se lee
	add a,0e8h		;51e3
	ld h,a			;51e5   ; La pagina, ya montada en H
	ld l,000h		;51e6
	ld de,03a00h		;51e8   ; VRAM 0x3A00, 0xA0 bytes: las cinco filas de decorado
	ld b,0a0h		;51eb
	call COPIA_A_VRAM		;51ed   ; Y de ahi a la VRAM
	ld c,0e8h		;51f0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call CORRE_EL_BUFFER		;51f2   ; Detras, correr el buffer una columna
	ld a,(0e053h)		;51f5   ; Los dos bits bajos de 0xE053 dicen que clase de zona es esta
	and 003h		;51f8
	sub 003h		;51fa   ; La clase 3 es la unica que sigue
	jr nz,REMATA_EL_ROTULO		;51fc
	ld hl,0e056h		;51fe   ; 0xE056 tiene que valer uno
	inc a			;5201
	cp (hl)			;5202
	ex de,hl			;5203
	jr nz,REMATA_EL_ROTULO		;5204
	ld hl,(0e50bh)		;5206   ; 0xE50B contra 0xBB: la nave esta en el sitio exacto donde se pasa de fase
	ld bc,000bbh		;5209   ; 0xBB es la columna exacta del cambio
	sbc hl,bc		;520c
	jr nz,REMATA_EL_ROTULO		;520e
	ex de,hl			;5210
	inc (hl)			;5211   ; Se apunta que ya se ha pasado
	ld (0e54ah),a		;5212
	ld hl,05005h		;5215   ; Los ocho bytes de 0x5005 al buffer de fichas: el rotulo de la fase
	ld de,0e7c8h		;5218
	ld bc,00008h		;521b
	ldir		;521e
	call PINTA_EL_ROTULO_DE_FASE		;5220   ; Y se pinta el rotulo
REMATA_EL_ROTULO:
	ld de,0e54ah		;5223   ; 0xE54A puesto es que hay algo que rematar en el rotulo
	ld a,(de)			;5226   ; Con 0xE54A a cero no hay nada mas
	or a			;5227
	ret z			;5228
	ld hl,0e7c9h		;5229   ; La columna del deposito
	ld a,(hl)			;522c
	sub 004h		;522d   ; Cuatro columnas antes
	ld b,a			;522f
	jr nc,PLANTA_LAS_DOS_PIEZAS		;5230
	xor a			;5232   ; Si se ha pasado, se deja a cero
	ld (de),a			;5233
	ld b,0d1h		;5234   ; 0xD1 es el tile que se planta arriba y cuatro filas mas abajo
	dec l			;5236
PLANTA_LAS_DOS_PIEZAS:
	ld (hl),b			;5237   ; 0xD1 es el tile que se planta
	ld a,004h		;5238
	add a,l			;523a   ; Y cuatro filas mas abajo, otro
	ld l,a			;523b
	ld (hl),b			;523c
	ret			;523d
SUBMODO_2_Y_6:		; Mueve la llama del motor y luego lo que vuela; le toca dos veces de cada ocho
	call MUEVE_LA_LLAMA		;523e
SUBMODO_4:		; La entrada del submodo 4, tres instrucciones mas adentro: mueve lo que vuela SIN tocar la llama del motor. Es la unica entrada de la tabla de 0x516F del cartucho que no cae en el principio de una rutina
	ld hl,0e7e4h		;5241
	ld b,004h		;5244
	ld a,(0e053h)		;5246
	and 003h		;5249
	ld b,004h		;524b   ; Estas dos instrucciones repiten las dos de 0x5241: B ya valia 4 y HL ya valia 0xE7E4, y en medio solo hay lecturas. Cinco bytes que no cambian nada, se entre por donde se entre
	ld hl,0e7e4h		;524d
	jp z,MUEVE_LAS_FICHAS		;5250   ; Zona de clase 0: por 0x58B1
	dec a			;5253   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp nz,MUEVE_LAS_FICHAS_2		;5254   ; Clase 1: por 0x5905; las demas, por 0x5986
	jp MUEVE_LAS_FICHAS_1		;5257
SUBMODO_3_COMBUSTIBLE:		; Gasta combustible y, al acabarse, suelta la nave
	ld a,(0e053h)		;525a
	cp 003h		;525d
	call nc,SUELTA_DE_LAS_ZONAS_ALTAS		;525f   ; De la fase 3 en adelante hay ademas lo que monta 0x581C
	ld a,(0e058h)		;5262   ; Con 0xE058 puesto no se gasta: la partida esta detenida
	or a			;5265
	ret nz			;5266
	ld a,(0e003h)		;5267   ; Los bits 2 a 5 del contador de fotogramas a cero: una vez cada 64
	and 03ch		;526a
	ret nz			;526c
	ld hl,0e51ch		;526d   ; 0xE51C es el combustible que queda
	dec (hl)			;5270
	jp p,Y_A_PINTAR_LA_BARRA		;5271   ; Si el `dec` no ha pasado de cero, no hay nada mas que hacer
	inc (hl)			;5274   ; Se devuelve el byte a cero -no se deja en 0xFF- y...
	ld a,001h		;5275   ; ...0xE560 a 1, que en 0x514E es lo que hace bajar la nave sola
	ld (0e560h),a		;5277
Y_A_PINTAR_LA_BARRA:
	jp PINTA_COMBUSTIBLE		;527a
SUBMODO_5_DISPAROS:		; Suelta lo que dispara el decorado
	ld a,(0e058h)		;527d
	or a			;5280   ; Con la partida detenida, nada
	jr nz,REHACE_LAS_FICHAS		;5281
	ld a,(0e003h)		;5283
	and 03ah		;5286   ; Tres bits del contador: no en todos los fotogramas que le tocan
	jr nz,REHACE_LAS_FICHAS		;5288
	call MUEVE_LAS_ESTRELLAS		;528a
	ld de,00010h		;528d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call SUMA_PUNTOS		;5290
REHACE_LAS_FICHAS:
	jp MONTA_SPRITES_DE_ZONA		;5293
SUBMODO_7_DIFICULTAD:		; Lo que sale a por la nave, y cada vez antes
	call PUNTOS_ACUMULADOS		;5296
	ld hl,00000h		;5299
	ld (0e55bh),hl		;529c   ; 0xE55B a cero
	ld a,(0e003h)		;529f
	and 018h		;52a2   ; Dos bits del contador de fotogramas: el reloj de esta comprobacion
	ld b,a			;52a4
	ld a,(0e053h)		;52a5   ; De la fase 3 en adelante la cuenta sube; antes de la 3, es cero
	sub 003h		;52a8
	jr nc,TOPE_DE_DIFICULTAD		;52aa
	xor a			;52ac
TOPE_DE_DIFICULTAD:
	cp 00ch		;52ad   ; Y de la fase 15 no pasa: 0x0C es el tope de la dificultad
	jr c,EL_DOBLE_CONTRA_EL_RELOJ		;52af
	ld a,00ch		;52b1
EL_DOBLE_CONTRA_EL_RELOJ:
	add a,a			;52b3   ; El doble de eso contra el reloj: cuanto mas avanzada la fase, mas veces sale
	cp b			;52b4
	ret c			;52b5
	ld hl,(0e7d0h)		;52b6
	ld de,03a40h		;52b9
	ld c,0b0h		;52bc
	ld a,(0e053h)		;52be   ; Y otra vez la clase de zona reparte el trabajo entre tres rutinas
	and 003h		;52c1
	jp z,SUELTA_EN_ZONA_0		;52c3
	cp 002h		;52c6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp nc,SUELTA_EN_ZONA_2		;52c8
	jp MUEVE_LO_DE_ZONA_1		;52cb

; ----------------------------------------------------------------------
; El submodo 1: el gemelo del submodo 0 para la mitad de arriba
; ----------------------------------------------------------------------
L_52CE:
	ld hl,0e054h		;52ce   ; 0xE054 manda aqui, y en esta version no lo enciende nadie: en los 8192 bytes no hay ni un `ld (0E054h),a`, y el unico sitio que puede escribirlo es el `ld (hl),a` de 0x52D6, tres instrucciones mas abajo del `ret z`
	xor a			;52d1
	cp (hl)			;52d2
	ret z			;52d3   ; Con 0xE054 a cero se vuelve por aqui, que es lo que pasa siempre en esta version
	inc a			;52d4
	cp (hl)			;52d5
	ld (hl),a			;52d6
	ret nz			;52d7
	ld a,(0e50dh)		;52d8   ; Y esto es lo que no llega a hacerse: 0xE50D elige pagina, 0xEC00 o 0xEE00
	add a,a			;52db
	add a,0ech		;52dc   ; 0xEC00 o 0xEE00, que MONTA_EL_MAPA si monta (0x4122 y 0x413D)
	ld h,a			;52de
	ld l,000h		;52df
	ld de,03820h		;52e1   ; 0xA0 bytes a la VRAM 0x3820, la mitad de ARRIBA de la pantalla; el submodo 0 vuelca el otro par de buffers a 0x3A00, la de abajo
	ld b,0a0h		;52e4
	call COPIA_A_VRAM		;52e6
	ld c,0ech		;52e9
CORRE_EL_BUFFER:
	ld a,(0e50dh)		;52eb   ; La misma pagina otra vez, ahora como origen y como destino
	add a,a			;52ee
	add a,c			;52ef
	ld d,a			;52f0
	ld e,000h		;52f1
	ld h,a			;52f3
	ld l,001h		;52f4
	ld a,005h		;52f6   ; Cinco filas, y entre una y otra 0x1F bytes
CORRE_UNA_FILA:
	ld bc,0001fh		;52f8   ; Cinco tandas de 0x1F bytes, cada una corrida un sitio: asi se desplaza el decorado entero una columna
	ldir		;52fb
	inc l			;52fd
	inc e			;52fe
	dec a			;52ff
	jr nz,CORRE_UNA_FILA		;5300
	ld e,01fh		;5302
	ld hl,(0e50bh)		;5304   ; 0xE50B es lo que falta para llegar a la base
	ld b,d			;5307
	add hl,bc			;5308
	ex de,hl			;5309
	ld b,005h		;530a   ; Cinco filas, y entre fila y fila 0x20 bytes: una columna de arriba abajo
METE_LA_COLUMNA_NUEVA:
	ld a,(de)			;530c   ; Cinco filas de decorado, una detras de otra
	ld (hl),a			;530d
	inc de			;530e
	ld a,l			;530f
	add a,020h		;5310   ; 0x20 bytes de una fila a la de abajo
	ld l,a			;5312
	djnz METE_LA_COLUMNA_NUEVA		;5313
	ld a,d			;5315   ; La resta deja en D cuanto se ha movido
	sub h			;5316
	ld d,a			;5317
	bit 1,h		;5318
	ret nz			;531a
	bit 2,h		;531b
	jr nz,MIRA_SI_SE_ACABA_LA_ZONA		;531d
	ld a,(0e054h)		;531f   ; Y aqui se corta si hay techo: la cuenta de columnas que queda para el final de la zona la lleva el submodo 0, no los dos
	or a			;5322
	ret nz			;5323
MIRA_SI_SE_ACABA_LA_ZONA:
	ld hl,0e058h		;5324
	xor a			;5327
	cp (hl)			;5328
	jr z,PREPARA_LA_ZONA		;5329   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec hl			;532b   ; Una columna menos para la base
	dec (hl)			;532c
	ld a,(hl)			;532d
	cp 027h		;532e   ; Pasado el 0x27 se enciende 0xE55E
	ld a,000h		;5330
	jr c,MARCA_EL_TRAMO_FINAL		;5332
	inc a			;5334
MARCA_EL_TRAMO_FINAL:
	ld (0e55eh),a		;5335   ; 0xE55E marca que la nave ha llegado al tramo final
	ld a,(0e053h)		;5338
	and 003h		;533b
	cp 003h		;533d
	jr z,ZONA_SUPERADA		;533f
	ld a,(hl)			;5341   ; A falta de 0x12 columnas suena el aviso de llegada
	cp 012h		;5342   ; Y a falta de 0x12 columnas suena el aviso de que se llega
	exx			;5344
	push af			;5345
	ld a,08bh		;5346
	call z,0c82ch		;5348   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop af			;534b
	jr nc,ZONA_SUPERADA		;534c
	call PINTA_LA_ZONA		;534e   ; Y mas cerca todavia, lo de 0x5047
ZONA_SUPERADA:
	exx			;5351

; ----------------------------------------------------------------------
; Zona superada: sube el numero, cambia el decorado y paga
; ----------------------------------------------------------------------
	ld a,(hl)			;5352   ; Llegado a cero, la zona esta superada
	or a			;5353
	ret nz			;5354
	inc hl			;5355
	ld (hl),a			;5356   ; Se apaga lo que quedara pendiente
	ld (0e55eh),a		;5357
	exx			;535a
	ld c,a			;535b
	inc a			;535c
	ld (0e54fh),a		;535d   ; 0xE54F a uno: hay que rehacer las fichas de sprite de la zona nueva
	ld hl,0e051h		;5360   ; 0xE051 es el numero de zona que se PINTA, y va en BCD
	ld a,(hl)			;5363
	add a,001h		;5364
	daa			;5366
	ld (hl),a			;5367
	inc hl			;5368
	inc hl			;5369
	inc (hl)			;536a   ; 0xE053 es el numero de verdad, que no se pinta y sirve de indice
	ld a,(hl)			;536b
	inc hl			;536c
	sub 002h		;536d   ; Menos dos y los dos bits bajos: cada cuatro zonas el ciclo vuelve a empezar
	and 003h		;536f
	jr nz,CADA_CUATRO_ZONAS		;5371
	ld c,002h		;5373
CADA_CUATRO_ZONAS:
	ld (hl),c			;5375
	ld bc,00200h		;5376   ; 0x200 bytes de VRAM limpios antes del decorado nuevo
	call BORRA_LA_TABLA_DE_NOMBRES		;5379   ; DISCO: 13 bytes distintos del cartucho, con bytes de mas o de menos (tras CADA_CUATRO_ZONAS)
	call PINTA_EL_MARCADOR		;537c   ; El marcador otra vez
	ld de,01500h		;537f   ; Y 1500 puntos por haber pasado la zona
	call SUMA_ESTE_PREMIO		;5382
	exx			;5385
	ret			;5386
PREPARA_LA_ZONA:		; Deja la longitud de la zona nueva y su cuenta atras
	ld a,d			;5387
	cp 002h		;5388
	jr nz,GUARDA_LA_LONGITUD		;538a
	ld de,000b6h		;538c   ; 0xB6 columnas de largo tiene la zona
	dec hl			;538f
	dec hl			;5390
	dec (hl)			;5391   ; Y cada tres zonas se reponen los 0x28
	jr nz,GUARDA_LA_LONGITUD		;5392
	ld (hl),003h		;5394
	inc hl			;5396
	ld (hl),028h		;5397
	inc hl			;5399
	ld (hl),001h		;539a
	ld e,0b6h		;539c
GUARDA_LA_LONGITUD:
	ld (0e50bh),de		;539e
	ret			;53a2

; ----------------------------------------------------------------------
; Chocar es que dos rectangulos se pisen en los dos ejes
; ----------------------------------------------------------------------
HAY_CHOQUE:		; Con carry, B,C y D,E se estan pisando; los tamanos, en (HL)
	ld a,b			;53a3   ; Se resta la posicion del otro y el ancho, y se le suma el ancho propio: si eso no se desborda, en este eje no se tocan y no hay nada mas que mirar
	sub d			;53a4
	sub (hl)			;53a5
	inc hl			;53a6
	add a,(hl)			;53a7
	ret nc			;53a8
	ld a,c			;53a9   ; Y lo mismo en el otro eje: solo hay choque si se pisan en los dos
	sub e			;53aa
	inc hl			;53ab
	sub (hl)			;53ac
	inc hl			;53ad
	add a,(hl)			;53ae
	ret			;53af
CHOQUE_CON_LO_QUE_VUELA:		; La nave contra las fichas de 0xE7D8
	ld hl,0e7d8h		;53b0
LEE_LA_FICHA:
	ld e,(hl)			;53b3   ; Cada ficha son dos bytes de posicion
	inc hl			;53b4
	ld d,(hl)			;53b5
	inc hl			;53b6
	ld a,d			;53b7
	cp 098h		;53b8   ; De 0x98 para arriba la ficha esta fuera de la pantalla
	jr nc,SIGUIENTE_FICHA		;53ba
	push hl			;53bc
	ld bc,(0e7d0h)		;53bd
	ld hl,055ceh		;53c1   ; Los tamanos salen de 0x55CE, cuatro bytes por clase de zona
	ld a,(0e053h)		;53c4
	and 003h		;53c7
	add a,a			;53c9
	add a,a			;53ca
	call HL_MAS_A		;53cb
	call HAY_CHOQUE		;53ce   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;53d1
	jr c,LA_FICHA_REVIENTA		;53d2
SIGUIENTE_FICHA:
	ld a,l			;53d4
	cp 0e6h		;53d5   ; 0xE6 es el final de la lista de fichas
	ret z			;53d7
	inc hl			;53d8
	inc hl			;53d9
	jr LEE_LA_FICHA		;53da
LA_FICHA_REVIENTA:
	ld (hl),000h		;53dc   ; Hay choque: la ficha se pone en el dibujo 0x0D, el de reventar
	inc hl			;53de
	ld (hl),00dh		;53df
	ld hl,0e7d8h		;53e1
	ld de,03b08h		;53e4
	ld b,010h		;53e7
	call COPIA_A_VRAM		;53e9
	scf			;53ec   ; Y el carry es lo que avisa al que llamo
	ret			;53ed
CHOQUE_CON_LO_QUE_DISPARAN:		; La nave contra las cuatro fichas de 0xE551
	ld hl,0e551h		;53ee
	ld b,004h		;53f1
MIRA_ESTE_DISPARO:
	ld a,(hl)			;53f3
	cp 038h		;53f4   ; Por debajo de la fila 0x38 la ficha no cuenta
	jr c,SIGUIENTE_DISPARO		;53f6
	push hl			;53f8
	ld d,a			;53f9   ; Los dos bytes del disparo
	dec hl			;53fa
	ld e,(hl)			;53fb
	ld hl,(0e7d0h)		;53fc   ; Y la posicion de la nave
	ex de,hl			;53ff
	call POSICION_A_PIXEL		;5400   ; 0x4ED7 esta dentro de POSICION_A_PATRON: pasa a pixeles
	ld a,l			;5403
	sub e			;5404
	sub 010h		;5405   ; Los margenes: 0x10 y 0x0C de ancho, 0x0E y 0x11 de alto
	add a,00ch		;5407
	jr nc,NO_HA_CHOCADO		;5409
	add a,00eh		;540b
	ld c,a			;540d   ; Se guarda el margen del primer eje
	ld a,h			;540e
	sub d			;540f
	sub c			;5410
	add a,011h		;5411   ; Y se mira el otro
	jr nc,NO_HA_CHOCADO		;5413
	pop hl			;5415
	ret			;5416
NO_HA_CHOCADO:
	pop hl			;5417
SIGUIENTE_DISPARO:
	inc hl			;5418   ; Dos bytes por disparo
	inc hl			;5419
	djnz MIRA_ESTE_DISPARO		;541a
	or a			;541c   ; Sin carry: no ha chocado con ninguna
	ret			;541d
CHOQUE_CON_EL_DECORADO:		; La nave contra el terreno, leyendo los tiles de la VRAM
	ld hl,(0e7d0h)		;541e
	exx			;5421
	ld de,08683h		;5422   ; Dos parejas de tiles con las que se choca, y su lista
	ld bc,055f0h		;5425
	exx			;5428
	ld a,(0e054h)		;5429   ; Con techo y por encima de la fila 0x28 se mira la pagina 0xEC -la del techo- y la otra lista de formas, la de seis tiles: la nave puede chocar por ARRIBA
	or a			;542c
	ld a,l			;542d
	jr z,MEDIA_CASILLA_MAS		;542e
	cp 028h		;5430
	jr nc,MEDIA_CASILLA_MAS		;5432
	ld b,0ech		;5434
	exx			;5436
	dec d			;5437
	dec e			;5438
	ld bc,055deh		;5439
	exx			;543c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
MEDIA_CASILLA_MAS:
	ld a,008h		;543d
	add a,l			;543f
	ld l,a			;5440
	call POSICION_A_NOMBRE		;5441   ; Se pasa la posicion de la nave a casilla de la tabla de nombres
	ex de,hl			;5444
	ld c,002h		;5445
	ld hl,0e520h		;5447   ; 0xE520 guarda las ocho casillas que rodean a la nave: cuatro de ancho por dos de alto, leidas de la VRAM una a una
LEE_CUATRO_CASILLAS:
	ld b,004h		;544a
LEE_UNA_CASILLA:
	call L_4003		;544c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld (hl),a			;544f
	inc hl			;5450
	inc de			;5451
	djnz LEE_UNA_CASILLA		;5452
	ld a,01ch		;5454   ; 0x1C es lo que hay que sumar para bajar a la fila siguiente
	call DE_MAS_A		;5456
	dec c			;5459
	jr nz,LEE_CUATRO_CASILLAS		;545a
	xor a			;545c
	ld (0e524h),a		;545d
	ld hl,(0e7d0h)		;5460
	ld a,h			;5463
	cp 008h		;5464   ; Por delante de la columna 8 no se mira el decorado
	jr nc,REDONDEA_A_CASILLA		;5466
	xor a			;5468
	ld (0e520h),a		;5469
	ld (0e524h),a		;546c
REDONDEA_A_CASILLA:
	ld b,h			;546f   ; La posicion de la nave redondeada a casilla, que es como se compara
	ld c,l			;5470
	ld a,l			;5471   ; La posicion redondeada a casilla, que es como se compara
	and 0f8h		;5472   ; Los tres bits bajos fuera: eso es el pixel dentro de la casilla
	add a,008h		;5474
	ld e,a			;5476
	ld a,h			;5477
	and 0f8h		;5478
	ld d,a			;547a
	exx			;547b
	ld hl,0e520h		;547c
MIRA_LA_PRIMERA:
	ld a,(hl)			;547f   ; Y se empieza por la primera de las ocho casillas leidas
	cp 080h		;5480
	jr c,AVANZA_EN_LA_LISTA		;5482
	jp z,LA_NAVE_HA_TOCADO		;5484
MIRA_LA_CASILLA:		; Un tile del decorado contra la nave
	cp d			;5487   ; Los dos tiles de la pareja que le paso el llamador
	jr z,AVANZA_EN_LA_LISTA		;5488
	cp e			;548a   ; Y con el otro de la pareja
	jr z,AVANZA_EN_LA_LISTA		;548b
	cp 087h		;548d   ; 0x87 es el tile lleno: contra ese siempre se choca
	jr z,AVANZA_EN_LA_LISTA		;548f
	jr nc,MIRA_CASILLA_GRANDE		;5491   ; Por encima del 0x87 son los tiles grandes, que van por otro sitio
	sub 081h		;5493   ; Del 0x81 en adelante, y por tres: cada tile tiene tres bytes de forma
	push bc			;5495
	exx			;5496
	ld l,a			;5497
	add a,a			;5498
	add a,l			;5499
	pop hl			;549a
	call HL_MAS_A		;549b   ; La entrada de la tabla de formas
	ld a,c			;549e   ; Se resta la posicion y se le suma el margen del tile; sin desbordarse, por ahi no se toca
	sub e			;549f
	add a,(hl)			;54a0
	jr nc,SIGUIENTE_CASILLA		;54a1
	ld a,b			;54a3   ; En este eje no se tocan
	sub (hl)			;54a4
	inc hl			;54a5
	add a,(hl)			;54a6
	ret c			;54a7
SIGUIENTE_CASILLA:
	exx			;54a8
AVANZA_EN_LA_LISTA:
	inc hl			;54a9
	ld a,l			;54aa
	exx			;54ab
	cp 028h		;54ac   ; 0x28 casillas recorridas: se acabo
	ret z			;54ae
	cp 024h		;54af   ; 0x24 casillas: el ancho que se mira
	jr z,BAJA_UNA_FILA		;54b1
	ld a,d			;54b3   ; Se baja ocho pixeles y se sigue por la casilla de al lado
	add a,008h		;54b4
	ld d,a			;54b6
	exx			;54b7
	jr MIRA_LA_PRIMERA		;54b8
BAJA_UNA_FILA:
	ld a,e			;54ba   ; Ocho pixeles a un lado y 0x18 al otro: la casilla de la fila de abajo
	add a,008h		;54bb
	ld e,a			;54bd
	ld a,d			;54be
	sub 018h		;54bf
	ld d,a			;54c1
	exx			;54c2   ; Y a mirar esa
	jr MIRA_LA_PRIMERA		;54c3
MIRA_CASILLA_GRANDE:		; Los tiles del 0x87 para arriba, que ocupan mas de una casilla
	exx			;54c5
	push de			;54c6
	ld l,a			;54c7
	bit 0,l		;54c8   ; El bit 0 del tile corre el margen ocho pixeles a un lado...
	jr z,MEDIO_TILE_A_UN_LADO		;54ca
	ld a,e			;54cc   ; Ocho pixeles a un lado
	sub 008h		;54cd
	ld e,a			;54cf
MEDIO_TILE_A_UN_LADO:
	ld a,d			;54d0
	bit 1,l		;54d1   ; ...el bit 1, ocho por el otro...
	jr z,MEDIO_TILE_DE_VUELTA		;54d3
	sub 008h		;54d5   ; Y ocho por el otro
	ld d,a			;54d7
MEDIO_TILE_DE_VUELTA:
	bit 3,l		;54d8   ; ...y el bit 3, cuatro de vuelta
	jr z,LOS_MARGENES_DEL_TILE		;54da
	add a,004h		;54dc   ; O cuatro de vuelta
	ld d,a			;54de
LOS_MARGENES_DEL_TILE:
	ld a,l			;54df
	push hl			;54e0
	ld hl,055fbh		;54e1   ; La tabla de 0x55FB, de cuatro en cuatro
	rra			;54e4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	rra			;54e5
	and 01ch		;54e6
	call HL_MAS_A		;54e8   ; La entrada de la tabla
	call HAY_CHOQUE		;54eb   ; Y la prueba de siempre
	pop hl			;54ee
	pop de			;54ef
	jr nc,SIGUIENTE_CASILLA		;54f0
	ld a,001h		;54f2   ; 0xE51D a uno: la nave ha tocado el terreno
	ld (0e51dh),a		;54f4   ; 0xE51D a uno: la nave ha tocado
	ex de,hl			;54f7
	push hl			;54f8
	call POSICION_A_NOMBRE		;54f9   ; De la posicion sale la casilla
	ld a,e			;54fc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push af			;54fd
	call ABRE_BOQUETE		;54fe   ; Y con eso se enciende la explosion
	pop af			;5501
	pop hl			;5502
	call COLOCA_EXPLOSION		;5503   ; Y las fichas suben a la pantalla
	call VUELCA_LAS_EXPLOSIONES		;5506
LA_NAVE_HA_TOCADO:
	scf			;5509
	ret			;550a
CHOQUE_DEL_DISPARO:		; El disparo de la nave contra lo que vuela
	ld a,l			;550b
	and 01fh		;550c   ; Los cinco bits bajos por ocho: la casilla en pixeles
	rlca			;550e
	rlca			;550f
	rlca			;5510
	ld b,a			;5511
	inc de			;5512
	ld a,(de)			;5513
	ld c,a			;5514
	ld hl,0e7d8h		;5515
MIRA_ESTA_FICHA:
	push hl			;5518
	ld a,0d1h		;5519   ; 0xD1 es la ficha apagada: ahi se acaba la lista
	cp (hl)			;551b
	jr z,LA_SIGUIENTE_FICHA		;551c
	ld e,(hl)			;551e
	inc hl			;551f
	ld d,(hl)			;5520
	inc hl			;5521
	ld a,(hl)			;5522
	exx			;5523
	ld c,a			;5524
	exx			;5525
	ld hl,055bah		;5526   ; Los margenes salen de 0x55BA, segun el dibujo de la ficha
	call HL_MAS_A		;5529   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call HAY_CHOQUE		;552c
	exx			;552f
	ld a,c			;5530
	exx			;5531
	jp c,REVIENTA_LO_TOCADO		;5532   ; Con carry, tocado
LA_SIGUIENTE_FICHA:
	pop hl			;5535
	ld a,004h		;5536
	add a,l			;5538
	cp 0e8h		;5539   ; De cuatro en cuatro hasta la 0xE8: diez fichas
	ret z			;553b
	ld l,a			;553c
	jr MIRA_ESTA_FICHA		;553d
CHOQUE_DE_LA_BOMBA:		; La bomba de 0xE7E8 contra lo que vuela
	ld bc,(0e7e8h)		;553f
	ld hl,0e7d8h		;5543
MIRA_ESTA_CON_LA_BOMBA:
	push hl			;5546   ; Se guarda el principio de la lista para poder volver
	ld a,0d1h		;5547
	cp (hl)			;5549
	jr z,LA_SIGUIENTE_CON_LA_BOMBA		;554a
	ld e,(hl)			;554c   ; Los dos bytes de posicion de la ficha
	inc hl			;554d
	ld d,(hl)			;554e
	inc hl			;554f
	ld a,(hl)			;5550
	exx			;5551
	ld c,a			;5552
	exx			;5553
	ld hl,055aah		;5554   ; Los mismos margenes, pero los de 0x55AA
	call HL_MAS_A		;5557   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y los margenes, segun el dibujo que lleve
	call HAY_CHOQUE		;555a
	exx			;555d
	ld a,c			;555e
	exx			;555f
	jp c,REVIENTA_LO_TOCADO		;5560
LA_SIGUIENTE_CON_LA_BOMBA:
	pop hl			;5563   ; Cuatro bytes por ficha, hasta la 0xE8
	ld a,004h		;5564
	add a,l			;5566
	cp 0e8h		;5567
	ret z			;5569
	ld l,a			;556a
	jr MIRA_ESTA_CON_LA_BOMBA		;556b
CHOQUE_CON_LA_BASE:		; La bomba contra el deposito de 0xE7C8
	ld bc,(0e7e8h)		;556d
	ld de,(0e7c8h)		;5571
	ld hl,05613h		;5575
	call HAY_CHOQUE		;5578   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret nc			;557b
	xor a			;557c
	ld (0e54ah),a		;557d   ; 0xE54A y 0xE54B a cero
	ld (0e54bh),a		;5580
	ld hl,(0e7c8h)		;5583
	call PONE_EXPLOSION		;5586
	ld a,0d1h		;5589   ; Y las dos fichas del deposito se apagan con el dibujo 0xD1
	ld (0e7c8h),a		;558b
	ld (0e7cch),a		;558e
	ld hl,0e7c8h		;5591
	ld de,03b30h		;5594
	ld b,008h		;5597
	call COPIA_A_VRAM		;5599
	scf			;559c
	ret			;559d

; ----------------------------------------------------------------------
; DATOS margenes_de_la_bomba_559E: parte (0x55D7-0x55E3 del cartucho) de
;   margenes_de_la_bomba: Los cuatro bytes por familia de tile con los que
;   0x5B29 del cartucho llama a HAY_CHOQUE; el indice es el nibble alto del
;   tile y siete. Como las tablas de 0x566B del cartucho y 0x58D6 del
;   cartucho, arranca DENTRO del codigo: sus cuatro primeros bytes son los del
;   `call 0x4C69` y el `scf`/`ret` de 0x5599, asi que la familia 0 no puede
;   leerla de verdad.
;   0x559e..0x55aa  (12 bytes)
DATA_margenes_de_la_bomba_559E:
	defb 00ch,010h,00ch,00bh,00eh,012h,00bh,00fh,003h,00bh,00bh,00dh	; 559e  ............

; ----------------------------------------------------------------------
; DATOS margenes_de_la_bomba: Los margenes con los que CHOQUE_DE_LA_BOMBA
;   llama a HAY_CHOQUE, indexados por el dibujo de la ficha (0x5554).
;   0x55aa..0x55ba  (16 bytes)
DATA_margenes_de_la_bomba:
	defb 006h,00bh,008h,00eh,005h,00bh,00ch,009h,00eh,013h,00ch,00bh,006h,00bh,008h,00eh	; 55aa  ................

; ----------------------------------------------------------------------
; DATOS margenes_del_disparo: Los margenes con los que CHOQUE_DEL_DISPARO
;   llama a HAY_CHOQUE, indexados por el dibujo de la ficha (0x5526).
;   0x55ba..0x55ce  (20 bytes)
DATA_margenes_del_disparo:
	defb 003h,00bh,00bh,00dh,006h,00eh,011h,009h,00eh,014h,011h,00bh,010h,020h,00dh,00dh	; 55ba  ............. ..
	defb 010h,020h,010h,00ch	; 55ca

; ----------------------------------------------------------------------
; DATOS margenes_de_lo_que_vuela: Los rectangulos con los que 0x53B0 llama a
;   HAY_CHOQUE: cuatro bytes por clase de zona, y el indice es (0xE053) and 3
;   por cuatro.
;   0x55ce..0x55de  (16 bytes)
DATA_margenes_de_lo_que_vuela:
	defb 001h,015h,006h,00bh	; 55ce
	defb 00ch,020h,006h,00dh	; 55d2
	defb 006h,01ah,003h,00fh	; 55d6
	defb 004h,019h,005h,010h	; 55da

; ----------------------------------------------------------------------
; DATOS formas_de_tile_del_techo: Seis tiles de tres bytes, del 0x81 al 0x86:
;   por donde se pasa por cada saliente del techo. Las lee 0x5439, o sea la
;   rama de 0xE054.
;   0x55de..0x55f0  (18 bytes)
DATA_formas_de_tile_del_techo:
	defb 008h,001h,00fh	; 55de
	defb 000h,000h,000h	; 55e1
	defb 008h,004h,012h	; 55e4
	defb 008h,008h,012h	; 55e7
	defb 000h,000h,000h	; 55ea
	defb 008h,008h,014h	; 55ed

; ----------------------------------------------------------------------
; DATOS formas_de_tile_del_suelo: Tres tiles de tres bytes, del 0x81 al 0x83:
;   la forma de las cuestas del suelo, que es lo unico contra lo que se choca
;   en el juego publicado (0x5425).
;   0x55f0..0x55f9  (9 bytes)
DATA_formas_de_tile_del_suelo:
	defb 00ch,008h,012h	; 55f0
	defb 00ch,008h,014h	; 55f3
	defb 000h,000h,000h	; 55f6

; ----------------------------------------------------------------------
; DATOS dos_bytes_sin_dueno_5632: `0C 00`, entre las formas del suelo (tres
;   tiles de tres bytes) y las de los tiles grandes (cinco de cuatro). No hay
;   en toda la ROM ningun `ld hl,05632h` ni nada que caiga aqui, y no encajan
;   ni con las filas de tres de arriba ni con las de cuatro de abajo. Ver la
;   pagina de preguntas abiertas.
;   0x55f9..0x55fb  (2 bytes)
DATA_dos_bytes_sin_dueno_5632:
	defb 00ch,000h	; 55f9

; ----------------------------------------------------------------------
; DATOS formas_de_tile_grande: Los margenes de los tiles del 0x87 para arriba,
;   de cuatro en cuatro (0x54E1).
;   0x55fb..0x560f  (20 bytes)
DATA_formas_de_tile_grande:
	defb 00eh,00ch,002h,010h	; 55fb
	defb 00bh,01fh,008h,00fh	; 55ff
	defb 00dh,020h,008h,014h	; 5603
	defb 004h,019h,007h,012h	; 5607
	defb 006h,01ah,005h,011h	; 560b

; ----------------------------------------------------------------------
; DATOS margenes_del_deposito: Los cuatro bytes con los que MIRA_SI_ATERRIZA
;   (0x50A7 del cartucho) llama a HAY_CHOQUE: el rectangulo del deposito del
;   final de zona, sobre el que la nave aterriza.
;   0x560f..0x5613  (4 bytes)
DATA_margenes_del_deposito:
	defb 00eh,006h,00ch,006h	; 560f

; ----------------------------------------------------------------------
; DATOS margenes_de_la_base: Los cuatro bytes con los que CHOQUE_CON_LA_BASE
;   llama a HAY_CHOQUE (0x5575).
;   0x5613..0x5617  (4 bytes)
DATA_margenes_de_la_base:
	defb 00bh,011h,00ch,00eh	; 5613

; ======================================================================
; CODIGO 0x5617..0x5634  (29 bytes)
; ======================================================================


REVIENTA_LO_TOCADO:		; Apaga la ficha, coloca la explosion y paga cien puntos
	pop hl			;5617
	ld (hl),0d1h		;5618   ; 0xD1 apaga la ficha que se acaba de tocar
	ld hl,05632h		;561a   ; La tabla de 0x5632 dice cuanto se corre la explosion respecto a la ficha
	rrca			;561d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call HL_MAS_A		;561e
	ld a,(hl)			;5621
	inc hl			;5622
	ld b,(hl)			;5623
	add a,e			;5624
	ld l,a			;5625
	ld a,d			;5626
	sub b			;5627
	ld h,a			;5628
	exx			;5629
	ld de,00100h		;562a   ; Cien puntos por lo que se acaba de reventar
	call SUMA_ESTE_PREMIO		;562d
	exx			;5630   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp PONE_EXPLOSION		;5631   ; Y este `jp` es la ultima instruccion del bloque: sus dos bytes de operando son ya los dos primeros de la tabla de arriba

; ----------------------------------------------------------------------
; DATOS desplazamientos_de_la_explosion_5634: parte (0x566D-0x5675 del
;   cartucho) de desplazamientos_de_la_explosion: Pares (columna, fila) que
;   0x561A suma a la ficha reventada para poner ahi la explosion; el indice
;   llega dividido por dos con un `rrca`. La tabla arranca en 0x566B del
;   cartucho, que son los dos bytes del operando del `jp 0x5B59` de 0x566A del
;   cartucho: las dos primeras entradas caen encima del propio codigo, asi que
;   el indice nunca puede valer 0 ni 1. Los diez bytes de 0x5634 en adelante
;   son los que se usan de verdad.
;   0x5634..0x563c  (8 bytes)
DATA_desplazamientos_de_la_explosion_5634:
	defb 005h,005h,004h,000h,0feh,004h,002h,005h	; 5634  ........

; ======================================================================
; CODIGO 0x563c..0x58a3  (615 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; El boquete: una bomba se lleva un trozo de terreno
; ----------------------------------------------------------------------
ABRE_BOQUETE:		; Borra del buffer las casillas que se lleva la explosion y las sube a la VRAM
	cp 092h		;563c   ; Por debajo de 0x92 y por encima de 0xEF no hay terreno que romper
	ret c			;563e
	cp 0f0h		;563f
	ret nc			;5641
ABRE_BOQUETE_AQUI:
	push de			;5642
	ld d,a			;5643
	and 007h		;5644   ; Los tres bits bajos dicen si el boquete cae en media casilla
	rra			;5646
	ld c,a			;5647
	ld a,l			;5648
	jr nc,CORRE_MEDIA_CASILLA		;5649
	sub 020h		;564b
CORRE_MEDIA_CASILLA:
	sub c			;564d
	ld l,a			;564e
	push hl			;564f
	bit 1,h		;5650   ; El bit 1 de la fila elige la pagina del buffer: 0xE800 o esa mas 0x3E0
	ld h,0e8h		;5652
	jr nz,LIMPIA_LA_FILA		;5654
	ld bc,003e0h		;5656
	add hl,bc			;5659
LIMPIA_LA_FILA:
	push hl			;565a
	ld c,000h		;565b
	ld (hl),c			;565d   ; Dos casillas a cero
	inc hl			;565e
	ld (hl),c			;565f
	ld a,l			;5660
	add a,01eh		;5661   ; 0x1E mas abajo es la fila siguiente del buffer
	ld l,a			;5663
	ld b,(hl)			;5664
	inc hl			;5665
	ld (hl),c			;5666
	inc hl			;5667
	ld (hl),c			;5668
	inc hl			;5669
	ld c,(hl)			;566a
	bit 3,d		;566b
	jr z,LA_FILA_DE_ABAJO		;566d
	dec l			;566f
LA_FILA_DE_ABAJO:
	inc h			;5670
	inc h			;5671
	ld a,d			;5672
	cp 0b0h		;5673   ; Por debajo de la fila 0xB0 no se toca el borde
	jr nc,LIMPIA_EN_MEDIO		;5675
	xor a			;5677
	cp c			;5678
	jr z,PONE_LA_CUESTA		;5679
	ld a,083h		;567b   ; 0x83 y 0x86 son las cuestas: el borde del boquete no queda recto,
PONE_LA_CUESTA:
	ld (hl),a			;567d
LIMPIA_EN_MEDIO:
	dec hl			;567e
	xor a			;567f
	ld (hl),a			;5680
	dec hl			;5681
	cp b			;5682
	jr z,LA_OTRA_CUESTA		;5683
	ld a,086h		;5685   ; se le pone la pieza que corresponde a cada lado
LA_OTRA_CUESTA:
	ld (hl),a			;5687   ; 0x86 cierra el boquete por el otro lado
	ld a,l			;5688
	sub 020h		;5689   ; Y otra fila mas arriba, que tambien se limpia
	ld l,a			;568b
	xor a			;568c   ; La fila de encima tambien se limpia
	ld (hl),a			;568d
	inc l			;568e
	ld (hl),a			;568f
	ld a,d			;5690
	cp 0b0h		;5691
	jr nc,EL_BOQUETE_A_LA_VRAM		;5693
	inc l			;5695   ; Y por debajo de la fila 0xB0 una casilla mas
	ld (hl),000h		;5696
EL_BOQUETE_A_LA_VRAM:
	pop de			;5698
	dec de			;5699
	pop hl			;569a
	set 6,h		;569b   ; El bit 6 puesto en H: la direccion de la VRAM es de escritura
	bit 3,a		;569d
	jr z,MANDA_LA_DIRECCION		;569f
	inc d			;56a1
	inc d			;56a2
MANDA_LA_DIRECCION:
	push de			;56a3
	ld c,002h		;56a4
L_56A6:
	call 00053h		;56a6   ; BIOS SETWRT - Enables VDP to write | DISCO: 16 bytes distintos del cartucho, con bytes de mas o de menos (tras ESCRIBE_EN_LA_VRAM)
	ld b,004h		;56a9
	ld a,(00007h)		;56ab
	exx			;56ae
	ld c,a			;56af
	exx			;56b0
L_56B1:
	ld a,(de)			;56b1
	exx			;56b2
	out (c),a		;56b3
	exx			;56b5
	inc de			;56b6
	ld a,e			;56b7
	and 01fh		;56b8   ; Al llegar al final de la fila de la tabla de nombres se corta
	cp 01fh		;56ba
	jr z,LA_SEGUNDA_FILA_DEL_BOQUETE		;56bc
	djnz L_56B1		;56be   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `djnz $-11` -> `djnz L_56B1`
LA_SEGUNDA_FILA_DEL_BOQUETE:
	dec c			;56c0
	jr z,EL_BOQUETE_ESTA_HECHO		;56c1
	pop de			;56c3
	ld a,e			;56c4   ; 0x20 bytes mas: la fila de debajo
	add a,020h		;56c5
	ld e,a			;56c7
	ld a,020h		;56c8
	call HL_MAS_A		;56ca
	jr L_56A6		;56cd   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `jr $-35` -> `jr L_56A6`
EL_BOQUETE_ESTA_HECHO:
	res 6,h		;56cf
	pop de			;56d1
	or a			;56d2
	ei			;56d3
	ret			;56d4
SUELTA_EN_ZONA_0:		; Lo que dispara el terreno en las zonas de clase 0
	push hl			;56d5
	push de			;56d6
	ld a,l			;56d7
	cp 058h		;56d8   ; Por debajo de la fila 0x58 se mira una cosa y por encima otra
	ld a,r		;56da   ; El registro R de dado: tres bits, y sobre 0x30
	and 038h		;56dc   ; FALLO DEL JUEGO: el and 0x38 pone el acarreo a 0 (el del cp 0x58 de 0x56D8 se pierde) y el add 0x30 (hasta 0x68) no lo vuelve a levantar: el jr nc de 0x56E0 siempre salta a APUNTA_A_LA_NAVE; la segunda tanda (LA_SEGUNDA_TANDA) no se usa desde aqui y la fila 0x58 no cuenta
	add a,030h		;56de
	jr nc,APUNTA_A_LA_NAVE		;56e0
	ld a,l			;56e2
	jr nc,LA_SEGUNDA_TANDA		;56e3
	add a,a			;56e5
	ld c,a			;56e6
	ld a,0b0h		;56e7   ; 0xB0 menos el doble: se dispara hacia donde esta la nave
	sub c			;56e9
APUNTA_A_LA_NAVE:
	add a,h			;56ea
	ld h,a			;56eb
	ld c,0b0h		;56ec
	call BUSCA_EN_EL_TERRENO		;56ee   ; 0x57C1 dice si en esa casilla hay de donde disparar
	jr nc,LA_SEGUNDA_TANDA		;56f1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,002h		;56f3
	call ARRANCA_UN_DISPARO		;56f5
LA_SEGUNDA_TANDA:
	pop de			;56f8
	pop hl			;56f9
SUELTA_EN_ZONA_1:		; Lo mismo, con otro alcance, si la zona no es la primera
	push hl			;56fa
	push de			;56fb
	ld a,(0e053h)		;56fc   ; En la zona 0 no dispara nadie: es la de aprender
	or a			;56ff
	jr z,LA_TERCERA_TANDA		;5700
	ld c,0b0h		;5702
	ld a,050h		;5704   ; 0x50 menos la fila: cuanto se adelanta el disparo
	sub l			;5706
	ld b,a			;5707
	jr nc,ADELANTA_EL_DISPARO		;5708
	ld b,010h		;570a
ADELANTA_EL_DISPARO:
	ld a,h			;570c
	sub b			;570d
	jr nc,GUARDA_LA_COLUMNA		;570e
	ld a,010h		;5710
GUARDA_LA_COLUMNA:
	ld h,a			;5712
	call BUSCA_EN_EL_TERRENO		;5713
	jr nc,LA_TERCERA_TANDA		;5716   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,001h		;5718   ; Con clase 1 el disparo es de otro tipo
	call ARRANCA_UN_DISPARO		;571a
LA_TERCERA_TANDA:
	pop de			;571d   ; Se recuperan la posicion y el destino
	pop hl			;571e
	ld a,(0e514h)		;571f   ; El bit 6 del contador de la fase: la tercera tanda no va siempre
	bit 6,a		;5722
	ret nz			;5724
	ld a,050h		;5725
	sub l			;5727
	jr c,POR_EL_OTRO_LADO		;5728
	add a,h			;572a   ; Hacia donde queda la nave respecto de la torre
	ld h,a			;572b
	jr BUSCA_DE_DONDE_SALE		;572c
POR_EL_OTRO_LADO:
	ld a,h			;572e
	cp 030h		;572f
	jr nc,BUSCA_DE_DONDE_SALE		;5731
	add a,098h		;5733   ; Pasada la columna 0x30 se le suman 0x98: se da la vuelta por el otro lado
	ld h,a			;5735
BUSCA_DE_DONDE_SALE:
	ld c,0b0h		;5736
	call BUSCA_EN_EL_TERRENO		;5738
	ret nc			;573b
	ld c,000h		;573c
ARRANCA_UN_DISPARO:		; Da de alta el disparo numero 0xE549 y lo hace sonar
	ld a,(0e549h)		;573e   ; 0xE549 es cual de los huecos toca
	ld b,a			;5741
	add a,03ch		;5742   ; 0x3C mas el hueco: donde se apunta de que clase es
	ld l,a			;5744
	ld h,0e5h		;5745
	ld (hl),c			;5747
	ld a,b			;5748
	add a,a			;5749   ; El doble mas 0x40: dos bytes por hueco para la posicion
	add a,040h		;574a
	ld l,a			;574c
	ld (hl),060h		;574d   ; 0x60 y 0xE6: donde arranca dentro del buffer
	inc hl			;574f
	ld (hl),0e6h		;5750
	ld a,004h		;5752   ; Y el sonido de que algo ha salido
	jp 0c82ch		;5754   ; DISCO: al gancho (pide_1) en vez de `jp SUENA_ESTO`
MUEVE_LO_DE_ZONA_1:		; Las cuatro fichas de 0xE7E4 en las zonas de clase 1
	ld a,(0e058h)		;5757
	or a			;575a   ; Con la partida detenida, nada
	ret nz			;575b
	ld hl,0e548h		;575c   ; 0xE548 cuenta hacia atras y se queda en cero, sin pasarse
	dec (hl)			;575f
	jp p,RECORRE_LAS_CUATRO		;5760
	inc (hl)			;5763
RECORRE_LAS_CUATRO:
	ld hl,0e7e4h		;5764   ; Las cuatro fichas de 0xE7E4 y sus cuatro cuentas de 0xE53B
	ld de,0e53bh		;5767
	ld b,004h		;576a
	ld a,(0e053h)		;576c   ; En la zona 1 hay una ficha menos
	dec a			;576f   ; En la zona 1 hay una ficha menos
	jr nz,BUSCA_UNA_LIBRE		;5770
	dec b			;5772
	dec de			;5773
	ld a,l			;5774   ; Cuatro bytes hacia atras por ficha
	sub 004h		;5775
	ld l,a			;5777
BUSCA_UNA_LIBRE:
	ld a,0d1h		;5778   ; 0xD1 es la ficha libre: la primera que se encuentre se usa
	cp (hl)			;577a
	jr z,PONE_FICHA_AL_AZAR		;577b
	ld a,l			;577d
	sub 004h		;577e
	ld l,a			;5780
	dec de			;5781
	djnz BUSCA_UNA_LIBRE		;5782   ; Y si estan todas ocupadas, no sale nada
	ret			;5784
PONE_FICHA_AL_AZAR:		; Coloca la ficha en una columna cualquiera
	ld a,r		;5785   ; Seis bits del registro R: la columna donde aparece
	and 03fh		;5787
	ld (hl),a			;5789
	inc hl			;578a
	ld (hl),0fch		;578b   ; 0xFC es la fila de salida, casi abajo del todo
	ld a,r		;578d   ; Y un bit mas de R decide entre las dos clases
	and 001h		;578f
	ld (de),a			;5791
	ret			;5792
SUELTA_EN_ZONA_2:		; Lo que sale en las zonas de clase 2 y siguientes
	ld hl,(0e7d0h)		;5793
	jr nz,CUANTO_LLEVA_LA_FASE		;5796
	ld de,03880h		;5798   ; VRAM 0x3880, y 0xC0 es el nibble que se busca en el terreno
	ld c,0c0h		;579b
CUANTO_LLEVA_LA_FASE:
	ld a,(0e514h)		;579d   ; El contador de la fase, doblado: cuanto mas dura, mas lejos aparecen
	add a,a			;57a0
	cp 070h		;57a1
	jr c,COLUMNA_AL_AZAR		;57a3
	cp 0b0h		;57a5
	jr c,GUARDA_LA_COLUMNA_2		;57a7
COLUMNA_AL_AZAR:
	ld a,r		;57a9   ; Cuatro bits del registro R: la columna, en saltos de cuatro
	and 03ch		;57ab
	add a,h			;57ad
GUARDA_LA_COLUMNA_2:
	ld h,a			;57ae
	call BUSCA_EN_EL_TERRENO		;57af
	ret nc			;57b2
	ld a,l			;57b3
	rrca			;57b4   ; Dos `rrca` y menos 0x82: de la fila sale el hueco de 0xE5xx
	rrca			;57b5
	sub 082h		;57b6
	ld l,a			;57b8
	ld h,0e5h		;57b9
	ld a,r		;57bb   ; Y un bit de R decide de que clase es
	and 001h		;57bd
	ld (hl),a			;57bf
	ret			;57c0

; ----------------------------------------------------------------------
; Buscar en el propio decorado de que sitios sale algo
; ----------------------------------------------------------------------
BUSCA_EN_EL_TERRENO:		; Mira dos casillas de la VRAM: con carry, ahi hay de donde salir
	ld b,002h		;57c1   ; Dos casillas, no mas
	ld a,h			;57c3   ; Tres `rra` y los cinco bits: la columna pasada a casilla
	rra			;57c4
	rra			;57c5
	rra			;57c6
	and 01fh		;57c7
	add a,e			;57c9
	ld e,a			;57ca
	ex de,hl			;57cb
LEE_ESTA_CASILLA:
	call VPEEK_HL		;57cc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Se lee el tile de la VRAM
	ld d,a			;57cf
	and 0f0h		;57d0   ; Solo importa el nibble alto: es la familia del tile
	cp c			;57d2
	jr z,BUSCA_FICHA_LIBRE		;57d3
	inc hl			;57d5
	djnz LEE_ESTA_CASILLA		;57d6
	or a			;57d8   ; Sin carry: en esas dos casillas no hay nada
	ret			;57d9
BUSCA_FICHA_LIBRE:		; El primer hueco libre de 0xE7D8, y con la zona 8 uno mas
	ld a,d			;57da
	push hl			;57db
	push af			;57dc
	call POSICION_A_PATRON		;57dd
	ex de,hl			;57e0
	ld hl,0e7d8h		;57e1
	ld b,003h		;57e4   ; Tres fichas a la vez...
	ld a,(0e053h)		;57e6
	cp 008h		;57e9   ; De la zona 8 en adelante caben cuatro a la vez en vez de tres
	jr c,MIRA_SI_ESTA_LIBRE		;57eb
	inc b			;57ed
MIRA_SI_ESTA_LIBRE:
	ld a,0d1h		;57ee   ; 0xD1 es el dibujo de la ficha libre
	cp (hl)			;57f0
	jr z,DA_DE_ALTA_LA_FICHA		;57f1
	ld a,004h		;57f3
	add a,l			;57f5
	ld l,a			;57f6
	djnz MIRA_SI_ESTA_LIBRE		;57f7
	pop af			;57f9   ; Sin ninguna libre, se vuelve sin carry
	pop hl			;57fa
	ret			;57fb
DA_DE_ALTA_LA_FICHA:		; Pone la ficha en su sitio y le abre el hueco en el terreno
	ld a,l			;57fc   ; Dos `rrca` y menos 0x36 dan el numero de hueco, que se guarda en 0xE549
	rrca			;57fd
	rrca			;57fe
	sub 036h		;57ff
	ld (0e549h),a		;5801
	ld (hl),e			;5804
	inc hl			;5805
	ld (hl),d			;5806
	exx			;5807
	pop af			;5808
	pop hl			;5809
	call ABRE_BOQUETE_AQUI		;580a   ; 0x5642 esta dentro de ABRE_BOQUETE: se lleva el trozo de terreno
	exx			;580d
	ld a,l			;580e   ; Menos 0xD1: de la direccion de la ficha sale su sitio en la VRAM 0x3B00
	sub 0d1h		;580f
	ld e,a			;5811
	ld d,03bh		;5812
	ld b,002h		;5814
	dec hl			;5816
	call COPIA_A_VRAM		;5817
	scf			;581a
	ret			;581b

; ----------------------------------------------------------------------
; Lo que dispara el terreno en las zonas altas
; ----------------------------------------------------------------------
SUELTA_DE_LAS_ZONAS_ALTAS:		; De la zona 3 en adelante, lo que sale de las torres
	ld a,(0e50dh)		;581c   ; Con 0xE50D a cero todavia no toca
	or a			;581f
	ret z			;5820
	ld a,(0e054h)		;5821
	ld c,a			;5824
	ld a,(0e053h)		;5825
	cp 010h		;5828   ; De la zona 16 en adelante ya no sube: el tope es 12
	jr c,CUANTOS_CABEN		;582a
	ld a,00ch		;582c
CUANTOS_CABEN:
	ld hl,058a1h		;582e   ; Cuantos pueden salir a la vez, segun la zona
	call HL_MAS_A		;5831   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,(hl)			;5834
	ld a,(0e053h)		;5835
	and 003h		;5838
	dec a			;583a
	jr z,LA_POSICION_DE_LA_NAVE		;583b
	ld a,(0e7d0h)		;583d   ; Cuatro `rra` y cuatro bits: la columna de la nave pasada a casilla
	rra			;5840
	rra			;5841
	rra			;5842
	rra			;5843
	and 00fh		;5844
	dec c			;5846
	jr z,HACIA_EL_OTRO_LADO		;5847
	sub 003h		;5849
	jr nc,SUMA_EL_ALCANCE		;584b
	jr LA_POSICION_DE_LA_NAVE		;584d
HACIA_EL_OTRO_LADO:
	neg		;584f
	add a,005h		;5851
	jr nc,LA_POSICION_DE_LA_NAVE		;5853
SUMA_EL_ALCANCE:
	add a,b			;5855
	ld b,a			;5856
	ld a,(0e7d0h)		;5857
	cp 068h		;585a   ; Pasada la columna 0x68 solo salen dos
	jr c,LA_POSICION_DE_LA_NAVE		;585c
	ld b,002h		;585e
LA_POSICION_DE_LA_NAVE:
	ld hl,(0e7d0h)		;5860
	ld a,078h		;5863   ; 0x78 menos la fila: hacia donde queda la nave
	sub l			;5865
	jr c,PASA_A_CASILLA		;5866
	add a,038h		;5868
	add a,h			;586a
	jr nc,DIVIDE_ENTRE_OCHO		;586b
	ld l,01eh		;586d
	jr LA_PAGINA_DEL_BUFFER		;586f
PASA_A_CASILLA:
	ld a,h			;5871
	add a,038h		;5872
DIVIDE_ENTRE_OCHO:
	rra			;5874
	rra			;5875
	rra			;5876
	and 01fh		;5877
	ld l,a			;5879
LA_PAGINA_DEL_BUFFER:
	ld h,0eah		;587a   ; 0xEAxx: la pagina del buffer donde se mira el terreno
MIRA_SI_ES_TORRE:
	ld a,(hl)			;587c
	cp 098h		;587d   ; 0x98 es el tile del que salen: si no, se prueba la casilla de al lado
	jr z,BUSCA_HUECO_DE_DISPARO		;587f
	dec l			;5881
	ld a,l			;5882
	cp 006h		;5883   ; Y de la casilla 6 no se pasa
	ret c			;5885
	djnz MIRA_SI_ES_TORRE		;5886
	ret			;5888
BUSCA_HUECO_DE_DISPARO:		; El primer hueco libre de las cuatro fichas de 0xE551
	ex de,hl			;5889
	ld hl,0e551h		;588a
	ld b,004h		;588d
MIRA_ESTE_HUECO:
	ld a,(hl)			;588f
	cp 038h		;5890   ; Por debajo de la fila 0x38 el hueco esta libre
	jr c,ARRANCA_EL_DISPARO		;5892
	inc l			;5894
	inc l			;5895
	djnz MIRA_ESTE_HUECO		;5896
	ret			;5898
ARRANCA_EL_DISPARO:		; Pone el dibujo 0xBA y lo hace sonar
	ld (hl),0bah		;5899   ; 0xBA es el dibujo del disparo que sube
	dec l			;589b
	inc e			;589c
	ld (hl),e			;589d
	ld a,003h		;589e   ; Y el sonido 3, el de que alguien dispara
	jp 0c82ch		;58a0   ; DISCO: al gancho (pide_1) en vez de `jp SUENA_ESTO`

; ----------------------------------------------------------------------
; DATOS cuantos_salen_por_zona_58A3: parte (0x58D8-0x58E6 del cartucho) de
;   cuantos_salen_por_zona: Lo que 0x582E lee con la zona (0xE053) de indice,
;   con tope 12. Como la tabla de 0x566B del cartucho, arranca DENTRO del `jp
;   0x5C6A` de 0x58A0: sus dos primeras entradas son los bytes 0x96 y 0x5C de
;   ese operando, asi que las zonas 0 y 1 no pueden leerla de verdad. De la 2
;   en adelante los valores suben en escalera de 1 a 5.
;   0x58a3..0x58b1  (14 bytes)
DATA_cuantos_salen_por_zona_58A3:
	defb 001h,002h,001h,001h,002h,003h,002h,001h,003h,004h,003h,002h,004h,005h	; 58a3  ..............

; ======================================================================
; CODIGO 0x58b1..0x5bfc  (843 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Mover lo que vuela en las zonas de clase 0
; ----------------------------------------------------------------------
MUEVE_LAS_FICHAS:		; Recorre las fichas de 0xE547 hacia atras y mueve cada una
	exx			;58b1
	ld hl,0e547h		;58b2
	ld bc,0e53fh		;58b5
	exx			;58b8
RECORRE_LAS_FICHAS:
	ld a,0d1h		;58b9   ; 0xD1 es la ficha libre: ahi se acaba
	cp (hl)			;58bb
	jr z,ATRAS_EN_LAS_DOS_LISTAS		;58bc
	inc hl			;58be
	exx			;58bf
	ld a,(bc)			;58c0
	exx			;58c1
	ld c,002h		;58c2   ; Segun la clase, la fila sube 2, baja 2 (0xFE) o sube 4
	or a			;58c4
	jr z,APLICA_EL_PASO		;58c5
	ld c,0feh		;58c7
	cp 001h		;58c9
	jr z,APLICA_EL_PASO		;58cb
	ld c,004h		;58cd
APLICA_EL_PASO:
	ld a,(hl)			;58cf   ; El paso que toca esta vez
	sub c			;58d0
	ld (hl),a			;58d1
	ld e,(hl)			;58d2   ; Se guarda ya movida
	dec hl			;58d3
	exx			;58d4   ; De 0xE53F sale el paso de esta ficha en la otra direccion
	ld d,(hl)			;58d5   ; Los dos bytes de la otra lista
	dec hl			;58d6
	ld e,(hl)			;58d7
	inc (hl)			;58d8   ; El paso se guarda ya subido: al fotograma siguiente sera otro
	inc hl			;58d9
	ld a,(de)			;58da
	exx			;58db
	ld c,a			;58dc
	add a,(hl)			;58dd   ; Y se suma al sitio de la ficha
	ld (hl),a			;58de
	bit 7,c		;58df   ; Con el bit 7 del paso puesto no se mira el terreno
	jr nz,ATRAS_EN_LAS_DOS_LISTAS		;58e1
	push hl			;58e3   ; Se guarda la ficha antes de mirar el terreno
	ld h,e			;58e4
	add a,010h		;58e5
	ld l,a			;58e7
	call POSICION_A_NOMBRE		;58e8   ; Se pasa a casilla y se lee el tile de la VRAM
	call VPEEK_HL		;58eb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;58ee
	add a,010h		;58ef   ; Y se compara con el borde de abajo
	cp 090h		;58f1   ; Pasada la fila 0x90 la ficha se apaga con el 0xD1
	jr c,ATRAS_EN_LAS_DOS_LISTAS		;58f3
	ld (hl),0d1h		;58f5
ATRAS_EN_LAS_DOS_LISTAS:
	exx			;58f7   ; Se retrocede en las dos listas a la vez
	dec hl			;58f8
	dec hl			;58f9
	dec bc			;58fa
	exx			;58fb
	ld a,l			;58fc   ; Cuatro bytes por ficha, de atras adelante
	sub 004h		;58fd
	ld l,a			;58ff
	djnz RECORRE_LAS_FICHAS		;5900
	jp VUELCA_LAS_CATORCE_FICHAS		;5902   ; Y al acabar, las fichas suben a la pantalla

; ----------------------------------------------------------------------
; Mover lo que vuela en las zonas de clase 1: aqui te siguen
; ----------------------------------------------------------------------
MUEVE_LAS_FICHAS_1:		; Como 0x58B1, pero mirando el terreno y persiguiendo a la nave
	ld de,0e53bh		;5905
RECORRE_LAS_FICHAS_1:
	ld a,0d1h		;5908
	cp (hl)			;590a   ; 0xD1, ficha libre: no hay mas que mover
	jr z,ATRAS_EN_LA_LISTA		;590b
	inc hl			;590d
	ld a,(hl)			;590e
	sub 002h		;590f   ; Dos columnas por fotograma, siempre hacia la izquierda
	ld (hl),a			;5911
	dec hl			;5912
	ld c,a			;5913
	jr c,APAGA_ESTA_FICHA		;5914   ; Y al desbordarse por la izquierda, la ficha se apaga
	push hl			;5916
	push de			;5917
	ld a,(de)			;5918
	ld e,a			;5919
	ld d,003h		;591a   ; El paso de subida arranca en 3...
	ld a,(0e053h)		;591c
	cp 006h		;591f   ; ...y de la zona 6 en adelante, en 4: mas deprisa
	jr c,EL_PASO_DE_SUBIDA		;5921
	inc d			;5923
EL_PASO_DE_SUBIDA:
	ld a,d			;5924
	ld d,008h		;5925
	dec e			;5927
	jr nz,GUARDA_EL_PASO		;5928
	ld d,0f8h		;592a   ; Con el otro sentido, 0xF8: se baja en vez de subir
	neg		;592c
	dec a			;592e
GUARDA_EL_PASO:
	ld e,a			;592f
	ld a,l			;5930
	cp 0e0h		;5931
	jr c,APLICA_EL_PASO_1		;5933
	inc e			;5935
APLICA_EL_PASO_1:
	ld a,(hl)			;5936
	add a,e			;5937
	ld (hl),a			;5938
	add a,008h		;5939   ; Se mira dos casillas por delante, no la de encima
	add a,008h		;593b
	jr c,DEJA_LA_FICHA_LIBRE		;593d   ; Desbordado, la ficha se ha salido de la pantalla
	add a,d			;593f
	ld l,a			;5940
	ld h,c			;5941
	call POSICION_A_NOMBRE		;5942
	call VPEEK_HL		;5945   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop de			;5948
	cp 006h		;5949   ; Tile por debajo del 6: aire, se puede seguir
	jr c,RECUPERA_LA_FICHA		;594b
	ld a,(de)			;594d   ; Y si no, se le da la vuelta al sentido y sube en vez de bajar
	or a			;594e
	ld a,001h		;594f
	jr z,DA_LA_VUELTA_AL_SENTIDO		;5951
	xor a			;5953
DA_LA_VUELTA_AL_SENTIDO:
	ld (de),a			;5954
RECUPERA_LA_FICHA:
	pop hl			;5955
ATRAS_EN_LA_LISTA:
	dec de			;5956
	ld a,l			;5957
	sub 004h		;5958
	ld l,a			;595a
	djnz RECORRE_LAS_FICHAS_1		;595b
MIRA_DONDE_ESTA_LA_NAVE:		; Deja en 0xE538 hacia que lado queda la nave
	ld hl,0e7d8h		;595d
	ld a,(hl)			;5960
	cp 090h		;5961   ; Por encima de la fila 0x90 no se persigue
	jr nc,Y_A_SUBIR_LAS_FICHAS		;5963
	ld a,(0e7d0h)		;5965
	ld c,a			;5968
	sub (hl)			;5969
	sub 019h		;596a   ; 0x19 de margen: dentro de eso ya se le da por encima
	add a,031h		;596c
	jr c,Y_A_SUBIR_LAS_FICHAS		;596e
	ld a,c			;5970
	ld c,001h		;5971
	sub (hl)			;5973   ; 0xE538 a 1 si la nave queda a un lado y a 0 si al otro
	jr c,GUARDA_EL_LADO		;5974
	dec c			;5976
GUARDA_EL_LADO:
	ld a,c			;5977
	ld (0e538h),a		;5978
Y_A_SUBIR_LAS_FICHAS:
	jp VUELCA_LAS_CATORCE_FICHAS		;597b
APAGA_ESTA_FICHA:		; El 0xD1 que la deja libre
	ld (hl),0d1h		;597e
	jr ATRAS_EN_LA_LISTA		;5980
DEJA_LA_FICHA_LIBRE:
	pop de			;5982
	xor a			;5983
	jr DA_LA_VUELTA_AL_SENTIDO		;5984

; ----------------------------------------------------------------------
; Mover lo que vuela en las zonas de clase 2 y siguientes
; ----------------------------------------------------------------------
MUEVE_LAS_FICHAS_2:		; Con cuenta atras propia y paso de media casilla
	ld a,0d1h		;5986
	cp (hl)			;5988
	jr z,LA_FICHA_DE_ANTES		;5989
	inc hl			;598b
	dec (hl)			;598c   ; Cada ficha lleva su cuenta; al llegar a cero se acabo
	ex af,af'			;598d
	dec hl			;598e
	ex af,af'			;598f
	jr z,SE_HA_SALIDO		;5990
	ld c,0fah		;5992   ; 0xFA de paso, o 0xF8 si el hueco de 0xE533 esta marcado
	ld a,b			;5994
	add a,033h		;5995
	ld e,a			;5997
	ld d,0e5h		;5998
	ld a,(de)			;599a
	or a			;599b
	jr z,MITAD_DE_VELOCIDAD		;599c
	ld c,0f8h		;599e
MITAD_DE_VELOCIDAD:
	ld a,(0e054h)		;59a0
	ld d,a			;59a3
	ld a,c			;59a4
	bit 0,d		;59a5   ; Con el bit 0 de 0xE054 el paso se invierte...
	jr z,APLICA_EL_PASO_2		;59a7
	neg		;59a9
	srl a		;59ab   ; ...y un `srl` lo deja a la mitad: se mueve mas despacio
APLICA_EL_PASO_2:
	add a,(hl)			;59ad
	ld (hl),a			;59ae
	cp 0d0h		;59af   ; Pasado el 0xD0 se ha salido por abajo
	jr nc,SE_HA_SALIDO		;59b1
	dec d			;59b3
	jr nz,LA_FICHA_DE_ANTES		;59b4
	inc hl			;59b6
	ld d,(hl)			;59b7
	dec hl			;59b8
	push hl			;59b9
	ld h,d			;59ba
	add a,010h		;59bb
	ld l,a			;59bd
	call POSICION_A_NOMBRE		;59be   ; Se mira el tile del sitio nuevo
	call VPEEK_HL		;59c1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;59c4
	add a,010h		;59c5
	cp 020h		;59c7   ; Por debajo del tile 0x20 hay aire; si no, la ficha se apaga
	jr c,LA_FICHA_DE_ANTES		;59c9
SE_HA_SALIDO:
	ld (hl),0d1h		;59cb
LA_FICHA_DE_ANTES:
	ld a,l			;59cd
	sub 004h		;59ce
	ld l,a			;59d0
	djnz MUEVE_LAS_FICHAS_2		;59d1
VUELCA_LAS_CATORCE_FICHAS:		; Las catorce fichas de 0xE7D8 a la VRAM 0x3B08
	ld b,00eh		;59d3
	ld hl,0e7d8h		;59d5
	ld de,03b08h		;59d8
	jp COPIA_A_VRAM		;59db

; ----------------------------------------------------------------------
; Los disparos que suben del terreno
; ----------------------------------------------------------------------
MUEVE_LOS_DISPAROS:		; Las cuatro fichas de 0xE551 suben y se pintan en la tabla de nombres
	ld b,004h		;59de
	ld hl,0e551h		;59e0
MIRA_ESTE_HUECO_2:
	ld a,(hl)			;59e3
	cp 038h		;59e4   ; Por debajo de la fila 0x38 el hueco esta libre
	jr c,EL_SIGUIENTE_HUECO		;59e6   ; Por debajo de la fila 0x38 no hay disparo aqui
	push hl			;59e8
	ld d,(hl)			;59e9   ; Se aparta la fila
	dec l			;59ea
	ld a,(hl)			;59eb
	sub 021h		;59ec   ; 0x21 de subida por fotograma: dos filas y pico
	ld e,a			;59ee
	jr nc,PINTA_EL_DISPARO		;59ef
	dec d			;59f1
PINTA_EL_DISPARO:
	ld (hl),e			;59f2   ; El tile del disparo, en su sitio nuevo
	inc l			;59f3
	bit 7,d		;59f4
	ex af,af'			;59f6
	res 7,d		;59f7
	ld (hl),037h		;59f9   ; 0x37 es el tile del disparo
	ex de,hl			;59fb
	ld a,l			;59fc   ; Al borde de la fila se corta
	and 01fh		;59fd   ; Al llegar al borde de la fila se corta
	cp 01fh		;59ff
	jr z,REPONE_LO_QUE_HABIA		;5a01
	ld a,h			;5a03   ; Y por encima de la fila 0x38 tampoco se pinta
	cp 038h		;5a04
	jr c,REPONE_LO_QUE_HABIA		;5a06
	call VPEEK_HL		;5a08   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	sub 080h		;5a0b   ; Menos 0x80: solo se pisa lo que sea cielo
	cp 04ch		;5a0d
	jr c,REPONE_LO_QUE_HABIA		;5a0f
	ld a,h			;5a11   ; Aqui se planta el tile
	ld (de),a			;5a12
	ld a,006h		;5a13
	call VPOKE_HL		;5a15
	ex af,af'			;5a18   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El `ex af,af'` recupera si hay que borrar detras
	jr nz,RECUPERA_EL_HUECO		;5a19
REPONE_LO_QUE_HABIA:
	ld a,021h		;5a1b   ; Y por donde paso se repone el tile 0x21, o el cielo vacio
	call HL_MAS_A		;5a1d
	xor a			;5a20
	call VPOKE_HL		;5a21
RECUPERA_EL_HUECO:
	pop hl			;5a24
EL_SIGUIENTE_HUECO:
	inc l			;5a25
	inc l			;5a26
	djnz MIRA_ESTE_HUECO_2		;5a27
	ret			;5a29

; ----------------------------------------------------------------------
; El disparo de la nave, y la bomba
; ----------------------------------------------------------------------
MUEVE_EL_DISPARO:		; Lo mueve, mira contra que choca y reparte las consecuencias
	xor a			;5a2a   ; Con el primer byte a cero no hay disparo en el aire
	cp (hl)			;5a2b
	ret z			;5a2c
	inc hl			;5a2d   ; El primer byte de la ficha es el paso
	ld b,(hl)			;5a2e   ; Y los dos siguientes, donde esta
	inc hl			;5a2f
	ld e,(hl)			;5a30
	inc hl			;5a31
	ld d,(hl)			;5a32
	ex de,hl			;5a33
	dec hl			;5a34   ; Una casilla atras: de donde se borra
	call VPOKE_HL		;5a35   ; Se borra de donde estaba...
	inc hl			;5a38   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call VPEEK_HL		;5a39   ; ...y se mira el tile de donde va
	cp 006h		;5a3c   ; Por debajo del tile 6 es cielo: sigue volando
	jr nc,EL_DISPARO_TOCA_TERRENO		;5a3e
	ld a,l			;5a40   ; Los cinco bits bajos son la columna dentro de la fila
	and 01fh		;5a41
	cp 01eh		;5a43   ; Y al llegar al borde de la fila, se acabo
	jr nc,BORRA_EL_DISPARO		;5a45
	inc hl			;5a47   ; La casilla de al lado tambien
	call VPEEK_HL		;5a48   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 006h		;5a4b   ; Tambien tiene que ser cielo
	jr nc,EL_DISPARO_TOCA_TERRENO		;5a4d
	dec hl			;5a4f
	push hl			;5a50   ; Se guarda todo antes de mirar los choques
	push de			;5a51
	push bc			;5a52
	call CHOQUE_DEL_DISPARO		;5a53   ; Antes de nada, si le da a algo que vuela
	pop bc			;5a56
	pop de			;5a57
	pop hl			;5a58
	jr c,BORRA_EL_DISPARO		;5a59   ; Con carry ya ha dado a algo: nada mas que hacer
	ld a,b			;5a5b   ; Sigue volando: se pinta en el sitio nuevo
	call VPOKE_HL		;5a5c
	ex de,hl			;5a5f
	dec hl			;5a60   ; Y se avanza una casilla en el sentido que lleve
	inc (hl)			;5a61
	ret			;5a62
EL_DISPARO_TOCA_TERRENO:		; Abre el boquete, y si era un deposito repone y paga
	push de			;5a63
	push hl			;5a64
	ld d,a			;5a65
	call ABRE_BOQUETE		;5a66   ; El boquete en el terreno
	pop hl			;5a69
	jr c,DA_DE_BAJA_EL_DISPARO		;5a6a
	ld a,d			;5a6c
	push af			;5a6d
	push hl			;5a6e
	call REPONE_COMBUSTIBLE		;5a6f   ; Si lo que ha reventado era un deposito, el combustible se llena
	ld a,d			;5a72   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call PUNTOS_DE_PREMIO		;5a73   ; Y los puntos de premio, fijos o sorteados
	pop hl			;5a76
	pop af			;5a77
	call POSICION_A_PATRON		;5a78
	bit 3,a		;5a7b   ; Sin el bit 3, cuatro filas mas abajo: la explosion se centra
	jr nz,COLOCA_LA_EXPLOSION		;5a7d
	inc h			;5a7f
	inc h			;5a80
	inc h			;5a81
	inc h			;5a82
COLOCA_LA_EXPLOSION:
	call COLOCA_EXPLOSION		;5a83
DA_DE_BAJA_EL_DISPARO:
	pop de			;5a86
BORRA_EL_DISPARO:
	ld l,020h		;5a87   ; Y el disparo queda dado de baja
	ld h,d			;5a89
	ld (hl),000h		;5a8a
	ret			;5a8c

; ----------------------------------------------------------------------
; La bomba: cae, mira contra que da y se lleva el terreno por delante
; ----------------------------------------------------------------------
MUEVE_LA_BOMBA:		; La bomba de 0xE7E8, con sus choques y su explosion
	ld a,(0e51fh)		;5a8d   ; Con 0xE51F a cero no hay bomba en el aire
	or a			;5a90
	ret z			;5a91
	call CHOQUE_DE_LA_BOMBA		;5a92   ; Primero, si le ha dado a algo que vuela
	jp c,BAJA_LA_BOMBA		;5a95   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e54ah)		;5a98   ; Y si 0xE54A esta puesto, tambien contra el deposito
	or a			;5a9b
	jr z,LEE_LAS_CASILLAS_DE_LA_BOMBA		;5a9c
	call CHOQUE_CON_LA_BASE		;5a9e
	jp c,BAJA_LA_BOMBA		;5aa1   ; DISCO: 34 bytes distintos del cartucho, con bytes de mas o de menos (tras MUEVE_LA_BOMBA)
LEE_LAS_CASILLAS_DE_LA_BOMBA:
	ld hl,(0e7e8h)		;5aa4
	call POSICION_A_NOMBRE		;5aa7
	call 0004ah		;5aaa   ; BIOS RDVRM - Reads the content of VRAM
	ld de,0e520h		;5aad
	ld (de),a			;5ab0
	ld a,(00006h)		;5ab1
	ld c,a			;5ab4
	exx			;5ab5
	ld c,a			;5ab6
	exx			;5ab7
	inc de			;5ab8
	in a,(c)		;5ab9
	ld (de),a			;5abb
	inc de			;5abc
	ld bc,00020h		;5abd
	add hl,bc			;5ac0
	call VPEEK_HL		;5ac1
	ld (de),a			;5ac4
	sub 084h		;5ac5   ; Del tile 0x84 al 0x86: cuestas, y ahi se para
	cp 003h		;5ac7
	jr c,LA_CUARTA_CASILLA		;5ac9
	ld a,(de)			;5acb
	sub 080h		;5acc   ; Del 0x80 al 0x87: terreno
	cp 008h		;5ace
	jr c,LA_BOMBA_SE_ESTRELLA		;5ad0   ; DISCO: 6 bytes distintos del cartucho, con bytes de mas o de menos (tras LEE_LAS_CASILLAS_DE_LA_BOMBA)
LA_CUARTA_CASILLA:
	inc de			;5ad2
	exx			;5ad3
	in a,(c)		;5ad4
	exx			;5ad6
	ld (de),a			;5ad7
	ld b,004h		;5ad8
MIRA_LAS_CUATRO:
	ld a,(de)			;5ada
	sub 090h		;5adb   ; Del 0x90 al 0xCB: tambien
	cp 03ch		;5add
	jr c,COLOCA_EL_CHOQUE		;5adf
	dec de			;5ae1
	djnz MIRA_LAS_CUATRO		;5ae2
	jr SUBE_LA_FICHA_APAGADA		;5ae4
COLOCA_EL_CHOQUE:
	ld a,e			;5ae6
	rra			;5ae7
	jr nc,MEDIA_CASILLA_DE_LA_BOMBA		;5ae8
	inc hl			;5aea
MEDIA_CASILLA_DE_LA_BOMBA:
	rra			;5aeb
	jr c,MIRA_CONTRA_QUE_DA		;5aec
	ld b,000h		;5aee
	sbc hl,bc		;5af0
MIRA_CONTRA_QUE_DA:
	push hl			;5af2   ; Se guardan la casilla y la posicion
	push de			;5af3
	ld a,(de)			;5af4
	call POSICION_A_PATRON		;5af5   ; De la posicion sale el pixel
	ld (0e52eh),hl		;5af8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0xE52E guarda donde poner la explosion
	ld a,(de)			;5afb   ; Y el tile es el que elige los margenes
	ex de,hl			;5afc
	ld hl,0559ah		;5afd   ; Los margenes salen de la tabla de 0x559A, cuatro bytes por familia de tile: el indice es el nibble alto y siete
	rra			;5b00
	rra			;5b01
	rra			;5b02
	rra			;5b03
	and 007h		;5b04
	add a,a			;5b06   ; Por cuatro: cuatro bytes por familia
	add a,a			;5b07
	call HL_MAS_A		;5b08
	ld bc,(0e7e8h)		;5b0b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La posicion de la bomba
	call HAY_CHOQUE		;5b0f   ; Y a mirar si se pisan
	pop de			;5b12
	pop hl			;5b13
	jr nc,SUBE_LA_FICHA_APAGADA		;5b14   ; Sin choque, la bomba sigue cayendo
	push hl			;5b16   ; Se guarda todo otra vez
	push de			;5b17
	ld a,(de)			;5b18
	call REPONE_COMBUSTIBLE		;5b19   ; Y si lo que ha reventado era un deposito, se llena el combustible
	ld a,(de)			;5b1c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call PUNTOS_DE_PREMIO		;5b1d   ; Los puntos
	pop de			;5b20   ; Se recupera para el boquete
	pop hl			;5b21
	ld a,(de)			;5b22
	call ABRE_BOQUETE		;5b23   ; El boquete en el terreno
	ld hl,(0e52eh)		;5b26   ; Y la explosion va donde se apunto
	ld a,(de)			;5b29
LA_EXPLOSION_DE_LA_BOMBA:
	call COLOCA_EXPLOSION		;5b2a
BAJA_LA_BOMBA:		; Deja la bomba dada de baja y apaga su ficha
	xor a			;5b2d
	ld (0e51fh),a		;5b2e
	ld hl,0e7e8h		;5b31
	ld (hl),0d1h		;5b34   ; 0xD1 la apaga
SUBE_LA_FICHA_APAGADA:
	ld hl,0e7e8h		;5b36
	inc (hl)			;5b39
	ld de,03b18h		;5b3a
	ld b,002h		;5b3d
	jp COPIA_A_VRAM		;5b3f
LA_BOMBA_SE_ESTRELLA:		; Cuando cae sin darle a nada
	ld hl,(0e7e8h)		;5b42
	ld bc,00405h		;5b45
	sbc hl,bc		;5b48
	ld a,001h		;5b4a
	ld (0e55fh),a		;5b4c   ; 0xE55F a uno: la explosion sonara distinta
	jr LA_EXPLOSION_DE_LA_BOMBA		;5b4f

; ----------------------------------------------------------------------
; Poner una explosion donde sea
; ----------------------------------------------------------------------
COLOCA_EXPLOSION:		; Sube ocho pixeles si hace falta y busca hueco de explosion
	cp 0aeh		;5b51   ; Pasada la fila 0xAE, la explosion se sube ocho pixeles para que se vea
	jr c,PONE_EXPLOSION		;5b53
	ld a,h			;5b55
	sub 008h		;5b56
	ld h,a			;5b58
PONE_EXPLOSION:		; Ocupa uno de los cuatro huecos de explosion y la hace sonar
	ex de,hl			;5b59
	ld hl,0e52fh		;5b5a
	ld b,004h		;5b5d   ; Cuatro huecos; el primero que este a cero
	xor a			;5b5f
BUSCA_HUECO_DE_EXPLOSION:
	inc hl			;5b60
	cp (hl)			;5b61
	jr z,OCUPA_EL_HUECO_2		;5b62
	djnz BUSCA_HUECO_DE_EXPLOSION		;5b64
	ld l,040h		;5b66   ; Si estan los cuatro ocupados, se pisa el primero
OCUPA_EL_HUECO_2:
	ld (hl),009h		;5b68   ; 9 es lo que dura la explosion
	ld a,l			;5b6a
	and 003h		;5b6b
	add a,a			;5b6d
	add a,a			;5b6e
	ld hl,0e7f0h		;5b6f   ; La posicion va a 0xE7F0, de cuatro en cuatro
	call HL_MAS_A		;5b72
	ld (hl),e			;5b75
	inc hl			;5b76
	ld (hl),d			;5b77
	ld hl,0e55fh		;5b78   ; 0xE55F distingue las dos explosiones: la normal y la de la bomba
	xor a			;5b7b
	cp (hl)			;5b7c
	ld (hl),a			;5b7d
	ld a,042h		;5b7e   ; 0x42 es el sonido del reventon
	call z,0c82ch		;5b80   ; DISCO: al gancho (pide_1) en vez de `call z,SUENA_ESTO`
	scf			;5b83
	ret			;5b84
VUELCA_LAS_EXPLOSIONES:		; Las fichas de 0xE7F0 a la VRAM 0x3B20, y las que se apagan
	ld hl,0e7f0h		;5b85   ; Las catorce fichas de explosion a la VRAM 0x3B20
	ld de,03b20h		;5b88
	ld b,00eh		;5b8b
	call COPIA_A_VRAM		;5b8d
	ld de,0e7f0h		;5b90
	ld hl,0e530h		;5b93   ; Cada una con su cuenta atras en 0xE530
	ld b,004h		;5b96
MIRA_ESTA_EXPLOSION:
	ld a,(hl)			;5b98   ; Cada explosion lleva su cuenta atras en 0xE530
	or a			;5b99
	jr z,LA_SIGUIENTE_EXPLOSION		;5b9a
	dec (hl)			;5b9c
	jr nz,LA_SIGUIENTE_EXPLOSION		;5b9d
	ld a,0d1h		;5b9f   ; Al llegar a cero, la ficha se apaga con el 0xD1
	ld (de),a			;5ba1
LA_SIGUIENTE_EXPLOSION:
	ld a,004h		;5ba2   ; Cuatro bytes por ficha
	add a,e			;5ba4
	ld e,a			;5ba5
	inc hl			;5ba6   ; Y la cuenta de al lado
	djnz MIRA_ESTA_EXPLOSION		;5ba7
	ret			;5ba9

; ----------------------------------------------------------------------
; La nave revienta
; ----------------------------------------------------------------------
LA_NAVE_REVIENTA:		; Enciende la explosion de la nave y la hace sonar
	ld a,001h		;5baa
	ld (0e50eh),a		;5bac   ; 0xE50E puesto es lo que desvia el paso de partida a 0x5BB9
	ld a,060h		;5baf   ; 0x60 fotogramas dura el reventon
	ld (0e004h),a		;5bb1
	ld a,0cdh		;5bb4   ; 0xCD es el sonido de la nave estrellandose
	jp 0c82ch		;5bb6   ; DISCO: al gancho (pide_1) en vez de `jp SUENA_ESTO`
PASO_DEL_REVENTON:		; Un fotograma de la nave reventada
	ld hl,0e004h		;5bb9
	dec (hl)			;5bbc
	jr z,$+67		;5bbd
	bit 2,(hl)		;5bbf   ; El bit 2 de la cuenta: los dibujos se turnan cada cuatro fotogramas
	ld hl,00a38h		;5bc1   ; Dos parejas de dibujos, 0x38/0x0A y 0x30/0x0A
	jr z,GUARDA_LOS_DIBUJOS		;5bc4
	ex af,af'			;5bc6
	ld l,030h		;5bc7
GUARDA_LOS_DIBUJOS:
	ld (0e7d2h),hl		;5bc9
	ld a,004h		;5bcc
	add a,l			;5bce
	ld l,a			;5bcf
	ld (0e7d6h),hl		;5bd0
	ld hl,0e7d0h		;5bd3
	ld de,03b00h		;5bd6
	ld b,008h		;5bd9
	call COPIA_A_VRAM		;5bdb
	ld a,(0e54bh)		;5bde
	dec a			;5be1   ; Solo si 0xE54B vale 1 hay que retocar las otras dos fichas
	ret nz			;5be2
	ld de,03b32h		;5be3
	ld hl,05bfch		;5be6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y los dos dibujos de 0x5BFC, cambiados de sitio segun el fotograma
	ex af,af'			;5be9
	jr nz,LOS_OTROS_DOS_DIBUJOS		;5bea
	inc hl			;5bec
	inc hl			;5bed
LOS_OTROS_DOS_DIBUJOS:
	ld b,002h		;5bee   ; Dos bytes por dibujo
	call COPIA_A_VRAM		;5bf0
	ld b,002h		;5bf3   ; Y los otros dos, dos casillas mas alla
	dec hl			;5bf5
	dec hl			;5bf6
	inc de			;5bf7
	inc de			;5bf8
	jp COPIA_A_VRAM		;5bf9

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_nave_rota: Los dos pares de dibujos con los que 0x5BE6
;   pinta la nave estrellada: el 6 y el 7, que se turnan segun el fotograma.
;   0x5bfc..0x5c00  (4 bytes)
DATA_dibujos_de_la_nave_rota:
	defb 000h,006h,000h,007h	; 5bfc

; ======================================================================
; CODIGO 0x5c00..0x5e24  (548 bytes)
; ======================================================================


SE_ACABA_EL_REVENTON:		; Apaga las fichas y avisa de que el jugador ha muerto
	call APAGA_LAS_FICHAS		;5c00   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	xor a			;5c03
	ld (0e06fh),a		;5c04   ; 0xE06F a cero: ESTADO_11 deja de jugar y pasa al siguiente
	ld hl,0e55eh		;5c07   ; Si la nave habia llegado ya al final, 0xE55E lo dice y no se pierde vida
	cp (hl)			;5c0a
	ret z			;5c0b
	ld (0e058h),a		;5c0c
	ld (hl),a			;5c0f
	inc a			;5c10
	ld (0e056h),a		;5c11
	ret			;5c14

; ----------------------------------------------------------------------
; Llegar a la base: el final de la fase
; ----------------------------------------------------------------------
LLEGA_A_LA_BASE:		; Limpia lo que quede volando, felicita y paga
	ld a,001h		;5c15
	ld (0e056h),a		;5c17
	ld b,004h		;5c1a
	ld hl,0e551h		;5c1c   ; Los cuatro disparos que hubiera en el aire se borran uno a uno
BORRA_ESTE_DISPARO:
	ld a,(hl)			;5c1f   ; Por debajo de la fila 0x38 el hueco esta libre y no hay que borrarlo
	cp 038h		;5c20
	jr c,EL_SIGUIENTE_A_BORRAR		;5c22
	ld d,a			;5c24
	dec hl			;5c25
	ld e,(hl)			;5c26
	ex de,hl			;5c27
	xor a			;5c28   ; Se borra de la pantalla poniendo el tile 0
	call VPOKE_HL		;5c29
	ex de,hl			;5c2c
	inc hl			;5c2d   ; Tres bytes por hueco
	ld (hl),a			;5c2e
EL_SIGUIENTE_A_BORRAR:
	inc hl			;5c2f
	inc hl			;5c30
	djnz BORRA_ESTE_DISPARO		;5c31
	ld a,(0e012h)		;5c33   ; 0xE012 distingue si hay que pintar o borrar el cartel
	and a			;5c36
	ld hl,041f8h		;5c37   ; INVASION SUCCEEDED
	jp nz,PINTA_DIBUJO		;5c3a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e7c8h		;5c3d
	ld a,0d1h		;5c40   ; Las dos fichas del deposito se apagan
	ld (hl),a			;5c42
	ld (0e7cch),a		;5c43
	ld hl,0e7d8h		;5c46
	ld b,00ah		;5c49
	call APAGA_FICHAS_DESDE_HL		;5c4b
	call PINTA_LA_BASE		;5c4e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,041f8h		;5c51   ; Y aqui el mismo cartel se BORRA, entrando por 0x403A en vez de 0x403E
	call BORRA_DIBUJO		;5c54
VUELVE_A_MONTAR_EL_DECORADO:
	call SUBMODO_0_VUELCA		;5c57
	ld a,(0e053h)		;5c5a
	and 003h		;5c5d
	jr nz,VUELVE_A_MONTAR_EL_DECORADO		;5c5f
	ld de,01500h		;5c61   ; 1500 puntos por haber llegado
	call SUMA_PUNTOS		;5c64
	jp REINICIA_EL_TERRENO		;5c67   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
SUENA_ESTO:		; Manda sonar el sonido A, guardando todos los registros
	di			;5c6a   ; Sin interrupciones: la interrupcion tambien toca el sonido
	push hl			;5c6b
	push de			;5c6c
	push bc			;5c6d
	push af			;5c6e
	ld d,000h		;5c6f   ; D a cero: se respeta lo que ya este sonando
	call SONIDO_ARRANCA		;5c71
	pop af			;5c74
	pop bc			;5c75
	pop de			;5c76
	pop hl			;5c77
	ei			;5c78
	ret			;5c79
SONIDO_ARRANCA:		; Reparte el sonido A entre los canales que le tocan
	ld c,a			;5c7a
	ld b,002h		;5c7b
	ld hl,0e012h		;5c7d
	cp 089h		;5c80   ; Aqui se reparten los canales: por debajo del 0x89 el sonido se lleva UNO, del 0x89 al 0x8C DOS y del 0x8D en adelante TRES, y las pistas salen de palabras seguidas de la tabla
	jr c,LOS_SONIDOS_CORTOS		;5c82
	cp 08dh		;5c84
	jr c,SIN_MIRAR_PRIORIDAD		;5c86
	inc b			;5c88   ; El `inc b` es el que sube de dos canales a tres
	jr SIN_MIRAR_PRIORIDAD		;5c89
LOS_SONIDOS_CORTOS:
	and 03fh		;5c8b   ; Los seis bits bajos son el numero de sonido de verdad
	dec b			;5c8d
	cp 006h		;5c8e   ; Por debajo del 6, los sonidos cortos: prioridad en 0xE01C o 0xE026
	jr nc,SONIDO_PISTAS		;5c90
	cp 003h		;5c92
	ld hl,0e01ch		;5c94
	jr nc,SIN_MIRAR_PRIORIDAD		;5c97
	ld hl,0e026h		;5c99
SIN_MIRAR_PRIORIDAD:
	dec d			;5c9c   ; Con D a 1 -desde el bucle- no se mira la prioridad
	jr z,SONIDO_PISTAS		;5c9d
	ld a,c			;5c9f
	cp (hl)			;5ca0   ; Si lo que suena vale mas que esto, no se pisa
	ret c			;5ca1
	cp 0cdh		;5ca2
	jr c,SONIDO_PISTAS		;5ca4
	and 07fh		;5ca6
	ld c,a			;5ca8
SONIDO_PISTAS:		; Busca la pista en la tabla de 0x5E2E y arranca los canales
	and 03fh		;5ca9   ; El numero y 0x3F, por dos: una palabra por canal, seguidas
	add a,a			;5cab
	ld de,05e2eh		;5cac
	call DE_MAS_A		;5caf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec hl			;5cb2
	dec hl			;5cb3
ARRANCA_UN_CANAL:
	ld (hl),001h		;5cb4   ; Un fotograma de nota y duracion 1: al primer paso ya se lee el evento
	inc hl			;5cb6
	ld (hl),001h		;5cb7
	inc hl			;5cb9
	ld (hl),c			;5cba   ; El numero de sonido, que es lo que mira la prioridad
	inc hl			;5cbb
	ld a,(de)			;5cbc
	ld (hl),a			;5cbd
	inc hl			;5cbe
	inc de			;5cbf
	ld a,(de)			;5cc0
	ld (hl),a			;5cc1
	ld a,005h		;5cc2   ; Cinco mas: el byte de la envolvente del canal siguiente
	add a,l			;5cc4
	ld l,a			;5cc5
	ld (hl),000h		;5cc6
	inc hl			;5cc8
	inc de			;5cc9
	djnz ARRANCA_UN_CANAL		;5cca
	ret			;5ccc
SONIDO_ENCADENADO:		; Al acabarse un sonido, arranca el que lleve apuntado en +9
	inc hl			;5ccd   ; +9 es el sonido que va encadenado detras de este
	ld a,(ix+009h)		;5cce
	inc a			;5cd1
	cp (hl)			;5cd2
	jp z,CANAL_APAGA		;5cd3
	jp m,ARRANCA_EL_ENCADENADO		;5cd6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec a			;5cd9
ARRANCA_EL_ENCADENADO:
	ex af,af'			;5cda
	ld a,(ix+002h)		;5cdb   ; Se arranca con D a 1: sin mirar prioridades
	push bc			;5cde
	ld d,001h		;5cdf   ; D a 1: este no mira prioridades
	call SONIDO_ARRANCA		;5ce1
	pop bc			;5ce4
	ex af,af'			;5ce5
	ld (ix+009h),a		;5ce6
	ret			;5ce9
PSG_MEZCLA:		; Abre o cierra el tono del canal C en el registro 7 del PSG
	ld a,007h		;5cea   ; El registro 7 es el de la mezcla: que canales suenan y cuales no
	call 00096h		;5cec   ; BIOS RDPSG - Reads value from PSG-register | DISCO: 3 bytes distintos del cartucho, con bytes de mas o de menos (tras PSG_MEZCLA)
	ld e,a			;5cef
	ld a,c			;5cf0
	cp 001h		;5cf1
	jr z,COLOCA_EL_BIT_DEL_CANAL		;5cf3
	dec a			;5cf5
COLOCA_EL_BIT_DEL_CANAL:
	rlca			;5cf6   ; Tres `rlca` colocan el bit del canal en su sitio
	rlca			;5cf7
	rlca			;5cf8
	dec d			;5cf9   ; Con D a cero se abre el canal, y si no se cierra
	jr z,ABRE_EL_CANAL		;5cfa
	cpl			;5cfc
	and e			;5cfd
	jr L_5D01		;5cfe
ABRE_EL_CANAL:
	or e			;5d00
L_5D01:
	ld e,a			;5d01   ; DISCO: 6 bytes distintos del cartucho, con bytes de mas o de menos (tras MANDA_LA_MEZCLA)
	ld a,007h		;5d02
	jp 00093h		;5d04   ; BIOS WRTPSG - Writes data to PSG-register
SUENA:		; Un fotograma de los tres canales
	ld c,001h		;5d07   ; IX recorre los canales desde 0xE010, diez bytes cada uno
	ld ix,0e010h		;5d09
	exx			;5d0d
	ld b,003h		;5d0e
	ld de,0000ah		;5d10
EL_CANAL_SIGUIENTE:
	exx			;5d13
	ld a,(ix+002h)		;5d14
	or a			;5d17
	call nz,SUENA_CANAL		;5d18
	inc c			;5d1b   ; Dos `inc c` porque cada canal ocupa dos registros del PSG
	inc c			;5d1c
	exx			;5d1d
	add ix,de		;5d1e
	djnz EL_CANAL_SIGUIENTE		;5d20
	ret			;5d22
SUENA_CANAL:		; Un paso del canal que apunta IX
	bit 6,a		;5d23   ; El bit 6 del sonido decide si el canal lleva tono o solo ruido
	ld d,001h		;5d25
	call z,PSG_MEZCLA		;5d27
	ld a,(ix+002h)		;5d2a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	or a			;5d2d
	jp m,SUENA_MUSICA		;5d2e   ; Con el bit 7 puesto es musica, y va por otro sitio
	dec (ix+000h)		;5d31   ; Se descuenta la nota; hasta que no llega a cero no se lee nada
	ret nz			;5d34
SIGUIENTE_EVENTO:		; Lee el evento siguiente de la pista
	ld l,(ix+003h)		;5d35
	ld h,(ix+004h)		;5d38
	ld a,(hl)			;5d3b
	cp 0feh		;5d3c   ; 0xFE: la pista vuelve a empezar
	jr z,SONIDO_ENCADENADO		;5d3e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr nc,CANAL_APAGA		;5d40   ; 0xFF: se apaga el canal
	bit 7,(ix+002h)		;5d42
	jp nz,MUSICA_EVENTO		;5d46
	and 0f0h		;5d49   ; 0x2n: cambia la duracion de las notas del efecto
	cp 020h		;5d4b
	jr nz,EVENTO_DE_RUIDO		;5d4d
	ld a,(hl)			;5d4f
	and 00fh		;5d50
	ld (ix+001h),a		;5d52
	inc hl			;5d55
EVENTO_DE_RUIDO:
	ld a,(hl)			;5d56   ; 0x1n en la pista: el registro 6 del PSG, el periodo del ruido
	and 0f0h		;5d57
	cp 010h		;5d59   ; 0x1n: el registro 6 del PSG, el periodo del ruido
	jr nz,EL_VOLUMEN_DEL_EFECTO		;5d5b   ; DISCO: 12 bytes distintos del cartucho, con bytes de mas o de menos (tras EVENTO_DE_RUIDO)
	ld a,006h		;5d5d   ; Los cinco bits bajos son ese periodo
	ld e,(hl)			;5d5f
	call 00093h		;5d60   ; BIOS WRTPSG - Writes data to PSG-register
	ld d,000h		;5d63   ; Y con D a cero se abre el canal en la mezcla
	call PSG_MEZCLA		;5d65
	inc hl			;5d68
	ld a,(hl)			;5d69
EL_VOLUMEN_DEL_EFECTO:
	and 0f0h		;5d6a
EFECTO_EVENTO:		; Nibble alto el volumen, nibble bajo y el byte siguiente el periodo
	ld b,a			;5d6c   ; El nibble alto del byte es el volumen del efecto
	xor (hl)			;5d6d
	ld d,a			;5d6e
	inc hl			;5d6f   ; Y el byte siguiente completa el periodo por abajo
	ld e,(hl)			;5d70
	inc hl			;5d71
	ld (ix+003h),l		;5d72   ; La pista se deja apuntando a lo que venga detras
	ld (ix+004h),h		;5d75
	ex de,hl			;5d78
	call PSG_PERIODO		;5d79   ; El periodo entero a los dos registros del canal
	ld a,b			;5d7c
	rrca			;5d7d
	rrca			;5d7e
	rrca			;5d7f
	rrca			;5d80
NOTA_ARRANCA:		; Deja la nota sonando con su duracion y su envolvente
	ld h,a			;5d81
	ld a,(ix+001h)		;5d82   ; +1 es la duracion fijada, +0 la cuenta atras
	ld (ix+000h),a		;5d85
	add a,003h		;5d88   ; +8 arranca tres por encima: la envolvente los gasta al principio
	ld (ix+008h),a		;5d8a
	jr PSG_VOLUMEN		;5d8d
CANAL_APAGA:		; Cierra el canal en el PSG y lo deja libre
	ld d,001h		;5d8f   ; Se cierra el canal en la mezcla del PSG
	call PSG_MEZCLA		;5d91
	xor a			;5d94
	ld (ix+002h),a		;5d95   ; Y el numero de sonido a cero: el canal queda libre
	ld h,a			;5d98
	jr PSG_VOLUMEN		;5d99
SUENA_MUSICA:		; Como SUENA_CANAL, pero para las pistas de musica
	dec (ix+000h)		;5d9b
	jp z,SIGUIENTE_EVENTO		;5d9e
MUSICA_PASO:		; Descuenta la nota y baja el volumen segun la envolvente
	dec (ix+008h)		;5da1   ; +8 es la envolvente: mientras no coincida con lo que queda de nota, se baja
	ld a,(ix+008h)		;5da4
	cp (ix+000h)		;5da7
	jr nz,BAJA_DOS_VECES		;5daa
	cp 003h		;5dac   ; Los tres ultimos fotogramas de la nota tambien bajan
	jr c,BAJA_EL_VOLUMEN		;5dae
	ret			;5db0
BAJA_DOS_VECES:
	dec (ix+008h)		;5db1
BAJA_EL_VOLUMEN:
	ld a,(ix+007h)		;5db4   ; +7 es el volumen de ahora; a cero, se deja de bajar
	dec a			;5db7
	ret m			;5db8
	ld (ix+007h),a		;5db9
	ld h,a			;5dbc
PSG_VOLUMEN:		; Manda el volumen H al registro 8, 9 o 10 del PSG
	ld a,c			;5dbd
	rrca			;5dbe   ; C vale 1, 3 o 5: un `rrca` y mas 0x88 da 8, 9 o 10
	add a,088h		;5dbf
	ld e,h			;5dc1   ; DISCO: 4 bytes distintos del cartucho, con bytes de mas o de menos (tras PSG_VOLUMEN)
	jp 00093h		;5dc2   ; BIOS WRTPSG - Writes data to PSG-register
MUSICA_EVENTO:		; Los eventos de una pista de musica
	cp 0fdh		;5dc5   ; 0xFD: cambia la octava y el volumen de arranque
	jr nz,MUSICA_NOTA		;5dc7
	inc hl			;5dc9
	ld a,(hl)			;5dca
	and 007h		;5dcb   ; Los tres bits bajos, la octava, a +5
	ld (ix+005h),a		;5dcd
	xor (hl)			;5dd0   ; El resto, bajado tres bits, es el volumen de arranque, a +6
	rrca			;5dd1
	rrca			;5dd2
	rrca			;5dd3
	ld (ix+006h),a		;5dd4
	inc hl			;5dd7
	ld a,(hl)			;5dd8
MUSICA_NOTA:		; Nibble bajo la nota, nibble alto el indice de duracion
	and 00fh		;5dd9   ; Los cuatro bits bajos son la nota
	ld b,a			;5ddb
	xor (hl)			;5ddc
	inc hl			;5ddd
	ld (ix+003h),l		;5dde   ; La pista queda apuntando al evento siguiente
	ld (ix+004h),h		;5de1
	rrca			;5de4
	rrca			;5de5
	rrca			;5de6
	rrca			;5de7
	ld hl,05e54h		;5de8   ; El nibble alto indexa la tabla de duraciones de 0x5E54
	call HL_MAS_A		;5deb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;5dee
	ld (ix+001h),a		;5def
	ld a,b			;5df2
	sub 00ch		;5df3   ; La nota 12 es silencio: se deja el volumen a cero y no se repone
	ld (ix+007h),a		;5df5
	jr z,MUSICA_PERIODO		;5df8
	ld a,(ix+006h)		;5dfa   ; Y con nota de verdad, el volumen vuelve al de arranque
	ld (ix+007h),a		;5dfd
MUSICA_PERIODO:		; Busca el periodo de la nota y lo baja las octavas que haga falta
	call NOTA_ARRANCA		;5e00
	ld a,b			;5e03   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,05e24h		;5e04   ; Los doce periodos de la octava mas alta, un byte cada uno
	call HL_MAS_A		;5e07
	ld l,(hl)			;5e0a
	ld h,000h		;5e0b
	ld a,(ix+005h)		;5e0d   ; Sin octavas que bajar, el periodo va tal cual
	or a			;5e10
	jr z,PSG_PERIODO		;5e11
	ld b,a			;5e13
BAJA_UNA_OCTAVA:
	add hl,hl			;5e14   ; Doblar el periodo es bajar una octava
	djnz BAJA_UNA_OCTAVA		;5e15
PSG_PERIODO:		; El periodo HL a los dos registros del canal C
	ld a,c			;5e17   ; El registro impar lleva el byte alto...
	ld e,h			;5e18   ; DISCO: 10 bytes distintos del cartucho, con bytes de mas o de menos (tras PSG_PERIODO)
	call 00093h		;5e19   ; BIOS WRTPSG - Writes data to PSG-register
	dec c			;5e1c
	ld a,c			;5e1d
	ld e,l			;5e1e
	call 00093h		;5e1f   ; BIOS WRTPSG - Writes data to PSG-register
	inc c			;5e22
	ret			;5e23

; ----------------------------------------------------------------------
; DATOS periodos_de_notas: Los doce periodos de la octava mas alta, un BYTE
;   cada uno (0x5E33 del cartucho los lee con `ld l,(hl)`), y las octavas de
;   abajo salen doblando.
;   0x5e24..0x5e30  (12 bytes)
DATA_periodos_de_notas:
	defb 06ah,064h,05fh,059h,054h,050h,04bh,047h,043h,03fh,03ch,038h	; 5e24  jd_YTPKGC?<8

; ----------------------------------------------------------------------
; DATOS punteros_de_pista: los punteros de pista del cartucho (0x5E61), 18,
;   con los punteros recolocados
;   0x5e30..0x5e54  (36 bytes)
DATA_punteros_de_pista:
	defb 05bh,05fh,06fh,05fh,0eah,05eh,01eh,05fh,064h,05fh,0f8h,05eh,044h,05fh,0e2h,05eh	; 5e30  [_o_.^._d_.^D_.^
	defb 09ah,05eh,0bfh,05eh,058h,05eh,078h,05eh,06fh,05fh,077h,05eh,08eh,05fh,077h,05eh	; 5e40  .^.^X^x^o_w^._w^
	defb 077h,05eh,077h,05eh	; 5e50

; ----------------------------------------------------------------------
; DATOS duraciones_y_pistas: las duraciones y las pistas de los sonidos del
;   cartucho (0x5E85), corridas 0x31 bytes hacia atras, los mismos bytes;
;   donde el cartucho rellena con 0xFF (desde 0x5FF4) el disco pone ceros,
;   hasta 0x6000
;   0x5e54..0x6000  (428 bytes)
DATA_duraciones_y_pistas:
	defb 008h,010h,018h,04fh,0fdh,062h,01ah,0fdh,061h,012h,025h,005h,007h,009h,00ah,0fdh	; 5e54  ...O.b..a.%.....
	defb 060h,000h,012h,0fdh,061h,01ah,0fdh,060h,023h,003h,012h,005h,003h,012h,010h,0fdh	; 5e64  `...a..`#.......
	defb 061h,01ah,03ch,0ffh,0fdh,063h,01ah,0fdh,062h,012h,025h,005h,007h,009h,00ah,0fdh	; 5e74  a.<..c..b.%.....
	defb 061h,000h,012h,0fdh,062h,01ah,023h,003h,0fdh,063h,00ah,0fdh,062h,000h,002h,003h	; 5e84  a...b.#..c..b...
	defb 015h,0fdh,063h,015h,01ah,0ffh,0fdh,062h,002h,003h,002h,005h,002h,003h,002h,005h	; 5e94  ..c....b........
	defb 002h,003h,002h,005h,002h,003h,002h,005h,0fdh,061h,002h,003h,002h,005h,002h,003h	; 5ea4  .........a......
	defb 002h,005h,002h,003h,002h,005h,002h,003h,002h,005h,0ffh,0fdh,063h,002h,003h,002h	; 5eb4  ............c...
	defb 005h,002h,003h,002h,005h,002h,003h,002h,005h,002h,003h,002h,005h,002h,003h,002h	; 5ec4  ................
	defb 005h,002h,003h,002h,005h,002h,003h,002h,005h,002h,003h,002h,005h,0ffh,021h,011h	; 5ed4  ..............!.
	defb 0b0h,06ch,061h,060h,0feh,0ffh,021h,0d1h,067h,0d0h,0beh,0d2h,03bh,0d0h,078h,022h	; 5ee4  .la`..!.g.....x"
	defb 000h,000h,0feh,004h,024h,0d1h,040h,0c1h,049h,0b1h,068h,0a1h,094h,091h,099h,081h	; 5ef4  ....$.@.I.h.....
	defb 0ach,071h,0c5h,061h,0e0h,023h,000h,000h,0c1h,068h,0c1h,094h,0b1h,099h,0a1h,0ach	; 5f04  .q.a.#...h......
	defb 091h,0c5h,081h,0e0h,071h,0fdh,061h,01bh,0feh,0ffh,021h,0c0h,0b3h,0c0h,0a9h,0c0h	; 5f14  ....q.a...!.....
	defb 0a0h,0c0h,097h,0c0h,086h,0c0h,07fh,0c0h,078h,0c0h,071h,0c0h,06ah,0c0h,064h,0a0h	; 5f24  ........x.q.j.d.
	defb 05fh,090h,059h,080h,054h,070h,050h,060h,04bh,050h,047h,040h,043h,030h,03fh,0ffh	; 5f34  _.Y.TpP`KPG@C0?.
	defb 025h,0b3h,057h,0b3h,027h,0b2h,0fah,0b2h,0cfh,0b2h,0a7h,0b2h,080h,0b2h,05dh,0b2h	; 5f44  %.W.'.........].
	defb 03bh,0b1h,0fdh,0b1h,0e0h,0feh,0ffh,021h,011h,0e0h,040h,023h,090h,040h,0feh,002h	; 5f54  .......!..@#.@..
	defb 024h,0d1h,01dh,0d0h,0d5h,0d0h,0a9h,0d0h,08eh,0feh,002h,022h,01bh,0e0h,034h,0e0h	; 5f64  $.........."..4.
	defb 074h,0d0h,0b4h,0d3h,0c0h,0c3h,0a0h,0c3h,0d0h,0b3h,0c0h,0a3h,0e0h,093h,0b0h,083h	; 5f74  t...............
	defb 0d0h,073h,0a0h,063h,0b0h,063h,0d0h,063h,0f0h,0ffh,022h,01fh,0f3h,0a0h,0f3h,0c0h	; 5f84  .s.c.c.c..".....
	defb 0f3h,0f0h,0e3h,0d0h,0e3h,0f0h,0e3h,0b0h,0e3h,0d0h,0d3h,0a0h,0d3h,0c0h,0d3h,0a0h	; 5f94  ................
	defb 0c3h,0b0h,0c3h,0e0h,0b3h,0a0h,0b3h,0c0h,0a3h,0a0h,0a3h,0d0h,093h,0a0h,02ah,093h	; 5fa4  ..............*.
	defb 0c0h,063h,090h,083h,0a0h,053h,0b0h,073h,0c0h,043h,0d0h,063h,0e0h,053h,0f0h,0ffh	; 5fb4  .c...S.s.C.c.S..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fc4  ................	DISCO: datos distintos del cartucho (VPEEK) (desde 0x5FD0, 48 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fd4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fe4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5ff4  ............
