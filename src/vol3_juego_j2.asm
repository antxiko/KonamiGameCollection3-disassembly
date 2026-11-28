; ==========================================================================
; Konami Game Collection - vol3 - juego_j2 (se ejecuta en 0x4000)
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
SALTO_AL_INC_BC:	equ 0x05f14
SALTO_AL_LD_FF:	equ 0x06087
SALTO_AL_INC_BC_2:	equ 0x06233

; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l4588h:	equ 0x04588

; ======================================================================
; CODIGO 0x4000..0x409f  (159 bytes)
; ======================================================================


L_4000:
	di			;4000   ; DISCO: donde el cartucho lleva su cabecera ("AB" y la entrada, 0x4010), el disco empieza ya por INIT (di / im 1 / la pila): el cargador salta a 0x4000
	im 1		;4001
	ld sp,0e400h		;4003   ; la pila arranca en 0xE400
	ld hl,0e000h		;4006   ; borra de un ldir la RAM de trabajo, 0xE000-0xE3FF
	ld de,0e001h		;4009
	ld bc,003ffh		;400c
	ld (hl),000h		;400f
	ldir		;4011
	xor a			;4013   ; DISCO: 39 bytes distintos del cartucho, con bytes de mas o de menos (tras INIT)
	ld (0d507h),a		;4014
	ld a,001h		;4017
	ld (0e006h),a		;4019
	ld (0d506h),a		;401c
	call L_4AE4		;401f
	ld a,0c3h		;4022
	ld (0fd9ah),a		;4024
	ld hl,0c800h		;4027
	ld (0fd9bh),hl		;402a
	xor a			;402d
	ld (0e006h),a		;402e
	ld (0d506h),a		;4031
	call 0013eh		;4034   ; BIOS RDVDP - Reads VDP status register
	ei			;4037
L_4038:
	jr L_4038		;4038
SUMA_A_HL:		; HL = HL + A, con acarreo a H
	add a,l			;403a   ; el acarreo solo puede subir uno, asi que basta con inc h
	ld l,a			;403b
	ret nc			;403c
	inc h			;403d
	ret			;403e
SUMA_A_DE:		; DE = DE + A, con acarreo a D
	add a,e			;403f   ; la gemela de 0x403A para DE, que es el registro de los guiones
	ld e,a			;4040
	ret nc			;4041
	inc d			;4042
	ret			;4043

; ----------------------------------------------------------------------
; EL DESPACHADOR. El pop hl coge la direccion de retorno, o sea la tabla que va PEGADA al CALL; A la indexa y se salta por ella.
; ----------------------------------------------------------------------
DESPACHA:		; Salta por la tabla que sigue al CALL, indexada por A
	pop hl			;4044   ; el pop coge la direccion de retorno: la tabla va PEGADA detras del call
	add a,a			;4045   ; dos bytes por entrada, asi que el indice se dobla
	call SUMA_A_HL		;4046
	ld e,(hl)			;4049   ; saca el puntero de la tabla...
	inc hl			;404a
	ld d,(hl)			;404b
	ex de,hl			;404c
	jp (hl)			;404d   ; ...y salta a el sin gastar pila
MUERTA_INTERCAMBIA:		; Intercambia B bytes entre (HL) y (DE). Nadie la llama
	ld c,(hl)			;404e   ; intercambia B bytes entre (HL) y (DE) usando C de apoyo. Nadie la llama
	ld a,(de)			;404f
	ld (hl),a			;4050
	ld a,c			;4051
	ld (de),a			;4052
	inc hl			;4053
	inc de			;4054
	djnz MUERTA_INTERCAMBIA		;4055
	ret			;4057
MUERTA_CELDA:		; De HL saca la direccion de la tabla de nombres. Nadie la llama
	ld a,l			;4058   ; de un punto en pixels saca su celda: entra la columna en H y la fila en L
	rra			;4059   ; los seis rra dejan en A los bits altos de la fila...
	rra			;405a
	rra			;405b
	rra			;405c
	rr h		;405d   ; ...y los tres rr h van metiendo la fila por arriba de H
	rra			;405f
	rr h		;4060
	rra			;4062
	rr h		;4063
	ld l,h			;4065   ; H queda con fila*32 + columna/8 dentro del tercio, y pasa a L
	and 003h		;4066   ; los dos bits que quedan en A son el tercio (0..2)
	add a,038h		;4068   ; 0x3800 es la tabla de nombres: HL sale ya apuntando a la celda
	ld h,a			;406a
	ret			;406b
MUERTA_POR_OCHO:		; HL = HL*8 recolocado en H:L. Nadie la llama
	add hl,hl			;406c   ; la vuelta de 0x4058: de la celda saca el punto en pixels. Nadie la llama
	add hl,hl			;406d
	add hl,hl			;406e
	ld a,h			;406f   ; HL*8 deja la fila en H y la columna en pixels en L...
	rla			;4070
	rla			;4071
	rla			;4072
	and 0f8h		;4073
	ld h,l			;4075   ; ...asi que se cruzan: H se queda la columna y L la fila por ocho
	ld l,a			;4076
	ret			;4077

; ----------------------------------------------------------------------
; LA MAQUINA DE ESTADOS. 0xE000 es el estado y 0xE001 el subestado.
; ----------------------------------------------------------------------
PASO_DE_ESTADO:		; Un paso de la maquina de estados
	ld hl,0e003h		;4078   ; 0xE003 cuenta fotogramas sin parar
	inc (hl)			;407b   ; 0xE003 cuenta fotogramas; en 0xE005 queda su parte baja
	ld a,(hl)			;407c
	and 007h		;407d   ; los tres bits bajos, que es el ritmo que usan las animaciones
	inc hl			;407f
	inc hl			;4080
	ld (hl),a			;4081
	ld a,(0e002h)		;4082   ; bit 6 de 0xE002: hay partida en marcha
	and 040h		;4085
	ld hl,0410dh		;4087   ; sin partida en marcha el retorno comun es 0x4B8F, el que lee el mando de la pantalla de titulo; con partida, 0x410D, que es un ret pelado
	jr nz,DESPACHA_ESTADO		;408a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,04b8fh		;408c
DESPACHA_ESTADO:		; Lee 0xE000/0xE001 y salta al manejador que toque
	ld bc,(0e000h)		;408f   ; C es el estado y B el subestado
	ld a,c			;4093
	cp 003h		;4094   ; el estado 3 es el unico que no lleva retorno comun: acaba en un jp
	jr z,LLAMA_A_LA_TABLA		;4096
	push hl			;4098   ; empuja el retorno comun
LLAMA_A_LA_TABLA:		; El CALL que lleva la tabla de estados pegada detras
	call DESPACHA		;4099
	xor h			;409c
	ld b,b			;409d
	jp (hl)			;409e

; ----------------------------------------------------------------------
; DATOS tabla_estados (tramo): Los ocho manejadores de estado, indexados por
;   0xE000
;   0x409f..0x40ac  (13 bytes)  de 0x409c..0x40ac (16 bytes)
DATA_tabla_estados_409F:
	defb 040h,0f0h,040h,00eh,041h,022h,041h,04eh,041h,062h,041h,08eh,041h	; 409f  @.@.A"ANAbA.A	DISCO: datos distintos del cartucho (datos tabla_estados) (desde 0x40A6, 2 bytes)

; ======================================================================
; CODIGO 0x40ac..0x42e5  (569 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ESTADO 0. Cortinilla de entrada de la pantalla de titulo.
; ----------------------------------------------------------------------
ESTADO_0:		; Cortinilla de entrada del titulo, un anillo cada dos fotogramas
	djnz ESTADO_0_SUB_1		;40ac   ; B trae el subestado y el djnz lo baja: el subestado 0 cae al ULTIMO bloque de la cadena, el 1 al primero
	ld a,(0e003h)		;40ae   ; un anillo cada dos fotogramas: el bit 0 del contador
	rra			;40b1
	ret nc			;40b2
	call PASO_CORTINILLA		;40b3   ; dibuja un anillo mas; con cero acaba la cortinilla
	ret nz			;40b6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,04919h		;40b7   ; ya cerrada, escribe VIDEO CARTRIDGE
	call PINTA_GUION		;40ba
	xor a			;40bd   ; cuenta atras a cero, o sea 256 fotogramas de letrero
	jr FIJA_ESPERA		;40be
ESTADO_0_SUB_1:		; Espera 256 fotogramas y se lleva el letrero VIDEO CARTRIDGE
	djnz ESTADO_0_SUB_2		;40c0   ; subestado 2: el letrero ya esta puesto
	ld hl,0e004h		;40c2   ; cuando se acaba la espera se lleva el letrero
	dec (hl)			;40c5
	ret nz			;40c6
	ld de,04919h		;40c7   ; el mismo guion, ahora escribiendo ceros: eso lo borra
	call borra_guion		;40ca   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_4AB0		;40cd   ; y entran los graficos del titulo
	jr SUBE_SUBESTADO		;40d0
ESTADO_0_SUB_2:		; Carga el rotulo del titulo
	djnz ESTADO_0_SUB_3		;40d2   ; subestado 3
	call L_4AD7		;40d4   ; pinta el rotulo SKY JAGUAR y el PUSH SPACE KEY
	xor a			;40d7   ; sin espera: al estado 1
	jp ESPERA_Y_SUBE_ESTADO		;40d8
ESTADO_0_SUB_3:		; Rearma el VDP, el sonido y la cortinilla
	call L_4AF8		;40db   ; subestado 0, el primero que corre: deja la pantalla lista
	call BORRA_NOMBRES		;40de   ; los ocho registros del VDP
	call L_8B62		;40e1   ; y el color entero de los caracteres lisos 0x00-0x0F
	call ARRANCA_CORTINILLA		;40e4   ; arma la cortinilla de anillos
	jr SUBE_SUBESTADO		;40e7

; ----------------------------------------------------------------------
; ESTADO 1. Espera.
; ----------------------------------------------------------------------
ESTADO_1:		; Cuenta atras a secas
	ld hl,0e004h		;40e9   ; el estado 1 solo hace tiempo
	dec (hl)			;40ec
	ret nz			;40ed
	jr ESPERA_24		;40ee   ; agotada la cuenta, al estado 2

; ----------------------------------------------------------------------
; ESTADO 2. LA DEMOSTRACION: la misma fase, jugada por el guion de mandos falsos de 0x492F.
; ----------------------------------------------------------------------
ESTADO_2:		; Un paso de la fase de la demostracion
	djnz ESTADO_2_SUB_1		;40f0   ; subestado 1 en adelante: la demostracion ya rueda
	call PASO_DE_FASE		;40f2   ; un paso de la fase
	ld a,(0e053h)		;40f5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xE053 a cero es que la fase se ha terminado
	or a			;40f8
	ret nz			;40f9
A_FIN_DE_PARTIDA:		; Deja el estado en 0: se acabo la demostracion o la partida
	xor a			;40fa   ; estado 0: la cortinilla de la pantalla de titulo otra vez
	jp FIJA_ESTADO		;40fb
ESTADO_2_SUB_1:		; Monta la escena de la demostracion y espera 24 fotogramas
	call BORRA_NOMBRES		;40fe   ; subestado 0: monta la escena de la demostracion
	call L_4964		;4101
	ld a,018h		;4104   ; 24 fotogramas para que se vea la pantalla montada
FIJA_ESPERA:		; Deja A en la cuenta atras 0xE004
	ld (0e004h),a		;4106
SUBE_SUBESTADO:		; Suma uno a 0xE001
	ld hl,0e001h		;4109   ; el subestado siempre sube de uno en uno
	inc (hl)			;410c
	ret			;410d

; ----------------------------------------------------------------------
; ESTADO 3. Arranca la partida de verdad.
; ----------------------------------------------------------------------
ESTADO_3:		; Pide la musica de arranque, prepara la partida y pasa al 4
	ld a,093h		;410e   ; 0x93 es la musica de arranque; mientras suena, FOTOGRAMA no deja correr la fase
	call 0c87fh		;4110   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call PREPARA_PARTIDA		;4113   ; vidas, escena, puntos y demas a los valores de arranque
	jp ESPERA_24		;4116
VUELVE_AL_TITULO:		; Borra la pantalla, carga el titulo y sube el subestado
	call BORRA_NOMBRES		;4119   ; el camino de vuelta al titulo cuando se acaba la partida
	call L_4AAB		;411c
	jp SUBE_SUBESTADO		;411f

; ----------------------------------------------------------------------
; ESTADO 4. Prepara una vida: quita una y coloca el avion.
; ----------------------------------------------------------------------
ESTADO_4:		; Espera, coloca el avion y marca la fase en marcha
	djnz ESTADO_4_SUB_1		;4122   ; subestado 1: el panel ya esta repintado
	ld hl,0e004h		;4124
	dec (hl)			;4127
	ret nz			;4128
	call ARRANCA_VIDA		;4129   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | coloca el avion en su sitio de salida
	ld hl,0e053h		;412c   ; 0xE053 a uno: la fase esta en marcha
	ld (hl),001h		;412f
ESPERA_24:		; Espera 24 y pasa al estado siguiente
	ld a,018h		;4131   ; 24 fotogramas es la espera de todos los cambios de estado
ESPERA_Y_SUBE_ESTADO:		; Deja A en 0xE004 y sube el estado
	ld (0e004h),a		;4133
SUBE_ESTADO:		; Suma uno a 0xE000 y pone el subestado a cero
	ld hl,0e000h		;4136   ; 0xE000 es el estado...
	inc (hl)			;4139
SUBESTADO_CERO:		; Devuelve el subestado a cero
	xor a			;413a   ; ...y el subestado vuelve a cero al cambiar de estado
	ld (0e001h),a		;413b
	ret			;413e
ESTADO_4_SUB_1:		; Quita una vida, repinta el panel y espera
	call BORRA_NOMBRES		;413f   ; subestado 0: se acaba de perder una vida
	ld hl,0e050h		;4142   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | una vida menos
	dec (hl)			;4145
	call PINTA_PANEL		;4146
	ld a,001h		;4149   ; un solo fotograma de espera
	jp FIJA_ESPERA		;414b
ESTADO_5:		; Un paso de la fase de la partida hasta que la fase acaba
	call PASO_DE_FASE		;414e   ; los estados 2 y 5 pisan la misma fase; lo que cambia es de donde salen los mandos
	ld a,(0e053h)		;4151
	or a			;4154
	ret nz			;4155
	ld (0e1ddh),a		;4156   ; 0xE1DD a cero al acabar
	jr ESPERA_24		;4159
MUERTA_ESTADO7:		; Pondria el estado 7. Ningun salto entra aqui
	ld a,007h		;415b   ; pondria el estado 7, pero ni la tabla ni ningun salto entran aqui
	ld (0e000h),a		;415d
	jr SUBE_ESTADO		;4160

; ----------------------------------------------------------------------
; ESTADO 6. GAME OVER: si quedan vidas vuelve al 4, si no al titulo.
; ----------------------------------------------------------------------
ESTADO_6:		; Con vidas vuelve al 4; sin vidas, GAME OVER
	ld a,(0e050h)		;4162   ; sin vidas se acabo la partida
	or a			;4165
	jr z,FIN_DE_PARTIDA		;4166
	ld a,004h		;4168   ; con vidas, al estado 4, que es el que arranca una vida nueva
FIJA_ESTADO:		; Pone A como estado, espera 24 y vuelve al subestado cero
	ld (0e000h),a		;416a
	ld a,018h		;416d   ; otros 24 fotogramas
	ld (0e004h),a		;416f
	jr SUBESTADO_CERO		;4172
FIN_DE_PARTIDA:		; Apaga los sprites, escribe GAME  OVER y va al estado 6
	call APAGA_SPRITES_9		;4174   ; deja solo las ocho primeras fichas de sprite
	call 0c8cbh		;4177   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | vuelca el silencio al PSG en el acto
	ld de,0490ch		;417a   ; el guion del GAME OVER
	call PINTA_GUION		;417d
	ld a,006h		;4180   ; el 6 ya estaba puesto: aqui solo se llega desde el propio estado 6
	ld (0e000h),a		;4182
	ld a,099h		;4185   ; 0x99 es la musica de fin de partida
	call 0c87fh		;4187   ; DISCO: al gancho (pide_2) en vez de `call PONE_SONIDO`
	xor a			;418a
	jp ESPERA_Y_SUBE_ESTADO		;418b

; ----------------------------------------------------------------------
; ESTADO 7. Espera al disparo para volver a empezar.
; ----------------------------------------------------------------------
ESTADO_7:		; Con el disparo vuelve al titulo y arranca otra partida
	ld de,0e002h		;418e   ; DE apunta a los bits de partida para lo que venga
	ld a,(0e009h)		;4191   ; bit 4 de los mandos recien pulsados: el disparo
	and 010h		;4194
	jr z,ESTADO_7_ESPERA		;4196
	ld a,(de)			;4198   ; baja el bit 6: ya no hay partida en marcha
	and 0bfh		;4199
	ld (de),a			;419b
	call VUELVE_AL_TITULO		;419c   ; vuelve a la pantalla de titulo
	pop de			;419f   ; tira el retorno comun que empujo el despachador
	ld hl,00001h		;41a0   ; estado 0 y subestado 1: la cortinilla ya no se rehace
	ld (0e000h),hl		;41a3
	ld a,09dh		;41a6   ; 0x9D es el silencio: su guion es un 0xFF pelado en los tres canales
	jp 0c87fh		;41a8   ; DISCO: al gancho (pide_2) en vez de `jp PONE_SONIDO`
ESTADO_7_ESPERA:		; Sin disparo, espera a que acabe el sonido
	ld a,(0e01ah)		;41ab   ; el canal A sigue en 0x99 mientras suena el GAME OVER
	cp 099h		;41ae
	ret z			;41b0
	ld a,(de)			;41b1   ; acabada la musica, cierra la partida el solo
	and 0bfh		;41b2
	ld (de),a			;41b4
	jp A_FIN_DE_PARTIDA		;41b5
ARRANCA_CORTINILLA:		; Prepara la cortinilla de la pantalla de titulo
	ld a,011h		;41b8   ; diecisiete anillos de cortinilla
	ld (0e00dh),a		;41ba
	ld hl,03aaah		;41bd   ; el primero arranca en la celda 0x3AAA, abajo del todo
	ld (0e00eh),hl		;41c0
	ld b,0e4h		;41c3   ; 0xE4 pinta el borde mientras dura la cortinilla
	jp L_4B10		;41c5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
PASO_CORTINILLA:		; Un anillo de la cortinilla, de fuera adentro
	ld hl,(0e00eh)		;41c8   ; cada paso sube una fila entera
	ld de,0ffe0h		;41cb
	add hl,de			;41ce
	ld (0e00eh),hl		;41cf
	ld a,040h		;41d2   ; el adorno arranca en el caracter 0x40 y va subiendo
	ld b,003h		;41d4   ; tres celdas en la primera fila...
	call ANILLO_CORTINILLA		;41d6
	ld bc,00b0ch		;41d9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ...once en la segunda...
	call ANILLO_CORTINILLA		;41dc
	ld b,c			;41df   ; ...y doce en la tercera
	call ANILLO_CORTINILLA		;41e0
	xor a			;41e3   ; y borra las doce de la cuarta, que es la que va quedando atras
	call rellena_vram		;41e4
	ld hl,0e00dh		;41e7   ; un anillo menos
	dec (hl)			;41ea
	ret			;41eb
ANILLO_CORTINILLA:		; Pinta B celdas y baja una fila
	push hl			;41ec   ; se guarda el arranque de la fila para poder bajar a la siguiente
ANILLO_BUCLE:		; Cada celda del anillo lleva el patron siguiente
	call 0004dh		;41ed   ; BIOS WRTVRM - Writes data in VRAM | cada celda lleva el caracter siguiente: el adorno no se repite
	inc hl			;41f0
	inc a			;41f1
	djnz ANILLO_BUCLE		;41f2
	pop de			;41f4
	ld hl,00020h		;41f5   ; 0x20 es una fila de la tabla de nombres
	add hl,de			;41f8
	ret			;41f9
PASO_DE_FASE:		; Un fotograma de la fase en marcha
	ld hl,0e1dch		;41fa   ; 0xE1DC es la espera de entrada: mientras corre, la fase esta quieta
	ld a,(hl)			;41fd
	and a			;41fe
	jr z,FOTOGRAMA		;41ff
	dec (hl)			;4201
	ret nz			;4202

; ----------------------------------------------------------------------
; EL FOTOGRAMA DE LA PARTIDA. Todo lo que pasa en un barrido.
; ----------------------------------------------------------------------
FOTOGRAMA:		; Todo lo que pasa en un barrido de la partida
	ld a,(0e01ah)		;4203   ; mientras suena la musica de arranque (0x93) no hay fotograma
	cp 093h		;4206
	ret z			;4208
	call SPRITES_A_VRAM		;4209   ; los sprites a la VRAM
	call PASO_DE_FONDO		;420c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el fondo
	call MUEVE_AVION		;420f   ; el avion
	call TOCA_ENEMIGO		;4212   ; el enemigo que toca
	call RECORRE_OBJETOS		;4215   ; los siete objetos
	call PASO_OBJETOS		;4218
	ld a,(0e1b0h)		;421b   ; 0xE1B0 a 7 pide el reparto de enemigos cada 60 fotogramas
	cp 007h		;421e
	call z,REPARTE_CADA_60		;4220
	call RECORRE_HUECOS_DISPARO		;4223
	call PASO_DISPAROS_MUEVE		;4226
	call PASO_DISPAROS		;4229
	call DISPARA		;422c
	call MUEVE_BALAS		;422f
	call CHOQUES_AVION_OBJETOS		;4232
	call CHOQUES_AVION_DISPAROS		;4235
	call CHOQUES_BALAS_OBJETOS		;4238
	call EPISODIO_GIGANTE		;423b
	ld a,(0e140h)		;423e   ; el episodio del gigante, en los dos bits de abajo
	and 003h		;4241
	jr z,FOTOGRAMA_FIN		;4243
	cp 002h		;4245   ; con 2 el gigante esta en pantalla y ademas siguen saliendo enemigos
	call z,ENEMIGO_PERIODICO		;4247
	call RECORRE_GIGANTE		;424a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call MUEVE_GIGANTE		;424d
	ld a,(0e140h)		;4250   ; solo el episodio 2 anima y pinta el cuerpo del bicho
	cp 002h		;4253
	jr nz,FOTOGRAMA_GIGANTE		;4255
	call RITMO_GIGANTE		;4257
	call PINTA_GIGANTE		;425a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
FOTOGRAMA_GIGANTE:		; Los sprites y los choques del enemigo grande
	call GIGANTE_A_SPRITES		;425d   ; los sprites del gigante son las piezas a las que se dispara
	call CHOQUES_BALAS_GIGANTE		;4260
FOTOGRAMA_FIN:		; Los caracteres del gigante y el reparto de oleadas
	call CARGA_GIGANTE		;4263   ; los caracteres del gigante se cargan a plazos, un trozo por fotograma
	jp REVISA_OLEADA		;4266
ARRANCA_VIDA:		; Coloca el avion y los contadores para una vida nueva
	ld b,0e0h		;4269   ; 0xE0 apaga la pantalla mientras se rehace
	call L_4B10		;426b
	call APAGA_FICHAS		;426e   ; quita las fichas de sprite de en medio
	ld hl,0e200h		;4271   ; los siete huecos de objeto y todo 0xE200-0xE33F a cero
	ld de,0e201h		;4274
	ld bc,0013fh		;4277
	ld (hl),000h		;427a
	ldir		;427c
	ld de,0e180h		;427e   ; el avion vuelve a su fila y su columna de salida
	ld hl,042e5h		;4281
	ld bc,00007h		;4284
	ldir		;4287
	ld hl,0e1b8h		;4289   ; la posicion en la fase retrocede al multiplo de 64 filas de mas abajo
	ld a,0c0h		;428c
	and (hl)			;428e
	ld (hl),a			;428f
	inc hl			;4290   ; 0xE1BA a cero: sin desplazamiento fino
	inc hl			;4291
	ld (hl),000h		;4292
	xor a			;4294
	ld (0e1d9h),a		;4295   ; contadores de oleada, objetos vivos y cuenta de muerte, todos a cero
	ld (0e196h),a		;4298
	ld (0e1cfh),a		;429b
	ld (0e194h),a		;429e
	ld (0e1d4h),a		;42a1
	ld (0e1d5h),a		;42a4
	ld (0e198h),a		;42a7
	ld (0e1ddh),a		;42aa
	call ARRANCA_OLEADAS		;42ad   ; reparte la oleada que toca a esta altura de la fase
	ld hl,0e140h		;42b0
	ld a,(hl)			;42b3   ; si el gigante estaba en marcha hay que decidir si sigue
	ld c,(hl)			;42b4
	and 003h		;42b5
	jr z,BORRA_EXPLOSIONES		;42b7
	inc hl			;42b9
	dec a			;42ba   ; con el episodio 1 (aun no ha llegado) se cancela...
	ld a,008h		;42bb   ; ...y con el 2 o el 3 se queda, con el fotograma en 8
	jr nz,GUARDA_GIGANTE		;42bd
	xor a			;42bf
	ld c,a			;42c0
GUARDA_GIGANTE:		; Deja el episodio del gigante como estaba
	ld (hl),a			;42c1   ; deja el fotograma del gigante...
	dec hl			;42c2   ; ...y su episodio
	ld (hl),c			;42c3
	call MUEVE_GIGANTE		;42c4   ; y lo vuelve a colocar en sus sprites
	call GIGANTE_A_SPRITES		;42c7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
BORRA_EXPLOSIONES:		; Deja a cero las seis explosiones y espera 0x60
	ld hl,0e145h		;42ca   ; las seis explosiones a cero
	ld de,0e146h		;42cd
	ld bc,00005h		;42d0
	ld (hl),000h		;42d3
	ldir		;42d5
	ld a,060h		;42d7   ; 0x60 fotogramas de espera antes de que la fase eche a andar
	ld (0e1dch),a		;42d9
	call AVION_A_SPRITES		;42dc   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos (tras BORRA_EXPLOSIONES) | el avion a sus dos fichas...
	call SPRITES_A_VRAM		;42df   ; ...y las fichas a la VRAM
	jp PINTA_FONDO		;42e2   ; y el fondo entero de una vez

; ----------------------------------------------------------------------
; DATOS estado_inicial_avion: Los siete bytes que van a 0xE180: fila 0xA0,
;   columna 0x5C y los patrones
;   0x42e5..0x42ec  (7 bytes)
DATA_estado_inicial_avion:
	defb 000h,0a0h,05ch,000h,004h,004h,00fh	; 42e5

; ======================================================================
; CODIGO 0x42ec..0x458a  (670 bytes)
; ======================================================================


PASO_DE_MUERTE:		; La cuenta atras de la explosion del avion
	inc hl			;42ec   ; 0xE1D0 es la cuenta atras de la explosion del avion
	dec (hl)			;42ed
	jr z,MUERTE_FIN		;42ee
	ld a,(hl)			;42f0   ; la explosion cambia de patron dos veces por el camino
	cp 060h		;42f1
	ld c,094h		;42f3   ; 0x94 al principio...
	jr nc,MUERTE_COLOR		;42f5
	ld c,09ch		;42f7   ; ...0x9C por debajo de 0x60...
MUERTE_COLOR:		; Elige el patron de la explosion segun la cuenta atras
	cp 040h		;42f9
	jr nc,MUERTE_FICHA		;42fb
	ld c,0f8h		;42fd   ; ...y 0xF8 por debajo de 0x40, que es el avion cayendo
MUERTE_FICHA:		; Deja las dos fichas de sprite de la explosion
	ld hl,0e0b2h		;42ff   ; la ficha 0 del avion lleva el patron y el color 6
	ld (hl),c			;4302
	inc hl			;4303
	ld (hl),006h		;4304   ; color 6, rojo oscuro
	inc hl			;4306
	inc hl			;4307   ; y la ficha 1 va cuatro patrones mas alla
	inc hl			;4308
	ld a,c			;4309
	add a,004h		;430a
	ld (hl),a			;430c
	inc hl			;430d
	ld (hl),00fh		;430e   ; color 15, blanco, encima del rojo
	ret			;4310
MUERTE_FIN:		; Cuando no queda ninguna explosion, la fase para
	inc (hl)			;4311   ; se queda en 1: la cuenta no baja de ahi
	ex de,hl			;4312
	ld hl,0e145h		;4313   ; 0xE145-0xE14A son las seis explosiones
	xor a			;4316
	ld b,006h		;4317
SUMA_EXPLOSIONES:		; Junta los seis contadores para ver si queda alguna
	or (hl)			;4319   ; con que quede una sola, la fase sigue
	inc hl			;431a
	djnz SUMA_EXPLOSIONES		;431b
	ret nz			;431d
	ex de,hl			;431e
	ld (0e053h),a		;431f   ; agotadas todas, 0xE053 a cero acaba la fase
	ret			;4322
MUEVE_AVION:		; Lee los mandos y mueve el avion dentro de los topes
	ld hl,0e1cfh		;4323   ; 0xE1CF distinto de cero: el avion esta muerto
	ld a,(hl)			;4326
	and a			;4327
	jr nz,PASO_DE_MUERTE		;4328
	ld a,(0e00ah)		;432a   ; los mandos que usa el avion
	ld hl,(0e181h)		;432d   ; L es la fila y H la columna
	ld e,l			;4330   ; se guarda la posicion de antes por si el tope la rechaza
	ld d,h			;4331
	ld bc,00000h		;4332   ; B es lo que cambia la columna y C la fila
	rra			;4335   ; bit 0: sube una fila
	jr nc,MANDO_ABAJO		;4336
	dec c			;4338
MANDO_ABAJO:		; Bit 1 del mando: baja una fila
	rra			;4339   ; bit 1: baja una fila
	jr nc,MANDO_IZQUIERDA		;433a
	inc c			;433c
MANDO_IZQUIERDA:		; Bit 2 del mando: una columna a la izquierda
	rra			;433d   ; bit 2: una columna a la izquierda
	jr nc,MANDO_DERECHA		;433e
	dec b			;4340
MANDO_DERECHA:		; Bit 3 del mando: una columna a la derecha
	rra			;4341   ; bit 3: una a la derecha
	jr nc,TOPE_COLUMNA		;4342
	inc b			;4344
TOPE_COLUMNA:		; H es la columna; fuera de 0x0A-0xAD se queda como estaba
	ld a,h			;4345   ; la columna se mueve entre 0x0A y 0xAD
	add a,b			;4346
	ld h,a			;4347
	sub 00ah		;4348
	cp 0a4h		;434a
	jr c,TOPE_FILA		;434c
	ld h,d			;434e   ; fuera de ahi se queda como estaba
TOPE_FILA:		; L es la fila; fuera de 0x40-0xAF se queda como estaba
	ld a,l			;434f   ; y la fila entre 0x40 y 0xAF: el avion no puede subir mas alla de un tercio
	add a,c			;4350
	ld l,a			;4351
	sub 040h		;4352
	cp 070h		;4354
	jr c,GUARDA_AVION		;4356
	ld l,e			;4358   ; igual, se queda como estaba
GUARDA_AVION:		; Deja la posicion nueva en 0xE181/82
	ld (0e181h),hl		;4359   ; posicion nueva
AVION_A_SPRITES:		; Copia el avion a sus DOS fichas de sprite, 0xE0B0 a 0xE0B7
	ld de,0e0b0h		;435c   ; las dos fichas del avion son 0xE0B0 a 0xE0B7
	ld hl,0e181h		;435f
	push hl			;4362
	ld bc,00004h		;4363   ; fila, columna, patron 0 y color 4 de la primera
	ldir		;4366
	pop hl			;4368
	ld c,002h		;4369   ; la segunda repite fila y columna...
	ldir		;436b
	inc hl			;436d
	inc hl			;436e
	ld c,002h		;436f   ; ...y se queda el patron 4 y el color 15, encima de la otra
	ldir		;4371
	ret			;4373
DISPARA:		; Con el disparo, busca hueco libre y lanza una bala
	ld a,(0e1cfh)		;4374   ; muerto no se dispara
	and a			;4377
	ret nz			;4378
	ld a,(0e009h)		;4379   ; el disparo tiene que ser NUEVO: no vale dejarlo apretado
	and 010h		;437c
	ret z			;437e
	ld b,002h		;437f   ; dos balas a la vez de normal...
	ld a,(0e1d5h)		;4381   ; ...y tres cuando 0xE1D5 llega a 2
	cp 002h		;4384
	jr c,BUSCA_BALA		;4386
	inc b			;4388
BUSCA_BALA:		; Busca hueco entre las tres balas
	ld hl,0e0b8h		;4389   ; las balas son las fichas de sprite 2, 3 y 4 (0xE0B8 en adelante)
BUSCA_BALA_PASO:		; Una bala esta libre cuando su fila vale 0xE0
	ld a,(hl)			;438c   ; la fila 0xE0 es la marca de bala apagada
	cp 0e0h		;438d
	jr z,LANZA_BALA		;438f
	ld a,004h		;4391   ; cuatro bytes por ficha
	add a,l			;4393
	ld l,a			;4394
	djnz BUSCA_BALA_PASO		;4395
	ret			;4397
LANZA_BALA:		; Copia la posicion del avion a la bala y hace sonar el disparo
	ld de,(0e181h)		;4398   ; la bala nace donde esta el avion
	ld (hl),e			;439c
	inc hl			;439d
	ld (hl),d			;439e
	inc hl			;439f
	ld a,(0e1d5h)		;43a0   ; el patron de la bala cambia con 0xE1D5: 8 de normal...
	and a			;43a3
	ld a,008h		;43a4
	jr z,BALA_COLOR		;43a6
	ld a,00ch		;43a8   ; ...y 0x0C con el disparo mejorado
BALA_COLOR:		; Patron y color de la bala
	ld (hl),a			;43aa
	inc hl			;43ab
	ld (hl),00fh		;43ac   ; color 15, blanco
	ld a,00ch		;43ae   ; 0x0C es el ruido del disparo
	jp 0c82bh		;43b0   ; DISCO: al gancho (pide_1) en vez de `jp PIDE_SONIDO`
MUEVE_BALAS:		; Sube las balas seis pixeles y las apaga al salir de la pantalla
	ld b,003h		;43b3   ; las tres balas
	ld hl,0e0b8h		;43b5
MUEVE_UNA_BALA:		; Sube seis pixeles; al pasarse, la apaga
	ld a,(hl)			;43b8   ; la bala apagada no se mueve
	cp 0e0h		;43b9
	jr z,SIGUIENTE_BALA		;43bb
	sub 006h		;43bd   ; seis pixeles por fotograma hacia arriba
	jr nc,GUARDA_BALA		;43bf   ; al pasarse por arriba se apaga
	ld a,0e0h		;43c1
GUARDA_BALA:		; Deja la fila nueva de la bala
	ld (hl),a			;43c3
SIGUIENTE_BALA:		; Salta a la ficha de la bala siguiente
	inc hl			;43c4   ; cuatro bytes hasta la ficha siguiente
	inc hl			;43c5
	inc hl			;43c6
	inc hl			;43c7
	djnz MUEVE_UNA_BALA		;43c8
	ret			;43ca
PASO_APARICION:		; Cuenta atras entre enemigos
	dec hl			;43cb   ; HL entra en 0xE196: retrocede a 0xE193, la cuenta entre enemigo y enemigo
	dec hl			;43cc
	dec hl			;43cd
	dec (hl)			;43ce
	ret nz			;43cf
	ld a,(0e1dbh)		;43d0   ; el tipo de la tanda estaba guardado en 0xE1DB
	ld (0e1b0h),a		;43d3
	ld a,008h		;43d6   ; ocho fotogramas hasta el siguiente
	ld (hl),a			;43d8
	dec hl			;43d9
	ld a,(hl)			;43da   ; 0xE192 lleva el orden dentro de la tanda y pasa a 0xE198
	ld (0e198h),a		;43db
	dec hl			;43de
	dec (hl)			;43df   ; un enemigo menos de la tanda
	jr nz,CREA_ENEMIGO		;43e0
	ld l,095h		;43e2   ; agotada la tanda, 0xE195 y 0xE196 a cero
	xor a			;43e4
	ld (hl),a			;43e5
	inc hl			;43e6
	ld (hl),a			;43e7
	ld a,(0e1b1h)		;43e8   ; 0xE1B1 recarga la cuenta de 0xE197
	ld (0e197h),a		;43eb
	jr CREA_ENEMIGO		;43ee
PIDE_ENEMIGO:		; Encarga el enemigo cuyo tipo llega en A
	ld (0e1dbh),a		;43f0   ; se guarda el tipo para los enemigos que quedan de la tanda
	ld hl,0e194h		;43f3   ; 0xE194 son los objetos vivos: con alguno en pantalla no se encarga la tanda
	ld c,005h		;43f6
	ld a,(hl)			;43f8
	and a			;43f9
	ret nz			;43fa
	ld (0e1dah),a		;43fb   ; 0xE1DA a cero
	dec hl			;43fe
	ld (hl),008h		;43ff   ; ocho fotogramas hasta el primero
	dec hl			;4401
	inc (hl)			;4402   ; 0xE192 arranca la cuenta dentro de la tanda
	dec hl			;4403
	ld (hl),c			;4404   ; cinco enemigos por tanda
	ld l,095h		;4405   ; 0xE195 y 0xE196 marcan la tanda en marcha
	inc (hl)			;4407
	ld a,001h		;4408
	ld (0e196h),a		;440a
	ret			;440d
ENEMIGO_PERIODICO:		; Suelta enemigos cada cierto numero de fotogramas
	ld a,(0e003h)		;440e   ; cada 0x80 fotogramas cae un enemigo de tipo 5 pase lo que pase
	and 07fh		;4411
	jr nz,CUENTA_ATRAS_ENEMIGO		;4413
	ld a,005h		;4415
	jr PONE_TIPO		;4417
CUENTA_ATRAS_ENEMIGO:		; Cada 0x80 fotogramas cambia el tipo que sale
	ld a,(0e1d7h)		;4419   ; el resto del tiempo solo con el gigante en su fase 2
	cp 002h		;441c
	ret nz			;441e
	ld hl,0e144h		;441f   ; 0xE144 es la cuenta atras de los enemigos del gigante
	dec (hl)			;4422
	ret nz			;4423
	ld a,(0e1b1h)		;4424   ; y se recarga con 0xE1B1
	ld (hl),a			;4427
	ld hl,0e198h		;4428
	inc (hl)			;442b
	ld a,004h		;442c   ; tipo 4 mientras el gigante esta delante
PONE_TIPO:		; Deja A como tipo de enemigo y salta a montarlo
	ld (0e1b0h),a		;442e
	jr CREA_ENEMIGO		;4431
TOCA_ENEMIGO:		; Decide si toca soltar un enemigo, y cual
	ld a,(0e140h)		;4433   ; con el gigante en marcha no salen enemigos por la via normal
	and a			;4436
	ret nz			;4437
	ld hl,0e196h		;4438   ; 0xE196 distinto de cero: hay una tanda a medias
	ld a,(hl)			;443b
	and a			;443c
	jr nz,PASO_APARICION		;443d
	call TOCA_OLEADA		;443f   ; la oleada decide si toca soltar algo
	ret c			;4442
	ld a,(0e1b0h)		;4443   ; los tipos 16 y mas alla no existen
	cp 010h		;4446
	ret nc			;4448
	cp 00dh		;4449   ; del 13 al 15 salen en tanda de cinco
	jp nc,PIDE_ENEMIGO		;444b
	ld hl,0e198h		;444e   ; y los demas de uno en uno
	inc (hl)			;4451
CREA_ENEMIGO:		; Monta el hueco de objeto del enemigo 0xE1B0
	ld hl,0e198h		;4452   ; 0xE198 es el contador de aparicion
	ld a,(0e1b0h)		;4455   ; dos rutinas por tipo, asi que el indice va doblado
	add a,a			;4458
	ret z			;4459   ; el tipo 0 no existe
	bit 0,(hl)		;445a   ; el bit 0 del contador elige una de las dos: el mismo tipo alterna
	jr z,LEE_SUBTIPO		;445c
	inc a			;445e
LEE_SUBTIPO:		; Del tipo de enemigo saca su rutina de objeto y su fotograma de partida
	ld de,l4588h		;445f   ; la base es 0x4000, o sea los dos bytes del jr de aqui arriba
	call SUMA_A_DE		;4462   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;4465
	ld (0e199h),a		;4466   ; 0xE199 se queda la rutina de objeto
	ld c,a			;4469
	inc hl			;446a
	ld (hl),c			;446b   ; byte +1 del hueco: la rutina que lo maneja
	inc hl			;446c
	ld de,045a8h		;446d   ; 0x45A8 da el fotograma de partida de esa rutina
	call SUMA_A_DE		;4470   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;4473
	ld (hl),a			;4474
	ld de,0fff0h		;4475   ; los huecos se recorren hacia atras, de 16 en 16
	ld hl,0e260h		;4478
	ld a,(0e321h)		;447b   ; en la oleada 0x0A solo se pueden usar cuatro de los siete huecos
	ld b,007h		;447e
	cp 00ah		;4480
	jr nz,BUSCA_HUECO		;4482
	ld b,004h		;4484
BUSCA_HUECO:		; Busca hueco libre entre los siete, de 0xE260 hacia abajo
	ld a,(hl)			;4486   ; hueco libre es el que tiene el tipo a cero
	and a			;4487
	jr z,OCUPA_HUECO		;4488
	add hl,de			;448a
	djnz BUSCA_HUECO		;448b
	ret			;448d
OCUPA_HUECO:		; Escribe el tipo, la rutina de objeto y el estado en el hueco
	ld (0e310h),hl		;448e   ; 0xE310 se queda el hueco elegido
	ld a,(0e1b0h)		;4491
	ld (hl),a			;4494   ; byte +0: el tipo
	inc hl			;4495
	ld (hl),c			;4496   ; byte +1: la rutina
	inc hl			;4497
	ld a,003h		;4498   ; byte +2: el estado, que arranca en 3
	ld (hl),a			;449a
	ld a,(0e1b0h)		;449b
	cp 009h		;449e   ; el tipo 9 usa el byte +2 para otra cosa
	jr nz,ENEMIGO_TIPO_5		;44a0
	ex af,af'			;44a2
	ld a,(0e198h)		;44a3   ; cuatro variantes que rotan con el contador de aparicion
	and 003h		;44a6
	ld de,04635h		;44a8
	call SUMA_A_DE		;44ab   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;44ae
	ld (hl),a			;44af
	ex af,af'			;44b0
ENEMIGO_TIPO_5:		; El tipo 5 lleva en el byte +2 el premio que soltara al morir
	cp 005h		;44b1   ; el tipo 5 es el unico que deja premio al morir
	jr nz,SIGUE_MONTANDO		;44b3
	ex de,hl			;44b5
	ld hl,0e1d4h		;44b6   ; 0xE1D4 cuenta los enemigos de tipo 5 que han salido
	inc (hl)			;44b9
	ld a,(hl)			;44ba
	and 01fh		;44bb
	ld b,000h		;44bd
	cp 018h		;44bf   ; el numero 24 de cada 32 sueltara el premio de 1000 puntos
	jr nz,ENEMIGO_PREMIO		;44c1
	inc b			;44c3
ENEMIGO_PREMIO:		; Con la cuenta en 6 el premio es la mejora del disparo
	and 00fh		;44c4   ; los numeros 6 y 22 de cada 32 sueltan la mejora del disparo...
	cp 006h		;44c6
	jr nz,GUARDA_PREMIO		;44c8
	ld b,002h		;44ca
	ld a,(0e1d5h)		;44cc   ; ...salvo que la mejora ya este al tope (0xE1D5 en 2), y entonces no sueltan nada
	cp 002h		;44cf
	jr c,GUARDA_PREMIO		;44d1
	ld b,000h		;44d3
GUARDA_PREMIO:		; Deja el premio elegido en el hueco
	ex de,hl			;44d5
	ld (hl),b			;44d6   ; byte +2: el premio
SIGUE_MONTANDO:		; Columna de salida, velocidad y patron
	inc hl			;44d7
	ld a,(0e1b7h)		;44d8   ; byte +3: la cuenta atras hasta su primer disparo
	ld (hl),a			;44db
	inc hl			;44dc
	ld a,(0e199h)		;44dd   ; la velocidad de caida sale de 0x45BB, indexada por la rutina
	ld c,a			;44e0
	ex de,hl			;44e1
	ld hl,045bbh		;44e2
	call SUMA_A_HL		;44e5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld l,(hl)			;44e8
	ld h,000h		;44e9
	add hl,hl			;44eb   ; por cuatro: el byte de la tabla es la parte alta de un valor de 16 bits
	add hl,hl			;44ec
	ex de,hl			;44ed
	ld (hl),e			;44ee   ; bytes +4 y +5: la velocidad de fila
	inc hl			;44ef
	ld (hl),d			;44f0
	inc hl			;44f1
	ld a,c			;44f2
	add a,a			;44f3
	ld de,045cdh		;44f4   ; y la lateral sale de 0x45CD, dos bytes por rutina
	push hl			;44f7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;44f8
	call LEE_PUNTERO		;44f9
	ld a,(0e1b0h)		;44fc
	cp 008h		;44ff   ; el tipo 8 desvia su velocidad lateral...
	jr nz,GUARDA_VELOCIDAD		;4501
	ld a,(0e198h)		;4503   ; ...con uno de los ocho valores de 0x4639
	and 007h		;4506
	add a,a			;4508
	ld hl,04639h		;4509
	call SUMA_A_HL		;450c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,(hl)			;450f
	inc hl			;4510
	ld h,(hl)			;4511
	ld l,c			;4512
	add hl,de			;4513   ; el desvio se suma a la velocidad de la tabla
	ex de,hl			;4514
GUARDA_VELOCIDAD:		; Deja la velocidad de 16 bits en el hueco
	pop hl			;4515
	ld (hl),e			;4516   ; bytes +6 y +7: la velocidad de columna
	inc hl			;4517
	ld (hl),d			;4518
	inc hl			;4519
	inc hl			;451a
	ld a,(0e1b0h)		;451b   ; el tipo 5 entra siempre por arriba
	cp 005h		;451e
	jr z,ENEMIGO_FILA		;4520
	ld a,(0e140h)		;4522   ; con el gigante delante, los demas entran por donde el diga
	cp 002h		;4525
	jr z,ENEMIGO_EN_GIGANTE		;4527
ENEMIGO_FILA:		; El tipo 12 entra por 0xE0 y los demas por 0xF0
	ld a,(0e1b0h)		;4529   ; el tipo 12 entra por la fila 0xE0...
	cp 00ch		;452c
	ld a,0e0h		;452e
	jr z,GUARDA_FILA		;4530
	ld a,0f0h		;4532   ; ...y los demas por la 0xF0, o sea por debajo del borde
GUARDA_FILA:		; Deja la fila de entrada
	ld (hl),a			;4534   ; byte +9: la parte entera de la fila
	inc hl			;4535
	inc hl			;4536
	ld a,(0e19ah)		;4537   ; la columna de entrada sale de 0x45F1
	ld c,a			;453a
	ld a,(0e198h)		;453b   ; los tres bits bajos del contador reparten a los cinco de la tanda
	and 007h		;453e
	add a,c			;4540
	ld de,045f1h		;4541
	call SUMA_A_DE		;4544   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;4547
	ld (hl),a			;4548   ; byte +11: la parte entera de la columna
COLA_DEL_HUECO:		; Copia los cuatro bytes de cola de la plantilla
	inc hl			;4549
	ld a,(0e1b0h)		;454a   ; los tipos 13 en adelante comparten plantilla con los del 1 al 3
	ld de,04605h		;454d
	cp 00dh		;4550
	jr c,COPIA_PLANTILLA		;4552
	sub 00ch		;4554
COPIA_PLANTILLA:		; Los cuatro bytes de 0x4605, indexados por el tipo
	add a,a			;4556   ; cuatro bytes por tipo
	add a,a			;4557
	call SUMA_A_DE		;4558
	ex de,hl			;455b
	ld bc,00004h		;455c   ; bytes +12 a +15: dos parejas de patron y color
	ldir		;455f
	ld hl,0e194h		;4561   ; un objeto vivo mas
	inc (hl)			;4564
	ld a,(0e199h)		;4565   ; las rutinas 0 a 4 hacen ruido al aparecer, menos la 2
	cp 005h		;4568
	ret nc			;456a
	cp 002h		;456b
	ret z			;456d
	ld a,002h		;456e   ; 0x02 es el zumbido del enemigo que entra
	call 0c82bh		;4570   ; DISCO: al gancho (pide_1) en vez de `call PIDE_SONIDO`
	ld a,(0e140h)		;4573   ; con el gigante delante...
	cp 002h		;4576
	ret nz			;4578
	ld hl,(0e310h)		;4579   ; ...la rutina se cambia por su pareja: 0 por 3 y 1 por 2
	inc l			;457c
	ld a,(hl)			;457d
	xor 003h		;457e
	ld (hl),a			;4580
	ret			;4581
ENEMIGO_EN_GIGANTE:		; Con el gigante en pantalla, patrones fijos 0x1C y 0x5C
	ld (hl),01ch		;4582   ; con el gigante en pantalla los enemigos entran por la fila 0x1C...
	inc l			;4584
	inc l			;4585
	ld (hl),05ch		;4586   ; ...y por la columna 0x5C, o sea desde el propio bicho
L_4588:
	jr COLA_DEL_HUECO		;4588   ; estos dos bytes son a la vez el jr y la base de la tabla de 0x458A

; ----------------------------------------------------------------------
; DATOS tabla_rutina_por_tipo: De que rutina de objeto (0 a 0x12, la de la
;   tabla 0x535F del cartucho) es cada tipo de enemigo. Base 0x4588, dos bytes
;   antes de los datos; el indice es 2*tipo mas el bit 0 del contador de
;   aparicion, o sea que un mismo tipo alterna entre dos rutinas
;   0x458a..0x45a8  (30 bytes)
DATA_tabla_rutina_por_tipo:
	defb 000h,001h,002h,002h,003h,004h,005h,006h,007h,007h,008h,009h,00ah,00bh,00ch	; 458a  ...............
	defb 00dh,00eh,00fh,010h,010h,011h,011h,012h,012h,000h,001h,002h,002h,003h,004h	; 4599  ...............

; ----------------------------------------------------------------------
; DATOS tabla_base_columna: Base del indice de columna de entrada (va a
;   0xE19A) de cada rutina de objeto; 0x4537 le suma los tres bits bajos del
;   contador de aparicion para indexar 0x45F1
;   0x45a8..0x45bb  (19 bytes)
DATA_tabla_base_columna:
	defb 000h,000h,000h,000h,000h,008h,008h,000h,008h,008h,008h,008h,000h,000h,000h,000h,010h,000h,010h	; 45a8  ...................

; ----------------------------------------------------------------------
; DATOS tabla_velocidad_fila: Velocidad con la que baja cada rutina de objeto;
;   el byte se multiplica por CUATRO y va a los bytes 4 y 5 del hueco
;   0x45bb..0x45cd  (18 bytes)
DATA_tabla_velocidad_fila:
	defb 060h,060h,040h,060h,060h,03bh,03bh,01ch,028h,028h,028h,028h,038h,038h,01ch,01ch,040h,040h	; 45bb  ``@``...((((88..@@

; ----------------------------------------------------------------------
; DATOS tabla_velocidad_columna: Velocidad lateral de 16 bits de cada rutina
;   de objeto; va a los bytes 6 y 7 del hueco
;   0x45cd..0x45f1  (36 bytes)
DATA_tabla_velocidad_columna:
	defw 00000h,00000h	; 45cd
	defw 00000h,00060h	; 45d1
	defw 0ffa0h,00061h	; 45d5
	defw 0ffa0h,00000h	; 45d9
	defw 00090h,0ff70h	; 45dd
	defw 00000h,00000h	; 45e1
	defw 00000h,00000h	; 45e5
	defw 00000h,00000h	; 45e9
	defw 00000h,00000h	; 45ed

; ----------------------------------------------------------------------
; DATOS tabla_columna_de_entrada: Columna por la que entra el enemigo (va al
;   byte +11 del hueco), indexada por 0xE19A mas los tres bits bajos del
;   contador de aparicion
;   0x45f1..0x4605  (20 bytes)
DATA_tabla_columna_de_entrada:
	defb 010h,0aah,03ch,068h,026h,07eh,052h,094h,010h,0aah,010h,0aah,010h,0aah,010h,0aah,010h,052h,03ch,068h	; 45f1  ..<h&~R..........R<h

; ----------------------------------------------------------------------
; DATOS plantillas_enemigo: Los cuatro bytes de cola del hueco, por tipo
;   (indice 4*tipo)
;   0x4605..0x4635  (48 bytes)
DATA_plantillas_enemigo:
	defb 010h,026h,058h,068h	; 4605
	defb 010h,001h,014h,00fh	; 4609
	defb 010h,001h,014h,00fh	; 460d
	defb 010h,001h,014h,00fh	; 4611
	defb 030h,00fh,034h,001h	; 4615
	defb 050h,00fh,054h,001h	; 4619
	defb 058h,00fh,05ch,00fh	; 461d
	defb 068h,001h,000h,000h	; 4621
	defb 06ch,003h,070h,00fh	; 4625
	defb 07ch,001h,080h,00fh	; 4629
	defb 084h,00fh,0b8h,00fh	; 462d
	defb 08ch,00bh,090h,00bh	; 4631

; ----------------------------------------------------------------------
; DATOS tabla_variante_tipo9: Los cuatro patrones que alterna el enemigo de
;   tipo 9
;   0x4635..0x4639  (4 bytes)
DATA_tabla_variante_tipo9:
	defb 020h,018h,028h,010h	; 4635

; ----------------------------------------------------------------------
; DATOS tabla_desvio_tipo8: Ocho desvios de 16 bits que el enemigo de tipo 8
;   suma a su velocidad lateral, segun los tres bits bajos del contador de
;   aparicion
;   0x4639..0x4649  (16 bytes)
DATA_tabla_desvio_tipo8:
	defw 000c0h,0ff40h	; 4639
	defw 00060h,00000h	; 463d
	defw 00090h,0ffa0h	; 4641
	defw 00000h,0ff70h	; 4645

; ======================================================================
; CODIGO 0x4649..0x4819  (464 bytes)
; ======================================================================


MARCA_MUERTO:		; Libera el disparo fijo que este hueco tenia colgado en 0xE290
	push hl			;4649   ; del hueco saca SU hueco de disparo: 0xE290 mas 16 por hueco, o sea el disparo n+2
	ld a,l			;464a
	and 0f0h		;464b
	add a,090h		;464d
	ld l,a			;464f
	ld a,(hl)			;4650   ; solo lo libera si era uno de los fijos (0xFF)
	inc a			;4651
	jr nz,FIN_MARCA_MUERTO		;4652
	ld (hl),a			;4654
FIN_MARCA_MUERTO:		; Devuelve HL y sale
	pop hl			;4655
	ret			;4656
QUITA_OBJETO:		; Apaga el hueco y pasa al siguiente
	call APAGA_HUECO		;4657   ; apaga el hueco y a por el siguiente
	jr OBJETO_SIGUIENTE		;465a
PASO_OBJETOS:		; Recorre los siete huecos y mueve cada objeto
	ld hl,0e200h		;465c   ; los siete huecos, de 0xE200 en adelante
	ld b,007h		;465f
OBJETO_PASO:		; Suma la velocidad de 16 bits a la posicion del objeto
	push bc			;4661
	ld a,(hl)			;4662   ; hueco vacio, nada que mover
	and a			;4663
	ld (0e310h),hl		;4664   ; 0xE310 apunta al hueco para las rutinas que vienen detras
	jr z,OBJETO_SIGUIENTE		;4667
	inc hl			;4669
	ld a,(hl)			;466a
	cp 013h		;466b   ; la rutina 0x13 se mueve sola: aqui no se le toca
	jr z,OBJETO_SIGUIENTE		;466d
	inc hl			;466f   ; HL a los bytes +4/+5 (velocidad) y DE a los +8/+9 (fila)
	inc hl			;4670
	inc hl			;4671
	ld e,l			;4672
	ld d,h			;4673
	inc de			;4674
	inc de			;4675
	inc de			;4676
	inc de			;4677
	ld a,(de)			;4678
	add a,(hl)			;4679   ; la fila es de 16 bits: primero la parte de abajo...
	ld (de),a			;467a
	inc hl			;467b
	inc de			;467c
	ld a,(de)			;467d
	adc a,(hl)			;467e   ; ...y luego la de arriba, con el acarreo
	cp 0c0h		;467f   ; de 0xC0 a 0xCF el objeto se ha ido por debajo: fuera
	jr c,OBJETO_GUARDA_FILA		;4681
	cp 0d0h		;4683   ; de 0xD0 en adelante es que aun esta entrando por abajo
	jr c,QUITA_OBJETO		;4685
OBJETO_GUARDA_FILA:		; La fila cabe: guarda y sigue con la columna
	ld (de),a			;4687   ; byte +9 nuevo
	inc hl			;4688
	inc de			;4689
	ld a,(de)			;468a
	add a,(hl)			;468b   ; y lo mismo con la columna, bytes +10 y +11
	ld (de),a			;468c
	inc hl			;468d
	inc de			;468e
	ld a,(de)			;468f
	adc a,(hl)			;4690
	cp 0b0h		;4691   ; pasada la columna 0xB0 se ha salido por un lado
	jr nc,QUITA_OBJETO		;4693
	ld (de),a			;4695
OBJETO_SIGUIENTE:		; Salta al hueco siguiente, 16 bytes mas alla
	ld hl,(0e310h)		;4696
	ld de,00010h		;4699   ; 16 bytes por hueco
	add hl,de			;469c
	pop bc			;469d
	djnz OBJETO_PASO		;469e
	ld b,007h		;46a0
	exx			;46a2
	ld de,0e0d4h		;46a3   ; los objetos usan las fichas de sprite de la 9 en adelante (0xE0D4)
	ld hl,0e200h		;46a6
	exx			;46a9
OBJETO_A_SPRITES:		; Vuelca cada hueco a sus dos fichas de sprite
	exx			;46aa
	ld (0e310h),hl		;46ab
	ld (0e312h),de		;46ae
	ld a,(hl)			;46b2   ; hueco vacio, ficha sin tocar
	and a			;46b3
	jp z,OBJETO_A_SPRITES_FIN		;46b4
	cp 006h		;46b7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el tipo 6 mide el doble de ancho
	jp z,TIPO_6_A_SPRITES		;46b9
	inc hl			;46bc
	ld a,(hl)			;46bd
	cp 013h		;46be   ; la rutina 0x13 lleva dos piezas sueltas
	jp z,TIPO_13_A_SPRITES		;46c0
	cp 010h		;46c3   ; y la 0x10 arrastra un rastro
	jp z,TIPO_10_A_SPRITES		;46c5
	ld a,008h		;46c8   ; de +1 a +9: la fila
	add a,l			;46ca
	ld l,a			;46cb
	ld a,(hl)			;46cc
	ld (de),a			;46cd
	ex af,af'			;46ce   ; la fila hace falta otra vez para la segunda ficha
	inc hl			;46cf
	inc hl			;46d0
	inc de			;46d1
	ld c,(hl)			;46d2   ; +11 es la columna
	ex de,hl			;46d3
	ld (hl),c			;46d4
	ex de,hl			;46d5
	inc de			;46d6
	inc hl			;46d7
	ld a,(hl)			;46d8   ; +12 y +13: patron y color de la primera ficha
	ld (de),a			;46d9
	inc hl			;46da
	inc de			;46db
	ld a,(hl)			;46dc
	ld (de),a			;46dd
	inc de			;46de
	ex af,af'			;46df   ; la segunda ficha va en la misma fila...
	ld (de),a			;46e0
	inc de			;46e1
	ex de,hl			;46e2
	ld (hl),c			;46e3   ; ...y en la misma columna: dos sprites superpuestos para tener dos colores
	ex de,hl			;46e4
	inc de			;46e5
	inc hl			;46e6
	ld a,(hl)			;46e7   ; +14 y +15: patron y color de la segunda
	ld (de),a			;46e8
	inc hl			;46e9
	inc de			;46ea
	ld a,(hl)			;46eb
	ld (de),a			;46ec
OBJETO_A_SPRITES_FIN:		; Avanza al hueco y a la ficha siguientes
	ld hl,(0e310h)		;46ed
	ld de,(0e312h)		;46f0
	ld a,010h		;46f4   ; 16 bytes al hueco siguiente...
	add a,l			;46f6
	ld l,a			;46f7
	ld a,008h		;46f8   ; ...y ocho bytes (dos fichas) a la ficha siguiente
	call SUMA_A_DE		;46fa
	exx			;46fd
	djnz OBJETO_A_SPRITES		;46fe
	ret			;4700
TIPO_13_SIN_PARTE:		; La primera pieza no esta: salta a la segunda
	inc de			;4701   ; sin primera pieza, deja sus dos fichas a cero y salta
	inc de			;4702
	inc de			;4703
	inc de			;4704
	ld a,009h		;4705
	add a,l			;4707
	ld l,a			;4708
	jr TIPO_13_SEGUNDA		;4709
TIPO_13_A_SPRITES:		; Volcado del tipo 0x13, que lleva dos piezas sueltas
	inc l			;470b   ; +2 a cero: la primera pieza ya no esta
	ld a,(hl)			;470c
	and a			;470d
	jr z,TIPO_13_SIN_PARTE		;470e
	inc l			;4710
	ld a,(hl)			;4711
	ld (de),a			;4712   ; fila de la primera pieza
	inc l			;4713   ; de +3 a +7: la columna de la primera pieza
	inc l			;4714
	inc l			;4715
	inc l			;4716
	inc de			;4717
	ld a,(hl)			;4718   ; columna a la ficha
	ld (de),a			;4719
	inc l			;471a
	inc de			;471b
	ld a,(hl)			;471c   ; +8: el patron
	ld (de),a			;471d
	inc l			;471e
	inc de			;471f
	ld a,(hl)			;4720   ; +9: el color
	ld (de),a			;4721
	inc l			;4722   ; y de +9 a +11, donde empieza la segunda pieza
	inc l			;4723
	inc de			;4724
TIPO_13_SEGUNDA:		; La segunda pieza del tipo 0x13
	ld a,(hl)			;4725   ; +12 a cero: la segunda pieza tampoco esta
	and a			;4726
	jp z,OBJETO_A_SPRITES_FIN		;4727
	inc l			;472a
	ld a,(hl)			;472b   ; +12: la fila de la segunda pieza
	ld (de),a			;472c
	inc l			;472d
	inc de			;472e
	ld a,(hl)			;472f   ; +13: su columna
	ld (de),a			;4730
	inc l			;4731
	inc de			;4732
	ld a,(hl)			;4733   ; +14: su patron
	ld (de),a			;4734
	inc l			;4735
	inc de			;4736
	ld a,(hl)			;4737   ; +15: su color
	ld (de),a			;4738
	jp OBJETO_A_SPRITES_FIN		;4739
TIPO_10_A_SPRITES:		; Volcado de la rutina 0x10, que ademas cuelga un disparo fijo
	inc l			;473c   ; +2 es el estado, y decide si ademas deja rastro
	ld a,(hl)			;473d
	push af			;473e
	ld a,007h		;473f   ; de +2 a +9: la fila
	add a,l			;4741
	ld l,a			;4742
	ld c,(hl)			;4743   ; C se queda la fila y B la columna
	inc hl			;4744
	inc hl			;4745
	ld b,(hl)			;4746
	inc hl			;4747
	ex de,hl			;4748
	ld (hl),c			;4749
	inc hl			;474a
	ld (hl),b			;474b
	inc hl			;474c
	ld a,(de)			;474d
	ld (hl),a			;474e
	inc de			;474f
	inc hl			;4750
	ld a,(de)			;4751
	ld (hl),a			;4752
	inc de			;4753
	inc hl			;4754
	ld (hl),c			;4755   ; la segunda ficha va en la misma fila...
	inc hl			;4756
	ld a,b			;4757
	add a,040h		;4758   ; ...y 0x40 pixeles a la derecha: el objeto mide cuatro sprites de ancho
	ld (hl),a			;475a
	inc hl			;475b
	ld a,(de)			;475c
	ld (hl),a			;475d
	inc de			;475e
	inc hl			;475f
	ld a,(de)			;4760
	ld (hl),a			;4761
	pop af			;4762
	and 003h		;4763   ; solo con el estado en 3 cuelga el disparo fijo
	cp 003h		;4765
	jp nz,OBJETO_A_SPRITES_FIN		;4767
	ld a,(0e310h)		;476a   ; el rastro no es un adorno: es un DISPARO ENEMIGO mas, montado a mano
	and 0f0h		;476d
	ld hl,0e290h		;476f
	add a,l			;4772
	ld l,a			;4773
	ld (hl),0ffh		;4774   ; tipo 0xFF: un disparo que no se mueve solo, esta rutina lo recoloca cada fotograma
	ld de,00006h		;4776   ; byte +6 del disparo: la fila
	add hl,de			;4779
	ld (hl),c			;477a
	inc hl			;477b
	inc hl			;477c
	ld a,(0e003h)		;477d   ; los cuatro bits bajos del contador de fotogramas, por ocho: 0 a 0x78
	and 00fh		;4780
	add a,a			;4782
	add a,a			;4783
	add a,a			;4784
	cp 040h		;4785   ; pasado 0x40 la cuenta vuelve hacia atras
	jr c,RASTRO_COLUMNA		;4787
	sub 080h		;4789
	neg		;478b
RASTRO_COLUMNA:		; Un vaiven de 0x40 pixeles para la columna del rastro
	add a,b			;478d   ; asi la columna del disparo va y viene 0x40 pixeles alrededor del objeto
	ld (hl),a			;478e
	inc hl			;478f
	ld (hl),088h		;4790   ; patron 0x88 y color 15, los del disparo enemigo
	inc hl			;4792
	ld (hl),00fh		;4793
	jp OBJETO_A_SPRITES_FIN		;4795
TIPO_6_A_SPRITES:		; Volcado del tipo 6, con la segunda ficha 16 pixeles a la derecha
	ld a,009h		;4798   ; de +1 a +9: la fila
	add a,l			;479a
	ld l,a			;479b
	ld a,(hl)			;479c
	ld c,a			;479d   ; C se queda la fila y B la columna
	ld (de),a			;479e
	inc hl			;479f
	inc hl			;47a0
	inc de			;47a1
	ld a,(hl)			;47a2
	ld b,a			;47a3
	ld (de),a			;47a4
	inc hl			;47a5
	inc de			;47a6
	ld a,(hl)			;47a7   ; +12 y +13: patron y color de la primera ficha
	ld (de),a			;47a8
	inc hl			;47a9
	inc de			;47aa
	ld a,(hl)			;47ab
	ld (de),a			;47ac
	inc hl			;47ad
	inc de			;47ae
	ex de,hl			;47af
	ld (hl),c			;47b0   ; la segunda ficha comparte fila...
	inc hl			;47b1
	ld a,010h		;47b2   ; ...y va 16 pixeles a la derecha: el tipo 6 mide dos sprites de ancho
	add a,b			;47b4
	ld (hl),a			;47b5
	inc hl			;47b6
	ld a,(de)			;47b7   ; +14 y +15: patron y color de la segunda
	ld (hl),a			;47b8
	inc de			;47b9
	inc hl			;47ba
	ld a,(de)			;47bb
	ld (hl),a			;47bc
	jp OBJETO_A_SPRITES_FIN		;47bd
BORRA_NOMBRES:		; Borra la tabla de nombres y apaga los sprites
	ld bc,00300h		;47c0   ; las 768 celdas de la tabla de nombres a cero
	ld hl,03800h		;47c3
	xor a			;47c6
	call rellena_vram		;47c7   ; DISCO: 94 bytes distintos del cartucho, con bytes de mas o de menos (tras BORRA_NOMBRES)
	jp APAGA_SPRITES		;47ca   ; y ninguna ficha de sprite a la vista
escribe_vdp:		; el registro C del VDP con B, por el puerto de registros (el de la BIOS, 0x0007, mas 1), y la copia en RG0SAV (0xF3DF + C): lo que hace WRTVDP de la BIOS
	push bc			;47cd   ; guarda BC
	ld a,c			;47ce   ; el numero de registro...
	ex af,af'			;47cf   ; ...a A'
	ld a,(00007h)		;47d0   ; el puerto de datos del VDP (byte 7 de la BIOS)...
	inc a			;47d3   ; ...mas 1: el de registros
	ld c,a			;47d4
	ld a,b			;47d5   ; el valor
	di			;47d6   ; sin interrupciones entre los dos bytes
	out (c),a		;47d7   ; el valor al puerto
	ex af,af'			;47d9   ; el registro...
	or 080h		;47da   ; ...con el bit 7: escribir registro
	out (c),a		;47dc   ; al puerto
	ei			;47de
	push hl			;47df
	ld hl,0f3dfh		;47e0   ; RG0SAV: la copia de los registros
	and 07fh		;47e3   ; el numero de registro
	add a,l			;47e5   ; + el registro
	ld l,a			;47e6
	ld (hl),b			;47e7   ; guardado
	pop hl			;47e8
	pop bc			;47e9
	ret			;47ea
rellena_vram:		; BC bytes de la VRAM desde HL con A (lo que hace FILVRM de la BIOS)
	push de			;47eb   ; guarda DE
	push af			;47ec   ; y el byte
	call prepara_escritura		;47ed   ; la VRAM a escribir desde HL
	ld e,c			;47f0   ; DE = cuantos
	ld d,b			;47f1
	ld a,(00007h)		;47f2   ; el puerto de datos
	ld c,a			;47f5
	pop af			;47f6   ; B = el byte
	ld b,a			;47f7
rellena_bucle:		; un byte por vuelta
	out (c),b		;47f8   ; un byte al VDP
	dec de			;47fa   ; uno menos
	ld a,d			;47fb
	or e			;47fc
	jr nz,rellena_bucle		;47fd   ; hasta DE = 0
	ld a,b			;47ff
	pop de			;4800
	ret			;4801
copia_a_vram:		; BC bytes de DE a la VRAM desde HL (lo que hace LDIRVM de la BIOS); asi suben los graficos que el disco lleva sin comprimir
	call prepara_escritura		;4802   ; la VRAM a escribir desde HL
	push hl			;4805   ; guarda HL
	ld l,c			;4806   ; HL = cuantos
	ld h,b			;4807
	ex af,af'			;4808
	ld a,(00007h)		;4809   ; el puerto de datos
	ld c,a			;480c
	ex af,af'			;480d
copia_bucle:		; un byte por vuelta
	ld a,(de)			;480e   ; el byte
	out (c),a		;480f   ; al VDP
	inc de			;4811
	dec hl			;4812   ; uno menos
	ld a,l			;4813
	or h			;4814
	jr nz,copia_bucle		;4815   ; hasta HL = 0
	pop hl			;4817
	ret			;4818

; ----------------------------------------------------------------------
; DATOS entrada_suelta: `ld c,0 / jr 0x4802`: otra entrada de la copia a la
;   VRAM de 0x4802 (la de CARGA_SPRITES) que nada llama ni apunta
;   0x4819..0x481d  (4 bytes)
DATA_entrada_suelta:
	defb 00eh,000h,018h,0e5h	; 4819

; ======================================================================
; CODIGO 0x481d..0x48d0  (179 bytes)
; ======================================================================


descomprime_dir:		; descomprime a la VRAM con la direccion delante, en el propio guion (DESC_VRAM del cartucho)
	ex de,hl			;481d   ; la direccion de VRAM, los dos primeros bytes
	ld e,(hl)			;481e
	inc hl			;481f
	ld d,(hl)			;4820
	ex de,hl			;4821
	inc de			;4822
descomprime:		; con la direccion ya en HL (DESC_VRAM_HL del cartucho)
	call prepara_escritura		;4823   ; la VRAM a escribir desde HL
	exx			;4826
	ld a,c			;4827   ; C prima trae el puerto; C lo usa el out (c),a
	exx			;4828
	ld c,a			;4829
L_482A:
	ld a,(de)			;482a   ; el byte de mando
	inc de			;482b
	ld b,a			;482c
	and a			;482d   ; 0x00 acaba el guion
	ret z			;482e
	and 07fh		;482f   ; quitado el bit 7, si no cambia era una repeticion
	cp b			;4831
	jr z,L_4840		;4832
	and a			;4834   ; 0x80 pelado empieza otro bloque, con su direccion detras
	jr z,descomprime_dir		;4835
	ld b,a			;4837
L_4838:
	ld a,(de)			;4838   ; los bytes van al puerto uno detras de otro
	inc de			;4839
	out (c),a		;483a
	djnz L_4838		;483c
	jr L_482A		;483e
L_4840:
	ld a,(de)			;4840   ; el byte que hay que repetir
	inc de			;4841
L_4842:
	out (c),a		;4842   ; el nop es el respiro que el VDP necesita entre escritura y escritura
	nop			;4844
	djnz L_4842		;4845
	jr L_482A		;4847
prepara_escritura:		; la VRAM a escribir desde HL, por el puerto de registros, y C' = el puerto de datos (lo que hace SETWRT de la BIOS, y PREPARA_ESCRITURA del cartucho, que la llamaba)
	ex af,af'			;4849   ; guarda A
	exx			;484a   ; DISCO: 48 bytes distintos del cartucho, con bytes de mas o de menos (tras PREPARA_ESCRITURA)
	ld a,(00007h)		;484b   ; el puerto de datos...
	inc a			;484e   ; ...mas 1: el de registros
	ld c,a			;484f   ; en C'
	exx			;4850
	di			;4851   ; sin interrupciones entre los dos bytes
	ld a,l			;4852   ; el byte bajo de la direccion
	exx			;4853
	out (c),a		;4854   ; al VDP
	exx			;4856
	ld a,h			;4857   ; el alto...
	and 03fh		;4858   ; ...con 14 bits...
	or 040h		;485a   ; ...y el bit 6: escribir
	exx			;485c
	out (c),a		;485d   ; al VDP
	dec c			;485f   ; C' otra vez el de datos
	exx			;4860
	ei			;4861
	ex af,af'			;4862   ; A otra vez
	ret			;4863
prepara_lectura:		; la VRAM a leer desde HL (lo que hace SETRD de la BIOS): como prepara_escritura, sin el bit 6, y con el puerto de lectura (byte 6 de la BIOS) en C'
	ld a,(00006h)		;4864   ; el puerto de lectura...
	inc a			;4867   ; ...mas 1: el de registros
	exx			;4868
	ld c,a			;4869
	exx			;486a
	di			;486b   ; sin interrupciones
	ld a,l			;486c   ; el byte bajo
	exx			;486d
	out (c),a		;486e
	exx			;4870
	ld a,h			;4871   ; el alto, 14 bits (leer)
	and 03fh		;4872
	exx			;4874
	out (c),a		;4875
	dec c			;4877   ; C' otra vez el de lectura
	exx			;4878
	ei			;4879
	ret			;487a
PINTA_GUION:		; Vuelca un guion de celdas en la tabla de nombres
	ld c,0ffh		;487b   ; C a 0xFF deja pasar los bytes tal cual
L_487D:
	ex de,hl			;487d   ; la direccion de VRAM, delante de cada bloque
	ld e,(hl)			;487e
	inc hl			;487f
	ld d,(hl)			;4880
	ex de,hl			;4881
	inc de			;4882
	push de			;4883   ; DISCO: 13 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_GUION_BLOQUE)
	call prepara_escritura		;4884
	pop de			;4887
L_4888:
	ld a,(de)			;4888
	inc de			;4889
	ld b,a			;488a
	inc b			;488b
	ret z			;488c
	inc b			;488d
	jr z,L_487D		;488e
	and c			;4890   ; aqui esta el truco: con C a cero sale un cero y la celda se borra
	exx			;4891
	out (c),a		;4892
	exx			;4894
	inc hl			;4895   ; el inc hl no hace falta, la VRAM va sola
	jr L_4888		;4896
borra_guion:		; PINTA_GUION con C = 0: borra las celdas
	ld c,000h		;4898
	jr L_487D		;489a   ; DISCO: cambia en BORRA_GUION; en el cartucho, `jr PINTA_GUION_BLOQUE / ld d,003h / push bc`
rellena_tres:		; rellena_vram en los tres tercios (HL, +0x800, +0x1000)
	ld d,003h		;489c   ; tres tercios
L_489E:
	push bc			;489e
	push de			;489f
	call rellena_vram		;48a0   ; un tercio
	ld de,00800h		;48a3   ; 0x800 es lo que mide un tercio de pantalla
	add hl,de			;48a6
	pop de			;48a7
	pop bc			;48a8
	dec d			;48a9   ; tres tercios y fuera
	jr nz,L_489E		;48aa
	ret			;48ac
DESC_TRES:		; Descomprime lo mismo en los tres tercios
	ld b,003h		;48ad   ; la version del descompresor para los tres tercios
L_48AF:
	push bc			;48af
	push de			;48b0
	call descomprime		;48b1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,00800h		;48b4   ; ...y el siguiente va 0x800 mas alla
	add hl,de			;48b7
	pop de			;48b8
	pop bc			;48b9
	djnz L_48AF		;48ba
	ret			;48bc
copia_tres:		; copia_a_vram en los tres tercios
	exx			;48bd   ; DISCO: 19 bytes distintos del cartucho, con bytes de mas o de menos (tras ARRANCA_VDP)
	ld b,003h		;48be   ; tres
copia_tres_bucle:		; un tercio por vuelta
	exx			;48c0
	push bc			;48c1
	push de			;48c2
	call copia_a_vram		;48c3   ; un tercio
	ld de,00800h		;48c6
	add hl,de			;48c9
	pop de			;48ca
	pop bc			;48cb
	exx			;48cc
	djnz copia_tres_bucle		;48cd
	ret			;48cf

; ----------------------------------------------------------------------
; DATOS guion_panel: Guion de la tabla de nombres: HI, SCENE, SCORE y REST
;   0x48d0..0x48ec  (28 bytes)
DATA_guion_panel:
	defb 099h,038h,028h,029h,0feh,019h,03ah,033h,023h,025h,02eh,025h,0feh,039h,038h,033h	; 48d0  .8()..:3#%.%.983
	defb 023h,02fh,032h,025h,0feh,019h,039h,032h,025h,033h,034h,0ffh	; 48e0  #/2%..92%34.

; ----------------------------------------------------------------------
; DATOS guion_pulsa_espacio: Guion de la tabla de nombres: PUSH SPACE KEY
;   0x48ec..0x48ff  (19 bytes)
DATA_guion_pulsa_espacio:
	defb 029h,03ah,030h,035h,033h,028h,000h,033h,030h,021h,023h,025h,000h,02bh,025h,039h	; 48ec  ):053(.30!#%.+%9
	defb 0feh,04ah,039h	; 48fc

; ----------------------------------------------------------------------
; DATOS rotulo_konami: (c) KONAMI y 1984. Sirve dos veces: es el segundo
;   bloque del guion de 0x48EC y es lo que 0x42BC del cartucho copia al panel
;   con dos LDIRVM
;   0x48ff..0x490c  (13 bytes)
DATA_rotulo_konami:
	defb 01ah,02bh,02fh,02eh,021h,02dh,029h,000h,011h,019h,018h,014h,0ffh	; 48ff  .+/.!-)......

; ----------------------------------------------------------------------
; DATOS guion_game_over: Guion de la tabla de nombres: GAME  OVER
;   0x490c..0x4919  (13 bytes)
DATA_guion_game_over:
	defb 068h,039h,027h,021h,02dh,025h,000h,000h,02fh,036h,025h,032h,0ffh	; 490c  h9'!-%../6%2.

; ----------------------------------------------------------------------
; DATOS guion_video_cartridge: Guion de la tabla de nombres: VIDEO CARTRIDGE
;   entre dos adornos
;   0x4919..0x492f  (22 bytes)
DATA_guion_video_cartridge:
	defb 066h,039h,020h,000h,036h,029h,024h,025h,02fh,000h,023h,021h,032h,034h,032h,029h	; 4919  f9 .6)$%/.#!242)
	defb 024h,027h,025h,000h,020h,0ffh	; 4929

; ----------------------------------------------------------------------
; DATOS guion_del_demo: Los mandos que se inventa 0x4B69 en el demo: un paso
;   cada 32 fotogramas, y 0xFF vuelve al principio
;   0x492f..0x4941  (18 bytes)
DATA_guion_del_demo:
	defb 004h,005h,008h,008h,00ah,008h,001h,004h,006h,006h,005h,009h,008h,00ah,002h,004h,0ffh,0ffh	; 492f  ..................

; ======================================================================
; CODIGO 0x4941..0x4b08  (455 bytes)
; ======================================================================


PREPARA_PARTIDA:		; Borra 0xE049-0xE33F y carga los valores iniciales
	ld hl,0e049h		;4941
	ld bc,002f7h		;4944
	ld d,h			;4947
	ld e,l			;4948
	inc e			;4949
	ld (hl),000h		;494a
	ldir		;494c
	ld hl,L_4960		;494e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,0e050h		;4951
	ld bc,00004h		;4954
	ldir		;4957
	call CARGA_SPRITES		;4959   ; DISCO: 20 bytes distintos del cartucho, con bytes de mas o de menos (tras PREPARA_PARTIDA)
	call CARGA_PAISAJE		;495c
	ret			;495f
L_4960:
	inc bc			;4960
	ld bc,00200h		;4961
L_4964:
	call PINTA_PANEL		;4964
	call CARGA_SPRITES		;4967
	call CARGA_PAISAJE		;496a
	xor a			;496d
	ld (0e140h),a		;496e   ; ningun episodio del enemigo grande empezado
	ld (0e00ch),a		;4971   ; el guion del demo, otra vez desde el principio
	inc a			;4974
	ld (0e053h),a		;4975   ; 0xE053 a uno: fase en marcha
	ld hl,0e040h		;4978   ; 0xE040 cuenta las demostraciones: dice por que fila de la fase arranca la siguiente
	ld a,(hl)			;497b
	inc (hl)			;497c
	cp 001h		;497d
	jr nz,L_4982		;497f
	inc (hl)			;4981
L_4982:
	cp 006h		;4982   ; el contador da la vuelta despues del 6, y ademas se salta el 2: las demostraciones arrancan en las filas 0, 256, 768, 1024, 1280 y 1536
	jr nz,L_4988		;4984
	ld (hl),000h		;4986
L_4988:
	ld h,a			;4988   ; la cuenta por 256 es la fila de la fase por la que entra la demostracion
	ld l,000h		;4989
	ld (0e1b8h),hl		;498b
	jp ARRANCA_VIDA		;498e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
APAGA_SPRITES:		; Manda las 32 fichas de sprite fuera de la pantalla
	ld hl,03b00h		;4991   ; las 32 fichas de sprite son 128 bytes de atributos
	ld bc,00080h		;4994
L_4997:
	ld a,0e3h		;4997
	call rellena_vram		;4999   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0e01ah)		;499c   ; si sonaba la marcha de partida (0x93) la deja...
	cp 093h		;499f
	ld a,09dh		;49a1
	jp nz,0c87fh		;49a3   ; DISCO: al gancho (pide_2) en vez de `jp nz,PONE_SONIDO`
	ret			;49a6
APAGA_SPRITES_9:		; Igual, pero solo de la novena ficha en adelante
	ld hl,03b24h		;49a7   ; de la ficha 9 en adelante: las nueve primeras (avion, balas y gigante) se quedan
	ld bc,0005ch		;49aa
	jr L_4997		;49ad
SUMA_PUNTOS:		; Suma DE (en BCD) a los puntos y reparte las vidas extra
	ld a,(0e002h)		;49af   ; sin partida en marcha (bit 7 de 0xE002 tras el add) no puntua
	add a,a			;49b2
	ret p			;49b3
	ld hl,0e049h		;49b4   ; los puntos son tres bytes BCD, del bajo al alto
	ld a,(hl)			;49b7
	add a,e			;49b8
	daa			;49b9   ; el daa detras de cada suma es lo que los mantiene en BCD
	ld (hl),a			;49ba
	ld e,a			;49bb
	inc l			;49bc
	ld a,(hl)			;49bd
	adc a,d			;49be
	daa			;49bf
	ld (hl),a			;49c0
	ld d,a			;49c1
	inc hl			;49c2
	jr nc,L_49F9		;49c3
	ld a,(hl)			;49c5   ; y el tercer byte lleva el acarreo
	add a,001h		;49c6
	daa			;49c8
	ld (hl),a			;49c9
	jr nc,L_49D9		;49ca
	ld bc,09999h		;49cc   ; pasado el 999999 el record se clava ahi: 0xE043 a 0xE045 a 99 99 99
	ld (0e043h),bc		;49cf
	ld (0e044h),bc		;49d3
	jr L_4A33		;49d7
L_49D9:
	ld a,(0e052h)		;49d9   ; el liston de 0xE052 se compara con el byte alto de los puntos: la primera vida extra cae a los 10000
	cp (hl)			;49dc
	jr nc,L_49F9		;49dd
	push de			;49df
	push hl			;49e0
	add a,004h		;49e1   ; y el liston sube 4, o sea 40000 puntos hasta la siguiente
	daa			;49e3
	jr nc,L_49E8		;49e4
	ld a,0ffh		;49e6   ; pasado el 999999 el liston se clava en 0xFF y ya no da mas vidas
L_49E8:
	ld (0e052h),a		;49e8   ; el liston nuevo
	ld hl,0e050h		;49eb
	inc (hl)			;49ee
	call PINTA_VIDAS		;49ef
	ld a,00bh		;49f2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call 0c82bh		;49f4
	pop hl			;49f7
	pop de			;49f8
L_49F9:
	ld a,(0e045h)		;49f9   ; y si la puntuacion pasa al record, lo actualiza
	ld b,(hl)			;49fc
	sub b			;49fd
	jr c,L_4A09		;49fe
	jr nz,L_4A3C		;4a00
	ld hl,(0e043h)		;4a02   ; ...y si empatan, por los dos de abajo
	sbc hl,de		;4a05
	jr nc,L_4A3C		;4a07
L_4A09:
	ld (0e043h),de		;4a09   ; los puntos pasan a ser el record
	ld a,b			;4a0d
	ld (0e045h),a		;4a0e
	jr L_4A33		;4a11
PINTA_PANEL:		; Rotulos del panel, vidas, escena, puntos y record (en el cartucho, 0x42B0)
	ld de,048d0h		;4a13   ; el guion de los rotulos del panel
	call PINTA_GUION		;4a16   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call PINTA_VIDAS		;4a19
	call PINTA_ESCENA		;4a1c
	ld de,048ffh		;4a1f   ; el rotulo (c)KONAMI, siete celdas en 0x3AD8 (direcciones del cartucho)
	ld hl,03ad8h		;4a22
	ld bc,00007h		;4a25
	call copia_a_vram		;4a28
	ld hl,03afah		;4a2b   ; y 1984, cinco celdas mas en 0x3AFA (direcciones del cartucho)
	ld c,005h		;4a2e
	call copia_a_vram		;4a30
L_4A33:
	ld de,0e045h		;4a33   ; el record va en 0x38B9, fila 2 del panel (direcciones del cartucho)
	ld hl,038b9h		;4a36
	call PINTA_TRES		;4a39
L_4A3C:
	ld hl,03859h		;4a3c   ; los puntos en 0x3859, fila 1
	ld de,0e04bh		;4a3f
PINTA_TRES:		; Escribe tres bytes BCD (seis cifras) en la tabla de nombres
	ld b,003h		;4a42   ; tres bytes BCD son seis cifras
	jr L_4A53		;4a44
PINTA_ESCENA:		; Escribe el numero de escena
	ld hl,03a3ch		;4a46   ; la escena es un solo byte BCD en 0x3A3C
	ld a,(0e002h)		;4a49   ; estas dos instrucciones no hacen nada: PINTA_DOS_CIFRAS pisa A en el acto con el byte BCD
	and 040h		;4a4c
	ld de,0e051h		;4a4e
	ld b,001h		;4a51
L_4A53:
	ld a,(de)			;4a53   ; la cifra de arriba es el nibble alto
	rra			;4a54
	rra			;4a55
	rra			;4a56
	rra			;4a57
	and 00fh		;4a58   ; la fuente arranca en 0x10, asi que la cifra se suma a 0x10
	add a,010h		;4a5a
	call 0004dh		;4a5c   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4a5f
	ld a,(de)			;4a60   ; y detras la cifra de abajo
	and 00fh		;4a61
	add a,010h		;4a63
	call 0004dh		;4a65   ; BIOS WRTVRM - Writes data in VRAM
	dec de			;4a68   ; los bytes BCD van del alto al bajo, por eso dec de
	inc hl			;4a69
	djnz L_4A53		;4a6a
	ret			;4a6c
PINTA_VIDAS:		; Dibuja hasta seis avioncitos de vidas
	ld a,(0e050h)		;4a6d   ; hasta seis avioncitos, aunque haya mas vidas
	ld b,006h		;4a70
	ld c,a			;4a72
L_4A73:
	ld a,006h		;4a73   ; cuenta los avioncitos de 0 a 5
	sub b			;4a75
	ld hl,03939h		;4a76   ; el primero va en la celda 0x3939
	cp 003h		;4a79   ; del cuarto en adelante bajan a otra fila
	jr c,L_4A81		;4a7b
	ld l,079h		;4a7d   ; 0x3979 es la fila de abajo
	sub 003h		;4a7f
L_4A81:
	add a,a			;4a81
	call SUMA_A_HL		;4a82
	ld e,000h		;4a85
	dec c			;4a87   ; mientras queden vidas, E a 0xFF...
	inc c			;4a88
	jr z,L_4A8D		;4a89
	dec c			;4a8b
	dec e			;4a8c   ; ...y agotadas, E a cero, que borra en vez de pintar
L_4A8D:
	ld a,0a4h		;4a8d
	call PINTA_AVION		;4a8f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	djnz L_4A73		;4a92
	ret			;4a94
PINTA_AVION:		; Un avioncito de 2x2 celdas, o lo borra si E vale cero (en el cartucho, 0x4332)
	call L_4AA4		;4a95   ; arriba a la izquierda y arriba a la derecha
	call L_4AA4		;4a98
	ex af,af'			;4a9b   ; el patron va en A y no debe perderse en la cuenta de la fila
	ld a,01eh		;4a9c   ; 0x1E lleva de la esquina derecha de arriba a la izquierda de abajo
	add a,l			;4a9e
	ld l,a			;4a9f
	ex af,af'			;4aa0
	call L_4AA4		;4aa1   ; y las dos celdas de abajo, que son 0xA6 y 0xA7
L_4AA4:
	and e			;4aa4   ; con E a cero sale un cero: eso borra la celda
	call 0004dh		;4aa5   ; BIOS WRTVRM - Writes data in VRAM
	inc a			;4aa8   ; los cuatro patrones van seguidos
	inc hl			;4aa9
	ret			;4aaa
L_4AAB:
	call L_4AB0		;4aab   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr L_4AD7		;4aae
L_4AB0:
	ld b,0e0h		;4ab0
	call L_4B10		;4ab2
	call BORRA_NOMBRES		;4ab5
	ld de,08d52h		;4ab8
	ld hl,02600h		;4abb
	call DESC_TRES		;4abe
	ld bc,000e0h		;4ac1   ; 224 bytes de color 0xF0 desde 0x0600: 28 caracteres en blanco sobre negro
	ld hl,00600h		;4ac4
	ld a,0f0h		;4ac7
	call rellena_tres		;4ac9
	ld hl,006e0h		;4acc   ; y 96 bytes mas, doce caracteres, del color 0x80
	ld bc,00060h		;4acf
	ld a,080h		;4ad2
	jp rellena_tres		;4ad4
L_4AD7:
	ld de,08e73h		;4ad7   ; DISCO: 62 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_ROTULO)
	call descomprime_dir		;4ada
	ld de,048ech		;4add
	call PINTA_GUION		;4ae0
	ret			;4ae3
L_4AE4:
	ld a,0b8h		;4ae4
	call CORTA_SONIDO		;4ae6
	ld a,09dh		;4ae9
	call 0c87fh		;4aeb
	ld hl,00000h		;4aee
	ld bc,04000h		;4af1
	xor a			;4af4
	call rellena_vram		;4af5
L_4AF8:
	ld hl,04b08h		;4af8
	ld c,008h		;4afb
L_4AFD:
	ld a,c			;4afd
	and a			;4afe
	ret z			;4aff
	dec c			;4b00
	ld b,(hl)			;4b01
	call escribe_vdp		;4b02
	inc hl			;4b05
	jr L_4AFD		;4b06

; ----------------------------------------------------------------------
; DATOS tabla_registros_vdp: los ocho registros del VDP (SCREEN 2 y sprites de
;   16x16) AL REVES: el disco los escribe del 7 al 0 (0x4AF8, con C contando
;   hacia atras); son los del cartucho (0x443D) salvo el 7, 0xE4 en vez de
;   0xE0: el borde, color 4 y no 0
;   0x4b08..0x4b10  (8 bytes)
DATA_tabla_registros_vdp:
	defb 0e4h,003h,076h,007h,07fh,00eh,0e2h,002h	; 4b08  ..v.....

; ======================================================================
; CODIGO 0x4b10..0x4beb  (219 bytes)
; ======================================================================


L_4B10:
	ld c,007h		;4b10
	jp escribe_vdp		;4b12
LEE_MANDO:		; Lee el mando 1 por el PSG, registros 15 y 14
	ld e,08fh		;4b15   ; bit 6 de 0x8F a cero: mando del puerto 1
L_4B17:
	ld a,00fh		;4b17   ; el registro 15 del PSG elige el puerto...
	call 00093h		;4b19   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;4b1c   ; ...y el 14 devuelve lo que hay en el
	di			;4b1e
	call 00096h		;4b1f   ; BIOS RDPSG - Reads value from PSG-register
	ei			;4b22
	cpl			;4b23   ; el PSG da los bits al reves y sobran los dos de arriba
	and 03fh		;4b24
	ret			;4b26
L_4B27:
	call LEE_MANDO		;4b27
	push af			;4b2a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call LEE_TECLADO		;4b2b
	pop hl			;4b2e
	or h			;4b2f
	ld hl,0e002h		;4b30
	bit 6,(hl)		;4b33
	call z,MANDO_DEL_DEMO		;4b35
	ld hl,0e00ah		;4b38   ; 0xE00A guarda lo que hay pulsado ahora...
	ld c,(hl)			;4b3b
	ld (hl),a			;4b3c
	xor c			;4b3d   ; ...y 0xE009 solo lo que se acaba de pulsar: lo nuevo y no lo de antes
	and (hl)			;4b3e
	dec hl			;4b3f
	ld (hl),a			;4b40
	inc hl			;4b41
	ld a,(hl)			;4b42
	ret			;4b43
LEE_TECLADO:		; Cursores y espacio de las filas 7 y 8, recolocados como el mando
	ld a,007h		;4b44   ; la fila 7 del teclado; de ella solo interesa un bit
	call 00141h		;4b46   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4b49   ; el teclado tambien viene al reves
	rrca			;4b4a   ; el bit 6 de la fila 7 (SELECT) cae en el sitio del segundo disparo
	and 020h		;4b4b
	ld e,a			;4b4d
	ld a,008h		;4b4e   ; la fila 8: espacio, cursores y las teclas de edicion
	call 00141h		;4b50   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4b53
	rrca			;4b54   ; dos rotaciones dejan el cursor izquierdo en su bit
	rrca			;4b55
	ld b,a			;4b56
	and 004h		;4b57   ; el bit 2 es izquierda
	or e			;4b59
	ld c,a			;4b5a
	ld a,b			;4b5b
	rrca			;4b5c   ; dos mas: el cursor derecho al bit 3 y el espacio al bit 4
	rrca			;4b5d
	ld b,a			;4b5e
	and 018h		;4b5f   ; bit 3 derecha y bit 4 disparo
	or c			;4b61
	ld c,a			;4b62
	ld a,b			;4b63
	rrca			;4b64   ; y una ultima: arriba al bit 0 y abajo al bit 1
	and 003h		;4b65   ; asi queda el byte con la misma forma que el del mando
	or c			;4b67
	ret			;4b68
MANDO_DEL_DEMO:		; Sin partida en marcha, los mandos salen del guion del demo
	ld hl,0e00ch		;4b69   ; 0xE00C es el paso del guion del demo
	ld a,(0e003h)		;4b6c   ; el guion avanza un paso cada 32 fotogramas
	and 01fh		;4b6f
	ld a,(hl)			;4b71
	jr nz,L_4B75		;4b72
	inc (hl)			;4b74
L_4B75:
	ld hl,0492fh		;4b75
	call SUMA_A_HL		;4b78   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;4b7b
	ld l,a			;4b7c
	ld a,(0e003h)		;4b7d   ; y cada ocho fotogramas se anade el disparo
	and 007h		;4b80
	jr nz,L_4B86		;4b82
	set 4,l		;4b84   ; bit 4: disparo
L_4B86:
	ld a,l			;4b86   ; 0xFF marca el final del guion...
	cp 0ffh		;4b87
	ret nz			;4b89
	xor a			;4b8a   ; ...y lo devuelve al principio
	ld (0e00ch),a		;4b8b
	ret			;4b8e
L_4B8F:
	ld e,08fh		;4b8f
	call L_4B17		;4b91
	ld d,a			;4b94   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call LEE_TECLADO		;4b95
	or d			;4b98
	ld hl,0e042h		;4b99   ; 0xE042 lleva los mandos del titulo, aparte de los de la partida
	ld b,(hl)			;4b9c
	ld (hl),a			;4b9d
	xor b			;4b9e
	and (hl)			;4b9f
	and 01fh		;4ba0   ; cualquiera de los cinco bits sirve; sin nada nuevo, nada que hacer
	ret z			;4ba2
	ld hl,0e000h		;4ba3   ; con la partida ya empezada (subestado distinto de cero) va a 0x4BB7
	ld b,(hl)			;4ba6
	djnz L_4BB7		;4ba7   ; en los estados 0 y 2 cualquier tecla adelanta al rotulo del titulo
	and 010h		;4ba9   ; en el estado 1 hace falta el disparo
	ret z			;4bab
	ld a,040h		;4bac   ; con el disparo: marca partida en marcha y salta al estado 3
	ld (0e002h),a		;4bae
	ld (hl),003h		;4bb1   ; estado 3, que es el que la arranca
	inc hl			;4bb3
	ld (hl),000h		;4bb4
	ret			;4bb6
L_4BB7:
	xor a			;4bb7   ; sin cuenta atras...
	ld (0e004h),a		;4bb8
	ld (hl),001h		;4bbb
	jp VUELVE_AL_TITULO		;4bbd
RECORRE_OBJETOS:		; Los siete huecos de 0xE200, de 16 bytes cada uno
	ld b,007h		;4bc0   ; los siete huecos de objeto
	ld hl,0e200h		;4bc2
HUECO_SIGUIENTE:		; Guarda el hueco en 0xE310 y llama a su rutina
	ld (0e310h),hl		;4bc5   ; la rutina de turno espera el hueco en 0xE310
	ld a,(hl)			;4bc8   ; hueco vacio, nada que hacer
	and a			;4bc9
	jr z,HUECO_MAS_16		;4bca
	push bc			;4bcc
	call RUTINA_DE_OBJETO		;4bcd   ; y si no, a su rutina
	pop bc			;4bd0
HUECO_MAS_16:		; Salta al hueco siguiente
	ld hl,(0e310h)		;4bd1
	ld de,00010h		;4bd4   ; 16 bytes por hueco
	add hl,de			;4bd7
	djnz HUECO_SIGUIENTE		;4bd8
	ret			;4bda
RUTINA_DE_OBJETO:		; Salta a la rutina del hueco (su byte +1) con push bc y ret
	inc l			;4bdb   ; el byte +1 dice que rutina lo maneja
	ld a,(hl)			;4bdc
	ld de,04bebh		;4bdd   ; la tabla de las 21 rutinas
	add a,a			;4be0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | dos bytes por rutina
	call SUMA_A_DE		;4be1
	ex de,hl			;4be4
	ld c,(hl)			;4be5
	inc hl			;4be6
	ld b,(hl)			;4be7
	ex de,hl			;4be8
	push bc			;4be9   ; el push bc y el ret hacen de salto indirecto sin gastar registros
	ret			;4bea

; ----------------------------------------------------------------------
; DATOS tabla_rutinas_objeto: Las 21 rutinas de objeto, indexadas por el byte
;   +1 del hueco (con 42 bytes distintos del cartucho)
;   0x4beb..0x4c15  (42 bytes)
DATA_tabla_rutinas_objeto:
	defb 015h,04ch,01ch,04ch,06eh,04ch,0cdh,04ch,0afh,04ch,0edh,04ch,0f1h,04ch,090h,04dh	; 4beb  .L.LnL.L.L.L.L.M	DISCO: datos distintos del cartucho (datos tabla_rutinas_objeto) (desde 0x4BEB, 8 bytes)
	defb 091h,04dh,091h,04dh,020h,04eh,020h,04eh,025h,04eh,025h,04eh,053h,04eh,053h,04eh	; 4bfb  .M.M N N%N%NSNSN
	defb 09eh,04eh,0f5h,04eh,090h,04dh,03dh,04fh,06dh,050h	; 4c0b  .N.N.M=OmP

; ======================================================================
; CODIGO 0x4c15..0x4c56  (65 bytes)
; ======================================================================


OBJETO_TIPO_0:		; Deriva hacia la derecha, mas fuerte cuanto mas lejos esta el avion
	ld b,000h		;4c15   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | B a 0 deja el signo positivo: acelera hacia la derecha
	ld de,04c56h		;4c17   ; y la tabla positiva de 0x4C56
	jr CUENTA_Y_PERSIGUE		;4c1a
OBJETO_TIPO_1:		; Lo mismo, pero hacia la izquierda
	ld b,0ffh		;4c1c   ; B a 0xFF es el signo negativo: acelera hacia la izquierda
	ld de,04c62h		;4c1e   ; con la tabla en negativo de 0x4C62
CUENTA_Y_PERSIGUE:		; No empieza a derivar hasta el fotograma 0x10
	inc l			;4c21   ; byte +2: la cuenta de pasos
	inc (hl)			;4c22
	ld a,(hl)			;4c23
	cp 010h		;4c24   ; los dieciseis primeros fotogramas va derecho
	ret c			;4c26
	dec l			;4c27
PERSIGUE_X:		; Acelera la columna del objeto segun lo lejos que este el avion
	ld a,00ah		;4c28   ; de +1 a +11: la columna del objeto
	add a,l			;4c2a
	ld l,a			;4c2b
	ld a,(0e182h)		;4c2c   ; 0xE182 es la columna del avion
	sub (hl)			;4c2f
	jr nc,ELIGE_VELOCIDAD		;4c30   ; lo que interesa es la distancia, sin signo
	neg		;4c32
ELIGE_VELOCIDAD:		; De la distancia saca el indice de la tabla de velocidad
	rra			;4c34   ; los cuatro rra dejan la distancia partida por 16
	rra			;4c35
	rra			;4c36
	rra			;4c37
	and 00fh		;4c38
	call SUMA_A_DE		;4c3a   ; asi que la tabla se indexa por lo lejos que esta el avion
	ex de,hl			;4c3d
	ld c,(hl)			;4c3e
	ex de,hl			;4c3f
	ld a,0fbh		;4c40   ; 0xFB es -5: de la columna (+11) a la velocidad lateral (+6)
	add a,l			;4c42
	ld l,a			;4c43
SUMA_VELOCIDAD:		; Suma la velocidad a la posicion de 16 bits, con tope
	ld a,(hl)			;4c44   ; suma la velocidad nueva a la que ya llevaba, en 16 bits
	add a,c			;4c45
	ld (hl),a			;4c46
	ld c,a			;4c47
	inc l			;4c48
	ld a,(hl)			;4c49
	adc a,b			;4c4a
	ld b,a			;4c4b
	rl c		;4c4c   ; el bit alto de la parte baja redondea...
	adc a,a			;4c4e
	add a,005h		;4c4f   ; ...y el resultado tiene que caber entre -5 y 4
	cp 00ah		;4c51
	ret nc			;4c53   ; pasado el tope, la parte alta se queda como estaba: eso limita la velocidad
	ld (hl),b			;4c54
	ret			;4c55

; ----------------------------------------------------------------------
; DATOS aceleracion_lateral_derecha: Cuanto acelera hacia la derecha segun la
;   distancia (0 a 11) al avion; va a los bytes +6/+7 del hueco
;   0x4c56..0x4c62  (12 bytes)
DATA_aceleracion_lateral_derecha:
	defb 001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h	; 4c56  ............

; ----------------------------------------------------------------------
; DATOS aceleracion_lateral_izquierda: La misma tabla en negativo, para los
;   que derivan hacia la izquierda
;   0x4c62..0x4c6e  (12 bytes)
DATA_aceleracion_lateral_izquierda:
	defb 0ffh,0ffh,0feh,0feh,0fdh,0fdh,0fch,0fch,0fbh,0fbh,0fah,0fah	; 4c62  ............

; ======================================================================
; CODIGO 0x4c6e..0x4cd5  (103 bytes)
; ======================================================================


OBJETO_TIPO_2:		; Deriva despacio y, con el avion a tiro, se lanza en picado
	ld a,00ah		;4c6e   ; de +1 a +11: la columna
	add a,l			;4c70
	ld l,a			;4c71
	ld a,(0e182h)		;4c72   ; la distancia al avion, ahora CON signo
	sub (hl)			;4c75
	ld bc,00080h		;4c76   ; 0x0080 es medio pixel por fotograma hacia un lado...
	jr nc,TIPO_2_DECIDE		;4c79
	ld bc,0ff80h		;4c7b   ; ...o hacia el otro
TIPO_2_DECIDE:		; Cerca del avion se transforma; lejos, sigue derivando
	dec l			;4c7e
	dec l			;4c7f
	dec l			;4c80
	dec l			;4c81
	add a,00ah		;4c82   ; con el avion a menos de diez columnas, se lanza
	cp 014h		;4c84
	jr c,TIPO_2_SE_TRANSFORMA		;4c86
	ld (hl),b			;4c88   ; y si no, sigue derivando despacio
	dec l			;4c89
	ld (hl),c			;4c8a
	ld a,006h		;4c8b
	add a,l			;4c8d
	ld l,a			;4c8e
	ld c,010h		;4c8f   ; patrones 0x10 y 0x14, cambiando cada dos fotogramas
	ld b,084h		;4c91
	jp PATRON_ANIMADO		;4c93
TIPO_2_SE_TRANSFORMA:		; Se vuelve del tipo 0x12 con patrones 0x10 y 0x14
	xor a			;4c96   ; nada de velocidad lateral: cae en vertical
	ld (hl),a			;4c97
	dec l			;4c98
	ld (hl),a			;4c99
	dec l			;4c9a
	ld (hl),003h		;4c9b   ; byte +5: velocidad de caida 3, que es picar de verdad
	dec l			;4c9d
	ld (hl),a			;4c9e
	dec l			;4c9f
	dec l			;4ca0
	dec l			;4ca1
	ld (hl),012h		;4ca2   ; y se cambia por la rutina 0x12, la del kamikaze
	ld a,00bh		;4ca4
	add a,l			;4ca6
	ld l,a			;4ca7
	ld (hl),010h		;4ca8   ; patrones 0x10 y 0x14 para el picado
	inc hl			;4caa
	inc hl			;4cab
	ld (hl),014h		;4cac
	ret			;4cae
OBJETO_TIPO_4:		; Acelera hacia la izquierda y en el paso 0x40 da la vuelta
	ld bc,0ff0ch		;4caf   ; acelera hacia la izquierda...
	ld de,04cd5h		;4cb2   ; ...con la tabla de 0x4CD5
CUENTA_Y_CAE:		; Cuenta pasos y elige la aceleracion lateral que toca
	inc l			;4cb5   ; byte +2: el paso
	inc (hl)			;4cb6
	ld a,(hl)			;4cb7
	cp 008h		;4cb8   ; los ocho primeros pasos va derecho
	ret c			;4cba
	cp 040h		;4cbb   ; y al llegar al paso 0x40 da la vuelta
	jr nc,DA_LA_VUELTA		;4cbd
	dec l			;4cbf
	jp PERSIGUE_X		;4cc0
DA_LA_VUELTA:		; Invierte el signo de la velocidad
	ld a,b			;4cc3   ; el complemento del signo: lo que iba a la izquierda va a la derecha
	cpl			;4cc4
	ld b,a			;4cc5
	inc l			;4cc6   ; de +2 a +6, la velocidad lateral
	inc l			;4cc7
	inc l			;4cc8
	inc l			;4cc9
	jp SUMA_VELOCIDAD		;4cca
OBJETO_TIPO_3:		; El mismo, arrancando hacia la derecha
	ld de,04ce1h		;4ccd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el tipo 3 es el mismo, con la tabla al reves...
	ld bc,000f4h		;4cd0   ; ...y arrancando hacia la derecha
	jr CUENTA_Y_CAE		;4cd3

; ----------------------------------------------------------------------
; DATOS aceleracion_izquierda_tipo_4: Cuanto acelera hacia la izquierda el
;   tipo 4, segun la distancia (0 a 11) al avion
;   0x4cd5..0x4ce1  (12 bytes)
DATA_aceleracion_izquierda_tipo_4:
	defb 0feh,0fch,0fah,0f8h,0f6h,0f4h,0f2h,0f0h,0eeh,0eeh,0eeh,0eeh	; 4cd5  ............

; ----------------------------------------------------------------------
; DATOS aceleracion_derecha_tipo_3: La misma hacia el otro lado, para el tipo
;   3
;   0x4ce1..0x4ced  (12 bytes)
DATA_aceleracion_derecha_tipo_3:
	defb 002h,004h,006h,008h,00ah,00ch,00eh,010h,012h,012h,012h,012h	; 4ce1  ............

; ======================================================================
; CODIGO 0x4ced..0x4d50  (99 bytes)
; ======================================================================


OBJETO_TIPO_5:		; Da vueltas empezando por el indice 0
	ld c,000h		;4ced   ; el tipo 5 empieza la vuelta por el paso 0
	jr GIRA		;4cef
OBJETO_TIPO_6:		; Da vueltas empezando por el indice 6
	ld c,006h		;4cf1   ; y el tipo 6 por el 6, o sea media vuelta despues
GIRA:		; Recorre la tabla de giro, mas deprisa si esta el gigante
	ld b,008h		;4cf3   ; la vuelta no arranca hasta el paso 8
	ld a,(0e140h)		;4cf5   ; con el gigante delante arranca dos pasos antes...
	cp 002h		;4cf8
	jr nz,GIRA_CUENTA		;4cfa
	ld b,006h		;4cfc
	set 3,c		;4cfe   ; ...y gira al reves: el bit 3 le da la vuelta al sentido
GIRA_CUENTA:		; Un paso de giro cada 16 fotogramas
	inc l			;4d00   ; byte +2: el paso del giro
	ld a,(0e003h)		;4d01   ; un paso de giro cada 16 fotogramas
	and 00fh		;4d04
	jr nz,GIRA_INDICE		;4d06
	inc (hl)			;4d08
GIRA_INDICE:		; Del paso saca el indice de la tabla de giro
	ld a,(hl)			;4d09   ; el giro dura catorce pasos desde el paso B
	sub b			;4d0a
	cp 00eh		;4d0b
	jr nc,PATRON_GIRA		;4d0d
	ld b,a			;4d0f
	ld a,c			;4d10   ; con el indice 0 o el 14 el giro va hacia delante...
	dec a			;4d11
	cp 00dh		;4d12
	ld a,b			;4d14
	jr nc,GIRA_APLICA		;4d15
	neg		;4d17   ; ...y con el 6 o el 8, hacia atras
GIRA_APLICA:		; Suma los dos incrementos de 16 bits a la posicion
	add a,c			;4d19   ; dieciseis posiciones en la vuelta
	and 00fh		;4d1a
	add a,a			;4d1c   ; cuatro bytes por posicion: dos incrementos de 16 bits
	add a,a			;4d1d
	ld de,04d50h		;4d1e
	call SUMA_A_DE		;4d21   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,002h		;4d24   ; uno para la fila y otro para la columna
	inc l			;4d26
GIRA_SUMA:		; Un incremento de 16 bits
	inc l			;4d27   ; bytes +4/+5 la primera vuelta, +6/+7 la segunda
	ld a,(de)			;4d28   ; la parte baja del incremento
	add a,(hl)			;4d29
	ld (hl),a			;4d2a
	inc l			;4d2b
	inc de			;4d2c
	ld a,(de)			;4d2d   ; y la alta, con el acarreo
	adc a,(hl)			;4d2e
	ld (hl),a			;4d2f
	inc de			;4d30   ; cuatro bytes por posicion de la vuelta: dos incrementos
	djnz GIRA_SUMA		;4d31
PATRON_GIRA:		; Elige el patron y suena
	ld hl,(0e310h)		;4d33   ; los patrones estan en +12
	ld de,0000ch		;4d36
	add hl,de			;4d39
	ld c,030h		;4d3a   ; los cuatro patrones del giro arrancan en 0x30
	ld b,003h		;4d3c   ; 3 es el zumbido de este bicho
PATRON_ANIMADO:		; Patron que cambia cada dos fotogramas, y su pareja
	ld a,(0e003h)		;4d3e   ; cambia de patron cada dos fotogramas, cuatro en total
	and 006h		;4d41
	add a,a			;4d43
	add a,a			;4d44
	add a,c			;4d45   ; C es el primer patron de los cuatro
	ld (hl),a			;4d46
	inc l			;4d47   ; de +12 a +14: el patron de la segunda ficha
	inc l			;4d48
	add a,004h		;4d49   ; que va cuatro mas alla
	ld (hl),a			;4d4b
	ld a,b			;4d4c
	jp SUENA_SI_CAMBIA		;4d4d

; ----------------------------------------------------------------------
; DATOS tabla_giro: Dieciseis parejas de incrementos de 16 bits: la vuelta
;   completa
;   0x4d50..0x4d90  (64 bytes)
DATA_tabla_giro:
	defw 0fffeh,00005h	; 4d50
	defw 0fffch,00004h	; 4d54
	defw 0fffbh,00002h	; 4d58
	defw 0fffah,00000h	; 4d5c
	defw 0fffbh,0fffeh	; 4d60
	defw 0fffch,0fffch	; 4d64
	defw 0fffeh,0fffbh	; 4d68
	defw 00000h,0fffah	; 4d6c
	defw 00002h,0fffbh	; 4d70
	defw 00004h,0fffch	; 4d74
	defw 00005h,0fffeh	; 4d78
	defw 00006h,00000h	; 4d7c
	defw 00005h,00002h	; 4d80
	defw 00004h,00004h	; 4d84
	defw 00002h,00005h	; 4d88
	defw 00000h,00006h	; 4d8c

; ======================================================================
; CODIGO 0x4d90..0x4e88  (248 bytes)
; ======================================================================


OBJETO_NADA:		; Los tipos 7 y 18 no hacen nada
	ret			;4d90
OBJETO_TIPO_8:		; El disparo grande: rebota en los bordes de la pantalla
	ld a,005h		;4d91   ; LEE_PUNTERO deja HL en +7 y DE con la velocidad lateral de +6/+7
	call LEE_PUNTERO		;4d93
	inc l			;4d96   ; de +7 a +11: la columna
	inc l			;4d97
	inc l			;4d98
	inc l			;4d99
	ld a,(hl)			;4d9a
	cp 010h		;4d9b   ; pegado al borde izquierdo, rebota hacia la derecha
	jr nc,TIPO_8_BORDE_BAJO		;4d9d
	ld de,000a0h		;4d9f
TIPO_8_BORDE_BAJO:		; Por abajo se manda hacia arriba
	cp 0a0h		;4da2   ; y pegado al derecho, hacia la izquierda
	jr c,TIPO_8_GUARDA		;4da4
	ld de,0ff60h		;4da6
TIPO_8_GUARDA:		; Deja la velocidad nueva
	dec l			;4da9
	dec l			;4daa
	dec l			;4dab
	dec l			;4dac
	ld (hl),d			;4dad   ; velocidad lateral nueva, bytes +7 y +6
	dec l			;4dae
	ld (hl),e			;4daf
	ld de,00006h		;4db0   ; de +6 a +12, los patrones
	add hl,de			;4db3
	ld a,(0e003h)		;4db4   ; el bit 3 del contador cambia el dibujo cada ocho fotogramas
	bit 3,a		;4db7
	ld de,05c58h		;4db9   ; una pareja de patrones...
	jr nz,TIPO_8_PATRON		;4dbc
	ld de,06460h		;4dbe   ; ...o la otra; van juntos en un solo ld de
TIPO_8_PATRON:		; Los patrones salen de 0x5C58 o de 0x6460 segun el fotograma
	ld (hl),e			;4dc1   ; +12 el primero y +14 el segundo
	inc l			;4dc2
	inc l			;4dc3
	ld (hl),d			;4dc4
	ld de,0fff4h		;4dc5   ; 0xFFF4 es -12: de vuelta al byte +2
	add hl,de			;4dc8
	ld a,(hl)			;4dc9
	ld c,a			;4dca
	and 00ch		;4dcb   ; bits 2 y 3 del estado: alguna de las dos piezas esta explotando
	ld a,047h		;4dcd   ; sin explosion, solo zumba
	jp z,SUENA_SI_CAMBIA		;4dcf
	ld a,l			;4dd2   ; el nibble alto del byte bajo del hueco es el numero de hueco (0 a 6)
	rra			;4dd3
	rra			;4dd4
	rra			;4dd5
	rra			;4dd6
	and 00fh		;4dd7
	exx			;4dd9
	ld hl,0e1c6h		;4dda   ; 0xE1C6 lleva una cuenta por hueco, que es la que dura la explosion
	call SUMA_A_HL		;4ddd
	dec (hl)			;4de0   ; un fotograma menos de explosion
	ld a,(hl)			;4de1
	exx			;4de2
	ld de,0000ah		;4de3   ; de +2 a +12
	add hl,de			;4de6
	cp 008h		;4de7   ; la explosion cambia de dibujo a mitad de cuenta
	ld de,00694h		;4de9   ; patron 0x94 y color 6...
	jr nc,TIPO_8_PIEZA_A		;4dec
	ld de,00fa0h		;4dee   ; ...o patron 0xA0 y color 15
TIPO_8_PIEZA_A:		; La primera pieza del disparo
	bit 2,c		;4df1   ; bit 2: la primera pieza esta explotando
	jr z,TIPO_8_PIEZA_B		;4df3
	ld (hl),e			;4df5
	inc l			;4df6
	ld (hl),d			;4df7
	dec l			;4df8
TIPO_8_PIEZA_B:		; La segunda pieza
	inc l			;4df9
	inc l			;4dfa
	bit 3,c		;4dfb   ; bit 3: la segunda
	jr z,TIPO_8_CUENTA		;4dfd
	ld (hl),e			;4dff
	inc l			;4e00
	ld (hl),d			;4e01
	dec l			;4e02
TIPO_8_CUENTA:		; Al acabarse la cuenta, apaga las piezas
	inc l			;4e03   ; mientras quede cuenta no se apaga nada
	and a			;4e04
	ret nz			;4e05
	bit 3,c		;4e06   ; agotada la cuenta, el color a cero borra la pieza
	jr z,TIPO_8_APAGA_A		;4e08
	ld (hl),000h		;4e0a
TIPO_8_APAGA_A:		; Apaga la primera pieza
	dec l			;4e0c
	dec l			;4e0d
	bit 2,c		;4e0e   ; y lo mismo con la otra
	jr z,TIPO_8_FIN		;4e10
	ld (hl),000h		;4e12
TIPO_8_FIN:		; Sin piezas vivas, el hueco se libera
	ld a,003h		;4e14   ; bits 0 y 1: piezas que siguen vivas
	and c			;4e16   ; sin ninguna, el hueco queda libre
	jp z,APAGA_HUECO		;4e17
	ld de,0fff5h		;4e1a   ; y si queda alguna, el estado se queda solo con esos dos bits
	add hl,de			;4e1d
	ld (hl),a			;4e1e
	ret			;4e1f
OBJETO_TIPO_10:		; Solo suena
	ld a,081h		;4e20   ; 0x81 es el zumbido de este objeto
	jp SUENA_SI_CAMBIA		;4e22
OBJETO_TIPO_12:		; Se mueve a un lado u otro segun donde este
	ld a,(0e003h)		;4e25   ; el bit 0 del contador da un vaiven de un pixel
	bit 0,a		;4e28
	ld c,000h		;4e2a
	jr nz,TIPO_12_DERECHA		;4e2c
	dec c			;4e2e
TIPO_12_DERECHA:		; Pasado 0x60 tira a la derecha
	ld a,008h		;4e2f   ; de +1 a +9: la fila
	add a,l			;4e31
	ld l,a			;4e32
	ld a,(hl)			;4e33
	sub 028h		;4e34   ; las dos restas parten la pantalla: por debajo de 0x60 no tira a la derecha...
	sub 038h		;4e36
	jr nc,TIPO_12_IZQUIERDA		;4e38
	ld c,000h		;4e3a
TIPO_12_IZQUIERDA:		; Antes de 0x18 tira a la izquierda
	sub 018h		;4e3c   ; ...y por debajo de 0x18 tira a la izquierda
	sub 088h		;4e3e
	jr nc,TIPO_12_GUARDA		;4e40
	ld c,0ffh		;4e42
TIPO_12_GUARDA:		; Deja el sentido y el patron
	ld a,004h		;4e44   ; de +9 a +13: el color de la primera ficha
	add a,l			;4e46
	ld l,a			;4e47
	ld a,001h		;4e48   ; color 1 o 0 segun el sentido
	and c			;4e4a
	ld (hl),a			;4e4b
	inc l			;4e4c
	inc l			;4e4d
	ld a,00fh		;4e4e   ; y color 15 o 0 en la segunda: el bicho parpadea de lado a lado
	and c			;4e50
	ld (hl),a			;4e51
	ret			;4e52
OBJETO_TIPO_14:		; Alterna cuatro parejas de patron cada cuatro fotogramas
	ld a,(0e003h)		;4e53   ; solo se toca cada cuatro fotogramas
	and 003h		;4e56
	ret nz			;4e58
	ld e,a			;4e59
	inc l			;4e5a   ; byte +2, que aqui es el contador de la animacion
	ld a,(hl)			;4e5b
	inc (hl)			;4e5c
	ex de,hl			;4e5d
	rra			;4e5e   ; los cinco rra dejan los bits 6 y 7 de la cuenta: la pareja cambia cada 256 fotogramas
	rra			;4e5f
	rra			;4e60
	rra			;4e61
	rra			;4e62
	and 00eh		;4e63
	ld hl,04e88h		;4e65   ; las cuatro parejas de 0x4E88
	call SUMA_A_HL		;4e68   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,(hl)			;4e6b
	inc hl			;4e6c
	ld b,(hl)			;4e6d
	ld a,(0e321h)		;4e6e   ; solo la oleada 9 usa la tabla...
	cp 009h		;4e71
	jr z,TIPO_14_GUARDA		;4e73
	ld bc,07c80h		;4e75   ; ...los demas van siempre con la pareja fija 0x7C/0x80
TIPO_14_GUARDA:		; Reparte la pareja entre las dos fichas
	ex de,hl			;4e78
	inc l			;4e79   ; byte +4: la parte baja de la velocidad de caida
	inc l			;4e7a
	ld (hl),c			;4e7b
	ld a,008h		;4e7c   ; byte +12: el patron de la primera ficha
	add a,l			;4e7e
	ld l,a			;4e7f
	ld (hl),b			;4e80
	inc l			;4e81   ; y el +14 va cuatro patrones mas alla
	inc l			;4e82
	ld a,b			;4e83
	add a,004h		;4e84
	ld (hl),a			;4e86
	ret			;4e87

; ----------------------------------------------------------------------
; DATOS tabla_pareja_oleada_9: Cuatro parejas que 0x4E53 alterna; fuera de la
;   oleada 9 siempre usa la fija 0x80/0x7C
;   0x4e88..0x4e90  (8 bytes)
DATA_tabla_pareja_oleada_9:
	defb 080h,07ch	; 4e88
	defb 000h,074h	; 4e8a
	defb 080h,07ch	; 4e8c
	defb 000h,074h	; 4e8e

; ======================================================================
; CODIGO 0x4e90..0x518b  (763 bytes)
; ======================================================================


SUENA_SI_ES_TRES:		; Con B igual a tres, pide el sonido 0x85
	ld a,b			;4e90   ; el 3 es el zumbido del bicho que gira
	cp 003h		;4e91
	ret nz			;4e93
	ld a,085h		;4e94   ; 0x85 es el otro aviso
SUENA_SI_CAMBIA:		; Pide el sonido A salvo que el canal C ya lo este tocando
	ld hl,0e032h		;4e96   ; no se vuelve a pedir un sonido que el canal C ya esta tocando
	cp (hl)			;4e99
	ret z			;4e9a
	jp 0c82bh		;4e9b   ; DISCO: al gancho (pide_1) en vez de `jp PIDE_SONIDO`
OBJETO_TIPO_16:		; Las dos piezas de una explosion en marcha
	inc l			;4e9e   ; byte +2: el estado
	ld a,(hl)			;4e9f
	ld b,a			;4ea0
	and 00ch		;4ea1   ; bits 2 y 3: hay alguna pieza explotando
	jr z,SUENA_SI_ES_TRES		;4ea3
	ld de,0000ah		;4ea5   ; de +2 a +12: los patrones
	add hl,de			;4ea8
	ex de,hl			;4ea9
	ld a,e			;4eaa   ; el nibble alto da el numero de hueco
	rra			;4eab
	rra			;4eac
	rra			;4ead
	rra			;4eae
	and 00fh		;4eaf
	ld hl,0e1c6h		;4eb1   ; y con el, la cuenta de explosion de este hueco
	call SUMA_A_HL		;4eb4
	dec (hl)			;4eb7
	ld a,(hl)			;4eb8
	ex de,hl			;4eb9
	push af			;4eba
	cp 008h		;4ebb   ; a mitad de cuenta cambia el dibujo de la explosion
	ld c,098h		;4ebd   ; patron 0x98 al final...
	jr nc,TIPO_16_PIEZA_A		;4ebf
	ld c,0a0h		;4ec1   ; ...y 0xA0 al principio
TIPO_16_PIEZA_A:		; Patron y color de la primera pieza
	bit 2,b		;4ec3   ; bit 2: primera pieza
	jr z,TIPO_16_PIEZA_B		;4ec5
	ld (hl),c			;4ec7
	inc hl			;4ec8
	ld (hl),00fh		;4ec9   ; color 15 para la explosion
	dec hl			;4ecb
TIPO_16_PIEZA_B:		; Patron y color de la segunda
	inc hl			;4ecc
	inc hl			;4ecd
	bit 3,b		;4ece   ; bit 3: segunda pieza
	jr z,TIPO_16_CUENTA		;4ed0
	ld (hl),c			;4ed2
	inc hl			;4ed3
	ld (hl),00fh		;4ed4
	dec hl			;4ed6
TIPO_16_CUENTA:		; Al llegar a cero se apagan las piezas
	pop af			;4ed7   ; agotada la cuenta se apagan
	and a			;4ed8
	ret nz			;4ed9
	inc hl			;4eda
	bit 3,b		;4edb
	jr z,TIPO_16_APAGA_A		;4edd
	ld (hl),000h		;4edf   ; color a cero, que es borrar
TIPO_16_APAGA_A:		; Apaga la primera pieza
	dec hl			;4ee1
	dec hl			;4ee2
	bit 2,b		;4ee3
	jr z,TIPO_16_FIN		;4ee5
	ld (hl),000h		;4ee7
TIPO_16_FIN:		; Sin piezas vivas, el hueco se apaga del todo
	ld a,b			;4ee9   ; bits 0 y 1: lo que quede vivo
	and 003h		;4eea
	jp z,APAGA_HUECO		;4eec   ; sin nada vivo, el hueco se libera
	ld de,0fff5h		;4eef   ; 0xFFF5 es -11: vuelta al byte +2
	add hl,de			;4ef2
	ld (hl),a			;4ef3
	ret			;4ef4
OBJETO_TIPO_17:		; A los 0x40 pasos se convierte en el tipo 0x13
	dec hl			;4ef5   ; IX se queda el hueco entero para leerlo por indice
	push hl			;4ef6
	pop ix		;4ef7
	inc l			;4ef9
	inc l			;4efa
	inc (hl)			;4efb   ; byte +2: el paso
	ld a,(hl)			;4efc
	cp 040h		;4efd   ; a los 64 pasos se parte en dos
	ret nz			;4eff
	dec l			;4f00
	ld (hl),013h		;4f01   ; la rutina 0x13 son las dos piezas que persiguen al avion
	ld a,(0e182h)		;4f03   ; mira a que lado queda el avion
	sub (ix+00bh)		;4f06
	ld bc,00140h		;4f09   ; 0x140 son 320 hacia la derecha...
	jr nc,TIPO_17_MONTA		;4f0c
	ld bc,0fec0h		;4f0e   ; ...y 0xFEC0 los mismos 320 hacia la izquierda
TIPO_17_MONTA:		; Rellena el hueco del tipo 0x13 apuntando al avion
	inc l			;4f11
	ld (hl),001h		;4f12   ; el hueco cambia de forma: +2 es la primera pieza viva
	inc l			;4f14
	ld e,(ix+009h)		;4f15   ; +3 la fila de la primera pieza, heredada del bicho
	ld (hl),e			;4f18
	inc l			;4f19
	ld (hl),c			;4f1a   ; +4/+5 la velocidad lateral, hacia el avion
	inc l			;4f1b
	ld (hl),b			;4f1c
	inc l			;4f1d
	inc l			;4f1e
	ld d,(ix+00bh)		;4f1f   ; +7 la columna, ocho pixeles a la derecha del bicho
	ld a,008h		;4f22
	add a,d			;4f24
	ld (hl),a			;4f25
	inc l			;4f26
	ld (hl),08ch		;4f27   ; +8 y +9: patron 0x8C y color 11
	inc l			;4f29
	ld (hl),00bh		;4f2a
	inc l			;4f2c
	ld a,(0e1b7h)		;4f2d   ; byte +10: la cuenta atras hasta el disparo
	ld (hl),a			;4f30
	inc l			;4f31
	ld (hl),00bh		;4f32   ; +11 marca viva la segunda pieza
	inc l			;4f34
	ld (hl),e			;4f35   ; +12 y +13: la fila y la columna de la segunda
	inc l			;4f36
	ld (hl),d			;4f37
	ld a,006h		;4f38   ; 0x06 es el estallido del bicho al partirse
	jp 0c82bh		;4f3a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
OBJETO_TIPO_19:		; Las dos piezas del bicho que persigue al avion
	ld de,0e182h		;4f3d   ; las dos piezas van a por la columna del avion
	push de			;4f40
	call PIEZA_QUE_PERSIGUE		;4f41
	pop de			;4f44
	call SEGUNDA_PIEZA		;4f45
	ld hl,(0e310h)		;4f48   ; con las dos piezas apagadas...
	xor a			;4f4b
	inc l			;4f4c
	inc l			;4f4d
	or (hl)			;4f4e   ; +2 la primera y +11 la segunda
	ld de,00009h		;4f4f
	add hl,de			;4f52
	or (hl)			;4f53
	ret nz			;4f54
	ld de,0fff5h		;4f55
	add hl,de			;4f58
	ld (hl),000h		;4f59   ; ...el hueco queda libre
	ld hl,0e194h		;4f5b   ; y un objeto vivo menos
	dec (hl)			;4f5e
	ret			;4f5f
PIEZA_QUE_PERSIGUE:		; Mueve la primera pieza hacia la columna del avion
	inc l			;4f60   ; +2 a cero: esta pieza ya no esta
	ld a,(hl)			;4f61
	and a			;4f62
	ret z			;4f63
	exx			;4f64
	ld b,a			;4f65   ; B prima se guarda si la pieza esta viva o explotando
	exx			;4f66
	inc l			;4f67   ; byte +3: la fila, que baja dos pixeles por fotograma
	inc (hl)			;4f68
	inc (hl)			;4f69
	ld a,(hl)			;4f6a
	cp 0c0h		;4f6b   ; pasada la fila 0xC0 la pieza se ha ido
	exx			;4f6d
	ld c,000h		;4f6e
	jr c,PIEZA_SENTIDO		;4f70
	ld c,001h		;4f72
PIEZA_SENTIDO:		; Diez pixeles hacia el avion, en el sentido que toque
	exx			;4f74
	inc l			;4f75   ; de +3 a +7: la columna
	inc l			;4f76
	inc l			;4f77
	inc l			;4f78
	ld a,(de)			;4f79   ; 0xE182 es la columna del avion
	ld bc,0000ah		;4f7a   ; diez pixeles hacia el avion, sea el lado que sea
	sub (hl)			;4f7d
	jr nc,PIEZA_SUMA		;4f7e
	ld bc,0fff6h		;4f80
PIEZA_SUMA:		; Suma el desvio a la posicion de 16 bits
	dec l			;4f83   ; de +7 a +4: la velocidad lateral acumulada
	dec l			;4f84
	dec l			;4f85
	ld a,c			;4f86
	add a,(hl)			;4f87
	ld (hl),a			;4f88
	ld c,a			;4f89
	inc l			;4f8a
	ld a,b			;4f8b
	adc a,(hl)			;4f8c
	ld b,(hl)			;4f8d
	add a,004h		;4f8e   ; la velocidad se queda entre -4 y 3
	cp 008h		;4f90
	jr nc,PIEZA_FILA		;4f92
	sub 004h		;4f94
	ld b,a			;4f96
	ld (hl),a			;4f97
PIEZA_FILA:		; Baja la fila y elige el patron segun donde este
	inc l			;4f98   ; bytes +6 y +7: la columna, en 16 bits
	ld a,c			;4f99
	add a,(hl)			;4f9a
	ld (hl),a			;4f9b
	inc l			;4f9c
	ld a,b			;4f9d
	adc a,(hl)			;4f9e
	ld (hl),a			;4f9f
	sub 008h		;4fa0   ; fuera de la franja de 8 a 0xB0 el color se pone a cero y la pieza no se ve
	inc l			;4fa2
	inc l			;4fa3
	cp 0a8h		;4fa4
	ld a,00bh		;4fa6
	jr c,PIEZA_GUARDA_PATRON		;4fa8
	xor a			;4faa
PIEZA_GUARDA_PATRON:		; Deja el patron de la pieza
	ld (hl),a			;4fab   ; byte +9: el color
	ex af,af'			;4fac
	dec l			;4fad
	dec l			;4fae
	exx			;4faf
	ld a,b			;4fb0
	exx			;4fb1
	cp 002h		;4fb2   ; el valor 2 en +2 quiere decir que le han dado
	jr nz,PIEZA_FIN		;4fb4
	ld a,l			;4fb6   ; otra vez el numero de hueco, para su cuenta de explosion
	ex de,hl			;4fb7
	rra			;4fb8
	rra			;4fb9
	rra			;4fba
	rra			;4fbb
	and 00fh		;4fbc
	ld hl,0e1c6h		;4fbe
	call SUMA_A_HL		;4fc1
	dec (hl)			;4fc4   ; agotada la cuenta, la pieza muere
	jr nz,PIEZA_MUERE		;4fc5
	exx			;4fc7
	ld c,001h		;4fc8   ; la marca de muerta viaja en C prima
	exx			;4fca
	ld (hl),001h		;4fcb
PIEZA_MUERE:		; La pieza esta explotando: patrones de explosion
	ld a,(hl)			;4fcd   ; la explosion cambia de dibujo a mitad de cuenta
	cp 008h		;4fce
	ld c,098h		;4fd0   ; patron 0x98 al final y 0xA0 al principio
	jr nc,PIEZA_EXPLOSION		;4fd2
	ld c,0a0h		;4fd4
PIEZA_EXPLOSION:		; Patron y color de la explosion
	ex de,hl			;4fd6   ; byte +8: el patron de la explosion
	inc l			;4fd7
	ld (hl),c			;4fd8
	inc l			;4fd9
	ex af,af'			;4fda   ; si la pieza estaba a la vista, la explosion va en blanco
	and a			;4fdb
	jr z,PIEZA_COLOR		;4fdc
	ld a,00fh		;4fde
PIEZA_COLOR:		; Color de la pieza que explota
	ld (hl),a			;4fe0
PIEZA_FIN:		; Si la pieza ha muerto, se apaga su ficha
	exx			;4fe1   ; C prima distinto de cero: la pieza ha muerto
	ld a,c			;4fe2
	exx			;4fe3
	and a			;4fe4
	ret z			;4fe5
	ld hl,(0e310h)		;4fe6
	inc l			;4fe9   ; +2 a cero: fuera
	inc l			;4fea
	ld (hl),000h		;4feb
	ld a,l			;4fed   ; el numero de hueco por ocho da su ficha de sprite
	and 0f0h		;4fee
	rra			;4ff0
	ld hl,0e0d4h		;4ff1
	call SUMA_A_HL		;4ff4
	ld (hl),0c3h		;4ff7   ; fila 0xC3: la ficha se va de la pantalla
	ret			;4ff9
SEGUNDA_PIEZA:		; La segunda pieza del bicho, que sigue a la primera
	ld hl,(0e310h)		;4ffa   ; la segunda pieza empieza en el byte +11
	ld a,00bh		;4ffd
	add a,l			;4fff
	ld l,a			;5000
	ld a,(hl)			;5001   ; +11 a cero: la segunda pieza ya no esta
	and a			;5002
	ret z			;5003
	exx			;5004
	ld c,000h		;5005   ; C prima marca la muerte y B prima si esta explotando
	ld b,a			;5007
	exx			;5008
	inc l			;5009   ; byte +12: la fila, dos pixeles por fotograma
	inc (hl)			;500a
	inc (hl)			;500b
	ld a,(hl)			;500c
	cp 0c0h		;500d   ; pasada la 0xC0 se ha ido por abajo
	jr c,SEGUNDA_MUEVE		;500f
	exx			;5011
	ld c,001h		;5012
	exx			;5014
SEGUNDA_MUEVE:		; Un pixel hacia la columna del avion, uno de cada dos
	inc l			;5015   ; byte +13: la columna
	ld a,(0e003h)		;5016   ; esta pieza solo se mueve de lado uno de cada dos fotogramas: es mas lenta que la primera
	rra			;5019
	jr c,SEGUNDA_MIRA_MUERTE		;501a
	ld a,(de)			;501c   ; un pixel hacia la columna del avion
	sub (hl)			;501d
	ld a,001h		;501e
	jr nc,SEGUNDA_APLICA		;5020
	ld a,0ffh		;5022
SEGUNDA_APLICA:		; Suma el pixel a la columna de la segunda pieza
	add a,(hl)			;5024
	ld (hl),a			;5025
SEGUNDA_MIRA_MUERTE:		; Si esta explotando, patrones de explosion
	exx			;5026
	ld a,b			;5027
	cp 002h		;5028   ; el valor 2 en +11 quiere decir que le han dado
	exx			;502a
	jr nz,SEGUNDA_FIN		;502b
	inc l			;502d
	ld a,l			;502e   ; el numero de hueco, para su cuenta de explosion
	ex de,hl			;502f
	rra			;5030
	rra			;5031
	rra			;5032
	rra			;5033
	and 00fh		;5034
	ld hl,0e1c6h		;5036
	call SUMA_A_HL		;5039
	dec (hl)			;503c   ; agotada la cuenta, muere
	jr nz,SEGUNDA_EXPLOSION		;503d
	exx			;503f
	ld c,001h		;5040
	exx			;5042
	ld (hl),001h		;5043
SEGUNDA_EXPLOSION:		; Patron de explosion segun la cuenta
	ld a,(hl)			;5045   ; patron 0x98 al final de la cuenta y 0xA0 al principio
	cp 008h		;5046
	ld c,098h		;5048
	jr nc,SEGUNDA_COLOR		;504a
	ld c,0a0h		;504c
SEGUNDA_COLOR:		; Patron y color de la explosion
	ex de,hl			;504e
	ld (hl),c			;504f   ; bytes +14 y +15: patron y color de la explosion
	inc l			;5050
	ld (hl),00fh		;5051
SEGUNDA_FIN:		; Al morir, apaga su ficha de sprite
	exx			;5053
	ld a,c			;5054   ; C prima distinto de cero: la pieza ha muerto
	and a			;5055
	ret z			;5056
	ld hl,(0e310h)		;5057
	ld de,0000bh		;505a
	add hl,de			;505d
	ld (hl),000h		;505e   ; +11 a cero: fuera
	ld a,l			;5060
	and 0f0h		;5061   ; el numero de hueco por ocho da su ficha, y esta va en la segunda (0xE0D8)
	rra			;5063
	ld hl,0e0d8h		;5064
	call SUMA_A_HL		;5067
	ld (hl),0c3h		;506a   ; fila 0xC3: fuera de la pantalla
	ret			;506c
OBJETO_TIPO_20:		; La explosion del bicho grande, que se apaga sola
	ld a,l			;506d   ; el numero de hueco da su cuenta de explosion
	exx			;506e
	rra			;506f
	rra			;5070
	rra			;5071
	rra			;5072
	and 00fh		;5073
	ld hl,0e1c6h		;5075
	call SUMA_A_HL		;5078
	dec (hl)			;507b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | agotada la cuenta, el hueco queda libre
	jp z,APAGA_HUECO		;507c
	ld a,(hl)			;507f
	exx			;5080
	dec l			;5081   ; byte +0: el tipo, que aqui elige la pareja de patrones
	ld c,(hl)			;5082
	ld de,00009h		;5083   ; de +0 a +9
	add hl,de			;5086
	cp 008h		;5087   ; a mitad de cuenta cambia el dibujo
	ld de,09894h		;5089   ; patrones 0x94 y 0x98...
	jr nc,EXPLOSION_PATRON		;508c
	ld de,0a09ch		;508e   ; ...o 0x9C y 0xA0
EXPLOSION_PATRON:		; Patrones de la explosion segun la cuenta
	ld a,c			;5091
	sub 010h		;5092   ; el tipo 16 lleva su propia pareja de patrones
	jr c,EXPLOSION_GUARDA		;5094
	ld de,0fcfch		;5096   ; 0xFC en las dos fichas...
	jr nz,EXPLOSION_GUARDA		;5099
	ld de,0a4fch		;509b   ; ...y 0xFC con 0xA4 para el tipo 17
EXPLOSION_GUARDA:		; Deja los dos patrones y sus colores
	ld a,003h		;509e   ; de +9 a +12
	add a,l			;50a0
	ld l,a			;50a1
	ld (hl),e			;50a2
	inc hl			;50a3
	ld (hl),006h		;50a4   ; color 6 la primera ficha y 15 la segunda
	inc hl			;50a6
	ld (hl),d			;50a7
	inc hl			;50a8
	ld (hl),00fh		;50a9
	ret			;50ab
SUBE_ESCENA:		; Suma uno (en BCD) al numero de escena y lo repinta
	push hl			;50ac   ; la escena es un byte BCD, asi que el daa detras de la suma
	push de			;50ad
	ld hl,0e051h		;50ae
	ld a,(hl)			;50b1
	add a,001h		;50b2
	daa			;50b4
	ld (hl),a			;50b5
	call PINTA_ESCENA		;50b6   ; y se repinta en el panel
	pop de			;50b9
	pop hl			;50ba
	ret			;50bb
PINTA_FONDO:		; Dibuja el fondo entero en la posicion actual
	ld de,(0e1b8h)		;50bc   ; dibuja el fondo entero sin mover la posicion
	ld a,e			;50c0
	jr DIVIDE_ENTRE_OCHO		;50c1

; ----------------------------------------------------------------------
; EL FONDO. Se redibuja entero una vez cada 16 fotogramas.
; ----------------------------------------------------------------------
PASO_DE_FONDO:		; Avanza la posicion en la fase y redibuja el fondo
	ld a,(0e140h)		;50c3   ; el fondo se congela mientras el gigante esta en pantalla
	and 003h		;50c6
	cp 002h		;50c8
	ret z			;50ca
	ld a,(0e003h)		;50cb   ; solo uno de cada 16 fotogramas
	and 00fh		;50ce
	ret nz			;50d0
	ld hl,0e1b9h		;50d1   ; 0xE1B8/B9 es la posicion en la fase
	ld d,(hl)			;50d4
	dec hl			;50d5
	ld e,(hl)			;50d6
	ld a,e			;50d7   ; al desbordar el byte bajo de la posicion, suma una escena
	inc a			;50d8
	call z,SUBE_ESCENA		;50d9
	inc de			;50dc   ; una fila mas de fase
	ex de,hl			;50dd
	ld bc,00780h		;50de   ; la fase mide 0x780 filas; al pasarse vuelve a cero y sube la dificultad
	and a			;50e1
	push hl			;50e2
	sbc hl,bc		;50e3
	pop hl			;50e5
	jr c,GUARDA_POSICION		;50e6
	ld hl,00000h		;50e8   ; pasado el final, vuelta a la fila cero
	ld a,(0e1d3h)		;50eb   ; y una vuelta mas de dificultad...
	inc a			;50ee
	cp 002h		;50ef   ; ...que topa en 2: de la tercera vuelta en adelante ya no sube
	jr c,VUELTA_A_LA_FASE		;50f1
	ld a,002h		;50f3
VUELTA_A_LA_FASE:		; La fase vuelve a empezar y sube la dificultad
	ld (0e1d3h),a		;50f5
	call SUBE_ESCENA		;50f8   ; la vuelta cuenta como escena nueva
GUARDA_POSICION:		; Deja la posicion y el desplazamiento fino
	ex de,hl			;50fb   ; posicion nueva
	ld (hl),e			;50fc
	inc hl			;50fd
	ld (hl),d			;50fe
	inc hl			;50ff
	ld a,(hl)			;5100   ; 0xE1BA es el desplazamiento fino: 0,2,4...14, o sea 2*(posicion y 7)
	add a,002h		;5101
	cp 010h		;5103   ; pasado el 14 vuelve a cero, que es cuando se cambia de tira
	jr c,GUARDA_FINO		;5105
	xor a			;5107
GUARDA_FINO:		; Deja el desplazamiento fino, de 0 a 14
	ld (hl),a			;5108
	dec hl			;5109
	ld d,(hl)			;510a   ; y ahora se recupera la posicion entera para partirla entre ocho
	dec hl			;510b
	ld a,(hl)			;510c
DIVIDE_ENTRE_OCHO:		; De la posicion saca el indice del mapa
	srl d		;510d   ; el indice del mapa es la posicion dividida entre ocho
	rra			;510f
	srl d		;5110
	rra			;5112
	srl d		;5113
	rra			;5115
	ld (0e1d1h),a		;5116   ; 0xE1D1 se queda el indice del mapa
	ld e,a			;5119
	ld hl,0518bh		;511a   ; cuatro codigos de tira, guardados de 0xE1BE hacia abajo
	add hl,de			;511d
	ld de,0e1beh		;511e   ; cuatro codigos, guardados de 0xE1BE hacia abajo
	ld (0e310h),de		;5121
	ld b,004h		;5125   ; con cuatro tiras sobran para llenar las 24 filas
COPIA_CODIGOS:		; Los cuatro codigos de tira, de 0xE1BE hacia abajo
	ld a,(hl)			;5127   ; el mapa se lee hacia delante y se guarda hacia atras
	ld (de),a			;5128
	inc hl			;5129
	dec de			;512a
	djnz COPIA_CODIGOS		;512b
	call SIGUIENTE_TIRA		;512d   ; la primera tira, la de mas abajo
	exx			;5130
	ld b,018h		;5131   ; 24 filas de pantalla
	exx			;5133
	ld a,(0e1bah)		;5134   ; el desplazamiento fino elige cual de las ocho copias de la tira se usa
	call LEE_PUNTERO		;5137
	ld hl,03ae1h		;513a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | empieza por la fila de ABAJO, 0x3AE1, y va subiendo
	ld a,(00007h)		;513d
	ld c,a			;5140
FILA_NUEVA:		; Prepara el VDP para escribir esta fila
	call prepara_escritura		;5141
TIRA_PASO:		; Un byte de mando del guion de la tira
	ld a,(de)			;5144   ; un byte de mando del guion de la tira
	inc de			;5145
	ld b,a			;5146
	and a			;5147
	jp p,TIRA_MIRA_FIN		;5148   ; sin el bit 7 es un cero (fin de fila) o una repeticion
	inc a			;514b   ; 0xFF acaba la tira
	jr z,CAMBIA_DE_TIRA		;514c
	res 7,b		;514e   ; y el resto es copiar (n y 0x7F) celdas tal cual
TIRA_COPIA:		; Copia B celdas tal cual
	ld a,(de)			;5150   ; las celdas van derechas al puerto
	out (c),a		;5151
	inc de			;5153
	djnz TIRA_COPIA		;5154
	jr TIRA_PASO		;5156
TIRA_MIRA_FIN:		; Un cero acaba la fila
	jr z,SUBE_UNA_FILA		;5158   ; el cero cierra la fila y sube una
	ld a,(de)			;515a
	inc de			;515b
TIRA_REPITE:		; Repite B veces la misma celda
	out (c),a		;515c   ; la misma celda B veces, con el nop de respiro del VDP
	nop			;515e
	djnz TIRA_REPITE		;515f
	jr TIRA_PASO		;5161
SUBE_UNA_FILA:		; Resta 0x20 a la direccion de VRAM: una fila mas arriba
	exx			;5163   ; 24 filas y para
	dec b			;5164
	ret z			;5165
	exx			;5166
	ld a,l			;5167   ; 0x20 es una fila; restarlo sube una
	sub 020h		;5168
	ld l,a			;516a
	jr nc,FILA_NUEVA		;516b
	dec h			;516d
	jr FILA_NUEVA		;516e
CAMBIA_DE_TIRA:		; Coge la siguiente tira del mapa, y eso cierra la fila
	push hl			;5170   ; cambiar de tira tambien cierra la fila
	call SIGUIENTE_TIRA		;5171
	ld e,(hl)			;5174   ; y arranca el guion de la tira nueva
	inc hl			;5175
	ld d,(hl)			;5176
	pop hl			;5177
	jr SUBE_UNA_FILA		;5178
SIGUIENTE_TIRA:		; Coge el siguiente codigo de tira y devuelve su subtabla
	ld hl,(0e310h)		;517a   ; 0xE310 lleva el puntero al codigo de tira que toca
	ld a,(hl)			;517d
	dec hl			;517e   ; y va bajando: los codigos se guardaron del reves
	ld (0e310h),hl		;517f
	add a,a			;5182   ; dos bytes por tipo de tira
	ld hl,0527fh		;5183   ; 0x527F son los veinte punteros, uno por tipo
	call LEE_PUNTERO		;5186   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;5189
	ret			;518a

; ----------------------------------------------------------------------
; DATOS mapa_de_la_fase: EL MAPA: 244 codigos de tira (0 a 19), uno por cada
;   ocho filas de la fase
;   0x518b..0x527f  (244 bytes)
DATA_mapa_de_la_fase:
	defb 011h,00dh,00ch,009h,009h,00ah,009h,009h,00ah,009h,00ah,009h,00ah,009h,009h,00ah	; 518b  ................
	defb 009h,00ah,009h,009h,00ah,009h,00ah,009h,009h,00ah,009h,00ah,009h,009h,00bh,003h	; 519b  ................
	defb 005h,004h,003h,005h,004h,003h,004h,005h,004h,003h,005h,004h,003h,005h,004h,003h	; 51ab  ................
	defb 004h,003h,005h,004h,003h,005h,004h,003h,004h,003h,005h,004h,003h,004h,005h,00eh	; 51bb  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,012h,011h,011h,011h,011h,011h	; 51cb  ................
	defb 00dh,00ch,009h,00ah,009h,009h,00ah,009h,00ah,009h,009h,00ah,009h,00ah,009h,009h	; 51db  ................
	defb 00ah,009h,00ah,009h,009h,00ah,009h,009h,00ah,009h,00ah,009h,009h,00ah,009h,00ah	; 51eb  ................
	defb 009h,009h,00ah,009h,00ah,009h,00bh,00fh,011h,011h,011h,011h,011h,011h,011h,011h	; 51fb  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,006h,007h,008h,007h,008h,007h,008h	; 520b  ................
	defb 007h,008h,007h,008h,007h,008h,007h,008h,007h,008h,007h,008h,007h,008h,010h,011h	; 521b  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; 522b  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; 523b  ................
	defb 000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 524b  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,002h,011h,011h	; 525b  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,013h,011h,011h,011h,011h,011h	; 526b  ................
	defb 011h,00dh,00ch,009h	; 527b

; ----------------------------------------------------------------------
; DATOS tabla_tipos_de_tira: Un puntero por tipo de tira (20), a su subtabla
;   de ocho variantes (con 40 bytes distintos del cartucho)
;   0x527f..0x52a7  (40 bytes)
DATA_tabla_tipos_de_tira:
	defb 0a7h,052h,0b7h,052h,0c7h,052h,0d7h,052h,0e7h,052h,0f7h,052h,007h,053h,017h,053h	; 527f  .R.R.R.R.R.R.S.S	DISCO: datos distintos del cartucho (datos tabla_tipos_de_tira) (desde 0x527F, 40 bytes)
	defb 027h,053h,037h,053h,047h,053h,057h,053h,067h,053h,077h,053h,087h,053h,097h,053h	; 528f  'S7SGSWSgSwS.S.S
	defb 0a7h,053h,0b7h,053h,0c7h,053h,0d7h,053h	; 529f  .S.S.S.S

; ----------------------------------------------------------------------
; DATOS subtablas_de_tira: Veinte subtablas de ocho punteros (las del
;   cartucho, 0x5A1B, con los punteros recolocados): la misma tira empezada 0
;   a 7 filas mas abajo
;   0x52a7..0x53e7  (320 bytes)
DATA_subtablas_de_tira:
	defb 0e7h,053h,0f5h,053h,000h,054h,013h,054h,024h,054h,03ch,054h,052h,054h,06bh,054h	; 52a7  .S.S.T.T$T<TRTkT
	defb 084h,054h,09dh,054h,0b6h,054h,0cfh,054h,0e8h,054h,001h,055h,01ah,055h,033h,055h	; 52b7  .T.T.T.T.T.U.U3U
	defb 04ch,055h,065h,055h,07eh,055h,097h,055h,0b0h,055h,0c9h,055h,0d6h,055h,0e0h,055h	; 52c7  LUeU~U.U.U.U.U.U
	defb 0e3h,055h,0f1h,055h,0ffh,055h,013h,056h,022h,056h,02fh,056h,03ch,056h,04dh,056h	; 52d7  .U.U.U.V"V/V<VMV
	defb 05eh,056h,06bh,056h,079h,056h,088h,056h,095h,056h,0a7h,056h,0b8h,056h,0c5h,056h	; 52e7  ^VkVyV.V.V.V.V.V
	defb 0d5h,056h,0e3h,056h,0f3h,056h,003h,057h,018h,057h,029h,057h,03ch,057h,04ch,057h	; 52f7  .V.V.V.W.W)W<WLW
	defb 05bh,057h,062h,057h,069h,057h,078h,057h,08bh,057h,098h,057h,0adh,057h,0bch,057h	; 5307  [WbWiWxW.W.W.W.W
	defb 0d1h,057h,0e3h,057h,0f8h,057h,004h,058h,015h,058h,025h,058h,031h,058h,03bh,058h	; 5317  .W.W.W.X.X%X1X.X
	defb 046h,058h,051h,058h,06ah,058h,07bh,058h,092h,058h,0a6h,058h,0bdh,058h,0cbh,058h	; 5327  FXQXjX{X.X.X.X.X
	defb 0ceh,058h,0dch,058h,0f5h,058h,00eh,059h,027h,059h,040h,059h,059h,059h,072h,059h	; 5337  .X.X.X.Y'Y@YYYrY
	defb 08bh,059h,09bh,059h,0b4h,059h,0cdh,059h,0e6h,059h,0ffh,059h,018h,05ah,031h,05ah	; 5347  .Y.Y.Y.Y.Y.Y.Z1Z
	defb 046h,05ah,051h,05ah,06ah,05ah,083h,05ah,099h,05ah,0b0h,05ah,0c9h,05ah,0deh,05ah	; 5357  FZQZjZ.Z.Z.Z.Z.Z
	defb 0e9h,05ah,0f0h,05ah,0f7h,05ah,0ffh,05ah,00ch,05bh,020h,05bh,035h,05bh,04bh,05bh	; 5367  .Z.Z.Z.Z.[ [5[K[
	defb 064h,05bh,06dh,05bh,078h,05bh,082h,05bh,08dh,05bh,09bh,05bh,0a8h,05bh,0b4h,05bh	; 5377  d[m[x[.[.[.[.[.[
	defb 0b9h,05bh,0cbh,05bh,0dbh,05bh,0efh,05bh,001h,05ch,016h,05ch,029h,05ch,033h,05ch	; 5387  .[.[.[.[.\.\)\3\
	defb 03bh,05ch,03eh,05ch,041h,05ch,044h,05ch,04fh,05ch,058h,05ch,065h,05ch,068h,05ch	; 5397  .\>\A\D\O\X\e\h\
	defb 06bh,05ch,072h,05ch,081h,05ch,088h,05ch,097h,05ch,0a0h,05ch,0adh,05ch,0b0h,05ch	; 53a7  k\r\.\.\.\.\.\.\
	defb 0b3h,05ch,0beh,05ch,0cch,05ch,0d7h,05ch,0e3h,05ch,0f0h,05ch,0fah,05ch,005h,05dh	; 53b7  .\.\.\.\.\.\.\.]
	defb 015h,05dh,022h,05dh,03bh,05dh,04eh,05dh,064h,05dh,07ch,05dh,08fh,05dh,0a0h,05dh	; 53c7  .]"].]N]d]|].].]
	defb 0b3h,05dh,0c7h,05dh,0e0h,05dh,0f9h,05dh,012h,05eh,02bh,05eh,044h,05eh,05dh,05eh	; 53d7  .].].].].^+^D^]^

; ----------------------------------------------------------------------
; DATOS guiones_de_tira: Los 160 guiones comprimidos del fondo: 0x00 acaba
;   fila, el bit 7 copia tal cual, de 1 a 0x7F repite, 0xFF acaba la tira
;   0x53e7..0x5e6c  (2693 bytes)
DATA_guiones_de_tira:
	defb 082h,00bh,04ch,004h,005h,083h,04ah,00bh,04ch,00dh,005h,001h,04ah,000h,00ch,00bh	; 53e7  ..L...J.L...J...
	defb 081h,04ch,005h,005h,081h,04ah,004h,00bh,000h,005h,00bh,083h,046h,00ch,048h,005h	; 53f7  .L...J......F.H.
	defb 00bh,084h,04ch,005h,005h,04ah,004h,00bh,082h,046h,00ch,000h,004h,00bh,086h,046h	; 5407  ..L..J...F.....F
	defb 00ch,043h,045h,00ch,048h,009h,00bh,084h,046h,00ch,044h,045h,000h,08eh,00bh,00bh	; 5417  .CE.H...F.DE....
	defb 046h,00ch,042h,041h,045h,040h,00ch,042h,041h,043h,00ch,048h,004h,00bh,085h,046h	; 5427  F.BAE@.BAC.H...F
	defb 00ch,045h,041h,042h,000h,08dh,00bh,00bh,00ch,044h,045h,043h,040h,044h,045h,041h	; 5437  .EAB.....DEC@DEA
	defb 044h,045h,041h,006h,00ch,084h,043h,041h,045h,041h,000h,097h,00bh,046h,00ch,045h	; 5447  DEA...CAEA...F.E
	defb 00ch,045h,042h,044h,045h,041h,045h,040h,00ch,040h,00ch,044h,043h,041h,00ch,040h	; 5457  .EBDEAE@.@.DCA.@
	defb 00ch,040h,042h,000h,097h,046h,00ch,042h,043h,044h,00ch,041h,040h,040h,045h,041h	; 5467  .@B..F.BCD.A@@EA
	defb 044h,045h,041h,041h,043h,040h,045h,041h,045h,041h,045h,041h,0ffh,097h,041h,043h	; 5477  DEAAC@EAEAEA..AC
	defb 041h,043h,045h,040h,043h,040h,045h,040h,00ch,040h,040h,045h,040h,042h,045h,040h	; 5487  ACE@C@E@.@@E@BE@
	defb 040h,045h,040h,042h,041h,000h,097h,00ch,044h,043h,040h,040h,041h,044h,043h,041h	; 5497  @E@BA...DC@@ADCA
	defb 041h,045h,041h,041h,044h,043h,044h,042h,044h,041h,043h,041h,044h,045h,000h,097h	; 54a7  AEAADCDBDACADE..
	defb 040h,045h,040h,041h,041h,044h,043h,045h,040h,041h,040h,042h,044h,043h,045h,044h	; 54b7  @E@AADCE@A@BDCED
	defb 00ch,042h,045h,041h,044h,045h,041h,000h,097h,041h,041h,040h,043h,042h,041h,045h	; 54c7  .BEADEA..AA@CBAE
	defb 00ch,041h,045h,041h,044h,043h,045h,042h,044h,045h,041h,043h,045h,041h,045h,042h	; 54d7  .AEADCEBDEACEAEB
	defb 000h,097h,040h,00ch,043h,041h,044h,045h,041h,045h,040h,041h,044h,045h,040h,041h	; 54e7  ..@.CADEAE@ADE@A
	defb 045h,041h,045h,040h,045h,041h,045h,041h,044h,000h,097h,045h,040h,045h,043h,044h	; 54f7  EAE@EAEAD..E@ECD
	defb 00ch,042h,045h,041h,044h,041h,045h,040h,042h,00ch,045h,041h,044h,041h,040h,040h	; 5507  .BEADAE@B.EADA@@
	defb 042h,042h,000h,097h,041h,045h,00ch,042h,044h,045h,041h,043h,045h,041h,045h,041h	; 5517  BB..AE.BDEACEAEA
	defb 045h,040h,00ch,040h,042h,041h,00ch,043h,041h,041h,040h,000h,097h,00ch,040h,041h	; 5527  E@.@BA.CAA@...@A
	defb 045h,041h,045h,040h,045h,041h,045h,040h,042h,041h,045h,045h,041h,041h,044h,045h	; 5537  EAE@EAE@BAEEAADE
	defb 044h,045h,041h,045h,0ffh,097h,00bh,047h,040h,041h,045h,041h,044h,041h,040h,040h	; 5547  DEAE...G@AEADA@@
	defb 045h,042h,044h,00ch,042h,045h,041h,042h,045h,044h,00ch,042h,045h,000h,097h,04bh	; 5557  EBD.BEABED.BE..K
	defb 00bh,00ch,040h,040h,042h,041h,00ch,043h,041h,045h,041h,044h,045h,041h,043h,040h	; 5567  ..@@BA.CAEADEAC@
	defb 045h,041h,044h,045h,041h,043h,000h,097h,005h,00bh,047h,00ch,040h,041h,044h,045h	; 5577  EADEAC....G.@ADE
	defb 044h,00ch,00ch,00ch,040h,045h,040h,045h,041h,041h,045h,041h,045h,040h,044h,000h	; 5587  D...@E@EAAEAE@D.
	defb 097h,005h,04bh,00bh,00bh,047h,00ch,00ch,00ch,049h,00bh,00bh,00bh,047h,00ch,044h	; 5597  ..K..G...I...G.D
	defb 041h,040h,042h,044h,045h,041h,043h,00ch,000h,097h,005h,005h,005h,04bh,00bh,00bh	; 55a7  A@BDEAC......K..
	defb 00bh,00bh,00bh,04dh,005h,005h,04bh,00bh,00bh,047h,00ch,00ch,040h,045h,043h,00ch	; 55b7  ...M..K..G..@EC.
	defb 049h,000h,00eh,005h,089h,04bh,00bh,00bh,047h,00ch,00ch,049h,00bh,00bh,000h,00fh	; 55c7  I....K..G..I....
	defb 005h,081h,04bh,005h,00bh,082h,04dh,005h,000h,017h,005h,0ffh,005h,009h,088h,04fh	; 55d7  ..K...M........O
	defb 008h,006h,060h,006h,006h,057h,008h,00ah,009h,000h,005h,009h,088h,008h,053h,006h	; 55e7  ..`..W........S.
	defb 056h,006h,057h,008h,051h,00ah,009h,000h,08ch,009h,009h,052h,009h,04fh,008h,006h	; 55f7  V.W.Q......R.O..
	defb 056h,006h,057h,008h,051h,005h,009h,081h,052h,005h,009h,000h,004h,009h,087h,008h	; 5607  V.W.Q...R.......
	defb 053h,05dh,05ah,006h,055h,051h,00bh,009h,081h,052h,000h,004h,009h,087h,008h,006h	; 5617  S]Z.UQ...R......
	defb 05eh,05ah,006h,055h,050h,00ch,009h,000h,004h,009h,087h,04eh,054h,05eh,059h,006h	; 5627  ^Z.UP......NT^Y.
	defb 061h,008h,00ch,009h,000h,005h,009h,087h,008h,006h,05eh,05ah,006h,061h,050h,004h	; 5637  a.........^Z.aP.
	defb 009h,081h,052h,006h,009h,000h,08dh,009h,009h,052h,009h,009h,04eh,054h,05ch,05ah	; 5647  ..R......R..NT\Z
	defb 006h,006h,061h,050h,00ah,009h,0ffh,006h,009h,087h,008h,006h,05eh,059h,006h,057h	; 5657  ..aP........^Y.W
	defb 008h,00ah,009h,000h,006h,009h,088h,04eh,054h,006h,05fh,059h,061h,008h,050h,009h	; 5667  .......NT._Ya.P.
	defb 009h,000h,005h,009h,089h,052h,009h,008h,054h,05eh,05eh,05ah,061h,008h,009h,009h	; 5677  .....R..T^^Za...
	defb 000h,007h,009h,087h,04eh,008h,006h,05eh,05ah,006h,055h,009h,009h,000h,007h,009h	; 5687  ....N..^Z.U.....
	defb 087h,04fh,053h,006h,060h,05ah,057h,051h,005h,009h,084h,052h,009h,009h,009h,000h	; 5697  .OS.`ZWQ...R....
	defb 08dh,009h,009h,009h,052h,009h,009h,04fh,008h,006h,056h,006h,057h,008h,00ah,009h	; 56a7  ....R..O..V.W...
	defb 000h,006h,009h,087h,008h,053h,006h,056h,006h,055h,051h,00ah,009h,000h,006h,009h	; 56b7  .....S.V.UQ.....
	defb 08ah,008h,006h,056h,006h,006h,061h,050h,009h,009h,052h,007h,009h,0ffh,005h,009h	; 56c7  ...V..aP..R.....
	defb 088h,04fh,053h,060h,05ah,006h,006h,057h,051h,00ah,009h,000h,08ch,009h,009h,009h	; 56d7  .OS`Z..WQ.......
	defb 04fh,008h,053h,060h,006h,006h,006h,057h,051h,00bh,009h,000h,08ch,009h,009h,04fh	; 56e7  O.S`...WQ......O
	defb 053h,006h,05dh,006h,006h,006h,006h,061h,050h,00bh,009h,000h,08ch,009h,009h,04eh	; 56f7  S.]....aP......N
	defb 054h,05eh,059h,006h,006h,006h,006h,006h,055h,007h,009h,084h,052h,009h,009h,009h	; 5707  T^Y.....U...R...
	defb 000h,08dh,009h,009h,009h,04eh,054h,05ch,059h,05bh,006h,006h,006h,061h,050h,00ah	; 5717  .....NT\Y[...aP.
	defb 009h,000h,004h,009h,08dh,008h,054h,05fh,05eh,05ah,006h,006h,006h,055h,009h,009h	; 5727  ......T_^Z...U..
	defb 009h,052h,006h,009h,000h,004h,009h,08ah,04eh,008h,054h,05dh,059h,006h,006h,006h	; 5737  .R......N.T]Y...
	defb 061h,050h,009h,009h,000h,005h,009h,089h,04eh,008h,006h,05ch,058h,006h,006h,057h	; 5747  aP......N..\X..W
	defb 051h,009h,009h,0ffh,012h,005h,081h,0a1h,004h,00ah,000h,00eh,005h,081h,0a1h,008h	; 5757  Q...............
	defb 00ah,000h,004h,00ah,081h,0a2h,007h,005h,081h,0a1h,004h,00ah,004h,06dh,002h,00ah	; 5767  .............m..
	defb 000h,006h,00ah,085h,0a2h,005h,005h,005h,0a1h,005h,00ah,087h,062h,071h,069h,069h	; 5777  ............bqii
	defb 070h,06eh,00ah,000h,081h,06fh,00fh,00ah,087h,062h,066h,071h,070h,065h,06eh,00ah	; 5787  pn...o...bfqpen.
	defb 000h,089h,00ah,00ah,06bh,00ah,00ah,06fh,00ah,00ah,06bh,007h,00ah,087h,062h,066h	; 5797  ....k..o..k...bf
	defb 064h,067h,065h,06eh,00ah,000h,00ah,00ah,081h,06fh,005h,00ah,087h,062h,064h,068h	; 57a7  dgen.....o...bdh
	defb 068h,067h,06eh,00ah,000h,08ch,06fh,00ah,06fh,00ah,00ah,06fh,00ah,06bh,00ah,00ah	; 57b7  hgn...o.o..o.k..
	defb 00ah,06bh,005h,00ah,004h,063h,082h,00ah,00ah,0ffh,08ah,00ah,00ah,00ah,06fh,00ah	; 57c7  .k...c........o.
	defb 00ah,00ah,06fh,00ah,06fh,004h,00ah,002h,06fh,007h,00ah,000h,005h,00ah,085h,06fh	; 57d7  ..o.o...o......o
	defb 00ah,00ah,00ah,06fh,004h,00ah,089h,06fh,00ah,00ah,00ah,06fh,00ah,00ah,00ah,06fh	; 57e7  ...o...o...o...o
	defb 000h,083h,00ah,00ah,06fh,005h,00ah,082h,06dh,06dh,00dh,00ah,000h,007h,00ah,084h	; 57f7  ....o...mm......
	defb 062h,071h,070h,06eh,005h,00ah,081h,06ch,004h,00ah,082h,06fh,00ah,000h,004h,00ah	; 5807  bqpn...l...o....
	defb 08ah,06fh,00ah,00ah,062h,064h,067h,06eh,00ah,00ah,06ch,009h,00ah,000h,008h,00ah	; 5817  .o..bdgn..l.....
	defb 082h,063h,063h,007h,00ah,081h,06ch,005h,00ah,000h,086h,00ah,06fh,00ah,00ah,00ah	; 5827  .cc...l.....o...
	defb 06fh,011h,00ah,000h,010h,00ah,087h,06ch,00ah,00ah,00ah,06fh,00ah,00ah,0ffh,002h	; 5837  o......l...o....
	defb 00ah,004h,06dh,006h,00ah,081h,06fh,00ah,00ah,000h,097h,00ah,062h,071h,069h,069h	; 5847  ..m...o.....bqii
	defb 070h,06eh,00ah,00ah,00ah,00ah,06fh,00ah,00ah,06ch,00ah,06fh,00ah,06fh,00ah,00ah	; 5857  pn....o..l.o.o..
	defb 06fh,00ah,000h,087h,00ah,062h,066h,071h,070h,065h,06eh,00bh,00ah,085h,06fh,00ah	; 5867  o....bfqpen...o.
	defb 00ah,00ah,06fh,000h,087h,00ah,062h,066h,064h,067h,065h,06eh,005h,00ah,08bh,06dh	; 5877  ..o...bfdgen...m
	defb 06dh,00ah,00ah,06ch,00ah,06ch,00ah,06fh,00ah,06fh,000h,090h,00ah,062h,064h,068h	; 5887  m..l.l.o.o...bdh
	defb 068h,067h,06eh,00ah,00ah,06fh,00ah,062h,071h,070h,06eh,06fh,007h,00ah,000h,002h	; 5897  hgn..o.bqpno....
	defb 00ah,004h,063h,091h,00ah,00ah,06fh,00ah,00ah,062h,064h,067h,06eh,00ah,06fh,00ah	; 58a7  ..c...o..bdgn.o.
	defb 00ah,06fh,00ah,06fh,00ah,000h,00ch,00ah,002h,063h,003h,00ah,086h,06fh,00ah,00ah	; 58b7  .o.o.....c...o..
	defb 06fh,00ah,06fh,000h,017h,00ah,0ffh,085h,005h,007h,088h,089h,086h,00eh,007h,084h	; 58c7  o.o.............
	defb 08eh,007h,007h,007h,000h,097h,086h,007h,088h,089h,086h,007h,087h,088h,089h,08ch	; 58d7  ................
	defb 089h,005h,089h,086h,089h,005h,007h,08dh,005h,088h,088h,089h,005h,000h,097h,007h	; 58e7  ................
	defb 007h,08eh,007h,007h,007h,087h,088h,089h,08ah,087h,087h,089h,005h,089h,086h,08fh	; 58f7  ................
	defb 08dh,08ch,08ch,08ch,087h,087h,000h,097h,089h,007h,086h,086h,087h,007h,005h,088h	; 5907  ................
	defb 089h,086h,08dh,086h,005h,086h,089h,005h,007h,086h,08ah,08ah,08ah,087h,086h,000h	; 5917  ................
	defb 097h,08dh,007h,086h,08ch,086h,007h,086h,087h,087h,087h,08dh,08dh,086h,08dh,08dh	; 5927  ................
	defb 005h,007h,086h,089h,086h,089h,005h,089h,000h,097h,005h,007h,08dh,08ah,086h,007h	; 5937  ................
	defb 088h,089h,086h,086h,005h,08dh,087h,087h,089h,086h,007h,005h,088h,088h,089h,005h	; 5947  ................
	defb 086h,000h,097h,087h,007h,088h,089h,086h,08fh,005h,088h,088h,089h,086h,087h,087h	; 5957  ................
	defb 087h,089h,005h,007h,086h,088h,088h,089h,086h,005h,000h,097h,08dh,007h,08dh,088h	; 5967  ................
	defb 089h,007h,086h,005h,088h,088h,089h,005h,086h,005h,086h,086h,007h,086h,089h,086h	; 5977  ................
	defb 086h,089h,086h,0ffh,085h,08dh,007h,08dh,088h,089h,007h,007h,081h,08eh,008h,007h	; 5987  ................
	defb 082h,08eh,007h,000h,097h,087h,007h,08ch,08ch,08ch,007h,082h,083h,089h,087h,08ch	; 5997  ................
	defb 086h,088h,089h,086h,007h,086h,087h,087h,087h,005h,087h,087h,000h,097h,087h,08fh	; 59a7  ................
	defb 08bh,08bh,08bh,007h,086h,082h,083h,089h,08ah,005h,088h,089h,086h,007h,086h,089h	; 59b7  ................
	defb 086h,08dh,08dh,005h,089h,000h,097h,005h,007h,08bh,08bh,08bh,007h,089h,086h,082h	; 59c7  ................
	defb 083h,089h,087h,087h,08dh,086h,007h,086h,086h,086h,005h,08dh,086h,089h,000h,097h	; 59d7  ................
	defb 086h,007h,08ah,08ah,08ah,007h,089h,005h,089h,082h,083h,086h,086h,08dh,086h,007h	; 59e7  ................
	defb 007h,007h,083h,086h,005h,08dh,005h,000h,097h,005h,007h,086h,08dh,086h,007h,086h	; 59f7  ................
	defb 089h,08dh,08dh,082h,007h,007h,083h,086h,007h,086h,089h,082h,083h,086h,088h,089h	; 5a07  ................
	defb 000h,097h,086h,007h,005h,08dh,086h,08fh,086h,089h,08dh,087h,087h,087h,086h,082h	; 5a17  ................
	defb 083h,08fh,086h,089h,08dh,007h,086h,088h,089h,000h,006h,007h,091h,005h,086h,086h	; 5a27  ................
	defb 087h,087h,08dh,08dh,086h,082h,007h,086h,087h,08dh,007h,08dh,087h,087h,0ffh,005h	; 5a37  ................
	defb 007h,081h,08eh,00ah,007h,081h,08eh,006h,007h,000h,097h,088h,089h,086h,086h,086h	; 5a47  ................
	defb 08dh,087h,007h,005h,086h,08dh,087h,089h,086h,007h,08dh,005h,089h,086h,08dh,084h	; 5a57  ................
	defb 085h,08dh,000h,097h,088h,088h,089h,087h,087h,08dh,08dh,007h,087h,087h,087h,086h	; 5a67  ................
	defb 086h,086h,007h,086h,087h,08dh,086h,084h,085h,08dh,08dh,000h,08ch,088h,088h,089h	; 5a77  ................
	defb 086h,08dh,086h,007h,007h,08dh,007h,007h,08eh,006h,007h,085h,084h,085h,08dh,087h	; 5a87  ................
	defb 087h,000h,082h,007h,08eh,005h,007h,090h,082h,083h,007h,08dh,089h,086h,007h,086h	; 5a97  ................
	defb 092h,005h,007h,08eh,007h,007h,007h,086h,000h,097h,007h,005h,092h,092h,092h,005h	; 5aa7  ................
	defb 007h,08dh,082h,007h,086h,089h,087h,007h,094h,009h,090h,092h,092h,092h,005h,007h	; 5ab7  ................
	defb 007h,000h,088h,092h,093h,009h,009h,009h,091h,007h,08eh,006h,007h,082h,094h,009h	; 5ac7  ................
	defb 004h,009h,083h,090h,092h,092h,000h,005h,009h,081h,090h,008h,092h,081h,093h,008h	; 5ad7  ................
	defb 009h,0ffh,00eh,00bh,081h,098h,008h,00bh,000h,00bh,00bh,081h,099h,00bh,00bh,000h	; 5ae7  ................
	defb 013h,00bh,084h,098h,00bh,00bh,00bh,000h,085h,095h,095h,096h,00bh,097h,009h,095h	; 5af7  ................
	defb 081h,096h,008h,00bh,000h,088h,007h,007h,005h,095h,005h,007h,007h,08eh,006h,007h	; 5b07  ................
	defb 081h,094h,005h,00bh,083h,097h,095h,095h,000h,081h,08dh,005h,007h,089h,086h,089h	; 5b17  ................
	defb 08dh,08dh,005h,086h,086h,007h,005h,005h,095h,083h,086h,007h,007h,000h,090h,086h	; 5b27  ................
	defb 007h,08dh,08dh,086h,08fh,086h,089h,08dh,087h,087h,087h,086h,007h,007h,08eh,006h	; 5b37  ................
	defb 007h,081h,089h,000h,097h,08dh,007h,087h,087h,087h,007h,005h,086h,086h,087h,087h	; 5b47  ................
	defb 08dh,08dh,007h,087h,087h,086h,08dh,08dh,086h,086h,087h,087h,0ffh,085h,005h,005h	; 5b57  ................
	defb 04ah,00bh,04ch,012h,005h,000h,087h,005h,04ah,00bh,00bh,00bh,00bh,04ch,010h,005h	; 5b67  J.L.....J....L..
	defb 000h,00ah,00bh,081h,04ch,00ah,005h,082h,04ah,00bh,000h,00ch,00bh,081h,04ch,007h	; 5b77  ....L...J.....L.
	defb 005h,083h,04ah,00bh,00bh,000h,083h,00bh,097h,096h,00bh,00bh,084h,04ch,005h,005h	; 5b87  ..J..........L..
	defb 04ah,005h,00bh,000h,089h,00bh,091h,08dh,096h,00bh,00bh,098h,00bh,099h,00eh,00bh	; 5b97  J...............
	defb 000h,088h,099h,090h,092h,093h,00bh,098h,00bh,099h,00fh,00bh,000h,004h,099h,013h	; 5ba7  ................
	defb 00bh,0ffh,006h,009h,088h,008h,053h,006h,060h,006h,060h,059h,09ch,004h,009h,081h	; 5bb7  ......S.`.`Y....
	defb 052h,004h,009h,000h,006h,009h,08ah,008h,006h,05eh,058h,057h,054h,060h,059h,09ch	; 5bc7  R........^XWT`Y.
	defb 009h,007h,009h,000h,006h,009h,08bh,008h,006h,05ch,058h,055h,008h,054h,05ch,05eh	; 5bd7  .........\XU.T\^
	defb 059h,09ch,004h,009h,082h,052h,009h,000h,006h,009h,08ch,04eh,054h,006h,05eh,061h	; 5be7  Y....R.....NT.^a
	defb 050h,04eh,008h,054h,05eh,059h,09ch,005h,009h,000h,004h,009h,08fh,052h,009h,009h	; 5bf7  PN.T^Y.......R..
	defb 04eh,054h,05dh,059h,051h,009h,009h,04eh,054h,060h,005h,09ah,004h,009h,000h,008h	; 5c07  NT]YQ..NT`......
	defb 009h,08fh,04eh,054h,060h,09ah,009h,052h,009h,09bh,005h,005h,005h,09ah,009h,009h	; 5c17  ..NT`..R........
	defb 009h,000h,006h,009h,081h,09bh,00eh,005h,082h,09ah,009h,000h,082h,009h,09bh,014h	; 5c27  ................
	defb 005h,081h,09ah,0ffh,017h,009h,000h,017h,009h,000h,017h,009h,000h,083h,009h,009h	; 5c37  ................
	defb 09eh,004h,005h,081h,09dh,00fh,009h,000h,081h,09eh,008h,005h,081h,09dh,00dh,009h	; 5c47  ................
	defb 000h,00ch,005h,081h,09dh,005h,009h,085h,09eh,005h,005h,09dh,009h,000h,017h,005h	; 5c57  ................
	defb 000h,017h,005h,0ffh,00eh,00ah,081h,06fh,008h,00ah,000h,082h,00ah,06fh,006h,00ah	; 5c67  .......o.....o..
	defb 081h,06fh,00ah,00ah,084h,06fh,00ah,00ah,00ah,000h,011h,00ah,081h,06fh,005h,00ah	; 5c77  .o...o.......o..
	defb 000h,083h,00ah,00ah,0a0h,004h,005h,081h,09fh,004h,00ah,081h,06fh,00ah,00ah,000h	; 5c87  ............o...
	defb 081h,0a0h,008h,005h,081h,09fh,00dh,00ah,000h,00ch,005h,081h,09fh,005h,00ah,085h	; 5c97  ................
	defb 0a0h,005h,005h,09fh,00ah,000h,017h,005h,000h,017h,005h,0ffh,006h,005h,081h,0a3h	; 5ca7  ................
	defb 007h,005h,081h,0a3h,008h,005h,000h,009h,005h,081h,0a3h,007h,005h,086h,0a3h,005h	; 5cb7  ................
	defb 005h,005h,0a3h,005h,000h,081h,0a3h,00bh,005h,081h,0a3h,009h,005h,081h,0a3h,000h	; 5cc7  ................
	defb 009h,005h,081h,0a3h,009h,005h,084h,0a3h,005h,005h,005h,000h,085h,0a3h,005h,005h	; 5cd7  ................
	defb 005h,0a3h,009h,005h,081h,0a3h,008h,005h,000h,00dh,005h,081h,0a3h,007h,005h,082h	; 5ce7  ................
	defb 0a3h,005h,000h,006h,005h,081h,0a3h,00bh,005h,081h,0a3h,004h,005h,000h,084h,005h	; 5cf7  ................
	defb 005h,005h,0a3h,007h,005h,085h,0a3h,005h,005h,005h,0a3h,007h,005h,0ffh,008h,005h	; 5d07  ................
	defb 087h,0b1h,0d9h,0d5h,0d6h,0d9h,0ech,0b4h,008h,005h,000h,097h,005h,005h,0a3h,005h	; 5d17  ................
	defb 005h,005h,005h,0b1h,0b6h,0c1h,0ddh,0deh,0c2h,0bdh,0ech,0b4h,005h,0a3h,005h,005h	; 5d27  ................
	defb 0a3h,005h,005h,000h,005h,005h,08bh,0a3h,005h,00fh,0b9h,0b2h,0e5h,0e6h,0b2h,0c0h	; 5d37  ................
	defb 0dah,004h,006h,005h,081h,0a3h,000h,081h,0a3h,006h,005h,090h,0d3h,0e0h,0bbh,0c7h	; 5d47  ................
	defb 0c8h,0e4h,0e1h,0d7h,004h,005h,005h,005h,0a3h,005h,005h,005h,000h,090h,005h,005h	; 5d57  ................
	defb 005h,0a3h,005h,005h,005h,0d4h,0dfh,0e3h,0c5h,0c6h,0c3h,0c4h,0d8h,004h,004h,005h	; 5d67  ................
	defb 083h,0a3h,005h,005h,000h,007h,005h,089h,00fh,0b8h,0b2h,0e2h,0bah,0b2h,0bfh,0dah	; 5d77  ................
	defb 004h,004h,005h,083h,0a3h,005h,005h,000h,005h,005h,08bh,0a3h,005h,0b0h,0b5h,0beh	; 5d87  ................
	defb 0dbh,0dch,0b7h,0bch,0ebh,0b3h,007h,005h,000h,08fh,005h,005h,0a3h,005h,005h,005h	; 5d97  ................
	defb 005h,005h,0b0h,00fh,0d1h,0d2h,00fh,0ebh,0b3h,008h,005h,0ffh,088h,005h,005h,0b6h	; 5da7  ................
	defb 0b7h,001h,0bfh,0c1h,0dah,008h,005h,087h,0b6h,0b7h,001h,0bfh,0c1h,0dah,005h,000h	; 5db7  ................
	defb 097h,005h,0b5h,0d1h,0d3h,001h,0d4h,0d2h,0c0h,0dch,005h,005h,0a3h,005h,0a3h,005h	; 5dc7  ................
	defb 0b5h,0d1h,0d3h,001h,0d4h,0d2h,0c0h,0dch,000h,097h,005h,0b3h,0cfh,0c6h,0b9h,0c7h	; 5dd7  ................
	defb 0d0h,0b4h,0d9h,0eah,0ebh,0ebh,0ebh,0eah,0e6h,0b3h,0cfh,0c6h,0b9h,0c7h,0d0h,0b4h	; 5de7  ................
	defb 0e8h,000h,097h,005h,001h,001h,0bah,0deh,0bbh,001h,001h,001h,0dfh,0e2h,0e9h,0e2h	; 5df7  ................
	defb 0e0h,001h,001h,001h,0bah,0deh,0bbh,001h,001h,004h,000h,097h,005h,0b2h,0cdh,0c4h	; 5e07  ................
	defb 0b8h,0c5h,0ceh,0beh,0d7h,0d6h,0d6h,0d6h,0d6h,0d6h,0d8h,0b2h,0cdh,0c4h,0b8h,0c5h	; 5e17  ................
	defb 0ceh,0beh,0e7h,000h,097h,005h,0b1h,0c9h,0cah,001h,0cbh,0cch,0bdh,0ddh,0a3h,005h	; 5e27  ................
	defb 005h,005h,005h,005h,0b1h,0c9h,0cah,001h,0cbh,0cch,0bdh,0ddh,000h,097h,005h,005h	; 5e37  ................
	defb 0b0h,0c2h,0c8h,0c3h,0bch,0dbh,005h,005h,005h,005h,005h,005h,005h,005h,0b0h,0c2h	; 5e47  ................
	defb 0c8h,0c3h,0bch,0dbh,005h,000h,083h,005h,005h,0a3h,007h,005h,085h,0a3h,005h,005h	; 5e57  ................
	defb 005h,0a3h,008h,005h,0ffh	; 5e67

; ======================================================================
; CODIGO 0x5e6c..0x617f  (787 bytes)
; ======================================================================


PASO_DISPAROS_MUEVE:		; Mueve los nueve disparos enemigos
	ld hl,0e270h		;5e6c   ; los nueve disparos enemigos viven en 0xE270, 16 bytes cada uno
	ld b,009h		;5e6f
DISPARO_PASO:		; Un disparo: suma su velocidad de 16 bits
	ld (0e310h),hl		;5e71
	ld a,(hl)			;5e74   ; byte +0 a cero: disparo apagado
	and a			;5e75
	jr z,DISPARO_SIGUIENTE		;5e76
	exx			;5e78
	ld bc,008a8h		;5e79   ; topes de la columna: de 8 a 0xB0
	cp 002h		;5e7c   ; el disparo de tipo 2 (el que sale de un objeto) usa una franja mas estrecha
	jr nz,DISPARO_TOPES		;5e7e
	ld bc,01490h		;5e80
DISPARO_TOPES:		; Los topes cambian si el disparo es del tipo 2
	exx			;5e83
	inc a			;5e84   ; el tipo 0xFF no se mueve solo: lo recoloca su objeto cada fotograma
	jr z,DISPARO_SIGUIENTE		;5e85
	inc l			;5e87   ; HL a las velocidades (+1) y DE a las posiciones (+5)
	ld e,l			;5e88
	ld d,h			;5e89
	inc e			;5e8a
	inc e			;5e8b
	inc e			;5e8c
	inc e			;5e8d
	ld a,(de)			;5e8e
	add a,(hl)			;5e8f   ; bytes +5/+6: la fila, en 16 bits
	ld (de),a			;5e90
	inc l			;5e91
	inc e			;5e92
	ld a,(de)			;5e93
	adc a,(hl)			;5e94
	ld (de),a			;5e95
	cp 0c0h		;5e96   ; pasada la fila 0xC0 el disparo se ha ido por abajo
	call nc,APAGA_DISPARO		;5e98
	inc l			;5e9b
	inc e			;5e9c
	ld a,(de)			;5e9d
	add a,(hl)			;5e9e   ; bytes +7/+8: la columna
	ld (de),a			;5e9f
	inc l			;5ea0
	inc de			;5ea1
	ld a,(de)			;5ea2
	adc a,(hl)			;5ea3
	ld (de),a			;5ea4
	exx			;5ea5
	sub b			;5ea6   ; fuera de la franja, se apaga
	cp c			;5ea7
	exx			;5ea8
	call nc,APAGA_DISPARO		;5ea9
DISPARO_SIGUIENTE:		; Salta al disparo siguiente
	ld hl,(0e310h)		;5eac
	ld de,00010h		;5eaf   ; 16 bytes por disparo
	add hl,de			;5eb2
	djnz DISPARO_PASO		;5eb3
	ret			;5eb5
APAGA_DISPARO:		; Vacia el disparo y apaga su ficha de sprite
	exx			;5eb6
	ld hl,(0e310h)		;5eb7
	ld (hl),000h		;5eba   ; byte +0 a cero: el hueco de disparo queda libre
	ld a,l			;5ebc   ; del hueco saca su ficha: 0xE10C es la ficha 23, la primera de los disparos
	sub 070h		;5ebd
	rra			;5ebf
	rra			;5ec0
	and 03ch		;5ec1
	ld hl,0e10ch		;5ec3
	call SUMA_A_HL		;5ec6
	ld (hl),0c3h		;5ec9   ; fila 0xC3: la ficha se va de la pantalla
	exx			;5ecb
	ret			;5ecc
PASO_DISPAROS:		; Un paso de los disparos enemigos
	ld hl,0e270h		;5ecd   ; los nueve disparos a sus nueve fichas
	ld de,0e10ch		;5ed0
	ld b,009h		;5ed3
DISPARO_A_SPRITES:		; Vuelca un disparo a su ficha
	ld a,(hl)			;5ed5   ; disparo apagado, ficha sin tocar
	and a			;5ed6
	jr z,DISPARO_VACIO		;5ed7
	ld a,006h		;5ed9   ; de +0 a +6: la fila
	add a,l			;5edb
	ld l,a			;5edc
	ld a,(hl)			;5edd
	ld (de),a			;5ede
	inc l			;5edf
	inc l			;5ee0
	inc de			;5ee1
	ld a,(hl)			;5ee2   ; +8 la columna, +9 el patron y +10 el color
	ld (de),a			;5ee3
	inc l			;5ee4
	inc de			;5ee5
	ld a,(hl)			;5ee6
	ld (de),a			;5ee7
	inc l			;5ee8
	inc de			;5ee9
	ld a,(hl)			;5eea
	ld (de),a			;5eeb
	inc de			;5eec
	ld a,006h		;5eed   ; seis bytes hasta el +0 del disparo siguiente
DISPARO_AVANZA:		; Suma A a L para pasar al disparo siguiente
	add a,l			;5eef
	ld l,a			;5ef0
	djnz DISPARO_A_SPRITES		;5ef1
	ret			;5ef3
DISPARO_VACIO:		; Salta cuatro bytes de ficha y pasa al siguiente
	inc de			;5ef4   ; el hueco vacio se salta, pero la ficha se deja como estaba
	inc de			;5ef5
	inc de			;5ef6
	inc de			;5ef7
	ld a,010h		;5ef8   ; y son 16 bytes de salto, no 6
	jr DISPARO_AVANZA		;5efa
REPARTE_CADA_60:		; Cada 60 fotogramas reparte un disparo mas
	ld hl,0e1c1h		;5efc   ; 0xE1C1 cuenta los 60 fotogramas
	dec (hl)			;5eff
	ret nz			;5f00
	ld (hl),03ch		;5f01   ; y se recarga con 0x3C
	exx			;5f03
	ld hl,0e1d2h		;5f04   ; 0xE1D2 sube uno cada vez
	inc (hl)			;5f07
REPARTE_CHOQUES:		; Recorre los huecos buscando quien puede disparar
	ld a,(hl)			;5f08
	cp 013h		;5f09   ; pasado el 19 ya no se reparte nada
	ret nc			;5f0b
	rra			;5f0c   ; el bit 0 decide entre las dos parejas de topes
	ld bc,0fe00h		;5f0d
	jr c,$+4		;5f10   ; el jr c cae en el ultimo byte del ld bc de 0x5F12, que se ejecuta como un inc bc: BC queda en 0xFE01 en vez de 0xFE00
	ld bc,00300h		;5f12
	exx			;5f15
	ld hl,0e200h		;5f16   ; los siete huecos de objeto
	ld b,007h		;5f19
REPARTE_HUECO:		; Mira si este hueco puede soltar el disparo
	push bc			;5f1b
	ld a,(hl)			;5f1c   ; hueco vacio, nada que soltar
	and a			;5f1d
	ld (0e310h),hl		;5f1e
	call nz,SUELTA_DISPARO		;5f21
	ld hl,(0e310h)		;5f24
	ld de,00010h		;5f27   ; 16 bytes al siguiente
	add hl,de			;5f2a
	pop bc			;5f2b
	djnz REPARTE_HUECO		;5f2c
	ret			;5f2e
SUELTA_DISPARO:		; Monta un disparo enemigo desde este hueco
	inc hl			;5f2f   ; byte +1: la rutina
	ld de,00800h		;5f30   ; 0x0800 es hacia abajo...
	ld a,(hl)			;5f33
	cp 00bh		;5f34
	jr nz,DISPARO_DESDE		;5f36
	ld de,0f800h		;5f38   ; ...y la rutina 0x0B dispara hacia arriba
DISPARO_DESDE:		; Coge la posicion del hueco que dispara
	ld a,008h		;5f3b   ; de +1 a +9: la fila
	add a,l			;5f3d
	ld l,a			;5f3e
	ld c,(hl)			;5f3f
	inc hl			;5f40
	inc hl			;5f41
	ld b,(hl)			;5f42   ; y +11 la columna
	ld a,l			;5f43   ; el numero de hueco elige el hueco de disparo: el mismo numero
	and 0f0h		;5f44
	ld hl,0e270h		;5f46
	add a,l			;5f49
	ld l,a			;5f4a
	ld (hl),002h		;5f4b   ; byte +0 a 2: disparo salido de un objeto
	inc hl			;5f4d
	exx			;5f4e
	ld a,c			;5f4f
	exx			;5f50
	ld (hl),a			;5f51   ; bytes +1/+2: velocidad de fila, la que traia en BC prima
	inc hl			;5f52
	exx			;5f53
	ld a,b			;5f54
	exx			;5f55
	ld (hl),a			;5f56
	inc hl			;5f57
	ld (hl),e			;5f58   ; bytes +3/+4: velocidad de columna
	inc hl			;5f59
	ld (hl),d			;5f5a
	inc hl			;5f5b
	inc hl			;5f5c
	ld (hl),c			;5f5d   ; byte +6: la fila de salida
	inc hl			;5f5e
	inc hl			;5f5f
	ld (hl),b			;5f60   ; byte +8: la columna
	inc hl			;5f61
	ld (hl),088h		;5f62   ; patron 0x88 y color 15, que es el disparo enemigo
	inc hl			;5f64
	ld (hl),00fh		;5f65
	ret			;5f67
REPONE_CUENTA:		; Repone la cuenta atras del hueco
	ld de,(0e310h)		;5f68   ; byte +0: el tipo del hueco
	ld a,(de)			;5f6c
	cp 012h		;5f6d   ; los tipos por debajo de 0x12 miran su tanda
	jr c,BUSCA_EN_LA_TANDA		;5f6f
	ld a,(0e1d6h)		;5f71   ; el gigante 1 dispara mas despacio (0x20) que el 2 (0x18)
	dec a			;5f74
	ld b,020h		;5f75
	jr z,CUENTA_POR_DIFICULTAD		;5f77
	ld b,018h		;5f79
CUENTA_POR_DIFICULTAD:		; La cuenta baja con la dificultad de 0xE1D3
	ld a,(0e1d3h)		;5f7b   ; la dificultad acorta la cuenta: dos fotogramas menos por vuelta
	add a,a			;5f7e
	sub b			;5f7f
	neg		;5f80   ; la cuenta que queda es 0x20 (o 0x18) menos el doble de la dificultad
	ld (hl),a			;5f82
	ret			;5f83
BUSCA_EN_LA_TANDA:		; Busca el tipo del hueco entre las dos tandas
	ex de,hl			;5f84   ; 0xE321 son las dos tandas de la oleada, seis bytes cada una
	ld hl,0e321h		;5f85
	ld b,002h		;5f88
TANDA_PASO:		; Compara con la tanda y salta seis bytes a la siguiente
	cp (hl)			;5f8a   ; si el tipo esta en la tanda, coge la espera siguiente de su secuencia
	jr z,SIGUIENTE_DE_LA_LISTA		;5f8b
	ex af,af'			;5f8d
	ld a,006h		;5f8e   ; seis bytes a la otra tanda
	add a,l			;5f90
	ld l,a			;5f91
	ex af,af'			;5f92
	djnz TANDA_PASO		;5f93
	xor a			;5f95   ; fuera de las dos tandas, la cuenta se queda a cero y este hueco no vuelve a disparar
	ex de,hl			;5f96
	ld (hl),a			;5f97
	ret			;5f98
SIGUIENTE_DE_LA_LISTA:		; Avanza dentro de una secuencia; con 0xFF vuelve al principio
	push de			;5f99
	ld a,004h		;5f9a   ; byte +4 de la tanda: la secuencia de esperas entre disparos
	add a,l			;5f9c
	ld l,a			;5f9d
	ld a,(0e1d3h)		;5f9e   ; la dificultad corre la secuencia
	add a,(hl)			;5fa1
	add a,a			;5fa2
	ld de,067fdh		;5fa3   ; 0x67FD es la tabla de secuencias
	push hl			;5fa6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;5fa7
	call LEE_PUNTERO		;5fa8
	pop hl			;5fab
	inc l			;5fac   ; y el +5 es el paso dentro de ella
	ld a,(hl)			;5fad
	ex de,hl			;5fae
	ld c,(hl)			;5faf
	call SUMA_A_HL		;5fb0   ; avanza un paso
	ld a,(hl)			;5fb3
	ex de,hl			;5fb4
	cp 0ffh		;5fb5   ; 0xFF acaba la secuencia y la devuelve al principio
	jr nz,GUARDA_DE_LA_LISTA		;5fb7
	ld a,c			;5fb9
	ld (hl),000h		;5fba
GUARDA_DE_LA_LISTA:		; Deja el enemigo que toca en el hueco
	pop hl			;5fbc
	ld (hl),a			;5fbd
	ret			;5fbe
RECORRE_GIGANTE:		; Recorre las piezas del gigante buscando disparo
	ld b,004h		;5fbf   ; el gigante 1 lleva cuatro piezas...
	ld a,(0e1d6h)		;5fc1
	dec a			;5fc4
	jr z,PIEZAS_DEL_GIGANTE		;5fc5
	ld b,002h		;5fc7   ; ...y el 2 solo dos
PIEZAS_DEL_GIGANTE:		; Cuatro piezas o dos, segun cual sea el gigante
	ld hl,0e150h		;5fc9   ; las piezas del gigante son 0xE150, ocho bytes cada una
	ld de,00008h		;5fcc
	jr HUECO_DISPARA		;5fcf
RECORRE_HUECOS_DISPARO:		; Recorre los siete huecos buscando quien dispara
	ld b,007h		;5fd1   ; los siete huecos de objeto, de 16 bytes
	ld de,00010h		;5fd3
	ld hl,0e200h		;5fd6
HUECO_DISPARA:		; Mira la cuenta atras de disparo de este hueco
	ld (0e310h),hl		;5fd9   ; 0xE310 lleva el hueco y 0xE318 su tipo
	ld a,(hl)			;5fdc
	ld (0e318h),a		;5fdd
	and a			;5fe0   ; hueco vacio, nada que disparar
	jr z,HUECO_DISPARO_SIGUIENTE		;5fe1
	cp 010h		;5fe3   ; los tipos 0x10 y 0x11 no disparan
	jr z,HUECO_DISPARO_SIGUIENTE		;5fe5
	cp 011h		;5fe7
	jr z,HUECO_DISPARO_SIGUIENTE		;5fe9
	cp 00bh		;5feb   ; la cuenta esta en +3 de normal...
	ld c,003h		;5fed
	jr nz,CUENTA_TIPO_ALTO		;5fef
	ld c,00ah		;5ff1   ; ...en +10 para el tipo 0x0B...
CUENTA_TIPO_ALTO:		; Los tipos de 0x12 en adelante llevan la cuenta en mas uno
	cp 012h		;5ff3   ; ...y en +1 de los tipos 0x12 en adelante
	jr c,MIRA_LA_CUENTA		;5ff5
	ld c,001h		;5ff7
MIRA_LA_CUENTA:		; Baja la cuenta atras; al llegar a cero, dispara
	ld a,c			;5ff9   ; el byte de la cuenta
	add a,l			;5ffa
	ld l,a			;5ffb
	ld a,(hl)			;5ffc
	and a			;5ffd   ; con la cuenta a cero este hueco ya no dispara
	jr z,HUECO_DISPARO_SIGUIENTE		;5ffe
	dec (hl)			;6000   ; al llegar a cero, suelta el disparo
	jr z,PREPARA_DISPARO		;6001
HUECO_DISPARO_SIGUIENTE:		; Salta al hueco siguiente
	ld hl,(0e310h)		;6003
	add hl,de			;6006   ; el salto ya viene en DE: 16 para los huecos y 8 para las piezas del gigante
	djnz HUECO_DISPARA		;6007
	ret			;6009
PREPARA_DISPARO:		; Calcula el octante del avion respecto del que dispara
	call REPONE_CUENTA		;600a   ; recarga la cuenta para el proximo disparo
	call ORIGEN_DEL_DISPARO		;600d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | mira de que punto sale el disparo
	ld a,e			;6010
	sub 009h		;6011   ; fuera de la franja de filas 9 a 0xA8 no se dispara
	cp 09fh		;6013
	ret nc			;6015
	ld hl,00000h		;6016   ; 0xE316 y 0xE317 son los signos de la fila y de la columna
	ld (0e316h),hl		;6019
	ld hl,(0e181h)		;601c   ; la posicion del avion
	ld a,l			;601f
	sub e			;6020   ; diferencia de filas...
	jr nc,DISTANCIA_FILA		;6021
	neg		;6023   ; ...y si el avion esta mas arriba, se le da la vuelta y se marca el signo
	ld c,a			;6025
	ld a,001h		;6026
	ld (0e316h),a		;6028
	ld a,c			;602b
DISTANCIA_FILA:		; De la diferencia de filas saca tres bits
	rra			;602c   ; los cinco rra dejan la distancia partida por 32: tres bits
	rra			;602d
	rra			;602e
	rra			;602f
	rra			;6030
	and 007h		;6031
	ld b,a			;6033
	ld a,h			;6034   ; lo mismo con las columnas
	sub d			;6035
	jr nc,DISTANCIA_COLUMNA		;6036
	neg		;6038
	ld e,a			;603a
	ld a,001h		;603b
	ld (0e317h),a		;603d
	ld a,e			;6040
DISTANCIA_COLUMNA:		; De la diferencia de columnas, otros tres
	rra			;6041
	rra			;6042
	rra			;6043
	rra			;6044
	rra			;6045
	and 007h		;6046
	ld c,a			;6048
	ld hl,0e270h		;6049   ; los nueve disparos
	ld e,009h		;604c
	ld a,(0e321h)		;604e   ; en la oleada 0x0A solo se pueden usar cinco de los nueve
	ld hl,0e270h		;6051
	cp 00ah		;6054
	jr nz,BUSCA_DISPARO_LIBRE		;6056
	ld e,005h		;6058
BUSCA_DISPARO_LIBRE:		; Busca un disparo libre entre los nueve de 0xE270
	ld a,(hl)			;605a   ; disparo libre es el que tiene el tipo a cero
	and a			;605b
	jr z,ELIGE_DIRECCION		;605c
	ld a,010h		;605e   ; 16 bytes al siguiente
	add a,l			;6060
	ld l,a			;6061
	dec e			;6062
	jr nz,BUSCA_DISPARO_LIBRE		;6063
	ret			;6065
ELIGE_DIRECCION:		; Elige la direccion del disparo enemigo hacia el avion
	ld (0e314h),hl		;6066   ; 0xE314 se queda el disparo elegido
	ld a,b			;6069   ; seis columnas por fila en la tabla de 0x617F
	add a,a			;606a
	add a,a			;606b
	add a,b			;606c
	add a,b			;606d
	add a,c			;606e
	ld de,0617fh		;606f   ; la tabla dice que direccion tomar segun el octante
	call SUMA_A_DE		;6072   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;6075
	cp 009h		;6076   ; 0xFF (o cualquiera de 9 en adelante) es que desde ahi no se dispara
	ret nc			;6078
	ld c,a			;6079
	ld a,r		;607a   ; toma tres bits del registro R para desviar la punteria
	and 003h		;607c
	rra			;607e
	jr nc,SUMA_DESVIO		;607f
	ld a,001h		;6081   ; tras el rra de arriba el acarreo esta siempre puesto, asi que el jr nc nunca salta y el ld a,0xFF se ejecuta siempre
	rra			;6083
	jr nc,$+3		;6084
	ld a,0ffh		;6086
SUMA_DESVIO:		; Suma el desvio de la punteria a la direccion elegida
	add a,c			;6088   ; el desvio se suma a la direccion...
	cp 009h		;6089   ; ...y si se sale de las nueve, se queda la de la tabla
	jr c,MONTA_DISPARO		;608b
	ld a,c			;608d
MONTA_DISPARO:		; Coge la direccion de la tabla de senos y arma el disparo
	ld hl,061a3h		;608e   ; la tabla de direcciones de 0x61A3
	add a,a			;6091   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | cuatro bytes por direccion: dos velocidades de 16 bits
	add a,a			;6092
	call LEE_PUNTERO		;6093
	inc hl			;6096
	ld c,(hl)			;6097   ; la segunda palabra es la velocidad de columna
	inc hl			;6098
	ld b,(hl)			;6099
	ld a,(0e316h)		;609a   ; con el signo puesto, la fila va hacia arriba
	and a			;609d
	call nz,NIEGA_DE		;609e
	ld a,(0e318h)		;60a1   ; los tipos 0x12 en adelante caen medio pixel mas por fotograma
	cp 012h		;60a4
	jr c,GUARDA_DISPARO		;60a6
	ld hl,00080h		;60a8
	add hl,de			;60ab
	ex de,hl			;60ac
GUARDA_DISPARO:		; Rellena el hueco de disparo con posicion y velocidad
	ld hl,(0e314h)		;60ad
	ld (hl),001h		;60b0   ; byte +0 a 1: disparo normal
	inc hl			;60b2
	ld (hl),e			;60b3   ; bytes +1/+2: la velocidad de fila
	inc hl			;60b4
	ld (hl),d			;60b5
	inc hl			;60b6
	ld e,c			;60b7
	ld d,b			;60b8
	ld a,(0e317h)		;60b9   ; y el signo de la columna
	and a			;60bc
	call nz,NIEGA_DE		;60bd
	ld (hl),e			;60c0   ; bytes +3/+4: la velocidad de columna
	inc hl			;60c1
	ld (hl),d			;60c2
	inc hl			;60c3
	inc hl			;60c4
	ld de,(0e312h)		;60c5   ; 0xE312 trae el punto de salida
	ld a,e			;60c9
	ld (hl),a			;60ca   ; byte +6 la fila y +8 la columna
	inc hl			;60cb
	inc hl			;60cc
	ld (hl),d			;60cd
	inc hl			;60ce
	ld (hl),088h		;60cf   ; patron 0x88 y color 15
	inc hl			;60d1
	ld (hl),00fh		;60d2
	ld a,(0e318h)		;60d4   ; los tipos 5 y 9 avisan al disparar
	cp 005h		;60d7
	jr z,SUENA_DISPARO		;60d9
	cp 009h		;60db
	ret nz			;60dd
SUENA_DISPARO:		; Los tipos 5 y 9 disparan con sonido propio
	ld a,089h		;60de   ; 0x89 es ese aviso
	jp 0c82bh		;60e0   ; DISCO: al gancho (pide_1) en vez de `jp PIDE_SONIDO`
NIEGA_DE:		; DE pasa a valer menos DE, para disparar hacia el otro lado
	ld a,e			;60e3   ; el complemento a dos, byte a byte
	cpl			;60e4
	ld e,a			;60e5
	ld a,d			;60e6
	cpl			;60e7
	ld d,a			;60e8
	inc de			;60e9
	ret			;60ea
ORIGEN_POR_TABLA:		; Origen del disparo leido de la plantilla del hueco
	ld a,004h		;60eb   ; la plantilla del hueco lleva el desvio del origen en +4/+5
	call LEE_PUNTERO		;60ed
	jr GUARDA_ORIGEN		;60f0
ORIGEN_DEL_DISPARO:		; De donde sale el disparo, segun el tipo del hueco
	ld hl,(0e310h)		;60f2   ; byte +0: el tipo del hueco
	ld a,(hl)			;60f5
	ld c,000h		;60f6
	cp 009h		;60f8   ; los tipos 9, 10 y 11 tienen su propia manera de elegir el punto
	jr z,ORIGEN_TIPO_9		;60fa
	cp 00ah		;60fc
	jr z,ORIGEN_TIPO_10		;60fe
	cp 00bh		;6100
	jr z,ORIGEN_TIPO_11		;6102
	cp 012h		;6104   ; y los de 0x12 en adelante lo sacan de su plantilla
	jr nc,ORIGEN_POR_TABLA		;6106
	cp 006h		;6108   ; el tipo 6 mide el doble de ancho: el disparo sale ocho pixeles a la derecha
	jr nz,ORIGEN_NORMAL		;610a
	ld c,008h		;610c
ORIGEN_NORMAL:		; El caso general: la fila y la columna del hueco
	ld de,00009h		;610e   ; de +0 a +9: la fila
	add hl,de			;6111
	ld e,(hl)			;6112
	inc hl			;6113
	inc hl			;6114
	ld a,(hl)			;6115   ; y +11 la columna
	add a,c			;6116
	ld d,a			;6117
GUARDA_ORIGEN:		; Deja el origen en 0xE312
	ld (0e312h),de		;6118   ; 0xE312 se queda el punto de salida
	ret			;611c
ORIGEN_TIPO_9:		; El tipo 9 solo dispara con el patron 0x74
	call ORIGEN_NORMAL		;611d   ; el punto sale igual que en el caso general...
	inc hl			;6120
	ld a,(hl)			;6121   ; ...pero el tipo 9 solo dispara con el patron 0x74
	cp 074h		;6122
	ret z			;6124
	pop hl			;6125   ; con cualquier otro patron se tira el retorno y no se dispara
	ret			;6126
ORIGEN_TIPO_10:		; El tipo 10 dispara desde una pieza o desde la otra
	inc l			;6127   ; byte +2: que piezas del tipo 10 siguen vivas
	inc l			;6128
	ld a,(hl)			;6129
	dec l			;612a
	dec l			;612b
	and 003h		;612c
	cp 003h		;612e   ; con las dos vivas, el registro R elige
	jr z,ORIGEN_AL_AZAR		;6130
	rra			;6132   ; bit 0: solo la primera
	jr c,ORIGEN_NORMAL		;6133
	rra			;6135   ; bit 1: solo la segunda
	jr c,ORIGEN_MAS_64		;6136
	pop hl			;6138   ; sin ninguna viva, se tira el retorno
	ret			;6139
ORIGEN_MAS_64:		; La segunda pieza esta 0x40 pixeles mas abajo
	call ORIGEN_NORMAL		;613a
	ld a,040h		;613d   ; la segunda pieza va 0x40 pixeles a la derecha
	add a,d			;613f
	ld d,a			;6140
	jr GUARDA_ORIGEN		;6141
ORIGEN_AL_AZAR:		; Con las dos piezas vivas, elige una con el registro R
	ld a,r		;6143   ; el bit 0 de R elige pieza
	rra			;6145
	jr c,ORIGEN_MAS_64		;6146
	jr ORIGEN_NORMAL		;6148
ORIGEN_TIPO_11:		; El tipo 11 dispara desde una de las dos piezas del 0x13
	ld hl,(0e310h)		;614a   ; byte +1: la rutina
	inc l			;614d
	ld a,(hl)			;614e
	dec l			;614f
	cp 013h		;6150   ; si aun no se ha partido en dos, el caso general
	jr nz,ORIGEN_NORMAL		;6152
	ld a,r		;6154   ; el bit 0 de R elige cual de las dos piezas dispara
	rra			;6156
	jr c,ORIGEN_TIPO_11_B		;6157
	ld de,0000bh		;6159   ; byte +11: la segunda pieza, con su fila y su columna
	add hl,de			;615c
	ld a,(hl)			;615d
	inc l			;615e
	ld e,(hl)			;615f
	inc l			;6160
	ld d,(hl)			;6161
	cp 001h		;6162   ; y solo dispara si esta viva
	jr z,GUARDA_ORIGEN		;6164
	pop de			;6166   ; si no, se tira el retorno
	ret			;6167
ORIGEN_TIPO_11_B:		; La otra pieza del tipo 0x13
	inc l			;6168   ; byte +2: la primera pieza
	inc l			;6169
	ld a,(hl)			;616a
	inc l			;616b
	ld e,(hl)			;616c
	inc l			;616d
	inc l			;616e
	inc l			;616f
	inc l			;6170
	ld d,(hl)			;6171
	cp 001h		;6172   ; tambien tiene que estar viva
	jr z,GUARDA_ORIGEN		;6174
	pop de			;6176
	ret			;6177
LEE_PUNTERO:		; DE = la palabra que hay en HL + A
	call SUMA_A_HL		;6178
	ld e,(hl)			;617b
	inc hl			;617c
	ld d,(hl)			;617d
	ret			;617e

; ----------------------------------------------------------------------
; DATOS tabla_direccion_disparo: Seis por seis: que direccion toma el disparo
;   segun donde este el avion (0xFF = no dispara)
;   0x617f..0x61a3  (36 bytes)
DATA_tabla_direccion_disparo:
	defb 0ffh,0ffh,000h,000h,000h,000h	; 617f
	defb 0ffh,004h,003h,002h,002h,001h	; 6185
	defb 008h,005h,004h,004h,003h,003h	; 618b
	defb 008h,006h,005h,004h,003h,003h	; 6191
	defb 008h,006h,005h,005h,004h,004h	; 6197
	defb 008h,007h,007h,005h,004h,004h	; 619d

; ----------------------------------------------------------------------
; DATOS tabla_seno_disparo: Nueve direcciones, cuatro bytes cada una:
;   velocidad de fila y velocidad de columna, un cuarto de vuelta con radio
;   320. OJO: las entradas 3 y 5 estan INTERCAMBIADAS respecto de la tabla de
;   senos que forman las otras siete
;   0x61a3..0x61c7  (36 bytes)
DATA_tabla_seno_disparo:
	defw 00000h,00140h	; 61a3
	defw 0003eh,00139h	; 61a7
	defw 0007ah,00127h	; 61ab
	defw 0010ah,000b1h	; 61af
	defw 000e2h,000e2h	; 61b3
	defw 000b1h,0010ah	; 61b7
	defw 00127h,0007ah	; 61bb
	defw 00139h,0003eh	; 61bf
	defw 00140h,00000h	; 61c3

; ======================================================================
; CODIGO 0x61c7..0x643f  (632 bytes)
; ======================================================================


HAY_CHOQUE:		; Prueba de choque contra la caja de 0xE1C4/0xE1C5
	exx			;61c7   ; entra con BC y DE: la posicion de cada uno de los dos que se prueban
	ld hl,0e1c2h		;61c8   ; 0xE1C2/C3 es la caja de uno y 0xE1C4/C5 la del otro
	xor a			;61cb
	sub (hl)			;61cc   ; suma de las dos anchuras: el margen dentro del que hay choque
	sub (hl)			;61cd
	inc hl			;61ce
	add a,(hl)			;61cf
	inc hl			;61d0
	sub (hl)			;61d1
	sub (hl)			;61d2
	inc hl			;61d3
	add a,(hl)			;61d4
	exx			;61d5
	ld i,a		;61d6   ; el registro I hace de guardarropa: con el modo de interrupcion 1 nadie mas lo usa
	ld a,d			;61d8   ; diferencia de filas
	sub b			;61d9
	exx			;61da
	ld d,a			;61db
	xor a			;61dc
	add a,(hl)			;61dd   ; y el desplazamiento que centra la comparacion
	dec hl			;61de
	sub (hl)			;61df
	dec hl			;61e0
	dec hl			;61e1
	sub (hl)			;61e2
	ld c,a			;61e3
	add a,d			;61e4
	ld d,a			;61e5
	ld a,i		;61e6   ; si la diferencia se sale del margen, no hay choque...
	cp d			;61e8
	exx			;61e9
	ccf			;61ea   ; ...y el ccf devuelve el acarreo al derecho: puesto quiere decir que chocan
	ret nc			;61eb
	exx			;61ec
	ld d,a			;61ed   ; el mismo margen vale para las columnas
	exx			;61ee
	ld a,e			;61ef   ; diferencia de columnas
	sub c			;61f0
	exx			;61f1
	add a,c			;61f2
	cp d			;61f3   ; y la misma prueba: si cabe, hay choque
	exx			;61f4
	ret			;61f5
PREPARA_CAJA_AVION:		; Deja en 0xE1C2 la caja del avion y su posicion
	ld a,(0e1cfh)		;61f6   ; con el avion ya muerto no se prueba nada
	and a			;61f9
	ret nz			;61fa
	ld hl,01003h		;61fb   ; la caja del avion: de +3 a +13
	ld (0e1c2h),hl		;61fe
	ld hl,01006h		;6201   ; y la del otro, mientras nadie la cambie: de +6 a +10
	ld (0e1c4h),hl		;6204
	ld hl,0e181h		;6207   ; BC sale con la fila y la columna del avion
	ld c,(hl)			;620a
	inc hl			;620b
	ld b,(hl)			;620c
	xor a			;620d
	ret			;620e
TOCADO_EL_GIGANTE:		; Una pieza del gigante encajada: puntos y sonido
	ld hl,(0e310h)		;620f   ; byte +0 de la pieza: sube uno por cada impacto
	inc (hl)			;6212
	ld a,(hl)			;6213
	push af			;6214
	call MARCA_EXPLOSION		;6215   ; y arranca su explosion
	ld a,(0e1d6h)		;6218   ; el gigante 1 tiene la ultima pieza en 0x14...
	ld c,014h		;621b
	dec a			;621d
	jr z,MIRA_SI_ERA_LA_ULTIMA		;621e
	ld c,017h		;6220   ; ...y el gigante 2 en 0x17
MIRA_SI_ERA_LA_ULTIMA:		; Solo la ultima pieza da los mil puntos
	pop af			;6222   ; mientras no sea la ultima, solo suena
	cp c			;6223
	ld a,00ah		;6224   ; 0x0A es el golpe sin romper
	jp nz,0c82bh		;6226   ; DISCO: al gancho (pide_1) en vez de `jp nz,PIDE_SONIDO`
	ld hl,0e143h		;6229   ; 0xE143 son las piezas que quedan por romper
	dec (hl)			;622c
	jr nz,$+6		;622d   ; el jr nz cae en el 03 del ld (hl),3 de aqui abajo, que se ejecuta suelto como un inc bc. Otro byte ahorrado
	dec l			;622f
	dec l			;6230
	dec l			;6231
	ld (hl),003h		;6232   ; rota la ultima pieza: el gigante se abre
	ld a,050h		;6234   ; 0x50 es el estallido de la pieza
	call 0c82bh		;6236   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,01000h		;6239   ; mil puntos por pieza
	call SUMA_PUNTOS		;623c
	ld a,(0e143h)		;623f   ; con todas las piezas rotas...
	and a			;6242
	ret nz			;6243
	ld de,05000h		;6244   ; ...cinco mil puntos mas...
	call SUMA_PUNTOS		;6247
	ld a,(0e1d6h)		;624a
	dec a			;624d
	ret z			;624e
	ld de,05000h		;624f   ; ...y otros cinco mil si es el gigante 2
	jp SUMA_PUNTOS		;6252
APAGA_BALA_Y_PUNTUA:		; Apaga la bala y cobra la pieza del gigante
	call APAGA_LA_BALA		;6255   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la bala se gasta en el impacto
	jr TOCADO_EL_GIGANTE		;6258
CHOQUES_BALAS_GIGANTE:		; Las tres balas contra las piezas del gigante
	ld b,003h		;625a   ; las tres balas del avion
	ld hl,0e0b8h		;625c
	xor a			;625f
	ld (0e1cdh),a		;6260   ; 0xE1CD lleva el numero de bala
BALA_CONTRA_GIGANTE:		; Una bala, si esta viva
	push bc			;6263
	push hl			;6264
	ld c,(hl)			;6265   ; C es la fila de la bala
	ld a,c			;6266
	cp 0c3h		;6267   ; de 0xC3 para arriba la bala esta apagada
	jr nc,BALA_SIGUIENTE		;6269
	inc l			;626b
	ld b,(hl)			;626c   ; B la columna y el byte siguiente el patron
	inc l			;626d
	ld a,(hl)			;626e
	ld de,01007h		;626f   ; la bala normal (patron 8) tiene una caja de dos pixeles...
	cp 008h		;6272
	jr z,CAJA_DE_LA_BALA		;6274
	ld e,002h		;6276   ; ...y la mejorada, de doce: acierta mucho mas facil
CAJA_DE_LA_BALA:		; La caja de la bala depende de su patron
	ld (0e1c2h),de		;6278   ; 0xE1C2/C3 es la caja de la bala
	call BALA_CONTRA_PIEZAS		;627c
BALA_SIGUIENTE:		; Pasa a la bala siguiente
	ld hl,0e1cdh		;627f
	inc (hl)			;6282   ; una bala mas probada
	pop hl			;6283
	pop bc			;6284
	inc l			;6285   ; cuatro bytes a la ficha siguiente
	inc l			;6286
	inc l			;6287
	inc l			;6288
	djnz BALA_CONTRA_GIGANTE		;6289
	ret			;628b
BALA_CONTRA_PIEZAS:		; Prueba la bala contra las cuatro (o dos) piezas
	ld hl,0e150h		;628c   ; las piezas del gigante empiezan en 0xE150
	exx			;628f
	ld a,(0e1d6h)		;6290   ; cuatro piezas el gigante 1 y dos el 2
	ld b,004h		;6293
	dec a			;6295
	jr z,PIEZA_PASO		;6296
	ld b,002h		;6298
PIEZA_PASO:		; Una pieza del gigante
	push bc			;629a
	exx			;629b
	ld (0e310h),hl		;629c   ; 0xE310 lleva la pieza de turno
	ld a,(hl)			;629f   ; pieza a cero: no esta
	and a			;62a0
	jr z,PIEZA_SIGUIENTE		;62a1
	cp 017h		;62a3   ; y con 0x17 ya esta rota
	jr z,PIEZA_SIGUIENTE		;62a5
	inc l			;62a7   ; bytes +4 y +5 de la pieza: su fila y su columna
	inc l			;62a8
	inc l			;62a9
	inc l			;62aa
	ld e,(hl)			;62ab
	inc l			;62ac
	ld d,(hl)			;62ad
	call HAY_CHOQUE		;62ae   ; y a probar el choque
	call c,APAGA_BALA_Y_PUNTUA		;62b1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
PIEZA_SIGUIENTE:		; Ocho bytes mas alla esta la pieza siguiente
	ld hl,(0e310h)		;62b4
	ld de,00008h		;62b7   ; ocho bytes por pieza
	add hl,de			;62ba
	exx			;62bb
	pop bc			;62bc
	djnz PIEZA_PASO		;62bd
	ret			;62bf
CHOQUES_AVION_DISPAROS:		; El avion contra los nueve disparos enemigos
	call PREPARA_CAJA_AVION		;62c0   ; la caja del avion, y de paso mira si esta vivo
	ret nz			;62c3
	ld hl,0e270h		;62c4   ; los nueve disparos enemigos
	exx			;62c7
	ld b,009h		;62c8
DISPARO_CONTRA_AVION:		; Un disparo enemigo contra el avion
	exx			;62ca
	ld (0e310h),hl		;62cb
	ld a,(hl)			;62ce   ; disparo apagado, nada que probar
	and a			;62cf
	jr z,DISPARO_CONTRA_SIGUIENTE		;62d0
	ld a,006h		;62d2   ; bytes +6 y +8: la fila y la columna del disparo
	add a,l			;62d4
	ld l,a			;62d5
	ld e,(hl)			;62d6
	inc l			;62d7
	inc l			;62d8
	ld d,(hl)			;62d9
	call HAY_CHOQUE		;62da   ; prueba el choque con la caja del avion
	jr c,AVION_TOCADO_POR_DISPARO		;62dd
DISPARO_CONTRA_SIGUIENTE:		; Pasa al disparo siguiente
	ld hl,(0e310h)		;62df
	ld de,00010h		;62e2   ; 16 bytes al disparo siguiente
	add hl,de			;62e5
	exx			;62e6
	djnz DISPARO_CONTRA_AVION		;62e7
	ret			;62e9
AVION_TOCADO_POR_DISPARO:		; El disparo acierta: se apaga y el avion muere
	ld hl,(0e310h)		;62ea   ; byte +0 del disparo
	ld a,(hl)			;62ed
	inc a			;62ee   ; el disparo fijo (0xFF) no se apaga al tocar
	jr nz,APAGA_EL_DISPARO		;62ef
	ld de,0000ah		;62f1   ; byte +10 del hueco: mira si el objeto que lo cuelga sigue ahi
	add hl,de			;62f4
	ld a,(hl)			;62f5
	and a			;62f6
	jr z,DISPARO_CONTRA_SIGUIENTE		;62f7
APAGA_EL_DISPARO:		; Quita el disparo que ha acertado
	call APAGA_DISPARO		;62f9   ; el disparo que ha acertado se apaga
MATA_AL_AVION:		; Arranca la explosion del avion, o suma un aviso
	ld hl,(0e310h)		;62fc
	ld a,(hl)			;62ff
	cp 010h		;6300   ; el tipo 0x10 atraviesa el avion sin hacerle nada
	ret z			;6302
	cp 011h		;6303   ; y el 0x11 no mata: solo mejora el disparo
	jr z,AVISO_SIN_MUERTE		;6305
	ld hl,0e1cfh		;6307   ; 0xE1CF a 1: el avion esta muriendo
	ld (hl),001h		;630a
	inc hl			;630c
	ld (hl),080h		;630d   ; 0x80 fotogramas de explosion
	ld a,05ch		;630f   ; 0x5C es el estallido del avion
	call 0c82bh		;6311   ; DISCO: al gancho (pide_1) en vez de `call PIDE_SONIDO`
	ld a,001h		;6314
	ld (0e1ddh),a		;6316   ; 0xE1DD a 1 corta los avisos de sonido de los objetos
	ret			;6319
AVISO_SIN_MUERTE:		; El tipo 0x11 solo sube 0xE1D5 hasta dos
	ld hl,0e1d5h		;631a   ; 0xE1D5 es la mejora del disparo
	ld a,(hl)			;631d
	inc a			;631e   ; no pasa de 2, que es el tope
	cp 003h		;631f
	ret nc			;6321
	ld (hl),a			;6322
	ld a,08fh		;6323   ; 0x8F es el aviso de recogida
	jp 0c82bh		;6325   ; DISCO: al gancho (pide_1) en vez de `jp PIDE_SONIDO`
CHOQUES_AVION_OBJETOS:		; El avion contra los siete objetos
	call PREPARA_CAJA_AVION		;6328   ; la caja del avion
	ret nz			;632b
	ld hl,0e200h		;632c   ; los siete huecos de objeto
	exx			;632f
	ld b,007h		;6330
OBJETO_CONTRA_AVION:		; Un objeto contra el avion, con su caja de choque
	push bc			;6332
	exx			;6333
	push bc			;6334
	ld (0e310h),hl		;6335   ; 0xE310 lleva el hueco de turno
	ld a,(hl)			;6338   ; el tipo por dos, que es el indice de la tabla de cajas
	add a,a			;6339
	ld e,a			;633a
	jr z,OBJETO_CONTRA_SIGUIENTE		;633b
	inc hl			;633d
	ld a,(hl)			;633e
	cp 013h		;633f   ; la rutina 0x13 lleva dos piezas y se prueba aparte
	jr z,CHOCA_CON_EL_0X13		;6341
	cp 014h		;6343   ; y la 0x14 no choca con nadie
	jr z,OBJETO_CONTRA_SIGUIENTE		;6345
	ld a,e			;6347
	ld de,00008h		;6348   ; bytes +8 y +11: la fila y la columna del objeto
	add hl,de			;634b
	ld e,(hl)			;634c
	inc l			;634d
	inc l			;634e
	ld d,(hl)			;634f
	ld hl,0643dh		;6350   ; la base es 0x643D, dos bytes antes de la tabla: el indice es 2*tipo
	call SUMA_A_HL		;6353   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;6356
	ld (0e1c4h),a		;6357   ; 0xE1C4/C5 se queda la caja de este tipo
	inc hl			;635a
	ld a,(hl)			;635b
	ld (0e1c5h),a		;635c
	call HAY_CHOQUE		;635f   ; y a probar
	jr c,CHOCA_CON_EL_OBJETO		;6362
OBJETO_CONTRA_SIGUIENTE:		; Pasa al objeto siguiente
	ld hl,(0e310h)		;6364
	ld de,00010h		;6367   ; 16 bytes al hueco siguiente
	add hl,de			;636a
	pop bc			;636b
	exx			;636c
	pop bc			;636d
	djnz OBJETO_CONTRA_AVION		;636e
	ret			;6370
CHOCA_CON_EL_0X13:		; El tipo 0x13 tiene dos piezas y se prueban aparte
	xor a			;6371   ; 0xE1CE dira si el objeto ha muerto en el golpe
	ld (0e1ceh),a		;6372
	call CHOQUE_DOS_PIEZAS		;6375
	jr MIRA_SI_MURIO		;6378   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
CHOCA_CON_EL_OBJETO:		; El objeto ha encajado el golpe
	call OBJETO_ENCAJA		;637a
MIRA_SI_MURIO:		; Si el objeto ha muerto, el avion tambien
	ld a,(0e1ceh)		;637d   ; si el objeto ha muerto, el avion se lo lleva por delante
	and a			;6380
	jr z,OBJETO_CONTRA_SIGUIENTE		;6381
	call MATA_AL_AVION		;6383
	jr OBJETO_CONTRA_SIGUIENTE		;6386
CHOQUES_BALAS_OBJETOS:		; Las tres balas contra los siete objetos
	ld b,003h		;6388   ; las tres balas
	ld hl,0e0b8h		;638a
	xor a			;638d
	ld (0e1cdh),a		;638e   ; 0xE1CD lleva el numero de bala
BALA_CONTRA_OBJETOS:		; Una bala, si esta viva
	push bc			;6391
	push hl			;6392
	ld c,(hl)			;6393
	ld a,c			;6394
	cp 0c3h		;6395   ; de 0xC3 para arriba la bala esta apagada
	jr nc,BALA_SIGUIENTE_2		;6397
	inc l			;6399
	ld b,(hl)			;639a
	inc l			;639b
	ld a,(hl)			;639c
	ld de,01007h		;639d   ; la bala normal tiene caja de dos pixeles y la mejorada de doce
	cp 008h		;63a0
	jr z,CAJA_DE_LA_BALA_2		;63a2
	ld e,002h		;63a4
CAJA_DE_LA_BALA_2:		; La caja de la bala depende de su patron
	ld (0e1c2h),de		;63a6   ; 0xE1C2/C3 es la caja de la bala
	call PRUEBA_LOS_SIETE		;63aa
BALA_SIGUIENTE_2:		; Pasa a la bala siguiente
	ld hl,0e1cdh		;63ad
	inc (hl)			;63b0
	pop hl			;63b1
	pop bc			;63b2
	inc l			;63b3   ; cuatro bytes a la ficha siguiente
	inc l			;63b4
	inc l			;63b5
	inc l			;63b6
	djnz BALA_CONTRA_OBJETOS		;63b7
	ret			;63b9
PRUEBA_LOS_SIETE:		; Recorre los siete huecos con esta bala
	ld a,c			;63ba   ; la fila 0xE0 tambien es bala apagada
	cp 0e0h		;63bb
	ret z			;63bd
	ld hl,0e200h		;63be   ; los siete huecos
	exx			;63c1
	ld b,007h		;63c2
RECORRE_CHOQUES:		; Mira si algun objeto choca con el avion o con sus balas
	push bc			;63c4
	exx			;63c5
	push bc			;63c6
	ld (0e310h),hl		;63c7   ; 0xE310 lleva el hueco
	ld a,(hl)			;63ca
	sub 010h		;63cb   ; los tipos 0x10 y 0x11 no se pueden derribar
	cp 002h		;63cd
	jr c,CHOQUE_SIGUIENTE		;63cf
	inc hl			;63d1
	ld a,(hl)			;63d2
	cp 013h		;63d3   ; la rutina 0x13 se prueba pieza a pieza
	jr z,CHOQUE_CON_EL_0X13		;63d5
	dec hl			;63d7
	ld a,(hl)			;63d8
	add a,a			;63d9   ; el tipo por dos: el indice de la tabla de cajas
	jr z,CHOQUE_SIGUIENTE		;63da
	ld de,0643dh		;63dc   ; la base es 0x643D, dos bytes antes de la tabla: el indice es 2*tipo
	call SUMA_A_DE		;63df   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;63e2
	inc de			;63e3
	ld (0e1c4h),a		;63e4   ; 0xE1C4/C5 se queda la caja
	ld a,(de)			;63e7
	ld (0e1c5h),a		;63e8
	inc hl			;63eb
	ld a,(hl)			;63ec
	cp 014h		;63ed   ; la rutina 0x14 no encaja balas
	jr z,CHOQUE_SIGUIENTE		;63ef
	ld a,008h		;63f1   ; bytes +8 y +11: la fila y la columna
	add a,l			;63f3
	ld l,a			;63f4
	ld e,(hl)			;63f5
	inc hl			;63f6
	inc hl			;63f7
	ld d,(hl)			;63f8
	call HAY_CHOQUE		;63f9   ; y a probar
	call c,OBJETO_ENCAJA		;63fc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
CHOQUE_SIGUIENTE:		; Salta al hueco siguiente
	ld hl,(0e310h)		;63ff
	ld a,010h		;6402   ; 16 bytes al siguiente
	add a,l			;6404
	ld l,a			;6405
	pop bc			;6406
	exx			;6407
	pop bc			;6408
	djnz RECORRE_CHOQUES		;6409
	ret			;640b
CHOQUE_CON_EL_0X13:		; El tipo 0x13 se prueba pieza a pieza
	call CHOQUE_DOS_PIEZAS		;640c
	jr CHOQUE_SIGUIENTE		;640f
CHOQUE_DOS_PIEZAS:		; Las dos piezas del tipo 0x13 contra la bala
	ld de,00a00h		;6411   ; las dos piezas usan una caja fija de 0x0A
	ld (0e1c4h),de		;6414
	inc l			;6418   ; byte +2: bit 0, la primera pieza esta viva
	ld a,(hl)			;6419
	rra			;641a
	jr nc,CHOQUE_PIEZA_B		;641b
	inc l			;641d   ; su fila en +3 y su columna en +7
	ld e,(hl)			;641e
	inc l			;641f
	inc l			;6420
	inc l			;6421
	inc l			;6422
	ld d,(hl)			;6423
	call HAY_CHOQUE		;6424   ; prueba el choque
	jp c,GOLPE_AL_TIPO_17		;6427   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
CHOQUE_PIEZA_B:		; La segunda pieza del tipo 0x13
	ld hl,(0e310h)		;642a
	ld de,0000bh		;642d   ; byte +11: bit 0, la segunda pieza
	add hl,de			;6430
	ld a,(hl)			;6431
	rra			;6432
	ret nc			;6433
	inc l			;6434   ; con su fila en +12 y su columna en +13
	ld e,(hl)			;6435
	inc l			;6436
	ld d,(hl)			;6437
	call HAY_CHOQUE		;6438
	jp c,GOLPE_AL_TIPO_11		;643b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret			;643e

; ----------------------------------------------------------------------
; DATOS tabla_caja_de_choque: La caja de choque de cada tipo de objeto (base
;   0x6BB1 del cartucho, tipos 1 a 17): el primer byte es el borde de arriba
;   (que vale tambien para la izquierda) y el segundo la SUMA de los dos
;   bordes, asi que restando sale el de abajo. La misma pareja se usa para las
;   filas y para las columnas
;   0x643f..0x6461  (34 bytes)
DATA_tabla_caja_de_choque:
	defb 002h,010h	; 643f
	defb 002h,010h	; 6441
	defb 002h,010h	; 6443
	defb 001h,010h	; 6445
	defb 004h,010h	; 6447
	defb 001h,020h	; 6449
	defb 001h,010h	; 644b
	defb 001h,010h	; 644d
	defb 001h,010h	; 644f
	defb 001h,050h	; 6451
	defb 001h,010h	; 6453
	defb 001h,020h	; 6455
	defb 001h,010h	; 6457
	defb 001h,010h	; 6459
	defb 001h,010h	; 645b
	defb 001h,010h	; 645d
	defb 001h,010h	; 645f

; ======================================================================
; CODIGO 0x6461..0x65b8  (343 bytes)
; ======================================================================


OBJETO_ENCAJA:		; Reparte el golpe segun el tipo del objeto
	xor a			;6461   ; 0xE1CE dira si el golpe ha matado al objeto
	ld (0e1ceh),a		;6462
	ld hl,(0e310h)		;6465
	ld a,(hl)			;6468   ; byte +0: el tipo
	cp 006h		;6469   ; el tipo 6 tiene dos mitades
	jp z,GOLPE_AL_TIPO_6		;646b
	cp 00ah		;646e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el 10 tambien, y ademas arrastra un disparo fijo
	jp z,GOLPE_AL_TIPO_10		;6470
	cp 007h		;6473   ; el tipo 7 aguanta el golpe
	jr z,SOLO_SUENA		;6475
	cp 009h		;6477   ; y el 9 solo se rompe en un fotograma concreto
	jr z,GOLPE_AL_TIPO_9		;6479
	inc hl			;647b
	cp 010h		;647c   ; los tipos 0x10 y 0x11 (los premios) explotan sin mas
	jr nc,OBJETO_A_EXPLOSION		;647e
	cp 00dh		;6480   ; y los del 0x0D al 0x0F son los de la tanda, que avisan antes
	jp nc,GOLPE_CON_AVISO		;6482   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
OBJETO_A_EXPLOSION:		; El objeto pasa al tipo 0x14: explota
	ld (hl),014h		;6485   ; byte +1 a 0x14: la rutina que solo hace de explosion
EXPLOTA:		; Cuenta de explosion, sonido y puntos
	ld a,l			;6487   ; el nibble alto da el numero de hueco
	rra			;6488
	rra			;6489
	rra			;648a
	rra			;648b
	and 00fh		;648c
	ld hl,0e1c6h		;648e   ; 0xE1C6 mas el numero de hueco es su cuenta de explosion
	call SUMA_A_HL		;6491
	ld (hl),010h		;6494   ; 0x10 fotogramas de explosion
	ld hl,(0e310h)		;6496
	ld a,(hl)			;6499
	cp 011h		;649a   ; el premio de la mejora (0x11) se cobra sin ruido
	jr z,COBRA_EL_OBJETO		;649c
	cp 010h		;649e   ; el premio de los puntos (0x10) suena distinto
	ld a,00ah		;64a0
	jr nz,SONIDO_DE_EXPLOSION		;64a2
	ld a,08eh		;64a4   ; 0x8E es el aviso de premio recogido
SONIDO_DE_EXPLOSION:		; El sonido depende del tipo
	call 0c82bh		;64a6   ; DISCO: al gancho (pide_1) en vez de `call PIDE_SONIDO`
COBRA_EL_OBJETO:		; Lo que valia, de la tabla de 0x65EE
	ld hl,(0e310h)		;64a9
	ld a,(hl)			;64ac   ; byte +0: el tipo
	inc l			;64ad
	inc l			;64ae
	ld b,(hl)			;64af   ; y +2, que en el tipo 5 dice que premio suelta
	ld c,000h		;64b0
	cp 005h		;64b2   ; solo el tipo 5 deja algo detras
	jr nz,MIRA_SI_PUNTUA		;64b4
	djnz TIPO_5_CUENTA		;64b6   ; con el +2 en 1 deja el premio de puntos...
	inc c			;64b8
TIPO_5_CUENTA:		; Con el +2 en 2 el premio es la mejora del disparo
	djnz TIPO_5_GUARDA		;64b9   ; ...con el 2 deja la mejora del disparo...
	ld c,002h		;64bb
TIPO_5_GUARDA:		; Deja en +2 cual de las dos explosiones toca
	ld (hl),c			;64bd   ; ...y con cualquier otro valor no deja nada
MIRA_SI_PUNTUA:		; Solo los tipos por debajo de 0x12 dan puntos
	cp 012h		;64be   ; los tipos 0x12 en adelante no dan puntos
	jr nc,MARCA_MUERTE		;64c0
	add a,a			;64c2   ; dos bytes por tipo
	ld hl,065ech		;64c3   ; la base es 0x65EC, dos bytes antes de la tabla: el indice es 2*tipo
	call LEE_PUNTERO		;64c6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call SUMA_PUNTOS		;64c9   ; y se cobran, en BCD
MARCA_MUERTE:		; Deja 0xE1CE a uno: ha muerto algo
	ld a,001h		;64cc   ; 0xE1CE a uno: ha muerto algo
	ld (0e1ceh),a		;64ce
APAGA_LA_BALA:		; Apaga la bala que ha acertado
	ld hl,0e0b8h		;64d1   ; 0xE0B8 es la primera bala
	ld a,(0e1cdh)		;64d4   ; 0xE1CD dice cual de las tres
	add a,a			;64d7   ; cuatro bytes por ficha
	add a,a			;64d8
	add a,l			;64d9
	ld l,a			;64da
	ld (hl),0e0h		;64db   ; fila 0xE0: la bala se apaga al acertar
	ret			;64dd
SOLO_SUENA:		; El objeto no muere: solo suena el golpe
	ld a,00dh		;64de   ; 0x0D es el golpe que no rompe
	call 0c82bh		;64e0   ; DISCO: al gancho (pide_1) en vez de `call PIDE_SONIDO`
	jr MARCA_MUERTE		;64e3
GOLPE_AL_TIPO_9:		; El tipo 9 solo muere con el patron 0x74
	ld a,00ch		;64e5   ; de +1 a +13: el patron
	add a,l			;64e7
	ld l,a			;64e8
	ld a,(hl)			;64e9
	cp 074h		;64ea   ; el tipo 9 solo se rompe cuando lleva el patron 0x74
	jr nz,SOLO_SUENA		;64ec
	ld hl,(0e310h)		;64ee
	inc hl			;64f1
	jr OBJETO_A_EXPLOSION		;64f2
GOLPE_AL_TIPO_6:		; El tipo 6 tiene dos mitades que se rompen aparte
	exx			;64f4   ; la mitad de abajo del tipo 6 esta 0x10 pixeles mas alla
	ld b,010h		;64f5
	ld hl,01000h		;64f7   ; con la caja 0x00/0x10
PRUEBA_DOS_MITADES:		; Prueba las dos mitades con sus cajas
	exx			;64fa
	inc l			;64fb   ; byte +2: que mitades siguen enteras
	inc l			;64fc
	ld a,(hl)			;64fd
	exx			;64fe
	ld (0e1c4h),hl		;64ff   ; 0xE1C4/C5 se queda la caja de la mitad
	exx			;6502
	and 003h		;6503   ; bits 0 y 1: mitad de arriba y mitad de abajo
	ret z			;6505
	dec a			;6506   ; con el 1 solo queda la de arriba...
	jr z,MITAD_SOLA		;6507
	dec a			;6509   ; ...con el 2 solo la de abajo...
	jr z,MITAD_DE_ABAJO		;650a
	push bc			;650c
	push de			;650d
	call HAY_CHOQUE		;650e   ; ...y con el 3 hay que probar las dos
	call c,ROMPE_MITAD_A		;6511   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop de			;6514
	pop bc			;6515
MITAD_DE_ABAJO:		; La mitad de abajo, desplazada
	exx			;6516
	ld a,b			;6517   ; la segunda mitad va desplazada
	exx			;6518
	add a,d			;6519
	ld d,a			;651a
	call HAY_CHOQUE		;651b   ; y se prueba en su sitio
	ret nc			;651e
	ld hl,(0e310h)		;651f
	inc l			;6522
	inc l			;6523
	res 1,(hl)		;6524   ; baja el bit 1 (ya no esta) y sube el 3 (esta explotando)
	set 3,(hl)		;6526
	jp EXPLOTA		;6528
MITAD_SOLA:		; Con una sola mitad viva, se prueba esa
	call HAY_CHOQUE		;652b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la unica mitad que queda
	ret nc			;652e
ROMPE_MITAD_A:		; Marca la mitad de arriba como rota
	ld hl,(0e310h)		;652f
	inc l			;6532
	inc l			;6533
	res 0,(hl)		;6534   ; baja el bit 0 y sube el 2
	set 2,(hl)		;6536
	jp EXPLOTA		;6538
GOLPE_AL_TIPO_10:		; El tipo 10 se rompe igual, pero borra su rastro
	exx			;653b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la segunda mitad del tipo 10 esta 0x40 pixeles mas alla
	ld b,040h		;653c
	ld hl,01004h		;653e   ; con la caja 0x04/0x10
	call PRUEBA_DOS_MITADES		;6541
	ld a,(0e1ceh)		;6544   ; si no ha muerto, no hay que borrar nada
	and a			;6547
	ret z			;6548
	ld a,(0e310h)		;6549   ; el numero de hueco
	and 0f0h		;654c
	push af			;654e
	ld hl,0e290h		;654f   ; y con el, su disparo fijo, que se libera
	add a,l			;6552
	ld l,a			;6553
	ld (hl),000h		;6554
	pop af			;6556
	ld hl,0e114h		;6557   ; 0xE114 es la ficha de ese disparo
	rra			;655a
	rra			;655b
	call SUMA_A_HL		;655c
	ld (hl),0c3h		;655f   ; fila 0xC3: fuera de la pantalla
	ret			;6561
GOLPE_AL_TIPO_17:		; El tipo 0x11 baja a estado dos y explota
	ld hl,(0e310h)		;6562
	inc l			;6565   ; byte +2 a 2: la primera pieza esta explotando
	inc l			;6566
	ld (hl),002h		;6567
	jp EXPLOTA		;6569
GOLPE_AL_TIPO_11:		; El tipo 0x13 baja su segunda pieza a estado dos
	ld hl,(0e310h)		;656c
	ld de,0000bh		;656f   ; byte +11 a 2: la segunda pieza esta explotando
	add hl,de			;6572
	ld (hl),002h		;6573
	jp EXPLOTA		;6575
GOLPE_CON_AVISO:		; Los tipos 0x0D a 0x0F avisan antes de romperse
	call OBJETO_A_EXPLOSION		;6578   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el objeto explota como cualquier otro...
	ld hl,0e1dah		;657b   ; ...pero ademas cuenta para la tanda
	inc (hl)			;657e
	ld a,(0e191h)		;657f   ; 0xE191 son los enemigos que quedan por salir
	and a			;6582
	ret nz			;6583
	ld a,(hl)			;6584
	cp 005h		;6585   ; tumbar los cinco de la tanda vale mil puntos
	ret nz			;6587
	ld de,01000h		;6588
	call SUMA_PUNTOS		;658b
	ld hl,(0e310h)		;658e   ; y el ultimo se convierte en el premio de tipo 0x10
	ld (hl),010h		;6591
	ret			;6593
ARRANCA_EXPLOSION:		; Pone el hueco en modo explosion
	inc l			;6594   ; byte +2: cual de las dos explosiones toca
	inc l			;6595
	ld a,(hl)			;6596
	dec l			;6597
	dec l			;6598
	dec a			;6599   ; con el +2 a cero no hay explosion: el hueco se vacia
	jp m,VACIA_HUECO		;659a
	ld b,a			;659d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	add a,a			;659e   ; cinco bytes por explosion
	add a,a			;659f
	add a,b			;65a0
	ld de,065b8h		;65a1
	call SUMA_A_DE		;65a4
	ld a,(de)			;65a7   ; byte +0: el tipo del premio, 0x10 o 0x11
	ld (hl),a			;65a8
	inc l			;65a9
	inc de			;65aa
	ld (hl),007h		;65ab   ; byte +1 a 7: la rutina que no hace nada, o sea que solo cae
	ld a,00bh		;65ad   ; de +1 a +12
	add a,l			;65af
	ld l,a			;65b0
	ex de,hl			;65b1
	ld bc,00004h		;65b2   ; y los cuatro bytes de patrones y colores
	ldir		;65b5
	ret			;65b7

; ----------------------------------------------------------------------
; DATOS tabla_explosion: Dos explosiones de cinco bytes: el primer patron y
;   los cuatro de cola del hueco
;   0x65b8..0x65c2  (10 bytes)
DATA_tabla_explosion:
	defb 010h,0a8h,00fh,0ach,001h	; 65b8
	defb 011h,0b0h,001h,0b4h,00fh	; 65bd

; ======================================================================
; CODIGO 0x65c2..0x65ee  (44 bytes)
; ======================================================================


APAGA_HUECO:		; Vacia el hueco, salvo que sea el tipo 5, que deja premio
	ld hl,(0e310h)		;65c2   ; byte +0: el tipo
	ld a,(hl)			;65c5
	cp 00ah		;65c6   ; el tipo 10 tiene que soltar antes su disparo fijo
	push af			;65c8
	call z,MARCA_MUERTO		;65c9
	pop af			;65cc
	cp 005h		;65cd   ; y el tipo 5 no se vacia: se convierte en el premio que le toque
	jr z,$-59		;65cf
VACIA_HUECO:		; Pone el hueco a cero y apaga sus dos fichas
	ld (hl),000h		;65d1   ; hueco libre
	ld de,0e194h		;65d3   ; un objeto vivo menos
	ld a,(de)			;65d6
	dec a			;65d7
	ld (de),a			;65d8
	ld a,l			;65d9   ; el nibble alto del hueco, partido por dos: ocho bytes por hueco
	rra			;65da
	and 078h		;65db
	ld hl,0e0d4h		;65dd   ; 0xE0D4 es la primera ficha de los objetos
	add a,l			;65e0
	ld l,a			;65e1
	jr nc,APAGA_DOS_FICHAS		;65e2   ; el acarreo sube de pagina
	inc h			;65e4
APAGA_DOS_FICHAS:		; Deja 0xC3 en las dos fichas de sprite del hueco
	ld (hl),0c3h		;65e5   ; las dos fichas del hueco, con la fila 0xC3, se van de la pantalla
	inc hl			;65e7
	inc hl			;65e8
	inc hl			;65e9
	inc hl			;65ea
	ld (hl),0c3h		;65eb
	ret			;65ed

; ----------------------------------------------------------------------
; DATOS tabla_puntos_por_objeto: Lo que vale cada tipo, en BCD de 16 bits
;   (base 0x65EC, tipos 1 a 17)
;   0x65ee..0x6610  (34 bytes)
DATA_tabla_puntos_por_objeto:
	defw 00050h,00080h	; 65ee
	defw 00080h,00050h	; 65f2
	defw 00020h,00070h	; 65f6
	defw 00000h,00100h	; 65fa
	defw 00100h,00050h	; 65fe
	defw 00100h,00000h	; 6602
	defw 00050h,00080h	; 6606
	defw 00080h,01000h	; 660a
	defw 00000h	; 660e

; ======================================================================
; CODIGO 0x6610..0x666a  (90 bytes)
; ======================================================================


ARRANCA_OLEADAS:		; Coloca la oleada que corresponde a la posicion de la fase
	ld hl,(0e1b8h)		;6610   ; al empezar una vida, la oleada que toque a esa altura
	jr COLOCA_OLEADA		;6613
REVISA_OLEADA:		; Cada 64 filas de avance, cambia de oleada
	ld hl,(0e1b8h)		;6615   ; y luego, cada 64 filas de fase
	ld a,l			;6618
	and 03fh		;6619
	ret nz			;661b
COLOCA_OLEADA:		; Deja la oleada del tramo en 0xE320 y la copia a 0xE321
	xor a			;661c   ; ni enemigo pendiente, ni cuenta de reparto, ni contador de disparos
	ld (0e1b0h),a		;661d
	ld (0e1c1h),a		;6620
	ld (0e1d2h),a		;6623
	ld a,l			;6626   ; los seis rr h / rra parten la posicion entre 64: el tramo
	rr h		;6627
	rra			;6629
	rr h		;662a
	rra			;662c
	rr h		;662d
	rra			;662f
	rr h		;6630
	rra			;6632
	rr h		;6633
	rra			;6635
	rr h		;6636
	rra			;6638
	ld hl,0666ah		;6639   ; 32 tramos, uno por cada 64 filas
	call SUMA_A_HL		;663c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;663f
	ld (0e320h),a		;6640   ; 0xE320 se queda la oleada
	add a,a			;6643   ; seis bytes por oleada
	ld b,a			;6644
	add a,a			;6645
	add a,b			;6646
	ld de,0668ah		;6647   ; la tabla de las 25 oleadas
	call SUMA_A_DE		;664a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,002h		;664d   ; dos tandas por oleada
	ld hl,0e321h		;664f   ; las tandas viven en 0xE321, seis bytes cada una
COPIA_TANDA:		; Copia una tanda de tres bytes, intercalando ceros
	ld a,(de)			;6652   ; +0 el tipo de enemigo...
	ld (hl),a			;6653
	inc l			;6654
	inc de			;6655
	ld (hl),000h		;6656   ; ...+1 la cuenta atras, que arranca a cero...
	inc l			;6658
	ld a,(de)			;6659   ; ...+2 la secuencia de esperas entre enemigos...
	ld (hl),a			;665a
	inc l			;665b
	inc de			;665c
	ld (hl),000h		;665d   ; ...+3 el paso dentro de esa secuencia...
	inc l			;665f
	ld a,(de)			;6660   ; ...+4 la secuencia de esperas entre disparos...
	ld (hl),a			;6661
	inc l			;6662
	inc de			;6663
	ld (hl),000h		;6664   ; ...y +5 el paso dentro de esa
	inc l			;6666
	djnz COPIA_TANDA		;6667
	ret			;6669

; ----------------------------------------------------------------------
; DATOS tabla_oleada_por_tramo: Que oleada (0 a 24) toca en cada uno de los 32
;   tramos de la fase
;   0x666a..0x668a  (32 bytes)
DATA_tabla_oleada_por_tramo:
	defb 000h,002h,001h,005h,009h,006h,002h,016h,007h,014h,001h,00bh,004h,007h,008h,017h	; 666a  ................
	defb 00ch,00ah,015h,012h,00eh,00dh,009h,018h,010h,00fh,011h,013h,015h,014h,018h,018h	; 667a  ................

; ----------------------------------------------------------------------
; DATOS tabla_oleadas: Veinticinco oleadas de seis bytes: dos tandas de tres,
;   y cada tanda es tipo de enemigo, secuencia de esperas entre enemigos y
;   secuencia de esperas entre disparos
;   0x668a..0x6720  (150 bytes)
DATA_tabla_oleadas:
	defb 001h,000h,000h,000h,000h,000h	; 668a
	defb 002h,000h,000h,000h,000h,000h	; 6690
	defb 005h,006h,006h,000h,000h,000h	; 6696
	defb 003h,000h,000h,000h,000h,000h	; 669c
	defb 009h,018h,010h,000h,000h,000h	; 66a2
	defb 004h,00ah,005h,000h,000h,000h	; 66a8
	defb 00ah,01bh,00dh,001h,000h,000h	; 66ae
	defb 003h,000h,001h,005h,006h,006h	; 66b4
	defb 004h,00bh,007h,000h,000h,000h	; 66ba
	defb 002h,002h,002h,000h,000h,000h	; 66c0
	defb 006h,00fh,007h,000h,000h,000h	; 66c6
	defb 002h,000h,000h,005h,006h,006h	; 66cc
	defb 003h,001h,002h,000h,000h,000h	; 66d2
	defb 007h,012h,00ah,000h,000h,000h	; 66d8
	defb 001h,001h,001h,000h,000h,000h	; 66de
	defb 002h,001h,001h,004h,007h,007h	; 66e4
	defb 00bh,01eh,002h,000h,000h,000h	; 66ea
	defb 008h,015h,00dh,000h,000h,000h	; 66f0
	defb 004h,00ah,005h,005h,005h,005h	; 66f6
	defb 003h,002h,002h,005h,007h,007h	; 66fc
	defb 005h,005h,005h,000h,000h,000h	; 6702
	defb 002h,001h,001h,005h,006h,006h	; 6708
	defb 00dh,013h,00ch,000h,000h,000h	; 670e
	defb 00eh,013h,00ch,000h,000h,000h	; 6714
	defb 00fh,013h,00ch,000h,000h,000h	; 671a

; ======================================================================
; CODIGO 0x6720..0x6768  (72 bytes)
; ======================================================================


TOCA_OLEADA:		; Cuenta atras de las dos tandas y saca el siguiente enemigo
	ld b,002h		;6720   ; las dos tandas de la oleada
	ld hl,0e321h		;6722
TANDA_CUENTA:		; Baja la cuenta atras de esta tanda
	ld a,(hl)			;6725   ; +0 a cero: tanda vacia
	inc l			;6726
	and a			;6727
	jr z,TANDA_SIGUIENTE		;6728
	dec (hl)			;672a   ; +1 es la cuenta atras hasta el proximo enemigo
	jr z,SACA_DE_LA_TANDA		;672b
TANDA_SIGUIENTE:		; Cinco bytes mas alla esta la otra tanda
	ld de,00005h		;672d   ; seis bytes a la otra tanda
	add hl,de			;6730
	djnz TANDA_CUENTA		;6731
	scf			;6733   ; acarreo puesto: ninguna tanda ha soltado nada
	ret			;6734
SACA_DE_LA_TANDA:		; Coge el enemigo siguiente de la secuencia de esta tanda
	ld (0e1b0h),a		;6735   ; 0xE1B0 se queda el tipo que toca
	inc l			;6738
	ld a,(0e1d3h)		;6739   ; la dificultad corre la secuencia: cada vuelta es otra lista de esperas
	add a,(hl)			;673c
	add a,a			;673d
	ld de,06768h		;673e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | los 33 punteros de 0x6768
	call SUMA_A_DE		;6741
	inc l			;6744
	ld a,(hl)			;6745   ; +3 es el paso dentro de la secuencia, y sube uno
	inc (hl)			;6746
	push hl			;6747
	ex de,hl			;6748
	ld e,(hl)			;6749
	inc hl			;674a
	ld d,(hl)			;674b
	ex de,hl			;674c
	ld c,(hl)			;674d   ; C se guarda el primer byte por si hay que volver al principio
	call SUMA_A_HL		;674e
	ld a,(hl)			;6751
	pop hl			;6752
	cp 0ffh		;6753   ; 0xFF acaba la secuencia...
	jr nz,GUARDA_ENEMIGO		;6755
	ld a,c			;6757
	ld (hl),000h		;6758   ; ...y la devuelve al primer paso
GUARDA_ENEMIGO:		; Deja el enemigo elegido y su dificultad
	dec l			;675a
	dec l			;675b
	ld (hl),a			;675c   ; +1: la espera hasta el enemigo siguiente
	ld hl,0e1b7h		;675d   ; 0xE1B7 es la cuenta hasta el primer disparo del enemigo que viene
	ld a,(0e1b0h)		;6760
	call BUSCA_EN_LA_TANDA		;6763   ; que sale de la otra secuencia, la de 0x67FD
	xor a			;6766   ; DISCO: al gancho en vez de `xor a`
	ret			;6767

; ----------------------------------------------------------------------
; DATOS tabla_secuencias_a: Treinta y tres punteros a las secuencias de
;   ESPERAS entre enemigo y enemigo; el indice es la dificultad mas el byte +2
;   de la tanda (con sus punteros recolocados)
;   0x6768..0x67aa  (66 bytes)
DATA_tabla_secuencias_a:
	defb 0aah,067h,0afh,067h,0b5h,067h,0bbh,067h,0c1h,067h,0c7h,067h,0c9h,067h,0cbh,067h	; 6768  .g.g.g.g.g.g.g.g
	defb 0cdh,067h,0cfh,067h,0aah,067h,0afh,067h,0b5h,067h,0bbh,067h,0c1h,067h,0d1h,067h	; 6778  .g.g.g.g.g.g.g.g
	defb 0d6h,067h,0dch,067h,0e2h,067h,0e2h,067h,0e2h,067h,0b5h,067h,0bbh,067h,0c1h,067h	; 6788  .g.g.g.g.g.g.g.g
	defb 0cbh,067h,0cdh,067h,0cfh,067h,0e4h,067h,0e7h,067h,0eah,067h,0edh,067h,0f2h,067h	; 6798  .g.g.g.g.g.g.g.g
	defb 0f7h,067h	; 67a8

; ----------------------------------------------------------------------
; DATOS secuencias_a: Las esperas: un byte por enemigo de la tanda, y 0xFF
;   vuelve al principio
;   0x67aa..0x67fd  (83 bytes)
DATA_secuencias_a:
	defb 018h,018h,018h,060h,0ffh,014h,014h,014h,014h,058h,0ffh,010h,010h,010h,010h,050h	; 67aa  ...`.....X.....P
	defb 0ffh,00ch,00ch,00ch,00ch,048h,0ffh,00ah,00ah,00ah,00ah,040h,0ffh,060h,0ffh,050h	; 67ba  .....H.....@.`.P
	defb 0ffh,040h,0ffh,038h,0ffh,030h,0ffh,01ch,018h,020h,060h,0ffh,018h,018h,018h,018h	; 67ca  .@.8.0... `.....
	defb 050h,0ffh,016h,016h,016h,016h,030h,0ffh,058h,0ffh,040h,0c0h,0ffh,038h,080h,0ffh	; 67da  P.....0.X.@..8..
	defb 030h,060h,0ffh,018h,020h,020h,060h,0ffh,020h,020h,018h,050h,0ffh,018h,020h,028h	; 67ea  0`..  `.  .P.. (
	defb 020h,040h,0ffh	; 67fa

; ----------------------------------------------------------------------
; DATOS tabla_secuencias_b: Veinte punteros a las secuencias de esperas ENTRE
;   DISPARO Y DISPARO, que usa 0x5F99 (con sus punteros recolocados)
;   0x67fd..0x6825  (40 bytes)
DATA_tabla_secuencias_b:
	defb 025h,068h,027h,068h,02ah,068h,02eh,068h,032h,068h,037h,068h,039h,068h,03bh,068h	; 67fd  %h'h*h.h2h7h9h.h
	defb 03dh,068h,03fh,068h,025h,068h,025h,068h,025h,068h,041h,068h,045h,068h,049h,068h	; 680d  =h?h%h%h%hAhEhIh
	defb 04ch,068h,04eh,068h,050h,068h,052h,068h	; 681d  LhNhPhRh

; ----------------------------------------------------------------------
; DATOS secuencias_b: Las esperas entre disparos, tambien acabadas en 0xFF
;   0x6825..0x6854  (47 bytes)
DATA_secuencias_b:
	defb 000h,0ffh,040h,048h,0ffh,038h,030h,02ch,0ffh,020h,028h,030h,0ffh,020h,010h,018h	; 6825  ..@H.80,. (0. ..
	defb 020h,0ffh,060h,0ffh,050h,0ffh,030h,0ffh,028h,0ffh,020h,0ffh,030h,028h,038h,0ffh	; 6835   .`.P.0.(. .0(8.
	defb 028h,020h,030h,0ffh,020h,018h,0ffh,01ah,0ffh,016h,0ffh,010h,0ffh,0feh,0ffh	; 6845  ( 0. ..........

; ======================================================================
; CODIGO 0x6854..0x6916  (194 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL ENEMIGO GRANDE. Va en dos mitades: el CUERPO lo pinta el fondo (las tiras de tipo 18 y 19, caracteres 0xB0-0xEC, unicas del mapa) y encima van CUATRO (o dos) SPRITES de 0xE150, que son las piezas a las que se dispara. 0x6854 lo arranca tres pasos antes de que el cuerpo entre en pantalla: en el indice 0x47 del mapa el gigante 1 (el cuerpo llega en 0x4A) y en 0xE7 el 2 (llega en 0xEA).
; ----------------------------------------------------------------------
EPISODIO_GIGANTE:		; Un paso del episodio del enemigo grande (0xE140)
	ld a,(0e003h)		;6854   ; el episodio del gigante se mueve una vez cada 16 fotogramas
	and 00fh		;6857
	ret nz			;6859
	ld hl,0e140h		;685a   ; 0xE140 lleva el episodio en los dos bits de abajo
	ld a,(hl)			;685d
	and 003h		;685e
	dec a			;6860
	jp z,GIGANTE_EPISODIO_1		;6861
	dec a			;6864   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp z,GIGANTE_EPISODIO_2		;6865
	dec a			;6868
	jp z,GIGANTE_EPISODIO_3		;6869
	ld a,(0e1d1h)		;686c   ; 0xE1D1 es el indice del mapa: en 0x47 arranca el gigante 1 y en 0xE7 el 2
	ld c,000h		;686f
	cp 047h		;6871   ; tres pasos antes de que el cuerpo entre en pantalla (llega en 0x4A)
	jr nz,MIRA_EL_SEGUNDO		;6873
	inc c			;6875
MIRA_EL_SEGUNDO:		; La posicion 0xE7 del mapa saca el gigante numero 2
	cp 0e7h		;6876   ; y lo mismo para el segundo (llega en 0xEA)
	jr nz,ARRANCA_GIGANTE		;6878
	ld c,002h		;687a
ARRANCA_GIGANTE:		; Marca el episodio, el gigante y sus contadores
	ld a,c			;687c   ; fuera de esas dos posiciones no pasa nada
	and a			;687d
	ret z			;687e
	ld (hl),001h		;687f   ; episodio 1: el gigante esta de camino
	ld (0e1d6h),a		;6881   ; 0xE1D6 dice cual de los dos es
	inc hl			;6884
	ld (hl),000h		;6885   ; 0xE141 el fotograma y 0xE142 a cero
	inc hl			;6887
	ld (hl),000h		;6888
	inc hl			;688a
	dec a			;688b   ; el gigante 1 lleva cuatro piezas...
	ld a,004h		;688c
	jr z,PREPARA_PIEZAS		;688e
	ld a,002h		;6890   ; ...y el 2 solo dos
PREPARA_PIEZAS:		; Cuantas piezas y cuanto aguantan
	ld (hl),a			;6892   ; 0xE143 son las piezas que quedan por romper
	ld hl,02000h		;6893   ; 0xE1D7 el fotograma del cuerpo y 0xE1D8 su cuenta atras
	ld (0e1d7h),hl		;6896
	ld hl,0e150h		;6899   ; las piezas viven en 0xE150, ocho bytes cada una
	ld a,c			;689c
	dec a			;689d
	ld b,004h		;689e
	ld de,06916h		;68a0   ; las cuatro posiciones del gigante 1...
	jr z,VIDA_DE_LAS_PIEZAS		;68a3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,0691eh		;68a5   ; ...o las dos del 2
	ld b,002h		;68a8
VIDA_DE_LAS_PIEZAS:		; Lo que aguanta cada pieza baja con la dificultad
	ld a,c			;68aa
	dec a			;68ab
	ld c,020h		;68ac   ; el gigante 1 aguanta 0x20 impactos por pieza y el 2 solo 0x14
	jr z,REPARTE_VIDA		;68ae
	ld c,014h		;68b0
REPARTE_VIDA:		; Deja la vida de las piezas en 0xE144 y 0xE1B1
	ld a,(0e1d3h)		;68b2   ; cada vuelta de dificultad le quita cuatro impactos
	add a,a			;68b5
	add a,a			;68b6
	sub c			;68b7
	neg		;68b8
	ld (0e144h),a		;68ba   ; 0xE144 y 0xE1B1 llevan lo que aguanta cada pieza
	ld (0e1b1h),a		;68bd
	xor a			;68c0
	ld (0e1deh),a		;68c1   ; 0xE1DE: el aviso del final aun no ha sonado
MONTA_GIGANTE:		; Rellena las cuatro (o dos) piezas de 0xE150
	ld (hl),012h		;68c4   ; byte +0: el tipo de la pieza, que arranca en 0x12
	inc hl			;68c6
	ld (hl),001h		;68c7   ; byte +1 a 1
	inc hl			;68c9
	ld a,(de)			;68ca   ; bytes +2 y +3: la fila y la columna de la tabla
	ld (hl),a			;68cb
	inc de			;68cc
	inc hl			;68cd
	ld a,(de)			;68ce
	ld (hl),a			;68cf
	inc de			;68d0
	inc hl			;68d1
	inc hl			;68d2
	inc hl			;68d3
	ld (hl),0bch		;68d4   ; bytes +6 y +7: patron 0xBC y color 6
	inc hl			;68d6
	ld (hl),006h		;68d7
	inc hl			;68d9
	djnz MONTA_GIGANTE		;68da
	ld a,091h		;68dc   ; 0x91 es la musica del gigante
	jp 0c82bh		;68de   ; DISCO: al gancho (pide_1) en vez de `jp PIDE_SONIDO`
GIGANTE_EPISODIO_1:		; Cuenta ocho pasos y pasa al episodio 2
	inc hl			;68e1   ; 0xE141 cuenta los pasos
	inc (hl)			;68e2
	ld a,(hl)			;68e3
	cp 008h		;68e4   ; a los ocho pasos empieza el episodio 2, que es cuando se ve
	ret c			;68e6
	dec hl			;68e7
	ld (hl),002h		;68e8
	ret			;68ea
GIGANTE_EPISODIO_2:		; Mantiene sonando la musica del gigante
	ld hl,0e032h		;68eb   ; el canal C es el que lleva la musica del gigante
	ld a,(hl)			;68ee
	cp 091h		;68ef   ; si ya suena la 0x91, nada que hacer
	ret z			;68f1
	ld a,088h		;68f2   ; y si no suena la 0x88, se pide
	cp (hl)			;68f4
	call nz,0c82bh		;68f5   ; DISCO: al gancho (pide_1) en vez de `call nz,PIDE_SONIDO`
	ret			;68f8
GIGANTE_EPISODIO_3:		; Cuenta 0x3F pasos y cierra el episodio
	inc hl			;68f9   ; 0xE141 cuenta los pasos del episodio 3
	inc (hl)			;68fa
	ld a,(hl)			;68fb
	cp 03fh		;68fc   ; a los 0x3F pasos el gigante se acaba
	jr c,GIGANTE_SUENA_UNA_VEZ		;68fe
	dec hl			;6900
	xor a			;6901
	ld (hl),a			;6902
	ld (0e1d9h),a		;6903   ; y la carga de sus caracteres vuelve a cero
	ret			;6906
GIGANTE_SUENA_UNA_VEZ:		; A los 0x14 pasos suena una sola vez
	cp 014h		;6907   ; a los 0x14 pasos suena el aviso
	ret nz			;6909
	ld hl,0e1deh		;690a
	ld a,(hl)			;690d   ; 0xE1DE evita que suene mas de una vez
	and a			;690e
	ret nz			;690f
	inc (hl)			;6910
	ld a,096h		;6911   ; 0x96 es ese aviso
	jp 0c82bh		;6913   ; DISCO: al gancho (pide_1) en vez de `jp PIDE_SONIDO`

; ----------------------------------------------------------------------
; DATOS posiciones_gigante_1: Cuatro parejas de fila y columna: el gigante 1
;   son cuatro piezas en cuadro
;   0x6916..0x691e  (8 bytes)
DATA_posiciones_gigante_1:
	defb 00bh,04ch	; 6916
	defb 00bh,064h	; 6918
	defb 023h,04ch	; 691a
	defb 023h,064h	; 691c

; ----------------------------------------------------------------------
; DATOS posiciones_gigante_2: Dos parejas de fila y columna: el gigante 2 son
;   dos piezas
;   0x691e..0x6922  (4 bytes)
DATA_posiciones_gigante_2:
	defb 01bh,024h	; 691e
	defb 01bh,094h	; 6920

; ======================================================================
; CODIGO 0x6922..0x69f1  (207 bytes)
; ======================================================================


MUEVE_GIGANTE:		; Coloca las piezas del gigante en las fichas de sprite
	call RECORRE_PIEZAS		;6922   ; primero el color de cada pieza...
	call PASO_EXPLOSIONES		;6925   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | ...y luego sus explosiones
	ld hl,0e150h		;6928
	ld b,004h		;692b
	ld a,(0e1d6h)		;692d   ; cuatro piezas el gigante 1 y dos el 2
	dec a			;6930
	jr z,COLOCA_PIEZAS		;6931
	ld b,002h		;6933
COLOCA_PIEZAS:		; Reparte las piezas por la pantalla segun el fotograma
	ld a,(0e141h)		;6935   ; 0xE141 es el fotograma de bajada
	cp 020h		;6938   ; pasado el 0x20 las piezas ya no se colocan
	ret nc			;693a
	add a,a			;693b   ; ocho pixeles por paso: 32 pasos son 256 pixeles
	add a,a			;693c
	add a,a			;693d
	ld c,a			;693e
PIEZA_COLOCA:		; Coloca una pieza, o la manda fuera si se sale
	ld a,(hl)			;693f   ; pieza rota, nada que colocar
	inc l			;6940
	inc l			;6941
	and a			;6942
	jr z,PIEZA_FUERA		;6943
	ld a,(hl)			;6945   ; byte +2: la fila de la tabla, mas la bajada
	add a,c			;6946
	sub 040h		;6947
	ld e,a			;6949
	sub 0c0h		;694a   ; entre las filas 0xC0 y 0xDF la pieza no se ve
	cp 020h		;694c
	jr nc,PIEZA_GUARDA		;694e
PIEZA_FUERA:		; La pieza se sale: fila 0xC3, o sea apagada
	ld e,0c3h		;6950   ; fila 0xC3: fuera de la pantalla
PIEZA_GUARDA:		; Deja la fila y la columna de la pieza
	inc l			;6952
	ld a,(hl)			;6953   ; byte +3: la columna
	inc l			;6954
	ld (hl),e			;6955   ; bytes +4 y +5: la fila y la columna de verdad, las que se miran
	inc l			;6956
	ld (hl),a			;6957
	inc l			;6958   ; ocho bytes a la pieza siguiente
	inc l			;6959
	inc l			;695a
	djnz PIEZA_COLOCA		;695b
	ret			;695d
GIGANTE_A_SPRITES:		; Copia las piezas a los atributos de sprite
	ld hl,0e154h		;695e   ; de cada pieza se copian los bytes +4 a +7
	ld de,0e0c4h		;6961   ; 0xE0C4 es la ficha 5: el gigante usa las fichas 5 a 8
	ld b,004h		;6964
	ld a,(0e1d6h)		;6966   ; cuatro piezas o dos
	dec a			;6969
	jr z,COPIA_UNA_PIEZA		;696a
	ld b,002h		;696c
COPIA_UNA_PIEZA:		; Cuatro bytes de la pieza a los atributos de sprite
	push bc			;696e
	ld bc,00004h		;696f   ; fila, columna, patron y color
	ldir		;6972
	ld a,004h		;6974   ; y cuatro bytes hasta la pieza siguiente
	call SUMA_A_HL		;6976
	pop bc			;6979
	djnz COPIA_UNA_PIEZA		;697a
	ret			;697c
MARCA_EXPLOSION:		; Enciende la explosion que corresponde a esta pieza
	ld a,l			;697d   ; la pieza esta en 0xE150 mas ocho por pieza
	sub 050h		;697e
	and 0f8h		;6980   ; se queda el numero de pieza...
	rra			;6982
	rra			;6983
	rra			;6984
	ld hl,0e145h		;6985   ; ...y con el, su explosion en 0xE145
	call SUMA_A_HL		;6988
	ld (hl),010h		;698b   ; 0x10 fotogramas de explosion
	ret			;698d
PASO_EXPLOSIONES:		; Un paso de las cuatro explosiones del gigante
	ld hl,0e145h		;698e   ; las cuatro explosiones de 0xE145
	ld ix,0e150h		;6991   ; y las cuatro piezas de 0xE150
	ld de,00008h		;6995
	ld b,004h		;6998
EXPLOSION_PASO:		; Baja la cuenta y elige el patron de la explosion
	ld a,(hl)			;699a   ; explosion a cero: esta pieza no explota
	and a			;699b
	jr z,EXPLOSION_SIGUIENTE		;699c
	dec a			;699e
	ld (hl),a			;699f
	jr z,PIEZA_TIPO		;69a0   ; agotada la cuenta, la pieza vuelve o desaparece
	cp 004h		;69a2   ; patron 0x94 al principio y 0x9C al final
	ld a,094h		;69a4
	jr nc,EXPLOSION_PATRON_PIEZA		;69a6
	ld a,09ch		;69a8
EXPLOSION_PATRON_PIEZA:		; Deja el patron y el color de la explosion
	ld (ix+006h),a		;69aa   ; byte +6 el patron y +7 el color 11
	ld (ix+007h),00bh		;69ad
EXPLOSION_SIGUIENTE:		; Pasa a la explosion siguiente
	inc hl			;69b1
	add ix,de		;69b2   ; ocho bytes a la pieza siguiente
	djnz EXPLOSION_PASO		;69b4
	ret			;69b6
PIEZA_VUELVE:		; La explosion se acaba: la pieza vuelve a su patron
	call PATRON_GIGANTE		;69b7   ; acabada la explosion, la pieza recupera su color
	jr EXPLOSION_SIGUIENTE		;69ba
PATRON_GIGANTE:		; Elige el COLOR de la pieza segun su tipo
	ld a,(ix+000h)		;69bc   ; byte +0: el tipo, que arranca en 0x12
	sub 012h		;69bf
	exx			;69c1
	ld hl,069f1h		;69c2   ; la tabla de colores de 0x69F1
	call SUMA_A_HL		;69c5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e003h)		;69c8
	bit 4,a		;69cb   ; cada 32 fotogramas la pieza parpadea...
	ld a,(hl)			;69cd
	jr z,GUARDA_PATRON_PIEZA		;69ce
	ld a,001h		;69d0   ; ...poniendose del color 1, o sea negra
GUARDA_PATRON_PIEZA:		; Deja el color de la pieza y su patron fijo 0xBC
	exx			;69d2
	ld (ix+007h),a		;69d3   ; byte +7: el color
	ld (ix+006h),0bch		;69d6   ; byte +6: el patron, que siempre es 0xBC
	ret			;69da
PIEZA_TIPO:		; El tipo de la ultima pieza depende de cual sea el gigante
	ld a,(0e1d6h)		;69db   ; la ultima pieza del gigante 1 es la 0x14...
	dec a			;69de
	ld c,014h		;69df
	jr z,PIEZA_MIRA_TIPO		;69e1
	ld c,017h		;69e3   ; ...y la del 2 la 0x17
PIEZA_MIRA_TIPO:		; Compara el tipo de la pieza con el ultimo
	ld a,(ix+000h)		;69e5   ; con cualquier otro tipo la pieza sigue ahi
	cp c			;69e8
	jr c,PIEZA_VUELVE		;69e9
	ld (ix+000h),000h		;69eb   ; y la ultima desaparece del todo
	jr EXPLOSION_SIGUIENTE		;69ef

; ----------------------------------------------------------------------
; DATOS tabla_color_pieza_gigante: COLOR de cada pieza del gigante (base
;   0x69F1, indice el tipo menos 0x12); el patron es siempre 0xBC, y cada 32
;   fotogramas la pieza se pone del color 1, o sea negra
;   0x69f1..0x69f7  (6 bytes)
DATA_tabla_color_pieza_gigante:
	defb 006h,00ah,00bh,007h,004h,000h	; 69f1

; ======================================================================
; CODIGO 0x69f7..0x6a2c  (53 bytes)
; ======================================================================


RECORRE_PIEZAS:		; Da su color a cada pieza viva
	ld a,(0e1d6h)		;69f7   ; cuatro piezas o dos
	ld b,004h		;69fa
	dec a			;69fc
	jr z,PIEZA_IX		;69fd
	ld b,002h		;69ff
PIEZA_IX:		; Apunta IX a la primera pieza
	ld ix,0e150h		;6a01   ; las piezas de 0xE150
PIEZA_PATRON_PASO:		; Una pieza, si esta viva
	ld a,(ix+000h)		;6a05   ; pieza a cero: ya no esta
	and a			;6a08
	jr z,PIEZA_IX_SIGUIENTE		;6a09
	call PATRON_GIGANTE		;6a0b   ; le da su color
PIEZA_IX_SIGUIENTE:		; Ocho bytes mas alla esta la pieza siguiente
	ld de,00008h		;6a0e   ; ocho bytes a la siguiente
	add ix,de		;6a11
	djnz PIEZA_PATRON_PASO		;6a13
	ret			;6a15
RITMO_GIGANTE:		; Cuenta atras entre fotogramas del gigante
	ld hl,0e1d7h		;6a16   ; 0xE1D7 el fotograma del cuerpo y 0xE1D8 su cuenta
	ld a,(hl)			;6a19
	inc hl			;6a1a
	dec (hl)			;6a1b   ; mientras quede cuenta, el cuerpo no cambia
	ret nz			;6a1c
	ld de,06a2ch		;6a1d   ; cada fotograma tiene su propia espera
	call SUMA_A_DE		;6a20   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;6a23
	ld (hl),a			;6a24
	dec hl			;6a25
	ld a,(hl)			;6a26   ; y el fotograma del cuerpo da la vuelta cada cuatro
	inc a			;6a27
	and 003h		;6a28
	ld (hl),a			;6a2a
	ret			;6a2b

; ----------------------------------------------------------------------
; DATOS tabla_ritmo_gigante: Cuatro esperas, 0x1F, 0x5F, 0x1F y 0x7F, que se
;   van alternando
;   0x6a2c..0x6a30  (4 bytes)
DATA_tabla_ritmo_gigante:
	defb 01fh,05fh,01fh,07fh	; 6a2c

; ======================================================================
; CODIGO 0x6a30..0x6a5e  (46 bytes)
; ======================================================================


PINTA_GIGANTE:		; Repinta las dos o tres celdas que se animan del cuerpo del gigante
	ld a,(0e1d6h)		;6a30   ; 0xE1D6 dice cual de los dos gigantes
	ld c,a			;6a33
	ld hl,0e1d7h		;6a34
	ld a,(hl)			;6a37   ; el cuerpo solo se repinta con el fotograma 1 o el 3
	inc hl			;6a38
	dec a			;6a39
	jr z,RITMO_AL_REVES		;6a3a
	cp 002h		;6a3c
	ret nz			;6a3e
	ld a,(hl)			;6a3f   ; la cuenta atras, partida por cuatro, elige el guion
	rra			;6a40
	rra			;6a41
	and 006h		;6a42
	jr ELIGE_GUION_GIGANTE		;6a44
RITMO_AL_REVES:		; El gigante 1 recorre sus fotogramas al reves
	ld a,(hl)			;6a46   ; el gigante 1 recorre los cuatro guiones al reves
	rra			;6a47
	rra			;6a48
	and 006h		;6a49
	sub 006h		;6a4b
	neg		;6a4d
ELIGE_GUION_GIGANTE:		; Elige la lista de guiones segun el gigante
	ld hl,06a5eh		;6a4f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | los cuatro guiones del gigante 1...
	dec c			;6a52
	jr z,PINTA_EL_GUION		;6a53
	ld hl,06a8eh		;6a55   ; ...o los del 2
PINTA_EL_GUION:		; Coge el guion y lo vuelca en la tabla de nombres
	call LEE_PUNTERO		;6a58   ; dos bytes por guion
	jp PINTA_GUION		;6a5b

; ----------------------------------------------------------------------
; DATOS tabla_guiones_gigante_1: Cuatro guiones de tabla de nombres, uno por
;   fotograma del gigante 1 (con sus punteros recolocados)
;   0x6a5e..0x6a66  (8 bytes)
DATA_tabla_guiones_gigante_1:
	defb 066h,06ah,070h,06ah,07ah,06ah,084h,06ah	; 6a5e  fjpjzj.j

; ----------------------------------------------------------------------
; DATOS guiones_gigante_1: Los cuatro guiones: dos tiras de dos celdas en las
;   filas 3 y 4, columnas 11 y 12
;   0x6a66..0x6a8e  (40 bytes)
DATA_guiones_gigante_1:
	defb 06bh,038h,0c5h,0c6h,0feh,08bh,038h,0c7h,0c8h,0ffh,06bh,038h,0c9h,0cah,0feh,08bh	; 6a66  k8....8...k8....
	defb 038h,0cbh,0cch,0ffh,06bh,038h,0cdh,0ceh,0feh,08bh,038h,0cfh,0d0h,0ffh,06bh,038h	; 6a76  8...k8....8...k8
	defb 0e7h,0e8h,0feh,08bh,038h,0e9h,0eah,0ffh	; 6a86  ....8...

; ----------------------------------------------------------------------
; DATOS tabla_guiones_gigante_2: Cuatro guiones para el gigante 2 (con sus
;   punteros recolocados)
;   0x6a8e..0x6a96  (8 bytes)
DATA_tabla_guiones_gigante_2:
	defb 096h,06ah,0a2h,06ah,0aeh,06ah,0bah,06ah	; 6a8e  .j.j.j.j

; ----------------------------------------------------------------------
; DATOS guiones_gigante_2: Los cuatro guiones: dos tiras de tres celdas en las
;   filas 4 y 5, columnas 11 a 13
;   0x6a96..0x6ac6  (48 bytes)
DATA_guiones_gigante_2:
	defb 08bh,038h,0e2h,0e9h,0e2h,0feh,0abh,038h,0ebh,0ebh,0ebh,0ffh,08bh,038h,0e2h,0e3h	; 6a96  .8.....8.....8..
	defb 0e2h,0feh,0abh,038h,0ebh,0e1h,0ebh,0ffh,08bh,038h,0e5h,0ech,0e4h,0feh,0abh,038h	; 6aa6  ...8.....8.....8
	defb 0ebh,0e1h,0ebh,0ffh,08bh,038h,0ech,0ech,0ech,0feh,0abh,038h,0e1h,0e1h,0e1h,0ffh	; 6ab6  .....8.....8....

; ======================================================================
; CODIGO 0x6ac6..0x6cd3  (525 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL SONIDO. Tres canales, 14 bytes de estado por canal desde 0xE01A.
; ----------------------------------------------------------------------
PIDE_SONIDO:		; Pide el sonido A, pero solo con partida en marcha
	ex af,af'			;6ac6   ; el codigo se aparca en el registro alterno mientras se hacen las comprobaciones
	ld a,(0e002h)		;6ac7   ; sin partida en marcha no hay efectos
	and 040h		;6aca
	ret z			;6acc
	ld a,(0e1ddh)		;6acd   ; ni con el avion muriendo: 0xE1DD deja sonar solo su explosion
	and a			;6ad0
	ret nz			;6ad1
	ex af,af'			;6ad2
L_6AD3:
	di			;6ad3   ; DISCO: 1 bytes distintos del cartucho, con bytes de mas o de menos (tras PONE_SONIDO)
PONE_SONIDO:		; Reparte el sonido A entre los canales que le tocan
	ld c,a			;6ad4   ; C guarda el codigo entero, con sus bits 6 y 7
	and 03fh		;6ad5   ; el codigo es A y 0x3F: los bits 6 y 7 no cuentan
	ld b,002h		;6ad7   ; B es cuantos canales se van a ocupar, menos uno
	ld hl,0e032h		;6ad9
	cp 009h		;6adc   ; menos de 9: un canal, el C, en 0xE032
	jr c,UN_CANAL		;6ade
	ld hl,0e026h		;6ae0
	cp 00ch		;6ae3   ; de 9 a 11: un canal, el B, en 0xE026
	jr c,UN_CANAL		;6ae5
	cp 011h		;6ae7   ; el 17: dos canales, el B y el C
	jr z,REPARTE_CANALES		;6ae9
	ld hl,0e01ah		;6aeb
	cp 013h		;6aee   ; de 12 a 18: un canal, el A, en 0xE01A
	jr c,UN_CANAL		;6af0
	inc b			;6af2   ; de 19 en adelante: los tres canales
	jr REPARTE_CANALES		;6af3
UN_CANAL:		; Un solo canal para este sonido
	dec b			;6af5   ; un solo canal
REPARTE_CANALES:		; Compara prioridades y reparte el sonido por los canales
	ld a,(hl)			;6af6   ; no se pisa un sonido con codigo mas alto que el que se pide
	and 03fh		;6af7
	ld e,a			;6af9
	ld a,c			;6afa   ; el codigo que se pide, sin los bits de arriba
	and 03fh		;6afb
	cp e			;6afd
	ret c			;6afe
	add a,a			;6aff   ; dos bytes por sonido
	ld de,06cddh		;6b00   ; la base es 0x6CDD, dos bytes antes de la tabla: el indice es 2*codigo
	call SUMA_A_DE		;6b03   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec hl			;6b06   ; del codigo (+2) hacia atras, al arranque del canal
	dec hl			;6b07
MONTA_CANAL:		; Deja el codigo y el puntero del guion en un canal
	ld (hl),001h		;6b08   ; byte +0: la cuenta de la nota, que arranca en 1 para que suene ya
	inc hl			;6b0a
	ld (hl),001h		;6b0b   ; byte +1: la duracion
	inc hl			;6b0d
	ld (hl),c			;6b0e   ; byte +2: el codigo del sonido
	inc hl			;6b0f
	ld a,(de)			;6b10   ; bytes +3 y +4: el puntero del guion
	ld (hl),a			;6b11
	inc hl			;6b12
	inc de			;6b13
	ld a,(de)			;6b14
	ld (hl),a			;6b15
	ld a,008h		;6b16   ; doce bytes por canal
	add a,l			;6b18
	ld l,a			;6b19
	inc de			;6b1a   ; y los guiones de los canales de un mismo sonido van seguidos en la tabla
	djnz MONTA_CANAL		;6b1b
	ei			;6b1d   ; DISCO: al gancho en vez de el cartucho
	ret			;6b1e
REPITE_O_ACABA:		; Un 0xFE del guion: repite el bloque o pasa al siguiente
	inc hl			;6b1f   ; detras del 0xFE viene cuantas veces se repite
	ld a,(ix+009h)		;6b20   ; byte +9: las vueltas dadas
	inc a			;6b23
	cp (hl)			;6b24
	jp z,CALLA_CANAL		;6b25   ; dadas todas, el canal calla
	jp m,ENCADENA_SONIDO		;6b28   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y si no, se vuelve a lanzar el mismo sonido desde el principio
	dec a			;6b2b
ENCADENA_SONIDO:		; Encadena el sonido que sigue en el guion
	ex af,af'			;6b2c
	ld a,(ix+002h)		;6b2d
	push bc			;6b30
	ld d,001h		;6b31   ; D a 1 enciende la mezcla
	call L_6AD3		;6b33   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | el mismo codigo otra vez: eso rearranca el guion
	pop bc			;6b36
	ex af,af'			;6b37
	ld (ix+009h),a		;6b38   ; byte +9: una vuelta mas
	ret			;6b3b
MEZCLA_PSG:		; Enciende o apaga el tono y el ruido de este canal
	ld a,(0e03ch)		;6b3c   ; 0xE03C es la copia del registro 7 del PSG, el de la mezcla
	ld e,a			;6b3f
	ld a,c			;6b40   ; de C (1, 3 o 5) saca el numero de canal: 1, 2 o 4
	cp 001h		;6b41
	jr z,MEZCLA_BITS		;6b43
	dec a			;6b45
MEZCLA_BITS:		; Coloca los bits de tono y ruido de este canal
	rlca			;6b46   ; tres rotaciones lo llevan a los bits de ruido: 8, 16 o 32
	rlca			;6b47
	rlca			;6b48
	dec d			;6b49   ; con D a 1 se enciende, y si no se apaga
	jr z,MEZCLA_ENCIENDE		;6b4a
	cpl			;6b4c   ; el complemento apaga solo ese bit
	and e			;6b4d
	jr MEZCLA_AJUSTA		;6b4e
MEZCLA_ENCIENDE:		; Enciende los bits que tocan
	or e			;6b50
MEZCLA_AJUSTA:		; Ajusta el ruido para que tono y ruido no se pisen
	set 2,a		;6b51   ; el tono del canal C se apaga si su ruido esta encendido...
	bit 5,a		;6b53
	jr z,CORTA_SONIDO		;6b55
	res 2,a		;6b57   ; ...y se vuelve a encender si no
	set 0,a		;6b59   ; lo mismo con el canal A
	bit 3,a		;6b5b
	jr z,CORTA_SONIDO		;6b5d
	res 0,a		;6b5f
CORTA_SONIDO:		; Escribe el byte de mezcla en el registro 7 del PSG
	ld (0e03ch),a		;6b61   ; el registro 7 del PSG lleva los seis bits de tono y ruido
	ld e,a			;6b64
	ld a,007h		;6b65
	jp 00093h		;6b67   ; BIOS WRTPSG - Writes data to PSG-register
VUELCA_SONIDO:		; Un paso de los tres canales y volcado al PSG
	ld a,(0e03ch)		;6b6a   ; la mezcla de antes, tal cual: esto solo la vuelve a escribir
	call CORTA_SONIDO		;6b6d
	ld c,001h		;6b70   ; C arranca en 1: el registro de periodo del canal A
	ld ix,0e018h		;6b72   ; IX apunta dos bytes antes del codigo, o sea al byte +0 del canal
	exx			;6b76
	ld b,003h		;6b77   ; tres canales
	ld de,0000ch		;6b79   ; doce bytes de un canal al siguiente
CANAL_PASO:		; Un paso de un canal, y salta al siguiente
	exx			;6b7c
	ld a,(ix+002h)		;6b7d   ; byte +2: el codigo; a cero, el canal esta mudo
	or a			;6b80
	call nz,CANAL_ACTIVO		;6b81
	inc c			;6b84   ; dos mas en C: del registro 1 al 3 y del 3 al 5
	inc c			;6b85
	exx			;6b86
	add ix,de		;6b87
	djnz CANAL_PASO		;6b89
	ret			;6b8b
CANAL_ACTIVO:		; Un canal que suena: baja su cuenta y sigue el guion
	bit 6,a		;6b8c   ; bit 6 del codigo: los que lo llevan no tocan la mezcla
	ld d,001h		;6b8e
	call z,MEZCLA_PSG		;6b90
	ld a,(ix+002h)		;6b93   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | bit 7 del codigo: guion largo, con sobre de volumen
	or a			;6b96
	jp m,BAJA_EL_VOLUMEN		;6b97
	dec (ix+000h)		;6b9a   ; mientras dure la nota no se lee nada mas
	ret nz			;6b9d
LEE_ORDEN:		; Lee la siguiente orden del guion del canal
	ld l,(ix+003h)		;6b9e   ; bytes +3 y +4: por donde va el guion
	ld h,(ix+004h)		;6ba1
	ld a,(hl)			;6ba4
	cp 0feh		;6ba5   ; 0xFE repite el sonido
	jp z,REPITE_O_ACABA		;6ba7
	jr nc,CALLA_CANAL		;6baa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	bit 7,(ix+002h)		;6bac   ; los guiones largos tienen sus propias ordenes
	jp nz,ORDEN_LARGA		;6bb0
	and 0f0h		;6bb3   ; 0x2n cambia la duracion de las notas que vienen
	cp 020h		;6bb5
	ld a,(hl)			;6bb7
	jr nz,ORDEN_RUIDO		;6bb8
	and 00fh		;6bba   ; el nibble bajo es la duracion
	ld (ix+001h),a		;6bbc
	inc hl			;6bbf
	ld a,(hl)			;6bc0
ORDEN_RUIDO:		; 0x1n: pone el periodo del ruido y enciende el sobre
	ld b,a			;6bc1   ; B se queda el byte por si no era una orden
	and 0f0h		;6bc2
	cp 010h		;6bc4   ; 0x1n pone el periodo del ruido
	jr nz,ORDEN_NOTA		;6bc6
	ld a,(hl)			;6bc8
	and 01fh		;6bc9   ; los cinco bits de abajo son el periodo del ruido
	ld e,a			;6bcb
	ld a,c			;6bcc   ; en el canal C el periodo va tal cual
	cp 003h		;6bcd
	jr z,ORDEN_RUIDO_MANDA		;6bcf
	inc hl			;6bd1
	bit 4,(hl)		;6bd2   ; bit 4 del byte siguiente: si esta puesto, el periodo no se toca
	ld b,(hl)			;6bd4
	jr nz,ORDEN_RUIDO_ATRAS		;6bd5
	ld a,e			;6bd7
	sub 010h		;6bd8   ; y si no, se le restan 16
	ld e,a			;6bda
ORDEN_RUIDO_ATRAS:		; Retrocede al byte de la orden
	dec hl			;6bdb   ; el dec hl devuelve el puntero al byte de la orden
ORDEN_RUIDO_MANDA:		; Manda el periodo del ruido y el sobre al PSG
	ld a,006h		;6bdc   ; registro 6 del PSG: el periodo del ruido
	call 00093h		;6bde   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00dh		;6be1   ; registro 13: el sobre, en modo 15
	ld e,00fh		;6be3
	call 00093h		;6be5   ; BIOS WRTPSG - Writes data to PSG-register
	ld d,000h		;6be8   ; D a 0 apaga la mezcla de este canal
	call MEZCLA_PSG		;6bea
	inc hl			;6bed
ORDEN_NOTA:		; La nota y su duracion
	bit 6,(ix+002h)		;6bee   ; bit 6 del codigo
	jr z,NOTA_CON_PERIODO		;6bf2
	ld a,c			;6bf4
	cp 003h		;6bf5   ; el canal C se salta el atajo
	ld a,(hl)			;6bf7
	jr z,NOTA_CON_PERIODO		;6bf8
	call GUARDA_PUNTERO		;6bfa   ; los demas se quedan con la duracion y no tocan el periodo
	ld a,b			;6bfd
	jr GUARDA_VOLUMEN		;6bfe
NOTA_CON_PERIODO:		; Nota con el periodo escrito en el guion
	and 0f0h		;6c00   ; el nibble alto de la nota es el volumen...
	ld b,a			;6c02
	xor (hl)			;6c03   ; ...y el bajo, junto con el byte siguiente, el periodo de 12 bits
	ld d,a			;6c04
	inc hl			;6c05
	ld e,(hl)			;6c06
	call GUARDA_PUNTERO		;6c07   ; el puntero se guarda ya avanzado
	ex de,hl			;6c0a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call MANDA_PERIODO		;6c0b   ; manda el periodo al PSG
	ld a,b			;6c0e
	rrca			;6c0f   ; las cuatro rotaciones bajan el volumen a los bits de abajo
	rrca			;6c10
	rrca			;6c11
	rrca			;6c12
GUARDA_VOLUMEN:		; Deja el volumen y la duracion del canal
	ld h,a			;6c13   ; H lleva el volumen
	ld a,(ix+001h)		;6c14   ; byte +0: la cuenta vuelve a la duracion de +1
	ld (ix+000h),a		;6c17
	ld (ix+008h),002h		;6c1a   ; byte +8: dos pasos hasta que el volumen empiece a bajar
	jr MANDA_VOLUMEN		;6c1e
CALLA_CANAL:		; Apaga el canal y su volumen
	xor a			;6c20   ; byte +9: sin vueltas pendientes
	ld (ix+009h),a		;6c21
	ld (ix+00bh),a		;6c24   ; y byte +11: sin afinado
	ld d,001h		;6c27   ; D a 1 apaga este canal en la mezcla
	call MEZCLA_PSG		;6c29
	xor a			;6c2c
	ld (ix+002h),a		;6c2d   ; byte +2 a cero: el canal queda libre
	ld h,a			;6c30
	jr MANDA_VOLUMEN		;6c31
BAJA_EL_VOLUMEN:		; El sobre a mano: baja el volumen paso a paso
	dec (ix+000h)		;6c33   ; byte +0: lo que le queda a la nota
	jp z,LEE_ORDEN		;6c36   ; acabada, a por la orden siguiente
	dec (ix+008h)		;6c39   ; byte +8: cada dos pasos baja un punto de volumen
	ret nz			;6c3c
	ld a,(ix+007h)		;6c3d   ; byte +7: el volumen que suena ahora
	dec a			;6c40
	ret m			;6c41   ; llegado a cero ya no baja mas
	ld (ix+007h),a		;6c42
	ld h,a			;6c45
MANDA_VOLUMEN:		; Escribe el volumen del canal en el PSG
	ld a,c			;6c46   ; de C (1, 3 o 5) saca el registro de volumen: 8, 9 o 10
	rrca			;6c47
	add a,088h		;6c48
	ld e,h			;6c4a
	jp 00093h		;6c4b   ; BIOS WRTPSG - Writes data to PSG-register
ORDEN_LARGA:		; Las ordenes 0xD0, 0xE0 y 0xF0: tempo, sobre y octava
	ld a,(hl)			;6c4e   ; la orden larga: el nibble alto manda
	and 0f0h		;6c4f
	cp 0d0h		;6c51   ; 0xDn es el tempo
	ld a,(hl)			;6c53
	jr nz,ORDEN_VOLUMEN		;6c54
	and 00fh		;6c56
	ld (ix+00ah),a		;6c58   ; byte +10: el tempo
	inc hl			;6c5b
	ld a,(hl)			;6c5c
ORDEN_VOLUMEN:		; 0xFn: volumen base del canal
	cp 0f0h		;6c5d   ; 0xFn es el volumen base
	jr c,ORDEN_OCTAVA		;6c5f
	and 00fh		;6c61
	ld (ix+006h),a		;6c63   ; byte +6: el volumen base
	inc hl			;6c66
	ld a,(hl)			;6c67
ORDEN_OCTAVA:		; 0xEn: octava, o el bit de afinado si es 0xE8 o mas
	cp 0e0h		;6c68   ; 0xEn es la octava
	jr c,ORDEN_DURACION		;6c6a
	and 00fh		;6c6c
	bit 3,a		;6c6e   ; de 0xE8 en adelante no es octava, es el bit de afinado
	jr z,ORDEN_OCTAVA_GUARDA		;6c70
	ld (ix+00bh),a		;6c72   ; byte +11: el afinado
	inc hl			;6c75
	jr ORDEN_LARGA		;6c76
ORDEN_OCTAVA_GUARDA:		; Deja la octava del canal
	ld (ix+005h),a		;6c78   ; byte +5: la octava
	inc hl			;6c7b
	ld a,(hl)			;6c7c
ORDEN_DURACION:		; La duracion sale de multiplicar el tempo por el valor
	and 00fh		;6c7d   ; el nibble bajo dice cuantos tempos dura la nota
	ld b,a			;6c7f
	ld a,(ix+00ah)		;6c80   ; con el nibble a cero dura un solo tempo
	jr z,GUARDA_DURACION		;6c83
MULTIPLICA_TEMPO:		; Suma el tempo tantas veces como diga el valor
	add a,(ix+00ah)		;6c85   ; y si no, se suma el tempo tantas veces como diga
	djnz MULTIPLICA_TEMPO		;6c88
GUARDA_DURACION:		; Deja la duracion y sigue con la nota
	ld (ix+001h),a		;6c8a   ; byte +1: la duracion que queda fijada
	ld a,(hl)			;6c8d
	call GUARDA_PUNTERO		;6c8e   ; el puntero se guarda ya en el byte siguiente
	and 0f0h		;6c91   ; el nibble alto de la nota es el semitono
	rrca			;6c93
	rrca			;6c94
	rrca			;6c95
	rrca			;6c96
	ld b,a			;6c97
	sub 00ch		;6c98   ; el semitono 0x0C es un silencio: volumen cero
	jr z,NOTA_GUARDA_VOLUMEN		;6c9a
	ld a,(ix+006h)		;6c9c   ; y los demas arrancan con el volumen base
NOTA_GUARDA_VOLUMEN:		; Deja el volumen de arranque de la nota
	ld (ix+007h),a		;6c9f   ; byte +7: el volumen de arranque
	call GUARDA_VOLUMEN		;6ca2
	ld a,b			;6ca5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,06cd3h		;6ca6   ; los doce semitonos de 0x6CD3
	call SUMA_A_HL		;6ca9
	ld l,(hl)			;6cac
	ld h,000h		;6cad
	ld a,(ix+005h)		;6caf   ; byte +5: la octava
	or a			;6cb2
	jr z,MANDA_PERIODO		;6cb3
	ld b,a			;6cb5
SUBE_OCTAVA:		; Dobla el periodo por cada octava
	add hl,hl			;6cb6   ; doblar el periodo es bajar una octava
	djnz SUBE_OCTAVA		;6cb7
	ld a,(ix+00bh)		;6cb9   ; byte +11: el afinado sube el periodo en uno
	or a			;6cbc
	jr z,MANDA_PERIODO		;6cbd
	inc hl			;6cbf
MANDA_PERIODO:		; Escribe el periodo de 12 bits en los dos registros del PSG
	ld a,c			;6cc0   ; registro 1, 3 o 5: la parte alta del periodo
	ld e,h			;6cc1
	call 00093h		;6cc2   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,c			;6cc5   ; y el de al lado, la parte baja
	dec a			;6cc6
	ld e,l			;6cc7
	jp 00093h		;6cc8   ; BIOS WRTPSG - Writes data to PSG-register
GUARDA_PUNTERO:		; Deja el puntero del guion en el canal
	inc hl			;6ccb   ; bytes +3 y +4: por donde se ha quedado el guion
	ld (ix+003h),l		;6ccc
	ld (ix+004h),h		;6ccf
	ret			;6cd2

; ----------------------------------------------------------------------
; DATOS tabla_de_notas: Los doce semitonos de una octava; las demas octavas
;   salen de doblar
;   0x6cd3..0x6cdf  (12 bytes)
DATA_tabla_de_notas:
	defb 06ah,064h,05fh,059h,054h,050h,04bh,047h,043h,03fh,03ch,038h	; 6cd3  jd_YTPKGC?<8

; ----------------------------------------------------------------------
; DATOS tabla_de_sonidos: Un puntero por codigo de sonido (base 0x6CDD,
;   codigos del 1 al 31); los sonidos de varios canales ocupan huecos seguidos
;   (con sus punteros recolocados)
;   0x6cdf..0x6d1d  (62 bytes)
DATA_tabla_de_sonidos:
	defb 03fh,06dh,098h,06dh,05dh,06dh,07bh,06dh,075h,06eh,047h,06dh,05bh,06eh,0b0h,070h	; 6cdf  ?m.m]m{munGm[n.p
	defb 020h,06dh,00dh,06fh,086h,06eh,02dh,06dh,0d6h,06dh,0beh,06dh,0e8h,06dh,0d6h,06eh	; 6cef   m.o.n-m.m.m.m.n
	defb 064h,070h,0a9h,070h,021h,06fh,024h,06fh,068h,06fh,0cch,06fh,0cdh,06fh,0e1h,06fh	; 6cff  dp.p!o$oho.o.o.o
	defb 0fah,06fh,01dh,070h,040h,070h,0a0h,06eh,01dh,06dh,01dh,06dh,01dh,06dh	; 6d0f  .o.p@p.n.m.m.m

; ----------------------------------------------------------------------
; DATOS guiones_de_sonido: Los guiones de los 31 sonidos y melodias, uno por
;   canal
;   0x6d1d..0x70ec  (975 bytes)
DATA_guiones_de_sonido:
	defb 0ffh,0feh,0ffh,0d1h,0fdh,0e2h,050h,0e1h,090h,0e2h,020h,0e1h,090h,0c0h,0feh,002h	; 6d1d  ......P... .....
	defb 021h,0d0h,0c0h,0c0h,0d0h,0c0h,0e0h,0c0h,0f0h,0b1h,000h,0b1h,010h,0b1h,020h,0b1h	; 6d2d  !............. .
	defb 030h,0ffh,0d2h,0fdh,0e3h,040h,050h,060h,050h,0ffh,022h,0d0h,070h,021h,0c0h,072h	; 6d3d  0....@P`P.".p!.r
	defb 0b0h,070h,0c0h,050h,022h,0b0h,052h,0a0h,050h,0b0h,050h,0a0h,052h,090h,050h,0ffh	; 6d4d  .p.P".R.P.P.R.P.
	defb 021h,080h,0a0h,090h,098h,0a0h,090h,0b0h,088h,022h,0b0h,088h,0b0h,078h,0b0h,070h	; 6d5d  !........"...x.p
	defb 0b0h,078h,0b0h,080h,021h,0b0h,088h,0a0h,090h,090h,098h,080h,0a0h,0ffh,0d1h,0fbh	; 6d6d  .x..!...........
	defb 0e3h,010h,030h,060h,080h,0a0h,0fch,0e2h,000h,020h,040h,060h,080h,090h,0b0h,070h	; 6d7d  ..0`..... @`...p
	defb 050h,030h,010h,0fbh,0e3h,0a0h,080h,060h,030h,010h,0ffh,023h,0a0h,040h,0a0h,044h	; 6d8d  P0.....`0..#.@.D
	defb 0a0h,048h,0a0h,04bh,0a0h,050h,0b0h,055h,0b0h,05ah,0b0h,060h,0b0h,068h,0b0h,070h	; 6d9d  .H.K.P.U.Z.`.h.p
	defb 0b0h,078h,0b0h,080h,0b0h,088h,0b0h,090h,0b0h,098h,0b0h,0a0h,0b0h,0a8h,0b0h,0b0h	; 6dad  .x..............
	defb 0ffh,0d1h,0fdh,0e1h,000h,030h,060h,030h,060h,080h,0a0h,0e0h,000h,020h,040h,0c2h	; 6dbd  .....0`0`.... @.
	defb 0e1h,0b0h,080h,060h,030h,060h,030h,000h,0ffh,021h,0f0h,01ch,080h,01ch,080h,01ch	; 6dcd  ...`0`0..!......
	defb 0e0h,01ch,0c0h,01ch,0b0h,01ch,0a0h,01ch,090h,01ch,0ffh,0d1h,0fbh,0e3h,020h,000h	; 6ddd  .............. .
	defb 030h,010h,040h,020h,050h,030h,060h,040h,070h,050h,080h,060h,090h,070h,0a0h,080h	; 6ded  0.@ P0`@pP.`.p..
	defb 0b0h,090h,0fch,0e2h,000h,0e3h,000h,0e3h,0a0h,0e2h,010h,0e3h,0b0h,0e2h,020h,000h	; 6dfd  .............. .
	defb 030h,010h,040h,020h,050h,030h,060h,040h,070h,050h,080h,060h,090h,070h,0a0h,080h	; 6e0d  0.@ P0`@pP.`.p..
	defb 0b0h,090h,0fdh,0e1h,000h,0e2h,0a0h,0e1h,010h,0e2h,0b0h,0e1h,020h,000h,030h,010h	; 6e1d  ............ .0.
	defb 040h,020h,050h,030h,060h,040h,070h,050h,080h,060h,090h,070h,0a0h,080h,0b0h,090h	; 6e2d  @ P0`@pP.`.p....
	defb 0e0h,000h,0e1h,0a0h,0e0h,010h,0e1h,0b0h,0e0h,020h,000h,030h,010h,040h,020h,050h	; 6e3d  ......... .0.@ P
	defb 030h,060h,040h,070h,050h,080h,060h,090h,070h,0a0h,080h,0b0h,090h,0ffh,021h,01fh	; 6e4d  0`@pP.`.p.....!.
	defb 00ah,01bh,01ch,017h,00eh,013h,01ah,022h,000h,021h,011h,00ah,014h,01ch,016h,00eh	; 6e5d  .......".!......
	defb 01ah,01bh,01eh,00ah,022h,000h,0feh,002h,0d1h,0fdh,0e2h,070h,0fch,040h,0fbh,000h	; 6e6d  ...."......p.@..
	defb 0fdh,070h,0fch,040h,0fbh,000h,0c0h,0feh,006h,022h,0d0h,05fh,0c0h,061h,0b0h,05fh	; 6e7d  .p.@....."._.a._
	defb 0d0h,04bh,0c0h,04dh,0b0h,04bh,0d0h,05fh,0c0h,061h,0b0h,05fh,0d0h,03fh,0c0h,041h	; 6e8d  .K.M.K._.a._.?.A
	defb 0b0h,03fh,0ffh,022h,01dh,01fh,00eh,00fh,01ch,01fh,00eh,00fh,01bh,01eh,00dh,00eh	; 6e9d  .?."............
	defb 01ah,01eh,00dh,00eh,019h,01dh,00ch,00dh,018h,01ch,00bh,00ch,019h,01bh,00ah,00bh	; 6ead  ................
	defb 01ah,01ah,009h,00ah,01bh,019h,008h,009h,01ch,018h,007h,008h,01dh,017h,006h,005h	; 6ebd  ................
	defb 01eh,016h,005h,006h,01fh,015h,004h,005h,0ffh,022h,01dh,00fh,000h,00eh,01ch,00fh	; 6ecd  ........."......
	defb 000h,00eh,01bh,00eh,000h,00dh,01ah,00eh,000h,00dh,019h,00dh,000h,00ch,018h,00ch	; 6edd  ................
	defb 000h,00bh,019h,00bh,000h,00ah,01ah,00ah,000h,009h,01bh,009h,000h,008h,01ch,008h	; 6eed  ................
	defb 000h,007h,01dh,007h,000h,006h,01eh,006h,000h,005h,01fh,005h,000h,004h,0ffh,0ffh	; 6efd  ................
	defb 022h,0d0h,0cah,0d0h,0c8h,000h,000h,0d0h,0cah,0c0h,0c8h,000h,000h,0b0h,0cbh,0b0h	; 6f0d  "...............
	defb 0cah,0a0h,0c8h,0ffh,0d3h,0c0h,0e8h,0d6h,0fch,0e2h,000h,050h,070h,0e1h,000h,0e2h	; 6f1d  ...........Pp...
	defb 070h,050h,000h,050h,070h,0e1h,000h,0e2h,070h,050h,040h,090h,0b0h,0e1h,040h,0e2h	; 6f2d  pP.Pp...pP@...@.
	defb 0b0h,090h,040h,090h,0b0h,0e1h,040h,0e2h,0b0h,090h,000h,050h,070h,0e1h,000h,0e2h	; 6f3d  ..@...@....Pp...
	defb 070h,050h,000h,050h,070h,0e1h,000h,0e2h,070h,050h,040h,090h,0b0h,0e1h,040h,0e2h	; 6f4d  pP.Pp...pP@...@.
	defb 0b0h,090h,040h,090h,0b0h,0e1h,040h,0e2h,0b0h,090h,0ffh,0d3h,0fch,0e3h,000h,0c0h	; 6f5d  ..@...@.........
	defb 000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h	; 6f6d  ................
	defb 000h,0c0h,000h,0c0h,000h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h	; 6f7d  ......@.@.@.@.@.
	defb 040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,000h,0c0h	; 6f8d  @.@.@.@.@.@.@...
	defb 000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h	; 6f9d  ................
	defb 000h,0c0h,000h,0c0h,000h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h	; 6fad  ......@.@.@.@.@.
	defb 040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,0ffh,0e8h	; 6fbd  @.@.@.@.@.@.@...
	defb 0d4h,0c2h,0fch,0e1h,026h,0c0h,046h,0c0h,056h,0c0h,042h,0c0h,052h,0c0h,076h,0c0h	; 6fcd  ....&.F.V.B.R.v.
	defb 046h,0c0h,05fh,0ffh,0d4h,0c2h,0fdh,0e2h,096h,0c0h,0b6h,0c0h,0e1h,006h,0c0h,0e2h	; 6fdd  F._.............
	defb 0b2h,0c0h,0e1h,002h,0c0h,026h,0c0h,0e2h,0b6h,0c0h,0e1h,00fh,0ffh,0d7h,0c3h,0fch	; 6fed  .....&..........
	defb 0e1h,020h,010h,020h,040h,050h,040h,020h,010h,020h,050h,040h,070h,050h,040h,020h	; 6ffd  . . @P@ . P@pP@
	defb 010h,0d8h,021h,0dah,0e2h,091h,0dbh,071h,0dch,0a1h,0d6h,020h,090h,0e1h,025h,0ffh	; 700d  ..!....q... ..%.
	defb 0d7h,0c3h,0fch,0e3h,021h,091h,090h,070h,050h,040h,050h,070h,0a0h,090h,070h,050h	; 701d  ....!..pP@Pp..pP
	defb 040h,0e2h,020h,0d8h,0e3h,090h,0e2h,050h,0dah,020h,040h,0dbh,0e3h,0a0h,070h,0dch	; 702d  @. ....P. @...p.
	defb 041h,024h,0ffh,0d7h,0c3h,0fbh,0e2h,090h,070h,090h,0a0h,0e1h,000h,0e2h,0a0h,090h	; 703d  A$......p.......
	defb 070h,090h,0e1h,000h,0e2h,0a0h,0e1h,020h,000h,0e2h,0a0h,090h,070h,0d8h,091h,0dah	; 704d  p...... ....p...
	defb 051h,0dbh,041h,0dch,071h,054h,0ffh,0d1h,0fdh,0e1h,070h,0c3h,070h,0c3h,070h,0c3h	; 705d  Q.A.qT....p.p.p.
	defb 070h,0c3h,070h,0c3h,070h,0c3h,070h,0c3h,070h,0c3h,0a0h,0c3h,0a0h,0c3h,0a0h,0c3h	; 706d  p.p.p.p.p.......
	defb 0a0h,0c3h,0a0h,0c3h,0a0h,0c3h,0a0h,0c3h,0a0h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h	; 707d  ..........`.`.`.
	defb 060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h	; 708d  `.`.`.`.`.`.`.`.
	defb 060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,0feh,002h,0d8h,0fdh,0e3h,074h	; 709d  `.`.`.`.`......t
	defb 0a4h,069h,0ffh,0d4h,0fdh,0e3h,052h,072h,082h,0a2h,0b2h,0a2h,082h,072h,0d2h,0e2h	; 70ad  .i....Rr.....r..
	defb 050h,0c0h,050h,0c0h,050h,0c0h,070h,0c0h,070h,0c0h,070h,0c0h,080h,0c0h,080h,0c0h	; 70bd  P.P.P.p.p.p.....
	defb 080h,0c0h,0a0h,0c0h,0a0h,0c0h,0a0h,0c0h,0b0h,0c0h,0b0h,0c0h,0b0h,0c0h,0a0h,0c0h	; 70cd  ................
	defb 0a0h,0c0h,0a0h,0c0h,080h,0c0h,080h,0c0h,080h,0c0h,070h,0c0h,070h,0c0h,070h	; 70dd  ..........p.p.p

; ----------------------------------------------------------------------
; DATOS fin_sonidos: el 0xFF que cierra el ultimo guion de sonido
;   0x70ec..0x70ed  (1 bytes)
DATA_fin_sonidos:
	defb 0ffh	; 70ec

; ----------------------------------------------------------------------
; DATOS patrones_sprites: los 1536 bytes de los patrones de sprite (192 de
;   8x8, 48 sprites de 16x16) YA DESCOMPRIMIDOS: lo que el guion del cartucho
;   (0x4F1B, 1049 bytes) dejaba en la VRAM 0x1800; CARGA_SPRITES los copia tal
;   cual (BC = 0x600)
;   0x70ed..0x76ed  (1536 bytes)
DATA_patrones_sprites:
	defb 001h,001h,000h,000h,000h,001h,001h,004h,00ch,01ch,03ch,07dh,07dh,06dh,001h,001h	; 70ed  ..........<}}m..	DISCO: datos distintos del cartucho (datos relleno) (desde 0x70ED, 7 bytes)
	defb 080h,080h,000h,000h,000h,080h,080h,020h,030h,038h,03ch,0beh,0beh,0b6h,080h,080h	; 70fd  ....... 08<.....	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x70FF, 5 bytes)
	defb 001h,001h,001h,003h,003h,003h,017h,01fh,0dfh,0bfh,0ffh,0ffh,0ffh,0ffh,003h,001h	; 710d  ................	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x710D, 162 bytes)
	defb 080h,080h,080h,0c0h,0c0h,0c0h,0e8h,0f8h,0f9h,0fdh,0ffh,0ffh,0ffh,0ffh,0c0h,080h	; 711d  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 712d  ................
	defb 080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 713d  ................
	defb 00ch,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 714d  ................
	defb 030h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 715d  00..............
	defb 001h,001h,005h,065h,065h,065h,065h,044h,044h,004h,006h,002h,002h,000h,000h,000h	; 716d  ...eeeeDD.......
	defb 000h,000h,040h,04ch,04ch,04ch,04ch,044h,044h,040h,0c0h,080h,080h,000h,000h,000h	; 717d  ..@LLLLDD@......
	defb 001h,003h,003h,01fh,01fh,01fh,01fh,01fh,00fh,00fh,00fh,007h,001h,001h,001h,001h	; 718d  ................
	defb 000h,080h,080h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0e0h,0c0h,000h,000h,000h,000h	; 719d  ................
	defb 000h,000h,01fh,01eh,000h,000h,03fh,000h,0feh,000h,03fh,000h,000h,01eh,01fh,000h	; 71ad  ......?...?.....	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x71BC, 130 bytes)
	defb 000h,000h,080h,000h,000h,000h,0e0h,038h,000h,038h,0e0h,000h,000h,000h,080h,000h	; 71bd  .......8.8......
	defb 000h,000h,000h,000h,01fh,01fh,01fh,07fh,07fh,07fh,01fh,01fh,01fh,000h,000h,000h	; 71cd  ................
	defb 000h,000h,000h,000h,000h,0e0h,0f0h,0f0h,0ffh,0f0h,0f0h,0e0h,000h,000h,000h,000h	; 71dd  ................
	defb 000h,000h,000h,001h,001h,003h,002h,022h,022h,032h,032h,032h,032h,002h,000h,000h	; 71ed  .......""2222...
	defb 000h,000h,000h,040h,040h,050h,020h,022h,022h,0a5h,0a5h,0a5h,0a5h,0a0h,080h,080h	; 71fd  ...@@P "".......
	defb 000h,000h,000h,000h,002h,007h,007h,007h,00fh,00fh,00fh,00fh,00fh,001h,001h,000h	; 720d  ................
	defb 080h,080h,080h,080h,0a0h,0f0h,0f0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f8h,0c0h,0c0h,000h	; 721d  ................
	defb 000h,001h,000h,000h,000h,007h,01ch,000h,01ch,007h,000h,000h,000h,001h,000h,000h	; 722d  ................
	defb 000h,0f8h,078h,000h,000h,0fch,000h,07fh,000h,0fch,000h,000h,078h,0f8h,000h,000h	; 723d  ..x.........x...	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x724B, 77 bytes)
	defb 000h,000h,000h,000h,007h,00fh,00fh,0ffh,00fh,00fh,007h,000h,000h,000h,000h,000h	; 724d  ................
	defb 000h,000h,000h,0f8h,0f8h,0f8h,0feh,0feh,0feh,0f8h,0f8h,0f8h,000h,000h,000h,000h	; 725d  ................
	defb 000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h	; 726d  ................
	defb 000h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h	; 727d  ................
	defb 003h,006h,006h,007h,003h,001h,001h,001h,001h,001h,001h,003h,007h,006h,006h,003h	; 728d  ................
	defb 0c0h,060h,060h,0e0h,0c0h,080h,080h,080h,080h,080h,080h,0c0h,0e0h,060h,060h,0c0h	; 729d  .``..........``.	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x72A2, 66 bytes)
	defb 000h,000h,000h,018h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 72ad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,00ch,000h,000h	; 72bd  ................
	defb 000h,000h,01ch,026h,02eh,03eh,01dh,003h,008h,000h,000h,000h,000h,000h,000h,000h	; 72cd  ...&.>..........
	defb 000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0e0h,05ch,03eh,03ah,032h,01ch,000h	; 72dd  ..........\>:2..	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x72EC, 104 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h,000h,000h,000h,000h	; 72ed  .......``.......
	defb 000h,000h,000h,000h,000h,000h,000h,006h,006h,000h,000h,000h,000h,000h,000h,000h	; 72fd  ................
	defb 000h,000h,000h,000h,000h,070h,0f8h,09fh,09fh,0f8h,070h,000h,000h,000h,000h,000h	; 730d  .....p....p.....
	defb 000h,000h,000h,000h,000h,00eh,01fh,0f9h,0f9h,01fh,00eh,000h,000h,000h,000h,000h	; 731d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,030h,000h,000h	; 732d  ............ 0..
	defb 000h,000h,000h,018h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 733d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,007h,03ah,07ch,05ch,04ch,038h,000h	; 734d  ..........:|\L8.	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x735C, 42 bytes)
	defb 000h,000h,038h,064h,074h,07ch,0b8h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h	; 735d  ..8dt|..........
	defb 000h,000h,000h,000h,000h,000h,002h,001h,001h,002h,000h,000h,000h,000h,000h,000h	; 736d  ................
	defb 000h,000h,000h,000h,000h,000h,040h,080h,080h,040h,000h,000h,000h,000h,000h,000h	; 737d  ......@..@......
	defb 000h,000h,000h,000h,009h,007h,005h,00eh,00eh,005h,007h,009h,000h,000h,000h,000h	; 738d  ................	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x7399, 8 bytes)
	defb 000h,000h,000h,000h,090h,0e0h,0a0h,070h,070h,0a0h,0e0h,090h,000h,000h,000h,000h	; 739d  .......pp.......	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x73A9, 4 bytes)
	defb 080h,0bch,0b7h,0b6h,0b6h,0f2h,01ch,003h,000h,000h,000h,000h,000h,000h,000h,000h	; 73ad  ................	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x73B5, 40 bytes)
	defb 000h,003h,0c3h,0fbh,0dbh,0dbh,0dbh,01bh,0c3h,07bh,00bh,003h,003h,001h,001h,001h	; 73bd  .........{......
	defb 000h,0c0h,0c3h,0dfh,0dbh,0dbh,0dbh,0d8h,0c3h,0deh,0d0h,0c0h,0c0h,080h,080h,080h	; 73cd  ................
	defb 001h,03dh,0edh,06dh,06dh,061h,04fh,038h,0c0h,000h,000h,000h,000h,000h,000h,000h	; 73dd  .=.mmaO8........	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x73E6, 65 bytes)
	defb 000h,000h,000h,000h,000h,003h,01eh,0b6h,0b6h,0b6h,0b0h,087h,0fch,0c0h,000h,000h	; 73ed  ................
	defb 000h,003h,003h,00bh,07bh,0dbh,0dbh,0dbh,0c3h,01bh,0fbh,0c3h,003h,001h,001h,001h	; 73fd  ....{...........
	defb 000h,0c0h,0c0h,0d0h,0deh,0dbh,0dbh,0dbh,0c3h,0d8h,0dfh,0c3h,0c0h,080h,080h,080h	; 740d  ................
	defb 000h,000h,000h,000h,000h,0c0h,078h,06dh,06dh,06dh,00dh,0e1h,03fh,003h,000h,000h	; 741d  ......xmmm..?...
	defb 046h,067h,078h,05eh,05eh,062h,062h,05eh,05eh,062h,062h,036h,01ah,00fh,006h,003h	; 742d  Fgx^^bb^^bb6....
	defb 0c4h,0cch,03ch,0f4h,0f4h,08ch,08ch,0d8h,0f4h,08ch,08ch,0d8h,0b0h,0e0h,0c0h,080h	; 743d  ..<.............
	defb 000h,000h,020h,033h,03dh,021h,001h,00dh,01dh,00dh,005h,001h,001h,001h,001h,000h	; 744d  .. 3=!..........	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x7458, 7 bytes)
	defb 000h,000h,004h,0cch,09ch,084h,080h,0b0h,0b8h,0b0h,0a0h,080h,080h,080h,080h,000h	; 745d  ................	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x7468, 70 bytes)
	defb 000h,000h,000h,007h,007h,03fh,03fh,03fh,03fh,03fh,01fh,01fh,00fh,003h,000h,000h	; 746d  .....?????......
	defb 000h,000h,000h,020h,0fch,0fch,0fch,0fch,0fch,0fch,0f8h,0f8h,0f0h,0c0h,000h,000h	; 747d  ... ............
	defb 000h,000h,000h,000h,000h,000h,003h,003h,003h,003h,001h,000h,000h,000h,000h,000h	; 748d  ................
	defb 000h,000h,000h,000h,000h,080h,0c0h,0c0h,0c0h,0c0h,080h,000h,000h,000h,000h,000h	; 749d  ................
	defb 000h,00ch,01ch,034h,064h,04ch,0fch,0ech,0ech,0fch,04ch,064h,034h,01ch,00ch,000h	; 74ad  ...4dL....Ld4...
	defb 000h,030h,038h,02ch,026h,032h,03fh,037h,037h,03fh,032h,026h,02ch,038h,030h,000h	; 74bd  .08,&2?77?2&,80.	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x74CC, 34 bytes)
	defb 000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,000h,000h,000h,000h,000h	; 74cd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 74dd  ................
	defb 000h,006h,00eh,01ah,032h,026h,06eh,07ah,07ah,06eh,026h,032h,01ah,00eh,006h,000h	; 74ed  ....2&nzzn&2....
	defb 000h,0c0h,0e0h,0b0h,098h,0c8h,0ech,0bch,0bch,0ech,0c8h,098h,0b0h,0e0h,0c0h,000h	; 74fd  ................	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x750C, 21 bytes)
	defb 000h,000h,000h,000h,000h,000h,003h,00fh,00fh,003h,000h,000h,000h,000h,000h,000h	; 750d  ................
	defb 000h,000h,000h,000h,010h,0f0h,0d0h,050h,050h,0d0h,0f0h,010h,000h,000h,000h,000h	; 751d  .......PP.......	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x7529, 98 bytes)
	defb 000h,000h,000h,000h,000h,000h,001h,003h,003h,001h,000h,000h,000h,000h,000h,000h	; 752d  ................
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,000h	; 753d  ................
	defb 082h,0d6h,0bah,0bah,07ch,038h,038h,038h,038h,038h,038h,038h,038h,038h,010h,000h	; 754d  ....|888888888..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 755d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 756d  ................
	defb 082h,0d5h,0bah,0bah,07ch,038h,038h,038h,038h,038h,038h,038h,038h,038h,010h,000h	; 757d  ....|888888888..
	defb 000h,040h,031h,018h,00fh,016h,00bh,007h,003h,00dh,033h,006h,008h,014h,008h,000h	; 758d  .@1.......3.....
	defb 000h,042h,004h,09ch,0b0h,0f4h,0b8h,0f0h,058h,0e5h,060h,030h,018h,088h,004h,042h	; 759d  .B......X.`0...B
	defb 080h,044h,032h,03fh,01eh,00bh,013h,024h,01eh,022h,044h,009h,006h,018h,030h,040h	; 75ad  .D2?...$."D...0@
	defb 082h,084h,0c8h,05ch,058h,030h,09ch,00fh,07ch,030h,0dch,0c8h,0d4h,045h,042h,001h	; 75bd  ...\X0..|0...EB.
	defb 000h,080h,000h,000h,000h,001h,004h,011h,002h,000h,001h,008h,000h,000h,000h,000h	; 75cd  ................	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x75CF, 18 bytes)
	defb 000h,000h,000h,000h,080h,004h,000h,040h,068h,0c0h,000h,004h,000h,080h,000h,000h	; 75dd  .......@h.......
	defb 001h,018h,030h,000h,046h,004h,0c0h,080h,004h,00eh,006h,042h,0c8h,060h,003h,087h	; 75ed  ..0.F......B.`..
	defb 001h,018h,00ch,044h,000h,060h,031h,003h,000h,018h,030h,000h,004h,00ch,018h,000h	; 75fd  ...D.`1...0.....	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x760C, 33 bytes)
	defb 000h,000h,000h,000h,000h,0c4h,04ah,04ah,04ah,04ah,04ah,044h,000h,000h,000h,000h	; 760d  ......JJJJJD....
	defb 000h,000h,000h,000h,000h,044h,0aah,0aah,0aah,0aah,0aah,044h,000h,000h,000h,000h	; 761d  .....D.....D....
	defb 003h,00fh,01fh,034h,012h,00ah,005h,000h,000h,002h,005h,006h,000h,001h,000h,000h	; 762d  ...4............
	defb 0c0h,0f0h,0f8h,02ch,048h,050h,0a0h,000h,000h,040h,0a0h,060h,000h,080h,000h,000h	; 763d  ...,HP...@.`....	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x764B, 37 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,01bh,007h,00fh,00fh,00fh,00fh,00fh,007h,01eh	; 764d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0d8h,0e0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,078h	; 765d  ...............x
	defb 000h,000h,000h,004h,01ah,012h,012h,006h,01ch,011h,015h,015h,011h,03fh,000h,000h	; 766d  .............?..	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x767B, 54 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,054h,054h,054h,024h,0dch,000h,000h	; 767d  .........TTT$...
	defb 000h,000h,000h,03ch,036h,036h,036h,03ch,03ch,03fh,03fh,03fh,03fh,03fh,000h,000h	; 768d  ...<666<<?????..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0fch,0fch,0fch,0fch,0fch,000h,000h	; 769d  ................
	defb 000h,000h,000h,000h,008h,00fh,00bh,00ah,00ah,00bh,00fh,008h,000h,000h,000h,000h	; 76ad  ................	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x76B9, 24 bytes)
	defb 000h,000h,000h,000h,000h,000h,0c0h,0f0h,0f0h,0c0h,000h,000h,000h,000h,000h,000h	; 76bd  ................
	defb 000h,000h,000h,000h,003h,007h,00dh,00bh,00fh,00fh,007h,003h,000h,000h,000h,000h	; 76cd  ................	DISCO: datos distintos del cartucho (datos patrones_sprites) (desde 0x76D9, 2343 bytes)
	defb 000h,000h,000h,000h,0c0h,060h,0f0h,0f0h,0f0h,0f0h,0e0h,0c0h,000h,000h,000h,000h	; 76dd  .....`..........

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta 0x8000 (la imagen sigue en los sectores
;   0x110-0x117)
;   0x76ed..0x8000  (2323 bytes)
DATA_76ED:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 76ed  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 76fd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 770d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 771d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 772d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 773d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 774d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 775d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 776d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 777d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 778d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 779d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77ad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77cd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77dd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77ed  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77fd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 780d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 781d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 782d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 783d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 784d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 785d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 786d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 787d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 788d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 789d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78ad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78cd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78dd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78ed  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78fd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 790d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 791d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 792d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 793d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 794d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 795d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 796d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 797d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 798d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 799d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79ad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79cd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79dd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79ed  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79fd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a0d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a2d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a4d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a5d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a6d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a8d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7aad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7abd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7acd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7add  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7aed  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7afd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b0d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b2d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b4d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b5d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b6d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b8d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bbd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bcd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bdd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bed  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bfd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c0d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c2d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c4d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c5d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c6d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c8d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cbd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ccd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cdd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ced  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cfd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d0d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d2d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d4d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d5d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d6d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d8d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dbd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dcd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ddd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ded  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dfd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e0d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e2d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e4d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e5d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e6d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e8d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ead  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ebd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ecd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7edd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7eed  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7efd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f0d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f2d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f4d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f5d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f6d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f8d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fbd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fcd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fdd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fed  ................
	defb 000h,000h,000h	; 7ffd

; ======================================================================
; CODIGO 0x8000..0x803f  (63 bytes)
; ======================================================================


APAGA_FICHAS:		; Pone las 32 fichas de sprite de 0xE0B0 fuera de la pantalla
	ld hl,0e0b0h		;8000   ; 32 fichas de cuatro bytes son 128
	ld b,080h		;8003
L_8005:
	ld (hl),0e0h		;8005   ; 0xE0 en la fila deja la ficha fuera de la pantalla
	inc hl			;8007
	djnz L_8005		;8008
	ret			;800a
SPRITES_A_VRAM:		; Vuelca los atributos: nueve fichas fijas y una tanda que rota
	ld hl,03b00h		;800b   ; las nueve primeras fichas (dos del avion, tres de las balas y cuatro del gigante) van siempre delante
	ld de,0e0b0h		;800e
	ld bc,00024h		;8011   ; 0x24 bytes son nueve fichas
	call copia_a_vram		;8014   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,03b24h		;8017   ; de la ficha 9 en adelante van los objetos
	call prepara_escritura		;801a
	ld a,(0e003h)		;801d   ; el fotograma elige por donde empieza la tanda: 0, 1, 2 o 3
	and 003h		;8020
	ld b,a			;8022
	add a,a			;8023   ; tres bytes por tanda
	add a,b			;8024
	ld c,004h		;8025   ; cuatro tandas seguidas de la tabla de siete
	ld hl,0803fh		;8027
	call SUMA_A_HL		;802a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_802D:
	ld b,(hl)			;802d   ; primer byte: cuantos bytes lleva la tanda
	inc hl			;802e
	ld e,(hl)			;802f   ; y detras, de donde salen
	inc hl			;8030
	ld d,(hl)			;8031
	inc hl			;8032
L_8033:
	ld a,(de)			;8033   ; los bytes van derechos al puerto del VDP
	inc de			;8034
	exx			;8035
	out (c),a		;8036
	exx			;8038
	djnz L_8033		;8039
	dec c			;803b   ; cuatro tandas y fuera
	jr nz,L_802D		;803c
	ret			;803e

; ----------------------------------------------------------------------
; DATOS tabla_tandas_sprites: Siete tandas de cuantas fichas y de donde salen,
;   que 0x800B alterna segun el fotograma
;   0x803f..0x8054  (21 bytes)
DATA_tabla_tandas_sprites:
	defb 018h,0d4h,0e0h	; 803f
	defb 018h,0ech,0e0h	; 8042
	defb 018h,004h,0e1h	; 8045
	defb 014h,01ch,0e1h	; 8048
	defb 018h,0d4h,0e0h	; 804b
	defb 018h,0ech,0e0h	; 804e
	defb 018h,004h,0e1h	; 8051

; ======================================================================
; CODIGO 0x8054..0x80ae  (90 bytes)
; ======================================================================


CARGA_SPRITES:		; Descomprime los patrones de sprite en 0x1800
	ld hl,01800h		;8054
	ld de,070edh		;8057   ; DISCO: 27 bytes distintos del cartucho, con bytes de mas o de menos (tras CARGA_SPRITES)
	ld bc,00600h		;805a
	call copia_a_vram		;805d
	ret			;8060
CARGA_PAISAJE:		; Descomprime los caracteres del paisaje y sus colores (en el cartucho, 0x6D84)
	ld de,080aeh		;8061   ; el guion de los caracteres del paisaje...
	ld hl,02200h		;8064   ; ...que van a 0x2200, o sea al caracter 0x40 (direcciones del cartucho)
	call DESC_TRES		;8067
	ld de,0830fh		;806a   ; y sus colores a 0x0200 (direcciones del cartucho)
	ld hl,00200h		;806d
	jp DESC_TRES		;8070
CARGA_GIGANTE:		; Carga los caracteres del enemigo grande que toque
	ld hl,0e1d9h		;8073   ; 0xE1D9 dice por que paso va la carga
	ld a,(hl)			;8076
	and a			;8077   ; con cero, espera al episodio 1 del gigante
	jr nz,L_8082		;8078
	ld a,(0e140h)		;807a
	dec a			;807d
	ret nz			;807e
	ld (hl),001h		;807f   ; y entonces arranca la carga
	ret			;8081
L_8082:
	dec a			;8082   ; la carga se hace un fotograma despues, para no cargar con el fondo
	ret nz			;8083
	inc (hl)			;8084
	ld de,083c2h		;8085
	ld a,(0e1d6h)		;8088   ; DISCO: 38 bytes distintos del cartucho, con bytes de mas o de menos (tras CARGA_GIGANTE_PASO)
	dec a			;808b
	jr z,L_8091		;808c
	ld de,08792h		;808e
L_8091:
	ld hl,02580h		;8091
	ld bc,001e8h		;8094
	push af			;8097
	call copia_tres		;8098
	pop af			;809b
	ld de,085aah		;809c
	jr z,L_80A4		;809f
	ld de,0897ah		;80a1
L_80A4:
	ld hl,00580h		;80a4
	ld bc,001e8h		;80a7
	call copia_tres		;80aa
	ret			;80ad

; ----------------------------------------------------------------------
; DATOS patrones_paisaje: Guion comprimido: 832 bytes (104 caracteres, del
;   0x40 al 0xA7) a 0x2200 en los tres tercios
;   0x80ae..0x830f  (609 bytes)
DATA_patrones_paisaje:
	defb 0fdh,000h,000h,019h,00eh,020h,0c0h,008h,004h,012h,002h,004h,044h,00ch,008h,020h	; 80ae  ..... ......D..
	defb 000h,008h,04ch,082h,080h,040h,010h,008h,000h,000h,042h,000h,010h,000h,002h,000h	; 80be  ..L..@....B.....
	defb 008h,000h,000h,080h,004h,04bh,03eh,000h,006h,000h,041h,026h,01ch,000h,020h,090h	; 80ce  .....K>...A&.. .
	defb 010h,000h,080h,0e0h,0e0h,0f8h,0fch,0fch,0feh,0feh,0fch,0fch,0f8h,0e0h,0e0h,080h	; 80de  ................
	defb 000h,000h,001h,007h,007h,01fh,03fh,03fh,07fh,07fh,03fh,03fh,01fh,007h,007h,001h	; 80ee  ......??..??....
	defb 000h,0ffh,07fh,07fh,03fh,03fh,00fh,001h,000h,000h,001h,001h,003h,01fh,03fh,07fh	; 80fe  ....??........?.
	defb 07fh,0ffh,0feh,0fch,0f0h,0f0h,0f0h,0e0h,0c0h,000h,080h,080h,0c0h,0f8h,0fch,0feh	; 810e  ................
	defb 0feh,003h,007h,007h,00fh,00fh,03fh,07fh,0ffh,03fh,01fh,007h,003h,001h,003h,000h	; 811e  ......?..?......
	defb 0d4h,0fch,0f8h,0e0h,0c0h,080h,000h,000h,000h,080h,0c0h,0c0h,0e0h,0f8h,0fch,0feh	; 812e  ................
	defb 0ffh,000h,000h,018h,004h,04eh,08bh,005h,000h,07fh,07fh,03fh,03fh,01fh,00fh,003h	; 813e  .....N.....??...
	defb 003h,003h,007h,007h,00fh,00fh,03fh,07fh,0ffh,080h,080h,0a8h,040h,080h,080h,080h	; 814e  ......?.....@...
	defb 040h,0c0h,0f8h,01ch,036h,002h,006h,002h,015h,080h,060h,084h,073h,02ch,007h,002h	; 815e  @...6.....`.s,..
	defb 001h,0f0h,0e0h,0e0h,0c0h,0c0h,080h,080h,000h,0ffh,0fch,0e8h,0c0h,080h,0c0h,0c0h	; 816e  ................
	defb 080h,000h,080h,000h,000h,004h,080h,083h,0ffh,0f8h,0c0h,005h,000h,0b0h,004h,002h	; 817e  ................
	defb 001h,000h,084h,042h,042h,063h,020h,030h,008h,00ch,006h,002h,001h,001h,004h,00ah	; 818e  ...BBc 0........
	defb 00bh,094h,064h,08ah,072h,063h,040h,03eh,090h,04fh,028h,0afh,084h,0d6h,0f8h,003h	; 819e  ..d.rc@>.O(.....
	defb 001h,001h,001h,007h,01dh,02ah,003h,00fh,01fh,03fh,03fh,07fh,07fh,03fh,008h,001h	; 81ae  .....*...??..?..
	defb 007h,000h,0b1h,0ffh,04eh,02ah,099h,00ah,005h,002h,001h,040h,002h,028h,008h,040h	; 81be  ....N*.....@.(.@
	defb 000h,008h,002h,000h,040h,044h,010h,010h,002h,050h,044h,000h,0f6h,0bch,078h,0f1h	; 81ce  ....@D...PD...x.
	defb 0a0h,0c4h,080h,000h,031h,018h,066h,091h,043h,06dh,082h,031h,000h,00ch,040h,003h	; 81de  ....1.f.Cm.1..@.
	defb 030h,000h,066h,000h,008h,000h,081h,0e7h,006h,021h,002h,0e7h,003h,021h,001h,0e7h	; 81ee  0.f......!...!..
	defb 003h,000h,081h,0ffh,007h,000h,008h,080h,098h,0c0h,000h,000h,006h,000h,000h,030h	; 81fe  ...............0
	defb 000h,080h,0c0h,060h,0f0h,098h,0fch,066h,0d9h,001h,003h,006h,00fh,019h,03fh,066h	; 820e  ...`...f......?f
	defb 0bfh,040h,000h,040h,000h,0a9h,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,000h,000h,001h	; 821e  .@.@............
	defb 003h,007h,00fh,01fh,03fh,07fh,000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,07fh,03fh	; 822e  ....?..........?
	defb 01fh,00fh,007h,003h,001h,000h,000h,018h,03ch,016h,03eh,01ch,000h,000h,078h,006h	; 823e  ........<.>...x.
	defb 008h,092h,078h,000h,0ffh,000h,000h,000h,0ffh,000h,000h,000h,0ffh,001h,001h,001h	; 824e  ..x.............
	defb 0ffh,000h,000h,01eh,016h,002h,086h,04eh,000h,0eeh,022h,022h,0eeh,004h,000h,081h	; 825e  .......N..""....
	defb 006h,004h,000h,08bh,0c0h,000h,000h,002h,002h,000h,000h,000h,040h,040h,0ffh,00fh	; 826e  ............@@..
	defb 080h,081h,0ffh,007h,000h,081h,0ffh,00fh,001h,007h,000h,081h,0ffh,007h,001h,081h	; 827e  ................
	defb 0ffh,007h,080h,0d8h,07fh,0ffh,0eeh,022h,022h,0eeh,0ffh,0ffh,0ffh,000h,058h,07ch	; 828e  ......."".....X|
	defb 0d7h,001h,00ah,045h,03eh,000h,001h,001h,003h,01fh,03fh,07fh,07fh,000h,080h,080h	; 829e  ...E>.....?.....
	defb 0c0h,0f8h,0fch,0feh,0f7h,001h,003h,01fh,03fh,03fh,07fh,0ffh,0ffh,000h,001h,001h	; 82ae  ........??......
	defb 003h,01fh,03fh,07fh,07fh,000h,080h,080h,0c0h,0f8h,0fch,0feh,0feh,000h,001h,001h	; 82be  ..?.............
	defb 003h,01fh,03fh,07fh,07fh,000h,080h,080h,0c0h,0f8h,0fch,0feh,0feh,07fh,07fh,03fh	; 82ce  ..?............?
	defb 01fh,003h,001h,001h,000h,0feh,0feh,0fch,0f8h,0c0h,080h,080h,007h,000h,082h,00ch	; 82de  ................
	defb 013h,003h,001h,002h,003h,083h,002h,016h,01bh,003h,000h,003h,080h,092h,0d0h,0b0h	; 82ee  ................
	defb 093h,0a3h,0c3h,082h,082h,08ah,002h,001h,092h,08ah,086h,082h,082h,0a2h,080h,000h	; 82fe  ................
	defb 000h	; 830e

; ----------------------------------------------------------------------
; DATOS colores_paisaje: Guion comprimido: sus 832 bytes de color, a 0x0200 en
;   los tres tercios
;   0x830f..0x83c2  (179 bytes)
DATA_colores_paisaje:
	defb 024h,01ch,081h,013h,006h,01ch,081h,013h,004h,01ch,020h,0bch,020h,0b5h,028h,089h	; 830f  $......... . .(.
	defb 010h,068h,088h,098h,0f8h,098h,0f8h,018h,0f8h,098h,018h,008h,096h,005h,018h,043h	; 831f  .h.............C
	defb 016h,003h,096h,005h,016h,082h,0f6h,096h,005h,086h,081h,08fh,010h,0fah,088h,0f9h	; 832f  ................
	defb 0e9h,0f9h,0e9h,0f9h,0e9h,0f9h,0e9h,008h,098h,008h,0e9h,090h,098h,0e8h,098h,098h	; 833f  ................
	defb 0e8h,098h,0f8h,0f8h,0f9h,0e9h,0f9h,0e9h,0f9h,0e9h,0f9h,0e9h,010h,096h,081h,0fbh	; 834f  ................
	defb 006h,019h,082h,01ah,0fah,003h,019h,004h,01ah,081h,011h,00fh,01ah,008h,0bah,008h	; 835f  ................
	defb 068h,008h,069h,030h,000h,070h,057h,008h,0c5h,081h,075h,007h,045h,005h,075h,003h	; 836f  h.i0.pW...u.E.u.
	defb 045h,002h,075h,006h,045h,081h,075h,017h,045h,002h,075h,006h,045h,006h,067h,003h	; 837f  E.u.E.u.E.u.E.g.
	defb 047h,005h,0c7h,002h,067h,019h,0f5h,01fh,015h,007h,0f5h,083h,01fh,0beh,0f5h,003h	; 838f  G...g...........
	defb 015h,003h,0b5h,004h,0cbh,003h,01ch,081h,01bh,010h,095h,008h,096h,010h,095h,020h	; 839f  ...............
	defb 0a5h,007h,0f5h,083h,075h,040h,040h,00eh,0f0h,006h,0f4h,082h,0f0h,040h,006h,0f4h	; 83af  ....u@@......@..
	defb 002h,0f0h,000h	; 83bf

; ----------------------------------------------------------------------
; DATOS patrones_gigante_1: los 488 patrones del enemigo grande 1 (61
;   caracteres, del 0xB0 al 0xEC) YA DESCOMPRIMIDOS: el guion del cartucho
;   (0x70DE) a 0x2580; CARGA_GIGANTE los copia tal cual (BC = 0x1E8)
;   0x83c2..0x85aa  (488 bytes)
DATA_patrones_gigante_1:
	defb 001h,003h,007h,00fh,01fh,03fh,07fh,0ffh,0ffh,07fh,03fh,01fh,00fh,007h,003h,001h	; 83c2  .....?....?.....
	defb 03ch,076h,0dfh,0bdh,02bh,0f5h,05ah,03ch,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; 83d2  <v..+.Z<........
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,0f5h,0eah,0d4h,0a8h,050h,0a0h,040h,080h	; 83e2  ............P.@.
	defb 080h,040h,0a0h,050h,0a8h,0d4h,0eah,0f5h,001h,006h,00ch,018h,030h,060h,0c0h,080h	; 83f2  .@.P........0`..
	defb 080h,040h,060h,030h,038h,01ch,00eh,007h,007h,00eh,01ch,038h,030h,060h,040h,080h	; 8402  .@`08......80`@.
	defb 0ffh,002h,002h,002h,002h,002h,002h,002h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0ffh,080h	; 8412  ................	DISCO: datos distintos del cartucho (datos patrones_gigante_1) (desde 0x8413, 13 bytes)
	defb 0afh,057h,02bh,015h,00ah,005h,002h,001h,001h,002h,005h,00ah,015h,02bh,057h,0afh	; 8422  .W+..........+W.
	defb 080h,060h,030h,01ch,00eh,007h,003h,001h,001h,002h,006h,00ch,01ch,038h,070h,0e0h	; 8432  .`0..........8p.
	defb 0e0h,070h,038h,01ch,00ch,006h,002h,001h,001h,003h,007h,00eh,01ch,038h,060h,080h	; 8442  .p8..........8`.
	defb 080h,0c0h,0e0h,070h,038h,01ch,006h,001h,001h,003h,0ffh,083h,083h,083h,083h,083h	; 8452  ...p8...........	DISCO: datos distintos del cartucho (datos patrones_gigante_1) (desde 0x845D, 9 bytes)
	defb 0c0h,0c0h,0c0h,0c0h,000h,0ffh,0fbh,0d5h,03fh,068h,0c8h,0c4h,0c4h,0a2h,0b1h,08fh	; 8462  ........?h......
	defb 0fch,026h,083h,081h,087h,0b8h,0c0h,0e0h,081h,082h,084h,098h,0e1h,0c2h,064h,03fh	; 8472  .&............d?
	defb 0d8h,0e4h,0a3h,0b1h,011h,011h,012h,0fch,03fh,064h,0c2h,081h,0c1h,0bfh,087h,086h	; 8482  ........?d......
	defb 0fch,012h,021h,021h,0e1h,0e6h,0f4h,0f8h,08fh,097h,0a7h,0c3h,082h,084h,044h,03fh	; 8492  ..!!..........D?
	defb 0b0h,050h,0bch,0e3h,041h,021h,012h,0fch,03fh,064h,083h,08fh,0ffh,09dh,09fh,0beh	; 84a2  .P..A!..?d......
	defb 0fch,012h,0e1h,0f1h,0f9h,0ebh,0beh,0d4h,0bfh,0bdh,0dfh,09dh,08fh,08bh,048h,03fh	; 84b2  ..............H?
	defb 0ach,048h,0bch,06fh,0f9h,0e1h,042h,0fch,007h,007h,000h,007h,007h,007h,007h,007h	; 84c2  .H.o..B.........	DISCO: datos distintos del cartucho (datos patrones_gigante_1) (desde 0x84CD, 77 bytes)
	defb 0e0h,0e0h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,038h,038h,038h,0ffh,0ffh,0ffh,0ffh,0ffh	; 84d2  ........888.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,038h,038h,038h,007h,007h,007h,007h,007h,000h,007h,007h	; 84e2  .....888........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,000h,0e0h,0e0h,01ch,01ch,01ch,080h,080h,080h,080h,080h	; 84f2  ................
	defb 080h,080h,080h,080h,080h,01ch,01ch,01ch,0ffh,000h,000h,000h,000h,000h,000h,000h	; 8502  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,007h,006h,005h,007h,006h,007h,087h,0c0h	; 8512  ................
	defb 0e0h,0a0h,040h,0a0h,0c0h,0a0h,0e0h,0ffh,0f7h,0f7h,005h,002h,005h,006h,003h,007h	; 8522  ..@.............
	defb 0dfh,0dfh,040h,0c0h,040h,0c0h,040h,0c0h,003h,001h,000h,000h,0ffh,0ffh,05fh,037h	; 8532  ..@.@.@......._7
	defb 057h,03bh,057h,0ffh,000h,000h,001h,003h,0ebh,0d5h,0ebh,03fh,0c0h,0c0h,0c0h,0c0h	; 8542  W.W........?....	DISCO: datos distintos del cartucho (datos patrones_gigante_1) (desde 0x854E, 52 bytes)
	defb 0e0h,060h,020h,020h,020h,020h,020h,020h,080h,0c0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 8552  .`      ........
	defb 083h,083h,083h,083h,083h,003h,003h,001h,020h,020h,020h,020h,020h,01fh,07fh,0ffh	; 8562  ........     ...
	defb 002h,002h,002h,002h,002h,0feh,0feh,0ffh,03fh,07fh,0f0h,0e0h,0c0h,0c0h,0c0h,0c0h	; 8572  ........?.......
	defb 0fch,0feh,007h,003h,001h,000h,07eh,0fch,0c0h,0c0h,0c0h,0c0h,0c0h,0e0h,070h,03fh	; 8582  ......~.......p?	DISCO: datos distintos del cartucho (datos patrones_gigante_1) (desde 0x858A, 13 bytes)
	defb 0e3h,080h,000h,000h,000h,001h,002h,0fch,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; 8592  ................
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; 85a2  ........

; ----------------------------------------------------------------------
; DATOS colores_gigante_1: sus 488 bytes de color, descomprimidos (el guion
;   del cartucho que sigue al de los patrones), a 0x0580
;   0x85aa..0x8792  (488 bytes)
DATA_colores_gigante_1:
	defb 0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; 85aa  ................	DISCO: datos distintos del cartucho (datos patrones_gigante_1) (desde 0x85AA, 491 bytes)
	defb 01eh,01eh,01eh,01eh,016h,019h,01eh,01eh,045h,045h,045h,045h,045h,045h,045h,045h	; 85ba  ........EEEEEEEE
	defb 045h,045h,045h,045h,045h,045h,045h,045h,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 85ca  EEEEEEEE........
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 85da  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 85ea  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 85fa  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 860a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 861a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 862a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 863a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 864a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 865a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 866a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 867a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,019h	; 868a  ................
	defb 01eh,01eh,01eh,01eh,01eh,019h,019h,01eh,01eh,019h,01eh,01eh,01eh,01eh,01eh,01eh	; 869a  ................
	defb 019h,01eh,019h,016h,01eh,01eh,01eh,01eh,04fh,04fh,04fh,0efh,0efh,01fh,04fh,04fh	; 86aa  ........OOO...OO
	defb 04fh,04fh,04fh,0efh,0efh,01fh,04fh,04fh,0e4h,0e4h,0e4h,0f1h,0f1h,0f1h,0f1h,0f1h	; 86ba  OOO...OO........
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0e4h,0e4h,0e4h,04fh,041h,0f1h,0e1h,0e1h,0e1h,041h,041h	; 86ca  ........OA....AA
	defb 04fh,041h,0f1h,0e1h,0e1h,0e1h,041h,041h,0e4h,0e4h,0e4h,0f1h,0f1h,0f1h,0f1h,0f1h	; 86da  OA....AA........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0e4h,0e4h,0e4h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 86ea  ................
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0feh,01eh,01eh,01eh,01eh,01eh,01eh,01fh	; 86fa  ................
	defb 0feh,01eh,01eh,01eh,01eh,01eh,01eh,0feh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 870a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,0feh,0feh,0feh,0feh,0feh,01eh,01eh,01eh	; 871a  ................
	defb 01eh,01eh,01eh,0feh,0feh,0feh,0feh,0feh,01eh,01eh,01eh,0feh,01eh,01eh,01eh,01eh	; 872a  ................
	defb 01fh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,0feh,0feh,0f1h,0feh,0feh,0feh,0feh,0feh	; 873a  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01fh,01eh,01eh,01eh,01eh,01eh,01eh,0feh,01eh,01eh	; 874a  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,01fh,01fh,01eh,01eh,016h,016h,016h,016h,016h,016h	; 875a  ................
	defb 01eh,01eh,016h,016h,016h,016h,086h,086h,016h,018h,018h,019h,019h,019h,019h,01eh	; 876a  ................
	defb 089h,089h,089h,089h,089h,019h,019h,01eh,014h,014h,014h,014h,014h,014h,014h,014h	; 877a  ................
	defb 014h,014h,014h,014h,014h,014h,014h,014h	; 878a  ........

; ----------------------------------------------------------------------
; DATOS patrones_gigante_2: lo mismo para el enemigo grande 2 (el guion del
;   cartucho de 0x7323)
;   0x8792..0x897a  (488 bytes)
DATA_patrones_gigante_2:
	defb 000h,000h,000h,003h,00fh,01fh,03fh,07fh,000h,001h,003h,007h,00fh,00fh,01fh,01fh	; 8792  ......?.........
	defb 03fh,03fh,03fh,07fh,07fh,07fh,07fh,0ffh,0ffh,07fh,07fh,07fh,07fh,03fh,03fh,03fh	; 87a2  ???..........???	DISCO: datos distintos del cartucho (datos patrones_gigante_2) (desde 0x87A2, 28 bytes)
	defb 0ffh,0feh,0feh,0feh,0feh,0fch,0fch,0fch,01fh,01fh,00fh,00fh,007h,003h,001h,000h	; 87b2  ................
	defb 07fh,03fh,01fh,00fh,003h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01fh,001h	; 87c2  .?..............	DISCO: datos distintos del cartucho (datos patrones_gigante_2) (desde 0x87C7, 9 bytes)
	defb 000h,03ch,018h,081h,099h,081h,05ah,042h,042h,05ah,081h,099h,081h,018h,03ch,000h	; 87d2  .<....ZBBZ....<.
	defb 01ch,003h,040h,06ah,06ah,040h,003h,01ch,038h,0c0h,002h,056h,056h,002h,0c0h,038h	; 87e2  ..@jj@..8..VV..8
	defb 000h,0f0h,0feh,0c0h,0f0h,0f8h,0fch,0feh,0feh,080h,0c0h,0e0h,0f0h,0f0h,0f8h,0f8h	; 87f2  ................
	defb 0fch,0fch,0fch,0feh,0feh,0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,080h	; 8802  ................	DISCO: datos distintos del cartucho (datos patrones_gigante_2) (desde 0x8802, 14 bytes)
	defb 0f8h,0f8h,0f0h,0f0h,0e0h,0c0h,080h,0feh,0feh,0fch,0f8h,0f0h,0c0h,0feh,0f0h,000h	; 8812  ................
	defb 001h,01fh,0ffh,0f8h,0c3h,01fh,07fh,0ffh,080h,0f8h,0ffh,03fh,0efh,0fbh,0ffh,0ffh	; 8822  ...........?....
	defb 0feh,0fdh,0f8h,0f0h,0e0h,0c6h,086h,0e0h,07fh,0bfh,01fh,00fh,007h,063h,061h,007h	; 8832  .............ca.
	defb 0e0h,086h,0c6h,0e0h,0f0h,0f8h,0fdh,0feh,007h,061h,063h,007h,00fh,01fh,0bfh,07fh	; 8842  .........ac.....
	defb 0ffh,0ffh,04fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f7h,0efh,0dfh,0ffh,001h,003h,007h,00fh	; 8852  ..O.............	DISCO: datos distintos del cartucho (datos patrones_gigante_2) (desde 0x8855, 5 bytes)
	defb 010h,030h,070h,0f0h,0f0h,0e0h,0c0h,080h,008h,00ch,00eh,00fh,00fh,007h,003h,001h	; 8862  .0p.............
	defb 000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,01fh,03eh,07ch,0f8h,000h,000h,000h,000h	; 8872  .........>|.....	DISCO: datos distintos del cartucho (datos patrones_gigante_2) (desde 0x8872, 4 bytes)
	defb 0f8h,07ch,03eh,01fh,000h,000h,000h,000h,000h,000h,000h,000h,0f8h,07ch,03eh,01fh	; 8882  .|>..........|>.
	defb 000h,000h,000h,000h,01fh,03eh,07ch,0f8h,00fh,007h,003h,001h,000h,000h,000h,000h	; 8892  .....>|.........	DISCO: datos distintos del cartucho (datos patrones_gigante_2) (desde 0x889E, 12 bytes)
	defb 0f0h,0e0h,0c0h,080h,000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,0f0h,070h,030h,010h	; 88a2  .............p0.
	defb 001h,003h,007h,00fh,00fh,00eh,00ch,008h,000h,000h,000h,000h,000h,000h,0ffh,0ffh	; 88b2  ................	DISCO: datos distintos del cartucho (datos patrones_gigante_2) (desde 0x88BA, 51 bytes)
	defb 0ffh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0f8h,0ffh,0ffh,0ffh,000h,0ffh,0ffh	; 88c2  ................
	defb 000h,000h,0ffh,0ffh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0fch,0f8h,0f8h,0f8h	; 88d2  ................
	defb 0fch,0f8h,0f0h,0e0h,080h,000h,000h,000h,000h,000h,000h,080h,0e0h,0f0h,0f8h,0fch	; 88e2  ................
	defb 0f0h,0e0h,0e0h,0c0h,0c0h,080h,000h,000h,000h,000h,080h,0c0h,0c0h,0e0h,0e0h,0f0h	; 88f2  ................	DISCO: datos distintos del cartucho (datos patrones_gigante_2) (desde 0x88F8, 4 bytes)
	defb 03ch,076h,0dfh,0bdh,0d3h,0e9h,052h,03ch,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 8902  <v....R<........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h	; 8912  ................
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 8922  ................
	defb 0c0h,01fh,01fh,01fh,01fh,01fh,01fh,01fh,003h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 8932  ................
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,0f8h,0f8h,0f8h,0fch,0fch,0fch,0fch,0feh	; 8942  ................
	defb 0feh,0fch,0fch,0fch,0fch,0f8h,0f8h,0f8h,0ffh,010h,010h,010h,010h,010h,010h,010h	; 8952  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh,000h,000h,000h,000h,000h,0ffh,0ffh	; 8962  ................
	defb 0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh,0ffh	; 8972  ........

; ----------------------------------------------------------------------
; DATOS colores_gigante_2: y sus colores, descomprimidos
;   0x897a..0x8b62  (488 bytes)
DATA_colores_gigante_2:
	defb 015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h	; 897a  ................
	defb 015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h	; 898a  ................
	defb 014h,014h,014h,014h,014h,014h,014h,014h,015h,015h,015h,015h,015h,015h,015h,015h	; 899a  ................
	defb 015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h,015h	; 89aa  ................
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; 89ba  ................
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; 89ca  ................
	defb 045h,045h,045h,014h,014h,014h,014h,014h,045h,014h,014h,014h,014h,014h,014h,014h	; 89da  EEE.....E.......
	defb 014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h	; 89ea  ................
	defb 014h,014h,014h,014h,014h,014h,014h,045h,014h,014h,014h,014h,014h,045h,045h,045h	; 89fa  .......E.....EEE
	defb 015h,015h,015h,01fh,01fh,01fh,01fh,01fh,014h,014h,014h,01fh,01fh,01fh,01fh,01fh	; 8a0a  ................
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,0efh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,0efh	; 8a1a  ................
	defb 0efh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,0efh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 8a2a  ................
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,061h,061h,061h,061h	; 8a3a  ............aaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; 8a4a  aaaaaaaaaaaaaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; 8a5a  aaaaaaaaaaaaaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; 8a6a  aaaaaaaaaaaaaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; 8a7a  aaaaaaaaaaaaaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; 8a8a  aaaaaaaaaaaaaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,059h,051h,051h,051h,051h,051h,051h,051h	; 8a9a  aaaaaaaaYQQQQQQQ
	defb 041h,041h,01fh,01fh,01fh,01fh,01fh,01fh,045h,045h,045h,045h,045h,01fh,01fh,01fh	; 8aaa  AA......EEEEE...
	defb 045h,045h,045h,045h,045h,01fh,01fh,01fh,01fh,01fh,01fh,045h,045h,045h,045h,045h	; 8aba  EEEEE......EEEEE
	defb 045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h	; 8aca  EEEEEEEEEEEEEEEE
	defb 045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,045h	; 8ada  EEEEEEEEEEEEEEEE
	defb 01fh,01fh,01fh,01fh,016h,018h,01fh,01fh,019h,019h,019h,019h,019h,019h,019h,019h	; 8aea  ................
	defb 019h,019h,019h,019h,019h,019h,019h,019h,01fh,01fh,01fh,01fh,01fh,01fh,015h,015h	; 8afa  ................
	defb 016h,016h,016h,016h,016h,016h,016h,016h,08fh,08fh,06fh,06fh,08fh,08fh,08fh,09fh	; 8b0a  ..........oo....
	defb 0f6h,018h,016h,016h,018h,018h,018h,019h,0f6h,018h,016h,016h,018h,018h,018h,019h	; 8b1a  ................
	defb 015h,015h,015h,015h,015h,015h,015h,015h,045h,045h,045h,045h,045h,045h,045h,045h	; 8b2a  ........EEEEEEEE
	defb 045h,045h,045h,045h,045h,045h,045h,045h,061h,061h,061h,061h,061h,061h,061h,061h	; 8b3a  EEEEEEEEaaaaaaaa
	defb 015h,015h,015h,015h,015h,015h,015h,015h,091h,091h,091h,091h,091h,091h,051h,051h	; 8b4a  ..............QQ
	defb 0f8h,086h,086h,086h,068h,086h,086h,09fh	; 8b5a  ....h...

; ======================================================================
; CODIGO 0x8b62..0x8b9c  (58 bytes)
; ======================================================================


L_8B62:
	ld hl,00000h		;8b62   ; DISCO: 621 bytes distintos del cartucho, con bytes de mas o de menos (tras datos patrones_gigante_2)
	call L_8B77		;8b65
	ld hl,00800h		;8b68
	call L_8B77		;8b6b
	ld hl,01000h		;8b6e
	call L_8B77		;8b71
	jp L_8B88		;8b74
L_8B77:
	xor a			;8b77   ; el color arranca en 0x00, negro sobre negro
	ld c,010h		;8b78   ; los dieciseis caracteres lisos, del 0x00 al 0x0F
L_8B7A:
	ld b,008h		;8b7a   ; ocho bytes de color por caracter, uno por fila
COLOR_UN_BYTE:		; Un byte de la tabla de color
	call 0004dh		;8b7c   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8b7f
	djnz COLOR_UN_BYTE		;8b80
	add a,011h		;8b82   ; 0x11 sube a la vez el tinte y el fondo: 0x00, 0x11, 0x22... el caracter queda de un solo color
	dec c			;8b84
	jr nz,L_8B7A		;8b85
	ret			;8b87
L_8B88:
	ld de,08b9ch		;8b88
	ld hl,02080h		;8b8b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call DESC_TRES		;8b8e
	ld hl,00080h		;8b91   ; la fuente entera en blanco sobre negro
	ld a,0f0h		;8b94
	ld bc,00250h		;8b96   ; 0x250 bytes son los 74 caracteres
	jp rellena_tres		;8b99

; ----------------------------------------------------------------------
; DATOS patrones_fuente: Guion comprimido: 592 bytes (74 caracteres, del 0x10
;   al 0x59) a 0x2080 en los tres tercios
;   0x8b9c..0x8d52  (438 bytes)
DATA_patrones_fuente:
	defb 08bh,000h,01ch,022h,063h,063h,063h,022h,01ch,000h,018h,038h,004h,018h,0c9h,07eh	; 8b9c  ..."ccc"...8...~
	defb 000h,03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h,00eh,003h,063h,03eh	; 8bac  .>c..<p..>c...c>
	defb 000h,00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh,063h,003h,063h,03eh	; 8bbc  ...6ff....`~c.c>
	defb 000h,03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,018h,018h,018h	; 8bcc  .>c`~cc>..c.....
	defb 000h,03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h,03fh,003h,063h,03eh	; 8bdc  .>cc>cc>.>cc?.c>
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,02bh,000h,001h,07eh,004h,000h,0c2h,000h	; 8bec  <B....B<+..~....
	defb 01ch,036h,063h,063h,07fh,063h,063h,000h,07eh,063h,063h,07eh,063h,063h,07eh,000h	; 8bfc  .6cc.cc.~cc~cc~.
	defb 03eh,063h,060h,060h,060h,063h,03eh,000h,07ch,066h,063h,063h,063h,066h,07ch,000h	; 8c0c  >c```c>.|fcccf|.
	defb 07fh,060h,060h,07eh,060h,060h,07fh,000h,07fh,060h,060h,07eh,060h,060h,060h,000h	; 8c1c  .``~``...``~```.
	defb 03eh,063h,060h,067h,063h,063h,03fh,000h,063h,063h,063h,07fh,063h,063h,063h,000h	; 8c2c  >c`gcc?.ccc.ccc.
	defb 03ch,005h,018h,083h,03ch,000h,01fh,004h,006h,08bh,066h,03ch,000h,063h,066h,06ch	; 8c3c  <...<.....f<.cfl
	defb 078h,07ch,06eh,067h,000h,006h,060h,093h,07fh,000h,063h,077h,07fh,07fh,06bh,063h	; 8c4c  x|ng..`...cw..kc
	defb 063h,000h,063h,073h,07bh,07fh,06fh,067h,063h,000h,03eh,005h,063h,0a3h,03eh,000h	; 8c5c  c.cs{.ogc.>.c.>.
	defb 07eh,063h,063h,063h,07eh,060h,060h,000h,03eh,063h,063h,063h,06fh,066h,03dh,000h	; 8c6c  ~ccc~``.>cccof=.
	defb 07eh,063h,063h,062h,07ch,066h,063h,000h,03eh,063h,060h,03eh,003h,063h,03eh,000h	; 8c7c  ~ccb|fc.>c`>.c>.
	defb 07eh,006h,018h,001h,000h,006h,063h,082h,03eh,000h,004h,063h,093h,036h,01ch,008h	; 8c8c  ~.....c.>..c.6..
	defb 000h,063h,063h,06bh,06bh,07fh,077h,022h,000h,063h,076h,03ch,01ch,01eh,037h,063h	; 8c9c  .cckk.w".cv<..7c
	defb 090h,000h,066h,066h,07eh,03ch,018h,018h,018h,000h,07fh,007h,00eh,01ch,038h,070h	; 8cac  ..ff~<........8p
	defb 07fh,028h,000h,00eh,000h,082h,007h,00fh,006h,000h,082h,0f8h,0f0h,004h,03eh,004h	; 8cbc  .(............>.
	defb 03fh,08bh,01fh,03fh,07fh,0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,003h,000h,002h	; 8ccc  ?..?............
	defb 03eh,005h,000h,083h,01fh,07fh,0fbh,005h,000h,083h,00fh,0cfh,0efh,005h,000h,083h	; 8cdc  >...............
	defb 078h,0fch,0bch,005h,000h,083h,03fh,07fh,0f3h,005h,000h,083h,087h,0c7h,0c7h,005h	; 8cec  x.....?.........
	defb 000h,083h,0bch,0feh,0dfh,005h,000h,088h,078h,0fch,0bch,060h,0f0h,0f0h,060h,000h	; 8cfc  ........x..`..`.
	defb 003h,0f0h,002h,03fh,006h,03eh,088h,0f8h,0fch,0feh,07fh,03fh,01fh,00fh,007h,003h	; 8d0c  ...?.>.....?....
	defb 03eh,085h,07eh,0fch,0fch,0f8h,0e0h,005h,0f1h,083h,0fbh,07fh,01fh,006h,0efh,082h	; 8d1c  >.~.............
	defb 0cfh,00fh,008h,01eh,088h,0e1h,003h,03fh,0f1h,0e1h,0f3h,07fh,01eh,007h,0e7h,081h	; 8d2c  .......?........
	defb 0f7h,008h,08fh,008h,01eh,082h,0f1h,0f2h,004h,0f5h,08ah,0f2h,0f1h,0e0h,010h,0c8h	; 8d3c  ................
	defb 068h,0c8h,028h,010h,0e0h,000h	; 8d4c

; ----------------------------------------------------------------------
; DATOS patrones_rotulo: Guion comprimido: 320 bytes (40 caracteres, del 0xC0
;   al 0xE7) a 0x2600 en los tres tercios; son las 52 piezas del rotulo del
;   titulo, que 0x8E73 monta en cuatro filas
;   0x8d52..0x8e73  (289 bytes)
DATA_patrones_rotulo:
	defb 0a9h,00fh,010h,020h,060h,061h,061h,060h,070h,0e7h,014h,004h,004h,086h,0feh,03eh	; 8d52  ... `aa`p......>
	defb 006h,0f7h,018h,018h,010h,000h,000h,001h,000h,0bfh,020h,020h,020h,0f0h,0b0h,0b0h	; 8d62  ..........   ...
	defb 098h,07fh,0c1h,0c1h,0c1h,0c2h,002h,002h,004h,03fh,003h,030h,004h,018h,08bh,087h	; 8d72  .........?.0....
	defb 058h,070h,060h,061h,061h,060h,060h,0e0h,011h,00bh,005h,006h,094h,0ffh,080h,000h	; 8d82  Xp`aa``.........
	defb 000h,018h,01fh,010h,010h,0beh,041h,041h,041h,061h,0e1h,061h,061h,0feh,082h,083h	; 8d92  ......AAAa.aa...
	defb 082h,004h,086h,08ch,07eh,081h,000h,000h,018h,018h,000h,000h,03fh,020h,0a0h,060h	; 8da2  ....~.......? .`
	defb 004h,070h,08bh,0f8h,004h,002h,002h,0c2h,0c2h,004h,008h,01eh,021h,061h,004h,060h	; 8db2  .p..........!a.`
	defb 08ah,07fh,006h,086h,086h,006h,00ch,01ch,02ch,0efh,000h,006h,018h,084h,0ffh,04ch	; 8dc2  ........,......L
	defb 046h,046h,004h,02ch,084h,0efh,00fh,016h,016h,004h,00eh,0b2h,0ffh,0f8h,018h,018h	; 8dd2  FF.,............
	defb 000h,000h,000h,001h,0feh,060h,061h,061h,041h,041h,0c1h,0c1h,0ffh,006h,086h,086h	; 8de2  .....`aaAA......
	defb 086h,087h,083h,081h,0fch,010h,018h,018h,000h,000h,080h,0c0h,0ffh,061h,061h,061h	; 8df2  .............aaa
	defb 060h,060h,070h,038h,01fh,086h,086h,086h,004h,004h,00ch,014h,0e7h,000h,006h,018h	; 8e02  ``p8............
	defb 081h,0efh,003h,070h,004h,020h,08ch,0bfh,004h,0c2h,0c2h,0c3h,0c1h,0c1h,0c1h,0feh	; 8e12  ...p. ..........
	defb 000h,03fh,007h,006h,000h,083h,0ffh,0ffh,000h,0a7h,03fh,007h,000h,000h,000h,0ffh	; 8e22  .?........?.....
	defb 0ffh,000h,0ffh,0ffh,000h,03fh,000h,0ffh,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh	; 8e32  .....?..........
	defb 0ffh,000h,0ffh,0ffh,000h,0fch,000h,0ffh,0ffh,000h,0fch,0e0h,000h,000h,000h,0fch	; 8e42  ................
	defb 0e0h,005h,000h,081h,007h,007h,000h,084h,0ffh,000h,01fh,003h,004h,000h,084h,0ffh	; 8e52  ................
	defb 000h,0ffh,0ffh,004h,000h,084h,0ffh,000h,0f8h,0c0h,004h,000h,081h,0e0h,007h,000h	; 8e62  ................
	defb 000h	; 8e72

; ----------------------------------------------------------------------
; DATOS guion_rotulo: Guion COMPRIMIDO (el de 0x4396 del cartucho, no el de
;   nombres) que coloca el rotulo del titulo en la tabla de nombres: 14 celdas
;   en la fila 6 columna 9, otras 14 en la 7, otras 14 en la 8 y 10 en la fila
;   9 columna 11
;   0x8e73..0x8eaf  (60 bytes)
DATA_guion_rotulo:
	defb 0c9h,038h,08eh,0c0h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c7h,0c8h,0c9h,0cah,0cbh,0cch	; 8e73  .8..............
	defb 0cdh,080h,0e9h,038h,08eh,0ceh,0cfh,0d0h,0d1h,0d2h,0d3h,0d4h,0d5h,0d6h,0d7h,0d8h	; 8e83  ...8............
	defb 0d9h,0dah,0dbh,080h,009h,039h,083h,0dch,0ddh,0deh,008h,0dfh,083h,0e0h,0e1h,0e2h	; 8e93  .....9..........
	defb 080h,02bh,039h,082h,0e3h,0e4h,006h,0e5h,082h,0e6h,0e7h,000h	; 8ea3  .+9.........

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final de la imagen (20 KB): en el cartucho,
;   aqui seguia el codigo (APAGA_FICHAS, 0x4EBE), que en el disco esta en otro
;   sitio
;   0x8eaf..0x9000  (337 bytes)
DATA_8EAF:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8eaf  ................	DISCO: datos distintos del cartucho (APAGA_FICHAS) (desde 0x8EAF, 337 bytes)
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ebf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ecf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8edf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8eef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8eff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f0f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f1f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f2f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f3f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f5f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f6f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f7f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f8f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8faf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8fbf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8fcf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8fdf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8fef  ................
	defb 000h	; 8fff
