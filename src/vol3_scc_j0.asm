; ==========================================================================
; Konami Game Collection - vol3 - scc_j0 (se ejecuta en 0x4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x419c  (412 bytes)
; ======================================================================


entrada_arranque:		; 0x4000: el arranque del sonido (lo llama inicia_scc del gancho por CALSLT)
	jp arranca		;4000
entrada_pide:		; 0x4003: pedir un sonido (pide_1 del gancho)
	jp pide		;4003
entrada_cuadro:		; 0x4006: un cuadro del motor (motor del gancho)
	jp cuadro		;4006
entrada_pide_2:		; 0x4009: la segunda orden (pide_2 del gancho): la misma que 0x4003
	jp pide		;4009
arranca:		; pide el 0xF7 (todo callado), los registros que se marcan para el SCC a 0xFF, los 16 canales de onda a 1, el SCC escrito y el mezclador del PSG a 0xBF
	ld a,0f7h		;400c   ; 0xF7: el numero 0x37, callar
	call pide		;400e   ; pedido como cualquier otro
	ld a,0ffh		;4011   ; 0xFF
	ld hl,0d2a1h		;4013   ; en 0xD2A1...
	ld (hl),a			;4016
	inc hl			;4017
	ld (hl),a			;4018   ; ...y 0xD2A2
	inc hl			;4019
	ld de,0d2a4h		;401a   ; 0xD2A4-0xD2B2...
	ld (hl),001h		;401d   ; ...a 1
	ld bc,0000fh		;401f   ; ...los 16 bytes...
	ldir		;4022   ; ...a 1
	call escribe_marcados		;4024   ; el SCC
	ld a,0bfh		;4027   ; el mezclador del PSG: 0xBF (los tonos y el ruido fuera)
	ld (0d299h),a		;4029   ; guardado en 0xD299
	ld e,a			;402c   ; E = el valor
	ld a,007h		;402d   ; registro 7
	jp 00093h		;402f   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG y vuelve
pide:		; pide el sonido A: guarda los registros, deja los bancos 1-3 del cartucho en su sitio, va a pide_a y los deja otra vez
	di			;4032   ; sin interrupciones
	push hl			;4033   ; guarda HL, DE, BC, IX y AF
	push de			;4034
	push bc			;4035
	push ix		;4036
	push af			;4038
	ld a,001h		;4039   ; los bancos 1, 2 y 3...
	ld (07000h),a		;403b   ; ...en 0x7000 (0x6000-0x7FFF)
	inc a			;403e   ; el 2...
	ld (09000h),a		;403f   ; ...en 0x9000 (0x8000-0x9FFF)
	inc a			;4042   ; el 3...
	ld (0b000h),a		;4043   ; ...en 0xB000 (0xA000-0xBFFF)
	pop af			;4046   ; el numero
	push af			;4047   ; otra vez guardado
	call pide_a		;4048   ; el trabajo
	di			;404b   ; sin interrupciones
	ld a,001h		;404c   ; los bancos 1, 2 y 3 otra vez en su sitio (pide_a deja los registros del SCC+ a la vista)
	ld (07000h),a		;404e
	inc a			;4051
	ld (09000h),a		;4052
	inc a			;4055
	ld (0b000h),a		;4056
	pop af			;4059   ; saca AF, IX, BC, DE y HL
	pop ix		;405a
	pop bc			;405c
	pop de			;405d
	pop hl			;405e
	ret			;405f
pide_a:		; los 6 bits bajos de A (el numero de sonido de TwinBee; los dos altos son su prioridad): 0, 0x15 y de 0x38 arriba no suenan; el 0x0D suena siempre; el resto solo jugando (bit 6 de 0xE002, como pide_un_sonido_si_se_juega del cartucho), con los casos de abajo
	and 03fh		;4060   ; el numero, sin la prioridad
	ret z			;4062   ; 0: nada
	ld c,a			;4063   ; C = el numero
	cp 038h		;4064   ; 0x38 en adelante...
	ret nc			;4066   ; ...nada
	cp 015h		;4067   ; 0x15...
	ret z			;4069   ; ...nada
	cp 00dh		;406a   ; el 0x0D...
	jr z,arranca_sonido		;406c   ; ...suena siempre
	ld hl,0e002h		;406e   ; 0xE002, los bits de modo del juego
	bit 6,(hl)		;4071   ; bit 6: jugando (no en la demostracion)
	ret z			;4073   ; en la demostracion, nada
	cp 037h		;4074   ; el 0x37 (callar)...
	jr nz,pide_casos		;4076   ; no
	xor a			;4078   ; ...0xE05D y 0xE05E a cero...
	ld (0e05dh),a		;4079
	ld (0e05eh),a		;407c
	ld a,c			;407f   ; ...y suena
	jr arranca_sonido		;4080
pide_casos:		; 0x2F para, 0x30 y 0x32 encienden el bit 0 de 0xD281, 0x33 vuelve de la pausa, 0x35 la pausa; 0x25 con 0x1A o 0x1E sonando en el canal 0xD1C1, guardado en 0xE05D; 0x14 a pide_14; 0x0F no se repite
	cp 02fh		;4082   ; 0x2F
	jp z,para_0		;4084   ; a para_0
	cp 030h		;4087   ; 0x30
	jp z,pon_0		;4089   ; a pon_0 (si no estaba)
	cp 032h		;408c   ; 0x32
	jp z,pon_0_b		;408e   ; a pon_0_b
	cp 033h		;4091   ; 0x33: vuelve de la pausa
	jp z,quita_pausa		;4093   ; a quita_pausa
	cp 035h		;4096   ; 0x35: la pausa...
	call z,pausa		;4098   ; ...guarda el canal 0xD0C1 y calla (y sigue: suena el 0x15, que no hace nada)
	cp 025h		;409b   ; 0x25
	jr nz,pide_mira		;409d   ; no
	ld a,(0d1c1h)		;409f   ; lo que suena en el canal 0xD1C1
	cp 01ah		;40a2   ; 0x1A
	jr z,guarda_fondo		;40a4
	cp 01eh		;40a6   ; o 0x1E
	jr nz,arranca_sonido		;40a8   ; otro: suena el 0x25
guarda_fondo:		; 0xE05D = el sonido del canal 0xD1C1 (0x1A o 0x1E) y el bit 6 de 0xD281: para volver a el (vuelve_fondo)
	ld (0e05dh),a		;40aa   ; guardado en 0xE05D
	ld ix,0d281h		;40ad   ; 0xD281: las marcas del motor
	set 6,(ix+000h)		;40b1   ; bit 6: hay uno guardado
	ld a,c			;40b5   ; A = el numero
pide_mira:		; el 0x14 va a pide_14; el 0x0F, si ya suena en el canal 0xD0C1, no se repite
	cp 014h		;40b6   ; 0x14
	jp z,pide_14		;40b8   ; a pide_14
	cp 00fh		;40bb   ; 0x0F
	jr nz,arranca_sonido		;40bd   ; no
	ld a,(0d0c1h)		;40bf   ; lo que suena en el canal 0xD0C1
	cp 00fh		;40c2   ; el 0x0F...
	ret z			;40c4   ; ...ya suena: nada
arranca_sonido:		; el sonido C: los de 0x16 en adelante paran antes lo marcado (para_0); su cabecera de la tabla de 0x5557 (18 bytes a 0xD283: los canales que usa, su prioridad y la direccion de cada uno) y cada canal marcado, con pon_canal
	ld a,c			;40c5   ; el numero
	cp 016h		;40c6   ; menos de 0x16...
	jr c,arranca_c		;40c8   ; ...directo
	push bc			;40ca
	call para_0		;40cb   ; para_0 antes
	pop bc			;40ce
arranca_c:		; la cabecera y los canales
	ld hl,0d282h		;40cf   ; 0xD282: la musica
	ld (hl),c			;40d2   ; el sonido que arranca
	ld hl,05557h		;40d3   ; la tabla de las musicas
	ld a,c			;40d6   ; 2 bytes por musica
	add a,c			;40d7
	ld e,a			;40d8
	ld d,000h		;40d9
	add hl,de			;40db
	ld e,(hl)			;40dc   ; la direccion de su cabecera
	inc hl			;40dd
	ld d,(hl)			;40de
	ex de,hl			;40df   ; HL = la cabecera
	ld de,0d283h		;40e0   ; a 0xD283
	ld bc,00012h		;40e3   ; 18 bytes: los canales, la prioridad y 8 direcciones
	ldir		;40e6
	ld ix,0d285h		;40e8   ; IX = la primera direccion
	ld hl,0d283h		;40ec   ; bit 7: el canal 0xD001
	bit 7,(hl)		;40ef   ; bit 7: el canal 1 (0xD001)
	jr z,L_40FF		;40f1
	inc hl			;40f3   ; la prioridad
	ld a,(hl)			;40f4
	ld hl,0d002h		;40f5   ; el canal
	call pon_canal		;40f8   ; lo pone en marcha
	inc ix		;40fb   ; la direccion siguiente
	inc ix		;40fd
L_40FF:
	ld hl,0d283h		;40ff   ; bit 6: el canal 0xD041
	bit 6,(hl)		;4102   ; bit 6: el canal 2 (0xD041)
	jr z,L_4112		;4104
	inc hl			;4106
	ld a,(hl)			;4107
	ld hl,0d042h		;4108
	call pon_canal		;410b   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x419C
	inc ix		;410e
	inc ix		;4110
L_4112:
	ld hl,0d283h		;4112   ; bit 5: el canal 0xD081
	bit 5,(hl)		;4115
	jr z,L_4125		;4117
	inc hl			;4119
	ld a,(hl)			;411a
	ld hl,0d082h		;411b
	call pon_canal		;411e   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x419C
	inc ix		;4121
	inc ix		;4123
L_4125:
	ld hl,0d283h		;4125   ; bit 4: el canal 0xD0C1
	bit 4,(hl)		;4128   ; bit 4: el canal 4 (0xD0C1)
	jr z,L_4138		;412a
	inc hl			;412c
	ld a,(hl)			;412d
	ld hl,0d0c2h		;412e
	call pon_canal		;4131   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x419C
	inc ix		;4134
	inc ix		;4136
L_4138:
	ld hl,0d283h		;4138   ; bit 3: el canal 0xD101
	bit 3,(hl)		;413b   ; bit 3: el canal 5 (0xD101)
	jr z,L_414B		;413d
	inc hl			;413f
	ld a,(hl)			;4140
	ld hl,0d102h		;4141
	call pon_canal		;4144   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x419C
	inc ix		;4147
	inc ix		;4149
L_414B:
	ld hl,0d283h		;414b   ; bit 2: el canal 0xD141
	bit 2,(hl)		;414e
	jr z,L_415E		;4150
	inc hl			;4152
	ld a,(hl)			;4153
	ld hl,0d142h		;4154
	call pon_canal		;4157   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x419C
	inc ix		;415a
	inc ix		;415c
L_415E:
	ld hl,0d283h		;415e   ; bit 1: el canal 0xD181
	bit 1,(hl)		;4161
	jr z,L_4171		;4163
	inc hl			;4165
	ld a,(hl)			;4166
	ld hl,0d182h		;4167
	call pon_canal		;416a   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x419C
	inc ix		;416d
	inc ix		;416f
L_4171:
	ld hl,0d283h		;4171   ; bit 0: el canal 0xD1C1
	bit 0,(hl)		;4174
	ret z			;4176
	inc hl			;4177
	ld a,(hl)			;4178
	ld hl,0d1c2h		;4179
pon_canal:		; el canal HL (+1) con la prioridad A: si la que tiene es mayor, nada; si no, la musica, la prioridad, la direccion (IX) y el resto como en 0x419C
	ld b,(hl)			;417c   ; la prioridad de ahora
	cp b			;417d   ; la nueva es menor...
	ret c			;417e   ; ...nada
	ex de,hl			;417f   ; DE = el canal + 1
	ld (de),a			;4180   ; +1: la prioridad
	dec de			;4181   ; el byte de antes...
	ld hl,0d282h		;4182   ; la musica...
	ld a,(hl)			;4185   ; ...el numero de sonido
	ld (de),a			;4186   ; ...+0
	inc de			;4187   ; el canal + 2
	inc de			;4188
	ld a,(ix+000h)		;4189   ; +2 y +3: la direccion de sus notas
	ld (de),a			;418c
	inc de			;418d
	ld a,(ix+001h)		;418e   ; alto
	ld (de),a			;4191
	inc de			;4192
	ld hl,0419ch		;4193   ; el resto del canal...
	ld bc,0003ch		;4196   ; ...60 bytes
	ldir		;4199
	ret			;419b

; ----------------------------------------------------------------------
; DATOS plantilla: los 60 bytes que pon_canal copia a cada canal nuevo (+4 en
;   adelante): un 1 y ceros; limpia_uno toma 16 de ellos desde 0x419D (ceros)
;   0x419c..0x41d8  (60 bytes)
DATA_plantilla:
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 419c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 41ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 41bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 41cc  ............

; ======================================================================
; CODIGO 0x41d8..0x4219  (65 bytes)
; ======================================================================


pide_14:		; el 0x14: segun lo que suene en el canal 0xD1C1 (0x25 lo cambia por 0x16; 0x28 por lo guardado en 0xE05D), y los de 0x16-0x21 por la tabla de 0x4219; al final suena el 0x14
	ld ix,0d281h		;41d8   ; 0xD281, las marcas
	res 7,(ix+000h)		;41dc   ; bit 7 a cero
	ld a,(0d1c1h)		;41e0   ; lo que suena en el canal 0xD1C1
	cp 025h		;41e3   ; el 0x25...
	jr nz,pide_14_b		;41e5   ; no
	ld c,0d6h		;41e7   ; C = 0xD6
	bit 6,(ix+000h)		;41e9   ; si hay uno guardado (bit 6)...
	jr z,$+76		;41ed   ; ...no: a guarda_c (0xE05D = 0xD6)
	res 6,(ix+000h)		;41ef   ; ...si: la marca fuera
	jp suena_14		;41f3   ; y suena el 0x14
pide_14_b:		; bit 7 de 0xD281 y, con 0x28, lo guardado en 0xE05D
	set 7,(ix+000h)		;41f6   ; bit 7: se volvera al guardado
	cp 028h		;41fa   ; 0x28...
	jr nz,pide_14_tabla		;41fc   ; no
	ld a,(0e05dh)		;41fe   ; ...lo guardado en 0xE05D
	res 7,(ix+000h)		;4201   ; sin el bit 7
pide_14_tabla:		; de 0x16 a 0x21: por la tabla de 0x4219, con A = numero - 0x16 (como indice de BYTES: solo los pares tienen destino; 0x16, 0x1C, 0x20, otros: suena el 0x14; 0x18 y 0x1A, pide_14_18; 0x1E, pide_14_1e)
	and 03fh		;4205   ; el numero
	cp 016h		;4207   ; menos de 0x16...
	jp c,suena_14		;4209   ; ...suena el 0x14
	cp 022h		;420c   ; 0x22 en adelante...
	jp nc,suena_14		;420e   ; ...suena el 0x14
	sub 016h		;4211   ; 0-11
	ld hl,04219h		;4213   ; la tabla
	jp L_4CEA		;4216   ; salta (salta_tabla, sin doblar A)

; ----------------------------------------------------------------------
; DATOS tabla_14: los destinos de pide_14_tabla (indice de byte): 0x4244,
;   0x4225, 0x4233, 0x4244, 0x4237, 0x4244
;   0x4219..0x4225  (12 bytes)
DATA_tabla_14:
	defb 044h,042h,025h,042h,033h,042h,044h,042h,037h,042h,044h,042h	; 4219  DB%B3BDB7BDB

; ======================================================================
; CODIGO 0x4225..0x45ba  (917 bytes)
; ======================================================================


pide_14_18:		; 0x18: si 0xE05E esta a cero, 0xE05E = 0xD6 y suena el 0x14; si no, guarda_dc
	ld a,(0e05eh)		;4225   ; 0xE05E
	or a			;4228   ; cero?
	jr nz,suena_14		;4229   ; no: a guarda_e0
	ld a,0d6h		;422b   ; 0xD6...
	ld (0e05eh),a		;422d   ; ...en 0xE05E
	jp suena_14		;4230   ; y suena el 0x14
guarda_dc:		; C = 0xDC
	ld c,0dch		;4233   ; 0xDC
	jr guarda_c		;4235   ; a guarda_c
guarda_e0:		; C = 0xE0
	ld c,0e0h		;4237   ; 0xE0
guarda_c:		; 0xE05D = C y, con el bit 7 de 0xD281, vuelve_fondo; luego suena el 0x14
	ld a,c			;4239   ; C...
	ld (0e05dh),a		;423a   ; ...en 0xE05D
	bit 7,(ix+000h)		;423d   ; bit 7 de 0xD281
	call nz,vuelve_fondo		;4241   ; si esta, vuelve_fondo
suena_14:		; C = 0x14 y a arranca_sonido
	ld c,014h		;4244   ; 0x14
	jp arranca_sonido		;4246   ; a arrancarlo
para_0:		; el bit 0 de 0xD281 a cero y 0xD297-0xD298 a cero
	ld hl,0d281h		;4249   ; 0xD281
	res 0,(hl)		;424c   ; bit 0 fuera
	jr cero_d297		;424e
pon_0:		; 0x30: si el bit 0 de 0xD281 no estaba, 0xD295 = 0x25 y 0xD296 = 0x0A, y el bit
	ld hl,0d281h		;4250   ; 0xD281
	bit 0,(hl)		;4253   ; el bit 0...
	ret nz			;4255   ; ...ya estaba: nada
	ld hl,0d295h		;4256   ; 0xD295 = 0x25
	ld (hl),025h		;4259
	inc hl			;425b   ; 0xD296 = 0x0A
	ld (hl),00ah		;425c
	jp pon_bit_0		;425e   ; al bit
pon_0_b:		; 0x32: lo mismo que pon_0
	ld hl,0d281h		;4261   ; 0xD281
	bit 0,(hl)		;4264   ; el bit 0...
	ret nz			;4266   ; ...ya estaba: nada
	ld hl,0d295h		;4267   ; 0xD295 = 0x25
	ld (hl),025h		;426a
	inc hl			;426c   ; 0xD296 = 0x0A
	ld (hl),00ah		;426d
pon_bit_0:		; bit 0 de 0xD281 puesto, bit 4 a cero
	ld hl,0d281h		;426f   ; 0xD281
	set 0,(hl)		;4272   ; bit 0
	res 4,(hl)		;4274   ; bit 4 fuera
cero_d297:		; 0xD297 y 0xD298 a cero
	ld hl,0d297h		;4276   ; 0xD297
	xor a			;4279   ; cero
	ld (hl),a			;427a
	inc hl			;427b
	ld (hl),a			;427c
	ret			;427d   ; vuelta
quita_pausa:		; 0x33: el canal 0xD0C1 otra vez desde la copia de 0xD201 (quita el bit 1 de 0xD281; el bit 3 vuelve a ser el 0), los volumenes de los canales del PSG y los canales del SCC+ (0xB8AF) como estaban
	ld hl,0d281h		;427e   ; 0xD281
	bit 1,(hl)		;4281   ; bit 1: en pausa
	ld b,000h		;4283   ; B = 0 si lo estaba...
	jr nz,quita_pausa_b		;4285
	ld b,001h		;4287   ; ...1 si no
quita_pausa_b:
	res 1,(hl)		;4289   ; bit 1 fuera
	bit 3,(hl)		;428b   ; el bit 3 (el 0 guardado)...
	jr z,devuelve_canal		;428d   ; no
	res 3,(hl)		;428f   ; ...fuera...
	set 0,(hl)		;4291   ; ...y otra vez el bit 0
devuelve_canal:		; el canal 0xD0C1 desde 0xD201 (64 bytes) y los bits bajos guardados de los volumenes del PSG
	ld hl,0d201h		;4293   ; de la copia...
	ld de,0d0c1h		;4296   ; ...al canal 0xD0C1
	call copia_40		;4299   ; 64 bytes
	ld a,(0d00eh)		;429c   ; el +0x0D del canal 0xD001 (PSG A)...
	ld e,a			;429f
	ld a,(0d2bbh)		;42a0   ; ...con los 4 bits bajos de 0xD2BB
	and 00fh		;42a3
	or e			;42a5
	ld (0d00eh),a		;42a6   ; de vuelta
	ld a,(0d04eh)		;42a9   ; el del canal 0xD041 (PSG B)...
	ld e,a			;42ac
	ld a,(0d2bbh)		;42ad   ; ...con los 4 altos de 0xD2BB
	and 0f0h		;42b0
	rrca			;42b2
	rrca			;42b3
	rrca			;42b4
	rrca			;42b5
	or e			;42b6
	ld (0d04eh),a		;42b7   ; de vuelta
	ld a,(0d08eh)		;42ba   ; el del canal 0xD081 (PSG C)...
	ld e,a			;42bd
	ld a,(0d2bch)		;42be   ; ...con 0xD2BC
	and 00fh		;42c1
	or e			;42c3
	ld (0d08eh),a		;42c4   ; de vuelta
	ld a,080h		;42c7   ; 0x80 en el registro del banco 3: los registros del SCC+ en 0xB800
	ld (0b000h),a		;42c9
	ld a,(0d2b2h)		;42cc   ; los canales encendidos (0xD2B2)...
	ld (0b8afh),a		;42cf   ; ...a 0xB8AF
	ld a,003h		;42d2   ; el banco 3 otra vez
	ld (0b000h),a		;42d4
	ld a,0ffh		;42d7   ; 0xD2A1 y 0xD2A2 a 0xFF: todo se vuelve a escribir...
	ld hl,0d2a1h		;42d9
	ld (hl),a			;42dc
	inc hl			;42dd
	ld (hl),a			;42de
	jp escribe_marcados		;42df   ; ...en el SCC
pausa:		; 0x35: el canal 0xD0C1 copiado a 0xD201, los volumenes del PSG apartados y el SCC+ callado (sin el canal 0 y los 4 volumenes a cero); vuelve con C = 0x15 si ya estaba en pausa
	ld hl,0d281h		;42e2   ; 0xD281
	bit 1,(hl)		;42e5   ; bit 1: ya en pausa
	ld b,000h		;42e7   ; B = 0 si no...
	jr z,pausa_b		;42e9
	ld b,001h		;42eb   ; ...1 si ya
pausa_b:
	set 1,(hl)		;42ed   ; bit 1: en pausa
	bit 0,(hl)		;42ef   ; el bit 0...
	jr z,guarda_canal		;42f1   ; no
	res 0,(hl)		;42f3   ; ...pasa al bit 3
	set 3,(hl)		;42f5
guarda_canal:
	ld hl,0d0c1h		;42f7   ; el canal 0xD0C1...
	ld de,0d201h		;42fa   ; ...a la copia de 0xD201
	call copia_40		;42fd   ; 64 bytes
	ld a,(0d00eh)		;4300   ; el +0x0D del canal 0xD001...
	ld d,a			;4303
	and 00fh		;4304   ; sus 4 bits bajos a 0xD2BB
	ld (0d2bbh),a		;4306
	ld a,d			;4309
	and 0f0h		;430a   ; y los altos se quedan
	ld (0d00eh),a		;430c
	ld a,(0d04eh)		;430f   ; el del canal 0xD041...
	ld d,a			;4312
	and 00fh		;4313   ; sus 4 bajos...
	rlca			;4315   ; ...arriba
	rlca			;4316
	rlca			;4317
	rlca			;4318
	ld e,a			;4319
	ld a,(0d2bbh)		;431a   ; en 0xD2BB
	and e			;431d
	ld (0d2bbh),a		;431e
	ld a,d			;4321
	and 0f0h		;4322
	ld (0d04eh),a		;4324   ; los altos se quedan
	ld a,(0d08eh)		;4327   ; el del canal 0xD081...
	ld d,a			;432a
	and 00fh		;432b   ; sus 4 bajos a 0xD2BC
	ld (0d2bch),a		;432d
	ld a,d			;4330
	and 0f0h		;4331
	ld (0d08eh),a		;4333   ; los altos se quedan
	ld a,(0d00dh)		;4336   ; el +0x0C del canal 0xD001 sin el bit 4
	res 4,a		;4339
	ld (0d00dh),a		;433b
	ld a,(0d04dh)		;433e   ; el del 0xD041
	res 4,a		;4341
	ld (0d04dh),a		;4343
	ld a,(0d08dh)		;4346   ; el del 0xD081
	res 4,a		;4349
	ld (0d08dh),a		;434b
	ld a,080h		;434e   ; los registros del SCC+ en 0xB800
	ld (0b000h),a		;4350
	ld a,(0d2b2h)		;4353   ; los canales...
	and 0feh		;4356   ; ...sin el 0
	ld (0b8afh),a		;4358   ; a 0xB8AF
	xor a			;435b   ; los volumenes de los canales 1-4 del SCC+...
	ld (0b8abh),a		;435c
	ld (0b8ach),a		;435f   ; ...a cero
	ld (0b8adh),a		;4362
	ld (0b8aeh),a		;4365
	ld a,003h		;4368   ; el banco 3 otra vez
	ld (0b000h),a		;436a
	ld a,b			;436d   ; B
	or a			;436e   ; 0: no estaba en pausa...
	ret nz			;436f   ; ...vuelta
	ld a,0d5h		;4370   ; ya lo estaba: C = 0x15 (nada)
	and 03fh		;4372
	ld c,a			;4374
	ret			;4375
copia_40:		; 64 bytes de HL a DE
	ld bc,00040h		;4376   ; 64 bytes
	ldir		;4379
	ret			;437b
limpia_canales:		; los 16 primeros bytes de los 8 canales, de la plantilla (0x419D: ceros)
	ld de,0d001h		;437c   ; el canal 0xD001
	call limpia_uno		;437f
	ld de,0d041h		;4382   ; 0xD041
	call limpia_uno		;4385
	ld de,0d081h		;4388   ; 0xD081
	call limpia_uno		;438b
	ld de,0d0c1h		;438e   ; 0xD0C1
	call limpia_uno		;4391
	ld de,0d101h		;4394   ; 0xD101
	call limpia_uno		;4397
	ld de,0d141h		;439a   ; 0xD141
	call limpia_uno		;439d
	ld de,0d181h		;43a0   ; 0xD181
	call limpia_uno		;43a3
	ld de,0d1c1h		;43a6   ; y 0xD1C1
	jr limpia_uno		;43a9
limpia_uno:		; 16 bytes de la plantilla al canal DE
	ld hl,0419dh		;43ab   ; la plantilla
	ld bc,00010h		;43ae   ; 16 bytes
	ldir		;43b1
	ret			;43b3
vuelve_fondo:		; vuelve al sonido guardado en 0xE05D (o, con 0x28 sonando, al de 0xE05E si es 0x16, 0x1A o 0x1E): limpia los canales y lo pide; si ya suena, nada
	ld a,(0d1c1h)		;43b4   ; lo que suena en el canal 0xD1C1
	cp 028h		;43b7   ; 0x28?
	ld a,(0e05eh)		;43b9   ; A = 0xE05E
	jr nz,vuelve_mira		;43bc   ; no
	and 03fh		;43be   ; el numero
	cp 016h		;43c0   ; 0x16...
	jr z,vuelve_guarda		;43c2   ; ...se guarda
vuelve_mira:		; 0x1A o 0x1E se guardan en 0xE05D
	and 03fh		;43c4   ; el numero
	cp 01ah		;43c6   ; 0x1A
	jr z,vuelve_guarda		;43c8
	cp 01eh		;43ca   ; 0x1E
	jr nz,vuelve_pide		;43cc   ; ni uno ni otro
vuelve_guarda:		; 0xE05D = A
	ld (0e05dh),a		;43ce   ; guardado
vuelve_pide:		; 0xE05E a cero, el bit 6 de 0xD281 fuera y se pide lo de 0xE05D (0 es el 0xF7: callar) si no es lo que ya suena
	xor a			;43d1   ; 0xE05E...
	ld (0e05eh),a		;43d2   ; ...a cero
	ld a,(0d281h)		;43d5   ; 0xD281...
	and 0bfh		;43d8   ; ...sin el bit 6
	ld (0d281h),a		;43da
	ld a,(0d1c1h)		;43dd   ; lo que suena en el canal 0xD1C1
	ld e,a			;43e0   ; E
	ld a,(0e05dh)		;43e1   ; lo guardado
	and 03fh		;43e4   ; el numero
	jr nz,vuelve_si_no_suena		;43e6   ; cero...
	ld a,0f7h		;43e8   ; ...callar (0xF7)
vuelve_si_no_suena:
	cp e			;43ea   ; el mismo que suena...
	ret z			;43eb   ; ...nada
	push af			;43ec   ; guardado
	call limpia_canales		;43ed   ; los 8 canales limpios
	pop af			;43f0
	jp pide		;43f1   ; y pedido
acaba_canal:		; el sonido del canal acaba: el 0x37 y los de 0x22 en adelante dejan el canal limpio; los demas, vuelve_fondo
	ld a,(ix+000h)		;43f4   ; el sonido del canal
	cp 037h		;43f7   ; 0x37
	jr z,limpia_canal		;43f9
	cp 022h		;43fb   ; menos de 0x22...
	jr c,limpia_canal		;43fd   ; ...limpio
	jp vuelve_fondo		;43ff   ; los demas: vuelve al de fondo
limpia_canal:		; los bytes 0, 1, 5, 6 y 0x0A-0x0F del canal a cero; en los del PSG, sus bits en 0xD29D
	xor a			;4402   ; cero
	ld (ix+000h),a		;4403
	ld (ix+001h),a		;4406
	ld (ix+005h),a		;4409
	ld (ix+006h),a		;440c
	ld (ix+00ah),a		;440f
	ld (ix+00bh),a		;4412
	ld (ix+00ch),a		;4415
	ld (ix+00dh),a		;4418
	ld (ix+00eh),a		;441b
	ld (ix+00fh),a		;441e
	ld a,(0d29ah)		;4421   ; el canal de turno (su bit)
	cp 008h		;4424   ; 8 en adelante: los del SCC...
	ret nc			;4426   ; ...ya esta
	cp 001h		;4427   ; el 1 (PSG A)...
	ld hl,0d29dh		;4429   ; 0xD29D
	jr nz,limpia_canal_b		;442c   ; no: los otros dos
	res 1,(hl)		;442e   ; el bit 1 fuera
	bit 3,(hl)		;4430   ; el bit 3...
	ret z			;4432   ; ...no estaba
	res 3,(hl)		;4433   ; ...fuera y el bit 2
	set 2,(hl)		;4435
	ret			;4437
limpia_canal_b:
	res 3,(hl)		;4438   ; el bit 3 fuera
	ret			;443a
cuadro:		; un cuadro: el mezclador del PSG; si el juego marco 0xE05F, pide el 0x35 (con 0xE079) o el 0x33; si no, sigue lo que suena en los 8 canales
	ld a,(0d299h)		;443b   ; el mezclador guardado
	call L_51F6		;443e   ; al PSG
	ld a,(0e05fh)		;4441   ; 0xE05F: lo pone el juego (la pausa)
	or a			;4444   ; cero: nada
	jr z,cuadro_sigue		;4445   ; 
	xor a			;4447   ; a cero otra vez
	ld (0e05fh),a		;4448
	ld a,(0e079h)		;444b   ; 0xE079: con el, la pausa...
	or a			;444e   ; ...
	jr z,cuadro_quita		;444f   ; sin el: quitarla
	ld a,035h		;4451   ; 0x35: la pausa
	jp pide		;4453   ; pedida
cuadro_quita:
	ld a,033h		;4456   ; 0x33: fuera la pausa
	jp pide		;4458   ; pedida
cuadro_sigue:		; en pausa (bit 1 de 0xD281) solo el canal 0xD0C1; si 0xE05E cambio, el 0x32; si el juego no tiene ninguna nave en juego (0xE077 = 0), 0xE05D, 0xE05E y el bit 0 de 0xD281 a cero
	ld hl,0d281h		;445b   ; 0xD281
	bit 1,(hl)		;445e   ; bit 1: en pausa
	jp nz,solo_un_canal		;4460   ; solo un canal
	ld a,(0d000h)		;4463   ; 0xD000: el ultimo 0xE05E visto
	ld e,a			;4466
	ld a,(0e05eh)		;4467   ; 0xE05E
	cp e			;446a   ; el mismo...
	jr z,cuadro_naves		;446b   ; ...nada
	or a			;446d   ; cero...
	jr z,cuadro_naves		;446e   ; ...nada
	ld a,032h		;4470   ; si cambio: el 0x32
	call pide		;4472   ; pedido
cuadro_naves:
	ld a,(0e05eh)		;4475   ; 0xE05E...
	ld (0d000h),a		;4478   ; ...guardado en 0xD000
	ld a,(0e077h)		;447b   ; 0xE077: las naves en juego (un bit por jugador)
	or a			;447e   ; alguna: a los canales
	jr nz,L_4496		;447f
	xor a			;4481   ; ninguna: 0xE05D...
	ld (0e05dh),a		;4482
	ld (0e05eh),a		;4485   ; ...y 0xE05E a cero
	ld hl,0d281h		;4488   ; y el bit 0 de 0xD281 fuera
	res 0,(hl)		;448b
	xor a			;448d   ; 0xD297 y 0xD298 a cero
	ld hl,0d297h		;448e
	ld (hl),a			;4491
	inc hl			;4492
	ld (hl),a			;4493
	jr L_449E		;4494
L_4496:
	ld a,(0d281h)		;4496   ; en pausa...
	bit 0,a		;4499   ; bit 0...
	call nz,L_4C4E		;449b   ; ...0x4C4E
L_449E:
	ld a,001h		;449e   ; el canal 1...
	ld (0d29ah),a		;44a0   ; guarda el bit del canal que se esta tocando
	ld ix,0d001h		;44a3   ; ...0xD001
	call canal_musica		;44a7   ; canal_musica: si el canal suena, un paso
	ld a,002h		;44aa   ; el canal 2: 0xD041
	ld (0d29ah),a		;44ac   ; guarda el bit del canal que se esta tocando
	ld ix,0d041h		;44af
	call canal_musica		;44b3   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,004h		;44b6   ; el canal 4: 0xD081
	ld (0d29ah),a		;44b8   ; guarda el bit del canal que se esta tocando
	ld ix,0d081h		;44bb
	call canal_musica		;44bf   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,008h		;44c2   ; el canal 8: 0xD0C1, el primero del SCC
	ld (0d29ah),a		;44c4   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c1h		;44c7
	call canal_musica		;44cb   ; un cuadro del canal
	ld a,010h		;44ce   ; 0x10: 0xD101
	ld (0d29ah),a		;44d0   ; guarda el bit del canal que se esta tocando
	ld ix,0d101h		;44d3
	call canal_musica		;44d7   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,020h		;44da   ; 0x20: 0xD141
	ld (0d29ah),a		;44dc   ; guarda el bit del canal que se esta tocando
	ld ix,0d141h		;44df
	call canal_musica		;44e3   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,040h		;44e6   ; 0x40: 0xD181
	ld (0d29ah),a		;44e8   ; guarda el bit del canal que se esta tocando
	ld ix,0d181h		;44eb
	call canal_musica		;44ef   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,080h		;44f2   ; 0x80: 0xD1C1
	ld (0d29ah),a		;44f4   ; guarda el bit del canal que se esta tocando
	ld ix,0d1c1h		;44f7
	call canal_musica		;44fb   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	call salida		;44fe   ; todo al SCC
	ret			;4501
canal_musica:		; si el canal tiene musica (+0), un cuadro suyo
	ld a,(ix+000h)		;4502   ; lee el sonido del canal (0: callado; 0x4186)
	or a			;4505   ; 0: parado
	call nz,cuadro_canal		;4506
canal_nada:		; ret
	ret			;4509
solo_un_canal:		; 0xD281 con el bit 1: solo el canal 0xD0C1, el registro de canales del SCC a 0xBF y la salida
	ld a,008h		;450a   ; el canal 8
	ld (0d29ah),a		;450c   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c1h		;450f
	call canal_musica		;4513   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,0bfh		;4516   ; 0xBF
	ld (0d299h),a		;4518   ; a 0xD299
	call L_4DC5		;451b   ; sin_envolvente_psg: 0xD29D = 0 y el canal sin envolvente
	call salida		;451e   ; todo al SCC
	ret			;4521
cuadro_canal:		; la cuenta de la nota (+4); al acabar, lee las ordenes desde +2/+3
	dec (ix+004h)		;4522   ; la cuenta
	jp nz,efectos_nota		;4525   ; aun suena: los efectos de la nota
	ld l,(ix+002h)		;4528   ; la posicion
	ld h,(ix+003h)		;452b   ; lee por donde va la partitura (alto)
lee_musica:		; 0xFF fin, 0xD0-0xFE una orden (tablas 0x4CF3 y 0x4FD6); si no, la nota segun el modo (+9: bit 0 normal, bit 1, bits 2-4)
	ld a,(hl)			;452e   ; el byte de la partitura
	cp 0ffh		;452f   ; 0xFF: fin
	jp z,acaba_canal		;4531   ; calla_canal: calla el canal IX
	cp 0d0h		;4534   ; 0xD0 en adelante: orden
	jr c,L_453F		;4536
	call orden		;4538
	inc hl			;453b   ; la siguiente
	jp lee_musica		;453c
L_453F:
	bit 0,(ix+009h)		;453f   ; +9 bit 0
	jp nz,nota		;4543   ; bit 0: el PSG con la nota en la cifra alta
	bit 1,(ix+009h)		;4546   ; +9 bit 1
	jp nz,nota_modo_1		;454a   ; nota_scc: la nota del SCC segun IX+0D: 0 un silencio, 1 solo el volumen, 2 nota y volumen, 3 nota sola
	ld a,(ix+009h)		;454d   ; +9 bits 2-4
	and 01ch		;4550
	jp nz,nota_bateria		;4552   ; nota_bateria: la bateria: su guion segun la octava (0x4677) y su primera nota
	ret			;4555   ; ninguno: no lee
nota:		; nibble bajo: la duracion en unidades (+0x14); nibble alto: la nota (0-11), o 12 en adelante silencio
	ld a,(hl)			;4556   ; la cifra baja: la duracion
	and 00fh		;4557
	ld b,a			;4559
	ld a,(ix+014h)		;455a   ; la unidad
	jr z,L_4563		;455d   ; 0: una
	ld e,a			;455f   ; duracion x tempo, con el acarreo al byte alto
L_4560:
	add a,e			;4560   ; por n
	djnz L_4560		;4561
L_4563:
	ld (ix+004h),a		;4563   ; +4: la cuenta
	ld a,(hl)			;4566   ; la cifra alta: la nota
	and 0f0h		;4567   ; la nota...
	rrca			;4569   ; y el byte siguiente trae dos numeros
	rrca			;456a
	rrca			;456b
	rrca			;456c
	call avanza_m		;456d   ; guarda la posicion
	bit 7,(ix+009h)		;4570   ; +9 bit 7: solo la duracion
	ret nz			;4574   ; con el bit 7 (una lista) no hay periodo
	cp 00ch		;4575   ; 12 en adelante: silencio
	jr nc,silencio		;4577
	ld hl,045bah		;4579   ; el periodo de la nota (0x45BA)
	ld e,a			;457c   ; la nota en la tabla
	ld d,000h		;457d
	add hl,de			;457f
	ld l,(hl)			;4580   ; a HL
	ld h,000h		;4581   ; HL = el periodo de la octava mas alta
	ld a,(ix+016h)		;4583   ; +0x16: la octava
	or a			;4586   ; la octava 0: tal cual
	jr z,L_458D		;4587   ; 0: la mas alta
	ld b,a			;4589
L_458A:
	add hl,hl			;458a   ; por 2, una vez por octava
	djnz L_458A		;458b
L_458D:
	ld (ix+010h),l		;458d   ; +0x10 y +0x11: el periodo
	ld (ix+011h),h		;4590   ; guarda el divisor de la nota (alto)
	ld e,(ix+015h)		;4593   ; +0x15: el volumen
	ld a,(0d281h)		;4596   ; 0xD281 bits 0 y 4...
	and 011h		;4599
	call nz,baja_por_fundido		;459b   ; ...0x4CBA lo cambia
	ld (ix+012h),e		;459e   ; +0x12: el volumen de la nota
	ld a,(ix+00dh)		;45a1   ; +0x0D: los bits 0-3 a cero...
	and 0f0h		;45a4
	ld (ix+00dh),a		;45a6   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 1,(ix+00dh)		;45a9   ; ...y el bit 1: nota
	call empieza_nota		;45ad   ; la nota empieza
	ret			;45b0
silencio:		; +0x0D: los bits 0-3 a cero
	ld a,(ix+00dh)		;45b1   ; lee las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	and 0f0h		;45b4
	ld (ix+00dh),a		;45b6   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;45b9

; ----------------------------------------------------------------------
; DATOS notas_scc: el periodo de las 12 notas de la octava mas alta en el SCC
;   (y uno mas)
;   0x45ba..0x45c7  (13 bytes)
DATA_notas_scc:
	defb 06ah,064h,05eh,059h,054h,04fh,04ah,046h,042h,03fh,03bh,038h,035h	; 45ba  jd^YTOJFB?.85

; ======================================================================
; CODIGO 0x45c7..0x4b4f  (1416 bytes)
; ======================================================================


nota_modo_1:		; +9 bit 1: segun +0x0D bits 0-1 (0 solo la duracion; 1 volumen en el nibble bajo; 2-3 con periodo de 12 bits, o solo el bajo, o volumen y periodo alto, segun +0x0E bits 5-6)
	ld a,(ix+00dh)		;45c7   ; el SCC: IX+0D & 3
	and 003h		;45ca   ; +0x0D bits 0-1
	jr z,L_4631		;45cc   ; 0: solo la duracion
	cp 001h		;45ce   ; 1: volumen
	jr z,L_4608		;45d0
	ld a,(hl)			;45d2   ; el byte de la nota
	bit 6,(ix+00eh)		;45d3   ; +0x0E bit 6: el byte es el periodo bajo
	jr nz,L_45F4		;45d7
	bit 5,(ix+00eh)		;45d9   ; +0x0E bit 5: volumen y periodo alto
	jr nz,L_45F9		;45dd
	and 0f0h		;45df   ; nibble alto: el volumen; bajo: el periodo alto
	ld b,a			;45e1
	xor (hl)			;45e2   ; ...la baja el periodo alto
	ld d,a			;45e3
	inc hl			;45e4   ; el periodo bajo
	ld a,(hl)			;45e5   ; y el byte siguiente, el bajo
	ld (ix+010h),a		;45e6   ; +0x10
	ld (ix+011h),d		;45e9   ; +0x11
	ld a,b			;45ec   ; el volumen...
	rrca			;45ed
	rrca			;45ee
	rrca			;45ef
	rrca			;45f0
	ld b,a			;45f1   ; ...a B
	jr L_460C		;45f2
L_45F4:
	ld (ix+010h),a		;45f4   ; +0x10
	jr L_4620		;45f7
L_45F9:
	and 0f0h		;45f9   ; el volumen...
	rrca			;45fb
	rrca			;45fc
	rrca			;45fd
	rrca			;45fe
	ld b,a			;45ff
	ld a,(hl)			;4600   ; el periodo alto...
	and 00fh		;4601
	ld (ix+011h),a		;4603   ; ...+0x11
	jr L_460C		;4606
L_4608:
	ld a,(hl)			;4608   ; el volumen, nibble bajo
	and 00fh		;4609
	ld b,a			;460b
L_460C:
	ld a,(0d29ah)		;460c   ; el canal de turno
	cp 008h		;460f   ; los del PSG (1, 2, 4)...
	jr nc,L_461B		;4611
	bit 2,(ix+00dh)		;4613   ; ...con +0x0D bit 2...
	jr z,L_461B		;4617
	ld b,010h		;4619   ; ...volumen 16 (envolvente)
L_461B:
	inc b			;461b   ; + 2
	inc b			;461c
	ld (ix+012h),b		;461d   ; +0x12: el volumen de la nota
L_4620:
	ld e,(ix+012h)		;4620   ; el volumen
	ld a,(0d281h)		;4623   ; 0xD281 bits 0 y 4...
	and 011h		;4626
	call nz,baja_por_fundido		;4628   ; ...0x4CBA lo cambia
	ld (ix+012h),e		;462b   ; guarda el volumen de la nota
	call empieza_nota		;462e   ; la nota empieza
L_4631:
	bit 7,(ix+009h)		;4631   ; +9 bit 7: solo la duracion
	ret nz			;4635
	call avanza_m		;4636   ; guarda la posicion
	ld a,(ix+013h)		;4639   ; +0x13: la duracion...
	ld (ix+004h),a		;463c   ; ...a la cuenta
	ret			;463f
nota_bateria:		; +9 bits 2-4: la nota elige una secuencia de la tabla de 0x4677; se lee como musica (+9 bit 1) y se vuelve detras (+0x17/+0x18)
	set 7,(ix+009h)		;4640   ; +9 bit 7: solo la duracion
	call nota		;4644   ; la duracion y la nota
	ld b,a			;4647   ; B = la nota
	call tabla_bateria		;4648   ; HL = la tabla
	ld a,b			;464b   ; 2 bytes por nota
	add a,a			;464c
	ld e,a			;464d
	ld d,000h		;464e
	add hl,de			;4650
	ld e,(hl)			;4651   ; la direccion de su secuencia
	inc hl			;4652
	ld d,(hl)			;4653
	ex de,hl			;4654   ; HL = el guion
	ld a,(hl)			;4655   ; su primer byte
L_4656:
	set 1,(ix+009h)		;4656   ; +9 bit 1: se lee como musica
	call lee_musica		;465a   ; la lee
	res 1,(ix+009h)		;465d   ; fuera el bit 1...
	res 7,(ix+009h)		;4661   ; ...y el 7
	ld a,(ix+013h)		;4665   ; la duracion...
	ld (ix+019h),a		;4668   ; ...+0x19
	inc hl			;466b   ; por donde va el guion
	ld (ix+017h),l		;466c   ; +0x17/+0x18: donde se sigue
	ld (ix+018h),h		;466f   ; guarda por donde va el guion de bateria (alto)
	set 0,(ix+00eh)		;4672   ; +0x0E bit 0: dentro de una secuencia
	ret			;4676
tabla_bateria:		; HL = la tabla de secuencias: por +9 (bit 2, 3 o 4) y +0x29 (0 o 1)
	bit 2,(ix+009h)		;4677   ; +9 bit 2
	jp nz,L_468C		;467b
	bit 3,(ix+009h)		;467e   ; +9 bit 3
	jp nz,tabla_b3		;4682
	bit 4,(ix+009h)		;4685   ; +9 bit 4
	jp nz,tabla_b4		;4689
L_468C:
	ld a,(ix+029h)		;468c   ; +0x29
	cp 000h		;468f   ; la octava 0
	jp z,tabla_b2_0		;4691
	cp 001h		;4694   ; la 1
	jp z,tabla_b2_1		;4696
tabla_b2_0:		; 0x5727
	ld hl,05727h		;4699
	ret			;469c
tabla_b2_1:		; 0x580E
	ld hl,0580eh		;469d
	ret			;46a0
tabla_b3:		; +9 bit 3, por +0x29
	ld a,(ix+029h)		;46a1   ; lee la octava, para elegir el guion de bateria
	cp 000h		;46a4   ; la octava 0
	jp z,tabla_b3_0		;46a6
	cp 001h		;46a9   ; la 1
	jp z,tabla_b3_1		;46ab
tabla_b3_0:		; 0x58FA
	ld hl,058fah		;46ae
	ret			;46b1
tabla_b3_1:		; 0x5A0E
	ld hl,05a0eh		;46b2
	ret			;46b5
tabla_b4:		; +9 bit 4, por +0x29
	ld a,(ix+029h)		;46b6   ; lee la octava, para elegir el guion de bateria
	cp 000h		;46b9   ; la octava 0
	jp z,tabla_b4_0		;46bb
	cp 001h		;46be   ; la 1
	jp z,tabla_b4_1		;46c0
tabla_b4_0:		; 0x5B22
	ld hl,05b22h		;46c3
	ret			;46c6
tabla_b4_1:		; 0x5B22 (la misma)
	ld hl,05b22h		;46c7
	ret			;46ca
avanza_m:		; guarda HL + 1 como la posicion (+2 y +3)
	inc hl			;46cb
	ld (ix+002h),l		;46cc   ; guarda por donde va la partitura (bajo)
	ld (ix+003h),h		;46cf   ; guarda por donde va la partitura (alto)
	ret			;46d2
empieza_nota:		; pone a cero los efectos de la nota (+0x1D, +0x1E, +0x1F, +0x20, +0x31, +0x33 y varios bits de +0x0E, +0x0F, +0x30, +0x3C) y el volumen (+0x0C)
	call periodo_actual		;46d3   ; la forma de onda
	res 4,(ix+00eh)		;46d6   ; +0x0E bit 4 fuera
	bit 4,(ix+03ch)		;46da   ; +0x3C bit 4...
	jp z,L_46E5		;46de
	set 6,(ix+03ch)		;46e1   ; ...pasa a bit 6
L_46E5:
	res 5,(ix+03ch)		;46e5   ; +0x3C bit 5 fuera
	ld a,(ix+00fh)		;46e9   ; +0x0F: fuera los bits 3 y 5
	and 0d7h		;46ec
	ld (ix+00fh),a		;46ee   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	xor a			;46f1   ; A = 0
	ld (ix+01dh),a		;46f2   ; +0x1D
	ld (ix+01eh),a		;46f5   ; +0x1E
	ld (ix+031h),a		;46f8   ; +0x31
	ld (ix+033h),a		;46fb   ; +0x33
	res 6,(ix+030h)		;46fe   ; +0x30 bit 6
	res 7,(ix+030h)		;4702   ; +0x30 bit 7
	res 7,(ix+00dh)		;4706   ; +0x0D bit 7
	res 5,(ix+030h)		;470a   ; +0x30 bit 5
	res 3,(ix+030h)		;470e   ; +0x30 bit 3
	ld (ix+01fh),a		;4712   ; +0x1F
	ld (ix+020h),a		;4715   ; +0x20
	set 2,(ix+00fh)		;4718   ; +0x0F bit 2
	ld a,(ix+012h)		;471c   ; el volumen de la nota
	bit 7,(ix+00eh)		;471f   ; +0x0E bit 7: menos +0x15
	jr z,L_472C		;4723
	ld e,(ix+015h)		;4725
	sub e			;4728
	call m,cero		;4729   ; si sale negativo, 0
L_472C:
	ld (ix+00ch),a		;472c   ; +0x0C: el volumen
	set 1,(ix+030h)		;472f   ; +0x30 bit 1
	ld a,(0d29ah)		;4733   ; el canal de turno
	cp 008h		;4736   ; los del PSG...
	jr nc,L_473F		;4738
	bit 2,(ix+00dh)		;473a   ; ...con envolvente: ya esta
	ret nz			;473e   ; ...no
L_473F:
	bit 0,(ix+030h)		;473f   ; +0x30 bit 0
	jr z,L_4752		;4743
	res 2,(ix+030h)		;4745   ; fuera +0x30 bits 2 y 1...
	res 1,(ix+030h)		;4749   ; pone a cero el bit 1 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	res 2,(ix+00fh)		;474d   ; ...y +0x0F bit 2
	ret			;4751
L_4752:
	bit 1,(ix+00fh)		;4752   ; +0x0F bit 1
	ret z			;4756
	ld a,(ix+025h)		;4757   ; +0x25...
	ld (ix+00ch),a		;475a   ; ...al volumen
	res 2,(ix+00fh)		;475d   ; +0x0F bit 2 fuera
	ret			;4761
cero:		; A = 0
	xor a			;4762
	ret			;4763
efectos_nota:		; mientras suena la nota, cada cuadro: dentro de una secuencia, su paso; si no, segun los bits: +0x3C bit 4 deslizamiento, +0x0E bit 2 vibrato, +0x0F bit 0 y bit 6 el volumen, +0x0D bit 6 0x4AF1
	bit 0,(ix+00eh)		;4764   ; +0x0E bit 0: secuencia
	jp nz,paso_secuencia		;4768   ; golpe_de_bateria: la bateria: al acabar la cuenta del golpe, el siguiente del guion
	bit 4,(ix+03ch)		;476b   ; +0x3C bit 4
	call nz,deslizamiento		;476f   ; deslizamiento
	bit 2,(ix+00eh)		;4772   ; +0x0E bit 2
	call nz,vibrato		;4776   ; vibrato
	bit 0,(ix+00fh)		;4779   ; +0x0F bit 0
	call nz,envolvente		;477d   ; volumen (envolvente)
	bit 6,(ix+00fh)		;4780   ; +0x0F bit 6
	call nz,envolvente_2		;4784   ; volumen (la otra envolvente)
	bit 6,(ix+00dh)		;4787   ; +0x0D bit 6
	call nz,cambia_onda		;478b
	ret			;478e
paso_secuencia:		; la cuenta de la secuencia (+0x19); al acabar, la nota siguiente de la secuencia (+0x17/+0x18); con 0xFF, fin
	dec (ix+019h)		;478f   ; la cuenta
	ret nz			;4792   ; aun no
	ld l,(ix+017h)		;4793   ; la posicion en la secuencia
	ld h,(ix+018h)		;4796   ; lee por donde va el guion de bateria (alto)
	ld a,(hl)			;4799   ; el byte
	cp 0ffh		;479a   ; 0xFF: fin
	jr z,fin_secuencia		;479c
	set 7,(ix+009h)		;479e   ; +9 bit 7: solo la duracion
	call L_4656		;47a2   ; la nota siguiente
	ret			;47a5
fin_secuencia:		; fuera de la secuencia: volumen 0 y +0x0D bits 0-3 a cero
	res 0,(ix+00eh)		;47a6   ; +0x0E bit 0 fuera
	xor a			;47aa   ; volumen y modo a 0
	ld (ix+00ch),a		;47ab   ; volumen 0
	ld a,(ix+00dh)		;47ae   ; +0x0D bits 0-3...
	and 0f0h		;47b1
	ld (ix+00dh),a		;47b3   ; ...a cero
	ret			;47b6
periodo_actual:		; +0x0A/+0x0B = el periodo (+0x10/+0x11), mas +0x26 si +0x0E bit 1
	ld e,(ix+010h)		;47b7   ; el periodo
	ld d,(ix+011h)		;47ba   ; lee el divisor de la nota (alto)
	bit 1,(ix+00eh)		;47bd   ; +0x0E bit 1: desplazado
	jr z,L_47CB		;47c1
	ld a,(ix+026h)		;47c3   ; + 0x26
	add a,e			;47c6
	ld e,a			;47c7
	jr nc,L_47CB		;47c8
	inc d			;47ca
L_47CB:
	ld (ix+00ah),e		;47cb   ; al de ahora
	ld (ix+00bh),d		;47ce   ; guarda el periodo (alto)
	ret			;47d1
vibrato:		; +0x1E cuenta cuadros: la primera vez espera +0x1A (si +0x0E bit 3), luego cada +0x1B cuadros suma y resta por turnos +0x1C al periodo de ahora
	inc (ix+01eh)		;47d2   ; un cuadro mas
	ld a,(ix+01eh)		;47d5   ; lee la cuenta del vibrato
	ld b,(ix+00eh)		;47d8   ; +0x0E
	bit 4,b		;47db   ; bit 4: ya paso la espera
	jr nz,L_47F1		;47dd
	bit 3,b		;47df   ; bit 3: con espera
	jr z,L_47F1		;47e1
	cp (ix+01ah)		;47e3   ; la espera
	ret nz			;47e6
	ld (ix+01eh),000h		;47e7   ; a cero
	set 4,(ix+00eh)		;47eb   ; espera pasada
	jr L_47F5		;47ef
L_47F1:
	cp (ix+01bh)		;47f1   ; cada +0x1B cuadros
	ret nz			;47f4
L_47F5:
	ld e,(ix+00ah)		;47f5   ; el periodo de ahora
	ld d,(ix+00bh)		;47f8   ; lee el periodo (alto)
	ld b,(ix+01ch)		;47fb   ; cuanto
	ld a,(ix+01dh)		;47fe   ; +0x1D: arriba o abajo, por turnos
	cpl			;4801   ; el vibrato va y viene
	ld (ix+01dh),a		;4802   ; guarda hacia donde va el vibrato
	and a			;4805
	ld a,e			;4806   ; sube o baja el periodo
	jr nz,L_4810		;4807
	add a,b			;4809   ; suma
	ld e,a			;480a
	jr nc,L_4815		;480b
	inc d			;480d
	jr L_4815		;480e
L_4810:
	sub b			;4810   ; resta
	ld e,a			;4811
	jr nc,L_4815		;4812
	dec d			;4814
L_4815:
	ld (ix+00ah),e		;4815   ; guardado
	ld (ix+00bh),d		;4818   ; guarda el periodo (alto)
	ld (ix+01eh),000h		;481b   ; la cuenta a cero
	ret			;481f
envolvente:		; el volumen de ahora (+0x0C) por la envolvente; los canales del PSG con envolvente del PSG no
	ld a,(0d29ah)		;4820   ; el canal de turno
	cp 008h		;4823   ; los del PSG...
	jr nc,L_482C		;4825
	bit 2,(ix+00dh)		;4827   ; ...con envolvente
	ret nz			;482b   ; los del PSG, si no llevan envolvente
L_482C:
	call paso_envolvente		;482c   ; la envolvente
	ld (ix+00ch),e		;482f   ; el volumen nuevo
	ret			;4832
paso_envolvente:		; E = el volumen; +0x1F cuenta los cuadros de la fase; las fases por +0x0F (bits 2, 3, 4, 5) y +0x30 (bits 1, 2)
	ld e,(ix+00ch)		;4833   ; el volumen de ahora
	inc (ix+01fh)		;4836   ; un cuadro mas
	ld b,(ix+01fh)		;4839   ; B = los de la fase
	ld a,(ix+024h)		;483c   ; +0x24: cuando se suelta
	cp (ix+004h)		;483f   ; comparado con lo que queda de nota
	call nc,a_suelta		;4842   ; a la fase final
	bit 5,(ix+00fh)		;4845   ; +0x0F bit 5: fase final
	jp nz,suelta		;4849
	bit 3,(ix+00fh)		;484c   ; +0x0F bit 3
	jr nz,sostiene		;4850
	bit 2,(ix+00fh)		;4852   ; +0x0F bit 2
	jr nz,baja		;4856
	bit 1,(ix+030h)		;4858   ; +0x30 bit 1: subida
	jr nz,sube		;485c
	bit 2,(ix+030h)		;485e   ; +0x30 bit 2
	jr nz,sube_a		;4862
	ld a,(ix+035h)		;4864   ; baja +0x35...
	ld d,a			;4867
	ld a,e			;4868   ; ...del volumen
	sub d			;4869
	jp c,L_4873		;486a   ; no por debajo de +0x34
	cp (ix+034h)		;486d
	jp nc,L_4876		;4870
L_4873:
	ld a,(ix+034h)		;4873   ; el minimo
L_4876:
	ld e,a			;4876   ; E = el volumen
	ld a,b			;4877   ; a los +0x25 cuadros...
	cp (ix+025h)		;4878
	ret nz			;487b
	set 2,(ix+030h)		;487c   ; ...+0x30 bit 2
	ret			;4880
sube_a:		; sube de uno en uno hasta +0x12 - +0x36; luego +0x0F bit 2
	ld a,(ix+012h)		;4881   ; el volumen de la nota
	sub (ix+036h)		;4884   ; menos +0x36
	ld c,a			;4887
	ld a,e			;4888   ; uno mas
	inc a			;4889   ; sube uno
	ld e,a			;488a
	cp c			;488b   ; llego?
	ret c			;488c   ; aun no ha llegado
	set 2,(ix+00fh)		;488d   ; si: la fase siguiente
	ld (ix+01fh),000h		;4891   ; la cuenta a cero
	ld e,c			;4895   ; el tope
	ret			;4896
sube:		; sube de uno en uno hasta +0x12; luego +0x0F bit 2
	ld a,e			;4897   ; el ataque: sube 1...
	inc a			;4898   ; uno mas
	ld e,a			;4899
	cp (ix+012h)		;489a   ; llego?
	ret c			;489d
	set 2,(ix+00fh)		;489e   ; si: la fase siguiente
	ld e,(ix+012h)		;48a2   ; el tope
	ld (ix+01fh),000h		;48a5   ; la cuenta a cero
	ret			;48a9
baja:		; baja de uno en uno sin pasar de +0x34; a los +0x21 cuadros, +0x0F bit 3
	ld a,e			;48aa   ; baja 1...
	dec a			;48ab   ; uno menos
	jp m,L_48B8		;48ac   ; por debajo de 0...
	cp (ix+034h)		;48af   ; ...o de +0x34...
	jp c,L_48B8		;48b2
	ld e,a			;48b5   ; bien
	jr L_48BC		;48b6
L_48B8:
	ld a,(ix+034h)		;48b8   ; ...el minimo
	ld e,a			;48bb
L_48BC:
	ld a,b			;48bc   ; los cuadros de la fase
	cp (ix+021h)		;48bd   ; +0x21
	ret c			;48c0
	ld (ix+01fh),000h		;48c1   ; la cuenta a cero
	set 3,(ix+00fh)		;48c5   ; la fase siguiente
	ret			;48c9
sostiene:		; cada +0x22 cuadros uno menos (sin pasar de +0x34), +0x23 veces; luego +0x0F bit 5
	bit 4,(ix+00fh)		;48ca   ; +0x0F bit 4: otra forma
	jp nz,sostiene_2		;48ce
	ld a,b			;48d1   ; cada +0x22 cuadros
	cp (ix+022h)		;48d2
	ret nz			;48d5
	ld a,e			;48d6   ; ...baja 1
	dec a			;48d7   ; uno menos
	jp m,L_48F4		;48d8
	cp (ix+034h)		;48db
	jr c,L_48F4		;48de
	ld e,a			;48e0   ; E = el volumen
	inc (ix+020h)		;48e1   ; una vez mas
	ld a,(ix+020h)		;48e4   ; lee la segunda cuenta de la envolvente
	cp (ix+023h)		;48e7   ; +0x23 veces
	ld (ix+01fh),000h		;48ea   ; la cuenta a cero
	ret nz			;48ee
	set 5,(ix+00fh)		;48ef   ; a la fase final
	ret			;48f3
L_48F4:
	ld a,(ix+034h)		;48f4   ; el minimo
	ld e,a			;48f7
	ret			;48f8
sostiene_2:		; baja +0x22 cada cuadro (sin pasar de +0x34); a los +0x23 cuadros, la fase final
	ld a,(ix+022h)		;48f9   ; de golpe: el volumen menos IX+22, sin pasar de IX+34; a los IX+23 cuadros, la caida final
	ld d,a			;48fc   ; D = lo que baja
	ld a,e			;48fd   ; menos +0x22
	sub d			;48fe   ; el volumen menos D, sin pasar del minimo
	jp c,L_4908		;48ff
	cp (ix+034h)		;4902
	jp nc,L_490B		;4905
L_4908:
	ld a,(ix+034h)		;4908   ; el minimo
L_490B:
	ld e,a			;490b   ; E = el volumen
	ld a,b			;490c   ; a los +0x23 cuadros...
	cp (ix+023h)		;490d
	ret nz			;4910
	set 5,(ix+00fh)		;4911   ; ...la fase final
	ret			;4915
suelta:		; fase final: cuando lo que queda de nota es +0x24 o menos, baja de uno en uno (sin pasar de +0x34)
	ld a,(ix+024h)		;4916   ; la caida: cuando la nota llega a IX+24...
	cp (ix+004h)		;4919   ; lo que queda de nota
	jr nc,L_491F		;491c   ; aun no
	ret			;491e
L_491F:
	ld a,e			;491f   ; baja uno, sin pasar del minimo
	dec a			;4920   ; uno menos
	jp m,L_492B		;4921
	cp (ix+034h)		;4924   ; sin pasar de +0x34
	jr c,L_492B		;4927
	jr L_492E		;4929
L_492B:
	ld a,(ix+034h)		;492b   ; el minimo
L_492E:
	ld e,a			;492e
	ret			;492f
a_suelta:		; +0x0F bit 5: la fase final
	set 5,(ix+00fh)		;4930   ; pone a uno el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4934
deslizamiento:		; +0x3C bit 6: el periodo va hacia el de la nota en +0x3A pasos de +0x39 (bit 7 hacia abajo, bit 5 ya empezado)
	bit 6,(ix+03ch)		;4935   ; +0x3C bit 6: en marcha
	ret z			;4939
	bit 7,(ix+03ch)		;493a   ; bit 7: hacia abajo
	jp nz,desliza_abajo		;493e
	bit 5,(ix+03ch)		;4941   ; bit 5: ya empezado
	jp nz,L_4961		;4945
	ld l,(ix+010h)		;4948   ; el periodo de la nota
	ld h,(ix+011h)		;494b   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;494e   ; +0x3A pasos
L_4951:
	ld d,000h		;4951   ; el periodo mas el paso, B veces
	ld e,(ix+039h)		;4953   ; de +0x39
	add hl,de			;4956   ; suma...
	jp nc,L_495C		;4957   ; si da la vuelta, se deshace
	sbc hl,de		;495a   ; ...no
L_495C:
	djnz L_4951		;495c   ; los pasos
	jp desliza_empieza		;495e
L_4961:
	ld a,(ix+00ah)		;4961   ; el de ahora...
	ld d,(ix+00bh)		;4964   ; lee el periodo (alto)
	sbc a,(ix+039h)		;4967   ; ...menos el paso
	ld e,a			;496a   ; el periodo menos el paso
	jp nc,L_4978		;496b   ; sin pasar de 0...
	ld a,d			;496e   ; sin bajar de 1
	or a			;496f
	jr nz,L_4977		;4970
	ld de,00001h		;4972   ; ...1
	jr L_4978		;4975
L_4977:
	dec d			;4977
L_4978:
	ld (ix+00ah),e		;4978   ; guardado
	ld (ix+00bh),d		;497b   ; guarda el periodo (alto)
	dec (ix+03ah)		;497e   ; un paso menos
	ld a,(ix+03ah)		;4981   ; lee la cuenta del deslizamiento
	or a			;4984
	ret nz			;4985   ; aun quedan
	jp desliza_fin		;4986   ; acabado
desliza_abajo:		; como deslizamiento, al reves
	bit 5,(ix+03ch)		;4989   ; bit 7: al reves, desde el divisor - IX+39 x IX+3A y subiendo IX+39 cada cuadro
	jp nz,desliza_paso		;498d
	ld l,(ix+010h)		;4990   ; el periodo de la nota
	ld h,(ix+011h)		;4993   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;4996   ; +0x3A pasos
L_4999:
	ld d,000h		;4999   ; el periodo menos el paso, B veces
	ld e,(ix+039h)		;499b
	sbc hl,de		;499e   ; resta...
	jp nc,L_49A4		;49a0   ; ...sin pasar de 0
	add hl,de			;49a3
L_49A4:
	djnz L_4999		;49a4   ; los pasos
desliza_empieza:		; el periodo de salida; +0x3C bit 5
	ld (ix+00ah),l		;49a6   ; el de ahora
	ld (ix+00bh),h		;49a9   ; guarda el periodo (alto)
	set 5,(ix+03ch)		;49ac   ; empezado
	ret			;49b0
desliza_paso:		; un paso hacia arriba
	ld l,(ix+00ah)		;49b1   ; el de ahora
	ld h,(ix+00bh)		;49b4   ; lee el periodo (alto)
	ld d,000h		;49b7
	ld e,(ix+039h)		;49b9   ; + el paso
	add hl,de			;49bc
	ld (ix+00ah),l		;49bd   ; guardado
	ld (ix+00bh),h		;49c0   ; guarda el periodo (alto)
	dec (ix+03ah)		;49c3   ; un paso menos
	ld a,(ix+03ah)		;49c6   ; lee la cuenta del deslizamiento
	or a			;49c9
	ret nz			;49ca   ; aun quedan
desliza_fin:		; fuera +0x3C bit 6, el periodo de la nota y los pasos otra vez de +0x3B
	res 6,(ix+03ch)		;49cb   ; parado
	ld e,(ix+010h)		;49cf   ; el periodo de la nota...
	ld d,(ix+011h)		;49d2   ; lee el divisor de la nota (alto)
	ld (ix+00ah),e		;49d5   ; ...el de ahora
	ld (ix+00bh),d		;49d8   ; guarda el periodo (alto)
	ld a,(ix+03bh)		;49db   ; +0x3B...
	ld (ix+03ah),a		;49de   ; ...los pasos
	ret			;49e1
envolvente_2:		; como envolvente, con paso_envolvente_2
	ld a,(0d29ah)		;49e2   ; el canal de turno
	cp 008h		;49e5   ; los del PSG...
	jr nc,L_49EE		;49e7
	bit 2,(ix+00dh)		;49e9   ; ...con envolvente
	ret nz			;49ed
L_49EE:
	call paso_envolvente_2		;49ee   ; sube (0x4897) y baja (0x48AA) como la primera; despues, con decimales
	ld (ix+00ch),e		;49f1   ; el volumen nuevo
	ret			;49f4
paso_envolvente_2:		; +0x0F bit 3 sostiene; bit 2 baja; si no, sube
	ld e,(ix+00ch)		;49f5   ; el volumen de ahora
	inc (ix+01fh)		;49f8   ; un cuadro mas
	ld b,(ix+01fh)		;49fb   ; lee la cuenta de la envolvente
	bit 3,(ix+00fh)		;49fe   ; +0x0F bit 3
	jr nz,L_4A0E		;4a02
	bit 2,(ix+00fh)		;4a04   ; +0x0F bit 2
	jp nz,baja		;4a08
	jp sube		;4a0b   ; si no, sube
L_4A0E:
	bit 3,(ix+030h)		;4a0e   ; +0x30 bit 3: acabada
	ret nz			;4a12
	bit 5,(ix+00fh)		;4a13   ; +0x0F bit 5: sube
	jp nz,sube_fino		;4a17
baja_fino:		; baja con fraccion (+0x37, 4 bits de fraccion) +0x23 cada cuadro, desde el volumen menos +0x38, sin pasar de +0x34; a los +0x22 cuadros sube
	ld a,(ix+023h)		;4a1a   ; el paso
	ld d,a			;4a1d   ; D = el sosten
	bit 5,(ix+030h)		;4a1e   ; +0x30 bit 5: ya empezado
	ld a,(ix+037h)		;4a22   ; la fraccion de ahora
	jr nz,L_4A41		;4a25
	set 5,(ix+030h)		;4a27   ; empieza
	ld a,e			;4a2b   ; el volumen menos +0x38...
	sub (ix+038h)		;4a2c   ; el volumen menos ix+0x38, sin pasar del minimo
	jr c,L_4A36		;4a2f   ; ...sin pasar de +0x34...
	cp (ix+034h)		;4a31
	jr nc,L_4A39		;4a34
L_4A36:
	ld a,(ix+034h)		;4a36   ; ...el minimo
L_4A39:
	ld (ix+020h),a		;4a39   ; +0x20: hasta donde sube luego
	ld a,e			;4a3c   ; el volumen con su fraccion (x 16)
	rlca			;4a3d
	rlca			;4a3e
	rlca			;4a3f
	rlca			;4a40
L_4A41:
	sub d			;4a41   ; menos el paso
	jp c,bajada_minimo		;4a42   ; por debajo de 0
	ld (ix+037h),a		;4a45   ; la fraccion nueva
	rrca			;4a48   ; el volumen entero
	rrca			;4a49
	rrca			;4a4a
	rrca			;4a4b
	and 00fh		;4a4c   ; la parte entera, contra el minimo
	cp (ix+034h)		;4a4e   ; por debajo de +0x34
	jp c,bajada_minimo		;4a51
	ld a,(ix+037h)		;4a54   ; redondea...
	bit 3,a		;4a57
	jr z,L_4A5D		;4a59
	add a,010h		;4a5b   ; ...media unidad arriba
L_4A5D:
	rrca			;4a5d
	rrca			;4a5e
	rrca			;4a5f
	rrca			;4a60
	and 00fh		;4a61   ; E = el volumen
	ld e,a			;4a63   ; el volumen
	cp (ix+034h)		;4a64   ; llego al minimo
	jr nz,fin_bajada		;4a67
en_minimo:		; +0x30 bit 4
	set 4,(ix+030h)		;4a69   ; pone a uno el bit 4 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
fin_bajada:		; a los +0x22 cuadros: a subir (+0x0F bit 5), cuenta a cero
	ld a,b			;4a6d   ; los cuadros
	cp (ix+022h)		;4a6e
	ret nz			;4a71
	set 5,(ix+00fh)		;4a72   ; a subir
	res 5,(ix+030h)		;4a76   ; de nuevas
	ld (ix+01fh),000h		;4a7a   ; la cuenta a cero
	ret			;4a7e
bajada_minimo:		; el minimo, con su fraccion
	ld a,(ix+034h)		;4a7f   ; el minimo...
	rlca			;4a82   ; el minimo con fraccion
	rlca			;4a83
	rlca			;4a84
	rlca			;4a85
	ld (ix+037h),a		;4a86   ; ...x 16
	ld a,(ix+034h)		;4a89
	ld e,a			;4a8c
	jr en_minimo		;4a8d
sube_fino:		; sube con fraccion +0x24 cada cuadro hasta +0x20 (si +0x30 bit 4) o 15; a los +0x22 cuadros, a bajar
	ld a,(ix+024h)		;4a8f   ; el paso
	ld d,a			;4a92   ; D = el paso del final
	bit 5,(ix+030h)		;4a93   ; ya empezado
	ld a,(ix+037h)		;4a97   ; la fraccion de ahora
	jr nz,L_4AB0		;4a9a
	set 5,(ix+030h)		;4a9c   ; empieza
	ld a,e			;4aa0   ; el volumen
	bit 4,(ix+030h)		;4aa1   ; +0x30 bit 4: con tope +0x20
	jr z,L_4AAC		;4aa5
	cp (ix+020h)		;4aa7   ; ya esta arriba
	jr nc,arriba		;4aaa
L_4AAC:
	rlca			;4aac   ; x 16
	rlca			;4aad
	rlca			;4aae
	rlca			;4aaf
L_4AB0:
	add a,d			;4ab0   ; mas el paso
	ld (ix+037h),a		;4ab1   ; la fraccion nueva
	jp c,tope_15		;4ab4   ; se pasa de 15
	bit 3,a		;4ab7   ; redondea
	jr z,L_4ABF		;4ab9
	add a,010h		;4abb
	jr c,tope_15		;4abd
L_4ABF:
	rrca			;4abf   ; el volumen entero
	rrca			;4ac0
	rrca			;4ac1
	rrca			;4ac2
	and 00fh		;4ac3
pon_subida:		; E = el volumen; con tope +0x20 o a los +0x22 cuadros, a bajar
	ld e,a			;4ac5   ; E = el volumen
	bit 4,(ix+030h)		;4ac6   ; con tope?
	jr z,L_4AD1		;4aca
	cp (ix+020h)		;4acc   ; llego al tope
	jr nc,a_bajar		;4acf
L_4AD1:
	ld a,b			;4ad1   ; los cuadros
	cp (ix+022h)		;4ad2
	ret nz			;4ad5
a_bajar:		; +0x0F bit 5 y +0x30 bit 5 fuera, la cuenta a cero
	res 5,(ix+00fh)		;4ad6   ; pone a cero el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 5,(ix+030h)		;4ada   ; pone a cero el bit 5 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld (ix+01fh),000h		;4ade   ; la cuenta de la envolvente = 0x00
	ret			;4ae2
tope_15:		; volumen 15
	ld (ix+037h),0f0h		;4ae3   ; el volumen con decimales de la segunda envolvente = 0xF0
	ld a,00fh		;4ae7
	jr pon_subida		;4ae9
arriba:		; +0x30 bit 3: acabada
	set 3,(ix+030h)		;4aeb   ; pone a uno el bit 3 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr a_bajar		;4aef
cambia_onda:		; +0x0D bit 6: cambia la forma de onda (+0x27/+0x28) segun +0x0D bits 4-5, con la cuenta +0x31 (paso +0x32 en +0x33)
	bit 7,(ix+030h)		;4af1   ; +0x30 bit 7: acabado
	ret nz			;4af5
	bit 7,(ix+00dh)		;4af6   ; +0x0D bit 7: ya empezado
	jr nz,L_4B08		;4afa
	ld (ix+033h),010h		;4afc   ; empieza: +0x33 = 0x10
	res 6,(ix+030h)		;4b00   ; +0x30 bit 6 fuera
	set 7,(ix+00dh)		;4b04   ; empezado
L_4B08:
	ld a,(ix+00dh)		;4b08   ; +0x0D bits 4-5: la forma
	and 030h		;4b0b   ; los bits 4 y 5 de ix+0x0D
	jr z,$+82		;4b0d   ; 0: tabla 0x4B94 hasta la 14
	cp 010h		;4b0f
	jr z,$+90		;4b11   ; 0x10: tabla 0x4B94 hasta la 8
	cp 020h		;4b13
	jr z,$+81		;4b15   ; 0x20: tabla 0x4BB3 hasta la 8
	ld e,(ix+032h)		;4b17   ; 0x30: el paso
	ld a,(ix+033h)		;4b1a   ; la fraccion
	add a,e			;4b1d   ; mas el paso
	jr nc,L_4B24		;4b1e
	set 6,(ix+030h)		;4b20   ; se paso: +0x30 bit 6
L_4B24:
	ld (ix+033h),a		;4b24   ; guardada
	and 0f0h		;4b27   ; la parte entera...
	rrca			;4b29
	rrca			;4b2a
	rrca			;4b2b
	rrca			;4b2c
	bit 6,(ix+030h)		;4b2d   ; se paso?
	jr z,pon_cuenta_onda		;4b31
	bit 4,(ix+031h)		;4b33   ; +0x31 bit 4
	jr z,L_4B41		;4b37
	res 6,(ix+030h)		;4b39   ; sin pasarse
	and 00fh		;4b3d
	jr pon_cuenta_onda		;4b3f
L_4B41:
	add a,010h		;4b41   ; 16 mas
pon_cuenta_onda:		; +0x31 = A, sin pasar de 0x1F
	ld (ix+031h),a		;4b43   ; guarda por donde va la onda que cambia (0-0x1F)
	cp 020h		;4b46   ; menos de 0x20: vale
	ret c			;4b48
	and 01fh		;4b49   ; si no, los 5 bits
	ld (ix+031h),a		;4b4b   ; guarda por donde va la onda que cambia (0-0x1F)
	ret			;4b4e

; ----------------------------------------------------------------------
; DATOS suelto: `ld a,(ix+0x31) / cp 8` (el mismo trozo que en el Vol. 1 y el
;   Vol. 2): ni el trazado ni la ejecucion pasan por aqui
;   0x4b4f..0x4b54  (5 bytes)
DATA_suelto:
	defb 0ddh,07eh,031h,0feh,008h	; 4b4f

; ======================================================================
; CODIGO 0x4b54..0x4b94  (64 bytes)
; ======================================================================


onda_de_tabla:		; DE = 0x4B94; con la cuenta en la ultima, a cero
	ld de,04b94h		;4b54
	jr nz,lee_onda		;4b57   ; no es la ultima
	xor a			;4b59   ; vuelta a la 0
	ld (ix+031h),a		;4b5a
	jr lee_onda		;4b5d
onda_14:		; +0x0D bits 4-5 = 0: tabla 0x4B94, 14 pasos
	ld a,(ix+031h)		;4b5f   ; la cuenta
	cp 00eh		;4b62   ; la 14?
	jr onda_de_tabla		;4b64
onda_b07:		; tabla 0x4BB3, 8 pasos
	ld de,04bb3h		;4b66
	jr onda_8		;4b69
onda_ae8:		; tabla 0x4B94, 8 pasos
	ld de,04b94h		;4b6b
onda_8:		; la cuenta; en la 8, acabado
	ld a,(ix+031h)		;4b6e
	cp 008h		;4b71   ; la 8: acabado
	jr z,onda_acabada		;4b73
lee_onda:		; la cuenta elige un numero de la tabla, y ese numero una direccion de forma de onda (0x4B94 + 2n) a +0x27/+0x28
	add a,e			;4b75   ; tabla + la cuenta
	ld e,a			;4b76
	jr nc,L_4B7A		;4b77
	inc d			;4b79
L_4B7A:
	ld a,(de)			;4b7a   ; el numero...
	add a,a			;4b7b   ; ...x 2
	add a,e			;4b7c
	ld e,a			;4b7d
	jr nc,L_4B81		;4b7e
	inc d			;4b80
L_4B81:
	ld a,(de)			;4b81   ; la direccion de la forma de onda
	ld (ix+027h),a		;4b82   ; +0x27
	inc de			;4b85
	ld a,(de)			;4b86
	ld (ix+028h),a		;4b87   ; +0x28
	ld (ix+030h),000h		;4b8a   ; +0x30 a cero
	ret			;4b8e
onda_acabada:		; +0x30 bit 7
	set 7,(ix+030h)		;4b8f
	ret			;4b93

; ----------------------------------------------------------------------
; DATOS tablas_onda: las tablas de cambio de forma de onda (0x4B94, 0x4BB3) y
;   sus direcciones
;   0x4b94..0x4c4e  (186 bytes)
DATA_tablas_onda:
	defb 000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,002h,002h,002h	; 4b94  ................
	defb 002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,004h,004h,004h,004h,000h	; 4ba4  ................
	defb 001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h,007h,007h,008h,008h	; 4bb4  ................
	defb 009h,009h,00ah,00ah,00bh,00bh,00ch,00ch,00dh,00dh,00eh,00eh,00fh,00fh,001h,003h	; 4bc4  ................
	defb 004h,006h,007h,009h,00ah,00ch,00dh,00fh,010h,012h,013h,015h,016h,018h,019h,01bh	; 4bd4  ................
	defb 01ch,01eh,01fh,001h,002h,004h,005h,007h,008h,00ah,00bh,00dh,00eh,002h,004h,006h	; 4be4  ................
	defb 008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,000h,002h,004h,006h,008h	; 4bf4  ................
	defb 00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh,000h,002h,005h,007h,00ah	; 4c04  ................
	defb 00ch,00fh,011h,014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,00fh,011h	; 4c14  ................
	defb 014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,003h,006h,009h,00ch,00fh	; 4c24  ................
	defb 012h,015h,018h,01bh,01eh,001h,004h,007h,00ah,00dh,010h,013h,016h,019h,01ch,01fh	; 4c34  ................
	defb 002h,005h,008h,00bh,00eh,011h,014h,017h,01ah,01dh	; 4c44  ..........

; ======================================================================
; CODIGO 0x4c4e..0x4cf3  (165 bytes)
; ======================================================================


L_4C4E:
	ld de,0d295h		;4c4e   ; 0xD295: cada cuantos cuadros
	ld a,(de)			;4c51   ; B = cuadros por paso
	ld b,a			;4c52
	inc de			;4c53
	ld a,(de)			;4c54
	ld c,a			;4c55   ; C = pasos
	ld hl,0d297h		;4c56   ; la cuenta de cuadros
	inc (hl)			;4c59   ; uno mas
	ld a,(hl)			;4c5a
	cp b			;4c5b   ; aun no
	ret nz			;4c5c   ; aun no
	ld (hl),000h		;4c5d   ; a cero
	inc hl			;4c5f   ; la cuenta de veces: 0xD298
	inc (hl)			;4c60
	ld a,(hl)			;4c61
	cp c			;4c62   ; todos: se acaba
	ret nz			;4c63   ; aun no
	ld hl,0d281h		;4c64   ; acabado
	res 0,(hl)		;4c67
	xor a			;4c69   ; las dos cuentas a cero
	ld hl,0d297h		;4c6a   ; apunta a la cuenta del fundido (y 0xD298, los pasos dados)
	ld (hl),a			;4c6d
	inc hl			;4c6e
	ld (hl),a			;4c6f
	ld a,(0d041h)		;4c70   ; la musica del canal 0xD041...
	ld e,a			;4c73
	ld a,(0d081h)		;4c74   ; ...y la del 0xD081
	cp e			;4c77
	jr nz,L_4C88		;4c78   ; distintas: no se paran esos dos
	ld ix,0d081h		;4c7a   ; para el 0xD081...
	call acaba_canal		;4c7e   ; acaba el canal: todo a 0
	ld ix,0d0c1h		;4c81   ; ...y el 0xD0C1
	call acaba_canal		;4c85   ; acaba el canal: todo a 0
L_4C88:
	ld de,00040h		;4c88   ; 0x40 bytes por canal
	ld ix,0d001h		;4c8b   ; para el 0xD001...
	call acaba_canal		;4c8f   ; acaba el canal: todo a 0
	add ix,de		;4c92   ; ...el 0xD041
	call acaba_canal		;4c94   ; acaba el canal: todo a 0
	ld ix,0d101h		;4c97   ; el 0xD101...
	call acaba_canal		;4c9b   ; acaba el canal: todo a 0
	add ix,de		;4c9e   ; ...0xD141...
	call acaba_canal		;4ca0   ; acaba el canal: todo a 0
	add ix,de		;4ca3   ; ...0xD181...
	call acaba_canal		;4ca5   ; acaba el canal: todo a 0
	add ix,de		;4ca8   ; ...y 0xD1C1
	call acaba_canal		;4caa   ; acaba el canal: todo a 0
	ld a,(0e05eh)		;4cad
	or a			;4cb0
	ret z			;4cb1
	and 03fh		;4cb2
	ld (0e05dh),a		;4cb4
	jp vuelve_fondo		;4cb7
baja_por_fundido:		; E = el volumen menos 0xD298 (el fundido), o 0
	ld a,(0d041h)		;4cba   ; si los canales 0xD041 y 0xD081 llevan la misma musica...
	ld b,a			;4cbd
	ld a,(0d081h)		;4cbe
	cp b			;4cc1   ; ...distinto del del 3...
	jr z,L_4CCA		;4cc2
	ld a,(0d29ah)		;4cc4   ; ...o el de turno no es el 4 ni el 8: nada
	and 0f3h		;4cc7   ; ...los efectos (canales 3 y 4) no bajan con el fundido
	ret z			;4cc9
L_4CCA:
	bit 2,(ix+00dh)		;4cca   ; +0x0D bit 2: callado
	jr nz,callado		;4cce   ; con envolvente, el volumen a 0
	ld a,(0d298h)		;4cd0   ; la cuenta del fundido
	ld b,a			;4cd3
	ld a,e			;4cd4   ; el volumen menos la cuenta
	sub b			;4cd5
	ld e,000h		;4cd6
	ret m			;4cd8   ; negativo: 0
	ld e,a			;4cd9
	ret			;4cda
callado:		; E = 0
	ld e,000h		;4cdb
	ret			;4cdd
orden:		; 0xD0-0xDF a la tabla corta (0x4FC6); 0xE0-0xFE, la tabla 0x4CF3 por los 5 bits bajos
	cp 0e0h		;4cde   ; menos de 0xE0
	jp c,L_4FC6		;4ce0
	and 01fh		;4ce3   ; los 5 bits
	push hl			;4ce5   ; la partitura se guarda en la pila
	ld hl,04cf3h		;4ce6   ; la tabla de ordenes
	add a,a			;4ce9   ; 2 bytes por orden
L_4CEA:
	ld e,a			;4cea
	ld d,000h		;4ceb
	add hl,de			;4ced
	ld e,(hl)			;4cee   ; la direccion
	inc hl			;4cef
	ld d,(hl)			;4cf0
	ex de,hl			;4cf1   ; a la orden, con el puntero de la partitura en la pila
	jp (hl)			;4cf2   ; salta alli (el destino saca HL de la pila)

; ----------------------------------------------------------------------
; DATOS tabla_ordenes: las ordenes 0xE0-0xFE (31)
;   0x4cf3..0x4d31  (62 bytes)
DATA_tabla_ordenes:
	defb 031h,04dh,047h,04dh,031h,04dh,047h,04dh,064h,04dh,08eh,04dh,0a2h,04dh,0b2h,04dh	; 4cf3  1MGM1MGMdM.M.M.M
	defb 0c4h,04dh,0d5h,04dh,0dch,04dh,0fbh,04dh,04eh,04eh,058h,04eh,07bh,04eh,086h,04eh	; 4d03  .M.M.M.MNNXN{N.N
	defb 08ch,04eh,096h,04eh,0b1h,04eh,0c0h,04eh,0c6h,04eh,0cch,04eh,0d2h,04eh,0dch,04eh	; 4d13  .N.N.N.N.N.N.N.N
	defb 0e7h,04eh,04bh,04fh,056h,04fh,05eh,04fh,078h,04fh,08dh,04fh,090h,04fh	; 4d23  .NKOVO^OxO.O.O

; ======================================================================
; CODIGO 0x4d31..0x4fd6  (677 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  Las ordenes de la partitura (0xD0-0xFE): cada una saca de la pila el puntero de la partitura (HL)  -----
; ----------------------------------------------------------------------
orden_E0_E2:		; 0xE0, 0xE2: tono y ruido (IX+0D bits 0-1) y la duracion fija (IX+13)
	pop hl			;4d31
L_4D32:
	res 7,(ix+00eh)		;4d32   ; pone a cero el bit 7 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4d36   ; la clase: bits 0-1
	and 003h		;4d37
	ld (ix+00dh),a		;4d39   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld b,a			;4d3c
	inc hl			;4d3d   ; la duracion fija
	ld a,(hl)			;4d3e
	ld (ix+013h),a		;4d3f
	ld a,b			;4d42   ; con clase 0, la duracion es de la nota
	or a			;4d43
	ret nz			;4d44
	dec hl			;4d45
	ret			;4d46
orden_E1_E3:		; 0xE1, 0xE3: lo mismo, con el ruido del canal en 0xD29D
	pop hl			;4d47   ; HL en la orden
	ld a,(0d29ah)		;4d48   ; lee el bit del canal que se esta tocando
	cp 001h		;4d4b
	ld a,(0d29dh)		;4d4d   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr nz,L_4D5B		;4d50
	set 0,a		;4d52   ; el ruido de los efectos
	res 1,a		;4d54
	ld (0d29dh),a		;4d56   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4D32		;4d59
L_4D5B:
	set 2,a		;4d5b   ; el ruido de la musica
	res 3,a		;4d5d
	ld (0d29dh),a		;4d5f   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4D32		;4d62
orden_E4:		; 0xE4: el periodo del ruido (0xD29B en el canal 3, 0xD29C en los demas)
	pop hl			;4d64   ; el periodo del ruido
	inc hl			;4d65
	ld a,(hl)			;4d66
	and 01fh		;4d67   ; 5 bits
	ld b,a			;4d69
	ld a,(0d29ah)		;4d6a   ; lee el bit del canal que se esta tocando
	cp 001h		;4d6d
	ld a,b			;4d6f
	jr nz,L_4D80		;4d70
	ld (0d29bh),a		;4d72   ; ...a 0xD29B, con el bit 0 de 0xD29D y sin el 1
	ld a,(0d29dh)		;4d75   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	set 0,a		;4d78   ; se manda
	res 1,a		;4d7a
	ld (0d29dh),a		;4d7c   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4d7f
L_4D80:
	ld (0d29ch),a		;4d80   ; en los demas, a 0xD29C...
	ld a,(0d29dh)		;4d83   ; ...con el bit 2 de 0xD29D y sin el 3
	set 2,a		;4d86
	res 3,a		;4d88
	ld (0d29dh),a		;4d8a   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4d8d
orden_E5:		; 0xE5: la envolvente del PSG: la forma (0xD29E) y su periodo (0xD2A0 y 0xD29F)
	pop hl			;4d8e
	inc hl			;4d8f   ; el byte siguiente
	res 3,(ix+00dh)		;4d90   ; pone a cero el bit 3 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld a,(hl)			;4d94
	ld (0d29eh),a		;4d95   ; guarda la forma de la envolvente del PSG (registro 13)
	ld de,0d29dh		;4d98   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4d9b   ; se manda la forma
	set 5,a		;4d9c
	ld (de),a			;4d9e
	jp L_4DA3		;4d9f
orden_E6:		; 0xE6: el periodo de la envolvente del PSG, dos bytes: el alto (0xD2A0, se manda con 0xD29D bit 6) y sigue como la 0xE7 con el bajo
	pop hl			;4da2
L_4DA3:
	inc hl			;4da3   ; un byte del periodo de la envolvente (0xD2A0)...
	ld a,(hl)			;4da4   ; el byte siguiente
	ld (0d2a0h),a		;4da5   ; guarda el periodo de la envolvente del PSG, alto (registro 12)
	ld de,0d29dh		;4da8   ; ...con el bit 6 de 0xD29D
	ld a,(de)			;4dab   ; se manda el periodo alto
	set 6,a		;4dac
	ld (de),a			;4dae
	jp L_4DB3		;4daf   ; y el otro (0x4DB3)
orden_E7:		; 0xE7: el periodo bajo de la envolvente del PSG (0xD29F, se manda con 0xD29D bit 7) y el canal con envolvente (IX+0D bit 2)
	pop hl			;4db2
L_4DB3:
	inc hl			;4db3
	ld a,(hl)			;4db4   ; el byte siguiente
	ld (0d29fh),a		;4db5   ; guarda el periodo de la envolvente del PSG, bajo (registro 11)
	ld de,0d29dh		;4db8   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4dbb   ; se manda el periodo bajo
	set 7,a		;4dbc
	ld (de),a			;4dbe
	set 2,(ix+00dh)		;4dbf   ; pone a uno el bit 2 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;4dc3
orden_E8:		; 0xE8: sin ruido ni envolvente del PSG
	pop hl			;4dc4
L_4DC5:
	ld de,0d29dh		;4dc5   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4dc8
	and 01fh		;4dc9
	ld (de),a			;4dcb
	ld a,(ix+00dh)		;4dcc   ; IX+0D bits 2-3 a cero
	and 0f3h		;4dcf
	ld (ix+00dh),a		;4dd1
	ret			;4dd4
orden_E9:		; 0xE9: la unidad de duracion (como en el Vol. 1)
	pop hl			;4dd5
	inc hl			;4dd6   ; el tempo
	ld a,(hl)			;4dd7
	ld (ix+014h),a		;4dd8
	ret			;4ddb
orden_EA:		; 0xEA: el volumen (cifra baja) y lo que queda por debajo (cifra alta, IX+36)
	pop hl			;4ddc
	inc hl			;4ddd
	ld a,(hl)			;4dde   ; el nibble alto: con el, ataque
	and 0f0h		;4ddf
	jr z,L_4DF0		;4de1
	rrca			;4de3
	rrca			;4de4
	rrca			;4de5
	rrca			;4de6
	ld (ix+036h),a		;4de7   ; lo que sube en el ataque
	set 0,(ix+030h)		;4dea   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr L_4DF4		;4dee
L_4DF0:
	res 0,(ix+030h)		;4df0   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
L_4DF4:
	ld a,(hl)			;4df4   ; el nibble bajo: el volumen
	and 00fh		;4df5
	ld (ix+015h),a		;4df7
	ret			;4dfa
orden_EB:		; 0xEB: la primera envolvente: ataque, paso, cuanto baja y la caida final
	pop hl			;4dfb
	inc hl			;4dfc   ; el byte siguiente
	ld a,(ix+00fh)		;4dfd   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4e00
	ld (ix+00fh),a		;4e02   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4e05   ; el ataque, nibble alto
	and 0f0h		;4e06
	rrca			;4e08
	rrca			;4e09
	rrca			;4e0a
	rrca			;4e0b
	cp 008h		;4e0c   ; 8 o mas: subiendo
	jp nc,L_4E15		;4e0e
	set 2,(ix+00fh)		;4e11   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4E15:
	res 3,a		;4e15   ; los 3 bits + 1
	inc a			;4e17
	bit 2,(ix+00fh)		;4e18   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4E23		;4e1c
	set 1,(ix+00fh)		;4e1f   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4E23:
	ld (ix+021h),a		;4e23
	ld a,(hl)			;4e26   ; la caida, nibble bajo
	and 00fh		;4e27
	cp 008h		;4e29
	jp c,L_4E32		;4e2b
	set 4,(ix+00fh)		;4e2e   ; pone a uno el bit 4 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4E32:
	res 3,a		;4e32   ; los 3 bits + 1
	inc a			;4e34
	ld (ix+022h),a		;4e35
	inc hl			;4e38
	ld a,(hl)			;4e39   ; el sosten y el final
	and 0f0h		;4e3a
	rrca			;4e3c
	rrca			;4e3d
	rrca			;4e3e
	rrca			;4e3f
	ld (ix+023h),a		;4e40
	ld a,(hl)			;4e43
	and 00fh		;4e44
	ld (ix+024h),a		;4e46
	set 0,(ix+00fh)		;4e49   ; pone a uno el bit 0 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4e4d
orden_EC:		; 0xEC: sin envolvente
	pop hl			;4e4e
	ld a,(ix+00fh)		;4e4f   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4e52
	ld (ix+00fh),a		;4e54   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4e57
orden_ED:		; 0xED: el volumen de arranque (cifra baja) y cuanto baja (alta, IX+35)
	pop hl			;4e58
	inc hl			;4e59
	ld a,(hl)			;4e5a
	and 0f0h		;4e5b
	rrca			;4e5d
	rrca			;4e5e
	rrca			;4e5f
	rrca			;4e60
	jp z,L_4E72		;4e61
	ld (ix+035h),a		;4e64   ; con el, el bit 0 de ix+0x30
	ld a,(hl)			;4e67   ; el bajo: ix+0x25
	and 00fh		;4e68
	ld (ix+025h),a		;4e6a
	set 0,(ix+030h)		;4e6d   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ret			;4e71
L_4E72:
	res 0,(ix+030h)		;4e72   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld a,(hl)			;4e76
	ld (ix+025h),a		;4e77
	ret			;4e7a
orden_EE:		; 0xEE: lo que se suma al periodo (IX+26), con IX+0E bit 1
	pop hl			;4e7b
	inc hl			;4e7c   ; el byte siguiente
	ld a,(hl)			;4e7d   ; lo que se suma
	ld (ix+026h),a		;4e7e   ; a IX+26
	set 1,(ix+00eh)		;4e81   ; pone a uno el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4e85
orden_EF:		; 0xEF: sin sumar
	pop hl			;4e86
	res 1,(ix+00eh)		;4e87   ; pone a cero el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4e8b
orden_F0:		; 0xF0: sin vibrato
	pop hl			;4e8c
	ld a,(ix+00eh)		;4e8d   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	and 0e2h		;4e90
	ld (ix+00eh),a		;4e92   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4e95
orden_F1:		; 0xF1: el vibrato: el paso (cifra alta) y cuanto mueve (baja)
	pop hl			;4e96
	inc hl			;4e97
	ld a,(ix+00eh)		;4e98   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 014h		;4e9b
	ld (ix+00eh),a		;4e9d   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4ea0   ; la amplitud, nibble bajo
	and 00fh		;4ea1
	ld (ix+01ch),a		;4ea3
	ld a,(hl)			;4ea6   ; la velocidad, nibble alto
	and 0f0h		;4ea7
	rrca			;4ea9
	rrca			;4eaa
	rrca			;4eab
	rrca			;4eac
	ld (ix+01bh),a		;4ead
	ret			;4eb0
orden_F2:		; 0xF2: la espera del vibrato
	pop hl			;4eb1
	inc hl			;4eb2
	ld a,(hl)			;4eb3   ; el retardo
	ld (ix+01ah),a		;4eb4
	ld a,(ix+00eh)		;4eb7   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 00ch		;4eba
	ld (ix+00eh),a		;4ebc   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4ebf
orden_F3:		; 0xF3: IX+0E bit 3 a cero
	pop hl			;4ec0
	res 3,(ix+00eh)		;4ec1   ; pone a cero el bit 3 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4ec5
orden_F4:		; 0xF4: marca IX+0E bit 6 (como en Nemesis 3: el volumen restado)
	pop hl			;4ec6
	set 6,(ix+00eh)		;4ec7
	ret			;4ecb
orden_F5:		; 0xF5: marca IX+0E bit 5
	pop hl			;4ecc
	set 5,(ix+00eh)		;4ecd
	ret			;4ed1
orden_F6:		; 0xF6: quita lo de la 0xF4 y la 0xF5 (IX+0E bits 5 y 6), como en Nemesis 3
	pop hl			;4ed2
	ld a,(ix+00eh)		;4ed3
	and 09fh		;4ed6
	ld (ix+00eh),a		;4ed8
	ret			;4edb
orden_F7:		; 0xF7: IX+0E bit 7 y el byte siguiente a IX+2F: lo que se resta al volumen, como en Nemesis 3
	pop hl			;4edc
	set 7,(ix+00eh)		;4edd   ; IX+0E bit 7: restar al volumen
	inc hl			;4ee1
	ld a,(hl)			;4ee2   ; el byte siguiente de la partitura...
	ld (ix+02fh),a		;4ee3   ; ...a IX+2F: cuanto se resta
	ret			;4ee6
orden_F8:		; 0xF8: la forma de onda del SCC (tabla 0x5C35); con el bit 7, la onda que cambia y su velocidad
	pop hl			;4ee7
	inc hl			;4ee8
	ld a,(hl)			;4ee9
	bit 7,a		;4eea
	jr nz,L_4F11		;4eec
	set 7,(ix+00fh)		;4eee   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 7,(ix+00dh)		;4ef2   ; pone a cero el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 6,(ix+00dh)		;4ef6   ; pone a cero el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4efa   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
L_4EFE:
	ld de,05c35h		;4efe   ; la entrada A de la tabla de 0x5C35 (2 bytes)
	add a,a			;4f01   ; 2 bytes por forma
	add a,e			;4f02
	ld e,a			;4f03
	jr nc,L_4F07		;4f04
	inc d			;4f06
L_4F07:
	ld a,(de)			;4f07   ; la direccion de la forma de onda
	ld (ix+027h),a		;4f08
	inc de			;4f0b
	ld a,(de)			;4f0c
	ld (ix+028h),a		;4f0d   ; guarda la forma de onda del SCC (alta)
	ret			;4f10
L_4F11:
	set 7,(ix+00fh)		;4f11   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	set 6,(ix+00dh)		;4f15   ; pone a uno el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 7,(ix+00dh)		;4f19   ; pone a uno el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4f1d   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ld a,(hl)			;4f21
	and 07fh		;4f22
	call L_4EFE		;4f24   ; la entrada A de la tabla de 0x5C35 (2 bytes)
	inc hl			;4f27
	ld a,(hl)			;4f28
	bit 7,a		;4f29
	jr nz,L_4F33		;4f2b
	res 4,(ix+00dh)		;4f2d   ; pone a cero el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4F37		;4f31
L_4F33:
	set 4,(ix+00dh)		;4f33   ; pone a uno el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4F37:
	bit 6,a		;4f37   ; el bit 6: el bit 5 de ix+0x0D
	jr nz,L_4F41		;4f39
	res 5,(ix+00dh)		;4f3b   ; pone a cero el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4F45		;4f3f
L_4F41:
	set 5,(ix+00dh)		;4f41   ; pone a uno el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4F45:
	and 03fh		;4f45
	ld (ix+032h),a		;4f47
	ret			;4f4a
orden_F9:		; 0xF9: salta y guarda la vuelta (IX+7/8) (como en el Vol. 1)
	pop hl			;4f4b
	call L_4F6A		;4f4c   ; salta_partitura: HL = la direccion de detras - 1
	ld (ix+007h),e		;4f4f
	ld (ix+008h),d		;4f52
	ret			;4f55
orden_FA:		; 0xFA: vuelve alli
	pop hl			;4f56
	ld l,(ix+007h)		;4f57
	ld h,(ix+008h)		;4f5a
	ret			;4f5d
orden_FB:		; 0xFB: repite: las veces y la direccion (cuenta en IX+5)
	pop hl			;4f5e
	inc hl			;4f5f   ; el byte siguiente: cuantas vueltas
	ld a,(ix+005h)		;4f60
	inc a			;4f63   ; una vuelta mas
	cp (hl)			;4f64
	jr z,L_4F71		;4f65   ; ya estan todas: sigue
	ld (ix+005h),a		;4f67
L_4F6A:
	inc hl			;4f6a   ; la direccion de la vuelta (2 bytes)...
	ld e,(hl)			;4f6b
	inc hl			;4f6c
	ld d,(hl)			;4f6d
	ex de,hl			;4f6e   ; ...a HL, uno antes (se suma al leer)
	dec hl			;4f6f
	ret			;4f70
L_4F71:
	inc hl			;4f71
	inc hl			;4f72
	ld (ix+005h),000h		;4f73
	ret			;4f77
orden_FC:		; 0xFC: otro bucle (cuenta en IX+6)
	pop hl			;4f78
	inc hl			;4f79
	ld a,(ix+006h)		;4f7a
	inc a			;4f7d   ; una vuelta mas
	cp (hl)			;4f7e
	jr z,L_4F86		;4f7f   ; ya estan todas: sigue detras
	ld (ix+006h),a		;4f81
	jr L_4F6A		;4f84
L_4F86:
	inc hl			;4f86   ; sigue detras de la direccion
	inc hl			;4f87
	ld (ix+006h),000h		;4f88
	ret			;4f8c
orden_FD:		; 0xFD: salta
	pop hl			;4f8d
	jr L_4F6A		;4f8e
orden_FE:		; 0xFE: el modo del canal; al pasar al 1 guarda IX+0E/0F y al salir los devuelve
	pop hl			;4f90
	inc hl			;4f91   ; el byte siguiente: la clase
	ld b,(ix+009h)		;4f92
	ld a,(hl)			;4f95
	ld (ix+009h),a		;4f96
	cp 001h		;4f99   ; a la clase 1: se guardan las banderas
	ld a,b			;4f9b
	jp z,L_4FB6		;4f9c
	cp 001h		;4f9f   ; de la clase 1: se devuelven
	ret nz			;4fa1
	ld a,(ix+00eh)		;4fa2   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+02ah),a		;4fa5
	ld a,(ix+00fh)		;4fa8   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld (ix+02bh),a		;4fab
	xor a			;4fae   ; los efectos a 0
	ld (ix+00eh),a		;4faf   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+00fh),a		;4fb2   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4fb5
L_4FB6:
	cp 001h		;4fb6
	ret z			;4fb8
	ld a,(ix+02ah)		;4fb9
	ld (ix+00eh),a		;4fbc   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(ix+02bh)		;4fbf
	ld (ix+00fh),a		;4fc2   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4fc5
L_4FC6:
	and 00fh		;4fc6   ; el numero de la orden
	push hl			;4fc8
	ld hl,04fd6h		;4fc9   ; su manejador
	add a,a			;4fcc   ; x 2: su palabra
	ld e,a			;4fcd
	ld d,000h		;4fce
	add hl,de			;4fd0
	ld e,(hl)			;4fd1
	inc hl			;4fd2
	ld d,(hl)			;4fd3
	ex de,hl			;4fd4   ; HL = el destino
	jp (hl)			;4fd5   ; la orden

; ----------------------------------------------------------------------
; DATOS tabla_ordenes_D0: las ordenes 0xD0-0xDF (16): la rutina de cada una,
;   que 0x4FC6 toma con (orden and 0x0F) x 2
;   0x4fd6..0x4ff6  (32 bytes)
DATA_tabla_ordenes_D0:
	defw 04ff6h,04ff6h,04ff6h,04ff6h,04ff6h,04ff6h,05001h,0501ch	; 4fd6
	defw 05033h,0503dh,0503fh,05041h,05048h,0504eh,05131h,05131h	; 4fe6

; ======================================================================
; CODIGO 0x4ff6..0x5207  (529 bytes)
; ======================================================================


orden_D0_D5:		; 0xD0-0xD5: la octava (y su copia en IX+29)
	pop hl			;4ff6
	ld a,(hl)			;4ff7   ; el nibble bajo de la orden: la octava
	and 00fh		;4ff8
	ld (ix+016h),a		;4ffa
	ld (ix+029h),a		;4ffd   ; guarda la octava, para elegir el guion de bateria
	ret			;5000
orden_D6:		; 0xD6: el deslizamiento: IX+39 el paso, IX+3A los cuadros
	pop hl			;5001
	ld a,(ix+03ch)		;5002   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 050h		;5005
	ld (ix+03ch),a		;5007   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	res 7,(ix+03ch)		;500a   ; pone a cero el bit 7 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;500e
	ld a,(hl)			;500f
	ld (ix+039h),a		;5010
	inc hl			;5013
	ld a,(hl)			;5014
	ld (ix+03ah),a		;5015   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;5018   ; guarda los cuadros del deslizamiento
	ret			;501b
orden_D7:		; 0xD7: lo mismo hacia el otro lado (IX+3C bit 7)
	pop hl			;501c   ; HL en la orden
	ld a,(ix+03ch)		;501d   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 0d0h		;5020
	ld (ix+03ch),a		;5022   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;5025   ; el paso del deslizamiento
	ld a,(hl)			;5026
	ld (ix+039h),a		;5027
	inc hl			;502a
	ld a,(hl)			;502b   ; cuantos pasos
	ld (ix+03ah),a		;502c   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;502f   ; guarda los cuadros del deslizamiento
	ret			;5032
orden_D8:		; 0xD8: sin deslizamiento
	pop hl			;5033
	ld a,(ix+03ch)		;5034   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	and 00fh		;5037   ; sin las banderas de deslizamiento
	ld (ix+03ch),a		;5039   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ret			;503c
orden_D9:		; 0xD9: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;503d
	ret			;503e
orden_DA:		; 0xDA: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;503f
	ret			;5040
orden_DB:		; 0xDB: el volumen minimo
	pop hl			;5041
	inc hl			;5042
	ld a,(hl)			;5043   ; el volumen minimo
	ld (ix+034h),a		;5044
	ret			;5047
orden_DC:		; 0xDC: sin volumen minimo
	pop hl			;5048
	xor a			;5049
	ld (ix+034h),a		;504a
	ret			;504d
orden_DD:		; 0xDD: la segunda envolvente: ataque y paso de la cifra alta y baja; las bajadas del byte siguiente, en dieciseisavos (divididas por IX+22)
	pop hl			;504e
	inc hl			;504f   ; el byte siguiente
	ld a,(ix+00fh)		;5050   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;5053
	ld (ix+00fh),a		;5055   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;5058   ; el ataque
	and 0f0h		;5059
	rrca			;505b
	rrca			;505c
	rrca			;505d
	rrca			;505e
	cp 008h		;505f   ; 8 o mas: subiendo
	jp nc,L_5068		;5061
	set 2,(ix+00fh)		;5064   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_5068:
	res 3,a		;5068   ; los 3 bits + 1
	inc a			;506a
	bit 2,(ix+00fh)		;506b   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_5076		;506f
	set 1,(ix+00fh)		;5072   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_5076:
	ld (ix+021h),a		;5076
	ld a,(hl)			;5079   ; la caida
	and 00fh		;507a
	ld (ix+022h),a		;507c
	inc hl			;507f
	ld a,(hl)			;5080   ; el sosten y el final
	and 0f0h		;5081
	rrca			;5083
	rrca			;5084
	rrca			;5085
	rrca			;5086
	ld (ix+023h),a		;5087
	ld a,(hl)			;508a
	and 00fh		;508b
	ld (ix+024h),a		;508d
	ld b,a			;5090
	ld a,(ix+023h)		;5091
	sub b			;5094   ; lo que baja entre el sosten y el final
	ld (ix+038h),a		;5095
	ld e,000h		;5098   ; D:E = el sosten / la caida, con fraccion
	ld d,000h		;509a
	ld b,(ix+022h)		;509c
	ld a,(ix+023h)		;509f
L_50A2:
	sub b			;50a2   ; la parte entera
	jr c,L_50AE		;50a3
	inc d			;50a5
	ld (ix+023h),a		;50a6
	or a			;50a9
	jr z,L_50CB		;50aa
	jr L_50A2		;50ac
L_50AE:
	ld a,b			;50ae   ; la fraccion, de 16 en 16
	ld b,(ix+023h)		;50af
	sub b			;50b2
	rlca			;50b3
	rlca			;50b4
	rlca			;50b5
	rlca			;50b6
	and 0f0h		;50b7
	ld (ix+023h),a		;50b9
	ld b,(ix+022h)		;50bc
divide_bajada_1:		; orden 0xDD: E = cuantas veces cabe B (IX+22) en A, restando; lo que queda, en IX+23
	sub b			;50bf   ; resta una vez
	jr c,L_50CB		;50c0   ; no cabe: acabado
	inc e			;50c2   ; una mas
	ld (ix+023h),a		;50c3   ; lo que queda, en IX+23
	or a			;50c6   ; exacto?
	jr z,L_50CB		;50c7   ; si: acabado
	jr divide_bajada_1		;50c9   ; otra vuelta
L_50CB:
	ld a,e			;50cb   ; la fraccion (complemento)
	or a			;50cc
	jr z,L_50D2		;50cd
	cpl			;50cf
	and 00fh		;50d0
L_50D2:
	ld (ix+023h),a		;50d2
	ld a,d			;50d5   ; la parte entera en el nibble alto
	rlca			;50d6
	rlca			;50d7
	rlca			;50d8
	rlca			;50d9
	and 0f0h		;50da
	or (ix+023h)		;50dc
	ld (ix+023h),a		;50df
	ld e,000h		;50e2   ; lo mismo con el final
	ld d,000h		;50e4
	ld b,(ix+022h)		;50e6
	ld a,(ix+024h)		;50e9
L_50EC:
	sub b			;50ec   ; la parte entera
	jr c,L_50F8		;50ed
	inc d			;50ef
	ld (ix+024h),a		;50f0
	or a			;50f3
	jr z,L_5115		;50f4
	jr L_50EC		;50f6
L_50F8:
	ld a,b			;50f8   ; la fraccion
	ld b,(ix+024h)		;50f9
	sub b			;50fc
	rlca			;50fd
	rlca			;50fe
	rlca			;50ff
	rlca			;5100
	and 0f0h		;5101
	ld (ix+024h),a		;5103
	ld b,(ix+022h)		;5106
divide_bajada_2:		; lo mismo con la segunda bajada: E veces, lo que queda en IX+24
	sub b			;5109   ; resta una vez
	jr c,L_5115		;510a   ; no cabe: acabado
	inc e			;510c   ; una mas
	ld (ix+024h),a		;510d   ; lo que queda, en IX+24
	or a			;5110   ; exacto?
	jr z,L_5115		;5111   ; si: acabado
	jr divide_bajada_2		;5113   ; otra vuelta
L_5115:
	ld a,e			;5115   ; la fraccion (complemento)
	or a			;5116
	jr z,L_511C		;5117
	cpl			;5119
	and 00fh		;511a
L_511C:
	ld (ix+024h),a		;511c
	ld a,d			;511f   ; la parte entera en el nibble alto
	rlca			;5120
	rlca			;5121
	rlca			;5122
	rlca			;5123
	and 0f0h		;5124
	or (ix+024h)		;5126
	ld (ix+024h),a		;5129
	set 6,(ix+00fh)		;512c   ; pone a uno el bit 6 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;5130
orden_DE_DF:		; 0xDE, 0xDF: nada (pop hl / ret); en Nemesis 3 la 0xDE tampoco, pero la 0xDF si hace algo
	pop hl			;5131
	ret			;5132
salida:		; la salida de un cuadro: los tres canales del PSG (0x513A) y el SCC (0x5213)
	call salida_psg		;5133   ; la del PSG
	call registros_scc		;5136   ; la del SCC
	ret			;5139

; ----------------------------------------------------------------------
; -----  La salida al PSG de los canales 1-3: en esta imagen SI se llama (cada cuadro, antes de la del SCC)  -----
; ----------------------------------------------------------------------
salida_psg:		; los tres canales del PSG por WRTPSG: periodos y volumenes, el ruido, la envolvente y el mezclador
	call psg_tres_canales		;513a   ; periodos y volumenes
	call psg_ruido		;513d   ; el ruido
	call psg_envolvente		;5140   ; la envolvente
	call psg_mezclador		;5143   ; el mezclador
	ret			;5146
psg_tres_canales:		; los registros 0-5 y 8-10 desde +0x0A, +0x0B y +0x0C de cada canal
	ld b,000h		;5147   ; registro 0...
	ld c,008h		;5149   ; ...y el volumen en el 8
	ld hl,0d00bh		;514b   ; el canal 1
	call psg_un_canal		;514e   ; el periodo bajo
	ld hl,0d04bh		;5151   ; el 2
	call psg_un_canal		;5154   ; el periodo bajo
	ld hl,0d08bh		;5157   ; el 3
	call psg_un_canal		;515a   ; el periodo bajo
	ret			;515d
psg_un_canal:		; el periodo (registros B y B+1) y el volumen (registro C); el volumen no va si +0x0D bit 3 (envolvente ya puesta), y con el bit 2 lo marca
	ld e,(hl)			;515e   ; periodo bajo
	ld a,b			;515f
	call 00093h		;5160   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;5163
	inc b			;5164
	ld e,(hl)			;5165   ; periodo alto
	ld a,b			;5166
	call 00093h		;5167   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;516a
	ld e,(hl)			;516b   ; el volumen
	ld a,c			;516c
	inc b			;516d
	inc c			;516e
	inc hl			;516f
	bit 3,(hl)		;5170   ; con la envolvente ya puesta, nada
	ret nz			;5172   ; ...no se escribe
	call 00093h		;5173   ; BIOS WRTPSG - Writes data to PSG-register | el volumen
	bit 2,(hl)		;5176   ; con envolvente...
	ret z			;5178
	set 3,(hl)		;5179   ; ...queda puesta
	ret			;517b
psg_ruido:		; el periodo del ruido al registro 6: 0xD29B (0xD29D bit 0) o 0xD29C (bit 2)
	ld hl,0d29dh		;517c   ; que hay que mandar
	bit 0,(hl)		;517f   ; el de 0xD29B?
	jr z,L_5191		;5181
	res 0,(hl)		;5183   ; atendido; pasa al bit 1
	set 1,(hl)		;5185
	ld a,(0d29bh)		;5187   ; 0xD29B
	ld e,a			;518a
	ld a,006h		;518b   ; registro 6
	call 00093h		;518d   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;5190
L_5191:
	bit 1,(hl)		;5191   ; con el bit 1 puesto, el otro no
	ret nz			;5193
	bit 2,(hl)		;5194   ; el de 0xD29C?
	ret z			;5196
	res 2,(hl)		;5197   ; ...pasa al 3...
	set 3,(hl)		;5199
	ld a,(0d29ch)		;519b   ; 0xD29C
	ld e,a			;519e
	ld a,006h		;519f   ; registro 6
	call 00093h		;51a1   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;51a4
psg_envolvente:		; registros 11 (0xD29F, bit 7 de 0xD29D), 12 (0xD2A0, bit 6) y 13 (0xD29E, bit 5)
	ld hl,0d29dh		;51a5   ; la envolvente del PSG: bit 7?
	bit 7,(hl)		;51a8   ; el bajo?
	ret z			;51aa
	res 7,(hl)		;51ab
	ld a,(0d29fh)		;51ad   ; el periodo bajo (0xD29F)...
	ld e,a			;51b0
	ld a,00bh		;51b1   ; registro 11
	call 00093h		;51b3   ; BIOS WRTPSG - Writes data to PSG-register
	bit 6,(hl)		;51b6   ; el alto?
	ret z			;51b8
	res 6,(hl)		;51b9
	ld a,(0d2a0h)		;51bb   ; ...el alto (0xD2A0) al 12
	ld e,a			;51be
	ld a,00ch		;51bf   ; registro 12
	call 00093h		;51c1   ; BIOS WRTPSG - Writes data to PSG-register
	bit 5,(hl)		;51c4   ; la forma?
	ret z			;51c6
	res 5,(hl)		;51c7
	ld a,(0d29eh)		;51c9   ; ...la forma (0xD29E) al 13
	ld e,a			;51cc
	ld a,00dh		;51cd   ; registro 13
	call 00093h		;51cf   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;51d2
psg_mezclador:		; el registro 7 con la clase de cada canal (+0x0D bits 0-1) por las tablas de 0x5207; copia en 0xD299
	ld hl,0d00eh		;51d3   ; la clase del canal 1
	ld a,(hl)			;51d6
	ld hl,05207h		;51d7   ; su tabla
	call suma_clase		;51da
	ld b,(hl)			;51dd   ; B
	ld hl,0d04eh		;51de   ; la del 2
	ld a,(hl)			;51e1
	ld hl,0520bh		;51e2
	call suma_clase		;51e5
	ld c,(hl)			;51e8   ; C
	ld hl,0d08eh		;51e9   ; la del 3
	ld a,(hl)			;51ec
	ld hl,0520fh		;51ed
	call suma_clase		;51f0
	ld a,(hl)			;51f3   ; los tres juntos
	or b			;51f4   ; todos juntos
	or c			;51f5
L_51F6:
	ld e,a			;51f6   ; en E
	ld (0d299h),a		;51f7   ; la copia
	ld a,007h		;51fa   ; registro 7
	call 00093h		;51fc   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;51ff
suma_clase:		; HL + (A and 3)
	and 003h		;5200   ; IX+0D & 3...
	ld e,a			;5202
	ld d,000h		;5203
	add hl,de			;5205   ; ...en la tabla HL
	ret			;5206

; ----------------------------------------------------------------------
; DATOS mezclador_por_clase: el registro 7 por clase (un bit a 1 apaga: 0
;   nada, 1 solo ruido, 2 solo tono, 3 los dos; el bit 7, el puerto B de
;   salida), 4 bytes por canal: 0x89 0x81 0x88 0x80 / 0x92 0x82 0x90 0x80 /
;   0xA4 0x84 0xA0 0x80
;   0x5207..0x5213  (12 bytes)
DATA_mezclador_por_clase:
	defb 089h,081h,088h,080h	; 5207
	defb 092h,082h,090h,080h	; 520b
	defb 0a4h,084h,0a0h,080h	; 520f

; ======================================================================
; CODIGO 0x5213..0x5559  (838 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La salida al SCC: copia de sus 16 registros (0xD2A3-0xD2B2) y, de cada uno, una marca de si cambio (0xD2A1-0xD2A2)  -----
; -----  La salida al SCC: copia de sus registros y, de cada uno, una marca de si cambio  -----
; ----------------------------------------------------------------------
registros_scc:		; al SCC: marca los periodos y volumenes que cambian, los canales que suenan, los registros marcados y las ondas nuevas
	call marca_cambios		;5213   ; los periodos y volumenes que cambian
	call canales_que_suenan		;5216   ; los canales que suenan (0xB8AF)
	call escribe_marcados		;5219   ; los registros marcados, al SCC
	call ondas_nuevas		;521c   ; las ondas nuevas
	ret			;521f
marca_cambios:		; de cada canal del SCC (0xD0C1, 0xD101, 0xD141, 0xD181, 0xD1C1) el periodo (+0x0A, +0x0B) y el volumen (+0x0C) contra la copia: si cambia, copia nueva y su marca (0xD2A1 bits 0-7 y 0xD2A2 bits 0-1 los periodos; 0xD2A2 bits 2-6 los volumenes)
	ld ix,0d2a1h		;5220   ; las marcas
	ld bc,0d2adh		;5224   ; las copias de los volumenes
	ld de,0d2a3h		;5227   ; las copias de los periodos
	ld hl,0d0cbh		;522a   ; el canal 1 del SCC (0xD0C1): su periodo, bajo
	ld a,(de)			;522d   ; la copia
	res 0,(ix+000h)		;522e   ; sin marca...
	cp (hl)			;5232   ; igual?
	jr z,L_523B		;5233
	set 0,(ix+000h)		;5235   ; no: la marca...
	ld a,(hl)			;5239   ; ...y la copia nueva
	ld (de),a			;523a
L_523B:
	inc de			;523b   ; el periodo, alto
	inc hl			;523c
	ld a,(de)			;523d
	res 1,(ix+000h)		;523e   ; sin marca
	cp (hl)			;5242   ; igual?
	jr z,L_524B		;5243
	set 1,(ix+000h)		;5245   ; no: marca y copia
	ld a,(hl)			;5249
	ld (de),a			;524a
L_524B:
	inc de			;524b   ; el volumen
	inc hl			;524c
	res 2,(ix+001h)		;524d   ; sin marca (0xD2A2 bit 2)
	ld a,(bc)			;5251   ; la copia del volumen: igual?
	cp (hl)			;5252
	jr z,L_525B		;5253
	set 2,(ix+001h)		;5255   ; no: marca y copia
	ld a,(hl)			;5259
	ld (bc),a			;525a
L_525B:
	inc bc			;525b   ; el canal 2 (0xD101): igual, con los bits 2-3 y el 3 de 0xD2A2
	ld hl,0d10bh		;525c
	ld a,(de)			;525f
	res 2,(ix+000h)		;5260   ; igual?
	cp (hl)			;5264
	jr z,L_526D		;5265
	set 2,(ix+000h)		;5267   ; no: marca y copia
	ld a,(hl)			;526b
	ld (de),a			;526c
L_526D:
	inc de			;526d   ; el siguiente
	inc hl			;526e
	ld a,(de)			;526f   ; el periodo alto del canal 5: distinto de la copia?
	res 3,(ix+000h)		;5270   ; igual?
	cp (hl)			;5274
	jr z,L_527D		;5275
	set 3,(ix+000h)		;5277   ; si: la marca (0xD2A1 bit 3)...
	ld a,(hl)			;527b   ; ...y la copia nueva
	ld (de),a			;527c
L_527D:
	inc de			;527d   ; el siguiente
	inc hl			;527e
	res 3,(ix+001h)		;527f   ; el volumen: 0xD2A2 bit 3
	ld a,(bc)			;5283   ; distinto?
	cp (hl)			;5284
	jr z,L_528D		;5285
	set 3,(ix+001h)		;5287   ; no: marca y copia
	ld a,(hl)			;528b   ; la copia nueva
	ld (bc),a			;528c
L_528D:
	inc bc			;528d   ; el canal 3 (0xD141): bits 4-5 y el 4 de 0xD2A2
	ld hl,0d14bh		;528e
	ld a,(de)			;5291
	res 4,(ix+000h)		;5292   ; igual?
	cp (hl)			;5296
	jr z,L_529F		;5297
	set 4,(ix+000h)		;5299   ; no: marca y copia
	ld a,(hl)			;529d
	ld (de),a			;529e
L_529F:
	inc de			;529f
	inc hl			;52a0
	ld a,(de)			;52a1   ; el periodo alto del canal 6: distinto?
	res 5,(ix+000h)		;52a2
	cp (hl)			;52a6
	jr z,L_52AF		;52a7
	set 5,(ix+000h)		;52a9   ; la marca (0xD2A1 bit 5)...
	ld a,(hl)			;52ad   ; ...y la copia nueva
	ld (de),a			;52ae
L_52AF:
	inc de			;52af
	inc hl			;52b0
	res 4,(ix+001h)		;52b1   ; el volumen: 0xD2A2 bit 4
	ld a,(bc)			;52b5   ; distinto?
	cp (hl)			;52b6
	jr z,L_52BF		;52b7
	set 4,(ix+001h)		;52b9
	ld a,(hl)			;52bd   ; la copia nueva
	ld (bc),a			;52be
L_52BF:
	inc bc			;52bf   ; el canal 4 (0xD181): bits 6-7 y el 5 de 0xD2A2
	ld hl,0d18bh		;52c0
	ld a,(de)			;52c3
	res 6,(ix+000h)		;52c4   ; igual?
	cp (hl)			;52c8
	jr z,L_52D1		;52c9
	set 6,(ix+000h)		;52cb   ; no: marca y copia
	ld a,(hl)			;52cf
	ld (de),a			;52d0
L_52D1:
	inc de			;52d1
	inc hl			;52d2
	ld a,(de)			;52d3   ; el periodo alto del canal 7: distinto?
	res 7,(ix+000h)		;52d4
	cp (hl)			;52d8
	jr z,L_52E1		;52d9
	set 7,(ix+000h)		;52db   ; la marca (0xD2A1 bit 7)...
	ld a,(hl)			;52df   ; ...y la copia nueva
	ld (de),a			;52e0
L_52E1:
	inc de			;52e1
	inc hl			;52e2
	res 5,(ix+001h)		;52e3   ; el volumen: 0xD2A2 bit 5
	ld a,(bc)			;52e7   ; distinto?
	cp (hl)			;52e8
	jr z,L_52F1		;52e9
	set 5,(ix+001h)		;52eb
	ld a,(hl)			;52ef   ; la copia nueva
	ld (bc),a			;52f0
L_52F1:
	inc bc			;52f1   ; el canal 5 (0xD1C1): 0xD2A2 bits 0-1 y el 6
	ld hl,0d1cbh		;52f2
	ld a,(de)			;52f5
	res 0,(ix+001h)		;52f6   ; igual?
	cp (hl)			;52fa
	jr z,L_5303		;52fb
	set 0,(ix+001h)		;52fd   ; no: marca y copia
	ld a,(hl)			;5301
	ld (de),a			;5302
L_5303:
	inc de			;5303
	inc hl			;5304
	ld a,(de)			;5305   ; el periodo alto del canal 8: distinto?
	res 1,(ix+001h)		;5306
	cp (hl)			;530a
	jr z,L_5313		;530b
	set 1,(ix+001h)		;530d   ; la marca (0xD2A2 bit 1)...
	ld a,(hl)			;5311   ; ...y la copia nueva
	ld (de),a			;5312
L_5313:
	inc de			;5313
	inc hl			;5314
	res 6,(ix+001h)		;5315   ; el volumen: 0xD2A2 bit 6
	ld a,(bc)			;5319   ; distinto?
	cp (hl)			;531a
	jr z,L_5323		;531b
	set 6,(ix+001h)		;531d
	ld a,(hl)			;5321   ; la copia nueva
	ld (bc),a			;5322
L_5323:
	inc bc			;5323
	ret			;5324
canales_que_suenan:		; E = un bit por canal del SCC con algo puesto en +0x0D; si no es lo de la copia (0xD2B2), copia nueva y 0xD2A2 bit 7
	ld e,000h		;5325   ; ninguno
	ld hl,0d0ceh		;5327   ; el canal 1 (0xD0CE)
	ld c,001h		;532a   ; su bit
	ld a,(hl)			;532c   ; algo puesto?
	or a			;532d
	jr z,L_5331		;532e
	ld a,c			;5330   ; si: su bit a E
L_5331:
	or e			;5331
	ld e,a			;5332
	ld hl,0d10eh		;5333   ; el 2 (0xD10E)
	sla c		;5336   ; el bit siguiente
	ld a,(hl)			;5338
	or a			;5339
	jr z,L_533D		;533a
	ld a,c			;533c
L_533D:
	or e			;533d
	ld e,a			;533e
	ld hl,0d14eh		;533f   ; el modo del canal 6 (0xD14E)
	sla c		;5342   ; su bit
	ld a,(hl)			;5344
	or a			;5345
	jr z,L_5349		;5346
	ld a,c			;5348
L_5349:
	or e			;5349
	ld e,a			;534a
	ld hl,0d18eh		;534b   ; el del 7 (0xD18E)
	sla c		;534e   ; su bit
	ld a,(hl)			;5350
	or a			;5351
	jr z,L_5355		;5352
	ld a,c			;5354
L_5355:
	or e			;5355
	ld e,a			;5356
	ld hl,0d1ceh		;5357   ; el del 8 (0xD1CE)
	sla c		;535a   ; su bit
	ld a,(hl)			;535c
	or a			;535d
	jr z,L_5361		;535e
	ld a,c			;5360
L_5361:
	or e			;5361
	ld e,a			;5362
	ld hl,0d2b2h		;5363   ; la copia
	ld a,(hl)			;5366
	cp e			;5367   ; igual?
	jr z,L_5371		;5368
	ld (hl),e			;536a   ; no: la nueva...
	ld hl,0d2a2h		;536b   ; ...y su marca (0xD2A2 bit 7)
	set 7,(hl)		;536e
	ret			;5370
L_5371:
	ld hl,0d2a2h		;5371   ; igual: sin marca
	res 7,(hl)		;5374
	ret			;5376
escribe_marcados:		; los 16 registros 0xB8A0-0xB8AF: el que tenga la marca puesta, de la copia al SCC
	ld ix,0d2a1h		;5377   ; las marcas
	ld hl,0d2a3h		;537b   ; las copias
	ld de,0b8a0h		;537e   ; el primer registro: el periodo del canal 1 (0xB8A0)
	bit 0,(ix+000h)		;5381   ; cambio?
	jr z,L_538A		;5385
	call escribe_registro		;5387   ; si: lo escribe
L_538A:
	inc hl			;538a   ; el siguiente
	inc de			;538b
	bit 1,(ix+000h)		;538c   ; y asi con los 16 (bits de 0xD2A1 y luego 0xD2A2)
	jr z,L_5395		;5390
	call escribe_registro		;5392
L_5395:
	inc hl			;5395
	inc de			;5396
	bit 2,(ix+000h)		;5397
	jr z,L_53A0		;539b
	call escribe_registro		;539d
L_53A0:
	inc hl			;53a0
	inc de			;53a1
	bit 3,(ix+000h)		;53a2
	jr z,L_53AB		;53a6
	call escribe_registro		;53a8
L_53AB:
	inc hl			;53ab
	inc de			;53ac
	bit 4,(ix+000h)		;53ad
	jr z,L_53B6		;53b1
	call escribe_registro		;53b3
L_53B6:
	inc hl			;53b6
	inc de			;53b7
	bit 5,(ix+000h)		;53b8
	jr z,L_53C1		;53bc
	call escribe_registro		;53be
L_53C1:
	inc hl			;53c1
	inc de			;53c2
	bit 6,(ix+000h)		;53c3
	jr z,L_53CC		;53c7
	call escribe_registro		;53c9
L_53CC:
	inc hl			;53cc
	inc de			;53cd
	bit 7,(ix+000h)		;53ce
	jr z,L_53D7		;53d2
	call escribe_registro		;53d4
L_53D7:
	inc hl			;53d7
	inc de			;53d8
	bit 0,(ix+001h)		;53d9
	jr z,L_53E2		;53dd
	call escribe_registro		;53df
L_53E2:
	inc hl			;53e2
	inc de			;53e3
	bit 1,(ix+001h)		;53e4
	jr z,L_53ED		;53e8
	call escribe_registro		;53ea
L_53ED:
	inc hl			;53ed
	inc de			;53ee
	bit 2,(ix+001h)		;53ef
	jr z,L_53F8		;53f3
	call escribe_registro		;53f5
L_53F8:
	inc hl			;53f8
	inc de			;53f9
	bit 3,(ix+001h)		;53fa
	jr z,L_5403		;53fe
	call escribe_registro		;5400
L_5403:
	inc hl			;5403
	inc de			;5404
	bit 4,(ix+001h)		;5405
	jr z,L_540E		;5409
	call escribe_registro		;540b
L_540E:
	inc hl			;540e
	inc de			;540f
	bit 5,(ix+001h)		;5410
	jr z,L_5419		;5414
	call escribe_registro		;5416
L_5419:
	inc hl			;5419
	inc de			;541a
	bit 6,(ix+001h)		;541b
	jr z,L_5424		;541f
	call escribe_registro		;5421
L_5424:
	inc hl			;5424
	inc de			;5425
	bit 7,(ix+001h)		;5426   ; el ultimo, 0xB8AF (los que suenan)
	ret z			;542a
	call escribe_registro		;542b   ; ...lo escribe
	ret			;542e
escribe_registro:		; (DE) = (HL) en el SCC: 0x80 en 0xB000 abre sus registros en 0xB800 y 3 vuelve a poner el banco 3 de RAM
	ld a,080h		;542f   ; 0x80...
	ld (0b000h),a		;5431   ; ...en el banco de 0xB000: los registros del SCC
	ld a,(hl)			;5434   ; la copia
	ld (de),a			;5435   ; al registro
	ld a,003h		;5436   ; y el banco 3 de RAM otra vez
	ld (0b000h),a		;5438
	ret			;543b
ondas_nuevas:		; canal a canal del SCC: con +0x0F bit 7 (onda nueva) copia la onda de +0x27-+0x28 a sus 32 bytes (0xB800, 0xB820... 0xB880); con +0x0D bit 6 (la que cambia) la marca sigue puesta y se copia saltando +0x31
	ld ix,0d0c1h		;543c   ; el canal 1
	bit 7,(ix+00fh)		;5440   ; onda nueva?
	jr z,L_546B		;5444
	res 7,(ix+00fh)		;5446   ; ya se atiende
	ld e,(ix+027h)		;544a   ; la onda
	ld d,(ix+028h)		;544d
	bit 6,(ix+00dh)		;5450   ; la que cambia?
	jr z,L_5464		;5454
	set 7,(ix+00fh)		;5456   ; si: se volvera a copiar el cuadro siguiente
	ex de,hl			;545a
	ld de,0b800h		;545b   ; la onda del canal 1
	call onda_que_cambia_al_scc		;545e   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
	jp L_546B		;5461
L_5464:
	ex de,hl			;5464   ; no: la onda tal cual
	ld de,0b800h		;5465
	call onda_al_scc		;5468   ; copia entera
L_546B:
	ld ix,0d101h		;546b   ; el canal 2, igual (0xB820)
	bit 7,(ix+00fh)		;546f   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_549A		;5473
	res 7,(ix+00fh)		;5475   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;5479
	ld d,(ix+028h)		;547c
	bit 6,(ix+00dh)		;547f   ; con la onda que cambia (IX+0D bit 6), saltando IX+31 entre muestras, y otra vez al cuadro siguiente
	jr z,L_5493		;5483
	set 7,(ix+00fh)		;5485   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;5489
	ld de,0b820h		;548a
	call onda_que_cambia_al_scc		;548d   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_549A		;5490
L_5493:
	ex de,hl			;5493
	ld de,0b820h		;5494
	call onda_al_scc		;5497
L_549A:
	ld ix,0d141h		;549a   ; el 3 (0xB840)
	bit 7,(ix+00fh)		;549e   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_54C9		;54a2
	res 7,(ix+00fh)		;54a4   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;54a8
	ld d,(ix+028h)		;54ab
	bit 6,(ix+00dh)		;54ae   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_54C2		;54b2
	set 7,(ix+00fh)		;54b4   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;54b8
	ld de,0b840h		;54b9
	call onda_que_cambia_al_scc		;54bc   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_54C9		;54bf
L_54C2:
	ex de,hl			;54c2
	ld de,0b840h		;54c3
	call onda_al_scc		;54c6   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_54C9:
	ld ix,0d181h		;54c9   ; el 4 (0xB860)
	bit 7,(ix+00fh)		;54cd   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_54F8		;54d1
	res 7,(ix+00fh)		;54d3   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;54d7
	ld d,(ix+028h)		;54da
	bit 6,(ix+00dh)		;54dd   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_54F1		;54e1
	set 7,(ix+00fh)		;54e3   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;54e7
	ld de,0b860h		;54e8
	call onda_que_cambia_al_scc		;54eb   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_54F8		;54ee
L_54F1:
	ex de,hl			;54f1
	ld de,0b860h		;54f2
	call onda_al_scc		;54f5   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_54F8:
	ld ix,0d1c1h		;54f8   ; el 5 (0xB880: en este modo tiene onda propia)
	bit 7,(ix+00fh)		;54fc   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret z			;5500
	res 7,(ix+00fh)		;5501   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;5505
	ld d,(ix+028h)		;5508
	bit 6,(ix+00dh)		;550b   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_551C		;550f
	set 7,(ix+00fh)		;5511   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;5515
	ld de,0b880h		;5516
	jp onda_que_cambia_al_scc		;5519   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
L_551C:
	ex de,hl			;551c
	ld de,0b880h		;551d
onda_al_scc:		; los 32 bytes de HL al SCC en DE, con los canales callados mientras (0xB8AF = 0) y luego los de la copia 0xD2B2
	ld a,080h		;5520   ; 0x80...
	ld (0b000h),a		;5522   ; ...en 0xB000: los registros del SCC
	xor a			;5525   ; ninguno suena...
	ld (0b8afh),a		;5526   ; ...mientras se cambia la onda
	ld b,020h		;5529   ; 32 bytes
L_552B:
	ld a,(hl)			;552b   ; uno
	ld (de),a			;552c
	inc hl			;552d
	inc de			;552e
	djnz L_552B		;552f   ; los 32
	ld hl,0b8afh		;5531   ; los que suenan...
	ld de,0d2b2h		;5534   ; ...los de la copia
	ld a,(de)			;5537
	ld (hl),a			;5538
	ld a,003h		;5539   ; y el banco 3 de RAM
	ld (0b000h),a		;553b
	ret			;553e
onda_que_cambia_al_scc:		; 32 bytes de HL al SCC en DE, sumando +0x31 a L tras cada uno
	ld a,080h		;553f   ; 0x80...
	ld (0b000h),a		;5541   ; ...en 0xB000: los registros del SCC
	ld b,020h		;5544   ; 32 bytes
L_5546:
	ld a,(hl)			;5546   ; uno
	ld (de),a			;5547
	ld a,l			;5548   ; el siguiente: +0x31 mas alla
	add a,(ix+031h)		;5549
	ld l,a			;554c
	jr nc,L_5550		;554d   ; con acarreo
	inc h			;554f
L_5550:
	inc de			;5550
	djnz L_5546		;5551   ; los 32
	ld a,003h		;5553   ; el banco 3 de RAM
	ld (0b000h),a		;5555
	ret			;5558

; ----------------------------------------------------------------------
; DATOS tabla_musicas: 55 punteros, uno por musica (A and 0x7F) desde la 1, a
;   su cabecera: empieza_musica lee en 0x5557 + 2A y la entrada 0 no se pide;
;   leidos 100 de 110 bytes con todas las piezas y efectos que pide el juego
;   (tools/lee_datos_scc.py)
;   0x5559..0x55c7  (110 bytes)
DATA_tabla_musicas:
	defw 055c7h,055cdh,055d3h,055d9h,055dfh,055e5h,055ebh,055f1h	; 5559
	defw 055f7h,055fdh,05603h,05609h,0560fh,05615h,0561bh,05621h	; 5569
	defw 05627h,0562dh,05633h,05639h,0563fh,05643h,05715h,05651h	; 5579
	defw 05715h,0565fh,05715h,0566dh,05715h,0567bh,05715h,05689h	; 5589
	defw 05715h,05697h,05715h,05715h,056a9h,05715h,05715h,056bbh	; 5599
	defw 05715h,05715h,056cdh,05715h,05715h,056dfh,05715h,05715h	; 55a9
	defw 056f1h,05715h,05715h,05703h,05715h,05715h,05715h	; 55b9

; ----------------------------------------------------------------------
; DATOS cabeceras_musicas: las cabeceras: empieza_musica copia 18 bytes de
;   cada una (canales, prioridad y una direccion por canal); se solapan;
;   leidos 352 de 352 bytes con todas las piezas y efectos que pide el juego
;   (tools/lee_datos_scc.py)
;   0x55c7..0x5727  (352 bytes)
DATA_cabeceras_musicas:
	defb 030h,001h,0f5h,068h,01ch,069h,030h,002h,043h,069h,06ch,069h,030h,003h,097h,069h	; 55c7  0..h.i0.Cili0..i
	defb 0f2h,069h,030h,004h,04dh,06ah,08ch,06ah,030h,005h,0d7h,071h,02ah,072h,030h,006h	; 55d7  .i0.Mj.j0..q*r0.
	defb 0cbh,06ah,0f6h,06ah,030h,007h,07dh,072h,09ah,072h,030h,008h,021h,06bh,052h,06bh	; 55e7  .j.j0.}r.r0.!kRk
	defb 030h,009h,0b9h,072h,010h,073h,030h,00ah,083h,06bh,0fah,06bh,030h,00bh,06fh,06ch	; 55f7  0..r.s0..k.k0.ol
	defb 090h,06ch,030h,00ch,0afh,06ch,0e0h,06ch,030h,00dh,013h,06dh,04ah,06dh,030h,00eh	; 5607  .l0..l.l0..mJm0.
	defb 081h,06dh,0dch,06dh,030h,00fh,041h,06eh,050h,06eh,030h,010h,069h,06eh,0aeh,06eh	; 5617  .m.m0.AnPn0.in.n
	defb 030h,011h,0f3h,06eh,06eh,06fh,030h,012h,0f9h,070h,044h,071h,030h,013h,0ebh,06fh	; 5627  0..nno0..pDq0..o
	defb 072h,070h,030h,016h,069h,073h,0f6h,073h,010h,02fh,02ch,078h,0cfh,015h,042h,078h	; 5637  rp0.is.s./,x..Bx
	defb 039h,079h,0b2h,07ah,091h,07ch,0bfh,07eh,027h,081h,0cfh,015h,00fh,083h,058h,083h	; 5647  9y.z.|.~'.....X.
	defb 0b6h,083h,056h,084h,0feh,084h,096h,085h,0cfh,015h,018h,086h,043h,086h,056h,086h	; 5657  ..V.........C.V.
	defb 06ch,086h,082h,086h,09bh,086h,0cfh,015h,0afh,086h,0eah,086h,035h,087h,07eh,087h	; 5667  l...........5.~.
	defb 0aeh,087h,0e4h,087h,0cfh,015h,060h,088h,0f9h,088h,0aeh,089h,05bh,08ah,037h,08bh	; 5677  ......`.....[.7.
	defb 0f6h,08bh,0cfh,015h,0e2h,088h,065h,089h,043h,08ah,0e8h,08ah,0a4h,08bh,07ah,08ch	; 5687  ......e.C.....z.
	defb 0ffh,015h,0cah,08ch,015h,08dh,061h,08dh,0abh,08dh,004h,08eh,05eh,08eh,0b7h,08eh	; 5697  ......a.....^...
	defb 0fdh,08eh,0ffh,015h,059h,08fh,089h,08fh,0a2h,08fh,0bbh,08fh,001h,090h,04bh,090h	; 56a7  ....Y.........K.
	defb 097h,090h,0e0h,090h,0ffh,015h,026h,091h,03ch,091h,054h,091h,06ah,091h,0afh,091h	; 56b7  ......&.<.T.j...
	defb 0f6h,091h,03bh,092h,080h,092h,0ffh,016h,098h,074h,037h,075h,0c2h,075h,0f1h,075h	; 56c7  .........t7u.u.u
	defb 092h,076h,0b9h,076h,056h,077h,08dh,077h,0ffh,015h,0c5h,092h,0e5h,092h,002h,093h	; 56d7  .v.vVw.w........
	defb 048h,093h,093h,093h,0cbh,093h,016h,094h,05dh,094h,0ffh,016h,081h,074h,081h,074h	; 56e7  H.......]....t.t
	defb 090h,074h,094h,074h,081h,074h,081h,074h,081h,074h,081h,074h,0ffh,015h,0a6h,094h	; 56f7  .t.t.t.t.t.t....
	defb 0e8h,094h,026h,095h,03fh,095h,08ah,095h,0d2h,095h,0f8h,095h,03fh,096h,0ffh,030h	; 5707  ..&.?.......?..0
	defb 087h,096h,087h,096h,087h,096h,087h,096h,087h,096h,087h,096h,087h,096h,087h,096h	; 5717  ................

; ----------------------------------------------------------------------
; DATOS envolventes: las tablas de envolventes de volumen (tabla_b2_0 a
;   tabla_b4, segun +9 bits 2-4) y sus pasos; leidos 242 de 1294 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x5727..0x5c35  (1294 bytes)
DATA_envolventes:
	defb 03bh,057h,042h,057h,04fh,057h,064h,057h,07dh,057h,095h,057h,0aeh,057h,0c7h,057h	; 5727  .WBWOWdW}W.W.W.W
	defb 0e2h,057h,0ffh,057h,0e1h,001h,0e4h,000h,007h,005h,0ffh,0e3h,001h,0e4h,000h,08ah	; 5737  .W.W............
	defb 000h,0e1h,004h,006h,005h,004h,003h,0ffh,0e1h,001h,0e4h,014h,007h,0e2h,001h,072h	; 5747  ...............r
	defb 000h,0e1h,002h,0e4h,010h,003h,002h,0e1h,001h,0e4h,006h,002h,0ffh,0e2h,001h,0e5h	; 5757  ................
	defb 00ah,000h,042h,0c1h,0b0h,0e8h,0e1h,001h,0e4h,008h,008h,007h,006h,005h,004h,003h	; 5767  ..B.............
	defb 002h,002h,001h,001h,000h,0ffh,0e2h,002h,0e5h,009h,000h,0d0h,0a2h,080h,0e1h,002h	; 5777  ................
	defb 0e4h,007h,006h,0e1h,001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h	; 5787  ................
	defb 0a1h,02ah,091h,04ah,081h,055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah	; 5797  .*.J.Uq`ajQuA.1.
	defb 021h,095h,011h,0a0h,001h,0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h,081h,08ah,071h	; 57a7  !.........Z....q
	defb 095h,061h,0a0h,051h,0aah,041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h,001h,0e0h,0ffh	; 57b7  .a.Q.A.1.!......
	defb 0e2h,001h,0b1h,095h,0a1h,0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h,0eah,051h,0f5h	; 57c7  ..........q.a.Q.
	defb 042h,000h,032h,00ah,022h,015h,012h,020h,002h,030h,0ffh,0e2h,001h,0c1h,0e0h,0b2h	; 57d7  B.2.".. .0......
	defb 010h,0a2h,01ah,092h,025h,082h,030h,072h,03ah,062h,045h,052h,050h,042h,05ah,032h	; 57e7  ....%.0r:bERPBZ2
	defb 065h,022h,070h,012h,07ah,002h,085h,0ffh,0e2h,001h,0e5h,009h,001h,0a0h,094h,050h	; 57f7  e"p.z..........P
	defb 096h,000h,097h,000h,098h,000h,0ffh,022h,058h,029h,058h,03ah,058h,049h,058h,061h	; 5807  ......."X)X:XIXa
	defb 058h,078h,058h,090h,058h,0a9h,058h,0c2h,058h,0ddh,058h,0e1h,001h,0e4h,000h,007h	; 5817  XxX.X.X.X.X.....
	defb 005h,0ffh,0e3h,001h,0e4h,000h,098h,000h,0e1h,003h,007h,006h,005h,004h,003h,002h	; 5827  ................
	defb 001h,000h,0ffh,0e2h,001h,0e5h,009h,003h,000h,093h,0d0h,096h,000h,097h,000h,098h	; 5837  ................
	defb 000h,0ffh,0e2h,002h,0e5h,009h,001h,020h,0a3h,000h,0e1h,002h,0e4h,007h,006h,0e1h	; 5847  ....... ........
	defb 001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e3h,001h,0e4h,008h,0a2h,000h	; 5857  ................
	defb 0e4h,000h,0e2h,001h,082h,0a0h,0e0h,005h,0e1h,001h,006h,005h,004h,003h,002h,001h	; 5867  ................
	defb 0ffh,0e2h,002h,0e5h,009h,000h,090h,0a2h,080h,0e1h,002h,0e4h,007h,006h,0e1h,001h	; 5877  ................
	defb 0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h,0a1h,02ah,091h,04ah,081h	; 5887  ............*.J.
	defb 055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah,021h,095h,011h,0a0h,001h	; 5897  Uq`ajQuA.1.!....
	defb 0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h,081h,08ah,071h,095h,061h,0a0h,051h,0aah	; 58a7  .....Z....q.a.Q.
	defb 041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h,001h,0e0h,0ffh,0e2h,001h,0b1h,095h,0a1h	; 58b7  A.1.!...........
	defb 0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h,0eah,051h,0f5h,042h,000h,032h,00ah,022h	; 58c7  .....q.a.Q.B.2."
	defb 015h,012h,020h,002h,030h,0ffh,0e2h,001h,0c1h,0e0h,0b2h,010h,0a2h,01ah,092h,025h	; 58d7  .. .0..........%
	defb 082h,030h,072h,03ah,062h,045h,052h,050h,042h,05ah,032h,065h,022h,070h,012h,07ah	; 58e7  .0r:bERPBZ2e"p.z
	defb 002h,085h,0ffh,012h,059h,027h,059h,03ch,059h,051h,059h,066h,059h,07bh,059h,090h	; 58f7  ....Y'Y<YQYfY{Y.
	defb 059h,0a5h,059h,0bah,059h,0cfh,059h,0e4h,059h,0f9h,059h,0e2h,004h,070h,035h,060h	; 5907  Y.Y.Y.Y.Y.Y..p5`
	defb 035h,050h,035h,0e2h,005h,040h,035h,030h,035h,020h,035h,010h,035h,000h,035h,0ffh	; 5917  5P5..@505 5.5.5.
	defb 0e2h,004h,070h,032h,060h,032h,050h,032h,0e2h,005h,040h,032h,030h,032h,020h,032h	; 5927  ..p2`2P2..@202 2
	defb 010h,032h,000h,032h,0ffh,0e2h,004h,070h,02fh,060h,02fh,050h,02fh,0e2h,005h,040h	; 5937  .2.2...p/`/P/..@
	defb 02fh,030h,02fh,020h,02fh,010h,02fh,000h,02fh,0ffh,0e2h,004h,070h,02ch,060h,02ch	; 5947  /0/ /././...p,`,
	defb 050h,02ch,0e2h,005h,040h,02ch,030h,02ch,020h,02ch,010h,02ch,000h,02ch,0ffh,0e2h	; 5957  P,..@,0, ,.,.,..
	defb 004h,070h,02ah,060h,02ah,050h,02ah,0e2h,005h,040h,02ah,030h,02ah,020h,02ah,010h	; 5967  .p*`*P*..@*0* *.
	defb 02ah,000h,02ah,0ffh,0e2h,004h,070h,028h,060h,028h,050h,028h,0e2h,005h,040h,028h	; 5977  *.*...p(`(P(..@(
	defb 030h,028h,020h,028h,010h,028h,000h,028h,0ffh,0e2h,004h,070h,025h,060h,025h,050h	; 5987  0( (.(.(...p%`%P
	defb 025h,0e2h,005h,040h,025h,030h,025h,020h,025h,010h,025h,000h,025h,0ffh,0e2h,004h	; 5997  %..@%0% %.%.%...
	defb 070h,023h,060h,023h,050h,023h,0e2h,005h,040h,023h,030h,023h,020h,023h,010h,023h	; 59a7  p#`#P#..@#0# #.#
	defb 000h,023h,0ffh,0e2h,004h,070h,021h,060h,021h,050h,021h,0e2h,005h,040h,021h,030h	; 59b7  .#...p!`!P!..@!0
	defb 021h,020h,021h,010h,021h,000h,021h,0ffh,0e2h,004h,070h,01fh,060h,01fh,050h,01fh	; 59c7  ! !.!.!...p.`.P.
	defb 0e2h,005h,040h,01fh,030h,01fh,020h,01fh,010h,01fh,000h,01fh,0ffh,0e2h,004h,070h	; 59d7  ..@.0. ........p
	defb 01eh,060h,01eh,050h,01eh,0e2h,005h,040h,01eh,030h,01eh,020h,01eh,010h,01eh,000h	; 59e7  .`.P...@.0. ....
	defb 01eh,0ffh,0e2h,004h,070h,01ch,060h,01ch,050h,01ch,0e2h,005h,040h,01ch,030h,01ch	; 59f7  ....p.`.P...@.0.
	defb 020h,01ch,010h,01ch,000h,01ch,0ffh,026h,05ah,03bh,05ah,050h,05ah,065h,05ah,07ah	; 5a07   ......&Z.ZPZeZz
	defb 05ah,08fh,05ah,0a4h,05ah,0b9h,05ah,0ceh,05ah,0e3h,05ah,0f8h,05ah,00dh,05bh,0e2h	; 5a17  Z.Z.Z.Z.Z.Z.Z.[.
	defb 004h,070h,06ah,060h,06ah,050h,06ah,0e2h,005h,040h,06ah,030h,06ah,020h,06ah,010h	; 5a27  .pj`jPj..@j0j j.
	defb 06ah,000h,06ah,0ffh,0e2h,004h,070h,064h,060h,064h,050h,064h,0e2h,005h,040h,064h	; 5a37  j.j...pd`dPd..@d
	defb 030h,064h,020h,064h,010h,064h,000h,064h,0ffh,0e2h,004h,070h,05eh,060h,05eh,050h	; 5a47  0d d.d.d...p^`^P
	defb 05eh,0e2h,005h,040h,05eh,030h,05eh,020h,05eh,010h,05eh,000h,05eh,0ffh,0e2h,004h	; 5a57  ^..@^0^ ^.^.^...
	defb 070h,059h,060h,059h,050h,059h,0e2h,005h,040h,059h,030h,059h,020h,059h,010h,059h	; 5a67  pY`YPY..@Y0Y Y.Y
	defb 000h,059h,0ffh,0e2h,004h,070h,054h,060h,054h,050h,054h,0e2h,005h,040h,054h,030h	; 5a77  .Y...pT`TPT..@T0
	defb 054h,020h,054h,010h,054h,000h,054h,0ffh,0e2h,004h,070h,04fh,060h,04fh,050h,04fh	; 5a87  T T.T.T...pO`OPO
	defb 0e2h,005h,040h,04fh,030h,04fh,020h,04fh,010h,04fh,000h,04fh,0ffh,0e2h,004h,070h	; 5a97  ..@O0O O.O.O...p
	defb 04ah,060h,04ah,050h,04ah,0e2h,005h,040h,04ah,030h,04ah,020h,04ah,010h,04ah,000h	; 5aa7  J`JPJ..@J0J J.J.
	defb 04ah,0ffh,0e2h,004h,070h,046h,060h,046h,050h,046h,0e2h,005h,040h,046h,030h,046h	; 5ab7  J...pF`FPF..@F0F
	defb 020h,046h,010h,046h,000h,046h,0ffh,0e2h,004h,070h,042h,060h,042h,050h,042h,0e2h	; 5ac7   F.F.F...pB`BPB.
	defb 005h,040h,042h,030h,042h,020h,042h,010h,042h,000h,042h,0ffh,0e2h,004h,070h,03fh	; 5ad7  .@B0B B.B.B...p?
	defb 060h,03fh,050h,03fh,0e2h,005h,040h,03fh,030h,03fh,020h,03fh,010h,03fh,000h,03fh	; 5ae7  `?P?..@?0? ?.?.?
	defb 0ffh,0e2h,004h,070h,03bh,060h,03bh,050h,03bh,0e2h,005h,040h,03bh,030h,03bh,020h	; 5af7  ...p.`.P...@.0.
	defb 03bh,010h,03bh,000h,03bh,0ffh,0e2h,004h,070h,038h,060h,038h,050h,038h,0e2h,005h	; 5b07  ........p8`8P8..
	defb 040h,038h,030h,038h,020h,038h,010h,038h,000h,038h,0ffh,03ah,05bh,040h,05bh,046h	; 5b17  @808 8.8.8.:[@[F
	defb 05bh,05ah,05bh,079h,05bh,08ch,05bh,09fh,05bh,0b4h,05bh,0c9h,05bh,0e5h,05bh,001h	; 5b27  [Z[y[.[.[.[.[.[.
	defb 05ch,010h,05ch,0e1h,001h,0e4h,001h,009h,0ffh,0e1h,001h,0e4h,001h,007h,0ffh,0e1h	; 5b37  \.\.............
	defb 001h,0e4h,005h,005h,0e4h,002h,007h,0e4h,000h,008h,0e1h,004h,007h,006h,005h,004h	; 5b47  ................
	defb 003h,002h,0ffh,0e3h,001h,0e4h,005h,070h,00dh,0e4h,002h,080h,00bh,0e4h,000h,090h	; 5b57  .......p........
	defb 009h,0e3h,004h,080h,00bh,070h,00bh,060h,00bh,050h,00bh,040h,00bh,030h,00bh,020h	; 5b67  .....p.`.P.@.0.
	defb 00bh,0ffh,0e1h,001h,0e4h,014h,005h,0e2h,001h,052h,000h,0e1h,001h,0e4h,010h,004h	; 5b77  .........R......
	defb 003h,0e4h,006h,002h,0ffh,0e1h,001h,0e4h,014h,006h,0e2h,001h,062h,000h,0e1h,001h	; 5b87  ............b...
	defb 0e4h,010h,005h,004h,0e4h,006h,002h,0ffh,0e2h,001h,072h,030h,0e1h,002h,0e4h,005h	; 5b97  ..........r0....
	defb 007h,0e1h,002h,0e4h,006h,007h,0e4h,008h,005h,0e4h,004h,004h,0ffh,0e2h,001h,082h	; 5ba7  ................
	defb 030h,0e1h,002h,0e4h,005h,008h,0e1h,002h,0e4h,006h,008h,0e4h,008h,006h,0e4h,004h	; 5bb7  0...............
	defb 005h,0ffh,0e2h,001h,092h,030h,0e1h,001h,0e4h,005h,00ah,0e4h,006h,008h,0e4h,008h	; 5bc7  .....0..........
	defb 007h,0e4h,004h,006h,0e1h,005h,0e4h,00ah,005h,004h,003h,002h,001h,0ffh,0e2h,001h	; 5bd7  ................
	defb 0a2h,030h,0e1h,001h,0e4h,005h,00ah,0e4h,006h,009h,0e4h,008h,008h,0e4h,004h,007h	; 5be7  .0..............
	defb 0e1h,005h,0e4h,00ah,005h,004h,003h,002h,001h,0ffh,0e2h,001h,0e5h,009h,001h,0a0h	; 5bf7  ................
	defb 094h,050h,096h,000h,097h,000h,098h,000h,0ffh,0e1h,001h,0e4h,008h,005h,0e4h,007h	; 5c07  .P..............
	defb 008h,0e4h,006h,007h,0e4h,005h,008h,0e4h,004h,008h,0e4h,004h,008h,0e4h,003h,008h	; 5c17  ................
	defb 0e4h,002h,008h,0e1h,001h,0e4h,001h,007h,006h,005h,004h,003h,002h,0ffh	; 5c27  ..............

; ----------------------------------------------------------------------
; DATOS tabla_ondas: 140 punteros a las ondas (orden 0xF8); leidos 42 de 280
;   bytes con todas las piezas y efectos que pide el juego
;   (tools/lee_datos_scc.py)
;   0x5c35..0x5d4d  (280 bytes)
DATA_tabla_ondas:
	defw 06275h,06295h,062b5h,062d5h,062f5h,06315h,06335h,06355h	; 5c35
	defw 06375h,06395h,063b5h,063d5h,063f5h,06415h,06435h,06455h	; 5c45
	defw 06475h,06495h,064b5h,064d5h,064f5h,06515h,06535h,06555h	; 5c55
	defw 06575h,06595h,065b5h,065d5h,065f5h,06615h,06635h,06655h	; 5c65
	defw 06675h,06695h,066b5h,066d5h,066f5h,06715h,06735h,06755h	; 5c75
	defw 06775h,06795h,067b5h,067d5h,067f5h,06815h,06835h,06855h	; 5c85
	defw 06875h,06895h,068b5h,068d5h,068d5h,068d5h,068d5h,068d5h	; 5c95
	defw 068d5h,068d5h,068d5h,068d5h,068d5h,068d5h,068d5h,068d5h	; 5ca5
	defw 05d4dh,05d6dh,05d8dh,05dadh,05dcdh,05dedh,05e0dh,05e2dh	; 5cb5
	defw 05e4dh,05e6dh,05e8dh,05eadh,05ecdh,05eedh,05f0dh,05f2dh	; 5cc5
	defw 05f4dh,05f6dh,05f8dh,05fadh,05fcdh,05fedh,0600dh,0602dh	; 5cd5
	defw 0604dh,0606dh,0608dh,060adh,060cdh,060edh,0610dh,0612dh	; 5ce5
	defw 0614dh,0616dh,0618dh,061adh,061cdh,061edh,05d4dh,05d6dh	; 5cf5
	defw 05d8dh,05dadh,05dcdh,05dedh,05e0dh,05e2dh,05e4dh,05e6dh	; 5d05
	defw 05e8dh,05eadh,05ecdh,05eedh,05f0dh,05f2dh,05f4dh,05f6dh	; 5d15
	defw 05f8dh,05fadh,05fcdh,05fedh,0600dh,0602dh,0604dh,0606dh	; 5d25
	defw 0608dh,060adh,060cdh,060edh,0610dh,0612dh,0614dh,0616dh	; 5d35
	defw 0618dh,061adh,061cdh,061edh	; 5d45

; ----------------------------------------------------------------------
; DATOS ondas: las formas de onda del SCC: 32 muestras desde cada puntero (los
;   punteros van de 32 en 32 y alguno se solapa); leidos 836 de 2984 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x5d4d..0x68f5  (2984 bytes)
DATA_ondas:
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,080h	; 5d4d  ..pp``@ ........
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,000h	; 5d5d  ..pp``@ ........
	defb 080h,07fh,080h,070h,080h,060h,080h,050h,080h,040h,080h,030h,080h,020h,080h,010h	; 5d6d  ...p.`.P.@.0. ..
	defb 080h,000h,080h,0f0h,080h,0e0h,080h,0d0h,080h,0c0h,080h,0b0h,080h,0a0h,080h,090h	; 5d7d  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 5d8d  ................
	defb 080h,07fh,080h,060h,080h,040h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 5d9d  ...`.@..........
	defb 000h,080h,020h,080h,040h,080h,060h,080h,07fh,080h,060h,080h,040h,080h,020h,080h	; 5dad  .. .@.`...`.@. .
	defb 000h,080h,0e0h,080h,0c0h,080h,0a0h,080h,0a0h,080h,0c0h,080h,0e0h,080h,000h,080h	; 5dbd  ................
	defb 080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; 5dcd  ................
	defb 090h,060h,090h,040h,080h,020h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h,080h,080h	; 5ddd  .`.@. ..........
	defb 000h,07fh,000h,080h,020h,0d0h,080h,0b0h,080h,088h,0a0h,0e0h,020h,048h,060h,070h	; 5ded  .... ....... H`p
	defb 07fh,070h,060h,048h,020h,0e0h,0a0h,088h,080h,0b0h,080h,0d0h,020h,080h,000h,07fh	; 5dfd  .p`H ....... ...
	defb 000h,07fh,07ah,072h,06ah,060h,052h,042h,030h,010h,0f0h,0c0h,0a8h,098h,08ah,084h	; 5e0d  ..zrj`RB0.......
	defb 080h,07fh,000h,080h,060h,000h,080h,030h,0e0h,080h,000h,0c0h,080h,0d0h,0b0h,080h	; 5e1d  ....`..0........
	defb 080h,000h,07fh,07dh,07ah,077h,075h,072h,070h,000h,080h,082h,085h,087h,08ah,08ch	; 5e2d  ...}zwurp.......
	defb 090h,050h,090h,0a0h,090h,0c0h,000h,030h,060h,070h,07fh,050h,020h,0f0h,0c0h,090h	; 5e3d  .P.....0`p.P ...
	defb 080h,080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 5e4d  ................
	defb 070h,080h,050h,080h,028h,080h,008h,080h,0e8h,080h,0c8h,080h,0a8h,080h,088h,080h	; 5e5d  p.P.(...........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,080h,080h,080h,080h,080h,080h,080h	; 5e6d  ................
	defb 080h,090h,080h,0b8h,080h,0e0h,080h,008h,080h,008h,080h,0e0h,080h,0b8h,080h,090h	; 5e7d  ................
	defb 080h,098h,0b8h,0e0h,020h,050h,068h,07fh,068h,050h,020h,0f0h,0d0h,0b8h,0a8h,090h	; 5e8d  .... Ph.hP .....
	defb 090h,0b8h,080h,000h,080h,040h,080h,07fh,080h,040h,080h,000h,080h,0c0h,090h,090h	; 5e9d  .....@...@......
	defb 080h,000h,07fh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,088h	; 5ead  ................
	defb 0a0h,0b8h,0e0h,010h,030h,044h,05ah,06ah,078h,07fh,080h,080h,080h,080h,080h,080h	; 5ebd  ....0DZjx.......
	defb 080h,080h,080h,080h,07fh,080h,090h,0c0h,0e8h,010h,030h,010h,0e8h,0c0h,090h,080h	; 5ecd  ..........0.....
	defb 07fh,080h,07fh,080h,07fh,080h,040h,080h,010h,080h,0d0h,080h,0a0h,080h,080h,080h	; 5edd  ......@.........
	defb 080h,07fh,080h,060h,080h,038h,080h,018h,080h,0f8h,080h,0d0h,080h,0b0h,080h,090h	; 5eed  ...`.8..........
	defb 080h,084h,08ah,09ah,0b2h,0e0h,000h,018h,020h,018h,080h,080h,080h,080h,080h,080h	; 5efd  ........ .......
	defb 080h,0f0h,070h,000h,080h,0d0h,028h,0d0h,080h,0b0h,0e0h,0b0h,080h,090h,0a0h,090h	; 5f0d  ..p...(.........
	defb 080h,086h,090h,0a0h,0c0h,0e8h,008h,01ah,020h,01ah,008h,0e8h,0c0h,0a0h,090h,086h	; 5f1d  ........ .......
	defb 000h,010h,020h,02ch,038h,044h,050h,058h,060h,050h,040h,034h,028h,01ch,010h,008h	; 5f2d  .. ,8DPX`P@4(...
	defb 000h,0f0h,0e0h,0d4h,0c8h,0bch,0b0h,0a8h,0a0h,0b0h,0c0h,0cch,0d8h,0e4h,0f0h,0f8h	; 5f3d  ................
	defb 080h,060h,050h,024h,00ch,018h,000h,0d0h,0dah,0e0h,0c4h,0c0h,0c0h,0bah,0e6h,0f0h	; 5f4d  .`P$............
	defb 0e6h,0c4h,0b0h,0bah,0dah,0e0h,0d0h,0dah,0c4h,0bah,0c4h,0bah,092h,090h,0a0h,090h	; 5f5d  ................
	defb 080h,0b0h,0f0h,005h,0bah,0c0h,030h,013h,0d0h,0b0h,050h,0f4h,010h,040h,05ch,060h	; 5f6d  ......0...P..@\`
	defb 090h,0b0h,0f8h,008h,0e4h,0b2h,036h,01ah,0b2h,020h,05ah,0f8h,020h,0f8h,040h,060h	; 5f7d  ......6.. Z. .@`
	defb 080h,0d0h,020h,07fh,040h,000h,0c0h,080h,0d0h,020h,07fh,030h,0d0h,080h,0d0h,030h	; 5f8d  .. .@.... .0...0
	defb 07fh,030h,0d0h,080h,0b0h,0e0h,018h,0e0h,0b0h,080h,090h,0a0h,0b0h,0a0h,090h,080h	; 5f9d  .0..............
	defb 0a0h,090h,0a0h,0ach,0f0h,00ah,016h,000h,090h,000h,020h,040h,060h,050h,038h,01ch	; 5fad  .......... @`P8.
	defb 0f2h,0e2h,0d6h,0d0h,0d0h,0dah,0dch,0e0h,0e2h,0e2h,0e2h,0e0h,0dch,0d8h,0d0h,0b0h	; 5fbd  ................
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 5fcd  ....$@\p.jJ&....
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 5fdd  ....$@\p.jJ&....
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 5fed  ................
	defb 080h,070h,080h,050h,080h,030h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 5ffd  .p.P.0..........
	defb 080h,07fh,080h,090h,0a6h,0c8h,0e2h,000h,01ah,030h,042h,054h,062h,06ch,076h,07ch	; 600d  .........0BTblv|
	defb 07fh,07ch,076h,06ch,062h,054h,042h,030h,01ah,000h,0e2h,0c8h,0a6h,090h,08ch,084h	; 601d  .|vlbTB0........
	defb 080h,0c8h,020h,07fh,030h,0c8h,080h,090h,0a8h,0c0h,0e0h,000h,020h,038h,050h,060h	; 602d  .. .0....... 8P`
	defb 070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,038h,020h,000h,0e0h,0c0h,0a8h,090h	; 603d  px|.|xp`P8 .....
	defb 080h,0c8h,010h,000h,0fah,0fch,0f0h,000h,0e0h,0a0h,0f0h,002h,012h,026h,020h,012h	; 604d  .............& .
	defb 010h,008h,006h,000h,0fah,0f5h,0f2h,0f5h,00ch,002h,0fch,0f5h,0e5h,0dah,0d0h,09ah	; 605d  ................
	defb 000h,068h,040h,004h,000h,026h,040h,0f5h,010h,040h,020h,0d0h,0f0h,000h,0c0h,080h	; 606d  .h@..&@..@ .....
	defb 0d0h,030h,0c0h,0a0h,0b0h,0c0h,080h,0d0h,0f0h,040h,010h,0c0h,0d4h,000h,0c0h,0e0h	; 607d  .0.......@......
	defb 080h,000h,000h,000h,070h,070h,000h,000h,080h,080h,080h,000h,000h,000h,000h,070h	; 608d  ....pp.........p
	defb 070h,070h,080h,07fh,080h,080h,0c0h,000h,020h,034h,040h,034h,020h,000h,0c0h,080h	; 609d  pp...... 4@4 ...
	defb 040h,070h,040h,018h,048h,050h,0e8h,0c8h,0e8h,000h,000h,0c8h,0d8h,0e0h,0c0h,096h	; 60ad  @p@.HP..........
	defb 0c0h,018h,0c0h,0b0h,0b4h,0b0h,098h,088h,060h,07fh,060h,018h,030h,050h,030h,038h	; 60bd  ........`.`.0P08
	defb 090h,088h,090h,09ch,0b0h,0c0h,0e0h,026h,070h,07ch,070h,056h,040h,020h,010h,0fch	; 60cd  .......&p|pV@ ..
	defb 0e0h,0fch,010h,024h,040h,054h,072h,07fh,070h,026h,0e0h,0c0h,0b0h,09ch,090h,088h	; 60dd  ...$@Tr.p&......
	defb 090h,0d0h,020h,00ch,0bch,0aah,0e6h,0dch,0bch,0e3h,040h,030h,0e0h,0d0h,010h,006h	; 60ed  .. .......@0....
	defb 0e4h,00ch,070h,050h,0e0h,0d0h,010h,000h,0d0h,0f0h,040h,020h,0c4h,0c0h,0f0h,090h	; 60fd  ..pP......@ ....
	defb 080h,000h,060h,070h,05ch,050h,040h,042h,032h,012h,0f6h,010h,000h,0c0h,0b4h,0ach	; 610d  ..`p\P@B2.......
	defb 0bch,0d3h,0f0h,002h,000h,0f0h,0c3h,09ch,0bch,0bch,09ch,098h,0a0h,0ach,0b4h,094h	; 611d  ................
	defb 080h,000h,070h,023h,0f2h,0e0h,0dch,0cch,0c4h,0c4h,0d0h,0d4h,0e0h,0f0h,0f4h,0feh	; 612d  ..p#............
	defb 010h,01ah,026h,034h,030h,034h,034h,02ch,03ch,022h,014h,0fch,0ech,0cch,0b0h,090h	; 613d  ..&4044,<"......
	defb 080h,0c4h,0c0h,0c0h,006h,0e4h,030h,01ah,070h,03ah,040h,040h,0fch,016h,0c0h,090h	; 614d  ......0.p:@@....
	defb 0c4h,0c0h,0c0h,004h,0e8h,030h,018h,070h,03ch,040h,040h,0feh,013h,0e0h,0a0h,090h	; 615d  .....0.p<@@.....
	defb 080h,0a0h,0c0h,0cch,0c0h,0bch,0c0h,0c4h,0e0h,024h,0f0h,058h,04ch,04ah,03ch,050h	; 616d  .........$.XLJ<P
	defb 07fh,060h,040h,030h,040h,046h,040h,046h,03ch,020h,0c6h,0f2h,0a4h,0b4h,0b6h,0a0h	; 617d  .`@0@F@F< ......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,07fh,07fh,040h,000h,000h,000h	; 618d  ........@...@...
	defb 0c0h,080h,080h,080h,080h,080h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 619d  ................
	defb 000h,07fh,07ah,078h,06ch,05ch,03ch,024h,000h,0e0h,0c6h,0a8h,092h,08ah,084h,080h	; 61ad  ..zxl\<$........
	defb 000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,000h,080h,080h,080h,080h,080h,080h,080h	; 61bd  ................
	defb 080h,080h,0e8h,018h,038h,066h,078h,07fh,080h,080h,080h,080h,080h,080h,080h,09ch	; 61cd  ....8fx.........
	defb 080h,0dch,080h,020h,0d0h,080h,07fh,080h,0d0h,020h,080h,0dch,080h,09ch,080h,088h	; 61dd  ... ..... ......
	defb 080h,07fh,050h,0f0h,0a2h,0a0h,0a6h,0d0h,0f4h,022h,020h,044h,044h,010h,024h,022h	; 61ed  ..P......" DD.$"
	defb 0e0h,0e2h,0fch,0dch,0e0h,00ch,014h,03ch,05ch,070h,060h,030h,0f0h,090h,0f0h,0a0h	; 61fd  .......<\p`0....
	defb 075h,062h,095h,062h,0b5h,062h,0d5h,062h,0f5h,062h,015h,063h,035h,063h,055h,063h	; 620d  ub.b.b.b.b.c5cUc
	defb 075h,063h,095h,063h,0b5h,063h,0d5h,063h,0f5h,063h,015h,064h,035h,064h,055h,064h	; 621d  uc.c.c.c.c.d5dUd
	defb 075h,064h,095h,064h,0b5h,064h,0d5h,064h,0f5h,064h,015h,065h,035h,065h,055h,065h	; 622d  ud.d.d.d.d.e5eUe
	defb 075h,065h,095h,065h,0b5h,065h,0d5h,065h,0f5h,065h,015h,066h,035h,066h,055h,066h	; 623d  ue.e.e.e.e.f5fUf
	defb 075h,066h,095h,066h,0b5h,066h,0d5h,066h,0f5h,066h,015h,067h,035h,067h,055h,067h	; 624d  uf.f.f.f.f.g5gUg
	defb 075h,067h,095h,067h,0b5h,067h,0d5h,067h,0f5h,067h,015h,068h,035h,068h,055h,068h	; 625d  ug.g.g.g.g.h5hUh
	defb 075h,068h,095h,068h,0b5h,068h,0d5h,068h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 626d  uh.h.h.h........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h	; 627d  ................
	defb 080h,080h,080h,080h,080h,080h,080h,000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 628d  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 629d  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 62ad  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h	; 62bd  .........xph`XPH
	defb 040h,038h,030h,028h,020h,018h,010h,008h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 62cd  @80( ...........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 62dd  .p`P@0 .........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,04eh,062h,06dh,075h,07ah,07dh,07eh	; 62ed  .p`P@0 ..Nbmuz}~
	defb 07fh,07eh,07dh,07ah,075h,06dh,062h,04eh,000h,0b1h,09dh,092h,08ah,085h,082h,081h	; 62fd  .~}zumbN........
	defb 080h,081h,082h,085h,08ah,092h,09dh,0b1h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 630d  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e7h,0cfh,0b9h,0a6h,096h,08bh,083h	; 631d  .}ujZG1.........
	defb 080h,083h,08bh,096h,0a6h,0b9h,0cfh,0e7h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 632d  ................
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,010h,020h,030h,040h,050h,060h,070h	; 633d  .......... 0@P`p
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 634d  .p`P@0 .........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 635d  . @`.`@ ........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 636d  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 637d  .}ujZG1.........
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 638d  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 639d  .}ujZG1.........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 63ad  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h	; 63bd  .}ujZG1.........
	defb 000h,010h,020h,030h,040h,050h,060h,070h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 63cd  .. 0@P`p..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h	; 63dd  .}ujZG1...... @`
	defb 080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,001h,02ah,040h,050h,05ch,068h,070h,078h	; 63ed  ..... @`.*@P\hpx
	defb 07fh,078h,070h,068h,05ch,050h,040h,02ah,0ffh,0d6h,0c0h,0b0h,0a4h,098h,090h,088h	; 63fd  .xph\P@*........
	defb 081h,088h,090h,098h,0a4h,0b0h,0c0h,0d6h,000h,040h,07fh,040h,001h,0c0h,081h,0c0h	; 640d  .........@.@....
	defb 001h,040h,07fh,040h,001h,0c0h,001h,040h,001h,0e0h,001h,020h,001h,0f0h,001h,010h	; 641d  .@.@...@... ....
	defb 001h,0ffh,0ffh,0ffh,0ffh,040h,040h,040h,078h,070h,068h,060h,058h,050h,048h,040h	; 642d  .....@@@xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,078h,070h,068h,060h,058h,050h,048h,040h	; 643d  80( ....xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 644d  80( ............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 645d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,040h,001h,010h,020h,02dh	; 646d  .........@.@.. -
	defb 037h,044h,04eh,059h,063h,06ch,073h,078h,07ch,07fh,07ch,078h,073h,06ch,059h,04eh	; 647d  7DNYclsx|.|xslYN
	defb 044h,037h,02dh,020h,010h,003h,002h,001h,000h,040h,07fh,040h,010h,001h,0eah,0d6h	; 648d  D7- .....@.@....
	defb 0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,08ah,086h,083h,081h,083h,086h,08ah,08fh,095h	; 649d  ................
	defb 09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,0ffh,000h,040h,07fh,040h,000h,0c0h,0ffh,0c0h	; 64ad  .........@.@....
	defb 005h,0ebh,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,089h,084h,081h,084h,089h,08fh	; 64bd  ................
	defb 095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 64cd  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 64dd  ................
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,030h,050h,060h,070h,060h,050h,030h	; 64ed  .p`P@0 ..0P`p`P0
	defb 000h,0d0h,0b0h,0a0h,090h,0a0h,0b0h,0d0h,000h,040h,060h,070h,060h,040h,000h,0c0h	; 64fd  .........@`p`@..
	defb 0a0h,090h,0a0h,0c0h,000h,070h,000h,090h,030h,050h,050h,030h,000h,000h,010h,040h	; 650d  .....p..0PP0...@
	defb 060h,070h,060h,030h,0f0h,0e0h,0e0h,000h,020h,020h,010h,0c0h,0a0h,090h,0a0h,0c0h	; 651d  `p`0....  ......
	defb 000h,000h,0d0h,0b0h,0b0h,0d0h,000h,000h,0a0h,090h,090h,0a0h,0a0h,0b0h,0b0h,0b0h	; 652d  ................
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 653d  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 654d  @@PP```P........
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 655d  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 656d  0 ..............
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 657d  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 658d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 659d  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 65ad  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 65bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 65cd  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 65dd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,08eh,0a0h,0c0h,0e0h,000h,020h,03fh	; 65ed  .............. ?
	defb 03eh,03ch,03ah,037h,031h,029h,020h,01ch,010h,000h,0e6h,0c0h,0d0h,000h,020h,03fh	; 65fd  ><:71) ....... ?
	defb 010h,0e0h,080h,0c0h,000h,020h,000h,090h,000h,070h,050h,020h,050h,070h,030h,000h	; 660d  ..... ...pP Pp0.
	defb 050h,07fh,060h,010h,030h,040h,000h,0b0h,010h,060h,000h,0e0h,0f0h,000h,0b0h,090h	; 661d  P.`.0@...`......
	defb 0c0h,010h,0e0h,0a0h,0c0h,0f0h,0c0h,0a0h,080h,088h,090h,098h,0a0h,0b0h,0b0h,0b8h	; 662d  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,000h,008h,010h,018h,020h,028h,030h,038h	; 663d  ............ (08
	defb 040h,048h,050h,058h,060h,068h,070h,078h,000h,020h,030h,040h,050h,060h,068h,070h	; 664d  @HPX`hpx. 0@P`hp
	defb 078h,070h,068h,060h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 665d  xph`P@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,078h,078h,000h	; 666d  .............xx.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,078h,078h,078h,000h,080h,080h,000h,000h	; 667d  ........xxx.....
	defb 000h,000h,078h,078h,000h,000h,080h,080h,078h,078h,078h,078h,080h,080h,080h,080h	; 668d  ..xx....xxxx....
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 669d  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,078h,078h,078h,078h,078h,078h,078h,078h	; 66ad  ........xxxxxxxx
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 66bd  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,0b0h,0c0h,010h,01ah,02ah,02ch,01ah	; 66cd  .............*,.
	defb 000h,0e0h,0d0h,0e0h,022h,053h,070h,075h,070h,031h,0eah,080h,088h,08ah,08ch,08eh	; 66dd  ...."Spup1......
	defb 000h,07fh,075h,073h,062h,000h,0c0h,090h,000h,020h,030h,040h,050h,058h,060h,068h	; 66ed  ..usb.... 0@PX`h
	defb 070h,068h,060h,058h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 66fd  ph`XP@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,070h,070h,000h	; 670d  .............pp.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,070h,070h,070h,000h,080h,080h,000h,000h	; 671d  ........ppp.....
	defb 000h,000h,070h,070h,000h,000h,080h,080h,000h,000h,000h,080h,000h,070h,070h,070h	; 672d  ..pp.........ppp
	defb 000h,000h,000h,080h,000h,000h,000h,080h,080h,080h,080h,000h,080h,000h,000h,000h	; 673d  ................
	defb 000h,080h,080h,080h,000h,080h,080h,080h,000h,030h,0f0h,030h,040h,050h,060h,060h	; 674d  .........0.0@P``
	defb 070h,079h,070h,078h,040h,000h,000h,00eh,070h,083h,060h,050h,000h,000h,000h,026h	; 675d  pypx@...p.`P...&
	defb 074h,082h,084h,065h,064h,0e4h,093h,084h,070h,070h,070h,070h,070h,070h,070h,070h	; 676d  t..ed...pppppppp
	defb 080h,080h,080h,080h,080h,080h,080h,080h,070h,070h,070h,080h,080h,080h,070h,070h	; 677d  ........ppp...pp
	defb 070h,070h,080h,080h,080h,080h,080h,080h,0a0h,090h,090h,090h,0a0h,0a0h,0b0h,0b0h	; 678d  pp..............
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 679d  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,070h,070h,060h,080h,090h,090h,080h,080h	; 67ad  @@PP```Ppp`.....
	defb 040h,040h,030h,080h,090h,090h,080h,080h,020h,020h,010h,080h,090h,090h,080h,080h	; 67bd  @@0.....  ......
	defb 000h,000h,0f0h,080h,090h,090h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 67cd  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,088h,090h,098h,0a0h,0a8h,0b0h,0b8h	; 67dd  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,078h,070h,068h,060h,058h,050h,040h,040h	; 67ed  ........xph`XP@@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 67fd  80( ............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h,0c0h	; 680d  ................
	defb 0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h,040h	; 681d  ........xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,005h,00ah,010h,015h,01ah,020h,025h	; 682d  80( .......... %
	defb 030h,035h,03ah,040h,045h,04ah,050h,055h,060h,065h,06ah,065h,06ah,070h,075h,07ah	; 683d  05:@EJPU`ejejpuz
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 684d  .p`P@0 .........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 685d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ah,015h,020h,02ah,035h,040h,04ah	; 686d  ........... *5@J
	defb 055h,060h,06ah,075h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,08ah,095h,0a0h	; 687d  U`ju.`@ ........
	defb 0aah,0b5h,0c0h,0cah,0d5h,0e0h,0eah,0f5h,080h,080h,080h,080h,080h,080h,080h,080h	; 688d  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 689d  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 68ad  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 68bd  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 68cd  ................
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 68dd  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h	; 68ed  0 ......

; ----------------------------------------------------------------------
; DATOS partituras_68F5: partituras de la musica (las leen las rutinas del
;   motor de la imagen); leidos 11610 de 11667 bytes con todas las piezas y
;   efectos que pide el juego (tools/lee_datos_scc.py)
;   0x68f5..0x9688  (11667 bytes)
DATA_partituras_68F5:
	defb 0feh,002h,0eeh,011h,0e2h,001h,020h,080h,030h,011h,060h,040h,060h,060h,060h,080h	; 68f5  ...... .0.`@```.
	defb 060h,09ah,060h,0b5h,050h,0e0h,041h,00ah,020h,040h,020h,060h,020h,080h,010h,09ah	; 6905  `.`.P.A. @ ` ...
	defb 010h,0b5h,000h,0e0h,001h,00ah,0ffh,0feh,002h,0f8h,015h,0e2h,001h,070h,080h,080h	; 6915  .............p..
	defb 050h,0b0h,040h,0c0h,060h,0b0h,080h,0a0h,09ah,090h,0b5h,090h,0e0h,081h,00ah,020h	; 6925  P.@.`..........
	defb 040h,020h,060h,020h,080h,010h,09ah,010h,0b5h,000h,0e0h,001h,00ah,0ffh,0feh,002h	; 6935  @ ` ............
	defb 0e2h,001h,030h,00fh,040h,05ah,050h,02dh,060h,05ah,060h,00fh,070h,060h,050h,030h	; 6945  ..0.@ZP-`Z`.p`P0
	defb 070h,060h,040h,030h,010h,030h,040h,060h,030h,030h,030h,060h,030h,030h,020h,060h	; 6955  p`@0.0@`000`00 `
	defb 020h,030h,010h,060h,010h,030h,0ffh,0feh,002h,0f8h,015h,0e2h,001h,030h,060h,040h	; 6965   0.`.0.......0`@
	defb 030h,070h,00fh,080h,05ah,090h,02dh,0a0h,05ah,080h,00fh,0a0h,060h,080h,030h,0a0h	; 6975  0p..Z.-.Z...`.0.
	defb 060h,070h,030h,000h,030h,070h,060h,060h,030h,020h,060h,020h,030h,010h,060h,010h	; 6985  `p0.0p``0 ` 0.`.
	defb 030h,0ffh,0feh,002h,0eeh,005h,0e2h,001h,020h,0b0h,030h,0b8h,040h,0c0h,050h,0c8h	; 6995  0....... .0.@.P.
	defb 060h,0d0h,060h,0d8h,070h,0e0h,070h,0e8h,070h,0f0h,070h,0f8h,071h,000h,071h,008h	; 69a5  `.`.p.p.p.p.q.q.
	defb 071h,010h,071h,018h,061h,020h,061h,028h,051h,030h,041h,038h,031h,040h,031h,048h	; 69b5  q.q.a a(Q0A81@1H
	defb 021h,050h,021h,058h,021h,060h,021h,068h,021h,070h,021h,078h,021h,080h,021h,088h	; 69c5  !P!X!`!h!p!x!.!.
	defb 001h,090h,001h,030h,001h,038h,011h,040h,011h,048h,011h,050h,011h,058h,011h,060h	; 69d5  ...0.8.@.H.P.X.`
	defb 011h,068h,011h,070h,011h,078h,011h,080h,011h,088h,001h,090h,0ffh,0feh,002h,0f8h	; 69e5  .h.p.x..........
	defb 009h,0e2h,001h,030h,0b0h,040h,0b8h,050h,0c0h,060h,0c8h,070h,0d0h,080h,0d8h,090h	; 69f5  ...0.@.P.`.p....
	defb 0e0h,0a0h,0e8h,0b0h,0f0h,0b0h,0f8h,0c1h,000h,0c1h,008h,0b1h,010h,0a1h,018h,091h	; 6a05  ................
	defb 020h,091h,028h,081h,030h,081h,038h,071h,040h,071h,048h,061h,050h,061h,058h,051h	; 6a15   .(.0.8q@qHaPaXQ
	defb 060h,041h,068h,041h,070h,031h,078h,031h,080h,031h,088h,001h,090h,001h,030h,001h	; 6a25  `AhAp1x1.1....0.
	defb 038h,011h,040h,011h,048h,011h,050h,011h,058h,011h,060h,011h,068h,011h,070h,011h	; 6a35  8.@.H.P.X.`.h.p.
	defb 078h,011h,080h,011h,088h,001h,090h,0ffh,0feh,002h,0e0h,001h,0e2h,001h,030h,078h	; 6a45  x.............0x
	defb 040h,088h,050h,090h,050h,098h,050h,0a0h,050h,078h,050h,080h,050h,088h,050h,090h	; 6a55  @.P.P.P.PxP.P.P.
	defb 050h,098h,050h,0a0h,040h,078h,040h,080h,040h,088h,040h,090h,030h,098h,030h,0a0h	; 6a65  P.P.@x@.@.@.0.0.
	defb 020h,0a8h,010h,090h,010h,098h,010h,0a0h,010h,078h,010h,080h,010h,088h,000h,090h	; 6a75   ........x......
	defb 000h,098h,000h,0a0h,000h,0a8h,0ffh,0feh,002h,0f8h,052h,0e2h,001h,090h,078h,090h	; 6a85  ..........R...x.
	defb 088h,080h,090h,070h,098h,070h,0a0h,060h,078h,060h,080h,060h,088h,060h,090h,060h	; 6a95  ...p.p.`x`.`.`.`
	defb 098h,060h,0a0h,050h,078h,050h,080h,050h,088h,050h,090h,040h,098h,030h,0a0h,020h	; 6aa5  .`.PxP.P.P.@.0.
	defb 0a8h,010h,090h,010h,098h,010h,0a0h,010h,078h,010h,080h,010h,088h,000h,090h,000h	; 6ab5  ........x.......
	defb 098h,000h,0a0h,000h,0a8h,0ffh,0feh,002h,0eeh,014h,0e2h,001h,080h,080h,080h,0c0h	; 6ac5  ................
	defb 081h,000h,061h,040h,061h,080h,061h,0c0h,052h,000h,052h,040h,042h,080h,042h,0c0h	; 6ad5  ..a@a.a.R.R@B.B.
	defb 033h,000h,033h,040h,023h,080h,023h,0c0h,013h,000h,013h,040h,003h,080h,003h,0c0h	; 6ae5  3.3@#.#....@....
	defb 0ffh,0feh,002h,0f8h,00bh,0e2h,001h,0c0h,070h,0c0h,0b0h,0c1h,000h,0b1h,040h,0a1h	; 6af5  ........p.....@.
	defb 080h,061h,0c0h,052h,000h,052h,040h,042h,080h,042h,0c0h,033h,000h,033h,040h,023h	; 6b05  .a.R.R@B.B.3.3@#
	defb 080h,023h,0c0h,013h,000h,013h,040h,003h,080h,003h,0c0h,0ffh,0feh,002h,0eeh,014h	; 6b15  .#....@.........
	defb 0e2h,001h,051h,01bh,041h,00ah,050h,0ddh,040h,0dah,050h,0c0h,040h,0adh,050h,09ah	; 6b25  ..Q.A.P.@.P.@.P.
	defb 040h,08ah,030h,08bh,050h,08ah,010h,08bh,010h,08ah,031h,01bh,031h,00ah,030h,0ddh	; 6b35  @.0.P.....1.1.0.
	defb 030h,0dah,030h,0c0h,030h,0adh,030h,09ah,030h,08ah,030h,08bh,0ffh,0feh,002h,0f8h	; 6b45  0.0.0.0.0.0.....
	defb 052h,0e2h,001h,091h,01bh,041h,00ah,0a0h,0ddh,040h,0dah,0a0h,0c0h,030h,0adh,0a0h	; 6b55  R....A...@...0..
	defb 09ah,030h,08ah,0a0h,08bh,010h,08ah,000h,08bh,010h,08ah,001h,01bh,001h,00ah,000h	; 6b65  .0..............
	defb 0ddh,000h,0dah,000h,0c0h,000h,0adh,000h,09ah,000h,08ah,000h,08bh,0ffh,0feh,002h	; 6b75  ................
	defb 0eeh,004h,0e2h,001h,041h,030h,071h,020h,071h,010h,071h,000h,070h,0f0h,070h,0e0h	; 6b85  ....A0q q.q.p.p.
	defb 070h,0d0h,070h,0c0h,070h,0b0h,070h,0a0h,071h,0e0h,071h,0d4h,071h,0c8h,071h,0bch	; 6b95  p.p.p.p.q.q.q.q.
	defb 061h,0b0h,061h,0a4h,061h,098h,061h,08ch,061h,080h,061h,074h,061h,068h,061h,05ch	; 6ba5  a.a.a.a.a.ataha\
	defb 061h,050h,061h,044h,061h,038h,061h,02eh,061h,024h,051h,01ah,051h,010h,051h,006h	; 6bb5  aPaDa8a.a$Q.Q.Q.
	defb 051h,000h,050h,0f2h,050h,0e8h,040h,0e0h,040h,0d8h,040h,0d0h,030h,0c8h,030h,0c0h	; 6bc5  Q.P.P.@.@.@.0.0.
	defb 011h,068h,011h,05ch,011h,050h,011h,044h,011h,038h,011h,02eh,011h,024h,011h,01ah	; 6bd5  .h.\.P.D.8...$..
	defb 011h,010h,011h,006h,011h,000h,010h,0f2h,010h,0e8h,010h,0e0h,010h,0d8h,000h,0d0h	; 6be5  ................
	defb 000h,0c8h,000h,0c0h,0ffh,0feh,002h,0f8h,015h,0e2h,001h,0c1h,020h,0c1h,010h,0c1h	; 6bf5  ............ ...
	defb 000h,0c0h,0f0h,0c0h,0e0h,0c0h,0d0h,0c0h,0c0h,0c0h,0b0h,0c0h,0a0h,0b1h,0e0h,0b1h	; 6c05  ................
	defb 0d4h,0a1h,0c8h,0a1h,0bch,0a1h,0b0h,0a1h,0a4h,0a1h,098h,0a1h,08ch,0a1h,080h,0a1h	; 6c15  ................
	defb 074h,0a1h,068h,0a1h,05ch,0a1h,050h,0a1h,044h,0a1h,038h,0a1h,02eh,0a1h,024h,0a1h	; 6c25  t.h.\.P.D.8...$.
	defb 01ah,0a1h,010h,091h,006h,091h,000h,090h,0f2h,080h,0e8h,080h,0e0h,080h,0d8h,070h	; 6c35  ...............p
	defb 0d0h,070h,0c8h,060h,0c0h,001h,068h,001h,05ch,001h,050h,001h,044h,001h,038h,001h	; 6c45  .p.`..h.\.P.D.8.
	defb 02eh,001h,024h,001h,01ah,011h,010h,011h,006h,011h,000h,010h,0f2h,010h,0e8h,010h	; 6c55  ..$.............
	defb 0e0h,010h,0d8h,000h,0d0h,000h,0c8h,000h,0c0h,0ffh,0feh,002h,0e2h,001h,0a0h,02ah	; 6c65  ...............*
	defb 0a0h,01ch,0a0h,02dh,0a0h,01eh,090h,02ah,080h,01ch,0e3h,001h,0e4h,001h,020h,02ah	; 6c75  ...-...*...... *
	defb 020h,01ch,010h,02dh,010h,01eh,000h,02ah,000h,01ch,0ffh,0feh,002h,0f8h,00bh,0e2h	; 6c85   ..-...*........
	defb 001h,090h,02ah,010h,01ch,090h,02dh,010h,01eh,080h,02ah,020h,01ch,010h,02ah,010h	; 6c95  ..*...-...* ..*.
	defb 01ch,010h,02dh,000h,01eh,000h,02ah,000h,01ch,0ffh,0feh,002h,0e2h,001h,070h,060h	; 6ca5  ..-...*.......p`
	defb 070h,074h,070h,094h,070h,0a4h,070h,0b4h,070h,0c4h,070h,0d4h,060h,0c4h,060h,0b4h	; 6cb5  ptp.p.p.p.p.`.`.
	defb 060h,0a4h,060h,094h,050h,084h,050h,074h,040h,064h,0e2h,003h,030h,054h,030h,054h	; 6cc5  `.`.P.Pt@d..0T0T
	defb 030h,054h,0e2h,002h,020h,054h,020h,054h,010h,053h,0ffh,0feh,002h,0f8h,026h,0e2h	; 6cd5  0T.. T T.S....&.
	defb 001h,090h,074h,0a0h,094h,0b0h,0a4h,0b0h,0b4h,0b0h,0c4h,0b0h,0d4h,0a0h,0c4h,0a0h	; 6ce5  ..t.............
	defb 0b4h,0a0h,0a4h,090h,094h,090h,084h,080h,074h,070h,064h,040h,05bh,0e2h,003h,020h	; 6cf5  ........tpd@[..
	defb 054h,020h,054h,020h,054h,0e2h,002h,010h,054h,000h,054h,000h,053h,0ffh,0feh,002h	; 6d05  T T T...T.T.S...
	defb 0e0h,002h,0eeh,002h,0e2h,001h,070h,019h,020h,018h,050h,017h,080h,019h,020h,019h	; 6d15  ......p. .P... .
	defb 080h,018h,020h,019h,070h,019h,080h,018h,070h,019h,020h,019h,090h,018h,020h,018h	; 6d25  .. .p...p. ... .
	defb 060h,019h,040h,018h,020h,018h,050h,019h,040h,018h,020h,018h,030h,019h,020h,018h	; 6d35  `.@. .P.@. .0. .
	defb 0e2h,003h,020h,018h,0ffh,0feh,002h,0f8h,008h,0e2h,001h,0a0h,019h,090h,018h,050h	; 6d45  .. ............P
	defb 017h,090h,019h,000h,019h,090h,018h,000h,019h,080h,019h,090h,018h,080h,019h,000h	; 6d55  ................
	defb 019h,0a0h,018h,000h,018h,070h,019h,050h,018h,000h,018h,040h,019h,030h,018h,000h	; 6d65  .....p.P...@.0..
	defb 018h,030h,019h,020h,018h,0e2h,003h,000h,018h,000h,019h,0ffh,0feh,002h,0e0h,003h	; 6d75  .0. ............
	defb 0e2h,001h,072h,000h,062h,000h,052h,000h,071h,0c3h,061h,0c3h,051h,0c3h,071h,093h	; 6d85  ..r.b.R.q.a.Q.q.
	defb 061h,093h,051h,093h,071h,064h,061h,064h,051h,064h,071h,039h,061h,039h,051h,038h	; 6d95  a.Q.qdadQdq9a9Q8
	defb 071h,012h,061h,012h,051h,012h,070h,0f6h,060h,0f6h,050h,0f6h,070h,0d0h,060h,0d0h	; 6da5  q.a.Q.p.`.P.p.`.
	defb 050h,0d0h,070h,0b5h,060h,0b5h,050h,0b5h,070h,09eh,060h,09eh,050h,09eh,070h,08bh	; 6db5  P.p.`.P.p.`.P.p.
	defb 060h,08bh,050h,08bh,070h,07ch,060h,07ch,050h,07ch,070h,071h,060h,071h,050h,071h	; 6dc5  `.P.p|`|P|pq`qPq
	defb 020h,071h,020h,071h,010h,071h,0ffh,0feh,002h,0f8h,01dh,0e2h,001h,0a2h,000h,072h	; 6dd5   q q.q.........r
	defb 000h,042h,000h,0a1h,0c3h,071h,0c3h,041h,0c3h,0a1h,093h,071h,093h,041h,093h,0a1h	; 6de5  .B...q.A...q.A..
	defb 064h,071h,064h,041h,064h,0a1h,039h,071h,039h,041h,038h,0a1h,012h,071h,012h,041h	; 6df5  dqdAd.9q9A8..q.A
	defb 012h,0a0h,0f6h,070h,0f6h,040h,0f6h,0a0h,0d0h,070h,0d0h,040h,0d0h,0a0h,0b5h,070h	; 6e05  ...p.@...p.@...p
	defb 0b5h,040h,0b5h,090h,09eh,060h,09eh,030h,09eh,090h,08bh,060h,08bh,030h,08bh,090h	; 6e15  .@...`.0...`.0..
	defb 07ch,060h,07ch,030h,07ch,090h,071h,060h,071h,030h,071h,090h,06ah,060h,06ah,030h	; 6e25  |`|0|.q`q0q.j`j0
	defb 06ah,080h,067h,050h,067h,020h,067h,000h,067h,000h,067h,0ffh,0feh,002h,0e2h,008h	; 6e35  j.gPg g.g.g.....
	defb 070h,07eh,0e2h,01eh,070h,07eh,0e2h,016h,070h,09fh,0ffh,0feh,002h,0f8h,009h,0e2h	; 6e45  p~..p~..p.......
	defb 010h,0a0h,07eh,0e2h,007h,0a0h,07eh,080h,07eh,0e2h,010h,0a0h,09fh,0e2h,007h,0a0h	; 6e55  ..~...~.~.......
	defb 09fh,080h,09fh,0ffh,0feh,002h,0eeh,003h,0e2h,001h,070h,0beh,070h,03eh,070h,0beh	; 6e65  ..........p.p>p.
	defb 070h,03eh,070h,0beh,070h,03eh,060h,0beh,060h,03eh,060h,0beh,050h,03eh,050h,0beh	; 6e75  p>p.p>`.`>`.P>P.
	defb 050h,03eh,050h,0beh,040h,03eh,040h,0beh,040h,03eh,040h,0beh,040h,03eh,030h,0beh	; 6e85  P>P.@>@.@>@.@>0.
	defb 030h,03eh,030h,0beh,030h,03eh,030h,0beh,030h,03eh,030h,0beh,000h,03eh,000h,0beh	; 6e95  0>0.0>0.0>0..>..
	defb 0fbh,003h,0a1h,06eh,000h,03eh,000h,0beh,0ffh,0feh,002h,0f8h,023h,0e2h,001h,0b0h	; 6ea5  ...n.>......#...
	defb 0beh,0b0h,03eh,0b0h,0beh,0b0h,03eh,0b0h,0beh,0b0h,03eh,0a0h,0beh,0a0h,03eh,0a0h	; 6eb5  ..>...>...>...>.
	defb 0beh,090h,03eh,090h,0beh,090h,03eh,090h,0beh,080h,03eh,070h,0beh,070h,03eh,070h	; 6ec5  ..>...>...>p.p>p
	defb 0beh,060h,03eh,060h,0beh,060h,03eh,050h,0beh,050h,03eh,050h,0beh,040h,03eh,040h	; 6ed5  .`>`.`>P.P>P.@>@
	defb 0beh,010h,03eh,010h,0beh,0fbh,003h,0e6h,06eh,000h,03eh,000h,0beh,0ffh,0feh,002h	; 6ee5  ..>.....n.>.....
	defb 0e2h,001h,060h,0b0h,060h,0c0h,060h,0b0h,060h,0c0h,060h,0b0h,010h,040h,010h,040h	; 6ef5  ..`.`.`.`.`..@.@
	defb 080h,0b0h,090h,060h,090h,0b0h,090h,060h,080h,0b0h,080h,060h,070h,0b0h,070h,060h	; 6f05  ...`...`...`p.p`
	defb 060h,0b0h,060h,060h,060h,0b0h,060h,060h,060h,0b0h,050h,060h,050h,0b0h,050h,060h	; 6f15  `.```.```.P`P.P`
	defb 050h,0b0h,040h,060h,040h,0b0h,040h,060h,040h,0b0h,030h,060h,030h,0b0h,030h,060h	; 6f25  P.@`@.@`@.0`0.0`
	defb 030h,0b0h,030h,060h,030h,0b0h,030h,060h,030h,0b0h,030h,060h,030h,0b0h,030h,060h	; 6f35  0.0`0.0`0.0`0.0`
	defb 030h,0b0h,030h,060h,030h,0b0h,030h,060h,030h,0b0h,020h,060h,020h,0b0h,020h,060h	; 6f45  0.0`0.0`0. ` . `
	defb 020h,0b0h,020h,060h,020h,0b0h,020h,060h,010h,0b0h,010h,060h,010h,0b0h,010h,060h	; 6f55   . ` . `...`...`
	defb 000h,0b0h,000h,060h,0fbh,004h,065h,06fh,0ffh,0feh,002h,0f8h,028h,0e2h,001h,080h	; 6f65  ...`..eo....(...
	defb 040h,090h,0c0h,0a0h,040h,0a0h,0c0h,090h,040h,020h,000h,020h,000h,0c0h,0b0h,0c0h	; 6f75  @...@...@ . ....
	defb 060h,0c0h,0b0h,0c0h,060h,0b0h,0b0h,0b0h,060h,0b0h,0b0h,0b0h,060h,0a0h,0b0h,0a0h	; 6f85  `...`...`...`...
	defb 060h,0a0h,0b0h,0a0h,060h,090h,0b0h,090h,060h,090h,0b0h,090h,060h,080h,0b0h,080h	; 6f95  `...`...`...`...
	defb 060h,080h,0b0h,080h,060h,070h,0b0h,070h,060h,070h,0b0h,070h,060h,060h,0b0h,060h	; 6fa5  `...`p.p`p.p``.`
	defb 060h,060h,0b0h,060h,060h,050h,0b0h,050h,060h,050h,0b0h,050h,060h,040h,0b0h,040h	; 6fb5  ``.``P.P`P.P`@.@
	defb 060h,040h,0b0h,040h,060h,030h,0b0h,030h,060h,030h,0b0h,030h,060h,020h,0b0h,020h	; 6fc5  `@.@`0.0`0.0` .
	defb 060h,020h,0b0h,020h,060h,010h,0b0h,010h,060h,010h,0b0h,010h,060h,000h,0b0h,000h	; 6fd5  ` . `...`...`...
	defb 060h,0fbh,004h,0e2h,06fh,0ffh,0feh,002h,0eeh,007h,0e2h,001h,081h,040h,081h,034h	; 6fe5  `...o........@.4
	defb 081h,028h,081h,01ch,081h,010h,081h,004h,080h,0f8h,080h,0ech,080h,0e0h,080h,0d4h	; 6ff5  .(..............
	defb 081h,027h,081h,01bh,081h,00fh,081h,003h,080h,0f7h,080h,0e8h,080h,0dfh,080h,0d3h	; 7005  .'..............
	defb 080h,0c7h,080h,0bbh,081h,017h,081h,00bh,080h,0ddh,080h,0f3h,080h,0e7h,080h,0dbh	; 7015  ................
	defb 080h,0cfh,080h,0c3h,080h,0b7h,080h,0abh,081h,007h,080h,0fbh,070h,0efh,070h,0e3h	; 7025  ............p.p.
	defb 070h,0d7h,070h,0cbh,070h,0bfh,070h,0b3h,070h,0a7h,070h,09bh,070h,0f7h,060h,0ebh	; 7035  p.p.p.p.p.p.p.`.
	defb 060h,0dfh,060h,0d3h,060h,0c7h,060h,0bbh,060h,0afh,060h,0a3h,050h,097h,050h,08bh	; 7045  `.`.`.`.`.`.P.P.
	defb 050h,07fh,050h,0e0h,040h,0d3h,040h,0c8h,040h,0bch,040h,0b0h,030h,0a4h,030h,088h	; 7055  P.P.@.@.@.@.0.0.
	defb 020h,08ch,020h,080h,010h,076h,010h,068h,010h,05ch,000h,050h,0ffh,0feh,002h,0f8h	; 7065   . ..v.h.\.P....
	defb 009h,0e2h,001h,0c1h,040h,0c1h,034h,0c1h,028h,0c1h,01ch,0c1h,010h,0c1h,004h,0c0h	; 7075  ....@.4.(.......
	defb 0f8h,0c0h,0ech,0c0h,0e0h,0c0h,0d4h,0c1h,027h,0c1h,01bh,0c1h,00fh,0c1h,003h,0c0h	; 7085  ........'.......
	defb 0f7h,0c0h,0e8h,0c0h,0dfh,0c0h,0d3h,0c0h,0c7h,0c0h,0bbh,0c1h,017h,0c1h,00bh,0c0h	; 7095  ................
	defb 0ddh,0c0h,0f3h,0c0h,0e7h,0c0h,0dbh,0c0h,0cfh,0c0h,0c3h,0c0h,0b7h,0c0h,0abh,0c1h	; 70a5  ................
	defb 007h,0c0h,0fbh,0b0h,0efh,0b0h,0e3h,0b0h,0d7h,0b0h,0cbh,0b0h,0bfh,0b0h,0b3h,0b0h	; 70b5  ................
	defb 0a7h,0b0h,09bh,0a0h,0f7h,0a0h,0ebh,0a0h,0dfh,0a0h,0d3h,0a0h,0c7h,0a0h,0bbh,0a0h	; 70c5  ................
	defb 0afh,0a0h,0a3h,0a0h,097h,0a0h,08bh,0a0h,07fh,080h,0e0h,080h,0d3h,080h,0c8h,070h	; 70d5  ...............p
	defb 0bch,070h,0b0h,060h,0a4h,060h,088h,050h,08ch,040h,080h,030h,076h,020h,068h,010h	; 70e5  .p.`.`.P.@.0v h.
	defb 05ch,000h,050h,0ffh,0feh,002h,0e3h,003h,0e4h,005h,0c0h,015h,0c0h,010h,0c0h,02ah	; 70f5  \.P............*
	defb 0c0h,020h,0e0h,004h,0e3h,003h,0b0h,010h,0b0h,00ah,0b0h,025h,0b0h,01ah,0e0h,004h	; 7105  . .........%....
	defb 0e3h,003h,080h,015h,080h,010h,080h,02ah,080h,020h,0e0h,004h,0e3h,003h,070h,010h	; 7115  .......*. ....p.
	defb 070h,00ah,070h,025h,070h,01ah,0e0h,004h,0e3h,003h,050h,015h,050h,010h,050h,02ah	; 7125  p.p%p.....P.P.P*
	defb 050h,020h,0e0h,004h,0e3h,003h,040h,010h,040h,00ah,040h,025h,040h,01ah,0ffh,0feh	; 7135  P ....@.@.@%@...
	defb 002h,0e2h,001h,0f8h,01dh,0c0h,00ah,0a0h,030h,0a0h,080h,0a1h,000h,0a1h,080h,0a2h	; 7145  ........0.......
	defb 000h,0a2h,080h,090h,00ah,090h,030h,090h,080h,091h,000h,091h,080h,092h,000h,092h	; 7155  ......0.........
	defb 080h,070h,00ah,070h,010h,070h,015h,070h,030h,070h,070h,070h,0b0h,071h,000h,071h	; 7165  .p.p.p.p0ppp.q.q
	defb 030h,071h,070h,050h,00ah,050h,010h,050h,015h,050h,030h,050h,070h,050h,0b0h,051h	; 7175  0qpP.P.P.P0PpP.Q
	defb 000h,051h,030h,051h,070h,030h,00ah,030h,010h,030h,015h,030h,030h,030h,070h,030h	; 7185  .Q0Qp0.0.0.000p0
	defb 0b0h,031h,000h,031h,030h,031h,070h,020h,00ah,020h,010h,020h,015h,020h,030h,020h	; 7195  .1.101p . . . 0
	defb 070h,020h,0b0h,021h,000h,021h,030h,021h,070h,010h,00ah,010h,010h,010h,015h,010h	; 71a5  p .!.!0!p.......
	defb 030h,010h,070h,010h,0b0h,011h,000h,011h,030h,011h,070h,000h,00ah,000h,010h,000h	; 71b5  0.p.....0.p.....
	defb 015h,000h,030h,000h,070h,000h,0b0h,001h,000h,001h,030h,001h,070h,0fbh,003h,0c0h	; 71c5  ..0.p.....0.p...
	defb 071h,0ffh,0feh,002h,0e2h,001h,071h,000h,071h,080h,072h,000h,0e0h,001h,0e2h,001h	; 71d5  q.....q.q.r.....
	defb 0a0h,010h,090h,030h,090h,060h,090h,090h,090h,0b0h,091h,000h,091h,030h,050h,010h	; 71e5  ...0.`.......0P.
	defb 050h,030h,050h,060h,050h,090h,050h,0b0h,051h,000h,051h,030h,020h,010h,020h,030h	; 71f5  P0P`P.P.Q.Q0 . 0
	defb 020h,060h,020h,090h,020h,0b0h,021h,030h,000h,010h,000h,030h,000h,060h,000h,090h	; 7205   ` . .!0...0.`..
	defb 000h,0b0h,001h,000h,001h,030h,000h,010h,000h,030h,000h,060h,000h,090h,000h,0b0h	; 7215  .....0...0.`....
	defb 001h,000h,001h,030h,0ffh,0feh,002h,0e2h,001h,0f8h,022h,0b1h,000h,0a1h,080h,0a2h	; 7225  ...0......".....
	defb 000h,0f8h,014h,0a0h,010h,090h,030h,090h,060h,090h,090h,090h,0b0h,091h,000h,091h	; 7235  ......0.`.......
	defb 030h,050h,010h,050h,030h,050h,060h,050h,090h,050h,0b0h,051h,000h,051h,030h,020h	; 7245  0P.P0P`P.P.Q.Q0
	defb 010h,020h,030h,020h,060h,020h,090h,020h,0b0h,021h,030h,000h,010h,000h,030h,000h	; 7255  . 0 ` . .!0...0.
	defb 060h,000h,090h,000h,0b0h,001h,000h,001h,030h,000h,010h,000h,030h,000h,060h,000h	; 7265  `.......0...0.`.
	defb 090h,000h,0b0h,001h,000h,001h,030h,0ffh,0feh,002h,0f8h,00ah,0e2h,001h,070h,00ah	; 7275  ......0.......p.
	defb 070h,050h,080h,0a0h,060h,030h,050h,028h,050h,020h,050h,01eh,020h,01dh,020h,01ch	; 7285  pP..`0P(P P. . .
	defb 000h,01bh,000h,01ah,0ffh,0feh,002h,0f8h,00ah,0e2h,001h,070h,040h,071h,000h,092h	; 7295  ...........p@q..
	defb 000h,0f8h,022h,060h,030h,050h,028h,050h,020h,050h,01eh,020h,01dh,020h,01ch,000h	; 72a5  .."`0P(P P. . ..
	defb 01bh,000h,01ah,0ffh,0feh,002h,0e2h,001h,061h,000h,091h,030h,0a2h,000h,0a2h,080h	; 72b5  ........a..0....
	defb 093h,080h,084h,080h,0a1h,020h,0a1h,080h,0a1h,0b0h,0a1h,0d0h,0a2h,000h,0a2h,040h	; 72c5  ..... .........@
	defb 0a2h,080h,0a3h,000h,093h,040h,093h,080h,093h,0b0h,084h,000h,084h,030h,084h,080h	; 72d5  .....@.......0..
	defb 071h,030h,071h,080h,071h,0b0h,061h,0d0h,062h,000h,062h,040h,062h,080h,062h,0b0h	; 72e5  q0q.q.a.b.b@b.b.
	defb 053h,000h,053h,030h,053h,080h,053h,0b0h,054h,000h,044h,030h,042h,0b0h,043h,000h	; 72f5  S.S0S.S.T.D0B.C.
	defb 033h,030h,023h,080h,023h,0b0h,024h,000h,024h,030h,0ffh,0feh,002h,0f8h,022h,0e2h	; 7305  30#.#.$.$0....".
	defb 001h,0c2h,000h,0b2h,080h,0b2h,0b0h,0b3h,080h,0b4h,080h,0b5h,080h,0b2h,000h,0b2h	; 7315  ................
	defb 080h,0b2h,0b0h,0b2h,0d0h,0b3h,000h,0b3h,040h,0b3h,080h,0b4h,000h,0a4h,040h,0a5h	; 7325  ........@.....@.
	defb 000h,0a5h,080h,0a6h,000h,0a6h,080h,0a7h,000h,042h,000h,042h,080h,042h,0b0h,042h	; 7335  .........B.B.B.B
	defb 0d0h,043h,000h,043h,040h,043h,080h,034h,000h,034h,040h,025h,000h,025h,080h,016h	; 7345  .C.C@C.4.4@%.%..
	defb 000h,016h,080h,017h,000h,014h,000h,014h,040h,005h,000h,005h,080h,006h,000h,006h	; 7355  ........@.......
	defb 080h,007h,000h,0ffh,0feh,002h,0e0h,001h,0e2h,001h,0b1h,040h,0b1h,090h,0b1h,0feh	; 7365  ...........@....
	defb 0b2h,071h,0b3h,00dh,0b3h,000h,0b4h,0c4h,0b5h,0f5h,000h,000h,0fbh,002h,06fh,073h	; 7375  .q............os
	defb 0b0h,078h,0b0h,0c0h,0b1h,030h,0b1h,080h,0b1h,0c9h,0b3h,000h,0b4h,030h,0b6h,000h	; 7385  .x...0.......0..
	defb 0b8h,000h,090h,078h,090h,0c0h,091h,030h,091h,080h,091h,0c9h,093h,000h,094h,030h	; 7395  ...x...0.......0
	defb 096h,000h,098h,000h,070h,078h,070h,0c0h,071h,030h,071h,080h,071h,0c9h,073h,000h	; 73a5  ....pxp.q0q.q.s.
	defb 074h,030h,076h,000h,078h,000h,040h,078h,040h,0c0h,041h,030h,041h,080h,041h,0c9h	; 73b5  t0v.x.@x@.A0A.A.
	defb 043h,000h,044h,030h,046h,000h,048h,000h,020h,078h,020h,0c0h,021h,030h,021h,080h	; 73c5  C.D0F.H. x .!0!.
	defb 021h,0c9h,023h,000h,024h,030h,026h,000h,028h,000h,010h,078h,010h,0c0h,011h,030h	; 73d5  !.#.$0&.(..x...0
	defb 011h,080h,011h,0c9h,013h,000h,014h,030h,016h,000h,018h,000h,0fbh,002h,0dfh,073h	; 73e5  .......0.......s
	defb 0ffh,0feh,002h,0f8h,028h,0e2h,001h,0b1h,040h,0b1h,090h,0b1h,0feh,0b2h,071h,0b3h	; 73f5  ....(...@.....q.
	defb 00dh,0b3h,000h,0b4h,0c4h,0b5h,0f5h,000h,000h,0fbh,002h,0fch,073h,070h,078h,080h	; 7405  ............spx.
	defb 0c0h,071h,030h,071h,080h,071h,0c9h,073h,000h,074h,030h,076h,000h,078h,000h,050h	; 7415  .q0q.q.s.t0v.x.P
	defb 078h,050h,0c0h,051h,030h,051h,080h,051h,0c9h,053h,000h,054h,030h,056h,000h,058h	; 7425  xP.Q0Q.Q.S.T0V.X
	defb 000h,030h,078h,030h,0c0h,031h,030h,031h,080h,031h,0c9h,033h,000h,034h,030h,036h	; 7435  .0x0.101.1.3.406
	defb 000h,038h,000h,020h,078h,020h,0c0h,021h,030h,021h,080h,021h,0c9h,023h,000h,024h	; 7445  .8. x .!0!.!.#.$
	defb 030h,026h,000h,028h,000h,010h,078h,010h,0c0h,011h,030h,011h,080h,011h,0c9h,013h	; 7455  0&.(..x...0.....
	defb 000h,014h,030h,016h,000h,018h,000h,000h,089h,000h,0c0h,001h,030h,001h,080h,001h	; 7465  ..0.........0...
	defb 0c9h,003h,000h,004h,030h,006h,000h,008h,000h,0e0h,001h,0ffh,0feh,002h,0e0h,001h	; 7475  ....0...........
	defb 0e0h,009h,0e0h,009h,0e0h,02dh,0e0h,009h,0e0h,009h,0ffh,0f9h,069h,073h,0ffh,0f9h	; 7485  .....-......is..
	defb 0f6h,073h,0ffh,0feh,002h,0e0h,001h,0e2h,001h,0b2h,040h,0b2h,090h,0b2h,0fdh,0b3h	; 7495  .s........@.....
	defb 071h,0b4h,00dh,0b4h,000h,0b5h,0c4h,0b6h,0f5h,000h,000h,0fbh,002h,09eh,074h,091h	; 74a5  q.............t.
	defb 078h,091h,0c0h,092h,030h,092h,080h,092h,0c9h,094h,000h,095h,030h,097h,000h,099h	; 74b5  x...0.......0...
	defb 000h,071h,078h,071h,0c0h,072h,030h,072h,080h,072h,0c9h,074h,000h,075h,030h,077h	; 74c5  .qxq.r0r.r.t.u0w
	defb 000h,079h,000h,051h,078h,051h,0c0h,052h,030h,052h,080h,052h,0c9h,054h,000h,055h	; 74d5  .y.QxQ.R0R.R.T.U
	defb 030h,057h,000h,059h,000h,031h,078h,031h,0c0h,032h,030h,032h,080h,032h,0c9h,034h	; 74e5  0W.Y.1x1.202.2.4
	defb 000h,035h,030h,037h,000h,039h,000h,021h,078h,021h,0c0h,022h,030h,022h,080h,022h	; 74f5  .507.9.!x!."0"."
	defb 0c9h,024h,000h,025h,030h,027h,000h,029h,000h,011h,089h,011h,0c0h,012h,030h,012h	; 7505  .$.%0'.)......0.
	defb 080h,012h,0c9h,014h,000h,015h,030h,017h,000h,019h,000h,001h,089h,001h,0c0h,002h	; 7515  ......0.........
	defb 030h,002h,080h,002h,0c9h,004h,000h,005h,030h,007h,000h,009h,000h,0fbh,002h,020h	; 7525  0.......0......
	defb 075h,0ffh,0feh,002h,0e2h,001h,0b1h,040h,0b1h,090h,0b1h,0fdh,0b2h,071h,0b3h,00dh	; 7535  u......@.....q..
	defb 0b3h,000h,0b4h,0c4h,0b5h,0f5h,000h,000h,0fbh,002h,03bh,075h,070h,078h,080h,0c0h	; 7545  ...........upx..
	defb 071h,030h,071h,080h,071h,0c9h,073h,000h,074h,030h,076h,000h,078h,000h,050h,078h	; 7555  q0q.q.s.t0v.x.Px
	defb 050h,0c0h,051h,030h,051h,080h,051h,0c9h,053h,000h,054h,030h,056h,000h,058h,000h	; 7565  P.Q0Q.Q.S.T0V.X.
	defb 030h,078h,030h,0c0h,031h,030h,031h,080h,031h,0c9h,033h,000h,034h,030h,036h,000h	; 7575  0x0.101.1.3.406.
	defb 038h,000h,020h,078h,020h,0c0h,021h,030h,021h,080h,021h,0c9h,023h,000h,024h,030h	; 7585  8. x .!0!.!.#.$0
	defb 026h,000h,028h,000h,010h,078h,010h,0c0h,011h,030h,011h,080h,011h,0c9h,013h,000h	; 7595  &.(..x...0......
	defb 014h,030h,016h,000h,018h,000h,000h,089h,000h,0c0h,001h,030h,001h,080h,001h,0c9h	; 75a5  .0.........0....
	defb 003h,000h,004h,030h,006h,000h,008h,000h,0e0h,009h,0e0h,00ah,0ffh,0feh,002h,0e2h	; 75b5  ...0............
	defb 001h,074h,010h,094h,010h,0e2h,003h,0c4h,010h,0b4h,010h,0a4h,010h,094h,010h,084h	; 75c5  .t..............
	defb 010h,0e2h,005h,094h,010h,084h,010h,074h,010h,084h,010h,074h,010h,064h,010h,074h	; 75d5  .......t...t.d.t
	defb 010h,064h,010h,054h,010h,0e0h,00dh,0e0h,00fh,0e0h,001h,0ffh,0feh,002h,0f8h,028h	; 75e5  .d.T...........(
	defb 0e2h,001h,0b2h,040h,0b2h,090h,0b2h,0feh,0b3h,071h,0b4h,00dh,0b4h,000h,0b5h,0c4h	; 75f5  ...@.....q......
	defb 0b6h,0f5h,000h,000h,0fbh,002h,0f7h,075h,091h,078h,091h,0c0h,092h,030h,092h,080h	; 7605  .......u.x...0..
	defb 092h,0c9h,094h,000h,095h,030h,097h,000h,099h,000h,071h,078h,071h,0c0h,072h,030h	; 7615  .....0....qxq.r0
	defb 072h,080h,072h,0c9h,074h,000h,075h,030h,077h,000h,079h,000h,051h,078h,051h,0c0h	; 7625  r.r.t.u0w.y.QxQ.
	defb 052h,030h,052h,080h,052h,0c9h,054h,000h,055h,030h,057h,000h,059h,000h,031h,078h	; 7635  R0R.R.T.U0W.Y.1x
	defb 031h,0c0h,032h,030h,032h,080h,032h,0c9h,034h,000h,035h,030h,037h,000h,039h,000h	; 7645  1.202.2.4.507.9.
	defb 021h,078h,021h,0c0h,022h,030h,022h,080h,022h,0c9h,024h,000h,025h,030h,027h,000h	; 7655  !x!."0".".$.%0'.
	defb 029h,000h,011h,089h,011h,0c0h,012h,030h,012h,080h,012h,0c9h,014h,000h,015h,030h	; 7665  )......0.......0
	defb 017h,000h,019h,000h,001h,089h,001h,0c0h,002h,030h,002h,080h,002h,0c9h,004h,000h	; 7675  .........0......
	defb 005h,030h,007h,000h,009h,000h,0fbh,002h,079h,076h,0e0h,001h,0ffh,0feh,002h,0f8h	; 7685  .0......yv......
	defb 022h,0e2h,002h,094h,010h,0e2h,003h,0c4h,010h,0b4h,010h,0a4h,010h,094h,010h,084h	; 7695  "...............
	defb 010h,0e2h,005h,064h,010h,054h,010h,044h,010h,034h,010h,024h,010h,014h,010h,004h	; 76a5  ...d.T.D.4.$....
	defb 010h,0e0h,028h,0ffh,0feh,002h,0f8h,00bh,0e2h,001h,0b2h,040h,0b2h,090h,0b2h,0feh	; 76b5  ..(........@....
	defb 0b3h,071h,0b4h,00dh,0b4h,000h,0b5h,0c4h,0b6h,0f5h,000h,000h,0fbh,002h,0bfh,076h	; 76c5  .q.............v
	defb 091h,078h,091h,0c0h,092h,030h,092h,080h,092h,0c9h,094h,000h,095h,030h,097h,000h	; 76d5  .x...0.......0..
	defb 099h,000h,071h,078h,071h,0c0h,072h,030h,072h,080h,072h,0c9h,074h,000h,075h,030h	; 76e5  ..qxq.r0r.r.t.u0
	defb 077h,000h,079h,000h,051h,078h,051h,0c0h,052h,030h,052h,080h,052h,0c9h,054h,000h	; 76f5  w.y.QxQ.R0R.R.T.
	defb 055h,030h,057h,000h,059h,000h,031h,078h,031h,0c0h,032h,030h,032h,080h,032h,0c9h	; 7705  U0W.Y.1x1.202.2.
	defb 034h,000h,035h,030h,037h,000h,039h,000h,021h,078h,021h,0c0h,022h,030h,022h,080h	; 7715  4.507.9.!x!."0".
	defb 022h,0c9h,024h,000h,025h,030h,027h,000h,029h,000h,011h,089h,011h,0c0h,012h,030h	; 7725  ".$.%0'.)......0
	defb 012h,080h,012h,0c9h,014h,000h,015h,030h,017h,000h,019h,000h,001h,089h,001h,0c0h	; 7735  .......0........
	defb 002h,030h,002h,080h,002h,0c9h,004h,000h,005h,030h,007h,000h,009h,000h,0e0h,00ah	; 7745  .0.......0......
	defb 0ffh,0feh,002h,0f8h,022h,0e2h,001h,0b3h,040h,0b3h,090h,0b3h,0f0h,0b4h,070h,0b5h	; 7755  ...."...@.....p.
	defb 00dh,0b5h,080h,0b6h,0c4h,0e0h,002h,0fbh,002h,05ah,077h,0e2h,002h,0c9h,000h,0c8h	; 7765  .........Zw.....
	defb 000h,0c9h,000h,0c8h,000h,083h,000h,084h,000h,085h,000h,086h,000h,087h,000h,088h	; 7775  ................
	defb 000h,089h,000h,08ah,000h,0e0h,031h,0ffh,0feh,002h,0e0h,001h,0f8h,028h,0e2h,001h	; 7785  ......1......(..
	defb 0b2h,040h,0b2h,090h,0b2h,0feh,0b3h,071h,0b4h,00dh,0b4h,000h,0b5h,0c4h,0b6h,0f5h	; 7795  .@.....q........
	defb 000h,000h,0fbh,002h,095h,077h,091h,078h,091h,0c0h,092h,030h,092h,080h,092h,0c9h	; 77a5  .....w.x...0....
	defb 094h,000h,095h,030h,097h,000h,099h,000h,071h,078h,071h,0c0h,072h,030h,072h,080h	; 77b5  ...0....qxq.r0r.
	defb 072h,0c9h,074h,000h,075h,030h,077h,000h,079h,000h,051h,078h,051h,0c0h,052h,030h	; 77c5  r.t.u0w.y.QxQ.R0
	defb 052h,080h,052h,0c9h,054h,000h,055h,030h,057h,000h,059h,000h,031h,078h,031h,0c0h	; 77d5  R.R.T.U0W.Y.1x1.
	defb 032h,030h,032h,080h,032h,0c9h,034h,000h,035h,030h,037h,000h,039h,000h,021h,078h	; 77e5  202.2.4.507.9.!x
	defb 021h,0c0h,022h,030h,022h,080h,022h,0c9h,024h,000h,025h,030h,027h,000h,029h,000h	; 77f5  !."0".".$.%0'.).
	defb 011h,089h,011h,0c0h,012h,030h,012h,080h,012h,0c9h,014h,000h,015h,030h,017h,000h	; 7805  .....0.......0..
	defb 019h,000h,001h,089h,001h,0c0h,002h,030h,002h,080h,002h,0c9h,004h,000h,005h,030h	; 7815  .......0.......0
	defb 007h,000h,009h,000h,0e0h,00ah,0ffh,0feh,001h,0f8h,015h,0eah,00fh,0e9h,001h,0d1h	; 7825  ................
	defb 0ebh,001h,088h,004h,074h,044h,074h,0ebh,001h,023h,0d0h,009h,0ffh,0feh,004h,0e9h	; 7835  ....tDt..#......
	defb 006h,0d0h,090h,000h,001h,031h,001h,001h,001h,031h,090h,010h,0fbh,003h,046h,078h	; 7845  .....1...1....Fx
	defb 090h,000h,001h,031h,001h,001h,011h,0feh,010h,093h,0feh,004h,090h,000h,001h,031h	; 7855  ...1...........1
	defb 001h,001h,001h,031h,090h,010h,090h,000h,001h,031h,001h,000h,000h,011h,0feh,010h	; 7865  ...1.....1......
	defb 093h,0feh,004h,090h,000h,001h,031h,001h,001h,001h,031h,090h,000h,090h,000h,001h	; 7875  ......1...1.....
	defb 031h,011h,030h,030h,031h,031h,030h,030h,0feh,004h,0e9h,006h,0d0h,090h,000h,001h	; 7885  1.001100........
	defb 031h,001h,0fbh,00fh,091h,078h,030h,030h,031h,031h,031h,090h,000h,001h,031h,011h	; 7895  1....x00111...1.
	defb 090h,000h,001h,031h,001h,0fbh,007h,0a0h,078h,090h,000h,001h,031h,011h,030h,030h	; 78a5  ...1....x...1.00
	defb 031h,031h,031h,0feh,004h,0e9h,006h,0d0h,090h,000h,001h,031h,011h,0fbh,00fh,0bch	; 78b5  111........1....
	defb 078h,030h,030h,031h,031h,031h,090h,000h,001h,031h,011h,0fbh,007h,0cbh,078h,030h	; 78c5  x00111...1....x0
	defb 030h,031h,031h,031h,0feh,004h,0e9h,006h,0d0h,090h,000h,001h,031h,011h,0fbh,007h	; 78d5  0111........1...
	defb 0ddh,078h,090h,090h,090h,090h,090h,090h,091h,090h,000h,001h,031h,011h,0fbh,007h	; 78e5  .x..........1...
	defb 0eeh,078h,030h,030h,031h,031h,030h,030h,0feh,004h,0e9h,006h,0d0h,091h,001h,031h	; 78f5  .x001100.......1
	defb 001h,0fbh,00fh,001h,079h,091h,031h,031h,030h,030h,090h,000h,001h,031h,001h,0fbh	; 7905  ....y.1100...1..
	defb 007h,00fh,079h,030h,030h,031h,031h,031h,0feh,010h,093h,0feh,004h,091h,091h,0feh	; 7915  ..y00111........
	defb 004h,091h,001h,031h,001h,0fbh,002h,024h,079h,030h,030h,031h,0feh,010h,091h,090h	; 7925  ...1...$y001....
	defb 090h,0fdh,042h,078h,0feh,001h,0f8h,00bh,0e9h,006h,0ech,0eah,003h,0d1h,040h,0eah	; 7935  ..Bx..........@.
	defb 004h,040h,0eah,005h,041h,0eah,006h,041h,0eah,007h,041h,0eah,008h,047h,0f1h,051h	; 7945  .@..A..A..A..G.Q
	defb 047h,0eah,007h,041h,0eah,006h,041h,0eah,004h,041h,0eah,003h,040h,0eah,002h,040h	; 7955  G..A..A..A..@..@
	defb 0eah,003h,0f0h,0d1h,020h,0eah,004h,020h,0eah,005h,021h,0eah,006h,021h,0eah,007h	; 7965  .... .. ..!..!..
	defb 021h,0eah,008h,027h,0f1h,051h,027h,0eah,007h,021h,0eah,006h,021h,0eah,004h,021h	; 7975  !..'.Q'..!..!..!
	defb 0eah,003h,020h,0eah,002h,020h,0f0h,0fbh,002h,03dh,079h,0feh,001h,0e9h,006h,0c1h	; 7985  .. .. ...=y.....
	defb 0f2h,017h,0f1h,052h,0eah,008h,0ech,0d2h,043h,001h,073h,041h,051h,07dh,043h,023h	; 7995  ...R....C.sAQ}C#
	defb 095h,051h,071h,099h,073h,053h,0fbh,002h,095h,079h,0d3h,090h,0eah,007h,0d3h,091h	; 79a5  .Qq.sS...y......
	defb 0fbh,005h,0b3h,079h,040h,070h,091h,0fbh,007h,0bbh,079h,040h,070h,091h,071h,071h	; 79b5  ...y@p....y@p.qq
	defb 071h,071h,071h,071h,020h,040h,071h,0fbh,002h,0c3h,079h,091h,0fbh,006h,0d0h,079h	; 79c5  qqqq @q...y....y
	defb 040h,070h,091h,0fbh,007h,0d7h,079h,040h,070h,091h,071h,071h,071h,071h,071h,071h	; 79d5  @p....y@p.qqqqqq
	defb 020h,040h,071h,071h,071h,071h,071h,071h,071h,020h,040h,070h,0feh,001h,0e9h,006h	; 79e5   @qqqqqqq @p....
	defb 0c1h,0f8h,00bh,0f2h,017h,0f1h,052h,0eah,008h,0ech,0d2h,043h,001h,073h,041h,051h	; 79f5  ......R....C.sAQ
	defb 079h,093h,073h,055h,0e9h,00ch,0d1h,000h,007h,0e9h,006h,0d2h,091h,0d1h,053h,055h	; 7a05  y.sU..........SU
	defb 071h,043h,001h,021h,041h,053h,071h,043h,001h,021h,041h,053h,071h,009h,0fbh,002h	; 7a15  qC.!ASqC.!ASq...
	defb 020h,07ah,053h,071h,043h,001h,021h,041h,053h,071h,043h,001h,021h,041h,053h,071h	; 7a25   zSqC.!ASqC.!ASq
	defb 009h,053h,071h,007h,0feh,001h,0e9h,006h,0c1h,0f8h,00bh,0e9h,006h,0eah,006h,0ech	; 7a35  .Sq.............
	defb 0d2h,0b1h,0eah,007h,0b1h,0eah,008h,0b1h,0eah,005h,0d1h,001h,0eah,001h,003h,0eah	; 7a45  ................
	defb 006h,0d2h,0b1h,0eah,007h,0b1h,0eah,008h,0b1h,0eah,005h,0d1h,001h,0eah,001h,003h	; 7a55  ................
	defb 0eah,008h,023h,003h,025h,0e9h,00ch,048h,0e9h,006h,0eah,008h,023h,043h,0eah,006h	; 7a65  ..#.%..H....#C..
	defb 0d2h,0b1h,0eah,007h,0b1h,0eah,008h,0b1h,0eah,005h,0d1h,001h,0eah,001h,003h,0eah	; 7a75  ................
	defb 006h,0d2h,0b1h,0eah,007h,0b1h,0eah,008h,0b1h,0eah,005h,0d1h,001h,0eah,001h,003h	; 7a85  ................
	defb 0eah,008h,023h,003h,025h,0e9h,00ch,049h,0e9h,004h,0ech,0eah,001h,045h,0f9h,017h	; 7a95  ..#.%..I.....E..
	defb 0ffh,0feh,001h,0e9h,006h,0cfh,0fbh,00eh,0a6h,07ah,0fdh,039h,079h,0feh,001h,0f8h	; 7aa5  .........z.9y...
	defb 023h,0eah,00ch,0dbh,003h,0ebh,021h,080h,0e9h,006h,0d3h,001h,0fbh,00ch,0c0h,07ah	; 7ab5  #.....!........z
	defb 000h,000h,001h,001h,001h,0d4h,0a1h,0fbh,00ch,0cbh,07ah,0a0h,0a0h,0a1h,0a1h,0a1h	; 7ac5  ..........z.....
	defb 0d3h,001h,0fbh,00ch,0d5h,07ah,000h,000h,001h,001h,001h,0d4h,0a1h,0fbh,00ch,0e1h	; 7ad5  .....z..........
	defb 07ah,0a0h,0a0h,0a1h,0a0h,0a0h,0a1h,0feh,001h,0f8h,023h,0eah,00ch,0dbh,003h,0ebh	; 7ae5  z.........#.....
	defb 021h,080h,0e9h,006h,0d3h,001h,0fbh,00ch,0fah,07ah,000h,000h,001h,001h,001h,0d4h	; 7af5  !........z......
	defb 0a1h,0fbh,00ch,005h,07bh,0a0h,0a0h,0a1h,0a1h,0a1h,0d3h,001h,0fbh,00ch,010h,07bh	; 7b05  ....{..........{
	defb 000h,000h,001h,001h,001h,0d4h,0a1h,0fbh,00ch,01bh,07bh,0a0h,0a0h,0a1h,0a1h,0a1h	; 7b15  ..........{.....
	defb 0eah,00dh,0d4h,091h,091h,0fbh,005h,029h,07bh,040h,070h,091h,0fbh,007h,030h,07bh	; 7b25  .......){@p...0{
	defb 040h,070h,091h,071h,071h,071h,071h,071h,071h,020h,040h,071h,0fbh,002h,038h,07bh	; 7b35  @p.qqqqqq @q..8{
	defb 091h,091h,091h,091h,091h,091h,040h,070h,091h,091h,091h,091h,091h,091h,091h,040h	; 7b45  ......@p.......@
	defb 070h,091h,071h,071h,071h,071h,071h,071h,020h,040h,071h,071h,071h,071h,071h,071h	; 7b55  p.qqqqqq @qqqqqq
	defb 071h,020h,040h,071h,0feh,001h,0f8h,023h,0eah,00ch,0dbh,003h,0ebh,021h,080h,0e9h	; 7b65  q @q...#.....!..
	defb 006h,0d3h,001h,0fbh,00ch,077h,07bh,000h,000h,001h,001h,001h,0d4h,051h,0fbh,00ch	; 7b75  .....w{......Q..
	defb 082h,07bh,050h,050h,051h,051h,051h,0d3h,001h,0d2h,001h,0fbh,008h,08ch,07bh,0d4h	; 7b85  .{PPQQQ.......{.
	defb 051h,0d3h,051h,0fbh,004h,094h,07bh,0d4h,071h,0d3h,071h,0fbh,004h,09ch,07bh,0d3h	; 7b95  Q.Q...{.q.q...{.
	defb 001h,0d2h,001h,0fbh,008h,0a4h,07bh,0d4h,051h,0d3h,051h,0fbh,004h,0ach,07bh,0d4h	; 7ba5  ......{.Q.Q...{.
	defb 071h,0d3h,071h,0fbh,004h,0b4h,07bh,0feh,001h,0f8h,023h,0eah,00ch,0dbh,003h,0ebh	; 7bb5  q.q...{...#.....
	defb 021h,080h,0e9h,006h,0d4h,091h,091h,091h,091h,091h,091h,090h,090h,091h,081h,081h	; 7bc5  !...............
	defb 081h,081h,081h,081h,080h,080h,081h,071h,071h,071h,071h,071h,071h,070h,070h,071h	; 7bd5  .......qqqqqqppq
	defb 061h,061h,061h,061h,051h,051h,051h,051h,091h,091h,091h,091h,091h,091h,090h,090h	; 7be5  aaaaQQQQ........
	defb 091h,071h,071h,071h,071h,071h,071h,070h,070h,071h,0d3h,001h,001h,001h,001h,001h	; 7bf5  .qqqqqqppq......
	defb 001h,000h,000h,001h,0d4h,071h,0fbh,006h,009h,07ch,080h,080h,081h,0f8h,023h,0e9h	; 7c05  .....q...|....#.
	defb 006h,0dbh,003h,0eah,00dh,0ebh,021h,080h,0d4h,091h,091h,091h,091h,091h,091h,040h	; 7c15  ......!........@
	defb 070h,091h,091h,091h,091h,091h,091h,091h,040h,070h,091h,071h,071h,071h,071h,071h	; 7c25  p.......@p.qqqqq
	defb 071h,020h,040h,071h,071h,071h,071h,071h,071h,071h,020h,040h,071h,091h,091h,091h	; 7c35  q @qqqqqqq @q...
	defb 091h,091h,091h,040h,070h,091h,091h,091h,091h,091h,091h,091h,040h,070h,091h,071h	; 7c45  ...@p.......@p.q
	defb 071h,071h,071h,071h,071h,020h,040h,071h,071h,071h,071h,071h,071h,071h,020h,040h	; 7c55  qqqqq @qqqqqqq @
	defb 071h,051h,051h,051h,051h,051h,051h,000h,020h,051h,071h,071h,071h,071h,071h,071h	; 7c65  qQQQQQQ. Qqqqqqq
	defb 020h,040h,071h,081h,081h,081h,081h,081h,081h,030h,050h,081h,0a1h,0a1h,0a1h,0a1h	; 7c75   @q......0P.....
	defb 0a1h,0a1h,050h,070h,0a1h,0d3h,002h,0cch,0cfh,0fdh,0b2h,07ah,0feh,001h,0f8h,00bh	; 7c85  ..Pp.......z....
	defb 0f0h,0e9h,006h,0ech,0eah,003h,0d1h,040h,0eah,004h,040h,0eah,005h,041h,0eah,006h	; 7c95  .......@..@..A..
	defb 041h,0eah,007h,041h,0eah,008h,047h,047h,0eah,007h,041h,0eah,006h,041h,0eah,004h	; 7ca5  A..A..GG..A..A..
	defb 041h,0eah,003h,040h,0eah,002h,040h,0eah,003h,0d1h,020h,0eah,004h,020h,0eah,005h	; 7cb5  A..@..@... .. ..
	defb 021h,0eah,006h,021h,0eah,007h,021h,0eah,008h,027h,027h,0eah,007h,021h,0eah,006h	; 7cc5  !..!..!..''..!..
	defb 021h,0eah,004h,021h,0eah,003h,020h,0eah,002h,020h,0f0h,0fbh,002h,091h,07ch,0feh	; 7cd5  !..!.. .. ....|.
	defb 001h,0f8h,00bh,0f2h,017h,0f1h,053h,0e9h,006h,0eah,00ah,0ebh,003h,060h,0d2h,043h	; 7ce5  ......S......`.C
	defb 001h,073h,041h,051h,07bh,0ech,0eah,002h,071h,0eah,00ah,0ebh,003h,060h,043h,023h	; 7cf5  .sAQ{...q....`C#
	defb 095h,051h,071h,097h,0ech,0eah,002h,091h,0eah,00ah,0ddh,026h,032h,073h,053h,0fbh	; 7d05  .Qq........&2sS.
	defb 002h,0e6h,07ch,0ebh,031h,081h,0f8h,017h,0dbh,002h,0d3h,091h,0fbh,006h,01fh,07dh	; 7d15  ..|.1..........}
	defb 040h,070h,091h,0fbh,007h,027h,07dh,040h,070h,091h,071h,071h,071h,071h,071h,071h	; 7d25  @p...'}@p.qqqqqq
	defb 020h,040h,071h,0fbh,002h,02fh,07dh,091h,0fbh,006h,03ch,07dh,040h,070h,091h,0fbh	; 7d35   @q../}...<}@p..
	defb 007h,043h,07dh,040h,070h,091h,071h,071h,071h,071h,071h,071h,020h,040h,071h,0fbh	; 7d45  .C}@p.qqqqqq @q.
	defb 002h,04bh,07dh,0feh,001h,0f8h,00bh,0f2h,017h,0f1h,053h,0e9h,006h,0eah,00ah,0ebh	; 7d55  .K}.......S.....
	defb 003h,060h,0d2h,043h,001h,073h,041h,051h,077h,0ech,0eah,002h,071h,0eah,00ah,0ebh	; 7d65  .`.C.sAQw...q...
	defb 002h,060h,093h,073h,055h,0e9h,00ch,0d1h,000h,006h,0ech,0eah,001h,000h,0e9h,006h	; 7d75  .`.sU...........
	defb 0eah,00ah,0ebh,002h,060h,0d2h,091h,0d1h,053h,055h,071h,043h,001h,021h,041h,053h	; 7d85  ....`...SUqC.!AS
	defb 071h,043h,001h,021h,041h,053h,071h,007h,0ech,0eah,001h,001h,0eah,00ah,0ebh,002h	; 7d95  qC.!ASq.........
	defb 060h,0fbh,002h,09ah,07dh,053h,071h,043h,001h,021h,041h,053h,071h,043h,001h,021h	; 7da5  `...}SqC.!ASqC.!
	defb 041h,053h,071h,007h,0ech,0eah,001h,001h,0eah,00ah,0ebh,002h,060h,0fbh,002h,0b6h	; 7db5  ASq.........`...
	defb 07dh,0feh,001h,0f0h,0f8h,00bh,0e9h,006h,0eah,007h,0ech,0d2h,0b1h,0eah,008h,0b1h	; 7dc5  }...............
	defb 0eah,009h,0b1h,0eah,00ah,0ebh,004h,060h,0d1h,001h,0ech,0eah,001h,003h,0eah,007h	; 7dd5  .......`........
	defb 0d2h,0b1h,0eah,008h,0b1h,0eah,009h,0b1h,0eah,00ah,0ebh,004h,080h,0d1h,001h,0ech	; 7de5  ................
	defb 0eah,001h,003h,0ebh,002h,060h,0eah,00ah,023h,003h,0ebh,004h,060h,025h,0e9h,00ch	; 7df5  .....`..#...`%..
	defb 047h,0ech,0eah,001h,040h,0e9h,006h,0eah,00ah,0ddh,026h,032h,023h,043h,0ech,0eah	; 7e05  G...@.....&2#C..
	defb 007h,0d2h,0b1h,0eah,008h,0b1h,0eah,009h,0b1h,0eah,00ah,0ebh,004h,060h,0d1h,001h	; 7e15  .............`..
	defb 0ech,0eah,001h,003h,0eah,007h,0d2h,0b1h,0eah,008h,0b1h,0eah,009h,0b1h,0eah,00ah	; 7e25  ................
	defb 0ebh,004h,060h,0d1h,001h,0ech,0eah,001h,003h,0eah,00ah,0ebh,002h,060h,023h,003h	; 7e35  ..`..........`#.
	defb 0ebh,004h,060h,025h,0e9h,00ch,04ah,0e9h,004h,0ech,0eah,001h,045h,0feh,001h,0f8h	; 7e45  ..`%..J.....E...
	defb 017h,0e9h,006h,0eah,00ah,0ebh,031h,080h,0dbh,002h,0d3h,091h,0fbh,006h,060h,07eh	; 7e55  ......1.......`~
	defb 040h,070h,091h,0fbh,007h,067h,07eh,040h,070h,091h,071h,071h,071h,071h,071h,071h	; 7e65  @p...g~@p.qqqqqq
	defb 020h,040h,071h,0fbh,002h,06fh,07eh,091h,0fbh,006h,07ch,07eh,040h,070h,091h,0fbh	; 7e75   @q..o~...|~@p..
	defb 007h,083h,07eh,040h,070h,091h,071h,071h,071h,071h,071h,071h,020h,040h,071h,0fbh	; 7e85  ..~@p.qqqqqq @q.
	defb 002h,08bh,07eh,051h,0fbh,006h,098h,07eh,000h,020h,051h,071h,0fbh,006h,0a0h,07eh	; 7e95  ..~Q...~. Qq...~
	defb 020h,040h,071h,081h,0fbh,006h,0a8h,07eh,030h,050h,081h,0a1h,0fbh,006h,0b0h,07eh	; 7ea5   @q....~0P.....~
	defb 050h,070h,0a1h,0d2h,002h,0cch,0cfh,0fdh,091h,07ch,0feh,001h,0f8h,00bh,0f0h,0e9h	; 7eb5  Pp.......|......
	defb 006h,0ech,0eah,003h,0d1h,000h,0eah,004h,000h,0eah,005h,001h,0eah,006h,001h,0eah	; 7ec5  ................
	defb 007h,001h,0eah,008h,007h,0f1h,051h,007h,0eah,007h,001h,0eah,006h,001h,0eah,004h	; 7ed5  ......Q.........
	defb 001h,0eah,003h,000h,0eah,002h,000h,0eah,003h,0f0h,0d2h,0a0h,0eah,004h,0a0h,0eah	; 7ee5  ................
	defb 005h,0a1h,0eah,006h,0a1h,0eah,007h,0a1h,0eah,008h,0a7h,0f1h,051h,0a7h,0eah,007h	; 7ef5  ............Q...
	defb 0a1h,0eah,006h,0a1h,0eah,004h,0a1h,0eah,003h,0a0h,0eah,002h,0a0h,0f0h,0fbh,002h	; 7f05  ................
	defb 0bfh,07eh,0feh,001h,0f8h,00bh,0f2h,017h,0f1h,053h,0e9h,006h,0eah,00ah,0ebh,003h	; 7f15  .~.......S......
	defb 060h,0d2h,003h,0d3h,071h,0d2h,043h,001h,021h,04bh,0ech,0eah,002h,041h,0eah,00ah	; 7f25  `...q.C.!K...A..
	defb 0ebh,003h,060h,003h,0d3h,0a3h,0d2h,055h,021h,041h,057h,0ech,0eah,002h,051h,0eah	; 7f35  ..`....U!AW...Q.
	defb 00ah,0ddh,026h,032h,043h,023h,0fbh,002h,019h,07fh,0ddh,027h,032h,0eah,00ah,0f8h	; 7f45  ..&2C#.....'2...
	defb 002h,0d2h,095h,0b5h,0d1h,003h,025h,005h,0d2h,0b3h,095h,0b5h,0d1h,003h,0c1h,045h	; 7f55  ......%........E
	defb 023h,0d2h,0b3h,0d2h,095h,0b5h,0d1h,003h,025h,005h,021h,041h,055h,049h,051h,0eah	; 7f65  #.......%.!AUIQ.
	defb 004h,0e9h,002h,0ech,0d2h,050h,060h,070h,080h,090h,0a0h,0eah,005h,0b0h,0d1h,000h	; 7f75  .....P`p........
	defb 010h,020h,030h,040h,0e9h,006h,0eah,00ah,0ddh,027h,032h,079h,0dch,0feh,001h,0f8h	; 7f85  . 0@.....'2y....
	defb 00bh,0f2h,017h,0f1h,053h,0e9h,006h,0eah,00ah,0ebh,003h,060h,0d2h,003h,0d3h,071h	; 7f95  ....S......`...q
	defb 0d2h,043h,001h,021h,047h,0ech,0eah,002h,041h,0eah,00ah,0ebh,002h,060h,053h,043h	; 7fa5  .C.!G...A....`SC
	defb 005h,0e9h,00ch,090h,096h,0ech,0eah,001h,090h,0e9h,006h,0eah,00ah,0ebh,002h,060h	; 7fb5  ...............`
	defb 0d2h,051h,0d1h,003h,005h,041h,003h,0d2h,071h,0b1h,0d1h,001h,003h,041h,003h,0d2h	; 7fc5  .Q...A..q....A..
	defb 071h,0b1h,0d1h,001h,0d1h,003h,001h,0d2h,057h,0ech,0eah,001h,051h,0eah,00ah,0ebh	; 7fd5  q.......W...Q...
	defb 002h,060h,0d1h,003h,001h,0d2h,077h,0ech,0eah,001h,071h,0eah,00ah,0ebh,002h,060h	; 7fe5  .`....w...q....`
	defb 0d1h,003h,041h,003h,0d2h,071h,0b1h,0d1h,001h,003h,041h,003h,0d2h,071h,0b1h,0d1h	; 7ff5  ..A..q....A..q..
	defb 001h,0d1h,003h,001h,0d2h,057h,0ech,0eah,001h,051h,0eah,00ah,0ebh,002h,060h,0d1h	; 8005  .....W...Q....`.
	defb 003h,001h,0d2h,073h,0f8h,01dh,0eah,004h,0d2h,070h,090h,0b0h,0d1h,000h,020h,040h	; 8015  ...s.....p.... @
	defb 0feh,001h,0f0h,0f8h,00bh,0e9h,006h,0eah,006h,0ech,0d2h,041h,0eah,007h,041h,0eah	; 8025  ...........A..A.
	defb 008h,041h,0eah,009h,0ebh,004h,060h,041h,0ech,0eah,001h,043h,0eah,006h,041h,0eah	; 8035  .A....`A...C..A.
	defb 007h,041h,0eah,008h,041h,0eah,009h,0ebh,004h,080h,081h,0ech,0eah,001h,083h,0ebh	; 8045  .A..A...........
	defb 002h,060h,0eah,00ah,043h,043h,0ebh,004h,060h,045h,079h,0eah,003h,0ech,065h,0eah	; 8055  .`..CC..`Ey...e.
	defb 001h,061h,0e9h,006h,0eah,00ah,0ddh,026h,032h,0d2h,093h,093h,0ech,0eah,006h,0d2h	; 8065  .a.....&2.......
	defb 041h,0eah,007h,041h,0eah,008h,041h,0eah,009h,0ebh,004h,060h,041h,0ech,0eah,001h	; 8075  A..A..A....`A...
	defb 043h,0eah,006h,041h,0eah,007h,041h,0eah,008h,041h,0eah,009h,0ebh,004h,060h,041h	; 8085  C..A..A..A....`A
	defb 0ech,0eah,001h,043h,0eah,00ah,0ebh,002h,060h,0b3h,093h,0ebh,004h,060h,0b5h,0d1h	; 8095  ...C....`....`..
	defb 0e9h,00ch,00ah,0e9h,004h,0ech,0eah,001h,005h,0feh,001h,0f8h,015h,0e9h,006h,0f2h	; 80a5  ................
	defb 020h,0f1h,052h,0eah,00ah,0dbh,001h,0ebh,001h,041h,0d2h,093h,0d1h,041h,023h,003h	; 80b5   .R......A...A#.
	defb 0d2h,0b1h,0d1h,023h,001h,0d2h,0b3h,0d1h,001h,0d2h,0b1h,091h,0ddh,026h,032h,0d1h	; 80c5  ...#.........&2.
	defb 045h,0d2h,0b5h,0e9h,00ch,0ddh,027h,032h,0d1h,049h,0e9h,006h,0ebh,001h,041h,0d2h	; 80d5  E.....'2.I....A.
	defb 093h,0d1h,041h,023h,003h,0d2h,0b1h,0d1h,023h,001h,0d2h,0b3h,0d1h,001h,0d2h,0b1h	; 80e5  ..A#....#.......
	defb 091h,0ddh,026h,032h,0d1h,045h,0d2h,0b5h,0d1h,043h,023h,003h,0d2h,0b1h,0d1h,005h	; 80f5  ..&2.E...C#.....
	defb 0d2h,095h,0b5h,0d1h,003h,0d2h,0b5h,079h,0d1h,005h,025h,033h,025h,0d2h,0a9h,0ddh	; 8105  .......y..%3%...
	defb 006h,042h,0eah,008h,0f8h,015h,0d1h,055h,045h,005h,0d2h,075h,053h,043h,0dch,0fdh	; 8115  .B.....UE..uSC..
	defb 0bfh,07eh,0feh,001h,0f8h,015h,0eeh,001h,0f0h,0ech,0e9h,006h,0eah,004h,0d1h,043h	; 8125  .~.............C
	defb 0eah,005h,043h,0eah,006h,043h,0eah,004h,041h,0eah,003h,041h,0eah,002h,041h,0eah	; 8135  ..C..C..A..A..A.
	defb 006h,0ebh,001h,010h,0d2h,071h,0d1h,001h,073h,053h,040h,000h,027h,0ech,0eah,003h	; 8145  .....q..sS@.'...
	defb 023h,0eah,006h,0ebh,001h,010h,0d2h,0a3h,05dh,0ech,0eah,003h,051h,0eah,004h,0d1h	; 8155  #.......]...Q...
	defb 043h,0eah,005h,043h,0eah,006h,043h,0eah,004h,041h,0eah,003h,041h,0eah,002h,041h	; 8165  C..C..C..A..A..A
	defb 0eah,006h,0ebh,001h,010h,0d2h,071h,0d1h,001h,073h,053h,040h,000h,0dbh,001h,0ddh	; 8175  ......q..sS@....
	defb 007h,032h,027h,057h,0a7h,0efh,0d0h,027h,0feh,001h,0eeh,001h,0f8h,015h,0f2h,017h	; 8185  .2'W...'........
	defb 0f1h,053h,0e9h,006h,0eah,00ah,0ebh,004h,060h,0d3h,079h,071h,0d2h,001h,043h,041h	; 8195  .S......`.yq..CA
	defb 051h,073h,0ech,0eah,002h,071h,0eah,00ah,0ddh,017h,032h,003h,027h,057h,095h,0ech	; 81a5  Qs...q....2.'W..
	defb 0eah,002h,091h,0eah,00ah,0ddh,016h,032h,073h,053h,0fbh,002h,091h,081h,0f8h,002h	; 81b5  .......2sS......
	defb 0ddh,017h,032h,0eah,009h,0d2h,045h,075h,093h,0b5h,095h,073h,045h,075h,093h,0c1h	; 81c5  ..2...Eu...sEu..
	defb 0d1h,005h,0d2h,0b3h,073h,0d2h,045h,075h,093h,0b5h,095h,0b1h,0d1h,001h,025h,009h	; 81d5  ....s.Eu......%.
	defb 021h,0e9h,002h,0eah,004h,0ech,0d2h,020h,030h,040h,050h,060h,070h,0eah,005h,080h	; 81e5  !...... 0@P`p...
	defb 090h,0a0h,0b0h,0d1h,000h,010h,0e9h,006h,0eah,009h,0ddh,017h,032h,049h,0feh,001h	; 81f5  ............2I..
	defb 0f8h,015h,0f2h,015h,0f1h,053h,0e9h,006h,0eah,00ah,0ebh,004h,060h,0d3h,079h,071h	; 8205  .....S......`.yq
	defb 0d2h,001h,043h,0ddh,016h,032h,041h,051h,077h,0ech,0eah,002h,071h,0eah,00ah,0f8h	; 8215  ..C..2AQw...q...
	defb 015h,0ebh,002h,060h,0d3h,095h,0e9h,00ch,0d2h,050h,053h,0e9h,006h,0f8h,01dh,0ddh	; 8225  ...`.....PS.....
	defb 026h,032h,055h,0d1h,001h,007h,0eah,00ah,0f8h,015h,0ddh,026h,042h,0d1h,001h,071h	; 8235  &2U........&B..q
	defb 041h,071h,0fbh,004h,042h,082h,0d2h,051h,0d1h,001h,0d2h,091h,0d1h,001h,0fbh,002h	; 8245  Aq..B..Q........
	defb 04bh,082h,0d2h,071h,0d1h,021h,0d2h,0b1h,0d1h,021h,0fbh,002h,057h,082h,0d1h,001h	; 8255  K..q.!...!..W...
	defb 071h,041h,071h,0fbh,004h,063h,082h,0d2h,051h,0d1h,001h,0d2h,091h,0d1h,001h,0fbh	; 8265  qAq..c..Q.......
	defb 002h,06ch,082h,0d2h,071h,0d1h,021h,0d2h,0b1h,0d1h,022h,0f8h,01dh,0ebh,001h,050h	; 8275  .l..q.!..."....P
	defb 0eah,006h,0d2h,070h,090h,0eah,007h,0b0h,0d1h,000h,0eah,008h,020h,040h,050h,0feh	; 8285  ...p........ @P.
	defb 001h,0f8h,015h,0e9h,006h,0dbh,001h,0eah,008h,0ddh,009h,032h,0d2h,09fh,08fh,07fh	; 8295  ...........2....
	defb 067h,057h,09fh,07fh,0d1h,00fh,0d2h,07bh,083h,0feh,001h,0f8h,015h,0dbh,001h,0e9h	; 82a5  gW.....{........
	defb 006h,0f2h,020h,0f1h,052h,0eah,00ah,0ebh,001h,041h,0d2h,043h,091h,093h,093h,071h	; 82b5  .. .R....A.C...q
	defb 093h,091h,073h,091h,071h,041h,0ddh,026h,032h,0b5h,075h,0b3h,0d1h,0b5h,0eeh,001h	; 82c5  ..s.qA.&2.u.....
	defb 049h,0efh,0ebh,001h,041h,0d2h,043h,091h,093h,093h,071h,093h,091h,073h,091h,071h	; 82d5  I...A.C...q..s.q
	defb 041h,0ddh,026h,032h,0b5h,075h,0b3h,0b3h,073h,071h,075h,055h,075h,093h,075h,029h	; 82e5  A.&2.u..squUu.u)
	defb 085h,0a5h,0d1h,003h,0d2h,0a5h,059h,0f8h,015h,0eah,008h,0ddh,006h,042h,0d1h,005h	; 82f5  ......Y......B..
	defb 005h,0d2h,075h,045h,003h,003h,0dch,0fdh,027h,081h,0feh,004h,0d0h,0e9h,005h,091h	; 8305  ..uE....'.......
	defb 001h,031h,001h,091h,091h,031h,001h,0fbh,007h,00fh,083h,091h,031h,031h,091h,031h	; 8315  .1...1......11.1
	defb 090h,030h,030h,030h,030h,030h,0feh,004h,0d0h,0e9h,005h,091h,091h,031h,091h,091h	; 8325  .00000.......1..
	defb 091h,031h,091h,091h,091h,031h,091h,091h,091h,031h,091h,031h,091h,031h,091h,031h	; 8335  .1...1...1.1.1.1
	defb 091h,031h,091h,031h,091h,031h,091h,031h,090h,090h,031h,091h,0fbh,002h,02bh,083h	; 8345  .1.1.1.1..1...+.
	defb 0fdh,00fh,083h,0feh,001h,0e9h,005h,0eah,007h,0ech,0d2h,065h,061h,073h,071h,0eah	; 8355  ...........easq.
	defb 006h,091h,0d1h,023h,0d2h,091h,0d1h,021h,003h,0d2h,091h,0d1h,021h,003h,0d2h,091h	; 8365  ...#...!....!...
	defb 0d1h,021h,003h,0d2h,091h,0d1h,041h,023h,0d2h,091h,0d1h,041h,023h,0d2h,091h,0d1h	; 8375  .!....A#...A#...
	defb 071h,0fbh,002h,058h,083h,0feh,001h,0e9h,005h,0eah,006h,0ech,0d1h,047h,023h,021h	; 8385  q..X.........G#!
	defb 045h,0eah,002h,045h,0eah,006h,021h,0eah,001h,021h,0eah,004h,041h,0eah,001h,041h	; 8395  E..E..!..!..A..A
	defb 0eah,005h,045h,06fh,0eah,003h,065h,0eah,001h,061h,0fbh,002h,08ah,083h,0fdh,058h	; 83a5  ..Eo..e..a.....X
	defb 083h,0feh,001h,0f8h,047h,0f2h,010h,0f1h,053h,0dbh,003h,0e9h,005h,0eah,00ah,0ebh	; 83b5  ....G...S.......
	defb 024h,023h,0d2h,061h,0ech,0eah,002h,061h,0eah,00ah,0ebh,023h,023h,061h,071h,0ech	; 83c5  $#.a...a...##aq.
	defb 0eah,002h,071h,0eah,00ah,0ebh,022h,050h,071h,0f2h,020h,0f1h,052h,091h,0d1h,023h	; 83d5  ..q..."Pq. .R..#
	defb 0d2h,091h,0d1h,021h,003h,0d2h,091h,0d1h,021h,003h,0d2h,091h,0d1h,021h,003h,0d2h	; 83e5  ...!....!....!..
	defb 091h,0d1h,041h,023h,0d2h,091h,0d1h,041h,023h,0d2h,091h,0dch,0ddh,016h,042h,0d1h	; 83f5  ..A#...A#.....B.
	defb 071h,061h,0fbh,002h,0b6h,083h,0dch,0feh,001h,0f8h,047h,0f2h,020h,0f1h,051h,0e9h	; 8405  qa........G. .Q.
	defb 005h,0eah,00ah,0ddh,027h,032h,0d1h,045h,0ebh,032h,030h,023h,021h,047h,0ech,0eah	; 8415  ....'2.E.20#!G..
	defb 003h,041h,0eah,001h,041h,0ebh,021h,020h,0eah,00ah,021h,0ech,0eah,002h,021h,0eah	; 8425  .A..A.! ..!...!.
	defb 00ah,0ebh,021h,020h,041h,0ech,0eah,002h,041h,0eah,00ah,0ebh,022h,030h,045h,06fh	; 8435  ..! A...A..."0Eo
	defb 0ech,0eah,004h,065h,0eah,002h,061h,0eah,001h,061h,0fbh,002h,00eh,084h,0fdh,0b6h	; 8445  ...e..a..a......
	defb 083h,0feh,001h,0f8h,05ch,0e9h,005h,0eah,00fh,0dbh,004h,0ebh,009h,095h,0d4h,021h	; 8455  ....\..........!
	defb 0d3h,021h,0fbh,008h,056h,084h,0d4h,001h,0d3h,001h,0fbh,004h,06bh,084h,0d4h,021h	; 8465  .!..V.......k..!
	defb 0d3h,021h,0fbh,004h,073h,084h,0d4h,021h,0d3h,021h,0fbh,008h,07bh,084h,0d4h,001h	; 8475  .!..s..!.!..{...
	defb 0d3h,001h,0fbh,004h,083h,084h,0d4h,021h,0d3h,021h,0fbh,004h,08bh,084h,0feh,001h	; 8485  .......!.!......
	defb 0f8h,05ch,0dbh,004h,0e9h,005h,0eah,00fh,0ebh,009h,095h,0d4h,001h,0d3h,001h,0fbh	; 8495  .\..............
	defb 003h,0a0h,084h,0d4h,001h,0d3h,003h,001h,0d4h,041h,0d3h,041h,0d4h,051h,0d3h,051h	; 84a5  .........A.A.Q.Q
	defb 0d4h,071h,0d3h,071h,0d4h,021h,0d3h,021h,0fbh,005h,0b9h,084h,0d4h,001h,0d3h,001h	; 84b5  .q.q.!.!........
	defb 0d5h,0b1h,0d4h,0b1h,0d5h,091h,0d4h,091h,0d4h,001h,0d3h,001h,0fbh,003h,0cdh,084h	; 84c5  ................
	defb 0d4h,001h,0d3h,003h,001h,0d4h,041h,0d3h,041h,0d4h,051h,0d3h,051h,0d4h,071h,0d3h	; 84d5  ......A.A.Q.Q.q.
	defb 071h,0d4h,021h,0d3h,021h,0fbh,005h,0e6h,084h,0d4h,001h,0d3h,001h,0d5h,0b1h,0d4h	; 84e5  q.!.!...........
	defb 0b0h,0b0h,0d5h,091h,0d4h,091h,0fdh,056h,084h,0feh,001h,0f8h,00bh,0f2h,010h,0f1h	; 84f5  .......V........
	defb 053h,0dbh,003h,0e9h,005h,0eah,00ah,0ebh,024h,023h,0d2h,021h,0ech,0eah,002h,021h	; 8505  S.......$#.!...!
	defb 0eah,00ah,0ebh,023h,023h,021h,021h,0ech,0eah,002h,021h,0eah,00ah,0ebh,022h,050h	; 8515  ...##!!...!..."P
	defb 021h,0f2h,020h,0f1h,052h,061h,063h,061h,091h,093h,061h,091h,093h,041h,091h,093h	; 8525  !. .Raca..a..A..
	defb 041h,091h,093h,061h,091h,093h,061h,0dch,0ddh,016h,042h,0d1h,021h,021h,0fbh,002h	; 8535  A..a..a...B.!!..
	defb 0feh,084h,0dch,0feh,001h,0f8h,00bh,0f2h,020h,0f1h,051h,0e9h,005h,0eah,00ah,0ddh	; 8545  ........ .Q.....
	defb 027h,032h,0d1h,005h,0ebh,032h,030h,0d2h,093h,091h,0d1h,007h,0ech,0eah,003h,001h	; 8555  '2...20.........
	defb 0eah,001h,001h,0ebh,021h,020h,0eah,00ah,0d2h,071h,0ech,0eah,001h,071h,0eah,00ah	; 8565  ....! ...q...q..
	defb 0ebh,021h,020h,0d1h,001h,0ech,0eah,001h,001h,0eah,00ah,0ebh,022h,030h,005h,02fh	; 8575  .! ........."0./
	defb 0ech,0eah,004h,025h,0eah,002h,021h,0eah,001h,021h,0fbh,002h,048h,085h,0fdh,0feh	; 8585  ...%..!..!..H...
	defb 084h,0feh,001h,0e9h,005h,0eah,005h,0ebh,000h,078h,0f8h,00bh,0d3h,090h,0c0h,0d2h	; 8595  .........x......
	defb 090h,0d3h,090h,0fbh,007h,0a2h,085h,090h,0c0h,0d2h,070h,0d3h,070h,070h,0c0h,0d2h	; 85a5  ..........p.pp..
	defb 070h,0d3h,070h,0fbh,004h,0b2h,085h,090h,0c0h,0d2h,090h,0d3h,090h,0fbh,00bh,0bch	; 85b5  p.p.............
	defb 085h,090h,0c0h,0d2h,070h,0d3h,070h,070h,0c0h,0d2h,070h,0d3h,070h,0fbh,004h,0cch	; 85c5  ....p.pp..p.p...
	defb 085h,090h,0c0h,0d2h,090h,0d3h,090h,0fbh,004h,0d6h,085h,0feh,001h,0f8h,003h,0f1h	; 85d5  ................
	defb 051h,0e9h,005h,0eah,003h,0ech,0d3h,041h,0eah,004h,041h,0eah,005h,043h,043h,0eah	; 85e5  Q......A..A..CC.
	defb 004h,043h,0eah,003h,041h,0eah,002h,041h,0edh,004h,0dbh,001h,0ddh,086h,032h,0eah	; 85f5  .C..A..A......2.
	defb 006h,0d4h,073h,0d3h,003h,043h,027h,047h,067h,073h,093h,0dch,0fbh,002h,0eah,085h	; 8605  ..s..C'Ggs......
	defb 0fdh,096h,085h,0feh,004h,0d0h,0e9h,006h,090h,000h,000h,000h,090h,000h,000h,000h	; 8615  ................
	defb 090h,000h,000h,000h,0feh,010h,091h,0feh,004h,000h,000h,090h,000h,000h,000h,090h	; 8625  ................
	defb 000h,000h,000h,090h,000h,000h,000h,0feh,010h,091h,091h,0fdh,018h,086h,0feh,001h	; 8635  ................
	defb 0e9h,006h,0eah,007h,0ebh,001h,010h,0c0h,0d2h,060h,070h,0d1h,060h,070h,0fdh,04dh	; 8645  .........`p.`p.M
	defb 086h,0feh,001h,0f8h,028h,0e9h,006h,0eah,00ah,0ebh,008h,051h,0d4h,001h,0d5h,071h	; 8655  ....(......Q...q
	defb 0d4h,011h,0d5h,071h,0fdh,056h,086h,0feh,001h,0f8h,089h,0c2h,0e9h,006h,0edh,003h	; 8665  ...q.V..........
	defb 0eah,008h,0ebh,086h,030h,0d2h,07fh,06fh,05fh,06fh,0fdh,06ch,086h,0feh,001h,0f8h	; 8675  ....0..o_o.l....
	defb 00bh,0d6h,003h,002h,0e9h,006h,0eah,009h,0ebh,008h,051h,0d2h,001h,0d3h,071h,0d2h	; 8685  ..........Q...q.
	defb 011h,0d3h,071h,0fdh,082h,086h,0feh,001h,0f8h,002h,0e9h,006h,0eah,006h,0ebh,031h	; 8695  ..q............1
	defb 070h,0d2h,060h,070h,0d1h,060h,070h,0fdh,09bh,086h,0feh,004h,0e9h,005h,0d0h,091h	; 86a5  p.`p.`p.........
	defb 001h,031h,001h,001h,091h,031h,091h,0fbh,007h,0b3h,086h,091h,001h,031h,001h,001h	; 86b5  .1...1.......1..
	defb 031h,031h,030h,030h,091h,001h,031h,001h,001h,091h,031h,091h,0fbh,006h,0c9h,086h	; 86c5  1100..1...1.....
	defb 001h,001h,031h,001h,001h,091h,031h,001h,091h,001h,031h,001h,091h,001h,030h,030h	; 86d5  ..1...1...1...00
	defb 030h,030h,0fdh,0afh,086h,0feh,001h,0f2h,013h,0f1h,052h,0e9h,005h,0eah,007h,0ech	; 86e5  00........R.....
	defb 0d3h,091h,0d2h,000h,04bh,020h,000h,0d3h,0b0h,0d2h,020h,08dh,0d3h,090h,0d2h,000h	; 86f5  ....K .... .....
	defb 098h,091h,0d1h,001h,041h,023h,010h,000h,0d2h,0b7h,0fbh,002h,0eah,086h,0feh,001h	; 8705  ....A#..........
	defb 0e9h,005h,0eah,007h,0d3h,097h,095h,0d2h,043h,035h,0d3h,0b9h,095h,095h,0d2h,093h	; 8715  ........C5......
	defb 085h,0e9h,001h,072h,062h,053h,0e9h,005h,045h,0fbh,002h,019h,087h,0fdh,0eah,086h	; 8725  ...rbS..E.......
	defb 0feh,001h,0f8h,064h,0e9h,005h,0eah,00ch,0ebh,009h,084h,0dbh,002h,0d5h,091h,091h	; 8735  ...d............
	defb 091h,091h,091h,091h,091h,091h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0fbh,004h	; 8745  ................
	defb 042h,087h,0d5h,091h,0d4h,091h,0d5h,091h,0d4h,091h,0d5h,091h,0d4h,091h,0d5h,091h	; 8755  B...............
	defb 0d4h,091h,0d5h,0b1h,0d4h,0b1h,0d5h,0b1h,0d4h,0b1h,0d5h,0b1h,0d4h,0b1h,0d5h,0b1h	; 8765  ................
	defb 0d4h,0b1h,0fbh,004h,057h,087h,0fdh,035h,087h,0feh,001h,0f8h,017h,0f2h,00bh,0f1h	; 8775  ....W..5........
	defb 042h,0e9h,005h,0eah,00ah,0dbh,002h,0ebh,071h,073h,0d1h,001h,0d2h,0b1h,091h,0b1h	; 8785  B.......qs......
	defb 0fbh,010h,08fh,087h,0f8h,003h,0eah,00ah,0dch,0ddh,023h,062h,0d1h,001h,0d2h,0b1h	; 8795  ..........#b....
	defb 091h,0b1h,0fbh,010h,0a1h,087h,0fdh,07eh,087h,0feh,001h,0f8h,00bh,0f2h,00bh,0f1h	; 87a5  .......~........
	defb 042h,0e9h,005h,0eah,009h,0dbh,002h,0ebh,071h,073h,0d2h,041h,021h,001h,021h,0fbh	; 87b5  B.......qs.A!.!.
	defb 010h,0bfh,087h,0f8h,085h,0c2h,0eah,006h,0ebh,084h,010h,0d2h,09fh,0eah,005h,09fh	; 87c5  ................
	defb 0fbh,003h,0c8h,087h,0e9h,00ah,0f8h,085h,0c1h,0eah,006h,09fh,0fdh,0aeh,087h,0feh	; 87d5  ................
	defb 001h,0f8h,002h,0f2h,013h,0f1h,052h,0e9h,005h,0eah,005h,0ech,0d3h,090h,0d2h,000h	; 87e5  ......R.........
	defb 0eah,008h,0edh,005h,0ebh,081h,030h,04bh,0ech,0eah,005h,020h,000h,0d3h,0b0h,0d2h	; 87f5  ......0K... ....
	defb 020h,0eah,008h,0ebh,081h,030h,089h,0ech,0eah,003h,081h,0eah,001h,081h,0eah,006h	; 8805   ....0..........
	defb 0d3h,090h,0d2h,000h,0eah,009h,0ebh,081h,030h,097h,091h,0d1h,001h,041h,023h,010h	; 8815  ........0....A#.
	defb 000h,0d2h,0b5h,0ech,0eah,004h,0b1h,0eah,002h,0b1h,0fbh,002h,0e8h,087h,0feh,001h	; 8825  ................
	defb 0f8h,01ch,0f2h,010h,0f1h,063h,0e9h,005h,0eah,00bh,0dbh,001h,0ddh,036h,032h,0d3h	; 8835  .....c.......62.
	defb 095h,095h,0d2h,043h,035h,0d3h,0b9h,095h,095h,0d2h,093h,085h,0e9h,001h,072h,062h	; 8845  ...C5.........rb
	defb 053h,0e9h,005h,047h,0fbh,002h,041h,088h,0fdh,0e4h,087h,0feh,001h,0e9h,008h,0cfh	; 8855  S..G..A.........
	defb 0cfh,0feh,004h,0d0h,0e9h,008h,000h,000h,000h,000h,0fbh,008h,06bh,088h,0feh,004h	; 8865  ............k...
	defb 090h,000h,000h,000h,030h,000h,000h,000h,0fbh,002h,075h,088h,090h,090h,000h,000h	; 8875  ....0.....u.....
	defb 030h,000h,000h,090h,000h,090h,090h,000h,030h,000h,000h,000h,0feh,004h,0d0h,0e9h	; 8885  0.......0.......
	defb 008h,090h,000h,030h,090h,0fbh,003h,096h,088h,090h,000h,030h,030h,090h,000h,030h	; 8895  ...0.......00..0
	defb 090h,0fbh,003h,0a2h,088h,090h,000h,030h,030h,090h,000h,030h,090h,0fbh,003h,0aeh	; 88a5  .......00..0....
	defb 088h,090h,000h,030h,030h,090h,000h,030h,090h,0fbh,002h,0bah,088h,090h,030h,030h	; 88b5  ...00..0......00
	defb 030h,030h,030h,030h,030h,090h,000h,030h,090h,0fbh,003h,0cah,088h,090h,000h,030h	; 88c5  00000..0.......0
	defb 030h,090h,000h,030h,090h,0fbh,003h,0d6h,088h,030h,030h,030h,030h,0feh,001h,0e9h	; 88d5  0..0.....0000...
	defb 002h,0cfh,0c9h,0cfh,0c9h,0feh,004h,033h,033h,033h,033h,0feh,010h,063h,073h,083h	; 88e5  .......3333..cs.
	defb 093h,0fdh,091h,088h,0feh,001h,0f1h,037h,0e9h,008h,0ech,0eah,007h,0d3h,072h,0eah	; 88f5  .......7......r.
	defb 006h,070h,0eah,005h,070h,0eah,003h,072h,0fbh,008h,000h,089h,0eah,006h,072h,0eah	; 8905  .p..p..r......r.
	defb 005h,070h,0eah,004h,070h,0eah,002h,072h,0eah,006h,072h,0eah,005h,071h,0eah,002h	; 8915  .p..p..r..r..q..
	defb 072h,0eah,005h,072h,0eah,004h,071h,0eah,001h,072h,0eah,004h,072h,0eah,001h,074h	; 8925  r..r..q..r..r..t
	defb 0feh,001h,0f2h,009h,0f1h,041h,0e9h,008h,0eah,007h,0ech,0c1h,0d1h,012h,0d2h,082h	; 8935  .....A..........
	defb 0d1h,001h,0fbh,003h,041h,089h,0d1h,012h,0d2h,082h,0d1h,011h,032h,0d2h,0a2h,0d1h	; 8945  ....A.......2...
	defb 021h,0fbh,004h,051h,089h,052h,002h,041h,052h,002h,041h,072h,022h,051h,072h,022h	; 8955  !..Q.R.AR.Ar"Qr"
	defb 0feh,001h,0e9h,008h,0d6h,003h,006h,0e9h,001h,0eah,008h,0d0h,050h,070h,050h,070h	; 8965  ............PpPp
	defb 051h,0eah,002h,051h,0eah,007h,000h,020h,000h,020h,001h,0eah,002h,001h,0eah,007h	; 8975  Q..Q... . ......
	defb 030h,050h,030h,050h,031h,0eah,002h,031h,0eah,007h,000h,020h,000h,020h,001h,0eah	; 8985  0P0P1..1... . ..
	defb 002h,001h,0eah,007h,020h,040h,020h,040h,021h,0eah,001h,023h,0c9h,0fbh,002h,06ch	; 8995  .... @ @!..#...l
	defb 089h,0d8h,0e9h,002h,0cfh,0cfh,0fdh,035h,089h,0feh,001h,0f8h,064h,0e9h,008h,0cfh	; 89a5  .......5....d...
	defb 0cfh,0ebh,009h,040h,0dbh,006h,0eah,00fh,0d4h,010h,0d5h,080h,0d4h,010h,0d5h,080h	; 89b5  ...@............
	defb 0b0h,080h,0a0h,080h,0b0h,080h,0d4h,010h,0d5h,080h,0b0h,080h,0a0h,080h,0fbh,004h	; 89c5  ................
	defb 0bdh,089h,0feh,001h,0f8h,064h,0e9h,008h,0ebh,009h,040h,0dbh,006h,0eah,00fh,0d4h	; 89d5  .....d....@.....
	defb 010h,0d5h,080h,0d4h,010h,0d5h,080h,0b0h,080h,0a0h,080h,0b0h,080h,0d4h,010h,0d5h	; 89e5  ................
	defb 080h,0b0h,080h,0a0h,080h,0fbh,002h,0e4h,089h,0d4h,030h,0d5h,0a0h,0d4h,030h,0d5h	; 89f5  ..........0...0.
	defb 0a0h,0d4h,010h,0d5h,0a0h,0d4h,000h,0d5h,0a0h,0d4h,010h,0d5h,0a0h,0d4h,030h,0d5h	; 8a05  ..............0.
	defb 0a0h,0d4h,010h,0d5h,0a0h,0d4h,000h,0d5h,0a0h,0fbh,002h,0feh,089h,0d4h,050h,000h	; 8a15  ..............P.
	defb 050h,000h,030h,000h,020h,000h,030h,000h,050h,000h,030h,000h,020h,000h,070h,020h	; 8a25  P.0. .0.P.0. .p
	defb 070h,020h,050h,020h,040h,020h,050h,020h,070h,020h,050h,020h,040h,020h,0feh,001h	; 8a35  p P @ P p P @ ..
	defb 0e9h,002h,0f8h,005h,0d0h,0cfh,0c9h,0cfh,0c9h,0c3h,0feh,004h,053h,053h,053h,053h	; 8a45  ............SSSS
	defb 063h,073h,083h,0fdh,0d7h,089h,0feh,001h,0f8h,052h,0f1h,036h,0e9h,008h,0ech,0eah	; 8a55  cs.......R.6....
	defb 008h,0d3h,0d6h,010h,009h,072h,0d8h,0eah,00ah,070h,0eah,004h,070h,0eah,002h,072h	; 8a65  .....r...p..p..r
	defb 0fbh,008h,064h,08ah,0d6h,010h,009h,0eah,007h,072h,0d8h,0eah,006h,070h,0eah,004h	; 8a75  ..d......r...p..
	defb 070h,0eah,001h,072h,0d6h,010h,009h,0eah,005h,072h,0d8h,0eah,004h,071h,0eah,001h	; 8a85  p..r.....r...q..
	defb 072h,0d6h,010h,009h,0eah,003h,072h,0d8h,0eah,002h,071h,0eah,001h,072h,0eah,002h	; 8a95  r.....r...q..r..
	defb 072h,0eah,001h,074h,0feh,001h,0f8h,085h,0c3h,0e9h,008h,0d6h,00ah,006h,0f2h,010h	; 8aa5  r..t............
	defb 0f1h,066h,0eah,005h,0ech,0d2h,059h,0f8h,00dh,0eah,004h,055h,0fbh,002h,0abh,08ah	; 8ab5  .f....Y....U....
	defb 0f8h,085h,0c3h,0eah,005h,079h,0f8h,00dh,0eah,004h,075h,0fbh,002h,0c5h,08ah,0f8h	; 8ac5  .....y....u.....
	defb 085h,0c3h,0eah,005h,099h,0f8h,00dh,0eah,004h,095h,0f8h,085h,0c3h,0b9h,0f8h,00dh	; 8ad5  ................
	defb 0eah,004h,0b5h,0feh,001h,0f8h,023h,0e9h,008h,0d6h,003h,006h,0e9h,001h,0eah,00ah	; 8ae5  ......#.........
	defb 0d1h,050h,070h,050h,070h,051h,0eah,002h,051h,0eah,00ah,000h,020h,000h,020h,001h	; 8af5  .PpPpQ..Q... . .
	defb 0eah,002h,001h,0eah,00ah,030h,050h,030h,050h,031h,0eah,002h,031h,0eah,00ah,000h	; 8b05  .....0P0P1..1...
	defb 020h,000h,020h,001h,0eah,002h,001h,0eah,00ah,020h,040h,020h,040h,021h,0eah,001h	; 8b15   . ...... @ @!..
	defb 023h,0feh,002h,0e0h,00ah,0fbh,002h,0e8h,08ah,0feh,001h,0e9h,002h,0cfh,0cfh,0fdh	; 8b25  #...............
	defb 0a9h,08ah,0feh,001h,0eeh,001h,0f8h,052h,0f1h,039h,0e9h,008h,0ech,0eah,009h,0d3h	; 8b35  .......R.9......
	defb 072h,0eah,008h,070h,0eah,005h,070h,0eah,002h,072h,0fbh,008h,042h,08bh,0eah,007h	; 8b45  r..p..p..r..B...
	defb 072h,0eah,006h,070h,0eah,004h,070h,0eah,001h,072h,0eah,004h,072h,0eah,003h,071h	; 8b55  r..p..p..r..r..q
	defb 0eah,001h,072h,0f0h,0feh,001h,0f8h,002h,0e9h,008h,0ebh,009h,095h,0dbh,003h,0eah	; 8b65  ..r.............
	defb 008h,0d1h,010h,0d2h,080h,0d1h,010h,0d2h,080h,0b0h,080h,0a0h,080h,0b0h,080h,0d1h	; 8b75  ................
	defb 010h,0d2h,080h,0b0h,080h,0a0h,080h,0feh,001h,0f8h,085h,0c2h,0e9h,008h,0d6h,00ah	; 8b85  ................
	defb 006h,0eah,005h,0f2h,010h,0f1h,066h,0ech,0d2h,01fh,01fh,03fh,03fh,05fh,07fh,0feh	; 8b95  ......f....??_..
	defb 001h,0f8h,023h,0d6h,003h,006h,0e9h,001h,0eah,008h,0d1h,000h,020h,000h,020h,001h	; 8ba5  ..#......... . .
	defb 0eah,001h,001h,0eah,008h,0d2h,070h,090h,070h,090h,071h,0eah,001h,071h,0eah,008h	; 8bb5  ......p.p.q..q..
	defb 0a0h,0d1h,000h,0d2h,0a0h,0d1h,000h,0d2h,0a1h,0eah,001h,0a1h,0eah,008h,070h,090h	; 8bc5  ..............p.
	defb 070h,090h,071h,0eah,001h,071h,0eah,008h,090h,0b0h,090h,0b0h,091h,0eah,001h,093h	; 8bd5  p.q..q..........
	defb 0feh,002h,0e0h,00ah,0fbh,002h,0a4h,08bh,0feh,001h,0e9h,002h,0cfh,0cfh,0fdh,08ch	; 8be5  ................
	defb 08bh,0feh,001h,0f8h,00dh,0e9h,008h,0cfh,0cfh,0e9h,002h,0c0h,0e9h,008h,0ebh,009h	; 8bf5  ................
	defb 040h,0dbh,004h,0eah,00fh,0d3h,010h,0d4h,080h,0d3h,010h,0d4h,080h,0b0h,080h,0a0h	; 8c05  @...............
	defb 080h,0b0h,080h,0d3h,010h,0d4h,080h,0b0h,080h,0a0h,080h,0fbh,003h,00ah,08ch,0d3h	; 8c15  ................
	defb 010h,0d4h,080h,0d3h,010h,0d4h,080h,0b0h,080h,0a0h,080h,0b0h,080h,0d3h,010h,0d4h	; 8c25  ................
	defb 080h,0b0h,080h,0a0h,0e9h,001h,086h,0feh,001h,0f8h,052h,0f2h,004h,0f1h,041h,0d6h	; 8c35  ..........R...A.
	defb 001h,001h,0e9h,008h,0eah,00ah,0dbh,002h,0ddh,026h,065h,0d1h,012h,0d2h,082h,0d1h	; 8c45  .........&e.....
	defb 001h,0fbh,003h,050h,08ch,0d1h,012h,0d2h,082h,0d1h,011h,032h,0d2h,0a2h,0d1h,021h	; 8c55  ...P.......2...!
	defb 0fbh,004h,060h,08ch,052h,002h,041h,052h,002h,041h,072h,022h,051h,072h,022h,051h	; 8c65  ..`.R.AR.Ar"Qr"Q
	defb 0f0h,0d0h,0dch,0eeh,003h,0feh,001h,0f8h,064h,0e9h,008h,0d6h,003h,006h,0e9h,001h	; 8c75  ........d.......
	defb 0eah,003h,0d1h,050h,070h,050h,070h,051h,0eah,001h,051h,0eah,003h,000h,020h,000h	; 8c85  ...PpPpQ..Q... .
	defb 020h,001h,0eah,001h,001h,0eah,003h,030h,050h,030h,050h,031h,0eah,001h,031h,0eah	; 8c95   ......0P0P1..1.
	defb 003h,000h,020h,000h,020h,001h,0eah,001h,001h,0eah,003h,020h,040h,020h,040h,021h	; 8ca5  .. . ...... @ @!
	defb 0eah,001h,023h,0feh,002h,0e0h,00ah,0fbh,002h,07ah,08ch,0feh,001h,0efh,0e9h,002h	; 8cb5  ..#......z......
	defb 0cfh,0cfh,0fdh,03ch,08ch,0feh,001h,0f2h,020h,0f1h,051h,0e9h,008h,0eah,006h,0ech	; 8cc5  ...<.... .Q.....
	defb 0c0h,0d2h,070h,0eah,001h,070h,0eah,006h,070h,0d3h,070h,0d2h,000h,070h,052h,042h	; 8cd5  ..p..p..p.p..pRB
	defb 050h,040h,000h,0d3h,076h,0ech,0eah,001h,071h,0ech,0e9h,004h,0eah,006h,0d1h,020h	; 8ce5  P@..v...q......
	defb 0eah,002h,022h,0eah,006h,040h,0eah,002h,040h,0eah,006h,049h,0eah,001h,041h,0eah	; 8cf5  .."..@..@..I..A.
	defb 006h,004h,0eah,001h,000h,0eah,006h,0e9h,008h,0d1h,027h,0eah,001h,021h,0c4h,0ffh	; 8d05  ..........'..!..
	defb 0feh,001h,0f2h,020h,0f1h,051h,0e9h,008h,0eah,007h,0ech,0c0h,0d1h,070h,0eah,001h	; 8d15  ... .Q.......p..
	defb 070h,0eah,007h,070h,0d2h,070h,0d1h,000h,070h,052h,042h,050h,040h,000h,0d2h,076h	; 8d25  p..p.p..pRBP@..v
	defb 0ech,0eah,001h,071h,0ech,0e9h,004h,0eah,007h,0d2h,0b0h,0eah,002h,0b2h,0eah,007h	; 8d35  ...q............
	defb 0d1h,000h,0eah,002h,000h,0eah,007h,009h,0eah,001h,001h,0eah,007h,0d2h,094h,0eah	; 8d45  ................
	defb 001h,090h,0eah,007h,0e9h,008h,0b7h,0eah,001h,0b1h,0c4h,0ffh,0feh,001h,0f8h,002h	; 8d55  ................
	defb 0f2h,020h,0f1h,052h,0e9h,008h,0eah,008h,0ddh,005h,032h,0dbh,002h,0d1h,001h,000h	; 8d65  . .R......2.....
	defb 000h,000h,000h,0fbh,004h,072h,08dh,0feh,001h,0f2h,020h,0f1h,051h,0eah,009h,0ech	; 8d75  .....r.... .Q...
	defb 0e9h,004h,0eah,009h,0d1h,020h,0eah,002h,022h,0eah,009h,040h,0eah,002h,040h,0eah	; 8d85  ..... .."..@..@.
	defb 009h,049h,0eah,001h,041h,0eah,009h,004h,0eah,001h,000h,0eah,009h,0e9h,008h,0d1h	; 8d95  .I..A...........
	defb 028h,0eah,001h,021h,0c4h,0ffh,0feh,001h,0f8h,00bh,0f2h,020h,0f1h,052h,0e9h,008h	; 8da5  (..!....... .R..
	defb 0eah,009h,0ech,0d2h,070h,0eah,001h,070h,0eah,009h,070h,0eah,00ah,0ebh,002h,080h	; 8db5  ....p..p..p.....
	defb 0dbh,002h,0d3h,070h,0d2h,000h,070h,0dbh,002h,052h,042h,050h,040h,000h,0d3h,076h	; 8dc5  ...p..p..RBP@..v
	defb 0dch,0ech,0eah,001h,071h,0dch,0f2h,016h,0ech,0e9h,004h,0eah,009h,0d1h,020h,0eah	; 8dd5  ....q......... .
	defb 002h,022h,0eah,009h,040h,0eah,002h,040h,0eah,009h,049h,0eah,001h,041h,0eah,009h	; 8de5  ."..@..@..I..A..
	defb 004h,0eah,001h,000h,0eah,009h,0e9h,008h,0d1h,028h,0eah,001h,021h,0c4h,0ffh,0feh	; 8df5  .........(..!...
	defb 001h,0f8h,00bh,0f2h,020h,0f1h,052h,0e9h,008h,0eah,009h,0ech,0d2h,000h,0eah,001h	; 8e05  .... .R.........
	defb 000h,0eah,009h,000h,0eah,00ah,0ebh,002h,080h,0dbh,002h,0d2h,000h,070h,0d1h,000h	; 8e15  .............p..
	defb 0dbh,002h,002h,002h,000h,000h,0d2h,070h,006h,0dch,0ech,0eah,001h,001h,0dch,0f2h	; 8e25  .......p........
	defb 016h,0ech,0e9h,004h,0eah,009h,0d2h,0b0h,0eah,002h,0b2h,0eah,009h,0d1h,000h,0eah	; 8e35  ................
	defb 002h,000h,0eah,009h,009h,0eah,001h,001h,0eah,009h,0d2h,094h,0eah,001h,090h,0eah	; 8e45  ................
	defb 009h,0e9h,008h,0b8h,0eah,001h,0b1h,0c4h,0ffh,0feh,001h,0eeh,001h,0f8h,00bh,0f2h	; 8e55  ................
	defb 020h,0f1h,052h,0e9h,008h,0eah,009h,0ech,0d2h,070h,0eah,001h,070h,0eah,009h,070h	; 8e65   .R......p..p..p
	defb 0eah,00ah,0ebh,002h,080h,0dbh,002h,0efh,0d2h,070h,0d1h,000h,070h,0dbh,002h,052h	; 8e75  .........p..p..R
	defb 042h,050h,040h,000h,0d2h,076h,0dch,0ech,0eah,001h,071h,0dch,0ech,0e9h,004h,0eah	; 8e85  BP@..v....q.....
	defb 009h,0d3h,070h,0eah,002h,072h,0eah,009h,070h,0eah,002h,070h,0eah,009h,079h,0eah	; 8e95  ..p..r..p..p..y.
	defb 001h,071h,0eah,009h,044h,0eah,001h,040h,0eah,009h,0e9h,008h,078h,0eah,001h,071h	; 8ea5  .q..D..@....x..q
	defb 0c4h,0ffh,0feh,001h,0f8h,01dh,0f2h,020h,0f1h,052h,0e9h,008h,0eah,008h,0ddh,027h	; 8eb5  ....... .R.....'
	defb 032h,0dbh,002h,0d1h,071h,070h,070h,070h,070h,0fbh,004h,0c8h,08eh,0f8h,00dh,0dch	; 8ec5  2...qpppp.......
	defb 0ech,0e9h,004h,0eah,008h,0d3h,0b0h,0eah,001h,0b2h,0eah,008h,0d2h,000h,0eah,001h	; 8ed5  ................
	defb 000h,0eah,008h,009h,0eah,001h,001h,0eah,008h,0d3h,094h,0eah,001h,090h,0eah,008h	; 8ee5  ................
	defb 0e9h,008h,0b8h,0eah,001h,0b1h,0c4h,0ffh,0feh,001h,0f8h,00bh,0f2h,020h,0f1h,052h	; 8ef5  ............. .R
	defb 0e9h,008h,0eah,009h,0ech,0d3h,070h,0eah,001h,070h,0eah,009h,070h,0eah,00ah,0ebh	; 8f05  ......p..p..p...
	defb 002h,080h,0dbh,002h,0d4h,070h,0d3h,000h,070h,0dbh,002h,052h,042h,050h,040h,000h	; 8f15  .....p..p..RBP@.
	defb 0ebh,002h,050h,0d4h,076h,0dch,0ech,0eah,001h,071h,0dch,0ech,0f2h,016h,0e9h,004h	; 8f25  ..P.v....q......
	defb 0eah,009h,0d3h,020h,0eah,002h,022h,0eah,009h,040h,0eah,002h,040h,0eah,009h,049h	; 8f35  ... .."..@..@..I
	defb 0eah,001h,041h,0eah,009h,004h,0eah,001h,000h,0eah,009h,0e9h,008h,0d3h,028h,0eah	; 8f45  ..A...........(.
	defb 001h,021h,0c4h,0ffh,0feh,001h,0f2h,01bh,0f1h,052h,0e9h,005h,0eah,008h,0ech,0c1h	; 8f55  .!.......R......
	defb 0d2h,040h,060h,040h,080h,040h,060h,040h,0e9h,008h,0eah,007h,0d2h,042h,040h,0e9h	; 8f65  .@`@.@`@.....B@.
	defb 005h,0b8h,0e9h,008h,0d1h,010h,0d2h,0b0h,090h,0e9h,006h,0d1h,046h,0e9h,004h,0ech	; 8f75  ............F...
	defb 0eah,003h,040h,0ffh,0feh,001h,0e9h,005h,0d1h,0c1h,0c6h,0e9h,008h,0eah,007h,0c3h	; 8f85  ..@.............
	defb 0e9h,005h,0c8h,0e9h,008h,0c2h,0e9h,006h,0c6h,0e9h,004h,0c0h,0ffh,0feh,001h,0e9h	; 8f95  ................
	defb 005h,0d1h,0c1h,0c6h,0e9h,008h,0eah,007h,0c3h,0e9h,005h,0c8h,0e9h,008h,0c2h,0e9h	; 8fa5  ................
	defb 006h,0c6h,0e9h,004h,0c0h,0ffh,0feh,001h,0f8h,00bh,0f2h,01bh,0f1h,052h,0e9h,005h	; 8fb5  .............R..
	defb 0eah,00ah,0ebh,011h,083h,0c0h,0d2h,040h,060h,040h,080h,040h,060h,040h,080h,0e9h	; 8fc5  .......@`@.@`@..
	defb 008h,0ech,0eah,00ah,0d2h,040h,0eah,001h,040h,0eah,00ah,040h,0eah,00bh,0ebh,003h	; 8fd5  .....@..@..@....
	defb 060h,0e9h,005h,0b7h,0eah,002h,0b0h,0eah,00bh,0e9h,008h,0d1h,010h,0d2h,0b0h,090h	; 8fe5  `...............
	defb 0e9h,006h,0d1h,046h,0ech,0eah,003h,040h,0eah,001h,041h,0ffh,0feh,001h,0eeh,002h	; 8ff5  ...F...@..A.....
	defb 0f8h,00bh,0f2h,01bh,0f1h,052h,0e9h,005h,0eah,00ah,0ebh,011h,083h,0c0h,0d2h,040h	; 9005  .....R.........@
	defb 060h,040h,080h,040h,060h,040h,080h,0efh,0f8h,00bh,0e9h,008h,0ech,0eah,00ah,0d3h	; 9015  `@.@`@..........
	defb 0b0h,0eah,001h,0b0h,0eah,00ah,0b0h,0eah,00bh,0ebh,003h,060h,0e9h,005h,0d2h,087h	; 9025  ...........`....
	defb 0eah,002h,080h,0eah,00bh,0e9h,008h,0d2h,090h,080h,060h,0e9h,006h,0b6h,0ech,0eah	; 9035  ..........`.....
	defb 003h,0b0h,0eah,001h,0b1h,0ffh,0feh,001h,0f8h,00bh,0f2h,01bh,0f1h,052h,0e9h,005h	; 9045  .............R..
	defb 0eah,007h,0ebh,001h,081h,0c0h,0d3h,0b0h,0d2h,030h,0d3h,0b0h,0d2h,040h,0d3h,0b0h	; 9055  .........0...@..
	defb 0d2h,030h,0d3h,0b0h,0d2h,040h,0e9h,008h,0ech,0eah,009h,0d3h,080h,0eah,001h,080h	; 9065  .0...@..........
	defb 0eah,009h,080h,0eah,00ah,0ebh,003h,060h,0e9h,005h,0d2h,047h,0eah,001h,040h,0eah	; 9075  .......`...G..@.
	defb 00ah,0e9h,008h,0d2h,040h,040h,040h,0e9h,006h,086h,0ech,0eah,003h,080h,0eah,001h	; 9085  ....@@@.........
	defb 081h,0ffh,0feh,001h,0eeh,001h,0f8h,00bh,0f2h,01bh,0f1h,052h,0e9h,005h,0eah,006h	; 9095  ...........R....
	defb 0ebh,001h,010h,0c1h,0d2h,040h,060h,040h,080h,040h,060h,040h,0f8h,015h,0e9h,008h	; 90a5  .....@`@.@`@....
	defb 0ech,0eah,00ah,0d2h,040h,0eah,001h,040h,0eah,00ah,040h,0eah,00bh,0ebh,003h,060h	; 90b5  ....@..@..@....`
	defb 0e9h,005h,0b7h,0eah,002h,0b0h,0eah,00bh,0e9h,008h,0d1h,010h,0d2h,0b0h,090h,0e9h	; 90c5  ................
	defb 006h,0d1h,046h,0ech,0eah,003h,040h,0eah,001h,041h,0ffh,0feh,001h,0f8h,002h,0f2h	; 90d5  ..F...@..A......
	defb 01bh,0f1h,052h,0e9h,005h,0eah,00ah,0ebh,011h,083h,0c0h,0d3h,040h,060h,040h,080h	; 90e5  ..R.........@`@.
	defb 040h,060h,040h,080h,0e9h,008h,0ech,0eah,00ah,0d3h,040h,0eah,001h,040h,0eah,00ah	; 90f5  @`@.......@..@..
	defb 040h,0eah,00bh,0ebh,003h,060h,0e9h,005h,047h,0eah,002h,040h,0eah,00bh,0e9h,008h	; 9105  @....`..G..@....
	defb 0d2h,010h,0d3h,0b0h,090h,0e9h,006h,0d2h,046h,0ech,0eah,003h,040h,0eah,001h,041h	; 9115  ........F...@..A
	defb 0ffh,0feh,001h,0e9h,003h,0eah,006h,0ech,0d1h,045h,041h,041h,021h,001h,043h,051h	; 9125  .........EAA!.CQ
	defb 0e9h,006h,073h,0eah,001h,073h,0ffh,0feh,001h,0e9h,003h,0eah,006h,0ech,0d1h,005h	; 9135  ..s..s..........
	defb 001h,0d2h,071h,071h,071h,0d1h,003h,021h,0e9h,006h,043h,0eah,001h,043h,0ffh,0feh	; 9145  ..qqq..!..C..C..
	defb 001h,0e9h,003h,0eah,006h,0ech,0d0h,045h,041h,041h,021h,001h,043h,051h,0e9h,006h	; 9155  .......EAA!.CQ..
	defb 073h,0eah,001h,073h,0ffh,0feh,001h,0f8h,002h,0f1h,051h,0e9h,003h,0eah,00ah,0ech	; 9165  s..s......Q.....
	defb 0d1h,040h,0eah,002h,042h,0eah,00ah,040h,0eah,001h,040h,0eah,00ah,040h,0eah,001h	; 9175  .@..B..@..@..@..
	defb 040h,0eah,00ah,020h,0eah,001h,020h,0eah,00ah,000h,0eah,001h,000h,0eah,00ah,040h	; 9185  @.. .. ........@
	defb 0eah,001h,042h,0eah,00ah,050h,0eah,001h,050h,0eah,00ah,0f2h,01bh,0e9h,006h,075h	; 9195  ..B..P..P......u
	defb 0eah,004h,070h,0eah,002h,070h,0eah,001h,070h,0ffh,0feh,001h,0f8h,002h,0f1h,051h	; 91a5  ..p..p..p......Q
	defb 0e9h,003h,0eah,00ah,0ech,0d1h,000h,0eah,002h,002h,0eah,00ah,000h,0eah,001h,000h	; 91b5  ................
	defb 0eah,00ah,0d2h,070h,0eah,001h,070h,0eah,00ah,070h,0eah,001h,070h,0eah,00ah,070h	; 91c5  ...p..p..p..p..p
	defb 0eah,001h,070h,0eah,00ah,0d1h,000h,0eah,001h,002h,0eah,00ah,020h,0eah,001h,020h	; 91d5  ..p......... ..
	defb 0eah,00ah,0f2h,01bh,0e9h,006h,045h,0eah,004h,040h,0eah,002h,040h,0eah,001h,040h	; 91e5  ......E..@..@..@
	defb 0ffh,0feh,001h,0f8h,002h,0f1h,051h,0e9h,003h,0eah,00ah,0ech,0d0h,040h,0eah,002h	; 91f5  ......Q......@..
	defb 042h,0eah,00ah,040h,0eah,001h,040h,0eah,00ah,040h,0eah,001h,040h,0eah,00ah,020h	; 9205  B..@..@..@..@..
	defb 0eah,001h,020h,0eah,00ah,000h,0eah,001h,000h,0eah,00ah,040h,0eah,001h,042h,0eah	; 9215  .. ........@..B.
	defb 00ah,050h,0eah,001h,050h,0eah,00ah,0f2h,01bh,0e9h,006h,075h,0eah,004h,070h,0eah	; 9225  .P..P......u..p.
	defb 002h,070h,0eah,001h,070h,0ffh,0feh,001h,0f8h,002h,0f1h,051h,0e9h,003h,0eah,00ah	; 9235  .p..p......Q....
	defb 0ech,0d2h,070h,0eah,002h,072h,0eah,00ah,070h,0eah,001h,070h,0eah,00ah,040h,0eah	; 9245  ..p..r..p..p..@.
	defb 001h,040h,0eah,00ah,040h,0eah,001h,040h,0eah,00ah,040h,0eah,001h,040h,0eah,00ah	; 9255  .@..@..@..@..@..
	defb 070h,0eah,001h,072h,0eah,00ah,070h,0eah,001h,070h,0eah,00ah,0f2h,01bh,0e9h,006h	; 9265  p..r..p..p......
	defb 075h,0eah,004h,070h,0eah,002h,070h,0eah,001h,070h,0ffh,0feh,001h,0f8h,023h,0f1h	; 9275  u..p..p..p....#.
	defb 051h,0e9h,003h,0eah,00ah,0ech,0d3h,040h,0eah,002h,042h,0eah,00ah,040h,0eah,001h	; 9285  Q......@..B..@..
	defb 040h,0eah,00ah,040h,0eah,001h,040h,0eah,00ah,020h,0eah,001h,020h,0eah,00ah,000h	; 9295  @..@..@.. .. ...
	defb 0eah,001h,000h,0eah,00ah,040h,0eah,001h,042h,0eah,00ah,050h,0eah,001h,050h,0eah	; 92a5  .....@..B..P..P.
	defb 00ah,0f2h,01bh,0e9h,006h,075h,0eah,004h,070h,0eah,002h,070h,0eah,001h,070h,0ffh	; 92b5  .....u..p..p..p.
	defb 0feh,001h,0e9h,006h,0eah,006h,0ech,0d1h,0c7h,0e9h,002h,00bh,0d2h,073h,0d1h,00bh	; 92c5  .............s..
	defb 0d1h,02bh,07bh,047h,003h,0e9h,004h,0d1h,026h,0eah,003h,021h,0eah,001h,021h,0ffh	; 92d5  .+{G....&..!..!.
	defb 0feh,001h,0e9h,006h,0eah,006h,0ech,0d1h,0c7h,0e9h,002h,0d2h,04bh,003h,04bh,07bh	; 92e5  ............K.K{
	defb 0bbh,077h,053h,0e9h,004h,076h,0eah,003h,071h,0eah,001h,071h,0ffh,0feh,001h,0f2h	; 92f5  .wS..v..q..q....
	defb 01bh,0f1h,052h,0e9h,006h,0eah,00bh,0ech,0d2h,0c7h,0e9h,002h,001h,0eah,002h,005h	; 9305  ..R.............
	defb 0eah,00bh,0d3h,072h,0eah,002h,070h,0eah,00bh,0d2h,009h,0eah,002h,001h,0eah,00bh	; 9315  ...r..p.........
	defb 0d2h,029h,0eah,002h,021h,0eah,00bh,079h,0eah,002h,071h,0eah,00bh,041h,0eah,002h	; 9325  .)..!..y..q..A..
	defb 045h,0eah,00bh,001h,0eah,002h,001h,0eah,00bh,0e9h,004h,028h,0eah,004h,021h,0eah	; 9335  E..........(..!.
	defb 002h,021h,0ffh,0feh,001h,0f8h,01dh,0f2h,01bh,0f1h,052h,0e9h,006h,0eah,00bh,0ech	; 9345  .!........R.....
	defb 0d1h,0c7h,0e9h,002h,001h,0eah,002h,005h,0eah,00bh,0d2h,072h,0eah,002h,070h,0eah	; 9355  ...........r..p.
	defb 00bh,0d1h,009h,0eah,002h,001h,0eah,00bh,0d1h,029h,0eah,002h,021h,0eah,00bh,079h	; 9365  .........)..!..y
	defb 0eah,002h,071h,0eah,00bh,041h,0eah,002h,045h,0eah,00bh,001h,0eah,002h,001h,0eah	; 9375  ..q..A..E.......
	defb 00bh,0e9h,004h,0f2h,010h,0d1h,028h,0eah,004h,021h,0eah,002h,021h,0ffh,0feh,001h	; 9385  ......(..!..!...
	defb 0f8h,023h,0e9h,006h,0c7h,0e9h,002h,0ech,0eah,00ch,0d3h,001h,0eah,001h,005h,0eah	; 9395  .#..............
	defb 00eh,0ebh,009h,094h,003h,003h,003h,003h,0fbh,002h,09ah,093h,0ech,0eah,00bh,0d3h	; 93a5  ................
	defb 041h,0eah,001h,045h,0eah,00bh,001h,0eah,001h,001h,0eah,00bh,0e9h,004h,028h,0eah	; 93b5  A..E..........(.
	defb 004h,021h,0eah,002h,021h,0ffh,0feh,001h,0eeh,001h,0f8h,002h,0f2h,01bh,0f1h,052h	; 93c5  .!..!..........R
	defb 0e9h,006h,0eah,00bh,0ech,0d1h,0c7h,0e9h,002h,001h,0eah,002h,005h,0eah,00bh,0d2h	; 93d5  ................
	defb 072h,0eah,002h,070h,0eah,00bh,0d1h,009h,0eah,002h,001h,0eah,00bh,029h,0eah,002h	; 93e5  r..p.........)..
	defb 021h,0eah,00bh,079h,0eah,002h,071h,0eah,00bh,041h,0eah,002h,045h,0eah,00bh,001h	; 93f5  !..y..q..A..E...
	defb 0eah,002h,001h,0eah,00bh,0e9h,004h,0f2h,010h,028h,0eah,004h,021h,0eah,002h,021h	; 9405  .........(..!..!
	defb 0ffh,0feh,001h,0f8h,002h,0f2h,01bh,0f1h,052h,0e9h,006h,0eah,00ah,0ech,0d2h,0c7h	; 9415  ........R.......
	defb 0e9h,002h,041h,0eah,001h,045h,0eah,00ah,002h,0eah,001h,000h,0eah,00ah,049h,0eah	; 9425  ..A..E........I.
	defb 001h,041h,0eah,00ah,079h,0eah,001h,071h,0eah,00ah,0b9h,0eah,001h,0b1h,0eah,00ah	; 9435  .A..y..q........
	defb 071h,0eah,001h,075h,0eah,00ah,051h,0eah,001h,051h,0eah,00ah,0e9h,004h,0f2h,010h	; 9445  q..u..Q..Q......
	defb 078h,0eah,003h,071h,0eah,001h,071h,0ffh,0feh,001h,0f8h,002h,0f2h,01bh,0f1h,052h	; 9455  x..q..q........R
	defb 0e9h,006h,0eah,00ah,0ech,0d2h,0c7h,0e9h,002h,071h,0eah,001h,075h,0eah,00ah,042h	; 9465  .........q..u..B
	defb 0eah,001h,040h,0eah,00ah,079h,0eah,001h,071h,0eah,00ah,0b9h,0eah,001h,0b1h,0eah	; 9475  ..@..y..q.......
	defb 00ah,0d1h,029h,0eah,001h,021h,0eah,00ah,001h,0eah,001h,005h,0eah,00ah,0d2h,091h	; 9485  ..)..!..........
	defb 0eah,001h,091h,0eah,00ah,0e9h,004h,0f2h,010h,0b8h,0eah,003h,0b1h,0eah,001h,0b1h	; 9495  ................
	defb 0ffh,0feh,001h,0f2h,009h,0f1h,041h,0ech,0e9h,002h,0ceh,0e9h,008h,0eah,006h,0d1h	; 94a5  ......A.........
	defb 061h,030h,0d2h,0a0h,0d1h,0a0h,060h,030h,0d0h,010h,0d1h,0a0h,060h,0b0h,080h,040h	; 94b5  a0....`0....`..@
	defb 0d0h,030h,0d1h,0b0h,080h,0d0h,080h,030h,0d1h,0b0h,090h,060h,0d0h,020h,0d1h,090h	; 94c5  .0.....0...`. ..
	defb 0d0h,040h,020h,060h,040h,090h,0e9h,008h,0f2h,01bh,0f1h,051h,0b5h,0f0h,0ech,0eah	; 94d5  .@ `@......Q....
	defb 001h,0b0h,0ffh,0feh,001h,0dbh,005h,0ebh,003h,080h,0e9h,002h,0ceh,0e9h,008h,0eah	; 94e5  ................
	defb 00ah,0d1h,060h,030h,0d2h,0a0h,0d1h,0a0h,060h,030h,0d0h,010h,0d1h,0a0h,060h,0b0h	; 94f5  ..`0....`0....`.
	defb 080h,040h,0d0h,030h,0d1h,0b0h,080h,0d0h,080h,030h,0d1h,0b0h,090h,060h,0d0h,020h	; 9505  .@.0.....0...`.
	defb 0d1h,090h,0d0h,040h,020h,060h,040h,090h,0e9h,008h,0b6h,0f0h,0ech,0eah,001h,0b0h	; 9515  ...@ `@.........
	defb 0ffh,0feh,001h,0e9h,002h,0ceh,0e9h,008h,0eah,007h,0ech,0d2h,0a8h,0a2h,0b2h,0b2h	; 9525  ................
	defb 0b2h,0d1h,012h,012h,012h,013h,0eah,001h,010h,0ffh,0feh,001h,0eeh,001h,0f8h,01dh	; 9535  ................
	defb 0f2h,007h,0f1h,051h,0dbh,005h,0ebh,002h,080h,0e9h,002h,0cfh,0e9h,008h,0eah,009h	; 9545  ...Q............
	defb 0d2h,060h,030h,0d3h,0a0h,0d2h,0a0h,060h,030h,0d1h,010h,0d2h,0a0h,060h,0b0h,080h	; 9555  .`0....`0....`..
	defb 040h,0d1h,030h,0d2h,0b0h,080h,0d1h,080h,030h,0d2h,0b0h,090h,060h,0d1h,020h,0d2h	; 9565  @.0.....0...`. .
	defb 090h,0d1h,040h,020h,060h,040h,090h,0e9h,008h,0f2h,01bh,0f1h,052h,0d1h,0b6h,0f0h	; 9575  ..@ `@......R...
	defb 0ech,0eah,001h,0b0h,0ffh,0feh,001h,0f8h,015h,0f2h,007h,0f1h,051h,0dbh,005h,0ebh	; 9585  ............Q...
	defb 001h,080h,0e9h,002h,0ceh,0e9h,008h,0eah,00bh,0d1h,060h,030h,0d2h,0a0h,0d1h,0a0h	; 9595  ..........`0....
	defb 060h,030h,0d0h,010h,0d1h,0a0h,060h,0b0h,080h,040h,0d0h,030h,0d1h,0b0h,080h,0d0h	; 95a5  `0....`..@.0....
	defb 080h,030h,0d1h,0b0h,090h,060h,0d0h,020h,0d1h,090h,0d0h,040h,020h,060h,040h,090h	; 95b5  .0...`. ...@ `@.
	defb 0e9h,008h,0f2h,01bh,0f1h,051h,0b6h,0f0h,0ech,0eah,001h,0b0h,0ffh,0feh,001h,0f8h	; 95c5  .....Q..........
	defb 015h,0f2h,007h,0f1h,051h,0dbh,002h,0e9h,002h,0ceh,0e9h,008h,0eah,00ch,0ddh,027h	; 95d5  ....Q..........'
	defb 032h,0d2h,0a5h,0a2h,0b2h,0b2h,0b2h,0d1h,012h,012h,012h,0eah,00bh,016h,0ech,0eah	; 95e5  2...............
	defb 001h,010h,0ffh,0feh,001h,0f8h,015h,0f2h,007h,0f1h,051h,0dbh,005h,0ebh,001h,080h	; 95f5  ..........Q.....
	defb 0e9h,002h,0ceh,0e9h,008h,0eah,00bh,0d1h,030h,0d2h,0a0h,060h,0d1h,060h,030h,0d2h	; 9605  ........0..`.`0.
	defb 0a0h,0d1h,0a0h,060h,030h,080h,040h,0d2h,0b0h,0d1h,0b0h,080h,040h,0d0h,030h,0d1h	; 9615  ...`0.@.....@.0.
	defb 0b0h,080h,060h,020h,090h,0d1h,040h,090h,090h,090h,090h,0d0h,040h,0e9h,008h,0f2h	; 9625  ..` ..@.....@...
	defb 01bh,0f1h,051h,046h,0f0h,0ech,0eah,001h,040h,0ffh,0feh,001h,0f8h,01dh,0f2h,007h	; 9635  ..QF....@.......
	defb 0f1h,051h,0dbh,005h,0ebh,001h,080h,0e9h,002h,0ceh,0e9h,008h,0eah,00bh,0d2h,060h	; 9645  .Q.............`
	defb 030h,0d3h,0a0h,0d2h,0a0h,060h,030h,0d1h,010h,0d2h,0a0h,060h,0b0h,080h,040h,0d1h	; 9655  0....`0....`..@.
	defb 030h,0d2h,0b0h,080h,0d1h,080h,030h,0d2h,0b0h,090h,060h,0d1h,020h,0d2h,090h,0d1h	; 9665  0.....0...`. ...
	defb 040h,020h,060h,040h,090h,0e9h,008h,0f2h,01bh,0f1h,051h,0b6h,0f0h,0ech,0eah,001h	; 9675  @ `@......Q.....
	defb 0b0h,0ffh,0ffh	; 9685

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final de la imagen
;   0x9688..0xc000  (10616 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9688  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9698  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9708  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9718  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9728  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9738  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9748  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9758  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9768  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9778  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9788  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9798  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 97f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9808  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9818  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9828  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9838  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9848  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9858  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9868  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9878  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9888  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9898  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 98a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 98b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 98c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 98d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 98e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 98f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9908  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9918  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9928  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9938  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9948  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9958  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9968  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9978  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9988  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9998  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9aa8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ab8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ac8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ad8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ae8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9af8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ba8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9be8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ca8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ce8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9da8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9db8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9de8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9df8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ea8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9eb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ec8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ed8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ee8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ef8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fa8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fe8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ff8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a008  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a018  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a028  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a038  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a048  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a058  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a068  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a078  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a088  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a098  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a108  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a118  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a128  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a138  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a148  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a158  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a168  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a178  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a188  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a198  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a208  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a218  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a228  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a238  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a248  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a258  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a268  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a278  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a288  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a298  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a308  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a318  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a328  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a338  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a348  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a358  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a368  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a378  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a388  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a398  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a408  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a418  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a428  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a438  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a448  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a458  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a468  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a478  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a488  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a498  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a508  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a518  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a528  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a538  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a548  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a558  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a568  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a578  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a588  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a598  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a608  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a618  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a628  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a638  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a648  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a658  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a668  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a678  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a688  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a698  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a708  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a718  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a728  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a738  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a748  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a758  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a768  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a778  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a788  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a798  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a808  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a818  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a828  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a838  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a848  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a858  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a868  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a878  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a888  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a898  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a908  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a918  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a928  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a938  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a948  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a958  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a968  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a978  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a988  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a998  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aaa8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aab8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aac8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aad8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aae8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aaf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aba8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abe8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aca8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ace8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ada8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; add8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ade8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aea8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aeb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aec8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aed8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aee8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aef8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afa8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afe8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aff8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b008  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b018  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b028  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b038  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b048  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b058  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b068  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b078  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b088  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b098  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b108  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b118  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b128  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b138  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b148  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b158  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b168  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b178  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b188  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b198  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b208  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b218  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b228  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b238  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b248  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b258  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b268  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b278  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b288  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b298  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b308  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b318  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b328  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b338  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b348  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b358  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b368  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b378  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b388  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b398  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b408  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b418  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b428  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b438  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b448  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b458  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b468  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b478  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b488  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b498  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b508  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b518  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b528  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b538  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b548  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b558  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b568  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b578  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b588  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b598  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b608  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b618  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b628  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b638  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b648  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b658  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b668  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b678  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b688  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b698  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b708  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b718  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b728  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b738  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b748  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b758  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b768  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b778  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b788  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b798  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b808  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b818  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b828  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b838  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b848  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b858  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b868  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b878  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b888  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b898  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b908  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b918  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b928  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b938  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b948  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b958  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b968  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b978  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b988  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b998  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; baa8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bab8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bac8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bad8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bae8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; baf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bba8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbe8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bca8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bce8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bda8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bde8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bea8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; beb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bec8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bed8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bee8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bef8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfa8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfe8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bff8  ........
