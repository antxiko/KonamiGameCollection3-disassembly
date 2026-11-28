; ==========================================================================
; Konami Game Collection - vol3 - scc_j4 (se ejecuta en 0x4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x40d6  (214 bytes)
; ======================================================================


L_4000:
	jp salida		;4000
L_4003:
	jp L_4112		;4003
L_4006:
	and 07fh		;4006
empieza_musica:		; A = la musica: copia su cabecera (18 bytes, tabla 0x4E01) a 0xD482 y pone en marcha los canales que marca su primer byte (bit 7 el canal 0xD200 ... bit 0 el 0xD3C0)
	ld c,a			;4008
	ld hl,0d481h		;4009   ; 0xD481: la musica
	ld (hl),c			;400c   ; el sonido que arranca
	ld hl,04e01h		;400d   ; la tabla de las musicas
	ld a,c			;4010   ; 2 bytes por musica
	add a,c			;4011
	ld e,a			;4012
	ld d,000h		;4013
	add hl,de			;4015
	ld e,(hl)			;4016   ; la direccion de su cabecera
	inc hl			;4017
	ld d,(hl)			;4018
	ex de,hl			;4019   ; HL = la cabecera
	ld de,0d482h		;401a   ; a 0xD482
	ld bc,00012h		;401d   ; 18 bytes: los canales, la prioridad y 8 direcciones
	ldir		;4020
	ld ix,0d484h		;4022   ; IX = la primera direccion
	ld hl,0d482h		;4026   ; bit 7: el canal 0xD200
	bit 7,(hl)		;4029   ; bit 7: el canal 1 (0xD200)
	jr z,L_4039		;402b
	inc hl			;402d   ; la prioridad
	ld a,(hl)			;402e
	ld hl,0d201h		;402f   ; el canal
	call pon_canal		;4032   ; lo pone en marcha
	inc ix		;4035   ; la direccion siguiente
	inc ix		;4037
L_4039:
	ld hl,0d482h		;4039   ; bit 6: el canal 0xD240
	bit 6,(hl)		;403c   ; bit 6: el canal 2 (0xD240)
	jr z,L_404C		;403e
	inc hl			;4040
	ld a,(hl)			;4041
	ld hl,0d241h		;4042
	call pon_canal		;4045   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x40D6
	inc ix		;4048
	inc ix		;404a
L_404C:
	ld hl,0d482h		;404c   ; bit 5: el canal 0xD280
	bit 5,(hl)		;404f
	jr z,L_405F		;4051
	inc hl			;4053
	ld a,(hl)			;4054
	ld hl,0d281h		;4055
	call pon_canal		;4058   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x40D6
	inc ix		;405b
	inc ix		;405d
L_405F:
	ld hl,0d482h		;405f   ; bit 4: el canal 0xD2C0
	bit 4,(hl)		;4062   ; bit 4: el canal 4 (0xD2C0)
	jr z,L_4072		;4064
	inc hl			;4066
	ld a,(hl)			;4067
	ld hl,0d2c1h		;4068
	call pon_canal		;406b   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x40D6
	inc ix		;406e
	inc ix		;4070
L_4072:
	ld hl,0d482h		;4072   ; bit 3: el canal 0xD300
	bit 3,(hl)		;4075   ; bit 3: el canal 5 (0xD300)
	jr z,L_4085		;4077
	inc hl			;4079
	ld a,(hl)			;407a
	ld hl,0d301h		;407b
	call pon_canal		;407e   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x40D6
	inc ix		;4081
	inc ix		;4083
L_4085:
	ld hl,0d482h		;4085   ; bit 2: el canal 0xD340
	bit 2,(hl)		;4088
	jr z,L_4098		;408a
	inc hl			;408c
	ld a,(hl)			;408d
	ld hl,0d341h		;408e
	call pon_canal		;4091   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x40D6
	inc ix		;4094
	inc ix		;4096
L_4098:
	ld hl,0d482h		;4098   ; bit 1: el canal 0xD380
	bit 1,(hl)		;409b
	jr z,L_40AB		;409d
	inc hl			;409f
	ld a,(hl)			;40a0
	ld hl,0d381h		;40a1
	call pon_canal		;40a4   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x40D6
	inc ix		;40a7
	inc ix		;40a9
L_40AB:
	ld hl,0d482h		;40ab   ; bit 0: el canal 0xD3C0
	bit 0,(hl)		;40ae
	ret z			;40b0
	inc hl			;40b1
	ld a,(hl)			;40b2
	ld hl,0d3c1h		;40b3
pon_canal:		; el canal HL (+1) con la prioridad A: si la que tiene es mayor, nada; si no, la musica, la prioridad, la direccion (IX) y el resto como en 0x40D6
	ld b,(hl)			;40b6   ; la prioridad de ahora
	cp b			;40b7   ; la nueva es menor...
	ret c			;40b8   ; ...nada
	ex de,hl			;40b9   ; DE = el canal + 1
	ld (de),a			;40ba   ; +1: la prioridad
	dec de			;40bb   ; el byte de antes...
	ld hl,0d481h		;40bc   ; la musica...
	ld a,(hl)			;40bf   ; ...el numero de sonido
	ld (de),a			;40c0   ; ...+0
	inc de			;40c1   ; el canal + 2
	inc de			;40c2
	ld a,(ix+000h)		;40c3   ; +2 y +3: la direccion de sus notas
	ld (de),a			;40c6
	inc de			;40c7
	ld a,(ix+001h)		;40c8   ; alto
	ld (de),a			;40cb
	inc de			;40cc
	ld hl,040d6h		;40cd   ; el resto del canal...
	ld bc,0003ch		;40d0   ; ...60 bytes
	ldir		;40d3
	ret			;40d5

; ----------------------------------------------------------------------
; DATOS plantilla: los 60 bytes que pon_canal copia a cada canal nuevo: un 1 y
;   ceros (como la de TwinBee, 0x419C)
;   0x40d6..0x4112  (60 bytes)
DATA_plantilla:
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40d6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40e6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40f6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4106  ............

; ======================================================================
; CODIGO 0x4112..0x423e  (300 bytes)
; ======================================================================


L_4112:
	ld a,(0d498h)		;4112
	call L_61AD		;4115
	ld hl,0d480h		;4118   ; 0xD480: como va la musica
	bit 1,(hl)		;411b   ; bit 1: solo un canal
	jp nz,solo_un_canal		;411d
	ld a,(0d480h)		;4120   ; en pausa...
	bit 0,a		;4123   ; bit 0...
	call nz,L_48D2		;4125   ; ...0x48D2
	ld a,001h		;4128   ; el canal 1...
	ld (0d499h),a		;412a   ; guarda el bit del canal que se esta tocando
	ld ix,0d200h		;412d   ; ...0xD200
	call canal_musica		;4131   ; (los tres primeros no hacen nada: 0x4189 es un ret)
	ld a,002h		;4134   ; el canal 2: 0xD240
	ld (0d499h),a		;4136   ; guarda el bit del canal que se esta tocando
	ld ix,0d240h		;4139
	call canal_musica		;413d   ; canal_del_cuadro: si el canal suena, un paso (0x41A6)
	ld a,004h		;4140   ; el canal 4: 0xD280
	ld (0d499h),a		;4142   ; guarda el bit del canal que se esta tocando
	ld ix,0d280h		;4145
	call canal_musica		;4149   ; canal_del_cuadro: si el canal suena, un paso (0x41A6)
	ld a,008h		;414c   ; el canal 8: 0xD2C0, el primero del SCC
	ld (0d499h),a		;414e   ; guarda el bit del canal que se esta tocando
	ld ix,0d2c0h		;4151
	call canal_musica		;4155   ; un cuadro del canal
	ld a,010h		;4158   ; 0x10: 0xD300
	ld (0d499h),a		;415a   ; guarda el bit del canal que se esta tocando
	ld ix,0d300h		;415d
	call canal_musica		;4161   ; canal_del_cuadro: si el canal suena, un paso (0x41A6)
	ld a,020h		;4164   ; 0x20: 0xD340
	ld (0d499h),a		;4166   ; guarda el bit del canal que se esta tocando
	ld ix,0d340h		;4169
	call canal_musica		;416d   ; canal_del_cuadro: si el canal suena, un paso (0x41A6)
	ld a,040h		;4170   ; 0x40: 0xD380
	ld (0d499h),a		;4172   ; guarda el bit del canal que se esta tocando
	ld ix,0d380h		;4175
	call canal_musica		;4179   ; canal_del_cuadro: si el canal suena, un paso (0x41A6)
	ld a,080h		;417c   ; 0x80: 0xD3C0
	ld (0d499h),a		;417e   ; guarda el bit del canal que se esta tocando
	ld ix,0d3c0h		;4181
	call canal_musica		;4185   ; canal_del_cuadro: si el canal suena, un paso (0x41A6)
	ret			;4188
canal_musica:		; si el canal tiene musica (+0), un cuadro suyo
	ld a,(ix+000h)		;4189   ; lee el sonido del canal (0: callado; 0x40C0)
	or a			;418c   ; 0: parado
	call nz,cuadro_canal		;418d
canal_nada:		; ret
	ret			;4190
solo_un_canal:		; 0xD480 con el bit 1: solo el canal 0xD2C0, el registro de canales del SCC a 0xBF y la salida
	ld a,008h		;4191   ; el canal 8
	ld (0d499h),a		;4193   ; guarda el bit del canal que se esta tocando
	ld ix,0d2c0h		;4196
	call canal_musica		;419a   ; canal_del_cuadro: si el canal suena, un paso (0x41A6)
	ld a,0bfh		;419d   ; 0xBF
	ld (0d498h),a		;419f   ; a 0xD498
	call L_4A7D		;41a2   ; todo al SCC
	ret			;41a5
cuadro_canal:		; la cuenta de la nota (+4); al acabar, lee las ordenes desde +2/+3
	dec (ix+004h)		;41a6   ; la cuenta
	jp nz,efectos_nota		;41a9   ; aun suena: los efectos de la nota
	ld l,(ix+002h)		;41ac   ; la posicion
	ld h,(ix+003h)		;41af   ; lee por donde va la partitura (alto)
lee_musica:		; 0xFF fin, 0xD0-0xFE una orden (tablas 0x49AB y 0x4CA6); si no, la nota segun el modo (+9: bit 0 normal, bit 1, bits 2-4)
	ld a,(hl)			;41b2   ; el byte de la partitura
	cp 0ffh		;41b3   ; 0xFF: fin
	jp z,para_canal		;41b5   ; calla_canal: calla el canal IX
	cp 0d0h		;41b8   ; 0xD0 en adelante: orden
	jr c,L_41C3		;41ba
	call orden		;41bc
	inc hl			;41bf   ; la siguiente
	jp lee_musica		;41c0
L_41C3:
	bit 0,(ix+009h)		;41c3   ; +9 bit 0
	jp nz,nota		;41c7   ; bit 0: el PSG con la nota en la cifra alta
	bit 1,(ix+009h)		;41ca   ; +9 bit 1
	jp nz,nota_modo_1		;41ce   ; nota_scc: la nota del SCC segun IX+0D: 0 un silencio, 1 solo el volumen, 2 nota y volumen, 3 nota sola
	ld a,(ix+009h)		;41d1   ; +9 bits 2-4
	and 01ch		;41d4
	jp nz,nota_bateria		;41d6   ; nota_bateria: la bateria: su guion segun la octava (0x42FB) y su primera nota
	ret			;41d9   ; ninguno: no lee
nota:		; nibble bajo: la duracion en unidades (+0x14); nibble alto: la nota (0-11), o 12 en adelante silencio
	ld a,(hl)			;41da   ; la cifra baja: la duracion
	and 00fh		;41db
	ld b,a			;41dd
	ld a,(ix+014h)		;41de   ; la unidad
	jr z,L_41E7		;41e1   ; 0: una
	ld e,a			;41e3   ; duracion x tempo, con el acarreo al byte alto
L_41E4:
	add a,e			;41e4   ; por n
	djnz L_41E4		;41e5
L_41E7:
	ld (ix+004h),a		;41e7   ; +4: la cuenta
	ld a,(hl)			;41ea   ; la cifra alta: la nota
	and 0f0h		;41eb   ; la nota...
	rrca			;41ed   ; y el byte siguiente trae dos numeros
	rrca			;41ee
	rrca			;41ef
	rrca			;41f0
	call avanza_m		;41f1   ; guarda la posicion
	bit 7,(ix+009h)		;41f4   ; +9 bit 7: solo la duracion
	ret nz			;41f8   ; con el bit 7 (una lista) no hay periodo
	cp 00ch		;41f9   ; 12 en adelante: silencio
	jr nc,silencio		;41fb
	ld hl,0423eh		;41fd   ; el periodo de la nota (0x423E)
	ld e,a			;4200   ; la nota en la tabla
	ld d,000h		;4201
	add hl,de			;4203
	ld l,(hl)			;4204   ; a HL
	ld h,000h		;4205   ; HL = el periodo de la octava mas alta
	ld a,(ix+016h)		;4207   ; +0x16: la octava
	or a			;420a   ; la octava 0: tal cual
	jr z,L_4211		;420b   ; 0: la mas alta
	ld b,a			;420d
L_420E:
	add hl,hl			;420e   ; por 2, una vez por octava
	djnz L_420E		;420f
L_4211:
	ld (ix+010h),l		;4211   ; +0x10 y +0x11: el periodo
	ld (ix+011h),h		;4214   ; guarda el divisor de la nota (alto)
	ld e,(ix+015h)		;4217   ; +0x15: el volumen
	ld a,(0d480h)		;421a   ; 0xD480 bits 0 y 4...
	and 011h		;421d
	call nz,baja_por_fundido		;421f   ; ...0x4932 lo cambia
	ld (ix+012h),e		;4222   ; +0x12: el volumen de la nota
	ld a,(ix+00dh)		;4225   ; +0x0D: los bits 0-3 a cero...
	and 0f0h		;4228
	ld (ix+00dh),a		;422a   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 1,(ix+00dh)		;422d   ; ...y el bit 1: nota
	call empieza_nota		;4231   ; la nota empieza
	ret			;4234
silencio:		; +0x0D: los bits 0-3 a cero
	ld a,(ix+00dh)		;4235   ; lee las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	and 0f0h		;4238
	ld (ix+00dh),a		;423a   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;423d

; ----------------------------------------------------------------------
; DATOS notas_scc: el periodo de las 12 notas de la octava mas alta en el SCC
;   (y uno mas)
;   0x423e..0x424b  (13 bytes)
DATA_notas_scc:
	defb 06ah,064h,05eh,059h,054h,04fh,04ah,046h,042h,03fh,03bh,038h,035h	; 423e  jd^YTOJFB?.85

; ======================================================================
; CODIGO 0x424b..0x47d3  (1416 bytes)
; ======================================================================


nota_modo_1:		; +9 bit 1: segun +0x0D bits 0-1 (0 solo la duracion; 1 volumen en el nibble bajo; 2-3 con periodo de 12 bits, o solo el bajo, o volumen y periodo alto, segun +0x0E bits 5-6)
	ld a,(ix+00dh)		;424b   ; el SCC: IX+0D & 3
	and 003h		;424e   ; +0x0D bits 0-1
	jr z,L_42B5		;4250   ; 0: solo la duracion
	cp 001h		;4252   ; 1: volumen
	jr z,L_428C		;4254
	ld a,(hl)			;4256   ; el byte de la nota
	bit 6,(ix+00eh)		;4257   ; +0x0E bit 6: el byte es el periodo bajo
	jr nz,L_4278		;425b
	bit 5,(ix+00eh)		;425d   ; +0x0E bit 5: volumen y periodo alto
	jr nz,L_427D		;4261
	and 0f0h		;4263   ; nibble alto: el volumen; bajo: el periodo alto
	ld b,a			;4265
	xor (hl)			;4266   ; ...la baja el periodo alto
	ld d,a			;4267
	inc hl			;4268   ; el periodo bajo
	ld a,(hl)			;4269   ; y el byte siguiente, el bajo
	ld (ix+010h),a		;426a   ; +0x10
	ld (ix+011h),d		;426d   ; +0x11
	ld a,b			;4270   ; el volumen...
	rrca			;4271
	rrca			;4272
	rrca			;4273
	rrca			;4274
	ld b,a			;4275   ; ...a B
	jr L_4290		;4276
L_4278:
	ld (ix+010h),a		;4278   ; +0x10
	jr L_42A4		;427b
L_427D:
	and 0f0h		;427d   ; el volumen...
	rrca			;427f
	rrca			;4280
	rrca			;4281
	rrca			;4282
	ld b,a			;4283
	ld a,(hl)			;4284   ; el periodo alto...
	and 00fh		;4285
	ld (ix+011h),a		;4287   ; ...+0x11
	jr L_4290		;428a
L_428C:
	ld a,(hl)			;428c   ; el volumen, nibble bajo
	and 00fh		;428d
	ld b,a			;428f
L_4290:
	ld a,(0d499h)		;4290   ; el canal de turno
	cp 008h		;4293   ; los del PSG (1, 2, 4)...
	jr nc,L_429F		;4295
	bit 2,(ix+00dh)		;4297   ; ...con +0x0D bit 2...
	jr z,L_429F		;429b
	ld b,010h		;429d   ; ...volumen 16 (envolvente)
L_429F:
	inc b			;429f   ; + 2
	inc b			;42a0
	ld (ix+012h),b		;42a1   ; +0x12: el volumen de la nota
L_42A4:
	ld e,(ix+012h)		;42a4   ; el volumen
	ld a,(0d480h)		;42a7   ; 0xD480 bits 0 y 4...
	and 011h		;42aa
	call nz,baja_por_fundido		;42ac   ; ...0x4932 lo cambia
	ld (ix+012h),e		;42af   ; guarda el volumen de la nota
	call empieza_nota		;42b2   ; la nota empieza
L_42B5:
	bit 7,(ix+009h)		;42b5   ; +9 bit 7: solo la duracion
	ret nz			;42b9
	call avanza_m		;42ba   ; guarda la posicion
	ld a,(ix+013h)		;42bd   ; +0x13: la duracion...
	ld (ix+004h),a		;42c0   ; ...a la cuenta
	ret			;42c3
nota_bateria:		; +9 bits 2-4: la nota elige una secuencia de la tabla de 0x42FB; se lee como musica (+9 bit 1) y se vuelve detras (+0x17/+0x18)
	set 7,(ix+009h)		;42c4   ; +9 bit 7: solo la duracion
	call nota		;42c8   ; la duracion y la nota
	ld b,a			;42cb   ; B = la nota
	call tabla_bateria		;42cc   ; HL = la tabla
	ld a,b			;42cf   ; 2 bytes por nota
	add a,a			;42d0
	ld e,a			;42d1
	ld d,000h		;42d2
	add hl,de			;42d4
	ld e,(hl)			;42d5   ; la direccion de su secuencia
	inc hl			;42d6
	ld d,(hl)			;42d7
	ex de,hl			;42d8   ; HL = el guion
	ld a,(hl)			;42d9   ; su primer byte
L_42DA:
	set 1,(ix+009h)		;42da   ; +9 bit 1: se lee como musica
	call lee_musica		;42de   ; la lee
	res 1,(ix+009h)		;42e1   ; fuera el bit 1...
	res 7,(ix+009h)		;42e5   ; ...y el 7
	ld a,(ix+013h)		;42e9   ; la duracion...
	ld (ix+019h),a		;42ec   ; ...+0x19
	inc hl			;42ef   ; por donde va el guion
	ld (ix+017h),l		;42f0   ; +0x17/+0x18: donde se sigue
	ld (ix+018h),h		;42f3   ; guarda por donde va el guion de bateria (alto)
	set 0,(ix+00eh)		;42f6   ; +0x0E bit 0: dentro de una secuencia
	ret			;42fa
tabla_bateria:		; HL = la tabla de secuencias: por +9 (bit 2, 3 o 4) y +0x29 (0 o 1)
	bit 2,(ix+009h)		;42fb   ; +9 bit 2
	jp nz,L_4310		;42ff
	bit 3,(ix+009h)		;4302   ; +9 bit 3
	jp nz,tabla_b3		;4306
	bit 4,(ix+009h)		;4309   ; +9 bit 4
	jp nz,tabla_b4		;430d
L_4310:
	ld a,(ix+029h)		;4310   ; +0x29
	cp 000h		;4313   ; la octava 0
	jp z,tabla_b2_0		;4315
	cp 001h		;4318   ; la 1
	jp z,tabla_b2_1		;431a
tabla_b2_0:		; 0x5081
	ld hl,05081h		;431d
	ret			;4320
tabla_b2_1:		; 0x5168
	ld hl,05168h		;4321
	ret			;4324
tabla_b3:		; +9 bit 3, por +0x29
	ld a,(ix+029h)		;4325   ; lee la octava, para elegir el guion de bateria
	cp 000h		;4328   ; la octava 0
	jp z,tabla_b3_0		;432a
	cp 001h		;432d   ; la 1
	jp z,tabla_b3_1		;432f
tabla_b3_0:		; 0x5254
	ld hl,05254h		;4332
	ret			;4335
tabla_b3_1:		; 0x5368
	ld hl,05368h		;4336
	ret			;4339
tabla_b4:		; +9 bit 4, por +0x29
	ld a,(ix+029h)		;433a   ; lee la octava, para elegir el guion de bateria
	cp 000h		;433d   ; la octava 0
	jp z,tabla_b4_0		;433f
	cp 001h		;4342   ; la 1
	jp z,tabla_b4_1		;4344
tabla_b4_0:		; 0x547C
	ld hl,0547ch		;4347
	ret			;434a
tabla_b4_1:		; 0x547C (la misma)
	ld hl,0547ch		;434b
	ret			;434e
avanza_m:		; guarda HL + 1 como la posicion (+2 y +3)
	inc hl			;434f
	ld (ix+002h),l		;4350   ; guarda por donde va la partitura (bajo)
	ld (ix+003h),h		;4353   ; guarda por donde va la partitura (alto)
	ret			;4356
empieza_nota:		; pone a cero los efectos de la nota (+0x1D, +0x1E, +0x1F, +0x20, +0x31, +0x33 y varios bits de +0x0E, +0x0F, +0x30, +0x3C) y el volumen (+0x0C)
	call periodo_actual		;4357   ; la forma de onda
	res 4,(ix+00eh)		;435a   ; +0x0E bit 4 fuera
	bit 4,(ix+03ch)		;435e   ; +0x3C bit 4...
	jp z,L_4369		;4362
	set 6,(ix+03ch)		;4365   ; ...pasa a bit 6
L_4369:
	res 5,(ix+03ch)		;4369   ; +0x3C bit 5 fuera
	ld a,(ix+00fh)		;436d   ; +0x0F: fuera los bits 3 y 5
	and 0d7h		;4370
	ld (ix+00fh),a		;4372   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	xor a			;4375   ; A = 0
	ld (ix+01dh),a		;4376   ; +0x1D
	ld (ix+01eh),a		;4379   ; +0x1E
	ld (ix+031h),a		;437c   ; +0x31
	ld (ix+033h),a		;437f   ; +0x33
	res 6,(ix+030h)		;4382   ; +0x30 bit 6
	res 7,(ix+030h)		;4386   ; +0x30 bit 7
	res 7,(ix+00dh)		;438a   ; +0x0D bit 7
	res 5,(ix+030h)		;438e   ; +0x30 bit 5
	res 3,(ix+030h)		;4392   ; +0x30 bit 3
	ld (ix+01fh),a		;4396   ; +0x1F
	ld (ix+020h),a		;4399   ; +0x20
	set 2,(ix+00fh)		;439c   ; +0x0F bit 2
	ld a,(ix+012h)		;43a0   ; el volumen de la nota
	bit 7,(ix+00eh)		;43a3   ; +0x0E bit 7: menos +0x15
	jr z,L_43B0		;43a7
	ld e,(ix+015h)		;43a9
	sub e			;43ac
	call m,cero		;43ad   ; si sale negativo, 0
L_43B0:
	ld (ix+00ch),a		;43b0   ; +0x0C: el volumen
	set 1,(ix+030h)		;43b3   ; +0x30 bit 1
	ld a,(0d499h)		;43b7   ; el canal de turno
	cp 008h		;43ba   ; los del PSG...
	jr nc,L_43C3		;43bc
	bit 2,(ix+00dh)		;43be   ; ...con envolvente: ya esta
	ret nz			;43c2   ; ...no
L_43C3:
	bit 0,(ix+030h)		;43c3   ; +0x30 bit 0
	jr z,L_43D6		;43c7
	res 2,(ix+030h)		;43c9   ; fuera +0x30 bits 2 y 1...
	res 1,(ix+030h)		;43cd   ; pone a cero el bit 1 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	res 2,(ix+00fh)		;43d1   ; ...y +0x0F bit 2
	ret			;43d5
L_43D6:
	bit 1,(ix+00fh)		;43d6   ; +0x0F bit 1
	ret z			;43da
	ld a,(ix+025h)		;43db   ; +0x25...
	ld (ix+00ch),a		;43de   ; ...al volumen
	res 2,(ix+00fh)		;43e1   ; +0x0F bit 2 fuera
	ret			;43e5
cero:		; A = 0
	xor a			;43e6
	ret			;43e7
efectos_nota:		; mientras suena la nota, cada cuadro: dentro de una secuencia, su paso; si no, segun los bits: +0x3C bit 4 deslizamiento, +0x0E bit 2 vibrato, +0x0F bit 0 y bit 6 el volumen, +0x0D bit 6 0x4775
	bit 0,(ix+00eh)		;43e8   ; +0x0E bit 0: secuencia
	jp nz,paso_secuencia		;43ec   ; golpe_de_bateria: la bateria: al acabar la cuenta del golpe, el siguiente del guion
	bit 4,(ix+03ch)		;43ef   ; +0x3C bit 4
	call nz,deslizamiento		;43f3   ; deslizamiento
	bit 2,(ix+00eh)		;43f6   ; +0x0E bit 2
	call nz,vibrato		;43fa   ; vibrato
	bit 0,(ix+00fh)		;43fd   ; +0x0F bit 0
	call nz,envolvente		;4401   ; volumen (envolvente)
	bit 6,(ix+00fh)		;4404   ; +0x0F bit 6
	call nz,envolvente_2		;4408   ; volumen (la otra envolvente)
	bit 6,(ix+00dh)		;440b   ; +0x0D bit 6
	call nz,cambia_onda		;440f
	ret			;4412
paso_secuencia:		; la cuenta de la secuencia (+0x19); al acabar, la nota siguiente de la secuencia (+0x17/+0x18); con 0xFF, fin
	dec (ix+019h)		;4413   ; la cuenta
	ret nz			;4416   ; aun no
	ld l,(ix+017h)		;4417   ; la posicion en la secuencia
	ld h,(ix+018h)		;441a   ; lee por donde va el guion de bateria (alto)
	ld a,(hl)			;441d   ; el byte
	cp 0ffh		;441e   ; 0xFF: fin
	jr z,fin_secuencia		;4420
	set 7,(ix+009h)		;4422   ; +9 bit 7: solo la duracion
	call L_42DA		;4426   ; la nota siguiente
	ret			;4429
fin_secuencia:		; fuera de la secuencia: volumen 0 y +0x0D bits 0-3 a cero
	res 0,(ix+00eh)		;442a   ; +0x0E bit 0 fuera
	xor a			;442e   ; volumen y modo a 0
	ld (ix+00ch),a		;442f   ; volumen 0
	ld a,(ix+00dh)		;4432   ; +0x0D bits 0-3...
	and 0f0h		;4435
	ld (ix+00dh),a		;4437   ; ...a cero
	ret			;443a
periodo_actual:		; +0x0A/+0x0B = el periodo (+0x10/+0x11), mas +0x26 si +0x0E bit 1
	ld e,(ix+010h)		;443b   ; el periodo
	ld d,(ix+011h)		;443e   ; lee el divisor de la nota (alto)
	bit 1,(ix+00eh)		;4441   ; +0x0E bit 1: desplazado
	jr z,L_444F		;4445
	ld a,(ix+026h)		;4447   ; + 0x26
	add a,e			;444a
	ld e,a			;444b
	jr nc,L_444F		;444c
	inc d			;444e
L_444F:
	ld (ix+00ah),e		;444f   ; al de ahora
	ld (ix+00bh),d		;4452   ; guarda el periodo (alto)
	ret			;4455
vibrato:		; +0x1E cuenta cuadros: la primera vez espera +0x1A (si +0x0E bit 3), luego cada +0x1B cuadros suma y resta por turnos +0x1C al periodo de ahora
	inc (ix+01eh)		;4456   ; un cuadro mas
	ld a,(ix+01eh)		;4459   ; lee la cuenta del vibrato
	ld b,(ix+00eh)		;445c   ; +0x0E
	bit 4,b		;445f   ; bit 4: ya paso la espera
	jr nz,L_4475		;4461
	bit 3,b		;4463   ; bit 3: con espera
	jr z,L_4475		;4465
	cp (ix+01ah)		;4467   ; la espera
	ret nz			;446a
	ld (ix+01eh),000h		;446b   ; a cero
	set 4,(ix+00eh)		;446f   ; espera pasada
	jr L_4479		;4473
L_4475:
	cp (ix+01bh)		;4475   ; cada +0x1B cuadros
	ret nz			;4478
L_4479:
	ld e,(ix+00ah)		;4479   ; el periodo de ahora
	ld d,(ix+00bh)		;447c   ; lee el periodo (alto)
	ld b,(ix+01ch)		;447f   ; cuanto
	ld a,(ix+01dh)		;4482   ; +0x1D: arriba o abajo, por turnos
	cpl			;4485   ; el vibrato va y viene
	ld (ix+01dh),a		;4486   ; guarda hacia donde va el vibrato
	and a			;4489
	ld a,e			;448a   ; sube o baja el periodo
	jr nz,L_4494		;448b
	add a,b			;448d   ; suma
	ld e,a			;448e
	jr nc,L_4499		;448f
	inc d			;4491
	jr L_4499		;4492
L_4494:
	sub b			;4494   ; resta
	ld e,a			;4495
	jr nc,L_4499		;4496
	dec d			;4498
L_4499:
	ld (ix+00ah),e		;4499   ; guardado
	ld (ix+00bh),d		;449c   ; guarda el periodo (alto)
	ld (ix+01eh),000h		;449f   ; la cuenta a cero
	ret			;44a3
envolvente:		; el volumen de ahora (+0x0C) por la envolvente; los canales del PSG con envolvente del PSG no
	ld a,(0d499h)		;44a4   ; el canal de turno
	cp 008h		;44a7   ; los del PSG...
	jr nc,L_44B0		;44a9
	bit 2,(ix+00dh)		;44ab   ; ...con envolvente
	ret nz			;44af   ; los del PSG, si no llevan envolvente
L_44B0:
	call paso_envolvente		;44b0   ; la envolvente
	ld (ix+00ch),e		;44b3   ; el volumen nuevo
	ret			;44b6
paso_envolvente:		; E = el volumen; +0x1F cuenta los cuadros de la fase; las fases por +0x0F (bits 2, 3, 4, 5) y +0x30 (bits 1, 2)
	ld e,(ix+00ch)		;44b7   ; el volumen de ahora
	inc (ix+01fh)		;44ba   ; un cuadro mas
	ld b,(ix+01fh)		;44bd   ; B = los de la fase
	ld a,(ix+024h)		;44c0   ; +0x24: cuando se suelta
	cp (ix+004h)		;44c3   ; comparado con lo que queda de nota
	call nc,a_suelta		;44c6   ; a la fase final
	bit 5,(ix+00fh)		;44c9   ; +0x0F bit 5: fase final
	jp nz,suelta		;44cd
	bit 3,(ix+00fh)		;44d0   ; +0x0F bit 3
	jr nz,sostiene		;44d4
	bit 2,(ix+00fh)		;44d6   ; +0x0F bit 2
	jr nz,baja		;44da
	bit 1,(ix+030h)		;44dc   ; +0x30 bit 1: subida
	jr nz,sube		;44e0
	bit 2,(ix+030h)		;44e2   ; +0x30 bit 2
	jr nz,sube_a		;44e6
	ld a,(ix+035h)		;44e8   ; baja +0x35...
	ld d,a			;44eb
	ld a,e			;44ec   ; ...del volumen
	sub d			;44ed
	jp c,L_44F7		;44ee   ; no por debajo de +0x34
	cp (ix+034h)		;44f1
	jp nc,L_44FA		;44f4
L_44F7:
	ld a,(ix+034h)		;44f7   ; el minimo
L_44FA:
	ld e,a			;44fa   ; E = el volumen
	ld a,b			;44fb   ; a los +0x25 cuadros...
	cp (ix+025h)		;44fc
	ret nz			;44ff
	set 2,(ix+030h)		;4500   ; ...+0x30 bit 2
	ret			;4504
sube_a:		; sube de uno en uno hasta +0x12 - +0x36; luego +0x0F bit 2
	ld a,(ix+012h)		;4505   ; el volumen de la nota
	sub (ix+036h)		;4508   ; menos +0x36
	ld c,a			;450b
	ld a,e			;450c   ; uno mas
	inc a			;450d   ; sube uno
	ld e,a			;450e
	cp c			;450f   ; llego?
	ret c			;4510   ; aun no ha llegado
	set 2,(ix+00fh)		;4511   ; si: la fase siguiente
	ld (ix+01fh),000h		;4515   ; la cuenta a cero
	ld e,c			;4519   ; el tope
	ret			;451a
sube:		; sube de uno en uno hasta +0x12; luego +0x0F bit 2
	ld a,e			;451b   ; el ataque: sube 1...
	inc a			;451c   ; uno mas
	ld e,a			;451d
	cp (ix+012h)		;451e   ; llego?
	ret c			;4521
	set 2,(ix+00fh)		;4522   ; si: la fase siguiente
	ld e,(ix+012h)		;4526   ; el tope
	ld (ix+01fh),000h		;4529   ; la cuenta a cero
	ret			;452d
baja:		; baja de uno en uno sin pasar de +0x34; a los +0x21 cuadros, +0x0F bit 3
	ld a,e			;452e   ; baja 1...
	dec a			;452f   ; uno menos
	jp m,L_453C		;4530   ; por debajo de 0...
	cp (ix+034h)		;4533   ; ...o de +0x34...
	jp c,L_453C		;4536
	ld e,a			;4539   ; bien
	jr L_4540		;453a
L_453C:
	ld a,(ix+034h)		;453c   ; ...el minimo
	ld e,a			;453f
L_4540:
	ld a,b			;4540   ; los cuadros de la fase
	cp (ix+021h)		;4541   ; +0x21
	ret c			;4544
	ld (ix+01fh),000h		;4545   ; la cuenta a cero
	set 3,(ix+00fh)		;4549   ; la fase siguiente
	ret			;454d
sostiene:		; cada +0x22 cuadros uno menos (sin pasar de +0x34), +0x23 veces; luego +0x0F bit 5
	bit 4,(ix+00fh)		;454e   ; +0x0F bit 4: otra forma
	jp nz,sostiene_2		;4552
	ld a,b			;4555   ; cada +0x22 cuadros
	cp (ix+022h)		;4556
	ret nz			;4559
	ld a,e			;455a   ; ...baja 1
	dec a			;455b   ; uno menos
	jp m,L_4578		;455c
	cp (ix+034h)		;455f
	jr c,L_4578		;4562
	ld e,a			;4564   ; E = el volumen
	inc (ix+020h)		;4565   ; una vez mas
	ld a,(ix+020h)		;4568   ; lee la segunda cuenta de la envolvente
	cp (ix+023h)		;456b   ; +0x23 veces
	ld (ix+01fh),000h		;456e   ; la cuenta a cero
	ret nz			;4572
	set 5,(ix+00fh)		;4573   ; a la fase final
	ret			;4577
L_4578:
	ld a,(ix+034h)		;4578   ; el minimo
	ld e,a			;457b
	ret			;457c
sostiene_2:		; baja +0x22 cada cuadro (sin pasar de +0x34); a los +0x23 cuadros, la fase final
	ld a,(ix+022h)		;457d   ; de golpe: el volumen menos IX+22, sin pasar de IX+34; a los IX+23 cuadros, la caida final
	ld d,a			;4580   ; D = lo que baja
	ld a,e			;4581   ; menos +0x22
	sub d			;4582   ; el volumen menos D, sin pasar del minimo
	jp c,L_458C		;4583
	cp (ix+034h)		;4586
	jp nc,L_458F		;4589
L_458C:
	ld a,(ix+034h)		;458c   ; el minimo
L_458F:
	ld e,a			;458f   ; E = el volumen
	ld a,b			;4590   ; a los +0x23 cuadros...
	cp (ix+023h)		;4591
	ret nz			;4594
	set 5,(ix+00fh)		;4595   ; ...la fase final
	ret			;4599
suelta:		; fase final: cuando lo que queda de nota es +0x24 o menos, baja de uno en uno (sin pasar de +0x34)
	ld a,(ix+024h)		;459a   ; la caida: cuando la nota llega a IX+24...
	cp (ix+004h)		;459d   ; lo que queda de nota
	jr nc,L_45A3		;45a0   ; aun no
	ret			;45a2
L_45A3:
	ld a,e			;45a3   ; baja uno, sin pasar del minimo
	dec a			;45a4   ; uno menos
	jp m,L_45AF		;45a5
	cp (ix+034h)		;45a8   ; sin pasar de +0x34
	jr c,L_45AF		;45ab
	jr L_45B2		;45ad
L_45AF:
	ld a,(ix+034h)		;45af   ; el minimo
L_45B2:
	ld e,a			;45b2
	ret			;45b3
a_suelta:		; +0x0F bit 5: la fase final
	set 5,(ix+00fh)		;45b4   ; pone a uno el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;45b8
deslizamiento:		; +0x3C bit 6: el periodo va hacia el de la nota en +0x3A pasos de +0x39 (bit 7 hacia abajo, bit 5 ya empezado)
	bit 6,(ix+03ch)		;45b9   ; +0x3C bit 6: en marcha
	ret z			;45bd
	bit 7,(ix+03ch)		;45be   ; bit 7: hacia abajo
	jp nz,desliza_abajo		;45c2
	bit 5,(ix+03ch)		;45c5   ; bit 5: ya empezado
	jp nz,L_45E5		;45c9
	ld l,(ix+010h)		;45cc   ; el periodo de la nota
	ld h,(ix+011h)		;45cf   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;45d2   ; +0x3A pasos
L_45D5:
	ld d,000h		;45d5   ; el periodo mas el paso, B veces
	ld e,(ix+039h)		;45d7   ; de +0x39
	add hl,de			;45da   ; suma...
	jp nc,L_45E0		;45db   ; si da la vuelta, se deshace
	sbc hl,de		;45de   ; ...no
L_45E0:
	djnz L_45D5		;45e0   ; los pasos
	jp desliza_empieza		;45e2
L_45E5:
	ld a,(ix+00ah)		;45e5   ; el de ahora...
	ld d,(ix+00bh)		;45e8   ; lee el periodo (alto)
	sbc a,(ix+039h)		;45eb   ; ...menos el paso
	ld e,a			;45ee   ; el periodo menos el paso
	jp nc,L_45FC		;45ef   ; sin pasar de 0...
	ld a,d			;45f2   ; sin bajar de 1
	or a			;45f3
	jr nz,L_45FB		;45f4
	ld de,00001h		;45f6   ; ...1
	jr L_45FC		;45f9
L_45FB:
	dec d			;45fb
L_45FC:
	ld (ix+00ah),e		;45fc   ; guardado
	ld (ix+00bh),d		;45ff   ; guarda el periodo (alto)
	dec (ix+03ah)		;4602   ; un paso menos
	ld a,(ix+03ah)		;4605   ; lee la cuenta del deslizamiento
	or a			;4608
	ret nz			;4609   ; aun quedan
	jp desliza_fin		;460a   ; acabado
desliza_abajo:		; como deslizamiento, al reves
	bit 5,(ix+03ch)		;460d   ; bit 7: al reves, desde el divisor - IX+39 x IX+3A y subiendo IX+39 cada cuadro
	jp nz,desliza_paso		;4611
	ld l,(ix+010h)		;4614   ; el periodo de la nota
	ld h,(ix+011h)		;4617   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;461a   ; +0x3A pasos
L_461D:
	ld d,000h		;461d   ; el periodo menos el paso, B veces
	ld e,(ix+039h)		;461f
	sbc hl,de		;4622   ; resta...
	jp nc,L_4628		;4624   ; ...sin pasar de 0
	add hl,de			;4627
L_4628:
	djnz L_461D		;4628   ; los pasos
desliza_empieza:		; el periodo de salida; +0x3C bit 5
	ld (ix+00ah),l		;462a   ; el de ahora
	ld (ix+00bh),h		;462d   ; guarda el periodo (alto)
	set 5,(ix+03ch)		;4630   ; empezado
	ret			;4634
desliza_paso:		; un paso hacia arriba
	ld l,(ix+00ah)		;4635   ; el de ahora
	ld h,(ix+00bh)		;4638   ; lee el periodo (alto)
	ld d,000h		;463b
	ld e,(ix+039h)		;463d   ; + el paso
	add hl,de			;4640
	ld (ix+00ah),l		;4641   ; guardado
	ld (ix+00bh),h		;4644   ; guarda el periodo (alto)
	dec (ix+03ah)		;4647   ; un paso menos
	ld a,(ix+03ah)		;464a   ; lee la cuenta del deslizamiento
	or a			;464d
	ret nz			;464e   ; aun quedan
desliza_fin:		; fuera +0x3C bit 6, el periodo de la nota y los pasos otra vez de +0x3B
	res 6,(ix+03ch)		;464f   ; parado
	ld e,(ix+010h)		;4653   ; el periodo de la nota...
	ld d,(ix+011h)		;4656   ; lee el divisor de la nota (alto)
	ld (ix+00ah),e		;4659   ; ...el de ahora
	ld (ix+00bh),d		;465c   ; guarda el periodo (alto)
	ld a,(ix+03bh)		;465f   ; +0x3B...
	ld (ix+03ah),a		;4662   ; ...los pasos
	ret			;4665
envolvente_2:		; como envolvente, con paso_envolvente_2
	ld a,(0d499h)		;4666   ; el canal de turno
	cp 008h		;4669   ; los del PSG...
	jr nc,L_4672		;466b
	bit 2,(ix+00dh)		;466d   ; ...con envolvente
	ret nz			;4671
L_4672:
	call paso_envolvente_2		;4672   ; sube (0x451B) y baja (0x452E) como la primera; despues, con decimales
	ld (ix+00ch),e		;4675   ; el volumen nuevo
	ret			;4678
paso_envolvente_2:		; +0x0F bit 3 sostiene; bit 2 baja; si no, sube
	ld e,(ix+00ch)		;4679   ; el volumen de ahora
	inc (ix+01fh)		;467c   ; un cuadro mas
	ld b,(ix+01fh)		;467f   ; lee la cuenta de la envolvente
	bit 3,(ix+00fh)		;4682   ; +0x0F bit 3
	jr nz,L_4692		;4686
	bit 2,(ix+00fh)		;4688   ; +0x0F bit 2
	jp nz,baja		;468c
	jp sube		;468f   ; si no, sube
L_4692:
	bit 3,(ix+030h)		;4692   ; +0x30 bit 3: acabada
	ret nz			;4696
	bit 5,(ix+00fh)		;4697   ; +0x0F bit 5: sube
	jp nz,sube_fino		;469b
baja_fino:		; baja con fraccion (+0x37, 4 bits de fraccion) +0x23 cada cuadro, desde el volumen menos +0x38, sin pasar de +0x34; a los +0x22 cuadros sube
	ld a,(ix+023h)		;469e   ; el paso
	ld d,a			;46a1   ; D = el sosten
	bit 5,(ix+030h)		;46a2   ; +0x30 bit 5: ya empezado
	ld a,(ix+037h)		;46a6   ; la fraccion de ahora
	jr nz,L_46C5		;46a9
	set 5,(ix+030h)		;46ab   ; empieza
	ld a,e			;46af   ; el volumen menos +0x38...
	sub (ix+038h)		;46b0   ; el volumen menos ix+0x38, sin pasar del minimo
	jr c,L_46BA		;46b3   ; ...sin pasar de +0x34...
	cp (ix+034h)		;46b5
	jr nc,L_46BD		;46b8
L_46BA:
	ld a,(ix+034h)		;46ba   ; ...el minimo
L_46BD:
	ld (ix+020h),a		;46bd   ; +0x20: hasta donde sube luego
	ld a,e			;46c0   ; el volumen con su fraccion (x 16)
	rlca			;46c1
	rlca			;46c2
	rlca			;46c3
	rlca			;46c4
L_46C5:
	sub d			;46c5   ; menos el paso
	jp c,bajada_minimo		;46c6   ; por debajo de 0
	ld (ix+037h),a		;46c9   ; la fraccion nueva
	rrca			;46cc   ; el volumen entero
	rrca			;46cd
	rrca			;46ce
	rrca			;46cf
	and 00fh		;46d0   ; la parte entera, contra el minimo
	cp (ix+034h)		;46d2   ; por debajo de +0x34
	jp c,bajada_minimo		;46d5
	ld a,(ix+037h)		;46d8   ; redondea...
	bit 3,a		;46db
	jr z,L_46E1		;46dd
	add a,010h		;46df   ; ...media unidad arriba
L_46E1:
	rrca			;46e1
	rrca			;46e2
	rrca			;46e3
	rrca			;46e4
	and 00fh		;46e5   ; E = el volumen
	ld e,a			;46e7   ; el volumen
	cp (ix+034h)		;46e8   ; llego al minimo
	jr nz,fin_bajada		;46eb
en_minimo:		; +0x30 bit 4
	set 4,(ix+030h)		;46ed   ; pone a uno el bit 4 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
fin_bajada:		; a los +0x22 cuadros: a subir (+0x0F bit 5), cuenta a cero
	ld a,b			;46f1   ; los cuadros
	cp (ix+022h)		;46f2
	ret nz			;46f5
	set 5,(ix+00fh)		;46f6   ; a subir
	res 5,(ix+030h)		;46fa   ; de nuevas
	ld (ix+01fh),000h		;46fe   ; la cuenta a cero
	ret			;4702
bajada_minimo:		; el minimo, con su fraccion
	ld a,(ix+034h)		;4703   ; el minimo...
	rlca			;4706   ; el minimo con fraccion
	rlca			;4707
	rlca			;4708
	rlca			;4709
	ld (ix+037h),a		;470a   ; ...x 16
	ld a,(ix+034h)		;470d
	ld e,a			;4710
	jr en_minimo		;4711
sube_fino:		; sube con fraccion +0x24 cada cuadro hasta +0x20 (si +0x30 bit 4) o 15; a los +0x22 cuadros, a bajar
	ld a,(ix+024h)		;4713   ; el paso
	ld d,a			;4716   ; D = el paso del final
	bit 5,(ix+030h)		;4717   ; ya empezado
	ld a,(ix+037h)		;471b   ; la fraccion de ahora
	jr nz,L_4734		;471e
	set 5,(ix+030h)		;4720   ; empieza
	ld a,e			;4724   ; el volumen
	bit 4,(ix+030h)		;4725   ; +0x30 bit 4: con tope +0x20
	jr z,L_4730		;4729
	cp (ix+020h)		;472b   ; ya esta arriba
	jr nc,arriba		;472e
L_4730:
	rlca			;4730   ; x 16
	rlca			;4731
	rlca			;4732
	rlca			;4733
L_4734:
	add a,d			;4734   ; mas el paso
	ld (ix+037h),a		;4735   ; la fraccion nueva
	jp c,tope_15		;4738   ; se pasa de 15
	bit 3,a		;473b   ; redondea
	jr z,L_4743		;473d
	add a,010h		;473f
	jr c,tope_15		;4741
L_4743:
	rrca			;4743   ; el volumen entero
	rrca			;4744
	rrca			;4745
	rrca			;4746
	and 00fh		;4747
pon_subida:		; E = el volumen; con tope +0x20 o a los +0x22 cuadros, a bajar
	ld e,a			;4749   ; E = el volumen
	bit 4,(ix+030h)		;474a   ; con tope?
	jr z,L_4755		;474e
	cp (ix+020h)		;4750   ; llego al tope
	jr nc,a_bajar		;4753
L_4755:
	ld a,b			;4755   ; los cuadros
	cp (ix+022h)		;4756
	ret nz			;4759
a_bajar:		; +0x0F bit 5 y +0x30 bit 5 fuera, la cuenta a cero
	res 5,(ix+00fh)		;475a   ; pone a cero el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 5,(ix+030h)		;475e   ; pone a cero el bit 5 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld (ix+01fh),000h		;4762   ; la cuenta de la envolvente = 0x00
	ret			;4766
tope_15:		; volumen 15
	ld (ix+037h),0f0h		;4767   ; el volumen con decimales de la segunda envolvente = 0xF0
	ld a,00fh		;476b
	jr pon_subida		;476d
arriba:		; +0x30 bit 3: acabada
	set 3,(ix+030h)		;476f   ; pone a uno el bit 3 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr a_bajar		;4773
cambia_onda:		; +0x0D bit 6: cambia la forma de onda (+0x27/+0x28) segun +0x0D bits 4-5, con la cuenta +0x31 (paso +0x32 en +0x33)
	bit 7,(ix+030h)		;4775   ; +0x30 bit 7: acabado
	ret nz			;4779
	bit 7,(ix+00dh)		;477a   ; +0x0D bit 7: ya empezado
	jr nz,L_478C		;477e
	ld (ix+033h),010h		;4780   ; empieza: +0x33 = 0x10
	res 6,(ix+030h)		;4784   ; +0x30 bit 6 fuera
	set 7,(ix+00dh)		;4788   ; empezado
L_478C:
	ld a,(ix+00dh)		;478c   ; +0x0D bits 4-5: la forma
	and 030h		;478f   ; los bits 4 y 5 de ix+0x0D
	jr z,$+82		;4791   ; 0: tabla 0x4818 hasta la 14
	cp 010h		;4793
	jr z,$+90		;4795   ; 0x10: tabla 0x4818 hasta la 8
	cp 020h		;4797
	jr z,$+81		;4799   ; 0x20: tabla 0x4837 hasta la 8
	ld e,(ix+032h)		;479b   ; 0x30: el paso
	ld a,(ix+033h)		;479e   ; la fraccion
	add a,e			;47a1   ; mas el paso
	jr nc,L_47A8		;47a2
	set 6,(ix+030h)		;47a4   ; se paso: +0x30 bit 6
L_47A8:
	ld (ix+033h),a		;47a8   ; guardada
	and 0f0h		;47ab   ; la parte entera...
	rrca			;47ad
	rrca			;47ae
	rrca			;47af
	rrca			;47b0
	bit 6,(ix+030h)		;47b1   ; se paso?
	jr z,pon_cuenta_onda		;47b5
	bit 4,(ix+031h)		;47b7   ; +0x31 bit 4
	jr z,L_47C5		;47bb
	res 6,(ix+030h)		;47bd   ; sin pasarse
	and 00fh		;47c1
	jr pon_cuenta_onda		;47c3
L_47C5:
	add a,010h		;47c5   ; 16 mas
pon_cuenta_onda:		; +0x31 = A, sin pasar de 0x1F
	ld (ix+031h),a		;47c7   ; guarda por donde va la onda que cambia (0-0x1F)
	cp 020h		;47ca   ; menos de 0x20: vale
	ret c			;47cc
	and 01fh		;47cd   ; si no, los 5 bits
	ld (ix+031h),a		;47cf   ; guarda por donde va la onda que cambia (0-0x1F)
	ret			;47d2

; ----------------------------------------------------------------------
; DATOS suelto: `ld a,(ix+0x31) / cp 8` (el mismo trozo que en las otras
;   imagenes SCC): ni el trazado ni la ejecucion pasan por aqui
;   0x47d3..0x47d8  (5 bytes)
DATA_suelto:
	defb 0ddh,07eh,031h,0feh,008h	; 47d3

; ======================================================================
; CODIGO 0x47d8..0x4818  (64 bytes)
; ======================================================================


onda_de_tabla:		; DE = 0x4818; con la cuenta en la ultima, a cero
	ld de,04818h		;47d8
	jr nz,lee_onda		;47db   ; no es la ultima
	xor a			;47dd   ; vuelta a la 0
	ld (ix+031h),a		;47de
	jr lee_onda		;47e1
onda_14:		; +0x0D bits 4-5 = 0: tabla 0x4818, 14 pasos
	ld a,(ix+031h)		;47e3   ; la cuenta
	cp 00eh		;47e6   ; la 14?
	jr onda_de_tabla		;47e8
onda_b07:		; tabla 0x4837, 8 pasos
	ld de,04837h		;47ea
	jr onda_8		;47ed
onda_ae8:		; tabla 0x4818, 8 pasos
	ld de,04818h		;47ef
onda_8:		; la cuenta; en la 8, acabado
	ld a,(ix+031h)		;47f2
	cp 008h		;47f5   ; la 8: acabado
	jr z,onda_acabada		;47f7
lee_onda:		; la cuenta elige un numero de la tabla, y ese numero una direccion de forma de onda (0x4818 + 2n) a +0x27/+0x28
	add a,e			;47f9   ; tabla + la cuenta
	ld e,a			;47fa
	jr nc,L_47FE		;47fb
	inc d			;47fd
L_47FE:
	ld a,(de)			;47fe   ; el numero...
	add a,a			;47ff   ; ...x 2
	add a,e			;4800
	ld e,a			;4801
	jr nc,L_4805		;4802
	inc d			;4804
L_4805:
	ld a,(de)			;4805   ; la direccion de la forma de onda
	ld (ix+027h),a		;4806   ; +0x27
	inc de			;4809
	ld a,(de)			;480a
	ld (ix+028h),a		;480b   ; +0x28
	ld (ix+030h),000h		;480e   ; +0x30 a cero
	ret			;4812
onda_acabada:		; +0x30 bit 7
	set 7,(ix+030h)		;4813
	ret			;4817

; ----------------------------------------------------------------------
; DATOS tablas_onda: las tablas de cambio de forma de onda (0x4818, 0x4837) y
;   sus direcciones
;   0x4818..0x48d2  (186 bytes)
DATA_tablas_onda:
	defb 000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,002h,002h,002h	; 4818  ................
	defb 002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,004h,004h,004h,004h,000h	; 4828  ................
	defb 001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h,007h,007h,008h,008h	; 4838  ................
	defb 009h,009h,00ah,00ah,00bh,00bh,00ch,00ch,00dh,00dh,00eh,00eh,00fh,00fh,001h,003h	; 4848  ................
	defb 004h,006h,007h,009h,00ah,00ch,00dh,00fh,010h,012h,013h,015h,016h,018h,019h,01bh	; 4858  ................
	defb 01ch,01eh,01fh,001h,002h,004h,005h,007h,008h,00ah,00bh,00dh,00eh,002h,004h,006h	; 4868  ................
	defb 008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,000h,002h,004h,006h,008h	; 4878  ................
	defb 00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh,000h,002h,005h,007h,00ah	; 4888  ................
	defb 00ch,00fh,011h,014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,00fh,011h	; 4898  ................
	defb 014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,003h,006h,009h,00ch,00fh	; 48a8  ................
	defb 012h,015h,018h,01bh,01eh,001h,004h,007h,00ah,00dh,010h,013h,016h,019h,01ch,01fh	; 48b8  ................
	defb 002h,005h,008h,00bh,00eh,011h,014h,017h,01ah,01dh	; 48c8  ..........

; ======================================================================
; CODIGO 0x48d2..0x49ab  (217 bytes)
; ======================================================================


L_48D2:
	ld de,0d494h		;48d2   ; 0xD494: cada cuantos cuadros
	ld a,(de)			;48d5   ; B = cuadros por paso
	ld b,a			;48d6
	inc de			;48d7
	ld a,(de)			;48d8
	ld c,a			;48d9   ; C = pasos
	ld hl,0d496h		;48da   ; la cuenta de cuadros
	inc (hl)			;48dd   ; uno mas
	ld a,(hl)			;48de
	cp b			;48df   ; aun no
	ret nz			;48e0   ; aun no
	ld (hl),000h		;48e1   ; a cero
	inc hl			;48e3   ; la cuenta de veces: 0xD497
	inc (hl)			;48e4
	ld a,(hl)			;48e5
	cp c			;48e6   ; todos: se acaba
	ret nz			;48e7   ; aun no
	ld hl,0d480h		;48e8   ; acabado
	res 0,(hl)		;48eb
	xor a			;48ed   ; las dos cuentas a cero
	ld hl,0d496h		;48ee   ; apunta a la cuenta del fundido (y 0xD497, los pasos dados)
	ld (hl),a			;48f1
	inc hl			;48f2
	ld (hl),a			;48f3
	ld a,(0d240h)		;48f4   ; la musica del canal 0xD240...
	ld e,a			;48f7
	ld a,(0d280h)		;48f8   ; ...y la del 0xD280
	cp e			;48fb
	jr nz,L_490C		;48fc   ; distintas: no se paran esos dos
	ld ix,0d280h		;48fe   ; para el 0xD280...
	call para_canal		;4902   ; acaba el canal: todo a 0
	ld ix,0d2c0h		;4905   ; ...y el 0xD2C0
	call para_canal		;4909   ; acaba el canal: todo a 0
L_490C:
	ld de,00040h		;490c   ; 0x40 bytes por canal
	ld ix,0d200h		;490f   ; para el 0xD200...
	call para_canal		;4913   ; acaba el canal: todo a 0
	add ix,de		;4916   ; ...el 0xD240
	call para_canal		;4918   ; acaba el canal: todo a 0
	ld ix,0d300h		;491b   ; el 0xD300...
	call para_canal		;491f   ; acaba el canal: todo a 0
	add ix,de		;4922   ; ...0xD340...
	call para_canal		;4924   ; acaba el canal: todo a 0
	add ix,de		;4927   ; ...0xD380...
	call para_canal		;4929   ; acaba el canal: todo a 0
	add ix,de		;492c   ; ...y 0xD3C0
	call para_canal		;492e   ; acaba el canal: todo a 0
	ret			;4931
baja_por_fundido:		; E = el volumen menos 0xD497 (el fundido), o 0
	ld a,(0d240h)		;4932   ; si los canales 0xD240 y 0xD280 llevan la misma musica...
	ld b,a			;4935
	ld a,(0d280h)		;4936
	cp b			;4939   ; ...distinto del del 3...
	jr z,L_4942		;493a
	ld a,(0d499h)		;493c   ; ...o el de turno no es el 4 ni el 8: nada
	and 0f3h		;493f   ; ...los efectos (canales 3 y 4) no bajan con el fundido
	ret z			;4941
L_4942:
	bit 2,(ix+00dh)		;4942   ; +0x0D bit 2: callado
	jr nz,callado		;4946   ; con envolvente, el volumen a 0
	ld a,(0d497h)		;4948   ; la cuenta del fundido
	ld b,a			;494b
	ld a,e			;494c   ; el volumen menos la cuenta
	sub b			;494d
	ld e,000h		;494e
	ret m			;4950   ; negativo: 0
	ld e,a			;4951
	ret			;4952
callado:		; E = 0
	ld e,000h		;4953
	ret			;4955
para_canal:		; el canal a cero (+0, +1, +5, +6, +0x0A-+0x0F); en los del PSG, los bits de 0xD49C
	xor a			;4956   ; acaba el canal: todo a 0
	ld (ix+000h),a		;4957   ; +0: sin musica
	ld (ix+001h),a		;495a   ; +1: sin prioridad
	ld (ix+005h),a		;495d
	ld (ix+006h),a		;4960
	ld (ix+00ah),a		;4963   ; guarda el periodo (bajo)
	ld (ix+00bh),a		;4966   ; guarda el periodo (alto)
	ld (ix+00ch),a		;4969   ; guarda el volumen de ahora
	ld (ix+00dh),a		;496c
	ld (ix+00eh),a		;496f   ; guarda las banderas de los efectos del canal
	ld (ix+00fh),a		;4972   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(0d499h)		;4975   ; el canal de turno
	cp 008h		;4978   ; los del SCC: ya esta
	ret nc			;497a
	cp 004h		;497b
	ld hl,0d49ch		;497d
	jr nz,L_4991		;4980
	res 0,(hl)		;4982
	res 1,(hl)		;4984
	bit 3,(hl)		;4986
	ret z			;4988
	bit 2,(hl)		;4989
	ret z			;498b
	set 2,(hl)		;498c
	res 3,(hl)		;498e
	ret			;4990
L_4991:
	res 2,(hl)		;4991
para_canal_2:		; 0xD49C bit 3 fuera
	res 3,(hl)		;4993
	ret			;4995
orden:		; 0xD0-0xDF a la tabla corta (0x4C96); 0xE0-0xFE, la tabla 0x49AB por los 5 bits bajos
	cp 0e0h		;4996   ; menos de 0xE0
	jp c,L_4C96		;4998
	and 01fh		;499b   ; los 5 bits
	push hl			;499d   ; la partitura se guarda en la pila
	ld hl,049abh		;499e   ; la tabla de ordenes
	add a,a			;49a1   ; 2 bytes por orden
	ld e,a			;49a2
	ld d,000h		;49a3
	add hl,de			;49a5
	ld e,(hl)			;49a6   ; la direccion
	inc hl			;49a7
	ld d,(hl)			;49a8
	ex de,hl			;49a9   ; a la orden, con el puntero de la partitura en la pila
	jp (hl)			;49aa   ; salta alli (el destino saca HL de la pila)

; ----------------------------------------------------------------------
; DATOS tabla_ordenes: las ordenes 0xE0-0xFE (31)
;   0x49ab..0x49e9  (62 bytes)
DATA_tabla_ordenes:
	defb 0e9h,049h,0ffh,049h,0e9h,049h,0ffh,049h,01ch,04ah,046h,04ah,05ah,04ah,06ah,04ah	; 49ab  .I.I.I.I.JFJZJjJ
	defb 07ch,04ah,08dh,04ah,094h,04ah,0b3h,04ah,006h,04bh,010h,04bh,033h,04bh,03eh,04bh	; 49bb  |J.J.J.J.K.K3K>K
	defb 044h,04bh,04eh,04bh,069h,04bh,078h,04bh,07eh,04bh,084h,04bh,08ah,04bh,094h,04bh	; 49cb  DKNKiKxK~K.K.K.K
	defb 09fh,04bh,01bh,04ch,026h,04ch,02eh,04ch,048h,04ch,05dh,04ch,060h,04ch	; 49db  .K.L&L.LHL]L`L

; ======================================================================
; CODIGO 0x49e9..0x4ca6  (701 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  Las ordenes de la partitura (0xD0-0xFE): cada una saca de la pila el puntero de la partitura (HL)  -----
; ----------------------------------------------------------------------
orden_E0_E2:		; 0xE0, 0xE2: tono y ruido (IX+0D bits 0-1) y la duracion fija (IX+13)
	pop hl			;49e9
L_49EA:
	res 7,(ix+00eh)		;49ea   ; pone a cero el bit 7 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;49ee   ; la clase: bits 0-1
	and 003h		;49ef
	ld (ix+00dh),a		;49f1   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld b,a			;49f4
	inc hl			;49f5   ; la duracion fija
	ld a,(hl)			;49f6
	ld (ix+013h),a		;49f7
	ld a,b			;49fa   ; con clase 0, la duracion es de la nota
	or a			;49fb
	ret nz			;49fc
	dec hl			;49fd
	ret			;49fe
orden_E1_E3:		; 0xE1, 0xE3: lo mismo, con el ruido del canal en 0xD49C
	pop hl			;49ff   ; HL en la orden
	ld a,(0d499h)		;4a00   ; lee el bit del canal que se esta tocando
	cp 004h		;4a03
	ld a,(0d49ch)		;4a05   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr nz,L_4A13		;4a08
	set 0,a		;4a0a   ; el ruido de los efectos
	res 1,a		;4a0c
	ld (0d49ch),a		;4a0e   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_49EA		;4a11
L_4A13:
	set 2,a		;4a13   ; el ruido de la musica
	res 3,a		;4a15
	ld (0d49ch),a		;4a17   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_49EA		;4a1a
orden_E4:		; 0xE4: el periodo del ruido (0xD49A en el canal 3, 0xD49B en los demas)
	pop hl			;4a1c   ; el periodo del ruido
	inc hl			;4a1d
	ld a,(hl)			;4a1e
	and 01fh		;4a1f   ; 5 bits
	ld b,a			;4a21
	ld a,(0d499h)		;4a22   ; lee el bit del canal que se esta tocando
	cp 004h		;4a25
	ld a,b			;4a27
	jr nz,L_4A38		;4a28
	ld (0d49ah),a		;4a2a   ; ...a 0xD49A, con el bit 0 de 0xD49C y sin el 1
	ld a,(0d49ch)		;4a2d   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	set 0,a		;4a30   ; se manda
	res 1,a		;4a32
	ld (0d49ch),a		;4a34   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4a37
L_4A38:
	ld (0d49bh),a		;4a38   ; en los demas, a 0xD49B...
	ld a,(0d49ch)		;4a3b   ; ...con el bit 2 de 0xD49C y sin el 3
	set 2,a		;4a3e
	res 3,a		;4a40
	ld (0d49ch),a		;4a42   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4a45
orden_E5:		; 0xE5: la envolvente del PSG: la forma (0xD49D) y su periodo (0xD49F y 0xD49E)
	pop hl			;4a46
	inc hl			;4a47   ; el byte siguiente
	res 3,(ix+00dh)		;4a48   ; pone a cero el bit 3 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld a,(hl)			;4a4c
	ld (0d49dh),a		;4a4d   ; guarda la forma de la envolvente del PSG (registro 13)
	ld de,0d49ch		;4a50   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4a53   ; se manda la forma
	set 5,a		;4a54
	ld (de),a			;4a56
	jp L_4A5B		;4a57
orden_E6:		; 0xE6: el periodo de la envolvente del PSG, dos bytes: el alto (0xD29F, se manda con 0xD29C bit 6) y sigue como la 0xE7 con el bajo (como en el Vol. 1)
	pop hl			;4a5a
L_4A5B:
	inc hl			;4a5b   ; un byte del periodo de la envolvente (0xD29F)...
	ld a,(hl)			;4a5c   ; el byte siguiente
	ld (0d49fh),a		;4a5d   ; guarda el periodo de la envolvente del PSG, alto (registro 12)
	ld de,0d49ch		;4a60   ; ...con el bit 6 de 0xD29C
	ld a,(de)			;4a63   ; se manda el periodo alto
	set 6,a		;4a64
	ld (de),a			;4a66
	jp L_4A6B		;4a67   ; y el otro (0x4A6B)
orden_E7:		; 0xE7: el periodo bajo de la envolvente del PSG (0xD29E, se manda con 0xD29C bit 7) y el canal con envolvente (IX+0D bit 2) (como en el Vol. 1)
	pop hl			;4a6a
L_4A6B:
	inc hl			;4a6b
	ld a,(hl)			;4a6c   ; el byte siguiente
	ld (0d49eh),a		;4a6d   ; guarda el periodo de la envolvente del PSG, bajo (registro 11)
	ld de,0d49ch		;4a70   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4a73   ; se manda el periodo bajo
	set 7,a		;4a74
	ld (de),a			;4a76
	set 2,(ix+00dh)		;4a77   ; pone a uno el bit 2 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;4a7b
orden_E8:		; 0xE8: sin ruido ni envolvente del PSG
	pop hl			;4a7c
L_4A7D:
	ld de,0d49ch		;4a7d   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4a80
	and 01fh		;4a81
	ld (de),a			;4a83
	ld a,(ix+00dh)		;4a84   ; IX+0D bits 2-3 a cero
	and 0f3h		;4a87
	ld (ix+00dh),a		;4a89
	ret			;4a8c
orden_E9:		; 0xE9: la unidad de duracion (como en el Vol. 1)
	pop hl			;4a8d
	inc hl			;4a8e   ; el tempo
	ld a,(hl)			;4a8f
	ld (ix+014h),a		;4a90
	ret			;4a93
orden_EA:		; 0xEA: el volumen (cifra baja) y lo que queda por debajo (cifra alta, IX+36)
	pop hl			;4a94
	inc hl			;4a95
	ld a,(hl)			;4a96   ; el nibble alto: con el, ataque
	and 0f0h		;4a97
	jr z,L_4AA8		;4a99
	rrca			;4a9b
	rrca			;4a9c
	rrca			;4a9d
	rrca			;4a9e
	ld (ix+036h),a		;4a9f   ; lo que sube en el ataque
	set 0,(ix+030h)		;4aa2   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr L_4AAC		;4aa6
L_4AA8:
	res 0,(ix+030h)		;4aa8   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
L_4AAC:
	ld a,(hl)			;4aac   ; el nibble bajo: el volumen
	and 00fh		;4aad
	ld (ix+015h),a		;4aaf
	ret			;4ab2
orden_EB:		; 0xEB: la primera envolvente: ataque, paso, cuanto baja y la caida final
	pop hl			;4ab3
	inc hl			;4ab4   ; el byte siguiente
	ld a,(ix+00fh)		;4ab5   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4ab8
	ld (ix+00fh),a		;4aba   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4abd   ; el ataque, nibble alto
	and 0f0h		;4abe
	rrca			;4ac0
	rrca			;4ac1
	rrca			;4ac2
	rrca			;4ac3
	cp 008h		;4ac4   ; 8 o mas: subiendo
	jp nc,L_4ACD		;4ac6
	set 2,(ix+00fh)		;4ac9   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4ACD:
	res 3,a		;4acd   ; los 3 bits + 1
	inc a			;4acf
	bit 2,(ix+00fh)		;4ad0   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4ADB		;4ad4
	set 1,(ix+00fh)		;4ad7   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4ADB:
	ld (ix+021h),a		;4adb
	ld a,(hl)			;4ade   ; la caida, nibble bajo
	and 00fh		;4adf
	cp 008h		;4ae1
	jp c,L_4AEA		;4ae3
	set 4,(ix+00fh)		;4ae6   ; pone a uno el bit 4 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4AEA:
	res 3,a		;4aea   ; los 3 bits + 1
	inc a			;4aec
	ld (ix+022h),a		;4aed
	inc hl			;4af0
	ld a,(hl)			;4af1   ; el sosten y el final
	and 0f0h		;4af2
	rrca			;4af4
	rrca			;4af5
	rrca			;4af6
	rrca			;4af7
	ld (ix+023h),a		;4af8
	ld a,(hl)			;4afb
	and 00fh		;4afc
	ld (ix+024h),a		;4afe
	set 0,(ix+00fh)		;4b01   ; pone a uno el bit 0 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4b05
orden_EC:		; 0xEC: sin envolvente
	pop hl			;4b06
	ld a,(ix+00fh)		;4b07   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4b0a
	ld (ix+00fh),a		;4b0c   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4b0f
orden_ED:		; 0xED: el volumen de arranque (cifra baja) y cuanto baja (alta, IX+35)
	pop hl			;4b10
	inc hl			;4b11
	ld a,(hl)			;4b12
	and 0f0h		;4b13
	rrca			;4b15
	rrca			;4b16
	rrca			;4b17
	rrca			;4b18
	jp z,L_4B2A		;4b19
	ld (ix+035h),a		;4b1c   ; con el, el bit 0 de ix+0x30
	ld a,(hl)			;4b1f   ; el bajo: ix+0x25
	and 00fh		;4b20
	ld (ix+025h),a		;4b22
	set 0,(ix+030h)		;4b25   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ret			;4b29
L_4B2A:
	res 0,(ix+030h)		;4b2a   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld a,(hl)			;4b2e
	ld (ix+025h),a		;4b2f
	ret			;4b32
orden_EE:		; 0xEE: lo que se suma al periodo (IX+26), con IX+0E bit 1
	pop hl			;4b33
	inc hl			;4b34   ; el byte siguiente
	ld a,(hl)			;4b35   ; lo que se suma
	ld (ix+026h),a		;4b36   ; a IX+26
	set 1,(ix+00eh)		;4b39   ; pone a uno el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4b3d
orden_EF:		; 0xEF: sin sumar
	pop hl			;4b3e
	res 1,(ix+00eh)		;4b3f   ; pone a cero el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4b43
orden_F0:		; 0xF0: sin vibrato (como en el Vol. 1)
	pop hl			;4b44
	ld a,(ix+00eh)		;4b45   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	and 0e2h		;4b48
	ld (ix+00eh),a		;4b4a   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4b4d
orden_F1:		; 0xF1: el vibrato: el paso (cifra alta) y cuanto mueve (baja); IX+0E bits 2 y 4
	pop hl			;4b4e
	inc hl			;4b4f
	ld a,(ix+00eh)		;4b50   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 014h		;4b53
	ld (ix+00eh),a		;4b55   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4b58   ; la amplitud, nibble bajo
	and 00fh		;4b59
	ld (ix+01ch),a		;4b5b
	ld a,(hl)			;4b5e   ; la velocidad, nibble alto
	and 0f0h		;4b5f
	rrca			;4b61
	rrca			;4b62
	rrca			;4b63
	rrca			;4b64
	ld (ix+01bh),a		;4b65
	ret			;4b68
orden_F2:		; 0xF2: la espera del vibrato
	pop hl			;4b69
	inc hl			;4b6a
	ld a,(hl)			;4b6b   ; el retardo
	ld (ix+01ah),a		;4b6c
	ld a,(ix+00eh)		;4b6f   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 00ch		;4b72
	ld (ix+00eh),a		;4b74   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4b77
orden_F3:		; 0xF3: IX+0E bit 3 a cero
	pop hl			;4b78
	res 3,(ix+00eh)		;4b79   ; pone a cero el bit 3 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4b7d
orden_F4:		; 0xF4: marca IX+0E bit 6 (como en Nemesis 3: el volumen restado)
	pop hl			;4b7e
	set 6,(ix+00eh)		;4b7f
	ret			;4b83
orden_F5:		; 0xF5: marca IX+0E bit 5
	pop hl			;4b84
	set 5,(ix+00eh)		;4b85
	ret			;4b89
orden_F6:		; 0xF6: quita lo de la 0xF4 y la 0xF5 (IX+0E bits 5 y 6), como en Nemesis 3
	pop hl			;4b8a
	ld a,(ix+00eh)		;4b8b
	and 09fh		;4b8e
	ld (ix+00eh),a		;4b90
	ret			;4b93
orden_F7:		; 0xF7: IX+0E bit 7 y el byte siguiente a IX+2F: lo que se resta al volumen, como en Nemesis 3
	pop hl			;4b94
	set 7,(ix+00eh)		;4b95   ; IX+0E bit 7: restar al volumen
	inc hl			;4b99
	ld a,(hl)			;4b9a   ; el byte siguiente de la partitura...
	ld (ix+02fh),a		;4b9b   ; ...a IX+2F: cuanto se resta
	ret			;4b9e
orden_F8:		; 0xF8: la forma de onda del SCC (tabla 0x558F); en el canal 8 (0xD499 = 8) y sin pausa (bit 1 de 0xD480) la guarda tambien en 0xD440; con el bit 7, la onda que cambia
	pop hl			;4b9f
	inc hl			;4ba0
	ld a,(0d499h)		;4ba1   ; el canal de turno
	cp 008h		;4ba4   ; el 8...
	jr nz,L_4BB3		;4ba6
	ld a,(0d480h)		;4ba8   ; ...y sin pausa
	bit 1,a		;4bab
	jr nz,L_4BB3		;4bad
	ld a,(hl)			;4baf   ; la onda...
	ld (0d440h),a		;4bb0   ; ...tambien en 0xD440
L_4BB3:
	ld a,(hl)			;4bb3
	bit 7,a		;4bb4
	jr nz,L_4BE1		;4bb6
	jr L_4BBE		;4bb8
L_4BBA:
	ld ix,0d2c0h		;4bba
L_4BBE:
	set 7,(ix+00fh)		;4bbe   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 7,(ix+00dh)		;4bc2   ; pone a cero el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 6,(ix+00dh)		;4bc6   ; pone a cero el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4bca   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
L_4BCE:
	ld de,0558fh		;4bce   ; la entrada A de la tabla de 0x558F (2 bytes)
	add a,a			;4bd1   ; 2 bytes por forma
	add a,e			;4bd2
	ld e,a			;4bd3
	jr nc,L_4BD7		;4bd4
	inc d			;4bd6
L_4BD7:
	ld a,(de)			;4bd7   ; la direccion de la forma de onda
	ld (ix+027h),a		;4bd8
	inc de			;4bdb
	ld a,(de)			;4bdc
	ld (ix+028h),a		;4bdd   ; guarda la forma de onda del SCC (alta)
	ret			;4be0
L_4BE1:
	set 7,(ix+00fh)		;4be1   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	set 6,(ix+00dh)		;4be5   ; pone a uno el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 7,(ix+00dh)		;4be9   ; pone a uno el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4bed   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ld a,(hl)			;4bf1
	and 07fh		;4bf2
	call L_4BCE		;4bf4   ; la entrada A de la tabla de 0x558F (2 bytes)
	inc hl			;4bf7
	ld a,(hl)			;4bf8
	bit 7,a		;4bf9
	jr nz,L_4C03		;4bfb
	res 4,(ix+00dh)		;4bfd   ; pone a cero el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4C07		;4c01
L_4C03:
	set 4,(ix+00dh)		;4c03   ; pone a uno el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4C07:
	bit 6,a		;4c07   ; el bit 6: el bit 5 de ix+0x0D
	jr nz,L_4C11		;4c09
	res 5,(ix+00dh)		;4c0b   ; pone a cero el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4C15		;4c0f
L_4C11:
	set 5,(ix+00dh)		;4c11   ; pone a uno el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4C15:
	and 03fh		;4c15
	ld (ix+032h),a		;4c17
	ret			;4c1a
orden_F9:		; 0xF9: salta y guarda la vuelta (IX+7/8) (como en el Vol. 1)
	pop hl			;4c1b
	call L_4C3A		;4c1c   ; salta_partitura: HL = la direccion de detras - 1
	ld (ix+007h),e		;4c1f
	ld (ix+008h),d		;4c22
	ret			;4c25
orden_FA:		; 0xFA: vuelve alli
	pop hl			;4c26
	ld l,(ix+007h)		;4c27
	ld h,(ix+008h)		;4c2a
	ret			;4c2d
orden_FB:		; 0xFB: repite: las veces y la direccion (cuenta en IX+5)
	pop hl			;4c2e
	inc hl			;4c2f   ; el byte siguiente: cuantas vueltas
	ld a,(ix+005h)		;4c30
	inc a			;4c33   ; una vuelta mas
	cp (hl)			;4c34
	jr z,L_4C41		;4c35   ; ya estan todas: sigue
	ld (ix+005h),a		;4c37
L_4C3A:
	inc hl			;4c3a   ; la direccion de la vuelta (2 bytes)...
	ld e,(hl)			;4c3b
	inc hl			;4c3c
	ld d,(hl)			;4c3d
	ex de,hl			;4c3e   ; ...a HL, uno antes (se suma al leer)
	dec hl			;4c3f
	ret			;4c40
L_4C41:
	inc hl			;4c41
	inc hl			;4c42
	ld (ix+005h),000h		;4c43
	ret			;4c47
orden_FC:		; 0xFC: otro bucle (cuenta en IX+6) (como en el Vol. 1)
	pop hl			;4c48
	inc hl			;4c49
	ld a,(ix+006h)		;4c4a
	inc a			;4c4d   ; una vuelta mas
	cp (hl)			;4c4e
	jr z,L_4C56		;4c4f   ; ya estan todas: sigue detras
	ld (ix+006h),a		;4c51
	jr L_4C3A		;4c54
L_4C56:
	inc hl			;4c56
	inc hl			;4c57
	ld (ix+006h),000h		;4c58
	ret			;4c5c
orden_FD:		; 0xFD: salta
	pop hl			;4c5d
	jr L_4C3A		;4c5e
orden_FE:		; 0xFE: el modo del canal; al pasar al 1 guarda IX+0E/0F y al salir los devuelve
	pop hl			;4c60
	inc hl			;4c61   ; el byte siguiente: la clase
	ld b,(ix+009h)		;4c62
	ld a,(hl)			;4c65
	ld (ix+009h),a		;4c66
	cp 001h		;4c69   ; a la clase 1: se guardan las banderas
	ld a,b			;4c6b
	jp z,L_4C86		;4c6c
	cp 001h		;4c6f   ; de la clase 1: se devuelven
	ret nz			;4c71
	ld a,(ix+00eh)		;4c72   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+02ah),a		;4c75
	ld a,(ix+00fh)		;4c78   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld (ix+02bh),a		;4c7b
	xor a			;4c7e   ; los efectos a 0
	ld (ix+00eh),a		;4c7f   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+00fh),a		;4c82   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4c85
L_4C86:
	cp 001h		;4c86
	ret z			;4c88
	ld a,(ix+02ah)		;4c89
	ld (ix+00eh),a		;4c8c   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(ix+02bh)		;4c8f
	ld (ix+00fh),a		;4c92   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4c95
L_4C96:
	and 00fh		;4c96   ; el numero de la orden
	push hl			;4c98
	ld hl,04ca6h		;4c99   ; su manejador
	add a,a			;4c9c   ; x 2: su palabra
	ld e,a			;4c9d
	ld d,000h		;4c9e
	add hl,de			;4ca0
	ld e,(hl)			;4ca1
	inc hl			;4ca2
	ld d,(hl)			;4ca3
	ex de,hl			;4ca4   ; HL = el destino
	jp (hl)			;4ca5   ; la orden

; ----------------------------------------------------------------------
; DATOS tabla_ordenes_D0: las ordenes 0xD0-0xDF (16): la rutina de cada una,
;   que 0x4C96 toma con (orden and 0x0F) x 2
;   0x4ca6..0x4cc6  (32 bytes)
DATA_tabla_ordenes_D0:
	defw 04cc6h,04cc6h,04cc6h,04cc6h,04cc6h,04cc6h,04cd1h,04cech	; 4ca6
	defw 04d03h,04d0dh,04d0fh,04d11h,04d18h,04d1eh,04e01h,04e01h	; 4cb6

; ======================================================================
; CODIGO 0x4cc6..0x4e03  (317 bytes)
; ======================================================================


orden_D0_D5:		; 0xD0-0xD5: la octava (y su copia en IX+29)
	pop hl			;4cc6
	ld a,(hl)			;4cc7   ; el nibble bajo de la orden: la octava
	and 00fh		;4cc8
	ld (ix+016h),a		;4cca
	ld (ix+029h),a		;4ccd   ; guarda la octava, para elegir el guion de bateria
	ret			;4cd0
orden_D6:		; 0xD6: el deslizamiento: IX+39 el paso, IX+3A los cuadros
	pop hl			;4cd1
	ld a,(ix+03ch)		;4cd2   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 050h		;4cd5
	ld (ix+03ch),a		;4cd7   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	res 7,(ix+03ch)		;4cda   ; pone a cero el bit 7 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;4cde
	ld a,(hl)			;4cdf
	ld (ix+039h),a		;4ce0
	inc hl			;4ce3
	ld a,(hl)			;4ce4
	ld (ix+03ah),a		;4ce5   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;4ce8   ; guarda los cuadros del deslizamiento
	ret			;4ceb
orden_D7:		; 0xD7: lo mismo hacia el otro lado (IX+3C bit 7) (como en el Vol. 1)
	pop hl			;4cec   ; HL en la orden
	ld a,(ix+03ch)		;4ced   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 0d0h		;4cf0
	ld (ix+03ch),a		;4cf2   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;4cf5   ; el paso del deslizamiento
	ld a,(hl)			;4cf6
	ld (ix+039h),a		;4cf7
	inc hl			;4cfa
	ld a,(hl)			;4cfb
	ld (ix+03ah),a		;4cfc
	ld (ix+03bh),a		;4cff
	ret			;4d02
orden_D8:		; 0xD8: sin deslizamiento (como en el Vol. 1)
	pop hl			;4d03
	ld a,(ix+03ch)		;4d04   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	and 00fh		;4d07   ; sin las banderas de deslizamiento
	ld (ix+03ch),a		;4d09   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ret			;4d0c
orden_D9:		; 0xD9: nada (pop hl / ret), igual que en Nemesis 3 (como en el Vol. 1)
	pop hl			;4d0d
	ret			;4d0e
orden_DA:		; 0xDA: nada (pop hl / ret), igual que en Nemesis 3 (como en el Vol. 1)
	pop hl			;4d0f
	ret			;4d10
orden_DB:		; 0xDB: el volumen minimo
	pop hl			;4d11
	inc hl			;4d12
	ld a,(hl)			;4d13   ; el volumen minimo
	ld (ix+034h),a		;4d14
	ret			;4d17
orden_DC:		; 0xDC: sin volumen minimo
	pop hl			;4d18
	xor a			;4d19
	ld (ix+034h),a		;4d1a
	ret			;4d1d
orden_DD:		; 0xDD: la segunda envolvente: ataque y paso de la cifra alta y baja; las bajadas del byte siguiente, en dieciseisavos (divididas por IX+22)
	pop hl			;4d1e
	inc hl			;4d1f   ; el byte siguiente
	ld a,(ix+00fh)		;4d20   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4d23
	ld (ix+00fh),a		;4d25   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4d28   ; el ataque
	and 0f0h		;4d29
	rrca			;4d2b
	rrca			;4d2c
	rrca			;4d2d
	rrca			;4d2e
	cp 008h		;4d2f   ; 8 o mas: subiendo
	jp nc,L_4D38		;4d31
	set 2,(ix+00fh)		;4d34   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4D38:
	res 3,a		;4d38   ; los 3 bits + 1
	inc a			;4d3a
	bit 2,(ix+00fh)		;4d3b   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4D46		;4d3f
	set 1,(ix+00fh)		;4d42   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4D46:
	ld (ix+021h),a		;4d46
	ld a,(hl)			;4d49   ; la caida
	and 00fh		;4d4a
	ld (ix+022h),a		;4d4c
	inc hl			;4d4f
	ld a,(hl)			;4d50   ; el sosten y el final
	and 0f0h		;4d51
	rrca			;4d53
	rrca			;4d54
	rrca			;4d55
	rrca			;4d56
	ld (ix+023h),a		;4d57
	ld a,(hl)			;4d5a
	and 00fh		;4d5b
	ld (ix+024h),a		;4d5d
	ld b,a			;4d60
	ld a,(ix+023h)		;4d61
	sub b			;4d64   ; lo que baja entre el sosten y el final
	ld (ix+038h),a		;4d65
	ld e,000h		;4d68   ; D:E = el sosten / la caida, con fraccion
	ld d,000h		;4d6a
	ld b,(ix+022h)		;4d6c
	ld a,(ix+023h)		;4d6f
L_4D72:
	sub b			;4d72   ; la parte entera
	jr c,L_4D7E		;4d73
	inc d			;4d75
	ld (ix+023h),a		;4d76
	or a			;4d79
	jr z,L_4D9B		;4d7a
	jr L_4D72		;4d7c
L_4D7E:
	ld a,b			;4d7e   ; la fraccion, de 16 en 16
	ld b,(ix+023h)		;4d7f
	sub b			;4d82
	rlca			;4d83
	rlca			;4d84
	rlca			;4d85
	rlca			;4d86
	and 0f0h		;4d87
	ld (ix+023h),a		;4d89
	ld b,(ix+022h)		;4d8c
divide_bajada_1:		; orden 0xDD: E = cuantas veces cabe B (IX+22) en A, restando; lo que queda, en IX+23
	sub b			;4d8f   ; resta una vez
	jr c,L_4D9B		;4d90   ; no cabe: acabado
	inc e			;4d92   ; una mas
	ld (ix+023h),a		;4d93   ; lo que queda, en IX+23
	or a			;4d96   ; exacto?
	jr z,L_4D9B		;4d97   ; si: acabado
	jr divide_bajada_1		;4d99   ; otra vuelta
L_4D9B:
	ld a,e			;4d9b   ; la fraccion (complemento)
	or a			;4d9c
	jr z,L_4DA2		;4d9d
	cpl			;4d9f
	and 00fh		;4da0
L_4DA2:
	ld (ix+023h),a		;4da2
	ld a,d			;4da5   ; la parte entera en el nibble alto
	rlca			;4da6
	rlca			;4da7
	rlca			;4da8
	rlca			;4da9
	and 0f0h		;4daa
	or (ix+023h)		;4dac
	ld (ix+023h),a		;4daf
	ld e,000h		;4db2   ; lo mismo con el final
	ld d,000h		;4db4
	ld b,(ix+022h)		;4db6
	ld a,(ix+024h)		;4db9
L_4DBC:
	sub b			;4dbc   ; la parte entera
	jr c,L_4DC8		;4dbd
	inc d			;4dbf
	ld (ix+024h),a		;4dc0
	or a			;4dc3
	jr z,L_4DE5		;4dc4
	jr L_4DBC		;4dc6
L_4DC8:
	ld a,b			;4dc8   ; la fraccion
	ld b,(ix+024h)		;4dc9
	sub b			;4dcc
	rlca			;4dcd
	rlca			;4dce
	rlca			;4dcf
	rlca			;4dd0
	and 0f0h		;4dd1
	ld (ix+024h),a		;4dd3
	ld b,(ix+022h)		;4dd6
divide_bajada_2:		; lo mismo con la segunda bajada: E veces, lo que queda en IX+24
	sub b			;4dd9   ; resta una vez
	jr c,L_4DE5		;4dda   ; no cabe: acabado
	inc e			;4ddc   ; una mas
	ld (ix+024h),a		;4ddd   ; lo que queda, en IX+24
	or a			;4de0   ; exacto?
	jr z,L_4DE5		;4de1   ; si: acabado
	jr divide_bajada_2		;4de3   ; otra vuelta
L_4DE5:
	ld a,e			;4de5   ; la fraccion (complemento)
	or a			;4de6
	jr z,L_4DEC		;4de7
	cpl			;4de9
	and 00fh		;4dea
L_4DEC:
	ld (ix+024h),a		;4dec
	ld a,d			;4def   ; la parte entera en el nibble alto
	rlca			;4df0
	rlca			;4df1
	rlca			;4df2
	rlca			;4df3
	and 0f0h		;4df4
	or (ix+024h)		;4df6
	ld (ix+024h),a		;4df9
	set 6,(ix+00fh)		;4dfc   ; pone a uno el bit 6 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4e00
orden_DE_DF:		; 0xDE, 0xDF: nada (pop hl / ret); en Nemesis 3 la 0xDE tampoco, pero la 0xDF si hace algo (como en el Vol. 1)
	pop hl			;4e01
	ret			;4e02

; ----------------------------------------------------------------------
; DATOS tabla_musicas: 78 punteros, uno por musica (A and 0x7F) desde la 1, a
;   su cabecera: la peticion (0x4006) lee en 0x4E01 + 2A y la entrada 0 no se
;   pide; leidos 126 de 156 bytes con todas las musicas
;   (tools/lee_datos_scc.py)
;   0x4e03..0x4e9f  (156 bytes)
DATA_tabla_musicas:
	defw 04e9fh,04ea5h,04eabh,04eb1h,04eb7h,04ebdh,04ec3h,04ec9h	; 4e03
	defw 04ecfh,04ed5h,04edbh,04ee1h,04ee7h,04eedh,04ef3h,04ef9h	; 4e13
	defw 04effh,04f05h,04f0bh,04f11h,04f17h,04f1dh,0506bh,04f2bh	; 4e23
	defw 0506bh,04f39h,0506bh,04f47h,0506bh,04f55h,0506bh,04f63h	; 4e33
	defw 0506bh,04f71h,0506bh,04f7fh,0506bh,04f8dh,0506bh,0506bh	; 4e43
	defw 04f9fh,0506bh,0506bh,04fb1h,0506bh,0506bh,04fbfh,0506bh	; 4e53
	defw 0506bh,04fcdh,0506bh,0506bh,04fdfh,0506bh,0506bh,04fedh	; 4e63
	defw 0506bh,0506bh,04fffh,0506bh,0506bh,05011h,0506bh,0506bh	; 4e73
	defw 05023h,0506bh,0506bh,05035h,0506bh,0506bh,05047h,0506bh	; 4e83
	defw 0506bh,05059h,0506bh,0506bh,0506bh,0507dh	; 4e93

; ----------------------------------------------------------------------
; DATOS cabeceras_musicas: las cabeceras: la peticion copia 18 bytes de cada
;   una (canales, prioridad y una direccion por canal); se solapan; leidos 406
;   de 482 bytes con todas las musicas (tools/lee_datos_scc.py)
;   0x4e9f..0x5081  (482 bytes)
DATA_cabeceras_musicas:
	defb 030h,001h,010h,065h,061h,065h,030h,001h,010h,065h,061h,065h,030h,002h,0b8h,065h	; 4e9f  0..eae0..eae0..e
	defb 0ddh,065h,030h,003h,01ch,066h,03dh,066h,030h,004h,06ah,066h,095h,066h,030h,005h	; 4eaf  .e0..f=f0.jf.f0.
	defb 0c2h,066h,0e7h,066h,030h,006h,044h,069h,089h,069h,030h,007h,00ah,067h,047h,067h	; 4ebf  .f.f0.Di.i0..gGg
	defb 030h,008h,084h,067h,0cfh,067h,030h,009h,01ch,068h,067h,068h,030h,00ah,0f4h,06eh	; 4ecf  0..g.g0..hgh0..n
	defb 039h,06fh,030h,00bh,076h,06fh,0f3h,06fh,030h,00ch,0cch,06dh,005h,06eh,030h,00dh	; 4edf  9o0.vo.o0..m.n0.
	defb 040h,06eh,089h,06eh,030h,00eh,092h,06bh,029h,06ch,030h,00fh,0b4h,068h,0fbh,068h	; 4eef  @n.n0..k)l0..h.h
	defb 030h,010h,044h,069h,089h,069h,030h,011h,064h,06ah,0fbh,06ah,030h,012h,00eh,06dh	; 4eff  0.Di.i0.dj.j0..m
	defb 057h,06dh,030h,013h,0cch,069h,017h,06ah,030h,014h,0c2h,06ch,0e7h,06ch,0cfh,015h	; 4f0f  Wm0..i.j0..l.l..
	defb 0cah,090h,042h,091h,0a2h,091h,092h,092h,015h,093h,0d5h,093h,0cfh,016h,08bh,094h	; 4f1f  ..B.............
	defb 0dah,094h,06fh,095h,009h,096h,09ch,096h,022h,097h,0cfh,017h,0a6h,097h,009h,098h	; 4f2f  ..o.....".......
	defb 09bh,098h,031h,099h,00dh,09ah,0cdh,09ah,0cfh,018h,0d9h,09bh,01ah,09ch,095h,09ch	; 4f3f  ..1.............
	defb 004h,09dh,09bh,09dh,0a1h,09eh,0cfh,019h,07bh,09fh,0beh,09fh,062h,0a0h,08fh,0a1h	; 4f4f  ........{...b...
	defb 06dh,0a2h,05fh,0a3h,0cfh,01ah,0bdh,0a4h,012h,0a5h,099h,0a5h,065h,0a6h,034h,0a7h	; 4f5f  m._.........e.4.
	defb 015h,0a8h,0cfh,01bh,0f5h,0a8h,070h,0a9h,060h,0aah,0c6h,0abh,0b4h,0ach,0cah,0adh	; 4f6f  ......p.`.......
	defb 0cfh,01ch,0a2h,0b1h,04dh,0b2h,07bh,0b4h,029h,0b6h,094h,0b7h,012h,0b8h,0ffh,01dh	; 4f7f  ....M.{.).......
	defb 00eh,084h,091h,084h,00ch,085h,080h,085h,04ch,086h,0f4h,086h,079h,087h,0fah,087h	; 4f8f  ........L...y...
	defb 0ffh,01eh,0c3h,0bch,0dah,0bch,0eeh,0bch,036h,0bdh,088h,0bdh,09fh,0bdh,0ddh,0bdh	; 4f9f  ........6.......
	defb 02fh,0beh,0cfh,01fh,077h,088h,0c6h,088h,086h,089h,029h,08ah,0f0h,08ah,0a7h,08bh	; 4faf  /...w.....).....
	defb 0cfh,020h,0d8h,08ch,026h,08dh,0a9h,08dh,064h,08eh,01fh,08fh,004h,090h,0ffh,021h	; 4fbf  . ..&...d......!
	defb 044h,07fh,093h,07fh,0bah,07fh,0f5h,07fh,074h,080h,027h,081h,078h,081h,027h,082h	; 4fcf  D.......t.'.x.'.
	defb 0cfh,022h,02ch,0afh,056h,0afh,085h,0afh,0beh,0afh,001h,0b0h,08dh,0b0h,0ffh,023h	; 4fdf  .",.V..........#
	defb 05ah,082h,07fh,082h,0bch,082h,0e7h,082h,012h,083h,03dh,083h,062h,083h,09fh,083h	; 4fef  Z.........=.b...
	defb 0ffh,024h,0d8h,074h,0e2h,074h,0eah,074h,05fh,075h,0e2h,075h,063h,076h,0f2h,076h	; 4fff  .$.t.t.t_u.ucv.v
	defb 081h,077h,0ffh,025h,049h,07ah,08eh,07ah,0d5h,07ah,02eh,07bh,091h,07bh,006h,07ch	; 500f  .w.%Iz.z.z.{.{.|
	defb 05fh,07ch,0c6h,07ch,0ffh,026h,03dh,07dh,09ah,07dh,094h,07dh,0dfh,07dh,0e7h,07dh	; 501f  _|.|.&=}.}.}.}.}
	defb 0f1h,07dh,0f7h,07dh,072h,07eh,0ffh,027h,06dh,078h,0c0h,078h,0e5h,078h,0fch,078h	; 502f  .}.}r~.'mx.x.x.x
	defb 002h,079h,00ah,079h,077h,079h,0a8h,079h,0ffh,028h,06dh,070h,077h,070h,006h,071h	; 503f  .y.ywy.y.(mpwp.q
	defb 010h,071h,033h,072h,0cah,072h,067h,073h,0f6h,073h,0ffh,029h,0f6h,0bah,030h,0bbh	; 504f  .q3r.rgs.s.)..0.
	defb 06dh,0bbh,0a7h,0bbh,0e2h,0bbh,020h,0bch,04dh,0bch,088h,0bch,0ffh,02bh,06ch,070h	; 505f  m..... .M....+lp
	defb 06ch,070h,06ch,070h,06ch,070h,06ch,070h,06ch,070h,06ch,070h,06ch,070h,010h,02ah	; 506f  lplplplplplplp.*
	defb 0f8h,083h	; 507f

; ----------------------------------------------------------------------
; DATOS envolventes: las tablas de envolventes de volumen (tabla_b2_0 a
;   tabla_b4, segun +9 bits 2-4) y sus pasos; leidos 242 de 1294 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x5081..0x558f  (1294 bytes)
DATA_envolventes:
	defb 095h,050h,09ch,050h,0a9h,050h,0beh,050h,0d7h,050h,0efh,050h,008h,051h,021h,051h	; 5081  .P.P.P.P.P.P.Q!Q
	defb 03ch,051h,059h,051h,0e1h,001h,0e4h,000h,007h,005h,0ffh,0e3h,001h,0e4h,000h,08ah	; 5091  <QYQ............
	defb 000h,0e1h,004h,006h,005h,004h,003h,0ffh,0e1h,001h,0e4h,014h,007h,0e2h,001h,072h	; 50a1  ...............r
	defb 000h,0e1h,002h,0e4h,010h,003h,002h,0e1h,001h,0e4h,006h,002h,0ffh,0e2h,001h,0e5h	; 50b1  ................
	defb 00ah,000h,042h,0c1h,0b0h,0e8h,0e1h,001h,0e4h,008h,008h,007h,006h,005h,004h,003h	; 50c1  ..B.............
	defb 002h,002h,001h,001h,000h,0ffh,0e2h,002h,0e5h,009h,000h,0d0h,0a2h,080h,0e1h,002h	; 50d1  ................
	defb 0e4h,007h,006h,0e1h,001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h	; 50e1  ................
	defb 0a1h,02ah,091h,04ah,081h,055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah	; 50f1  .*.J.Uq`ajQuA.1.
	defb 021h,095h,011h,0a0h,001h,0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h,081h,08ah,071h	; 5101  !.........Z....q
	defb 095h,061h,0a0h,051h,0aah,041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h,001h,0e0h,0ffh	; 5111  .a.Q.A.1.!......
	defb 0e2h,001h,0b1h,095h,0a1h,0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h,0eah,051h,0f5h	; 5121  ..........q.a.Q.
	defb 042h,000h,032h,00ah,022h,015h,012h,020h,002h,030h,0ffh,0e2h,001h,0c1h,0e0h,0b2h	; 5131  B.2.".. .0......
	defb 010h,0a2h,01ah,092h,025h,082h,030h,072h,03ah,062h,045h,052h,050h,042h,05ah,032h	; 5141  ....%.0r:bERPBZ2
	defb 065h,022h,070h,012h,07ah,002h,085h,0ffh,0e2h,001h,0e5h,009h,001h,0a0h,094h,050h	; 5151  e"p.z..........P
	defb 096h,000h,097h,000h,098h,000h,0ffh,07ch,051h,083h,051h,094h,051h,0a3h,051h,0bbh	; 5161  .......|Q.Q.Q.Q.
	defb 051h,0d2h,051h,0eah,051h,003h,052h,01ch,052h,037h,052h,0e1h,001h,0e4h,000h,007h	; 5171  Q.Q.Q.R.R7R.....
	defb 005h,0ffh,0e3h,001h,0e4h,000h,098h,000h,0e1h,003h,007h,006h,005h,004h,003h,002h	; 5181  ................
	defb 001h,000h,0ffh,0e2h,001h,0e5h,009h,003h,000h,093h,0d0h,096h,000h,097h,000h,098h	; 5191  ................
	defb 000h,0ffh,0e2h,002h,0e5h,009h,001h,020h,0a3h,000h,0e1h,002h,0e4h,007h,006h,0e1h	; 51a1  ....... ........
	defb 001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e3h,001h,0e4h,008h,0a2h,000h	; 51b1  ................
	defb 0e4h,000h,0e2h,001h,082h,0a0h,0e0h,005h,0e1h,001h,006h,005h,004h,003h,002h,001h	; 51c1  ................
	defb 0ffh,0e2h,002h,0e5h,009h,000h,090h,0a2h,080h,0e1h,002h,0e4h,007h,006h,0e1h,001h	; 51d1  ................
	defb 0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h,0a1h,02ah,091h,04ah,081h	; 51e1  ............*.J.
	defb 055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah,021h,095h,011h,0a0h,001h	; 51f1  Uq`ajQuA.1.!....
	defb 0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h,081h,08ah,071h,095h,061h,0a0h,051h,0aah	; 5201  .....Z....q.a.Q.
	defb 041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h,001h,0e0h,0ffh,0e2h,001h,0b1h,095h,0a1h	; 5211  A.1.!...........
	defb 0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h,0eah,051h,0f5h,042h,000h,032h,00ah,022h	; 5221  .....q.a.Q.B.2."
	defb 015h,012h,020h,002h,030h,0ffh,0e2h,001h,0c1h,0e0h,0b2h,010h,0a2h,01ah,092h,025h	; 5231  .. .0..........%
	defb 082h,030h,072h,03ah,062h,045h,052h,050h,042h,05ah,032h,065h,022h,070h,012h,07ah	; 5241  .0r:bERPBZ2e"p.z
	defb 002h,085h,0ffh,06ch,052h,081h,052h,096h,052h,0abh,052h,0c0h,052h,0d5h,052h,0eah	; 5251  ...lR.R.R.R.R.R.
	defb 052h,0ffh,052h,014h,053h,029h,053h,03eh,053h,053h,053h,0e2h,004h,070h,035h,060h	; 5261  R.R.S)S>SSS..p5`
	defb 035h,050h,035h,0e2h,005h,040h,035h,030h,035h,020h,035h,010h,035h,000h,035h,0ffh	; 5271  5P5..@505 5.5.5.
	defb 0e2h,004h,070h,032h,060h,032h,050h,032h,0e2h,005h,040h,032h,030h,032h,020h,032h	; 5281  ..p2`2P2..@202 2
	defb 010h,032h,000h,032h,0ffh,0e2h,004h,070h,02fh,060h,02fh,050h,02fh,0e2h,005h,040h	; 5291  .2.2...p/`/P/..@
	defb 02fh,030h,02fh,020h,02fh,010h,02fh,000h,02fh,0ffh,0e2h,004h,070h,02ch,060h,02ch	; 52a1  /0/ /././...p,`,
	defb 050h,02ch,0e2h,005h,040h,02ch,030h,02ch,020h,02ch,010h,02ch,000h,02ch,0ffh,0e2h	; 52b1  P,..@,0, ,.,.,..
	defb 004h,070h,02ah,060h,02ah,050h,02ah,0e2h,005h,040h,02ah,030h,02ah,020h,02ah,010h	; 52c1  .p*`*P*..@*0* *.
	defb 02ah,000h,02ah,0ffh,0e2h,004h,070h,028h,060h,028h,050h,028h,0e2h,005h,040h,028h	; 52d1  *.*...p(`(P(..@(
	defb 030h,028h,020h,028h,010h,028h,000h,028h,0ffh,0e2h,004h,070h,025h,060h,025h,050h	; 52e1  0( (.(.(...p%`%P
	defb 025h,0e2h,005h,040h,025h,030h,025h,020h,025h,010h,025h,000h,025h,0ffh,0e2h,004h	; 52f1  %..@%0% %.%.%...
	defb 070h,023h,060h,023h,050h,023h,0e2h,005h,040h,023h,030h,023h,020h,023h,010h,023h	; 5301  p#`#P#..@#0# #.#
	defb 000h,023h,0ffh,0e2h,004h,070h,021h,060h,021h,050h,021h,0e2h,005h,040h,021h,030h	; 5311  .#...p!`!P!..@!0
	defb 021h,020h,021h,010h,021h,000h,021h,0ffh,0e2h,004h,070h,01fh,060h,01fh,050h,01fh	; 5321  ! !.!.!...p.`.P.
	defb 0e2h,005h,040h,01fh,030h,01fh,020h,01fh,010h,01fh,000h,01fh,0ffh,0e2h,004h,070h	; 5331  ..@.0. ........p
	defb 01eh,060h,01eh,050h,01eh,0e2h,005h,040h,01eh,030h,01eh,020h,01eh,010h,01eh,000h	; 5341  .`.P...@.0. ....
	defb 01eh,0ffh,0e2h,004h,070h,01ch,060h,01ch,050h,01ch,0e2h,005h,040h,01ch,030h,01ch	; 5351  ....p.`.P...@.0.
	defb 020h,01ch,010h,01ch,000h,01ch,0ffh,080h,053h,095h,053h,0aah,053h,0bfh,053h,0d4h	; 5361   .......S.S.S.S.
	defb 053h,0e9h,053h,0feh,053h,013h,054h,028h,054h,03dh,054h,052h,054h,067h,054h,0e2h	; 5371  S.S.S.T(T=TRTgT.
	defb 004h,070h,06ah,060h,06ah,050h,06ah,0e2h,005h,040h,06ah,030h,06ah,020h,06ah,010h	; 5381  .pj`jPj..@j0j j.
	defb 06ah,000h,06ah,0ffh,0e2h,004h,070h,064h,060h,064h,050h,064h,0e2h,005h,040h,064h	; 5391  j.j...pd`dPd..@d
	defb 030h,064h,020h,064h,010h,064h,000h,064h,0ffh,0e2h,004h,070h,05eh,060h,05eh,050h	; 53a1  0d d.d.d...p^`^P
	defb 05eh,0e2h,005h,040h,05eh,030h,05eh,020h,05eh,010h,05eh,000h,05eh,0ffh,0e2h,004h	; 53b1  ^..@^0^ ^.^.^...
	defb 070h,059h,060h,059h,050h,059h,0e2h,005h,040h,059h,030h,059h,020h,059h,010h,059h	; 53c1  pY`YPY..@Y0Y Y.Y
	defb 000h,059h,0ffh,0e2h,004h,070h,054h,060h,054h,050h,054h,0e2h,005h,040h,054h,030h	; 53d1  .Y...pT`TPT..@T0
	defb 054h,020h,054h,010h,054h,000h,054h,0ffh,0e2h,004h,070h,04fh,060h,04fh,050h,04fh	; 53e1  T T.T.T...pO`OPO
	defb 0e2h,005h,040h,04fh,030h,04fh,020h,04fh,010h,04fh,000h,04fh,0ffh,0e2h,004h,070h	; 53f1  ..@O0O O.O.O...p
	defb 04ah,060h,04ah,050h,04ah,0e2h,005h,040h,04ah,030h,04ah,020h,04ah,010h,04ah,000h	; 5401  J`JPJ..@J0J J.J.
	defb 04ah,0ffh,0e2h,004h,070h,046h,060h,046h,050h,046h,0e2h,005h,040h,046h,030h,046h	; 5411  J...pF`FPF..@F0F
	defb 020h,046h,010h,046h,000h,046h,0ffh,0e2h,004h,070h,042h,060h,042h,050h,042h,0e2h	; 5421   F.F.F...pB`BPB.
	defb 005h,040h,042h,030h,042h,020h,042h,010h,042h,000h,042h,0ffh,0e2h,004h,070h,03fh	; 5431  .@B0B B.B.B...p?
	defb 060h,03fh,050h,03fh,0e2h,005h,040h,03fh,030h,03fh,020h,03fh,010h,03fh,000h,03fh	; 5441  `?P?..@?0? ?.?.?
	defb 0ffh,0e2h,004h,070h,03bh,060h,03bh,050h,03bh,0e2h,005h,040h,03bh,030h,03bh,020h	; 5451  ...p.`.P...@.0.
	defb 03bh,010h,03bh,000h,03bh,0ffh,0e2h,004h,070h,038h,060h,038h,050h,038h,0e2h,005h	; 5461  ........p8`8P8..
	defb 040h,038h,030h,038h,020h,038h,010h,038h,000h,038h,0ffh,094h,054h,09ah,054h,0a0h	; 5471  @808 8.8.8..T.T.
	defb 054h,0b4h,054h,0d3h,054h,0e6h,054h,0f9h,054h,00eh,055h,023h,055h,03fh,055h,05bh	; 5481  T.T.T.T.T.U#U?U[
	defb 055h,06ah,055h,0e1h,001h,0e4h,001h,009h,0ffh,0e1h,001h,0e4h,001h,007h,0ffh,0e1h	; 5491  UjU.............
	defb 001h,0e4h,005h,005h,0e4h,002h,007h,0e4h,000h,008h,0e1h,004h,007h,006h,005h,004h	; 54a1  ................
	defb 003h,002h,0ffh,0e3h,001h,0e4h,005h,070h,00dh,0e4h,002h,080h,00bh,0e4h,000h,090h	; 54b1  .......p........
	defb 009h,0e3h,004h,080h,00bh,070h,00bh,060h,00bh,050h,00bh,040h,00bh,030h,00bh,020h	; 54c1  .....p.`.P.@.0.
	defb 00bh,0ffh,0e1h,001h,0e4h,014h,005h,0e2h,001h,052h,000h,0e1h,001h,0e4h,010h,004h	; 54d1  .........R......
	defb 003h,0e4h,006h,002h,0ffh,0e1h,001h,0e4h,014h,006h,0e2h,001h,062h,000h,0e1h,001h	; 54e1  ............b...
	defb 0e4h,010h,005h,004h,0e4h,006h,002h,0ffh,0e2h,001h,072h,030h,0e1h,002h,0e4h,005h	; 54f1  ..........r0....
	defb 007h,0e1h,002h,0e4h,006h,007h,0e4h,008h,005h,0e4h,004h,004h,0ffh,0e2h,001h,082h	; 5501  ................
	defb 030h,0e1h,002h,0e4h,005h,008h,0e1h,002h,0e4h,006h,008h,0e4h,008h,006h,0e4h,004h	; 5511  0...............
	defb 005h,0ffh,0e2h,001h,092h,030h,0e1h,001h,0e4h,005h,00ah,0e4h,006h,008h,0e4h,008h	; 5521  .....0..........
	defb 007h,0e4h,004h,006h,0e1h,005h,0e4h,00ah,005h,004h,003h,002h,001h,0ffh,0e2h,001h	; 5531  ................
	defb 0a2h,030h,0e1h,001h,0e4h,005h,00ah,0e4h,006h,009h,0e4h,008h,008h,0e4h,004h,007h	; 5541  .0..............
	defb 0e1h,005h,0e4h,00ah,005h,004h,003h,002h,001h,0ffh,0e2h,001h,0e5h,009h,001h,0a0h	; 5551  ................
	defb 094h,050h,096h,000h,097h,000h,098h,000h,0ffh,0e1h,001h,0e4h,008h,005h,0e4h,007h	; 5561  .P..............
	defb 008h,0e4h,006h,007h,0e4h,005h,008h,0e4h,004h,008h,0e4h,004h,008h,0e4h,003h,008h	; 5571  ................
	defb 0e4h,002h,008h,0e1h,001h,0e4h,001h,007h,006h,005h,004h,003h,002h,0ffh	; 5581  ..............

; ----------------------------------------------------------------------
; DATOS tabla_ondas: 140 punteros a las ondas (orden 0xF8); leidos 50 de 280
;   bytes con todas las musicas (tools/lee_datos_scc.py)
;   0x558f..0x56a7  (280 bytes)
DATA_tabla_ondas:
	defw 05b0fh,05b0fh,05b0fh,05b2fh,05b4fh,05b6fh,05b8fh,05bafh	; 558f
	defw 05bcfh,05befh,05c0fh,05c2fh,05c4fh,05c6fh,05c8fh,05cafh	; 559f
	defw 05ccfh,05cefh,05d0fh,05d2fh,05d4fh,05d6fh,05d8fh,05dafh	; 55af
	defw 05dcfh,05defh,05e0fh,05e2fh,05e4fh,05e6fh,05e8fh,05eafh	; 55bf
	defw 05ecfh,05eefh,05f0fh,05f2fh,05f4fh,05f6fh,05f8fh,05fafh	; 55cf
	defw 05fcfh,05fefh,0600fh,0602fh,0604fh,0606fh,0608fh,060afh	; 55df
	defw 060cfh,060cfh,060cfh,060cfh,060cfh,060cfh,060cfh,060cfh	; 55ef
	defw 060cfh,060cfh,060cfh,060cfh,060cfh,060cfh,060cfh,060cfh	; 55ff
	defw 056a7h,056c7h,056e7h,05707h,05727h,05747h,05767h,05787h	; 560f
	defw 057a7h,057c7h,057e7h,05807h,05827h,05847h,05867h,05887h	; 561f
	defw 058a7h,058c7h,058e7h,05907h,05927h,05947h,05967h,05987h	; 562f
	defw 059a7h,059c7h,059e7h,05a07h,05a27h,05a47h,05a67h,05a87h	; 563f
	defw 05aa7h,05aa7h,05aa7h,05aa7h,05aa7h,05aa7h,056a7h,056c7h	; 564f
	defw 056e7h,05707h,05727h,05747h,05767h,05787h,057a7h,057c7h	; 565f
	defw 057e7h,05807h,05827h,05847h,05867h,05887h,058a7h,058c7h	; 566f
	defw 058e7h,05907h,05927h,05947h,05967h,05987h,059a7h,059c7h	; 567f
	defw 059e7h,05a07h,05a27h,05a47h,05a67h,05a87h,05aa7h,05aa7h	; 568f
	defw 05aa7h,05aa7h,05aa7h,05aa7h	; 569f

; ----------------------------------------------------------------------
; DATOS ondas: las formas de onda del SCC: 32 muestras desde cada puntero (los
;   punteros van de 32 en 32; el ultimo puntero, 0x60CF, apunta ya al codigo
;   de la salida: esa onda no se pide con ninguna musica); leidos 952 de 2600
;   bytes con todas las musicas (tools/lee_datos_scc.py)
;   0x56a7..0x60cf  (2600 bytes)
DATA_ondas:
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,080h	; 56a7  ..pp``@ ........
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,000h	; 56b7  ..pp``@ ........
	defb 080h,07fh,080h,070h,080h,060h,080h,050h,080h,040h,080h,030h,080h,020h,080h,010h	; 56c7  ...p.`.P.@.0. ..
	defb 080h,000h,080h,0f0h,080h,0e0h,080h,0d0h,080h,0c0h,080h,0b0h,080h,0a0h,080h,090h	; 56d7  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 56e7  ................
	defb 080h,07fh,080h,060h,080h,040h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 56f7  ...`.@..........
	defb 000h,080h,020h,080h,040h,080h,060h,080h,07fh,080h,060h,080h,040h,080h,020h,080h	; 5707  .. .@.`...`.@. .
	defb 000h,080h,0e0h,080h,0c0h,080h,0a0h,080h,0a0h,080h,0c0h,080h,0e0h,080h,000h,080h	; 5717  ................
	defb 080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; 5727  ................
	defb 090h,060h,090h,040h,080h,020h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h,080h,080h	; 5737  .`.@. ..........
	defb 000h,07fh,000h,080h,020h,0d0h,080h,0b0h,080h,088h,0a0h,0e0h,020h,048h,060h,070h	; 5747  .... ....... H`p
	defb 07fh,070h,060h,048h,020h,0e0h,0a0h,088h,080h,0b0h,080h,0d0h,020h,080h,000h,07fh	; 5757  .p`H ....... ...
	defb 000h,07fh,07ah,072h,06ah,060h,052h,042h,030h,010h,0f0h,0c0h,0a8h,098h,08ah,084h	; 5767  ..zrj`RB0.......
	defb 080h,07fh,000h,080h,060h,000h,080h,030h,0e0h,080h,000h,0c0h,080h,0d0h,0b0h,080h	; 5777  ....`..0........
	defb 080h,000h,07fh,07dh,07ah,077h,075h,072h,070h,000h,080h,082h,085h,087h,08ah,08ch	; 5787  ...}zwurp.......
	defb 090h,050h,090h,0a0h,090h,0c0h,000h,030h,060h,070h,07fh,050h,020h,0f0h,0c0h,090h	; 5797  .P.....0`p.P ...
	defb 080h,080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 57a7  ................
	defb 070h,080h,050h,080h,028h,080h,008h,080h,0e8h,080h,0c8h,080h,0a8h,080h,088h,080h	; 57b7  p.P.(...........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,080h,080h,080h,080h,080h,080h,080h	; 57c7  ................
	defb 080h,090h,080h,0b8h,080h,0e0h,080h,008h,080h,008h,080h,0e0h,080h,0b8h,080h,090h	; 57d7  ................
	defb 080h,098h,0b8h,0e0h,020h,050h,068h,07fh,068h,050h,020h,0f0h,0d0h,0b8h,0a8h,090h	; 57e7  .... Ph.hP .....
	defb 090h,0b8h,080h,000h,080h,040h,080h,07fh,080h,040h,080h,000h,080h,0c0h,090h,090h	; 57f7  .....@...@......
	defb 080h,000h,07fh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,088h	; 5807  ................
	defb 0a0h,0b8h,0e0h,010h,030h,044h,05ah,06ah,078h,07fh,080h,080h,080h,080h,080h,080h	; 5817  ....0DZjx.......
	defb 080h,080h,080h,080h,07fh,080h,090h,0c0h,0e8h,010h,030h,010h,0e8h,0c0h,090h,080h	; 5827  ..........0.....
	defb 07fh,080h,07fh,080h,07fh,080h,040h,080h,010h,080h,0d0h,080h,0a0h,080h,080h,080h	; 5837  ......@.........
	defb 080h,07fh,080h,060h,080h,038h,080h,018h,080h,0f8h,080h,0d0h,080h,0b0h,080h,090h	; 5847  ...`.8..........
	defb 080h,084h,08ah,09ah,0b2h,0e0h,000h,018h,020h,018h,080h,080h,080h,080h,080h,080h	; 5857  ........ .......
	defb 080h,0f0h,070h,000h,080h,0d0h,028h,0d0h,080h,0b0h,0e0h,0b0h,080h,090h,0a0h,090h	; 5867  ..p...(.........
	defb 080h,086h,090h,0a0h,0c0h,0e8h,008h,01ah,020h,01ah,008h,0e8h,0c0h,0a0h,090h,086h	; 5877  ........ .......
	defb 000h,010h,020h,02ch,038h,044h,050h,058h,060h,050h,040h,034h,028h,01ch,010h,008h	; 5887  .. ,8DPX`P@4(...
	defb 000h,0f0h,0e0h,0d4h,0c8h,0bch,0b0h,0a8h,0a0h,0b0h,0c0h,0cch,0d8h,0e4h,0f0h,0f8h	; 5897  ................
	defb 080h,060h,050h,024h,00ch,018h,000h,0d0h,0dah,0e0h,0c4h,0c0h,0c0h,0bah,0e6h,0f0h	; 58a7  .`P$............
	defb 0e6h,0c4h,0b0h,0bah,0dah,0e0h,0d0h,0dah,0c4h,0bah,0c4h,0bah,092h,090h,0a0h,090h	; 58b7  ................
	defb 080h,0b0h,0f0h,005h,0bah,0c0h,030h,013h,0d0h,0b0h,050h,0f4h,010h,040h,05ch,060h	; 58c7  ......0...P..@\`
	defb 090h,0b0h,0f8h,008h,0e4h,0b2h,036h,01ah,0b2h,020h,05ah,0f8h,020h,0f8h,040h,060h	; 58d7  ......6.. Z. .@`
	defb 080h,0d0h,020h,07fh,040h,000h,0c0h,080h,0d0h,020h,07fh,030h,0d0h,080h,0d0h,030h	; 58e7  .. .@.... .0...0
	defb 07fh,030h,0d0h,080h,0b0h,0e0h,018h,0e0h,0b0h,080h,090h,0a0h,0b0h,0a0h,090h,080h	; 58f7  .0..............
	defb 0a0h,090h,0a0h,0ach,0f0h,00ah,016h,000h,090h,000h,020h,040h,060h,050h,038h,01ch	; 5907  .......... @`P8.
	defb 0f2h,0e2h,0d6h,0d0h,0d0h,0dah,0dch,0e0h,0e2h,0e2h,0e2h,0e0h,0dch,0d8h,0d0h,0b0h	; 5917  ................
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 5927  ....$@\p.jJ&....
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 5937  ....$@\p.jJ&....
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 5947  ................
	defb 080h,070h,080h,050h,080h,030h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 5957  .p.P.0..........
	defb 080h,07fh,080h,090h,0a6h,0c8h,0e2h,000h,01ah,030h,042h,054h,062h,06ch,076h,07ch	; 5967  .........0BTblv|
	defb 07fh,07ch,076h,06ch,062h,054h,042h,030h,01ah,000h,0e2h,0c8h,0a6h,090h,08ch,084h	; 5977  .|vlbTB0........
	defb 080h,0c8h,020h,07fh,030h,0c8h,080h,090h,0a8h,0c0h,0e0h,000h,020h,038h,050h,060h	; 5987  .. .0....... 8P`
	defb 070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,038h,020h,000h,0e0h,0c0h,0a8h,090h	; 5997  px|.|xp`P8 .....
	defb 080h,0c8h,010h,000h,0fah,0fch,0f0h,000h,0e0h,0a0h,0f0h,002h,012h,026h,020h,012h	; 59a7  .............& .
	defb 010h,008h,006h,000h,0fah,0f5h,0f2h,0f5h,00ch,002h,0fch,0f5h,0e5h,0dah,0d0h,09ah	; 59b7  ................
	defb 000h,068h,040h,004h,000h,026h,040h,0f5h,010h,040h,020h,0d0h,0f0h,000h,0c0h,080h	; 59c7  .h@..&@..@ .....
	defb 0d0h,030h,0c0h,0a0h,0b0h,0c0h,080h,0d0h,0f0h,040h,010h,0c0h,0d4h,000h,0c0h,0e0h	; 59d7  .0.......@......
	defb 080h,000h,000h,000h,070h,070h,000h,000h,080h,080h,080h,000h,000h,000h,000h,070h	; 59e7  ....pp.........p
	defb 070h,070h,080h,07fh,080h,080h,0c0h,000h,020h,034h,040h,034h,020h,000h,0c0h,080h	; 59f7  pp...... 4@4 ...
	defb 040h,070h,040h,018h,048h,050h,0e8h,0c8h,0e8h,000h,000h,0c8h,0d8h,0e0h,0c0h,096h	; 5a07  @p@.HP..........
	defb 0c0h,018h,0c0h,0b0h,0b4h,0b0h,098h,088h,060h,07fh,060h,018h,030h,050h,030h,038h	; 5a17  ........`.`.0P08
	defb 090h,088h,090h,09ch,0b0h,0c0h,0e0h,026h,070h,07ch,070h,056h,040h,020h,010h,0fch	; 5a27  .......&p|pV@ ..
	defb 0e0h,0fch,010h,024h,040h,054h,072h,07fh,070h,026h,0e0h,0c0h,0b0h,09ch,090h,088h	; 5a37  ...$@Tr.p&......
	defb 090h,0d0h,020h,00ch,0bch,0aah,0e6h,0dch,0bch,0e3h,040h,030h,0e0h,0d0h,010h,006h	; 5a47  .. .......@0....
	defb 0e4h,00ch,070h,050h,0e0h,0d0h,010h,000h,0d0h,0f0h,040h,020h,0c4h,0c0h,0f0h,090h	; 5a57  ..pP......@ ....
	defb 080h,000h,060h,070h,05ch,050h,040h,042h,032h,012h,0f6h,010h,000h,0c0h,0b4h,0ach	; 5a67  ..`p\P@B2.......
	defb 0bch,0d3h,0f0h,002h,000h,0f0h,0c3h,09ch,0bch,0bch,09ch,098h,0a0h,0ach,0b4h,094h	; 5a77  ................
	defb 080h,000h,070h,023h,0f2h,0e0h,0dch,0cch,0c4h,0c4h,0d0h,0d4h,0e0h,0f0h,0f4h,0feh	; 5a87  ..p#............
	defb 010h,01ah,026h,034h,030h,034h,034h,02ch,03ch,022h,014h,0fch,0ech,0cch,0b0h,090h	; 5a97  ..&4044,<"......
	defb 00fh,05bh,00fh,05bh,00fh,05bh,02fh,05bh,04fh,05bh,06fh,05bh,08fh,05bh,0afh,05bh	; 5aa7  .[.[.[/[O[o[.[.[
	defb 0cfh,05bh,0efh,05bh,00fh,05ch,02fh,05ch,04fh,05ch,06fh,05ch,08fh,05ch,0afh,05ch	; 5ab7  .[.[.\/\O\o\.\.\
	defb 0cfh,05ch,0efh,05ch,00fh,05dh,02fh,05dh,04fh,05dh,06fh,05dh,08fh,05dh,0afh,05dh	; 5ac7  .\.\.]/]O]o].].]
	defb 0cfh,05dh,0efh,05dh,00fh,05eh,02fh,05eh,04fh,05eh,06fh,05eh,08fh,05eh,0afh,05eh	; 5ad7  .].].^/^O^o^.^.^
	defb 0cfh,05eh,0efh,05eh,00fh,05fh,02fh,05fh,04fh,05fh,06fh,05fh,08fh,05fh,0afh,05fh	; 5ae7  .^.^._/_O_o_._._
	defb 0cfh,05fh,0efh,05fh,00fh,060h,02fh,060h,04fh,060h,06fh,060h,08fh,060h,0afh,060h	; 5af7  ._._.`/`O`o`.`.`
	defb 0cfh,060h,0cfh,060h,0cfh,060h,0cfh,060h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 5b07  .`.`.`.`........
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h	; 5b17  .........xph`XPH
	defb 040h,038h,030h,028h,020h,018h,010h,008h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5b27  @80( ...........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5b37  .p`P@0 .........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,04eh,062h,06dh,075h,07ah,07dh,07eh	; 5b47  .p`P@0 ..Nbmuz}~
	defb 07fh,07eh,07dh,07ah,075h,06dh,062h,04eh,000h,0b1h,09dh,092h,08ah,085h,082h,081h	; 5b57  .~}zumbN........
	defb 080h,081h,082h,085h,08ah,092h,09dh,0b1h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5b67  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e7h,0cfh,0b9h,0a6h,096h,08bh,083h	; 5b77  .}ujZG1.........
	defb 080h,083h,08bh,096h,0a6h,0b9h,0cfh,0e7h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5b87  ................
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,010h,020h,030h,040h,050h,060h,070h	; 5b97  .......... 0@P`p
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5ba7  .p`P@0 .........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5bb7  . @`.`@ ........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5bc7  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5bd7  .}ujZG1.........
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5be7  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5bf7  .}ujZG1.........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5c07  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h	; 5c17  .}ujZG1.........
	defb 000h,010h,020h,030h,040h,050h,060h,070h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5c27  .. 0@P`p..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h	; 5c37  .}ujZG1...... @`
	defb 080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,001h,02ah,040h,050h,05ch,068h,070h,078h	; 5c47  ..... @`.*@P\hpx
	defb 07fh,078h,070h,068h,05ch,050h,040h,02ah,0ffh,0d6h,0c0h,0b0h,0a4h,098h,090h,088h	; 5c57  .xph\P@*........
	defb 081h,088h,090h,098h,0a4h,0b0h,0c0h,0d6h,000h,040h,07fh,040h,001h,0c0h,081h,0c0h	; 5c67  .........@.@....
	defb 001h,040h,07fh,040h,001h,0c0h,001h,040h,001h,0e0h,001h,020h,001h,0f0h,001h,010h	; 5c77  .@.@...@... ....
	defb 001h,0ffh,0ffh,0ffh,0ffh,040h,040h,040h,078h,070h,068h,060h,058h,050h,048h,040h	; 5c87  .....@@@xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,078h,070h,068h,060h,058h,050h,048h,040h	; 5c97  80( ....xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 5ca7  80( ............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5cb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,040h,001h,010h,020h,02dh	; 5cc7  .........@.@.. -
	defb 037h,044h,04eh,059h,063h,06ch,073h,078h,07ch,07fh,07ch,078h,073h,06ch,059h,04eh	; 5cd7  7DNYclsx|.|xslYN
	defb 044h,037h,02dh,020h,010h,003h,002h,001h,000h,040h,07fh,040h,010h,001h,0eah,0d6h	; 5ce7  D7- .....@.@....
	defb 0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,08ah,086h,083h,081h,083h,086h,08ah,08fh,095h	; 5cf7  ................
	defb 09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,0ffh,000h,040h,07fh,040h,000h,0c0h,0ffh,0c0h	; 5d07  .........@.@....
	defb 005h,0ebh,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,089h,084h,081h,084h,089h,08fh	; 5d17  ................
	defb 095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5d27  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5d37  ................
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,030h,050h,060h,070h,060h,050h,030h	; 5d47  .p`P@0 ..0P`p`P0
	defb 000h,0d0h,0b0h,0a0h,090h,0a0h,0b0h,0d0h,000h,040h,060h,070h,060h,040h,000h,0c0h	; 5d57  .........@`p`@..
	defb 0a0h,090h,0a0h,0c0h,000h,070h,000h,090h,030h,050h,050h,030h,000h,000h,010h,040h	; 5d67  .....p..0PP0...@
	defb 060h,070h,060h,030h,0f0h,0e0h,0e0h,000h,020h,020h,010h,0c0h,0a0h,090h,0a0h,0c0h	; 5d77  `p`0....  ......
	defb 000h,000h,0d0h,0b0h,0b0h,0d0h,000h,000h,0a0h,090h,090h,0a0h,0a0h,0b0h,0b0h,0b0h	; 5d87  ................
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 5d97  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 5da7  @@PP```P........
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 5db7  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5dc7  0 ..............
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5dd7  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5de7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5df7  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e07  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e27  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5e37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,08eh,0a0h,0c0h,0e0h,000h,020h,03fh	; 5e47  .............. ?
	defb 03eh,03ch,03ah,037h,031h,029h,020h,01ch,010h,000h,0e6h,0c0h,0d0h,000h,020h,03fh	; 5e57  ><:71) ....... ?
	defb 010h,0e0h,080h,0c0h,000h,020h,000h,090h,000h,070h,050h,020h,050h,070h,030h,000h	; 5e67  ..... ...pP Pp0.
	defb 050h,07fh,060h,010h,030h,040h,000h,0b0h,010h,060h,000h,0e0h,0f0h,000h,0b0h,090h	; 5e77  P.`.0@...`......
	defb 0c0h,010h,0e0h,0a0h,0c0h,0f0h,0c0h,0a0h,080h,088h,090h,098h,0a0h,0b0h,0b0h,0b8h	; 5e87  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,000h,008h,010h,018h,020h,028h,030h,038h	; 5e97  ............ (08
	defb 040h,048h,050h,058h,060h,068h,070h,078h,000h,020h,030h,040h,050h,060h,068h,070h	; 5ea7  @HPX`hpx. 0@P`hp
	defb 078h,070h,068h,060h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 5eb7  xph`P@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,078h,078h,000h	; 5ec7  .............xx.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,078h,078h,078h,000h,080h,080h,000h,000h	; 5ed7  ........xxx.....
	defb 000h,000h,078h,078h,000h,000h,080h,080h,078h,078h,078h,078h,080h,080h,080h,080h	; 5ee7  ..xx....xxxx....
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5ef7  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,078h,078h,078h,078h,078h,078h,078h,078h	; 5f07  ........xxxxxxxx
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5f17  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,0b0h,0c0h,010h,01ah,02ah,02ch,01ah	; 5f27  .............*,.
	defb 000h,0e0h,0d0h,0e0h,022h,053h,070h,075h,070h,031h,0eah,080h,088h,08ah,08ch,08eh	; 5f37  ...."Spup1......
	defb 000h,07fh,075h,073h,062h,000h,0c0h,090h,000h,020h,030h,040h,050h,058h,060h,068h	; 5f47  ..usb.... 0@PX`h
	defb 070h,068h,060h,058h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 5f57  ph`XP@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,070h,070h,000h	; 5f67  .............pp.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,070h,070h,070h,000h,080h,080h,000h,000h	; 5f77  ........ppp.....
	defb 000h,000h,070h,070h,000h,000h,080h,080h,000h,000h,000h,080h,000h,070h,070h,070h	; 5f87  ..pp.........ppp
	defb 000h,000h,000h,080h,000h,000h,000h,080h,080h,080h,080h,000h,080h,000h,000h,000h	; 5f97  ................
	defb 000h,080h,080h,080h,000h,080h,080h,080h,000h,030h,0f0h,030h,040h,050h,060h,060h	; 5fa7  .........0.0@P``
	defb 070h,079h,070h,078h,040h,000h,000h,00eh,070h,083h,060h,050h,000h,000h,000h,026h	; 5fb7  pypx@...p.`P...&
	defb 074h,082h,084h,065h,064h,0e4h,093h,084h,070h,070h,070h,070h,070h,070h,070h,070h	; 5fc7  t..ed...pppppppp
	defb 080h,080h,080h,080h,080h,080h,080h,080h,070h,070h,070h,080h,080h,080h,070h,070h	; 5fd7  ........ppp...pp
	defb 070h,070h,080h,080h,080h,080h,080h,080h,0a0h,090h,090h,090h,0a0h,0a0h,0b0h,0b0h	; 5fe7  pp..............
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 5ff7  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,070h,070h,060h,080h,090h,090h,080h,080h	; 6007  @@PP```Ppp`.....
	defb 040h,040h,030h,080h,090h,090h,080h,080h,020h,020h,010h,080h,090h,090h,080h,080h	; 6017  @@0.....  ......
	defb 000h,000h,0f0h,080h,090h,090h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 6027  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,088h,090h,098h,0a0h,0a8h,0b0h,0b8h	; 6037  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,078h,070h,068h,060h,058h,050h,040h,040h	; 6047  ........xph`XP@@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6057  80( ............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h,0c0h	; 6067  ................
	defb 0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h,040h	; 6077  ........xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,005h,00ah,010h,015h,01ah,020h,025h	; 6087  80( .......... %
	defb 030h,035h,03ah,040h,045h,04ah,050h,055h,060h,065h,06ah,065h,06ah,070h,075h,07ah	; 6097  05:@EJPU`ejejpuz
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 60a7  .p`P@0 .........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 60b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 60c7  ........

; ======================================================================
; CODIGO 0x60cf..0x61be  (239 bytes)
; ======================================================================


salida:		; la salida de un cuadro: los tres canales del PSG (0x60D6) y el SCC (0x61CA)
	call salida_psg		;60cf   ; la del PSG
	call registros_scc		;60d2   ; la del SCC
	ret			;60d5

; ----------------------------------------------------------------------
; -----  La salida al PSG de los canales 1-3: en esta imagen SI se llama (cada cuadro, antes de la del SCC)  -----
; ----------------------------------------------------------------------
salida_psg:		; los tres canales del PSG por WRTPSG: periodos y volumenes, el ruido, la envolvente y el mezclador
	call psg_ab		;60d6   ; periodos y volumenes
	call psg_tres_canales		;60d9   ; el ruido
	call psg_ruido		;60dc   ; la envolvente
	call psg_envolvente		;60df   ; el mezclador
	call psg_mezclador		;60e2
	ret			;60e5
psg_ab:		; antes de la salida al PSG: si el canal 0xD200 (PSG A) y el 0xD280 (PSG C) llevan los dos tono (+0x0D bit 0), el A pasa de tono a ruido (bit 1 puesto, bit 0 quitado)
	ld hl,0d20dh		;60e6   ; +0x0D del canal 0xD200
	ld a,(hl)			;60e9
	and 001h		;60ea   ; con tono...
	jr z,L_60FD		;60ec   ; ...no: nada
	ld hl,0d28dh		;60ee   ; +0x0D del canal 0xD280
	ld a,(hl)			;60f1
	and 001h		;60f2   ; con tono...
	jr z,L_60FD		;60f4   ; ...no: nada
	ld hl,0d20dh		;60f6   ; los dos: el 0xD200...
	set 1,(hl)		;60f9   ; ...con ruido...
	res 0,(hl)		;60fb   ; ...y sin tono
L_60FD:
	ret			;60fd
psg_tres_canales:		; los registros 0-5 y 8-10 desde +0x0A, +0x0B y +0x0C de cada canal
	ld b,000h		;60fe   ; registro 0...
	ld c,008h		;6100   ; ...y el volumen en el 8
	ld hl,0d20ah		;6102   ; el canal 1
	call psg_un_canal		;6105   ; el periodo bajo
	ld hl,0d24ah		;6108   ; el 2
	call psg_un_canal		;610b   ; el periodo bajo
	ld hl,0d28ah		;610e   ; el 3
	call psg_un_canal		;6111   ; el periodo bajo
	ret			;6114
psg_un_canal:		; el periodo (registros B y B+1) y el volumen (registro C); el volumen no va si +0x0D bit 3 (envolvente ya puesta), y con el bit 2 lo marca
	ld e,(hl)			;6115   ; periodo bajo
	ld a,b			;6116
	call 00093h		;6117   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;611a
	inc b			;611b
	ld e,(hl)			;611c   ; periodo alto
	ld a,b			;611d
	call 00093h		;611e   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;6121
	ld e,(hl)			;6122   ; el volumen
	ld a,c			;6123
	inc b			;6124
	inc c			;6125
	inc hl			;6126
	bit 3,(hl)		;6127   ; con la envolvente ya puesta, nada
	ret nz			;6129   ; ...no se escribe
	call 00093h		;612a   ; BIOS WRTPSG - Writes data to PSG-register | el volumen
	bit 2,(hl)		;612d   ; con envolvente...
	ret z			;612f
	set 3,(hl)		;6130   ; ...queda puesta
	ret			;6132
psg_ruido:		; el periodo del ruido al registro 6: 0xD49A (0xD49C bit 0) o 0xD49B (bit 2)
	ld hl,0d49ch		;6133   ; que hay que mandar
	bit 0,(hl)		;6136   ; el de 0xD49A?
	jr z,L_6148		;6138
	res 0,(hl)		;613a   ; atendido; pasa al bit 1
	set 1,(hl)		;613c
	ld a,(0d49ah)		;613e   ; 0xD49A
	ld e,a			;6141
	ld a,006h		;6142   ; registro 6
	call 00093h		;6144   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;6147
L_6148:
	bit 1,(hl)		;6148   ; con el bit 1 puesto, el otro no
	ret nz			;614a
	bit 2,(hl)		;614b   ; el de 0xD49B?
	ret z			;614d
	res 2,(hl)		;614e   ; ...pasa al 3...
	set 3,(hl)		;6150
	ld a,(0d49bh)		;6152   ; 0xD49B
	ld e,a			;6155
	ld a,006h		;6156   ; registro 6
	call 00093h		;6158   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;615b
psg_envolvente:		; registros 11 (0xD49E, bit 7 de 0xD49C), 12 (0xD49F, bit 6) y 13 (0xD49D, bit 5)
	ld hl,0d49ch		;615c   ; la envolvente del PSG: bit 7?
	bit 7,(hl)		;615f   ; el bajo?
	ret z			;6161
	res 7,(hl)		;6162
	ld a,(0d49eh)		;6164   ; el periodo bajo (0xD49E)...
	ld e,a			;6167
	ld a,00bh		;6168   ; registro 11
	call 00093h		;616a   ; BIOS WRTPSG - Writes data to PSG-register
	bit 6,(hl)		;616d   ; el alto?
	ret z			;616f
	res 6,(hl)		;6170
	ld a,(0d49fh)		;6172   ; ...el alto (0xD49F) al 12
	ld e,a			;6175
	ld a,00ch		;6176   ; registro 12
	call 00093h		;6178   ; BIOS WRTPSG - Writes data to PSG-register
	bit 5,(hl)		;617b   ; la forma?
	ret z			;617d
	res 5,(hl)		;617e
	ld a,(0d49dh)		;6180   ; ...la forma (0xD49D) al 13
	ld e,a			;6183
	ld a,00dh		;6184   ; registro 13
	call 00093h		;6186   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;6189
psg_mezclador:		; el registro 7 con la clase de cada canal (+0x0D bits 0-1) por las tablas de 0x61BE; copia en 0xD498
	ld hl,0d20dh		;618a   ; la clase del canal 1
	ld a,(hl)			;618d
	ld hl,061beh		;618e   ; su tabla
	call suma_clase		;6191
	ld b,(hl)			;6194   ; B
	ld hl,0d24dh		;6195   ; la del 2
	ld a,(hl)			;6198
	ld hl,061c2h		;6199
	call suma_clase		;619c
	ld c,(hl)			;619f   ; C
	ld hl,0d28dh		;61a0   ; la del 3
	ld a,(hl)			;61a3
	ld hl,061c6h		;61a4
	call suma_clase		;61a7
	ld a,(hl)			;61aa   ; los tres juntos
	or b			;61ab   ; todos juntos
	or c			;61ac
L_61AD:
	ld e,a			;61ad   ; en E
	ld (0d498h),a		;61ae   ; la copia
	ld a,007h		;61b1   ; registro 7
	call 00093h		;61b3   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;61b6
suma_clase:		; HL + (A and 3)
	and 003h		;61b7   ; IX+0D & 3...
	ld e,a			;61b9
	ld d,000h		;61ba
	add hl,de			;61bc   ; ...en la tabla HL
	ret			;61bd

; ----------------------------------------------------------------------
; DATOS mezclador_por_clase: el registro 7 por clase (un bit a 1 apaga: 0
;   nada, 1 solo ruido, 2 solo tono, 3 los dos; el bit 7, el puerto B de
;   salida), 4 bytes por canal: 0x89 0x81 0x88 0x80 / 0x92 0x82 0x90 0x80 /
;   0xA4 0x84 0xA0 0x80
;   0x61be..0x61ca  (12 bytes)
DATA_mezclador_por_clase:
	defb 089h,081h,088h,080h	; 61be
	defb 092h,082h,090h,080h	; 61c2
	defb 0a4h,084h,0a0h,080h	; 61c6

; ======================================================================
; CODIGO 0x61ca..0x6510  (838 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La salida al SCC: copia de sus 16 registros (0xD4A2-0xD4B1) y, de cada uno, una marca de si cambio (0xD4A0-0xD4A1)  -----
; -----  La salida al SCC: copia de sus registros y, de cada uno, una marca de si cambio  -----
; ----------------------------------------------------------------------
registros_scc:		; al SCC: marca los periodos y volumenes que cambian, los canales que suenan, los registros marcados y las ondas nuevas
	call marca_cambios		;61ca   ; los periodos y volumenes que cambian
	call canales_que_suenan		;61cd   ; los canales que suenan (0xB8AF)
	call escribe_marcados		;61d0   ; los registros marcados, al SCC
	call ondas_nuevas		;61d3   ; las ondas nuevas
	ret			;61d6
marca_cambios:		; de cada canal del SCC (0xD2C0, 0xD300, 0xD340, 0xD380, 0xD3C0) el periodo (+0x0A, +0x0B) y el volumen (+0x0C) contra la copia: si cambia, copia nueva y su marca (0xD4A0 bits 0-7 y 0xD4A1 bits 0-1 los periodos; 0xD4A1 bits 2-6 los volumenes)
	ld ix,0d4a0h		;61d7   ; las marcas
	ld bc,0d4ach		;61db   ; las copias de los volumenes
	ld de,0d4a2h		;61de   ; las copias de los periodos
	ld hl,0d2cah		;61e1   ; el canal 1 del SCC (0xD2C0): su periodo, bajo
	ld a,(de)			;61e4   ; la copia
	res 0,(ix+000h)		;61e5   ; sin marca...
	cp (hl)			;61e9   ; igual?
	jr z,L_61F2		;61ea
	set 0,(ix+000h)		;61ec   ; no: la marca...
	ld a,(hl)			;61f0   ; ...y la copia nueva
	ld (de),a			;61f1
L_61F2:
	inc de			;61f2   ; el periodo, alto
	inc hl			;61f3
	ld a,(de)			;61f4
	res 1,(ix+000h)		;61f5   ; sin marca
	cp (hl)			;61f9   ; igual?
	jr z,L_6202		;61fa
	set 1,(ix+000h)		;61fc   ; no: marca y copia
	ld a,(hl)			;6200
	ld (de),a			;6201
L_6202:
	inc de			;6202   ; el volumen
	inc hl			;6203
	res 2,(ix+001h)		;6204   ; sin marca (0xD4A1 bit 2)
	ld a,(bc)			;6208   ; la copia del volumen: igual?
	cp (hl)			;6209
	jr z,L_6212		;620a
	set 2,(ix+001h)		;620c   ; no: marca y copia
	ld a,(hl)			;6210
	ld (bc),a			;6211
L_6212:
	inc bc			;6212   ; el canal 2 (0xD300): igual, con los bits 2-3 y el 3 de 0xD4A1
	ld hl,0d30ah		;6213
	ld a,(de)			;6216
	res 2,(ix+000h)		;6217   ; igual?
	cp (hl)			;621b
	jr z,L_6224		;621c
	set 2,(ix+000h)		;621e   ; no: marca y copia
	ld a,(hl)			;6222
	ld (de),a			;6223
L_6224:
	inc de			;6224   ; el siguiente
	inc hl			;6225
	ld a,(de)			;6226   ; el periodo alto del canal 5: distinto de la copia?
	res 3,(ix+000h)		;6227   ; igual?
	cp (hl)			;622b
	jr z,L_6234		;622c
	set 3,(ix+000h)		;622e   ; si: la marca (0xD4A0 bit 3)...
	ld a,(hl)			;6232   ; ...y la copia nueva
	ld (de),a			;6233
L_6234:
	inc de			;6234   ; el siguiente
	inc hl			;6235
	res 3,(ix+001h)		;6236   ; el volumen: 0xD4A1 bit 3
	ld a,(bc)			;623a   ; distinto?
	cp (hl)			;623b
	jr z,L_6244		;623c
	set 3,(ix+001h)		;623e   ; no: marca y copia
	ld a,(hl)			;6242   ; la copia nueva
	ld (bc),a			;6243
L_6244:
	inc bc			;6244   ; el canal 3 (0xD340): bits 4-5 y el 4 de 0xD4A1
	ld hl,0d34ah		;6245
	ld a,(de)			;6248
	res 4,(ix+000h)		;6249   ; igual?
	cp (hl)			;624d
	jr z,L_6256		;624e
	set 4,(ix+000h)		;6250   ; no: marca y copia
	ld a,(hl)			;6254
	ld (de),a			;6255
L_6256:
	inc de			;6256
	inc hl			;6257
	ld a,(de)			;6258   ; el periodo alto del canal 6: distinto?
	res 5,(ix+000h)		;6259
	cp (hl)			;625d
	jr z,L_6266		;625e
	set 5,(ix+000h)		;6260   ; la marca (0xD4A0 bit 5)...
	ld a,(hl)			;6264   ; ...y la copia nueva
	ld (de),a			;6265
L_6266:
	inc de			;6266
	inc hl			;6267
	res 4,(ix+001h)		;6268   ; el volumen: 0xD4A1 bit 4
	ld a,(bc)			;626c   ; distinto?
	cp (hl)			;626d
	jr z,L_6276		;626e
	set 4,(ix+001h)		;6270
	ld a,(hl)			;6274   ; la copia nueva
	ld (bc),a			;6275
L_6276:
	inc bc			;6276   ; el canal 4 (0xD380): bits 6-7 y el 5 de 0xD4A1
	ld hl,0d38ah		;6277
	ld a,(de)			;627a
	res 6,(ix+000h)		;627b   ; igual?
	cp (hl)			;627f
	jr z,L_6288		;6280
	set 6,(ix+000h)		;6282   ; no: marca y copia
	ld a,(hl)			;6286
	ld (de),a			;6287
L_6288:
	inc de			;6288
	inc hl			;6289
	ld a,(de)			;628a   ; el periodo alto del canal 7: distinto?
	res 7,(ix+000h)		;628b
	cp (hl)			;628f
	jr z,L_6298		;6290
	set 7,(ix+000h)		;6292   ; la marca (0xD4A0 bit 7)...
	ld a,(hl)			;6296   ; ...y la copia nueva
	ld (de),a			;6297
L_6298:
	inc de			;6298
	inc hl			;6299
	res 5,(ix+001h)		;629a   ; el volumen: 0xD4A1 bit 5
	ld a,(bc)			;629e   ; distinto?
	cp (hl)			;629f
	jr z,L_62A8		;62a0
	set 5,(ix+001h)		;62a2
	ld a,(hl)			;62a6   ; la copia nueva
	ld (bc),a			;62a7
L_62A8:
	inc bc			;62a8   ; el canal 5 (0xD3C0): 0xD4A1 bits 0-1 y el 6
	ld hl,0d3cah		;62a9
	ld a,(de)			;62ac
	res 0,(ix+001h)		;62ad   ; igual?
	cp (hl)			;62b1
	jr z,L_62BA		;62b2
	set 0,(ix+001h)		;62b4   ; no: marca y copia
	ld a,(hl)			;62b8
	ld (de),a			;62b9
L_62BA:
	inc de			;62ba
	inc hl			;62bb
	ld a,(de)			;62bc   ; el periodo alto del canal 8: distinto?
	res 1,(ix+001h)		;62bd
	cp (hl)			;62c1
	jr z,L_62CA		;62c2
	set 1,(ix+001h)		;62c4   ; la marca (0xD4A1 bit 1)...
	ld a,(hl)			;62c8   ; ...y la copia nueva
	ld (de),a			;62c9
L_62CA:
	inc de			;62ca
	inc hl			;62cb
	res 6,(ix+001h)		;62cc   ; el volumen: 0xD4A1 bit 6
	ld a,(bc)			;62d0   ; distinto?
	cp (hl)			;62d1
	jr z,L_62DA		;62d2
	set 6,(ix+001h)		;62d4
	ld a,(hl)			;62d8   ; la copia nueva
	ld (bc),a			;62d9
L_62DA:
	inc bc			;62da
	ret			;62db
canales_que_suenan:		; E = un bit por canal del SCC con algo puesto en +0x0D; si no es lo de la copia (0xD4B1), copia nueva y 0xD4A1 bit 7
	ld e,000h		;62dc   ; ninguno
	ld hl,0d2cdh		;62de   ; el canal 1 (0xD2CD)
	ld c,001h		;62e1   ; su bit
	ld a,(hl)			;62e3   ; algo puesto?
	or a			;62e4
	jr z,L_62E8		;62e5
	ld a,c			;62e7   ; si: su bit a E
L_62E8:
	or e			;62e8
	ld e,a			;62e9
	ld hl,0d30dh		;62ea   ; el 2 (0xD30D)
	sla c		;62ed   ; el bit siguiente
	ld a,(hl)			;62ef
	or a			;62f0
	jr z,L_62F4		;62f1
	ld a,c			;62f3
L_62F4:
	or e			;62f4
	ld e,a			;62f5
	ld hl,0d34dh		;62f6   ; el modo del canal 6 (0xD34D)
	sla c		;62f9   ; su bit
	ld a,(hl)			;62fb
	or a			;62fc
	jr z,L_6300		;62fd
	ld a,c			;62ff
L_6300:
	or e			;6300
	ld e,a			;6301
	ld hl,0d38dh		;6302   ; el del 7 (0xD38D)
	sla c		;6305   ; su bit
	ld a,(hl)			;6307
	or a			;6308
	jr z,L_630C		;6309
	ld a,c			;630b
L_630C:
	or e			;630c
	ld e,a			;630d
	ld hl,0d3cdh		;630e   ; el del 8 (0xD3CD)
	sla c		;6311   ; su bit
	ld a,(hl)			;6313
	or a			;6314
	jr z,L_6318		;6315
	ld a,c			;6317
L_6318:
	or e			;6318
	ld e,a			;6319
	ld hl,0d4b1h		;631a   ; la copia
	ld a,(hl)			;631d
	cp e			;631e   ; igual?
	jr z,L_6328		;631f
	ld (hl),e			;6321   ; no: la nueva...
	ld hl,0d4a1h		;6322   ; ...y su marca (0xD4A1 bit 7)
	set 7,(hl)		;6325
	ret			;6327
L_6328:
	ld hl,0d4a1h		;6328   ; igual: sin marca
	res 7,(hl)		;632b
	ret			;632d
escribe_marcados:		; los 16 registros 0xB8A0-0xB8AF: el que tenga la marca puesta, de la copia al SCC
	ld ix,0d4a0h		;632e   ; las marcas
	ld hl,0d4a2h		;6332   ; las copias
	ld de,0b8a0h		;6335   ; el primer registro: el periodo del canal 1 (0xB8A0)
	bit 0,(ix+000h)		;6338   ; cambio?
	jr z,L_6341		;633c
	call escribe_registro		;633e   ; si: lo escribe
L_6341:
	inc hl			;6341   ; el siguiente
	inc de			;6342
	bit 1,(ix+000h)		;6343   ; y asi con los 16 (bits de 0xD4A0 y luego 0xD4A1)
	jr z,L_634C		;6347
	call escribe_registro		;6349
L_634C:
	inc hl			;634c
	inc de			;634d
	bit 2,(ix+000h)		;634e
	jr z,L_6357		;6352
	call escribe_registro		;6354
L_6357:
	inc hl			;6357
	inc de			;6358
	bit 3,(ix+000h)		;6359
	jr z,L_6362		;635d
	call escribe_registro		;635f
L_6362:
	inc hl			;6362
	inc de			;6363
	bit 4,(ix+000h)		;6364
	jr z,L_636D		;6368
	call escribe_registro		;636a
L_636D:
	inc hl			;636d
	inc de			;636e
	bit 5,(ix+000h)		;636f
	jr z,L_6378		;6373
	call escribe_registro		;6375
L_6378:
	inc hl			;6378
	inc de			;6379
	bit 6,(ix+000h)		;637a
	jr z,L_6383		;637e
	call escribe_registro		;6380
L_6383:
	inc hl			;6383
	inc de			;6384
	bit 7,(ix+000h)		;6385
	jr z,L_638E		;6389
	call escribe_registro		;638b
L_638E:
	inc hl			;638e
	inc de			;638f
	bit 0,(ix+001h)		;6390
	jr z,L_6399		;6394
	call escribe_registro		;6396
L_6399:
	inc hl			;6399
	inc de			;639a
	bit 1,(ix+001h)		;639b
	jr z,L_63A4		;639f
	call escribe_registro		;63a1
L_63A4:
	inc hl			;63a4
	inc de			;63a5
	bit 2,(ix+001h)		;63a6
	jr z,L_63AF		;63aa
	call escribe_registro		;63ac
L_63AF:
	inc hl			;63af
	inc de			;63b0
	bit 3,(ix+001h)		;63b1
	jr z,L_63BA		;63b5
	call escribe_registro		;63b7
L_63BA:
	inc hl			;63ba
	inc de			;63bb
	bit 4,(ix+001h)		;63bc
	jr z,L_63C5		;63c0
	call escribe_registro		;63c2
L_63C5:
	inc hl			;63c5
	inc de			;63c6
	bit 5,(ix+001h)		;63c7
	jr z,L_63D0		;63cb
	call escribe_registro		;63cd
L_63D0:
	inc hl			;63d0
	inc de			;63d1
	bit 6,(ix+001h)		;63d2
	jr z,L_63DB		;63d6
	call escribe_registro		;63d8
L_63DB:
	inc hl			;63db
	inc de			;63dc
	bit 7,(ix+001h)		;63dd   ; el ultimo, 0xB8AF (los que suenan)
	ret z			;63e1
	call escribe_registro		;63e2   ; ...lo escribe
	ret			;63e5
escribe_registro:		; (DE) = (HL) en el SCC: 0x80 en 0xB000 abre sus registros en 0xB800 y 3 vuelve a poner el banco 3 de RAM
	ld a,080h		;63e6   ; 0x80...
	ld (0b000h),a		;63e8   ; ...en el banco de 0xB000: los registros del SCC
	ld a,(hl)			;63eb   ; la copia
	ld (de),a			;63ec   ; al registro
	ld a,003h		;63ed   ; y el banco 3 de RAM otra vez
	ld (0b000h),a		;63ef
	ret			;63f2
ondas_nuevas:		; canal a canal del SCC: con +0x0F bit 7 (onda nueva) copia la onda de +0x27-+0x28 a sus 32 bytes (0xB800, 0xB820... 0xB880); con +0x0D bit 6 (la que cambia) la marca sigue puesta y se copia saltando +0x31
	ld ix,0d2c0h		;63f3   ; el canal 1
	bit 7,(ix+00fh)		;63f7   ; onda nueva?
	jr z,L_6422		;63fb
	res 7,(ix+00fh)		;63fd   ; ya se atiende
	ld e,(ix+027h)		;6401   ; la onda
	ld d,(ix+028h)		;6404
	bit 6,(ix+00dh)		;6407   ; la que cambia?
	jr z,L_641B		;640b
	set 7,(ix+00fh)		;640d   ; si: se volvera a copiar el cuadro siguiente
	ex de,hl			;6411
	ld de,0b800h		;6412   ; la onda del canal 1
	call onda_que_cambia_al_scc		;6415   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
	jp L_6422		;6418
L_641B:
	ex de,hl			;641b   ; no: la onda tal cual
	ld de,0b800h		;641c
	call onda_al_scc		;641f   ; copia entera
L_6422:
	ld ix,0d300h		;6422   ; el canal 2, igual (0xB820)
	bit 7,(ix+00fh)		;6426   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_6451		;642a
	res 7,(ix+00fh)		;642c   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;6430
	ld d,(ix+028h)		;6433
	bit 6,(ix+00dh)		;6436   ; con la onda que cambia (IX+0D bit 6), saltando IX+31 entre muestras, y otra vez al cuadro siguiente
	jr z,L_644A		;643a
	set 7,(ix+00fh)		;643c   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;6440
	ld de,0b820h		;6441
	call onda_que_cambia_al_scc		;6444   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_6451		;6447
L_644A:
	ex de,hl			;644a
	ld de,0b820h		;644b
	call onda_al_scc		;644e
L_6451:
	ld ix,0d340h		;6451   ; el 3 (0xB840)
	bit 7,(ix+00fh)		;6455   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_6480		;6459
	res 7,(ix+00fh)		;645b   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;645f
	ld d,(ix+028h)		;6462
	bit 6,(ix+00dh)		;6465   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_6479		;6469
	set 7,(ix+00fh)		;646b   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;646f
	ld de,0b840h		;6470
	call onda_que_cambia_al_scc		;6473   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_6480		;6476
L_6479:
	ex de,hl			;6479
	ld de,0b840h		;647a
	call onda_al_scc		;647d   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_6480:
	ld ix,0d380h		;6480   ; el 4 (0xB860)
	bit 7,(ix+00fh)		;6484   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_64AF		;6488
	res 7,(ix+00fh)		;648a   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;648e
	ld d,(ix+028h)		;6491
	bit 6,(ix+00dh)		;6494   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_64A8		;6498
	set 7,(ix+00fh)		;649a   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;649e
	ld de,0b860h		;649f
	call onda_que_cambia_al_scc		;64a2   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_64AF		;64a5
L_64A8:
	ex de,hl			;64a8
	ld de,0b860h		;64a9
	call onda_al_scc		;64ac   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_64AF:
	ld ix,0d3c0h		;64af   ; el 5 (0xB880: en este modo tiene onda propia)
	bit 7,(ix+00fh)		;64b3   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret z			;64b7
	res 7,(ix+00fh)		;64b8   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;64bc
	ld d,(ix+028h)		;64bf
	bit 6,(ix+00dh)		;64c2   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_64D3		;64c6
	set 7,(ix+00fh)		;64c8   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;64cc
	ld de,0b880h		;64cd
	jp onda_que_cambia_al_scc		;64d0   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
L_64D3:
	ex de,hl			;64d3
	ld de,0b880h		;64d4
onda_al_scc:		; los 32 bytes de HL al SCC en DE, con los canales callados mientras (0xB8AF = 0) y luego los de la copia 0xD4B1
	ld a,080h		;64d7   ; 0x80...
	ld (0b000h),a		;64d9   ; ...en 0xB000: los registros del SCC
	xor a			;64dc   ; ninguno suena...
	ld (0b8afh),a		;64dd   ; ...mientras se cambia la onda
	ld b,020h		;64e0   ; 32 bytes
L_64E2:
	ld a,(hl)			;64e2   ; uno
	ld (de),a			;64e3
	inc hl			;64e4
	inc de			;64e5
	djnz L_64E2		;64e6   ; los 32
	ld hl,0b8afh		;64e8   ; los que suenan...
	ld de,0d4b1h		;64eb   ; ...los de la copia
	ld a,(de)			;64ee
	ld (hl),a			;64ef
	ld a,003h		;64f0   ; y el banco 3 de RAM
	ld (0b000h),a		;64f2
	ret			;64f5
onda_que_cambia_al_scc:		; 32 bytes de HL al SCC en DE, sumando +0x31 a L tras cada uno
	ld a,080h		;64f6   ; 0x80...
	ld (0b000h),a		;64f8   ; ...en 0xB000: los registros del SCC
	ld b,020h		;64fb   ; 32 bytes
L_64FD:
	ld a,(hl)			;64fd   ; uno
	ld (de),a			;64fe
	ld a,l			;64ff   ; el siguiente: +0x31 mas alla
	add a,(ix+031h)		;6500
	ld l,a			;6503
	jr nc,L_6507		;6504   ; con acarreo
	inc h			;6506
L_6507:
	inc de			;6507
	djnz L_64FD		;6508   ; los 32
	ld a,003h		;650a   ; el banco 3 de RAM
	ld (0b000h),a		;650c
	ret			;650f

; ----------------------------------------------------------------------
; DATOS partituras: las partituras de la musica de Nemesis para el SCC (las
;   leen las rutinas del motor); leidos 20292 de 22901 bytes con todas las
;   musicas (tools/lee_datos_scc.py)
;   0x6510..0xbe85  (22901 bytes)
DATA_partituras:
	defb 0feh,002h,0e2h,001h,040h,050h,040h,054h,040h,058h,040h,060h,030h,054h,030h,058h	; 6510  ....@P@T@X@`0T0X
	defb 030h,060h,040h,050h,040h,054h,030h,058h,030h,060h,030h,054h,030h,058h,020h,060h	; 6520  0`@P@T0X0`0T0X `
	defb 020h,058h,020h,060h,020h,058h,020h,060h,020h,060h,020h,060h,010h,058h,010h,060h	; 6530   X ` X ` ` `.X.`
	defb 010h,054h,010h,058h,010h,060h,010h,058h,010h,060h,010h,058h,010h,060h,010h,060h	; 6540  .T.X.`.X.`.X.`.`
	defb 010h,060h,010h,058h,010h,060h,010h,054h,010h,058h,010h,060h,010h,058h,0e0h,003h	; 6550  .`.X.`.T.X.`.X..
	defb 0ffh,0feh,002h,0f8h,002h,0e2h,001h,060h,050h,060h,054h,060h,058h,060h,060h,040h	; 6560  .......`P`T`X``@
	defb 054h,040h,058h,040h,060h,060h,050h,060h,054h,040h,058h,040h,060h,040h,054h,030h	; 6570  T@X@``P`T@X@`@T0
	defb 058h,030h,060h,030h,058h,020h,060h,020h,058h,020h,060h,010h,060h,010h,060h,010h	; 6580  X0`0X ` X `.`.`.
	defb 058h,010h,060h,010h,054h,010h,058h,010h,060h,010h,058h,0f8h,015h,010h,060h,010h	; 6590  X.`.T.X.`.X...`.
	defb 058h,010h,060h,010h,060h,010h,060h,000h,058h,000h,060h,000h,054h,000h,058h,000h	; 65a0  X.`.`.`.X.`.T.X.
	defb 060h,000h,058h,000h,060h,000h,058h,0ffh,0feh,002h,0e2h,001h,050h,051h,050h,055h	; 65b0  `.X.`.X.....PQPU
	defb 0fbh,008h,0bch,065h,040h,051h,040h,055h,0fbh,002h,0c4h,065h,030h,051h,030h,055h	; 65c0  ...e@Q@U...e0Q0U
	defb 0fbh,002h,0cch,065h,020h,051h,020h,055h,0fbh,00ah,0d4h,065h,0ffh,0feh,002h,0f8h	; 65d0  ...e Q U...e....
	defb 056h,0e2h,001h,060h,051h,060h,057h,0fbh,008h,0e3h,065h,050h,051h,050h,057h,0fbh	; 65e0  V..`Q`W...ePQPW.
	defb 002h,0ebh,065h,040h,051h,040h,057h,0fbh,002h,0f3h,065h,030h,051h,030h,057h,0fbh	; 65f0  ..e@Q@W...e0Q0W.
	defb 002h,0fbh,065h,020h,051h,020h,057h,0fbh,002h,003h,066h,010h,051h,010h,057h,0fbh	; 6600  ..e Q W...f.Q.W.
	defb 002h,00bh,066h,000h,051h,000h,057h,0fbh,004h,013h,066h,0ffh,0feh,002h,0e2h,001h	; 6610  ..f.Q.W...f.....
	defb 090h,040h,090h,058h,090h,078h,090h,0a0h,090h,008h,070h,018h,070h,038h,070h,060h	; 6620  .@.X.x....p.p8p`
	defb 070h,008h,050h,020h,050h,048h,050h,020h,030h,048h,0e0h,006h,0ffh,0feh,002h,0f8h	; 6630  p.P PHP 0H......
	defb 015h,0e2h,001h,0b0h,040h,0b0h,058h,0a0h,078h,0a0h,0a0h,030h,058h,050h,040h,050h	; 6640  ....@.X.x..0XP@P
	defb 058h,050h,078h,050h,0a0h,020h,058h,020h,040h,010h,058h,010h,078h,010h,0a0h,000h	; 6650  XPxP. X @.X.x...
	defb 058h,000h,040h,000h,058h,000h,078h,000h,0a0h,0ffh,0feh,002h,0e0h,001h,0e2h,001h	; 6660  X.@.X.x.........
	defb 040h,090h,040h,0e0h,042h,040h,041h,0e0h,042h,0e0h,044h,0e0h,042h,0e0h,041h,0e0h	; 6670  @.@.B@A.B.D.B.A.
	defb 040h,0e0h,040h,0c0h,040h,0a0h,040h,080h,010h,060h,012h,0e0h,011h,0e0h,010h,0e0h	; 6680  @.@.@.@..`......
	defb 010h,0c0h,0e0h,001h,0ffh,0feh,002h,0f8h,005h,0e2h,001h,0c0h,090h,0c0h,0e0h,0b2h	; 6690  ................
	defb 040h,0b1h,0e0h,0b2h,0e0h,0b4h,0e0h,0b2h,0e0h,0a1h,0e0h,0a0h,0e0h,0a0h,0c0h,0a0h	; 66a0  @...............
	defb 0a0h,0a0h,080h,010h,060h,012h,0e0h,001h,0e0h,000h,0e0h,000h,0c0h,000h,0a0h,000h	; 66b0  ....`...........
	defb 080h,0ffh,0feh,002h,0e2h,001h,060h,020h,060h,040h,060h,080h,061h,000h,062h,000h	; 66c0  ......` `@`.a.b.
	defb 063h,000h,070h,040h,060h,020h,060h,01fh,0e2h,002h,050h,01eh,040h,01dh,030h,01ch	; 66d0  c.p@` `...P.@.0.
	defb 020h,01bh,010h,01ah,000h,019h,0ffh,0feh,002h,0f8h,002h,0e2h,001h,070h,040h,060h	; 66e0   ............p@`
	defb 080h,061h,000h,062h,000h,064h,000h,068h,000h,050h,020h,040h,01eh,030h,01dh,020h	; 66f0  .a.b.d.h.P @.0.
	defb 01ch,020h,01bh,010h,01ah,000h,019h,0e0h,008h,0ffh,0feh,002h,0e0h,001h,0e2h,001h	; 6700  . ..............
	defb 070h,040h,060h,050h,060h,070h,060h,0a0h,060h,0c0h,050h,040h,050h,058h,050h,070h	; 6710  p@`P`p`.`.P@PXPp
	defb 040h,030h,030h,050h,030h,060h,020h,070h,020h,0a0h,010h,040h,010h,050h,010h,070h	; 6720  @00P0` p ..@.P.p
	defb 010h,030h,010h,040h,010h,070h,010h,0a0h,010h,030h,000h,040h,000h,050h,000h,070h	; 6730  .0.@.p...0.@.P.p
	defb 000h,030h,000h,040h,000h,030h,0ffh,0feh,002h,0f8h,015h,0e2h,001h,0a0h,040h,0a0h	; 6740  .0.@.0........@.
	defb 050h,0a0h,070h,0a0h,0a0h,0a0h,0c0h,090h,040h,090h,058h,090h,070h,080h,030h,080h	; 6750  P.p.....@.X.p.0.
	defb 050h,070h,060h,020h,070h,020h,0a0h,010h,040h,010h,050h,010h,070h,010h,030h,010h	; 6760  Pp` p ..@.P.p.0.
	defb 040h,010h,070h,010h,0a0h,010h,030h,000h,040h,000h,050h,000h,070h,000h,030h,000h	; 6770  @.p...0.@.P.p.0.
	defb 040h,000h,030h,0ffh,0feh,002h,0e0h,002h,0e2h,001h,070h,060h,070h,080h,070h,0c0h	; 6780  @.0.......p`p.p.
	defb 071h,000h,071h,040h,071h,080h,071h,040h,071h,000h,070h,0c0h,070h,080h,070h,060h	; 6790  q.q@q.q@q.p.p.p`
	defb 060h,080h,060h,0c0h,051h,000h,051h,040h,041h,080h,041h,040h,031h,000h,030h,0c0h	; 67a0  `.`.Q.Q@A.A@1.0.
	defb 030h,0c0h,020h,080h,020h,060h,010h,060h,010h,080h,010h,0c0h,011h,0c0h,011h,040h	; 67b0  0. . `.`.......@
	defb 011h,080h,011h,040h,011h,000h,010h,0c0h,010h,0c0h,010h,080h,010h,060h,0ffh,0feh	; 67c0  ...@.........`..
	defb 002h,0f8h,024h,0e2h,001h,0c0h,060h,0c0h,080h,0c0h,0c0h,0c1h,000h,0c1h,040h,0c1h	; 67d0  ..$...`.......@.
	defb 080h,0c1h,040h,0c1h,000h,0c0h,0c0h,0c0h,080h,0c0h,060h,0b0h,080h,0a0h,0c0h,091h	; 67e0  ..@.......`.....
	defb 000h,081h,040h,081h,080h,081h,040h,081h,000h,080h,0c0h,070h,0c0h,060h,080h,050h	; 67f0  ..@...@....p.`.P
	defb 060h,010h,060h,010h,080h,010h,0c0h,011h,0c0h,011h,040h,011h,080h,011h,040h,011h	; 6800  `.`.......@...@.
	defb 000h,010h,0c0h,010h,0c0h,010h,080h,010h,060h,0e0h,002h,0ffh,0feh,002h,0e0h,001h	; 6810  ........`.......
	defb 0e2h,001h,070h,0c0h,081h,000h,081h,080h,082h,000h,082h,040h,072h,080h,083h,000h	; 6820  ..p........@r...
	defb 072h,000h,073h,080h,074h,000h,073h,000h,074h,080h,064h,0b0h,055h,000h,051h,080h	; 6830  r.s.t.s.t.d.U.Q.
	defb 051h,040h,051h,000h,040h,0c0h,040h,080h,030h,070h,030h,060h,021h,000h,020h,0c0h	; 6840  Q@Q.@.@.0p0`!. .
	defb 020h,080h,020h,070h,020h,060h,020h,080h,020h,070h,010h,060h,011h,000h,010h,0c0h	; 6850   . p ` . p.`....
	defb 000h,080h,000h,070h,000h,060h,0ffh,0feh,002h,0f8h,046h,0e2h,001h,090h,0c0h,0a1h	; 6860  ...p.`....F.....
	defb 000h,091h,080h,092h,000h,092h,040h,082h,080h,093h,000h,082h,000h,083h,080h,084h	; 6870  ......@.........
	defb 000h,083h,000h,084h,080h,074h,0b0h,065h,000h,0f8h,023h,051h,080h,051h,040h,051h	; 6880  .....t.e..#Q.Q@Q
	defb 000h,040h,0c0h,040h,080h,030h,070h,030h,060h,021h,000h,020h,0c0h,020h,080h,020h	; 6890  .@.@.0p0`!. . .
	defb 070h,020h,060h,020h,080h,020h,070h,010h,060h,011h,000h,010h,0c0h,000h,080h,000h	; 68a0  p ` . p.`.......
	defb 070h,000h,060h,0ffh,0feh,002h,0e0h,003h,0e2h,001h,060h,0e2h,070h,0aah,070h,08fh	; 68b0  p.`.......`.p.p.
	defb 070h,086h,0fbh,004h,0beh,068h,070h,08fh,070h,086h,0fbh,002h,0c6h,068h,080h,071h	; 68c0  p....hp.p....h.q
	defb 080h,055h,080h,047h,080h,042h,0fbh,004h,0d2h,068h,050h,047h,050h,042h,0fbh,002h	; 68d0  .U.G.B...hPGPB..
	defb 0dah,068h,040h,047h,040h,042h,030h,047h,030h,042h,020h,047h,020h,042h,020h,047h	; 68e0  .h@G@B0G0B G B G
	defb 020h,042h,010h,047h,000h,042h,000h,047h,000h,042h,0ffh,0feh,002h,0f8h,045h,0e2h	; 68f0   B.G.B.G.B....E.
	defb 001h,090h,0e2h,0a0h,0aah,0a0h,08fh,0a0h,086h,0fbh,004h,005h,069h,0a0h,08fh,0a0h	; 6900  ............i...
	defb 086h,0fbh,002h,00dh,069h,0b0h,071h,0b0h,055h,0b0h,047h,0b0h,042h,0fbh,004h,019h	; 6910  ....i.q.U.G.B...
	defb 069h,080h,047h,080h,042h,0fbh,002h,021h,069h,060h,047h,060h,042h,050h,047h,050h	; 6920  i.G.B..!i`G`BPGP
	defb 042h,040h,047h,040h,042h,030h,047h,030h,042h,000h,047h,000h,042h,000h,047h,000h	; 6930  B@G@B0G0B.G.B.G.
	defb 042h,0e0h,003h,0ffh,0feh,002h,0e0h,001h,0e2h,001h,080h,082h,080h,08eh,080h,082h	; 6940  B...............
	defb 080h,08eh,080h,082h,080h,08eh,0e2h,001h,080h,08ch,080h,084h,080h,08ch,080h,080h	; 6950  ................
	defb 080h,088h,080h,080h,080h,078h,080h,088h,080h,078h,080h,070h,080h,078h,080h,070h	; 6960  .....x...x.p.x.p
	defb 070h,068h,070h,070h,060h,068h,060h,060h,050h,068h,040h,05ch,010h,070h,010h,068h	; 6970  phpp`h``Ph@\.p.h
	defb 010h,060h,010h,068h,010h,05ch,0e0h,005h,0ffh,0feh,002h,0f8h,01dh,0e2h,002h,0c0h	; 6980  .`.h.\..........
	defb 082h,0c0h,08eh,0c0h,082h,0c0h,08eh,0c0h,082h,0c0h,08eh,0e2h,001h,0c0h,08ch,0c0h	; 6990  ................
	defb 084h,0c0h,08ch,0b0h,080h,0b0h,088h,0b0h,080h,0b0h,078h,0b0h,088h,0a0h,078h,0a0h	; 69a0  ..........x...x.
	defb 070h,0a0h,078h,0a0h,070h,090h,068h,090h,070h,080h,068h,070h,060h,060h,068h,050h	; 69b0  p.x.p.h.p.hp``hP
	defb 05ch,010h,070h,010h,068h,010h,060h,010h,068h,010h,05ch,0ffh,0feh,002h,0e2h,005h	; 69c0  \.p.h.`.h.\.....
	defb 0b0h,054h,0e2h,002h,0b0h,090h,0e2h,005h,0b0h,054h,0e2h,002h,0b0h,090h,0e2h,005h	; 69d0  .T.......T......
	defb 0a0h,054h,0e2h,002h,0a0h,090h,0e2h,005h,090h,054h,0e2h,002h,090h,090h,0e2h,005h	; 69e0  .T.......T......
	defb 080h,054h,0e2h,002h,070h,090h,0e2h,005h,060h,054h,0e2h,002h,050h,090h,0e2h,005h	; 69f0  .T..p...`T..P...
	defb 040h,054h,0e2h,002h,040h,090h,0e2h,005h,030h,054h,0e2h,002h,020h,090h,0e2h,005h	; 6a00  @T..@...0T.. ...
	defb 010h,054h,0e2h,002h,010h,090h,0ffh,0feh,002h,0f8h,002h,0e2h,005h,090h,054h,0e2h	; 6a10  .T............T.
	defb 002h,090h,090h,0e2h,005h,090h,054h,0e2h,002h,090h,090h,0e2h,005h,090h,054h,0e2h	; 6a20  ......T.......T.
	defb 002h,090h,090h,0e2h,005h,080h,054h,0e2h,002h,080h,090h,0e2h,005h,070h,054h,0e2h	; 6a30  ......T......pT.
	defb 002h,060h,090h,0e2h,005h,050h,054h,0e2h,002h,040h,090h,0e2h,005h,030h,054h,0e2h	; 6a40  .`...PT..@...0T.
	defb 002h,020h,090h,0e2h,005h,010h,054h,0e2h,002h,010h,090h,0e2h,005h,010h,054h,0e2h	; 6a50  . ....T.......T.
	defb 002h,010h,090h,0ffh,0feh,002h,0e0h,001h,0eeh,003h,0e2h,001h,0c2h,000h,0c1h,0a0h	; 6a60  ................
	defb 0c1h,040h,0c0h,0e0h,0c0h,080h,0c0h,060h,0c0h,040h,0c0h,020h,0c2h,000h,0c1h,0a0h	; 6a70  .@.....`.@. ....
	defb 0c1h,040h,0c0h,0e0h,0c0h,080h,0c0h,060h,0c0h,040h,0c0h,020h,0b2h,000h,0b1h,0a0h	; 6a80  .@.....`.@. ....
	defb 0b1h,040h,0b0h,0e0h,0b0h,080h,0b0h,060h,0b0h,040h,0b0h,020h,0a2h,000h,0a1h,0a0h	; 6a90  .@.....`.@. ....
	defb 0a1h,040h,0a0h,0e0h,0a0h,080h,0a0h,060h,090h,040h,090h,020h,092h,000h,091h,0a0h	; 6aa0  .@.....`.@. ....
	defb 091h,040h,090h,0e0h,090h,080h,090h,060h,090h,040h,090h,020h,072h,000h,071h,0a0h	; 6ab0  .@.....`.@. r.q.
	defb 071h,040h,070h,0e0h,070h,080h,070h,060h,070h,040h,070h,020h,042h,000h,041h,0a0h	; 6ac0  q@p.p.p`p@p B.A.
	defb 041h,040h,040h,0e0h,040h,080h,040h,060h,040h,040h,040h,020h,022h,000h,021h,0a0h	; 6ad0  A@@.@.@`@@@ ".!.
	defb 021h,040h,020h,0e0h,020h,080h,020h,060h,020h,040h,020h,020h,012h,000h,011h,0a0h	; 6ae0  !@ . . ` @  ....
	defb 011h,040h,010h,0e0h,010h,080h,010h,060h,010h,040h,0ffh,0feh,002h,0f8h,059h,0e2h	; 6af0  .@.....`.@....Y.
	defb 001h,0b2h,000h,0b1h,0a0h,0b1h,040h,0b0h,0e0h,0a0h,080h,0a0h,060h,0a0h,040h,0a0h	; 6b00  ......@.....`.@.
	defb 020h,0a2h,000h,0a1h,0a0h,0a1h,040h,0a0h,0e0h,0a0h,080h,0a0h,060h,0a0h,040h,0a0h	; 6b10   .....@.....`.@.
	defb 020h,092h,000h,091h,0a0h,091h,040h,090h,0e0h,090h,080h,090h,060h,090h,040h,090h	; 6b20   .....@.....`.@.
	defb 020h,082h,000h,081h,0a0h,081h,040h,080h,0e0h,080h,080h,080h,060h,070h,040h,070h	; 6b30   .....@.....`p@p
	defb 020h,072h,000h,071h,0a0h,071h,040h,070h,0e0h,070h,080h,070h,060h,070h,040h,070h	; 6b40   r.q.q@p.p.p`p@p
	defb 020h,062h,000h,061h,0a0h,061h,040h,060h,0e0h,060h,080h,060h,060h,060h,040h,060h	; 6b50   b.a.a@`.`.```@`
	defb 020h,042h,000h,041h,0a0h,041h,040h,040h,0e0h,040h,080h,040h,060h,040h,040h,040h	; 6b60   B.A.A@@.@.@`@@@
	defb 020h,022h,000h,021h,0a0h,021h,040h,020h,0e0h,020h,080h,020h,060h,020h,040h,010h	; 6b70   ".!.!@ . . ` @.
	defb 020h,012h,000h,011h,0a0h,011h,040h,010h,0e0h,000h,080h,000h,060h,000h,040h,0e0h	; 6b80   .....@.....`.@.
	defb 001h,0ffh,0feh,002h,0e0h,001h,0e2h,001h,0a0h,020h,0a0h,0a0h,0b1h,010h,0b1h,070h	; 6b90  ......... .....p
	defb 0b1h,0c0h,0a2h,000h,092h,030h,092h,050h,092h,060h,080h,060h,080h,0a0h,081h,010h	; 6ba0  .....0.P.`.`....
	defb 081h,070h,081h,0c0h,082h,000h,082h,030h,082h,050h,082h,060h,070h,060h,070h,0a0h	; 6bb0  .p.....0.P.`p`p.
	defb 071h,010h,071h,070h,071h,0c0h,072h,000h,072h,030h,072h,050h,072h,060h,060h,060h	; 6bc0  q.qpq.r.r0rPr```
	defb 060h,0a0h,061h,010h,061h,070h,061h,0c0h,062h,000h,062h,030h,062h,050h,062h,060h	; 6bd0  `.a.apa.b.b0bPb`
	defb 050h,060h,050h,0a0h,051h,010h,051h,070h,051h,0c0h,052h,000h,052h,030h,052h,050h	; 6be0  P`P.Q.QpQ.R.R0RP
	defb 052h,060h,020h,060h,030h,0a0h,031h,010h,031h,070h,031h,0c0h,032h,000h,032h,030h	; 6bf0  R` `0.1.1p1.2.20
	defb 032h,050h,032h,060h,010h,060h,010h,0a0h,011h,010h,011h,070h,011h,0c0h,012h,000h	; 6c00  2P2`.`.....p....
	defb 012h,030h,012h,050h,012h,060h,000h,060h,000h,0a0h,001h,010h,001h,070h,001h,0c0h	; 6c10  .0.P.`.`.....p..
	defb 002h,000h,002h,030h,002h,050h,002h,060h,0ffh,0feh,002h,0e2h,001h,0f8h,022h,090h	; 6c20  ...0.P.`......".
	defb 000h,0c0h,0a0h,0c1h,010h,0c1h,070h,0c1h,0c0h,0c2h,000h,0c2h,030h,0c2h,050h,0b2h	; 6c30  ......p.....0.P.
	defb 060h,070h,060h,080h,0a0h,081h,010h,081h,070h,081h,0c0h,082h,000h,082h,030h,082h	; 6c40  `p`.....p.....0.
	defb 050h,082h,060h,050h,060h,060h,0a0h,061h,010h,061h,070h,061h,0c0h,062h,000h,062h	; 6c50  P.`P``.a.apa.b.b
	defb 030h,062h,050h,062h,060h,060h,060h,060h,0a0h,061h,010h,061h,070h,061h,0c0h,062h	; 6c60  0bPb````.a.apa.b
	defb 000h,062h,030h,062h,050h,062h,060h,040h,060h,050h,0a0h,051h,010h,051h,070h,051h	; 6c70  .b0bPb`@`P.Q.QpQ
	defb 0c0h,052h,000h,052h,030h,052h,050h,052h,060h,020h,060h,030h,0a0h,031h,010h,031h	; 6c80  .R.R0RPR` `0.1.1
	defb 070h,031h,0c0h,032h,000h,032h,030h,032h,050h,032h,060h,010h,060h,010h,0a0h,011h	; 6c90  p1.2.202P2`.`...
	defb 010h,011h,070h,011h,0c0h,012h,000h,012h,030h,012h,050h,012h,060h,000h,060h,000h	; 6ca0  ..p.....0.P.`.`.
	defb 0a0h,001h,010h,001h,070h,001h,0c0h,002h,000h,002h,030h,002h,050h,002h,060h,0e0h	; 6cb0  ....p.....0.P.`.
	defb 001h,0ffh,0feh,002h,0e2h,005h,0a0h,0ddh,090h,01dh,090h,0ddh,090h,01dh,080h,0ddh	; 6cc0  ................
	defb 080h,01dh,070h,0ddh,070h,01dh,060h,0ddh,050h,01dh,040h,0ddh,030h,01dh,020h,0ddh	; 6cd0  ..p.p.`.P.@.0. .
	defb 010h,01dh,010h,0ddh,010h,01dh,0ffh,0feh,002h,0f8h,00dh,0e2h,005h,0c0h,0ddh,000h	; 6ce0  ................
	defb 0ddh,0b0h,0ddh,000h,0ddh,0a0h,0ddh,000h,0ddh,080h,0ddh,000h,0ddh,060h,0ddh,000h	; 6cf0  .............`..
	defb 0ddh,040h,0ddh,000h,0ddh,020h,0ddh,000h,000h,010h,0ddh,0e0h,005h,0ffh,0feh,002h	; 6d00  .@... ..........
	defb 0e3h,001h,0e4h,018h,0c1h,000h,0c2h,000h,0c3h,000h,0b4h,000h,0b5h,000h,0b6h,000h	; 6d10  ................
	defb 0a7h,000h,098h,000h,0e3h,001h,0e4h,01fh,0c6h,000h,0c2h,080h,0c3h,000h,0b3h,080h	; 6d20  ................
	defb 0b4h,000h,0b4h,080h,0a5h,000h,0a5h,080h,0e3h,006h,0e4h,01fh,0c3h,000h,0c3h,040h	; 6d30  ...............@
	defb 0b3h,080h,0b3h,0c0h,0a4h,000h,094h,040h,094h,080h,084h,0c0h,075h,000h,065h,040h	; 6d40  .......@....u.e@
	defb 055h,080h,045h,0c0h,036h,000h,0ffh,0feh,002h,0f8h,022h,0e2h,001h,0c2h,020h,0c2h	; 6d50  U.E.6....."... .
	defb 0a0h,0c3h,010h,0c3h,070h,0c3h,0c0h,0c4h,000h,0c4h,030h,0c4h,050h,0b4h,060h,0b2h	; 6d60  ....p.....0.P.`.
	defb 060h,0b2h,0a0h,0b3h,010h,0b3h,070h,0b3h,0c0h,0b4h,000h,0b4h,030h,0b4h,050h,0a4h	; 6d70  `.....p.....0.P.
	defb 060h,092h,060h,082h,0a0h,083h,010h,083h,070h,083h,0c0h,084h,000h,074h,030h,064h	; 6d80  `.`.....p....t0d
	defb 050h,054h,060h,062h,060h,082h,0a0h,083h,010h,083h,070h,083h,0c0h,084h,000h,084h	; 6d90  PT`b`.....p.....
	defb 030h,074h,050h,074h,060h,072h,060h,062h,0a0h,063h,010h,063h,070h,053h,0c0h,044h	; 6da0  0tPt`r`b.c.cpS.D
	defb 000h,034h,030h,024h,050h,024h,060h,012h,060h,012h,0a0h,013h,010h,013h,070h,013h	; 6db0  .40$P$`.`.....p.
	defb 0c0h,014h,000h,014h,030h,014h,050h,014h,060h,0e0h,028h,0ffh,0feh,002h,0eeh,003h	; 6dc0  ....0.P.`.(.....
	defb 0e2h,001h,090h,080h,091h,000h,081h,080h,082h,000h,072h,080h,073h,000h,081h,080h	; 6dd0  ..........r.s...
	defb 081h,040h,071h,000h,060h,0c0h,040h,080h,020h,060h,011h,080h,011h,040h,011h,000h	; 6de0  .@q.`.@. `...@..
	defb 000h,0c0h,000h,080h,000h,060h,000h,060h,001h,080h,001h,040h,001h,000h,000h,0c0h	; 6df0  .....`.`...@....
	defb 000h,080h,0e0h,001h,0ffh,0feh,002h,0f8h,057h,0e2h,001h,0a0h,080h,091h,000h,0f8h	; 6e00  ........W.......
	defb 017h,0a1h,080h,0a2h,000h,092h,080h,093h,000h,0a1h,080h,091h,040h,081h,000h,060h	; 6e10  ............@..`
	defb 0c0h,040h,080h,020h,060h,011h,080h,011h,040h,011h,000h,000h,0c0h,000h,080h,000h	; 6e20  .@. `...@.......
	defb 060h,000h,060h,001h,080h,001h,040h,001h,000h,000h,0c0h,000h,080h,000h,060h,0ffh	; 6e30  `.`...@.......`.
	defb 0feh,002h,0e2h,001h,0a0h,020h,0a0h,0a0h,0a1h,010h,0a1h,070h,0a1h,0c0h,0a2h,000h	; 6e40  ..... .....p....
	defb 0a2h,030h,0a2h,050h,0a2h,060h,0e3h,002h,0e4h,01dh,0a2h,080h,0a2h,080h,0a4h,080h	; 6e50  .0.P.`..........
	defb 0e3h,001h,0e4h,01fh,0b2h,080h,0a3h,080h,0a4h,080h,095h,000h,0e3h,006h,0e4h,01fh	; 6e60  ................
	defb 0a3h,000h,093h,040h,073h,080h,063h,0c0h,054h,000h,044h,040h,034h,080h,034h,0c0h	; 6e70  ...@s.c.T.D@4.4.
	defb 035h,000h,025h,0c0h,016h,000h,006h,040h,0ffh,0feh,002h,0f8h,022h,0e2h,001h,0b1h	; 6e80  5.%....@...."...
	defb 020h,0b1h,0a0h,0b2h,010h,0b2h,070h,0a2h,0c0h,0a3h,000h,0a3h,030h,093h,050h,0a3h	; 6e90   .....p.....0.P.
	defb 060h,0f8h,028h,0e2h,001h,0c2h,080h,0c3h,080h,0c4h,080h,0b5h,000h,0a5h,080h,0a6h	; 6ea0  `.(.............
	defb 000h,0f8h,022h,0a3h,000h,0b3h,080h,0b4h,080h,0b5h,000h,0e2h,002h,0a3h,0b0h,0b4h	; 6eb0  ..".............
	defb 000h,0b4h,020h,0a4h,040h,084h,080h,074h,0c0h,065h,000h,065h,025h,055h,050h,045h	; 6ec0  .. .@..t.e.e%UPE
	defb 090h,035h,0c0h,036h,000h,036h,040h,036h,080h,026h,0c0h,027h,000h,027h,040h,027h	; 6ed0  .5.6.6@6.&.'.'@'
	defb 080h,017h,0c0h,008h,000h,008h,040h,008h,080h,008h,0c0h,009h,000h,009h,080h,00ah	; 6ee0  ......@.........
	defb 000h,0e0h,014h,0ffh,0feh,002h,0e3h,001h,0e4h,015h,0b0h,020h,0b1h,000h,091h,080h	; 6ef0  ........... ....
	defb 082h,000h,0e4h,01fh,0b0h,025h,0b0h,01ah,0b0h,015h,0a0h,010h,0a0h,02ah,090h,020h	; 6f00  .....%.......*.
	defb 090h,010h,080h,00ah,080h,025h,070h,01ah,070h,015h,060h,010h,060h,02ah,060h,020h	; 6f10  .....%p.p.`.`*`
	defb 050h,010h,050h,00ah,040h,025h,040h,01ah,030h,015h,030h,010h,030h,02ah,020h,020h	; 6f20  P.P.@%@.0.0.0*
	defb 020h,010h,020h,00ah,010h,025h,010h,01ah,0ffh,0feh,002h,0f8h,059h,0e2h,001h,0a0h	; 6f30   . ..%......Y...
	defb 040h,0a0h,050h,0a0h,070h,0a0h,0a0h,0a0h,040h,0a0h,050h,0a0h,070h,090h,030h,090h	; 6f40  @.P.p...@.P.p.0.
	defb 040h,080h,030h,040h,070h,040h,0a0h,040h,040h,040h,050h,040h,070h,040h,030h,030h	; 6f50  @.0@p@.@@@P@p@00
	defb 040h,030h,030h,010h,070h,010h,0a0h,010h,040h,010h,050h,010h,070h,000h,030h,000h	; 6f60  @00.p...@.P.p.0.
	defb 040h,000h,030h,0e0h,004h,0ffh,0feh,002h,0e0h,003h,0eeh,003h,0e3h,001h,0e4h,01fh	; 6f70  @.0.............
	defb 056h,090h,065h,0fbh,0e4h,01bh,085h,07fh,085h,010h,084h,0aeh,084h,059h,084h,00ch	; 6f80  V.e..........Y..
	defb 065h,090h,065h,017h,064h,0b5h,0e4h,01fh,064h,05fh,064h,014h,063h,0d2h,053h,0dah	; 6f90  e.e.d...d_d.c.S.
	defb 013h,0dah,065h,0b8h,075h,041h,0e4h,01bh,084h,0d9h,084h,07eh,084h,02fh,083h,0eah	; 6fa0  ..e.uA.....~./..
	defb 064h,0d8h,064h,07dh,064h,02eh,063h,0e9h,063h,0ach,063h,077h,013h,077h,065h,0d0h	; 6fb0  d.d}d.c.c.cw.we.
	defb 075h,056h,084h,0ech,084h,03eh,073h,0a7h,073h,0d9h,064h,0d0h,064h,076h,064h,028h	; 6fc0  uV...>s.s.d.dvd(
	defb 063h,0e3h,063h,0a7h,063h,073h,053h,045h,043h,045h,044h,0d0h,044h,076h,044h,028h	; 6fd0  c.c.csSECED.DvD(
	defb 043h,0e3h,043h,0a7h,043h,073h,033h,045h,023h,045h,024h,0d0h,014h,076h,014h,028h	; 6fe0  C.C.Cs3E#E$..v.(
	defb 003h,0e3h,0ffh,0feh,002h,0f8h,022h,0e2h,001h,095h,090h,0a4h,0fbh,0a4h,07fh,0a4h	; 6ff0  ......".........
	defb 010h,0a3h,0aeh,0a3h,059h,0a3h,00ch,064h,090h,064h,017h,063h,0b5h,063h,05fh,063h	; 7000  ....Y..d.d.c.c_c
	defb 014h,062h,0d2h,062h,0dah,012h,0dah,0b4h,0b8h,0b4h,041h,0b3h,0d9h,0b3h,07eh,0b3h	; 7010  .b.b......A...~.
	defb 02fh,0b2h,0eah,063h,0d8h,063h,07dh,063h,02eh,062h,0e9h,062h,0ach,062h,077h,012h	; 7020  /..c.c}c.b.b.bw.
	defb 077h,0a4h,0d0h,0b4h,056h,0b3h,0ech,0b3h,03eh,0b2h,0f7h,0a2h,0d9h,063h,0d0h,063h	; 7030  w...V...>....c.c
	defb 076h,063h,028h,062h,0e3h,062h,0a7h,062h,073h,062h,045h,012h,045h,023h,0d0h,023h	; 7040  vc(b.b.bsbE.E#.#
	defb 076h,023h,028h,022h,0e3h,022h,0a7h,022h,073h,022h,045h,002h,045h,003h,0d0h,003h	; 7050  v#("."."s"E.E...
	defb 076h,003h,028h,002h,0e3h,002h,0a7h,003h,073h,002h,045h,0ffh,0ffh,0feh,002h,0e0h	; 7060  v.(.....s.E.....
	defb 004h,0f9h,053h,074h,0e0h,00ch,0ffh,0feh,002h,0e0h,001h,0e3h,001h,0e4h,010h,081h	; 7070  ..St............
	defb 080h,081h,0e0h,082h,040h,0e4h,01fh,082h,0a0h,083h,000h,083h,060h,081h,0c0h,081h	; 7080  ....@.......`...
	defb 0e0h,082h,000h,082h,020h,082h,040h,082h,060h,082h,080h,082h,0a0h,082h,0c0h,082h	; 7090  .... .@.`.......
	defb 0e0h,083h,000h,071h,0c0h,072h,020h,072h,080h,072h,0e0h,073h,040h,073h,0a0h,071h	; 70a0  ...q.r r.r.s@s.q
	defb 050h,071h,0b0h,072h,000h,072h,050h,072h,0b0h,073h,000h,073h,050h,073h,0b0h,074h	; 70b0  Pq.r.rPr.s.sPs.t
	defb 000h,074h,050h,074h,0b0h,075h,000h,075h,0b0h,066h,000h,061h,050h,061h,0b0h,052h	; 70c0  .tPt.u.u.f.aPa.R
	defb 000h,052h,050h,052h,0b0h,053h,000h,053h,050h,053h,0b0h,054h,000h,054h,050h,054h	; 70d0  .RPR.S.SPS.T.TPT
	defb 0b0h,055h,000h,055h,0b0h,056h,000h,041h,050h,031h,0b0h,032h,000h,032h,050h,032h	; 70e0  .U.U.V.AP1.2.2P2
	defb 0b0h,033h,000h,033h,050h,033h,0b0h,034h,000h,034h,050h,034h,0b0h,035h,000h,035h	; 70f0  .3.3P3.4.4P4.5.5
	defb 0b0h,036h,000h,0e0h,04eh,0ffh,0feh,002h,0e0h,002h,0f9h,053h,074h,0e0h,00eh,0ffh	; 7100  .6..N......St...
	defb 0feh,002h,0f8h,022h,0e2h,001h,0b1h,080h,0b1h,0e0h,0b2h,040h,0b2h,0a0h,0b3h,000h	; 7110  ...".......@....
	defb 0b3h,060h,0c1h,0c0h,0c1h,0e0h,0c2h,000h,0c2h,020h,0c2h,040h,0c2h,060h,0c2h,080h	; 7120  .`....... .@.`..
	defb 0c2h,0a0h,0c2h,0c0h,0c2h,0e0h,0c3h,000h,0b1h,0c0h,0b2h,020h,0a2h,080h,0a2h,0e0h	; 7130  ........... ....
	defb 093h,040h,093h,0a0h,0a1h,050h,0a1h,0b0h,0a2h,000h,0a2h,050h,0a2h,0b0h,0a3h,000h	; 7140  .@...P.....P....
	defb 0a3h,050h,0a3h,0b0h,0a4h,000h,0a4h,050h,0a4h,0b0h,0a5h,000h,0a5h,0b0h,086h,000h	; 7150  .P.....P........
	defb 081h,050h,081h,0b0h,082h,000h,082h,050h,082h,0b0h,083h,000h,083h,050h,083h,0b0h	; 7160  .P.....P.....P..
	defb 084h,000h,084h,050h,084h,0b0h,085h,000h,075h,0b0h,066h,000h,061h,050h,061h,0b0h	; 7170  ...P....u.f.aPa.
	defb 062h,000h,062h,050h,062h,0b0h,063h,000h,063h,050h,063h,0b0h,064h,000h,064h,050h	; 7180  b.bPb.c.cPc.d.dP
	defb 064h,0b0h,065h,000h,065h,0b0h,066h,000h,041h,050h,041h,0b0h,042h,000h,042h,050h	; 7190  d.e.e.f.APA.B.BP
	defb 042h,0b0h,043h,000h,043h,050h,043h,0b0h,044h,000h,044h,050h,044h,0b0h,045h,000h	; 71a0  B.C.CPC.D.DPD.E.
	defb 045h,0b0h,046h,000h,031h,050h,031h,0b0h,032h,000h,032h,050h,032h,0b0h,033h,000h	; 71b0  E.F.1P1.2.2P2.3.
	defb 033h,050h,033h,0b0h,034h,000h,034h,050h,034h,0b0h,035h,000h,035h,0b0h,036h,000h	; 71c0  3P3.4.4P4.5.5.6.
	defb 021h,050h,021h,0b0h,022h,000h,022h,050h,022h,0b0h,023h,000h,023h,050h,023h,0b0h	; 71d0  !P!."."P".#.#P#.
	defb 024h,000h,024h,050h,024h,0b0h,021h,050h,021h,0b0h,022h,000h,022h,050h,022h,0b0h	; 71e0  $.$P$.!P!."."P".
	defb 023h,000h,023h,050h,023h,0b0h,024h,000h,011h,050h,011h,0b0h,012h,000h,012h,050h	; 71f0  #.#P#.$..P.....P
	defb 012h,0b0h,013h,000h,013h,050h,013h,0b0h,014h,000h,014h,050h,014h,0b0h,015h,000h	; 7200  .....P.....P....
	defb 015h,0b0h,016h,000h,001h,050h,001h,0b0h,002h,000h,002h,050h,002h,0b0h,003h,000h	; 7210  .....P.....P....
	defb 003h,050h,003h,0b0h,004h,000h,004h,050h,004h,0b0h,005h,000h,005h,0b0h,006h,000h	; 7220  .P.....P........
	defb 0e0h,003h,0ffh,0feh,002h,0f8h,022h,0e2h,002h,090h,000h,090h,0f0h,090h,000h,0a0h	; 7230  ......".........
	defb 010h,0a0h,030h,0a0h,060h,0a0h,0a0h,0a0h,0f0h,0a0h,000h,070h,0f0h,0b0h,000h,0b0h	; 7240  ..0.`......p....
	defb 010h,0a0h,030h,0a0h,060h,0a0h,0a0h,0a0h,0f0h,0a0h,000h,0a0h,0f0h,0a0h,000h,0a0h	; 7250  ..0.`...........
	defb 010h,0a0h,030h,0a0h,060h,0a0h,0a0h,090h,0f0h,080h,000h,080h,0f0h,080h,000h,080h	; 7260  ..0.`...........
	defb 010h,070h,030h,070h,060h,060h,0a0h,060h,0f0h,050h,000h,050h,0f0h,050h,000h,050h	; 7270  .p0p``.`.P.P.P.P
	defb 010h,050h,030h,040h,060h,040h,0a0h,030h,0f0h,030h,000h,030h,0f0h,030h,000h,030h	; 7280  .P0@`@.0.0.0.0.0
	defb 010h,020h,030h,020h,060h,020h,0a0h,020h,0f0h,020h,000h,020h,0f0h,010h,000h,010h	; 7290  . 0 ` . . . ....
	defb 010h,010h,030h,010h,060h,010h,0a0h,010h,0f0h,000h,000h,000h,0f0h,000h,000h,000h	; 72a0  ..0.`...........
	defb 010h,000h,030h,000h,060h,000h,0a0h,000h,0f0h,000h,000h,000h,0f0h,000h,000h,000h	; 72b0  ..0.`...........
	defb 010h,000h,030h,000h,060h,000h,0a0h,000h,0f0h,0ffh,0feh,002h,0f8h,009h,0e2h,001h	; 72c0  ..0.`...........
	defb 0b0h,080h,0b0h,0e0h,0b1h,040h,0b1h,0a0h,0b2h,000h,0b2h,060h,0c0h,0c0h,0c0h,0e0h	; 72d0  .....@.....`....
	defb 0c1h,000h,0c1h,020h,0c1h,040h,0c1h,060h,0c1h,080h,0c1h,0a0h,0c1h,0c0h,0c1h,0e0h	; 72e0  ... .@.`........
	defb 0c2h,000h,0b0h,0c0h,0b1h,020h,0b1h,080h,0b0h,0e0h,0b2h,040h,0b2h,0a0h,0a0h,0c0h	; 72f0  ..... .....@....
	defb 0a0h,0e0h,0a1h,000h,0a1h,020h,0a1h,040h,0a1h,060h,0a1h,080h,0a1h,0a0h,0a1h,0c0h	; 7300  ..... .@.`......
	defb 0a1h,0e0h,0a2h,000h,090h,0c0h,091h,020h,091h,080h,091h,0e0h,092h,040h,092h,0a0h	; 7310  ....... .....@..
	defb 080h,0c0h,080h,0e0h,081h,000h,081h,020h,081h,040h,081h,060h,081h,080h,081h,0a0h	; 7320  ....... .@.`....
	defb 081h,0c0h,081h,0e0h,082h,000h,070h,0c0h,071h,020h,071h,080h,071h,0e0h,072h,040h	; 7330  ......p.q q.q.r@
	defb 072h,0a0h,050h,0c0h,050h,0e0h,051h,000h,051h,020h,051h,040h,051h,060h,051h,080h	; 7340  r.P.P.Q.Q Q@Q`Q.
	defb 051h,000h,051h,020h,051h,040h,051h,060h,051h,080h,051h,0a0h,051h,0c0h,051h,0e0h	; 7350  Q.Q Q@Q`Q.Q.Q.Q.
	defb 052h,000h,022h,060h,0e0h,046h,0ffh,0feh,002h,0f8h,022h,0e2h,001h,0c2h,040h,0c3h	; 7360  R."`.F...."...@.
	defb 040h,0c4h,040h,0b5h,040h,0b6h,040h,0b7h,040h,0b8h,040h,0b8h,080h,0a8h,0f0h,0b2h	; 7370  @.@.@.@.@.@.....
	defb 040h,0a3h,040h,094h,040h,085h,040h,076h,040h,0e0h,002h,0f8h,022h,0e2h,001h,0a2h	; 7380  @.@.@.@v@..."...
	defb 040h,0a3h,040h,0a4h,040h,0a5h,040h,0a6h,040h,0a7h,040h,0a8h,040h,0a8h,080h,0a8h	; 7390  @.@.@.@.@.@.@...
	defb 0f0h,0a9h,050h,082h,040h,083h,040h,084h,040h,085h,040h,086h,040h,087h,040h,088h	; 73a0  ..P.@.@.@.@.@.@.
	defb 040h,088h,080h,088h,0f0h,089h,050h,052h,040h,053h,040h,054h,040h,055h,040h,056h	; 73b0  @.....PR@S@T@U@V
	defb 040h,057h,040h,058h,040h,058h,080h,058h,0f0h,059h,050h,022h,040h,023h,040h,024h	; 73c0  @W@X@X.X.YP"@#@$
	defb 040h,025h,040h,026h,040h,027h,040h,028h,040h,028h,080h,029h,050h,012h,040h,013h	; 73d0  @%@&@'@(@(.)P.@.
	defb 040h,014h,040h,015h,040h,016h,040h,017h,040h,018h,040h,018h,080h,019h,050h,0fbh	; 73e0  @.@.@.@.@.@...P.
	defb 004h,0ddh,073h,0e0h,035h,0ffh,0feh,002h,0f8h,028h,0e2h,001h,0a1h,000h,0a1h,080h	; 73f0  ..s.5....(......
	defb 0a2h,000h,0a2h,080h,0a3h,000h,093h,080h,084h,040h,075h,000h,065h,080h,056h,000h	; 7400  .........@u.e.V.
	defb 046h,030h,046h,060h,046h,040h,0e0h,001h,0e2h,001h,083h,080h,084h,040h,085h,000h	; 7410  F0F`F@.......@..
	defb 085h,080h,086h,000h,066h,030h,0e2h,002h,021h,000h,021h,080h,022h,000h,022h,080h	; 7420  ....f0..!.!.".".
	defb 023h,000h,023h,080h,024h,000h,025h,000h,025h,080h,026h,000h,011h,000h,011h,080h	; 7430  #.#.$.%.%.&.....
	defb 012h,000h,012h,080h,013h,000h,013h,080h,014h,000h,015h,000h,015h,080h,016h,000h	; 7440  ................
	defb 0e0h,054h,0ffh,0feh,002h,0e2h,002h,070h,000h,070h,0f0h,070h,000h,080h,010h,080h	; 7450  .T.....p.p.p....
	defb 030h,080h,060h,080h,0a0h,080h,0f0h,080h,000h,070h,0f0h,090h,000h,090h,010h,080h	; 7460  0.`......p......
	defb 030h,080h,060h,080h,0a0h,080h,0f0h,080h,000h,080h,0f0h,050h,000h,050h,010h,050h	; 7470  0.`........P.P.P
	defb 030h,050h,060h,050h,0a0h,050h,0f0h,050h,000h,050h,0f0h,050h,000h,050h,010h,040h	; 7480  0P`P.P.P.P.P.P.@
	defb 030h,040h,060h,040h,0a0h,040h,0f0h,040h,000h,040h,0f0h,040h,000h,040h,010h,030h	; 7490  0@`@.@.@.@.@.@.0
	defb 030h,030h,060h,030h,0a0h,030h,0f0h,030h,000h,030h,0f0h,020h,000h,020h,010h,020h	; 74a0  00`0.0.0.0. . .
	defb 030h,020h,060h,020h,0a0h,020h,0f0h,010h,000h,010h,0f0h,010h,000h,010h,010h,010h	; 74b0  0 ` . ..........
	defb 030h,010h,060h,010h,0a0h,010h,0f0h,000h,000h,000h,0f0h,000h,000h,000h,010h,000h	; 74c0  0.`.............
	defb 030h,000h,060h,000h,0a0h,000h,0f0h,0fah,0feh,002h,0e0h,001h,0f9h,002h,078h,0e0h	; 74d0  0.`...........x.
	defb 011h,0ffh,0feh,002h,0f9h,002h,078h,0e0h,012h,0ffh,0feh,002h,0e3h,001h,0e4h,009h	; 74e0  ......x.........
	defb 072h,000h,083h,040h,0e4h,01fh,0a3h,080h,0a4h,020h,0a4h,080h,0a4h,0f0h,0a5h,030h	; 74f0  r..@..... .....0
	defb 0a5h,080h,0a5h,0f0h,0a6h,000h,0a2h,000h,0a2h,040h,0a2h,080h,0a2h,0e0h,0a3h,080h	; 7500  .........@......
	defb 0e2h,002h,094h,000h,094h,060h,094h,0a0h,094h,0c0h,091h,000h,081h,040h,082h,020h	; 7510  .....`.......@.
	defb 082h,0e0h,083h,080h,074h,000h,074h,060h,074h,0a0h,071h,000h,061h,040h,062h,020h	; 7520  ....t.t`t.q.a@b
	defb 062h,0e0h,063h,080h,054h,000h,054h,060h,051h,000h,041h,040h,042h,020h,042h,0e0h	; 7530  b.c.T.T`Q.A@B B.
	defb 033h,080h,034h,000h,031h,000h,021h,040h,022h,020h,022h,0e0h,013h,080h,011h,000h	; 7540  3.4.1.!@" ".....
	defb 011h,040h,012h,020h,012h,0e0h,011h,000h,011h,040h,012h,020h,0e0h,011h,0ffh,0feh	; 7550  .@. .....@. ....
	defb 002h,0f8h,028h,0e2h,001h,0b2h,040h,0b3h,040h,0b4h,020h,0b4h,0e0h,0a5h,080h,0a6h	; 7560  ..(...@.@. .....
	defb 000h,0a6h,060h,0a6h,0a0h,0a6h,0c0h,0b2h,0c0h,0b3h,040h,0b4h,020h,0b4h,0e0h,0a5h	; 7570  ..`.......@. ...
	defb 080h,0f8h,028h,0e2h,002h,095h,000h,0b5h,060h,0b5h,0a0h,0b5h,0c0h,0b1h,0c0h,0a2h	; 7580  ..(.....`.......
	defb 040h,0a3h,020h,0a3h,0e0h,094h,080h,095h,000h,095h,060h,085h,0a0h,081h,0c0h,082h	; 7590  @. .......`.....
	defb 040h,073h,020h,073h,0e0h,074h,080h,065h,000h,065h,060h,061h,0c0h,052h,040h,053h	; 75a0  @s s.t.e.e`a.R@S
	defb 020h,053h,0e0h,044h,080h,045h,000h,041h,0c0h,032h,040h,033h,020h,033h,0e0h,024h	; 75b0   S.D.E.A.2@3 3.$
	defb 080h,015h,000h,011h,0c0h,012h,040h,013h,020h,013h,0e0h,004h,080h,005h,000h,001h	; 75c0  ......@. .......
	defb 0c0h,002h,040h,003h,020h,003h,0e0h,004h,080h,001h,0c0h,002h,040h,003h,020h,003h	; 75d0  ..@. .......@. .
	defb 0e0h,0ffh,0feh,002h,0f8h,022h,0e2h,001h,0b0h,020h,0b0h,0a0h,0b1h,010h,0b1h,070h	; 75e0  ....."... .....p
	defb 0a1h,0c0h,0a2h,000h,092h,030h,092h,050h,0a2h,060h,0b0h,060h,0b0h,0a0h,0b1h,010h	; 75f0  .....0.P.`.`....
	defb 0b1h,070h,0a1h,0c0h,0e2h,002h,0a2h,000h,0a2h,030h,0a2h,050h,0a2h,060h,0a0h,060h	; 7600  .p.......0.P.`.`
	defb 090h,0a0h,091h,010h,091h,070h,091h,0c0h,082h,000h,072h,030h,062h,050h,040h,060h	; 7610  .....p....r0bP@`
	defb 040h,0a0h,041h,010h,041h,070h,031h,0c0h,032h,000h,032h,030h,020h,060h,020h,0a0h	; 7620  @.A.Ap1.2.20 ` .
	defb 021h,010h,021h,070h,021h,0c0h,022h,000h,022h,030h,010h,060h,010h,0a0h,011h,010h	; 7630  !.!p!."."0.`....
	defb 011h,070h,011h,0c0h,012h,000h,002h,030h,000h,060h,000h,0a0h,001h,010h,001h,070h	; 7640  .p.....0.`.....p
	defb 001h,0c0h,002h,000h,0f8h,002h,000h,060h,000h,0a0h,001h,010h,001h,070h,001h,0c0h	; 7650  .......`.....p..
	defb 0e0h,004h,0ffh,0feh,002h,0f8h,05ch,0e2h,001h,0b3h,040h,0b4h,040h,0b5h,040h,0b6h	; 7660  ......\...@.@.@.
	defb 040h,0b7h,040h,0b8h,040h,0b9h,040h,0b9h,080h,0a9h,0f0h,0b3h,040h,0a4h,040h,095h	; 7670  @.@.@.@.....@.@.
	defb 040h,086h,040h,077h,040h,0e0h,002h,0f8h,026h,0e2h,001h,0a3h,040h,0a4h,040h,0a5h	; 7680  @.@w@...&...@.@.
	defb 040h,0a6h,040h,0a7h,040h,0a8h,040h,0a9h,040h,0a9h,080h,0a9h,0f0h,0aah,050h,083h	; 7690  @.@.@.@.@.....P.
	defb 040h,084h,040h,085h,040h,086h,040h,087h,040h,088h,040h,089h,040h,089h,080h,089h	; 76a0  @.@.@.@.@.@.@...
	defb 0f0h,09ah,050h,053h,040h,054h,040h,055h,040h,056h,040h,057h,040h,058h,040h,059h	; 76b0  ..PS@T@U@V@W@X@Y
	defb 040h,059h,080h,059h,0f0h,05ah,050h,023h,040h,024h,040h,025h,040h,026h,040h,027h	; 76c0  @Y.Y.ZP#@$@%@&@'
	defb 040h,028h,040h,029h,040h,029h,080h,02ah,0a0h,013h,040h,014h,040h,015h,040h,016h	; 76d0  @(@)@).*..@.@.@.
	defb 040h,017h,040h,018h,040h,019h,040h,019h,080h,01ah,0a0h,0fbh,003h,0d9h,076h,0e0h	; 76e0  @.@.@.@.......v.
	defb 018h,0ffh,0feh,002h,0f8h,028h,0e2h,001h,0c2h,040h,0c3h,040h,0c4h,040h,0b5h,040h	; 76f0  .....(...@.@.@.@
	defb 0b6h,040h,0b7h,040h,0b8h,040h,0b8h,080h,0a8h,0f0h,0b2h,040h,0a3h,040h,094h,040h	; 7700  .@.@.@.....@.@.@
	defb 085h,040h,076h,040h,0e0h,002h,0f8h,028h,0e2h,001h,0a2h,040h,0a3h,040h,0a4h,040h	; 7710  .@v@...(...@.@.@
	defb 0a5h,040h,0a6h,040h,0a7h,040h,0a8h,040h,0a8h,080h,0a8h,0f0h,0a9h,050h,082h,040h	; 7720  .@.@.@.@.....P.@
	defb 083h,040h,084h,040h,085h,040h,086h,040h,087h,040h,088h,040h,088h,080h,088h,0f0h	; 7730  .@.@.@.@.@.@....
	defb 089h,050h,052h,040h,053h,040h,054h,040h,055h,040h,056h,040h,057h,040h,058h,040h	; 7740  .PR@S@T@U@V@W@X@
	defb 058h,080h,058h,0f0h,059h,050h,022h,040h,023h,040h,024h,040h,025h,040h,026h,040h	; 7750  X.X.YP"@#@$@%@&@
	defb 027h,040h,028h,040h,028h,080h,029h,050h,012h,040h,013h,040h,014h,040h,015h,040h	; 7760  '@(@(.)P.@.@.@.@
	defb 016h,040h,017h,040h,018h,040h,018h,080h,019h,050h,0fbh,002h,068h,077h,0e0h,021h	; 7770  .@.@.@...P..hw.!
	defb 0ffh,0feh,002h,0f8h,022h,0e2h,001h,0b1h,020h,0b1h,0a0h,0b2h,010h,0b2h,070h,0a2h	; 7780  ...."... .....p.
	defb 0c0h,0a3h,000h,093h,030h,093h,050h,0a3h,060h,0b1h,060h,0b1h,0a0h,0b2h,010h,0b2h	; 7790  ....0.P.`.`.....
	defb 070h,0a2h,0c0h,0e2h,002h,0a3h,000h,0a3h,030h,0a3h,050h,0a3h,060h,0a1h,060h,091h	; 77a0  p.......0.P.`.`.
	defb 0a0h,092h,010h,092h,070h,092h,0c0h,083h,000h,073h,030h,063h,050h,041h,060h,041h	; 77b0  ....p....s0cPA`A
	defb 0a0h,042h,010h,042h,070h,032h,0c0h,033h,000h,033h,030h,021h,060h,021h,0a0h,022h	; 77c0  .B.Bp2.3.30!`!."
	defb 010h,022h,070h,022h,0c0h,023h,000h,023h,030h,011h,060h,011h,0a0h,012h,010h,012h	; 77d0  ."p".#.#0.`.....
	defb 070h,012h,0c0h,013h,000h,003h,030h,001h,060h,001h,0a0h,002h,010h,002h,070h,002h	; 77e0  p.....0.`.....p.
	defb 0c0h,003h,000h,003h,030h,001h,060h,001h,0a0h,002h,010h,002h,070h,002h,0c0h,003h	; 77f0  ....0.`.....p...
	defb 000h,0ffh,0e2h,001h,080h,010h,080h,050h,080h,090h,080h,0b8h,080h,0e0h,081h,000h	; 7800  .......P........
	defb 081h,018h,081h,028h,071h,030h,070h,030h,070h,050h,070h,090h,070h,0b8h,070h,0e0h	; 7810  ...(q0p0pPp.p.p.
	defb 0e2h,002h,071h,000h,071h,018h,071h,028h,071h,030h,070h,030h,060h,050h,060h,090h	; 7820  ..q.q.q(q0p0`P`.
	defb 060h,0b8h,060h,0e0h,051h,000h,051h,018h,051h,028h,050h,030h,040h,050h,040h,090h	; 7830  `.`.Q.Q.Q(P0@P@.
	defb 040h,0b8h,040h,0e0h,031h,000h,031h,018h,030h,030h,030h,050h,020h,090h,020h,0b8h	; 7840  @.@.1.1.000P . .
	defb 020h,0e0h,011h,000h,010h,030h,010h,050h,010h,090h,010h,0b8h,010h,0e0h,010h,030h	; 7850   ....0.P.......0
	defb 010h,050h,010h,090h,010h,0b8h,010h,030h,010h,050h,010h,090h,0fah,0feh,002h,0e1h	; 7860  .P.....0.P......
	defb 003h,0e4h,01fh,00ch,0e4h,01ah,00bh,0e4h,015h,00bh,0e4h,010h,00ch,0e4h,00ah,00ch	; 7870  ................
	defb 0e4h,005h,00ch,0e3h,00fh,0c0h,015h,0e4h,008h,0c0h,014h,0e4h,00bh,0c0h,013h,0e4h	; 7880  ................
	defb 00eh,0c0h,012h,0e4h,011h,0c0h,011h,0e4h,014h,0c0h,010h,0e4h,017h,0c0h,00fh,0e4h	; 7890  ................
	defb 01ah,0c0h,00eh,0e3h,003h,0e4h,01fh,0b0h,00dh,0a0h,00dh,090h,00dh,080h,00dh,070h	; 78a0  ...............p
	defb 00dh,060h,00dh,050h,00dh,040h,00dh,030h,00dh,020h,00dh,010h,00ch,000h,00ch,0ffh	; 78b0  .`.P.@.0. ......
	defb 0feh,002h,0e2h,001h,0c2h,000h,0c3h,000h,0c4h,000h,0c5h,000h,0c6h,000h,0c7h,000h	; 78c0  ................
	defb 0e0h,00ah,0e2h,001h,0c2h,000h,0c3h,000h,0c4h,000h,0c5h,000h,0c6h,000h,0c7h,000h	; 78d0  ................
	defb 0e0h,048h,0e0h,050h,0ffh,0feh,002h,0e0h,007h,0e2h,001h,0c2h,000h,0c3h,000h,0c4h	; 78e0  .H.P............
	defb 000h,0c5h,000h,0c6h,000h,0c7h,000h,0e0h,040h,0e0h,061h,0ffh,0feh,002h,0f9h,0dch	; 78f0  ........@.a.....
	defb 079h,0ffh,0feh,002h,0eeh,005h,0f9h,0dch,079h,0ffh,0feh,002h,0e0h,007h,0f8h,01dh	; 7900  y.......y.......
	defb 0e2h,003h,0c0h,0a0h,0c0h,09fh,0c0h,09eh,0c0h,09dh,0c0h,09ch,0c0h,09bh,090h,09ah	; 7910  ................
	defb 0c0h,099h,0c0h,098h,0c0h,097h,0c0h,096h,0c0h,095h,0c0h,094h,0c0h,093h,0c0h,092h	; 7920  ................
	defb 0c0h,091h,0c0h,090h,0c0h,08fh,0c0h,08eh,0c0h,08dh,0c0h,08ch,0c0h,08bh,0c0h,08ah	; 7930  ................
	defb 0c0h,089h,0c0h,088h,0c0h,087h,0c0h,086h,0c0h,085h,0c0h,084h,0c0h,083h,0c0h,082h	; 7940  ................
	defb 0c0h,081h,0c0h,080h,0c0h,07fh,0c0h,07eh,0c0h,07dh,0c0h,07ch,0c0h,07bh,0c0h,07ah	; 7950  .......~.}.|.{.z
	defb 0b0h,079h,0a0h,078h,090h,077h,080h,076h,070h,075h,060h,074h,050h,073h,040h,072h	; 7960  .y.x.w.vpu`tPs@r
	defb 030h,071h,020h,070h,0e0h,014h,0ffh,0feh,001h,0f8h,014h,0e9h,003h,0eah,00fh,0ech	; 7970  0q p............
	defb 0d1h,000h,0d2h,000h,0d3h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h,010h	; 7980  .........p`P@0 .
	defb 000h,0d4h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h,010h,000h,0d5h,0b0h	; 7990  ......p`P@0 ....
	defb 0a0h,090h,080h,070h,0e9h,051h,0c0h,0ffh,0feh,001h,0e9h,00ah,0c0h,0f8h,014h,0e9h	; 79a0  ...p.Q..........
	defb 003h,0eah,00fh,0ech,0d1h,000h,0d2h,000h,0d3h,0b0h,0a0h,090h,080h,070h,060h,050h	; 79b0  .............p`P
	defb 040h,030h,020h,010h,000h,0d4h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h	; 79c0  @0 .......p`P@0
	defb 010h,000h,0d5h,0b0h,0a0h,090h,080h,070h,0e9h,047h,0c0h,0ffh,0f8h,01dh,0e2h,003h	; 79d0  .......p.G......
	defb 0c0h,0a0h,0c0h,09fh,0c0h,09eh,0c0h,09dh,0c0h,09ch,0c0h,09bh,090h,09ah,0c0h,099h	; 79e0  ................
	defb 0c0h,098h,0c0h,097h,0c0h,096h,0c0h,095h,0c0h,094h,0c0h,093h,0c0h,092h,0c0h,091h	; 79f0  ................
	defb 0c0h,090h,0c0h,08fh,0c0h,08eh,0c0h,08dh,0c0h,08ch,0c0h,08bh,0c0h,08ah,0c0h,089h	; 7a00  ................
	defb 0c0h,088h,0c0h,087h,0c0h,086h,0c0h,085h,0c0h,084h,0c0h,083h,0c0h,082h,0c0h,081h	; 7a10  ................
	defb 0c0h,080h,0c0h,07fh,0c0h,07eh,0c0h,07dh,0c0h,07ch,0c0h,07bh,0c0h,07ah,0b0h,079h	; 7a20  .....~.}.|.{.z.y
	defb 0a0h,078h,090h,077h,080h,076h,070h,075h,060h,074h,050h,073h,040h,072h,030h,071h	; 7a30  .x.w.vpu`tPs@r0q
	defb 020h,070h,010h,06fh,000h,06eh,0e0h,015h,0fah,0feh,002h,0e2h,001h,061h,000h,060h	; 7a40   p.o.n.......a.`
	defb 080h,0fbh,020h,04dh,07ah,051h,000h,050h,080h,0fbh,01ch,055h,07ah,051h,000h,050h	; 7a50  .. MzQ.P...UzQ.P
	defb 080h,0fbh,018h,05dh,07ah,041h,000h,040h,080h,0fbh,014h,065h,07ah,031h,000h,030h	; 7a60  ...]zA.@...ez1.0
	defb 080h,0fbh,010h,06dh,07ah,021h,000h,020h,080h,0fbh,00ch,075h,07ah,011h,000h,010h	; 7a70  ...mz!. ...uz...
	defb 080h,0fbh,008h,07dh,07ah,001h,000h,000h,080h,0fbh,004h,085h,07ah,0ffh,0feh,002h	; 7a80  ...}z.......z...
	defb 0e3h,001h,0e4h,00fh,060h,080h,060h,040h,0fbh,020h,094h,07ah,050h,080h,050h,040h	; 7a90  ....`.`@. .zP.P@
	defb 0fbh,01ch,09ch,07ah,050h,080h,050h,040h,0fbh,018h,0a4h,07ah,040h,080h,040h,040h	; 7aa0  ...zP.P@...z@.@@
	defb 0fbh,014h,0ach,07ah,030h,080h,030h,040h,0fbh,010h,0b4h,07ah,020h,080h,020h,040h	; 7ab0  ...z0.0@...z . @
	defb 0fbh,00ch,0bch,07ah,010h,080h,010h,040h,0fbh,008h,0c4h,07ah,000h,080h,000h,040h	; 7ac0  ...z...@...z...@
	defb 0fbh,004h,0cch,07ah,0ffh,0feh,002h,0e0h,001h,0e2h,001h,075h,000h,074h,080h,074h	; 7ad0  ...z.......u.t.t
	defb 000h,073h,080h,073h,000h,072h,080h,0fbh,01eh,0d9h,07ah,065h,000h,064h,080h,064h	; 7ae0  .s.s.r....ze.d.d
	defb 000h,063h,080h,063h,000h,062h,080h,0fbh,004h,0ebh,07ah,055h,000h,054h,080h,054h	; 7af0  .c.c.b....zU.T.T
	defb 000h,053h,080h,053h,000h,052h,080h,0fbh,004h,0fbh,07ah,045h,000h,044h,080h,044h	; 7b00  .S.S.R....zE.D.D
	defb 000h,043h,080h,043h,000h,042h,080h,0fbh,004h,00bh,07bh,025h,000h,024h,080h,024h	; 7b10  .C.C.B....{%.$.$
	defb 000h,023h,080h,023h,000h,022h,080h,0fbh,004h,01bh,07bh,0e0h,00bh,0ffh,0feh,002h	; 7b20  .#.#."....{.....
	defb 0f8h,005h,0e2h,002h,0c2h,000h,0c1h,0d0h,0c1h,0a0h,0c1h,080h,0c1h,060h,0c1h,040h	; 7b30  .............`.@
	defb 0c1h,020h,0fbh,006h,034h,07bh,092h,000h,091h,0d0h,091h,0a0h,091h,080h,091h,060h	; 7b40  . ..4{.........`
	defb 091h,040h,091h,020h,0fbh,006h,046h,07bh,072h,000h,071h,0d0h,071h,0a0h,071h,080h	; 7b50  .@. ..F{r.q.q.q.
	defb 071h,060h,071h,040h,071h,020h,0fbh,004h,058h,07bh,032h,000h,031h,0d0h,031h,0a0h	; 7b60  q`q@q ..X{2.1.1.
	defb 031h,080h,031h,060h,031h,040h,031h,020h,0fbh,002h,06ah,07bh,002h,000h,001h,0d0h	; 7b70  1.1`1@1 ..j{....
	defb 001h,0a0h,001h,080h,001h,060h,001h,040h,001h,020h,0fbh,002h,080h,07bh,0e0h,00ch	; 7b80  .....`.@. ...{..
	defb 0ffh,0feh,002h,0f8h,00ch,0e2h,004h,0c5h,000h,0c4h,080h,0c4h,000h,0e2h,001h,0c3h	; 7b90  ................
	defb 000h,0e2h,004h,0c3h,000h,0c3h,080h,0c3h,000h,0c2h,080h,0fbh,002h,097h,07bh,0c5h	; 7ba0  ..............{.
	defb 000h,0c4h,080h,0e2h,001h,035h,000h,0e2h,004h,0c4h,000h,0e2h,001h,053h,000h,0e2h	; 7bb0  .....5.......S..
	defb 004h,0c3h,080h,0c3h,000h,0c2h,080h,0fbh,002h,0afh,07bh,0b5h,000h,0b4h,080h,0b4h	; 7bc0  ..........{.....
	defb 000h,0b3h,080h,0b3h,000h,0b2h,080h,0fbh,002h,0cbh,07bh,074h,000h,073h,080h,073h	; 7bd0  ..........{t.s.s
	defb 000h,072h,080h,0fbh,002h,0dbh,07bh,044h,000h,043h,080h,043h,000h,042h,080h,0fbh	; 7be0  .r....{D.C.C.B..
	defb 002h,0e7h,07bh,014h,000h,013h,080h,013h,000h,012h,080h,004h,000h,003h,080h,003h	; 7bf0  ..{.............
	defb 000h,002h,080h,0e0h,022h,0ffh,0feh,002h,0f8h,015h,0e2h,001h,0a5h,000h,0a4h,080h	; 7c00  ...."...........
	defb 0a4h,000h,0a3h,080h,0a3h,000h,0a2h,080h,0fbh,01eh,00ah,07ch,085h,000h,084h,080h	; 7c10  ...........|....
	defb 084h,000h,083h,080h,083h,000h,082h,080h,0fbh,004h,01ch,07ch,065h,000h,064h,080h	; 7c20  ...........|e.d.
	defb 064h,000h,063h,080h,063h,000h,062h,080h,0fbh,004h,02ch,07ch,045h,000h,044h,080h	; 7c30  d.c.c.b...,|E.D.
	defb 044h,000h,043h,080h,043h,000h,042h,080h,0fbh,004h,03ch,07ch,025h,000h,024h,080h	; 7c40  D.C.C.B...<|%.$.
	defb 024h,000h,023h,080h,023h,000h,022h,080h,0fbh,004h,04ch,07ch,0e0h,00ch,0ffh,0feh	; 7c50  $.#.#."...L|....
	defb 002h,0eeh,001h,0f8h,005h,0e0h,004h,0e2h,002h,0c2h,000h,0c1h,0d0h,0c1h,0a0h,0c1h	; 7c60  ................
	defb 080h,0c1h,060h,0c1h,040h,0c1h,020h,0fbh,006h,069h,07ch,092h,000h,091h,0d0h,091h	; 7c70  ..`.@. ..i|.....
	defb 0a0h,091h,080h,091h,060h,091h,040h,091h,020h,0fbh,006h,07bh,07ch,072h,000h,071h	; 7c80  ....`.@. ..{|r.q
	defb 0d0h,071h,0a0h,071h,080h,071h,060h,071h,040h,071h,020h,0fbh,004h,08dh,07ch,032h	; 7c90  .q.q.q`q@q ...|2
	defb 000h,031h,0d0h,031h,0a0h,031h,080h,031h,060h,031h,040h,031h,020h,0fbh,002h,09fh	; 7ca0  .1.1.1.1`1@1 ...
	defb 07ch,002h,000h,001h,0d0h,001h,0a0h,001h,080h,001h,060h,001h,040h,001h,020h,0fbh	; 7cb0  |.........`.@. .
	defb 002h,0b5h,07ch,0e0h,008h,0ffh,0feh,002h,0eeh,013h,0f8h,024h,0e2h,004h,0c5h,000h	; 7cc0  ..|........$....
	defb 0c4h,080h,0c4h,000h,0e2h,001h,0c3h,000h,0e2h,004h,0c3h,000h,0c3h,080h,0c3h,000h	; 7cd0  ................
	defb 0c2h,080h,0fbh,002h,0ceh,07ch,0c5h,000h,0c4h,080h,0e2h,001h,035h,000h,0e2h,004h	; 7ce0  .....|......5...
	defb 0c4h,000h,0e2h,001h,053h,000h,0e2h,004h,0c3h,080h,0c3h,000h,0c2h,080h,0fbh,002h	; 7cf0  ....S...........
	defb 0e6h,07ch,0b5h,000h,0b4h,080h,0b4h,000h,0b3h,080h,0b3h,000h,0b2h,080h,0fbh,002h	; 7d00  .|..............
	defb 002h,07dh,074h,000h,073h,080h,073h,000h,072h,080h,0fbh,002h,012h,07dh,044h,000h	; 7d10  .}t.s.s.r....}D.
	defb 043h,080h,043h,000h,042h,080h,0fbh,002h,01eh,07dh,014h,000h,013h,080h,013h,000h	; 7d20  C.C.B....}......
	defb 012h,080h,004h,000h,003h,080h,003h,000h,002h,080h,0e0h,022h,0ffh,0feh,002h,0e1h	; 7d30  ..........."....
	defb 003h,0e4h,01fh,00ch,0e4h,01ah,00bh,0e4h,015h,00bh,0e4h,010h,00ch,0e4h,00ah,00ch	; 7d40  ................
	defb 0e4h,005h,00ch,0e3h,00bh,0c0h,015h,0e4h,008h,0c0h,014h,0e3h,009h,0e4h,00bh,0b0h	; 7d50  ................
	defb 013h,0e4h,00eh,0b0h,012h,0e4h,011h,0b0h,011h,0e4h,014h,0b0h,010h,0e4h,017h,0b0h	; 7d60  ................
	defb 00fh,0e4h,01ah,0b0h,00eh,0e3h,003h,0e4h,01fh,0b0h,00dh,0a0h,00dh,090h,00dh,080h	; 7d70  ................
	defb 00dh,070h,00dh,060h,00dh,050h,00dh,040h,00dh,0e3h,002h,030h,00dh,020h,00dh,010h	; 7d80  .p.`.P.@...0. ..
	defb 00ch,000h,00ch,0ffh,0feh,002h,0e0h,001h,0eeh,001h,0feh,002h,0e0h,002h,0e2h,005h	; 7d90  ................
	defb 080h,018h,0e2h,007h,080h,018h,0e2h,005h,070h,018h,0e2h,00ah,070h,018h,0e2h,005h	; 7da0  ........p...p...
	defb 070h,018h,0e2h,00ah,070h,018h,0e2h,002h,060h,018h,060h,018h,0e2h,001h,060h,018h	; 7db0  p...p...`.`...`.
	defb 0e2h,002h,060h,018h,060h,018h,060h,018h,050h,018h,050h,018h,0e2h,002h,050h,018h	; 7dc0  ..`.`.`.P.P...P.
	defb 050h,018h,0e2h,010h,040h,018h,0e2h,008h,040h,018h,0e2h,010h,030h,017h,0ffh,0feh	; 7dd0  P...@...@...0...
	defb 002h,0f8h,028h,0f9h,09fh,07eh,0ffh,0feh,002h,0f8h,052h,0e0h,003h,0f9h,09fh,07eh	; 7de0  ..(..~....R....~
	defb 0ffh,0feh,002h,0eeh,005h,0e0h,001h,0feh,002h,0f8h,01dh,0e2h,003h,0c0h,0a0h,0c0h	; 7df0  ................
	defb 09fh,0c0h,09eh,0c0h,09dh,0c0h,09ch,0c0h,09bh,0c0h,09ah,0c0h,099h,0c0h,098h,0c0h	; 7e00  ................
	defb 097h,0c0h,096h,0c0h,095h,0c0h,094h,0c0h,093h,0c0h,092h,0c0h,091h,0c0h,090h,0e2h	; 7e10  ................
	defb 002h,0c0h,08fh,0c0h,08eh,0c0h,08dh,0c0h,08ch,0c0h,08bh,0c0h,08ah,0c0h,089h,0c0h	; 7e20  ................
	defb 088h,0c0h,087h,0c0h,086h,0c0h,085h,0c0h,084h,0c0h,083h,0c0h,082h,0c0h,081h,0c0h	; 7e30  ................
	defb 080h,0e2h,001h,0c0h,07fh,0b0h,07eh,0b0h,07dh,0a0h,07ch,0a0h,07bh,0a0h,07ah,090h	; 7e40  ......~.}.|.{.z.
	defb 079h,080h,078h,070h,077h,060h,076h,050h,075h,040h,074h,030h,073h,020h,072h,020h	; 7e50  y.xpw`vPu@t0s r
	defb 071h,0e2h,002h,010h,070h,010h,06fh,000h,06eh,000h,06dh,000h,06ch,000h,06bh,000h	; 7e60  q...p.o.n.m.l.k.
	defb 06ah,0ffh,0feh,002h,0f8h,015h,0e2h,008h,0c0h,025h,0e2h,004h,080h,025h,0a0h,025h	; 7e70  j........%...%.%
	defb 070h,025h,080h,025h,060h,025h,070h,025h,050h,025h,060h,025h,020h,025h,030h,025h	; 7e80  p%.%`%p%P%`% %0%
	defb 020h,025h,020h,025h,020h,025h,0e2h,015h,010h,025h,0e2h,009h,000h,025h,0ffh,0feh	; 7e90   % % %...%...%..
	defb 002h,0e2h,001h,0c2h,040h,0c2h,080h,0c3h,070h,0c2h,060h,0c3h,040h,0c4h,010h,0b5h	; 7ea0  ....@...p.`.@...
	defb 020h,0b6h,070h,0b7h,080h,0b8h,050h,0b9h,030h,092h,040h,092h,080h,093h,070h,092h	; 7eb0   .p...P.0.@...p.
	defb 060h,093h,040h,094h,010h,095h,020h,096h,070h,097h,080h,098h,050h,099h,030h,062h	; 7ec0  `.@... .p...P.0b
	defb 040h,062h,080h,063h,070h,062h,060h,063h,040h,064h,010h,065h,020h,066h,070h,067h	; 7ed0  @b.cpb`c@d.e fpg
	defb 080h,068h,050h,069h,030h,042h,040h,042h,080h,043h,070h,042h,060h,043h,040h,044h	; 7ee0  .hPi0B@B.CpB`C@D
	defb 010h,045h,020h,046h,070h,047h,080h,048h,050h,049h,030h,0fbh,002h,0e5h,07eh,022h	; 7ef0  .E FpG.HPI0...~"
	defb 040h,022h,080h,023h,070h,022h,060h,023h,040h,024h,010h,025h,020h,026h,070h,027h	; 7f00  @".#p"`#@$.% &p'
	defb 080h,028h,050h,029h,030h,012h,040h,012h,080h,013h,070h,012h,060h,003h,040h,004h	; 7f10  .(P)0.@...p.`.@.
	defb 010h,005h,020h,006h,070h,007h,080h,008h,050h,009h,030h,0feh,002h,002h,040h,002h	; 7f20  .. .p...P.0...@.
	defb 080h,003h,070h,002h,060h,003h,040h,004h,010h,005h,020h,006h,070h,007h,080h,008h	; 7f30  ..p.`.@... .p...
	defb 050h,009h,030h,0fah,0feh,002h,0e3h,001h,0e4h,018h,0a1h,000h,0a2h,000h,0a3h,000h	; 7f40  P.0.............
	defb 094h,000h,095h,000h,096h,000h,087h,000h,088h,000h,0e3h,001h,0e4h,01fh,0a6h,000h	; 7f50  ................
	defb 092h,080h,093h,000h,093h,080h,094h,000h,094h,080h,085h,000h,085h,080h,0e3h,006h	; 7f60  ................
	defb 0e4h,01fh,0a4h,060h,0a4h,060h,0a4h,060h,094h,060h,094h,060h,093h,008h,094h,01eh	; 7f70  ...`.`.`.`.`....
	defb 084h,080h,074h,0c0h,065h,000h,055h,040h,045h,080h,035h,0c0h,026h,000h,016h,040h	; 7f80  ..t.e.U@E.5.&..@
	defb 006h,080h,0ffh,0feh,002h,0e2h,001h,0b3h,000h,0b4h,000h,0b5h,000h,0a6h,000h,0a7h	; 7f90  ................
	defb 000h,0a8h,000h,099h,000h,09ah,000h,0b8h,000h,0a4h,080h,0a5h,000h,0a5h,080h,0a6h	; 7fa0  ................
	defb 000h,0a6h,080h,097h,000h,097h,080h,0e0h,060h,0ffh,0feh,002h,0e2h,001h,050h,010h	; 7fb0  ........`.....P.
	defb 050h,030h,050h,050h,041h,000h,042h,000h,043h,000h,034h,000h,035h,000h,055h,000h	; 7fc0  P0PPA.B.C.4.5.U.
	defb 040h,080h,041h,000h,041h,080h,042h,000h,042h,080h,033h,000h,033h,080h,050h,050h	; 7fd0  @.A.A.B.B.3.3.PP
	defb 050h,080h,050h,0c0h,040h,003h,042h,006h,043h,000h,033h,000h,023h,000h,013h,000h	; 7fe0  P.P.@.B.C.3.#...
	defb 013h,000h,0e0h,056h,0ffh,0feh,002h,0f8h,028h,0e2h,001h,0b1h,000h,0b2h,000h,0b3h	; 7ff0  ...V....(.......
	defb 000h,0a4h,000h,0a5h,000h,0a6h,000h,097h,000h,088h,000h,0b6h,000h,0b2h,080h,0b3h	; 8000  ................
	defb 000h,0b3h,080h,0b4h,000h,0b4h,080h,0a5h,000h,095h,080h,025h,090h,025h,0a0h,0e2h	; 8010  ...........%.%..
	defb 002h,055h,000h,055h,020h,055h,040h,055h,060h,055h,080h,055h,0a0h,055h,0c0h,055h	; 8020  .U.U U@U`U.U.U.U
	defb 0e0h,056h,000h,056h,020h,056h,040h,056h,060h,056h,080h,056h,0a0h,056h,0c0h,056h	; 8030  .V.V V@V`V.V.V.V
	defb 0e0h,057h,000h,057h,020h,057h,040h,057h,060h,047h,080h,047h,0a0h,047h,0c0h,037h	; 8040  .W.W W@W`G.G.G.7
	defb 0e0h,038h,000h,038h,020h,028h,040h,028h,080h,028h,0a0h,028h,0c0h,028h,0e0h,029h	; 8050  .8.8 (@(.(.(.(.)
	defb 000h,029h,020h,019h,040h,009h,060h,009h,080h,009h,0a0h,009h,0c0h,009h,0e0h,00ah	; 8060  .) .@.`.........
	defb 000h,0e0h,00eh,0ffh,0feh,002h,0f8h,028h,0e2h,001h,0c2h,000h,0c3h,000h,0c4h,000h	; 8070  .......(........
	defb 0b5h,000h,0b6h,000h,0b7h,000h,0a8h,000h,0a9h,000h,0c7h,000h,0b3h,080h,0b4h,000h	; 8080  ................
	defb 0b4h,080h,0b5h,000h,0b5h,080h,0a6h,000h,0a6h,080h,026h,080h,072h,000h,073h,000h	; 8090  ..........&.r.s.
	defb 074h,000h,075h,000h,076h,000h,077h,000h,078h,000h,079h,000h,077h,000h,073h,080h	; 80a0  t.u.v.w.x.y.w.s.
	defb 074h,000h,074h,080h,075h,000h,075h,080h,076h,000h,076h,080h,042h,000h,043h,000h	; 80b0  t.t.u.u.v.v.B.C.
	defb 044h,000h,045h,000h,046h,000h,047h,000h,048h,000h,049h,000h,047h,000h,043h,080h	; 80c0  D.E.F.G.H.I.G.C.
	defb 044h,000h,044h,080h,045h,000h,045h,080h,046h,000h,046h,080h,022h,000h,023h,000h	; 80d0  D.D.E.E.F.F.".#.
	defb 024h,000h,025h,000h,026h,000h,027h,000h,028h,000h,029h,000h,027h,000h,023h,080h	; 80e0  $.%.&.'.(.).'.#.
	defb 024h,000h,024h,080h,025h,000h,025h,080h,026h,000h,0feh,002h,0f8h,028h,0e2h,001h	; 80f0  $.$.%.%.&....(..
	defb 002h,000h,003h,000h,004h,000h,005h,000h,006h,000h,007h,000h,008h,000h,009h,000h	; 8100  ................
	defb 007h,000h,003h,080h,004h,000h,004h,080h,005h,000h,005h,080h,006h,000h,006h,080h	; 8110  ................
	defb 0fbh,002h,0feh,080h,0e0h,010h,0ffh,0feh,002h,0f8h,022h,0e2h,001h,090h,010h,0a0h	; 8120  ..........".....
	defb 030h,0a0h,050h,091h,000h,092h,000h,093h,000h,084h,000h,085h,000h,0a5h,000h,090h	; 8130  0.P.............
	defb 080h,091h,000h,091h,080h,092h,000h,092h,080h,083h,000h,083h,060h,080h,050h,081h	; 8140  ............`.P.
	defb 000h,062h,000h,063h,000h,0b1h,000h,0b2h,000h,0a3h,000h,094h,000h,085h,000h,076h	; 8150  .b.c...........v
	defb 000h,0e2h,008h,043h,080h,043h,0c0h,044h,000h,034h,040h,034h,080h,024h,0c0h,025h	; 8160  ...C.C.D.4@4.$.%
	defb 000h,015h,040h,015h,080h,0e0h,00eh,0ffh,0feh,002h,0e0h,001h,0f8h,028h,0e2h,001h	; 8170  ..@..........(..
	defb 0c2h,000h,0c3h,000h,0c4h,000h,0b5h,000h,0b6h,000h,0b7h,000h,0a8h,000h,0a9h,000h	; 8180  ................
	defb 0c7h,000h,0b3h,080h,0b4h,000h,0b4h,080h,0b5h,000h,0b5h,080h,0a6h,000h,0a6h,080h	; 8190  ................
	defb 026h,080h,072h,000h,073h,000h,074h,000h,075h,000h,076h,000h,077h,000h,078h,000h	; 81a0  &.r.s.t.u.v.w.x.
	defb 079h,000h,077h,000h,073h,080h,074h,000h,074h,080h,075h,000h,075h,080h,076h,000h	; 81b0  y.w.s.t.t.u.u.v.
	defb 076h,080h,042h,000h,043h,000h,044h,000h,045h,000h,046h,000h,047h,000h,048h,000h	; 81c0  v.B.C.D.E.F.G.H.
	defb 049h,000h,047h,000h,043h,080h,044h,000h,044h,080h,045h,000h,045h,080h,046h,000h	; 81d0  I.G.C.D.D.E.E.F.
	defb 046h,080h,022h,000h,023h,000h,024h,000h,025h,000h,026h,000h,027h,000h,028h,000h	; 81e0  F.".#.$.%.&.'.(.
	defb 029h,000h,027h,000h,023h,080h,024h,000h,024h,080h,025h,000h,025h,080h,026h,000h	; 81f0  ).'.#.$.$.%.%.&.
	defb 002h,000h,003h,000h,004h,000h,005h,000h,006h,000h,007h,000h,008h,000h,009h,000h	; 8200  ................
	defb 007h,000h,003h,080h,004h,000h,004h,080h,005h,000h,005h,080h,006h,000h,006h,080h	; 8210  ................
	defb 0fbh,002h,000h,082h,0e0h,00fh,0ffh,0feh,002h,0f8h,023h,0e2h,001h,0b2h,000h,0b3h	; 8220  ..........#.....
	defb 000h,0a4h,000h,0a5h,000h,0a6h,000h,0a7h,000h,0a8h,000h,099h,000h,093h,000h,094h	; 8230  ................
	defb 000h,095h,000h,096h,000h,097h,000h,0b2h,000h,0b3h,000h,0a4h,000h,0a5h,000h,096h	; 8240  ................
	defb 000h,087h,000h,078h,000h,069h,000h,0e0h,05bh,0ffh,0feh,002h,0e0h,007h,0e2h,004h	; 8250  ...x.i..[.......
	defb 050h,020h,020h,010h,050h,024h,020h,012h,050h,028h,040h,014h,050h,02ch,020h,016h	; 8260  P  .P$ .P(@.P, .
	defb 050h,030h,040h,018h,050h,034h,060h,01ah,050h,038h,020h,01ch,0fdh,05eh,082h,0feh	; 8270  P0@.P4`.P8 ..^..
	defb 002h,0eeh,007h,0e2h,003h,045h,000h,044h,080h,044h,000h,043h,080h,044h,030h,044h	; 8280  .....E.D.D.C.D0D
	defb 080h,045h,080h,046h,080h,047h,080h,046h,080h,045h,080h,046h,080h,035h,000h,034h	; 8290  .E.F.G.F.E.F.5.4
	defb 080h,034h,000h,033h,080h,0e2h,001h,034h,030h,0e2h,003h,034h,080h,035h,080h,036h	; 82a0  .4.3...40..4.5.6
	defb 080h,037h,080h,036h,080h,035h,080h,036h,080h,0fdh,07fh,082h,0feh,002h,0eeh,004h	; 82b0  .7.6.5.6........
	defb 0e2h,007h,040h,090h,040h,08fh,040h,08eh,040h,08dh,040h,08ch,030h,08bh,030h,08ah	; 82c0  ..@.@.@.@.@.0.0.
	defb 030h,089h,030h,088h,0e2h,001h,030h,087h,030h,087h,030h,086h,030h,086h,030h,085h	; 82d0  0.0...0.0.0.0.0.
	defb 030h,085h,030h,084h,0fdh,0bch,082h,0feh,002h,0f8h,008h,0e2h,007h,0c0h,070h,0c0h	; 82e0  0.0...........p.
	defb 06fh,0b0h,06eh,0a0h,06dh,090h,06ch,080h,06bh,080h,06ah,070h,069h,070h,068h,0e2h	; 82f0  o.n.m.l.k.jpiph.
	defb 001h,060h,067h,060h,067h,060h,066h,060h,066h,060h,065h,060h,065h,060h,064h,0fdh	; 8300  .`g`g`f`f`e`e`d.
	defb 0e7h,082h,0feh,002h,0f8h,008h,0e2h,007h,0c0h,090h,0c0h,08fh,0b0h,08eh,0a0h,08dh	; 8310  ................
	defb 090h,08ch,080h,08bh,080h,08ah,070h,089h,070h,088h,0e2h,001h,060h,087h,060h,087h	; 8320  ......p.p...`.`.
	defb 060h,086h,060h,086h,060h,085h,060h,085h,060h,084h,0fdh,012h,083h,0feh,002h,0f8h	; 8330  `.`.`.`.`.......
	defb 01dh,0e2h,004h,080h,020h,050h,010h,080h,024h,060h,012h,080h,028h,070h,014h,080h	; 8340  .... P..$`..(p..
	defb 02ch,040h,016h,080h,030h,070h,018h,080h,034h,090h,01ah,080h,038h,060h,01ch,0fdh	; 8350  ,@..0p..4...8`..
	defb 03dh,083h,0feh,002h,0f8h,00ah,0e2h,003h,025h,000h,024h,080h,034h,000h,033h,080h	; 8360  =.......%.$.4.3.
	defb 034h,030h,034h,080h,035h,080h,036h,080h,037h,080h,036h,080h,035h,080h,036h,080h	; 8370  404.5.6.7.6.5.6.
	defb 035h,000h,034h,080h,024h,000h,023h,080h,0e2h,001h,024h,030h,0e2h,003h,024h,080h	; 8380  5.4.$.#...$0..$.
	defb 025h,080h,026h,080h,027h,080h,026h,080h,025h,080h,026h,080h,0fdh,062h,083h,0feh	; 8390  %.&.'.&.%.&..b..
	defb 002h,0f8h,005h,0e2h,001h,0c2h,080h,0c3h,000h,0c3h,080h,0c4h,000h,0c4h,080h,0b5h	; 83a0  ................
	defb 000h,0b5h,080h,0b6h,000h,0b6h,080h,0b7h,080h,062h,080h,063h,000h,063h,080h,064h	; 83b0  .........b.c.c.d
	defb 000h,064h,080h,065h,000h,065h,080h,066h,000h,066h,080h,067h,080h,042h,080h,043h	; 83c0  .d.e.e.f.f.g.B.C
	defb 000h,043h,080h,044h,000h,044h,080h,045h,000h,045h,080h,046h,000h,046h,080h,047h	; 83d0  .C.D.D.E.E.F.F.G
	defb 080h,002h,080h,003h,000h,003h,080h,004h,000h,004h,080h,005h,000h,005h,080h,006h	; 83e0  ................
	defb 000h,006h,080h,007h,080h,0fdh,09fh,083h,0feh,001h,0f8h,015h,0eah,00fh,0e9h,001h	; 83f0  ................
	defb 0d1h,0ebh,001h,088h,004h,074h,044h,074h,0ebh,001h,023h,0d0h,009h,0ffh,0feh,001h	; 8400  .....tDt..#.....
	defb 0eeh,001h,0f2h,020h,0f1h,051h,0e9h,003h,0eah,005h,0ech,0d1h,01fh,027h,045h,029h	; 8410  ... .Q.......'E)
	defb 017h,025h,0e9h,006h,09bh,0e9h,003h,0b3h,091h,073h,065h,041h,025h,019h,027h,0b5h	; 8420  .%.......seA%.'.
	defb 093h,0b1h,0d0h,013h,025h,041h,063h,075h,061h,023h,0d1h,0b5h,0d0h,021h,013h,027h	; 8430  ....%Acua#...!.'
	defb 0d1h,0b3h,095h,071h,0feh,001h,0f2h,020h,0f1h,052h,0e9h,003h,0eah,008h,0dbh,001h	; 8440  ...q... .R......
	defb 0ddh,026h,032h,0d1h,019h,027h,045h,029h,017h,025h,0e9h,006h,09bh,0e9h,003h,0b3h	; 8450  .&2..'E).%......
	defb 091h,073h,065h,041h,025h,019h,027h,0b5h,093h,0b1h,0d0h,013h,025h,041h,063h,075h	; 8460  .seA%.'.....%Acu
	defb 061h,023h,0d1h,0b5h,0d0h,021h,013h,02bh,0d1h,09dh,0d0h,073h,061h,023h,0d1h,0b5h	; 8470  a#...!.+...sa#..
	defb 091h,073h,0e9h,006h,0ddh,037h,032h,069h,0ech,0eah,002h,060h,0ech,0eah,001h,061h	; 8480  .s...72i...`...a
	defb 0ffh,0feh,001h,0f2h,020h,0f1h,051h,0e9h,003h,0eah,007h,0ech,0d1h,01dh,027h,045h	; 8490  .... .Q.......'E
	defb 029h,017h,025h,0e9h,006h,09bh,0e9h,003h,0b3h,091h,073h,065h,041h,025h,019h,027h	; 84a0  ).%.......seA%.'
	defb 0b5h,093h,0b1h,0d0h,013h,025h,041h,063h,075h,061h,023h,0d1h,0b5h,0d0h,021h,013h	; 84b0  .....%Acua#...!.
	defb 027h,0d1h,0b3h,095h,071h,061h,0feh,001h,0f2h,020h,0f1h,051h,0e9h,003h,0eah,007h	; 84c0  '...qa... .Q....
	defb 0ech,0d1h,01dh,027h,045h,029h,017h,025h,0e9h,006h,09bh,0e9h,003h,0b3h,091h,073h	; 84d0  ...'E).%.......s
	defb 065h,041h,025h,019h,027h,0b5h,093h,0b1h,0d0h,013h,025h,041h,063h,075h,061h,023h	; 84e0  eA%.'.....%Acua#
	defb 0d1h,0b5h,0d0h,021h,013h,02bh,0d1h,09dh,0d0h,073h,061h,023h,0d1h,0b5h,091h,073h	; 84f0  ...!.+...sa#...s
	defb 06bh,0ech,0eah,003h,063h,0eah,002h,061h,0eah,001h,063h,0ffh,0feh,001h,0f2h,020h	; 8500  k...c..a..c....
	defb 0f1h,051h,0e9h,003h,0eah,007h,0ech,0d2h,09dh,0b7h,0d1h,015h,0d2h,0b9h,097h,0b5h	; 8510  .Q..............
	defb 0d1h,019h,027h,045h,029h,0d2h,0bdh,099h,0b7h,0d1h,025h,015h,093h,067h,0b3h,0b5h	; 8520  ..'E).....%..g..
	defb 091h,063h,025h,071h,043h,075h,061h,043h,065h,041h,021h,0feh,001h,0f2h,020h,0f1h	; 8530  .c%qCuaCeA!... .
	defb 051h,0e9h,003h,0eah,007h,0ech,0d2h,09dh,0b7h,0d1h,015h,0d2h,0b9h,097h,0b5h,0d1h	; 8540  Q...............
	defb 019h,027h,045h,029h,0d2h,0bdh,099h,0b7h,0d1h,025h,015h,093h,067h,0b3h,0b5h,091h	; 8550  .'E).....%..g...
	defb 063h,025h,071h,043h,075h,061h,043h,065h,041h,025h,0b3h,091h,063h,025h,011h,0d2h	; 8560  c%qCuaCeA%..c%..
	defb 093h,0e9h,006h,0ddh,027h,032h,0d1h,027h,0ech,0eah,002h,020h,0eah,001h,021h,0ffh	; 8570  ....'2.'... ..!.
	defb 0feh,001h,0eeh,001h,0f8h,015h,0f2h,020h,0f1h,052h,0e9h,003h,0ebh,001h,010h,0eah	; 8580  ....... .R......
	defb 00bh,0dbh,001h,0ddh,047h,032h,0d2h,079h,077h,075h,079h,077h,075h,0e9h,006h,06bh	; 8590  ....G2.ywuywu..k
	defb 0e9h,003h,0ebh,001h,030h,0f8h,01dh,0eah,005h,0d1h,0b5h,091h,073h,065h,041h,023h	; 85a0  ....0.......seA#
	defb 0f8h,015h,0ddh,047h,032h,0eah,00bh,0d2h,079h,077h,075h,063h,061h,063h,0b5h,0b1h	; 85b0  ...G2...ywucac..
	defb 0b3h,0b5h,0b1h,0d2h,0b3h,075h,071h,073h,0f8h,002h,0eah,004h,0ebh,001h,010h,0d1h	; 85c0  .....uqs........
	defb 029h,0b3h,093h,0feh,001h,0f8h,05ch,0eah,00eh,0ebh,001h,010h,0e9h,002h,0eah,009h	; 85d0  ).....\.........
	defb 0d5h,070h,080h,0eah,00ah,090h,0a0h,0eah,00bh,0b0h,0d4h,000h,010h,020h,0eah,00ch	; 85e0  .p........... ..
	defb 030h,040h,050h,060h,0feh,001h,0f8h,05ch,0f2h,020h,0f1h,052h,0e9h,003h,0eah,00ch	; 85f0  0@P`...\. .R....
	defb 0dbh,001h,0ddh,065h,031h,0d4h,073h,021h,073h,021h,073h,021h,073h,021h,073h,021h	; 8600  ...e1.s!s!s!s!s!
	defb 073h,021h,073h,021h,073h,021h,063h,011h,063h,011h,063h,011h,063h,011h,0d5h,0b5h	; 8610  s!s!s!c.c.c.c...
	defb 0d4h,013h,025h,041h,065h,073h,021h,073h,021h,073h,021h,073h,021h,065h,013h,0d5h	; 8620  ..%Aes!s!s!s!e..
	defb 0b5h,0d4h,011h,023h,045h,061h,073h,095h,041h,0d5h,093h,0d4h,027h,073h,025h,041h	; 8630  ...#Eas.A...'s%A
	defb 065h,043h,061h,073h,095h,041h,0d5h,093h,0d4h,02fh,0c9h,0ffh,0feh,001h,0f8h,002h	; 8640  eCas.A.../......
	defb 0f2h,020h,0f1h,052h,0e9h,003h,0eah,00bh,0dbh,001h,0ebh,001h,010h,0ddh,046h,032h	; 8650  . .R..........F2
	defb 0d1h,019h,027h,045h,029h,017h,025h,0e9h,006h,0ddh,036h,032h,09bh,0f8h,01dh,0e9h	; 8660  ..'E).%...62....
	defb 003h,0ddh,046h,042h,0b3h,091h,073h,065h,041h,025h,0f8h,002h,0ddh,046h,032h,019h	; 8670  ..FB..seA%...F2.
	defb 027h,0b5h,093h,0b1h,0d0h,013h,025h,041h,063h,075h,061h,023h,0d1h,0b5h,0d0h,021h	; 8680  '.....%Acua#...!
	defb 013h,027h,0d1h,0b3h,095h,071h,063h,021h,0feh,001h,0f8h,002h,0f2h,020h,0f1h,052h	; 8690  .'...qc!..... .R
	defb 0e9h,003h,0eah,00bh,0dbh,001h,0ddh,046h,032h,0d1h,019h,027h,045h,029h,017h,025h	; 86a0  .......F2..'E).%
	defb 0e9h,006h,0ddh,036h,032h,09bh,0e9h,003h,0f8h,01dh,0ddh,046h,042h,0b3h,091h,073h	; 86b0  ...62......FB..s
	defb 065h,041h,025h,0f8h,002h,0ddh,046h,032h,019h,027h,0b5h,093h,0b1h,0d0h,013h,025h	; 86c0  eA%...F2.'.....%
	defb 041h,063h,075h,061h,023h,0d1h,0b5h,0d0h,021h,013h,02bh,0d1h,09dh,0d0h,073h,061h	; 86d0  Acua#...!.+...sa
	defb 023h,0d1h,0b5h,091h,073h,0e9h,006h,0ddh,037h,032h,069h,0ech,0eah,002h,060h,0ech	; 86e0  #...s...72i...`.
	defb 0eah,001h,061h,0ffh,0feh,001h,0f8h,01dh,0f2h,020h,0f1h,052h,0e9h,003h,0eah,00bh	; 86f0  ..a...... .R....
	defb 0dbh,001h,0ebh,001h,010h,0ddh,046h,032h,0d2h,099h,0b7h,0d1h,015h,0d2h,0b9h,097h	; 8700  ......F2........
	defb 0b5h,0d1h,019h,027h,045h,029h,0d2h,0bdh,099h,0b7h,0d1h,025h,015h,093h,067h,0b3h	; 8710  ...'E).....%..g.
	defb 0b5h,091h,063h,025h,071h,043h,075h,061h,043h,065h,041h,023h,0d2h,091h,0feh,001h	; 8720  ..c%qCuaCeA#....
	defb 0f8h,01dh,0f2h,020h,0f1h,052h,0e9h,003h,0eah,00bh,0dbh,001h,0ddh,046h,032h,0d2h	; 8730  ... .R.......F2.
	defb 099h,0b7h,0d1h,015h,0d2h,0b9h,097h,0b5h,0d1h,019h,027h,045h,029h,0d2h,0bdh,099h	; 8740  ..........'E)...
	defb 0b7h,0d1h,025h,015h,093h,067h,0b3h,0b5h,091h,063h,025h,071h,043h,075h,061h,043h	; 8750  ..%..g...c%qCuaC
	defb 065h,041h,025h,0b3h,091h,063h,025h,011h,0d2h,093h,0e9h,006h,0ddh,027h,032h,0d1h	; 8760  eA%..c%......'2.
	defb 029h,0ech,0eah,002h,020h,0eah,001h,021h,0ffh,0feh,001h,0f8h,05ch,0f2h,010h,0f1h	; 8770  )... ..!....\...
	defb 042h,0e9h,003h,0ebh,001h,010h,0ddh,036h,042h,0eah,009h,0d3h,0b5h,0b5h,0b5h,0b5h	; 8780  B......6B.......
	defb 0b5h,0b5h,0b5h,0b5h,095h,095h,095h,095h,0b5h,0d2h,013h,0dbh,001h,02dh,0dch,0d3h	; 8790  .............-..
	defb 0b5h,0b5h,0b5h,0b5h,095h,0d2h,013h,0dbh,001h,02bh,0ddh,026h,032h,0d3h,0bbh,0d2h	; 87a0  .........+.&2...
	defb 01bh,02bh,06bh,0c1h,0feh,001h,0f8h,05ch,0f2h,010h,0f1h,042h,0e9h,003h,0ddh,036h	; 87b0  .+k....\...B...6
	defb 042h,0eah,009h,0d2h,0b5h,0b5h,0b5h,0b5h,0b5h,0b5h,0b5h,0b5h,095h,095h,095h,095h	; 87c0  B...............
	defb 0b5h,0d1h,013h,0dbh,001h,02dh,0dch,0d2h,0b5h,0b5h,0b5h,0b5h,095h,0d1h,013h,0dbh	; 87d0  .....-..........
	defb 001h,02bh,0ddh,036h,032h,0d2h,0bbh,0d1h,01bh,02bh,06dh,0d2h,0b9h,0d1h,01bh,0e9h	; 87e0  .+.62....+m.....
	defb 006h,0ddh,027h,032h,029h,0ech,0eah,001h,022h,0ffh,0feh,001h,0f8h,05ch,0f2h,010h	; 87f0  ..'2)..."....\..
	defb 0f1h,042h,0e9h,003h,0ebh,001h,010h,0ddh,036h,042h,0eah,009h,0d3h,075h,075h,075h	; 8800  .B......6B...uuu
	defb 075h,075h,075h,075h,075h,065h,065h,065h,065h,065h,093h,0dbh,001h,0bdh,0dch,0d3h	; 8810  uuuuueeeee......
	defb 075h,075h,075h,075h,065h,093h,0dbh,001h,0bbh,0ddh,036h,032h,0d3h,07bh,09bh,09bh	; 8820  uuuue.....62.{..
	defb 0d2h,02bh,0c1h,0feh,001h,0f8h,05ch,0f2h,010h,0f1h,042h,0e9h,003h,0ddh,036h,042h	; 8830  .+....\...B...6B
	defb 0eah,009h,0d2h,075h,075h,075h,075h,075h,075h,075h,075h,065h,065h,065h,065h,065h	; 8840  ...uuuuuuuueeeee
	defb 093h,0dbh,001h,0bdh,0dch,0d2h,075h,075h,075h,075h,065h,093h,0dbh,001h,0bbh,0ddh	; 8850  ......uuuue.....
	defb 036h,032h,0d2h,07bh,09bh,09bh,0d1h,02dh,0d2h,079h,09bh,0d2h,0e9h,006h,0ddh,027h	; 8860  62.{...-.y.....'
	defb 032h,099h,0ech,0eah,001h,092h,0ffh,0feh,010h,0e9h,008h,0d0h,060h,060h,093h,0feh	; 8870  2...........``..
	defb 004h,003h,003h,090h,010h,0fbh,003h,077h,088h,0feh,010h,060h,060h,093h,0feh,004h	; 8880  .......w...``...
	defb 001h,0e9h,004h,000h,000h,000h,000h,000h,000h,000h,000h,0e9h,008h,000h,010h,000h	; 8890  ................
	defb 010h,0feh,010h,060h,060h,0feh,004h,0f9h,0c3h,08ch,011h,000h,000h,0fbh,007h,0aah	; 88a0  ...``...........
	defb 088h,030h,030h,030h,030h,0f9h,0c3h,08ch,011h,000h,000h,0fbh,007h,0b8h,088h,030h	; 88b0  .0000..........0
	defb 030h,030h,030h,0fdh,0a5h,088h,0feh,001h,0e9h,008h,0c2h,0eah,007h,0ech,0d1h,040h	; 88c0  000............@
	defb 0d2h,0b0h,0d1h,040h,061h,0b1h,061h,041h,0d2h,0b0h,0d1h,040h,0d2h,0b0h,0d1h,040h	; 88d0  ...@a.aA...@...@
	defb 060h,0fbh,003h,0ceh,088h,0d1h,040h,0d2h,0b0h,0d1h,040h,061h,0b1h,061h,041h,0d2h	; 88e0  `.....@...@a.aA.
	defb 0b0h,0d1h,040h,0d2h,0b0h,0d1h,040h,0feh,001h,0f2h,010h,0f1h,051h,0e9h,008h,0eah	; 88f0  ..@...@.....Q...
	defb 006h,0ech,0d2h,081h,060h,080h,0a1h,0b1h,0a1h,081h,060h,080h,060h,080h,040h,080h	; 8900  ....`.....`.`.@.
	defb 060h,080h,0a1h,0b1h,0a1h,081h,060h,080h,060h,080h,0feh,001h,0f2h,010h,0f1h,051h	; 8910  `.....`.`......Q
	defb 0e9h,008h,0eah,006h,0ech,0d2h,061h,040h,060h,081h,091h,081h,061h,080h,060h,04ah	; 8920  ......a@`...a.`J
	defb 010h,030h,040h,061h,040h,030h,0feh,001h,0f2h,010h,0f1h,051h,0e9h,008h,0eah,006h	; 8930  .0@a@0.....Q....
	defb 0ech,0d2h,081h,060h,080h,0a1h,0b1h,0a1h,081h,060h,080h,060h,080h,040h,080h,060h	; 8940  ...`.....`.`.@.`
	defb 080h,0a1h,0b1h,0a1h,081h,060h,080h,060h,080h,040h,060h,040h,060h,081h,091h,082h	; 8950  .....`.`.@`@`...
	defb 061h,080h,044h,060h,040h,024h,040h,020h,000h,000h,040h,060h,081h,060h,080h,0a1h	; 8960  a.D`@$@ ..@`.`..
	defb 0b1h,0a1h,081h,060h,080h,060h,080h,040h,080h,060h,080h,0a1h,0b1h,0a1h,081h,060h	; 8970  ...`.`.@.`.....`
	defb 080h,060h,080h,0fdh,01ah,089h,0feh,001h,0f8h,082h,0c2h,0e9h,008h,0c1h,0eah,00bh	; 8980  .`..............
	defb 0ebh,001h,040h,0d4h,04dh,0f8h,023h,041h,0f8h,082h,0c2h,02dh,0f8h,023h,021h,0f8h	; 8990  ..@.M.#A...-.#!.
	defb 082h,0c2h,00dh,0f8h,023h,001h,0f8h,082h,0c2h,02dh,0f8h,023h,021h,0feh,001h,0f8h	; 89a0  ....#....-.#!...
	defb 023h,0e9h,008h,0eah,00ch,0dbh,001h,0ebh,009h,084h,0d4h,0b0h,0b0h,0d3h,040h,040h	; 89b0  #.............@@
	defb 0fbh,008h,0bah,089h,0feh,001h,0f8h,023h,0e9h,008h,0eah,00ch,0ebh,009h,084h,0dbh	; 89c0  .......#........
	defb 001h,0d4h,090h,090h,0d3h,020h,020h,0fbh,003h,0d1h,089h,0d4h,040h,040h,090h,090h	; 89d0  .....  .....@@..
	defb 0fbh,005h,0dbh,089h,0feh,001h,0f8h,023h,0e9h,008h,0eah,00ch,0ebh,009h,084h,0dbh	; 89e0  .......#........
	defb 001h,0d4h,0b0h,0b0h,0d3h,040h,040h,0fbh,008h,0f1h,089h,0d4h,090h,090h,0d3h,020h	; 89f0  .....@@........
	defb 020h,0fbh,003h,0fbh,089h,0d4h,070h,070h,0d3h,000h,000h,0fbh,002h,005h,08ah,0d4h	; 8a00   .....pp........
	defb 050h,050h,0a0h,0a0h,0fbh,002h,00fh,08ah,030h,030h,080h,080h,0d4h,0b0h,0b0h,0d3h	; 8a10  PP......00......
	defb 040h,040h,0fbh,008h,01ch,08ah,0fdh,0c4h,089h,0feh,001h,0f8h,00bh,0e9h,008h,0c1h	; 8a20  @@..............
	defb 0eah,009h,0ddh,036h,032h,0d1h,040h,0d2h,0b0h,0d1h,040h,061h,0b1h,061h,041h,0d2h	; 8a30  ...62.@...@a.aA.
	defb 0b0h,0d1h,040h,0d2h,0b0h,0d1h,040h,060h,0fbh,004h,035h,08ah,0feh,001h,0f8h,00bh	; 8a40  ..@...@`..5.....
	defb 0f2h,00dh,0f1h,052h,0e9h,008h,0eah,00ah,0dbh,002h,0ebh,041h,081h,0d2h,080h,060h	; 8a50  ...R.......A...`
	defb 080h,0a1h,0b1h,0a1h,081h,060h,080h,060h,080h,040h,080h,060h,080h,0a1h,0b1h,0a1h	; 8a60  .....`.`.@.`....
	defb 081h,060h,080h,060h,080h,040h,0feh,001h,0f8h,00bh,0f2h,00dh,0f1h,052h,0e9h,008h	; 8a70  .`.`.@.......R..
	defb 0eah,00ah,0dbh,002h,0ebh,041h,081h,0d2h,060h,040h,060h,081h,091h,081h,061h,080h	; 8a80  .....A..`@`...a.
	defb 060h,04ah,010h,030h,040h,061h,040h,030h,010h,0feh,001h,0f8h,00bh,0f2h,00dh,0f1h	; 8a90  `J.0@a@0........
	defb 052h,0e9h,008h,0eah,00ah,0dbh,002h,0ebh,041h,081h,0d2h,080h,060h,080h,0a1h,0b1h	; 8aa0  R.......A...`...
	defb 0a1h,081h,060h,080h,060h,080h,040h,080h,060h,080h,0a1h,0b1h,0a1h,081h,060h,080h	; 8ab0  ..`.`.@.`.....`.
	defb 060h,080h,040h,060h,040h,060h,081h,091h,082h,061h,080h,044h,060h,040h,024h,040h	; 8ac0  `.@`@`...a.D`@$@
	defb 020h,000h,000h,040h,060h,081h,060h,080h,0a1h,0b1h,0a1h,081h,060h,080h,060h,080h	; 8ad0   ..@`.`.....`.`.
	defb 040h,080h,060h,080h,0a1h,0b1h,0a1h,081h,060h,080h,060h,080h,040h,0fdh,076h,08ah	; 8ae0  @.`.....`.`.@.v.
	defb 0feh,001h,0f8h,00bh,0e9h,008h,0c1h,0eah,008h,0ddh,025h,032h,0d2h,0b0h,040h,0b0h	; 8af0  ..........%2..@.
	defb 0b1h,0d1h,061h,0d2h,0b1h,0b1h,040h,0b0h,040h,0b0h,0b0h,0fbh,004h,0f7h,08ah,0feh	; 8b00  ..a...@.@.......
	defb 001h,0f8h,00dh,0e9h,008h,0dbh,001h,0ebh,009h,083h,0eah,00bh,0d4h,040h,0eah,00ah	; 8b10  .............@..
	defb 040h,0b0h,0b0h,0fbh,008h,01ah,08bh,0feh,001h,0f8h,00dh,0e9h,008h,0ebh,009h,083h	; 8b20  @...............
	defb 0dbh,001h,0eah,00bh,0d4h,020h,0eah,00ah,020h,090h,090h,0fbh,003h,032h,08bh,0eah	; 8b30  ..... .. ....2..
	defb 00bh,0d5h,090h,0eah,00ah,090h,0d4h,040h,040h,0fbh,005h,03fh,08bh,0feh,001h,0f8h	; 8b40  .......@@..?....
	defb 00dh,0e9h,008h,0ebh,009h,083h,0dbh,001h,0eah,00bh,0d4h,040h,0eah,00ah,040h,0b0h	; 8b50  ...........@..@.
	defb 0b0h,0fbh,008h,058h,08bh,0eah,00bh,0d4h,020h,0eah,00ah,020h,090h,090h,0fbh,003h	; 8b60  ...X.... .. ....
	defb 065h,08bh,0eah,00bh,0d4h,000h,0eah,00ah,000h,070h,070h,0fbh,002h,072h,08bh,0eah	; 8b70  e........pp..r..
	defb 00bh,0d5h,0a0h,0eah,00ah,0a0h,0d4h,050h,050h,0fbh,002h,07fh,08bh,0eah,00bh,0d5h	; 8b80  .......PP.......
	defb 080h,0eah,00ah,080h,0d4h,030h,030h,0eah,00bh,0d4h,040h,0eah,00ah,040h,0b0h,0b0h	; 8b90  .....00...@..@..
	defb 0fbh,008h,097h,08bh,0fdh,027h,08bh,0feh,001h,0f8h,002h,0e9h,008h,0c1h,0f2h,020h	; 8ba0  .....'.........
	defb 0f1h,053h,0eah,009h,0dbh,005h,0ebh,001h,050h,0d3h,0bdh,0b1h,09dh,091h,07dh,071h	; 8bb0  .S......P.....}q
	defb 097h,0e9h,002h,0eah,006h,0d4h,020h,030h,040h,050h,060h,070h,080h,090h,0a0h,0b0h	; 8bc0  ...... 0@P`p....
	defb 0d3h,000h,010h,020h,030h,040h,050h,060h,070h,080h,090h,0a0h,0b0h,0d2h,000h,010h	; 8bd0  ... 0@P`p.......
	defb 020h,030h,040h,0eah,005h,050h,060h,070h,080h,090h,0feh,001h,0f8h,00bh,0f2h,00dh	; 8be0   0@..P`p........
	defb 0f1h,052h,0e9h,008h,0eah,00ah,0dbh,002h,0ebh,041h,081h,0d2h,040h,040h,040h,061h	; 8bf0  .R.......A..@@@a
	defb 081h,061h,041h,040h,040h,040h,040h,0d3h,0b0h,0d2h,040h,040h,040h,061h,081h,061h	; 8c00  .aA@@@@...@@@a.a
	defb 041h,040h,040h,040h,040h,0d3h,0b0h,0feh,001h,0f8h,00bh,0f2h,00dh,0f1h,052h,0e9h	; 8c10  A@@@@.........R.
	defb 008h,0eah,00ah,0dbh,002h,0ebh,041h,081h,0d2h,020h,010h,020h,041h,061h,041h,021h	; 8c20  ......A.. . AaA!
	defb 040h,020h,0d3h,09ah,0d3h,090h,0b0h,0d2h,010h,031h,010h,0d3h,0b0h,090h,0feh,001h	; 8c30  @ .......1......
	defb 0f8h,00bh,0f2h,00dh,0f1h,052h,0e9h,008h,0eah,00ah,0dbh,002h,0ebh,041h,081h,0d2h	; 8c40  .....R.......A..
	defb 040h,040h,040h,061h,081h,061h,041h,030h,040h,030h,040h,0d3h,0b0h,0d2h,040h,040h	; 8c50  @@@a.aA0@0@...@@
	defb 040h,061h,081h,061h,041h,030h,040h,030h,040h,0d3h,0b0h,0d2h,020h,010h,020h,041h	; 8c60  @a.aA0@0@... . A
	defb 061h,042h,021h,040h,001h,0eah,008h,0f8h,015h,0ddh,026h,042h,080h,060h,040h,0f8h	; 8c70  aB!@......&B.`@.
	defb 00bh,0eah,00ah,0ebh,041h,081h,020h,000h,0d3h,0a1h,0eah,008h,0f8h,015h,0ddh,026h	; 8c80  ....A. ........&
	defb 042h,0d2h,060h,040h,020h,0eah,00ah,0f8h,00bh,0ebh,041h,081h,0d2h,000h,0d3h,0a0h	; 8c90  B.`@ .....A.....
	defb 080h,070h,0d2h,000h,020h,041h,030h,040h,061h,081h,061h,041h,030h,040h,030h,040h	; 8ca0  .p.. A0@a.aA0@0@
	defb 0d3h,0b0h,0d2h,040h,040h,040h,061h,081h,061h,041h,030h,040h,030h,040h,0d3h,0b0h	; 8cb0  ...@@@a.aA0@0@..
	defb 0fdh,017h,08ch,011h,000h,000h,0fbh,003h,0c3h,08ch,091h,030h,030h,011h,000h,000h	; 8cc0  ...........00...
	defb 0fbh,003h,0cdh,08ch,031h,030h,030h,0fah,0feh,004h,0e9h,006h,0d0h,091h,000h,000h	; 8cd0  ....100.........
	defb 031h,011h,0fbh,006h,0dch,08ch,091h,030h,031h,031h,030h,0fbh,002h,0e6h,08ch,091h	; 8ce0  1......0110.....
	defb 000h,000h,031h,011h,0fbh,007h,0efh,08ch,091h,031h,000h,030h,030h,030h,0feh,004h	; 8cf0  ..1......1.000..
	defb 0e9h,006h,0d0h,091h,031h,000h,000h,031h,000h,000h,031h,000h,000h,031h,0fbh,002h	; 8d00  ....1..1..1..1..
	defb 002h,08dh,091h,031h,0fbh,008h,012h,08dh,091h,030h,030h,091h,031h,091h,000h,000h	; 8d10  ...1.....00.1...
	defb 031h,030h,030h,0fdh,0d8h,08ch,0feh,001h,0f2h,00bh,0f1h,052h,0e9h,006h,0eah,007h	; 8d20  100........R....
	defb 0ech,0d2h,014h,012h,060h,0b1h,0a3h,061h,0d1h,012h,0d2h,040h,045h,010h,020h,040h	; 8d30  ....`..a...@E. @
	defb 090h,0b0h,0d1h,010h,0d2h,062h,032h,063h,0b1h,030h,050h,060h,080h,091h,060h,021h	; 8d40  .....b2c.0P`..`!
	defb 091h,060h,0b1h,080h,041h,080h,0b1h,0d2h,013h,012h,060h,0b1h,0a3h,061h,0d1h,012h	; 8d50  .`..A.....`..a..
	defb 0d2h,040h,045h,010h,020h,040h,090h,0b0h,0d1h,010h,031h,0d2h,060h,062h,0b1h,0d1h	; 8d60  .@E. @....1.`b..
	defb 011h,033h,0d2h,0b1h,082h,0d1h,01bh,0feh,001h,0f2h,00bh,0f1h,053h,0e9h,006h,0eah	; 8d70  .3..........S...
	defb 007h,0ech,0d2h,093h,062h,095h,060h,080h,091h,082h,042h,019h,030h,040h,060h,0b2h	; 8d80  ....b.`...B.0@`.
	defb 061h,050h,060h,080h,0d1h,012h,0d2h,081h,060h,080h,090h,0d1h,022h,0d2h,091h,080h	; 8d90  aP`.....`..."...
	defb 090h,0b0h,0d1h,042h,069h,056h,0fdh,026h,08dh,0feh,001h,0f8h,023h,0e9h,006h,0ebh	; 8da0  ...BiV.&....#...
	defb 009h,031h,0eah,00dh,0d5h,061h,0d4h,060h,060h,0fbh,004h,0b4h,08dh,0d5h,091h,0d4h	; 8db0  .1...a.``.......
	defb 090h,090h,0fbh,004h,0bdh,08dh,0d5h,0b1h,0d4h,0b0h,0b0h,0fbh,004h,0c6h,08dh,0d4h	; 8dc0  ................
	defb 021h,0d3h,020h,020h,0d4h,021h,0d3h,020h,020h,0d4h,041h,0d3h,040h,040h,0d4h,041h	; 8dd0  !.  .!.  .A.@@.A
	defb 0d3h,040h,040h,0d5h,061h,0d4h,060h,060h,0fbh,004h,0e3h,08dh,0d5h,091h,0d4h,090h	; 8de0  .@@.a.``........
	defb 090h,0fbh,004h,0ech,08dh,0d5h,0b1h,0d4h,0b0h,0b0h,0fbh,004h,0f5h,08dh,0d4h,011h	; 8df0  ................
	defb 0d3h,010h,010h,0fbh,004h,0feh,08dh,0feh,001h,0f8h,023h,0e9h,006h,0ebh,008h,097h	; 8e00  ..........#.....
	defb 0eah,00ch,0dbh,001h,0d4h,020h,0d3h,020h,0d4h,090h,0d3h,020h,0fbh,004h,014h,08eh	; 8e10  ..... . ... ....
	defb 0d5h,090h,0d4h,090h,040h,090h,0fbh,004h,020h,08eh,0d5h,0b0h,0d4h,0b0h,060h,0b0h	; 8e20  ....@... .....`.
	defb 0fbh,002h,02ah,08eh,0d4h,010h,0d3h,010h,0d4h,080h,0d3h,010h,0fbh,002h,034h,08eh	; 8e30  ..*...........4.
	defb 0d4h,020h,0d3h,020h,0d4h,090h,0d3h,020h,0fbh,002h,040h,08eh,0d4h,040h,0d3h,040h	; 8e40  . . ... ..@..@.@
	defb 0d4h,0b0h,0d3h,040h,0fbh,002h,04ch,08eh,0d4h,011h,0d3h,010h,010h,0fbh,004h,058h	; 8e50  ...@..L........X
	defb 08eh,0fdh,0a9h,08dh,0feh,001h,0f8h,00bh,0f2h,00bh,0f1h,053h,0e9h,006h,0eah,00ah	; 8e60  ...........S....
	defb 0dbh,002h,0ebh,021h,041h,0d2h,013h,012h,060h,0b1h,0a3h,061h,0d1h,012h,0d2h,040h	; 8e70  ...!A...`..a...@
	defb 045h,010h,020h,040h,090h,0b0h,0d1h,010h,0d2h,062h,032h,063h,0b1h,030h,050h,060h	; 8e80  E. @.....b2c.0P`
	defb 080h,0dch,0ddh,015h,052h,091h,0ebh,021h,041h,060h,021h,091h,060h,0ddh,015h,052h	; 8e90  ....R..!A`!.`..R
	defb 0b1h,0ebh,021h,041h,080h,041h,080h,0b1h,0dbh,002h,0d2h,013h,012h,060h,0b1h,0a3h	; 8ea0  ..!A.A.......`..
	defb 061h,0d1h,012h,0d2h,040h,045h,010h,020h,040h,090h,0b0h,0d1h,010h,031h,0d2h,060h	; 8eb0  a...@E. @....1.`
	defb 062h,0b1h,0d1h,011h,033h,0d2h,0b1h,082h,0d1h,01ah,0ech,0eah,002h,011h,0feh,001h	; 8ec0  b...3...........
	defb 0f8h,00bh,0f2h,00bh,0f1h,053h,0e9h,006h,0eah,00ah,0dbh,002h,0ebh,001h,070h,0d2h	; 8ed0  .....S........p.
	defb 092h,062h,095h,060h,080h,091h,082h,042h,019h,0f8h,01dh,0eah,00bh,0ebh,021h,032h	; 8ee0  .b.`...B......!2
	defb 030h,040h,060h,0b2h,061h,050h,060h,080h,0d1h,012h,0d2h,081h,060h,080h,090h,0d1h	; 8ef0  0@`.aP`.....`...
	defb 022h,0d2h,091h,080h,090h,0b0h,0d1h,042h,0f2h,020h,067h,0ech,0eah,003h,061h,0ebh	; 8f00  "......B. g...a.
	defb 021h,031h,0eah,00bh,053h,0ech,0eah,004h,051h,0eah,002h,051h,0fdh,064h,08eh,0feh	; 8f10  !1..S...Q..Q.d..
	defb 001h,0f8h,00ah,0f2h,00bh,0f1h,053h,0e9h,006h,0eah,007h,0dbh,002h,0ebh,011h,082h	; 8f20  ......S.........
	defb 0d1h,060h,050h,030h,010h,0d2h,0b0h,0d1h,010h,030h,050h,0fbh,002h,030h,08fh,060h	; 8f30  .`P0.....0P..0.`
	defb 040h,020h,010h,0d2h,0b0h,0d1h,010h,020h,040h,0fbh,002h,03fh,08fh,060h,050h,030h	; 8f40  @ ..... @..?.`P0
	defb 010h,0d2h,0b0h,0d1h,010h,030h,050h,0fbh,002h,04dh,08fh,060h,040h,020h,010h,0d2h	; 8f50  .....0P..M.`@ ..
	defb 0b0h,0d1h,010h,020h,040h,060h,080h,090h,080h,060h,040h,020h,040h,060h,050h,030h	; 8f60  ... @`...`@ @`P0
	defb 010h,0d2h,0b0h,0d1h,010h,030h,050h,0fbh,002h,06dh,08fh,0d1h,060h,040h,020h,010h	; 8f70  .....0P..m..`@ .
	defb 0d2h,0b0h,0d1h,010h,020h,040h,0fbh,002h,07bh,08fh,060h,050h,030h,010h,0d2h,0b0h	; 8f80  .... @..{.`P0...
	defb 0d1h,010h,030h,050h,0fbh,002h,08ah,08fh,0feh,001h,0f8h,00ah,0f2h,00bh,0f1h,053h	; 8f90  ..0P...........S
	defb 0e9h,006h,0eah,007h,0dbh,002h,0ebh,011h,082h,0d1h,080h,060h,050h,030h,010h,030h	; 8fa0  ...........`P0.0
	defb 050h,060h,080h,060h,050h,030h,010h,050h,080h,0d0h,010h,0feh,001h,0f8h,00bh,0f2h	; 8fb0  P`.`P0.P........
	defb 00bh,0f1h,053h,0e9h,006h,0eah,009h,0dbh,002h,0ebh,001h,060h,0d2h,062h,022h,065h	; 8fc0  ..S........`.b"e
	defb 020h,040h,061h,042h,012h,0d3h,049h,0f8h,00bh,0eeh,001h,0eah,009h,0ddh,027h,032h	; 8fd0   @aB..I.......'2
	defb 0d2h,062h,032h,060h,060h,082h,052h,080h,080h,0eah,00ah,0ddh,027h,042h,092h,062h	; 8fe0  .b2``.R.....'B.b
	defb 090h,090h,0b2h,082h,0efh,0ddh,027h,032h,0d1h,01dh,0ech,0eah,002h,011h,0eah,001h	; 8ff0  ......'2........
	defb 011h,0fdh,01fh,08fh,0feh,001h,0f8h,00bh,0f2h,00bh,0f1h,053h,0e9h,006h,0eah,00ah	; 9000  ...........S....
	defb 0dbh,002h,0ebh,021h,041h,0d3h,0a3h,0a2h,0d2h,010h,061h,063h,011h,092h,010h,015h	; 9010  ...!A.....ac....
	defb 0d3h,090h,090h,0d2h,010h,040h,040h,090h,032h,0d3h,0b2h,0d2h,033h,061h,0d3h,0b0h	; 9020  .....@@.2...3a..
	defb 0d2h,010h,030h,050h,0dch,0ddh,025h,052h,061h,0ebh,021h,041h,020h,0d3h,091h,0d2h	; 9030  ..0P..%Ra.!A ...
	defb 061h,020h,0ddh,025h,052h,081h,0ebh,021h,041h,040h,0d3h,0b1h,0d2h,040h,081h,0dbh	; 9040  a .%R..!A@...@..
	defb 002h,0d3h,0a3h,0a2h,0d2h,010h,061h,063h,011h,092h,010h,015h,0d3h,090h,090h,0d2h	; 9050  ......ac........
	defb 010h,040h,040h,090h,0b1h,0d2h,030h,032h,061h,061h,0b3h,061h,012h,080h,084h,0f8h	; 9060  .@@...02aa.a....
	defb 00bh,0eah,004h,0ebh,001h,071h,0d3h,080h,0a0h,0eah,005h,0d2h,000h,0eah,006h,010h	; 9070  .....q..........
	defb 030h,0eah,008h,050h,060h,0feh,001h,0f8h,01dh,0f2h,00bh,0f1h,053h,0e9h,006h,0eah	; 9080  0..P`.......S...
	defb 009h,0dbh,002h,0ddh,029h,032h,0d3h,062h,092h,0d2h,029h,0d3h,042h,082h,099h,0f8h	; 9090  ....)2.b..).B...
	defb 00bh,0eah,009h,0ddh,027h,032h,0d2h,032h,0d3h,0b2h,0d2h,030h,030h,052h,012h,050h	; 90a0  ....'2.2...00R.P
	defb 050h,0eah,00ah,0ddh,027h,042h,062h,022h,060h,060h,082h,042h,0ddh,027h,032h,08dh	; 90b0  P...'Bb"``.B.'2.
	defb 0ech,0eah,002h,081h,0eah,001h,081h,0fdh,004h,090h,0feh,004h,0e9h,006h,0d0h,091h	; 90c0  ................
	defb 001h,011h,000h,001h,001h,000h,031h,031h,091h,001h,011h,000h,001h,001h,000h,030h	; 90d0  ......11.......0
	defb 030h,031h,091h,001h,011h,000h,001h,001h,000h,030h,030h,031h,091h,091h,010h,031h	; 90e0  01.......001...1
	defb 000h,001h,011h,031h,031h,091h,001h,011h,000h,001h,001h,000h,030h,030h,031h,091h	; 90f0  ...11.......001.
	defb 001h,011h,000h,001h,001h,000h,031h,031h,091h,001h,011h,000h,001h,001h,000h,031h	; 9100  ......11.......1
	defb 030h,030h,091h,091h,000h,012h,031h,001h,001h,001h,0fbh,003h,012h,091h,091h,001h	; 9110  00....1.........
	defb 011h,000h,001h,001h,000h,031h,031h,0fbh,002h,01eh,091h,090h,000h,001h,031h,000h	; 9120  .....11.......1.
	defb 000h,001h,031h,031h,030h,030h,091h,001h,011h,000h,001h,001h,000h,031h,031h,0fdh	; 9130  ..1100.......11.
	defb 0cah,090h,0feh,001h,0f2h,010h,0f1h,051h,0e9h,006h,0eah,006h,0ech,0cbh,0d1h,002h	; 9140  .......Q........
	defb 001h,0cbh,000h,0d2h,0b0h,0d1h,002h,0d3h,001h,002h,0c5h,0d1h,000h,0d2h,0b0h,0d1h	; 9150  ................
	defb 002h,042h,032h,022h,032h,041h,052h,0c1h,0eah,005h,063h,0c3h,060h,050h,062h,062h	; 9160  .B2"2AR...c.`Pbb
	defb 064h,061h,060h,091h,092h,062h,064h,061h,060h,091h,090h,0eah,007h,0ach,0a0h,0a1h	; 9170  da`..bda`.......
	defb 09ch,090h,091h,08ch,050h,051h,009h,0d2h,001h,000h,031h,031h,0d1h,008h,0d2h,001h	; 9180  ....PQ....11....
	defb 000h,061h,062h,060h,061h,061h,050h,060h,063h,060h,050h,030h,00ch,031h,030h,0fdh	; 9190  .ab`aaP`c`P0.10.
	defb 042h,091h,0feh,001h,0f8h,023h,0e9h,006h,0ebh,041h,079h,0eah,00dh,0dbh,002h,0d4h	; 91a0  B....#...Ay.....
	defb 021h,021h,0d3h,021h,0d4h,020h,021h,021h,020h,0d3h,021h,021h,0d4h,021h,021h,0d3h	; 91b0  !!.!. !! .!!.!!.
	defb 021h,0d4h,020h,021h,021h,020h,0d3h,021h,021h,0d4h,021h,021h,0d3h,021h,0d4h,020h	; 91c0  !. !! .!!.!!.!.
	defb 021h,021h,020h,0d3h,021h,021h,0d4h,021h,020h,011h,010h,001h,000h,010h,011h,020h	; 91d0  !! .!!.! ......
	defb 020h,031h,0d4h,041h,041h,0d3h,041h,0d4h,040h,041h,041h,040h,0d3h,040h,030h,041h	; 91e0   1.AA.A.@AA@.@0A
	defb 0d4h,041h,041h,0d3h,041h,0d4h,040h,041h,041h,040h,071h,071h,041h,041h,0d3h,041h	; 91f0  .AA.A.@AA@qqAA.A
	defb 0d4h,040h,041h,041h,040h,051h,070h,080h,0feh,001h,0f8h,023h,0e9h,006h,0ebh,041h	; 9200  .@AA@Qp....#...A
	defb 079h,0eah,00bh,0dbh,002h,0d5h,080h,0d4h,030h,060h,0a0h,0d3h,000h,030h,060h,030h	; 9210  y.......0`...0`0
	defb 000h,0d4h,0a0h,060h,030h,0e9h,004h,0d5h,080h,0d4h,030h,060h,0a0h,0d3h,000h,030h	; 9220  ...`0.....0`...0
	defb 0e9h,006h,0d5h,070h,0d4h,020h,050h,090h,0b0h,0d3h,020h,050h,020h,0d4h,0b0h,070h	; 9230  ...p. P... P ..p
	defb 050h,020h,0e9h,004h,0d5h,040h,0d4h,020h,050h,090h,0b0h,0d3h,020h,0e9h,006h,0d5h	; 9240  P ...@. P... ...
	defb 030h,0d4h,010h,040h,080h,0a0h,0d3h,010h,040h,010h,0d4h,0a0h,050h,040h,010h,0d4h	; 9250  0..@....@...P@..
	defb 030h,0a0h,0d3h,010h,0d4h,020h,021h,021h,0d3h,021h,0d4h,020h,021h,021h,020h,051h	; 9260  0.... !!.!. !! Q
	defb 051h,021h,021h,0d3h,021h,0d4h,020h,021h,021h,020h,081h,081h,0c0h,080h,081h,081h	; 9270  Q!!.!. !! ......
	defb 070h,084h,080h,070h,060h,022h,080h,0d3h,001h,021h,001h,021h,000h,031h,031h,0fdh	; 9280  p..p`"...!.!.11.
	defb 0a2h,091h,0feh,001h,0f8h,00bh,0f2h,010h,0f1h,053h,0e9h,006h,0eah,00ah,0dbh,001h	; 9290  .........S......
	defb 0ddh,026h,042h,0cbh,0d1h,001h,005h,0c7h,000h,0d2h,0b0h,0d1h,002h,0f8h,00dh,0d3h	; 92a0  .&B.............
	defb 001h,004h,0c3h,0f8h,00bh,0ddh,026h,042h,0d1h,000h,0d2h,0b0h,0d1h,001h,042h,032h	; 92b0  ......&B......B2
	defb 022h,032h,041h,053h,0c1h,0ddh,026h,042h,067h,060h,050h,062h,062h,064h,061h,060h	; 92c0  "2AS..&Bg`Pbbda`
	defb 091h,092h,062h,064h,061h,060h,091h,090h,0dbh,002h,0ddh,027h,032h,0ach,0a0h,0a1h	; 92d0  ..bda`.....'2...
	defb 09ch,090h,091h,08ch,050h,051h,009h,0ddh,025h,042h,0d2h,001h,000h,031h,031h,0ddh	; 92e0  ....PQ..%B...11.
	defb 027h,032h,0d1h,008h,0f8h,017h,0ddh,025h,042h,0d2h,001h,000h,061h,062h,060h,061h	; 92f0  '2.....%B...ab`a
	defb 061h,050h,060h,063h,060h,050h,030h,0ddh,027h,032h,00ch,0f8h,00bh,0ddh,025h,042h	; 9300  aP`c`P0.'2....%B
	defb 031h,031h,0fdh,092h,092h,0feh,001h,0f8h,00dh,0f2h,010h,0f1h,053h,0e9h,006h,0eah	; 9310  11..........S...
	defb 008h,0dbh,001h,0ddh,016h,052h,0d3h,021h,021h,0d2h,021h,0d3h,020h,021h,021h,020h	; 9320  .....R.!!.!. !!
	defb 0f8h,002h,0eah,00ah,0ddh,026h,042h,0d2h,091h,091h,0f8h,00dh,0eah,008h,0ddh,016h	; 9330  .....&B.........
	defb 052h,0d3h,021h,021h,0d2h,021h,0d3h,020h,021h,021h,020h,0f8h,002h,0eah,00ah,0ddh	; 9340  R.!!.!. !! .....
	defb 026h,042h,0d2h,090h,070h,092h,0f8h,023h,0d4h,071h,074h,0c3h,0f8h,002h,0ddh,026h	; 9350  &B..p..#.qt....&
	defb 032h,0d2h,090h,070h,091h,0d1h,002h,0d2h,0b2h,0a2h,0b2h,0d1h,001h,011h,0f8h,00dh	; 9360  2..p............
	defb 0eah,008h,0ddh,016h,052h,0d3h,041h,041h,0f8h,002h,0eah,00ah,0ddh,026h,042h,0feh	; 9370  ....R.AA.....&B.
	defb 001h,0ddh,026h,042h,0d1h,027h,020h,010h,022h,022h,024h,021h,020h,051h,052h,022h	; 9380  ..&B.' .""$! QR"
	defb 024h,021h,020h,051h,050h,0dbh,002h,0ddh,027h,032h,06ch,060h,061h,05ch,050h,051h	; 9390  $! QP...'2l`a\PQ
	defb 04ch,010h,011h,0d2h,099h,0ddh,025h,042h,0d3h,091h,090h,0d2h,001h,001h,0ddh,027h	; 93a0  L.....%B.......'
	defb 032h,0d2h,098h,0ddh,025h,042h,0d3h,091h,090h,0d2h,031h,032h,030h,031h,031h,020h	; 93b0  2...%B....12011
	defb 030h,033h,030h,020h,000h,0ddh,027h,032h,0d3h,09ch,0f8h,00bh,0ddh,025h,042h,0d2h	; 93c0  030 ..'2.....%B.
	defb 001h,001h,0fdh,015h,093h,0feh,001h,0f8h,014h,0e9h,006h,0ech,0eah,002h,0d3h,021h	; 93d0  ...............!
	defb 0eah,003h,021h,0eah,004h,021h,0eah,005h,021h,0eah,006h,021h,0eah,003h,021h,0e9h	; 93e0  ..!..!..!..!..!.
	defb 002h,0eah,004h,020h,030h,040h,050h,060h,070h,080h,090h,0a0h,0b0h,0d2h,000h,010h	; 93f0  ... 0@P`p.......
	defb 0e9h,006h,0eah,002h,021h,0eah,003h,021h,0eah,004h,021h,0eah,005h,021h,0eah,006h	; 9400  ....!..!..!..!..
	defb 021h,0eah,003h,021h,0feh,001h,0f8h,085h,0c2h,0f2h,010h,0f1h,053h,0e9h,006h,0eah	; 9410  !..!........S...
	defb 004h,0dbh,001h,0ebh,082h,010h,0d3h,0c3h,02bh,0f8h,00bh,0eah,00ah,0ddh,026h,042h	; 9420  ........+.....&B
	defb 0d2h,020h,020h,021h,072h,062h,052h,062h,071h,083h,0c1h,0ddh,026h,042h,0b7h,0b0h	; 9430  .  !rbRbq...&B..
	defb 0b0h,0b2h,0b2h,0b4h,0b1h,0b0h,0d1h,021h,022h,0d2h,0b2h,0b4h,0b1h,0b0h,0d1h,021h	; 9440  .......!"......!
	defb 020h,0dbh,002h,0ddh,027h,032h,03ch,030h,031h,02ch,020h,021h,01ch,0d2h,0a0h,0a1h	; 9450   ...'2<01, !....
	defb 029h,0ddh,025h,042h,0d3h,021h,020h,051h,051h,0ddh,027h,032h,0d2h,028h,0ddh,025h	; 9460  ).%B.! QQ.'2.(.%
	defb 042h,0d3h,021h,020h,081h,082h,080h,081h,081h,070h,080h,083h,080h,070h,060h,0ddh	; 9470  B.! .....p...p`.
	defb 027h,032h,02ch,0ddh,025h,042h,051h,051h,0fdh,0d5h,093h,0feh,004h,0d0h,0e9h,007h	; 9480  '2,.%BQQ........
	defb 091h,000h,000h,0fbh,010h,090h,094h,091h,030h,030h,091h,031h,091h,031h,031h,091h	; 9490  ........00.1.11.
	defb 030h,030h,091h,031h,031h,091h,0fbh,002h,097h,094h,0feh,004h,0d0h,0e9h,007h,091h	; 94a0  00.11...........
	defb 000h,000h,091h,000h,000h,030h,000h,000h,090h,030h,000h,090h,000h,0fbh,002h,0afh	; 94b0  .....0...0......
	defb 094h,091h,000h,000h,031h,000h,000h,091h,000h,000h,031h,000h,000h,0e9h,005h,031h	; 94c0  ....1.....1....1
	defb 091h,031h,091h,031h,091h,031h,091h,0fdh,08bh,094h,0feh,001h,0f2h,010h,0f1h,051h	; 94d0  .1.1.1.........Q
	defb 0e9h,007h,0eah,007h,0ech,0d1h,0c1h,020h,022h,010h,012h,020h,020h,020h,0d2h,091h	; 94e0  ....... "..   ..
	defb 0d1h,012h,020h,022h,010h,012h,020h,020h,020h,0d2h,091h,0d1h,012h,020h,022h,010h	; 94f0  .. "..   .... ".
	defb 012h,020h,020h,020h,0d2h,091h,0d1h,012h,020h,022h,010h,012h,020h,020h,020h,0d2h	; 9500  .   .... "..   .
	defb 091h,0d1h,012h,0d2h,050h,051h,0a1h,080h,0a1h,0d1h,011h,010h,032h,0d2h,050h,051h	; 9510  ....PQ......2.PQ
	defb 0a1h,080h,0a1h,0d1h,011h,011h,0d2h,050h,051h,0a1h,080h,0a1h,0d1h,011h,010h,032h	; 9520  .......PQ......2
	defb 0d2h,050h,051h,0a1h,080h,0a1h,0d1h,011h,0feh,001h,0f2h,010h,0f1h,051h,0e9h,007h	; 9530  .PQ..........Q..
	defb 0eah,007h,0ech,0d1h,0c1h,020h,022h,010h,012h,020h,020h,020h,0d2h,091h,0d1h,012h	; 9540  ..... "..   ....
	defb 0fbh,002h,045h,095h,020h,022h,011h,0d2h,091h,0d1h,020h,022h,011h,0d2h,090h,0e9h	; 9550  ..E. ".... "....
	defb 005h,0d1h,021h,011h,021h,011h,0d2h,091h,0d1h,011h,021h,010h,0fdh,0dah,094h,0feh	; 9560  ..!.!.....!.....
	defb 001h,0f8h,023h,0e9h,007h,0ebh,008h,083h,0eah,00ch,0dbh,005h,0d4h,091h,0d3h,010h	; 9570  ..#.............
	defb 020h,021h,011h,062h,010h,021h,0d4h,0b1h,091h,0d3h,010h,020h,021h,011h,062h,010h	; 9580   !.b.!..... !.b.
	defb 021h,0d4h,0b1h,091h,0d3h,010h,020h,021h,011h,062h,010h,021h,0fbh,002h,091h,095h	; 9590  !..... !.b.!....
	defb 0d4h,0b1h,0d4h,001h,050h,030h,081h,041h,051h,021h,001h,001h,050h,030h,081h,041h	; 95a0  ....P0.AQ!..P0.A
	defb 051h,021h,001h,050h,030h,081h,041h,051h,021h,001h,001h,050h,030h,081h,041h,051h	; 95b0  Q!.P0.AQ!..P0.AQ
	defb 021h,0feh,001h,0f8h,023h,0e9h,007h,0ebh,008h,083h,0eah,00ch,0dbh,005h,0d4h,091h	; 95c0  !...#...........
	defb 0d3h,010h,020h,021h,011h,062h,010h,021h,0d4h,0b1h,0d4h,091h,0d3h,010h,020h,021h	; 95d0  .. !.b.!...... !
	defb 011h,062h,010h,021h,0d4h,0b1h,091h,0d3h,010h,020h,021h,011h,0d4h,091h,0d3h,010h	; 95e0  .b.!..... !.....
	defb 020h,021h,011h,0e9h,005h,0eah,00dh,0dbh,004h,0ebh,009h,094h,0d4h,091h,0d3h,011h	; 95f0   !..............
	defb 021h,011h,021h,011h,021h,011h,0fdh,06fh,095h,0feh,001h,0f8h,00bh,0f2h,008h,0f1h	; 9600  !.!.!..o........
	defb 053h,0e9h,007h,0eah,00ah,0dbh,002h,0c0h,0ebh,031h,050h,0d1h,020h,022h,010h,012h	; 9610  S........1P. "..
	defb 020h,020h,020h,0ddh,036h,042h,0d2h,091h,0d1h,012h,0fbh,004h,018h,096h,0dbh,001h	; 9620     .6B..........
	defb 0ddh,036h,042h,0d2h,050h,051h,0a1h,080h,0a1h,0d1h,011h,010h,032h,0d2h,050h,051h	; 9630  .6B.PQ......2.PQ
	defb 0a1h,080h,0a1h,0d1h,011h,011h,0d2h,050h,051h,0a1h,080h,0a1h,0d1h,011h,010h,032h	; 9640  .......PQ......2
	defb 0d2h,050h,051h,0a1h,080h,0a1h,0d1h,011h,010h,0feh,001h,0f8h,00bh,0f2h,008h,0f1h	; 9650  .PQ.............
	defb 053h,0e9h,007h,0eah,00ah,0dbh,002h,0d1h,0c0h,0ebh,031h,050h,020h,022h,010h,012h	; 9660  S.........1P "..
	defb 020h,020h,020h,0ddh,036h,042h,0d2h,091h,0d1h,012h,0fbh,002h,069h,096h,020h,022h	; 9670     .6B......i. "
	defb 011h,0d2h,091h,0d1h,020h,022h,011h,0d2h,090h,0e9h,005h,0ddh,026h,052h,0d1h,021h	; 9680  .... "......&R.!
	defb 011h,021h,011h,0d2h,091h,0d1h,011h,021h,011h,0fdh,009h,096h,0feh,001h,0f8h,002h	; 9690  .!.....!........
	defb 0f2h,008h,0f1h,053h,0e9h,007h,0eah,009h,0dbh,002h,0d2h,0c0h,0ebh,021h,050h,090h	; 96a0  ...S.........!P.
	defb 092h,070h,072h,090h,090h,090h,0ddh,026h,042h,041h,072h,0fbh,004h,0ach,096h,0f8h	; 96b0  .pr....&BAr.....
	defb 00bh,0d2h,000h,001h,051h,030h,051h,0d2h,091h,090h,0a2h,0d2h,000h,001h,051h,030h	; 96c0  ....Q0Q.......Q0
	defb 051h,081h,081h,0d2h,000h,001h,051h,030h,051h,0d2h,091h,090h,0a2h,0d2h,000h,001h	; 96d0  Q.....Q0Q.......
	defb 051h,030h,051h,081h,080h,0feh,001h,0f8h,002h,0f2h,008h,0f1h,053h,0e9h,007h,0eah	; 96e0  Q0Q.........S...
	defb 009h,0dbh,002h,0d2h,0c0h,0ebh,021h,050h,090h,092h,070h,072h,090h,090h,090h,0ddh	; 96f0  ......!P..pr....
	defb 026h,042h,041h,072h,0fbh,002h,0f5h,096h,090h,092h,071h,041h,090h,092h,071h,040h	; 9700  &BAr......qA..q@
	defb 0e9h,005h,0f8h,00bh,0ddh,026h,052h,091h,071h,091h,071h,041h,071h,091h,071h,0fdh	; 9710  .....&R.q.qAq.q.
	defb 09ch,096h,0feh,001h,0f8h,00dh,0f2h,008h,0f1h,053h,0e9h,007h,0eah,007h,0dbh,001h	; 9720  .........S......
	defb 0ebh,041h,050h,0d1h,090h,020h,010h,020h,090h,020h,010h,020h,0fbh,008h,034h,097h	; 9730  .AP.. . . . ..4.
	defb 0f8h,05ch,0eah,009h,0ddh,026h,042h,0d1h,0c0h,050h,051h,0a1h,080h,0a1h,0d0h,011h	; 9740  .\...&B..PQ.....
	defb 010h,032h,0d1h,050h,051h,0a1h,080h,0a1h,0d0h,011h,011h,0d1h,050h,051h,0a1h,080h	; 9750  .2.PQ.......PQ..
	defb 0a1h,0d0h,011h,010h,032h,0d1h,050h,051h,0a1h,080h,0a1h,0d0h,011h,010h,0feh,001h	; 9760  ....2.PQ........
	defb 0f8h,00dh,0f2h,008h,0f1h,053h,0e9h,007h,0ebh,041h,050h,0eah,007h,0dbh,001h,0d1h	; 9770  .....S...AP.....
	defb 090h,020h,010h,020h,090h,020h,010h,020h,0fbh,006h,07fh,097h,0eah,00ah,0f8h,05ch	; 9780  . . . . .......\
	defb 0ddh,016h,042h,0eeh,001h,0e9h,005h,0d1h,021h,011h,021h,011h,0d2h,091h,0d1h,011h	; 9790  ..B.....!.!.....
	defb 021h,011h,0efh,0fdh,022h,097h,0feh,004h,0e9h,006h,0d0h,000h,000h,000h,000h,0fbh	; 97a0  !..."...........
	defb 003h,0aah,097h,0feh,010h,091h,091h,0feh,004h,000h,000h,000h,000h,0fbh,002h,0b9h	; 97b0  ................
	defb 097h,000h,000h,031h,030h,031h,030h,0feh,004h,0e9h,006h,0d0h,001h,031h,001h,031h	; 97c0  ...1010......1.1
	defb 001h,031h,001h,031h,001h,031h,001h,031h,001h,031h,011h,031h,0fbh,003h,0cbh,097h	; 97d0  .1.1.1.1.1.1....
	defb 0feh,004h,0e9h,006h,0d0h,001h,031h,001h,031h,001h,031h,001h,031h,001h,031h,001h	; 97e0  ......1.1.1.1.1.
	defb 031h,001h,031h,011h,031h,0fbh,002h,0e4h,097h,090h,091h,091h,090h,000h,000h,000h	; 97f0  1.1.1...........
	defb 000h,000h,000h,0feh,010h,093h,0fdh,0a6h,097h,0feh,001h,0e9h,006h,0eah,006h,0ech	; 9800  ................
	defb 0d1h,003h,001h,000h,001h,021h,021h,0d3h,071h,071h,0d1h,032h,032h,051h,051h,0d3h	; 9810  .....!!.qq.22QQ.
	defb 071h,070h,071h,0feh,001h,0f2h,00bh,0f1h,053h,0e9h,006h,0eah,006h,0ech,0d1h,078h	; 9820  qpq.....S......x
	defb 050h,040h,000h,0d2h,074h,050h,040h,000h,0d3h,075h,0d2h,042h,072h,0d1h,000h,0d1h	; 9830  P@..tP@..u.Br...
	defb 077h,050h,040h,000h,0d2h,074h,050h,040h,000h,0d3h,075h,0d2h,072h,0d1h,002h,040h	; 9840  wP@..tP@..u.r..@
	defb 0d1h,077h,050h,040h,000h,0d2h,052h,020h,0e9h,004h,055h,043h,053h,073h,053h,071h	; 9850  .wP@..R ..UCSsSq
	defb 0feh,001h,0f2h,00bh,0f1h,052h,0e9h,006h,0eah,006h,0ech,0d2h,081h,0a0h,0d1h,000h	; 9860  .....R..........
	defb 020h,030h,020h,000h,0d2h,0a0h,080h,0a0h,080h,070h,050h,070h,050h,030h,023h,052h	; 9870   0 ......pPpP0#R
	defb 0a2h,0d1h,032h,082h,077h,050h,040h,000h,0d2h,071h,070h,0d1h,001h,020h,031h,034h	; 9880  ..2.wP@..qp.. 14
	defb 030h,051h,054h,050h,071h,071h,050h,078h,0fdh,009h,098h,0feh,001h,0f8h,085h,0c2h	; 9890  0QTPqqPx........
	defb 0e9h,006h,0eah,009h,0ebh,003h,020h,0d4h,00fh,0f8h,023h,0eah,00ch,0ebh,031h,041h	; 98a0  ...... ...#...1A
	defb 0d4h,002h,002h,001h,001h,0ebh,009h,087h,0d5h,071h,070h,071h,070h,0feh,001h,0f8h	; 98b0  .........qpqp...
	defb 023h,0e9h,006h,0eah,00ch,0dbh,003h,0ebh,009h,087h,0d4h,001h,0d3h,001h,0fbh,008h	; 98c0  #...............
	defb 0cah,098h,0d5h,0a1h,0d4h,0a1h,0fbh,008h,0d2h,098h,0d5h,091h,0d4h,091h,0fbh,004h	; 98d0  ................
	defb 0dah,098h,0d4h,021h,0d3h,021h,0d4h,021h,0d3h,021h,0d4h,041h,0d3h,041h,0d4h,041h	; 98e0  ...!.!.!.!.A.A.A
	defb 0d3h,041h,0feh,001h,0f8h,023h,0e9h,006h,0eah,00ch,0dbh,003h,0ebh,009h,087h,0d4h	; 98f0  .A...#..........
	defb 051h,0d3h,051h,0fbh,004h,0ffh,098h,0d4h,071h,0d3h,071h,0fbh,004h,007h,099h,0d4h	; 9900  Q.Q.....q.q.....
	defb 001h,0d3h,001h,0fbh,004h,00fh,099h,0d4h,031h,0d3h,031h,0d4h,031h,0d3h,030h,030h	; 9910  ........1.1.1.00
	defb 0d4h,051h,0d3h,051h,0d4h,051h,0d3h,050h,050h,000h,001h,001h,000h,009h,0fdh,09bh	; 9920  .Q.Q.Q.PP.......
	defb 098h,0feh,001h,0f8h,00bh,0e9h,006h,0eah,00ah,0ddh,047h,032h,0d1h,002h,001h,000h	; 9930  ..........G2....
	defb 001h,021h,021h,0f8h,047h,0d3h,071h,071h,0f8h,00bh,0d1h,032h,032h,051h,051h,0f8h	; 9940  .!!.G.qq...22QQ.
	defb 047h,0d3h,071h,070h,071h,070h,0feh,001h,0f8h,00bh,0f2h,00bh,0f1h,054h,0e9h,006h	; 9950  G.qpqp.......T..
	defb 0eah,00ah,0dbh,002h,0ebh,021h,070h,0d1h,077h,050h,040h,000h,0d2h,074h,050h,040h	; 9960  .....!p.wP@..tP@
	defb 000h,0ddh,036h,032h,0d3h,074h,0f8h,05ch,0edh,008h,0eah,00ah,0ebh,081h,060h,0d2h	; 9970  ..62.t.\......`.
	defb 042h,072h,0d1h,001h,0f8h,00bh,0ebh,021h,070h,0d1h,077h,050h,040h,000h,0d2h,074h	; 9980  Br.....!p.wP@..t
	defb 050h,040h,000h,0ddh,036h,032h,0d3h,074h,0f8h,05ch,0eah,00ah,0ebh,081h,060h,0d2h	; 9990  P@..62.t.\....`.
	defb 072h,0d1h,002h,041h,0f8h,05ch,0ebh,021h,070h,0d1h,077h,050h,040h,000h,0d2h,052h	; 99a0  r..A.\.!p.wP@..R
	defb 020h,040h,0e9h,004h,0f8h,015h,0d8h,0ddh,036h,032h,053h,043h,053h,073h,053h,073h	; 99b0   @......62SCSsSs
	defb 0feh,001h,0f8h,015h,0f2h,00bh,0f1h,053h,0e9h,006h,0eah,009h,0dbh,002h,0ebh,021h	; 99c0  .......S.......!
	defb 080h,0d2h,080h,0a0h,0d1h,000h,020h,030h,020h,000h,0d2h,0a0h,080h,0a0h,080h,070h	; 99d0  ...... 0 ......p
	defb 050h,070h,050h,030h,0dbh,001h,0f8h,00bh,0ddh,037h,032h,022h,052h,0a2h,0d1h,032h	; 99e0  PpP0.....72"R..2
	defb 083h,0dbh,002h,0ebh,021h,080h,077h,050h,040h,000h,0d2h,071h,070h,0d1h,001h,020h	; 99f0  ....!.wP@..qp..
	defb 031h,034h,030h,051h,054h,050h,071h,071h,050h,079h,0fdh,031h,099h,0feh,001h,0f8h	; 9a00  140QTPqqPy.1....
	defb 00bh,0e9h,006h,0eah,009h,0ddh,047h,032h,0d2h,092h,091h,090h,091h,0b1h,0b1h,0f8h	; 9a10  ......G2........
	defb 047h,0d4h,071h,071h,0f8h,00bh,0d1h,002h,002h,021h,021h,0f8h,047h,0d4h,071h,070h	; 9a20  G.qq.....!!.G.qp
	defb 071h,070h,0feh,001h,0eeh,001h,0f8h,00bh,0f2h,00bh,0f1h,054h,0e9h,006h,0eah,009h	; 9a30  qp.........T....
	defb 0dbh,002h,0ebh,021h,070h,0d1h,047h,000h,000h,0d2h,070h,044h,000h,000h,0d3h,070h	; 9a40  ...!p.G...pD...p
	defb 0ddh,036h,032h,044h,0f8h,00bh,0ebh,021h,070h,0d2h,002h,042h,071h,0d1h,047h,000h	; 9a50  .62D...!p..Bq.G.
	defb 000h,0d2h,070h,044h,000h,000h,0d3h,070h,0ddh,036h,032h,044h,0f8h,002h,0ebh,021h	; 9a60  ..pD...p.62D...!
	defb 070h,0d2h,002h,042h,071h,0d1h,007h,000h,000h,0d2h,090h,002h,0d3h,090h,090h,0e9h	; 9a70  p..Bq...........
	defb 004h,0f8h,002h,0d8h,0ddh,036h,032h,0d2h,003h,003h,003h,023h,023h,023h,0feh,001h	; 9a80  .....62....###..
	defb 0f8h,085h,0c2h,0f2h,00bh,0f1h,053h,0e9h,006h,0eah,00ah,0dch,0ebh,002h,050h,0d3h	; 9a90  ......S.......P.
	defb 00fh,0f8h,00bh,0eah,009h,0dbh,001h,0ddh,037h,032h,0d2h,002h,022h,052h,0a2h,0d1h	; 9aa0  ........72.."R..
	defb 033h,0dbh,002h,0ebh,021h,080h,047h,000h,000h,0d2h,070h,041h,040h,071h,050h,071h	; 9ab0  3...!.G...pA@qPq
	defb 074h,070h,091h,094h,0d1h,020h,041h,041h,020h,049h,0fdh,00dh,09ah,0feh,001h,0f8h	; 9ac0  tp... AA I......
	defb 00bh,0e9h,006h,0eah,009h,0ddh,047h,032h,0d2h,052h,051h,050h,051h,071h,071h,0d3h	; 9ad0  ......G2.RQPQqq.
	defb 021h,021h,0d2h,082h,082h,0a1h,0a1h,0d3h,021h,020h,021h,020h,0feh,001h,0f8h,00bh	; 9ae0  !!......! ! ....
	defb 0f2h,00bh,0f1h,054h,0e9h,006h,0eah,009h,0dbh,002h,0ebh,021h,070h,0d1h,007h,0d2h	; 9af0  ...T.......!p...
	defb 070h,070h,040h,004h,0f8h,01dh,0eah,006h,0ebh,001h,010h,051h,040h,000h,0ddh,015h	; 9b00  pp@........Q@...
	defb 032h,0d3h,073h,0f8h,05ch,0edh,008h,0eah,009h,0ebh,081h,060h,0d3h,072h,0d2h,002h	; 9b10  2.s.\......`.r..
	defb 041h,0f8h,00bh,0ebh,021h,070h,0d1h,007h,0d2h,070h,070h,040h,004h,0f8h,01dh,0eah	; 9b20  A...!p...pp@....
	defb 006h,0ebh,001h,010h,051h,040h,000h,0ddh,015h,032h,0d3h,073h,0f8h,05ch,0eah,009h	; 9b30  ....Q@...2.s.\..
	defb 0ebh,081h,060h,0d3h,072h,0d2h,002h,041h,0f8h,002h,0ebh,021h,070h,0d2h,097h,090h	; 9b40  ..`.r..A...!p...
	defb 090h,050h,0d3h,092h,050h,050h,0e9h,004h,0f8h,00bh,0d8h,0ddh,036h,032h,053h,043h	; 9b50  .P..PP......62SC
	defb 053h,073h,053h,073h,0feh,001h,0f8h,059h,0f2h,00bh,0f1h,053h,0e9h,006h,0eah,009h	; 9b60  SsSs...Y...S....
	defb 0dbh,002h,0ebh,021h,080h,0d3h,080h,0a0h,0d2h,000h,020h,030h,020h,000h,0d3h,0a0h	; 9b70  ...!...... 0 ...
	defb 080h,0a0h,080h,070h,050h,070h,050h,030h,0dbh,001h,0f8h,00bh,0ddh,037h,032h,072h	; 9b80  ...pPpP0.....72r
	defb 072h,0d2h,002h,052h,0a3h,0dbh,002h,0ebh,021h,080h,0d1h,007h,0d2h,070h,070h,040h	; 9b90  r..R....!....pp@
	defb 001h,000h,041h,020h,031h,034h,030h,051h,054h,0d2h,0a0h,0d1h,001h,001h,0d2h,0a0h	; 9ba0  ..A 140QT.......
	defb 0d1h,001h,0e9h,002h,0eah,003h,0ebh,001h,010h,0f8h,059h,0d2h,060h,050h,040h,030h	; 9bb0  ..........Y.`P@0
	defb 020h,010h,000h,0d3h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h,010h,000h	; 9bc0   .......p`P@0 ..
	defb 0d4h,0b0h,0a0h,090h,080h,070h,0fdh,0cdh,09ah,0feh,004h,0e9h,005h,0d0h,090h,000h	; 9bd0  .....p..........
	defb 001h,031h,091h,001h,031h,001h,001h,001h,011h,031h,001h,0fbh,006h,0deh,09bh,090h	; 9be0  .1..1....1......
	defb 000h,001h,031h,091h,031h,001h,090h,000h,001h,031h,091h,0feh,010h,093h,0feh,004h	; 9bf0  ..1.1....1......
	defb 001h,001h,001h,001h,001h,001h,0fbh,002h,0feh,09bh,090h,000h,001h,031h,091h,001h	; 9c00  .............1..
	defb 031h,001h,001h,001h,011h,031h,031h,0fdh,0d9h,09bh,0feh,001h,0f2h,016h,0f1h,051h	; 9c10  1....11........Q
	defb 0e9h,005h,0eah,007h,0ech,0d2h,033h,0a1h,031h,0a3h,03dh,0d2h,021h,091h,021h,093h	; 9c20  ......3.1.=.!.!.
	defb 02dh,0d2h,031h,0a1h,031h,0a3h,03dh,0d2h,061h,0d1h,011h,0d2h,061h,0d1h,053h,033h	; 9c30  -.1.1.=.a...a.S3
	defb 013h,001h,011h,0feh,001h,0f2h,016h,0f1h,051h,0e9h,005h,0eah,007h,0ech,0d2h,033h	; 9c40  ........Q......3
	defb 0a1h,031h,0a1h,031h,0eah,006h,0adh,0eah,007h,0d2h,021h,091h,021h,091h,021h,0eah	; 9c50  .1.1......!.!.!.
	defb 006h,09dh,0eah,007h,0d2h,011h,081h,0eah,006h,017h,0eah,007h,0d2h,001h,061h,0eah	; 9c60  ..............a.
	defb 006h,009h,0eah,006h,0d2h,0b1h,0b1h,0b1h,0b1h,0eah,001h,0b1h,0eah,006h,0a1h,0eah	; 9c70  ................
	defb 001h,0a1h,0eah,006h,0b1h,0eah,001h,0b3h,0eah,007h,0d1h,005h,0d1h,031h,073h,0eah	; 9c80  .............1s.
	defb 005h,06bh,0fdh,01ah,09ch,0feh,001h,0f8h,023h,0e9h,005h,0eah,00dh,0dbh,004h,0ebh	; 9c90  .k......#.......
	defb 071h,052h,0d4h,001h,061h,0a1h,0fbh,004h,0a2h,09ch,0d5h,0b1h,0d4h,051h,091h,0fbh	; 9ca0  qR..a........Q..
	defb 004h,0aah,09ch,001h,061h,0a1h,0fbh,004h,0b3h,09ch,0d4h,031h,0a1h,0d3h,011h,0fbh	; 9cb0  ....a......1....
	defb 004h,0bah,09ch,0d4h,001h,061h,0a1h,0fbh,004h,0c3h,09ch,0d5h,0b1h,0d4h,051h,091h	; 9cc0  .....a........Q.
	defb 0fbh,004h,0cbh,09ch,0d5h,081h,0d4h,041h,081h,0d5h,081h,0d4h,041h,081h,0d5h,071h	; 9cd0  .......A....A..q
	defb 0d4h,031h,071h,0d5h,071h,0d4h,031h,0dbh,001h,0ddh,057h,042h,073h,021h,021h,021h	; 9ce0  .1q.q.1...WBs!!!
	defb 023h,013h,025h,0dbh,003h,0eah,00eh,0ddh,026h,042h,03bh,0f8h,085h,0c3h,0eah,00ch	; 9cf0  #.%.....&B......
	defb 03dh,0fdh,095h,09ch,0feh,001h,0f8h,027h,0f2h,016h,0f1h,053h,0e9h,005h,0eah,009h	; 9d00  =......'...S....
	defb 0dbh,001h,0ddh,024h,032h,0d2h,031h,0a1h,031h,0a3h,0ddh,016h,032h,03dh,0ddh,024h	; 9d10  ...$2.1.1...2=.$
	defb 032h,0d2h,021h,091h,021h,093h,0ddh,016h,032h,02dh,0ddh,024h,032h,0d2h,031h,0a1h	; 9d20  2.!.!...2-.$2.1.
	defb 031h,0a3h,0ddh,016h,032h,03dh,0ddh,024h,032h,0d2h,061h,0d1h,011h,0d2h,061h,0d1h	; 9d30  1...2=.$2.a...a.
	defb 053h,033h,013h,001h,011h,011h,0feh,001h,0f8h,027h,0f2h,016h,0f1h,053h,0e9h,005h	; 9d40  S3.......'...S..
	defb 0eah,009h,0dbh,001h,0ddh,015h,032h,0d2h,031h,0a1h,031h,0a1h,031h,0edh,008h,0ddh	; 9d50  ......2.1.1.1...
	defb 086h,032h,0adh,0ddh,015h,032h,0d2h,021h,091h,021h,091h,021h,0ddh,086h,032h,09dh	; 9d60  .2...2.!.!.!..2.
	defb 0ddh,015h,032h,0d2h,011h,081h,017h,0d2h,001h,061h,009h,0d2h,0b1h,0b1h,0b1h,0b1h	; 9d70  ..2......a......
	defb 0eah,001h,0b1h,0eah,00ah,0a1h,0eah,001h,0a1h,0eah,00ah,0b1h,0eah,001h,0b3h,0eah	; 9d80  ................
	defb 00ah,0ddh,086h,032h,0e9h,00ah,0d1h,00ch,0fdh,004h,09dh,0feh,001h,0f8h,015h,0e9h	; 9d90  ...2............
	defb 005h,0eah,008h,0ddh,037h,032h,0d1h,0c1h,033h,033h,031h,0ebh,081h,010h,0f8h,085h	; 9da0  ....72..331.....
	defb 0c2h,0eah,005h,0d2h,03bh,0f8h,015h,0eah,008h,0ddh,037h,032h,0d1h,0c1h,023h,023h	; 9db0  ..........72..##
	defb 021h,0ebh,081h,010h,0f8h,085h,0c2h,0eah,005h,0d2h,02bh,0f8h,015h,0eah,008h,0ddh	; 9dc0  !.........+.....
	defb 037h,032h,0d1h,0c1h,033h,033h,031h,0ebh,081h,010h,0f8h,085h,0c2h,0eah,005h,0d2h	; 9dd0  72..331.........
	defb 03bh,0eeh,001h,0f8h,01dh,0eah,009h,0ddh,024h,032h,0d2h,061h,0d1h,011h,0d2h,061h	; 9de0  ........$2.a...a
	defb 0efh,0f8h,00bh,0d2h,0a3h,083h,063h,051h,061h,061h,0feh,001h,0f8h,027h,0f2h,016h	; 9df0  ......cQaa...'..
	defb 0f1h,053h,0e9h,005h,0eah,008h,0dbh,001h,0ddh,015h,032h,0d3h,0a1h,0d2h,031h,0d3h	; 9e00  .S........2...1.
	defb 0a1h,0d2h,031h,0d3h,0a1h,0d2h,031h,0f8h,023h,0eah,006h,0ebh,002h,040h,0d1h,031h	; 9e10  ..1...1.#....@.1
	defb 0a1h,0eah,008h,031h,0a1h,0eah,005h,031h,0a1h,0f8h,027h,0eah,008h,0ddh,015h,032h	; 9e20  ...1...1..'....2
	defb 0d3h,091h,0d2h,021h,0d3h,091h,0d2h,021h,0d3h,091h,0d2h,021h,0f8h,023h,0eah,006h	; 9e30  ...!...!...!.#..
	defb 0ebh,002h,040h,0d1h,021h,091h,0eah,008h,021h,091h,0eah,005h,021h,091h,0f8h,027h	; 9e40  ..@.!...!...!..'
	defb 0eah,006h,0eeh,001h,0ddh,005h,032h,0d2h,011h,081h,011h,0eah,008h,083h,0d1h,011h	; 9e50  ......2.........
	defb 0eah,006h,0d2h,001h,061h,001h,0eah,008h,0d2h,063h,0d1h,003h,0feh,001h,0f8h,027h	; 9e60  ....a....c.....'
	defb 0f2h,016h,0f1h,053h,0e9h,005h,0eah,009h,0ddh,015h,032h,0efh,0d2h,061h,061h,061h	; 9e70  ...S......2..aaa
	defb 061h,0eah,001h,061h,0eah,00ah,051h,0eah,001h,051h,0eah,00ah,061h,0eah,001h,063h	; 9e80  a..a..Q..Q..a..c
	defb 0eah,00ah,075h,0f8h,00bh,0d1h,001h,033h,0edh,008h,0ddh,086h,032h,00dh,0fdh,09bh	; 9e90  ..u....3....2...
	defb 09dh,0feh,001h,0f8h,056h,0f2h,010h,0f1h,053h,0e9h,005h,0eah,00ah,0ddh,024h,032h	; 9ea0  ....V...S.....$2
	defb 0dbh,001h,0d3h,0a1h,0d2h,031h,0d3h,0a1h,0d2h,033h,0d3h,0a1h,0eah,007h,0f8h,027h	; 9eb0  .....1...3.....'
	defb 0ebh,002h,040h,0d2h,0a1h,0d1h,031h,0d2h,0a1h,0d1h,033h,0d2h,0a1h,0f8h,056h,0eah	; 9ec0  ..@...1...3...V.
	defb 00ah,0ddh,024h,032h,0d3h,091h,0d2h,021h,0d3h,091h,0d2h,023h,0d3h,091h,0f8h,027h	; 9ed0  ..$2...!...#...'
	defb 0eah,007h,0ebh,002h,040h,0d2h,091h,0d1h,021h,0d2h,091h,0d1h,023h,0d2h,091h,0f8h	; 9ee0  ....@...!...#...
	defb 056h,0eah,00ah,0ddh,024h,032h,0d3h,0a1h,0d2h,031h,0d3h,0a1h,0d2h,033h,0d3h,0a1h	; 9ef0  V...$2...1...3..
	defb 0f8h,027h,0eah,007h,0ebh,002h,040h,0d2h,0a1h,0d1h,031h,0d2h,0a1h,0d1h,033h,0d2h	; 9f00  .'....@...1...3.
	defb 0a1h,0eah,009h,0f8h,00bh,0ddh,024h,032h,0d2h,031h,0a1h,031h,0d1h,013h,003h,0d2h	; 9f10  ......$2.1.1....
	defb 0a3h,081h,0a1h,0a1h,0feh,001h,0f8h,023h,0f2h,016h,0f1h,053h,0e9h,005h,0eah,004h	; 9f20  .......#...S....
	defb 0dbh,001h,0ebh,001h,010h,0c1h,0d1h,031h,0a1h,0fbh,006h,036h,09fh,021h,091h,0fbh	; 9f30  .......1...6.!..
	defb 005h,03dh,09fh,021h,0f8h,00bh,0ddh,015h,032h,0eah,009h,0d3h,081h,0d2h,011h,0d3h	; 9f40  .=.!....2.......
	defb 087h,0d3h,071h,0d2h,001h,0d3h,067h,0c1h,0d2h,021h,021h,021h,021h,0eah,001h,021h	; 9f50  ..q...g..!!!!..!
	defb 0eah,00ah,011h,0eah,001h,011h,0eah,00ah,021h,0eah,001h,023h,0eah,00ah,035h,0d1h	; 9f60  ........!..#..5.
	defb 031h,073h,0ddh,086h,032h,0edh,008h,06dh,0fdh,0a1h,09eh,0feh,004h,0e9h,005h,0d0h	; 9f70  1s..2..m........
	defb 091h,000h,000h,031h,091h,011h,031h,0fbh,00fh,07fh,09fh,091h,000h,000h,031h,091h	; 9f80  ...1..1.......1.
	defb 0feh,010h,093h,0feh,004h,0e9h,005h,0d0h,091h,000h,000h,031h,091h,031h,091h,0fbh	; 9f90  ...........1.1..
	defb 00ch,097h,09fh,091h,031h,091h,031h,091h,031h,0fbh,004h,0a3h,09fh,090h,000h,030h	; 9fa0  ....1.1.1......0
	defb 000h,0fbh,004h,0adh,09fh,091h,031h,0feh,010h,091h,091h,0fdh,07bh,09fh,0feh,001h	; 9fb0  ......1.....{...
	defb 0f2h,010h,0f1h,053h,0e9h,00ah,0eah,007h,0ech,0d2h,041h,090h,040h,091h,042h,040h	; 9fc0  ...S......A.@.B@
	defb 061h,078h,040h,060h,070h,060h,040h,090h,040h,091h,042h,090h,0b1h,0d1h,007h,0d2h	; 9fd0  ax@`p`@.@.B.....
	defb 0b0h,0d1h,000h,0d2h,0b0h,090h,070h,090h,0d1h,020h,0d2h,090h,0d1h,021h,0d2h,092h	; 9fe0  ......p.. ...!..
	defb 0d1h,020h,000h,0d2h,0b0h,090h,0d1h,000h,050h,000h,051h,002h,050h,040h,020h,000h	; 9ff0  . ......P.Q.P@ .
	defb 046h,020h,070h,000h,050h,0d2h,0b0h,0d1h,04ah,0feh,001h,0f2h,010h,0f1h,052h,0e9h	; a000  F p.P...J.....R.
	defb 00ah,0eah,007h,0ech,0d1h,001h,001h,003h,031h,031h,020h,0f8h,014h,0d2h,001h,021h	; a010  ........11 ....!
	defb 031h,021h,001h,022h,0b1h,0b1h,0d1h,020h,011h,020h,010h,0d2h,0b0h,090h,0d3h,0b1h	; a020  1!."... . ......
	defb 0d2h,011h,021h,011h,021h,012h,0d1h,001h,002h,070h,070h,070h,070h,060h,070h,0d2h	; a030  ..!.!....pppp`p.
	defb 001h,021h,031h,021h,031h,050h,0eah,00bh,0dbh,004h,0ddh,007h,032h,0d1h,004h,000h	; a040  .!1!1P......2...
	defb 0d2h,094h,090h,053h,040h,030h,021h,011h,001h,0dbh,003h,0dbh,006h,00bh,0dch,0fdh	; a050  ...S@0!.........
	defb 0beh,09fh,0feh,001h,0f8h,028h,0e9h,005h,0ebh,007h,076h,0eah,009h,0dbh,002h,0d5h	; a060  .....(....v.....
	defb 091h,0d4h,041h,0d5h,091h,0d4h,041h,0fbh,003h,06fh,0a0h,0d4h,001h,071h,0fbh,004h	; a070  ..A...A..o...q..
	defb 07bh,0a0h,001h,0d5h,0b1h,0d4h,061h,0d5h,0b1h,0d5h,091h,0d4h,041h,0fbh,006h,089h	; a080  {.....a.....A...
	defb 0a0h,001h,071h,0fbh,006h,091h,0a0h,021h,091h,0fbh,006h,097h,0a0h,0d4h,051h,0d3h	; a090  ..q....!......Q.
	defb 001h,0fbh,006h,09dh,0a0h,0d4h,041h,0b1h,0fbh,006h,0a5h,0a0h,0d5h,0b1h,0d4h,041h	; a0a0  ......A........A
	defb 0d5h,0b1h,0d4h,021h,0d5h,0b1h,0d4h,041h,0d5h,0b1h,0d4h,041h,0d5h,0b1h,0d4h,021h	; a0b0  ...!...A...A...!
	defb 0d5h,0b1h,0d4h,041h,0feh,001h,0f8h,028h,0e9h,005h,0ebh,007h,076h,0eah,009h,0dbh	; a0c0  ...A...(....v...
	defb 002h,0d5h,051h,0d4h,001h,0d5h,051h,0d4h,031h,0d5h,051h,0d4h,051h,0fbh,002h,0d1h	; a0d0  ..Q...Q.1.Q.Q...
	defb 0a0h,0d5h,051h,0d4h,001h,0d5h,071h,0d4h,021h,0d5h,081h,0d4h,031h,0d5h,071h,0d4h	; a0e0  ..Q...q.!...1.q.
	defb 021h,0d5h,081h,0d4h,031h,0d5h,071h,0d4h,021h,0d5h,041h,0b1h,041h,0d4h,021h,0d5h	; a0f0  !...1.q.!.A.A.!.
	defb 041h,0d4h,041h,0fbh,002h,0f9h,0a0h,0d5h,041h,0b1h,061h,0d4h,011h,0d5h,071h,0d4h	; a100  A.A.....A.a...q.
	defb 021h,0d5h,061h,0d4h,011h,0d5h,071h,0d4h,021h,0d5h,061h,0d4h,011h,0d5h,051h,0d4h	; a110  !.a...q.!.a...Q.
	defb 001h,0d5h,051h,0d4h,031h,0d5h,051h,0d4h,051h,0d5h,051h,0fbh,002h,01fh,0a1h,0feh	; a120  ..Q.1.Q.Q.Q.....
	defb 001h,0f8h,028h,0e9h,005h,0ebh,007h,076h,0eah,009h,0dbh,002h,0d4h,001h,0d5h,071h	; a130  ..(....v.......q
	defb 0d4h,021h,0d5h,081h,0d4h,031h,0d5h,071h,0d4h,021h,0d5h,081h,0d4h,031h,0d5h,0a1h	; a140  .!...1.q.!...1..
	defb 0d4h,031h,0d5h,091h,0d4h,041h,0d5h,091h,0d4h,071h,0d5h,091h,0d4h,091h,0d5h,061h	; a150  .1...A...q.....a
	defb 0d4h,011h,0d5h,061h,0d4h,041h,0d5h,061h,0d4h,061h,0d5h,031h,0a1h,031h,0d4h,011h	; a160  ...a.A.a.a.1.1..
	defb 0d5h,031h,0d4h,031h,0d5h,001h,071h,001h,0a1h,001h,0d4h,001h,0d5h,091h,0d4h,041h	; a170  .1.1..q........A
	defb 0d5h,091h,0d4h,071h,0d5h,091h,0d4h,091h,0fbh,002h,07ch,0a1h,0fdh,062h,0a0h,0feh	; a180  ...q......|..b..
	defb 001h,0f8h,027h,0f2h,010h,0f1h,053h,0e9h,00ah,0eah,009h,0dbh,002h,0ebh,001h,051h	; a190  ..'...S........Q
	defb 0d2h,040h,090h,040h,091h,042h,040h,061h,078h,040h,060h,070h,060h,040h,090h,040h	; a1a0  .@.@.B@ax@`p`@.@
	defb 091h,042h,090h,0b1h,0d1h,007h,0f8h,047h,0d2h,0b0h,0d1h,000h,0d2h,0b0h,090h,070h	; a1b0  .B.....G.......p
	defb 090h,0d1h,020h,0d2h,090h,0d1h,021h,0d2h,092h,0d1h,020h,000h,0d2h,0b0h,090h,0d1h	; a1c0  .. ...!... .....
	defb 000h,050h,000h,051h,002h,050h,040h,020h,000h,044h,0ech,0eah,002h,041h,0eah,009h	; a1d0  .P.Q.P@ .D...A..
	defb 0ebh,011h,050h,020h,070h,000h,050h,0d2h,0b0h,0d1h,049h,0ech,0eah,001h,041h,0feh	; a1e0  ..P p.P...I...A.
	defb 001h,0f8h,047h,0f2h,010h,0f1h,053h,0e9h,00ah,0eah,00ah,0dbh,002h,0ddh,037h,032h	; a1f0  ..G...S.......72
	defb 0d1h,000h,001h,003h,031h,031h,020h,0f8h,00bh,0ddh,026h,042h,0d2h,001h,021h,031h	; a200  ....11 ...&B..!1
	defb 021h,001h,0ddh,037h,032h,022h,0f8h,047h,0b1h,0b1h,0d1h,020h,011h,020h,010h,0d2h	; a210  !..72".G... . ..
	defb 0b0h,090h,0f8h,00bh,0ddh,026h,042h,0d3h,0b1h,0d2h,011h,021h,011h,021h,0ddh,037h	; a220  .....&B....!.!.7
	defb 032h,012h,0f8h,047h,0d1h,001h,002h,070h,070h,070h,070h,060h,070h,0f8h,00bh,0ddh	; a230  2..G...pppp`p...
	defb 026h,042h,0d2h,001h,021h,031h,021h,031h,051h,0f8h,00bh,0d6h,001h,001h,0ddh,027h	; a240  &B..!1!1Q......'
	defb 032h,0d1h,094h,090h,064h,060h,033h,020h,010h,0ddh,026h,032h,001h,0d2h,0b1h,0a1h	; a250  2...d`3 ..&2....
	defb 0dbh,003h,0ddh,027h,032h,099h,0ech,0eah,002h,091h,0fdh,08fh,0a1h,0feh,001h,0f8h	; a260  ...'2...........
	defb 00bh,0f2h,010h,0f1h,053h,0e9h,00ah,0eah,00ah,0dbh,002h,0ebh,011h,050h,0d2h,000h	; a270  ....S........P..
	defb 040h,000h,041h,002h,0d3h,090h,0b1h,0d2h,048h,000h,020h,040h,020h,000h,040h,000h	; a280  @.A.....H. @ .@.
	defb 041h,002h,040h,071h,077h,0eah,009h,0f8h,047h,0d2h,070h,090h,070h,060h,040h,060h	; a290  A.@qw...G.p.p`@`
	defb 090h,060h,091h,062h,090h,090h,060h,060h,0d2h,090h,0d1h,000h,0d2h,090h,0d1h,001h	; a2a0  .`.b..``........
	defb 0d2h,092h,090h,090h,090h,090h,0b4h,0ech,0eah,002h,0b1h,0eah,009h,0ebh,011h,050h	; a2b0  ...............P
	defb 0b0h,0d1h,020h,0d2h,070h,0b0h,070h,0b5h,0ebh,021h,080h,0f8h,00dh,0eah,00ch,0d4h	; a2c0  .. .p.p..!......
	defb 0b0h,0d3h,040h,0d4h,0b0h,0d3h,020h,0d4h,0b0h,0d3h,040h,0feh,001h,0f8h,00bh,0f2h	; a2d0  ..@... ...@.....
	defb 010h,0f1h,053h,0e9h,00ah,0eah,00ah,0dbh,002h,0ddh,037h,032h,0d2h,080h,081h,083h	; a2e0  ..S.......72....
	defb 0d1h,001h,001h,0d2h,0a0h,0f8h,014h,0ddh,026h,042h,0d3h,081h,0a1h,0d2h,001h,0d3h	; a2f0  ........&B......
	defb 0a1h,081h,0ddh,037h,032h,0a2h,0f8h,00bh,0d2h,071h,071h,0b0h,091h,0b0h,090h,070h	; a300  ...72....qq....p
	defb 060h,0f8h,014h,0ddh,026h,042h,0d3h,071h,091h,0b1h,091h,0b1h,0ddh,037h,032h,092h	; a310  `...&B.q.....72.
	defb 0f8h,00bh,0d2h,081h,082h,0d1h,030h,030h,030h,030h,020h,030h,0f8h,014h,0ddh,026h	; a320  ......0000 0...&
	defb 042h,0d3h,081h,0a1h,0d2h,001h,0d3h,0a1h,0d2h,001h,021h,0f8h,00bh,0d6h,002h,001h	; a330  B.........!.....
	defb 0ddh,027h,032h,0d1h,044h,040h,014h,010h,0d2h,0a3h,0ddh,026h,032h,090h,080h,071h	; a340  .'2.D@.....&2..q
	defb 061h,051h,0dbh,003h,0ddh,027h,032h,049h,0ech,0eah,001h,041h,0fdh,06dh,0a2h,0feh	; a350  aQ...'2I...A.m..
	defb 001h,0eeh,001h,0f8h,00bh,0f2h,010h,0f1h,053h,0e9h,00ah,0eah,00ah,0dbh,002h,0ddh	; a360  ........S.......
	defb 027h,032h,0d3h,095h,0d3h,092h,0b2h,0ddh,026h,032h,0d2h,000h,040h,000h,041h,003h	; a370  '2......&2..@.A.
	defb 0d3h,0b0h,0d2h,000h,0d3h,0b0h,0ddh,027h,032h,095h,0d3h,092h,0d2h,002h,0ddh,026h	; a380  .......'2......&
	defb 032h,040h,070h,040h,071h,041h,040h,060h,040h,020h,000h,022h,020h,090h,020h,092h	; a390  2@p@qA@`@ ." . .
	defb 022h,052h,050h,0d1h,000h,0d2h,050h,0d1h,002h,0d2h,052h,090h,0b0h,090h,0b0h,090h	; a3a0  "RP...P...R.....
	defb 0b0h,096h,0b0h,090h,0b0h,090h,0b0h,0ebh,021h,080h,0f8h,01dh,0d3h,0b0h,0d2h,040h	; a3b0  ........!......@
	defb 0d3h,0b0h,0d2h,020h,0d3h,0b0h,0d2h,040h,0feh,001h,0f8h,00bh,0f2h,010h,0f1h,053h	; a3c0  ... ...@.......S
	defb 0e9h,00ah,0eah,00ah,0dbh,002h,0ddh,037h,032h,0d2h,050h,051h,053h,081h,081h,070h	; a3d0  .......72.PQS..p
	defb 0f8h,01dh,0e9h,005h,0eah,009h,0d3h,051h,0d2h,001h,0d3h,071h,0d2h,021h,0d3h,081h	; a3e0  .......Q...q.!..
	defb 0d2h,031h,0d3h,071h,0d2h,021h,0d3h,081h,0d2h,031h,0d3h,071h,0d2h,023h,0e9h,00ah	; a3f0  .1.q.!...1.q.#..
	defb 0eah,00ah,0f8h,00bh,041h,041h,070h,041h,070h,040h,020h,020h,0f8h,01dh,0e9h,005h	; a400  ....AApAp@  ....
	defb 0eah,009h,0d3h,041h,0b1h,061h,0d2h,011h,0d3h,071h,0d2h,021h,0d3h,061h,0d2h,011h	; a410  ...A.a...q.!.a..
	defb 0d3h,071h,0d2h,021h,0d3h,061h,0d2h,013h,0feh,001h,0f8h,00bh,0f2h,010h,0f1h,053h	; a420  .q.!.a.........S
	defb 0e9h,00ah,0eah,00ah,0dbh,002h,0ddh,037h,032h,0d2h,031h,032h,0d1h,000h,000h,000h	; a430  .......72.12....
	defb 000h,000h,000h,0f8h,047h,0d3h,051h,071h,081h,071h,081h,0a1h,0eah,007h,0f8h,015h	; a440  ....G.Qq.q......
	defb 0d6h,001h,001h,0ebh,001h,050h,0e9h,005h,0d3h,090h,0d2h,000h,040h,090h,0d1h,000h	; a450  .....P......@...
	defb 040h,090h,040h,000h,0d2h,090h,040h,000h,0d3h,060h,090h,0d2h,010h,060h,090h,0d1h	; a460  @.@...@..`...`..
	defb 010h,060h,010h,0d2h,090h,060h,010h,0d3h,090h,030h,0a0h,0d2h,010h,030h,070h,0a0h	; a470  .`...`...0...0p.
	defb 0d1h,030h,010h,0d2h,0a0h,030h,010h,0d3h,0a0h,000h,070h,0a0h,0d2h,000h,070h,0a0h	; a480  .0...0....p...p.
	defb 0d1h,000h,0d2h,0a0h,070h,000h,0d3h,0a0h,070h,0d4h,090h,0d3h,000h,040h,090h,0d2h	; a490  ....p...p....@..
	defb 000h,040h,090h,0d1h,000h,040h,090h,040h,000h,0d2h,090h,040h,000h,0d3h,090h,040h	; a4a0  .@...@.@...@...@
	defb 000h,0d4h,090h,0d3h,000h,040h,090h,0d2h,000h,040h,0fdh,05fh,0a3h,0feh,004h,0e9h	; a4b0  .....@...@._....
	defb 005h,000h,000h,091h,031h,091h,0fbh,007h,0c1h,0a4h,001h,031h,091h,031h,000h,000h	; a4c0  ....1......1.1..
	defb 091h,031h,091h,0fbh,006h,0ceh,0a4h,000h,000h,091h,031h,031h,091h,031h,031h,030h	; a4d0  .1........11.110
	defb 030h,000h,000h,091h,031h,091h,0fbh,007h,0e1h,0a4h,001h,031h,091h,031h,000h,000h	; a4e0  0...1......1.1..
	defb 091h,031h,091h,0fbh,007h,0eeh,0a4h,001h,031h,031h,030h,030h,031h,011h,031h,011h	; a4f0  .1......11001.1.
	defb 031h,011h,031h,011h,0e9h,005h,030h,031h,030h,001h,000h,000h,031h,030h,030h,0fdh	; a500  1.1...010...100.
	defb 0bdh,0a4h,0feh,001h,0f2h,00bh,0f1h,051h,0e9h,005h,0eah,007h,0ech,0d1h,007h,0d2h	; a510  .......Q........
	defb 075h,0d1h,003h,0d2h,0a5h,075h,053h,0d1h,005h,0d2h,075h,040h,070h,0d1h,000h,040h	; a520  u....uS...u@p..@
	defb 059h,043h,021h,005h,0d2h,075h,0d1h,003h,0d2h,0a5h,075h,051h,07eh,030h,050h,07ah	; a530  YC!..u....uQ~0Pz
	defb 020h,040h,050h,070h,0feh,001h,0f2h,00bh,0f1h,051h,0e9h,005h,0eah,007h,0ech,0d1h	; a540   @Pp.....Q......
	defb 007h,0d2h,075h,0d1h,003h,0d2h,0a5h,075h,053h,0d1h,005h,0d2h,075h,000h,040h,070h	; a550  ..u....uS...u.@p
	defb 0d1h,000h,0eah,008h,0d2h,053h,0a1h,053h,0a2h,0eah,007h,0d2h,0a0h,0d1h,000h,020h	; a560  .....S.S.......
	defb 035h,0d2h,0a5h,0a0h,0d1h,000h,020h,040h,055h,015h,010h,030h,051h,07bh,000h,020h	; a570  5..... @U..0Q{.
	defb 040h,050h,07bh,000h,020h,040h,050h,0e9h,001h,0d1h,0ach,09ch,08dh,07ch,06ch,05dh	; a580  @P{. @P......|l]
	defb 0e9h,005h,040h,031h,020h,015h,0fdh,012h,0a5h,0feh,001h,0f8h,023h,0e9h,005h,0dch	; a590  ..@1 .......#...
	defb 0ebh,009h,096h,0eah,00dh,0dbh,004h,0d3h,001h,0d4h,0b1h,091h,071h,0fbh,002h,0a7h	; a5a0  ............q...
	defb 0a5h,0a1h,091h,071h,051h,0fbh,002h,0b1h,0a5h,0d3h,001h,0d4h,0b1h,091h,071h,0fbh	; a5b0  ...qQ.........q.
	defb 002h,0b9h,0a5h,051h,041h,021h,001h,0fbh,002h,0c3h,0a5h,0d3h,001h,0d4h,0b1h,091h	; a5c0  ...QA!..........
	defb 071h,0fbh,002h,0cbh,0a5h,0a1h,091h,071h,051h,0fbh,002h,0d5h,0a5h,0d4h,031h,021h	; a5d0  q......qQ.....1!
	defb 001h,0d5h,0a1h,0fbh,002h,0ddh,0a5h,0d4h,021h,001h,0d5h,0b1h,091h,0d4h,071h,051h	; a5e0  ........!.....qQ
	defb 041h,021h,0feh,001h,0f8h,023h,0e9h,005h,0ebh,009h,096h,0eah,00dh,0d3h,001h,0d4h	; a5f0  A!...#..........
	defb 0b1h,091h,071h,0fbh,002h,0fdh,0a5h,0a1h,091h,071h,051h,0fbh,002h,007h,0a6h,0d3h	; a600  ..q......qQ.....
	defb 001h,0d4h,0b1h,091h,071h,0fbh,002h,00fh,0a6h,0a1h,091h,071h,051h,0a1h,081h,071h	; a610  ....q......qQ..q
	defb 051h,0d3h,031h,021h,001h,0d4h,0a1h,0fbh,002h,021h,0a6h,0d3h,011h,001h,0d4h,0a1h	; a620  Q.1!.....!......
	defb 081h,0fbh,002h,02bh,0a6h,0d4h,071h,021h,071h,0d3h,021h,0d4h,071h,0d3h,021h,071h	; a630  ...+..q!q.!.q.!q
	defb 021h,0d4h,071h,021h,071h,0d3h,021h,0d4h,071h,0d3h,021h,071h,021h,0e9h,002h,0dbh	; a640  !.q!q.!.q.!q!...
	defb 003h,0d4h,079h,079h,079h,079h,0e9h,005h,070h,071h,070h,0ebh,001h,010h,0ddh,036h	; a650  ..yyyy..pqp....6
	defb 042h,077h,0fdh,099h,0a5h,0feh,001h,0f8h,047h,0f2h,00bh,0f1h,053h,0e9h,005h,0eah	; a660  Bw......G...S...
	defb 00ah,0dbh,001h,0ebh,021h,051h,0d1h,005h,0d2h,075h,0d1h,003h,0d2h,0a5h,075h,053h	; a670  ....!Q...u....uS
	defb 0d1h,005h,0d2h,075h,040h,070h,0d1h,000h,040h,057h,0ech,0eah,001h,051h,0eah,00ah	; a680  ...u@p..@W...Q..
	defb 0ebh,021h,051h,043h,021h,005h,0d2h,075h,0d1h,003h,0d2h,0a5h,075h,051h,07ah,0ech	; a690  .!QC!..u....uQz.
	defb 0eah,002h,071h,0eah,001h,071h,0eah,009h,0ebh,021h,051h,030h,050h,07ah,020h,040h	; a6a0  ..q..q...!Q0Pz @
	defb 050h,070h,090h,0b0h,0feh,001h,0f8h,047h,0f2h,00bh,0f1h,053h,0e9h,005h,0eah,00ah	; a6b0  Pp.....G...S....
	defb 0dbh,001h,0ebh,021h,051h,0d1h,005h,0d2h,075h,0d1h,003h,0d2h,0a5h,075h,053h,0d1h	; a6c0  ...!Q...u....uS.
	defb 005h,0d2h,075h,000h,040h,070h,0d1h,000h,02ah,0ech,0eah,001h,021h,0eah,00ah,0ebh	; a6d0  ..u.@p..*...!...
	defb 021h,051h,0d2h,0a0h,0d1h,000h,020h,035h,0d2h,0a5h,0a0h,0d1h,000h,020h,040h,055h	; a6e0  !Q.... 5..... @U
	defb 015h,010h,030h,051h,0ebh,021h,040h,079h,0ech,0eah,002h,071h,0eah,00ah,0ebh,021h	; a6f0  ..0Q.!@y...q...!
	defb 051h,000h,020h,040h,050h,0ebh,021h,040h,079h,0ech,0eah,002h,071h,0eah,00ah,0ebh	; a700  Q. @P.!@y...q...
	defb 021h,051h,000h,020h,040h,050h,0e9h,001h,0f8h,00bh,0ddh,035h,032h,0d1h,0ach,09ch	; a710  !Q. @P.....52...
	defb 08dh,07ch,06ch,05dh,0e9h,005h,040h,031h,020h,0ddh,027h,032h,015h,0ech,0eah,002h	; a720  .|l]..@1 .'2....
	defb 011h,0fdh,065h,0a6h,0feh,001h,0eeh,001h,0f8h,01dh,0f2h,00bh,0f1h,053h,0e9h,005h	; a730  ..e..........S..
	defb 0eah,008h,0dbh,001h,0ddh,016h,032h,0d2h,025h,049h,005h,029h,025h,045h,0f8h,00bh	; a740  ......2.%I.)%E..
	defb 0d2h,041h,070h,0d1h,000h,0f8h,01dh,0eah,008h,0ddh,026h,032h,053h,001h,0d2h,095h	; a750  .Ap.......&2S...
	defb 053h,0f8h,01dh,0eah,008h,0d2h,025h,049h,005h,029h,0eah,005h,0ebh,001h,020h,0f8h	; a760  S.....%I.).... .
	defb 00dh,0d3h,0a5h,0d2h,031h,0d3h,0a3h,0d2h,031h,0a0h,0efh,0f8h,00bh,030h,050h,070h	; a770  ....1...1....0Pp
	defb 0eeh,001h,0f8h,00dh,091h,0d2h,021h,0d3h,091h,0b1h,0f8h,00bh,0eah,009h,0ebh,021h	; a780  ......!........!
	defb 051h,0d2h,050h,070h,090h,0b0h,0d1h,000h,020h,0feh,001h,0f8h,00bh,0f2h,00bh,0f1h	; a790  Q.Pp.... .......
	defb 053h,0e9h,005h,0eah,009h,0dbh,001h,0ebh,021h,050h,0d2h,045h,005h,043h,025h,0d3h	; a7a0  S.......!P.E.C%.
	defb 0a5h,093h,0d2h,045h,005h,0d3h,040h,070h,0d2h,000h,040h,0aah,0ech,0eah,001h,0a1h	; a7b0  ...E..@p..@.....
	defb 0f8h,00bh,0eah,009h,0ebh,021h,050h,0d2h,020h,050h,080h,075h,035h,0d2h,030h,050h	; a7c0  .....!P. P.u5.0P
	defb 070h,090h,0d1h,015h,0d2h,055h,0d2h,050h,0d1h,010h,0d2h,081h,0ddh,026h,042h,0d2h	; a7d0  p....U.P.....&B.
	defb 095h,075h,0ebh,021h,050h,0d2h,050h,070h,090h,0b0h,0ddh,026h,042h,0d2h,095h,075h	; a7e0  .u.!P.Pp...&B..u
	defb 0ebh,021h,050h,0d2h,050h,070h,090h,0b0h,0e9h,001h,0ddh,035h,032h,0d1h,03ch,02ch	; a7f0  .!P.Pp.....52.<,
	defb 01dh,00ch,0d2h,0bch,0adh,0e9h,005h,090h,081h,070h,0ddh,027h,032h,075h,0ech,0eah	; a800  .........p.'2u..
	defb 002h,071h,0fdh,034h,0a7h,0feh,001h,0f8h,00bh,0f2h,00bh,0f1h,053h,0e9h,005h,0eah	; a810  .q.4........S...
	defb 00ah,0dbh,001h,0ebh,021h,051h,0d2h,075h,045h,073h,055h,025h,023h,075h,045h,000h	; a820  ....!Q.uEsU%#uE.
	defb 040h,070h,0d1h,000h,0d2h,0a7h,0ech,0eah,001h,0a1h,0eah,00ah,0ebh,021h,051h,0d1h	; a830  @p...........!Q.
	defb 003h,0d2h,0a1h,075h,045h,073h,055h,005h,001h,0d3h,0a1h,0ddh,036h,032h,0f8h,00dh	; a840  ...uEsU.....62..
	defb 0eah,009h,0a3h,0d2h,031h,0d3h,0a3h,0d2h,031h,0d3h,0a0h,0a0h,0d2h,020h,030h,0d3h	; a850  ....1...1.... 0.
	defb 091h,0d2h,021h,0d3h,091h,0b3h,0f8h,00bh,0ebh,021h,051h,0eah,00ah,0b0h,0d2h,000h	; a860  ..!......!Q.....
	defb 020h,040h,050h,070h,0feh,001h,0f8h,017h,0f2h,00bh,0f1h,053h,0e9h,005h,0eah,00ah	; a870   @Pp.......S....
	defb 0dbh,001h,0ebh,021h,051h,0d2h,075h,045h,073h,055h,025h,003h,075h,045h,0d3h,070h	; a880  ...!Q.uEsU%.uE.p
	defb 0d2h,000h,040h,070h,0eah,009h,0f8h,00bh,0ddh,026h,042h,053h,0a1h,053h,0a1h,0f8h	; a890  ..@p.....&BS.S..
	defb 00bh,0eah,00ah,0ebh,021h,051h,0d2h,080h,050h,080h,0a0h,0a5h,075h,070h,080h,0a0h	; a8a0  ....!Q..P...up..
	defb 0d1h,000h,0d2h,085h,085h,080h,080h,0d1h,011h,0ddh,026h,042h,0d1h,005h,0d2h,0b5h	; a8b0  ..........&B....
	defb 0ebh,021h,051h,0d2h,090h,0b0h,0d1h,000h,020h,0ddh,026h,042h,005h,0d2h,0b5h,0ebh	; a8c0  .!Q..... .&B....
	defb 021h,051h,0d2h,090h,0b0h,0d1h,000h,020h,0e9h,001h,0ddh,035h,032h,0d1h,00ch,0d2h	; a8d0  !Q..... ...52...
	defb 0bch,0adh,09ch,08ch,07dh,0e9h,005h,060h,051h,040h,0ddh,027h,032h,035h,0ech,0eah	; a8e0  ....}..`Q@.'25..
	defb 002h,031h,0fdh,015h,0a8h,0feh,004h,0d0h,0e9h,004h,001h,001h,011h,001h,0fbh,004h	; a8f0  .1..............
	defb 0fah,0a8h,091h,001h,001h,001h,031h,001h,001h,031h,031h,091h,091h,091h,001h,001h	; a900  ......1..11.....
	defb 001h,031h,001h,031h,031h,031h,0feh,010h,093h,0feh,004h,0d0h,0e9h,004h,091h,001h	; a910  .1.111..........
	defb 001h,091h,031h,001h,001h,001h,091h,031h,091h,001h,0fbh,004h,01eh,0a9h,031h,091h	; a920  ..1....1......1.
	defb 031h,091h,031h,091h,031h,031h,091h,091h,091h,0fbh,004h,02eh,0a9h,0feh,004h,0d0h	; a930  1.1.11..........
	defb 0e9h,004h,091h,001h,001h,091h,031h,001h,001h,001h,091h,031h,091h,001h,0fbh,004h	; a940  ......1....1....
	defb 042h,0a9h,031h,091h,031h,091h,031h,091h,031h,031h,091h,091h,091h,0fbh,002h,052h	; a950  B.1.1.1.11.....R
	defb 0a9h,031h,091h,091h,031h,091h,091h,031h,091h,031h,091h,031h,091h,0fdh,019h,0a9h	; a960  .1..1..1.1.1....
	defb 0feh,001h,0e9h,004h,0eah,004h,0ech,0d1h,003h,031h,0eah,005h,0d2h,0b1h,0d1h,031h	; a970  .........1.....1
	defb 0eah,006h,0d2h,0a1h,0d1h,031h,0d2h,091h,0d1h,031h,0eah,007h,001h,031h,0d2h,0b1h	; a980  .....1...1...1..
	defb 0d1h,031h,0eah,008h,0d2h,0a1h,0d1h,031h,0d2h,091h,0d1h,031h,0eah,007h,0d2h,073h	; a990  .1.....1...1...s
	defb 0d1h,021h,0d2h,071h,0d1h,021h,0d2h,071h,0d1h,021h,0d2h,051h,061h,071h,081h,073h	; a9a0  .!.q.!.q.!.Qaq.s
	defb 0d1h,021h,0d2h,071h,0d1h,021h,0d2h,071h,0d1h,021h,0d2h,091h,091h,091h,0feh,001h	; a9b0  .!.q.!.q.!......
	defb 0e9h,008h,0eah,008h,0ech,0d1h,009h,0e9h,004h,0d2h,0a1h,071h,031h,0e9h,008h,05bh	; a9c0  ...........q1..[
	defb 0e9h,004h,0e9h,008h,0d1h,008h,0e9h,004h,0d2h,0a1h,071h,0a1h,0d1h,0e9h,008h,00bh	; a9d0  ..........q.....
	defb 0e9h,004h,023h,071h,021h,071h,021h,071h,001h,001h,003h,023h,071h,021h,071h,021h	; a9e0  ..#q!q!q...#q!q!
	defb 071h,093h,093h,073h,0d0h,021h,0d1h,071h,0d0h,021h,0d1h,071h,0d0h,021h,0d1h,051h	; a9f0  q..s.!.q.!.q.!.Q
	defb 051h,053h,073h,0d0h,021h,0d1h,071h,0d0h,021h,0d1h,071h,0d0h,021h,0d1h,093h,091h	; aa00  QSs.!.q.!.q.!...
	defb 0feh,001h,0e9h,008h,0f2h,020h,0f1h,051h,0ech,0eah,008h,0d1h,009h,0e9h,004h,0d2h	; aa10  ..... .Q........
	defb 0a1h,071h,031h,0e9h,008h,05bh,0e9h,008h,0d1h,008h,0e9h,004h,0d2h,0a1h,071h,0a1h	; aa20  .q1..[........q.
	defb 0d1h,0e9h,008h,00bh,0e9h,004h,0d1h,023h,023h,023h,001h,001h,001h,023h,023h,023h	; aa30  .......###...###
	defb 001h,001h,051h,021h,0d2h,071h,021h,0d1h,001h,0d2h,051h,001h,0d1h,021h,0d2h,071h	; aa40  ..Q!.q!...Q..!.q
	defb 0d1h,001h,0d2h,051h,021h,0d3h,071h,0d2h,001h,0d3h,051h,0d2h,021h,0fdh,0beh,0a9h	; aa50  ...Q!.q...Q.!...
	defb 0feh,001h,0f8h,047h,0e9h,004h,0eah,004h,0dbh,001h,0ebh,001h,010h,0f2h,015h,0f1h	; aa60  ...G............
	defb 051h,0d1h,001h,031h,0eah,005h,0d2h,0b1h,0d1h,031h,0eah,006h,0d2h,0a1h,0d1h,031h	; aa70  Q..1.....1.....1
	defb 0d2h,091h,0d1h,031h,0eah,007h,001h,031h,0d2h,0b1h,0d1h,031h,0eah,008h,0d2h,0a1h	; aa80  ...1...1...1....
	defb 0d1h,031h,0d2h,091h,0d1h,031h,0dbh,002h,0f8h,00bh,0edh,006h,0ddh,085h,042h,0eah	; aa90  .1...1........B.
	defb 00ah,0d2h,073h,0ddh,015h,042h,0d1h,021h,0d2h,071h,0d1h,021h,0d2h,071h,0d1h,021h	; aaa0  ..s..B.!.q.!.q.!
	defb 0d2h,051h,061h,071h,081h,0ddh,085h,042h,073h,0ddh,015h,042h,0d1h,021h,0d2h,071h	; aab0  .Qaq...Bs..B.!.q
	defb 0d1h,021h,0d2h,071h,0d1h,021h,0d2h,091h,091h,0ddh,005h,042h,091h,0e9h,001h,0ech	; aac0  .!.q.!.....B....
	defb 0eah,003h,080h,070h,060h,050h,040h,030h,020h,010h,0d8h,0feh,001h,0f8h,00bh,0e9h	; aad0  ...p`P@0 .......
	defb 008h,0f2h,020h,0f1h,053h,0eah,00bh,0edh,005h,0ebh,084h,051h,0d1h,008h,0d2h,0a0h	; aae0  .. .S......Q....
	defb 070h,030h,057h,0ech,0eah,004h,051h,0eah,003h,051h,0eah,00bh,0ebh,084h,051h,0d1h	; aaf0  p0W...Q..Q....Q.
	defb 008h,0d2h,0a0h,070h,0a0h,0d1h,007h,0ech,0eah,004h,001h,0eah,003h,001h,0e9h,004h	; ab00  ...p............
	defb 0f8h,00bh,0f2h,010h,0f1h,052h,0eah,00bh,0ebh,001h,080h,0ddh,036h,032h,0dbh,002h	; ab10  .....R......62..
	defb 023h,071h,021h,071h,021h,071h,001h,001h,003h,023h,071h,021h,071h,021h,071h,0ddh	; ab20  #q!q!q...#q!q!q.
	defb 039h,032h,093h,093h,0ddh,036h,032h,073h,0d0h,021h,0d1h,071h,0d0h,021h,0d1h,071h	; ab30  92...62s.!.q.!.q
	defb 0d0h,021h,0d1h,051h,051h,053h,073h,0d0h,021h,0d1h,071h,0d0h,021h,0d1h,071h,0d0h	; ab40  .!.QQSs.!.q.!.q.
	defb 021h,0ddh,039h,032h,0d1h,093h,093h,0d8h,0feh,001h,0f8h,00bh,0e9h,008h,0f2h,020h	; ab50  !.92...........
	defb 0f1h,053h,0edh,005h,0eah,00bh,0ebh,084h,051h,0d1h,008h,0d2h,0a0h,070h,030h,057h	; ab60  .S......Q....p0W
	defb 0ech,0eah,004h,051h,0eah,003h,051h,0eah,00bh,0ebh,084h,051h,0d1h,008h,0d2h,0a0h	; ab70  ...Q..Q....Q....
	defb 070h,0a0h,0d1h,007h,0ech,0eah,004h,001h,0eah,003h,001h,0eah,00bh,0e9h,004h,0f8h	; ab80  p...............
	defb 00bh,0dbh,002h,0f2h,010h,0f1h,052h,0ddh,036h,032h,0d1h,023h,023h,023h,001h,001h	; ab90  ......R.62.###..
	defb 001h,023h,023h,023h,001h,001h,051h,021h,0d2h,071h,021h,0d1h,001h,0d2h,051h,001h	; aba0  .###..Q!.q!...Q.
	defb 0d1h,021h,0d2h,071h,0d1h,001h,0d2h,051h,021h,0d3h,071h,0d2h,001h,0d3h,051h,0d2h	; abb0  .!.q...Q!.q...Q.
	defb 021h,071h,0d8h,0fdh,0dbh,0aah,0feh,001h,0f8h,023h,0e9h,004h,0eah,006h,0dbh,002h	; abc0  !q.......#......
	defb 0ebh,009h,087h,0d3h,001h,001h,0eah,007h,001h,001h,0eah,008h,001h,001h,0eah,00ah	; abd0  ................
	defb 001h,001h,0eah,00bh,001h,001h,0eah,00ch,001h,001h,0eah,00eh,001h,001h,001h,001h	; abe0  ................
	defb 0eah,00dh,0d4h,031h,031h,0a1h,0d3h,031h,0d4h,031h,031h,0d3h,0a1h,011h,021h,031h	; abf0  ...11..1.11...!1
	defb 051h,0d4h,031h,031h,0a1h,0d3h,031h,0d4h,031h,031h,0a1h,021h,021h,021h,0ech,0e9h	; ac00  Q.11..1.11.!!!..
	defb 002h,0eah,003h,010h,000h,0d5h,0b0h,0a0h,0d8h,0feh,001h,0f8h,023h,0e9h,004h,0eah	; ac10  ............#...
	defb 00ch,0dbh,001h,0ebh,053h,030h,0d4h,001h,001h,031h,0d3h,001h,0d4h,001h,031h,001h	; ac20  ....S0...1....1.
	defb 001h,031h,0d3h,001h,0d4h,001h,031h,011h,011h,051h,0d3h,011h,0d4h,011h,051h,011h	; ac30  .1....1..Q....Q.
	defb 011h,051h,0d3h,011h,0d4h,011h,051h,0fbh,002h,026h,0ach,031h,031h,0a1h,0d3h,031h	; ac40  .Q....Q..&.11..1
	defb 0d4h,031h,031h,0a1h,011h,011h,013h,0fbh,004h,04bh,0ach,0feh,001h,0f8h,023h,0e9h	; ac50  .11......K....#.
	defb 004h,0eah,00ch,0dbh,001h,0ebh,053h,030h,0d4h,001h,001h,031h,0d3h,001h,0d4h,001h	; ac60  ......S0...1....
	defb 031h,001h,001h,031h,0d3h,001h,0d4h,001h,031h,011h,011h,051h,0d3h,011h,0d4h,011h	; ac70  1..1....1..Q....
	defb 051h,011h,011h,051h,0d3h,011h,0d4h,011h,051h,0fbh,002h,068h,0ach,031h,031h,0a1h	; ac80  Q..Q....Q..h.11.
	defb 0d3h,031h,0d4h,031h,0a1h,0d4h,011h,011h,011h,0fbh,002h,08dh,0ach,031h,0a1h,0d3h	; ac90  .1.1.........1..
	defb 031h,0d4h,021h,081h,0d3h,011h,0d4h,031h,0a1h,011h,081h,031h,0a1h,011h,081h,031h	; aca0  1.!....1...1...1
	defb 0a1h,0fdh,019h,0ach,0feh,001h,0eeh,001h,0f8h,047h,0e9h,004h,0eah,002h,0dbh,002h	; acb0  .........G......
	defb 0ebh,001h,010h,0f2h,015h,0f1h,052h,0d1h,002h,031h,0eah,003h,0d2h,0b1h,0d1h,031h	; acc0  ......R..1.....1
	defb 0eah,003h,0d2h,0a1h,0d1h,031h,0d2h,091h,0d1h,031h,0eah,004h,001h,031h,0d2h,0b1h	; acd0  .....1...1...1..
	defb 0d1h,031h,0eah,005h,0d2h,0a1h,0d1h,031h,0d2h,091h,0d1h,030h,0dbh,002h,0f8h,00bh	; ace0  .1.....1...0....
	defb 0edh,006h,0ddh,085h,042h,0eah,00ah,0d2h,033h,0ddh,015h,042h,0a1h,031h,0a1h,031h	; acf0  ....B...3..B.1.1
	defb 0a1h,021h,031h,041h,051h,0ddh,085h,042h,033h,0ddh,015h,042h,0a1h,031h,0a1h,031h	; ad00  .!1AQ..B3..B.1.1
	defb 0a1h,051h,051h,0ddh,005h,042h,051h,0ech,0eah,003h,051h,0d8h,0feh,001h,0f8h,017h	; ad10  .QQ..BQ...Q.....
	defb 0f2h,020h,0f1h,053h,0e9h,008h,0eah,007h,0ebh,083h,010h,0edh,001h,0d3h,07bh,08bh	; ad20  . .S..........{.
	defb 07bh,08bh,0e9h,004h,0f2h,010h,0f1h,052h,0eah,00ah,0ebh,001h,080h,0ddh,036h,032h	; ad30  {......R......62
	defb 0dbh,002h,0f8h,00bh,0d2h,0a3h,0d1h,031h,0d2h,0a1h,0d1h,031h,0d2h,0a1h,0d1h,031h	; ad40  .......1...1...1
	defb 0d2h,081h,081h,083h,0a3h,0d1h,031h,0d2h,0a1h,0d1h,031h,0d2h,0a1h,0d1h,031h,0ddh	; ad50  ......1...1...1.
	defb 029h,032h,053h,053h,0ddh,036h,032h,033h,0a1h,031h,0a1h,031h,0a1h,011h,011h,013h	; ad60  )2SS.623.1.1....
	defb 033h,0a1h,031h,0a1h,031h,0a1h,0ddh,029h,032h,053h,053h,0d8h,0feh,001h,0f8h,017h	; ad70  3.1.1..)2SS.....
	defb 0f2h,020h,0f1h,053h,0e9h,008h,0edh,001h,0eah,007h,0ebh,083h,010h,0d3h,07bh,08bh	; ad80  . .S..........{.
	defb 07bh,08bh,0e9h,004h,0f8h,00bh,0eah,00ah,0f2h,010h,0f1h,052h,0ddh,036h,032h,0dbh	; ad90  {..........R.62.
	defb 002h,0d2h,0a3h,0a3h,0a3h,081h,081h,081h,0a3h,0a3h,0a3h,081h,081h,0d1h,011h,0d2h	; ada0  ................
	defb 0a1h,031h,0d3h,0a1h,0d2h,081h,011h,0d3h,081h,0d2h,0a1h,031h,081h,011h,0d3h,0a1h	; adb0  .1.........1....
	defb 031h,081h,011h,0a1h,0d2h,031h,0d8h,0fdh,01ch,0adh,0feh,001h,0eeh,001h,0f8h,01dh	; adc0  1....1..........
	defb 0e9h,004h,0eah,004h,0dbh,001h,0ebh,001h,010h,0f2h,015h,0f1h,051h,0d1h,001h,031h	; add0  ............Q..1
	defb 0eah,005h,0d2h,0b1h,0d1h,031h,0eah,006h,0d2h,0a1h,0d1h,031h,0d2h,091h,0d1h,031h	; ade0  .....1.....1...1
	defb 0eah,007h,001h,031h,0d2h,0b1h,0d1h,031h,0eah,008h,0d2h,0a1h,0d1h,031h,0d2h,091h	; adf0  ...1...1.....1..
	defb 0d1h,031h,0dbh,002h,0efh,0f8h,015h,0edh,006h,0ddh,085h,042h,0eah,00ah,0d1h,073h	; ae00  .1.........B...s
	defb 0ddh,015h,042h,0d0h,021h,0d1h,071h,0d0h,021h,0d1h,071h,0d0h,021h,0d1h,051h,061h	; ae10  ..B.!.q.!.q.!.Qa
	defb 071h,081h,0ddh,085h,042h,073h,0ddh,015h,042h,0d0h,021h,0d1h,071h,0d0h,021h,0d1h	; ae20  q...Bs..B.!.q.!.
	defb 071h,0d0h,021h,0d1h,091h,091h,0ddh,005h,042h,091h,0ech,0eah,003h,091h,0d8h,0feh	; ae30  q.!.....B.......
	defb 001h,0f8h,00bh,0f2h,020h,0f1h,053h,0e9h,008h,0eah,00ah,0edh,004h,0ebh,084h,051h	; ae40  .... .S........Q
	defb 0d2h,038h,020h,0d3h,0a0h,070h,087h,0ech,0eah,003h,081h,0eah,002h,081h,0eah,00ah	; ae50  .8 ..p..........
	defb 0ebh,084h,051h,0d2h,038h,020h,0d3h,0a0h,0d2h,020h,037h,0ech,0eah,003h,031h,0eah	; ae60  ..Q.8 ... 7...1.
	defb 002h,031h,0eah,00ah,0e9h,004h,0f2h,010h,0f1h,052h,0f8h,01dh,0ebh,001h,080h,0ddh	; ae70  .1.......R......
	defb 036h,032h,0dbh,002h,023h,071h,021h,071h,021h,071h,001h,001h,003h,023h,071h,021h	; ae80  62..#q!q!q...#q!
	defb 071h,021h,071h,0ddh,039h,032h,093h,093h,0ddh,036h,032h,073h,0d1h,021h,0d2h,071h	; ae90  q!q.92...62s.!.q
	defb 0d1h,021h,0d2h,071h,0d1h,021h,0d2h,051h,051h,053h,073h,0d1h,021h,0d2h,071h,0d1h	; aea0  .!.q.!.QQSs.!.q.
	defb 021h,0d2h,071h,0d1h,021h,0ddh,039h,032h,0d2h,093h,093h,0d8h,0feh,001h,0f8h,00bh	; aeb0  !.q.!.92........
	defb 0f2h,020h,0f1h,053h,0e9h,008h,0edh,004h,0eah,00ah,0ebh,084h,051h,0d2h,038h,020h	; aec0  . .S........Q.8
	defb 0d3h,0a0h,070h,087h,0ech,0eah,003h,081h,0eah,002h,081h,0eah,00ah,0ebh,084h,051h	; aed0  ..p............Q
	defb 0d2h,038h,020h,0d3h,0a0h,0d2h,020h,037h,0ech,0eah,003h,031h,0eah,002h,031h,0eah	; aee0  .8 ... 7...1..1.
	defb 00ah,0e9h,004h,0dbh,002h,0f8h,01dh,0ddh,036h,032h,0dbh,002h,0f1h,010h,0f1h,052h	; aef0  ........62.....R
	defb 0d2h,023h,023h,023h,001h,001h,001h,023h,023h,023h,001h,001h,051h,021h,0d3h,071h	; af00  .###...###..Q!.q
	defb 021h,0d2h,001h,0d3h,051h,001h,0d2h,021h,0d3h,071h,0d2h,001h,0d3h,051h,021h,0d4h	; af10  !...Q..!.q...Q!.
	defb 071h,0d3h,001h,0d4h,051h,0d3h,021h,071h,0d8h,0fdh,03fh,0aeh,0feh,004h,0e9h,006h	; af20  q...Q.!q..?.....
	defb 0d0h,090h,090h,090h,090h,090h,090h,090h,090h,090h,0feh,010h,060h,070h,080h,090h	; af30  ............`p..
	defb 0feh,004h,091h,000h,090h,091h,000h,000h,0fbh,003h,042h,0afh,091h,000h,090h,030h	; af40  ..........B....0
	defb 030h,030h,030h,0fdh,040h,0afh,0feh,001h,0e9h,006h,0eah,007h,0ech,0d2h,001h,010h	; af50  000.@...........
	defb 020h,030h,040h,050h,060h,070h,080h,090h,0a0h,0b0h,0eah,006h,0c0h,0d2h,030h,0d1h	; af60   0@P`p........0.
	defb 030h,0d2h,0a0h,0d1h,000h,0d2h,030h,0d1h,030h,0d2h,0a0h,0eah,007h,0ech,0c0h,0f9h	; af70  0.....0.0.......
	defb 047h,0b1h,0fdh,07bh,0afh,0feh,001h,0f8h,028h,0e9h,006h,0eah,00ah,0ebh,009h,083h	; af80  G..{....(.......
	defb 0d5h,000h,010h,020h,030h,040h,050h,060h,070h,080h,090h,0a0h,0b0h,0d4h,000h,0f8h	; af90  ... 0@P`p.......
	defb 028h,0eah,009h,0dbh,002h,0ebh,009h,082h,0d4h,030h,031h,030h,0fbh,008h,0a8h,0afh	; afa0  (........010....
	defb 0f8h,026h,0eah,00ah,030h,031h,030h,0fbh,008h,0b0h,0afh,0fdh,09fh,0afh,0feh,001h	; afb0  .&..010.........
	defb 0f8h,00bh,0e9h,006h,0eah,00ah,0ebh,009h,083h,0d2h,000h,010h,020h,030h,040h,0eah	; afc0  ............ 0@.
	defb 00bh,050h,060h,070h,080h,090h,0a0h,0b0h,0d1h,000h,0f2h,005h,0f1h,042h,0eah,00ah	; afd0  .P`p.........B..
	defb 0dbh,003h,0ebh,009h,092h,0d2h,030h,0d1h,030h,0d2h,0a0h,0d1h,000h,0fbh,002h,0e5h	; afe0  ......0.0.......
	defb 0afh,0feh,001h,0f8h,00bh,0e9h,006h,0eah,00ah,0f9h,047h,0b1h,0d1h,000h,0fdh,0f1h	; aff0  ..........G.....
	defb 0afh,0feh,001h,0f8h,00bh,0e9h,006h,0eah,009h,0ebh,009h,083h,0d3h,070h,080h,090h	; b000  .............p..
	defb 0a0h,0eah,00ah,0b0h,0d2h,000h,010h,020h,030h,040h,050h,060h,070h,0feh,001h,0f8h	; b010  ....... 0@P`p...
	defb 00bh,0e9h,006h,0eah,006h,0ebh,001h,040h,0c0h,0d2h,030h,0d1h,030h,0d2h,0a0h,0d1h	; b020  .......@..0.0...
	defb 000h,0fbh,002h,029h,0b0h,0d2h,070h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h,050h,0d1h	; b030  ...)..p.0.....P.
	defb 030h,0d2h,0a0h,0d1h,000h,0d2h,030h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h,050h,0d1h	; b040  0.....0.0.....P.
	defb 030h,0d2h,0a0h,0d1h,000h,0d2h,070h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h,050h,0d1h	; b050  0.....p.0.....P.
	defb 030h,0d2h,0a0h,0f8h,017h,0eah,008h,0dch,0ebh,008h,085h,0dbh,001h,0d4h,0a0h,0a1h	; b060  0...............
	defb 0a0h,0a0h,0a1h,0a0h,0d3h,030h,031h,030h,070h,071h,070h,0d4h,0a0h,0a1h,0a0h,0d3h	; b070  .....010pqp.....
	defb 030h,031h,030h,070h,071h,070h,070h,071h,070h,0dch,0fdh,01dh,0b0h,0feh,001h,0f8h	; b080  010pqppqp.......
	defb 00bh,0e9h,006h,0eah,009h,0ebh,009h,082h,0d3h,040h,050h,060h,070h,0eah,00ah,080h	; b090  .........@P`p...
	defb 090h,0a0h,0b0h,0d2h,000h,010h,020h,030h,040h,0feh,001h,0f8h,00bh,0e9h,006h,0eah	; b0a0  ...... 0@.......
	defb 007h,0dbh,002h,0ebh,061h,082h,0d3h,030h,0d2h,030h,0d3h,0a0h,0d2h,000h,0fbh,002h	; b0b0  ....a..0.0......
	defb 0b6h,0b0h,0feh,001h,0f8h,00bh,0e9h,006h,0eah,008h,0ebh,008h,085h,0d3h,070h,0d2h	; b0c0  ..............p.
	defb 030h,0d3h,0a0h,0d2h,000h,0d3h,050h,0d2h,030h,0d3h,0a0h,0d2h,000h,0d3h,030h,0d2h	; b0d0  0.....P.0.....0.
	defb 030h,0d3h,0a0h,0d2h,000h,0d3h,050h,0d2h,030h,0d3h,0a0h,0d2h,000h,0d3h,070h,0d2h	; b0e0  0.....P.0.....p.
	defb 030h,0d3h,0a0h,0d2h,000h,0d3h,050h,0d2h,030h,0d3h,0a0h,0d2h,000h,0f8h,00bh,0ebh	; b0f0  0.....P.0.......
	defb 071h,085h,0eah,009h,0d2h,030h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h,050h,0d1h,030h	; b100  q....0.0.....P.0
	defb 0d2h,0a0h,0d1h,000h,0d2h,070h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h,050h,0d1h,030h	; b110  .....p.0.....P.0
	defb 0d2h,0a0h,0d1h,000h,0d2h,0a0h,0a0h,080h,0a0h,0fbh,004h,024h,0b1h,0f8h,00bh,0eah	; b120  ...........$....
	defb 008h,0ebh,061h,082h,0d3h,030h,0d2h,030h,0d3h,0a0h,0d2h,000h,0d3h,030h,0d2h,030h	; b130  ..a..0.0.....0.0
	defb 0d3h,0a0h,0d2h,000h,0fdh,0c2h,0b0h,0d2h,070h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h	; b140  ........p.0.....
	defb 050h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h,030h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h	; b150  P.0.....0.0.....
	defb 050h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h,070h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h	; b160  P.0.....p.0.....
	defb 050h,0d1h,030h,0d2h,0a0h,0d1h,000h,0f8h,002h,070h,070h,050h,070h,070h,070h,050h	; b170  P.0......ppPpppP
	defb 0fbh,003h,07ch,0b1h,070h,0a0h,0a0h,080h,0a0h,0a0h,0a0h,080h,0a0h,0fbh,002h,085h	; b180  ..|.p...........
	defb 0b1h,0f8h,00bh,0d2h,030h,0d1h,030h,0d2h,0a0h,0d1h,000h,0d2h,050h,0d1h,030h,0d2h	; b190  ....0.0.....P.0.
	defb 0a0h,0fah,0feh,004h,0d0h,0e9h,006h,090h,000h,000h,000h,000h,000h,000h,000h,000h	; b1a0  ................
	defb 000h,000h,000h,000h,000h,030h,030h,0fbh,003h,0a7h,0b1h,090h,000h,000h,000h,000h	; b1b0  .....00.........
	defb 000h,000h,000h,000h,030h,030h,030h,030h,030h,030h,030h,0feh,004h,0d0h,0e9h,006h	; b1c0  ....0000000.....
	defb 090h,000h,030h,000h,090h,090h,030h,000h,0fbh,007h,0d0h,0b1h,090h,030h,030h,030h	; b1d0  ..0...0......000
	defb 040h,040h,040h,040h,0feh,004h,0d0h,0e9h,006h,090h,000h,030h,000h,090h,000h,030h	; b1e0  @@@@.......0...0
	defb 000h,0fbh,007h,0e9h,0b1h,090h,030h,030h,030h,040h,040h,040h,040h,090h,090h,030h	; b1f0  ......000@@@@..0
	defb 090h,0fbh,00ch,0fdh,0b1h,090h,030h,030h,030h,030h,030h,030h,030h,040h,040h,040h	; b200  ......0000000@@@
	defb 040h,040h,040h,040h,040h,0feh,004h,0d0h,0e9h,006h,090h,000h,030h,000h,090h,090h	; b210  @@@@@.......0...
	defb 030h,000h,0fbh,006h,01ah,0b2h,030h,000h,090h,030h,000h,090h,040h,000h,090h,040h	; b220  0.....0..0..@..@
	defb 000h,090h,040h,090h,040h,090h,090h,000h,030h,000h,090h,000h,030h,000h,0fbh,007h	; b230  ..@.@...0...0...
	defb 036h,0b2h,090h,030h,030h,030h,030h,030h,030h,030h,0fdh,0cbh,0b1h,0feh,001h,0e9h	; b240  6..0000000......
	defb 003h,0f2h,009h,0f1h,051h,0eah,005h,0ech,0d2h,003h,0d1h,001h,0eah,006h,0d2h,001h	; b250  ....Q...........
	defb 001h,0eah,007h,001h,001h,0d2h,001h,0eah,008h,001h,0d1h,001h,0d2h,001h,001h,0d1h	; b260  ................
	defb 001h,0d2h,001h,0d1h,001h,0d2h,001h,001h,0d1h,001h,0eah,005h,0d2h,081h,0d1h,081h	; b270  ................
	defb 0eah,006h,0d2h,081h,081h,0eah,007h,0d1h,081h,0d2h,081h,0eah,008h,081h,0d1h,081h	; b280  ................
	defb 0eah,009h,0d2h,081h,081h,0d1h,081h,0d2h,081h,0d1h,081h,0d2h,081h,081h,0d1h,081h	; b290  ................
	defb 0eah,005h,0d2h,051h,0d1h,051h,0eah,006h,0d2h,051h,051h,0eah,007h,0d1h,051h,0d2h	; b2a0  ...Q.Q...QQ...Q.
	defb 051h,0eah,008h,051h,0d1h,051h,0eah,009h,0d2h,051h,051h,0d1h,051h,0d2h,051h,0d1h	; b2b0  Q..Q.Q...QQ.Q.Q.
	defb 051h,0d2h,051h,051h,0d1h,051h,0feh,001h,0e9h,003h,0eah,007h,0d2h,071h,0d1h,071h	; b2c0  Q.QQ.Q.......q.q
	defb 0eah,008h,0d2h,071h,071h,0eah,009h,0d1h,071h,0d2h,071h,071h,0d1h,071h,0d1h,071h	; b2d0  ...qq...q.qq.q.q
	defb 0d2h,071h,0d3h,071h,0d1h,071h,0d2h,071h,0d1h,071h,071h,0feh,001h,0e9h,003h,0eah	; b2e0  .q.q.q.q.qq.....
	defb 007h,0ech,0c1h,0d1h,001h,0d0h,001h,0d1h,001h,0d0h,001h,0d1h,001h,0a1h,001h,071h	; b2f0  ...............q
	defb 0fbh,002h,0f3h,0b2h,0d2h,081h,0d0h,001h,0d2h,081h,0d0h,001h,0d2h,081h,0d1h,0a1h	; b300  ................
	defb 0d2h,081h,0d1h,071h,0fbh,002h,004h,0b3h,0d2h,051h,0d0h,001h,0d2h,051h,0d0h,001h	; b310  ...q.....Q...Q..
	defb 0d2h,051h,0d1h,0a1h,0d2h,051h,0d1h,071h,0d2h,051h,0d1h,051h,0d2h,051h,0d1h,031h	; b320  .Q...Q.q.Q.Q.Q.1
	defb 0d2h,051h,0d1h,021h,0d2h,051h,0d1h,031h,0d2h,071h,0d1h,021h,0d2h,071h,0d1h,001h	; b330  .Q.!.Q.1.q.!.q..
	defb 0d2h,071h,0b1h,071h,0d1h,001h,0d2h,071h,0d1h,021h,0d2h,071h,0d1h,031h,0d2h,071h	; b340  .q.q...q.!.q.1.q
	defb 0d1h,051h,0d2h,071h,0feh,001h,0e9h,003h,0eah,007h,0ech,0c1h,0d1h,003h,0d2h,071h	; b350  .Q.q...........q
	defb 0d1h,023h,0d2h,071h,0d1h,033h,0d2h,071h,0d1h,053h,0d2h,071h,0d1h,033h,003h,0fbh	; b360  .#.q.3.q.S.q.3..
	defb 003h,05ch,0b3h,0d1h,005h,0d2h,071h,0d1h,023h,0d2h,071h,0d1h,033h,0d2h,071h,0d1h	; b370  .\....q.#.q.3.q.
	defb 053h,031h,021h,001h,021h,0eah,006h,0d1h,001h,0c1h,0d0h,001h,0c1h,0d1h,001h,0a1h	; b380  S1!.!...........
	defb 001h,071h,0fbh,002h,087h,0b3h,0d2h,081h,0c1h,0d0h,001h,0c1h,0d2h,081h,0d1h,0a1h	; b390  .q..............
	defb 0d2h,081h,0d1h,071h,0fbh,002h,096h,0b3h,0feh,001h,0e9h,003h,0d2h,051h,0c1h,0d0h	; b3a0  ...q.........Q..
	defb 001h,0c1h,0d2h,051h,0d1h,0a1h,0d2h,051h,0d1h,071h,0d2h,051h,0c1h,0d1h,051h,031h	; b3b0  ...Q...Q.q.Q..Q1
	defb 0d2h,051h,0d1h,031h,021h,031h,0d2h,071h,0c1h,0d1h,021h,001h,0d2h,071h,0d1h,001h	; b3c0  .Q.1!1.q..!..q..
	defb 0d2h,0b1h,0d1h,001h,0d2h,071h,0d1h,021h,0d2h,071h,0d1h,031h,0d2h,071h,0d1h,051h	; b3d0  .....q.!.q.1.q.Q
	defb 0d2h,071h,0feh,001h,0e9h,003h,0eah,006h,0ech,0c1h,0d2h,001h,0c1h,0d1h,001h,0c1h	; b3e0  .q..............
	defb 0d2h,0a1h,0c1h,071h,051h,0c1h,031h,0c1h,021h,0c1h,001h,0c1h,021h,0fbh,002h,0eah	; b3f0  ...qQ.1.!...!...
	defb 0b3h,001h,0c1h,0d1h,001h,0c1h,0d2h,0a1h,0c1h,071h,053h,0c1h,0d1h,051h,0c1h,031h	; b400  .........qS..Q.1
	defb 0c1h,001h,0c1h,0feh,001h,0e9h,003h,0d1h,073h,0d2h,071h,0d1h,053h,0d2h,071h,0d1h	; b410  ........s.q.S.q.
	defb 033h,0d2h,071h,0d1h,023h,0d2h,071h,0d1h,001h,0d2h,071h,0d1h,021h,0d2h,071h,0eah	; b420  3.q.#.q...q.!.q.
	defb 007h,0d1h,003h,0d2h,071h,0d1h,023h,0d2h,071h,0d1h,033h,0d2h,071h,0d1h,053h,0d2h	; b430  ....q.#.q.3.q.S.
	defb 071h,0d1h,033h,003h,0fbh,002h,031h,0b4h,003h,0d2h,071h,0d1h,023h,0d2h,071h,0d1h	; b440  q.3...1...q.#.q.
	defb 033h,0d2h,071h,0d1h,053h,0d2h,071h,0d1h,031h,0d2h,071h,0d1h,051h,0d2h,071h,0feh	; b450  3.q.S.q.1.q.Q.q.
	defb 001h,0e9h,003h,0d1h,073h,0d2h,0b1h,0d1h,053h,0d2h,0b1h,0d1h,033h,0d2h,071h,0d1h	; b460  ....s...S...3.q.
	defb 023h,0d2h,071h,091h,0d1h,091h,0d2h,0b1h,0fdh,0ebh,0b2h,0feh,001h,0f8h,085h,0c2h	; b470  #.q.............
	defb 0e9h,006h,0eah,009h,0ebh,001h,030h,0d4h,00fh,08fh,05fh,0eah,00ah,0ebh,081h,010h	; b480  ......0..._.....
	defb 07fh,0c0h,0feh,001h,0f8h,047h,0e9h,006h,0eah,007h,0ddh,016h,042h,0c0h,0d0h,031h	; b490  .....G......B..1
	defb 031h,021h,0d1h,0a1h,0fbh,005h,09eh,0b4h,081h,071h,051h,071h,051h,031h,021h,031h	; b4a0  1!.......qQqQ1!1
	defb 051h,071h,081h,020h,0feh,001h,0f8h,00bh,0e9h,003h,0eah,007h,0ddh,016h,042h,0d2h	; b4b0  Qq. ..........B.
	defb 075h,075h,0d1h,005h,005h,003h,0d2h,073h,0fbh,003h,0bfh,0b4h,0d2h,077h,075h,0d1h	; b4c0  uu.....s.....wu.
	defb 005h,003h,001h,0d2h,071h,071h,071h,0feh,001h,0f8h,017h,0e9h,003h,0dbh,002h,0eah	; b4d0  ....qqq.........
	defb 00ah,0ebh,031h,080h,0d2h,071h,0eah,001h,071h,0eah,00ah,0d1h,071h,0eah,001h,071h	; b4e0  ..1..q..q...q..q
	defb 0eah,00ah,0d2h,071h,0d1h,071h,0d2h,071h,071h,0fbh,002h,0dbh,0b4h,0d2h,031h,0eah	; b4f0  ...q.q.qq.....1.
	defb 001h,031h,0eah,00ah,0d1h,081h,0eah,001h,081h,0eah,00ah,0d2h,031h,0d1h,031h,0d2h	; b500  .1..........1.1.
	defb 031h,0d1h,031h,0fbh,002h,0fdh,0b4h,0feh,001h,0e9h,003h,0eah,00ah,0dbh,002h,0ebh	; b510  1.1.............
	defb 031h,080h,0d2h,001h,0eah,001h,001h,0eah,00ah,0d1h,051h,0eah,001h,051h,0eah,00ah	; b520  1.........Q..Q..
	defb 0d2h,001h,0d1h,051h,0d2h,001h,0d1h,001h,0d2h,001h,0eah,001h,001h,0eah,00ah,0d1h	; b530  ...Q............
	defb 001h,001h,0d2h,001h,0d1h,001h,001h,0d2h,071h,0d2h,021h,0eah,001h,021h,0eah,00ah	; b540  ........q.!..!..
	defb 0d2h,071h,071h,0d2h,021h,0d2h,071h,0d2h,071h,0d2h,071h,0d2h,021h,0d2h,071h,0d2h	; b550  .qq.!.q.q.q.!.q.
	defb 021h,0d2h,071h,0d2h,021h,0d1h,021h,0d2h,0b1h,071h,0feh,001h,0f8h,052h,0e9h,001h	; b560  !.q.!.!..q...R..
	defb 0c0h,0e9h,003h,0eah,009h,0dbh,002h,0ebh,031h,080h,0d3h,001h,0eah,001h,001h,0eah	; b570  ........1.......
	defb 009h,0d2h,001h,0eah,001h,001h,0eah,009h,0d3h,0a1h,0eah,001h,0a1h,0eah,009h,071h	; b580  ...............q
	defb 051h,0eah,001h,051h,0eah,009h,031h,0eah,001h,031h,0eah,009h,021h,0eah,001h,021h	; b590  Q..Q..1..1..!..!
	defb 0eah,009h,001h,0eah,001h,001h,0e9h,001h,0eah,009h,024h,0fbh,002h,06eh,0b5h,0e9h	; b5a0  ..........$..n..
	defb 003h,0f8h,00bh,0ebh,031h,080h,0d3h,051h,0eah,001h,051h,0eah,00bh,0d2h,051h,0eah	; b5b0  ....1..Q..Q...Q.
	defb 001h,051h,0eah,00bh,051h,0eah,001h,051h,0eah,00bh,021h,003h,0eah,001h,001h,0eah	; b5c0  .Q..Q..Q..!.....
	defb 00bh,0d1h,001h,0eah,001h,001h,0eah,00bh,001h,0eah,001h,001h,0eah,00bh,0d2h,071h	; b5d0  ...............q
	defb 0eah,001h,071h,0feh,001h,0f8h,00bh,0e9h,003h,0eah,009h,0dbh,001h,0ddh,016h,042h	; b5e0  ..q............B
	defb 0d1h,025h,025h,005h,0d2h,0b5h,0d2h,071h,021h,071h,021h,0e9h,006h,0f8h,002h,0d2h	; b5f0  .%%....q!q!.....
	defb 072h,072h,0d1h,002h,002h,001h,0d2h,071h,0fbh,002h,0fdh,0b5h,052h,052h,0d1h,002h	; b600  rr.....q....RR..
	defb 022h,001h,021h,0d1h,022h,022h,0d2h,0b2h,0b2h,0ebh,011h,060h,0f8h,00bh,0d1h,000h	; b610  ".!."".....`....
	defb 0d0h,000h,0d1h,020h,0d0h,020h,0fdh,092h,0b4h,0feh,001h,0f8h,00bh,0e9h,003h,0f2h	; b620  ... . ..........
	defb 009h,0f1h,051h,0eah,005h,0dbh,003h,0ebh,021h,080h,0d3h,071h,0d2h,071h,0eah,006h	; b630  ..Q.....!..q.q..
	defb 0d3h,071h,071h,0eah,007h,071h,071h,0d3h,071h,0eah,008h,071h,0d2h,071h,0eah,009h	; b640  .qq..qq.q..q.q..
	defb 0d3h,071h,071h,0eah,00ah,0d2h,071h,0d3h,071h,0eah,00bh,0d2h,071h,0d3h,071h,0eah	; b650  .qq...q.q...q.q.
	defb 00ch,071h,0d2h,071h,0eah,005h,0d2h,031h,0d1h,031h,0eah,006h,0d2h,031h,031h,0eah	; b660  .q.q...1.1...11.
	defb 007h,0d1h,031h,0d2h,031h,0eah,008h,031h,0d1h,031h,0eah,009h,0d2h,031h,031h,0eah	; b670  ..1.1..1.1...11.
	defb 00ah,0d1h,031h,0d2h,031h,0eah,00bh,0d1h,031h,0d2h,031h,0eah,00ch,031h,0d1h,031h	; b680  ..1.1...1.1..1.1
	defb 0eah,005h,0d2h,001h,0d1h,001h,0eah,006h,0d2h,001h,001h,0eah,007h,0d1h,001h,0d2h	; b690  ................
	defb 001h,0eah,008h,001h,0d1h,001h,0eah,009h,0d2h,001h,001h,0eah,00ah,0d1h,001h,0d2h	; b6a0  ................
	defb 001h,0eah,00bh,0d1h,001h,0d2h,001h,0eah,00ch,001h,0d1h,001h,0feh,001h,0f8h,00bh	; b6b0  ................
	defb 0e9h,003h,0eah,007h,0d2h,021h,0d1h,021h,0eah,008h,0d2h,021h,021h,0eah,009h,0d1h	; b6c0  .....!.!...!!...
	defb 021h,0d2h,021h,0eah,00ah,021h,0d1h,021h,0eah,00bh,0d1h,021h,0d2h,021h,0d3h,021h	; b6d0  !.!..!.!...!.!.!
	defb 0eah,00ch,0d1h,021h,0d2h,021h,0eah,00dh,0d1h,021h,021h,0eah,00ah,0d1h,071h,0feh	; b6e0  ...!.!...!!...q.
	defb 001h,0f8h,085h,0c2h,0eah,004h,0e9h,006h,0ebh,081h,010h,0d2h,00fh,0d3h,08fh,05fh	; b6f0  ..............._
	defb 077h,0f8h,00bh,0e9h,006h,0ebh,001h,070h,0eah,005h,0c0h,0d4h,070h,090h,0b0h,0d3h	; b700  w......p....p...
	defb 000h,020h,030h,050h,0e9h,006h,0dbh,001h,0eah,009h,0dbh,002h,0ddh,016h,042h,0d3h	; b710  . 0P..........B.
	defb 002h,072h,0d2h,009h,0d4h,082h,0d3h,032h,089h,0d4h,052h,0d3h,002h,059h,0d4h,073h	; b720  .r.....2..R..Y.s
	defb 0d3h,022h,078h,0dch,0f8h,085h,0c2h,0eah,005h,0ebh,081h,010h,0d2h,00fh,0d3h,08fh	; b730  ."x.............
	defb 05fh,077h,0feh,004h,0f8h,005h,0d0h,060h,060h,060h,060h,070h,070h,080h,080h,0feh	; b740  _w.....````pp...
	defb 001h,0f8h,085h,0c2h,0eah,005h,0ebh,081h,010h,0d2h,00fh,0d3h,08fh,05fh,075h,0feh	; b750  ............._u.
	defb 004h,0f8h,005h,0d0h,052h,062h,070h,070h,080h,080h,0feh,001h,0e9h,006h,0f0h,0f8h	; b760  ....Rbpp........
	defb 01dh,0eah,008h,0ddh,016h,032h,0d2h,002h,072h,0d1h,009h,0fbh,003h,076h,0b7h,0f0h	; b770  .....2..r....v..
	defb 0f8h,00bh,0eah,009h,0ebh,031h,070h,0d2h,0b2h,0b2h,072h,072h,0c0h,0d1h,050h,0c0h	; b780  .....1p...rr..P.
	defb 070h,0fdh,0efh,0b6h,0feh,001h,0f8h,023h,0e9h,003h,0eah,00dh,0ebh,009h,081h,0d4h	; b790  p......#........
	defb 001h,0d3h,001h,0d4h,001h,001h,0d3h,001h,0d4h,001h,001h,0d3h,001h,0d4h,001h,001h	; b7a0  ................
	defb 0d3h,001h,0d4h,001h,0d3h,001h,0d4h,001h,001h,0d3h,001h,0d4h,081h,0d3h,081h,0d4h	; b7b0  ................
	defb 081h,081h,0d3h,081h,0d4h,081h,081h,0d3h,081h,0d4h,081h,081h,0d3h,081h,0d4h,081h	; b7c0  ................
	defb 0d3h,081h,0d4h,081h,081h,0d3h,081h,0d4h,051h,0d3h,051h,0d4h,051h,051h,0d3h,051h	; b7d0  ........Q.Q.QQ.Q
	defb 0d4h,051h,051h,0d3h,051h,0d4h,051h,051h,0d3h,051h,0d4h,051h,0d3h,051h,0d4h,051h	; b7e0  .QQ.Q.QQ.Q.Q.Q.Q
	defb 051h,0d3h,051h,0d4h,071h,0d3h,071h,0d4h,071h,071h,0d3h,071h,0d4h,071h,071h,0d3h	; b7f0  Q.Q.q.q.qq.q.qq.
	defb 071h,0d4h,071h,071h,0d3h,071h,0d4h,071h,0d3h,071h,0d4h,071h,071h,0d3h,071h,0fdh	; b800  q.qq.q.q.q.qq.q.
	defb 094h,0b7h,0feh,001h,0f8h,00bh,0e9h,003h,0f2h,009h,0f1h,051h,0eah,005h,0dbh,003h	; b810  ...........Q....
	defb 0ebh,021h,080h,0d2h,001h,0d1h,001h,0eah,006h,0d2h,001h,001h,0eah,007h,001h,001h	; b820  .!..............
	defb 0d2h,001h,0eah,008h,001h,0d1h,001h,0eah,009h,0d2h,001h,001h,0eah,00ah,0d1h,001h	; b830  ................
	defb 0d2h,001h,0eah,00bh,0d1h,001h,0d2h,001h,0eah,00ch,001h,0d1h,001h,0eah,005h,0d2h	; b840  ................
	defb 081h,0d1h,081h,0eah,006h,0d2h,081h,081h,0eah,007h,0d1h,081h,0d2h,081h,0eah,008h	; b850  ................
	defb 081h,0d1h,081h,0eah,009h,0d2h,081h,081h,0eah,00ah,0d1h,081h,0d2h,081h,0eah,00bh	; b860  ................
	defb 0d1h,081h,0d2h,081h,0eah,00ch,081h,0d1h,081h,0eah,005h,0d2h,051h,0d1h,051h,0eah	; b870  ............Q.Q.
	defb 006h,0d2h,051h,051h,0eah,007h,0d1h,051h,0d2h,051h,0eah,008h,051h,0d1h,051h,0eah	; b880  ..QQ...Q.Q..Q.Q.
	defb 009h,0d2h,051h,051h,0eah,00ah,0d1h,051h,0d2h,051h,0eah,00bh,0d1h,051h,0d2h,051h	; b890  ..QQ...Q.Q...Q.Q
	defb 0eah,00ch,051h,0d1h,051h,0feh,001h,0f8h,00bh,0e9h,003h,0eah,007h,0d2h,071h,0d1h	; b8a0  ..Q.Q.........q.
	defb 071h,0eah,008h,0d2h,071h,071h,0eah,009h,0d1h,071h,0d2h,071h,0eah,00ah,071h,0d1h	; b8b0  q...qq...q.q..q.
	defb 071h,0eah,00bh,0d1h,071h,0d2h,071h,0d3h,071h,0eah,00ch,0d1h,071h,0d2h,071h,0eah	; b8c0  q...q.q.q...q.q.
	defb 00dh,0d1h,071h,071h,0eah,00ah,0d0h,021h,0feh,001h,0f8h,00bh,0e9h,003h,0eah,00bh	; b8d0  ..qq...!........
	defb 0dbh,002h,0ebh,031h,080h,0d1h,001h,0d0h,001h,0d1h,001h,0d0h,001h,0d1h,001h,0a1h	; b8e0  ...1............
	defb 001h,071h,0fbh,002h,0e5h,0b8h,0d2h,081h,0d0h,001h,0d2h,081h,0d0h,001h,0d2h,081h	; b8f0  .q..............
	defb 0d1h,0a1h,0d2h,081h,0d1h,071h,0fbh,002h,0f6h,0b8h,0d2h,051h,0d0h,001h,0d2h,051h	; b900  .....q.....Q...Q
	defb 0d0h,001h,0d2h,051h,0d1h,0a1h,0d2h,051h,0d1h,071h,0d2h,051h,0d1h,051h,0d2h,051h	; b910  ...Q...Q.q.Q.Q.Q
	defb 0d1h,031h,0d2h,051h,0d1h,021h,0d2h,051h,0d1h,031h,0d2h,071h,0d1h,021h,0d2h,071h	; b920  .1.Q.!.Q.1.q.!.q
	defb 0d1h,001h,0d2h,071h,0b1h,071h,0d1h,001h,0d2h,071h,0d1h,021h,0d2h,071h,0d1h,031h	; b930  ...q.q...q.!.q.1
	defb 0d2h,071h,0d1h,051h,0d2h,071h,0b1h,0feh,001h,0f8h,00bh,0e9h,003h,0eah,00bh,0dbh	; b940  .q.Q.q..........
	defb 004h,0ebh,011h,060h,0ddh,026h,052h,0d1h,003h,0d2h,071h,0d1h,023h,0d2h,071h,0d1h	; b950  ...`.&R...q.#.q.
	defb 033h,0d2h,071h,0d1h,053h,0d2h,071h,0d1h,033h,003h,0fbh,003h,057h,0b9h,0d1h,005h	; b960  3.q.S.q.3...W...
	defb 0d2h,071h,0d1h,023h,0d2h,071h,0d1h,033h,0d2h,071h,0d1h,053h,031h,021h,001h,021h	; b970  .q.#.q.3.q.S1!.!
	defb 0dbh,002h,0ebh,031h,080h,0d1h,001h,0eah,001h,001h,0eah,00bh,0d0h,001h,0eah,001h	; b980  ...1............
	defb 001h,0eah,00bh,0d1h,001h,0a1h,001h,071h,0fbh,002h,080h,0b9h,0d2h,081h,0eah,001h	; b990  .......q........
	defb 081h,0eah,00bh,0d0h,001h,0eah,001h,001h,0eah,00bh,0d2h,081h,0d1h,0a1h,0d2h,081h	; b9a0  ................
	defb 0d1h,071h,0fbh,002h,09ch,0b9h,0feh,001h,0f8h,00bh,0e9h,003h,0eah,00bh,0dbh,002h	; b9b0  .q..............
	defb 0ebh,031h,080h,0d2h,051h,0eah,001h,051h,0eah,00bh,0d0h,001h,0eah,001h,001h,0eah	; b9c0  .1..Q..Q........
	defb 00bh,0d2h,051h,0d1h,0a1h,0d2h,051h,0d1h,071h,0d2h,051h,0eah,001h,051h,0eah,00bh	; b9d0  ..Q...Q.q.Q..Q..
	defb 0d1h,051h,031h,0d2h,051h,0d1h,031h,021h,031h,0d2h,071h,0eah,001h,071h,0eah,00bh	; b9e0  .Q1.Q.1!1.q..q..
	defb 0d1h,021h,001h,0d2h,071h,0d1h,001h,0d2h,0b1h,0d1h,001h,0d2h,071h,0d1h,021h,0d2h	; b9f0  .!..q.......q.!.
	defb 071h,0d1h,031h,0d2h,071h,0d1h,051h,0d2h,071h,0b1h,0feh,001h,0f8h,00bh,0e9h,003h	; ba00  q.1.q.Q.q.......
	defb 0eah,00bh,0dbh,002h,0ebh,031h,080h,0d2h,001h,0eah,001h,001h,0eah,00bh,0d1h,001h	; ba10  .....1..........
	defb 0eah,001h,001h,0eah,00bh,0d2h,0a1h,0eah,001h,0a1h,0eah,00bh,071h,051h,0eah,001h	; ba20  ............qQ..
	defb 051h,0eah,00bh,031h,0eah,001h,031h,0eah,00bh,021h,0eah,001h,021h,0eah,00bh,001h	; ba30  Q..1..1..!..!...
	defb 0eah,001h,001h,0eah,00bh,021h,0fbh,002h,017h,0bah,0ebh,031h,080h,001h,0eah,001h	; ba40  .....!.....1....
	defb 001h,0eah,00bh,0d1h,001h,0eah,001h,001h,0eah,00bh,0d2h,0a1h,0eah,001h,0a1h,0eah	; ba50  ................
	defb 00bh,071h,053h,0eah,001h,051h,0eah,00bh,0d1h,051h,0eah,001h,051h,0eah,00bh,031h	; ba60  .qS..Q...Q..Q..1
	defb 0eah,001h,031h,0eah,00bh,001h,0eah,001h,001h,0feh,001h,0f8h,00bh,0e9h,003h,0eah	; ba70  ..1.............
	defb 00bh,0dbh,002h,0ebh,031h,080h,0d1h,073h,0d2h,071h,0d1h,053h,0d2h,071h,0d1h,033h	; ba80  ....1..s.q.S.q.3
	defb 0d2h,071h,0d1h,023h,0d2h,071h,0d1h,001h,0d2h,071h,0d1h,021h,0d2h,071h,0ebh,011h	; ba90  .q.#.q...q.!.q..
	defb 060h,0d1h,003h,0d2h,071h,0d1h,023h,0d2h,071h,0d1h,033h,0d2h,071h,0d1h,053h,0d2h	; baa0  `...q.#.q.3.q.S.
	defb 071h,0d1h,033h,003h,0fbh,002h,09eh,0bah,003h,0d2h,071h,0d1h,023h,0d2h,071h,0d1h	; bab0  q.3.......q.#.q.
	defb 033h,0d2h,071h,0d1h,053h,0d2h,071h,0d1h,031h,0d2h,071h,0d1h,051h,0d2h,071h,0feh	; bac0  3.q.S.q.1.q.Q.q.
	defb 001h,0f8h,00bh,0e9h,003h,0eah,00bh,0ebh,011h,060h,0d1h,073h,0d2h,0b1h,0d1h,053h	; bad0  .........`.s...S
	defb 0d2h,0b1h,0d1h,033h,0d2h,071h,0d1h,023h,0d2h,071h,0eah,00bh,091h,0d1h,091h,0d2h	; bae0  ...3.q.#.q......
	defb 0b1h,0d1h,0b1h,0fdh,0d8h,0b8h,0feh,001h,0e9h,006h,0eah,007h,0ech,0c0h,0d1h,060h	; baf0  ...............`
	defb 030h,0d2h,0b0h,0fbh,004h,0feh,0bah,0d1h,0b0h,060h,030h,0fbh,004h,008h,0bbh,0d0h	; bb00  0........`0.....
	defb 030h,0d1h,0b0h,060h,030h,060h,0b0h,0d0h,060h,030h,0d1h,0b0h,060h,0b0h,0d0h,030h	; bb10  0..`0`..`0..`..0
	defb 0b0h,060h,030h,060h,030h,0d1h,0b0h,0eah,004h,0d0h,032h,0ech,0eah,001h,031h,0ffh	; bb20  .`0`0.....2...1.
	defb 0feh,001h,0e9h,006h,0eah,007h,0ech,0c0h,0d2h,030h,0d3h,0b0h,060h,0fbh,004h,038h	; bb30  .........0..`..8
	defb 0bbh,0d2h,060h,030h,0d3h,0b0h,0fbh,004h,041h,0bbh,0d2h,0b0h,060h,030h,0d3h,0b0h	; bb40  ..`0....A...`0..
	defb 0d2h,030h,060h,0d1h,030h,0d2h,0b0h,060h,030h,060h,0b0h,0d1h,060h,030h,0d2h,0b0h	; bb50  .0`.0..`0`..`0..
	defb 0d1h,030h,0d2h,0b0h,060h,0eah,004h,0b2h,0ech,0eah,001h,0b1h,0ffh,0feh,001h,0e9h	; bb60  .0..`...........
	defb 006h,0eah,007h,0ech,0c0h,0d3h,0b0h,060h,030h,0fbh,004h,075h,0bbh,0d2h,030h,0d3h	; bb70  .......`0..u..0.
	defb 0b0h,060h,0fbh,004h,07dh,0bbh,0d2h,060h,030h,0d3h,0b0h,060h,0b0h,0d2h,030h,0b0h	; bb80  .`..}..`0..`..0.
	defb 060h,030h,0d3h,0b0h,0d2h,030h,060h,0d1h,030h,0d2h,0b0h,060h,0b0h,060h,030h,0eah	; bb90  `0...0`.0..`.`0.
	defb 004h,062h,0ech,0eah,001h,061h,0ffh,0feh,001h,0f8h,01dh,0e9h,006h,0eah,00bh,0ebh	; bba0  .b...a..........
	defb 001h,070h,0d1h,060h,030h,0d2h,0b0h,0fbh,004h,0b2h,0bbh,0d1h,0b0h,060h,030h,0fbh	; bbb0  .p.`0........`0.
	defb 004h,0bch,0bbh,0d0h,030h,0d1h,0b0h,060h,030h,060h,0b0h,0d0h,060h,030h,0d1h,0b0h	; bbc0  ....0..`0`..`0..
	defb 060h,0b0h,0d0h,030h,0b0h,060h,030h,060h,030h,0d1h,0b0h,0d0h,033h,0ech,0eah,001h	; bbd0  `..0.`0`0...3...
	defb 031h,0ffh,0feh,001h,0f8h,01dh,0e9h,006h,0eah,00bh,0ebh,001h,080h,0d2h,030h,0d3h	; bbe0  1.............0.
	defb 0b0h,060h,0fbh,004h,0edh,0bbh,0d2h,060h,030h,0d3h,0b0h,0fbh,004h,0f6h,0bbh,0d2h	; bbf0  .`.....`0.......
	defb 0b0h,060h,030h,0d3h,0b0h,0d2h,030h,060h,0d1h,030h,0d2h,0b0h,060h,030h,060h,0b0h	; bc00  .`0...0`.0..`0`.
	defb 0d1h,060h,030h,0d2h,0b0h,0d1h,030h,0d2h,0b0h,060h,0b3h,0ech,0eah,001h,0b1h,0ffh	; bc10  .`0...0..`......
	defb 0feh,001h,0f8h,05ch,0e9h,006h,0eah,00eh,0ddh,049h,042h,0d4h,0b3h,0b0h,0b0h,0b2h	; bc20  ...\.....IB.....
	defb 062h,0d3h,033h,030h,030h,032h,0d4h,0b2h,0d3h,063h,060h,060h,062h,0d4h,0b2h,0d3h	; bc30  b.3002...c``b...
	defb 0b3h,0d4h,0b0h,0b0h,0ebh,001h,070h,0b3h,0ech,0eah,001h,0b1h,0ffh,0feh,001h,0f8h	; bc40  ......p.........
	defb 01dh,0e9h,006h,0eah,00bh,0ebh,001h,080h,0d3h,0b0h,060h,030h,0fbh,004h,058h,0bch	; bc50  ..........`0..X.
	defb 0d2h,030h,0d3h,0b0h,060h,0fbh,004h,060h,0bch,0d2h,060h,030h,0d3h,0b0h,060h,0b0h	; bc60  .0..`..`..`0..`.
	defb 0d2h,030h,0b0h,060h,030h,0d3h,0b0h,0d2h,030h,060h,0d1h,030h,0d2h,0b0h,060h,0b0h	; bc70  .0.`0...0`.0..`.
	defb 060h,030h,063h,0ech,0eah,001h,061h,0ffh,0feh,001h,0f8h,01dh,0e9h,006h,0eah,00bh	; bc80  `0c...a.........
	defb 0ebh,001h,070h,0d2h,060h,030h,0d3h,0b0h,0fbh,004h,093h,0bch,0d2h,0b0h,060h,030h	; bc90  ..p.`0........`0
	defb 0fbh,004h,09dh,0bch,0d1h,030h,0d2h,0b0h,060h,030h,060h,0b0h,0d1h,060h,030h,0d2h	; bca0  .....0..`0`..`0.
	defb 0b0h,060h,0b0h,0d1h,030h,0b0h,060h,030h,060h,030h,0d2h,0b0h,0d1h,033h,0ech,0eah	; bcb0  .`..0.`0`0...3..
	defb 001h,031h,0ffh,0feh,004h,0d0h,0e9h,005h,095h,095h,007h,091h,095h,003h,095h,095h	; bcc0  .1..............
	defb 009h,091h,093h,0feh,010h,0d0h,093h,0fdh,0c3h,0bch,0feh,001h,0e9h,005h,0eah,005h	; bcd0  ................
	defb 0c0h,0ebh,021h,050h,0d1h,091h,091h,0d0h,091h,0d1h,091h,0fdh,0e4h,0bch,0feh,001h	; bce0  ..!P............
	defb 0e9h,005h,0c1h,0f2h,020h,0f1h,042h,0eah,006h,0ech,0d2h,093h,0d1h,041h,023h,001h	; bcf0  .... .B......A#.
	defb 0d2h,0b1h,0d1h,003h,0d2h,0b1h,091h,0b3h,091h,073h,091h,091h,0d1h,041h,023h,07fh	; bd00  .........s...A#.
	defb 0f3h,0eah,002h,075h,0eah,005h,0f2h,020h,0d2h,041h,091h,0d1h,041h,023h,001h,0d2h	; bd10  ...u... .A..A#..
	defb 0b3h,0d1h,001h,0d2h,0b1h,091h,0b1h,091h,075h,093h,0d1h,041h,021h,021h,07fh,0f3h	; bd20  ........u..A!!..
	defb 0eah,002h,075h,0fdh,0f3h,0bch,0feh,001h,0f8h,047h,0f2h,020h,0f1h,042h,0e9h,005h	; bd30  ..u......G. .B..
	defb 0dbh,003h,0eah,00ah,0ebh,021h,050h,0d2h,093h,0d1h,041h,023h,001h,0d2h,0b1h,0d1h	; bd40  .....!P...A#....
	defb 003h,0d2h,0b1h,091h,0b3h,091h,073h,091h,091h,0d1h,041h,023h,07fh,0ech,0f3h,0eah	; bd50  ......s...A#....
	defb 002h,075h,0eah,00ah,0f2h,020h,0ebh,021h,050h,0d2h,041h,091h,0d1h,041h,023h,001h	; bd60  .u... .!P.A..A#.
	defb 0d2h,0b3h,0d1h,001h,0d2h,0b1h,091h,0b1h,091h,075h,093h,0d1h,041h,021h,021h,07fh	; bd70  .........u..A!!.
	defb 0ech,0f3h,0eah,002h,075h,0fdh,036h,0bdh,0feh,001h,0f8h,015h,0e9h,005h,0eah,007h	; bd80  ....u.6.........
	defb 0dbh,001h,0ebh,009h,050h,0d1h,091h,091h,0d0h,091h,0d1h,091h,0fdh,088h,0bdh,0feh	; bd90  ....P...........
	defb 001h,0f8h,05ch,0d6h,003h,002h,0e9h,005h,0eah,00fh,0dbh,002h,0ebh,009h,050h,0d4h	; bda0  ..\...........P.
	defb 095h,091h,0ech,0eah,001h,092h,0c8h,0eah,00fh,0ebh,009h,050h,091h,091h,0ech,0eah	; bdb0  ...........P....
	defb 002h,091h,0eah,001h,091h,0c3h,0eah,00fh,0ebh,009h,050h,055h,051h,0ech,0eah,001h	; bdc0  ..........PUQ...
	defb 052h,0cah,0eah,00fh,0ebh,009h,050h,051h,073h,083h,0fdh,09fh,0bdh,0feh,001h,0f8h	; bdd0  R.....PQs.......
	defb 047h,0f2h,020h,0f1h,052h,0e9h,005h,0dbh,002h,0eah,00ah,0ebh,021h,050h,0d2h,043h	; bde0  G. .R.......!P.C
	defb 0d1h,001h,0d2h,0b3h,091h,071h,093h,071h,041h,073h,041h,023h,041h,041h,0d1h,001h	; bdf0  .....q.qAsA#AA..
	defb 0d2h,0b3h,0d1h,02fh,0ech,0eah,002h,0f3h,025h,0f2h,020h,0eah,00ah,0ebh,021h,050h	; be00  .../....%. ...!P
	defb 0d2h,001h,041h,0d1h,001h,0d2h,0b3h,091h,073h,091h,071h,041h,071h,041h,025h,043h	; be10  ..A.....s.qAqA%C
	defb 0d1h,001h,0d2h,0b1h,0b1h,0d1h,02fh,0ech,0eah,002h,0f3h,025h,0fdh,0ddh,0bdh,0feh	; be20  ....../....%....
	defb 001h,0f8h,05ch,0f2h,018h,0f2h,053h,0ddh,016h,042h,0eah,008h,0dbh,002h,0e9h,005h	; be30  ..\...S..B......
	defb 0d1h,001h,0ddh,006h,032h,00bh,0edh,004h,0ddh,086h,032h,043h,021h,001h,023h,001h	; be40  ....2.....2C!.#.
	defb 0d2h,0b3h,0d1h,001h,007h,0eeh,001h,0d2h,07fh,0efh,0eah,008h,0b1h,0d1h,021h,071h	; be50  ..............!q
	defb 0ddh,006h,032h,00fh,0ddh,086h,032h,041h,021h,001h,021h,001h,0d2h,0b5h,0d1h,005h	; be60  ..2...2A!.!.....
	defb 0eeh,001h,0d1h,07bh,0efh,0d2h,071h,0b1h,0d1h,021h,0d2h,0b1h,0d1h,021h,071h,0eah	; be70  ...{..q..!...!q.
	defb 007h,0b1h,0fdh,02fh,0beh	; be80

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final de la imagen; leidos 0 de 379 bytes con
;   todas las musicas (tools/lee_datos_scc.py)
;   0xbe85..0xc000  (379 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be85  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be95  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bea5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; beb5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bec5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bed5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bee5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bef5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf05  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf15  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf25  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf35  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf45  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf55  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf65  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf75  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf85  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf95  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfa5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfb5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfc5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfd5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfe5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bff5  ...........
