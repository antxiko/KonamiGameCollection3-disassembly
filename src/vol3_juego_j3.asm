; ==========================================================================
; Konami Game Collection - vol3 - juego_j3 (se ejecuta en 0x4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l4340h:	equ 0x04340
l4468h:	equ 0x04468
l47e0h:	equ 0x047e0
l4800h:	equ 0x04800

; ======================================================================
; CODIGO 0x4000..0x4004  (4 bytes)
; ======================================================================


L_4000:
	nop			;4000   ; DISCO: 4 bytes distintos del cartucho, con bytes de mas o de menos
	jp INIT		;4001   ; jp INIT: el cargador salta a 0x4000; la cabecera "AB" del cartucho (INIT en 0x4002) aqui no hace falta

; ----------------------------------------------------------------------
; DATOS ceros: a cero, como el resto de la cabecera del cartucho
;   0x4004..0x4010  (12 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4004  ............

; ======================================================================
; CODIGO 0x4010..0x40cc  (188 bytes)
; ======================================================================


L_4010:
	add a,l			;4010   ; DISCO: 100 bytes distintos del cartucho, con bytes de mas o de menos (tras datos caracteres_epoca_5b)
	ld l,a			;4011
	ret nc			;4012
	inc h			;4013
	ret			;4014
L_4015:
	ex de,hl			;4015   ; la direccion de la VRAM, de DE
	call 00053h		;4016   ; BIOS SETWRT - Enables VDP to write | SETWRT
	ex de,hl			;4019
	exx			;401a
	ld a,(00006h)		;401b   ; el puerto de escritura del VDP...
	ld c,a			;401e   ; ...en C'
	exx			;401f
	ret			;4020
L_4021:
	call L_4015		;4021
vuelca_b:		; B bytes de HL al puerto del VDP (el de C')
	ld a,(hl)			;4024   ; el byte
	inc hl			;4025
	exx			;4026
	out (c),a		;4027   ; al VDP
	exx			;4029
	djnz vuelca_b		;402a   ; los B
	ret			;402c
L_402D:
	call L_4015		;402d
L_4030:
	ld a,c			;4030
L_4031:
	exx			;4031
	out (c),a		;4032
	exx			;4034
	djnz L_4031		;4035
	ret			;4037
L_4038:
	ld a,(0e001h)		;4038
	or a			;403b
	ret			;403c
L_403D:
	call 0013eh		;403d   ; BIOS RDVDP - Reads VDP status register
L_4040:
	ld a,(0e050h)		;4040   ; 0xE050: en pausa
	or a			;4043
	jp nz,L_4090		;4044   ; si: solo la pausa
	call lee_mandos		;4047   ; lee mando y teclado
	ld hl,0e015h		;404a   ; 0xE015 dice si hay una fase en marcha
	xor a			;404d
	cp (hl)			;404e
	jp z,INTERRUPCION_CONTADORES		;404f
	dec hl			;4052
	cp (hl)			;4053
	jr nz,L_4073		;4054
	call L_4038		;4056   ; el jugador activo
	ld e,08fh		;4059   ; el puerto del mando 1...
	jr z,L_405F		;405b
	set 6,e		;405d   ; ...o el 2
L_405F:
	ld a,00fh		;405f
	call 00093h		;4061   ; BIOS WRTPSG - Writes data to PSG-register | en el registro 15
	ld a,00eh		;4064
	call 00096h		;4066   ; BIOS RDPSG - Reads value from PSG-register | RDPSG 14
	cpl			;4069
	push af			;406a
	call L_4A34		;406b
	pop bc			;406e
	cpl			;406f
	or b			;4070
	jr L_4074		;4071
L_4073:
	xor a			;4073
L_4074:
	and 03fh		;4074   ; solo interesan seis bits: cuatro direcciones y dos disparos
	ld hl,0e008h		;4076   ; 0xE008 guarda lo de antes y 0xE009 lo de ahora
	cp (hl)			;4079   ; si el mando no ha cambiado se guarda en 0xE009 y no en 0xE008: asi se sabe si hay flanco
	jr z,INTERRUPCION_MANDO_REPETIDO		;407a
	ld (hl),a			;407c
	jr L_4083		;407d
INTERRUPCION_MANDO_REPETIDO:
	ld hl,0e009h		;407f
	ld (hl),a			;4082
L_4083:
	ld a,(0e145h)		;4083   ; DISCO: 36 bytes distintos del cartucho, con bytes de mas o de menos (tras INTERRUPCION_FASE) | 0xE145 con algo en los tres bits altos: la fase esta en una transicion y no se miran choques
	and 0e0h		;4086
	jr nz,L_4090		;4088
	ld hl,0e22fh		;408a
	xor a			;408d
	cp (hl)			;408e
	ld (hl),a			;408f
L_4090:
	ld a,(0e014h)		;4090
	or a			;4093
	jr nz,INTERRUPCION_CONTADORES		;4094
	ld hl,0e021h		;4096
	call PASO_DE_CANAL		;4099   ; los tres canales de sonido, uno detras de otro
	ld hl,0e029h		;409c
	call PASO_DE_CANAL		;409f
	ld hl,0e031h		;40a2
	call PASO_DE_CANAL		;40a5
INTERRUPCION_CONTADORES:		; Sube el contador de fotogramas y baja las cuentas atras
	ld hl,0e019h		;40a8
	inc (hl)			;40ab   ; 0xE019 es el contador de fotogramas del que tira todo el juego, y SUBE
	ld a,(hl)			;40ac
	and 01fh		;40ad   ; lo de abajo solo pasa un fotograma de cada 32
	jr nz,L_40C3		;40af
	push hl			;40b1
	ld hl,0e130h		;40b2   ; la cuenta de cuando toca soltar enemigos: a cero, se recarga con 40
	dec (hl)			;40b5
	jr nz,INTERRUPCION_CUENTA		;40b6
	ld (hl),028h		;40b8   ; cuarenta cuadros entre tanda y tanda de enemigos
	inc hl			;40ba
	ld (hl),001h		;40bb
INTERRUPCION_CUENTA:
	pop hl			;40bd
	dec hl			;40be   ; y aqui baja 0xE018, la espera que piden las rutinas: un punto por cada 32 cuadros
	cp (hl)			;40bf
	jr z,L_40C3		;40c0
	dec (hl)			;40c2
L_40C3:
	call 0013eh		;40c3   ; BIOS RDVDP - Reads VDP status register | DISCO: 78 bytes distintos del cartucho, con bytes de mas o de menos (tras INTERRUPCION_SALIDA)
	bit 7,a		;40c6
	jp nz,L_4040		;40c8
	ret			;40cb

; ----------------------------------------------------------------------
; DATOS reparto_de_la_interrupcion: Las seis entradas del despachador de
;   0x472B: que le toca hacer a la interrupcion en cada uno de los seis
;   fotogramas del ciclo (0xE01F). Las fases 1, 3 y 5 repiten la misma rutina,
;   asi que lo que se hace tres veces de cada seis es mover a los enemigos
;   (con 11 bytes distintos del cartucho)
;   0x40cc..0x40d8  (12 bytes)
DATA_reparto_de_la_interrupcion:
	defb 0d8h,040h,0e8h,040h,0fbh,040h,0e8h,040h,005h,041h,0e8h,040h	; 40cc  .@.@.@.@.A.@

; ======================================================================
; CODIGO 0x40d8..0x4113  (59 bytes)
; ======================================================================


FOTOGRAMA_0:		; Disparos, nubes, el avion del jugador y los choques
	call PASO_DE_LOS_ACTORES		;40d8   ; fotograma 0 del ciclo: los disparos, las nubes y el avion
	call MUEVE_LOS_DISPAROS		;40db
	call PASO_DEL_JUGADOR		;40de
	call DISPARA		;40e1   ; disparar y soltar bombas van juntos, en el mismo fotograma del ciclo
	call SUELTA_LAS_BOMBAS		;40e4
	ret			;40e7
FOTOGRAMA_IMPAR:		; Lo que se hace tres fotogramas de cada seis: los enemigos
	call PASO_DE_LOS_ACTORES		;40e8   ; fotogramas 1, 3 y 5: los enemigos, tres veces de cada seis
	call PASO_DE_LOS_ACTORES_2		;40eb   ; los enemigos se atienden en tres de los seis fotogramas: son lo que mas cuesta
	call PASO_DEL_PASAJERO		;40ee
	call PASO_DE_LAS_BOMBAS		;40f1
	call PASO_DE_LOS_MISILES		;40f4
	call PASO_DE_LOS_DISPAROS_ENEMIGOS		;40f7
	ret			;40fa
FOTOGRAMA_2:		; El desplazamiento del fondo
	call PASO_DE_LOS_ACTORES		;40fb   ; fotograma 2: el fondo que se desplaza
	call PASO_DEL_FONDO		;40fe
	call SUELTA_DOS_MISILES_DE_ABAJO		;4101   ; los misiles de abajo salen en el fotograma del fondo
	ret			;4104
FOTOGRAMA_4:
	call PASO_DE_LOS_ACTORES		;4105   ; fotograma 4: el bicho grande y la cuenta de la fase
	call PASO_DEL_BICHO_GRANDE		;4108
	call PASO_DE_LOS_DISPAROS_ENEMIGOS		;410b
	call PASO_DE_LA_FASE		;410e   ; y la cuenta de la fase, en el ultimo del ciclo
	ret			;4111
L_4112:
	jp (hl)			;4112   ; `jp (hl)` pelado: es el salto de la tabla de arriba

; ----------------------------------------------------------------------
; DATOS relleno_ret: Un `ret` suelto detras del `jp (hl)` de 0x4112, al que no
;   llega nadie
;   0x4113..0x4114  (1 bytes)
DATA_relleno_ret:
	defb 0c9h	; 4113

; ======================================================================
; CODIGO 0x4114..0x4a10  (2300 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL REPRODUCTOR DE SONIDO. Un canal por llamada, con la ficha de 8 bytes en HL-1. El programa se guarda en el propio cartucho como una tira de notas de tres bytes: periodo bajo, periodo alto con el volumen en el nibble de arriba y el bit 3 para el ruido, y duracion. Con la duracion negativa la nota se va apagando sola.
; ----------------------------------------------------------------------
PASO_DE_CANAL:		; Un paso del canal cuya ficha empieza en HL-1
	ld a,(hl)			;4114   ; con el byte de arriba del puntero a cero, el canal esta callado
	or a			;4115
	ret z			;4116
	dec hl			;4117   ; los dos primeros bytes de la ficha son el puntero al programa
	ld e,(hl)			;4118   ; los dos primeros bytes de la ficha son el puntero al programa
	inc hl			;4119
	ld d,(hl)			;411a
	inc hl			;411b   ; DISCO: 21 bytes distintos del cartucho, con bytes de mas o de menos (tras PASO_DE_CANAL)
	ld a,(hl)			;411c   ; el tercero es lo que le queda a la nota; con el bit 7, ademas, se apaga sola
	and 07fh		;411d   ; los siete bits de abajo son la duracion; el 7 es la marca de nota que se apaga sola
	jr z,CANAL_NOTA_NUEVA		;411f
	ld a,(hl)			;4121
	bit 7,a		;4122
	jr z,CANAL_SIGUE		;4124
	and 07fh		;4126
	inc hl			;4128   ; el escalon del apagado va en el byte 6 de la ficha
	inc hl			;4129
	inc hl			;412a
	dec (hl)			;412b   ; el escalon baja y se compara con lo que queda de nota
	cp (hl)			;412c
	jp z,L_41B0		;412d
	dec (hl)			;4130
CANAL_BAJA_VOLUMEN:		; Un escalon menos de volumen, y a esperar
	dec hl			;4131   ; un escalon menos de volumen
	dec (hl)			;4132
	ld a,(hl)			;4133   ; con el volumen a cero ya no hay nada que apagar
	or a			;4134
	ret z			;4135
	ld b,(hl)			;4136
	dec hl			;4137
	call L_41A5		;4138   ; DISCO: 49 bytes distintos del cartucho, con bytes de mas o de menos (tras CANAL_BAJA_VOLUMEN) | y el volumen nuevo, al PSG
	dec hl			;413b
	set 7,(hl)		;413c   ; se vuelve a poner el bit 7 para seguir apagandose
	jr CANAL_SIGUE		;413e
CANAL_NOTA_NUEVA:		; Lee del programa la nota que toca
	ld a,(de)			;4140   ; 0xFF termina el programa
	cp 0ffh		;4141   ; 0xFF: fin del programa del canal
	jr z,CANAL_FIN		;4143
	inc hl			;4145
	ld a,(hl)			;4146
	ex de,hl			;4147
	push de			;4148
	ld e,(hl)			;4149   ; el periodo bajo...
	call 00093h		;414a   ; BIOS WRTPSG - Writes data to PSG-register | ...a su registro (WRTPSG)
	inc a			;414d
	ld d,a			;414e
	inc hl			;414f
	ld a,(hl)			;4150
	and 007h		;4151   ; el alto, 3 bits
	ld e,a			;4153
	ld a,d			;4154
	call 00093h		;4155   ; BIOS WRTPSG - Writes data to PSG-register | al registro de al lado
	bit 3,(hl)		;4158   ; bit 3: el canal lleva ruido
	jr z,L_4169		;415a
	ld a,007h		;415c
	ld e,098h		;415e   ; el mezclador con el ruido
	call 00093h		;4160   ; BIOS WRTPSG - Writes data to PSG-register
	dec a			;4163
	ld e,01fh		;4164   ; y el periodo del ruido
	call 00093h		;4166   ; BIOS WRTPSG - Writes data to PSG-register
L_4169:
	pop de			;4169
CANAL_PON_VOLUMEN:
	ex de,hl			;416a
	ld a,(de)			;416b
	and 0f0h		;416c   ; el nibble alto del segundo byte es el volumen de arranque
	rrca			;416e   ; cuatro rotaciones para bajar el nibble alto
	rrca			;416f
	rrca			;4170
	rrca			;4171
	ld b,a			;4172
	call L_41A5		;4173   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc de			;4176
	inc hl			;4177
	ld (hl),b			;4178   ; el volumen de arranque se guarda en la ficha para poder ir bajandolo
	dec hl			;4179
	dec hl			;417a
	ld a,(de)			;417b   ; el tercer byte es la duracion de la nota
	ld (hl),a			;417c
	bit 7,a		;417d   ; con el bit 7 en la duracion, la nota se va apagando sola
	jr z,CANAL_GUARDA_PUNTERO		;417f
	and 07fh		;4181   ; los siete bits bajos son la duracion
	inc hl			;4183
	inc hl			;4184
	inc hl			;4185
	add a,003h		;4186   ; tres pasos mas de los que dure la nota
	ld (hl),a			;4188
	dec hl			;4189
	dec hl			;418a
	dec hl			;418b
CANAL_GUARDA_PUNTERO:
	inc de			;418c   ; y el puntero avanza a la nota siguiente
	dec hl			;418d
	ld (hl),d			;418e   ; el puntero nuevo se guarda en los dos primeros bytes de la ficha
	dec hl			;418f
	ld (hl),e			;4190
	inc hl			;4191
	inc hl			;4192
CANAL_SIGUE:
	dec (hl)			;4193
	ret			;4194
CANAL_FIN:		; Se acabo el programa: se calla el canal y se enciende el ruido
	inc a			;4195
	dec hl			;4196
	ld (hl),a			;4197   ; el 0xFF se queda como byte alto: el canal se da por callado
	inc hl			;4198
	inc hl			;4199
	ld a,007h		;419a   ; al acabar el programa, la mezcla vuelve a dejar el ruido suelto
	push de			;419c   ; DISCO: 46 bytes distintos del cartucho, con bytes de mas o de menos (tras CANAL_FIN)
	ld e,0b8h		;419d
	call 00093h		;419f   ; BIOS WRTPSG - Writes data to PSG-register
	pop de			;41a2
	ld b,000h		;41a3
L_41A5:
	ld a,(hl)			;41a5   ; el volumen
	rrca			;41a6
	add a,008h		;41a7   ; + 8: el registro de volumen del canal
	push de			;41a9
	ld e,b			;41aa
	call 00093h		;41ab   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;41ae
	ret			;41af
L_41B0:
	ld a,(hl)			;41b0   ; el volumen
	cp 003h		;41b1   ; menos de 3...
	jp c,CANAL_BAJA_VOLUMEN		;41b3   ; ...baja el volumen
	dec hl			;41b6   ; si no, vuelve atras tres bytes
	dec hl			;41b7
	dec hl			;41b8
	jr CANAL_SIGUE		;41b9
INIT:
	di			;41bb
	ld a,0c3h		;41bc   ; se escribe `jp 0x403D` en el gancho H.KEYI de la BIOS
	ld (0fd9ah),a		;41be
	ld hl,0403dh		;41c1
	ld (0fd9bh),hl		;41c4
	ld sp,0f000h		;41c7
	ld hl,0e000h		;41ca   ; la RAM del juego, de 0xE000 a 0xE7FE, a cero
	ld de,0e001h		;41cd
	ld bc,007feh		;41d0
	ld (hl),l			;41d3
	ldir		;41d4
	ld de,081a2h		;41d6   ; DISCO: 150 bytes distintos del cartucho, con bytes de mas o de menos (tras INIT)
	call L_4015		;41d9
	ld b,005h		;41dc
	call ESCRIBE_PSG		;41de
	ld hl,04d41h		;41e1
	ld b,008h		;41e4
	ld c,000h		;41e6
L_41E8:
	push bc			;41e8   ; los registros del VDP, uno por vuelta
	ld b,(hl)			;41e9
	inc hl			;41ea
	call 00047h		;41eb   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	pop bc			;41ee
	inc c			;41ef   ; el siguiente
	djnz L_41E8		;41f0
	im 1		;41f2
L_41F4:
	ld de,04000h		;41f4   ; la VRAM se borra entera, los 16 KB, de arriba abajo
	call L_4015		;41f7
BORRA_VRAM:
	ld b,e			;41fa   ; B y C a cero: 256 vueltas por tanda, y D baja por cada pagina
	ld c,e			;41fb
	call L_4030		;41fc
	dec d			;41ff
	jr nz,BORRA_VRAM		;4200
	ld hl,06a72h		;4202   ; los caracteres del marco del marcador
	ld c,001h		;4205   ; un solo bloque en la lista
	call CARGA_LISTA_DE_BLOQUES		;4207
	ld a,001h		;420a
	ld (0e00ah),a		;420c   ; 0xE00A a 1: las nubes del titulo se copian desplazadas dos bits
	ld hl,06ae5h		;420f
	ld de,06110h		;4212
	ld b,00ah		;4215   ; diez caracteres girados: las nubes del titulo
	call L_4015		;4217
	call SUBE_CARACTERES_GIRADOS		;421a
	xor a			;421d
	ld (0e00ah),a		;421e   ; y se vuelve a apagar
	ld hl,0777fh		;4221   ; los caracteres con los que estan escritos el titulo y el menu
	ld c,003h		;4224   ; tres bloques en la lista
	call CARGA_LISTA_DE_BLOQUES		;4226
	ld hl,079a8h		;4229   ; la fuente: 248 bytes, o sea 31 caracteres, en 0xDC-0xFA
	ld de,066e0h		;422c
	ld b,0f8h		;422f   ; 0xF8 bytes: 31 caracteres de ocho filas
	call L_4021		;4231
	ld hl,07118h		;4234   ; los patrones de sprite que valen para todas las epocas
	ld c,003h		;4237   ; tres bloques en la lista
	call CARGA_LISTA_DE_BLOQUES		;4239
	ld de,05ba0h		;423c   ; las dos primeras tiras de las nubes de la epoca 5, alternadas de ocho en ocho
	call L_4015		;423f
	ld c,004h		;4242   ; cuatro parejas de tiras
	ld hl,06e73h		;4244
	ld de,06e94h		;4247
COPIA_DOS_TIRAS:
	ld b,008h		;424a   ; las dos tiras de la epoca 5 se suben alternando de ocho en ocho bytes
	call vuelca_b		;424c
	ex de,hl			;424f
	ld b,008h		;4250
	call vuelca_b		;4252
	ex de,hl			;4255
	dec c			;4256
	jr nz,COPIA_DOS_TIRAS		;4257
	call APAGA_LOS_SPRITES		;4259   ; los sprites se apagan antes de pintar nada
	ld hl,04d6bh		;425c   ; el marco del marcador, con listas de (cuantos, caracter)
	ld de,l4468h		;425f
	call L_4015		;4262
	ld c,005h		;4265   ; cinco tramos de marco, cada uno con su cuenta y su caracter
PINTA_MARCO:
	ld b,(hl)			;4267
	inc hl			;4268
	ld a,(hl)			;4269
	call L_4031		;426a
	inc hl			;426d   ; y el tramo siguiente
	dec c			;426e
	jr nz,PINTA_MARCO		;426f
	ld de,00000h		;4271
	ld hl,l4800h		;4274   ; y las tres partes de la pantalla cargadas iguales, para que un numero
	call COPIA_VRAM_A_VRAM		;4277   ; la pantalla de arriba se copia a la de en medio y a la de abajo dentro de la propia VRAM
	ld de,02000h		;427a   ; de caracter valga en cualquier fila
	ld hl,06800h		;427d
	call COPIA_VRAM_A_VRAM		;4280
	ld a,002h		;4283   ; los canales 2 y 3 arrancan con prioridad 2 y 4
	ld (0e02bh),a		;4285
	add a,a			;4288   ; el `add a,a` deja 4 en el tercer canal: el 2 tiene prioridad sobre el 3
	ld (0e033h),a		;4289
	ei			;428c
	ld hl,0e038h		;428d   ; si se venia del juego con una tecla ya pulsada, se salta al menu
	ld a,(hl)			;4290
	ld (hl),000h		;4291
	or a			;4293
	jp nz,L_4309		;4294   ; DISCO: 49 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_MARCO)
	ld b,0e4h		;4297
	ld c,007h		;4299
	call 00047h		;429b   ; BIOS WRTVDP - Writes data in the VDP-register
	ld de,07aeah		;429e
L_42A1:
	call L_4A72		;42a1
	and a			;42a4
	jp nz,L_4309		;42a5
	ld hl,0e055h		;42a8
	ld a,(0e019h)		;42ab
	cp (hl)			;42ae
	jr z,L_42A1		;42af
	ld (hl),a			;42b1
	rra			;42b2
	jr c,L_42A1		;42b3
	ld hl,0792ah		;42b5   ; cuando el rotulo llega al ultimo renglon, se pasa al menu
	or a			;42b8
	sbc hl,de		;42b9
	jr z,L_42F1		;42bb
	ld c,000h		;42bd   ; y el renglon de antes se borra: el rotulo baja borrando su rastro
	ld b,00ch		;42bf   ; 0x0C casillas: el ancho del rotulo
	call L_402D		;42c1
	ld hl,04ecch		;42c4
	ld c,002h		;42c7
TITULO_RESTA:
	push hl			;42c9   ; cada renglon del rotulo se pinta tres veces, una por tercio
	ld hl,00020h		;42ca   ; cada renglon se resta 32 casillas para bajar al tercio anterior
	or a			;42cd
	ex de,hl			;42ce
	sbc hl,de		;42cf
	ex de,hl			;42d1
	pop hl			;42d2
	ld b,00ch		;42d3   ; doce casillas por renglon
	call L_4021		;42d5   ; DISCO: 6 bytes distintos del cartucho, con bytes de mas o de menos (tras TITULO_RESTA)
	dec c			;42d8
	jr nz,TITULO_RESTA		;42d9
	push hl			;42db
	ld hl,00020h		;42dc
	or a			;42df
	ex de,hl			;42e0
	sbc hl,de		;42e1
	ex de,hl			;42e3
	pop hl			;42e4
	ld b,003h		;42e5   ; y el ultimo tercio solo lleva tres
	call L_4021		;42e7   ; DISCO: 55 bytes distintos del cartucho, con bytes de mas o de menos (tras TITULO_RESTA)
	ld hl,00040h		;42ea
	add hl,de			;42ed
	ex de,hl			;42ee
	jr L_42A1		;42ef
L_42F1:
	ld a,008h		;42f1
	ld (0e018h),a		;42f3
	ld hl,04f8bh		;42f6
	call ESCRIBE_ROTULO		;42f9
L_42FC:
	call L_4A72		;42fc   ; una tecla?
	and a			;42ff
	jp nz,L_4309		;4300
	ld a,(0e018h)		;4303   ; la cuenta (0xE018)
	or a			;4306
	jr nz,L_42FC		;4307
L_4309:
	ld b,0e1h		;4309   ; registro 7 = 0xE1: el borde
	ld c,007h		;430b
	call 00047h		;430d   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	call PINTA_LA_PANTALLA_FIJA		;4310   ; la pantalla del titulo
	call L_4A26		;4313   ; la mano del menu
L_4316:
	ld a,008h		;4316
	ld (0e018h),a		;4318
	xor a			;431b
	ld (0e061h),a		;431c   ; y ocho puntos mas, unos cinco segundos, antes de que se aburra
TITULO_DEMO:		; Arranca la demo, que juega sola
	ld hl,0e014h		;431f
	ld a,001h		;4322
	ld (hl),a			;4324   ; la demo se marca en 0xE014, y se le da una vida
	ld (0e002h),a		;4325
	ld a,(0e018h)		;4328   ; y si nadie toca nada, arranca la demo
	or a			;432b
	jp z,EMPIEZA_PARTIDA		;432c
L_432F:
	xor a			;432f
	ld (0e021h),a		;4330   ; los tres canales de sonido callados antes de arrancar la demo
	ld (0e029h),a		;4333
	ld (0e031h),a		;4336
	ld (0e002h),a		;4339   ; DISCO: 49 bytes distintos del cartucho, con bytes de mas o de menos (tras FIN_DE_PARTIDA) | al salir de la demo se apaga todo y se lee la tecla
	ld (hl),a			;433c
	call L_4A72		;433d
L_4340:
	ld hl,0e062h		;4340   ; 0xE062: los jugadores elegidos
	ld a,(0e061h)		;4343   ; la tecla del menu (0xE061)
	and a			;4346
	jr z,TITULO_DEMO		;4347   ; ninguna: a la demo
	and 030h		;4349   ; bits 4 y 5: espacio o disparo
	jr nz,L_4353		;434b
	inc (hl)			;434d   ; si no, el otro numero de jugadores...
	call L_4A26		;434e   ; ...y la mano en su sitio
	jr L_4316		;4351
L_4353:
	call L_4A26		;4353   ; la mano en su sitio
	ld a,(0e062h)		;4356   ; los jugadores...
	and 001h		;4359
	ld (0e000h),a		;435b   ; ...a 0xE000
	ld hl,04f2bh		;435e   ; "1 PLAYER"...
	jr z,L_4366		;4361
	ld hl,04f37h		;4363   ; ...o "2 PLAYERS"
L_4366:
	push hl			;4366
	call PINTA_LA_PANTALLA_FIJA		;4367
	pop hl			;436a
	ld de,00bf8h		;436b   ; dos cuentas de golpe: 0xE019 a 0xF8 y 0xE01A a once
	ld (0e019h),de		;436e   ; los dos bytes se escriben de una vez con un `ld (nn),de`
PINTA_ROTULOS_BUCLE:
	push hl			;4372
ESPERA_FOTOGRAMA:
	ld hl,0e019h		;4373
	ld a,(hl)			;4376   ; aqui se espera a que la interrupcion de la vuelta al contador
	or a			;4377
	jr nz,ESPERA_FOTOGRAMA		;4378
	ld (hl),0f8h		;437a   ; 0xE019 lo SUBE la interrupcion, asi que puesto a 0xF8 da la vuelta en ocho fotogramas
	inc hl			;437c
	dec (hl)			;437d   ; y 0xE01A va contando los once pasos de la presentacion
	ex de,hl			;437e
	pop hl			;437f
	jr z,MUSICA_DE_ARRANQUE		;4380   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `jr z,$+34` -> `jr z,MUSICA_DE_ARRANQUE`; `jr nz,$+18` -> `jr nz,L_4396`
	inc de			;4382
	ld a,(de)			;4383
	push hl			;4384
	or a			;4385   ; un paso pinta y el siguiente borra, alternando
	jr nz,L_4396		;4386
	inc a			;4388
	ld (de),a			;4389
	ld d,(hl)			;438a   ; el destino de cada rotulo viene en la propia tabla, dos bytes
	inc hl			;438b
	ld e,(hl)			;438c
	ld bc,01a00h		;438d
	call L_402D		;4390   ; DISCO: 29 bytes distintos del cartucho, con bytes de mas o de menos (tras ESPERA_FOTOGRAMA)
	pop hl			;4393
	jr PINTA_ROTULOS_BUCLE		;4394
L_4396:
	xor a			;4396
	ld (de),a			;4397
	call ESCRIBE_ROTULO		;4398
	pop hl			;439b
	jr PINTA_ROTULOS_BUCLE		;439c
MUSICA_DE_ARRANQUE:		; Los tres canales con los tres programas de 0x7AA0, 0x7AF8 y 0x7B50
	di			;439e   ; los tres canales, con los tres programas de la musica de arranque
	ld hl,07aa0h		;439f   ; los tres canales, con los tres programas de la musica de arranque
	ld (0e020h),hl		;43a2
	ld hl,07af8h		;43a5   ; el canal 2, con el suyo
	ld (0e028h),hl		;43a8
	ld hl,07b50h		;43ab
	ld (0e030h),hl		;43ae
	ld a,001h		;43b1   ; los cuatro bytes de arranque de los canales, uno por ficha
	ld (0e03fh),a		;43b3
	ld (0e027h),a		;43b6
	ld (0e02fh),a		;43b9
	ld (0e037h),a		;43bc
	ld hl,00303h		;43bf   ; los dos jugadores empiezan con tres vidas
	ld (0e002h),hl		;43c2
	call L_4B45		;43c5   ; DISCO: 20 bytes distintos del cartucho, con bytes de mas o de menos (tras MUSICA_DE_ARRANQUE) | la pantalla se borra antes de escribir el rotulo
	ld de,0792bh		;43c8
	call L_4015		;43cb
	ld hl,04f45h		;43ce
	call ESCRIBE_ROTULO_BUCLE		;43d1
	ei			;43d4
	ld a,002h		;43d5
	call ESPERA		;43d7   ; dos puntos de espera con el rotulo puesto
EMPIEZA_PARTIDA:		; Vidas, epoca 1, ronda 1 y el marcador a cero
	ld a,065h		;43da   ; 0xE051 es la cuenta atras que lleva la fase
	ld (0e051h),a		;43dc
	ld hl,00101h		;43df   ; dos vidas por jugador
	ld (0e180h),hl		;43e2
	ld (0e182h),hl		;43e5
	ld (0e005h),hl		;43e8   ; la primera vida extra, a los 10000 puntos
	ld hl,00000h		;43eb
	ld (0e040h),hl		;43ee
	ld hl,0e110h		;43f1   ; 0x18 bytes de estado del jugador a cero
	ld b,018h		;43f4
BORRA_ESTADO_DEL_JUGADOR:
	xor a			;43f6
	ld (hl),a			;43f7
	inc hl			;43f8
	djnz BORRA_ESTADO_DEL_JUGADOR		;43f9
	ld a,019h		;43fb
	ld (0e120h),a		;43fd   ; 0x19 son VEINTICINCO: los enemigos que hay que derribar en la fase, y la misma cifra a la cuenta que se ensena
	ld (0e122h),a		;4400
	ld (0e042h),a		;4403   ; y la misma cuenta al marcador que se ensena
	ld (0e043h),a		;4406
EMPIEZA_EPOCA:		; Monta la pantalla de la epoca que toca
	ld a,014h		;4409   ; la epoca nueva empieza por borrar y repintar la pantalla entera
	ld (0e130h),a		;440b   ; veinte pasos de la interrupcion, o sea unos trece segundos, hasta el primer grupo
	ld a,002h		;440e
	call ESPERA		;4410   ; otros dos puntos antes de empezar
	call L_4B45		;4413   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos (tras EMPIEZA_EPOCA)
	ld hl,04fa6h		;4416
	call ESCRIBE_ROTULO		;4419
	ld a,(0e014h)		;441c
	or a			;441f
	jr z,EPOCA_UN_JUGADOR		;4420
	xor a			;4422   ; en la demo se juega siempre con un solo jugador
	ld (0e000h),a		;4423
EPOCA_UN_JUGADOR:
	ld a,(0e000h)		;4426   ; con un solo jugador se borra el hueco del segundo del marcador
	or a			;4429
	jr nz,L_443D		;442a
	ld de,078f9h		;442c
	ld bc,00200h		;442f   ; 0x200 casillas: el hueco entero del segundo jugador
	call L_402D		;4432   ; DISCO: 44 bytes distintos del cartucho, con bytes de mas o de menos (tras EPOCA_UN_JUGADOR)
	ld de,07919h		;4435
	ld b,006h		;4438
	call L_402D		;443a
L_443D:
	ld c,000h		;443d
	call BORRA_AREA_CON_C		;443f
EMPIEZA_VIDA:		; Coloca el avion, borra los actores y carga los graficos de la epoca
	ld de,0795ah		;4442   ; el rotulo de la epoca en el marcador: cuatro caracteres por epoca
	call L_4CFF		;4445
	dec a			;4448
	rlca			;4449   ; dos rotaciones: la epoca por cuatro, que son los caracteres de su rotulo
	rlca			;444a
	ld hl,04eb8h		;444b
	call L_4010		;444e
	ld b,004h		;4451   ; cuatro caracteres: el rotulo de la epoca
	call L_4021		;4453
	ld hl,0e121h		;4456
	call L_4038		;4459
	rlca			;445c   ; el `rlca` pasa el numero de jugador a desplazamiento: cada uno tiene su pareja de bytes
	call L_4010		;445d
	xor a			;4460
	ld (hl),a			;4461   ; ningun enemigo en pantalla al empezar
	ld hl,0e03fh		;4462
	ld a,(hl)			;4465
	ld b,010h		;4466   ; dieciseis puntos de espera -unos diez segundos-, o seis si se venia de morir
L_4468:
	ld (hl),000h		;4468
	dec a			;446a
	jr z,VIDA_ESPERA		;446b
	ld b,006h		;446d
VIDA_ESPERA:
	ld a,b			;446f
	ld (0e018h),a		;4470
	ld hl,0e200h		;4473   ; y las cuatro paginas de fichas y sprites, a cero de una tacada
	ld de,0e201h		;4476
	ld bc,001ffh		;4479   ; 0x1FF bytes mas el que se siembra: las cuatro paginas enteras
	ld (hl),000h		;447c
	ldir		;447e
	di			;4480
	ld hl,06addh		;4481
	ld de,06060h		;4484   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,008h		;4487   ; ocho bytes: un caracter
	call L_4021		;4489
	ld hl,06f18h		;448c   ; los dieciseis dibujos del avion, uno por direccion
	ld de,05800h		;448f
	ld b,020h		;4492   ; 0x20 bytes en total para los dieciseis: dos por dibujo
	call L_4021		;4494
	ld de,05a00h		;4497
	ld hl,071deh		;449a   ; 256 bytes de patrones de sprite comunes
	ld b,000h		;449d   ; B a cero son 256 vueltas
	call L_4021		;449f
	ld de,06340h		;44a2
	call L_4015		;44a5
	ld c,003h		;44a8   ; tres tercios, uno por pasada
BORRA_TRES_TERCIOS:
	xor a			;44aa   ; la tabla de color se borra en los tres tercios
	ld b,a			;44ab
	call L_4031		;44ac
	dec c			;44af
	jr nz,BORRA_TRES_TERCIOS		;44b0
	ld de,l4340h		;44b2
	call L_4015		;44b5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,003h		;44b8
BORRA_TRES_TERCIOS_2:
	xor a			;44ba   ; y la de nombres tambien
	ld b,a			;44bb   ; B a cero son 256 casillas
	call L_4031		;44bc
	dec c			;44bf
	jr nz,BORRA_TRES_TERCIOS_2		;44c0
	call L_4CFF		;44c2   ; la epoca decide los dibujos, el color del cielo y las nubes
	push af			;44c5
	ld de,06058h		;44c6
	ld hl,06abdh		;44c9
	cp 003h		;44cc   ; las epocas 1 y 2 comparten nubes
	jr c,CARGA_NUBES		;44ce
	ld hl,06ac5h		;44d0
	jr z,CARGA_NUBES		;44d3
	ld hl,06acdh		;44d5
	cp 004h		;44d8
	jr z,CARGA_NUBES		;44da
	ld hl,06ad5h		;44dc
CARGA_NUBES:
	ld b,008h		;44df   ; la nube de la pantalla de titulo, un caracter por epoca
	call L_4021		;44e1
	pop af			;44e4
	ld hl,073e1h		;44e5   ; la epoca 1
	ld de,05900h		;44e8
	ld b,000h		;44eb   ; B a cero otra vez: los 256 bytes de los dibujos de la epoca
	dec a			;44ed
	jp nz,EPOCA_2		;44ee   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_4021		;44f1
	ld de,06340h		;44f4
	ld hl,06bdfh		;44f7
	call L_4015		;44fa
	ld b,005h		;44fd
	call SUBE_CARACTERES_GIRADOS		;44ff   ; los caracteres del fondo se suben girados: el mismo dibujo vale para varias direcciones
	jp CARGA_MARCADOR		;4502
EPOCA_2:
	dec a			;4505   ; la epoca 2
	jr nz,EPOCA_3		;4506
	ld hl,074e1h		;4508
	call L_4021		;450b
	ld de,06340h		;450e
	ld hl,06c84h		;4511
	call L_4015		;4514
	ld b,005h		;4517   ; cinco caracteres de color por epoca
	call SUBE_CARACTERES_GIRADOS		;4519
	jp CARGA_MARCADOR		;451c
EPOCA_3:
	dec a			;451f   ; la epoca 3 solo sube 0x60 bytes: sus enemigos son TRES dibujos, no ocho
	jr nz,EPOCA_4		;4520
	ld hl,075dfh		;4522
	ld b,060h		;4525   ; y por eso el bloque de la epoca 3 cabe en 96 bytes
	call L_4021		;4527
	ld hl,06d29h		;452a
	ld de,06340h		;452d
	call L_4015		;4530
	ld b,005h		;4533
	call SUBE_CARACTERES_GIRADOS		;4535
	jr CARGA_MARCADOR		;4538
EPOCA_4:
	dec a			;453a   ; y la epoca 4 vuelve a los ocho
	jr nz,EPOCA_5		;453b
	ld hl,0763fh		;453d   ; la epoca 4 vuelve a los ocho dibujos, 256 bytes
	ld b,000h		;4540
	call L_4021		;4542
	ld hl,06dceh		;4545
	ld de,06340h		;4548
	call L_4015		;454b
	ld b,005h		;454e
	call SUBE_CARACTERES_GIRADOS		;4550
	jr CARGA_MARCADOR		;4553
EPOCA_5:
	call L_4015		;4555   ; la epoca 5, que necesita dos tandas de ocho bloques
	ld hl,0773fh		;4558
	ld c,002h		;455b
	ld b,008h		;455d
EPOCA_5_BUCLE:
	push bc			;455f   ; la epoca 5 sube el mismo dibujo ocho veces: su platillo no gira
	push hl			;4560
	ld b,020h		;4561   ; 0x20 bytes por tanda: cuatro caracteres
	call vuelca_b		;4563   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;4566
	pop bc			;4567
	djnz EPOCA_5_BUCLE		;4568   ; dos tandas de ocho, una por juego de dibujos
	ld de,05a00h		;456a   ; y la segunda mitad va al bloque comun, encima de los misiles
	call L_4015		;456d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld b,008h		;4570
	ld hl,0775fh		;4572
	dec c			;4575
	jr nz,EPOCA_5_BUCLE		;4576
	ld hl,06e73h		;4578
	ld de,06340h		;457b
	call L_4015		;457e
	ld b,005h		;4581
	call SUBE_CARACTERES_GIRADOS		;4583
CARGA_MARCADOR:		; Los caracteres del marcador y la fila de arriba
	ld hl,079f0h		;4586   ; las diez cifras del marcador, otra vez, con su otro color
	ld de,06638h		;4589
	ld b,050h		;458c   ; 0x50 bytes: diez caracteres del fondo comunes
	call L_4021		;458e
	ld de,04008h		;4591   ; la fila de arriba se pinta aparte, con su propia lista
	call L_4015		;4594
	ld c,00ch		;4597   ; doce tramos de fondo en la primera epoca, trece en la segunda y once en la tercera
	call L_4CFF		;4599   ; y el fondo, que se pinta con listas de (cuantos, caracter)
	ld hl,04d75h		;459c
	dec a			;459f
	jr z,PINTA_FONDO_DE_LA_EPOCA		;45a0
	ld hl,04d9dh		;45a2
	ld c,00dh		;45a5
	dec a			;45a7
	jr z,PINTA_FONDO_DE_LA_EPOCA		;45a8
	ld hl,04dbeh		;45aa
	ld c,00bh		;45ad
	dec a			;45af
	jr z,PINTA_FONDO_DE_LA_EPOCA		;45b0
	ld hl,04de9h		;45b2
	ld c,00ch		;45b5
	dec a			;45b7
	jr z,PINTA_FONDO_DE_LA_EPOCA		;45b8
	ld hl,04e0fh		;45ba
PINTA_FONDO_DE_LA_EPOCA:
	ld a,(hl)			;45bd   ; un 0xFF en la lista quiere decir "aqui va un bloque entero"
	inc a			;45be   ; un 0xFF en la lista no es un caracter: es una orden de bloque
	call z,PINTA_BLOQUE_DE_FONDO		;45bf
	ld b,(hl)			;45c2   ; y si no, es una pareja (cuantos, caracter)
	inc hl			;45c3
	ld a,(hl)			;45c4
	call L_4031		;45c5   ; y si no, se rellenan tantas casillas como diga
	inc hl			;45c8
	ld a,(hl)			;45c9   ; y otro 0xFF detras cierra la fila
	inc a			;45ca
	call z,PINTA_BLOQUE_DE_FONDO		;45cb
	dec c			;45ce
	jr nz,PINTA_FONDO_DE_LA_EPOCA		;45cf
	ld de,02000h		;45d1   ; el fondo se pinta en la tabla de color, no en la de nombres
	ld hl,06800h		;45d4
	call COPIA_VRAM_A_VRAM		;45d7
	ld de,00000h		;45da
	ld hl,l4800h		;45dd
	call COPIA_VRAM_A_VRAM		;45e0
	ei			;45e3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_4CFF		;45e4
	ld de,04e27h		;45e7
	dec a			;45ea
	jr z,MONTA_SPRITES_DE_LA_EPOCA		;45eb
	ld de,04e3ch		;45ed
	dec a			;45f0
	jr z,MONTA_SPRITES_DE_LA_EPOCA		;45f1
	ld de,04e51h		;45f3
	dec a			;45f6
	jr z,MONTA_SPRITES_DE_LA_EPOCA		;45f7
	ld de,04e66h		;45f9
	dec a			;45fc
	jr z,MONTA_SPRITES_DE_LA_EPOCA		;45fd
	ld de,04e7bh		;45ff
MONTA_SPRITES_DE_LA_EPOCA:
	ld hl,0e380h		;4602   ; los 21 sprites de la epoca: patron y color, y todos fuera de pantalla
	ld c,007h		;4605   ; siete grupos de sprites, cada uno con su cuenta al frente
MONTA_SPRITES_GRUPO:
	ld a,(de)			;4607
	ld b,a			;4608
	inc de			;4609
MONTA_SPRITES_UNO:
	push de			;460a
	ld (hl),0d1h		;460b   ; todos los sprites arrancan fuera de pantalla, en Y=0xD1
	inc hl			;460d
	ld (hl),0ffh		;460e
	inc hl			;4610
	ld a,(de)			;4611   ; y con la posicion que dice la lista, que va de dos en dos
	ld (hl),a			;4612
	inc hl			;4613
	inc de			;4614
	ld a,(de)			;4615
	ld (hl),a			;4616
	inc hl			;4617
	pop de			;4618
	djnz MONTA_SPRITES_UNO		;4619   ; tantos sprites como diga la cuenta del grupo
	inc de			;461b
	inc de			;461c
	dec c			;461d
	jr nz,MONTA_SPRITES_GRUPO		;461e   ; y se pasa al grupo siguiente hasta agotar los siete
	call BORRA_EL_AREA_DE_JUEGO		;4620   ; DISCO: 3 bytes distintos del cartucho, con bytes de mas o de menos (tras MONTA_SPRITES_UNO)
	ld a,001h		;4623
	ld (0e015h),a		;4625   ; 0xE015 dice que hay fase en marcha
	xor a			;4628
	ld (0e146h),a		;4629   ; 0xE146 a cero: no hay aviso de fase pendiente
	ld hl,04d25h		;462c   ; las nueve nubes, a sus casillas de salida
	ld de,0e210h		;462f
	ld bc,0001ch		;4632   ; 0x1C bytes: las nueve nubes y su cierre
	ldir		;4635
	ld hl,0e100h		;4637
	ld (hl),001h		;463a   ; el fondo arranca con el bit 0 puesto: acelerando
	inc hl			;463c
	ld (hl),004h		;463d   ; la direccion del fondo arranca en la 4 y su cuenta atras en 3
	inc hl			;463f
	ld (hl),003h		;4640
	inc hl			;4642
	ld (hl),000h		;4643
	ld hl,079ach		;4645   ; el marcador que se dibuja solo, casilla a casilla
	ld (0e039h),hl		;4648   ; 0xE039 guarda por donde va el marcador que se dibuja solo
	ld hl,0e03bh		;464b
	ld (hl),001h		;464e   ; y 0xE03B es su cuenta atras entre casilla y casilla
	ld hl,00000h		;4650
	ld (0e03ch),hl		;4653
	xor a			;4656
	ld (0e03eh),a		;4657
	ld hl,0e120h		;465a
	call L_4038		;465d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	rlca			;4660   ; el `rlca` convierte el numero de jugador en desplazamiento de dos bytes
	call L_4010		;4661
	ld c,000h		;4664
	ld a,(hl)			;4666
CUENTA_ENEMIGOS_QUE_FALTAN:
	inc c			;4667   ; cuantos enemigos faltan, en grupos de cinco
	sub 005h		;4668
	jr z,GUARDA_ENEMIGOS_QUE_FALTAN		;466a
	jr nc,CUENTA_ENEMIGOS_QUE_FALTAN		;466c
GUARDA_ENEMIGOS_QUE_FALTAN:
	ld a,c			;466e
	ld (0e044h),a		;466f
PINTA_VIDAS:		; Los aviones que quedan, en la fila de abajo
	ld hl,0e002h		;4672   ; las vidas se pintan en la fila de abajo, siete como mucho
	call LEE_POR_JUGADOR		;4675   ; DISCO: 16 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_VIDAS)
	ld de,07a59h		;4678   ; los aviones que le quedan al jugador, en la fila de abajo
	ld b,007h		;467b   ; siete casillas: el hueco entero de las vidas
	ld c,000h		;467d
	call L_402D		;467f
	ld a,(hl)			;4682
	dec a			;4683
	jr z,PARTIDA_MIRA_MARCADOR		;4684
	cp 008h		;4686
	jr c,PINTA_VIDAS_BUCLE		;4688
	ld a,007h		;468a
PINTA_VIDAS_BUCLE:
	ld b,a			;468c   ; siete vidas es lo mas que cabe en la fila
	ld de,07a59h		;468d
	ld c,009h		;4690   ; y luego se pintan tantos aviones como vidas queden
	call L_402D		;4692   ; DISCO: 3 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_VIDAS_BUCLE)
PASO_DE_LA_PARTIDA:		; El bucle exterior: lo que el programa principal hace mientras se juega
	ld hl,0e044h		;4695   ; 0xE044 avisa de que ha cambiado el numero de enemigos que faltan
	ld a,(hl)			;4698
	ld c,a			;4699
	ld (hl),000h		;469a   ; el aviso se consume al leerlo
	or a			;469c
	jr nz,PINTA_ENEMIGOS_QUE_FALTAN		;469d
PARTIDA_MIRA_MARCADOR:
	ld c,001h		;469f   ; 0xE1A0 avisa de que hay que repintar la cuenta de enemigos
	ld hl,0e1a0h		;46a1
	ld a,(hl)			;46a4
	ld (hl),000h		;46a5
	or a			;46a7
	jr nz,PINTA_ENEMIGOS_QUE_FALTAN		;46a8   ; con el aviso puesto se repinta aunque no haya cambiado la cuenta
	ld hl,0e120h		;46aa
	call L_4038		;46ad   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `call 04032h` -> `call L_4038`; `call 04012h` -> `call L_4010`; `call 04032h` -> `call L_4038`; `call 04012h` -> `call L_4010`; `jr c,$+75` -> `jr c,L_470A`
	rlca			;46b0
	call L_4010		;46b1
	ld b,(hl)			;46b4   ; la cuenta que se ensena y la de verdad no son la misma
	ld hl,0e042h		;46b5
	call L_4038		;46b8
	call L_4010		;46bb
	ld a,(hl)			;46be
	ld c,000h		;46bf
	cp b			;46c1
	jr c,L_470A		;46c2   ; si ya coinciden no hay nada que repintar
	or a			;46c4
	jr z,PINTA_ENEMIGOS_QUE_FALTAN		;46c5
PARTIDA_DESCUENTA:
	inc c			;46c7   ; cuantos grupos de cinco quedan
	sub 005h		;46c8
	jr nz,PARTIDA_DESCUENTA		;46ca
	ld a,(hl)			;46cc
	sub 005h		;46cd   ; y la cuenta que se ensena baja de cinco en cinco hasta alcanzar a la de verdad
	ld (hl),a			;46cf
PINTA_ENEMIGOS_QUE_FALTAN:
	push bc			;46d0   ; los enemigos que faltan se ensenan como marcas, de cinco en cinco
	ld de,07999h		;46d1
	push de			;46d4
	ld c,002h		;46d5
PINTA_ENEMIGOS_BORRA:
	ld b,005h		;46d7   ; dos filas de cinco marcas
	call L_4015		;46d9   ; DISCO: 71 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_ENEMIGOS_BORRA)
	xor a			;46dc
	call L_4031		;46dd
	ex de,hl			;46e0
	ld a,020h		;46e1   ; la segunda fila va 32 casillas mas alla
	call L_4010		;46e3
	ex de,hl			;46e6
	dec c			;46e7
	jr nz,PINTA_ENEMIGOS_BORRA		;46e8
	pop de			;46ea
	pop bc			;46eb
	ld a,c			;46ec
	or a			;46ed
	jr z,L_470A		;46ee
PINTA_ENEMIGOS_MARCAS:
	ld b,005h		;46f0   ; cinco marcas por fila
	call L_4015		;46f2
L_46F5:
	ld a,00bh		;46f5   ; el caracter 0x0B (la marca de enemigo)...
	exx			;46f7
	out (c),a		;46f8   ; ...a la VRAM
	exx			;46fa
	ei			;46fb
	dec c			;46fc   ; una casilla menos en la fila
	jr z,L_470A		;46fd
	djnz L_46F5		;46ff   ; hasta llenar la fila o agotar los grupos
	ex de,hl			;4701
	ld a,020h		;4702   ; la fila siguiente
	call L_4010		;4704
	ex de,hl			;4707
	jr PINTA_ENEMIGOS_MARCAS		;4708
L_470A:
	ld hl,0e056h		;470a   ; 0xE056
	ld a,(hl)			;470d
	and a			;470e
	jr nz,INTERRUPCION_SPRITES		;470f   ; distinto de cero: solo los sprites
	ld a,(0e019h)		;4711   ; la cuenta de 0xE019...
	dec l			;4714
	cp (hl)			;4715   ; ...contra la de antes (0xE018)
	jr z,INTERRUPCION_SPRITES		;4716
	ld (hl),a			;4718   ; guardada
	ld a,(0e014h)		;4719   ; la demo (0xE014)
	and a			;471c
	call z,PARPADEA_EL_JUGADOR		;471d   ; en partida, el parpadeo del jugador
INTERRUPCION_FASE:
	ld hl,0e01fh		;4720   ; 0xE01F cuenta de 0 a 5: el ciclo de reparto de la interrupcion
	ld a,(hl)			;4723
	inc a			;4724
	cp 006h		;4725
	jr nz,INTERRUPCION_DESPACHA		;4727
	xor a			;4729
INTERRUPCION_DESPACHA:		; Reparte el trabajo entre los seis fotogramas del ciclo (en el cartucho, 0x40A2)
	ld (hl),a			;472a   ; seis entradas, una por fotograma del ciclo
	ld hl,040cch		;472b   ; DISCO: 36 bytes distintos del cartucho, con bytes de mas o de menos (tras INTERRUPCION_DESPACHA)
	call LEE_PALABRA_DE_TABLA		;472e
	call L_4112		;4731
	ld a,(0e145h)		;4734   ; 0xE145 con algo en los tres bits altos: la fase esta en una transicion y no se miran choques (direcciones del cartucho)
	and 0e0h		;4737
	jr nz,INTERRUPCION_SPRITES		;4739
	ld a,(0e22fh)		;473b
	and a			;473e
	jr nz,INTERRUPCION_SPRITES		;473f
	call MIRA_LOS_CHOQUES		;4741
	call CHOQUE_CON_EL_PASAJERO		;4744
	call CHOQUE_DEL_JUGADOR		;4747
	call CHOQUE_CON_LOS_AVIONES		;474a
	call CHOQUE_CON_LOS_DISPAROS_ENEMIGOS		;474d
INTERRUPCION_SPRITES:		; Sube los 0x60 bytes de 0xE380 a la tabla de atributos de sprite
	ld hl,0e380h		;4750
	ld de,07b00h		;4753   ; 0x7B1D es la tabla de atributos de sprites, y son 0x60 bytes: 24 sprites
	ld b,060h		;4756
	call L_4021		;4758   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos (tras INTERRUPCION_SPRITES)
MIRA_RECORD:		; Si los puntos pasan del record, el record cambia
	ei			;475b   ; si los puntos pasan del record, el record cambia
	ld hl,0e00dh		;475c
	call L_4038		;475f
	jr z,MIRA_RECORD_RESTA		;4762
	ld l,010h		;4764
MIRA_RECORD_RESTA:
	ld de,0e013h		;4766
	ld b,003h		;4769   ; el record son tres bytes en BCD
	or a			;476b
MIRA_RECORD_BUCLE:
	ld a,(de)			;476c   ; la resta de tres bytes, del mas bajo al mas alto, dice quien va delante
	sbc a,(hl)			;476d
	dec hl			;476e
	dec de			;476f
	djnz MIRA_RECORD_BUCLE		;4770
	jr nc,PINTA_RECORD		;4772
	inc hl			;4774
	inc de			;4775
	ld bc,00003h		;4776   ; si el jugador ha pasado al record, se copia encima
	ldir		;4779
PINTA_RECORD:
	ld hl,0e011h		;477b
	ld de,07859h		;477e
	call PINTA_SEIS_CIFRAS		;4781   ; DISCO: 17 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_RECORD)
	ld a,(0e014h)		;4784   ; en la demo no se repinta el marcador del jugador
	or a			;4787
	jr nz,MIRA_SI_HA_MUERTO		;4788
	ld hl,0e00bh		;478a
	ld de,078b9h		;478d
	call L_4038		;4790
	jr z,L_479A		;4793
	ld l,00eh		;4795
	ld de,07919h		;4797
L_479A:
	call PINTA_SEIS_CIFRAS		;479a   ; DISCO: 3 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_PUNTOS_DEL_JUGADOR)
MIRA_SI_HA_MUERTO:
	ld hl,0e050h		;479d   ; 0xE050 se pone al estrellarse
	ld a,(0e014h)		;47a0
	or a			;47a3
	jr z,MUERTE_DEL_JUGADOR		;47a4
	ld a,(hl)			;47a6   ; en la demo, morirse solo sirve para pasar al otro jugador
	or a			;47a7
	jp z,L_4908		;47a8   ; DISCO: 20 bytes distintos del cartucho, con bytes de mas o de menos (tras MIRA_SI_HA_MUERTO)
	xor a			;47ab
	ld (hl),a			;47ac
	jp CAMBIA_DE_JUGADOR		;47ad
MUERTE_DEL_JUGADOR:
	ld a,(hl)			;47b0   ; el jugador se ha estrellado
	or a			;47b1
	jp z,MIRA_VIDA_EXTRA		;47b2
	ld a,0d0h		;47b5   ; al morir, el sprite del avion se manda a Y=0xD0, fuera de la pantalla
	ld (0e380h),a		;47b7
	call APAGA_LOS_SPRITES		;47ba
PREPARA_VIDA_NUEVA:
	xor a			;47bd   ; la vida nueva empieza sin fase en marcha
	ld (0e015h),a		;47be
	ex de,hl			;47c1
	ld hl,0e124h		;47c2   ; se limpian las cuentas de la vida que empieza
	call LEE_POR_JUGADOR		;47c5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	xor a			;47c8
	ld (hl),a			;47c9
	inc hl			;47ca
	inc hl			;47cb
	ld (hl),a			;47cc
	ld a,(0e004h)		;47cd   ; si no le quedan vidas, le toca al otro jugador
	or a			;47d0
	jr z,VIDA_ESPERA_FOTOGRAMA		;47d1
	ld hl,0e002h		;47d3
	call LEE_POR_JUGADOR		;47d6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;47d9
	ld (hl),000h		;47da   ; al perder la ultima vida el hueco queda a cero
	dec a			;47dc
	jp z,CAMBIA_DE_JUGADOR		;47dd
L_47E0:
	inc (hl)			;47e0   ; y si aun le quedan, se le descuenta una
	ex de,hl			;47e1
VIDA_ESPERA_FOTOGRAMA:
	ld hl,0e019h		;47e2
	ld a,(hl)			;47e5
	rrca			;47e6   ; esto solo se hace un fotograma de cada dos
	jp nc,PASO_DE_LA_PARTIDA		;47e7
	ld (hl),000h		;47ea
	ex de,hl			;47ec
	inc hl			;47ed
	ld a,065h		;47ee   ; 0x65 es la cuenta con la que empieza cada fase
	cp (hl)			;47f0   ; al llegar a 0x65 la cuenta, se cambia de epoca
	jr nz,BAJA_LA_CUENTA		;47f1   ; DISCO: 43 bytes distintos del cartucho, con bytes de mas o de menos (tras VIDA_ESPERA_FOTOGRAMA)
	push hl			;47f3
	ld de,l47e0h		;47f4
	call L_4CFF		;47f7
	inc a			;47fa
	ld hl,04d79h		;47fb   ; cada epoca borra la pantalla con su propia pareja (cuantos, caracter)
	cp 006h		;47fe   ; la sexta vuelta al contador vuelve a la primera epoca
L_4800:
	jr z,L_4818		;4800
	ld hl,04da1h		;4802   ; el sonido del bicho grande de la epoca 2...
	dec a			;4805
	dec a			;4806
	jr z,L_4818		;4807
	ld hl,04dc2h		;4809   ; ...de la 3...
	dec a			;480c
	jr z,L_4818		;480d
	ld hl,04dedh		;480f   ; ...de la 4...
	dec a			;4812
	jr z,L_4818		;4813
	ld hl,04e13h		;4815   ; ...o de la 5
L_4818:
	ld b,(hl)			;4818   ; B y C del bloque
	inc hl			;4819
	ld c,(hl)			;481a
	call L_402D		;481b   ; a la VRAM
	ld de,00000h		;481e
	ld hl,l4800h		;4821   ; y el tercero borrado se copia a los otros dos, que es lo barato
	call COPIA_VRAM_A_VRAM		;4824   ; el tercero, a los otros dos tercios
	ld hl,07bb1h		;4827   ; DISCO: 2 bytes distintos del cartucho, con bytes de mas o de menos (tras CAMBIA_DE_EPOCA) | y suena la musica de la epoca nueva
	ld (0e020h),hl		;482a
	ld a,004h		;482d   ; el canal 4 es el de la musica
	ld (0e027h),a		;482f
	pop hl			;4832
BAJA_LA_CUENTA:
	dec (hl)			;4833   ; y la cuenta baja un paso
L_4834:
	ld a,001h		;4834   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos (tras PASO_DEL_ROTULO)
	ld (0e056h),a		;4836
	call PASO_DEL_ROTULO_DEL_TITULO		;4839
	ld a,(0e051h)		;483c
	or a			;483f
	jr z,L_484B		;4840
	ld bc,00010h		;4842   ; mientras la fase se acaba sola, dieciseis puntos por fotograma
	call SUMA_PUNTOS		;4845   ; el jugador cobra por lo que queda vivo cuando la fase se acaba sola
	jp PASO_DE_LA_PARTIDA		;4848   ; DISCO: 7 bytes distintos del cartucho, con bytes de mas o de menos (tras PASO_DEL_ROTULO)
L_484B:
	xor a			;484b
	ld (0e056h),a		;484c
MIRA_FIN_DE_FASE:
	ld hl,0e03eh		;484f   ; 0xE03E lo pone el rotulo cuando acaba su animacion
	ld a,(hl)			;4852
	ld (hl),000h		;4853   ; el aviso se consume al leerlo
	or a			;4855
	jr nz,FASE_SIGUIENTE		;4856
FASE_ESPERA:
	ld a,(0e019h)		;4858   ; y si no, a esperar un fotograma si y otro no
	rrca			;485b
	jr nc,FASE_ESPERA		;485c
	xor a			;485e
	ld (0e019h),a		;485f
	jr L_4834		;4862   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `jr $-39` -> `jr L_4834`
FASE_SIGUIENTE:		; La ronda sube, y con ella la epoca y los enemigos que hacen falta
	ld a,(0e021h)		;4864   ; antes de pasar de fase se espera a que se acabe lo que este sonando
	or a			;4867
	jr nz,FASE_SIGUIENTE		;4868
	xor a			;486a
	ld (0e03eh),a		;486b
	ld hl,0e050h		;486e
	ld (hl),000h		;4871
	inc hl			;4873
	ld (hl),065h		;4874   ; la cuenta de la fase, otra vez a 0x65
	ld hl,0e182h		;4876
	call LEE_POR_JUGADOR		;4879   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	inc a			;487c   ; la ronda sube de una en una, y en BCD
	daa			;487d
	ld (hl),a			;487e
	dec hl			;487f
	dec hl			;4880
	inc (hl)			;4881   ; y la epoca con ella, de la 1 a la 5 y vuelta a empezar
	ld a,(hl)			;4882
	cp 006h		;4883   ; pasada la quinta epoca se vuelve a la primera
	jr c,CUANTOS_ENEMIGOS		;4885
	ld (hl),001h		;4887
CUANTOS_ENEMIGOS:
	ld hl,0e120h		;4889
	call L_4038		;488c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,CUANTOS_ENEMIGOS_PREPARA		;488f
	inc hl			;4891
	inc hl			;4892
CUANTOS_ENEMIGOS_PREPARA:
	push hl			;4893
	ld hl,0e182h		;4894
	call LEE_POR_JUGADOR		;4897   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;489a
	ld c,019h		;489b   ; 25 enemigos la primera ronda
	ld b,006h		;489d   ; el escalon sube de cinco en cinco rondas
CUANTOS_ENEMIGOS_BUCLE:		; Cinco enemigos mas cada cinco rondas, hasta cincuenta
	ld (hl),c			;489f   ; los enemigos que hay que derribar salen de la ronda
	cp b			;48a0
	jr c,GUARDA_CUANTOS_ENEMIGOS		;48a1   ; hasta la ronda 5 son 25, de la 6 a la 10 treinta, y asi
	ld d,a			;48a3
	ld a,032h		;48a4   ; con el tope en 50
	cp c			;48a6
	jr z,GUARDA_CUANTOS_ENEMIGOS		;48a7
	ld a,005h		;48a9   ; y cinco mas cada cinco rondas
	add a,b			;48ab
	daa			;48ac
	ld b,a			;48ad
	ld a,005h		;48ae
	add a,c			;48b0
	ld c,a			;48b1
	ld a,d			;48b2
	jr CUANTOS_ENEMIGOS_BUCLE		;48b3
GUARDA_CUANTOS_ENEMIGOS:
	ld b,(hl)			;48b5
	ld hl,0e042h		;48b6
	call L_4038		;48b9   ; DISCO: 23 bytes distintos del cartucho, con bytes de mas o de menos (tras GUARDA_CUANTOS_ENEMIGOS)
	call L_4010		;48bc
	ld (hl),b			;48bf   ; los enemigos de la ronda quedan apuntados en el hueco del jugador
	call APAGA_LOS_SPRITES		;48c0
	ld a,(0e004h)		;48c3   ; si el jugador esta vivo, suena el aviso de fase nueva
	or a			;48c6
	jr nz,L_4931		;48c7
	ld hl,07d74h		;48c9
	ld (0e030h),hl		;48cc   ; el canal 5 es el de los avisos
	jp EMPIEZA_VIDA		;48cf
MIRA_VIDA_EXTRA:		; A los 10000 puntos y luego cada 50000
	ld de,0e00bh		;48d2   ; la vida extra: se compara la cifra alta de los puntos con el escalon
	ld hl,0e005h		;48d5
	call L_4038		;48d8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,VIDA_EXTRA_COMPARA		;48db
	inc hl			;48dd
	ld e,00eh		;48de
VIDA_EXTRA_COMPARA:
	ld a,(de)			;48e0
	cp (hl)			;48e1   ; la cifra alta de los puntos contra el escalon de la vida extra
	jr nz,FIN_DE_LA_VIDA		;48e2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push hl			;48e4
	ld hl,07e9ch		;48e5
	ld (0e030h),hl		;48e8
	ld a,00ah		;48eb
	ld (0e037h),a		;48ed   ; 0x0A fotogramas de aviso de vida extra
	pop hl			;48f0
	ex de,hl			;48f1
	ld hl,0e040h		;48f2
	call LEE_POR_JUGADOR		;48f5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,005h		;48f8   ; y el escalon sube de cinco en cinco: 10000, 60000, 110000...
	add a,(hl)			;48fa
	daa			;48fb
	ld (hl),a			;48fc
	ld (de),a			;48fd
	ld hl,0e002h		;48fe
	call LEE_POR_JUGADOR		;4901   ; DISCO: 12 bytes distintos del cartucho, con bytes de mas o de menos (tras VIDA_EXTRA_COMPARA)
	inc (hl)			;4904   ; una vida mas
	jp PINTA_VIDAS		;4905
L_4908:
	call L_4A72		;4908
	and a			;490b
	jp z,FIN_DE_LA_VIDA		;490c
	ld (0e038h),a		;490f   ; cual se pulso, para elegir uno o dos jugadores
	ld hl,00000h		;4912
	ld (0e014h),hl		;4915   ; se apaga la demo y se vuelve al titulo
	ld (0e145h),hl		;4918
	xor a			;491b
	ld (0e052h),a		;491c
	jp L_41F4		;491f   ; DISCO: 46 bytes distintos del cartucho, con bytes de mas o de menos (tras MIRA_TECLA_DE_ARRANQUE)
FIN_DE_LA_VIDA:
	ld a,(0e004h)		;4922   ; sin muerte pendiente no hay nada que cerrar
	or a			;4925
	jp z,PASO_DE_LA_PARTIDA		;4926
	ld hl,0e050h		;4929
	ld a,(hl)			;492c
	or a			;492d
	jp nz,PREPARA_VIDA_NUEVA		;492e
L_4931:
	ld de,07899h		;4931   ; al cambiar de jugador se borra su rotulo del marcador
	ld hl,04fb3h		;4934
	ld b,002h		;4937
	call L_4021		;4939   ; dos casillas: el rotulo de 1UP o 2UP
	call L_4038		;493c
	jr z,CAMBIA_DE_JUGADOR		;493f
	ld de,078f9h		;4941
	ld hl,04fbeh		;4944
	ld b,002h		;4947
	call L_4021		;4949
CAMBIA_DE_JUGADOR:
	call APAGA_LOS_SPRITES		;494c   ; y los sprites del jugador que se va, apagados
	xor a			;494f
	ld (0e004h),a		;4950
	ld (0e015h),a		;4953
	ei			;4956
	ld hl,0e002h		;4957
	call L_4038		;495a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_4010		;495d
	dec (hl)			;4960   ; una vida menos; si eran las ultimas, se acabo
	jp z,FIN_DE_PARTIDA		;4961
	xor a			;4964
	ld (0e20fh),a		;4965
	ld (0e021h),a		;4968   ; los tres canales de sonido, callados
	ld (0e029h),a		;496b
	ld (0e031h),a		;496e
	di			;4971
	ld b,005h		;4972   ; DISCO: 39 bytes distintos del cartucho, con bytes de mas o de menos (tras CAMBIA_DE_JUGADOR)
	call ESCRIBE_PSG		;4974   ; el registro 15 del PSG a cero: se apaga tambien el puerto de salida
	ei			;4977
	ld a,(0e000h)		;4978
	or a			;497b
	jp z,L_443D		;497c
	call SIGUIENTE_JUGADOR		;497f
	jr c,L_4988		;4982   ; si no hay otro jugador esperando, sigue el mismo
	ld a,b			;4984
	ld (0e001h),a		;4985
L_4988:
	ld c,000h		;4988   ; borra el area...
	call BORRA_AREA_CON_C		;498a
	ld hl,04f44h		;498d   ; "PLAYER 1"...
	call L_4038		;4990
	jr z,L_4998		;4993
	ld hl,04f50h		;4995   ; ...o "PLAYER 2"
L_4998:
	call ESCRIBE_ROTULO		;4998   ; escrito
	ld de,07999h		;499b   ; la VRAM de abajo
	ld c,002h		;499e
L_49A0:
	ld b,005h		;49a0
	call L_4015		;49a2   ; DISCO: 24 bytes distintos del cartucho, con bytes de mas o de menos (tras OTRO_JUGADOR_BORRA)
	xor a			;49a5
	call L_4031		;49a6   ; a cero
	ex de,hl			;49a9
	ld a,020h		;49aa   ; y la fila siguiente, 32 casillas mas alla
	call L_4010		;49ac
	ex de,hl			;49af
	dec c			;49b0
	jr nz,L_49A0		;49b1
	ld a,002h		;49b3
	call ESPERA		;49b5   ; dos puntos de espera con el rotulo puesto
	jp L_443D		;49b8
FIN_DE_PARTIDA:
	xor a			;49bb
	ld (0e021h),a		;49bc   ; los tres canales, callados
	ld (0e029h),a		;49bf
	ld (0e031h),a		;49c2
	di			;49c5   ; DISCO: 39 bytes distintos del cartucho, con bytes de mas o de menos (tras TITULO_DEMO)
	ld b,005h		;49c6
	call ESCRIBE_PSG		;49c8
	ei			;49cb
	ld a,(0e014h)		;49cc   ; en la demo no se ensena el GAME OVER
	or a			;49cf
	jr nz,BORRA_MARCADORES		;49d0
	ld hl,04f5ch		;49d2
	call ESCRIBE_ROTULO		;49d5
	call L_4038		;49d8
	jr z,FIN_DE_PARTIDA_ROTULO		;49db
	ld de,0796fh		;49dd
	ld a,0e7h		;49e0
	ex de,hl			;49e2
	call 0004dh		;49e3   ; BIOS WRTVRM - Writes data in VRAM
	ex de,hl			;49e6
FIN_DE_PARTIDA_ROTULO:
	ei			;49e7
	ld a,002h		;49e8
	call ESPERA		;49ea   ; dos puntos de espera con el GAME OVER puesto
	ld a,(0e000h)		;49ed   ; con un solo jugador no hay a quien pasarle el turno
	or a			;49f0
	jr z,BORRA_MARCADORES		;49f1
	call SIGUIENTE_JUGADOR		;49f3
	jr c,L_4988		;49f6   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `jr c,$-116` -> `jr c,L_4988`
BORRA_MARCADORES:
	ld b,006h		;49f8
	ld hl,0e00bh		;49fa   ; los seis bytes de los dos marcadores, a cero
BORRA_MARCADORES_BUCLE:
	xor a			;49fd   ; los seis bytes de los dos marcadores, a cero
	ld (hl),a			;49fe
	inc hl			;49ff
	djnz BORRA_MARCADORES_BUCLE		;4a00
	ld (0e001h),a		;4a02   ; y se vuelve al jugador 1, con la demo apagada
	ld (0e014h),a		;4a05
	ld a,002h		;4a08
	call ESPERA		;4a0a   ; dos puntos de espera antes de volver al titulo
	jp L_41F4		;4a0d   ; DISCO: 41 bytes distintos del cartucho, con bytes de mas o de menos (tras BORRA_MARCADORES_BUCLE)

; ----------------------------------------------------------------------
; DATOS cursor_del_menu: los dos estados de la mano del menu del disco, para
;   ESCRIBE_ROTULO: la mano (0xDA 0xDB) en 0x7A09, delante de "1 PLAYER", y
;   blanco en 0x7A49; y al reves, delante de "2 PLAYERS". 0x4A26 elige uno por
;   el bit 0 de 0xE062 (los jugadores). El cartucho no lo tiene: su menu no
;   lleva cursor
;   0x4a10..0x4a26  (22 bytes)
DATA_cursor_del_menu:
	defb 07ah,009h,0dah,0dbh,0ffh,07ah,049h,000h,000h,0ffh,0ffh,07ah,009h,000h,000h,0ffh	; 4a10  z....zI....z....
	defb 07ah,049h,0dah,0dbh,0ffh,0ffh	; 4a20

; ======================================================================
; CODIGO 0x4a26..0x4cc1  (667 bytes)
; ======================================================================


L_4A26:
	ld a,(0e062h)		;4a26
	rra			;4a29
	ld hl,04a10h		;4a2a
	jr nc,L_4A32		;4a2d
	ld hl,04a1bh		;4a2f
L_4A32:
	jr ESCRIBE_ROTULO		;4a32
L_4A34:
	call LEE_TECLAS_DE_DIRECCION		;4a34
	ld b,a			;4a37   ; lo leido del teclado se junta con lo del joystick en B
	ld a,c			;4a38
	rrca			;4a39
	jr nc,L_4A40		;4a3a
	ld a,0efh		;4a3c
	and b			;4a3e
	ld b,a			;4a3f
L_4A40:
	ld a,007h		;4a40
	call L_4A6F		;4a42   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	bit 6,a		;4a45
	jr nz,L_4A4D		;4a47
	ld a,0dfh		;4a49   ; y se apaga el bit 5, que es el segundo boton
	and b			;4a4b
	ld b,a			;4a4c
L_4A4D:
	ld a,b			;4a4d
	ret			;4a4e   ; DISCO: 44 bytes distintos del cartucho, con bytes de mas o de menos (tras INTERRUPCION_MANDO_LISTO)
lee_mandos:		; el mando del puerto 1 (registro 15 = 0x8F, lee el 14) con el teclado (0x4A34): en 0xE060 lo pulsado y en 0xE061 lo recien pulsado
	ld e,08fh		;4a4f   ; el puerto del mando 1...
	ld a,00fh		;4a51
	call 00093h		;4a53   ; BIOS WRTPSG - Writes data to PSG-register | ...en el registro 15 del PSG
	ld a,00eh		;4a56
	call 00096h		;4a58   ; BIOS RDPSG - Reads value from PSG-register | RDPSG 14: el mando
	cpl			;4a5b   ; a 1 lo pulsado
	push af			;4a5c
	call L_4A34		;4a5d   ; el teclado, en la misma forma
	cpl			;4a60
	pop bc			;4a61
	or b			;4a62   ; juntos
	and 03fh		;4a63
	ld hl,0e060h		;4a65   ; 0xE060: lo de ahora
	ld c,(hl)			;4a68
	ld (hl),a			;4a69
	xor c			;4a6a   ; lo que cambio...
	and (hl)			;4a6b   ; ...y esta pulsado ahora
	inc l			;4a6c
	ld (hl),a			;4a6d   ; en 0xE061
	ret			;4a6e
L_4A6F:
	jp 00141h		;4a6f   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
L_4A72:
	ld a,(0e061h)		;4a72
	ret			;4a75
LEE_TECLAS_DE_DIRECCION:		; La fila 8 (cursores y espacio), pasada por la tabla de 0x4E90
	ld a,008h		;4a76   ; la fila 8: los cuatro cursores y la barra
	call L_4A6F		;4a78
	cpl			;4a7b   ; el teclado da las teclas a cero; se invierte para trabajar con unos
	ld c,a			;4a7c
	rrca			;4a7d   ; los cuatro cursores estan en el nibble alto de la fila 8
	rrca			;4a7e
	rrca			;4a7f
	rrca			;4a80
	and 00fh		;4a81
	ld hl,04e90h		;4a83   ; y la tabla los pasa a la misma forma que da el joystick
	call L_4010		;4a86   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `call 04012h` -> `call L_4010`; `call 04b15h` -> `call L_4B45`; `ld hl,04eabh` -> `ld hl,04ee7h`; `ld b,005h` -> `ld b,003h`; `call 04a72h` -> `call ESCRIBE_ROTULO`
	ld a,(hl)			;4a89
	cpl			;4a8a
	ret			;4a8b
PINTA_LA_PANTALLA_FIJA:		; Los cinco rotulos de 0x4EE7
	call L_4B45		;4a8c
	ld hl,04ee7h		;4a8f
	ld b,003h		;4a92
PINTA_ROTULO_SIGUIENTE:
	push bc			;4a94
	call ESCRIBE_ROTULO		;4a95
	pop bc			;4a98
	djnz PINTA_ROTULO_SIGUIENTE		;4a99
	ret			;4a9b
ESCRIBE_ROTULO:		; El formato: una palabra con la direccion de VRAM, los caracteres, 0xFE para repetir uno, 0xFF para terminar el renglon y otro 0xFF para terminar la lista
	ld d,(hl)			;4a9c   ; la primera palabra de cada renglon es la direccion de la VRAM
	inc hl			;4a9d
	ld e,(hl)			;4a9e
	call L_4015		;4a9f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
ESCRIBE_ROTULO_BUCLE:
	inc hl			;4aa2   ; los caracteres van tal cual, salvo el 0xFE y el 0xFF
	ld a,(hl)			;4aa3
	cp 0feh		;4aa4   ; 0xFE repite un caracter B veces
	jr nz,ESCRIBE_ROTULO_MIRA_FIN		;4aa6
	inc hl			;4aa8
	ld b,(hl)			;4aa9
	inc hl			;4aaa
	ld a,(hl)			;4aab
	call L_4031		;4aac   ; DISCO: 24 bytes distintos del cartucho, con bytes de mas o de menos (tras ESCRIBE_ROTULO_BUCLE) | el caracter se repite sin volver a poner direccion
	inc hl			;4aaf
	ld a,(hl)			;4ab0
ESCRIBE_ROTULO_MIRA_FIN:
	cp 0ffh		;4ab1   ; 0xFF acaba el renglon; otro 0xFF detras, la lista entera
	jr z,ESCRIBE_ROTULO_SIGUIENTE		;4ab3
	exx			;4ab5
	out (c),a		;4ab6
	exx			;4ab8
	jr ESCRIBE_ROTULO_BUCLE		;4ab9
ESCRIBE_ROTULO_SIGUIENTE:
	inc hl			;4abb   ; detras del 0xFF del renglon, otro 0xFF cierra la lista entera
	ld a,(hl)			;4abc
	cp 0ffh		;4abd
	jr nz,ESCRIBE_ROTULO		;4abf
	inc hl			;4ac1
	ret			;4ac2
PINTA_SEIS_CIFRAS:		; Tres bytes BCD en seis caracteres, sumandole 0xE5 a cada cifra
	call L_4015		;4ac3
	ld b,003h		;4ac6   ; tres bytes: seis cifras
PINTA_CIFRA:
	ld a,(hl)			;4ac8
	ld e,(hl)			;4ac9
	ld d,0e5h		;4aca   ; las cifras empiezan en el caracter 0xE5
	and 0f0h		;4acc   ; primero el nibble alto y luego el bajo: son bytes BCD
	rrca			;4ace
	rrca			;4acf
	rrca			;4ad0
	rrca			;4ad1
	add a,d			;4ad2
	exx			;4ad3   ; DISCO: 15 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_CIFRA)
	out (c),a		;4ad4
	exx			;4ad6
	ld a,e			;4ad7
	and 00fh		;4ad8
	add a,d			;4ada
	exx			;4adb
	out (c),a		;4adc
	exx			;4ade
	inc hl			;4adf
	djnz PINTA_CIFRA		;4ae0   ; tres bytes, dos cifras cada uno
	ret			;4ae2
SIGUIENTE_JUGADOR:		; Cambia de jugador y devuelve carry si al nuevo le quedan vidas
	ld hl,0e001h		;4ae3   ; los dos jugadores se turnan al morir
	ld a,(hl)			;4ae6
	ld b,(hl)			;4ae7
	inc a			;4ae8   ; el jugador que toca es el otro: 0 y 1 se turnan
	and 001h		;4ae9
	ld (hl),a			;4aeb
	inc hl			;4aec
	call L_4010		;4aed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | el hueco de vidas del jugador que entra
	ld a,(hl)			;4af0   ; y se devuelve carry solo si al que entra le quedan vidas
	or a			;4af1
	ret z			;4af2
	scf			;4af3
	ret			;4af4
PARPADEA_EL_JUGADOR:		; Enciende y apaga el rotulo del jugador que juega, cada 0x40 fotogramas
	ld hl,0e016h		;4af5
	dec (hl)			;4af8   ; el rotulo del jugador que juega parpadea cada 0x40 fotogramas
	ret nz			;4af9
	ld (hl),040h		;4afa
	inc hl			;4afc
	ld de,04fb3h		;4afd
	call L_4038		;4b00   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,PARPADEO_ENCIENDE		;4b03
	ld de,04fbeh		;4b05
PARPADEO_ENCIENDE:
	ld a,(hl)			;4b08   ; el rotulo se enciende y se apaga alternando dos parejas de caracteres
	or a			;4b09
	jr nz,PARPADEO_APAGA		;4b0a
	inc (hl)			;4b0c
	ld de,04e96h		;4b0d
	jr PARPADEO_ESCRIBE		;4b10
PARPADEO_APAGA:
	dec (hl)			;4b12
PARPADEO_ESCRIBE:
	ex de,hl			;4b13
	ld de,07899h		;4b14
	call L_4038		;4b17   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,PARPADEO_SUBE		;4b1a
	ld de,078f9h		;4b1c
PARPADEO_SUBE:
	ld b,002h		;4b1f   ; dos casillas: el rotulo entero
	call L_4021		;4b21   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;4b24
SUMA_PUNTOS:		; Suma BC en BCD a los puntos del jugador que juega
	ld a,(0e014h)		;4b25   ; en la demo no se puntua
	or a			;4b28
	ret nz			;4b29
	ld hl,0e00dh		;4b2a   ; los puntos son tres bytes BCD, el mas alto primero
	call L_4038		;4b2d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,SUMA_PUNTOS_YA		;4b30
	ld l,010h		;4b32
SUMA_PUNTOS_YA:
	ld a,(hl)			;4b34
	add a,c			;4b35   ; se suma en BCD, del byte bajo al alto, con daa detras de cada suma
	daa			;4b36
	ld (hl),a			;4b37
	dec hl			;4b38
	ld a,(hl)			;4b39
	adc a,b			;4b3a
	daa			;4b3b
	ld (hl),a			;4b3c
	ret nc			;4b3d   ; sin acarreo no hace falta tocar el byte alto
	dec hl			;4b3e   ; y el acarreo se propaga al byte de las centenas de millar
	ld a,(hl)			;4b3f
	add a,001h		;4b40
	daa			;4b42
	ld (hl),a			;4b43
	ret			;4b44
L_4B45:
	ld de,07800h		;4b45   ; 0x7800 es el arranque de la tabla de nombres
	call L_4015		;4b48   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld h,003h		;4b4b   ; la fila del marcador se borra en los tres tercios
	xor a			;4b4d
BORRA_FILA_BUCLE:
	ld b,000h		;4b4e   ; B a cero son 256 casillas
	call L_4031		;4b50
	dec h			;4b53
	jr nz,BORRA_FILA_BUCLE		;4b54
	ret			;4b56
BORRA_EL_AREA_DE_JUEGO:		; Las 24 filas de 24 columnas
	ld c,00ah		;4b57
BORRA_AREA_CON_C:
	ld de,07800h		;4b59
	ld h,018h		;4b5c
BORRA_AREA_FILA:
	ld b,018h		;4b5e   ; el area de juego son 24 filas de 24 columnas
	call L_402D		;4b60   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ex de,hl			;4b63
	ld a,020h		;4b64
	call L_4010		;4b66   ; de una fila a la siguiente van 32 casillas, no 24
	ex de,hl			;4b69
	dec h			;4b6a
	jr nz,BORRA_AREA_FILA		;4b6b
	ret			;4b6d
CHOCAN:		; Compara las posiciones DE y BC con el rectangulo que dice la tabla de 0x4EA0; devuelve carry si se tocan
	push af			;4b6e
	ld hl,04ea0h		;4b6f   ; cada clase de choque tiene su rectangulo en la tabla de 0x4EA0
	rlca			;4b72   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	rlca			;4b73
	call L_4010		;4b74
	pop af			;4b77
	cp 002h		;4b78   ; con margen 0 y 1 basta comparar; de 2 en adelante el rectangulo no es simetrico
	jr nc,CHOCAN_GRANDE		;4b7a
	ld a,d			;4b7c   ; la distancia en Y tiene que caer entre los dos limites de la tabla
	sub b			;4b7d
	cp (hl)			;4b7e
	jr c,CHOCAN_NO		;4b7f
	inc hl			;4b81
	cp (hl)			;4b82
	jr nc,CHOCAN_NO		;4b83
	ld a,e			;4b85   ; y la distancia en X, entre los otros dos
	sub c			;4b86
	inc hl			;4b87
	cp (hl)			;4b88
	jr c,CHOCAN_NO		;4b89
	inc hl			;4b8b
	cp (hl)			;4b8c
	jr nc,CHOCAN_NO		;4b8d
CHOCAN_SI:
	scf			;4b8f   ; dentro de los cuatro limites: se tocan
	ret			;4b90
CHOCAN_NO:
	or a			;4b91   ; y si no, carry a cero
	ret			;4b92
CHOCAN_GRANDE:
	ld a,d			;4b93   ; con el rectangulo torcido hay que mirar los dos lados por separado
	sub b			;4b94
	jr nc,CHOCAN_GRANDE_X		;4b95
	cp (hl)			;4b97
	jr c,CHOCAN_NO		;4b98
	inc hl			;4b9a
	jr CHOCAN_GRANDE_Y		;4b9b
CHOCAN_GRANDE_X:
	inc hl			;4b9d
	cp (hl)			;4b9e
	jr nc,CHOCAN_NO		;4b9f
CHOCAN_GRANDE_Y:
	inc hl			;4ba1   ; y lo mismo con la otra coordenada
	ld a,e			;4ba2
	sub c			;4ba3
	jr nc,CHOCAN_GRANDE_Y2		;4ba4
	cp (hl)			;4ba6
	jr c,CHOCAN_NO		;4ba7
	jr CHOCAN_SI		;4ba9
CHOCAN_GRANDE_Y2:
	inc hl			;4bab
	cp (hl)			;4bac
	jr nc,CHOCAN_NO		;4bad
	jr CHOCAN_SI		;4baf
SUBE_CARACTERES_GIRADOS:		; Sube a la VRAM un juego de caracteres y, detras, sus copias desplazadas lateralmente; con eso el fondo se mueve de dos en dos o de cuatro en cuatro pixeles sin tocar la tabla de nombres
	push bc			;4bb1   ; los caracteres del fondo se suben con sus copias desplazadas
	call COPIA_AL_TALLER		;4bb2   ; primero el bloque original va al taller de 0xE400
	push hl			;4bb5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e408h		;4bb6
	call SUBE_EL_TALLER		;4bb9   ; se sube tal cual
	call DESPLAZA_LOS_CARACTERES		;4bbc   ; y luego se desplaza y se vuelve a subir, tantas veces como diga 0xE00A
	pop hl			;4bbf
	pop bc			;4bc0
	djnz SUBE_CARACTERES_GIRADOS		;4bc1   ; tantos bloques como diga B
	ret			;4bc3
COPIA_AL_TALLER:
	ld de,0e408h		;4bc4
COPIA_AL_TALLER_BUCLE:
	ld bc,00008h		;4bc7   ; ocho bytes: un caracter
	ldir		;4bca
	ld a,(hl)			;4bcc
	cp 011h		;4bcd   ; el 0x11 cierra cada bloque de caracteres
	jr nz,COPIA_AL_TALLER_BUCLE		;4bcf
	ld (de),a			;4bd1   ; el 0x11 se copia tambien, para cerrar el taller
	inc hl			;4bd2
	ret			;4bd3
DESPLAZA_LOS_CARACTERES:
	ld a,(0e00ah)		;4bd4
	ld b,003h		;4bd7   ; sin desplazamiento apuntado se hacen tres vueltas
	or a			;4bd9
	jr z,DESPLAZA_UNA_VUELTA		;4bda
	ld b,a			;4bdc
DESPLAZA_UNA_VUELTA:
	push bc			;4bdd
	ld hl,0e400h		;4bde
DESPLAZA_CARACTER:
	ld b,008h		;4be1   ; los ocho bytes del caracter, uno a uno
DESPLAZA_BYTE:
	push bc			;4be3
	xor a			;4be4
	ld c,a			;4be5
	ld a,(0e00ah)		;4be6   ; 0xE00A dice cuantas copias hacen falta, y de cuantos bits
	ld b,002h		;4be9   ; dos bits por vuelta dan cuatro copias; cuatro bits dan dos
	or a			;4beb
	jr z,DESPLAZA_BITS		;4bec
	ld b,004h		;4bee
DESPLAZA_BITS:
	sla (hl)		;4bf0   ; dos bits o cuatro, segun cuantas copias hagan falta
	rl c		;4bf2
	djnz DESPLAZA_BITS		;4bf4   ; ocho bytes por caracter, y lo que sale se guarda para el de al lado
	ld de,00008h		;4bf6   ; lo que sale por la izquierda de un caracter entra por la derecha del anterior
	or a			;4bf9
	sbc hl,de		;4bfa
	ld a,(hl)			;4bfc
	or c			;4bfd
	ld (hl),a			;4bfe
	add hl,de			;4bff
	inc hl			;4c00
	pop bc			;4c01
	djnz DESPLAZA_BYTE		;4c02   ; ocho bytes por caracter
	ld a,(hl)			;4c04
	cp 011h		;4c05   ; y se sigue hasta el 0x11 que cierra el bloque
	jr nz,DESPLAZA_CARACTER		;4c07
	ld hl,0e400h		;4c09
	call SUBE_EL_TALLER		;4c0c
	pop bc			;4c0f
	djnz DESPLAZA_UNA_VUELTA		;4c10
	ld hl,0e400h		;4c12
	ld b,0a0h		;4c15   ; 0xA0 bytes: los veinte caracteres que caben en el taller
BORRA_EL_TALLER:
	xor a			;4c17
	ld (hl),a			;4c18
	inc hl			;4c19
	djnz BORRA_EL_TALLER		;4c1a
	ret			;4c1c
SUBE_EL_TALLER:
	ld b,008h		;4c1d   ; el taller se sube de ocho en ocho bytes hasta dar con el 0x11
	call vuelca_b		;4c1f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;4c22
	cp 011h		;4c23
	jr nz,SUBE_EL_TALLER		;4c25
	ret			;4c27
CARGA_LISTA_DE_BLOQUES:		; C bloques seguidos de (direccion de VRAM, cuantos, datos)
	ld d,(hl)			;4c28   ; cada bloque son dos bytes de direccion, uno de cuantos y los datos detras
	inc hl			;4c29
	ld e,(hl)			;4c2a
	inc hl			;4c2b
	ld b,(hl)			;4c2c
	inc hl			;4c2d
	call L_4021		;4c2e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec c			;4c31   ; tantos bloques como diga C
	jr nz,CARGA_LISTA_DE_BLOQUES		;4c32
	ret			;4c34
PASO_DEL_ROTULO_DEL_TITULO:		; Mueve el rotulo que se desliza en la pantalla de titulo
	ld de,(0e039h)		;4c35   ; 0xE039 lleva la casilla por la que va el rotulo
	ld a,(0e03ch)		;4c39
	or a			;4c3c
	jr nz,ROTULO_PASO_2		;4c3d
	ld hl,00022h		;4c3f   ; el primer tramo sube 0x22 casillas: una fila y dos columnas
	call ROTULO_RESTA		;4c42
	jr ROTULO_GUARDA		;4c45
ROTULO_PASO_2:
	dec a			;4c47
	jr nz,ROTULO_PASO_3		;4c48
	ld hl,00060h		;4c4a   ; el segundo, 0x60: tres filas justas
	call ROTULO_RESTA		;4c4d
	jr ROTULO_GUARDA		;4c50
ROTULO_PASO_3:
	dec a			;4c52
	jr nz,ROTULO_PASO_4		;4c53
	ld hl,0001eh		;4c55   ; el tercero, 0x1E: casi una fila
	call ROTULO_RESTA		;4c58
	jr ROTULO_GUARDA		;4c5b
ROTULO_PASO_4:
	ld hl,00020h		;4c5d   ; y el cuarto baja una fila entera
	add hl,de			;4c60
	ex de,hl			;4c61
	call ROTULO_PINTA_DOS		;4c62   ; el rotulo son dos casillas, que se pintan juntas
ROTULO_GUARDA:
	ld (0e039h),de		;4c65
	ld hl,0e03bh		;4c69   ; 0xE03B es lo que falta para el paso siguiente
	dec (hl)			;4c6c   ; sin llegar a cero no toca mover
	ret nz			;4c6d
	push hl			;4c6e
	ld a,(0e03dh)		;4c6f
	ld hl,04cc1h		;4c72   ; el retardo de cada tramo sale de la lista de 0x4CC1
	call L_4010		;4c75   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;4c78
	ld (0e03bh),a		;4c79
	pop hl			;4c7c
ROTULO_CUENTA:
	inc hl			;4c7d
	inc (hl)			;4c7e   ; cuatro pasos por tramo
	ld a,004h		;4c7f
	cp (hl)			;4c81
	ret nz			;4c82
ROTULO_SALTA_LINEA:
	push hl			;4c83
	ld hl,00042h		;4c84   ; 0x42 casillas: dos filas mas abajo y dos columnas a la derecha
	add hl,de			;4c87
	ex de,hl			;4c88
	ld (0e039h),de		;4c89
	pop hl			;4c8d
	ld (hl),000h		;4c8e
	inc hl			;4c90
	inc (hl)			;4c91   ; y el paso siguiente de la animacion
	ld a,(hl)			;4c92
	inc hl			;4c93
	ld (hl),001h		;4c94
	cp 006h		;4c96   ; y al llegar al sexto tramo, el rotulo se queda quieto
	ret z			;4c98
ROTULO_VUELVE:
	ld (hl),000h		;4c99   ; al pasar de tramo se coge el retardo nuevo de la lista
	dec hl			;4c9b
	ld a,(hl)			;4c9c
	ld hl,04cc1h		;4c9d
	call L_4010		;4ca0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;4ca3
	ld (0e03bh),a		;4ca4
	ret			;4ca7
ROTULO_RESTA:
	ex de,hl			;4ca8
	or a			;4ca9
	sbc hl,de		;4caa
	ex de,hl			;4cac
ROTULO_PINTA_DOS:
	ld b,002h		;4cad   ; el rotulo se pinta con el caracter 0xFC, dos casillas por fila y dos filas
	ld c,0fch		;4caf
	call L_402D		;4cb1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,00020h		;4cb4
	add hl,de			;4cb7
	ex de,hl			;4cb8
	ld b,002h		;4cb9
	ld c,0fch		;4cbb
	call L_402D		;4cbd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret			;4cc0

; ----------------------------------------------------------------------
; DATOS pasos_del_rotulo: Los seis retardos de la animacion del rotulo de la
;   pantalla de titulo (0xE03B), elegidos por 0xE03D
;   0x4cc1..0x4cc7  (6 bytes)
DATA_pasos_del_rotulo:
	defb 001h,003h,005h,007h,009h,00bh	; 4cc1

; ======================================================================
; CODIGO 0x4cc7..0x4d19  (82 bytes)
; ======================================================================


COPIA_VRAM_A_VRAM:		; Copia 0xFFF bytes de la VRAM a otro sitio de la VRAM, byte a byte: asi los tres tercios de la pantalla quedan cargados iguales
	ld bc,00800h		;4cc7   ; DISCO: 34 bytes distintos del cartucho, con bytes de mas o de menos (tras COPIA_VRAM_A_VRAM) | copiar VRAM a VRAM, byte a byte, leyendo y escribiendo
	push hl			;4cca
	ex de,hl			;4ccb
	ld de,0e400h		;4ccc   ; ...a 0xE400 de la RAM
	call 00059h		;4ccf   ; BIOS LDIRMV - Block transfers to memory from VRAM | LDIRMV: de la VRAM a la RAM
	pop de			;4cd2
	push de			;4cd3
	ld hl,0e400h		;4cd4   ; y de la RAM...
	ld bc,00800h		;4cd7
	call 0005ch		;4cda   ; BIOS LDIRVM - Block transfers to VRAM from memory | ...al tercio de DE
	pop hl			;4cdd
	ld bc,00800h		;4cde
	add hl,bc			;4ce1   ; y al siguiente
	ex de,hl			;4ce2
	ld hl,0e400h		;4ce3
	call 0005ch		;4ce6   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ei			;4ce9
	ret			;4cea
ESPERA:		; Deja A en 0xE018 y espera a que la interrupcion lo baje a cero. Cada punto son 32 fotogramas, no uno
	ld hl,0e018h		;4ceb
	ld (hl),a			;4cee   ; 0xE018 lo baja la interrupcion UNA VEZ CADA 32 fotogramas, no cada uno
ESPERA_BUCLE:
	ld a,(hl)			;4cef
	or a			;4cf0
	jr nz,ESPERA_BUCLE		;4cf1
	ret			;4cf3
APAGA_LOS_SPRITES:		; Manda los 32 sprites fuera de la pantalla (Y = 0xD1)
	ld de,07b00h		;4cf4   ; 0x7B00 es la tabla de atributos de los sprites
	ld b,080h		;4cf7   ; 0x80 bytes: los 32 sprites de cuatro bytes
	ld c,0d1h		;4cf9   ; se rellena entero con 0xD1, que como Y deja el sprite fuera de la pantalla
	call L_402D		;4cfb   ; DISCO: 28 bytes distintos del cartucho, con bytes de mas o de menos (tras APAGA_LOS_SPRITES)
	ret			;4cfe
L_4CFF:
	ld hl,0e180h		;4cff
LEE_POR_JUGADOR:		; Deja en A el byte de (HL + jugador), y deja HL apuntandolo
	call L_4038		;4d02
	call L_4010		;4d05
	ld a,(hl)			;4d08
	ret			;4d09
ESCRIBE_PSG:		; B parejas (registro, valor) desde 0x4D19
	ld hl,04d19h		;4d0a
	push de			;4d0d
L_4D0E:
	ld a,(hl)			;4d0e   ; el registro...
	inc hl			;4d0f
	ld e,(hl)			;4d10   ; ...y su valor
	inc hl			;4d11
	call 00093h		;4d12   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	djnz L_4D0E		;4d15   ; los B registros
	pop de			;4d17
	ret			;4d18

; ----------------------------------------------------------------------
; DATOS psg_al_arrancar: Doce bytes en parejas (registro del PSG, valor) que
;   escribe 0x4CCF del cartucho: mezcla, ruido, los tres volumenes a cero y
;   otra vez la mezcla
;   0x4d19..0x4d25  (12 bytes)
DATA_psg_al_arrancar:
	defb 007h,0b8h	; 4d19
	defb 006h,01eh	; 4d1b
	defb 008h,000h	; 4d1d
	defb 009h,000h	; 4d1f
	defb 00ah,000h	; 4d21
	defb 007h,088h	; 4d23

; ----------------------------------------------------------------------
; DATOS nubes_iniciales: Los 28 bytes que 0x462C copia a 0xE210: la direccion
;   de las nubes y las nueve casillas de la tabla de nombres por las que
;   empiezan
;   0x4d25..0x4d41  (28 bytes)
DATA_nubes_iniciales:
	defb 000h,000h,078h,000h	; 4d25
	defb 001h,078h,028h,000h	; 4d29
	defb 078h,02fh,001h,079h	; 4d2d
	defb 003h,000h,079h,00bh	; 4d31
	defb 001h,079h,034h,000h	; 4d35
	defb 07ah,001h,001h,07ah	; 4d39
	defb 029h,001h,07ah,032h	; 4d3d

; ----------------------------------------------------------------------
; DATOS registros_del_vdp: Los ocho registros que escribe 0x4233 del cartucho:
;   R0=02 (SCREEN 2), R1=E2 (16K, pantalla e interrupcion encendidas, sprites
;   de 16x16), R2=0E (nombres en 0x3800), R3=7F y R4=07 (color en 0x0000 y
;   patrones en 0x2000), R5=76 (atributos de sprite en 0x3B00), R6=03
;   (patrones de sprite en 0x1800), R7=E1 (tinta 14 sobre fondo 1)
;   0x4d41..0x4d49  (8 bytes)
DATA_registros_del_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0e1h	; 4d41  .....v..

; ======================================================================
; CODIGO 0x4d49..0x4d6b  (34 bytes)
; ======================================================================


PINTA_BLOQUE_DE_FONDO:		; Un dibujo del fondo, en filas de tramos repetidos: cuantas filas, y por fila cuantos tramos de (cuantos, caracter)
	push bc			;4d49   ; un dibujo del fondo: filas de tramos de (cuantos, caracter)
	inc hl			;4d4a
	ld c,(hl)			;4d4b
	inc hl			;4d4c
PINTA_BLOQUE_FILA:
	push hl			;4d4d
	ld b,(hl)			;4d4e
	inc hl			;4d4f
PINTA_BLOQUE_TRAMO:
	push bc			;4d50
	ld b,(hl)			;4d51   ; cada tramo es una pareja (cuantos, caracter)
	inc hl			;4d52
	ld a,(hl)			;4d53
	call L_4031		;4d54   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc hl			;4d57
	pop bc			;4d58
	djnz PINTA_BLOQUE_TRAMO		;4d59
	pop hl			;4d5b
	dec c			;4d5c
	jr nz,PINTA_BLOQUE_FILA		;4d5d
	pop bc			;4d5f
	ld a,(hl)			;4d60   ; y detras de la lista viene el salto a la fila siguiente
	rlca			;4d61
	call L_4010		;4d62   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc hl			;4d65
	ld a,(hl)			;4d66   ; un 0xFF cierra el fondo
	inc a			;4d67
	jr z,PINTA_BLOQUE_DE_FONDO		;4d68
	ret			;4d6a

; ----------------------------------------------------------------------
; DATOS fondo_del_titulo: Cinco parejas (cuantos, caracter) que 0x42AD del
;   cartucho escribe seguidas en la VRAM 0x0468: el fondo de la pantalla de
;   titulo
;   0x4d6b..0x4d75  (10 bytes)
DATA_fondo_del_titulo:
	defb 0c8h,0f0h	; 4d6b
	defb 000h,050h	; 4d6d	DISCO: datos distintos del cartucho (datos fondo_del_titulo) (desde 0x4D6D, 6 bytes)
	defb 018h,000h	; 4d6f
	defb 0b0h,0f0h	; 4d71
	defb 0f8h,0f0h	; 4d73

; ----------------------------------------------------------------------
; DATOS fondo_epoca_1: La lista de la epoca 1 para 0x4620 del cartucho:
;   parejas (cuantos, caracter), y un 0xFF hace que 0x4D49 pinte un bloque
;   entero. Doce vueltas. Los bytes de 0x4D79 los vuelve a leer 0x481C del
;   cartucho como la pareja con la que se borra la pantalla al cambiar de
;   epoca
;   0x4d75..0x4d9d  (40 bytes)
DATA_fondo_epoca_1:
	defb 040h,0f4h,008h,0f0h,008h,004h,008h,030h,020h,0d4h,090h,084h,000h,0e4h,000h,0e4h	; 4d75  @......0 .......
	defb 030h,0e4h,098h,094h,0ffh,013h,003h,002h,094h,002h,0f4h,004h,064h,098h,094h,0ffh	; 4d85  0...........d...
	defb 013h,002h,006h,094h,002h,0f4h,098h,064h	; 4d95  .......d

; ----------------------------------------------------------------------
; DATOS fondo_epoca_2: Igual para la epoca 2, trece vueltas; 0x4DA1 es la
;   pareja de borrado
;   0x4d9d..0x4dbe  (33 bytes)
DATA_fondo_epoca_2:
	defb 040h,0f5h,008h,0f0h,008h,005h,008h,060h,020h,0d5h,090h,085h,000h,0e5h,000h,0e5h	; 4d9d  @......` .......
	defb 030h,0e5h,098h,085h,098h,095h,098h,085h,0ffh,013h,002h,004h,085h,004h,095h,098h	; 4dad  0...............
	defb 095h	; 4dbd

; ----------------------------------------------------------------------
; DATOS fondo_epoca_3: Igual para la epoca 3, once vueltas; 0x4DC2 es la
;   pareja de borrado
;   0x4dbe..0x4de9  (43 bytes)
DATA_fondo_epoca_3:
	defb 040h,0fdh,008h,0f0h,008h,00dh,008h,0b0h,020h,0ddh,090h,08dh,000h,0edh,000h,0edh	; 4dbe  @....... .......
	defb 030h,0edh,0ffh,013h,002h,004h,01dh,004h,0cdh,0ffh,013h,002h,002h,0cdh,006h,03dh	; 4dce  0..............=
	defb 098h,01dh,0ffh,013h,002h,006h,0cdh,002h,03dh,098h,03dh	; 4dde  ........=.=

; ----------------------------------------------------------------------
; DATOS fondo_epoca_4: Igual para la epoca 4, doce vueltas; 0x4DED es la
;   pareja de borrado
;   0x4de9..0x4e0f  (38 bytes)
DATA_fondo_epoca_4:
	defb 040h,0fch,008h,0f0h,008h,00ch,008h,070h,020h,0dch,090h,08ch,000h,0ech,000h,0ech	; 4de9  @......p .......
	defb 030h,0ech,098h,08ch,0ffh,013h,002h,001h,08ch,007h,0fch,098h,08ch,0ffh,013h,002h	; 4df9  0...............
	defb 005h,08ch,003h,0fch,098h,0fch	; 4e09

; ----------------------------------------------------------------------
; DATOS fondo_epoca_5: Igual para la epoca 5; 0x4E13 es la pareja de borrado
;   0x4e0f..0x4e27  (24 bytes)
DATA_fondo_epoca_5:
	defb 040h,0f1h,008h,0f0h,008h,001h,008h,050h,020h,0d1h,090h,081h,000h,061h,000h,061h	; 4e0f  @......P ....a.a
	defb 030h,061h,000h,041h,000h,041h,0f8h,041h	; 4e1f  0a.A.A.A

; ----------------------------------------------------------------------
; DATOS sprites_epoca_1: Siete grupos de tres bytes (cuantos, patron, color)
;   que 0x4602 reparte por la tabla de sprites de 0xE380. Son 21 sprites: el
;   jugador, los enemigos, los disparos y los rotulos
;   0x4e27..0x4e3c  (21 bytes)
DATA_sprites_epoca_1:
	defb 001h,000h,00fh	; 4e27
	defb 001h,074h,004h	; 4e2a
	defb 001h,078h,004h	; 4e2d
	defb 007h,020h,003h	; 4e30
	defb 001h,06ch,00ah	; 4e33
	defb 004h,064h,001h	; 4e36
	defb 006h,060h,001h	; 4e39

; ----------------------------------------------------------------------
; DATOS sprites_epoca_2: Igual para la epoca 2
;   0x4e3c..0x4e51  (21 bytes)
DATA_sprites_epoca_2:
	defb 001h,000h,00fh	; 4e3c
	defb 001h,074h,004h	; 4e3f
	defb 001h,078h,004h	; 4e42
	defb 007h,020h,006h	; 4e45
	defb 001h,06ch,008h	; 4e48
	defb 004h,064h,001h	; 4e4b
	defb 006h,060h,001h	; 4e4e

; ----------------------------------------------------------------------
; DATOS sprites_epoca_3: Igual para la epoca 3
;   0x4e51..0x4e66  (21 bytes)
DATA_sprites_epoca_3:
	defb 001h,000h,00fh	; 4e51
	defb 001h,074h,004h	; 4e54
	defb 001h,078h,004h	; 4e57
	defb 007h,020h,00bh	; 4e5a
	defb 001h,06ch,008h	; 4e5d
	defb 004h,040h,001h	; 4e60
	defb 006h,060h,001h	; 4e63

; ----------------------------------------------------------------------
; DATOS sprites_epoca_4: Igual para la epoca 4
;   0x4e66..0x4e7b  (21 bytes)
DATA_sprites_epoca_4:
	defb 001h,000h,00fh	; 4e66
	defb 001h,074h,004h	; 4e69
	defb 001h,078h,004h	; 4e6c
	defb 007h,020h,007h	; 4e6f
	defb 001h,06ch,008h	; 4e72
	defb 004h,064h,001h	; 4e75
	defb 006h,060h,001h	; 4e78

; ----------------------------------------------------------------------
; DATOS sprites_epoca_5: Igual para la epoca 5
;   0x4e7b..0x4e90  (21 bytes)
DATA_sprites_epoca_5:
	defb 001h,000h,00fh	; 4e7b
	defb 001h,074h,004h	; 4e7e
	defb 001h,078h,004h	; 4e81
	defb 007h,020h,005h	; 4e84
	defb 001h,06ch,00fh	; 4e87
	defb 004h,064h,00ah	; 4e8a
	defb 006h,060h,00ah	; 4e8d

; ----------------------------------------------------------------------
; DATOS teclas_a_joystick: Los dieciseis valores con los que 0x4A4C del
;   cartucho convierte el nibble de la fila 8 del teclado -los cursores- en
;   los mismos bits que da el joystick
;   0x4e90..0x4ea0  (16 bytes)
DATA_teclas_a_joystick:
	defb 000h,004h,001h,005h,002h,006h,000h,000h,008h,000h,009h,000h,00ah,000h,000h,000h	; 4e90  ................

; ----------------------------------------------------------------------
; DATOS rectangulos_de_choque: Seis rectangulos de cuatro bytes (Y minima, Y
;   maxima, X minima, X maxima) que usa 0x4B6E: cada clase de choque tiene el
;   suyo
;   0x4ea0..0x4eb8  (24 bytes)
DATA_rectangulos_de_choque:
	defb 000h,00fh,000h,00fh	; 4ea0
	defb 000h,01ah,004h,00ch	; 4ea4
	defb 0fbh,005h,0fbh,005h	; 4ea8
	defb 0f6h,00ah,0f6h,00ah	; 4eac
	defb 0eah,00ch,0f6h,00ah	; 4eb0
	defb 0ffh,01ah,0ffh,00fh	; 4eb4

; ----------------------------------------------------------------------
; DATOS anos_de_las_epocas: Los cinco anos que se pintan en el marcador,
;   cuatro caracteres cada uno: 1910, 1940, 1970, 1984 y 2001. Los escribe
;   0x44A3 del cartucho en la VRAM 0x395A
;   0x4eb8..0x4ecc  (20 bytes)
DATA_anos_de_las_epocas:
	defb 0e6h,0eeh,0e6h,0e5h	; 4eb8
	defb 0e6h,0eeh,0e9h,0e5h	; 4ebc
	defb 0e6h,0eeh,0ech,0e5h	; 4ec0
	defb 0e6h,0eeh,0edh,0e9h	; 4ec4
	defb 0e7h,0e5h,0e5h,0e6h	; 4ec8

; ----------------------------------------------------------------------
; DATOS rotulo_del_titulo: Para 0x4A9C: los dos renglones del dibujo grande de
;   TIME PILOT, hechos con los caracteres 0x8D a 0xBF
;   0x4ecc..0x4ee7  (27 bytes)
DATA_rotulo_del_titulo:
	defb 09ah,09bh,09ch,09dh,09eh,09fh,0a0h,0a1h,0a2h,0a3h,0a4h,0a5h,08fh,090h,091h,092h	; 4ecc  ................
	defb 093h,094h,095h,096h,097h,098h,099h,000h,000h,08dh,08eh	; 4edc  ...........

; ----------------------------------------------------------------------
; DATOS pantalla_fija: Para 0x4A9C: lo que sale en la pantalla de titulo y no
;   cambia -el dibujo grande, el copyright de KONAMI y el 1983-, en cuatro
;   renglones (con 37 bytes distintos del cartucho)
;   0x4ee7..0x4f24  (61 bytes)
DATA_pantalla_fija:
	defb 078h,088h,0a6h,0a7h,0a8h,0a9h,0aah,0abh,0ach,0adh,0aeh,0afh,0b0h,0b1h,0b2h,0b3h	; 4ee7  x...............	DISCO: datos distintos del cartucho (datos pantalla_fija) (desde 0x4EE8, 1 bytes)
	defb 0b4h,0b5h,0ffh,078h,0a8h,0b6h,0b7h,0b8h,0b9h,0bah,0bbh,0bch,0bdh,0beh,0bfh,0c0h	; 4ef7  ...x............	DISCO: datos distintos del cartucho (datos pantalla_fija) (desde 0x4F06, 60 bytes)
	defb 0c1h,0c2h,0c3h,0c4h,0c5h,0ffh,078h,0eah,0f3h,0d6h,0dch,0d1h,0e0h,0f1h,0ddh,000h	; 4f07  ......x.........
	defb 0e6h,0eeh,0edh,0e8h,0ffh,079h,08bh,0deh,0dfh,0e0h,0e1h,000h,0e4h	; 4f17  .....y.......

; ----------------------------------------------------------------------
; DATOS menu_disco_fin: el final del rotulo de delante: "SELECT" (0xE4 0xE2
;   0xDF 0xE2 0xD5 0xD4) y sus 0xFF 0xFF: el disco escribe "PLAY SELECT" donde
;   el cartucho tenia cuatro renglones (1 o 2 jugadores, con mando o con
;   teclado)
;   0x4f24..0x4f2b  (7 bytes)
DATA_menu_disco_fin:
	defb 0e2h,0dfh,0e2h,0d5h,0d4h,0ffh,0ffh	; 4f24

; ----------------------------------------------------------------------
; DATOS menu_disco_1: "1 PLAYER" en 0x7A0C: lo escribe 0x435E con un jugador
;   0x4f2b..0x4f37  (12 bytes)
DATA_menu_disco_1:
	defb 07ah,00ch,0e6h,000h,0deh,0dfh,0e0h,0e1h,0e2h,0e3h,0ffh,0ffh	; 4f2b  z...........

; ----------------------------------------------------------------------
; DATOS menu_disco_2: "2 PLAYERS" en 0x7A4C: con dos jugadores (0x4363)
;   0x4f37..0x4f44  (13 bytes)
DATA_menu_disco_2:
	defb 07ah,04ch,0e7h,000h,0deh,0dfh,0e0h,0e1h,0e2h,0e3h,0e4h,0ffh,0ffh	; 4f37  zL...........

; ----------------------------------------------------------------------
; DATOS rotulo_jugador_1: Para 0x4A9C: "PLAYER 1" en el centro de la pantalla.
;   0x442D del cartucho entra en 0x4F45, un byte mas alla, para escribirlo en
;   otro sitio
;   0x4f44..0x4f50  (12 bytes)
DATA_rotulo_jugador_1:
	defb 079h,049h,0deh,0dfh,0e0h,0e1h,0e2h,0e3h,000h,0e6h,0ffh,0ffh	; 4f44  yI..........

; ----------------------------------------------------------------------
; DATOS rotulo_jugador_2: Igual con "PLAYER 2"
;   0x4f50..0x4f5c  (12 bytes)
DATA_rotulo_jugador_2:
	defb 079h,049h,0deh,0dfh,0e0h,0e1h,0e2h,0e3h,000h,0e7h,0ffh,0ffh	; 4f50  yI..........

; ----------------------------------------------------------------------
; DATOS rotulo_fin_de_partida: Para 0x4A9C: cuatro renglones con "PLAYER 1" y
;   "GAME OVER" y las lineas en blanco de alrededor
;   0x4f5c..0x4f8b  (47 bytes)
DATA_rotulo_fin_de_partida:
	defb 079h,045h,0feh,00eh,000h,0ffh,079h,065h,000h,000h,000h,0deh,0dfh,0e0h,0e1h,0e2h	; 4f5c  yE....ye........
	defb 0e3h,000h,0e6h,000h,000h,000h,0ffh,079h,085h,000h,000h,0f0h,0e0h,0f1h,0e2h,000h	; 4f6c  .......y........
	defb 000h,0dch,0f2h,0e2h,0e3h,000h,000h,0ffh,079h,0a5h,0feh,00eh,000h,0ffh,0ffh	; 4f7c  ........y......

; ----------------------------------------------------------------------
; DATOS rotulo_software: para ESCRIBE_ROTULO (0x42F6): una raya de doce 0xD9
;   en 0x794A y "SOFTWARE" (0xE4 0xDC 0xD2 0xD4 0xD8 0xE0 0xE3 0xE2) en 0x796C
;   0x4f8b..0x4fa6  (27 bytes)
DATA_rotulo_software:
	defb 079h,04ah,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0ffh,079h	; 4f8b  yJ.............y	DISCO: datos distintos del cartucho (datos marcador) (desde 0x4F8B, 27 bytes)
	defb 06ch,0e4h,0dch,0d2h,0d4h,0d8h,0e0h,0e3h,0e2h,0ffh,0ffh	; 4f9b  l..........

; ----------------------------------------------------------------------
; DATOS marcador: Para 0x4A9C: el marcador entero -HI, 1P, 2P con sus seis
;   ceros, el ano de la epoca, PLAYER y el copyright-. Los dos caracteres de
;   0x4FB3 ("1P") y los de 0x4FBE ("2P") se vuelven a leer sueltos para
;   encender y apagar el rotulo del jugador que juega
;   0x4fa6..0x4fec  (70 bytes)
DATA_marcador:
	defb 078h,039h,0efh,0ddh,0ffh,078h,059h,0feh,006h,0e5h,0ffh,078h,099h,0e6h,0deh,0ffh	; 4fa6  x9...xY....x....
	defb 078h,0b9h,0feh,006h,0e5h,0ffh,078h,0f9h,0e7h,0deh,0ffh,079h,019h,0feh,006h,0e5h	; 4fb6  x.....x....y....
	defb 0ffh,079h,059h,0fah,0e6h,0eeh,000h,000h,0f9h,0ffh,07ah,019h,0deh,0dfh,0e0h,0e1h	; 4fc6  .yY.......z.....
	defb 0e2h,0e3h,0ffh,07ah,099h,0f3h,0f4h,0f5h,0f6h,0f7h,0f8h,0ffh,07ah,0d9h,000h,000h	; 4fd6  ...z........z...
	defb 0e6h,0eeh,0edh,0e8h,0ffh,0ffh	; 4fe6

; ======================================================================
; CODIGO 0x4fec..0x519c  (432 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL FONDO QUE SE MUEVE. Las nueve nubes son caracteres de la tabla de nombres, no sprites: cada fotograma se borran, se les suma el desplazamiento que toca a la direccion de vuelo y se vuelven a pintar. Al llegar al borde dan la vuelta.
; ----------------------------------------------------------------------
PASO_DEL_FONDO:
	ld hl,0e108h		;4fec   ; 0xE108 cuenta los pasos del desplazamiento del fondo
	inc (hl)			;4fef
	ld hl,0e101h		;4ff0
	ld a,(0e009h)		;4ff3   ; un paso de fondo cada dieciseis fotogramas
	and 00fh		;4ff6
	jp nz,FONDO_GIRA		;4ff8
	ld a,(0e146h)		;4ffb   ; el fondo se mueve en la direccion CONTRARIA a la del avion: mas ocho de dieciseis
	add a,008h		;4ffe
	and 00fh		;5000
	ld (hl),a			;5002
FONDO_CUENTA:
	inc hl			;5003
	dec (hl)			;5004   ; 0xE102 es lo que falta para el siguiente paso de fondo
	ret nz			;5005
	dec hl			;5006
	dec hl			;5007
	bit 0,(hl)		;5008   ; el bit 0 de 0xE100 dice si el fondo esta acelerando
	inc hl			;500a
	inc hl			;500b
	inc hl			;500c
	jp nz,FONDO_ACELERA		;500d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec (hl)			;5010   ; y 0xE103 va bajando hasta que se llega a la velocidad de crucero
	jr nz,FONDO_LEE_VELOCIDAD		;5011
	ld a,001h		;5013
	ld (0e100h),a		;5015   ; al acabar la aceleracion el bit 0 se queda solo
FONDO_LEE_VELOCIDAD:
	ld a,(hl)			;5018
	push hl			;5019
	ld hl,0521ch		;501a   ; la velocidad del fondo sale de 0xE103
	call L_4010		;501d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;5020
	pop hl			;5021
	dec hl			;5022
	ld (hl),a			;5023
	dec hl			;5024
	ld c,(hl)			;5025
	ld a,(0e108h)		;5026
	rrca			;5029   ; los pasos impares redondean para el otro lado: asi las diagonales no cojean
	jr c,FONDO_REDONDEA		;502a
	rr c		;502c
	jr FONDO_DIRECCION		;502e
FONDO_REDONDEA:
	rr c		;5030
	jr nc,FONDO_DIRECCION		;5032
	inc c			;5034
FONDO_DIRECCION:
	ld a,c			;5035   ; la direccion queda en tres bits, de 0 a 7
	and 007h		;5036   ; ocho rumbos: los tres bits de abajo
	ld c,a			;5038
	push bc			;5039
	cp 002h		;503a   ; arriba y abajo no necesitan correccion
	jr z,FONDO_MUEVE_LAS_NUBES		;503c
	cp 006h		;503e   ; lo mismo con el rumbo contrario
	jr z,FONDO_MUEVE_LAS_NUBES		;5040
	inc a			;5042
	and 004h		;5043
	ld c,a			;5045
FONDO_MUEVE_AL_JUGADOR:
	ld hl,0e200h		;5046   ; el bicho grande tambien se mueve con el fondo
	ld a,(hl)			;5049
	and 0e0h		;504a   ; los tres bits altos de la ficha dicen de que clase es
	cp 080h		;504c
	jr nz,FONDO_MUEVE_LAS_NUBES		;504e
	inc hl			;5050
	ld d,(hl)			;5051
	inc hl			;5052
	ld e,(hl)			;5053
	inc hl			;5054
	ld a,(hl)			;5055
	push hl			;5056
	bit 2,a		;5057   ; el bit 2 de la ficha elige entre las dos tablas de desplazamiento
	ld hl,0519ch		;5059   ; la tabla de desplazamientos: caracter y salto sobre la tabla de nombres
	jr z,FONDO_LEE_TABLA		;505c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,051dch		;505e
FONDO_LEE_TABLA:
	res 2,a		;5061
	rlca			;5063   ; dieciseis bytes por direccion, dos por cada uno de los ocho rumbos
	rlca			;5064
	rlca			;5065
	rlca			;5066
	call L_4010		;5067   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;506a
	rlca			;506b
	call L_4010		;506c   ; y dentro de cada tabla, dos bytes por rumbo
	ld a,(hl)			;506f
	inc hl			;5070
	ld l,(hl)			;5071
	ld h,000h		;5072
	bit 7,l		;5074   ; el salto es con signo: con el bit 7 puesto, hacia atras
	jr z,FONDO_SUMA		;5076
	dec h			;5078   ; el signo se extiende poniendo H a 0xFF
FONDO_SUMA:
	add hl,de			;5079
	ex de,hl			;507a
	pop hl			;507b
	ld (hl),a			;507c   ; y la ficha se queda con el caracter y la casilla nuevos
	dec hl			;507d
	ld (hl),e			;507e
	dec hl			;507f
	ld (hl),d			;5080
	ld b,a			;5081
	call BICHO_GRANDE_PINTA		;5082   ; y el bicho grande se repinta en su casilla nueva
FONDO_MUEVE_LAS_NUBES:
	pop bc			;5085   ; y las nueve nubes, una a una
	ld hl,0e210h		;5086
	ld a,(hl)			;5089   ; la nube 0 lleva la direccion que valen todas
	push hl			;508a
	rlca			;508b   ; la nube 0 marca el rumbo, y las otras ocho la copian
	rlca			;508c
	rlca			;508d
	rlca			;508e
	ld hl,0519ch		;508f
	call L_4010		;5092   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,c			;5095
	rlca			;5096
	call L_4010		;5097
	ld a,(hl)			;509a
	inc hl			;509b
	ld l,(hl)			;509c
	ld h,000h		;509d
	bit 7,l		;509f
	jr z,NUBES_GUARDA		;50a1
	dec h			;50a3
NUBES_GUARDA:
	ex de,hl			;50a4
	pop hl			;50a5
	ld (hl),a			;50a6
	ld hl,0e212h		;50a7
	ld b,009h		;50aa   ; nueve nubes en el cielo
NUBE_SIGUIENTE:
	push bc			;50ac   ; las nueve nubes se corren todas lo mismo
	push hl			;50ad
	ld a,(hl)			;50ae
	inc hl			;50af
	ld l,(hl)			;50b0
	ld h,a			;50b1
	add hl,de			;50b2
	ld a,l			;50b3
	and 01fh		;50b4   ; al llegar a la columna 24 la nube da la vuelta
	cp 018h		;50b6
	jr nz,NUBE_BORDE_DERECHO		;50b8
	ld a,l			;50ba
	and 0e0h		;50bb
	jr NUBE_PON_L		;50bd
NUBE_BORDE_DERECHO:
	cp 01fh		;50bf   ; y por la columna 31, que es la de la vuelta
	jr nz,NUBE_MIRA_FILA		;50c1
	ld a,l			;50c3
	add a,018h		;50c4   ; se salta al otro lado sumando las 24 columnas del area
	jr nc,NUBE_PON_L		;50c6
	inc h			;50c8
NUBE_PON_L:
	ld l,a			;50c9
NUBE_MIRA_FILA:
	ld a,h			;50ca
	cp 077h		;50cb   ; y lo mismo por arriba y por abajo, entre las filas 0x77 y 0x7B
	jr nz,NUBE_ARRIBA		;50cd
	inc h			;50cf
	inc h			;50d0
	inc h			;50d1
NUBE_ARRIBA:
	cp 07bh		;50d2
	jr nz,NUBE_GUARDA		;50d4
	dec h			;50d6
	dec h			;50d7
	dec h			;50d8
NUBE_GUARDA:
	ld b,h			;50d9   ; la casilla nueva se guarda en la ficha de la nube
	ld c,l			;50da
	pop hl			;50db
	ld (hl),b			;50dc
	inc hl			;50dd
	ld (hl),c			;50de
	inc hl			;50df
	inc hl			;50e0
	pop bc			;50e1
	djnz NUBE_SIGUIENTE		;50e2
	exx			;50e4   ; el juego alterno de registros se usa para llevar dos punteros a la vez
	ld a,(0e210h)		;50e5
	ld b,a			;50e8
	ld hl,0690eh		;50e9   ; el dibujo de la nube depende de por donde se vuele: cuatro juegos de 24
	or a			;50ec
	jr z,NUBE_PATRONES		;50ed
	xor a			;50ef
NUBE_INDICE:
	add a,018h		;50f0   ; 24 caracteres por juego
	djnz NUBE_INDICE		;50f2
	call L_4010		;50f4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
NUBE_PATRONES:
	ex de,hl			;50f7
	ld a,(0e210h)		;50f8
	ld hl,0696eh		;50fb   ; y el segundo juego va en grupos de dieciseis
	rlca			;50fe
	rlca			;50ff
	rlca			;5100
	rlca			;5101
	call L_4010		;5102
	exx			;5105
PINTA_LAS_NUBES:
	ld a,001h		;5106   ; 0xE22F avisa de que hay que repintar las nubes
	ld (0e22fh),a		;5108
	ld hl,0e213h		;510b
	ld b,009h		;510e   ; nueve nubes otra vez
PINTA_NUBE:
	push bc			;5110   ; cada nube va por su cuenta: nueve fichas seguidas
	push hl			;5111
	ld e,(hl)			;5112   ; cada nube son tres bytes: su desplazamiento y su casilla
	dec hl			;5113
	ld d,(hl)			;5114
	dec hl			;5115
	ld a,(hl)			;5116
	exx			;5117
	or a			;5118
	jr z,PINTA_NUBE_SIN_DESPLAZAR		;5119
	push de			;511b
	ld b,006h		;511c   ; la nube desplazada ocupa dos filas mas
	jr PINTA_NUBE_FILAS		;511e

; ----------------------------------------------------------------------
; EL BORRADO Y EL PINTADO DE LAS NUBES.
; ----------------------------------------------------------------------
PINTA_NUBE_SIN_DESPLAZAR:
	push hl			;5120
	ld b,004h		;5121   ; sin desplazar son cuatro filas; desplazada, seis
PINTA_NUBE_FILAS:
	exx			;5123
	pop hl			;5124
	ld c,004h		;5125   ; cuatro casillas de ancho
PINTA_NUBE_FILA:
	exx			;5127
	ld a,b			;5128
	exx			;5129
	ld b,a			;512a
	push de			;512b
PINTA_NUBE_PONE:
	call L_4015		;512c   ; DISCO: 7 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_NUBE_PONE)
PINTA_NUBE_BYTE:
	ld a,(hl)			;512f   ; aqui las nubes se escriben sin mirar lo que hay debajo
	exx			;5130
	out (c),a		;5131
	exx			;5133
	inc hl			;5134
	inc de			;5135
	ld a,e			;5136
	and 01fh		;5137   ; al pasar de la columna 24 se vuelve al principio de la fila
	cp 018h		;5139
	jr c,PINTA_NUBE_SIGUE		;513b
	ld a,e			;513d
	and 0e0h		;513e
	ld e,a			;5140
	djnz PINTA_NUBE_PONE		;5141   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr PINTA_NUBE_BAJA		;5143
PINTA_NUBE_SIGUE:
	djnz PINTA_NUBE_BYTE		;5145
PINTA_NUBE_BAJA:
	pop de			;5147
	ex de,hl			;5148
	call SUMA_32_A_HL		;5149   ; de una fila a la siguiente, 32 casillas
	ex de,hl			;514c
	ld a,d			;514d
	cp 07bh		;514e   ; y al pasar del ultimo tercio, al primero
	jr nz,PINTA_NUBE_CUENTA		;5150
	ld d,078h		;5152   ; 0x78 es el primer tercio
PINTA_NUBE_CUENTA:
	dec c			;5154   ; cuatro filas por nube, o seis si va desplazada
	jr nz,PINTA_NUBE_FILA		;5155   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `jr nz,$-44` -> `jr nz,PINTA_NUBE_FILA`; `call 04012h` -> `call L_4010`; `djnz $-76` -> `djnz PINTA_NUBE`; `jp z,053feh` -> `jp z,JUGADOR_PON_SPRITE`; `jp z,05015h` -> `jp z,FONDO_LEE_VELOCIDAD`; `jp 05015h` -> `jp FONDO_LEE_VELOCIDAD`
	pop hl			;5157
	pop bc			;5158
	ld a,003h		;5159
	call L_4010		;515b   ; tres bytes: la ficha de la nube siguiente
	djnz PINTA_NUBE		;515e
	ld a,(0e145h)		;5160   ; si el avion esta vivo, se le vuelve a poner el sprite encima
	and 0e0h		;5163
	jp z,JUGADOR_PON_SPRITE		;5165
	ret			;5168
FONDO_ACELERA:
	ld a,(hl)			;5169
	cp 003h		;516a   ; la velocidad sube de uno en uno hasta el tope, que es 3
	jp z,FONDO_LEE_VELOCIDAD		;516c
	inc (hl)			;516f
	jp FONDO_LEE_VELOCIDAD		;5170
FONDO_GIRA:
	ld a,(0e146h)		;5173   ; el fondo persigue a la direccion del avion, pero girado media vuelta
	add a,008h		;5176
	and 00fh		;5178
	cp (hl)			;517a
	jp z,FONDO_CUENTA		;517b
	inc hl			;517e
	dec (hl)			;517f   ; el giro del fondo no es instantaneo: hay una cuenta de por medio
	ret nz			;5180
	inc hl			;5181
	ld b,a			;5182
	xor a			;5183
	cp (hl)			;5184
	jr nz,FONDO_GIRA_YA		;5185
	inc (hl)			;5187   ; el giro se apunta y se hace en la vuelta de despues
	dec hl			;5188
	dec hl			;5189
	ld (hl),b			;518a
	inc hl			;518b
	inc hl			;518c
	jp FONDO_LEE_VELOCIDAD		;518d
FONDO_GIRA_YA:
	xor a			;5190
	dec (hl)			;5191
	jr nz,FONDO_GUARDA_ESTADO		;5192
	ld a,001h		;5194
FONDO_GUARDA_ESTADO:
	ld (0e100h),a		;5196   ; y al acabar el giro se vuelve a acelerar
	jp FONDO_LEE_VELOCIDAD		;5199

; ----------------------------------------------------------------------
; DATOS desplazamiento_de_las_nubes: Cuatro grupos de ocho parejas (caracter,
;   desplazamiento con signo sobre la tabla de nombres): con eso las nubes se
;   mueven en la direccion en la que vuela el avion. Lo lee 0x5059
;   0x519c..0x51dc  (64 bytes)
DATA_desplazamiento_de_las_nubes:
	defb 001h,0e0h,003h,0e0h,002h,001h,003h,000h,001h,000h,003h,0ffh,002h,000h,003h,0dfh	; 519c  ................
	defb 000h,000h,002h,001h,003h,000h,002h,021h,000h,020h,002h,020h,003h,0ffh,002h,000h	; 51ac  .......!. . ....
	defb 003h,0dfh,001h,0e0h,000h,000h,001h,000h,003h,0ffh,001h,0ffh,000h,0ffh,001h,0dfh	; 51bc  ................
	defb 002h,001h,000h,001h,001h,001h,000h,021h,002h,021h,000h,020h,001h,000h,000h,000h	; 51cc  .......!.!. ....

; ----------------------------------------------------------------------
; DATOS desplazamiento_de_las_nubes_2: El segundo juego, el que se usa cuando
;   el bit 2 del estado dice que el fondo va mas deprisa (0x505B del cartucho)
;   0x51dc..0x521c  (64 bytes)
DATA_desplazamiento_de_las_nubes_2:
	defb 005h,0e0h,007h,0e0h,006h,000h,007h,000h,005h,000h,007h,0ffh,006h,0ffh,007h,0dfh	; 51dc  ................
	defb 004h,000h,006h,000h,007h,000h,006h,020h,004h,020h,006h,01fh,007h,0ffh,006h,0ffh	; 51ec  ....... . ......
	defb 007h,0e0h,005h,0e1h,004h,001h,005h,001h,007h,000h,005h,000h,004h,000h,005h,0e0h	; 51fc  ................
	defb 006h,000h,004h,001h,005h,001h,004h,021h,006h,020h,004h,020h,005h,000h,004h,000h	; 520c  .......!. . ....

; ----------------------------------------------------------------------
; DATOS velocidad_del_fondo: Los cuatro retardos del desplazamiento del fondo,
;   elegidos por 0xE103 en 0x501A
;   0x521c..0x5220  (4 bytes)
DATA_velocidad_del_fondo:
	defb 001h,001h,001h,001h	; 521c

; ======================================================================
; CODIGO 0x5220..0x52be  (158 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; MUEVE A TODO EL MUNDO. Recorre las fichas de los actores -el jefe, los enemigos y los disparos enemigos- y a cada uno le suma su velocidad en la direccion en la que vuela.
; ----------------------------------------------------------------------
PASO_DE_LOS_ACTORES:
	ld hl,0e0a4h		;5220
	ld de,0e38ch		;5223
	exx			;5226
	ld a,(0e101h)		;5227   ; la direccion del fondo vale para todos: todo se mueve a la vez
	ld c,a			;522a
	call L_4CFF		;522b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,03367h		;522e   ; la velocidad, en centesimas BCD: 0,33 y 0,67 hasta la epoca 3
	cp 004h		;5231
	jr c,ACTORES_PRIMER_GRUPO		;5233
	ld de,04983h		;5235   ; y 0,49 y 0,83 de la epoca 4 en adelante, o sea un cuarto mas rapido
ACTORES_PRIMER_GRUPO:
	ld hl,0e2d0h		;5238
	ld b,007h		;523b   ; siete fichas en el primer grupo
ACTORES_GRUPO_1:
	call MUEVE_UN_ACTOR		;523d
	call SUMA_10_A_HL		;5240   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | diez bytes por ficha
	djnz ACTORES_GRUPO_1		;5243
	exx			;5245
	ld hl,0e0b2h		;5246
	ld de,0e3a8h		;5249
	exx			;524c
	ld hl,0e2ceh		;524d   ; el pasajero se mueve como los demas, pero siempre a la velocidad lenta
	ld de,03367h		;5250
	call MUEVE_UN_ACTOR		;5253
	exx			;5256
	ld hl,0e0b4h		;5257
	ld de,0e3ach		;525a
	exx			;525d
	call L_4CFF		;525e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec a			;5261
	ld hl,0e260h		;5262   ; en la epoca 1 este grupo son las bombas, y en las demas los misiles
	jr z,ACTORES_GRUPO_2		;5265
	ld hl,0e2a0h		;5267
ACTORES_GRUPO_2:
	ld b,004h		;526a   ; cuatro fichas en el segundo grupo
ACTORES_GRUPO_2_UNO:
	ld de,03367h		;526c
	call MUEVE_UN_ACTOR		;526f
	push hl			;5272   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_4CFF		;5273
	pop hl			;5276
	dec a			;5277
	ld a,003h		;5278   ; y de paso cambia la anchura de la ficha: tres bytes o nueve
	jr z,ACTORES_GRUPO_2_SIGUIENTE		;527a
	ld a,009h		;527c
ACTORES_GRUPO_2_SIGUIENTE:
	call L_4010		;527e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | tres bytes por bomba, nueve por misil
	djnz ACTORES_GRUPO_2_UNO		;5281
	exx			;5283
	ld hl,0e0bch		;5284
	ld de,0e3bch		;5287
	exx			;528a
	ld hl,0e270h		;528b   ; y siete por disparo enemigo
	ld b,006h		;528e   ; seis fichas en el tercero
ACTORES_GRUPO_3:
	ld de,03367h		;5290
	call MUEVE_UN_ACTOR		;5293
	call SUMA_7_A_HL		;5296   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | siete bytes por disparo
	djnz ACTORES_GRUPO_3		;5299
	ret			;529b
MUEVE_UN_ACTOR:		; Si la ficha esta viva, salta a la rutina de su direccion
	ld a,(hl)			;529c   ; solo se mueve la ficha si su estado es 0x80, o sea viva
	and 0e0h		;529d
	cp 080h		;529f
	jr nz,ACTOR_LIBRE		;52a1
	push hl			;52a3
	ld hl,052beh		;52a4   ; dieciseis rutinas, una por direccion de vuelo
	ld a,c			;52a7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call LEE_PALABRA_DE_TABLA		;52a8
	call SALTA_A_HL		;52ab
	inc hl			;52ae   ; cada ficha lleva dos bytes de acumulado y su sprite cuatro
	inc de			;52af
	inc de			;52b0
	inc de			;52b1
	exx			;52b2
	pop hl			;52b3
	ret			;52b4
ACTOR_LIBRE:
	exx			;52b5   ; con la ficha libre solo hay que saltarse su hueco
	inc hl			;52b6
	inc hl			;52b7
	inc de			;52b8
	inc de			;52b9
	inc de			;52ba
	inc de			;52bb
	exx			;52bc
	ret			;52bd

; ----------------------------------------------------------------------
; DATOS movimiento_por_direccion: Las dieciseis rutinas de 0x52D9 del cartucho
;   en adelante, una por direccion de vuelo: cada una suma o resta las dos
;   componentes de la velocidad a la posicion, en BCD. Destino del despachador
;   de 0x52A4 (con 17 bytes distintos del cartucho)
;   0x52be..0x52de  (32 bytes)
DATA_movimiento_por_direccion:
	defb 0deh,052h,0e5h,052h,0efh,052h,0f9h,052h,003h,053h,00ah,053h,014h,053h,01eh,053h	; 52be  .R.R.R.R.S.S.S.S
	defb 028h,053h,02fh,053h,039h,053h,043h,053h,04dh,053h,054h,053h,05eh,053h,068h,053h	; 52ce  (S/S9SCSMSTS^ShS

; ======================================================================
; CODIGO 0x52de..0x545d  (383 bytes)
; ======================================================================


VUELA_0:		; Arriba del todo
	exx			;52de   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call RESTA_Y_BAJA		;52df
	inc hl			;52e2
	inc de			;52e3
	ret			;52e4
VUELA_1:
	exx			;52e5   ; en diagonal se suman las dos componentes, la alta y la baja
	call RESTA_Y_BAJA		;52e6
	inc hl			;52e9
	inc de			;52ea
	call SUMA_Y_ALTA		;52eb
	ret			;52ee
VUELA_2:
	exx			;52ef   ; y en las diagonales de 45 grados, la baja dos veces
	call RESTA_Y_BAJA		;52f0
	inc hl			;52f3
	inc de			;52f4
	call SUMA_Y_BAJA		;52f5
	ret			;52f8
VUELA_3:
	exx			;52f9   ; direccion 3: a la derecha, con poca subida
	call RESTA_Y_ALTA		;52fa
	inc hl			;52fd
	inc de			;52fe
	call SUMA_Y_BAJA		;52ff
	ret			;5302
VUELA_4:		; A la derecha del todo
	exx			;5303
	inc hl			;5304
	inc de			;5305
	call SUMA_Y_BAJA		;5306   ; direccion 4: a la derecha del todo
	ret			;5309
VUELA_5:
	exx			;530a   ; direccion 5: a la derecha, con poca bajada
	call SUMA_Y_ALTA		;530b
	inc hl			;530e
	inc de			;530f
	call SUMA_Y_BAJA		;5310
	ret			;5313
VUELA_6:
	exx			;5314   ; direccion 6: abajo y a la derecha, a 45 grados
	call SUMA_Y_BAJA		;5315
	inc hl			;5318
	inc de			;5319
	call SUMA_Y_BAJA		;531a
	ret			;531d
VUELA_7:
	exx			;531e   ; hacia abajo tirando a la derecha, con la componente corta en X
	call SUMA_Y_BAJA		;531f
	inc hl			;5322
	inc de			;5323
	call SUMA_Y_ALTA		;5324
	ret			;5327
VUELA_8:		; Abajo del todo
	exx			;5328
	call SUMA_Y_BAJA		;5329   ; direccion 8: abajo del todo
	inc hl			;532c
	inc de			;532d
	ret			;532e
VUELA_9:
	exx			;532f   ; direccion 9: hacia abajo, tirando a la izquierda
	call SUMA_Y_BAJA		;5330
	inc hl			;5333
	inc de			;5334
	call RESTA_Y_ALTA		;5335
	ret			;5338
VUELA_10:
	exx			;5339   ; direccion 10: abajo y a la izquierda, a 45 grados
	call SUMA_Y_BAJA		;533a
	inc hl			;533d
	inc de			;533e
	call RESTA_Y_BAJA		;533f
	ret			;5342
VUELA_11:
	exx			;5343   ; direccion 11: a la izquierda, con poca bajada
	call SUMA_Y_ALTA		;5344
	inc hl			;5347
	inc de			;5348
	call RESTA_Y_BAJA		;5349
	ret			;534c
VUELA_12:		; A la izquierda del todo
	exx			;534d
	inc hl			;534e
	inc de			;534f
	call RESTA_Y_BAJA		;5350   ; direccion 12: a la izquierda del todo
	ret			;5353
VUELA_13:
	exx			;5354   ; direccion 13: a la izquierda, con poca subida
	call RESTA_Y_ALTA		;5355
	inc hl			;5358
	inc de			;5359
	call RESTA_Y_BAJA		;535a
	ret			;535d
VUELA_14:
	exx			;535e   ; direccion 14: arriba y a la izquierda, a 45 grados
	call RESTA_Y_BAJA		;535f
	inc hl			;5362
	inc de			;5363
	call RESTA_Y_BAJA		;5364
	ret			;5367
VUELA_15:
	exx			;5368   ; direccion 15: hacia arriba, tirando a la izquierda
	call RESTA_Y_BAJA		;5369
	inc hl			;536c
	inc de			;536d
	call RESTA_Y_ALTA		;536e
	ret			;5371
SUMA_Y_ALTA:		; Suma la componente alta de la velocidad, en BCD, y acarrea a la casilla
	ld a,(hl)			;5372   ; la posicion tiene decimales: se lleva en BCD y `daa` detras de cada suma
	exx			;5373
	add a,d			;5374
	exx			;5375
	daa			;5376
	ld (hl),a			;5377
	ret nc			;5378   ; y cuando pasa de 100 centesimas, el pixel avanza uno
	ld a,(de)			;5379
	inc a			;537a
	ld (de),a			;537b
	ret			;537c
SUMA_Y_BAJA:
	ld a,(hl)			;537d   ; la componente baja, la de las direcciones rectas y las de 45 grados
	exx			;537e
	add a,e			;537f
	exx			;5380
	daa			;5381   ; el `daa` es lo que convierte la suma en centesimas
	ld (hl),a			;5382
	ret nc			;5383
	ld a,(de)			;5384
	inc a			;5385
	ld (de),a			;5386
	ret			;5387
RESTA_Y_ALTA:
	ld a,(hl)			;5388   ; y la alta, que es la corta: la que redondea las direcciones intermedias
	exx			;5389
	sub d			;538a
	exx			;538b
	daa			;538c   ; restar la componente corta es subir un poco
	ld (hl),a			;538d
	ret nc			;538e
	ld a,(de)			;538f
	dec a			;5390
	ld (de),a			;5391
	ret			;5392
RESTA_Y_BAJA:
	ld a,(hl)			;5393   ; restar es lo mismo, pero hacia arriba o hacia la izquierda
	exx			;5394
	sub e			;5395
	exx			;5396
	daa			;5397   ; y restar la larga, subir del todo o irse a la izquierda
	ld (hl),a			;5398
	ret nc			;5399
	ld a,(de)			;539a
	dec a			;539b
	ld (de),a			;539c
	ret			;539d

; ----------------------------------------------------------------------
; EL AVION DEL JUGADOR. Time Pilot no gira de golpe: el mando dice a que direccion se quiere ir, y el avion va girando un paso cada vez hasta llegar. Cada direccion tiene sus 32 bytes de patron de sprite, que se suben a la VRAM en cuanto cambia.
; ----------------------------------------------------------------------
PASO_DEL_JUGADOR:
	call MANDO_DE_LA_DEMO		;539e
	ld hl,0e145h		;53a1
	ld a,(hl)			;53a4   ; 0xE145 lleva el estado del avion: 0x80 volando, 0xA0 y 0xC0 explotando
	and 0e0h		;53a5
	jr z,JUGADOR_MIRA_MANDO		;53a7
	cp 0c0h		;53a9
	jp z,JUGADOR_EXPLOTA		;53ab
	cp 0a0h		;53ae   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp z,JUGADOR_CAE		;53b0
	jp JUGADOR_ESPERA_A_REVIVIR		;53b3
JUGADOR_MIRA_MANDO:
	ld a,(0e009h)		;53b6
	and 00fh		;53b9   ; los cuatro bits bajos: las cuatro direcciones del mando
	ld (hl),a			;53bb
	jr z,JUGADOR_PON_SPRITE		;53bc
	inc hl			;53be
	push hl			;53bf
	ld hl,0545dh		;53c0   ; el nibble del joystick, pasado a una de las dieciseis direcciones
	call L_4010		;53c3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;53c6
	pop hl			;53c7
	sub (hl)			;53c8
	ld b,000h		;53c9   ; sin giro pendiente, B queda a cero
	jr z,JUGADOR_GUARDA_GIRO		;53cb   ; si ya se va por ahi, no hay nada que girar
	ld b,001h		;53cd   ; B a uno: se gira en un sentido
	jr nc,JUGADOR_MIRA_VUELTA		;53cf
	neg		;53d1
	cp 008h		;53d3   ; el giro va por el lado corto: como mucho ocho pasos
	jr c,JUGADOR_GIRA_MENOS		;53d5
JUGADOR_GIRA_MAS:
	ld a,(hl)			;53d7
	inc a			;53d8
	jr JUGADOR_CARGA_SPRITE		;53d9
JUGADOR_MIRA_VUELTA:
	cp 00ah		;53db
	jr c,JUGADOR_GIRA_MAS		;53dd
JUGADOR_GIRA_MENOS:
	ld b,002h		;53df   ; y B a dos: en el otro
	ld a,(hl)			;53e1
	dec a			;53e2
JUGADOR_CARGA_SPRITE:
	and 00fh		;53e3   ; la direccion se guarda en cuatro bits
	ld c,a			;53e5
	push hl			;53e6
	push bc			;53e7
	ld hl,06f18h		;53e8   ; y el dibujo del avion se sube a la VRAM en cuanto cambia la direccion
	ld d,000h		;53eb
	rlca			;53ed   ; cuatro rotaciones y una mas con acarreo: la direccion por 32
	rlca			;53ee
	rlca			;53ef
	rlca			;53f0
	rla			;53f1
	rl d		;53f2
	ld e,a			;53f4
	add hl,de			;53f5
	ld de,05800h		;53f6
	ld b,020h		;53f9   ; 0x20 bytes: los cuatro caracteres del sprite
	call L_4021		;53fb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop bc			;53fe
	pop hl			;53ff
	ld (hl),c			;5400   ; la direccion nueva y el sentido del giro se guardan
JUGADOR_GUARDA_GIRO:
	dec hl			;5401
	ld (hl),b			;5402
JUGADOR_PON_SPRITE:
	ld de,0798bh		;5403   ; el caracter 0x0C: la casilla de debajo del avion, encendida
	ld a,00ch		;5406   ; DISCO: 6 bytes distintos del cartucho, con bytes de mas o de menos (tras JUGADOR_PON_SPRITE)
	ex de,hl			;5408
	call 0004dh		;5409   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,0e380h		;540c   ; el avion NO se mueve: su sprite siempre en Y=0x5C, X=0x54
	ld (hl),05ch		;540f
	inc hl			;5411
	ld (hl),054h		;5412
	inc hl			;5414
	ld (hl),000h		;5415   ; y el sprite queda en su patron y su color
	ret			;5417
JUGADOR_EXPLOTA:
	ld a,(hl)			;5418   ; la explosion son dos pasos, uno cada ocho fotogramas
	and 007h		;5419   ; los tres bits bajos son la cuenta
	jr z,JUGADOR_EXPLOTA_2		;541b
	dec (hl)			;541d   ; y mientras no llegue a cero, se descuenta
	ret			;541e
JUGADOR_EXPLOTA_2:
	ld a,00ch		;541f   ; patron 0x0C: el segundo paso de la explosion
	ld (0e382h),a		;5421
	ld a,0a4h		;5424
	ld (0e145h),a		;5426   ; estado 0xA4, o sea cayendo, con cuatro fotogramas
	ret			;5429
JUGADOR_CAE:
	ld a,(hl)			;542a
	and 007h		;542b   ; los tres bits bajos otra vez
	jr z,JUGADOR_CAE_2		;542d
	dec (hl)			;542f
	ret			;5430
JUGADOR_CAE_2:
	ld a,0d1h		;5431   ; el sprite se va a Y=0xD1, fuera de la pantalla
	ld (0e380h),a		;5433
	ld a,090h		;5436
	ld (0e145h),a		;5438   ; estado 0x90: esperando a revivir, con dieciseis fotogramas
	ld de,0798bh		;543b
	ld a,00ah		;543e   ; DISCO: 13 bytes distintos del cartucho, con bytes de mas o de menos (tras JUGADOR_CAE_2)
	ex de,hl			;5440
	jp 0004dh		;5441   ; BIOS WRTVRM - Writes data in VRAM
JUGADOR_ESPERA_A_REVIVIR:
	ld a,(hl)			;5444
	and 01fh		;5445   ; esta espera es de 0x1F, no de 7 como las otras dos
	jr z,JUGADOR_REVIVE		;5447
	dec (hl)			;5449
	ret			;544a
JUGADOR_REVIVE:
	ld (hl),000h		;544b
	ld a,001h		;544d
	ld (0e004h),a		;544f   ; 0xE004 dice que se ha acabado la vida
	ld hl,0e052h		;5452   ; y si ademas se acabo la partida, se avisa al programa principal
	cp (hl)			;5455
	ret nz			;5456
	ld (hl),000h		;5457   ; el aviso se consume y 0xE050 queda puesto
	ld (0e050h),a		;5459
	ret			;545c

; ----------------------------------------------------------------------
; DATOS mando_a_direccion: El nibble del joystick pasado a direccion de vuelo
;   (0..15, 0 arriba y 4 a la derecha). 0xFF quiere decir que esa combinacion
;   no gira. La lee 0x53C0, y ademas 0x546D la usa como ruido para el mando de
;   la demo
;   0x545d..0x546d  (16 bytes)
DATA_mando_a_direccion:
	defb 0ffh,000h,008h,0ffh,00ch,00eh,00ah,0ffh,004h,002h,006h,0ffh,0ffh,0ffh,0ffh,0ffh	; 545d  ................

; ======================================================================
; CODIGO 0x546d..0x54f1  (132 bytes)
; ======================================================================


MANDO_DE_LA_DEMO:		; Cuando juega la demo, el "mando" sale de leer el propio codigo del cartucho: el registro R elige un byte a partir de 0x539E y eso es lo que se toma por joystick
	ld a,(0e014h)		;546d   ; con la demo, el "joystick" sale del propio codigo del cartucho
	or a			;5470
	ret z			;5471
	ld hl,0539eh		;5472
	call L_4010		;5475   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | el desplazamiento sale de la direccion en la que ya se vuela
	ld a,r		;5478   ; el registro R -el de refresco de la memoria- hace de azar
	call L_4010		;547a
	ld a,(hl)			;547d   ; y el byte que salga se mete tal cual en 0xE009
	ld (0e009h),a		;547e
	ret			;5481
DISPARA:		; Saca un disparo por la casilla que le toca a la direccion de vuelo
	call MIRA_EL_BOTON		;5482
	ret nc			;5485
	and 00fh		;5486   ; el nibble bajo son las cuatro direcciones del mando
	ld c,a			;5488
	ld a,(0e145h)		;5489   ; muerto no se dispara
	and 0e0h		;548c
	ret nz			;548e   ; con el jugador estrellado no hay disparo
	ld a,c			;548f
	ld hl,054f1h		;5490   ; la casilla y el caracter con el que sale el disparo, segun la direccion
	rlca			;5493   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | dos bytes por direccion: el desplazamiento y el caracter
	call L_4010		;5494
	ld e,(hl)			;5497
	inc hl			;5498
	ld b,(hl)			;5499
	ld d,079h		;549a   ; 0x79 es el byte alto: la tabla de nombres del ultimo tercio
	push bc			;549c
	ld hl,0e230h		;549d
	ld b,008h		;54a0   ; ocho disparos como mucho a la vez
DISPARA_BUSCA_HUECO:
	ld a,(hl)			;54a2   ; ocho fichas de disparo; si estan todas ocupadas, no sale
	or a			;54a3
	jr z,DISPARA_PON		;54a4
	call SUMA_4_A_HL		;54a6   ; cuatro bytes por ficha de disparo
	djnz DISPARA_BUSCA_HUECO		;54a9
	pop bc			;54ab
	ret			;54ac
DISPARA_PON:
	ld (hl),d			;54ad   ; la ficha se queda con la casilla y el caracter
	inc hl			;54ae
	ld (hl),e			;54af
	inc hl			;54b0
	pop bc			;54b1
	ld (hl),c			;54b2
	inc hl			;54b3
	ld (hl),b			;54b4
	ex de,hl			;54b5   ; DISCO: 19 bytes distintos del cartucho, con bytes de mas o de menos (tras DISPARA_PON)
	call 0004ah		;54b6   ; BIOS RDVRM - Reads the content of VRAM
	cp 00bh		;54b9
	jr nc,DISPARA_SUENA		;54bb
	ld a,b			;54bd
	call 0004dh		;54be   ; BIOS WRTVRM - Writes data in VRAM
DISPARA_SUENA:
	ld a,(0e029h)		;54c1   ; el disparo solo suena si el canal 2 esta libre
	or a			;54c4
	ret nz			;54c5
	ld hl,07e86h		;54c6   ; y suena el disparo
	ld (0e028h),hl		;54c9
	ld a,009h		;54cc
	ld (0e02fh),a		;54ce   ; nueve fotogramas dura el disparo
	ret			;54d1
MIRA_EL_BOTON:		; Con la demo dispara siempre; con mando, hasta cuatro seguidos
	ld a,(0e014h)		;54d2   ; la demo dispara siempre, sin mirar boton
	or a			;54d5
	jr nz,MIRA_BOTON_SI		;54d6
	ld a,(0e009h)		;54d8   ; los bits 4 y 5 son los dos botones
	and 030h		;54db   ; los bits 4 y 5 son los dos botones
	jr z,MIRA_BOTON_NO		;54dd
	ld hl,0e140h		;54df
	ld a,(hl)			;54e2
	cp 004h		;54e3   ; con el mando, cuatro disparos seguidos como mucho
	ret nc			;54e5
	inc (hl)			;54e6   ; y se apunta uno mas
MIRA_BOTON_SI:
	ld a,(0e146h)		;54e7   ; el disparo sale en la direccion en la que vuela el avion
	or a			;54ea
	scf			;54eb
	ret			;54ec
MIRA_BOTON_NO:
	ld (0e140h),a		;54ed   ; y al soltar el boton se rearma la cuenta
	ret			;54f0

; ----------------------------------------------------------------------
; DATOS disparo_al_nacer: Dieciseis parejas (desplazamiento sobre la casilla
;   del avion, caracter) que 0x5490 usa para poner el disparo que sale, una
;   por direccion
;   0x54f1..0x5511  (32 bytes)
DATA_disparo_al_nacer:
	defb 04bh,006h	; 54f1
	defb 04ch,006h	; 54f3
	defb 04dh,007h	; 54f5
	defb 06dh,007h	; 54f7
	defb 08dh,008h	; 54f9
	defb 0adh,001h	; 54fb
	defb 0cdh,001h	; 54fd
	defb 0cch,002h	; 54ff
	defb 0cbh,002h	; 5501
	defb 0cah,003h	; 5503
	defb 0c9h,003h	; 5505
	defb 0a9h,004h	; 5507
	defb 089h,004h	; 5509
	defb 069h,004h	; 550b
	defb 049h,005h	; 550d
	defb 04ah,005h	; 550f

; ======================================================================
; CODIGO 0x5511..0x5546  (53 bytes)
; ======================================================================


MUEVE_LOS_DISPAROS:		; Los ocho, uno a uno: borra la casilla y salta a la rutina de su direccion
	ld hl,0e230h		;5511   ; los ocho disparos, uno a uno
	ld b,008h		;5514   ; ocho fichas de disparo
MUEVE_DISPARO:
	push hl			;5516
	push bc			;5517
	xor a			;5518
	cp (hl)			;5519   ; la ficha a cero es un hueco libre
	jr z,MUEVE_DISPARO_SIGUIENTE		;551a   ; DISCO: 75 bytes distintos del cartucho, con bytes de mas o de menos (tras MUEVE_DISPARO)
	ld d,(hl)			;551c
	inc hl			;551d
	ld e,(hl)			;551e
	inc hl			;551f
	ex de,hl			;5520
	call 0004ah		;5521   ; BIOS RDVRM - Reads the content of VRAM
	set 6,h		;5524
	cp 00bh		;5526
	jr nc,L_552F		;5528
	ld a,00ah		;552a
	call 0004dh		;552c   ; BIOS WRTVRM - Writes data in VRAM
L_552F:
	ex de,hl			;552f
MUEVE_DISPARO_DESPACHA:
	ld a,(hl)			;5530
	inc hl			;5531
	push hl			;5532
	pop bc			;5533
	ld hl,05547h		;5534   ; dieciseis rutinas, una por direccion de vuelo del disparo
	call LEE_PALABRA_DE_TABLA		;5537
	call SALTA_A_HL		;553a
MUEVE_DISPARO_SIGUIENTE:
	pop bc			;553d
	pop hl			;553e
	call SUMA_4_A_HL		;553f   ; cuatro bytes por ficha de disparo
	djnz MUEVE_DISPARO		;5542
	ret			;5544
SALTA_A_HL:		; El `jp (hl)` que usan los despachadores
	jp (hl)			;5545   ; el `jp (hl)` que remata el salto por tabla

; ----------------------------------------------------------------------
; DATOS ret_del_despachador: Un `ret` suelto delante de la tabla de 0x5550 del
;   cartucho, al que no llega nadie
;   0x5546..0x5547  (1 bytes)
DATA_ret_del_despachador:
	defb 0c9h	; 5546

; ----------------------------------------------------------------------
; DATOS tabla_disparo_por_direccion: dieciseis punteros, una rutina por
;   direccion de vuelo del disparo (0x5534: ld hl,0x5547 /
;   LEE_PALABRA_DE_TABLA)
;   0x5547..0x5567  (32 bytes)
DATA_tabla_disparo_por_direccion:
	defb 067h,055h,090h,055h,0a3h,055h,0a9h,055h,0b4h,055h,0c1h,055h,0d6h,055h,0e3h,055h	; 5547  gU.U.U.U.U.U.U.U
	defb 0efh,055h,0fdh,055h,01dh,056h,023h,056h,02fh,056h,03eh,056h,04eh,056h,05ch,056h	; 5557  .U.U.V#V/V>VNV\V

; ======================================================================
; CODIGO 0x5567..0x5776  (527 bytes)
; ======================================================================


DISPARO_ARRIBA:
	ld hl,0ffe0h		;5567   ; restar 0x20 casillas es subir una fila
	add hl,de			;556a
DISPARO_MIRA_FILA:
	ld a,h			;556b   ; por encima de la fila 0x78 el disparo se ha salido por arriba
	cp 078h		;556c
	jr c,DISPARO_APAGA		;556e   ; DISCO: 19 bytes distintos del cartucho, con bytes de mas o de menos (tras DISPARO_MIRA_FILA)
DISPARO_PON_CARACTER:
	ld d,006h		;5570   ; y arriba del todo el dibujo es el 6
DISPARO_ESCRIBE:		; Antes de pintar mira lo que hay en la casilla: si no es fondo, el disparo no se dibuja
	ex de,hl			;5572   ; antes de escribir, mirar: si la casilla ya no es cielo, no se pinta
	ex de,hl			;5573
	call 0004ah		;5574   ; BIOS RDVRM - Reads the content of VRAM
	set 6,h		;5577
	cp 00ah		;5579
	jr nz,L_5581		;557b
	ld a,d			;557d
	call 0004dh		;557e   ; BIOS WRTVRM - Writes data in VRAM
L_5581:
	ex de,hl			;5581
DISPARO_GUARDA:
	ld a,h			;5582   ; la ficha se rellena hacia atras: caracter, columna y fila
	ld (bc),a			;5583
	dec bc			;5584
	dec bc			;5585
	ld a,e			;5586
	ld (bc),a			;5587
	dec bc			;5588
	ld a,d			;5589
	ld (bc),a			;558a
	ret			;558b
DISPARO_APAGA:
	xor a			;558c   ; y si el disparo se ha salido, se apaga
	ld h,a			;558d   ; DISCO: cambia en DISPARO_APAGA; en el cartucho, `ld d,a / jr DISPARO_GUARDA / ld hl,0ffe0h`
	jr L_5581		;558e
DISPARO_1:
	ld hl,0ffe0h		;5590
	add hl,de			;5593
	ld a,(bc)			;5594   ; al cambiar de dibujo hay que corregir la casilla, porque el punto se mueve dentro
	cp 006h		;5595
	jr nz,DISPARO_PON_CARACTER		;5597   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	inc hl			;5599
DISPARO_1_FILA:
	ld a,h			;559a
	cp 078h		;559b
	jr c,DISPARO_APAGA		;559d
	ld d,007h		;559f   ; el dibujo 7 es el paso siguiente hacia arriba
	jr DISPARO_ESCRIBE		;55a1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
DISPARO_2:
	ld hl,0ffe1h		;55a3   ; restar 0x1F es subir una fila y correrse una columna
DISPARO_2_SUMA:
	add hl,de			;55a6
	jr DISPARO_1_FILA		;55a7
DISPARO_3:
	inc de			;55a9   ; direccion 3: una columna a la derecha, y una fila arriba si toca cambiar de dibujo
	ld a,(bc)			;55aa
	cp 008h		;55ab
	jr nz,DISPARO_4_COLUMNA		;55ad
	ld hl,0ffe0h		;55af
	jr DISPARO_2_SUMA		;55b2
DISPARO_4:
	inc de			;55b4   ; direccion 4: a la derecha del todo, sin cambiar de fila
DISPARO_4_COLUMNA:
	ex de,hl			;55b5
	ld a,l			;55b6
	and 01fh		;55b7   ; los cinco bits bajos son la columna
	cp 018h		;55b9   ; pasada la columna 24 el disparo se ha salido por el lado
	jr nc,DISPARO_APAGA		;55bb
	ld d,008h		;55bd   ; el dibujo 8 es el que va a la derecha
	jr DISPARO_ESCRIBE		;55bf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
DISPARO_5:
	inc de			;55c1   ; el dibujo cambia cada dos pasos, y con el la casilla
	ld a,(bc)			;55c2
	cp 008h		;55c3
	jr nz,DISPARO_4_COLUMNA		;55c5
	ld hl,00020h		;55c7   ; y al cambiar de dibujo, la casilla se corre una fila
	add hl,de			;55ca
	ld a,l			;55cb
	and 01fh		;55cc
	cp 018h		;55ce
	jr nc,DISPARO_APAGA		;55d0
	ld d,001h		;55d2   ; el dibujo 1 mira a la derecha y abajo
	jr DISPARO_ESCRIBE		;55d4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
DISPARO_6:
	ld hl,00021h		;55d6   ; direccion 6: a 45 grados, una fila y una columna de golpe
	add hl,de			;55d9
	ld a,h			;55da
	cp 07bh		;55db
	jr nc,DISPARO_APAGA		;55dd
DISPARO_6_PON:
	ld d,001h		;55df
	jr DISPARO_ESCRIBE		;55e1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
DISPARO_7:
	ld hl,00020h		;55e3   ; direccion 7: baja una fila, y de vez en cuando corre una columna
	add hl,de			;55e6
	ld a,(bc)			;55e7
	cp 002h		;55e8
	jr nz,DISPARO_8_FILA		;55ea
	inc hl			;55ec
	jr DISPARO_6_PON		;55ed
DISPARO_8:
	ld hl,00020h		;55ef   ; direccion 8: abajo del todo, una fila por paso
	add hl,de			;55f2
DISPARO_8_FILA:
	ld a,h			;55f3
	cp 07bh		;55f4   ; y pasada la fila 0x7B se ha salido por abajo
	jr nc,DISPARO_APAGA		;55f6
	ld d,002h		;55f8   ; el dibujo 2 es el que va hacia abajo
	jp DISPARO_ESCRIBE		;55fa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
DISPARO_9:
	ld hl,00020h		;55fd   ; direccion 9: baja tirando a la izquierda
	add hl,de			;5600
	ld a,(bc)			;5601
	cp 002h		;5602
	ld d,002h		;5604
	jp nz,DISPARO_ESCRIBE		;5606   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec hl			;5609
DISPARO_9_COLUMNA:
	ld a,l			;560a   ; se mira que la casilla siga dentro por los dos lados
	and 01fh		;560b   ; los cinco bits bajos son la columna
	cp 018h		;560d
	jp nc,DISPARO_APAGA		;560f
	ld a,h			;5612   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 07bh		;5613
	jp nc,DISPARO_APAGA		;5615
	ld d,003h		;5618   ; el dibujo 3 mira abajo y a la izquierda
	jp DISPARO_ESCRIBE		;561a
DISPARO_10:
	ld hl,0001fh		;561d   ; direccion 10: a 45 grados hacia abajo y a la izquierda
DISPARO_10_SUMA:
	add hl,de			;5620
	jr DISPARO_9_COLUMNA		;5621
DISPARO_11:
	dec de			;5623   ; direccion 11: a la izquierda, bajando de vez en cuando
	ld a,(bc)			;5624
	cp 004h		;5625
	jp nz,DISPARO_12_COLUMNA		;5627
	ld hl,00020h		;562a
	jr DISPARO_10_SUMA		;562d
DISPARO_12:
	dec de			;562f   ; direccion 12: a la izquierda del todo
DISPARO_12_COLUMNA:
	ex de,hl			;5630   ; direccion 12: si se sale por la izquierda, se apaga
	ld a,l			;5631
	and 01fh		;5632
	cp 018h		;5634
	jp nc,DISPARO_APAGA		;5636
	ld d,004h		;5639   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el dibujo 4 es el que va a la izquierda
	jp DISPARO_ESCRIBE		;563b
DISPARO_13:
	dec de			;563e   ; direccion 13: a la izquierda, subiendo de vez en cuando
	ld a,(bc)			;563f
	cp 004h		;5640
	jp nz,DISPARO_12_COLUMNA		;5642
	ld hl,0ffe0h		;5645   ; restar 0x20 es subir una fila
	add hl,de			;5648
DISPARO_13_PON:
	ld d,005h		;5649   ; el dibujo 5 mira arriba y a la izquierda
	jp DISPARO_ESCRIBE		;564b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
DISPARO_14:
	ld hl,0ffdfh		;564e   ; direccion 14: a 45 grados hacia arriba y a la izquierda
	add hl,de			;5651
	ld a,l			;5652
	and 01fh		;5653
	cp 018h		;5655
	jp nc,DISPARO_APAGA		;5657
	jr DISPARO_13_PON		;565a
DISPARO_15:
	ld hl,0ffe0h		;565c   ; direccion 15: sube tirando a la izquierda
	add hl,de			;565f
	ld a,(bc)			;5660
	cp 006h		;5661
	jp nz,DISPARO_MIRA_FILA		;5663
	dec hl			;5666   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld d,005h		;5667
	jp DISPARO_ESCRIBE		;5669

; ----------------------------------------------------------------------
; EL BICHO GRANDE. Al final de la epoca sale un bicho enorme -seis caracteres de ancho por cuatro de alto- que no es un sprite: se pinta en la tabla de nombres, casilla a casilla, y por eso hay que borrarlo antes de moverlo.
; ----------------------------------------------------------------------
PASO_DEL_BICHO_GRANDE:
	ld hl,0e200h		;566c   ; sin bicho en pantalla no hay nada que mover
	ld a,(hl)			;566f   ; cuatro estados: 0x80 volando, 0xA0 y 0xC0 los dos pasos de reventar
	and 0e0h		;5670
	ret z			;5672
	cp 080h		;5673   ; los tres bits altos del byte dicen que clase de orden es
	jr z,BICHO_GRANDE_SUENA		;5675
	cp 0c0h		;5677
	jp z,PINTA_BLOQUE_BAJA		;5679
	cp 0a0h		;567c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp nz,PINTA_BLOQUE_SALTA		;567e
	jp PINTA_BLOQUE_VUELTA		;5681
BICHO_GRANDE_SUENA:
	push hl			;5684
	ld a,(0e021h)		;5685   ; el sonido del bicho manda sobre lo que este sonando, salvo algo mas urgente
	or a			;5688
	ld hl,0e027h		;5689
	jr z,BICHO_GRANDE_PIDE_SONIDO		;568c
	ld a,(hl)			;568e
	cp 006h		;568f   ; la prioridad 6 no pisa lo que suene por encima
	jr c,BICHO_GRANDE_MUEVE		;5691
BICHO_GRANDE_PIDE_SONIDO:
	ld (hl),006h		;5693
	ld hl,07da5h		;5695   ; el bicho grande tiene su propio sonido, con prioridad 6
	ld (0e020h),hl		;5698
BICHO_GRANDE_MUEVE:
	pop hl			;569b   ; la casilla y el dibujo del bicho estan en su ficha
	inc hl			;569c
	ld d,(hl)			;569d
	inc hl			;569e
	ld e,(hl)			;569f
	inc hl			;56a0
	ld a,(hl)			;56a1
	push hl			;56a2
	ld hl,05776h		;56a3   ; la tabla de 0x5776 dice, para cada dibujo, cual va detras y si se corre una casilla
	rlca			;56a6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | dos bytes por dibujo
	call L_4010		;56a7
	ld b,(hl)			;56aa
	inc hl			;56ab
	ld a,(hl)			;56ac
	pop hl			;56ad
	or a			;56ae
	jr z,BICHO_GRANDE_GUARDA		;56af
	inc de			;56b1
BICHO_GRANDE_GUARDA:
	ld (hl),b			;56b2   ; el dibujo nuevo y la casilla nueva se guardan en la ficha
	dec hl			;56b3
	ld (hl),e			;56b4
	dec hl			;56b5
	ld (hl),d			;56b6
BICHO_GRANDE_PINTA:		; Borra el dibujo de antes y lo vuelve a poner en la casilla nueva
	dec hl			;56b7   ; primero se borra el dibujo de antes y luego se pinta en la casilla nueva
	push hl			;56b8
	push de			;56b9
	push bc			;56ba
	call HUMO_DEL_BICHO_GRANDE		;56bb
	pop bc			;56be
	pop de			;56bf
	pop hl			;56c0
	ld a,e			;56c1   ; si el bicho llega a la columna 24 o 26, se ha salido
	and 01fh		;56c2   ; los cinco bits bajos son la columna
	cp 018h		;56c4
	jr z,BICHO_GRANDE_SE_VA		;56c6
	cp 01ah		;56c8
	jr z,BICHO_GRANDE_SE_VA		;56ca
	ld a,d			;56cc
	cp 07bh		;56cd   ; y lo mismo si se pasa del ultimo tercio por arriba
	jr z,BICHO_GRANDE_SE_VA		;56cf
	cp 077h		;56d1
	jr nz,BICHO_GRANDE_DIBUJO		;56d3
	ld a,e			;56d5
	cp 0a0h		;56d6
	jr nc,BICHO_GRANDE_DIBUJO		;56d8
BICHO_GRANDE_SE_VA:		; Al salirse por el borde, la fase se da por acabada
	xor a			;56da   ; al salirse por el borde, la fase se da por terminada
	ld (hl),a			;56db
	ld hl,0e120h		;56dc
	call L_4038		;56df   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,BICHO_GRANDE_MARCA		;56e2
	inc hl			;56e4
	inc hl			;56e5
BICHO_GRANDE_MARCA:
	ld (hl),005h		;56e6   ; la fase se cierra con cinco enemigos de propina
	ld a,001h		;56e8
	ld (0e1a0h),a		;56ea   ; y quedan puestos los dos avisos de fase acabada
	ld (0e20fh),a		;56ed
	ret			;56f0
BICHO_GRANDE_DIBUJO:
	ld a,b			;56f1
	ld hl,069b2h		;56f2   ; 24 caracteres por dibujo: seis de ancho por cuatro de alto
	or a			;56f5
	jr z,PINTA_BLOQUE_EN_NOMBRES		;56f6
	xor a			;56f8
BICHO_GRANDE_INDICE:
	add a,018h		;56f9   ; 24 caracteres de un dibujo al siguiente
	djnz BICHO_GRANDE_INDICE		;56fb
	call L_4010		;56fd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
PINTA_BLOQUE_EN_NOMBRES:		; Pinta C filas de seis caracteres en la tabla de nombres, saltandose lo que caiga fuera del area de juego
	ld c,004h		;5700   ; cuatro filas de seis
PINTA_BLOQUE_FILA_2:
	ld b,006h		;5702
	push de			;5704
PINTA_BLOQUE_CASILLA:
	ld a,e			;5705   ; las casillas que caen fuera del area de juego no se pintan
	and 01fh		;5706
	cp 018h		;5708
	jr nc,PINTA_BLOQUE_SIGUIENTE		;570a
	ld a,d			;570c
	cp 07bh		;570d
	jr z,PINTA_BLOQUE_FUERA		;570f
	cp 077h		;5711   ; la fila 0x77 es la de arriba, la del marcador: tampoco se pinta
	jr z,PINTA_BLOQUE_SIGUIENTE		;5713
	ld a,(hl)			;5715   ; DISCO: cambia en PINTA_BLOQUE_CASILLA; en el cartucho, `call PON_DIRECCION_VDP / ld a,(hl) / out (098h),a`
	ex de,hl			;5716
	call 0004dh		;5717   ; BIOS WRTVRM - Writes data in VRAM
	ex de,hl			;571a
PINTA_BLOQUE_SIGUIENTE:
	inc hl			;571b   ; y la casilla siguiente, a la derecha
	inc de			;571c
	djnz PINTA_BLOQUE_CASILLA		;571d
	pop de			;571f
	ex de,hl			;5720
	call SUMA_32_A_HL		;5721
	ex de,hl			;5724
	dec c			;5725
	jr nz,PINTA_BLOQUE_FILA_2		;5726
	ret			;5728
PINTA_BLOQUE_FUERA:
	pop de			;5729
	ret			;572a
PINTA_BLOQUE_BAJA:
	ld a,(hl)			;572b
	and 007h		;572c   ; los tres bits bajos son la cuenta atras de este paso
	jr z,PINTA_BLOQUE_CUENTA		;572e
	dec (hl)			;5730
	ret			;5731
PINTA_BLOQUE_CUENTA:
	ld (hl),0a4h		;5732
	ld a,018h		;5734
	ld (0e3dah),a		;5736   ; 0xE3DA y 0xE3DE son los bytes de dibujo de dos sprites
	ld a,01ch		;5739
	ld (0e3deh),a		;573b
PINTA_BLOQUE_VUELTA:
	ld a,(hl)			;573e
	and 007h		;573f
	jr z,PINTA_BLOQUE_AJUSTA		;5741
	dec (hl)			;5743
	ret			;5744
PINTA_BLOQUE_AJUSTA:
	ld a,0d1h		;5745   ; la Y 0xD1 deja el sprite fuera de la pantalla
	ld (0e3d4h),a		;5747
	ld (hl),0f0h		;574a   ; y la orden pasa a ser la 0xF0
	ld a,0d1h		;574c
	ld (0e3d8h),a		;574e
	ld (0e3dch),a		;5751
	ret			;5754
PINTA_BLOQUE_SALTA:
	ld a,(hl)			;5755
	and 01fh		;5756   ; aqui la cuenta atras es de cinco bits, que es una espera mucho mas larga
	jr z,PINTA_BLOQUE_SALTA_2		;5758
	dec (hl)			;575a
	ret			;575b
PINTA_BLOQUE_SALTA_2:
	ld a,(0e052h)		;575c
	or a			;575f
	jr nz,PINTA_BLOQUE_FIN		;5760
	ld a,001h		;5762
	ld (0e050h),a		;5764   ; 0xE050 puesto: el jugador se ha estrellado
PINTA_BLOQUE_FIN:
	xor a			;5767   ; el bicho ya no esta, y el avion vuelve a mirar hacia arriba
	ld (0e200h),a		;5768
	ld (0e146h),a		;576b
	ld hl,0798bh		;576e   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos (tras PINTA_BLOQUE_FIN)
	ld a,00ah		;5771
	jp 0004dh		;5773   ; BIOS WRTVRM - Writes data in VRAM

; ----------------------------------------------------------------------
; DATOS pasos_del_jefe: Ocho parejas que 0x56A3 usa para el bicho grande de
;   0xE200: el caracter con el que se dibuja y si avanza una casilla
;   0x5776..0x5786  (16 bytes)
DATA_pasos_del_jefe:
	defb 006h,000h	; 5776
	defb 007h,000h	; 5778
	defb 004h,000h	; 577a
	defb 005h,001h	; 577c
	defb 000h,000h	; 577e
	defb 001h,000h	; 5780
	defb 002h,001h	; 5782
	defb 003h,000h	; 5784

; ======================================================================
; CODIGO 0x5786..0x57f7  (113 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LOS DISPAROS ENEMIGOS. Seis fichas en 0xE270, de siete bytes. Los pone 0x6450 cuando un avion con la bandera de disparar pasa por fuera del recuadro del centro, y salen con el paso que lleva al avion del jugador ya calculado (0x5B63). Se dibujan con el patron 0x60, que es el punto pequeno de 0x72E1.
; ----------------------------------------------------------------------
PASO_DE_LOS_DISPAROS_ENEMIGOS:
	ld hl,0e270h		;5786
	ld de,0e3bch		;5789
	ld b,006h		;578c   ; seis disparos enemigos como mucho
PASO_DE_UN_DISPARO_ENEMIGO:
	ld a,(hl)			;578e   ; las fichas libres se saltan, pero el sprite avanza igual
	or a			;578f
	call z,SIGUIENTE_SPRITE		;5790
	jr z,DISPARO_ENEMIGO_SIGUIENTE		;5793   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push hl			;5795
	inc hl			;5796
	call CUENTA_ATRAS_DEL_DISPARO_ENEMIGO		;5797   ; cada disparo lleva sus dos cuentas atras, una por coordenada
	pop hl			;579a
	call APAGA_SI_SE_SALE		;579b
DISPARO_ENEMIGO_SIGUIENTE:
	call SUMA_7_A_HL		;579e   ; siete bytes por ficha de disparo enemigo
	djnz PASO_DE_UN_DISPARO_ENEMIGO		;57a1
	ret			;57a3
PASO_DE_LAS_BOMBAS:		; Las cuatro fichas de 0xE260, que solo se usan en la epoca 1: las bombas que sueltan los aviones al pasar por arriba
	ld hl,0e260h		;57a4
	ld de,0e3ach		;57a7
	ld b,004h		;57aa   ; cuatro fichas de bomba
PASO_DE_UNA_BOMBA:
	push bc			;57ac
	push de			;57ad
	push hl			;57ae
	ld a,(hl)			;57af
	and 0e0h		;57b0
	cp 080h		;57b2   ; volando
	jr z,BOMBA_CAE		;57b4
	cp 0c0h		;57b6   ; o reventando, que es una cuenta atras y a la basura
	jr nz,BOMBA_SIGUIENTE		;57b8
	ld a,(hl)			;57ba
	and 007h		;57bb   ; los tres bits bajos son la cuenta de la explosion
	jr z,BOMBA_SE_APAGA		;57bd
	dec (hl)			;57bf
	jr BOMBA_SIGUIENTE		;57c0
BOMBA_SE_APAGA:
	xor a			;57c2
	ld (hl),a			;57c3
	ld a,0d1h		;57c4
	ld (de),a			;57c6
	jr BOMBA_SIGUIENTE		;57c7
BOMBA_CAE:		; Recorre la trayectoria de 0x57F7, paso a paso
	ld c,(hl)			;57c9
	push hl			;57ca
	inc hl			;57cb
	ld a,(hl)			;57cc
	inc (hl)			;57cd
	ld hl,057f7h		;57ce   ; la caida esta tabulada: setenta y dos parejas, dos bytes por paso
	rlca			;57d1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | dos bytes por paso
	call L_4010		;57d2
	ld a,(de)			;57d5
	add a,(hl)			;57d6
	ld (de),a			;57d7
	inc hl			;57d8
	inc de			;57d9
	ld a,(hl)			;57da
	bit 0,c		;57db   ; y el avance en X va en un sentido o en el otro segun el bit 0
	jr z,BOMBA_GUARDA_X		;57dd
	neg		;57df   ; el `neg` da la vuelta al avance
BOMBA_GUARDA_X:
	ld c,a			;57e1   ; el avance en X se le suma a la casilla de la bomba
	ld a,(de)			;57e2
	add a,c			;57e3
	ld (de),a			;57e4
	pop hl			;57e5
	call APAGA_SI_SE_SALE		;57e6
BOMBA_SIGUIENTE:
	pop hl			;57e9   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | tres bytes por ficha de bomba, que es la ficha mas pequena de todas
	pop de			;57ea
	pop bc			;57eb
	call SIGUIENTE_SPRITE		;57ec
	ld a,003h		;57ef
	call L_4010		;57f1
	djnz PASO_DE_UNA_BOMBA		;57f4
	ret			;57f6

; ----------------------------------------------------------------------
; DATOS caida_de_la_bomba: Setenta y dos parejas (cuanto baja, cuanto avanza)
;   que 0x57CE recorre paso a paso: la caida de la bomba de la epoca 1. Los
;   nueve primeros pasos no bajan nada y avanzan dos, o sea que la bomba sale
;   despedida en horizontal; luego va empinandose; y los ocho ultimos bajan
;   ocho y no avanzan nada: se despena en vertical. El bit 0 del estado decide
;   si el avance en X va hacia un lado o hacia el otro
;   0x57f7..0x5887  (144 bytes)
DATA_caida_de_la_bomba:
	defb 000h,002h,000h,002h,000h,002h,000h,002h,000h,002h,000h,002h,000h,002h,000h,002h	; 57f7  ................
	defb 000h,002h,001h,003h,001h,003h,001h,002h,000h,003h,001h,004h,002h,004h,003h,003h	; 5807  ................
	defb 002h,003h,002h,003h,002h,003h,003h,002h,002h,003h,003h,002h,004h,002h,003h,001h	; 5817  ................
	defb 003h,002h,003h,002h,003h,001h,004h,001h,003h,002h,003h,002h,003h,001h,002h,001h	; 5827  ................
	defb 002h,002h,003h,002h,004h,002h,004h,000h,003h,001h,003h,001h,003h,001h,002h,000h	; 5837  ................
	defb 003h,001h,003h,001h,003h,001h,004h,001h,004h,001h,004h,002h,004h,001h,005h,001h	; 5847  ................
	defb 004h,001h,004h,001h,004h,001h,004h,000h,004h,000h,004h,001h,004h,001h,004h,000h	; 5857  ................
	defb 004h,000h,004h,001h,004h,000h,004h,000h,004h,000h,004h,000h,004h,000h,004h,000h	; 5867  ................
	defb 008h,000h,008h,000h,008h,000h,008h,000h,008h,000h,008h,000h,008h,000h,008h,000h	; 5877  ................

; ======================================================================
; CODIGO 0x5887..0x59ea  (355 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL PASAJERO. La ficha de 0xE2CE baja sola y parpadea entre dos caracteres cada 64 fotogramas.
; ----------------------------------------------------------------------
PASO_DEL_PASAJERO:
	ld hl,0e2ceh		;5887
	ld de,0e3a8h		;588a
	ld a,(hl)			;588d   ; sin pasajero en pantalla no hay nada que hacer
	or a			;588e
	ret z			;588f
	ld a,(de)			;5890   ; el paracaidista baja un pixel por fotograma, y nada mas
	add a,001h		;5891
	ld (de),a			;5893
	inc de			;5894
	call APAGA_SI_SE_SALE		;5895   ; y si se sale por abajo, se apaga
	ld a,(hl)			;5898
	or a			;5899
	ret z			;589a
	dec de			;589b
	dec de			;589c
	inc hl			;589d
	ld a,(0e019h)		;589e   ; el pasajero parpadea entre dos caracteres cada 64 fotogramas
	bit 6,a		;58a1   ; el bit 6 del contador de fotogramas: cambia de dibujo cada 64
	ld a,06ch		;58a3
	jr z,PASAJERO_PARPADEA		;58a5
	ld a,070h		;58a7
PASAJERO_PARPADEA:
	ld (hl),a			;58a9
	ld (de),a			;58aa
	ret			;58ab

; ----------------------------------------------------------------------
; LOS MISILES. Cuatro fichas en 0xE2A0, de nueve bytes. Los sueltan los aviones que llevan la bandera del bit 3 (0x63B8, epocas 3, 4 y 5) y, ademas, salen dos de las esquinas de abajo cada treinta y dos enemigos (0x5B9E). Se dibujan con el patron direccion por cuatro mas 0x40, o sea los ocho palitos de 0x71DE, y van derechos al centro de la pantalla, que es donde esta siempre el avion.
; ----------------------------------------------------------------------
PASO_DE_LOS_MISILES:
	ld hl,0e2a0h		;58ac
	ld de,0e3ach		;58af
	ld b,004h		;58b2   ; cuatro misiles como mucho
PASO_DE_UN_MISIL:
	push bc			;58b4   ; los cuatro misiles, uno detras de otro
	push hl			;58b5
	ld a,(hl)			;58b6   ; cada misil, en su estado
	and 0e0h		;58b7   ; los tres bits altos: 0x80 vivo, 0xC0 muriendo
	cp 080h		;58b9
	jr z,MISIL_VIVO		;58bb
	cp 0c0h		;58bd
	jr nz,MISIL_SIGUIENTE_FICHA		;58bf
	ld a,(hl)			;58c1
	and 007h		;58c2   ; los tres bits bajos son la cuenta de la explosion
	jr z,MISIL_APAGA		;58c4
	dec (hl)			;58c6
	jr MISIL_SIGUIENTE_FICHA		;58c7
MISIL_APAGA:
	xor a			;58c9
	ld (hl),a			;58ca
	ld a,0d1h		;58cb   ; la Y 0xD1 deja el sprite fuera de la pantalla
	ld (de),a			;58cd
MISIL_SIGUIENTE_FICHA:
	call SIGUIENTE_SPRITE		;58ce
	jr MISIL_SIGUIENTE		;58d1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
MISIL_VIVO:
	push hl			;58d3   ; el misil suena al nacer, con prioridad 14
	call L_4CFF		;58d4   ; en la epoca 5 no suena
	cp 005h		;58d7
	jr z,ENEMIGO_MIRA_CUENTA		;58d9
	ld a,(0e031h)		;58db
	or a			;58de
	jr nz,ENEMIGO_MIRA_CUENTA		;58df
	ld hl,07dd3h		;58e1
	ld (0e030h),hl		;58e4
	ld a,00eh		;58e7
	ld (0e037h),a		;58e9   ; catorce fotogramas de sonido
ENEMIGO_MIRA_CUENTA:
	pop hl			;58ec
	inc hl			;58ed
	ld a,(hl)			;58ee   ; el byte 1 es una cuenta con signo, como en los comportamientos 3 y 4
	or a			;58ef
	jr z,ENEMIGO_APUNTA_AL_CENTRO		;58f0
	inc (hl)			;58f2   ; la cuenta sube hasta cero, que es cuando toca apuntar
	jr z,ENEMIGO_APUNTA_AL_CENTRO		;58f3
	bit 7,(hl)		;58f5   ; en negativo esta girando; en positivo, volando derecho
	jr nz,ENEMIGO_SIGUE_IGUAL		;58f7
	dec (hl)			;58f9
	dec (hl)			;58fa
	jr MISIL_MUEVE		;58fb
ENEMIGO_SIGUE_IGUAL:
	inc hl			;58fd
	ld a,(hl)			;58fe
	jr ENEMIGO_PON_SPRITE		;58ff
ENEMIGO_APUNTA_AL_CENTRO:
	call DIRECCION_AL_CENTRO		;5901   ; el misil apunta al centro de la pantalla, que es donde esta el avion
	inc hl			;5904
	cp (hl)			;5905
	jr z,ENEMIGO_DISPARA		;5906
	dec hl			;5908
	ld (hl),0f8h		;5909   ; todavia no mira al centro: gira un octavo y espera ocho fotogramas
	inc hl			;590b
	ld a,(hl)			;590c
	inc a			;590d
	and 007h		;590e   ; ocho rumbos: los tres bits bajos
	ld (hl),a			;5910
ENEMIGO_PON_SPRITE:
	dec hl			;5911
	dec hl			;5912
	ld c,a			;5913
	ld b,002h		;5914   ; los misiles van de dos en dos pixeles
	call MUEVE_SPRITE		;5916
	dec de			;5919
	dec de			;591a
	ld a,c			;591b
	rlca			;591c
	rlca			;591d
	add a,040h		;591e   ; el patron del sprite sale de la direccion, por cuatro, mas 0x40
	ld (de),a			;5920
	inc de			;5921
	inc de			;5922
	jr MISIL_SIGUIENTE		;5923
ENEMIGO_DISPARA:
	inc hl			;5925   ; al llegar a la direccion buena, dispara
	ld bc,002feh		;5926   ; y al llegar disparan con la cuenta puesta a 0xFE
	call PON_DISPARO_ENEMIGO		;5929
	pop hl			;592c
	push hl			;592d
	ld a,(hl)			;592e
	and 003h		;592f   ; los dos bits bajos son la cuenta entre fotograma y fotograma
	jr z,ENEMIGO_CAMBIA_FOTOGRAMA		;5931
	dec (hl)			;5933
	ld a,(hl)			;5934
	and 003h		;5935
ENEMIGO_CAMBIA_FOTOGRAMA:
	inc hl			;5937
	ld (hl),010h		;5938   ; 0x10 fotogramas hasta el paso siguiente
	jr nz,MISIL_MUEVE		;593a
	ld (hl),07eh		;593c
MISIL_MUEVE:
	inc hl			;593e   ; el misil sigue por donde ya iba
	ld c,(hl)			;593f
	pop hl			;5940
	push hl			;5941
	ld b,002h		;5942
	call MUEVE_SPRITE		;5944
MISIL_SIGUIENTE:
	pop hl			;5947   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | nueve bytes por ficha de misil
	call SUMA_9_A_HL		;5948
	pop bc			;594b
	dec b			;594c   ; cuatro misiles
	jp nz,PASO_DE_UN_MISIL		;594d
	ret			;5950
LEE_PALABRA_DE_TABLA:		; HL = la palabra numero A de la tabla que hay en HL; es la primera mitad de todos los despachadores
	rlca			;5951   ; la mitad de todos los despachadores: HL = tabla[A]
	call L_4010		;5952
	ld a,(hl)			;5955
	inc hl			;5956
	ld h,(hl)			;5957
	ld l,a			;5958
	ret			;5959
SUMA_4_A_HL:
	ld a,004h		;595a   ; las cuentas de salto que usan las fichas: 4, 7, 9, 10 y 32 bytes
	jr SUMA_A_HL_SALTO		;595c
SUMA_7_A_HL:
	ld a,007h		;595e
	jr SUMA_A_HL_SALTO		;5960
SUMA_9_A_HL:
	ld a,009h		;5962
	jr SUMA_A_HL_SALTO		;5964
SUMA_10_A_HL:
	ld a,00ah		;5966
	jr SUMA_A_HL_SALTO		;5968
SUMA_32_A_HL:		; Una fila entera de la tabla de nombres
	ld a,020h		;596a
SUMA_A_HL_SALTO:
	jp L_4010		;596c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
HUMO_DEL_BICHO_GRANDE:		; Cuando el bicho lleva impactos encima, le pone un sprite de humo que va a peor. No borra nada: el nombre de antes estaba mal
	ld hl,0e200h		;596f
	ld a,(hl)			;5972
	and 0e0h		;5973
	cp 080h		;5975   ; el bicho grande solo humea si esta vivo
	ret nz			;5977
	inc hl			;5978
	ld d,(hl)			;5979
	inc hl			;597a
	ld e,(hl)			;597b
	inc hl			;597c
	inc hl			;597d
	ld a,(hl)			;597e   ; sin impactos encima, el bicho no echa humo
	or a			;597f
	ret z			;5980
	ld a,e			;5981
	and 01fh		;5982   ; los cinco bits bajos son la columna
	rlca			;5984   ; tres rotaciones: la columna por ocho, que son los pixeles
	rlca			;5985
	rlca			;5986
	add a,008h		;5987   ; la casilla del bicho, pasada a pixeles, con medio caracter de correccion
	ld b,a			;5989
	ld a,e			;598a
	rr d		;598b   ; los dos desplazamientos de DE con acarreo bajan la fila a pixeles
	rra			;598d
	rr d		;598e
	rra			;5990
	and 0f8h		;5991
	add a,004h		;5993
	ld c,a			;5995
	dec hl			;5996
	ld a,(hl)			;5997
	ld hl,059eah		;5998   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | ocho rutinas, una por dibujo del bicho: cada una corre el humo a su sitio
	call LEE_PALABRA_DE_TABLA		;599b
	call SALTA_A_HL		;599e
	ld hl,0e3d5h		;59a1   ; el humo va en el sprite de 0xE3D4, con el patron 0x7C
	ld (hl),b			;59a4
	dec hl			;59a5
	ld (hl),c			;59a6
	ld a,b			;59a7
	cp 0b0h		;59a8   ; si el humo se sale de la pantalla, se manda a Y=0xD1
	jr nc,HUMO_FUERA_DE_PANTALLA		;59aa
	ld a,c			;59ac
	cp 0b0h		;59ad
	jr c,HUMO_PON_PATRON		;59af
HUMO_FUERA_DE_PANTALLA:
	ld (hl),0d1h		;59b1
HUMO_PON_PATRON:
	inc hl			;59b3
	inc hl			;59b4
	ld (hl),07ch		;59b5   ; el patron 0x7C no lleva dibujo fijo: se le suben 32 bytes nuevos cada vez
	inc hl			;59b7
	ld (hl),00fh		;59b8   ; el 0x0F es el color del humo
	ld hl,07381h		;59ba
	ld de,05be0h		;59bd
	ld b,020h		;59c0   ; 0x20 bytes: los cuatro caracteres del sprite grande
	ld a,(0e204h)		;59c2   ; con seis impactos o mas, el humo pasa a los dibujos gordos
	cp 006h		;59c5
	jr nc,HUMO_MUY_TOCADO		;59c7
	ld a,(0e019h)		;59c9   ; y alterna entre dos cada ocho fotogramas
	and 00fh		;59cc
	cp 008h		;59ce
	jr nc,HUMO_SUBE_A_VRAM		;59d0
	ld hl,073a1h		;59d2
	jr HUMO_SUBE_A_VRAM		;59d5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
HUMO_MUY_TOCADO:
	ld hl,073a1h		;59d7   ; muy tocado, el humo alterna entre los dos dibujos gordos
	ld a,(0e019h)		;59da
	and 00fh		;59dd
	cp 008h		;59df
	jr nc,HUMO_SUBE_A_VRAM		;59e1
	ld hl,073c1h		;59e3
HUMO_SUBE_A_VRAM:
	call L_4021		;59e6   ; DISCO: al gancho en vez de `call COPIA_A_VRAM`
	ret			;59e9

; ----------------------------------------------------------------------
; DATOS tabla_59fa: Ocho rutinas, destino del despachador de 0x5998 (con sus
;   punteros recolocados)
;   0x59ea..0x59fa  (16 bytes)
DATA_tabla_59fa:
	defb 0feh,059h,0fah,059h,0ffh,059h,004h,05ah,00ah,05ah,00fh,05ah,014h,05ah,019h,05ah	; 59ea  .Y.Y.Y.Z.Z.Z.Z.Z

; ======================================================================
; CODIGO 0x59fa..0x5a6c  (114 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LAS OCHO DIRECCIONES DE LOS SPRITES. Los actores que van por sprite no usan las dieciseis direcciones del avion, sino ocho, y se mueven de dos o de cuatro pixeles por paso.
; ----------------------------------------------------------------------
SPRITE_DERECHA_4:
	ld a,c			;59fa   ; los ocho dibujos del bicho no llevan el humo en el mismo sitio
	add a,004h		;59fb   ; cuatro pixeles: medio caracter
	ld c,a			;59fd
SPRITE_QUIETO:
	ret			;59fe   ; con el dibujo 0 el humo va sin correr
SPRITE_ARRIBA_4:
	ld a,b			;59ff
	sub 004h		;5a00
	ld b,a			;5a02
	ret			;5a03
SPRITE_ABAJO_4:
	ld a,b			;5a04
	add a,004h		;5a05
	ld b,a			;5a07
	jr SPRITE_DERECHA_4		;5a08
SPRITE_ARRIBA_2:
	ld a,b			;5a0a
	sub 002h		;5a0b
	ld b,a			;5a0d
	ret			;5a0e
SPRITE_ARRIBA_2_DERECHA:
	call SPRITE_ARRIBA_2		;5a0f
	jr SPRITE_DERECHA_4		;5a12
SPRITE_ABAJO_2:
	ld a,b			;5a14
	add a,002h		;5a15
	ld b,a			;5a17
	ret			;5a18
SPRITE_ABAJO_2_DERECHA:
	call SPRITE_ABAJO_2		;5a19
	jr SPRITE_DERECHA_4		;5a1c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
CUENTA_ATRAS_DEL_DISPARO_ENEMIGO:
	call CUENTA_ATRAS_PASO		;5a1e   ; el disparo enemigo mueve las dos coordenadas con la misma cuenta
	inc hl			;5a21
	inc de			;5a22
CUENTA_ATRAS_PASO:
	dec (hl)			;5a23   ; cada coordenada tiene su cuenta atras y su recarga: asi salen las diagonales
	inc hl			;5a24
	inc hl			;5a25
	ret nz			;5a26
	dec hl			;5a27
	ld a,(hl)			;5a28
	dec hl			;5a29
	ld (hl),a			;5a2a   ; la recarga se copia sobre la cuenta
	inc hl			;5a2b
	inc hl			;5a2c
	ld a,(de)			;5a2d
	add a,(hl)			;5a2e   ; y cuando se agota, un pixel para ese lado
	ld (de),a			;5a2f
	ret			;5a30
MUEVE_SPRITE:		; Mueve la posicion (Y, X) de DE en la direccion C, con paso B
	push hl			;5a31   ; la direccion es de ocho, no de dieciseis: los sprites no afinan tanto
	ld hl,05a6ch		;5a32   ; ocho rumbos en la tabla de 0x5A6C
	ld a,c			;5a35   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call LEE_PALABRA_DE_TABLA		;5a36   ; dos bytes por rumbo
	call SALTA_A_HL		;5a39
	pop hl			;5a3c
APAGA_SI_SE_SALE:		; Si el sprite se ha ido de la pantalla, lo manda a Y=0xD1 y libera la ficha
	ld a,(de)			;5a3d   ; si el sprite se ha ido de la pantalla, la ficha se libera
	cp 0b0h		;5a3e   ; por debajo de Y=0xB0 esta dentro; por encima, se ha salido por abajo
	dec de			;5a40
	jr nc,APAGA_SPRITE		;5a41
	ld a,(de)			;5a43
	cp 0d1h		;5a44   ; y 0xD1 es la marca de "ya estaba fuera"
	jr z,SIGUIENTE_SPRITE		;5a46
	cp 0c0h		;5a48
	jr c,SIGUIENTE_SPRITE		;5a4a
APAGA_SPRITE:
	ld a,0d1h		;5a4c   ; la ficha se libera mandando su sprite a Y=0xD1
	ld (de),a			;5a4e
	xor a			;5a4f
	ld (hl),a			;5a50   ; y la ficha queda libre
	ld a,e			;5a51
	cp 0a7h		;5a52   ; solo descuentan los sprites de 0xE38C a 0xE3A7, o sea los siete aviones
	jr nc,SIGUIENTE_SPRITE		;5a54
	cp 08bh		;5a56
	jr c,SIGUIENTE_SPRITE		;5a58
	push hl			;5a5a
	ld hl,0e121h		;5a5b
	call L_4038		;5a5e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,APAGA_DESCUENTA		;5a61
	inc hl			;5a63
	inc hl			;5a64
APAGA_DESCUENTA:
	dec (hl)			;5a65
	pop hl			;5a66
SIGUIENTE_SPRITE:
	inc de			;5a67
	inc de			;5a68
	inc de			;5a69
	inc de			;5a6a
	ret			;5a6b

; ----------------------------------------------------------------------
; DATOS tabla_5a7c: Ocho rutinas, destino del despachador de 0x5A32 (con 8
;   bytes distintos del cartucho)
;   0x5a6c..0x5a7c  (16 bytes)
DATA_tabla_5a7c:
	defb 07ch,05ah,081h,05ah,088h,05ah,08bh,05ah,091h,05ah,096h,05ah,09dh,05ah,0a0h,05ah	; 5a6c  |Z.Z.Z.Z.Z.Z.Z.Z	DISCO: datos distintos del cartucho (datos tabla_5a7c) (desde 0x5A6C, 2 bytes)

; ======================================================================
; CODIGO 0x5a7c..0x5c03  (391 bytes)
; ======================================================================


MUEVE_ARRIBA:
	ld a,(de)			;5a7c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | B es la velocidad en pixeles, la misma para las dos coordenadas
	sub b			;5a7d
	ld (de),a			;5a7e
	inc de			;5a7f
	ret			;5a80
MUEVE_ARRIBA_DERECHA:
	call MUEVE_ARRIBA		;5a81   ; en diagonal se mueven las dos coordenadas
MUEVE_DERECHA:
	ld a,(de)			;5a84
	add a,b			;5a85
	ld (de),a			;5a86
	ret			;5a87
MUEVE_DERECHA_SOLO:
	inc de			;5a88   ; el `inc de` deja el puntero en la X
	jr MUEVE_DERECHA		;5a89
MUEVE_ABAJO_DERECHA:
	call MUEVE_DERECHA		;5a8b
	inc de			;5a8e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr MUEVE_DERECHA		;5a8f
MUEVE_ABAJO:
	call MUEVE_DERECHA		;5a91
	inc de			;5a94
	ret			;5a95
MUEVE_ABAJO_IZQUIERDA:
	call MUEVE_ABAJO		;5a96
MUEVE_IZQUIERDA:
	ld a,(de)			;5a99
	sub b			;5a9a
	ld (de),a			;5a9b
	ret			;5a9c
MUEVE_IZQUIERDA_SOLO:
	inc de			;5a9d
	jr MUEVE_IZQUIERDA		;5a9e
MUEVE_ARRIBA_IZQUIERDA:
	call MUEVE_ARRIBA		;5aa0
	jr MUEVE_IZQUIERDA		;5aa3
DIRECCION_AL_CENTRO:		; Deja en A la direccion (0..7) que va de la posicion DE al centro de la pantalla, que es donde vuela siempre el avion del jugador
	push bc			;5aa5   ; la direccion que va de aqui al centro de la pantalla, 0x60,0x60
	push de			;5aa6
	ld a,(de)			;5aa7
	ld c,a			;5aa8
	inc de			;5aa9
	ld a,(de)			;5aaa
	ld b,a			;5aab
	ld a,060h		;5aac   ; 0x60 es el centro en las dos coordenadas
	cp b			;5aae
	jr c,AL_CENTRO_ABAJO		;5aaf
	cp c			;5ab1
	jr c,AL_CENTRO_DERECHA		;5ab2
	ld a,b			;5ab4   ; con la diferencia de las dos distancias se afina el octavo
	sub c			;5ab5
	ld d,000h		;5ab6
	jp p,AL_CENTRO_ARRIBA		;5ab8   ; el signo dice de que lado esta
	inc d			;5abb
	neg		;5abc
AL_CENTRO_ARRIBA:
	ex af,af'			;5abe   ; por encima y a menos de 0x20 de distancia, se baja recto
	ld a,000h		;5abf
	ex af,af'			;5ac1
	cp 020h		;5ac2
	ld a,003h		;5ac4   ; el rumbo 3 es hacia abajo
	jr c,AL_CENTRO_SALIDA		;5ac6
	ld a,d			;5ac8
	or a			;5ac9
	ld a,004h		;5aca
	jr z,AL_CENTRO_SALIDA		;5acc
AL_CENTRO_DIAGONAL:
	ld a,002h		;5ace   ; y si no, en diagonal
	jr AL_CENTRO_SALIDA		;5ad0
AL_CENTRO_DERECHA:
	ex af,af'			;5ad2
	ld a,001h		;5ad3   ; el rumbo 1 es la diagonal de arriba a la derecha
	ex af,af'			;5ad5
	ld a,b			;5ad6   ; la suma de las dos distancias decide entre recto y diagonal
	add a,c			;5ad7
	cp 0a0h		;5ad8
	jr c,AL_CENTRO_DIAGONAL		;5ada
	cp 0e0h		;5adc   ; por debajo de 0xA0 la diferencia manda, y se va en diagonal
	ld a,001h		;5ade   ; el rumbo 1 tambien vale para la diagonal larga
	jr c,AL_CENTRO_SALIDA		;5ae0
	ld a,000h		;5ae2
	jr AL_CENTRO_SALIDA		;5ae4
AL_CENTRO_ABAJO:
	cp c			;5ae6   ; por debajo del centro, mirando si esta a la derecha o a la izquierda
	jr c,AL_CENTRO_IZQUIERDA		;5ae7
	ex af,af'			;5ae9
	ld a,002h		;5aea
	ex af,af'			;5aec
	ld a,b			;5aed
	add a,c			;5aee
	cp 0a0h		;5aef   ; con la suma de las dos distancias se decide entre recto y diagonal
	jr c,AL_CENTRO_ABAJO_DERECHA		;5af1
	cp 0e0h		;5af3
	ld a,005h		;5af5
	jr c,AL_CENTRO_SALIDA		;5af7
	ld a,006h		;5af9   ; el rumbo 6 es la diagonal de abajo a la izquierda
	jr AL_CENTRO_SALIDA		;5afb
AL_CENTRO_IZQUIERDA:
	ex af,af'			;5afd   ; por la izquierda hay que afinar mas: se compara la distancia mayor con la menor
	ld a,003h		;5afe
	ex af,af'			;5b00
	ld a,b			;5b01
	sub c			;5b02
	ld d,000h		;5b03
	jp p,AL_CENTRO_AFINA		;5b05
	inc d			;5b08
	neg		;5b09
AL_CENTRO_AFINA:
	cp 020h		;5b0b   ; la mayor de las dos distancias contra la menor: eso da los octavos
	ld a,007h		;5b0d   ; el rumbo 7 es hacia la izquierda
	jr c,AL_CENTRO_SALIDA		;5b0f
	ld a,d			;5b11
	or a			;5b12
	ld a,000h		;5b13
	jr z,AL_CENTRO_SALIDA		;5b15
	ld a,006h		;5b17
	jr AL_CENTRO_SALIDA		;5b19
AL_CENTRO_ABAJO_DERECHA:
	ld a,004h		;5b1b   ; el rumbo 4 es hacia la derecha
AL_CENTRO_SALIDA:
	pop de			;5b1d
	pop bc			;5b1e
	ret			;5b1f
VECTOR_AL_CENTRO:		; Calcula el paso (Y, X) que lleva de la posicion DE al centro, dividiendo la distancia mayor entre la menor
	push bc			;5b20   ; el paso que lleva al centro: la distancia mayor partida por la menor
	push af			;5b21
	push hl			;5b22
	push de			;5b23
	ld a,(de)			;5b24
	ld c,a			;5b25
	inc de			;5b26
	ld a,(de)			;5b27
	ld b,a			;5b28
	ld a,055h		;5b29   ; y el centro que se toma aqui es 0x55, no el 0x60 de 0x5AA5
	ld d,003h		;5b2b   ; el 3 y el 1 son los dos sentidos en Y
	sub b			;5b2d
	jp p,VECTOR_RESTA_X		;5b2e
	ld d,001h		;5b31
	neg		;5b33
VECTOR_RESTA_X:
	ld l,a			;5b35   ; se guarda la distancia en X, ya en positivo
	ld a,055h		;5b36
	sub c			;5b38
	jp p,VECTOR_ORDENA		;5b39
	dec d			;5b3c
	neg		;5b3d
VECTOR_ORDENA:
	inc d			;5b3f   ; la mayor de las dos distancias va en H y la menor en L
	ld h,a			;5b40
	cp l			;5b41
	jp p,VECTOR_Y_MANDA		;5b42
	ld h,l			;5b45   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld l,a			;5b46
	call DIVIDE		;5b47   ; dividir la mayor entre la menor da el paso de la coordenada corta
	ld b,001h		;5b4a   ; la coordenada larga avanza un pixel cada vez
	ld c,a			;5b4c
	jr VECTOR_GUARDA		;5b4d
VECTOR_Y_MANDA:
	call DIVIDE		;5b4f
	ld b,a			;5b52
	ld c,001h		;5b53
VECTOR_GUARDA:
	ld a,d			;5b55   ; el paso se guarda dos veces: una por coordenada
	pop de			;5b56
	pop hl			;5b57
	ld (hl),c			;5b58
	inc hl			;5b59
	ld (hl),c			;5b5a   ; la Y en dos sitios y la X en otros dos: la ficha lleva pareja de cuentas
	inc hl			;5b5b
	inc hl			;5b5c
	ld (hl),b			;5b5d
	inc hl			;5b5e
	ld (hl),b			;5b5f
	pop af			;5b60
	pop bc			;5b61
	ret			;5b62
PON_DISPARO_ENEMIGO:		; Deja la ficha con el paso que lleva al centro y el tiempo de vuelo
	call VECTOR_AL_CENTRO		;5b63   ; el paso al centro se guarda en la ficha, y ya vuela solo
	ex af,af'			;5b66
	dec hl			;5b67
	dec hl			;5b68
	ld (hl),b			;5b69
	bit 0,a		;5b6a
	jr z,DISPARO_ENEMIGO_GUARDA		;5b6c
	ld (hl),c			;5b6e
DISPARO_ENEMIGO_GUARDA:
	inc hl			;5b6f   ; el segundo componente va tres bytes mas alla
	inc hl			;5b70
	inc hl			;5b71
	ld (hl),b			;5b72
	cp 002h		;5b73   ; y solo se usa si la direccion pide las dos coordenadas
	ret c			;5b75
	ld (hl),c			;5b76
	ret			;5b77
DIVIDE:		; Divide H entre L por restas y deja el cociente en A
	push de			;5b78   ; dividir a base de restar
	ex de,hl			;5b79
	ld hl,0e1f2h		;5b7a   ; 0xE1F0 a 0xE1F2 son los tres bytes de trabajo de la division
	ld (hl),e			;5b7d
	dec hl			;5b7e
	ld (hl),d			;5b7f
	dec hl			;5b80
	ld (hl),000h		;5b81
	inc hl			;5b83
	ld b,008h		;5b84
DIVIDE_BUCLE:
	xor a			;5b86   ; ocho vueltas, un bit por vuelta
	rl (hl)		;5b87
	dec hl			;5b89
	rl (hl)		;5b8a
	ld a,(hl)			;5b8c
	inc hl			;5b8d
	inc hl			;5b8e
	sub (hl)			;5b8f   ; la resta que decide si el bit del cociente es 1 o 0
	dec hl			;5b90
	jp m,DIVIDE_FIN		;5b91
	dec hl			;5b94
	ld (hl),a			;5b95
	inc hl			;5b96
	set 0,(hl)		;5b97   ; la resta ha salido: el bit del cociente es 1
DIVIDE_FIN:
	djnz DIVIDE_BUCLE		;5b99   ; ocho bits de cociente
	ld a,(hl)			;5b9b
	pop de			;5b9c
	ret			;5b9d
SUELTA_DOS_MISILES_DE_ABAJO:		; De la epoca 3 en adelante, uno de cada treinta y dos enemigos trae ademas dos misiles que suben desde las dos esquinas de abajo (tabla de 0x5C03)
	call L_4CFF		;5b9e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | en las epocas 1 y 2 no hay misiles de estos
	cp 003h		;5ba1
	ret c			;5ba3
	ld hl,0e126h		;5ba4
	call LEE_POR_JUGADOR		;5ba7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	and 01fh		;5baa   ; uno de cada treinta y dos enemigos los trae
	cp 008h		;5bac
	ret nz			;5bae
	inc (hl)			;5baf   ; y se apunta uno mas
	ld hl,05c03h		;5bb0   ; dos misiles, y la tabla dice por donde y hacia donde
	ld b,002h		;5bb3
	exx			;5bb5
	ld hl,0e2a0h		;5bb6
	ld de,0e3ach		;5bb9
	ld b,002h		;5bbc   ; dos huecos de misil para estos
MISIL_DE_ABAJO_BUSCA_HUECO:
	ld a,(hl)			;5bbe
	or a			;5bbf
	jr z,MISIL_DE_ABAJO_PON		;5bc0
MISIL_DE_ABAJO_SIGUIENTE:
	call SIGUIENTE_SPRITE		;5bc2
	call SUMA_9_A_HL		;5bc5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | nueve bytes por ficha de misil
	djnz MISIL_DE_ABAJO_BUSCA_HUECO		;5bc8
	ret			;5bca
MISIL_DE_ABAJO_PON:
	push hl			;5bcb
	push de			;5bcc
	ld (hl),083h		;5bcd   ; estado 0x83: vivo, y con las dos banderas puestas
	inc hl			;5bcf
	ld (hl),000h		;5bd0   ; el byte 1 a cero: cuenta puesta, sin girar
	inc hl			;5bd2
	exx			;5bd3   ; la tabla la lleva el juego alterno de registros
	ld a,(hl)			;5bd4
	inc hl			;5bd5
	push hl			;5bd6
	exx			;5bd7
	ld c,a			;5bd8
	ld (hl),a			;5bd9   ; el byte 2 de la ficha es la direccion en la que va el misil
	pop hl			;5bda
	ld a,(hl)			;5bdb
	ld (de),a			;5bdc
	inc hl			;5bdd
	inc de			;5bde
	ld a,(hl)			;5bdf
	ld (de),a			;5be0
	inc de			;5be1
	ld a,c			;5be2
	rlca			;5be3
	rlca			;5be4
	add a,040h		;5be5
	ld (de),a			;5be7
	inc de			;5be8
	ld a,001h		;5be9   ; color 1 salvo en la epoca 5
	ld (de),a			;5beb
	push hl			;5bec
	call L_4CFF		;5bed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5bf0
	cp 005h		;5bf1   ; que va de amarillo, como todo lo suyo
	jr nz,REFUERZO_OTRO		;5bf3
	ld a,00ah		;5bf5
	ld (de),a			;5bf7
REFUERZO_OTRO:
	inc hl			;5bf8   ; y a por el segundo misil de los dos
	push hl			;5bf9
	exx			;5bfa
	pop hl			;5bfb
	dec b			;5bfc
	exx			;5bfd
	pop de			;5bfe
	pop hl			;5bff
	jr nz,MISIL_DE_ABAJO_SIGUIENTE		;5c00
	ret			;5c02

; ----------------------------------------------------------------------
; DATOS misiles_de_abajo: Dos grupos de tres bytes (direccion, Y, X) para los
;   dos misiles que 0x5B9E suelta de la epoca 3 en adelante. Salen los dos de
;   la fila de abajo, 0xB0: uno por la izquierda (X=0x08) subiendo hacia la
;   derecha, y otro por la derecha (X=0xA8) subiendo hacia la izquierda. El
;   patron y el color no estan aqui: los calcula 0x5BE2 con la direccion
;   0x5c03..0x5c09  (6 bytes)
DATA_misiles_de_abajo:
	defb 001h,0b0h,008h	; 5c03
	defb 007h,0b0h,0a8h	; 5c06

; ======================================================================
; CODIGO 0x5c09..0x5fd0  (967 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LOS CHOQUES. Cada uno de los ocho disparos se pasa a coordenadas de pixel -la casilla de la tabla de nombres por ocho- y se cruza con los enemigos, con el pasajero y con el bicho grande. El bicho grande aguanta 24 impactos.
; ----------------------------------------------------------------------
MIRA_LOS_CHOQUES:
	ld hl,0e230h		;5c09   ; los ocho disparos contra todo lo que hay en pantalla
	ld b,008h		;5c0c   ; ocho disparos del jugador
CHOQUES_DE_UN_DISPARO:
	push bc			;5c0e
	push hl			;5c0f
	ld a,(hl)			;5c10   ; un disparo apagado no choca con nada
	or a			;5c11
	jp z,CHOQUE_DISPARO_SIGUIENTE		;5c12   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld d,a			;5c15
	inc hl			;5c16
	ld e,(hl)			;5c17
	inc hl			;5c18
	inc hl			;5c19
	ld a,e			;5c1a   ; de casilla de la tabla de nombres a coordenada en pixeles
	and 01fh		;5c1b
	rlca			;5c1d   ; tres rotaciones: la columna por ocho, que son los pixeles
	rlca			;5c1e
	rlca			;5c1f
	ld b,a			;5c20
	ld a,e			;5c21
	rr d		;5c22   ; la fila sale de dividir la direccion entre 32, y de ahi la altura
	rra			;5c24
	rr d		;5c25
	rra			;5c27
	and 0f8h		;5c28
	ld e,a			;5c2a
	ld d,b			;5c2b
	ld a,(hl)			;5c2c   ; el byte 3 es cual de los ocho dibujos lleva el disparo
	dec a			;5c2d
	push hl			;5c2e
	ld hl,05fd0h		;5c2f
	call LEE_PALABRA_DE_TABLA		;5c32   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call SALTA_A_HL		;5c35
	pop hl			;5c38
	exx			;5c39
	ld de,0e2d0h		;5c3a   ; primero, contra los siete aviones de la epoca
	ld hl,0e38ch		;5c3d
	ld b,006h		;5c40   ; seis fichas se miran aqui, aunque el grupo que mueve 0x523B tiene siete
CHOQUE_CON_ACTOR:
	push bc			;5c42
	push hl			;5c43
	push de			;5c44
	call MIRA_SI_LA_FICHA_ESTA_VIVA		;5c45   ; las fichas libres o reventando no cuentan
	jp nc,CHOQUE_ACTOR_SIGUIENTE		;5c48   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,000h		;5c4b
	call CHOCAN		;5c4d   ; con un margen de cero: los dos cuadrados de 16 tienen que solaparse
	jp nc,CHOQUE_ACTOR_SIGUIENTE		;5c50
	pop de			;5c53
	pop hl			;5c54
	pop bc			;5c55
	inc hl			;5c56
	inc hl			;5c57
	ld (hl),008h		;5c58   ; patron 8 y color 8: el primer paso de la explosion
	inc hl			;5c5a
	ld (hl),008h		;5c5b
	push hl			;5c5d
	call L_4CFF		;5c5e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5c61
	cp 005h		;5c62   ; menos en la epoca 5, que va de amarillo
	jr nz,ACTOR_TOCADO		;5c64
	ld (hl),00ah		;5c66
ACTOR_TOCADO:		; Cincuenta puntos y la explosion
	ld a,0c4h		;5c68   ; estado 0xC4: reventando, con la cuenta puesta
	ld (de),a			;5c6a
	ld bc,00050h		;5c6b   ; derribar un actor son cincuenta puntos
	call SUMA_PUNTOS		;5c6e
	ld a,(0e031h)		;5c71   ; el sonido no se pisa si en el canal 3 hay algo mas urgente
	or a			;5c74
	jr z,ACTOR_TOCADO_SONIDO		;5c75
	ld a,(0e037h)		;5c77
	cp 003h		;5c7a
	jp c,CHOQUE_FIN		;5c7c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
ACTOR_TOCADO_SONIDO:
	ld hl,07e69h		;5c7f   ; el canal 2 se calla apuntandolo a un 0xFF suelto
	ld (0e028h),hl		;5c82
	ld hl,07d74h		;5c85
	ld (0e030h),hl		;5c88
	ld a,003h		;5c8b
	ld (0e02fh),a		;5c8d
	ld (0e037h),a		;5c90
	jp CHOQUE_FIN		;5c93   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
CHOQUE_ACTOR_SIGUIENTE:
	pop hl			;5c96
	call SUMA_10_A_HL		;5c97   ; diez bytes por ficha
	ex de,hl			;5c9a
	pop hl			;5c9b
	call SUMA_4_A_HL		;5c9c   ; cuatro bytes por sprite
	pop bc			;5c9f
	dec b			;5ca0
	jp nz,CHOQUE_CON_ACTOR		;5ca1
	ld hl,0e200h		;5ca4   ; luego, contra el bicho grande, que no es un sprite sino casillas
	ld a,(hl)			;5ca7
	and 0e0h		;5ca8
	cp 080h		;5caa   ; el bicho solo choca mientras esta volando
	jp nz,CHOQUE_CON_LO_QUE_SUELTA_LA_EPOCA		;5cac
	inc hl			;5caf
	ld d,(hl)			;5cb0
	inc hl			;5cb1
	ld e,(hl)			;5cb2
	ld a,e			;5cb3   ; la casilla del bicho, pasada a pixeles con su media casilla de correccion
	and 01fh		;5cb4
	rlca			;5cb6   ; tres rotaciones: la columna por ocho
	rlca			;5cb7
	rlca			;5cb8
	add a,008h		;5cb9
	ld b,a			;5cbb
	ld a,e			;5cbc
	rr d		;5cbd
	rra			;5cbf
	rr d		;5cc0
	rra			;5cc2
	and 0f8h		;5cc3
	add a,008h		;5cc5
	ld c,a			;5cc7
	exx			;5cc8   ; la posicion del disparo se pasa del juego alterno al normal
	push de			;5cc9
	exx			;5cca
	pop de			;5ccb
	push hl			;5ccc
	call L_4CFF		;5ccd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5cd0
	bit 0,a		;5cd1   ; en las epocas impares el bicho es mas ancho: margen 5 en vez de 1
	ld a,005h		;5cd3
	jr nz,CHOQUE_CON_EL_BICHO_GRANDE		;5cd5
	ld a,001h		;5cd7
CHOQUE_CON_EL_BICHO_GRANDE:
	call CHOCAN		;5cd9
	jp nc,CHOQUE_CON_LO_QUE_SUELTA_LA_EPOCA		;5cdc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,0e204h		;5cdf
	ld a,(de)			;5ce2
	inc a			;5ce3   ; un impacto mas de los veinticuatro que aguanta
	ld (de),a			;5ce4   ; y se apunta el impacto
	cp 018h		;5ce5   ; el bicho grande aguanta veinticuatro impactos
	jp nz,CHOQUE_FIN		;5ce7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	xor a			;5cea   ; los impactos vuelven a cero
	ld (de),a			;5ceb
	push bc			;5cec
	ld bc,00500h		;5ced   ; y derribarlo son quinientos puntos
	call SUMA_PUNTOS		;5cf0
	pop bc			;5cf3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,07f0ah		;5cf4
	ld (0e030h),hl		;5cf7   ; el canal 5 lleva el sonido de que el bicho revienta
	ld hl,0e200h		;5cfa
	ld (hl),0c4h		;5cfd   ; el bicho revienta
	exx			;5cff
	dec hl			;5d00
	dec hl			;5d01
	dec hl			;5d02
	ld (hl),000h		;5d03   ; y el disparo que lo remato se apaga
	exx			;5d05
	ld hl,0e3d8h		;5d06   ; dos explosiones, una encima de otra, porque el bicho ocupa el doble
	ld (hl),c			;5d09
	inc hl			;5d0a
	ld (hl),b			;5d0b
	inc hl			;5d0c
	ld (hl),010h		;5d0d   ; patron 0x10 y color 8: la explosion gorda
	inc hl			;5d0f
	ld (hl),008h		;5d10
	push hl			;5d12
	call L_4CFF		;5d13   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5d16
	cp 005h		;5d17
	jr nz,BICHO_GRANDE_MUERE		;5d19
	ld (hl),00ah		;5d1b   ; en la epoca 5 la explosion va de amarillo
BICHO_GRANDE_MUERE:
	inc hl			;5d1d   ; la segunda explosion tapa la otra mitad del bicho
	ld (hl),c			;5d1e
	inc hl			;5d1f
	ld a,b			;5d20
	add a,010h		;5d21   ; la segunda, dieciseis pixeles mas a la derecha
	ld (hl),a			;5d23
	inc hl			;5d24
	ld (hl),014h		;5d25
	inc hl			;5d27
	ld (hl),008h		;5d28
	push hl			;5d2a
	call L_4CFF		;5d2b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5d2e
	cp 005h		;5d2f
	jr nz,BICHO_GRANDE_EXPLOTA		;5d31
	ld (hl),00ah		;5d33
BICHO_GRANDE_EXPLOTA:
	ld hl,(0e201h)		;5d35
	ld d,l			;5d38
	ld e,h			;5d39
	ld hl,068f6h		;5d3a   ; y se borra de la tabla de nombres pintando encima el bloque de 0x68F6
	ld c,004h		;5d3d   ; DISCO: 18 bytes distintos del cartucho, con bytes de mas o de menos (tras BICHO_GRANDE_EXPLOTA) | cuatro filas de bloque
	call PINTA_BLOQUE_EN_NOMBRES		;5d3f
	call MATA_A_TODOS		;5d42   ; y se lleva por delante a todo lo que hay en pantalla
	pop hl			;5d45
	pop hl			;5d46
	ld a,010h		;5d47
	ld (0e018h),a		;5d49
	ret			;5d4c
CHOQUE_CON_LO_QUE_SUELTA_LA_EPOCA:
	call L_4CFF		;5d4d   ; y por ultimo contra lo que suelta la epoca: bombas en la 1
	dec a			;5d50
	jr nz,CHOQUE_CON_LOS_MISILES_2		;5d51
	ld de,0e260h		;5d53
	ld hl,0e3ach		;5d56
	ld b,004h		;5d59   ; cuatro bombas
CHOQUE_CON_UNA_BOMBA:
	push bc			;5d5b   ; las cuatro bombas contra el disparo
	push hl			;5d5c
	push de			;5d5d
	call MIRA_SI_LA_FICHA_ESTA_VIVA		;5d5e
	jr nc,CHOQUE_BOMBA_SIGUIENTE		;5d61   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,000h		;5d63
	call CHOCAN		;5d65
	jr c,MISIL_TOCADO		;5d68
CHOQUE_BOMBA_SIGUIENTE:
	pop de			;5d6a   ; tres bytes por bomba
	inc de			;5d6b
	inc de			;5d6c
	inc de			;5d6d
	pop hl			;5d6e
	call SUMA_4_A_HL		;5d6f   ; cuatro bytes por sprite
	pop bc			;5d72   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	djnz CHOQUE_CON_UNA_BOMBA		;5d73   ; cuatro bombas
	jp CHOQUE_FIN		;5d75
CHOQUE_CON_LOS_MISILES_2:
	call L_4CFF		;5d78   ; y misiles de la 3 en adelante; en la 2 no hay nada de esto
	cp 003h		;5d7b
	jp c,CHOQUE_FIN		;5d7d
	ld de,0e2a0h		;5d80
	ld hl,0e3ach		;5d83
	ld b,004h		;5d86   ; cuatro misiles
CHOQUE_MISIL_BUCLE:
	push bc			;5d88   ; los cuatro misiles, uno a uno
	push hl			;5d89
	push de			;5d8a
	call MIRA_SI_LA_FICHA_ESTA_VIVA		;5d8b
	jr nc,CHOQUE_MISIL_SIGUIENTE		;5d8e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,000h		;5d90
	call CHOCAN		;5d92
	jr nc,CHOQUE_MISIL_SIGUIENTE		;5d95
MISIL_TOCADO:		; Quinientos puntos
	pop de			;5d97   ; un misil derribado deja explosion, como los aviones
	pop hl			;5d98
	pop bc			;5d99
	inc hl			;5d9a
	inc hl			;5d9b
	ld (hl),008h		;5d9c   ; tambien revientan con su explosion
	inc hl			;5d9e
	ld (hl),008h		;5d9f
	push hl			;5da1
	call L_4CFF		;5da2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5da5
	cp 005h		;5da6
	jr nz,MISIL_TOCADO_PUNTOS		;5da8
	ld (hl),00ah		;5daa
MISIL_TOCADO_PUNTOS:
	ld a,0c4h		;5dac
	ld (de),a			;5dae
	ld bc,00500h		;5daf   ; los enemigos de la epoca valen quinientos puntos
	call SUMA_PUNTOS		;5db2
	jr CHOQUE_FIN		;5db5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
CHOQUE_MISIL_SIGUIENTE:
	pop hl			;5db7   ; nueve por misil
	call SUMA_9_A_HL		;5db8   ; nueve bytes por misil
	ex de,hl			;5dbb
	pop hl			;5dbc
	call SUMA_4_A_HL		;5dbd
	pop bc			;5dc0
	djnz CHOQUE_MISIL_BUCLE		;5dc1
CHOQUE_FIN:
	exx			;5dc3
CHOQUE_DISPARO_SIGUIENTE:
	pop hl			;5dc4   ; el siguiente de los ocho disparos
	call SUMA_4_A_HL		;5dc5   ; cuatro bytes por ficha de disparo
	pop bc			;5dc8
	dec b			;5dc9
	jp nz,CHOQUES_DE_UN_DISPARO		;5dca
	ret			;5dcd
MATA_A_TODOS:		; Al morir el bicho grande se lleva por delante a todo lo que hay en pantalla
	ld de,0e2d0h		;5dce
	ld hl,0e38ch		;5dd1
	ld b,006h		;5dd4   ; seis fichas otra vez, como en 0x5C40
MATA_A_TODOS_BUCLE:
	push bc			;5dd6   ; los siete aviones se van todos a la vez
	push hl			;5dd7
	push de			;5dd8
	ld a,(de)			;5dd9
	and 0e0h		;5dda
	cp 080h		;5ddc
	jr nz,MATA_A_TODOS_SIGUIENTE		;5dde
	ld a,0c4h		;5de0   ; todos revientan a la vez, con la misma explosion
	ld (de),a			;5de2
	inc hl			;5de3
	inc hl			;5de4
	ld (hl),008h		;5de5   ; patron 8 y color 8: el primer paso de la explosion
	inc hl			;5de7
	ld (hl),008h		;5de8
	push hl			;5dea
	call L_4CFF		;5deb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5dee
	cp 005h		;5def
	jr nz,MATA_A_TODOS_SIGUIENTE		;5df1
	ld (hl),00ah		;5df3
MATA_A_TODOS_SIGUIENTE:
	pop hl			;5df5   ; el avion enemigo son diez bytes
	call SUMA_10_A_HL		;5df6   ; diez bytes por ficha
	ex de,hl			;5df9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;5dfa
	call SUMA_4_A_HL		;5dfb
	pop bc			;5dfe
	djnz MATA_A_TODOS_BUCLE		;5dff   ; tantas fichas como diga B
	ld hl,0e3a8h		;5e01   ; y los doce sprites de todo lo demas, fuera de la pantalla
	ld b,00ch		;5e04   ; doce sprites
APAGA_LOS_DEMAS_SPRITES:
	ld (hl),0d1h		;5e06
	call SUMA_4_A_HL		;5e08   ; cuatro bytes por atributo
	djnz APAGA_LOS_DEMAS_SPRITES		;5e0b
	ret			;5e0d
CHOQUE_CON_EL_PASAJERO:		; Recogerlo son quinientos puntos
	ld de,0e2ceh		;5e0e
	ld hl,0e3a8h		;5e11
	ld a,(de)			;5e14   ; sin pasajero en pantalla no hay choque que mirar
	or a			;5e15
	ret z			;5e16
	push hl			;5e17
	push de			;5e18
	ld bc,0545ch		;5e19   ; el avion siempre en 0x54, 0x5C: es lo unico que no se mueve
	ld e,(hl)			;5e1c
	inc hl			;5e1d
	ld d,(hl)			;5e1e
	ld a,003h		;5e1f
	call CHOCAN		;5e21   ; con el pasajero el margen es 3: se recoge con tocarlo de refilon
	pop de			;5e24
	pop hl			;5e25
	ret nc			;5e26
	xor a			;5e27
	ld (de),a			;5e28   ; el pasajero desaparece de la ficha
	ld (hl),0d1h		;5e29   ; y su sprite se va a Y=0xD1
	ld bc,00500h		;5e2b   ; y recoger al pasajero, otros quinientos
	call SUMA_PUNTOS		;5e2e
	ld a,(0e029h)		;5e31   ; y si el canal 2 lleva algo mas urgente, se recoge sin sonido
	or a			;5e34
	ld hl,0e02fh		;5e35
	jr z,PASAJERO_SONIDO		;5e38
	ld a,(hl)			;5e3a
	cp 008h		;5e3b
	ret c			;5e3d
PASAJERO_SONIDO:
	ld (hl),008h		;5e3e   ; la prioridad se sube a 8
	ld hl,07e6ah		;5e40
	ld (0e028h),hl		;5e43
	ret			;5e46
CHOQUE_DEL_JUGADOR:		; Mira si el avion del jugador toca algo
	ld hl,0e200h		;5e47   ; el avion del jugador contra el bicho grande
	ld a,(hl)			;5e4a
	and 0e0h		;5e4b
	cp 080h		;5e4d
	jp nz,CHOQUE_JUGADOR_FIN		;5e4f
	inc hl			;5e52
	ld d,(hl)			;5e53
	inc hl			;5e54
	ld e,(hl)			;5e55
	ld a,e			;5e56
	and 01fh		;5e57   ; la casilla del bicho, pasada a pixeles, con medio caracter de correccion
	rlca			;5e59   ; tres rotaciones: la columna por ocho
	rlca			;5e5a
	rlca			;5e5b
	add a,008h		;5e5c   ; y medio caracter mas para caer en el centro de la casilla
	ld b,a			;5e5e
	ld a,e			;5e5f
	rr d		;5e60
	rra			;5e62
	rr d		;5e63
	rra			;5e65
	and 0f8h		;5e66
	add a,008h		;5e68
	ld e,a			;5e6a
	ld d,b			;5e6b
	ld bc,0545ch		;5e6c   ; el avion siempre esta en el mismo sitio: 0x54 y 0x5C
	ld a,004h		;5e6f
	push hl			;5e71
	call CHOCAN		;5e72
	pop hl			;5e75   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp nc,CHOQUE_JUGADOR_FIN		;5e76
	dec hl			;5e79
	dec hl			;5e7a
	ld (hl),0c4h		;5e7b   ; los dos revientan
	ld hl,0e3d8h		;5e7d
	ld (hl),e			;5e80
	inc hl			;5e81
	ld (hl),d			;5e82
	inc hl			;5e83
	ld (hl),010h		;5e84   ; patron 0x10 y color 8: la explosion gorda
	inc hl			;5e86
	ld (hl),008h		;5e87
	push hl			;5e89
	call L_4CFF		;5e8a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5e8d
	cp 005h		;5e8e
	jr nz,CHOQUE_JUGADOR_SIGUIENTE		;5e90
	ld (hl),00ah		;5e92   ; en la epoca 5 la explosion va de amarillo
CHOQUE_JUGADOR_SIGUIENTE:
	inc hl			;5e94   ; el segundo sprite de la explosion del avion
	ld (hl),e			;5e95
	inc hl			;5e96
	ld a,d			;5e97
	add a,010h		;5e98   ; la segunda explosion, dieciseis pixeles a la derecha de la primera
	ld (hl),a			;5e9a
	inc hl			;5e9b
	ld (hl),014h		;5e9c
	inc hl			;5e9e
	ld (hl),008h		;5e9f
	push hl			;5ea1
	call L_4CFF		;5ea2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5ea5
	cp 005h		;5ea6
	jr nz,CHOQUE_JUGADOR_MUERE		;5ea8
	ld (hl),00ah		;5eaa
CHOQUE_JUGADOR_MUERE:
	call MATA_A_TODOS		;5eac   ; el jugador se lleva por delante todo lo que hay en pantalla
	ld hl,(0e201h)		;5eaf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld d,l			;5eb2
	ld e,h			;5eb3
	ld hl,068f6h		;5eb4   ; y el bicho se borra de la tabla de nombres
	ld c,004h		;5eb7   ; cuatro filas de bloque
	call PINTA_BLOQUE_EN_NOMBRES		;5eb9
	ld a,001h		;5ebc
	ld (0e052h),a		;5ebe   ; 0xE052 avisa de que la partida se ha acabado
	jp CHOQUE_MISIL_SIGUE		;5ec1
CHOQUE_JUGADOR_FIN:
	ret			;5ec4
CHOQUE_CON_LOS_AVIONES:		; El avion del jugador contra los siete aviones de la epoca
	ld de,0e2d0h		;5ec5
	ld hl,0e38ch		;5ec8
	ld b,006h		;5ecb   ; seis fichas de avion
CHOQUE_CON_UN_AVION:
	push hl			;5ecd
	push de			;5ece
	push bc			;5ecf
	ld a,(de)			;5ed0   ; solo chocan los aviones que estan volando
	and 0e0h		;5ed1
	cp 080h		;5ed3   ; y solo los aviones que estan volando
	jr nz,CHOQUE_AVION_SIGUE		;5ed5
	ld bc,0545ch		;5ed7
	ld e,(hl)			;5eda
	inc hl			;5edb
	ld d,(hl)			;5edc
	ld a,003h		;5edd   ; margen 3 tambien contra los aviones
	call CHOCAN		;5edf
	jr nc,CHOQUE_AVION_SIGUE		;5ee2
	pop bc			;5ee4
	pop de			;5ee5
	pop hl			;5ee6
	ld a,000h		;5ee7
	ld (de),a			;5ee9   ; el avion desaparece de su ficha
	ld a,0d1h		;5eea
	ld (hl),a			;5eec   ; y su sprite se va a Y=0xD1
	jp CHOQUE_MISIL_SIGUE		;5eed
CHOQUE_AVION_SIGUE:
	pop bc			;5ef0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | diez bytes por ficha de avion
	pop hl			;5ef1
	call SUMA_10_A_HL		;5ef2   ; diez bytes por ficha
	ex de,hl			;5ef5
	pop hl			;5ef6
	call SUMA_4_A_HL		;5ef7
	djnz CHOQUE_CON_UN_AVION		;5efa
	ret			;5efc
CHOQUE_CON_LOS_DISPAROS_ENEMIGOS:
	ld de,0e270h		;5efd
	ld hl,0e3bch		;5f00
	ld b,006h		;5f03   ; seis disparos enemigos
CHOQUE_CON_UN_DISPARO_ENEMIGO:
	push bc			;5f05   ; y ninguno con el estado a cero
	push hl			;5f06
	push de			;5f07
	ld a,(de)			;5f08
	or a			;5f09
	jr z,CHOQUE_DISPARO_ENEMIGO_SIGUIENTE		;5f0a
	ld e,(hl)			;5f0c
	inc hl			;5f0d
	ld d,(hl)			;5f0e
	ld bc,0545ch		;5f0f
	ld a,002h		;5f12   ; y margen 2 contra los disparos, que son mas pequenos
	call CHOCAN		;5f14
	jr c,CHOQUE_CON_UN_MISIL		;5f17   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
CHOQUE_DISPARO_ENEMIGO_SIGUIENTE:
	pop hl			;5f19   ; siete por disparo enemigo
	call SUMA_7_A_HL		;5f1a
	ex de,hl			;5f1d
	pop hl			;5f1e
	call SUMA_4_A_HL		;5f1f
	pop bc			;5f22
	djnz CHOQUE_CON_UN_DISPARO_ENEMIGO		;5f23   ; seis disparos
	ld de,0e260h		;5f25
	ld hl,0e3ach		;5f28
	ld b,004h		;5f2b   ; cuatro fichas de lo que suelta la epoca
CHOQUE_CON_EL_PASAJERO_2:
	push bc			;5f2d
	push hl			;5f2e
	push de			;5f2f
	ld a,(de)			;5f30   ; y lo mismo con lo que suelta la epoca
	and 0e0h		;5f31
	cp 080h		;5f33
	jr nz,CHOQUE_PASAJERO_2		;5f35
	ld e,(hl)			;5f37
	inc hl			;5f38
	ld d,(hl)			;5f39
	ld bc,0545ch		;5f3a   ; el avion siempre en 0x54, 0x5C
	ld a,002h		;5f3d
	call CHOCAN		;5f3f
	jr c,CHOQUE_CON_UN_MISIL		;5f42
CHOQUE_PASAJERO_2:
	pop de			;5f44   ; los tres bytes de la ficha del pasajero
	inc de			;5f45
	inc de			;5f46
	inc de			;5f47
	pop hl			;5f48   ; los cuatro bytes del sprite
	call SUMA_4_A_HL		;5f49
	pop bc			;5f4c
	djnz CHOQUE_CON_EL_PASAJERO_2		;5f4d   ; cuatro fichas
	ld de,0e2a0h		;5f4f
	ld hl,0e3ach		;5f52
	ld b,004h		;5f55   ; cuatro misiles
CHOQUE_PASAJERO_SIGUE:
	push bc			;5f57
	push hl			;5f58
	push de			;5f59
	ld a,(de)			;5f5a   ; solo los misiles que estan volando
	and 0e0h		;5f5b
	cp 080h		;5f5d
	jr nz,CHOQUE_CON_LOS_MISILES		;5f5f
	ld e,(hl)			;5f61
	inc hl			;5f62
	ld d,(hl)			;5f63
	ld bc,0545ch		;5f64   ; el avion, otra vez en su sitio de siempre
	ld a,002h		;5f67
	call CHOCAN		;5f69
	jr c,CHOQUE_CON_UN_MISIL		;5f6c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
CHOQUE_CON_LOS_MISILES:
	pop hl			;5f6e   ; nueve bytes por ficha de misil, cuatro por sprite
	call SUMA_9_A_HL		;5f6f
	ex de,hl			;5f72
	pop hl			;5f73
	call SUMA_4_A_HL		;5f74
	pop bc			;5f77
	djnz CHOQUE_PASAJERO_SIGUE		;5f78   ; cuatro misiles
	ret			;5f7a
CHOQUE_CON_UN_MISIL:
	pop de			;5f7b   ; los cuatro misiles contra el avion
	pop hl			;5f7c
	pop bc			;5f7d
	xor a			;5f7e
	ld (de),a			;5f7f   ; el misil desaparece de su ficha
	ld a,0d1h		;5f80
	ld (hl),a			;5f82
	ld a,008h		;5f83
	ld (0e382h),a		;5f85   ; patron 8: el primer paso de la explosion
CHOQUE_MISIL_SIGUE:
	ld hl,0e145h		;5f88   ; y al chocar con un misil, el avion se estrella
	ld (hl),0c4h		;5f8b   ; el estado 0xC0 arranca la explosion del avion
	ld hl,0e382h		;5f8d
	ld (hl),008h		;5f90
	inc hl			;5f92
	ld (hl),008h		;5f93
	push hl			;5f95
	call L_4CFF		;5f96   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;5f99
	cp 005h		;5f9a
	jr nz,MUERE_EL_JUGADOR		;5f9c
	ld (hl),00ah		;5f9e
MUERE_EL_JUGADOR:		; Sonido, explosion y el estado 0xC0
	ld hl,07de0h		;5fa0   ; el avion del jugador se estrella, y su sonido se lleva por delante a los demas
	ld (0e020h),hl		;5fa3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,07e29h		;5fa6
	ld (0e028h),hl		;5fa9
	ld hl,07d74h		;5fac   ; el sonido del choque, con prioridad 3
	ld (0e030h),hl		;5faf
	ld a,002h		;5fb2   ; los tres canales, con prioridad 2
	ld (0e027h),a		;5fb4
	ld (0e02fh),a		;5fb7
	ld (0e037h),a		;5fba
	ret			;5fbd
MIRA_SI_LA_FICHA_ESTA_VIVA:		; Devuelve carry y la posicion si la ficha de DE esta en juego
	ld a,(de)			;5fbe   ; una ficha vale si su estado es 0x80; si no, no hay choque que mirar
	and 0e0h		;5fbf
	cp 080h		;5fc1
	jr nz,FICHA_LIBRE		;5fc3
	ld c,(hl)			;5fc5   ; y de paso deja la posicion del sprite en DE
	inc hl			;5fc6
	ld b,(hl)			;5fc7
	exx			;5fc8
	push de			;5fc9
	exx			;5fca
	pop de			;5fcb
	scf			;5fcc   ; y con carry, la ficha esta viva
	ret			;5fcd
FICHA_LIBRE:
	or a			;5fce   ; y si no, carry a cero
	ret			;5fcf

; ----------------------------------------------------------------------
; DATOS correccion_del_disparo: Ocho rutinas, una por dibujo del disparo del
;   jugador. Destino del despachador de 0x5C2F (con 12 bytes distintos del
;   cartucho)
;   0x5fd0..0x5fe0  (16 bytes)
DATA_correccion_del_disparo:
	defb 0e4h,05fh,0e0h,05fh,0e5h,05fh,0eah,05fh,0f2h,05fh,0fah,05fh,0f5h,05fh,0edh,05fh	; 5fd0  ._._._._._._._._	DISCO: datos distintos del cartucho (datos correccion_del_disparo) (desde 0x5FD8, 8 bytes)

; ======================================================================
; CODIGO 0x5fe0..0x5fff  (31 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; DONDE CAE EL DISPARO DENTRO DE SU CASILLA. El disparo del jugador no es un sprite: es un caracter, y de sus ocho dibujos (0x54F1) cada uno lleva el punto en un sitio distinto de la casilla de 8x8. Antes de cruzarlo con nadie, 0x5C2F le suma la correccion que le toca: cero, tres o seis pixeles arriba y a la derecha. Sin esto los choques saldrian desviados hasta seis pixeles.
; ----------------------------------------------------------------------
PASO_ARRIBA_3:
	ld a,d			;5fe0   ; el dibujo 1 tiene el punto tres pixeles mas abajo
	add a,003h		;5fe1
	ld d,a			;5fe3
PASO_QUIETO:
	ret			;5fe4   ; el 2 lo tiene justo en la esquina, sin correccion
PASO_ARRIBA_6:
	ld a,d			;5fe5   ; el 3, seis pixeles
	add a,006h		;5fe6
	ld d,a			;5fe8
	ret			;5fe9
PASO_ARRIBA_6_DERECHA_3:
	call PASO_ARRIBA_6		;5fea
PASO_DERECHA_3:
	ld a,e			;5fed   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	add a,003h		;5fee
	ld e,a			;5ff0
	ret			;5ff1
PASO_ARRIBA_6_DERECHA_6:
	call PASO_ARRIBA_6		;5ff2
PASO_DERECHA_6:
	ld a,e			;5ff5
	add a,006h		;5ff6
	ld e,a			;5ff8
	ret			;5ff9
PASO_ARRIBA_3_DERECHA_6:
	call PASO_ARRIBA_3		;5ffa   ; y el 8, tres abajo y seis a la derecha
	jr PASO_DERECHA_6		;5ffd

; ----------------------------------------------------------------------
; DATOS ret_suelto: Un byte 0xC9 al que no llega nadie, entre el ultimo
;   movimiento de 0x600D del cartucho y la rutina de 0x6000
;   0x5fff..0x6000  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; 5fff

; ======================================================================
; CODIGO 0x6000..0x6049  (73 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL PASO DE LOS SIETE ACTORES. Recorre las siete fichas de 0xE2D0 y le da a cada una el paso de su comportamiento, que sale de la tabla de 0x605C del cartucho.
; ----------------------------------------------------------------------
PASO_DE_LOS_ACTORES_2:
	ld hl,0e2d0h		;6000   ; las siete fichas de 0xE2D0, una a una
	ld de,0e38ch		;6003
	ld b,007h		;6006   ; siete fichas de actor
PASO_DE_UN_ACTOR:
	push hl			;6008
	push de			;6009
	push bc			;600a
	ld a,(hl)			;600b   ; el estado va en los tres bits de arriba: 0 la ficha esta libre
	and 0e0h		;600c
	jp z,ACTOR_SIGUIENTE		;600e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 080h		;6011   ; 0x80 es el actor volando, y ahi se va derecho al despachador
	jr z,$+70		;6013
	cp 0c0h		;6015   ; 0xC0 es el actor reventando: se le acaba la cuenta y desaparece
	jr z,ACTOR_MIRA_TIEMPO		;6017
	ld a,(hl)			;6019
	and 007h		;601a   ; los tres bits bajos son la cuenta de la explosion
	jr z,ACTOR_ARRANCA		;601c
	jr ACTOR_BAJA_TIEMPO		;601e
ACTOR_ARRANCA:
	xor a			;6020   ; se acabo: la ficha queda libre y el sprite se manda a Y=0xD1, fuera
	ld (hl),a			;6021
	ld a,0d1h		;6022
	ld (de),a			;6024
	ld hl,0e120h		;6025
	call L_4038		;6028   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,ACTOR_CUENTA		;602b
	inc hl			;602d
	inc hl			;602e
ACTOR_CUENTA:
	ld a,(hl)			;602f   ; uno menos de los que faltan por derribar en la fase
	or a			;6030
	jr z,ACTOR_BAJA_CUENTA		;6031
	dec (hl)			;6033
ACTOR_BAJA_CUENTA:
	inc hl			;6034   ; y uno menos de los que hay en pantalla ahora mismo
	dec (hl)			;6035
	jr $+48		;6036
ACTOR_MIRA_TIEMPO:
	ld a,(hl)			;6038
	and 007h		;6039   ; los tres bits bajos son la cuenta
	jr z,ACTOR_REARMA		;603b
ACTOR_BAJA_TIEMPO:
	dec (hl)			;603d
	jr $+40		;603e
ACTOR_REARMA:
	ld (hl),0a4h		;6040   ; estado 0xA4: vuelve a la vida con la cuenta puesta
	inc de			;6042
	inc de			;6043
	ld a,00ch		;6044   ; patron 0x0C: el primer dibujo del actor
	ld (de),a			;6046
	jr $+31		;6047

; ----------------------------------------------------------------------
; DATOS tabla_605c: Ocho rutinas, destino del despachador de 0x6070 del
;   cartucho (con sus punteros recolocados)
;   0x6049..0x6059  (16 bytes)
DATA_tabla_605c:
	defb 074h,060h,0b2h,060h,0e5h,060h,019h,061h,073h,061h,09fh,061h,0deh,061h,089h,062h	; 6049  t`.`.`.asa.a.a.b

; ======================================================================
; CODIGO 0x6059..0x62cf  (630 bytes)
; ======================================================================


ACTOR_DESPACHA:
	inc hl			;6059   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | el byte 1 de la ficha dice cual de los ocho comportamientos le toca
	ld a,(hl)			;605a
	ld b,h			;605b
	ld c,l			;605c
	ld hl,06049h		;605d   ; ocho comportamientos, y cada ficha lleva el suyo
	call LEE_PALABRA_DE_TABLA		;6060
	call SALTA_A_HL		;6063
ACTOR_SIGUIENTE:
	pop bc			;6066
	pop de			;6067
	pop hl			;6068
	call SIGUIENTE_SPRITE		;6069   ; cada ficha son 16 bytes, y su sprite cuatro
	call SUMA_10_A_HL		;606c   ; diez bytes por ficha
	dec b			;606f
	jp nz,PASO_DE_UN_ACTOR		;6070
	ret			;6073

; ----------------------------------------------------------------------
; LOS OCHO COMPORTAMIENTOS. Cada actor lleva en su ficha cual de estos ocho le toca; todos acaban llamando al mismo movedor, lo que cambia es como eligen la direccion y cada cuanto la cambian.
; ----------------------------------------------------------------------
COMPORTAMIENTO_1:		; Cambia de rumbo al azar cuando se le acaba la cuenta
	ld h,b			;6074   ; COMPORTAMIENTO 1: el byte 2 es la cuenta atras hasta el siguiente giro
	ld l,c			;6075
	inc hl			;6076
	dec (hl)			;6077   ; y mientras no llegue a cero, no gira
	jr nz,COMPORTAMIENTO_1_MUEVE		;6078
	dec hl			;607a
	dec hl			;607b
	ld a,(hl)			;607c   ; el estado guarda en su bit 0 hacia que lado gira este bicho
	ld b,a			;607d
	push hl			;607e
	inc hl			;607f
	inc hl			;6080
	inc hl			;6081
	rrca			;6082
	jr nc,COMPORTAMIENTO_1_RUMBO		;6083
	inc (hl)			;6085   ; con el bit puesto sube dos y baja uno, o sea gira un octavo a la derecha
	inc (hl)			;6086
COMPORTAMIENTO_1_RUMBO:
	dec (hl)			;6087   ; y sin el bit, baja uno: gira un octavo a la izquierda
	ld a,(hl)			;6088
	and 007h		;6089   ; ocho rumbos: los tres bits de abajo
	ld c,a			;608b
	ld (hl),a			;608c
	dec hl			;608d
	push af			;608e
	ld a,r		;608f   ; la cuenta nueva sale del registro R: entre 8 y 23 fotogramas
	and 00fh		;6091   ; los cuatro bits bajos del R: dieciseis valores
	add a,008h		;6093
	ld (hl),a			;6095
	pop af			;6096
	inc de			;6097
	inc de			;6098
	rlca			;6099   ; el patron del sprite es la direccion por cuatro, mas 0x20
	rlca			;609a
	add a,020h		;609b
	ld (de),a			;609d
	dec de			;609e
	dec de			;609f
	call ACTOR_ATACA		;60a0
	pop hl			;60a3
	ld (hl),b			;60a4
	inc hl			;60a5
	inc hl			;60a6
COMPORTAMIENTO_1_MUEVE:
	inc hl			;60a7
	ld c,(hl)			;60a8
	dec hl			;60a9
	dec hl			;60aa
	dec hl			;60ab
	ld b,001h		;60ac   ; este vuela de uno en uno
	call MUEVE_SPRITE		;60ae
	ret			;60b1
COMPORTAMIENTO_2:		; Apunta al centro de la pantalla cada vez que se le acaba la cuenta
	ld h,b			;60b2   ; este apunta al centro cada vez que se le acaba la cuenta
	ld l,c			;60b3
	push hl			;60b4
	inc hl			;60b5
	dec (hl)			;60b6   ; COMPORTAMIENTO 2: la cuenta no se recarga, asi que da la vuelta sola
	jr nz,COMPORTAMIENTO_2_MUEVE		;60b7
	dec hl			;60b9
	dec hl			;60ba
	ld b,(hl)			;60bb
	call DIRECCION_AL_CENTRO		;60bc   ; al llegar a cero vuelve a apuntar al centro, que es donde esta el avion
	ld c,a			;60bf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call ACTOR_ATACA		;60c0
	ld (hl),b			;60c3
	inc hl			;60c4
	inc hl			;60c5
COMPORTAMIENTO_2_MUEVE:
	pop hl			;60c6
COMPORTAMIENTO_2_PASO:
	dec hl			;60c7
	inc de			;60c8
	inc de			;60c9
	ld a,(de)			;60ca   ; la direccion se saca del propio patron del sprite, al reves de antes
	dec de			;60cb
	dec de			;60cc
	sub 020h		;60cd
	rrca			;60cf   ; dos rotaciones y tres bits: el camino contrario al de 0x6099
	rrca			;60d0
	and 007h		;60d1
	ld c,a			;60d3
	push hl			;60d4
	call L_4CFF		;60d5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;60d8
	cp 004h		;60d9   ; de la epoca 4 en adelante estos vuelan del doble de deprisa
	ld b,001h		;60db
	jr c,COMPORTAMIENTO_2_LANZA		;60dd
	ld b,002h		;60df
COMPORTAMIENTO_2_LANZA:
	call MUEVE_SPRITE		;60e1
	ret			;60e4
COMPORTAMIENTO_3:		; Espera, apunta al centro y dispara
	ld h,b			;60e5
	ld l,c			;60e6
	inc hl			;60e7
	ld a,(hl)			;60e8   ; COMPORTAMIENTO 3: la cuenta es con signo. Negativa quiere decir girando
	or a			;60e9
	jr z,COMPORTAMIENTO_3_APUNTA		;60ea
	inc (hl)			;60ec   ; subiendo hacia cero: ocho fotogramas de giro
	jr z,COMPORTAMIENTO_3_APUNTA		;60ed
	bit 7,(hl)		;60ef
	jr nz,COMPORTAMIENTO_4_ESPERA		;60f1
	dec (hl)			;60f3   ; y en positivo baja de uno en uno hasta que toca volver a apuntar
	dec (hl)			;60f4
	jr COMPORTAMIENTO_3_SIGUE		;60f5
COMPORTAMIENTO_3_APUNTA:
	call DIRECCION_AL_CENTRO		;60f7   ; apunta al centro y mira si ya vuela hacia alli
	inc hl			;60fa
	cp (hl)			;60fb   ; si ya apunta al centro, dispara
	jr nz,COMPORTAMIENTO_4_GIRA		;60fc
	push hl			;60fe
	inc hl			;60ff
	ld bc,001ffh		;6100   ; el disparo sale con la cuenta puesta a 0xFF
	call PON_DISPARO_ENEMIGO		;6103   ; y este dispara al llegar
	pop hl			;6106
	dec hl			;6107
	ld (hl),07eh		;6108   ; ha disparado: 126 fotogramas hasta la proxima vez
	inc hl			;610a
	ld c,(hl)			;610b
	dec hl			;610c
	dec hl			;610d
	dec hl			;610e
	ld b,(hl)			;610f
	call ACTOR_ATACA		;6110
	ld (hl),b			;6113   ; DISCO: al gancho en vez de `ld (hl),b`
	ret			;6114
COMPORTAMIENTO_3_SIGUE:
	dec hl			;6115
	jp COMPORTAMIENTO_2_PASO		;6116
COMPORTAMIENTO_4:
	ld h,b			;6119   ; la misma maquina que el 3, pero dispara mucho mas
	ld l,c			;611a
	inc hl			;611b
	ld a,(hl)			;611c   ; COMPORTAMIENTO 4: la misma maquina que el 3, pero dispara mucho mas
	or a			;611d
	jr z,COMPORTAMIENTO_4_APUNTA		;611e
	inc (hl)			;6120
	jr z,COMPORTAMIENTO_4_APUNTA		;6121
	bit 7,(hl)		;6123
	jr nz,COMPORTAMIENTO_4_ESPERA		;6125
	dec (hl)			;6127   ; dos bajadas por vuelta: el giro va al doble
	dec (hl)			;6128
	jr COMPORTAMIENTO_3_SIGUE		;6129
COMPORTAMIENTO_4_ESPERA:
	inc hl			;612b
	ld a,(hl)			;612c
	jr COMPORTAMIENTO_4_MUEVE		;612d
COMPORTAMIENTO_4_APUNTA:
	call DIRECCION_AL_CENTRO		;612f
	inc hl			;6132
	cp (hl)			;6133
	jr z,COMPORTAMIENTO_4_DISPARA		;6134
COMPORTAMIENTO_4_GIRA:
	dec hl			;6136
	ld (hl),0f8h		;6137   ; todavia no mira al centro: gira un octavo y se toma ocho fotogramas
	inc hl			;6139
	ld a,(hl)			;613a
	inc a			;613b
	and 007h		;613c   ; ocho rumbos: los tres bits de abajo
	ld (hl),a			;613e
COMPORTAMIENTO_4_MUEVE:
	dec hl			;613f   ; mientras gira sigue avanzando, de dos en dos
	dec hl			;6140
	dec hl			;6141
	ld c,a			;6142
	ld b,002h		;6143   ; mientras gira sigue avanzando, y de dos en dos
	call MUEVE_SPRITE		;6145
	dec de			;6148
	dec de			;6149
	ld a,c			;614a
	rlca			;614b   ; el patron del sprite es el rumbo por cuatro, mas 0x20
	rlca			;614c
	add a,020h		;614d
	ld (de),a			;614f
	ret			;6150
COMPORTAMIENTO_4_DISPARA:
	push hl			;6151
	inc hl			;6152
	ld bc,001ffh		;6153   ; el disparo sale con la cuenta puesta a 0xFF
	call PON_DISPARO_ENEMIGO		;6156
	pop hl			;6159   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec hl			;615a
	ld (hl),035h		;615b   ; 53 fotogramas de descanso entre disparo y disparo
	push hl			;615d
	call L_4CFF		;615e
	pop hl			;6161
	cp 004h		;6162   ; y en la epoca 4, solo 32
	jr nz,COMPORTAMIENTO_4_FIN		;6164
	ld (hl),020h		;6166
COMPORTAMIENTO_4_FIN:
	inc hl			;6168   ; el sprite se pone despues de disparar, no antes
	ld c,(hl)			;6169
	dec hl			;616a
	dec hl			;616b
	dec hl			;616c
	ld b,(hl)			;616d
	call ACTOR_ATACA		;616e
	ld (hl),b			;6171
	ret			;6172
COMPORTAMIENTO_5:
	ld h,b			;6173
	ld l,c			;6174
	dec hl			;6175
	push hl			;6176
	ld b,(hl)			;6177
	inc hl			;6178
	inc hl			;6179
	dec (hl)			;617a   ; COMPORTAMIENTO 5: cada cinco fotogramas repasa lo que tenga pendiente
	jr nz,COMPORTAMIENTO_5_MUEVE		;617b
	ld (hl),005h		;617d   ; y la cuenta vuelve a cinco
	dec hl			;617f
	dec hl			;6180
	ld b,(hl)			;6181
	ld c,002h		;6182   ; la direccion 2 es hacia la derecha y la 6 hacia la izquierda
	bit 0,b		;6184
	jr z,COMPORTAMIENTO_5_PASO		;6186
	ld c,006h		;6188
COMPORTAMIENTO_5_PASO:
	call ACTOR_ATACA		;618a
	ld (hl),b			;618d
COMPORTAMIENTO_5_MUEVE:
	ld c,001h		;618e   ; este solo se mueve en horizontal, un pixel por fotograma
	bit 0,b		;6190
	jr nz,COMPORTAMIENTO_5_FIN		;6192
	ld c,0ffh		;6194   ; y hacia la izquierda, un pixel al reves
COMPORTAMIENTO_5_FIN:
	inc de			;6196   ; este solo toca la X: es el que va en horizontal
	ld a,(de)			;6197
	add a,c			;6198
	ld (de),a			;6199
	pop hl			;619a
	call APAGA_SI_SE_SALE		;619b
	ret			;619e
COMPORTAMIENTO_6:
	ld h,b			;619f   ; este repasa cada cinco fotogramas, como el 5
	ld l,c			;61a0
	dec hl			;61a1
	push hl			;61a2
	ld b,(hl)			;61a3
	inc hl			;61a4
	inc hl			;61a5
	dec (hl)			;61a6   ; COMPORTAMIENTO 6: igual de cinco en cinco, pero este va en onda
	jr nz,COMPORTAMIENTO_6_MUEVE		;61a7
	ld (hl),005h		;61a9   ; y la cuenta vuelve a cinco
	dec hl			;61ab
	dec hl			;61ac
	ld b,(hl)			;61ad
	ld c,002h		;61ae   ; la direccion 2 es a la derecha y la 6 a la izquierda
	bit 0,b		;61b0
	jr z,COMPORTAMIENTO_6_PASO		;61b2
	ld c,006h		;61b4
COMPORTAMIENTO_6_PASO:
	call ACTOR_ATACA		;61b6
	ld (hl),b			;61b9
	inc hl			;61ba
	inc hl			;61bb
COMPORTAMIENTO_6_MUEVE:
	inc hl			;61bc
	ld a,(hl)			;61bd   ; el byte 3 es el paso de la onda, de 0 a 63
	inc a			;61be
	and 03fh		;61bf   ; los seis bits bajos: 64 pasos de onda
	ld (hl),a			;61c1
	ld hl,0630fh		;61c2   ; y la onda esta tabulada: 64 parejas de (cuanto baja, cuanto avanza)
	rlca			;61c5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | dos bytes por paso
	call L_4010		;61c6
	ex de,hl			;61c9
	ld a,(de)			;61ca
	add a,(hl)			;61cb
	ld (hl),a			;61cc
	inc hl			;61cd
	inc de			;61ce
	ld a,(de)			;61cf
	bit 0,b		;61d0   ; el bit 0 del estado dice si la onda avanza a la derecha o a la izquierda
	jr nz,COMPORTAMIENTO_6_FIN		;61d2
	neg		;61d4   ; el `neg` da la vuelta al paso
COMPORTAMIENTO_6_FIN:
	add a,(hl)			;61d6   ; y este suma la Y de la onda
	ld (hl),a			;61d7
	ex de,hl			;61d8
	pop hl			;61d9
	call APAGA_SI_SE_SALE		;61da
	ret			;61dd
COMPORTAMIENTO_7:
	ld h,b			;61de
	ld l,c			;61df
	dec hl			;61e0
	push hl			;61e1
	ld b,(hl)			;61e2
	inc hl			;61e3
	inc hl			;61e4
	ld c,(hl)			;61e5   ; el byte 2 guarda por donde entro: eso decide la forma del recorrido
	inc hl			;61e6
	dec (hl)			;61e7   ; COMPORTAMIENTO 7: el byte 4 es la cuenta, y se recarga con 32
	jp nz,COMPORTAMIENTO_7_RUMBO		;61e8
	ld (hl),020h		;61eb   ; treinta y dos fotogramas por tramo
	inc hl			;61ed
	inc (hl)			;61ee   ; y el byte 4 va contando los tramos
	ld a,(hl)			;61ef
	dec hl			;61f0
	cp 002h		;61f1   ; en el tramo 2 el helicoptero se pone de perfil
	jr nz,COMPORTAMIENTO_7_PASO		;61f3
	ld (hl),0ffh		;61f5
	ex de,hl			;61f7
	inc hl			;61f8
	inc hl			;61f9
	ld a,028h		;61fa   ; 0x28 y 0x24 son los dos dibujos del helicoptero, mirando a cada lado
	bit 2,c		;61fc   ; y mirando a un lado o a otro segun el bit 2
	jr z,COMPORTAMIENTO_7_GIRA		;61fe
	ld a,024h		;6200
	jr COMPORTAMIENTO_7_GIRA		;6202
COMPORTAMIENTO_7_PASO:
	bit 1,c		;6204   ; fuera del tramo 2 manda el bit 1
	jr nz,COMPORTAMIENTO_7_CUENTA		;6206
	ld (hl),0ffh		;6208
	ex de,hl			;620a
	inc hl			;620b
	inc hl			;620c
	ld a,028h		;620d   ; los dos dibujos de perfil, otra vez
	bit 0,c		;620f
	jr z,COMPORTAMIENTO_7_GIRA		;6211
	ld a,024h		;6213
COMPORTAMIENTO_7_GIRA:
	ld (hl),a			;6215
	dec hl			;6216
	dec hl			;6217
	ex de,hl			;6218
	pop hl			;6219
	res 0,c		;621a   ; la bandera de disparar se apaga aqui, no en ACTOR_ATACA
	call ACTOR_ATACA		;621c
	ld (hl),b			;621f
	ret			;6220
COMPORTAMIENTO_7_CUENTA:
	ex de,hl			;6221   ; con el bit 1 puesto se queda de frente, con el dibujo 0x20
	inc hl			;6222
	inc hl			;6223
	ld a,020h		;6224
	jr COMPORTAMIENTO_7_GIRA		;6226
COMPORTAMIENTO_7_RUMBO:
	inc hl			;6228   ; el tramo que toca decide si se mueve en Y o en X y hacia donde
	ld a,(hl)			;6229
	ld b,a			;622a
	ex de,hl			;622b
	or a			;622c
	jr nz,COMPORTAMIENTO_7_MIRA		;622d
	ld a,c			;622f
	cp 002h		;6230
	jr nc,COMPORTAMIENTO_7_MENOS		;6232
COMPORTAMIENTO_7_SIGUE:
	ld a,0ffh		;6234   ; el 0xFF es -1: hacia atras
	jr COMPORTAMIENTO_7_PASO2		;6236
COMPORTAMIENTO_7_MIRA:
	dec a			;6238   ; en el tramo 1 hay cuatro entradas que siguen derechas
	jr nz,COMPORTAMIENTO_7_AJUSTA		;6239
	ld a,c			;623b   ; con el tramo 1, cuatro de las ocho entradas siguen derechas
	cp 003h		;623c
	jr z,COMPORTAMIENTO_7_SIGUE		;623e
	cp 007h		;6240
	jr z,COMPORTAMIENTO_7_SIGUE		;6242
	cp 006h		;6244
	jr z,COMPORTAMIENTO_7_MAS		;6246
	cp 002h		;6248
	jr nz,COMPORTAMIENTO_7_MENOS		;624a
COMPORTAMIENTO_7_MAS:
	ld a,001h		;624c   ; y el 1 es hacia adelante
	jr COMPORTAMIENTO_7_PASO2		;624e
COMPORTAMIENTO_7_MENOS:
	inc hl			;6250   ; las entradas 4 y 5 se van al tope
	cp 004h		;6251
	jr z,COMPORTAMIENTO_7_FIN		;6253
	cp 005h		;6255
	jr z,COMPORTAMIENTO_7_FIN		;6257
	dec hl			;6259
COMPORTAMIENTO_7_AJUSTA:
	inc hl			;625a   ; y las demas ajustan la X
	ld a,b			;625b
	or a			;625c
	jr nz,COMPORTAMIENTO_7_PON		;625d
	ld a,c			;625f
	cp 006h		;6260
	jr c,COMPORTAMIENTO_7_FIN		;6262
COMPORTAMIENTO_7_TOPE:
	ld a,0ffh		;6264
	jr COMPORTAMIENTO_7_MUEVE		;6266
COMPORTAMIENTO_7_PON:
	dec a			;6268   ; en el tramo 1 hay dos entradas que se paran en el tope
	jr nz,COMPORTAMIENTO_7_SONIDO		;6269
	ld a,c			;626b
	or a			;626c
	jr z,COMPORTAMIENTO_7_TOPE		;626d
	cp 004h		;626f
	jr z,COMPORTAMIENTO_7_TOPE		;6271
	jr COMPORTAMIENTO_7_FIN		;6273
COMPORTAMIENTO_7_SONIDO:
	ld a,c			;6275
	cp 006h		;6276
	jr c,COMPORTAMIENTO_7_TOPE		;6278
COMPORTAMIENTO_7_FIN:
	ld a,001h		;627a   ; un pixel por fotograma
COMPORTAMIENTO_7_MUEVE:
	add a,(hl)			;627c   ; los tramos pares corren la X
	ld (hl),a			;627d
	jr COMPORTAMIENTO_7_SALIDA		;627e
COMPORTAMIENTO_7_PASO2:
	add a,(hl)			;6280   ; y los impares la Y
	ld (hl),a			;6281
	inc hl			;6282
COMPORTAMIENTO_7_SALIDA:
	ex de,hl			;6283
	pop hl			;6284
	call APAGA_SI_SE_SALE		;6285
	ret			;6288
COMPORTAMIENTO_8:
	ld h,b			;6289
	ld l,c			;628a
	push hl			;628b
	inc hl			;628c   ; COMPORTAMIENTO 8: el que vuela con una trayectoria tabulada
	dec (hl)			;628d
	jr nz,COMPORTAMIENTO_8_MUEVE		;628e
	inc hl			;6290
	ld a,(hl)			;6291   ; el byte 3 es el paso, de 0 a 15, y sube uno cada vez
	inc (hl)			;6292
	and 00fh		;6293   ; los cuatro bits bajos: dieciseis pasos
	rlca			;6295   ; dos bytes por entrada
	push hl			;6296
	ld hl,062cfh		;6297   ; una de las dos tablas de giro, a cara o cruz con el registro R
	push af			;629a
	ld a,r		;629b
	rrca			;629d
	jr c,COMPORTAMIENTO_8_PASO		;629e
	ld hl,062efh		;62a0
COMPORTAMIENTO_8_PASO:
	pop af			;62a3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_4010		;62a4   ; cada entrada son dos bytes: cuanto dura el tramo y hacia donde gira
	ld b,(hl)			;62a7
	inc hl			;62a8
	ld c,(hl)			;62a9
	pop hl			;62aa
	dec hl			;62ab
	ld (hl),b			;62ac   ; el primero recarga la cuenta
	inc hl			;62ad
	inc hl			;62ae
	ld a,(hl)			;62af   ; y el segundo se le suma a la direccion: +1 o -1, o sea un octavo
	add a,c			;62b0
	and 007h		;62b1   ; ocho rumbos: los tres bits de abajo
	ld (hl),a			;62b3
	inc de			;62b4
	inc de			;62b5
	rlca			;62b6   ; el patron es el rumbo por cuatro, mas 0x20
	rlca			;62b7
	add a,020h		;62b8
	ld (de),a			;62ba
	dec de			;62bb
	dec de			;62bc
	jr COMPORTAMIENTO_8_FIN		;62bd
COMPORTAMIENTO_8_MUEVE:
	inc hl			;62bf
	inc hl			;62c0
COMPORTAMIENTO_8_FIN:
	ld c,(hl)			;62c1   ; la direccion esta en el byte 4, no en el 3 como en los demas
	pop hl			;62c2
	dec hl			;62c3
	ld b,(hl)			;62c4
	call ACTOR_ATACA		;62c5
	ld (hl),b			;62c8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,001h		;62c9   ; este vuela de uno en uno
	call MUEVE_SPRITE		;62cb
	ret			;62ce

; ----------------------------------------------------------------------
; DATOS giro_corto_del_comportamiento_8: Las dieciseis paradas de la
;   trayectoria corta del comportamiento 8 (0x6297). Cada pareja es (cuantos
;   fotogramas dura el tramo, hacia donde gira al acabarlo: 0x01 un octavo a
;   la derecha, 0xFF un octavo a la izquierda). Los giros suman +8, o sea una
;   vuelta entera, y las duraciones 216 fotogramas
;   0x62cf..0x62ef  (32 bytes)
DATA_giro_corto_del_comportamiento_8:
	defb 010h,001h	; 62cf
	defb 010h,001h	; 62d1
	defb 008h,0ffh	; 62d3
	defb 008h,0ffh	; 62d5
	defb 010h,0ffh	; 62d7
	defb 008h,0ffh	; 62d9
	defb 010h,001h	; 62db
	defb 010h,001h	; 62dd
	defb 010h,001h	; 62df
	defb 010h,001h	; 62e1
	defb 008h,001h	; 62e3
	defb 010h,001h	; 62e5
	defb 008h,001h	; 62e7
	defb 010h,001h	; 62e9
	defb 008h,001h	; 62eb
	defb 018h,001h	; 62ed

; ----------------------------------------------------------------------
; DATOS giro_largo_del_comportamiento_8: La otra trayectoria del
;   comportamiento 8 (0x62A0), con el mismo formato. Esta es mas abierta:
;   tramos de hasta 64 fotogramas, 424 en total, y los giros suman -6, asi que
;   no llega a cerrar la vuelta. El registro R decide a cara o cruz cual de
;   las dos le toca a cada actor
;   0x62ef..0x630f  (32 bytes)
DATA_giro_largo_del_comportamiento_8:
	defb 020h,001h	; 62ef
	defb 020h,001h	; 62f1
	defb 020h,0ffh	; 62f3
	defb 010h,0ffh	; 62f5
	defb 020h,001h	; 62f7
	defb 020h,0ffh	; 62f9
	defb 008h,0ffh	; 62fb
	defb 040h,0ffh	; 62fd
	defb 010h,0ffh	; 62ff
	defb 010h,0ffh	; 6301
	defb 020h,001h	; 6303
	defb 010h,0ffh	; 6305
	defb 020h,0ffh	; 6307
	defb 020h,0ffh	; 6309
	defb 010h,001h	; 630b
	defb 010h,0ffh	; 630d

; ----------------------------------------------------------------------
; DATOS onda_del_comportamiento_6: Los sesenta y cuatro pasos de la onda del
;   comportamiento 6 (0x61C2). Cada pareja es (cuanto se le suma a la Y,
;   cuanto a la X). Los 32 primeros pasos bajan 51 pixeles y los 32 siguientes
;   son su espejo exacto, asi que suben los mismos 51: la suma de las Y es
;   cero y el bicho vuelve a la altura de salida. Las X suman 106 pixeles por
;   vuelta, y el bit 0 del estado decide si se avanza a la derecha o a la
;   izquierda
;   0x630f..0x638f  (128 bytes)
DATA_onda_del_comportamiento_6:
	defb 001h,002h	; 630f
	defb 001h,002h	; 6311
	defb 002h,002h	; 6313
	defb 002h,002h	; 6315
	defb 002h,003h	; 6317
	defb 002h,001h	; 6319
	defb 003h,002h	; 631b
	defb 002h,002h	; 631d
	defb 002h,001h	; 631f
	defb 001h,001h	; 6321
	defb 002h,001h	; 6323
	defb 002h,001h	; 6325
	defb 002h,001h	; 6327
	defb 002h,001h	; 6329
	defb 003h,002h	; 632b
	defb 002h,002h	; 632d
	defb 001h,001h	; 632f
	defb 002h,001h	; 6331
	defb 001h,001h	; 6333
	defb 002h,003h	; 6335
	defb 002h,002h	; 6337
	defb 002h,002h	; 6339
	defb 002h,001h	; 633b
	defb 002h,002h	; 633d
	defb 001h,002h	; 633f
	defb 001h,002h	; 6341
	defb 001h,001h	; 6343
	defb 001h,002h	; 6345
	defb 001h,002h	; 6347
	defb 001h,002h	; 6349
	defb 000h,001h	; 634b
	defb 000h,002h	; 634d
	defb 0ffh,002h	; 634f
	defb 0ffh,002h	; 6351
	defb 0feh,002h	; 6353
	defb 0feh,002h	; 6355
	defb 0feh,003h	; 6357
	defb 0feh,001h	; 6359
	defb 0fdh,002h	; 635b
	defb 0feh,002h	; 635d
	defb 0feh,001h	; 635f
	defb 0ffh,001h	; 6361
	defb 0feh,001h	; 6363
	defb 0feh,001h	; 6365
	defb 0feh,001h	; 6367
	defb 0feh,001h	; 6369
	defb 0fdh,002h	; 636b
	defb 0feh,002h	; 636d
	defb 0ffh,001h	; 636f
	defb 0feh,001h	; 6371
	defb 0ffh,001h	; 6373
	defb 0feh,003h	; 6375
	defb 0feh,002h	; 6377
	defb 0feh,002h	; 6379
	defb 0feh,001h	; 637b
	defb 0feh,002h	; 637d
	defb 0ffh,002h	; 637f
	defb 0ffh,002h	; 6381
	defb 0ffh,001h	; 6383
	defb 0ffh,002h	; 6385
	defb 0ffh,002h	; 6387
	defb 0ffh,002h	; 6389
	defb 000h,001h	; 638b
	defb 000h,002h	; 638d

; ======================================================================
; CODIGO 0x638f..0x6684  (757 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LO QUE EL ACTOR HACE ADEMAS DE VOLAR. Todos los comportamientos llaman aqui justo al cambiar de rumbo. El estado del actor lleva dos banderas: con el bit 1 le dispara al avion del jugador, y con el bit 3 suelta un misil que sale volando hacia el centro. Las dos se apagan en cuanto se usan, asi que cada bandera vale para una sola vez.
; ----------------------------------------------------------------------
ACTOR_ATACA:		; Lo que el actor hace ademas de volar. Los bits 1 y 3 de su estado: el 1 le dispara al avion, el 3 suelta un misil. Se apagan al usarlos
	ld a,b			;638f
	and 00eh		;6390   ; sin ninguna de las dos banderas puestas, no hay nada que hacer
	ret z			;6392
	bit 1,a		;6393
	jp nz,ACTOR_DISPARA		;6395
	bit 3,a		;6398
	ret z			;639a
	res 3,b		;639b   ; la bandera se apaga: cada misil pide que se la vuelvan a poner
	push hl			;639d
	push de			;639e
	push bc			;639f
	ld hl,0e2a0h		;63a0   ; hasta cuatro misiles a la vez, de nueve bytes cada uno
	ld de,0e3ach		;63a3
	ld b,004h		;63a6
MISIL_BUSCA_FICHA:
	ld a,(hl)			;63a8   ; hasta cuatro misiles; si estan los cuatro fuera, no sale ninguno
	or a			;63a9
	jr z,MISIL_PON		;63aa
	call SIGUIENTE_SPRITE		;63ac
	call SUMA_9_A_HL		;63af   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | nueve bytes por ficha de misil
	djnz MISIL_BUSCA_FICHA		;63b2   ; cuatro fichas
	pop bc			;63b4
	pop de			;63b5
	pop hl			;63b6
	ret			;63b7
MISIL_PON:		; Monta la ficha del misil en 0xE2A0 y su sprite
	ld (hl),083h		;63b8   ; estado 0x83: el misil nace volando
	inc hl			;63ba
	ld (hl),000h		;63bb
	inc hl			;63bd
	ld (hl),c			;63be
	pop bc			;63bf
	pop hl			;63c0
	push hl			;63c1
	ld a,(hl)			;63c2   ; el misil sale exactamente de donde esta el actor
	ld (de),a			;63c3
	inc de			;63c4
	inc hl			;63c5
	ld a,(hl)			;63c6
	ld (de),a			;63c7
	inc de			;63c8
	ld a,c			;63c9
	rlca			;63ca
	rlca			;63cb
	add a,040h		;63cc   ; el patron del misil es su direccion por cuatro, mas 0x40
	ld (de),a			;63ce
	inc de			;63cf
	push hl			;63d0
	call L_4CFF		;63d1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;63d4
	cp 005h		;63d5   ; en la epoca 5 el misil se pinta de otro color
	ld a,001h		;63d7
	jr nz,MISIL_COLOR		;63d9
	ld a,00ah		;63db   ; el color 10 en vez del 1
MISIL_COLOR:
	ld (de),a			;63dd
	ld a,(0e031h)		;63de   ; el sonido solo suena si el canal 3 esta libre o con algo menos urgente
	or a			;63e1
	ld hl,0e037h		;63e2
	jr z,MISIL_SONIDO		;63e5
	ld a,(hl)			;63e7
	cp 00ch		;63e8
	jr c,ACTOR_ATACA_SALIDA		;63ea
MISIL_SONIDO:
	ld (hl),00ch		;63ec   ; la prioridad se sube a 12
	ld hl,07edah		;63ee
	ld (0e030h),hl		;63f1
ACTOR_ATACA_SALIDA:
	pop de			;63f4
	pop hl			;63f5
	ret			;63f6
ACTOR_DISPARA:		; Solo dispara si esta FUERA del recuadro del centro; dentro no, para no ametrallar al jugador a bocajarro
	push hl			;63f7
	call L_4CFF		;63f8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;63fb
	cp 005h		;63fc   ; en la epoca 5 estos no disparan
	ret z			;63fe
	push bc			;63ff
	push hl			;6400
	ld hl,0e182h		;6401   ; a partir de la ronda 5 el recuadro donde no se dispara se hace mas grande
	call LEE_POR_JUGADOR		;6404   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;6407
	ld bc,010b0h		;6408
	cp 005h		;640b
	jr c,ACTOR_DISPARA_CAJA		;640d
	ld bc,020a0h		;640f
ACTOR_DISPARA_CAJA:
	ld a,(0e20fh)		;6412   ; y con el bicho grande en pantalla, mas grande todavia
	or a			;6415
	jr z,ACTOR_DISPARA_MIRA		;6416
	ld a,b			;6418
	add a,030h		;6419
	ld b,a			;641b
	ld a,c			;641c
	sub 030h		;641d
	ld c,a			;641f
ACTOR_DISPARA_MIRA:
	ld a,(de)			;6420   ; con el avion enemigo dentro del recuadro no se dispara
	cp b			;6421
	jr c,ACTOR_DISPARA_VALE		;6422
	cp c			;6424
	jr nc,ACTOR_DISPARA_VALE		;6425
	inc de			;6427   ; y tampoco si esta dentro por la otra coordenada
	ld a,(de)			;6428
	dec de			;6429
	cp b			;642a
	jr c,ACTOR_DISPARA_VALE		;642b
	cp c			;642d
	jr nc,ACTOR_DISPARA_VALE		;642e
	pop bc			;6430
	ret			;6431
ACTOR_DISPARA_VALE:
	pop bc			;6432
	res 1,b		;6433   ; la bandera se apaga: cada disparo pide que se la vuelvan a poner
	push hl			;6435
	push de			;6436
	push bc			;6437
	ld hl,0e270h		;6438   ; hasta seis disparos enemigos a la vez, de siete bytes cada uno
	ld de,0e3bch		;643b
	ld b,006h		;643e
ACTOR_DISPARA_SIGUIENTE:
	ld a,(hl)			;6440   ; y hasta seis disparos
	or a			;6441
	jr z,ACTOR_DISPARA_PON		;6442
	call SIGUIENTE_SPRITE		;6444
	call SUMA_7_A_HL		;6447   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | siete bytes por ficha de disparo
	djnz ACTOR_DISPARA_SIGUIENTE		;644a   ; seis fichas
	pop bc			;644c
	pop de			;644d
	pop hl			;644e
	ret			;644f
ACTOR_DISPARA_PON:
	ld (hl),080h		;6450   ; el disparo enemigo sale de la ficha del avion que lo tira
	pop bc			;6452
	exx			;6453
	pop de			;6454
	push de			;6455
	call DIRECCION_AL_CENTRO		;6456   ; el disparo sale apuntando al centro, que es donde vuela el avion
	exx			;6459
	inc hl			;645a
	push hl			;645b
	exx			;645c
	pop hl			;645d
	ld bc,001ffh		;645e   ; el disparo sale con la cuenta puesta a 0xFF
	call PON_DISPARO_ENEMIGO		;6461   ; el disparo enemigo sale apuntando al centro, y se mueve solo
	exx			;6464
	pop hl			;6465
	push hl			;6466
	ld a,(hl)			;6467
	ld (de),a			;6468
	inc hl			;6469
	inc de			;646a
	ld a,(hl)			;646b
	ld (de),a			;646c
	inc de			;646d
	ld a,060h		;646e   ; el patron 0x60 es el del disparo enemigo
	ld (de),a			;6470
	ld hl,07efdh		;6471   ; y con su sonido propio
	ld (0e020h),hl		;6474
	ld a,005h		;6477   ; prioridad 5 en el canal 1
	ld (0e027h),a		;6479
	pop de			;647c
	pop hl			;647d
	ret			;647e
SUELTA_LAS_BOMBAS:		; Solo en la epoca 1: el avion que lleva la bandera de bomba la suelta al pasar por una de las dos bandas de arriba
	call L_4CFF		;647f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | SOLO EN LA EPOCA 1: el avion que lleva bomba la suelta al pasar por arriba
	dec a			;6482
	ret nz			;6483
	ld hl,0e2d0h		;6484
	ld de,0e38ch		;6487
	ld b,006h		;648a   ; seis fichas de avion
BOMBA_MIRA_ACTOR:
	ld a,(hl)			;648c   ; la bandera de llevar bomba es el bit 2 del estado
	and 0e4h		;648d
	cp 084h		;648f
	jr z,BOMBA_MIRA_ALTURA		;6491
BOMBA_SIGUIENTE_ACTOR:
	call SIGUIENTE_SPRITE		;6493
	call SUMA_10_A_HL		;6496   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | diez bytes por ficha
	djnz BOMBA_MIRA_ACTOR		;6499   ; seis fichas
	ret			;649b
BOMBA_MIRA_ALTURA:
	ld a,(de)			;649c   ; tiene que estar en la franja de arriba, entre las alturas 0x10 y 0x30
	cp 010h		;649d
	jr c,BOMBA_SIGUIENTE_ACTOR		;649f
	cp 030h		;64a1
	jr c,BOMBA_MIRA_BANDA		;64a3
	ld c,a			;64a5
	ld a,(0e20fh)		;64a6   ; con el bicho grande fuera vale hasta la mitad de la pantalla
	or a			;64a9
	jr z,BOMBA_SIGUIENTE_ACTOR		;64aa
	ld a,c			;64ac
	cp 060h		;64ad
	jr nc,BOMBA_SIGUIENTE_ACTOR		;64af
BOMBA_MIRA_BANDA:
	inc de			;64b1   ; la banda izquierda va de 0x10 a 0x30 y la derecha de 0x90 a 0xB0
	ld a,(de)			;64b2
	dec de			;64b3
	ld c,080h		;64b4
	cp 010h		;64b6
	jr c,BOMBA_SIGUIENTE_ACTOR		;64b8
	cp 030h		;64ba
	jr c,BOMBA_BUSCA_FICHA		;64bc
	ld c,081h		;64be   ; la bomba mira a un lado o al otro segun por que banda caiga
	cp 090h		;64c0
	jr c,BOMBA_SIGUIENTE_ACTOR		;64c2
	cp 0b0h		;64c4
	jr nc,BOMBA_SIGUIENTE_ACTOR		;64c6
BOMBA_BUSCA_FICHA:
	res 2,(hl)		;64c8   ; la bandera se apaga: una bomba por avion
	push de			;64ca
	ld hl,0e260h		;64cb
	ld de,0e3ach		;64ce
	ld b,004h		;64d1   ; cuatro bombas
BOMBA_FICHA_SIGUIENTE:
	ld a,(hl)			;64d3   ; hasta cuatro bombas a la vez
	and 0e0h		;64d4
	jr z,BOMBA_PON		;64d6
	inc hl			;64d8
	inc hl			;64d9
	inc hl			;64da
	call SIGUIENTE_SPRITE		;64db
	djnz BOMBA_FICHA_SIGUIENTE		;64de   ; cuatro fichas
	pop de			;64e0
	ret			;64e1
BOMBA_PON:
	ld (hl),c			;64e2
	inc hl			;64e3
	ld (hl),000h		;64e4   ; subestado 0: la bomba empieza a caer
	pop hl			;64e6
	ex de,hl			;64e7
	ld a,(de)			;64e8
	ld (hl),a			;64e9
	inc hl			;64ea
	inc de			;64eb
	ld a,(de)			;64ec
	ld (hl),a			;64ed
	inc hl			;64ee
	ld (hl),064h		;64ef   ; patron 0x64 si cae por la izquierda
	bit 0,c		;64f1
	jr z,BOMBA_COLOR		;64f3
	ld (hl),068h		;64f5   ; y 0x68 si cae por la derecha, que es el mismo dibujo del reves
BOMBA_COLOR:
	inc hl			;64f7
	ld (hl),008h		;64f8   ; color 8, rojo
	ret			;64fa
PASO_DE_LA_FASE:		; Lleva la cuenta de los enemigos que faltan y, cuando no queda ninguno, saca el bicho grande
	ld a,(0e018h)		;64fb   ; con una espera en marcha no se saca nada
	or a			;64fe
	ret nz			;64ff
	ld a,(0e052h)		;6500   ; con la partida acabada tampoco
	or a			;6503
	ret nz			;6504
	ld hl,0e120h		;6505
	call L_4038		;6508   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,FASE_CUENTA		;650b
	inc hl			;650d
	inc hl			;650e
FASE_CUENTA:
	ld a,(hl)			;650f   ; mientras queden enemigos por derribar, a sacar otro
	or a			;6510
	jr nz,FASE_BICHO_LISTO		;6511
	ld de,0e200h		;6513   ; y si el bicho grande ya esta fuera, tampoco
	ld a,(de)			;6516
	or a			;6517
	jr nz,FASE_BICHO_LISTO		;6518
	ld hl,0e212h		;651a   ; el bicho sale colgado de una nube: se coge la casilla de la primera
	ld a,(hl)			;651d
	inc hl			;651e
	ld l,(hl)			;651f
	ld h,a			;6520
	ld a,080h		;6521   ; y se baja cuatro filas, 128 casillas de la tabla de nombres
	call L_4010		;6523   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,h			;6526   ; si eso se sale del tercio, se vuelve al principio
	cp 07bh		;6527
	jr nz,FASE_SUELTA_BICHO		;6529
	ld h,078h		;652b
FASE_SUELTA_BICHO:
	ld a,l			;652d   ; el bicho sale por la columna 29, o sea pegado al borde derecho
	and 0e0h		;652e   ; los tres bits altos son la fila
	or 01dh		;6530
	ld l,a			;6532
	ex de,hl			;6533
	ld (hl),080h		;6534   ; estado 0x80: el bicho grande, volando
	inc hl			;6536
	ld (hl),d			;6537
	inc hl			;6538
	ld (hl),e			;6539
	inc hl			;653a
	ld a,(0e210h)		;653b   ; y el dibujo del bicho es el mismo que el de la nube de la que cuelga
	ld (hl),a			;653e
	ret			;653f
FASE_BICHO_LISTO:
	inc hl			;6540
	ld a,(hl)			;6541   ; siete actores es el tope: mas no caben
	cp 007h		;6542
	ret nc			;6544
	ld b,a			;6545
	ld a,(0e131h)		;6546   ; el bit 0 de 0xE131 lo pone la interrupcion cada 32 fotogramas
	rrca			;6549
	jr nc,FASE_MIRA_EPOCA		;654a
	ld a,b			;654c   ; y cuando toca trio nuevo, el tope baja a cuatro
	cp 004h		;654d
	ret nc			;654f
	dec hl			;6550
	ld a,(hl)			;6551   ; con menos de tres por derribar suena el aviso
	cp 003h		;6552
	jr c,FASE_SIGUE		;6554
	ld a,(0e031h)		;6556
	or a			;6559
	ld hl,0e037h		;655a
	jr z,FASE_SONIDO		;655d
	ld a,(hl)			;655f
	cp 00bh		;6560
	jr c,FASE_SIGUE		;6562
FASE_SONIDO:
	ld (hl),00bh		;6564   ; la prioridad se sube a 11
	ld hl,07eb5h		;6566
	ld (0e030h),hl		;6569
FASE_SIGUE:
	ld de,0e130h		;656c   ; cuenta puesta a 32 y bandera de trio en marcha
	ld a,020h		;656f
	ld (de),a			;6571
	inc de			;6572
	ld a,002h		;6573   ; la bandera del trio a 2
	ld (de),a			;6575
	inc de			;6576
	xor a			;6577
	ld (de),a			;6578
	ld a,(0e146h)		;6579   ; la direccion del avion, sin el bit 0: ocho posibilidades
	res 0,a		;657c   ; el bit 0 fuera: los rumbos van de dos en dos
	push hl			;657e
	ld hl,06877h		;657f   ; de ahi sale la casilla por la que va a salir el trio
	call L_4010		;6582   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,r		;6585   ; y el registro R elige una de las dos de cada grupo
	rrca			;6587
	jr c,FASE_VELOCIDAD		;6588
	inc hl			;658a   ; la segunda pareja de la tabla
	inc hl			;658b
FASE_VELOCIDAD:
	inc de			;658c   ; la casilla de salida se guarda en 0xE133 y 0xE134
	ld a,(hl)			;658d
	ld (de),a			;658e
	inc hl			;658f
	inc de			;6590
	ld a,(hl)			;6591
	ld (de),a			;6592
	pop hl			;6593
FASE_MIRA_EPOCA:
	ld de,0e131h		;6594
	push hl			;6597
	call L_4CFF		;6598   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;659b
	cp 005h		;659c   ; en la epoca 5 no hay pasajero
	jr z,FASE_EPOCA_5		;659e
	ld a,(0e20fh)		;65a0
	or a			;65a3
	jr nz,FASE_EPOCA_5		;65a4
	push hl			;65a6
	ld hl,0e126h		;65a7
	call LEE_POR_JUGADOR		;65aa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;65ad
	and 00fh		;65ae   ; uno de cada dieciseis enemigos trae el paracaidista detras
	cp 00fh		;65b0
	jr nz,FASE_EPOCA_5		;65b2
	ld a,(0e2ceh)		;65b4
	or a			;65b7
	jr nz,FASE_EPOCA_5		;65b8
	ld a,080h		;65ba   ; el pasajero, en su ficha de 0xE2CE
	ld (0e2ceh),a		;65bc
	ld a,06ch		;65bf   ; patron 0x6C: el paracaidas
	ld (0e2cfh),a		;65c1
	ld a,000h		;65c4   ; baja por el centro y desde arriba del todo
	ld (0e3a8h),a		;65c6
	ld a,060h		;65c9
	ld (0e3a9h),a		;65cb
FASE_EPOCA_5:
	ex de,hl			;65ce
	bit 1,(hl)		;65cf   ; el bit 1 dice que hay un trio a medio salir
	jr z,FASE_MIRA_HUECO		;65d1
	inc hl			;65d3
	inc (hl)			;65d4   ; el trio son tres: uno, dos y tres
	ld a,(hl)			;65d5
	ld c,000h		;65d6
	cp 003h		;65d8
	jr nz,FASE_ESPERA_2		;65da
	ld c,004h		;65dc   ; el tercero cierra el trio y deja cuatro puntos de espera, dos segundos y medio
	dec hl			;65de
	ld (hl),000h		;65df   ; y la bandera del trio se apaga
	inc hl			;65e1
FASE_ESPERA_2:
	inc hl			;65e2
	ld d,(hl)			;65e3
	inc hl			;65e4
	ld e,(hl)			;65e5
	dec a			;65e6
	jr z,FASE_PASO_2		;65e7
	ld b,0f0h		;65e9   ; el segundo sale dieciseis pixeles antes
	dec a			;65eb
	jr z,FASE_PON_CUENTA		;65ec
	ld b,010h		;65ee   ; y el tercero, dieciseis despues
FASE_PON_CUENTA:
	ld a,d			;65f0   ; si la coordenada esta pegada a un borde, se corre la otra
	or a			;65f1
	jr z,FASE_CUENTA_2		;65f2
	cp 0afh		;65f4
	jr z,FASE_CUENTA_2		;65f6
	add a,b			;65f8
	ld d,a			;65f9
	jr FASE_PASO_2		;65fa
FASE_CUENTA_2:
	ld a,e			;65fc
	add a,b			;65fd
	ld e,a			;65fe
FASE_PASO_2:
	ld a,c			;65ff
	ld (0e018h),a		;6600   ; la espera se apunta en 0xE018
	jr FASE_ELIGE_FORMACION		;6603
FASE_MIRA_HUECO:
	ld hl,0e182h		;6605   ; sin trio en marcha, el enemigo sale suelto
	call LEE_POR_JUGADOR		;6608   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 006h		;660b   ; a partir de la ronda 6 se espera un punto menos entre enemigo y enemigo
	ld a,003h		;660d
	jr c,FASE_HUECO_LIBRE		;660f
	ld a,002h		;6611
FASE_HUECO_LIBRE:
	ld (0e018h),a		;6613
	ld hl,06889h		;6616   ; la casilla de salida sale de la direccion en la que vuela el avion
	ld a,(0e146h)		;6619
	srl a		;661c   ; el `srl` quita el bit 0 y las tres rotaciones multiplican por cuatro
	rlca			;661e
	rlca			;661f
	rlca			;6620
	call L_4010		;6621   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,r		;6624   ; y a cara o cruz entre las dos de cada grupo
	and 001h		;6626
	jr z,FASE_COLOCA		;6628
	call SUMA_4_A_HL		;662a   ; cuatro bytes: la segunda pareja de la tabla
FASE_COLOCA:
	ld b,002h		;662d
FASE_COLOCA_2:
	ld d,e			;662f   ; dos vueltas, una por coordenada
	ld a,(hl)			;6630
	inc hl			;6631
	cp (hl)			;6632   ; si los dos bytes son iguales, la coordenada es fija: un borde
	jr z,FASE_FORMACION_2		;6633
	ld a,(0e019h)		;6635   ; y si no, el contador de fotogramas hace de numero al azar
	dec hl			;6638
	cp (hl)			;6639
	inc hl			;663a
	jr c,FASE_FORMACION		;663b
	cp (hl)			;663d
	jr c,FASE_FORMACION_2		;663e
	add a,040h		;6640
FASE_FORMACION:
	add a,060h		;6642
FASE_FORMACION_2:
	inc hl			;6644
	ld e,a			;6645
	djnz FASE_COLOCA_2		;6646   ; dos coordenadas
FASE_ELIGE_FORMACION:
	call L_4CFF		;6648   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | cada epoca tiene su lista de que bichos salen
	ld hl,068c9h		;664b   ; la lista de la epoca 1
	dec a			;664e
	jr z,FASE_FORMACION_PON		;664f
	ld hl,068d2h		;6651
	dec a			;6654
	jr z,FASE_FORMACION_PON		;6655
	ld hl,068dbh		;6657
	dec a			;665a
	jr z,FASE_FORMACION_PON		;665b
	ld hl,068e4h		;665d
	dec a			;6660
	jr z,FASE_FORMACION_PON		;6661
	ld hl,068edh		;6663
FASE_FORMACION_PON:
	ld a,r		;6666   ; y de las ocho entradas de la lista se coge una al azar
	and 007h		;6668   ; los tres bits bajos del R: ocho entradas
	jr z,FASE_FORMACION_FIN		;666a
	ld b,a			;666c
FASE_FORMACION_SIGUE:
	ld a,(hl)			;666d
	cp 0ffh		;666e
	jr z,FASE_FORMACION_FIN		;6670
	inc hl			;6672
	djnz FASE_FORMACION_SIGUE		;6673   ; hasta agotar la cuenta
FASE_FORMACION_FIN:
	ld a,(hl)			;6675   ; el 0xFF cierra la lista: si se ha pasado, se vuelve una atras
	cp 0ffh		;6676
	jr nz,FASE_SALIDA		;6678
	dec hl			;667a
FASE_SALIDA:
	ld b,(hl)			;667b
	ld a,b			;667c
	ld hl,06684h		;667d   ; DISCO: cambia en FASE_SALIDA; en el cartucho, `ld hl,06697h / call LEE_PALABRA_DE_TABLA / jp (hl)` | ocho arranques, uno por clase de actor
	call LEE_PALABRA_DE_TABLA		;6680
	jp (hl)			;6683

; ----------------------------------------------------------------------
; DATOS tabla_6697: Ocho rutinas, destino del despachador de 0x667D (con 9
;   bytes distintos del cartucho)
;   0x6684..0x6694  (16 bytes)
DATA_tabla_6697:
	defb 094h,066h,0b9h,066h,0e6h,066h,0fah,066h,00eh,067h,038h,067h,060h,067h,0a7h,067h	; 6684  .f.f.f.f.g8g`g.g

; ======================================================================
; CODIGO 0x6694..0x6877  (483 bytes)
; ======================================================================


ARRANQUE_1:
	call ARRANQUE_POSICION_7		;6694   ; CLASE 0: el que gira solo, al azar
	call ARRANQUE_TABLA_2		;6697
	push de			;669a
	push bc			;669b
	exx			;669c
	pop bc			;669d
	ld (hl),b			;669e   ; el estado, con las banderas que le haya tocado llevar
	inc hl			;669f
	ld (hl),000h		;66a0   ; comportamiento 0, o sea el primero de los ocho
	inc hl			;66a2
	ld a,r		;66a3   ; y la primera cuenta, entre 8 y 23 fotogramas
	and 00fh		;66a5   ; los cuatro bits bajos del R: dieciseis valores
	add a,008h		;66a7
	ld (hl),a			;66a9
ARRANQUE_2:
	inc hl			;66aa
	ld (hl),c			;66ab   ; la direccion de entrada, que siempre mira hacia dentro de la pantalla
	pop hl			;66ac
	ex de,hl			;66ad
	ld (hl),e			;66ae   ; la posicion en el sprite: primero la Y y luego la X
	inc hl			;66af
	ld (hl),d			;66b0
	inc hl			;66b1
	ld a,c			;66b2   ; y el patron, que es la direccion por cuatro mas 0x20
	rlca			;66b3
	rlca			;66b4
	add a,020h		;66b5
	ld (hl),a			;66b7
	ret			;66b8
ARRANQUE_3:
	call ARRANQUE_POSICION_7		;66b9   ; este dispara nada mas nacer, sin esperar a ninguna cuenta
	call ARRANQUE_TABLA_2		;66bc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push de			;66bf
	push bc			;66c0
	exx			;66c1
	pop bc			;66c2
	ld (hl),b			;66c3
	inc hl			;66c4
	ld (hl),001h		;66c5   ; comportamiento 1, o sea el que apunta al centro cada tanto
	inc hl			;66c7
	ld (hl),003h		;66c8   ; cuenta de 3, o sea que reapunta casi enseguida
	inc hl			;66ca
	ld a,c			;66cb
	pop bc			;66cc
	push af			;66cd
	ld a,c			;66ce
	ld (de),a			;66cf
	inc de			;66d0
	ld a,b			;66d1
	ld (de),a			;66d2
	inc de			;66d3
	pop af			;66d4
	rlca			;66d5   ; el patron es el rumbo por cuatro, mas 0x20
	rlca			;66d6
	add a,020h		;66d7
	ld (de),a			;66d9
	dec de			;66da
	dec de			;66db
	call DIRECCION_AL_CENTRO		;66dc   ; el disparo sale ya, apuntando a donde esta el avion
	ld bc,001ffh		;66df   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call PON_DISPARO_ENEMIGO		;66e2
	ret			;66e5
ARRANQUE_4:
	call ARRANQUE_POSICION_7		;66e6   ; CLASE 2: el que espera, apunta y dispara
	call ARRANQUE_TABLA_2		;66e9
	push de			;66ec
	push bc			;66ed
	exx			;66ee
	pop bc			;66ef
	ld (hl),b			;66f0
	inc hl			;66f1
	ld (hl),002h		;66f2   ; la entrada 2 de la tabla de 0x6049: la que apunta y dispara
	inc hl			;66f4
	ld (hl),000h		;66f5   ; cuenta a cero: apunta en el primer fotograma
	jp ARRANQUE_2		;66f7
ARRANQUE_5:
	call ARRANQUE_POSICION_7		;66fa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la misma maquina que el 2, con la cuenta a cero
	call ARRANQUE_TABLA_2		;66fd
	push de			;6700
	push bc			;6701
	exx			;6702
	pop bc			;6703
	ld (hl),b			;6704
	inc hl			;6705
	ld (hl),003h		;6706   ; comportamiento 3, el que dispara mas
	inc hl			;6708
	ld (hl),000h		;6709
	jp ARRANQUE_2		;670b
ARRANQUE_6:
	call ARRANQUE_POSICION_7		;670e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | CLASE 4: el helicoptero que solo va en horizontal
	call ARRANQUE_TABLA_2		;6711
	res 0,b		;6714   ; el bit 0 dice hacia donde va, y lo decide de que lado sale
	ld a,d			;6716
	cp 060h		;6717
	jr nc,ARRANQUE_6_PASO		;6719
	set 0,b		;671b
ARRANQUE_6_PASO:
	push de			;671d
	push bc			;671e
	exx			;671f
	pop bc			;6720
	ld (hl),b			;6721
	inc hl			;6722
	ld (hl),004h		;6723   ; la entrada 4 de la tabla de 0x6049: la que va en horizontal
	inc hl			;6725
	ld (hl),010h		;6726   ; este repasa cada dieciseis fotogramas
ARRANQUE_6_PON:
	pop hl			;6728
	ex de,hl			;6729
	ld (hl),e			;672a
	inc hl			;672b
	ld (hl),d			;672c
	inc hl			;672d
	ld a,028h		;672e   ; y elige uno de los dos dibujos del helicoptero segun el lado
	bit 0,b		;6730
	jr z,ARRANQUE_6_FIN		;6732
	ld a,024h		;6734   ; el 0x24 mira al otro lado
ARRANQUE_6_FIN:
	ld (hl),a			;6736
	ret			;6737
ARRANQUE_7:
	call ARRANQUE_POSICION_7		;6738   ; CLASE 5: el helicoptero que va en onda
	call ARRANQUE_TABLA_2		;673b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	res 0,b		;673e
	ld a,d			;6740
	cp 060h		;6741
	jr nc,ARRANQUE_7_PASO		;6743
	set 0,b		;6745
ARRANQUE_7_PASO:
	ld c,000h		;6747   ; el paso de la onda arranca en 0 o en la mitad, segun la altura
	ld a,e			;6749
	cp 060h		;674a
	jr c,ARRANQUE_7_PON		;674c
	ld c,020h		;674e
ARRANQUE_7_PON:
	push de			;6750   ; el tramo de la onda arranca en 0 o en 32 segun de que lado se entre
	push bc			;6751
	exx			;6752
	pop bc			;6753
	ld (hl),b			;6754
	inc hl			;6755
	ld (hl),005h		;6756   ; la entrada 5 de la tabla de 0x6049: la que va en onda
	inc hl			;6758
	ld (hl),010h		;6759   ; esta repasa cada dieciseis fotogramas
	inc hl			;675b
	ld (hl),c			;675c
	jp ARRANQUE_6_PON		;675d   ; y el resto lo hace el arranque del 6
ARRANQUE_8:
	call ARRANQUE_POSICION_7		;6760   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | CLASE 6: el que sube y baja con la cuenta larga
	call ARRANQUE_TABLA_2		;6763
	ld a,d			;6766
	or a			;6767
	jr nz,ARRANQUE_8_PON		;6768
ARRANQUE_8_PASO:
	ld a,e			;676a
	cp 060h		;676b
	jr c,ARRANQUE_COMUN		;676d
	inc c			;676f
	jr ARRANQUE_COMUN		;6770
ARRANQUE_8_PON:
	cp 0afh		;6772
	jr z,ARRANQUE_8_PASO		;6774
	cp 060h		;6776
	jr nc,ARRANQUE_COMUN		;6778
	inc c			;677a
ARRANQUE_COMUN:
	push de			;677b   ; este arranca con el byte 2 puesto a la mitad del recorrido
	push bc			;677c
	exx			;677d
	pop bc			;677e
	ld (hl),b			;677f
	inc hl			;6780
	ld (hl),006h		;6781   ; comportamiento 7, el de la cuenta larga
	inc hl			;6783
	ld (hl),c			;6784
	inc hl			;6785
	ld a,r		;6786   ; la primera cuenta, entre 16 y 31 fotogramas
	and 00fh		;6788   ; los cuatro bits bajos del R: dieciseis valores
	add a,010h		;678a
	ld (hl),a			;678c
	inc hl			;678d
	ld (hl),000h		;678e
	pop hl			;6790
	ex de,hl			;6791
	ld (hl),e			;6792
	inc hl			;6793
	ld (hl),d			;6794
	inc hl			;6795
	ld a,c			;6796
	ld c,028h		;6797   ; los tres dibujos del helicoptero: 0x28, 0x24 y 0x20
	cp 006h		;6799
	jr nc,ARRANQUE_FIN		;679b
	ld c,024h		;679d
	bit 1,a		;679f
	jr nz,ARRANQUE_FIN		;67a1
	ld c,020h		;67a3
ARRANQUE_FIN:
	ld (hl),c			;67a5
	ret			;67a6
ARRANQUE_TABLA:
	call ARRANQUE_POSICION_7		;67a7   ; CLASE 7: el de la trayectoria tabulada
	call ARRANQUE_TABLA_2		;67aa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push de			;67ad
	push bc			;67ae
	exx			;67af
	pop bc			;67b0
	ld (hl),b			;67b1
	inc hl			;67b2
	ld (hl),007h		;67b3   ; comportamiento 7, el ultimo de los ocho
	inc hl			;67b5
	ld (hl),010h		;67b6   ; esta repasa cada dieciseis fotogramas
	inc hl			;67b8
	ld a,r		;67b9   ; y arranca en un punto cualquiera de la tabla
	and 00fh		;67bb   ; los cuatro bits bajos del R: dieciseis pasos
	ld (hl),a			;67bd
	inc hl			;67be
	ld (hl),c			;67bf
	pop hl			;67c0
	ex de,hl			;67c1
	ld (hl),e			;67c2
	inc hl			;67c3
	ld (hl),d			;67c4
	inc hl			;67c5
	ld a,c			;67c6
	rlca			;67c7   ; el patron es el rumbo por cuatro, mas 0x20
	rlca			;67c8
	add a,020h		;67c9
	ld (hl),a			;67cb
	ret			;67cc
ARRANQUE_TABLA_2:
	ld hl,0e126h		;67cd   ; uno mas que ha salido en esta vida
	call LEE_POR_JUGADOR		;67d0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	inc a			;67d3
	ld (hl),a			;67d4
	and 003h		;67d5   ; uno de cada cuatro trae bandera
	cp 003h		;67d7
	jr nz,ARRANQUE_TABLA_3		;67d9
	push hl			;67db
	call L_4CFF		;67dc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;67df
	cp 001h		;67e0   ; en la epoca 1 la bandera es el bit 2: lleva bomba
	ld b,084h		;67e2
	jr z,ARRANQUE_POSICION		;67e4
	cp 003h		;67e6   ; y de la epoca 3 en adelante es el bit 3: suelta un misil
	ld b,088h		;67e8
	jr nc,ARRANQUE_POSICION		;67ea
ARRANQUE_TABLA_3:
	ld b,080h		;67ec   ; en la epoca 2 no lleva ninguna
ARRANQUE_POSICION:
	ld a,(0e20fh)		;67ee   ; normalmente dispara uno de cada cuatro; con el bicho grande fuera, uno de cada dos
	or a			;67f1
	ld a,(hl)			;67f2
	jr nz,ARRANQUE_POSICION_2		;67f3
	and 003h		;67f5   ; sin el bicho, hace falta que el contador sea multiplo de cuatro
	jr nz,ARRANQUE_POSICION_3		;67f7
ARRANQUE_POSICION_2:
	and 001h		;67f9   ; y con el bicho, basta con que sea par
	jr nz,ARRANQUE_POSICION_3		;67fb
	set 1,b		;67fd   ; el bit 1 puesto: este dispara
ARRANQUE_POSICION_3:
	ld a,d			;67ff   ; pegado al borde izquierdo se entra volando hacia la derecha
	or a			;6800
	jr nz,ARRANQUE_POSICION_4		;6801
	ld c,002h		;6803
	ld a,e			;6805
	cp 060h		;6806
	ret nc			;6808
	inc b			;6809   ; y por la mitad de abajo, en diagonal
	ret			;680a
ARRANQUE_POSICION_4:
	cp 0afh		;680b   ; pegado al derecho, hacia la izquierda
	jr nz,ARRANQUE_POSICION_5		;680d
	ld c,006h		;680f
	ld a,e			;6811
	cp 060h		;6812
	ret c			;6814
	inc b			;6815
	ret			;6816
ARRANQUE_POSICION_5:
	ld a,e			;6817   ; por arriba se baja
	or a			;6818
	jr nz,ARRANQUE_POSICION_6		;6819
	ld c,004h		;681b   ; el rumbo 4 es hacia abajo
	ld a,d			;681d
	cp 060h		;681e
	ret c			;6820
	inc b			;6821
	ret			;6822
ARRANQUE_POSICION_6:
	ld c,000h		;6823   ; y por abajo se sube
	ld a,d			;6825
	cp 060h		;6826
	ret nc			;6828
	inc b			;6829
	ret			;682a
ARRANQUE_POSICION_7:
	exx			;682b   ; busca una ficha libre entre las seis primeras
	ld hl,0e2d0h		;682c
	ld de,0e38ch		;682f
	ld b,006h		;6832   ; seis fichas
ARRANQUE_POSICION_8:
	ld a,(hl)			;6834
	or a			;6835
	jr z,ARRANQUE_VELOCIDAD		;6836
	call SIGUIENTE_SPRITE		;6838
	call SUMA_10_A_HL		;683b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | diez bytes por ficha
	djnz ARRANQUE_POSICION_8		;683e   ; hasta agotar las seis
	pop hl			;6840   ; si no hay ninguna, se tira la direccion de vuelta y no nace nadie
	ret			;6841
ARRANQUE_VELOCIDAD:
	push de			;6842   ; el color del sprite lo pone la epoca
	inc de			;6843
	inc de			;6844
	inc de			;6845
	ex de,hl			;6846
	push hl			;6847
	call L_4CFF		;6848   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	pop hl			;684b
	ld (hl),003h		;684c   ; epoca 1, verde claro
	cp 001h		;684e
	jr z,ARRANQUE_VELOCIDAD_2		;6850
	ld (hl),006h		;6852   ; epoca 2, rojo oscuro
	cp 002h		;6854
	jr z,ARRANQUE_VELOCIDAD_2		;6856
	ld (hl),00bh		;6858   ; epoca 3, amarillo claro
	cp 003h		;685a
	jr z,ARRANQUE_VELOCIDAD_2		;685c
	ld (hl),007h		;685e   ; epoca 4, cyan
	cp 004h		;6860
	jr z,ARRANQUE_VELOCIDAD_2		;6862
	ld (hl),005h		;6864   ; y epoca 5, azul claro
ARRANQUE_VELOCIDAD_2:
	ex de,hl			;6866   ; y una mas en la cuenta de los que hay en pantalla
	pop de			;6867
	exx			;6868
	push hl			;6869
	ld hl,0e121h		;686a
	call L_4038		;686d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr z,ARRANQUE_SALIDA		;6870
	inc hl			;6872
	inc hl			;6873
ARRANQUE_SALIDA:
	inc (hl)			;6874   ; uno mas en pantalla
	pop hl			;6875
	ret			;6876

; ----------------------------------------------------------------------
; DATOS salida_del_trio: POR DONDE SALE EL TRIO (0x657F). No son velocidades:
;   son posiciones, y los valores lo cantan -0x00, 0x30, 0x90 y 0xAF, o sea
;   bordes y tercios de una pantalla que llega hasta 0xAF. Se indexa con la
;   direccion del avion sin el bit 0, y las parejas se solapan de dos en dos:
;   el registro R decide si se coge la del indice o la de dos mas alla. Los
;   tres del trio salen de esa casilla, uno detras de otro, separados
;   dieciseis pixeles (0x65F8)
;   0x6877..0x6889  (18 bytes)
DATA_salida_del_trio:
	defb 030h,000h,090h,000h	; 6877
	defb 0afh,030h,0afh,090h	; 687b
	defb 090h,0afh,030h,0afh	; 687f
	defb 000h,090h,000h,030h	; 6883
	defb 030h,000h	; 6887

; ----------------------------------------------------------------------
; DATOS entradas_por_donde_salen: POR DONDE ENTRA EL ENEMIGO QUE NACE
;   (0x6616). Ocho grupos de ocho bytes, uno por cada dos direcciones del
;   avion: el enemigo entra por el borde hacia el que se esta volando. Cada
;   grupo lleva dos entradas de cuatro bytes y el registro R elige una. En
;   cada entrada, las dos primeras bytes son el margen de una coordenada y los
;   dos siguientes el de la otra; cuando los dos son iguales la coordenada es
;   fija -0x00 o 0xAF, o sea un borde- y cuando son distintos se coge el
;   contador de fotogramas (0xE019) como numero al azar dentro del margen
;   0x6889..0x68c9  (64 bytes)
DATA_entradas_por_donde_salen:
	defb 000h,0afh,000h,000h,000h,0afh,000h,000h,060h,0afh,000h,000h,0afh,0afh,000h,060h	; 6889  ........`......`
	defb 0afh,0afh,000h,0afh,0afh,0afh,000h,0afh,0afh,0afh,060h,0afh,060h,0afh,0afh,0afh	; 6899  ..........`.`...
	defb 000h,0afh,0afh,0afh,000h,0afh,0afh,0afh,000h,000h,060h,0afh,000h,060h,0afh,0afh	; 68a9  ..........`..`..
	defb 000h,000h,000h,0afh,000h,000h,000h,0afh,000h,060h,000h,000h,000h,000h,000h,060h	; 68b9  .........`.....`

; ----------------------------------------------------------------------
; DATOS clases_de_la_epoca_1: QUE BICHOS SALEN EN LA EPOCA 1. Ocho entradas y
;   un 0xFF de cierre; cada byte es una clase de actor, o sea una entrada del
;   despachador de arranques de 0x6697 del cartucho. Al sacar un enemigo,
;   0x6666 coge una de las ocho al azar con el registro R, asi que las
;   repeticiones son la probabilidad: aqui salen tres del 7, tres del 1 y dos
;   del 0, o sea los comportamientos 8, 2 y 1
;   0x68c9..0x68d2  (9 bytes)
DATA_clases_de_la_epoca_1:
	defb 007h,001h,007h,001h,000h,007h,001h,000h,0ffh	; 68c9  .........

; ----------------------------------------------------------------------
; DATOS clases_de_la_epoca_2: Los de la epoca 2: dos de cada una de las clases
;   7, 2, 3 y 1, o sea los comportamientos 8, 3, 4 y 2
;   0x68d2..0x68db  (9 bytes)
DATA_clases_de_la_epoca_2:
	defb 007h,002h,003h,003h,002h,001h,007h,001h,0ffh	; 68d2  .........

; ----------------------------------------------------------------------
; DATOS clases_de_la_epoca_3: Los de la epoca 3, la de los helicopteros: tres
;   de la clase 4, tres de la 5 y dos de la 6, o sea los comportamientos 5, 6
;   y 7, que son los tres unicos que no giran
;   0x68db..0x68e4  (9 bytes)
DATA_clases_de_la_epoca_3:
	defb 004h,005h,006h,006h,005h,004h,004h,005h,0ffh	; 68db  .........

; ----------------------------------------------------------------------
; DATOS clases_de_la_epoca_4: Los de la epoca 4: cuatro de la clase 3 y dos de
;   la 1 y de la 2, o sea el comportamiento 4 la mitad de las veces
;   0x68e4..0x68ed  (9 bytes)
DATA_clases_de_la_epoca_4:
	defb 001h,002h,003h,003h,002h,001h,003h,003h,0ffh	; 68e4  .........

; ----------------------------------------------------------------------
; DATOS clases_de_la_epoca_5: Los de la epoca 5, la mas variada: las clases 0,
;   1, 3, 5 y 7, o sea cinco comportamientos distintos de los ocho
;   0x68ed..0x68f6  (9 bytes)
DATA_clases_de_la_epoca_5:
	defb 000h,001h,003h,005h,007h,003h,005h,007h,0ffh	; 68ed  .........

; ----------------------------------------------------------------------
; DATOS tabla_6909: Veinticuatro bytes que leen 0x5D3A y 0x5EC7 del cartucho
;   al mirar los choques
;   0x68f6..0x690e  (24 bytes)
DATA_tabla_6909:
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; 68f6  ................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; 6906  ........

; ----------------------------------------------------------------------
; DATOS nubes_por_direccion: Cuatro juegos de 24 caracteres: el dibujo de la
;   nube segun por donde se vuela. Lo lee 0x50E9
;   0x690e..0x696e  (96 bytes)
DATA_nubes_por_direccion:
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,022h,023h,024h,025h,00ah,00ah,02bh,02ch,02dh,02eh,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; 690e  ......."#$%..+,-........
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,034h,035h,036h,037h,00ah,00ah,03dh,03eh,03fh,040h,00ah,00ah,046h,047h,048h,049h,00ah	; 6926  .......4567..=>?@..FGHI.
	defb 00ah,00ah,00ah,00ah,00ah,00ah,026h,027h,028h,029h,02ah,00ah,02fh,030h,031h,032h,033h,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; 693e  ......&'()*./0123.......
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,038h,039h,03ah,03bh,03ch,00ah,041h,042h,043h,044h,045h,00ah,04ah,04bh,04ch,04dh,04eh	; 6956  .......89:.<.ABCDE.JKLMN

; ----------------------------------------------------------------------
; DATOS nubes_patrones: El segundo juego de la nube, en grupos de 16 (0x50F8
;   del cartucho)
;   0x696e..0x69b2  (68 bytes)
DATA_nubes_patrones:
	defb 00ah,00ah,00ah,00ah,00ah,04fh,050h,00ah,00ah,054h,055h,00ah,00ah,00ah,00ah,00ah	; 696e  .....OP..TU.....
	defb 00ah,00ah,00ah,00ah,00ah,059h,05ah,00ah,00ah,05eh,05fh,00ah,00ah,063h,064h,00ah	; 697e  .....YZ..^_..cd.
	defb 00ah,00ah,00ah,00ah,051h,052h,053h,00ah,056h,057h,058h,00ah,00ah,00ah,00ah,00ah	; 698e  ....QRS.VWX.....
	defb 00ah,00ah,00ah,00ah,00ah,05bh,05ch,05dh,00ah,060h,061h,062h,00ah,065h,066h,067h	; 699e  .....[\].`ab.efg
	defb 00ch,000h,00eh,00fh	; 69ae

; ----------------------------------------------------------------------
; DATOS mapa_del_bicho_grande: Los ocho fotogramas del bicho grande que sale
;   al final de la epoca, 24 NUMEROS DE CARACTER cada uno (6 de ancho por 4 de
;   alto), que 0x56F2 pinta en la tabla de nombres. Aqui no hay dibujos: son
;   numeros de caracter, y van del 0x68 al 0xC6 mas el 0x0A, que es el cielo y
;   hace de hueco. Los dibujos de esos caracteres son los bloques de 0x6BDF en
;   adelante, uno por epoca
;   0x69b2..0x6a72  (192 bytes)
DATA_mapa_del_bicho_grande:
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,068h,069h,06ah,06bh,00ah,00ah,07bh,07ch,07dh,07eh,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; 69b2  .......hijk..{|}~.......
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,08eh,08fh,090h,091h,00ah,00ah,0a1h,0a2h,0a3h,0a4h,00ah,00ah,0b4h,0b5h,0b6h,0b7h,00ah	; 69ca  ........................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,071h,072h,073h,074h,075h,00ah,084h,085h,086h,087h,088h,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; 69e2  ......qrstu.............
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,097h,098h,099h,09ah,09bh,00ah,0aah,0abh,0ach,0adh,0aeh,00ah,0bdh,0beh,0bfh,0c0h,0c1h	; 69fa  ........................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,06ch,06dh,06eh,06fh,070h,00ah,07fh,080h,081h,082h,083h,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; 6a12  ......lmnop.............
	defb 00ah,00ah,00ah,00ah,00ah,00ah,092h,093h,094h,095h,096h,00ah,0a5h,0a6h,0a7h,0a8h,0a9h,00ah,0b8h,0b9h,0bah,0bbh,0bch,00ah	; 6a2a  ........................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,076h,077h,078h,079h,07ah,00ah,089h,08ah,08bh,08ch,08dh,00ah,00ah,00ah,00ah,00ah,00ah	; 6a42  .......vwxyz............
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,09ch,09dh,09eh,09fh,0a0h,00ah,0afh,0b0h,0b1h,0b2h,0b3h,00ah,0c2h,0c3h,0c4h,0c5h,0c6h	; 6a5a  ........................

; ----------------------------------------------------------------------
; DATOS caracteres_del_disparo_y_las_vidas: Un bloque para 0x4C28: 72 bytes a
;   la VRAM 0x2008, o sea los caracteres 1 a 9 del primer tercio. Los ocho
;   primeros son LOS OCHO DIBUJOS DEL DISPARO DEL JUGADOR -los mismos que
;   nombra la tabla de 0x54F1- y el noveno es la navecita con la que 0x4690
;   pinta las vidas que quedan
;   0x6a72..0x6abd  (75 bytes)
DATA_caracteres_del_disparo_y_las_vidas:
	defb 060h,008h,048h,0c0h,0c0h,000h,000h,000h,000h,000h,000h,018h,018h,000h,000h,000h	; 6a72  `.H.............
	defb 000h,000h,000h,003h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,003h	; 6a82  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,003h,000h,000h,000h,000h,000h	; 6a92  ................
	defb 000h,018h,018h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,000h,000h,000h,0c0h,0c0h	; 6aa2  ................
	defb 000h,000h,000h,008h,018h,01ch,01ch,036h,036h,07fh,063h	; 6ab2  .......66.c

; ----------------------------------------------------------------------
; DATOS marca_de_enemigo_1: Los ocho bytes del caracter 0x0B (VRAM 0x2058),
;   que es la marca con la que 0x4763 del cartucho pinta los enemigos que
;   faltan. Esta es la de las epocas 1 y 2 (0x452C del cartucho): un biplano
;   0x6abd..0x6ac5  (8 bytes)
DATA_marca_de_enemigo_1:
	defb 01ch,008h,07fh,07fh,03eh,008h,01ch,000h	; 6abd  ....>...

; ----------------------------------------------------------------------
; DATOS marca_de_enemigo_2: La misma marca para la epoca 3: un helicoptero
;   0x6ac5..0x6acd  (8 bytes)
DATA_marca_de_enemigo_2:
	defb 000h,0f8h,020h,072h,0feh,050h,0f8h,000h	; 6ac5  .. r.P..

; ----------------------------------------------------------------------
; DATOS marca_de_enemigo_3: La de la epoca 4: un reactor
;   0x6acd..0x6ad5  (8 bytes)
DATA_marca_de_enemigo_3:
	defb 000h,000h,002h,01eh,0feh,038h,000h,000h	; 6acd  .....8..

; ----------------------------------------------------------------------
; DATOS marca_de_enemigo_4: Y la de la epoca 5: un platillo
;   0x6ad5..0x6add  (8 bytes)
DATA_marca_de_enemigo_4:
	defb 000h,000h,038h,07ch,0d6h,0feh,07ch,000h	; 6ad5  ..8|..|.

; ----------------------------------------------------------------------
; DATOS caracter_de_debajo_del_avion: Los ocho bytes del caracter 0x0C (VRAM
;   0x2060), el que 0x5403 escribe en la casilla que queda debajo del avion.
;   El area de juego NO se borra con este: se borra con el 0x0A, que es el
;   cielo (0x4B57)
;   0x6add..0x6ae5  (8 bytes)
DATA_caracter_de_debajo_del_avion:
	defb 000h,000h,010h,038h,07ch,038h,010h,000h	; 6add  ...8|8..

; ----------------------------------------------------------------------
; DATOS nubes: Diez bloques para 0x4BB1 -cinco de cuatro caracteres y cinco de
;   dos- con el 0x11 de cierre detras de cada uno: LAS NUBES, con sus copias
;   desplazadas. Van a la VRAM 0x2110, o sea a los caracteres 0x22 a 0x67, que
;   son justo los que nombran las tablas de 0x690E y 0x696E. Las sube INIT
;   (0x4260 del cartucho) y valen para las dos pantallas: la partida no las
;   recarga
;   0x6ae5..0x6bdf  (250 bytes)
DATA_nubes:
	defb 000h,000h,000h,000h,000h,001h,003h,007h,000h,007h,00fh,01fh,01fh,0efh,0feh,0ffh	; 6ae5  ................
	defb 000h,0c7h,0bfh,07fh,0ffh,0ffh,0ffh,0ffh,000h,000h,080h,0e0h,0f8h,0d8h,0ech,0eeh	; 6af5  ................
	defb 011h,019h,037h,03fh,01fh,02fh,01eh,00fh,001h,0ffh,0ffh,0ffh,0ffh,0bfh,07dh,0eeh	; 6b05  ..7?./........}.
	defb 0c7h,0bdh,0c3h,0ffh,0ffh,0ffh,0bfh,03ch,0e0h,0eeh,0dfh,0fdh,0ffh,0dah,0e6h,0fch	; 6b15  .......<........
	defb 000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h	; 6b25  ................
	defb 00fh,01fh,000h,000h,000h,000h,000h,0c7h,0bfh,07fh,000h,000h,000h,000h,000h,000h	; 6b35  ................
	defb 080h,0e0h,011h,000h,001h,003h,007h,019h,037h,03fh,01fh,01fh,0efh,0ffh,0ffh,0ffh	; 6b45  ........7?......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bdh,0c3h,0ffh,0ffh,0f8h,0d8h,0ech,0eeh,0eeh	; 6b55  ................
	defb 0dfh,0fdh,0ffh,011h,02fh,01eh,00fh,001h,000h,000h,000h,000h,0bfh,07dh,0eeh,0c7h	; 6b65  ..../........}..
	defb 000h,000h,000h,000h,0ffh,0bfh,03ch,0e0h,000h,000h,000h,000h,0dbh,0e6h,0fch,000h	; 6b75  ......<.........
	defb 000h,000h,000h,000h,011h,000h,000h,000h,000h,00fh,01fh,02fh,03fh,000h,000h,000h	; 6b85  .........../?...
	defb 000h,000h,080h,060h,0b0h,011h,07fh,03fh,05fh,067h,03ch,000h,000h,000h,0beh,07dh	; 6b95  ...`...?_g<....}
	defb 06fh,0efh,0d8h,000h,000h,000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ba5  o...............
	defb 000h,000h,000h,000h,000h,000h,000h,011h,00fh,01fh,02fh,03fh,07fh,03fh,05fh,067h	; 6bb5  ........../?.?_g	DISCO: datos distintos del cartucho (SUMA_A_HL) (desde 0x6BBA, 3 bytes)
	defb 000h,080h,060h,0b0h,0beh,07dh,06fh,0efh,011h,03ch,000h,000h,000h,000h,000h,000h	; 6bc5  ..`..}o..<......
	defb 000h,0d8h,000h,000h,000h,000h,000h,000h,000h,011h	; 6bd5  ..........

; ----------------------------------------------------------------------
; DATOS bicho_grande_epoca_1: Cinco bloques de cuatro caracteres, con su 0x11
;   de cierre: EL BICHO GRANDE de la epoca 1, que 0x4BB1 sube a la VRAM 0x2340
;   junto con sus tres copias desplazadas lateralmente. No son nubes. Cuadra
;   al byte: cinco tiras de cuatro caracteres son 4*8 + 3*5*8 por tira, 760
;   bytes en total, y 0x2340 + 760 = 0x2638, que es exactamente donde
;   CARGA_MARCADOR (0x45E9 del cartucho) mete las cifras
;   0x6bdf..0x6c84  (165 bytes)
DATA_bicho_grande_epoca_1:
	defb 000h,000h,018h,01dh,00fh,00fh,01dh,018h,007h,03eh,0f1h,0cfh,0bfh,0ffh,0ffh,0ffh	; 6bdf  .........>......
	defb 0f0h,07eh,08fh,0f3h,0fdh,0ffh,0ffh,0ffh,000h,000h,080h,0c0h,0e0h,0e0h,0c0h,080h	; 6bef  .~..............
	defb 011h,000h,000h,000h,000h,000h,000h,000h,000h,03fh,007h,006h,008h,01eh,00fh,007h	; 6bff  .........?......
	defb 000h,0feh,0f0h,030h,008h,03ch,0f8h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h	; 6c0f  ...0.<..........
	defb 000h,011h,000h,000h,000h,000h,000h,000h,018h,01dh,000h,000h,000h,000h,007h,03eh	; 6c1f  ...............>
	defb 0f1h,0cfh,000h,000h,000h,000h,0f0h,07eh,08fh,0f3h,000h,000h,000h,000h,000h,000h	; 6c2f  .......~........
	defb 080h,0c0h,011h,00fh,00fh,01dh,018h,000h,000h,000h,000h,0bfh,0ffh,0ffh,0ffh,03fh	; 6c3f  ...............?
	defb 007h,006h,008h,0fdh,0ffh,0ffh,0ffh,0feh,0f0h,030h,008h,0e0h,0e0h,0c0h,080h,000h	; 6c4f  .........0......
	defb 000h,000h,000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,01eh,00fh,007h,000h	; 6c5f  ................
	defb 000h,000h,000h,000h,03ch,0f8h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6c6f  ....<...........
	defb 000h,000h,000h,000h,011h	; 6c7f

; ----------------------------------------------------------------------
; DATOS bicho_grande_epoca_2: Igual para la epoca 2
;   0x6c84..0x6d29  (165 bytes)
DATA_bicho_grande_epoca_2:
	defb 000h,000h,01ch,03ch,03eh,03fh,03fh,01fh,000h,000h,000h,002h,004h,018h,0e7h,0ffh	; 6c84  ...<>??.........
	defb 000h,000h,000h,000h,000h,001h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,0e0h,090h	; 6c94  ................
	defb 011h,003h,000h,000h,000h,000h,000h,000h,000h,0ffh,09fh,000h,000h,000h,000h,000h	; 6ca4  ................
	defb 000h,0abh,0ffh,0fch,000h,000h,000h,000h,000h,0fch,0f8h,000h,000h,000h,000h,000h	; 6cb4  ................
	defb 000h,011h,000h,000h,000h,000h,000h,000h,01ch,03ch,000h,000h,000h,000h,000h,000h	; 6cc4  .........<......
	defb 000h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6cd4  ................
	defb 000h,000h,011h,03eh,03fh,03fh,01fh,003h,000h,000h,000h,004h,018h,0e7h,0ffh,0ffh	; 6ce4  ...>??..........
	defb 09fh,000h,000h,000h,001h,0ffh,0ffh,0abh,0ffh,0fch,000h,000h,000h,0e0h,090h,0fch	; 6cf4  ................
	defb 0f8h,000h,000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d04  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d14  ................
	defb 000h,000h,000h,000h,011h	; 6d24

; ----------------------------------------------------------------------
; DATOS bicho_grande_epoca_3: Igual para la epoca 3; en el cartucho, 0x6D3C:
;   los mismos bytes, -19
;   0x6d29..0x6dce  (165 bytes)
DATA_bicho_grande_epoca_3:
	defb 000h,000h,000h,05bh,001h,003h,007h,005h,000h,000h,000h,0ebh,000h,080h,0c0h,0e0h	; 6d29  ...[............	DISCO: datos distintos del cartucho (datos bicho_grande_epoca_2) (desde 0x6D29, 3 bytes)
	defb 000h,000h,010h,07dh,010h,038h,07ch,062h,000h,000h,000h,0c0h,000h,000h,000h,000h	; 6d39  ...}.8|b........
	defb 011h,00bh,00fh,01fh,01fh,00fh,007h,000h,000h,0f0h,0ffh,0d9h,09fh,0ffh,0bfh,0c0h	; 6d49  ................
	defb 000h,0f1h,0ffh,0bfh,09fh,0ffh,0efh,018h,000h,000h,0c0h,0e0h,020h,0c0h,080h,000h	; 6d59  ............ ...
	defb 000h,011h,000h,000h,000h,000h,000h,000h,000h,05bh,000h,000h,000h,000h,000h,000h	; 6d69  .........[......
	defb 000h,0ebh,000h,000h,000h,000h,000h,000h,010h,07dh,000h,000h,000h,000h,000h,000h	; 6d79  .........}......
	defb 000h,0c0h,011h,001h,003h,007h,005h,00bh,00fh,01fh,01fh,000h,080h,0c0h,0e0h,0f0h	; 6d89  ................
	defb 0ffh,0d9h,09fh,010h,038h,07ch,062h,0f1h,0ffh,0bfh,09fh,000h,000h,000h,000h,000h	; 6d99  ....8|b.........
	defb 0c0h,0e0h,020h,011h,00fh,007h,000h,000h,000h,000h,000h,000h,0ffh,0bfh,0c0h,000h	; 6da9  .. .............
	defb 000h,000h,000h,000h,0ffh,0efh,018h,000h,000h,000h,000h,000h,0c0h,080h,000h,000h	; 6db9  ................
	defb 000h,000h,000h,000h,011h	; 6dc9

; ----------------------------------------------------------------------
; DATOS bicho_grande_epoca_4: Igual para la epoca 4; en el cartucho, 0x6DE1:
;   los mismos bytes, -19
;   0x6dce..0x6e73  (165 bytes)
DATA_bicho_grande_epoca_4:
	defb 000h,000h,038h,01ch,01eh,01fh,009h,00fh,000h,000h,000h,000h,000h,000h,0ffh,0e7h	; 6dce  ..8.............
	defb 000h,000h,000h,000h,01fh,078h,0ffh,057h,000h,000h,000h,000h,000h,0c0h,0f0h,0fch	; 6dde  .....x.W........
	defb 011h,01fh,007h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h	; 6dee  ................
	defb 000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,0e0h,000h,000h,000h,000h,000h,000h	; 6dfe  ................
	defb 000h,011h,000h,000h,000h,000h,000h,000h,038h,01ch,000h,000h,000h,000h,000h,000h	; 6e0e  ........8.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e1e  ................
	defb 000h,000h,011h,01eh,01fh,009h,00fh,01fh,007h,000h,000h,000h,000h,0ffh,0e7h,0ffh	; 6e2e  ................
	defb 0ffh,000h,000h,01fh,078h,0ffh,057h,0ffh,0ffh,000h,000h,000h,0c0h,0f0h,0fch,0e0h	; 6e3e  ....x.W.........
	defb 000h,000h,000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e4e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e5e  ................
	defb 000h,000h,000h,000h,011h	; 6e6e

; ----------------------------------------------------------------------
; DATOS bicho_grande_epoca_5: Igual para la epoca 5. INIT (0x4295) coge ademas
;   los dos primeros bloques -0x6E86 y 0x6EA7- y los sube alternando de ocho
;   en ocho bytes a la VRAM 0x1BA0, o sea a los patrones de sprite 0x74 y
;   0x78; en el cartucho, 0x6E86: los mismos bytes, -19 (las direcciones del
;   texto son las del cartucho)
;   0x6e73..0x6f18  (165 bytes)
DATA_bicho_grande_epoca_5:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,007h,01fh,03fh,016h,016h,07fh,0f7h	; 6e73  ...........?....	DISCO: datos distintos del cartucho (datos bicho_grande_epoca_3) (desde 0x6E76, 5 bytes)
	defb 080h,0e0h,0f8h,0fch,068h,068h,0feh,06fh,000h,000h,000h,000h,000h,000h,000h,000h	; 6e83  ....hh.o........
	defb 011h,007h,00fh,01fh,016h,00bh,007h,002h,000h,0ceh,0bdh,0ffh,07bh,085h,003h,001h	; 6e93  ............{...
	defb 000h,0f3h,0fdh,03fh,0feh,0a1h,0c0h,080h,000h,0e0h,0f0h,0f8h,0c8h,070h,0e0h,040h	; 6ea3  ...?.........p.@
	defb 000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,007h	; 6eb3  ................	DISCO: datos distintos del cartucho (datos bicho_grande_epoca_5) (desde 0x6EBD, 5 bytes)
	defb 01fh,03fh,000h,000h,000h,000h,080h,0e0h,0f8h,0fch,000h,000h,000h,000h,000h,000h	; 6ec3  .?..............
	defb 000h,000h,011h,000h,000h,000h,000h,007h,00fh,01fh,016h,016h,016h,07fh,0f7h,0ceh	; 6ed3  ................
	defb 0bdh,0ffh,07bh,068h,068h,0feh,06fh,0f3h,0fdh,03fh,0feh,000h,000h,000h,000h,0e0h	; 6ee3  ..{hh.o..?......
	defb 0f0h,0f8h,0c8h,011h,00bh,007h,002h,000h,000h,000h,000h,000h,085h,003h,001h,000h	; 6ef3  ................
	defb 000h,000h,000h,000h,0a1h,0c0h,080h,000h,000h,000h,000h,000h,070h,0e0h,040h,000h	; 6f03  ............p.@.
	defb 000h,000h,000h,000h,011h	; 6f13

; ----------------------------------------------------------------------
; DATOS avion_del_jugador: Los dieciseis dibujos del avion, uno por direccion
;   de vuelo, de 32 bytes cada uno (un sprite de 16x16). 0x53E8 sube a la VRAM
;   el que toque en cuanto el avion gira, asi que en la VRAM solo hay uno
;   0x6f18..0x7118  (512 bytes)
DATA_avion_del_jugador:
	defb 000h,001h,001h,003h,003h,003h,006h,004h,008h,01ch,03eh,03fh,037h,023h,000h,000h,000h,000h,000h,080h,080h,080h,0c0h,040h,020h,070h,0f8h,0f8h,0d8h,088h,000h,000h	; 6f18  ..........>?7#.........@ p......
	defb 000h,000h,000h,000h,000h,001h,000h,000h,008h,01ch,03eh,037h,007h,000h,001h,000h,000h,010h,030h,070h,0f0h,0e0h,0e0h,060h,060h,070h,0f0h,0f0h,0e0h,0e0h,0c0h,000h	; 6f38  ..........>7......0p...``p......
	defb 000h,000h,000h,000h,000h,000h,002h,01ch,028h,07ch,07eh,03fh,03fh,013h,007h,006h,000h,000h,000h,004h,01ch,038h,0f0h,070h,040h,060h,0c0h,0c0h,0c0h,080h,000h,000h	; 6f58  ........(|~??........8.p@`......
	defb 000h,000h,000h,000h,000h,000h,031h,03ch,078h,07ch,01fh,01fh,003h,007h,000h,000h,000h,000h,000h,000h,000h,006h,07ch,078h,030h,060h,0e0h,0c0h,0c0h,080h,000h,000h	; 6f78  ......1<x|............|x0`......
	defb 000h,000h,000h,000h,000h,060h,071h,07ch,078h,03ch,01fh,00fh,03fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,060h,07eh,0f8h,0c0h,000h,000h,000h,000h	; 6f98  .....`q|x<..?...........`~......
	defb 000h,000h,000h,000h,060h,077h,07eh,07ch,078h,03ch,01fh,00fh,01fh,03fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,0f8h,0feh,0f0h,000h,000h,000h	; 6fb8  ....`w~|x<...?...........`......
	defb 000h,000h,000h,030h,03bh,03dh,01eh,03ch,018h,07ch,07eh,03fh,01fh,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,040h,020h,060h,0f0h,0f0h,038h,01ch,00ch,000h	; 6fd8  ...0.=.<.|~?...........@ `..8...
	defb 000h,000h,030h,038h,03dh,01fh,05eh,07ch,078h,03ch,01fh,007h,000h,000h,000h,000h,000h,000h,080h,0c0h,0e0h,0e0h,0e0h,060h,000h,040h,0e0h,0e0h,0e0h,070h,030h,010h	; 6ff8  ..08=.^|x<.............`.@...p0.
	defb 000h,000h,000h,023h,037h,03fh,03eh,01ch,008h,004h,006h,003h,003h,003h,001h,001h,000h,000h,000h,088h,0d8h,0f8h,0f8h,070h,020h,040h,0c0h,080h,080h,080h,000h,000h	; 7018  ...#7?>................p @......
	defb 000h,000h,002h,006h,00fh,00fh,00eh,00ch,000h,004h,00fh,00fh,00eh,00ch,018h,010h,000h,000h,018h,038h,078h,0f0h,0f4h,07ch,03ch,078h,0f0h,0c0h,000h,000h,000h,000h	; 7038  ...................8x..|<x......
	defb 000h,000h,000h,000h,001h,003h,002h,004h,008h,00ch,01eh,01fh,039h,070h,060h,000h,000h,000h,000h,018h,0b8h,078h,0f0h,078h,030h,07ch,0fch,0f8h,0f0h,000h,000h,000h	; 7058  ............9p`......x.x0|......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,03fh,0ffh,01fh,001h,000h,000h,000h,000h,000h,000h,00ch,0dch,0fch,07ch,03ch,078h,0f0h,0e0h,0f0h,0f8h,000h,000h	; 7078  ..........?............|<x......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,018h,0fch,03fh,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,01ch,07ch,03ch,078h,0f0h,0e0h,0f8h,000h,000h,000h	; 7098  ..........?............|<x......
	defb 000h,000h,000h,000h,000h,0c0h,07ch,03ch,018h,00ch,00fh,007h,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h,018h,078h,03ch,07ch,0f0h,0f0h,080h,0c0h,000h,000h	; 70b8  ......|<...............x<|......
	defb 000h,000h,000h,040h,070h,038h,01eh,01ch,008h,00ch,006h,007h,007h,003h,001h,000h,000h,000h,000h,000h,000h,000h,080h,070h,028h,07ch,0fch,0f8h,0f8h,090h,0c0h,0c0h	; 70d8  ...@p8.................p(|......
	defb 000h,010h,018h,01ch,01eh,00fh,00eh,00ch,00ch,01ch,01eh,01fh,00fh,00eh,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,070h,0f8h,0d8h,0c0h,000h,000h,000h	; 70f8  ........................ p......

; ----------------------------------------------------------------------
; DATOS sprites_comunes: Tres bloques para 0x4C28: 192 bytes a la VRAM 0x1840,
;   256 a 0x1A00 y 160 a 0x1B00. Son los patrones de sprite que valen para
;   todas las epocas
;   0x7118..0x7381  (617 bytes)
DATA_sprites_comunes:
	defb 058h,040h,0c0h,000h,000h,040h,020h,011h,00bh,00fh,03fh,04fh,007h,007h,004h,010h	; 7118  X@...@ ...?O....
	defb 061h,000h,000h,000h,000h,000h,080h,004h,0c8h,0f0h,0e0h,0e4h,0f8h,0f0h,090h,088h	; 7128  a...............
	defb 004h,000h,000h,040h,020h,038h,01ch,00fh,00fh,007h,03fh,0dfh,087h,003h,007h,00eh	; 7138  ...@ 8....?.....
	defb 01ch,030h,060h,020h,063h,0c7h,0ceh,0fch,0fch,0f8h,0f9h,0ffh,0fch,0f8h,0f8h,0dch	; 7148  .0` c...........
	defb 04eh,042h,0c1h,000h,000h,000h,000h,002h,001h,000h,000h,000h,001h,000h,001h,002h	; 7158  NB..............
	defb 000h,000h,000h,000h,000h,000h,010h,008h,004h,08fh,05fh,07fh,07fh,0bfh,01fh,02fh	; 7168  .........._..../
	defb 042h,001h,000h,000h,000h,000h,088h,084h,048h,09dh,0ffh,0ffh,0feh,0feh,0f1h,088h	; 7178  B.......H.......
	defb 004h,004h,000h,000h,000h,000h,000h,040h,080h,000h,000h,000h,0a0h,040h,000h,0c0h	; 7188  .......@.....@..
	defb 000h,000h,000h,000h,000h,000h,000h,006h,009h,010h,000h,000h,000h,001h,002h,004h	; 7198  ................
	defb 008h,000h,000h,000h,081h,042h,027h,01fh,09fh,0ffh,07fh,03fh,0ffh,0ffh,01dh,018h	; 71a8  .....B'....?....
	defb 030h,040h,021h,082h,001h,006h,00ch,0b8h,0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0fbh,0f8h	; 71b8  0@!.............
	defb 0c8h,084h,002h,000h,000h,010h,020h,0c0h,080h,000h,040h,0a0h,010h,000h,000h,080h	; 71c8  ...... ...@.....
	defb 060h,000h,000h,05ah,000h,000h,000h,000h,000h,000h,001h,001h,001h,003h,001h,001h	; 71d8  `..Z............
	defb 001h,003h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h	; 71e8  ................
	defb 000h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,002h,00ch	; 71f8  ................
	defb 01ch,008h,000h,000h,000h,000h,000h,000h,000h,000h,020h,040h,080h,080h,000h,000h	; 7208  .......... @....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,00fh,018h,000h	; 7218  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0f0h,080h,000h	; 7228  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,01ch,00ch,002h,001h,001h	; 7238  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h	; 7248  ................
	defb 040h,020h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h,000h,001h	; 7258  @ ..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,0c0h,080h,080h,080h,0c0h	; 7268  ..........@.....
	defb 080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h	; 7278  ................
	defb 002h,004h,000h,000h,000h,000h,000h,000h,000h,000h,010h,038h,030h,040h,080h,080h	; 7288  ...........80@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,00fh,001h	; 7298  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,0f0h,018h	; 72a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,002h,001h,001h,000h,000h	; 72b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,040h,030h	; 72c8  ..............@0
	defb 038h,010h,000h,000h,000h,000h,05bh,000h,0a0h,000h,000h,000h,000h,000h,000h,000h	; 72d8  8.....[.........
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 72e8  ................
	defb 080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h	; 72f8  ................
	defb 007h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h	; 7308  ................
	defb 0e0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h	; 7318  ................
	defb 007h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a0h	; 7328  ................
	defb 0e0h,0a0h,000h,000h,000h,000h,000h,000h,000h,007h,01fh,03fh,07fh,047h,047h,046h	; 7338  ...........?.GGF
	defb 024h,024h,026h,027h,01fh,04fh,033h,002h,003h,0e0h,0f8h,0fch,0ffh,0feh,0ffh,07fh	; 7348  $$&'.O3.........
	defb 07fh,037h,063h,0c1h,082h,01ch,0e0h,000h,000h,007h,01fh,03fh,07fh,07fh,0ffh,0feh	; 7358  .7c........?....
	defb 0feh,0ech,0c6h,083h,041h,038h,007h,000h,000h,0e0h,0f8h,0fch,0feh,0e2h,0e2h,062h	; 7368  ....A8.........b
	defb 024h,024h,064h,0e4h,0f8h,0f2h,0cch,040h,0c0h	; 7378  $$d....@.

; ----------------------------------------------------------------------
; DATOS humo_1: El primer fotograma del humo del bicho grande, un sprite de
;   16x16 (0x59BA)
;   0x7381..0x73a1  (32 bytes)
DATA_humo_1:
	defb 000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,002h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,004h,0a8h,07ch,02ch,0feh,036h,04eh,001h	; 7381  ....................... ..|,.6N.

; ----------------------------------------------------------------------
; DATOS humo_2: El segundo fotograma del humo (0x59D2 y 0x59E7 del cartucho).
;   Con menos de seis impactos se alterna con el de 0x7381, y de seis en
;   adelante con el de 0x73C1, que es mas gordo
;   0x73a1..0x73c1  (32 bytes)
DATA_humo_2:
	defb 000h,000h,000h,004h,020h,008h,002h,010h,004h,029h,011h,002h,004h,000h,000h,000h,000h,000h,000h,080h,000h,020h,080h,060h,0a8h,070h,0ech,054h,0beh,02eh,002h,000h	; 73a1  .... ....)........... .`.p.T....

; ----------------------------------------------------------------------
; DATOS humo_3: El humo del bicho ya muy tocado, de seis impactos en adelante
;   (0x59E3)
;   0x73c1..0x73e1  (32 bytes)
DATA_humo_3:
	defb 008h,042h,008h,021h,054h,000h,048h,023h,041h,012h,045h,002h,011h,002h,000h,000h,000h,040h,010h,020h,050h,0a0h,048h,038h,0dch,0b8h,0eeh,0d6h,07eh,03ch,00eh,000h	; 73c1  .B.!T.H#A.E......@. P.H8....~<..

; ----------------------------------------------------------------------
; DATOS caracteres_epoca_1: 256 bytes a la VRAM 0x1900: los patrones de sprite
;   propios de la epoca 1 (0x4548 del cartucho)
;   0x73e1..0x74e1  (256 bytes)
DATA_caracteres_epoca_1:
	defb 000h,001h,007h,001h,07fh,07fh,07fh,01ch,003h,003h,003h,00fh,00fh,003h,001h,000h	; 73e1  ................
	defb 000h,000h,0c0h,000h,0fch,0fch,0fch,070h,080h,080h,080h,0e0h,0e0h,080h,000h,000h	; 73f1  .......p........
	defb 000h,000h,002h,007h,007h,007h,002h,003h,003h,037h,03fh,03fh,01ch,000h,000h,000h	; 7401  .........7??....
	defb 000h,000h,010h,0c8h,0fch,0fah,0f0h,03ch,0feh,0feh,0ceh,038h,01ch,000h,000h,000h	; 7411  .......<...8....
	defb 000h,000h,000h,000h,000h,030h,030h,03fh,07fh,01fh,000h,000h,000h,000h,000h,000h	; 7421  .....00?........
	defb 000h,000h,000h,000h,000h,0f0h,024h,074h,0feh,0a4h,0f4h,000h,000h,000h,000h,000h	; 7431  ......$t........
	defb 000h,000h,008h,00ch,01ch,03eh,01fh,007h,003h,006h,00fh,01fh,03fh,03bh,016h,000h	; 7441  .....>......?...
	defb 000h,000h,000h,000h,000h,00ch,01ch,0bch,0fch,078h,0f4h,0f8h,090h,020h,000h,000h	; 7451  .........x... ..
	defb 000h,000h,001h,003h,00fh,00fh,003h,003h,003h,01ch,07fh,07fh,07fh,001h,007h,001h	; 7461  ................
	defb 000h,000h,000h,080h,0e0h,0e0h,080h,080h,080h,070h,0fch,0fch,0fch,000h,0c0h,000h	; 7471  .........p......
	defb 000h,000h,000h,000h,000h,060h,071h,07bh,07fh,03ch,05fh,03fh,013h,009h,000h,000h	; 7481  .....`q{.<_?....
	defb 000h,000h,020h,060h,070h,0f8h,0f0h,0c0h,080h,0c0h,0e0h,0f0h,0f8h,0b8h,0d0h,000h	; 7491  .. `p...........
	defb 000h,000h,000h,000h,000h,01eh,048h,05dh,0ffh,04bh,05eh,000h,000h,000h,000h,000h	; 74a1  ......H].K^.....
	defb 000h,000h,000h,000h,000h,018h,018h,0f8h,0fch,0f8h,000h,000h,000h,000h,000h,000h	; 74b1  ................
	defb 000h,000h,010h,027h,07fh,0bfh,01eh,079h,0ffh,0ffh,0e7h,039h,070h,000h,000h,000h	; 74c1  ...'...y...9p...
	defb 000h,000h,080h,0c0h,0c0h,0c0h,080h,080h,080h,0d8h,0f8h,0f8h,070h,000h,000h,000h	; 74d1  ............p...

; ----------------------------------------------------------------------
; DATOS caracteres_epoca_2: Los de la epoca 2 (0x456B del cartucho). Los dos
;   ultimos bytes los comparte con el bloque siguiente
;   0x74e1..0x75df  (254 bytes)
DATA_caracteres_epoca_2:
	defb 000h,001h,007h,001h,003h,07fh,0feh,0feh,03fh,007h,003h,003h,007h,00fh,003h,000h	; 74e1  ........?.......
	defb 000h,000h,0c0h,000h,080h,0fch,0feh,07eh,0f8h,0c0h,080h,080h,0c0h,0e0h,080h,000h	; 74f1  .......~........
	defb 000h,000h,000h,002h,007h,007h,007h,007h,007h,00fh,07fh,0feh,078h,038h,000h,000h	; 7501  ............x8..
	defb 000h,000h,020h,010h,0f8h,0fch,03ah,070h,0fch,0feh,0feh,07ch,018h,000h,000h,000h	; 7511  .. ...:p...|....
	defb 000h,000h,000h,000h,000h,040h,0e1h,0f3h,0ffh,07fh,01fh,000h,000h,000h,000h,000h	; 7521  .....@..........
	defb 000h,000h,000h,000h,000h,000h,0c4h,0f4h,0feh,0f4h,0e4h,000h,000h,000h,000h,000h	; 7531  ................
	defb 000h,000h,00ch,01ch,03ch,03eh,01fh,00fh,007h,007h,007h,007h,007h,007h,003h,000h	; 7541  ....<>..........
	defb 000h,000h,000h,000h,000h,000h,030h,0f8h,0f8h,0f0h,098h,0dah,0fch,0b8h,010h,020h	; 7551  ......0........
	defb 000h,000h,003h,00fh,007h,003h,003h,007h,03fh,0feh,0feh,07fh,003h,001h,007h,001h	; 7561  ........?.......
	defb 000h,000h,080h,0e0h,0c0h,080h,080h,0c0h,0f8h,07eh,0feh,0fch,080h,000h,0c0h,000h	; 7571  .........~......
	defb 000h,000h,000h,000h,000h,000h,01ch,03fh,03fh,01fh,033h,0b7h,07fh,03bh,011h,000h	; 7581  .......??.3.....
	defb 000h,060h,070h,078h,0f8h,0f0h,0e0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,000h,000h	; 7591  .`px............
	defb 000h,000h,000h,000h,000h,047h,05fh,0ffh,05fh,04fh,000h,000h,000h,000h,000h,000h	; 75a1  .....G_._O......
	defb 000h,000h,000h,000h,004h,00eh,0feh,0fch,0f0h,000h,000h,000h,000h,000h,000h,000h	; 75b1  ................
	defb 008h,010h,03fh,07fh,0b9h,01dh,07fh,0ffh,0ffh,07ch,030h,000h,000h,000h,000h,000h	; 75c1  ..?......|0.....
	defb 000h,080h,0c0h,0c0h,0c0h,0c0h,0c0h,0e0h,0fch,0feh,03ch,038h,000h,000h	; 75d1  ..........<8..

; ----------------------------------------------------------------------
; DATOS caracteres_epoca_3: 96 bytes de la epoca 3 (0x4585 del cartucho)
;   0x75df..0x763f  (96 bytes)
DATA_caracteres_epoca_3:
	defb 000h,000h,000h,000h,000h,05bh,001h,003h,006h,014h,01fh,007h,008h,000h,000h,000h	; 75df  .....[..........
	defb 000h,000h,000h,000h,000h,0ech,000h,080h,0c0h,050h,0f0h,0c0h,020h,000h,000h,000h	; 75ef  .........P.. ...
	defb 000h,000h,000h,000h,000h,0b7h,080h,0e1h,0b3h,09eh,00fh,000h,001h,000h,000h,000h	; 75ff  ................
	defb 000h,000h,000h,000h,080h,0dah,080h,0f0h,0f8h,01ch,0f8h,0a0h,0f0h,000h,000h,000h	; 760f  ................
	defb 000h,000h,000h,000h,002h,0b7h,002h,01fh,03fh,070h,03fh,00ah,01fh,000h,000h,000h	; 761f  ........?p?.....
	defb 000h,000h,000h,000h,000h,0dah,002h,00eh,09ah,0f2h,0e0h,000h,000h,000h,000h,000h	; 762f  ................

; ----------------------------------------------------------------------
; DATOS caracteres_epoca_4: 256 bytes de la epoca 4 (0x45A0 del cartucho)
;   0x763f..0x773f  (256 bytes)
DATA_caracteres_epoca_4:
	defb 000h,001h,001h,003h,002h,006h,002h,003h,00fh,01fh,03eh,07eh,07eh,01fh,003h,000h	; 763f  ..........>~~...
	defb 000h,000h,000h,080h,080h,0c0h,080h,080h,0e0h,0f0h,0f8h,0fch,0fch,0f0h,080h,000h	; 764f  ................
	defb 000h,000h,000h,000h,000h,000h,001h,007h,01fh,037h,07bh,01dh,000h,000h,000h,000h	; 765f  .........7{.....
	defb 000h,006h,00ch,03ch,05ch,070h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,060h,000h,000h,000h	; 766f  ...<\p......`...
	defb 000h,000h,000h,000h,000h,070h,068h,05ch,07fh,03fh,00fh,03eh,000h,000h,000h,000h	; 767f  .....ph\.?.>....
	defb 000h,000h,000h,000h,000h,000h,030h,0c8h,0feh,0f0h,0c0h,000h,000h,000h,000h,000h	; 768f  ......0.........
	defb 000h,000h,000h,000h,01dh,07bh,07dh,03fh,01fh,00fh,001h,000h,000h,000h,000h,000h	; 769f  .....{}?........
	defb 000h,000h,000h,060h,0e0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,06ch,03ch,00ch,006h,000h	; 76af  ...`.......l<...
	defb 000h,000h,003h,01fh,07eh,07eh,03eh,01fh,00fh,003h,002h,006h,002h,003h,001h,001h	; 76bf  ....~~>.........
	defb 000h,000h,080h,0f0h,0fch,0fch,0f8h,0f0h,0e0h,080h,080h,0c0h,080h,080h,000h,000h	; 76cf  ................
	defb 000h,000h,000h,00ch,00fh,01fh,01fh,01fh,01fh,01fh,01fh,06ch,078h,060h,0c0h,000h	; 76df  ...........lx`..
	defb 000h,000h,000h,000h,070h,0bch,0dch,0fch,0f0h,0e0h,000h,000h,000h,000h,000h,000h	; 76ef  ....p...........
	defb 000h,000h,000h,000h,000h,000h,018h,026h,0ffh,01fh,007h,000h,000h,000h,000h,000h	; 76ff  .......&........
	defb 000h,000h,000h,000h,000h,01ch,02ch,074h,0fch,0f8h,0e0h,0f8h,000h,000h,000h,000h	; 770f  ......,t........
	defb 000h,0c0h,060h,078h,074h,01ch,01fh,01fh,01fh,01fh,01fh,00fh,00ch,000h,000h,000h	; 771f  ..`xt...........
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0d8h,0bch,070h,000h,000h,000h,000h	; 772f  ...........p....

; ----------------------------------------------------------------------
; DATOS caracteres_epoca_5: La primera mitad de la epoca 5: 0x45BB del
;   cartucho la sube ocho veces seguidas, de 32 en 32 bytes
;   0x773f..0x775f  (32 bytes)
DATA_caracteres_epoca_5:
	defb 000h,003h,00fh,01ah,03ah,0ffh,07fh,033h,000h,000h,000h,000h,000h,000h,000h,000h	; 773f  ....:..3........
	defb 000h,0c0h,0f0h,058h,05ch,0ffh,0feh,0cch,000h,000h,000h,000h,000h,000h,000h,000h	; 774f  ...X\...........

; ----------------------------------------------------------------------
; DATOS caracteres_epoca_5b: La segunda mitad de la epoca 5, que 0x45D5 del
;   cartucho sube a la VRAM 0x1A00; en el cartucho, 0x7772: los mismos bytes,
;   -19
;   0x775f..0x777f  (32 bytes)
DATA_caracteres_epoca_5b:
	defb 000h,000h,000h,000h,000h,000h,001h,003h,005h,003h,001h,000h,000h,000h,000h,000h	; 775f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,080h,040h,080h,000h,000h,000h,000h,000h,000h	; 776f  ........@.......

; ----------------------------------------------------------------------
; DATOS caracteres_del_texto: los caracteres con los que esta escrito el
;   titulo (en el cartucho, 0x7792-0x798B: tres bloques para 0x4BF8 del
;   cartucho) REDIBUJADOS: el disco cambia las letras de en medio
;   (0x784C-0x7960 de aqui frente a 0x7862-0x7943 del cartucho; 0x7781 = 0
;   donde el cartucho lleva 0x98); el principio y el final, los mismos bytes
;   0x777f..0x79a8  (553 bytes)
DATA_caracteres_del_texto:
	defb 064h,068h,000h,000h,000h,000h,000h,000h,000h,007h,00fh,000h,000h,000h,000h,000h	; 777f  dh..............	DISCO: datos distintos del cartucho (datos caracteres_del_texto) (desde 0x7781, 1 bytes)
	defb 000h,0f8h,0f0h,03eh,03eh,03eh,03eh,03fh,03fh,03fh,03fh,01fh,03fh,07fh,0ffh,0feh	; 778f  ...>>>>????.?...
	defb 0fch,0f8h,0f0h,0e0h,0c0h,080h,000h,000h,000h,03eh,03eh,000h,000h,000h,000h,000h	; 779f  .........>>.....
	defb 01fh,07fh,0fbh,000h,000h,000h,000h,000h,00fh,0cfh,0efh,000h,000h,000h,000h,000h	; 77af  ................
	defb 078h,0fch,0bch,000h,000h,000h,000h,000h,03fh,07fh,0f3h,000h,000h,000h,000h,000h	; 77bf  x.......?.......
	defb 087h,0c7h,0c7h,000h,000h,000h,000h,000h,0bch,0feh,0dfh,000h,000h,000h,000h,000h	; 77cf  ................
	defb 078h,0fch,0bch,060h,0f0h,0f0h,060h,000h,0f0h,0f0h,0f0h,03fh,03fh,03eh,03eh,03eh	; 77df  x..`..`....??>>>
	defb 03eh,03eh,03eh,0f8h,0fch,0feh,07fh,03fh,01fh,00fh,007h,03eh,03eh,03eh,07eh,0fch	; 77ef  >>>....?...>>>~.
	defb 0fch,0f8h,0e0h,0f1h,0f1h,0f1h,0f1h,0f1h,0fbh,07fh,01fh,0efh,0efh,0efh,0efh,0efh	; 77ff  ................
	defb 0efh,0cfh,00fh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,0e1h,003h,03fh,0f1h,0e1h	; 780f  .............?..
	defb 0f3h,07fh,01eh,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,08fh,08fh,08fh,08fh,08fh	; 781f  ................
	defb 08fh,08fh,08fh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,0f1h,0f2h,0f5h,0f5h,0f5h	; 782f  ................
	defb 0f5h,0f2h,0f1h,0e0h,010h,0c8h,068h,0c8h,028h,010h,0e0h,0ffh,0ffh,0c7h,087h,087h	; 783f  ......h.(.......	DISCO: datos distintos del cartucho (datos caracteres_del_texto) (desde 0x784C, 276 bytes)
	defb 007h,007h,007h,0fdh,0fdh,08ch,084h,084h,080h,080h,080h,0fbh,0fbh,0f1h,0f1h,0f1h	; 784f  ................
	defb 0f1h,0f1h,0f1h,0f0h,0f0h,0f0h,0f8h,0f8h,0b8h,0bch,0bch,03fh,03fh,07eh,07eh,07eh	; 785f  ...........??~~~
	defb 0deh,0deh,09eh,07fh,07fh,03ch,03ch,03ch,03ch,03ch,03fh,0fch,0fch,00ch,004h,004h	; 786f  .....<<<<<?.....
	defb 020h,060h,0e0h,065h,068h,0c8h,003h,003h,001h,001h,001h,001h,001h,001h,0ffh,0ffh	; 787f   `.eh...........
	defb 0e1h,0e0h,0e0h,0e0h,0e0h,0e1h,087h,0e7h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0efh,0efh	; 788f  ................
	defb 0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c0h,0c0h,080h,080h,080h,080h,080h,080h,003h,00fh	; 789f  ................
	defb 01fh,01eh,03eh,03ch,03ch,03ch,0f8h,0feh,01fh,00fh,00fh,007h,007h,007h,03fh,03fh	; 78af  ..><<<........??
	defb 031h,021h,0a1h,081h,081h,081h,0ffh,0ffh,0e3h,0e1h,0e1h,0e0h,0e0h,0e0h,007h,007h	; 78bf  1!..............
	defb 007h,007h,007h,007h,00fh,00fh,080h,080h,080h,080h,080h,080h,0c1h,0c1h,0f1h,0f1h	; 78cf  ................
	defb 0f1h,0f1h,0f1h,0f1h,0fbh,0fbh,09dh,09fh,09fh,08fh,08fh,08eh,0c6h,0c6h,09eh,09eh	; 78df  ................
	defb 01eh,01eh,01eh,01eh,03fh,03fh,03fh,03ch,03ch,03ch,03ch,03ch,07fh,07fh,0e0h,060h	; 78ef  ....???<<<<<...`
	defb 020h,004h,004h,00ch,0fch,0fch,001h,001h,001h,001h,001h,001h,003h,003h,0ffh,0ffh	; 78ff   ...............
	defb 0e0h,0e0h,0e0h,0e0h,0f0h,0f0h,0e3h,083h,003h,003h,003h,003h,007h,007h,0c7h,0c7h	; 790f  ................
	defb 0c7h,0c7h,0c7h,0c7h,0efh,0efh,080h,080h,080h,080h,080h,080h,0ffh,0ffh,03ch,03ch	; 791f  ..............<<
	defb 03ch,0beh,09eh,09fh,08fh,083h,007h,007h,007h,00fh,00fh,01fh,0feh,0f8h,081h,081h	; 792f  <...............
	defb 081h,081h,001h,001h,003h,003h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0f0h,0f0h,066h,088h	; 793f  ..............f.
	defb 0c8h,000h,063h,073h,07bh,07fh,06fh,067h,063h,000h,07fh,060h,060h,07eh,060h,060h	; 794f  ..cs{.ogc..``~``
	defb 060h,000h,01fh,006h,006h,006h,006h,066h,03ch,000h,07eh,018h,018h,018h,018h,018h	; 795f  `......f<.~.....
	defb 018h,000h,03eh,063h,060h,060h,060h,063h,03eh,000h,063h,066h,06ch,078h,07ch,06eh	; 796f  ..>c```c>.cflx|n
	defb 067h,000h,07eh,063h,063h,07eh,063h,063h,07eh,000h,063h,063h,06bh,06bh,07fh,077h	; 797f  g.~cc~cc~.cckk.w	DISCO: datos distintos del cartucho (datos caracteres_del_texto) (desde 0x7989, 31 bytes)
	defb 022h,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,00fh,01fh,0ffh,0ffh,0ffh,0ffh	; 798f  "...............
	defb 00fh,000h,000h,0feh,0e0h,0e0h,0c0h,0c0h,080h	; 799f  .........

; ----------------------------------------------------------------------
; DATOS letras: El final del bloque anterior y, a la vez, el principio de la
;   fuente: 0x427A del cartucho sube 248 bytes desde aqui a la VRAM 0x26E0, o
;   sea los caracteres 0xDC a 0xFA. Los mismos bytes valen para dos juegos de
;   caracteres distintos, que es como el cartucho tiene las mismas letras en
;   dos colores sin guardarlas dos veces
;   0x79a8..0x79f0  (72 bytes)
DATA_letras:
	defb 000h,03eh,063h,063h,063h,063h,063h,03eh,000h,03ch,018h,018h,018h,018h,018h,03ch	; 79a8  .>ccccc>.<.....<
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h,000h,060h,060h,060h,060h,060h,060h,07fh	; 79b8  .~ccc~``.``````.
	defb 000h,01ch,036h,063h,063h,07fh,063h,063h,000h,066h,066h,07eh,03ch,018h,018h,018h	; 79c8  ..6cc.cc.ff~<...
	defb 000h,07fh,060h,060h,07eh,060h,060h,07fh,000h,07eh,063h,063h,062h,07ch,066h,063h	; 79d8  ..``~``..~ccb|fc
	defb 000h,03eh,063h,060h,03eh,003h,063h,03eh	; 79e8  .>c`>.c>

; ----------------------------------------------------------------------
; DATOS cifras: Las diez cifras y los ultimos simbolos de la fuente. 0x45E9
;   del cartucho sube ademas estos 80 primeros bytes a la VRAM 0x2638, asi que
;   las cifras estan en la VRAM dos veces, con dos numeros de caracter y dos
;   colores
;   0x79f0..0x7aa0  (176 bytes)
DATA_cifras:
	defb 000h,01ch,022h,063h,063h,063h,022h,01ch,000h,018h,038h,018h,018h,018h,018h,07eh	; 79f0  .."ccc"...8....~
	defb 000h,03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h,00eh,003h,063h,03eh	; 7a00  .>c..<p..>c...c>
	defb 000h,00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh,063h,003h,063h,03eh	; 7a10  ...6ff....`~c.c>
	defb 000h,03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,018h,018h,018h	; 7a20  .>c`~cc>..c.....
	defb 000h,03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h,03fh,003h,063h,03eh	; 7a30  .>cc>cc>.>cc?.c>
	defb 000h,063h,063h,063h,07fh,063h,063h,063h,000h,03eh,063h,060h,067h,063h,063h,03fh	; 7a40  .ccc.ccc.>c`gcc?
	defb 000h,063h,077h,07fh,07fh,06bh,063h,063h,000h,063h,063h,063h,063h,036h,01ch,008h	; 7a50  .cw..kcc.cccc6..
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,000h,003h,003h,003h,003h,003h,003h,003h	; 7a60  <B....B<........
	defb 01ch,038h,070h,0e1h,0cdh,0cdh,0fdh,079h,000h,000h,000h,0eeh,06bh,06bh,06bh,0ebh	; 7a70  .8p....y....kkk.
	defb 000h,000h,000h,073h,01ah,07ah,05ah,07ah,000h,003h,000h,0f3h,05bh,05bh,05bh,05bh	; 7a80  ...s.zZz....[[[[
	defb 030h,018h,00ch,006h,00ch,018h,030h,000h,00ch,018h,030h,060h,030h,018h,00ch,000h	; 7a90  0.....0...0`0...

; ----------------------------------------------------------------------
; DATOS musica_1: El programa del canal 1 de la musica de arranque (0x43FD del
;   cartucho): notas de tres bytes -periodo bajo, periodo alto con el volumen
;   en el nibble de arriba, y duracion- y 0xFF al final
;   0x7aa0..0x7af8  (88 bytes)
DATA_musica_1:
	defb 000h,000h,00fh	; 7aa0
	defb 0b3h,0c0h,005h	; 7aa3
	defb 09fh,0c0h,094h	; 7aa6
	defb 077h,0c0h,08ah	; 7aa9
	defb 000h,000h,00ah	; 7aac
	defb 059h,0c0h,08ah	; 7aaf
	defb 05fh,0c0h,00ah	; 7ab2
	defb 05fh,0c0h,09eh	; 7ab5
	defb 000h,000h,00ah	; 7ab8
	defb 059h,0c0h,08ah	; 7abb
	defb 000h,000h,00ah	; 7abe
	defb 05fh,0c0h,08ah	; 7ac1
	defb 050h,0c0h,00ah	; 7ac4
	defb 050h,0c0h,0bch	; 7ac7
	defb 000h,000h,00fh	; 7aca
	defb 050h,0c0h,005h	; 7acd
	defb 043h,0c0h,007h	; 7ad0
	defb 047h,0c0h,006h	; 7ad3
	defb 050h,0c0h,007h	; 7ad6
	defb 050h,0c0h,007h	; 7ad9
	defb 054h,0c0h,006h	; 7adc
	defb 05fh,0c0h,007h	; 7adf
	defb 05fh,0c0h,007h	; 7ae2
	defb 064h,0c0h,006h	; 7ae5
	defb 077h,0c0h,007h	; 7ae8
	defb 077h,0c0h,007h	; 7aeb
	defb 064h,0c0h,006h	; 7aee
	defb 059h,0c0h,007h	; 7af1
	defb 077h,0c0h,08ah	; 7af4
	defb 0ffh	; 7af7

; ----------------------------------------------------------------------
; DATOS musica_2: El canal 2 de la misma musica
;   0x7af8..0x7b50  (88 bytes)
DATA_musica_2:
	defb 000h,000h,00fh	; 7af8
	defb 0cbh,0b2h,005h	; 7afb
	defb 07dh,0b2h,094h	; 7afe
	defb 0ddh,0b1h,08ah	; 7b01
	defb 000h,000h,00ah	; 7b04
	defb 065h,0b1h,08ah	; 7b07
	defb 07bh,0b1h,00ah	; 7b0a
	defb 07bh,0b1h,09eh	; 7b0d
	defb 000h,000h,00ah	; 7b10
	defb 065h,0b1h,08ah	; 7b13
	defb 000h,000h,00ah	; 7b16
	defb 07bh,0b1h,08ah	; 7b19
	defb 03eh,0b1h,00ah	; 7b1c
	defb 03eh,0b1h,0bch	; 7b1f
	defb 000h,000h,00fh	; 7b22
	defb 03eh,0b1h,005h	; 7b25
	defb 017h,0b1h,007h	; 7b28
	defb 01ch,0b1h,006h	; 7b2b
	defb 03eh,0b1h,007h	; 7b2e
	defb 03eh,0b1h,007h	; 7b31
	defb 051h,0b1h,006h	; 7b34
	defb 07bh,0b1h,007h	; 7b37
	defb 065h,0b1h,007h	; 7b3a
	defb 091h,0b1h,006h	; 7b3d
	defb 0ddh,0b1h,007h	; 7b40
	defb 0ddh,0b1h,007h	; 7b43
	defb 07bh,0b1h,006h	; 7b46
	defb 065h,0b1h,007h	; 7b49
	defb 0ddh,0b1h,08ah	; 7b4c
	defb 0ffh	; 7b4f

; ----------------------------------------------------------------------
; DATOS musica_3: El canal 3 de la misma musica
;   0x7b50..0x7bb1  (97 bytes)
DATA_musica_3:
	defb 0ddh,0b1h,087h	; 7b50
	defb 000h,000h,006h	; 7b53
	defb 0ddh,0b1h,087h	; 7b56
	defb 0ddh,0b1h,087h	; 7b59
	defb 000h,000h,006h	; 7b5c
	defb 0ddh,0b1h,087h	; 7b5f
	defb 0ddh,0b1h,087h	; 7b62
	defb 000h,000h,006h	; 7b65
	defb 0ddh,0b1h,087h	; 7b68
	defb 0ddh,0b1h,087h	; 7b6b
	defb 000h,000h,006h	; 7b6e
	defb 0ddh,0b1h,087h	; 7b71
	defb 0ddh,0b1h,087h	; 7b74
	defb 000h,000h,006h	; 7b77
	defb 0ddh,0b1h,087h	; 7b7a
	defb 0ddh,0b1h,087h	; 7b7d
	defb 000h,000h,006h	; 7b80
	defb 0ddh,0b1h,087h	; 7b83
	defb 0ddh,0b1h,087h	; 7b86
	defb 000h,000h,006h	; 7b89
	defb 0ddh,0b1h,087h	; 7b8c
	defb 0ddh,0b1h,087h	; 7b8f
	defb 000h,000h,006h	; 7b92
	defb 0ddh,0b1h,087h	; 7b95
	defb 07dh,0b2h,087h	; 7b98
	defb 000h,000h,006h	; 7b9b
	defb 07dh,0b2h,087h	; 7b9e
	defb 0f5h,0b2h,094h	; 7ba1
	defb 0cbh,0b2h,094h	; 7ba4
	defb 0a3h,0b2h,094h	; 7ba7
	defb 017h,0b2h,0d0h	; 7baa
	defb 0ddh,0b1h,08ah	; 7bad
	defb 0ffh	; 7bb0

; ----------------------------------------------------------------------
; DATOS musica_de_epoca: El programa que suena al cambiar de epoca (0x484A del
;   cartucho)
;   0x7bb1..0x7d74  (451 bytes)
DATA_musica_de_epoca:
	defb 040h,0d1h,001h	; 7bb1
	defb 043h,0d1h,001h	; 7bb4
	defb 030h,0d1h,001h	; 7bb7
	defb 033h,0d1h,001h	; 7bba
	defb 020h,0d1h,001h	; 7bbd
	defb 023h,0d1h,001h	; 7bc0
	defb 010h,0d1h,001h	; 7bc3
	defb 013h,0d1h,001h	; 7bc6
	defb 000h,0d1h,001h	; 7bc9
	defb 003h,0d1h,001h	; 7bcc
	defb 0f0h,0d0h,001h	; 7bcf
	defb 0f3h,0d0h,001h	; 7bd2
	defb 0e0h,0d0h,001h	; 7bd5
	defb 0e3h,0d0h,001h	; 7bd8
	defb 0d0h,0d0h,001h	; 7bdb
	defb 0d3h,0d0h,001h	; 7bde
	defb 0c0h,0d0h,001h	; 7be1
	defb 0c3h,0d0h,001h	; 7be4
	defb 0b0h,0d0h,001h	; 7be7
	defb 0b3h,0d0h,001h	; 7bea
	defb 0a0h,0d0h,001h	; 7bed
	defb 0a3h,0d0h,001h	; 7bf0
	defb 090h,0d0h,001h	; 7bf3
	defb 093h,0d0h,001h	; 7bf6
	defb 040h,0d1h,001h	; 7bf9
	defb 043h,0d1h,001h	; 7bfc
	defb 030h,0d1h,001h	; 7bff
	defb 033h,0d1h,001h	; 7c02
	defb 020h,0d1h,001h	; 7c05
	defb 023h,0d1h,001h	; 7c08
	defb 010h,0d1h,001h	; 7c0b
	defb 013h,0d1h,001h	; 7c0e
	defb 000h,0d1h,001h	; 7c11
	defb 003h,0d1h,001h	; 7c14
	defb 0f0h,0d0h,001h	; 7c17
	defb 0f3h,0d0h,001h	; 7c1a
	defb 0e0h,0d0h,001h	; 7c1d
	defb 0e3h,0d0h,001h	; 7c20
	defb 0d0h,0d0h,001h	; 7c23
	defb 0d3h,0d0h,001h	; 7c26
	defb 0c0h,0d0h,001h	; 7c29
	defb 0c3h,0d0h,001h	; 7c2c
	defb 0b0h,0d0h,001h	; 7c2f
	defb 040h,0d1h,001h	; 7c32
	defb 043h,0d1h,001h	; 7c35
	defb 030h,0d1h,001h	; 7c38
	defb 033h,0d1h,001h	; 7c3b
	defb 020h,0d1h,001h	; 7c3e
	defb 023h,0d1h,001h	; 7c41
	defb 010h,0d1h,001h	; 7c44
	defb 013h,0d1h,001h	; 7c47
	defb 000h,0d1h,001h	; 7c4a
	defb 003h,0d1h,001h	; 7c4d
	defb 0f0h,0d0h,001h	; 7c50
	defb 0f3h,0d0h,001h	; 7c53
	defb 0e0h,0d0h,001h	; 7c56
	defb 0e3h,0d0h,001h	; 7c59
	defb 040h,0d1h,001h	; 7c5c
	defb 043h,0d1h,001h	; 7c5f
	defb 030h,0d1h,001h	; 7c62
	defb 033h,0d1h,001h	; 7c65
	defb 020h,0d1h,001h	; 7c68
	defb 023h,0d1h,001h	; 7c6b
	defb 010h,0d1h,001h	; 7c6e
	defb 013h,0d1h,001h	; 7c71
	defb 000h,0d1h,001h	; 7c74
	defb 003h,0d1h,001h	; 7c77
	defb 0f0h,0d0h,001h	; 7c7a
	defb 040h,0d1h,001h	; 7c7d
	defb 043h,0d1h,001h	; 7c80
	defb 030h,0d1h,001h	; 7c83
	defb 033h,0d1h,001h	; 7c86
	defb 020h,0d1h,001h	; 7c89
	defb 023h,0d1h,001h	; 7c8c
	defb 010h,0d1h,001h	; 7c8f
	defb 013h,0d1h,001h	; 7c92
	defb 000h,0d1h,001h	; 7c95
	defb 003h,0d1h,001h	; 7c98
	defb 0f0h,0d0h,001h	; 7c9b
	defb 0f3h,0d0h,001h	; 7c9e
	defb 0e0h,0d0h,001h	; 7ca1
	defb 0e3h,0d0h,001h	; 7ca4
	defb 0d0h,0d0h,001h	; 7ca7
	defb 0d3h,0d0h,001h	; 7caa
	defb 0c0h,0d0h,001h	; 7cad
	defb 0c3h,0d0h,001h	; 7cb0
	defb 0b0h,0d0h,001h	; 7cb3
	defb 0b3h,0d0h,001h	; 7cb6
	defb 0a8h,0c0h,001h	; 7cb9
	defb 0ach,0c0h,001h	; 7cbc
	defb 0a0h,0c0h,001h	; 7cbf
	defb 0a3h,0c0h,001h	; 7cc2
	defb 098h,0c0h,001h	; 7cc5
	defb 09ch,0c0h,001h	; 7cc8
	defb 090h,0c0h,001h	; 7ccb
	defb 093h,0c0h,001h	; 7cce
	defb 088h,0c0h,001h	; 7cd1
	defb 08ch,0c0h,001h	; 7cd4
	defb 080h,0c0h,001h	; 7cd7
	defb 083h,0c0h,001h	; 7cda
	defb 078h,0c0h,001h	; 7cdd
	defb 07ch,0c0h,001h	; 7ce0
	defb 080h,0c0h,002h	; 7ce3
	defb 000h,000h,001h	; 7ce6
	defb 020h,0c0h,002h	; 7ce9
	defb 000h,000h,002h	; 7cec
	defb 080h,0c0h,002h	; 7cef
	defb 000h,000h,001h	; 7cf2
	defb 020h,0c0h,002h	; 7cf5
	defb 000h,000h,002h	; 7cf8
	defb 080h,0b0h,002h	; 7cfb
	defb 000h,000h,001h	; 7cfe
	defb 020h,0b0h,002h	; 7d01
	defb 000h,000h,002h	; 7d04
	defb 080h,0b0h,002h	; 7d07
	defb 000h,000h,001h	; 7d0a
	defb 020h,0b0h,002h	; 7d0d
	defb 000h,000h,002h	; 7d10
	defb 080h,0b0h,002h	; 7d13
	defb 000h,000h,001h	; 7d16
	defb 020h,0b0h,002h	; 7d19
	defb 000h,000h,002h	; 7d1c
	defb 080h,0a0h,002h	; 7d1f
	defb 000h,000h,001h	; 7d22
	defb 020h,0a0h,002h	; 7d25
	defb 000h,000h,002h	; 7d28
	defb 080h,0a0h,002h	; 7d2b
	defb 000h,000h,001h	; 7d2e
	defb 020h,0a0h,002h	; 7d31
	defb 000h,000h,002h	; 7d34
	defb 080h,090h,002h	; 7d37
	defb 000h,000h,001h	; 7d3a
	defb 020h,090h,002h	; 7d3d
	defb 000h,000h,002h	; 7d40
	defb 080h,080h,002h	; 7d43
	defb 000h,000h,001h	; 7d46
	defb 020h,080h,002h	; 7d49
	defb 000h,000h,002h	; 7d4c
	defb 080h,080h,002h	; 7d4f
	defb 000h,000h,001h	; 7d52
	defb 020h,080h,002h	; 7d55
	defb 000h,000h,002h	; 7d58
	defb 080h,070h,002h	; 7d5b
	defb 000h,000h,001h	; 7d5e
	defb 020h,070h,002h	; 7d61
	defb 000h,000h,002h	; 7d64
	defb 080h,070h,002h	; 7d67
	defb 000h,000h,001h	; 7d6a
	defb 020h,070h,002h	; 7d6d
	defb 000h,000h,002h	; 7d70
	defb 0ffh	; 7d73

; ----------------------------------------------------------------------
; DATOS sonido_7d57: El sonido que piden 0x48E7 del cartucho, 0x5C95 del
;   cartucho y 0x5FBF del cartucho
;   0x7d74..0x7da5  (49 bytes)
DATA_sonido_7d57:
	defb 060h,0eah,003h	; 7d74
	defb 030h,0eah,003h	; 7d77
	defb 0e0h,0ebh,003h	; 7d7a
	defb 040h,0dah,003h	; 7d7d
	defb 0c0h,0dbh,003h	; 7d80
	defb 050h,0cah,003h	; 7d83
	defb 0a0h,0bbh,003h	; 7d86
	defb 0b0h,0aah,003h	; 7d89
	defb 0d0h,09ah,003h	; 7d8c
	defb 0c0h,08ah,003h	; 7d8f
	defb 070h,07bh,003h	; 7d92
	defb 0a0h,06ah,003h	; 7d95
	defb 0e0h,06bh,003h	; 7d98
	defb 0cch,05ah,003h	; 7d9b
	defb 080h,04bh,003h	; 7d9e
	defb 0c0h,03ah,003h	; 7da1
	defb 0ffh	; 7da4

; ----------------------------------------------------------------------
; DATOS sonido_del_bicho_grande: El sonido continuo del bicho grande (0x5695)
;   0x7da5..0x7dd3  (46 bytes)
DATA_sonido_del_bicho_grande:
	defb 0f5h,0a2h,003h	; 7da5
	defb 07dh,0a2h,002h	; 7da8
	defb 0f5h,092h,003h	; 7dab
	defb 07dh,092h,002h	; 7dae
	defb 0a3h,082h,003h	; 7db1
	defb 017h,082h,002h	; 7db4
	defb 0a3h,072h,003h	; 7db7
	defb 017h,072h,002h	; 7dba
	defb 07dh,072h,005h	; 7dbd
	defb 0ffh,000h,000h	; 7dc0
	defb 000h,000h,000h	; 7dc3
	defb 000h,000h,000h	; 7dc6
	defb 000h,000h,000h	; 7dc9
	defb 000h,000h,000h	; 7dcc
	defb 000h,000h,000h	; 7dcf
	defb 000h	; 7dd2

; ----------------------------------------------------------------------
; DATOS sonido_7db6: El sonido que pide 0x58E1
;   0x7dd3..0x7de0  (13 bytes)
DATA_sonido_7db6:
	defb 02ch,081h,002h	; 7dd3
	defb 0efh,060h,001h	; 7dd6
	defb 037h,071h,002h	; 7dd9
	defb 0c9h,080h,084h	; 7ddc
	defb 0ffh	; 7ddf

; ----------------------------------------------------------------------
; DATOS sonido_7dc3: El sonido que pide 0x5FA0
;   0x7de0..0x7e29  (73 bytes)
DATA_sonido_7dc3:
	defb 040h,0d8h,002h	; 7de0
	defb 080h,0f0h,002h	; 7de3
	defb 0b0h,0d0h,020h	; 7de6
	defb 0d0h,0d0h,002h	; 7de9
	defb 0e0h,0d0h,002h	; 7dec
	defb 0f0h,0d0h,005h	; 7def
	defb 050h,0dbh,003h	; 7df2
	defb 0d0h,0dah,003h	; 7df5
	defb 0c0h,0dbh,003h	; 7df8
	defb 0f0h,0cah,003h	; 7dfb
	defb 060h,0cbh,003h	; 7dfe
	defb 0d0h,0bah,003h	; 7e01
	defb 080h,0bbh,003h	; 7e04
	defb 0a0h,0aah,003h	; 7e07
	defb 0a0h,0abh,003h	; 7e0a
	defb 090h,09ah,003h	; 7e0d
	defb 0c0h,09bh,003h	; 7e10
	defb 0e0h,08ah,003h	; 7e13
	defb 0f0h,08bh,003h	; 7e16
	defb 0a0h,07bh,003h	; 7e19
	defb 0b0h,06bh,003h	; 7e1c
	defb 0c0h,05bh,003h	; 7e1f
	defb 0d0h,04bh,003h	; 7e22
	defb 0f0h,04bh,005h	; 7e25
	defb 0ffh	; 7e28

; ----------------------------------------------------------------------
; DATOS sonido_7e0c: El sonido que pide 0x5FB9 del cartucho
;   0x7e29..0x7e5d  (52 bytes)
DATA_sonido_7e0c:
	defb 060h,0dah,003h	; 7e29
	defb 080h,0d3h,003h	; 7e2c
	defb 030h,0d2h,003h	; 7e2f
	defb 0e0h,0d3h,003h	; 7e32
	defb 040h,0c2h,003h	; 7e35
	defb 0c0h,0c3h,003h	; 7e38
	defb 050h,0c3h,003h	; 7e3b
	defb 0a0h,0a3h,003h	; 7e3e
	defb 0b0h,0c2h,003h	; 7e41
	defb 0d0h,0a3h,003h	; 7e44
	defb 0d0h,0a2h,003h	; 7e47
	defb 0f0h,0a3h,003h	; 7e4a
	defb 0c0h,0b2h,003h	; 7e4d
	defb 0a0h,083h,003h	; 7e50
	defb 0d0h,092h,003h	; 7e53
	defb 0e0h,083h,003h	; 7e56
	defb 0cch,073h,003h	; 7e59
	defb 090h	; 7e5c

; ----------------------------------------------------------------------
; DATOS sonido_7e40: El sonido que pide 0x4BF0 del cartucho. Su 0xFF de
;   cierre, en 0x7E69, se usa ademas como programa vacio: 0x5C8F del cartucho
;   apunta el canal 2 ahi para callarlo de golpe
;   0x7e5d..0x7e6a  (13 bytes)
DATA_sonido_7e40:
	defb 063h,003h,0e0h	; 7e5d
	defb 053h,003h,080h	; 7e60
	defb 043h,003h,0f0h	; 7e63
	defb 043h,005h,0ffh	; 7e66
	defb 0ffh	; 7e69

; ----------------------------------------------------------------------
; DATOS sonido_7e4d: El sonido que pide 0x5E40
;   0x7e6a..0x7e86  (28 bytes)
DATA_sonido_7e4d:
	defb 047h,0c0h,004h	; 7e6a
	defb 050h,0c0h,004h	; 7e6d
	defb 059h,0c0h,004h	; 7e70
	defb 05fh,0c0h,004h	; 7e73
	defb 06ah,0c0h,004h	; 7e76
	defb 077h,0c0h,004h	; 7e79
	defb 07eh,0c0h,004h	; 7e7c
	defb 08eh,0c0h,004h	; 7e7f
	defb 09fh,0c0h,010h	; 7e82
	defb 0ffh	; 7e85

; ----------------------------------------------------------------------
; DATOS sonido_del_disparo: El sonido que pide 0x54CB del cartucho cada vez
;   que sale un disparo
;   0x7e86..0x7e9c  (22 bytes)
DATA_sonido_del_disparo:
	defb 080h,0d9h,001h	; 7e86
	defb 080h,061h,004h	; 7e89
	defb 080h,0d1h,001h	; 7e8c
	defb 080h,061h,004h	; 7e8f
	defb 080h,0d1h,001h	; 7e92
	defb 080h,061h,004h	; 7e95
	defb 080h,0d1h,001h	; 7e98
	defb 0ffh	; 7e9b

; ----------------------------------------------------------------------
; DATOS sonido_de_vida_extra: El sonido que pide 0x4903 del cartucho al dar
;   una vida
;   0x7e9c..0x7eb5  (25 bytes)
DATA_sonido_de_vida_extra:
	defb 08eh,0b0h,002h	; 7e9c
	defb 077h,0b0h,002h	; 7e9f
	defb 06ah,0b0h,002h	; 7ea2
	defb 059h,0b0h,002h	; 7ea5
	defb 08eh,0b0h,004h	; 7ea8
	defb 0fdh,0b0h,004h	; 7eab
	defb 047h,0b1h,003h	; 7eae
	defb 0b3h,0b1h,003h	; 7eb1
	defb 0ffh	; 7eb4

; ----------------------------------------------------------------------
; DATOS sonido_7e98: El sonido que pide 0x6566
;   0x7eb5..0x7eda  (37 bytes)
DATA_sonido_7e98:
	defb 01ch,091h,002h	; 7eb5
	defb 0d4h,0a0h,002h	; 7eb8
	defb 00ch,0a1h,002h	; 7ebb
	defb 0c9h,0b0h,002h	; 7ebe
	defb 02ch,091h,003h	; 7ec1
	defb 0e1h,0a0h,003h	; 7ec4
	defb 01ch,0a1h,002h	; 7ec7
	defb 0d4h,0b0h,002h	; 7eca
	defb 00ch,091h,002h	; 7ecd
	defb 0c9h,0a0h,002h	; 7ed0
	defb 02ch,0a1h,003h	; 7ed3
	defb 0e1h,0b0h,003h	; 7ed6
	defb 0ffh	; 7ed9

; ----------------------------------------------------------------------
; DATOS sonido_7ebd: El sonido que pide 0x63EE
;   0x7eda..0x7efd  (35 bytes)
DATA_sonido_7ebd:
	defb 08eh,0b8h,086h	; 7eda
	defb 08eh,0a0h,004h	; 7edd
	defb 077h,090h,003h	; 7ee0
	defb 06ah,070h,003h	; 7ee3
	defb 077h,060h,003h	; 7ee6
	defb 06ah,050h,004h	; 7ee9
	defb 0ffh,000h,000h	; 7eec
	defb 000h,000h,000h	; 7eef
	defb 000h,000h,000h	; 7ef2
	defb 000h,000h,000h	; 7ef5
	defb 000h,000h,000h	; 7ef8
	defb 000h,000h	; 7efb

; ----------------------------------------------------------------------
; DATOS sonido_7ee0: El sonido que pide 0x6471
;   0x7efd..0x7f0a  (13 bytes)
DATA_sonido_7ee0:
	defb 077h,0c0h,002h	; 7efd
	defb 05fh,0c0h,002h	; 7f00
	defb 077h,0c0h,002h	; 7f03
	defb 05fh,0c0h,002h	; 7f06
	defb 0ffh	; 7f09

; ----------------------------------------------------------------------
; DATOS sonido_7eed: El ultimo programa de sonido, el que pide 0x5D04 del
;   cartucho: dieciseis notas de tres bytes y el 0xFF de cierre en 0x7F3A
;   0x7f0a..0x7f3b  (49 bytes)
DATA_sonido_7eed:
	defb 060h,0eah,005h	; 7f0a
	defb 050h,0e2h,005h	; 7f0d
	defb 0e0h,0e2h,003h	; 7f10
	defb 040h,0e3h,003h	; 7f13
	defb 080h,0b3h,002h	; 7f16
	defb 050h,0b2h,002h	; 7f19
	defb 0b0h,0a3h,005h	; 7f1c
	defb 090h,0a2h,005h	; 7f1f
	defb 0d0h,0a2h,004h	; 7f22
	defb 0c0h,092h,004h	; 7f25
	defb 070h,092h,003h	; 7f28
	defb 0a0h,082h,003h	; 7f2b
	defb 0e0h,093h,008h	; 7f2e
	defb 0cch,083h,007h	; 7f31
	defb 080h,073h,007h	; 7f34
	defb 0c0h,073h,092h	; 7f37
	defb 0ffh	; 7f3a	DISCO: datos distintos del cartucho (datos sonido_7eed) (desde 0x7F3A, 198 bytes)

; ----------------------------------------------------------------------
; DATOS relleno_del_final_7F3B: parte (0x7F1E-0x7FE3 del cartucho) de
;   relleno_del_final: Los 226 bytes que sobran del cartucho, todos 0xFF. Aqui
;   es donde otros cartuchos de Konami llevan la marca oculta -el numero de
;   catalogo y el titulo en katakana, que descubrio Manuel Pazos-; Time Pilot
;   no la lleva (con 13 bytes distintos del cartucho)
;   0x7f3b..0x8000  (197 bytes)
DATA_relleno_del_final_7F3B:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f3b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f4b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f5b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f6b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f7b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f8b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f9b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fab  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fbb  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fcb  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fdb  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,093h,0b5h,0aah,081h,0b8h,099h,000h,0a0h	; 7feb  ................
	defb 081h,08fh,00ah,003h,0aah	; 7ffb
