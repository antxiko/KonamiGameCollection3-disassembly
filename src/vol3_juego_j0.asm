; ==========================================================================
; Konami Game Collection - vol3 - juego_j0 (se ejecuta en 0x4000)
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
L_6021:	equ 0x06021
L_AFC8:	equ 0x0afc8
L_B81A:	equ 0x0b81a

; ======================================================================
; CODIGO 0x4000..0x40af  (175 bytes)
; ======================================================================


L_4000:
	jp L_405F		;4000   ; DISCO: 12 bytes distintos del cartucho, con bytes de mas o de menos
L_4003:
	jp monta_el_cartel		;4003
L_4006:
	jp 00047h		;4006   ; BIOS WRTVDP - Writes data in the VDP-register | lo que si hace es escribir el registro: B el valor, C el numero
palabra_de_tabla_de_cuatro:		; Un `add a,a` suelto delante de la rutina de al lado: con el, las entradas de la tabla son de CUATRO bytes en vez de dos
	add a,a			;4009   ; se dobla A antes de que la de abajo lo vuelva a doblar
palabra_de_tabla:		; Devuelve en DE la palabra numero A de la tabla HL
	call indexa_palabras		;400a   ; HL += 2A
	ld e,(hl)			;400d   ; la palabra que sale, en DE
	inc hl			;400e
	ld d,(hl)			;400f
	ret			;4010
es_el_segundo_jugador:		; El bit 5 de (0xE002); vuelve con Z si NO lo es
	ld a,(0e002h)		;4011   ; el bit 5 de los bits de modo
	bit 5,a		;4014
	ret			;4016
indexa_palabras:		; HL += 2A
	add a,a			;4017   ; dobla A: entradas de dos bytes
suma_a_a_hl:		; HL += A, con el acarreo al alto
	add a,l			;4018   ; el acarreo, al alto
	ld l,a			;4019
	ret nc			;401a
	inc h			;401b
	ret			;401c
suma_a_a_de:		; DE += A, igual
	add a,e			;401d
	ld e,a			;401e
	ret nc			;401f
	inc d			;4020
	ret			;4021
el_uno_tiene_bomba:		; El bit 0 de (0xE078) o la bomba de (0xE087): vuelve con Z si el primer jugador puede hacer algo
	ld hl,0e087h		;4022
	ld a,(0e078h)		;4025
	and 001h		;4028
	or (hl)			;402a
	ret			;402b
el_dos_tiene_bomba:		; Lo mismo con el bit 1 y (0xE088)
	ld hl,0e088h		;402c
	ld a,(0e078h)		;402f
	and 002h		;4032
	or (hl)			;4034
	ret			;4035
donde_esta_la_nave_uno:		; Devuelve en HL la vertical y la horizontal enteras de la nave 1
	ld a,(0e0a1h)		;4036
	ld l,a			;4039
	ld a,(0e0a3h)		;403a
	ld h,a			;403d
	ret			;403e
donde_esta_la_nave_dos:		; Y las de la nave 2
	ld a,(0e0adh)		;403f
	ld l,a			;4042
	ld a,(0e0afh)		;4043
	ld h,a			;4046
	ret			;4047
cuantas_bombas:		; Dos con dos jugadores, una con uno
	call es_el_segundo_jugador		;4048
	ld b,002h		;404b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret nz			;404d
	dec b			;404e
	ret			;404f
cuantos_disparos:		; Seis con dos jugadores, dos con uno
	call es_el_segundo_jugador		;4050
	ld b,006h		;4053
	ret z			;4055
	ld b,002h		;4056
	ret			;4058
reparte_por_tabla:		; El `pop hl` recoge la tabla: es la direccion de retorno, o sea los bytes que van justo detras del `call`
	pop hl			;4059   ; la direccion de retorno ES la tabla
	call palabra_de_tabla		;405a   ; la entrada numero A
	ex de,hl			;405d   ; DISCO: 6 bytes distintos del cartucho, con bytes de mas o de menos (tras reparte_por_tabla) | y se salta ahi, con lo cual el `ret` de esa rutina vuelve a quien llamo
	jp (hl)			;405e
L_405F:
	di			;405f   ; lo primero, saber en que ranura esta este cartucho
	ld sp,0f300h		;4060
	ld hl,0e000h		;4063   ; la RAM del juego, de 0xE000 a 0xF100
	ld de,0e001h		;4066
	ld bc,010ffh		;4069
	xor a			;406c   ; a cero
	ld (hl),a			;406d
	ldir		;406e
	ld (0d507h),a		;4070   ; DISCO: 40 bytes distintos del cartucho, con bytes de mas o de menos (tras INIT)
	inc a			;4073
	ld (0e005h),a		;4074
	ld (0d506h),a		;4077
	call L_470B		;407a
	ld a,0c3h		;407d
	ld (0fd9ah),a		;407f
	ld hl,0c800h		;4082
	ld (0fd9bh),hl		;4085
	xor a			;4088
	ld (0e005h),a		;4089
	ld (0d506h),a		;408c
	call 0013eh		;408f   ; BIOS RDVDP - Reads VDP status register
	ei			;4092
L_4093:
	jr L_4093		;4093
L_4095:
	jp 0c877h		;4095
reparte_la_escena:		; Cuenta el cuadro y despacha por (0xE000)
	ld hl,0e003h		;4098   ; el contador de cuadros, que muchas cosas miran
	inc (hl)			;409b
	ld a,(0e000h)		;409c   ; la escena
	cp 003h		;409f   ; en las tres primeras -presentacion, titulo y arranque-
	jr nc,L_40A7		;40a1
	ld hl,043d0h		;40a3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | se apila 0x43D0, que remata el cuadro
	push hl			;40a6   ; y hara de direccion de retorno cuando la escena acabe
L_40A7:
	ld bc,(0e000h)		;40a7   ; C la escena y B el paso dentro de ella
	ld a,c			;40ab
	call reparte_por_tabla		;40ac   ; y a la que toque de las ocho de aqui abajo

; ----------------------------------------------------------------------
; DATOS tabla_de_escenas: Las ocho escenas del juego, y el `call 40ABh` de
;   0x416F del cartucho reparte por (0xE000): 0 presentacion, 1 el titulo, 2
;   la partida, 3 la fase superada, 4 empieza la fase, 5 el juego, 6 se acabo
;   y 7 el marcador final (con 14 bytes distintos del cartucho)
;   0x40af..0x40bf  (16 bytes)
DATA_tabla_de_escenas:
	defb 0bfh,040h,0eeh,040h,0f8h,040h,01ch,041h,04eh,041h,05fh,041h,02fh,042h,067h,042h	; 40af  .@.@.@.ANA_A/BgB	DISCO: datos distintos del cartucho (datos tabla_de_escenas) (desde 0x40B3, 2 bytes)

; ======================================================================
; CODIGO 0x40bf..0x4281  (450 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LAS OCHO ESCENAS. Cada una entra con B = (0xE001), el paso dentro de la escena, y encadena `djnz` para repartir: el paso 0 cae en la primera, el 1 en la segunda y asi. Al final casi todas pasan por 0x4117, que cuenta un paso mas.
; ----------------------------------------------------------------------
escena_0_la_presentacion:
	djnz L_40D2		;40bf   ; paso 0 y paso 2 para abajo, mas adelante
	ld a,(0e003h)		;40c1   ; el contador de cuadros
	rra			;40c4   ; uno de cada dos: el cartel baja a medio ritmo
	ret nc			;40c5
	call baja_un_paso		;40c6   ; una fila mas arriba
	ret nz			;40c9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | hasta que se acaben los catorce pasos
	ld de,047f4h		;40ca   ; y entonces el cartel de KONAMI
	call sube_bloque		;40cd
	jr pon_la_espera		;40d0   ; y 0x22 cuadros de espera
L_40D2:
	djnz L_40E0		;40d2   ; paso 2: espera y a la pantalla del titulo
	ld hl,0e004h		;40d4
	dec (hl)			;40d7   ; mientras quede espera, nada
	ret nz			;40d8
	call monta_el_titulo		;40d9   ; la pantalla del titulo entera
	xor a			;40dc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp empieza_la_escena_siguiente		;40dd   ; y a la escena 1 con el paso a cero
L_40E0:
	call escribe_los_registros_del_vdp		;40e0   ; EL PASO 0: los registros del VDP
	call limpia_la_pantalla		;40e3   ; pantalla limpia
	call sube_la_fuente		;40e6   ; la fuente
	call arranca_la_presentacion		;40e9   ; y el rotulo, arriba del todo, listo para bajar
	jr pasa_al_siguiente_paso		;40ec
escena_1_el_titulo:
	ld hl,0e004h		;40ee   ; la escena del titulo es solo esperar
	dec (hl)			;40f1
	jp nz,parpadea_la_eleccion		;40f2   ; mientras tanto, parpadea la eleccion
	jp pasa_a_la_escena_siguiente		;40f5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y al acabarse la espera, a jugar
escena_2_empieza_la_partida:
	djnz L_410B		;40f8   ; paso 0 al final, como siempre
	call gasta_el_guion_de_la_demostracion		;40fa   ; el aviso de que empieza
	call el_cuadro_de_juego		;40fd   ; y el marcador
	ld a,(0e077h)		;4100   ; si queda partida
	or a			;4103
	ret nz			;4104
L_4105:
	ld (0e000h),a		;4105   ; vuelta a la escena 0: la presentacion otra vez
	jp L_41E6		;4108
L_410B:
	call fondo_negro		;410b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | fondo negro
	call limpia_la_pantalla		;410e
	call arranca_la_demostracion		;4111   ; el rotulo de la fase
pon_la_espera:		; A cuadros de espera en (0xE004)
	ld (0e004h),a		;4114   ; A cuadros de espera
pasa_al_siguiente_paso:
	ld hl,0e001h		;4117   ; un paso mas
	inc (hl)			;411a
	ret			;411b
escena_3_fase_superada:
	djnz L_4139		;411c   ; paso 0 al final
	ld hl,0e004h		;411e
	dec (hl)			;4121
	jr z,pasa_al_siguiente_paso		;4122   ; acabada la espera, al paso siguiente
	call es_el_segundo_jugador		;4124   ; cada jugador tiene su rotulo
	ld de,04823h		;4127   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | el del primero
	jr z,L_412F		;412a
	ld de,0482eh		;412c   ; y el del segundo
L_412F:
	bit 2,(hl)		;412f   ; el bit 2 de la espera: asi el rotulo parpadea
	jp z,guion_de_texto		;4131   ; medio cuadro se escribe
	ld c,000h		;4134   ; y el otro medio se borra, pasando los codigos por `and 0`
	jp L_45EC		;4136
L_4139:
	djnz L_414A		;4139   ; paso 2 para abajo
	call empieza_una_partida_nueva		;413b   ; partida nueva
	call fondo_negro		;413e
	call limpia_la_pantalla		;4141
	call empieza_la_partida		;4144   ; y a montarla
	jp pasa_a_la_escena_siguiente		;4147
L_414A:
	ld a,050h		;414a   ; EL PASO 0: 0x50 cuadros de rotulo
	jr pon_la_espera		;414c
escena_4_monta_la_fase:
	call es_el_segundo_jugador		;414e   ; el segundo jugador
	jr z,L_4159		;4151
	ld a,(0e070h)		;4153   ; hereda las vidas del primero
	ld (0e073h),a		;4156
L_4159:
	call monta_el_decorado		;4159   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | los patrones, el color, los sprites y la primera pantalla
	jp pasa_a_la_escena_siguiente		;415c
escena_5_el_juego:
	ld a,(0ebfdh)		;415f   ; el aviso que este corriendo
	and 003h		;4162
	jp nz,L_4216		;4164   ; si hay uno, se atiende y se sale
	ld a,(0e006h)		;4167   ; el bit 7 del mando: la pausa
	and 080h		;416a   ; con el
	jr z,L_4184		;416c
	rlca			;416e   ; se apunta que hay pausa
	ld (0e05fh),a		;416f
	ld a,(0e079h)		;4172
	cpl			;4175   ; y se conmuta
	ld (0e079h),a		;4176
	and a			;4179   ; sin ella no suena nada
	jr z,L_4184		;417a
	ld a,0d5h		;417c
	call 0c82bh		;417e   ; DISCO: al gancho (pide_1) en vez de `call pide_un_sonido_si_se_juega` | y con ella, el pitido
	call borra_el_primer_sprite		;4181   ; y se borra el primer sprite
L_4184:
	ld a,(0e079h)		;4184   ; con la pausa puesta
	and a			;4187
	jr z,L_41B8		;4188
L_418A:
	call es_el_segundo_jugador		;418a   ; cada jugador tiene su rotulo de vidas
	ld de,04864h		;418d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | REST del primero
	jr z,L_4195		;4190
	ld de,0485dh		;4192   ; y del segundo
L_4195:
	call guion_a_la_pantalla		;4195   ; el guion al buffer de la pantalla
	call escribe_las_vidas		;4198   ; y las vidas que queden
L_419B:
	ld de,0486bh		;419b   ; STAGE
	call guion_a_la_pantalla		;419e
	call escribe_la_fase		;41a1   ; y el numero de fase
escribe_el_marcador:
	call es_el_segundo_jugador		;41a4   ; el marcador
	ld de,04847h		;41a7   ; HI SCORE y 1P SCORE
	jr z,L_41AF		;41aa
	ld de,0483ch		;41ac   ; o los tres, si juegan dos
L_41AF:
	call guion_a_la_pantalla		;41af
	call escribe_los_marcadores		;41b2   ; y las cifras
	jp sube_la_pantalla		;41b5   ; y todo eso a la VRAM de una vez
L_41B8:
	call el_cuadro_de_juego		;41b8   ; el cuadro de juego entero
	ld a,(0e07fh)		;41bb   ; si se acabo la partida
	and a			;41be
	jr z,L_41C6		;41bf
	call pasa_a_la_escena_siguiente		;41c1   ; se saltan dos escenas de golpe
	jr pasa_a_la_escena_siguiente		;41c4
L_41C6:
	ld hl,0e079h		;41c6   ; la cuenta atras de las dos naves
	ld ix,0ef80h		;41c9   ; los sprites del primero
	ld de,0e104h		;41cd   ; y sus variables
	ld b,002h		;41d0   ; los dos jugadores
	call cuenta_atras_de_los_dos		;41d2
	ld a,(0e07ah)		;41d5   ; mientras a alguno le quede algo
	or (hl)			;41d8
	ret nz			;41d9
	ld a,(0e077h)		;41da   ; o quede partida
	or a			;41dd
	ret nz			;41de
empieza_la_escena_siguiente:
	ld (0e004h),a		;41df   ; la espera a cero
pasa_a_la_escena_siguiente:
	ld hl,0e000h		;41e2   ; una escena mas
	inc (hl)			;41e5
L_41E6:
	xor a			;41e6   ; y su paso, a cero
	ld (0e001h),a		;41e7
	ret			;41ea
cuenta_atras_de_los_dos:		; Los dos jugadores, con IX en su bloque de sprites y DE en sus variables
	inc l			;41eb   ; el contador de la nave
	ld a,(hl)			;41ec
	and a			;41ed
	jr z,L_41FF		;41ee
	dec (hl)			;41f0   ; uno menos
	jr nz,L_41FF		;41f1
	ld a,0e0h		;41f3   ; y al llegar a cero, los sprites de la nave se apartan
	ld (ix+000h),a		;41f5
	ld (ix+004h),a		;41f8
	ld (ix+010h),a		;41fb
	ld (de),a			;41fe
L_41FF:
	ld de,0e114h		;41ff   ; las variables del segundo
	ld ix,0ef88h		;4202   ; y sus sprites
	djnz cuenta_atras_de_los_dos		;4206
	ret			;4208
borra_el_primer_sprite:
	ld a,0d0h		;4209   ; 0xD0 en la Y del primer sprite corta la lista entera
	ld hl,03b00h		;420b
	call 0004dh		;420e   ; BIOS WRTVRM - Writes data in VRAM
	ld d,014h		;4211   ; y se borran veinte casillas
	jp borra_el_marco		;4213
L_4216:
	rra			;4216   ; el bit 0 del aviso
	jr nc,L_4223		;4217
	ld (0e004h),a		;4219   ; espera a cero
	ld a,002h		;421c
	ld (0ebfdh),a		;421e   ; y el aviso pasa a 2
	jr borra_el_primer_sprite		;4221
L_4223:
	ld hl,0e004h		;4223
	dec (hl)			;4226   ; mientras dure la espera
	jp nz,L_418A		;4227   ; se sigue pintando el marcador
	xor a			;422a
	ld (0ebfdh),a		;422b   ; y al acabarse, el aviso fuera
	ret			;422e
escena_6_se_acabo:
	djnz L_4247		;422f   ; paso 0 al final
	ld a,(0e006h)		;4231   ; los dos mandos
	ld hl,0e008h		;4234
	or (hl)			;4237
	and 010h		;4238   ; el gatillo: se puede saltar la espera
	jp nz,pasa_al_siguiente_paso		;423a
	ld hl,0e004h		;423d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec (hl)			;4240   ; o esperar a que se acabe
	jp z,pasa_al_siguiente_paso		;4241
	jp L_419B		;4244   ; mientras tanto, el marcador
L_4247:
	djnz L_4257		;4247   ; paso 2 para abajo
	ld hl,0e002h		;4249   ; los bits de modo
	ld a,(hl)			;424c
	and 09fh		;424d   ; fuera los bits 5 y 6: se acabo lo de dos jugadores
	ld (hl),a			;424f
	xor a			;4250
	ld (0f0ffh),a		;4251   ; y la marca de partida empezada
	jp L_4105		;4254
L_4257:
	call aparta_los_sprites		;4257   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los sprites fuera
	ld hl,0ec40h		;425a   ; el buffer de la pantalla
	ld de,02018h		;425d   ; se limpia entero
	call borra_un_cuadro		;4260
	xor a			;4263
	jp pon_la_espera		;4264   ; y sin espera
escena_7_el_marcador_final:
	push bc			;4267   ; el marcador se sube en cada cuadro
	call sube_la_pantalla		;4268
	pop bc			;426b
	djnz $+42		;426c   ; paso 2 para abajo
	ld hl,0ebf7h		;426e   ; lo que dura la animacion
	dec (hl)			;4271
	jr z,L_4278		;4272   ; al acabarse, otra vuelta
	ld b,001h		;4274
	jr $+54		;4276
L_4278:
	call aparta_los_sprites		;4278   ; los sprites fuera
	ld hl,04290h		;427b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y el estado inicial del guion
	jp L_43A7		;427e

; ----------------------------------------------------------------------
; DATOS guion_de_la_nave_del_marcador: El que gasta la escena 7, el marcador
;   final
;   0x4281..0x4290  (15 bytes)
DATA_guion_de_la_nave_del_marcador:
	defb 003h	; 4281
	defb 021h	; 4282
	defb 044h	; 4283
	defb 082h	; 4284
	defb 005h	; 4285
	defb 023h	; 4286
	defb 046h	; 4287
	defb 084h	; 4288
	defb 007h	; 4289
	defb 025h	; 428a
	defb 048h	; 428b
	defb 086h	; 428c
	defb 009h	; 428d
	defb 027h	; 428e
	defb 04ah	; 428f

; ----------------------------------------------------------------------
; DATOS estado_inicial_del_marcador: Los seis bytes que 0x433E del cartucho
;   copia a 0xEBF7. Los dos ultimos son 44 43, o sea el puntero a 0x4281 de
;   aqui arriba (con sus punteros recolocados)
;   0x4290..0x4296  (6 bytes)
DATA_estado_inicial_del_marcador:
	defb 051h,003h,08ch,0edh	; 4290
	defw 04281h	; 4294  -> DATA_guion_de_la_nave_del_marcador

; ======================================================================
; CODIGO 0x4296..0x43b2  (284 bytes)
; ======================================================================


L_4296:
	djnz L_4305		;4296   ; paso 0 al final
	ld hl,0ebf7h		;4298   ; la cuenta del cartel
	dec (hl)			;429b
	jr nz,L_42AA		;429c
	ld de,04873h		;429e   ; el CONGRATULATION!
	call guion_a_la_pantalla		;42a1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call escribe_el_marcador		;42a4   ; y los puntos
	jp pasa_al_siguiente_paso		;42a7
L_42AA:
	ld b,000h		;42aa
L_42AC:
	ld hl,0ebf8h		;42ac   ; el reloj del paso
	dec (hl)			;42af
	ld a,(hl)			;42b0
	ld c,a			;42b1
	and 01fh		;42b2   ; los cinco bits bajos: lo que dura
	jr nz,dibuja_la_nave_que_cruza		;42b4
	ld hl,(0ebfbh)		;42b6   ; y al acabarse, el paso siguiente del guion
	inc hl			;42b9
	ld (0ebfbh),hl		;42ba
	ld a,(hl)			;42bd
	ld (0ebf8h),a		;42be
dibuja_la_nave_que_cruza:
	xor a			;42c1   ; sin paso, no se dibuja
	dec b			;42c2   ; el paso, uno menos
	ld b,a			;42c3   ; las dos de abajo, en blanco
	ld d,a			;42c4
	ld e,a			;42c5
	jr nz,escribe_las_cuatro_casillas		;42c6
	ld de,07475h		;42c8   ; las casillas de la estela
	ld a,(0ebf7h)		;42cb   ; el bit 0 del estado: dos parejas de dibujos
	rra			;42ce
	ld a,070h		;42cf   ; la de la izquierda
	ld b,071h		;42d1   ; y la de la derecha
	jr c,escribe_las_cuatro_casillas		;42d3
	ld a,072h		;42d5   ; la otra pareja
	ld b,073h		;42d7
escribe_las_cuatro_casillas:
	ld hl,(0ebf9h)		;42d9   ; donde va
	ld (hl),a			;42dc   ; las dos casillas de arriba
	inc hl			;42dd
	ld (hl),b			;42de   ; y la de la derecha
	ld a,01fh		;42df   ; y 0x1F mas alla, o sea la fila de abajo
	call suma_a_a_hl		;42e1
	ld (hl),d			;42e4   ; la de abajo a la izquierda
	inc hl			;42e5
	ld (hl),e			;42e6   ; y la de abajo a la derecha
	ld a,c			;42e7   ; los tres bits altos: por donde tira
	and 0e0h		;42e8
	ld de,00002h		;42ea   ; a la derecha
	jr z,L_42FD		;42ed
	cp 020h		;42ef
	ld e,040h		;42f1   ; hacia abajo, dos filas
	jr z,L_42FD		;42f3
	cp e			;42f5
	ld de,0fffeh		;42f6   ; a la izquierda
	jr z,L_42FD		;42f9
	ld e,0c0h		;42fb   ; y hacia arriba
L_42FD:
	ld hl,(0ebf9h)		;42fd
	add hl,de			;4300
	ld (0ebf9h),hl		;4301
	ret			;4304
L_4305:
	ld hl,(0ebf4h)		;4305   ; por donde va la nave
	inc hl			;4308   ; una casilla mas
	ld (0ebf4h),hl		;4309
	djnz L_4337		;430c   ; paso 2 para abajo
	ld de,00400h		;430e   ; y al llegar a 0x400, se acabo
	rst 20h			;4311
	jp z,pasa_al_siguiente_paso		;4312
L_4315:
	ld hl,0ebf3h		;4315   ; el paso siguiente
	inc (hl)			;4318
	ld a,(hl)			;4319
	sub 012h		;431a
	ret nz			;431c
	ld (hl),a			;431d
	ld hl,0ec40h		;431e
	ld bc,00300h		;4321
L_4324:
	ld a,(hl)			;4324   ; las casillas de la estela
	cp 070h		;4325   ; de la 0x70 a la 0x73
	jr c,L_432F		;4327
	cp 074h		;4329
	jr nc,L_432F		;432b
	xor 002h		;432d   ; se les da la vuelta con el bit 1
L_432F:
	ld (hl),a			;432f   ; y se escriben
	inc hl			;4330
	dec bc			;4331
	ld a,c			;4332
	or b			;4333
	jr nz,L_4324		;4334
	ret			;4336
L_4337:
	djnz L_437C		;4337
	ld a,l			;4339   ; cada dieciseis casillas
	and 00fh		;433a
	jr nz,L_4315		;433c
	ld hl,0ece6h		;433e   ; se sube una fila entera del buffer
	ld de,0ecc6h		;4341
	ld b,00fh		;4344
L_4346:
	push bc			;4346   ; veinte casillas de la fila
	ld bc,00014h		;4347   ; veinte casillas por fila
	ldir		;434a
	pop bc			;434c
	ld a,00ch		;434d
	call suma_a_a_de		;434f   ; doce mas: hasta el borde
	ld hl,00020h		;4352   ; y la fila siguiente
	add hl,de			;4355
	djnz L_4346		;4356
	ex de,hl			;4358
	ld b,014h		;4359   ; veinte casillas
	xor a			;435b
pinta_el_cartel_del_final:
	ld (hl),a			;435c
	inc hl			;435d   ; la fila siguiente
	djnz pinta_el_cartel_del_final		;435e
	ld hl,0ebf6h		;4360   ; el paso del cartel
	inc (hl)			;4363
	ld a,(hl)			;4364
	cp 00dh		;4365   ; y con trece se acabo
	jp z,pasa_al_siguiente_paso		;4367
	dec a			;436a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,04885h		;436b   ; la tabla de los doce rotulos
	call palabra_de_tabla		;436e
	ld a,(de)			;4371
	ld hl,0eea0h		;4372   ; en su sitio del buffer
	call suma_a_a_hl		;4375
	inc de			;4378
	jp L_456C		;4379
L_437C:
	djnz L_4399		;437c   ; paso 3
	ld de,009c0h		;437e   ; al llegar a 0x9C0
	rst 20h			;4381
	jr nz,L_438C		;4382
	ld a,0f7h		;4384   ; se calla la musica
	ld (0e05eh),a		;4386
	jp L_4315		;4389
L_438C:
	ld a,(0e012h)		;438c   ; y con el canal libre
	and a			;438f
	jr nz,L_4315		;4390
	ld hl,00206h		;4392   ; se pasa a la escena 2 paso 6
	ld (0e000h),hl		;4395
	ret			;4398
L_4399:
	ld hl,00380h		;4399
	ld a,020h		;439c
	ld bc,00030h		;439e
	call rellena_los_tres_bancos		;43a1
	ld hl,043cah		;43a4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_43A7:
	ld de,0ebf7h		;43a7
	ld bc,00006h		;43aa
	ldir		;43ad
	jp pasa_al_siguiente_paso		;43af

; ----------------------------------------------------------------------
; DATOS guion_de_la_nave_de_la_fase: El de la escena 3, cuando se pasa de fase
;   0x43b2..0x43ca  (24 bytes)
DATA_guion_de_la_nave_de_la_fase:
	defb 02bh	; 43b2
	defb 00fh	; 43b3
	defb 08bh	; 43b4
	defb 04eh	; 43b5
	defb 02ah	; 43b6
	defb 00dh	; 43b7
	defb 089h	; 43b8
	defb 04ch	; 43b9
	defb 028h	; 43ba
	defb 00bh	; 43bb
	defb 087h	; 43bc
	defb 04ah	; 43bd
	defb 026h	; 43be
	defb 009h	; 43bf
	defb 085h	; 43c0
	defb 048h	; 43c1
	defb 024h	; 43c2
	defb 007h	; 43c3
	defb 083h	; 43c4
	defb 046h	; 43c5
	defb 022h	; 43c6
	defb 005h	; 43c7
	defb 081h	; 43c8
	defb 045h	; 43c9

; ----------------------------------------------------------------------
; DATOS estado_inicial_de_la_fase: Y su estado, con el puntero a 0x43B2 (con
;   sus punteros recolocados)
;   0x43ca..0x43d0  (6 bytes)
DATA_estado_inicial_de_la_fase:
	defb 0c1h,02bh,040h,0ech	; 43ca
	defw 043b2h	; 43ce  -> DATA_guion_de_la_nave_de_la_fase

; ======================================================================
; CODIGO 0x43d0..0x4462  (146 bytes)
; ======================================================================


L_43D0:
	call lee_el_mando_del_uno		;43d0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el mando del primer jugador
	push af			;43d3
	call lee_el_mando_del_dos		;43d4   ; y el del segundo
	pop hl			;43d7
	or h			;43d8   ; juntos
	ld hl,0e061h		;43d9   ; y las teclas
	call guarda_lo_que_acaba_de_pulsarse		;43dc
	and 03fh		;43df   ; sin gatillo ni START no hay nada que hacer
	ret z			;43e1
	ld hl,0e004h		;43e2   ; la espera, a cero
	ld (hl),000h		;43e5
	ld l,(hl)			;43e7   ; y ese cero es tambien el paso: L pasa a valer 0
	ld de,0e062h		;43e8
	ld b,(hl)			;43eb
	djnz L_442D		;43ec   ; con el paso a 1 -o sea en el titulo-, se empieza
	and 030h		;43ee   ; los bits 4 y 5: el gatillo de verdad
	jr z,L_4437		;43f0
	ld a,(de)			;43f2   ; donde este la eleccion
	or a			;43f3
	ld a,040h		;43f4   ; arriba, un jugador
	jr z,L_43FA		;43f6
	ld a,060h		;43f8   ; abajo, dos
L_43FA:
	ld (0e002h),a		;43fa   ; y eso son los bits de modo
	ld (hl),003h		;43fd   ; escena 3
	inc hl			;43ff
	ld c,000h		;4400   ; con el paso a cero
	ld (hl),c			;4402
	dec c			;4403
	call marca_la_eleccion		;4404   ; y se calla el sonido
	ld a,(0e060h)		;4407   ; los bits de servicio
	and 020h		;440a
	jr z,L_4426		;440c
	call es_el_segundo_jugador		;440e   ; solo para el primer jugador
	jr nz,L_4426		;4411
	ld a,(0e063h)		;4413   ; lo que se haya pulsado
	ld c,002h		;4416
	cp c			;4418
	jr z,L_4428		;4419
	dec c			;441b
	cp 080h		;441c
	jr z,L_4428		;441e
	cp 010h		;4420
	ld c,004h		;4422
	jr z,L_4428		;4424
L_4426:
	ld c,000h		;4426
L_4428:
	ld a,c			;4428
	ld (0f0ffh),a		;4429   ; va a 0xF0FF, que es donde se apunta el truco
	ret			;442c
L_442D:
	ld (hl),001h		;442d   ; en la presentacion, el gatillo salta al titulo
	ld a,0f7h		;442f   ; se calla el sonido
	call 0c877h		;4431   ; DISCO: al gancho (pide_2) en vez de `call pide_un_sonido`
	jp monta_el_titulo		;4434   ; y se monta el titulo de golpe
L_4437:
	ld a,(de)			;4437   ; fuera del titulo, el gatillo solo mueve la eleccion
	xor 001h		;4438
	ld (de),a			;443a
	ret			;443b
empieza_una_partida_nueva:
	ld hl,0e068h		;443c   ; toda la RAM de partida, de 0xE068 a 0xF000
	ld de,0e069h		;443f
	ld bc,00f98h		;4442
	ld (hl),000h		;4445   ; a cero
	ldir		;4447
	call es_el_segundo_jugador		;4449   ; cada jugador tiene su tanda de arranque
	ld hl,04462h		;444c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr z,L_4454		;444f
	ld hl,0446ah		;4451
L_4454:
	ld de,0e070h		;4454
	ld c,008h		;4457
	ldir		;4459   ; los ocho bytes a sus variables
	ld a,(0e076h)		;445b   ; y la fase, tambien aparte
	ld (0e07dh),a		;445e
	ret			;4461

; ----------------------------------------------------------------------
; DATOS partida_nueva_del_uno: Los ocho bytes que 0x4459 copia a 0xE070 al
;   empezar: las vidas, la fase y los contadores
;   0x4462..0x446a  (8 bytes)
DATA_partida_nueva_del_uno:
	defb 002h	; 4462
	defb 010h	; 4463
	defb 000h	; 4464
	defb 000h	; 4465
	defb 000h	; 4466
	defb 000h	; 4467
	defb 001h	; 4468
	defb 001h	; 4469

; ----------------------------------------------------------------------
; DATOS partida_nueva_del_dos: Lo mismo para el segundo jugador; 0x4449 elige
;   entre los dos
;   0x446a..0x4472  (8 bytes)
DATA_partida_nueva_del_dos:
	defb 002h	; 446a
	defb 010h	; 446b
	defb 000h	; 446c
	defb 002h	; 446d
	defb 010h	; 446e
	defb 000h	; 446f
	defb 001h	; 4470
	defb 003h	; 4471

; ======================================================================
; CODIGO 0x4472..0x4731  (703 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA PUNTUACION, QUE VA EN BCD. Tres bytes por jugador -seis cifras- sumados con `daa`, con tope en 999999 y una vida extra cada vez que se cruza el escalon que guarda 0xE075. Cada jugador entra por su puerta: 0x4472 el primero y 0x447C el segundo.
; ----------------------------------------------------------------------
suma_al_primero:
	ld l,c			;4472   ; lo que se suma, que viene en BC
	ld h,b			;4473
	ld bc,0e06dh		;4474   ; la puntuacion del primero
	ld de,0e072h		;4477   ; y su escalon de vida extra
	jr L_4484		;447a
suma_al_segundo:
	ld l,c			;447c
	ld h,b			;447d
	ld bc,0e069h		;447e   ; la del segundo
	ld de,0e075h		;4481
L_4484:
	ld a,(0e002h)		;4484   ; el bit 6 de los bits de modo
	add a,a			;4487
	ret p			;4488   ; con el a cero no se puntua: es la demostracion
	ld a,(bc)			;4489   ; las dos cifras bajas
	add a,l			;448a
	daa			;448b   ; en decimal
	ld (bc),a			;448c
	inc c			;448d
	ld a,(bc)			;448e   ; las de en medio
	adc a,h			;448f
	daa			;4490
	ld (bc),a			;4491
	ld l,a			;4492
	inc c			;4493
	ld a,(bc)			;4494   ; y las altas
	adc a,000h		;4495
	daa			;4497
	ld (bc),a			;4498
	ld h,a			;4499
	jr nc,L_44A6		;449a   ; si se pasa de 999999
	ld hl,09999h		;449c   ; se clava ahi
	ld (0e064h),hl		;449f
	ld (0e066h),hl		;44a2
	ret			;44a5
L_44A6:
	push bc			;44a6   ; el escalon de la vida extra
	ld a,(de)			;44a7   ; el escalon, en BCD
	ld b,a			;44a8
	dec de			;44a9
	ld a,(de)			;44aa
	ld c,a			;44ab
	and a			;44ac   ; menos la puntuacion
	sbc hl,bc		;44ad   ; hasta llegar a el no hay nada
	jr c,L_44D1		;44af
	ld a,010h		;44b1   ; y al pasarlo, el escalon sube 0x1000
	add a,c			;44b3   ; el byte bajo mas 0x10
	daa			;44b4
	ld (de),a			;44b5
	ld l,a			;44b6   ; a salvo para el `or`
	inc de			;44b7
	ld a,000h		;44b8   ; y el alto, con el acarreo
	adc a,b			;44ba
	daa			;44bb
	ld (de),a			;44bc
	or l			;44bd   ; con los dos a cero, desbordo
	jr nz,L_44C3		;44be
	ld a,0a0h		;44c0   ; y al desbordar se pone en 0xA0
	ld (de),a			;44c2
L_44C3:
	dec de			;44c3   ; dos bytes atras: las vidas
	dec de			;44c4
	ld a,(de)			;44c5   ; las vidas
	cp 099h		;44c6   ; con 99 ya no caben mas
	jr z,L_44D1		;44c8
	add a,001h		;44ca   ; una mas
	daa			;44cc
	ld (de),a			;44cd
	call musica_de_vida_extra		;44ce   ; y suena el aviso
L_44D1:
	pop hl			;44d1
	ld b,004h		;44d2   ; cuatro cifras del record
	ld de,0e067h		;44d4   ; el record
	ld c,l			;44d7   ; y la puntuacion
L_44D8:
	ld a,(de)			;44d8   ; se compara con la puntuacion
	sub (hl)			;44d9
	jr c,L_44E1		;44da
	ret nz			;44dc   ; si el record gana, nada
	dec l			;44dd
	dec e			;44de
	djnz L_44D8		;44df
L_44E1:
	ld l,c			;44e1   ; y si no, la puntuacion pasa a ser el record
	ld bc,00003h		;44e2
	ld e,067h		;44e5
	lddr		;44e7
	ret			;44e9
escribe_los_marcadores:
	ld de,0e067h		;44ea   ; el marcador del primer jugador
	ld hl,0ed51h		;44ed   ; en su sitio del buffer
	call escribe_cuatro_cifras		;44f0
	call es_el_segundo_jugador		;44f3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y si juegan dos
	ld hl,0ee51h		;44f6   ; tambien el del segundo
	ld e,06bh		;44f9   ; y su puntuacion
	call nz,escribe_cuatro_cifras		;44fb
	ld hl,0edb1h		;44fe   ; y el record, que siempre se pinta
	ld e,06fh		;4501   ; el record vive en 0xE06F
escribe_cuatro_cifras:
	ld b,004h		;4503   ; cuatro bytes: ocho cifras
	jr escribe_cifras		;4505
escribe_la_fase:
	ld hl,0ecf2h		;4507   ; la fase
	ld de,0e07dh		;450a   ; y el numero de fase
	jr escribe_una_cifra		;450d
escribe_las_vidas:
	ld hl,0ee91h		;450f   ; las vidas del segundo
	ld de,0e073h		;4512   ; y sus vidas
	call es_el_segundo_jugador		;4515
	call nz,escribe_una_cifra		;4518   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0edf1h		;451b   ; y las del primero
	ld e,070h		;451e   ; y las vidas del primero
escribe_una_cifra:
	ld b,001h		;4520   ; una sola cifra
escribe_cifras:
	ld c,000h		;4522   ; sin ceros a la izquierda todavia
L_4524:
	ld a,(de)			;4524   ; el byte en BCD
	rra			;4525   ; la cifra alta
	rra			;4526
	rra			;4527
	rra			;4528
	and 00fh		;4529   ; en binario
	jr z,L_452F		;452b   ; mientras sea cero y no haya salido ninguna cifra
	ld c,0ffh		;452d   ; en cuanto sale una, se dejan de comer ceros
L_452F:
	add a,010h		;452f   ; el codigo de la casilla del digito
	and c			;4531   ; y con C a cero, la casilla se queda en blanco
	ld (hl),a			;4532
	inc hl			;4533   ; la casilla siguiente
	djnz L_4538		;4534   ; y si era la ultima
	ld c,0ffh		;4536   ; la cifra baja ya no se come
L_4538:
	inc b			;4538   ; se deshace el `djnz`
	ld a,(de)			;4539   ; la cifra baja
	and 00fh		;453a
	jr z,L_4540		;453c
	ld c,0ffh		;453e
L_4540:
	add a,010h		;4540
	and c			;4542
	ld (hl),a			;4543   ; la casilla
	dec e			;4544   ; y al byte anterior, que las cifras van al reves
	inc hl			;4545
	djnz L_4524		;4546
	ret			;4548
descomprime_el_mapa:
	ld de,0e400h		;4549   ; el mapa se descomprime a la RAM
	ld hl,06cb4h		;454c   ; el guion, que es una lista de tramos
	push hl			;454f   ; y se apila para el bucle
el_siguiente_tramo:
	pop hl			;4550
	ld a,(hl)			;4551   ; el tramo que toca
	inc a			;4552   ; 0xFF y se acabo el mapa
	ret z			;4553
	dec a			;4554
	inc hl			;4555
	push hl			;4556   ; el guion, a salvo
	ld hl,06d41h		;4557   ; la tabla de tramos
	call suma_a_a_hl		;455a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la entrada de la tabla
	ld a,(hl)			;455d   ; y su direccion
	inc hl			;455e
	ld h,(hl)			;455f
	ld l,a			;4560
copia_el_tramo:
	ld a,(hl)			;4561   ; cada tramo es una lista de codigos de fila
	inc a			;4562   ; hasta su propio 0xFF
	jr z,el_siguiente_tramo		;4563
	ldi		;4565   ; y se copian tal cual
	jr copia_el_tramo		;4567
guion_a_la_pantalla:
	call saca_el_destino_del_bloque		;4569   ; el destino sale del propio guion
L_456C:
	ld a,(de)			;456c
	inc de			;456d
	ld b,a			;456e
	inc b			;456f   ; 0xFF acaba
	ret z			;4570
	inc b			;4571   ; 0xFE cambia de sitio
	jr z,guion_a_la_pantalla		;4572
	ld (hl),a			;4574   ; y lo demas son codigos de casilla
	inc hl			;4575
	jr L_456C		;4576
borra_el_marco:
	ld hl,0ecc6h		;4578   ; el marco del cuadro de juego
	ld e,010h		;457b
borra_un_cuadro:
	ld c,000h		;457d   ; D filas de B casillas
	ld b,d			;457f
	push hl			;4580
L_4581:
	ld (hl),c			;4581
	inc hl			;4582
	djnz L_4581		;4583
	pop hl			;4585
	ld a,020h		;4586
	call suma_a_a_hl		;4588   ; y la fila de abajo
	dec e			;458b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr nz,borra_un_cuadro		;458c
	ret			;458e
limpia_la_pantalla:
	call aparta_los_sprites		;458f   ; los sprites fuera
	ld hl,03800h		;4592   ; y la tabla de nombres a cero
	ld bc,00300h		;4595
	xor a			;4598
	jp 00056h		;4599   ; BIOS FILVRM - Fills VRAM with value
prepara_la_escritura:		; SETWRT y deja en C el puerto de datos del VDP
	call 00053h		;459c   ; BIOS SETWRT - Enables VDP to write | el puerto de datos del VDP, que la BIOS deja en 0x0007
	ld a,(00007h)		;459f
	ld c,a			;45a2
	ret			;45a3
saca_el_destino_del_bloque:		; Los dos primeros bytes de un bloque son su direccion de VRAM
	ex de,hl			;45a4   ; se cambian, se lee la palabra
	ld e,(hl)			;45a5
	inc hl			;45a6
	ld d,(hl)			;45a7
	ex de,hl			;45a8
	inc de			;45a9   ; y el puntero queda pasado los dos bytes
	ret			;45aa
sube_la_pantalla:		; Los 768 bytes del buffer de 0xEC40 a la tabla de nombres, de 0x40 en 0x40
	ld hl,03800h		;45ab   ; la tabla de nombres
	call prepara_la_escritura		;45ae
	ld hl,0ec40h		;45b1   ; desde el buffer de RAM
	ld a,018h		;45b4   ; 24 filas
	ld d,040h		;45b6   ; de 0x40 bytes... que son dos de 0x20
L_45B8:
	ld b,d			;45b8
L_45B9:
	outi		;45b9   ; y salen por el puerto sin pasar por la BIOS
	djnz L_45B9		;45bb
	dec a			;45bd
	jr nz,L_45B8		;45be
	ret			;45c0
rellena_los_tres_bancos:		; El FILVRM de la BIOS repetido en los tres bancos de SCREEN 2
	ld d,003h		;45c1   ; los tres bancos de SCREEN 2
L_45C3:
	push bc			;45c3
	push de			;45c4
	call 00056h		;45c5   ; BIOS FILVRM - Fills VRAM with value
	ld de,00800h		;45c8   ; 0x800 mas arriba cada vez
	add hl,de			;45cb
	pop de			;45cc
	pop bc			;45cd
	dec d			;45ce
	jr nz,L_45C3		;45cf
	ret			;45d1

; ----------------------------------------------------------------------
; EL DESCOMPRESOR. Todo lo que este cartucho mete en la VRAM pasa por aqui. El formato, leido en 0x465C: un 0x00 acaba; un byte menor que 0x80 es una REPETICION -el byte siguiente, tantas veces-; el 0x80 exacto cambia el destino, que viene en las dos siguientes, y de paso apaga el filtro; y cualquier otro son (n & 0x7F) bytes LITERALES. Y cada byte que sale pasa por el filtro de 0x46C3, que mira el registro C: con el bit 0 el byte se invierte bit a bit -el espejo horizontal, que es como se guarda media nave y se calcula la otra mitad- y con el bit 7 se permutan los colores.
; ----------------------------------------------------------------------
sube_espejado:		; Tres bancos, con el espejo puesto (C=1)
	ld c,001h		;45d2
	jr sube_tres_bancos		;45d4
sube_tal_cual:		; Tres bancos, sin filtro
	ld c,000h		;45d6
sube_tres_bancos:		; Con el filtro que le den en C
	ld b,003h		;45d8
L_45DA:
	push bc			;45da   ; tres bancos
	push de			;45db
	push hl			;45dc
	call sube_bloque_a_hl		;45dd   ; el bloque
	pop hl			;45e0
	ld a,008h		;45e1   ; 0x800 mas arriba cada vez
	add a,h			;45e3
	ld h,a			;45e4
	pop de			;45e5
	pop bc			;45e6
	djnz L_45DA		;45e7
	ret			;45e9
guion_de_texto:		; Una direccion de VRAM, los codigos que van ahi, 0xFE para saltar a otra y 0xFF para acabar
	ld c,0ffh		;45ea   ; C a 0xFF: los codigos pasan enteros
L_45EC:
	call saca_el_destino_del_bloque		;45ec   ; y el destino, del propio guion
L_45EF:
	ld a,(de)			;45ef
	inc de			;45f0
	ld b,a			;45f1
	inc b			;45f2   ; 0xFF acaba
	ret z			;45f3
	inc b			;45f4   ; 0xFE salta a otra direccion
	jr z,L_45EC		;45f5
	and c			;45f7   ; `and c`: con C a cero el codigo se convierte en la casilla vacia, y asi el mismo guion sirve para BORRAR el rotulo
	call 0004dh		;45f8   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;45fb
	jr L_45EF		;45fc
aparta_los_sprites:		; Y = 0xE0 en los 32 sprites del buffer: fuera de la pantalla
	ld hl,0ef80h		;45fe   ; los 32 sprites del buffer
	ld b,020h		;4601
L_4603:
	ld (hl),0e0h		;4603   ; Y = 0xE0, que en el TMS9918 es "fuera de la pantalla"
	ld a,004h		;4605   ; de cuatro en cuatro
	add a,l			;4607
	ld l,a			;4608
	djnz L_4603		;4609

; ----------------------------------------------------------------------
; LA RUEDA DE SPRITES. El TMS9918 solo pinta cuatro sprites por linea y descarta los de indice mas alto, asi que un juego con muchos enemigos parpadea siempre en los mismos. Aqui los cuatro primeros -las naves y sus disparos- van fijos a 0x3B00, y los VEINTIOCHO restantes se suben en un ORDEN QUE ROTA: (0xE00F) avanza 0x10 en cada cuadro y da la vuelta al llegar a 0x1E, y dentro del bucle el paso es 0x44. Asi ningun enemigo se queda sin pintar dos cuadros seguidos, y lo que se ve no es una desaparicion sino un parpadeo repartido.
; ----------------------------------------------------------------------
sube_los_sprites:
	ld hl,03b00h		;460b   ; los cuatro primeros sprites, siempre en cabeza
	call prepara_la_escritura		;460e
	ld hl,0ef80h		;4611
	ld b,010h		;4614   ; 16 bytes = 4 sprites
	di			;4616   ; el `outi` no admite interrupcion por medio
L_4617:
	outi		;4617
	djnz L_4617		;4619
	ei			;461b
	ld hl,03b08h		;461c   ; y a partir del quinto
	call prepara_la_escritura		;461f
	ld hl,0e00fh		;4622   ; por donde va la rueda
	ld a,(hl)			;4625
	add a,010h		;4626   ; 0x10 mas en cada cuadro
	ld d,a			;4628
	sub 01eh		;4629   ; y al pasarse de 0x1E, vuelta a empezar
	jr nc,L_462E		;462b
	ld a,d			;462d
L_462E:
	ld (hl),a			;462e
	add a,a			;462f   ; por cuatro: cada sprite ocupa cuatro bytes
	add a,a			;4630
	ld e,01eh		;4631   ; veintiocho sprites
L_4633:
	ld hl,0ef88h		;4633   ; el buffer, desde el quinto
	ld d,a			;4636
	add a,l			;4637
	ld l,a			;4638
	ld b,008h		;4639   ; dos sprites por vuelta
	di			;463b
L_463C:
	outi		;463c
	djnz L_463C		;463e
	ei			;4640
	ld a,d			;4641
	add a,044h		;4642   ; 0x44 adelante, que es 17 sprites
	ld d,a			;4644
	sub 078h		;4645   ; dando la vuelta a los 0x78
	jr nc,L_464A		;4647
	ld a,d			;4649
L_464A:
	dec e			;464a
	jr nz,L_4633		;464b
	ret			;464d
sube_bloque:		; El destino viene DENTRO del bloque
	ld c,000h		;464e   ; sin filtro
	call saca_el_destino_del_bloque		;4650   ; y el destino, del bloque
sube_bloque_a_hl:		; Con el destino ya en HL
	call 00053h		;4653   ; BIOS SETWRT - Enables VDP to write | SETWRT deja el puerto listo
	exx			;4656   ; el juego de registros de repuesto guarda el puerto
	ld a,(00007h)		;4657
	ld c,a			;465a
	exx			;465b
L_465C:
	ld a,(de)			;465c   ; el byte de mando
	and a			;465d   ; 0x00 acaba
	ret z			;465e
	inc de			;465f
	ld b,a			;4660
	and 07fh		;4661   ; se le quita el bit 7
	cp b			;4663   ; si no cambia, es que el bit 7 estaba a cero: REPETICION
	jr z,L_4675		;4664
	and a			;4666   ; y si lo que queda es cero, o sea 0x80 exacto
	jr z,sube_bloque		;4667   ; se cambia de destino
	ld b,a			;4669   ; y si no, son B bytes literales
L_466A:
	call filtro_del_byte		;466a   ; cada uno pasa por el filtro
	exx			;466d
	out (c),a		;466e   ; y sale por el puerto
	exx			;4670
	djnz L_466A		;4671
	jr L_465C		;4673
L_4675:
	call filtro_del_byte		;4675   ; en la repeticion, un solo byte
L_4678:
	exx			;4678   ; repetido B veces
	out (c),a		;4679
	exx			;467b
	djnz L_4678		;467c
	jr L_465C		;467e
sube_patrones_de_sprite:		; Media pareja de 16 bytes y la otra media calculada invirtiendo cada byte: por eso los sprites de este juego son simetricos
	call 00053h		;4680   ; BIOS SETWRT - Enables VDP to write | el destino, en BC al reves
	ld h,c			;4683   ; H el filtro y L las vueltas
	ld l,b			;4684
	ld a,(00007h)		;4685
	ld c,a			;4688
L_4689:
	push de			;4689   ; se guarda el origen
	xor a			;468a
	call tira_de_dieciseis		;468b   ; dieciseis bytes tal cual: la mitad izquierda
	bit 0,h		;468e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | con el bit 0 de H, dos parejas por vuelta
	jr z,L_469D		;4690
	push de			;4692
	xor a			;4693
	call tira_de_dieciseis		;4694
	pop de			;4697
	ld a,001h		;4698
	call tira_de_dieciseis		;469a
L_469D:
	pop de			;469d   ; y otra vez desde el mismo sitio
	ld a,001h		;469e
	call tira_de_dieciseis		;46a0   ; pero invertidos: la mitad derecha es el espejo de la izquierda
	bit 0,h		;46a3
	jr z,L_46AC		;46a5
	ld a,010h		;46a7   ; con dos parejas, el origen avanza 0x10
	call suma_a_a_de		;46a9
L_46AC:
	dec l			;46ac   ; una fila menos
	jr nz,L_4689		;46ad
	ret			;46af
tira_de_dieciseis:
	push hl			;46b0   ; A dice si hay que invertir
	ld b,010h		;46b1   ; dieciseis bytes
	ld h,a			;46b3
L_46B4:
	push hl			;46b4
	ld a,(de)			;46b5
	bit 0,h		;46b6   ; el bit 0 de H
	call nz,da_la_vuelta_al_byte		;46b8   ; y si esta puesto, se le da la vuelta
	inc de			;46bb
	out (c),a		;46bc   ; al puerto del VDP
	pop hl			;46be
	djnz L_46B4		;46bf
	pop hl			;46c1
	ret			;46c2
filtro_del_byte:		; El espejo y la permuta de color
	ld a,(de)			;46c3   ; el byte crudo
	inc de			;46c4
	bit 7,c		;46c5   ; el bit 7 de C: permuta de color
	jr nz,L_46D7		;46c7
	bit 0,c		;46c9   ; el bit 0: espejo
	ret z			;46cb   ; y sin ninguno de los dos, el byte sale tal cual
da_la_vuelta_al_byte:		; Los ocho `rr l / rla`: el espejo horizontal de una fila de pixeles
	ld h,b			;46cc   ; B se guarda en H, que hace falta el contador
	ld l,a			;46cd
	ld b,008h		;46ce   ; ocho vueltas
L_46D0:
	rr l		;46d0   ; sale por abajo de L
	rla			;46d2   ; y entra por arriba de A: el byte del reves
	djnz L_46D0		;46d3
	ld b,h			;46d5
	ret			;46d6
L_46D7:
	ld h,a			;46d7   ; el byte entero
	call permuta_un_nibble		;46d8   ; se permuta el nibble bajo
	ld a,h			;46db
	and 0f0h		;46dc   ; y se pega al alto
	or l			;46de
	ld h,a			;46df
	rrca			;46e0   ; ahora el alto
	rrca			;46e1
	rrca			;46e2
	rrca			;46e3
	call permuta_un_nibble		;46e4   ; se permuta tambien
	ld a,l			;46e7
	rlca			;46e8   ; y vuelve a su sitio
	rlca			;46e9
	rlca			;46ea
	rlca			;46eb
	ld l,a			;46ec
	ld a,h			;46ed
	and 00fh		;46ee   ; el bajo que ya se permuto
	or l			;46f0
	ret			;46f1
permuta_un_nibble:
	and 00fh		;46f2
	cp 00ch		;46f4   ; el 12 siempre pasa a 6
	ld l,006h		;46f6
	ret z			;46f8
	bit 0,c		;46f9   ; y con el bit 0 tambien puesto
	jr z,L_4709		;46fb
	cp 00ah		;46fd   ; el 10 se queda
	ret z			;46ff
	cp l			;4700   ; el 6 pasa a 12
	ld l,00ch		;4701
	ret z			;4703
	cp 005h		;4704   ; y el 5 a 9
	ld l,009h		;4706
	ret z			;4708
L_4709:
	ld l,a			;4709   ; lo demas, igual
	ret			;470a
L_470B:
	call 0c8f1h		;470b   ; DISCO: 12 bytes distintos del cartucho, con bytes de mas o de menos (tras prepara_la_maquina)
prepara_la_maquina:
	ld a,0bfh		;470e   ; el PSG callado
	call escribe_el_mezclador		;4710
	ld a,0f7h		;4713   ; y la pantalla apagada... o eso pretende: 0x4095 escribe sobre la ROM
	call L_4095		;4715
	xor a			;4718
	ld l,a			;4719
	ld h,a			;471a
	ld c,a			;471b
	ld b,040h		;471c   ; los 0x4000 del cartucho bytes de la VRAM
	call 00056h		;471e   ; BIOS FILVRM - Fills VRAM with value
escribe_los_registros_del_vdp:		; Del 7 al 0, o sea al reves de como esta la tabla
	ld hl,04731h		;4721   ; la tabla de registros
	ld c,008h		;4724   ; ocho, y se escriben del 7 al 0
L_4726:
	ld a,c			;4726
	and a			;4727
	ret z			;4728
	dec c			;4729
	ld b,(hl)			;472a
	call 00047h		;472b   ; BIOS WRTVDP - Writes data in the VDP-register
	inc hl			;472e
	jr L_4726		;472f

; ----------------------------------------------------------------------
; DATOS registros_del_vdp: Los ocho registros, escritos del 7 al 0 por 0x4721
;   (`ld c,8`, `dec c`): R7=0xE4 tinta 14 sobre fondo 4, R6=0x03 patrones de
;   sprite en 0x1800, R5=0x76 atributos en 0x3B00, R4=0x07 y R3=0x7F que en
;   SCREEN 2 son base y mascara -patrones en 0x2000 y color en 0x0000, al
;   reves de lo corriente-, R2=0x0E nombres en 0x3800, R1=0xE2 con sprites de
;   16x16 y R0=0x02
;   0x4731..0x4739  (8 bytes)
DATA_registros_del_vdp:
	defb 0e4h	; 4731
	defb 003h	; 4732
	defb 076h	; 4733
	defb 007h	; 4734
	defb 07fh	; 4735
	defb 00eh	; 4736
	defb 0e2h	; 4737
	defb 002h	; 4738

; ======================================================================
; CODIGO 0x4739..0x47f4  (187 bytes)
; ======================================================================


fondo_negro:
	ld b,0e0h		;4739   ; registro 7 a 0xE0: fondo negro
pon_el_registro_siete:
	ld c,007h		;473b
	jp L_4006		;473d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
lo_de_cada_cuadro:
	call lee_el_mando_del_uno		;4740   ; el mando
	ld hl,0e007h		;4743   ; y lo que ACABA de pulsarse
	call guarda_lo_que_acaba_de_pulsarse		;4746
	ld a,(0e000h)		;4749   ; de la escena 4 en adelante
	cp 004h		;474c
	jr c,L_4754		;474e
	call es_el_segundo_jugador		;4750   ; solo si juegan dos
	ret z			;4753   ; DISCO: al gancho en vez de `ret z`
L_4754:
	call lee_el_mando_del_dos		;4754   ; se lee tambien el segundo mando
	ld hl,0e009h		;4757
guarda_lo_que_acaba_de_pulsarse:
	ld c,(hl)			;475a   ; el estado anterior
	ld (hl),a			;475b
	xor c			;475c   ; lo que ha cambiado
	and (hl)			;475d
	dec hl			;475e   ; el estado de antes
	ld (hl),a			;475f   ; y lo pulsado nuevo, en la de al lado
	ret			;4760

; ----------------------------------------------------------------------
; LOS DOS MANDOS. Cada jugador se lee dos veces: el joystick por el registro 14 del PSG y el teclado por SNSMAT, y las dos lecturas se juntan con un `or`. El resultado es un byte de banderas -arriba, abajo, izquierda, derecha, gatillo, segundo gatillo, START- que el resto del juego mira sin saber de donde vino.
; ----------------------------------------------------------------------
lee_el_mando_del_uno:
	ld e,08fh		;4761   ; el puerto A del PSG a entrada, el B a salida: el mando 1
	ld a,00fh		;4763
	call 00093h		;4765   ; BIOS WRTPSG - Writes data to PSG-register
	call lee_el_joystick		;4768   ; y el joystick
	push af			;476b
	ld a,008h		;476c   ; linea 8 del teclado
	call 00141h		;476e   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4771   ; las teclas van a cero cuando se pulsan
	rrca			;4772   ; dos vueltas
	rrca			;4773
	ld b,a			;4774   ; lo leido, a salvo
	and 004h		;4775   ; el bit de una direccion
	ld e,a			;4777   ; se va juntando en E
	ld a,b			;4778
	rrca			;4779   ; dos vueltas mas
	rrca			;477a
	ld b,a			;477b
	and 018h		;477c   ; dos direcciones de golpe
	or e			;477e
	ld e,a			;477f
	ld a,b			;4780
	rrca			;4781   ; una vuelta mas
	and 003h		;4782
	or e			;4784
	ld e,a			;4785
	ld a,006h		;4786   ; linea 6: los cursores
	call 00141h		;4788   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;478b
	rlca			;478c
	rlca			;478d
	and 080h		;478e
	or e			;4790
	ld e,a			;4791
	ld a,004h		;4792   ; linea 4
	call 00141h		;4794   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4797
	rlca			;4798
	jr pega_el_ultimo_bit		;4799
lee_el_mando_del_dos:
	ld e,0cfh		;479b   ; el mando 2
	ld a,00fh		;479d   ; el registro 15 del PSG
	call 00093h		;479f   ; BIOS WRTPSG - Writes data to PSG-register
	call lee_el_joystick		;47a2   ; primero el joystick, que ya trae las direcciones
	push af			;47a5   ; lo leido, a la pila
	ld a,005h		;47a6   ; linea 5
	call 00141h		;47a8   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;47ab   ; la matriz viene invertida
	ld (0e063h),a		;47ac   ; se guarda entera: de aqui salen los bits de servicio
	rlca			;47af   ; el bit al sitio
	rlca			;47b0
	and 004h		;47b1   ; el disparo del dos
	ld e,a			;47b3   ; y se va juntando en E
	ld a,003h		;47b4   ; linea 3
	call 00141h		;47b6   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;47b9
	ld b,a			;47ba   ; la linea 3, a salvo
	and 008h		;47bb   ; otra tecla del dos
	or e			;47bd   ; se acumula
	ld e,a			;47be
	ld a,b			;47bf
	rlca			;47c0   ; la siguiente al sitio
	ld b,a			;47c1
	and 002h		;47c2   ; y otra mas
	or e			;47c4
	ld e,a			;47c5
	ld a,b			;47c6
	rrca			;47c7   ; tres vueltas
	rrca			;47c8
	rrca			;47c9
	and 001h		;47ca   ; el ultimo bit
	or e			;47cc
	ld e,a			;47cd
	ld a,006h		;47ce   ; linea 6
	call 00141h		;47d0   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;47d3
	rlca			;47d4   ; tres vueltas tambien
	rlca			;47d5
	rlca			;47d6
	and 010h		;47d7
	or e			;47d9
	ld e,a			;47da
	ld a,007h		;47db   ; linea 7: el espacio
	call 00141h		;47dd   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;47e0
pega_el_ultimo_bit:
	rlca			;47e1   ; el ultimo bit, el del gatillo
	rlca			;47e2
	and 020h		;47e3
	or e			;47e5
	pop bc			;47e6   ; y se le pega lo que dijo el joystick
	or b			;47e7
	ret			;47e8
lee_el_joystick:
	ld a,00eh		;47e9   ; el registro 14: el puerto de mando
	di			;47eb   ; RDPSG no admite interrupcion por medio
	call 00096h		;47ec   ; BIOS RDPSG - Reads value from PSG-register
	ei			;47ef
	cpl			;47f0   ; tambien al reves
	and 03fh		;47f1   ; seis bits: cuatro direcciones y dos gatillos
	ret			;47f3

; ----------------------------------------------------------------------
; DATOS cartel_de_konami: El bloque comprimido del cartel que baja en la
;   presentacion; trae su destino dentro (0x394A)
;   0x47f4..0x4805  (17 bytes)
DATA_cartel_de_konami:
	defb 04ah,039h,00ch,05ah,080h,06ch,039h,088h,026h,02eh,01fh,027h,029h,02fh,034h,032h	; 47f4  J9.Z.l9.&..')/42
	defb 000h	; 4804

; ----------------------------------------------------------------------
; DATOS textos_del_titulo: Los dos guiones que 0x4B48 suelta uno detras de
;   otro: (C) KONAMI 1986, PLAY SELECT, 1 PLAYER y 2 PLAYERS
;   0x4805..0x483c  (55 bytes)
DATA_textos_del_titulo:
	defb 029h,039h,01ah,022h,02eh,024h,02fh,031h,021h,000h,000h,011h,019h,018h,016h,0feh	; 4805  )9.".$/1!.......
	defb 0abh,039h,025h,023h,02fh,02ah,000h,026h,032h,023h,032h,01dh,027h,0feh,00dh,03ah	; 4815  .9%#/*.&2#2.'..:
	defb 011h,000h,025h,023h,02fh,02ah,032h,034h,0ffh,04dh,03ah,012h,000h,025h,023h,02fh	; 4825  ..%#/*24.M:..%#/
	defb 02ah,032h,034h,026h,0ffh,01bh,0ffh	; 4835

; ----------------------------------------------------------------------
; DATOS guiones_de_la_partida: Los rotulos del marcador y los avisos, cada uno
;   con su direccion dentro: HI SCORE, 1P SCORE, 2P SCORE, REST, STAGE y el
;   CONGRATULATION! de 0x4873. 0x4258 del cartucho, 0x4261 del cartucho y
;   0x4272 del cartucho eligen entre la pareja de cada uno segun el jugador
;   que toque
;   0x483c..0x48ea  (174 bytes)
DATA_guiones_de_la_partida:
	defb 047h,0eeh,012h,025h,000h,026h,01dh,02eh,034h,032h,0feh,0a7h,0edh,011h,025h,000h	; 483c  G..%.&..42....%.
	defb 026h,01dh,02eh,034h,032h,0feh,047h,0edh,020h,021h,000h,026h,01dh,02eh,034h,032h	; 484c  &..42.G. !.&..42
	defb 0ffh,08bh,0eeh,034h,032h,026h,027h,0feh,0ebh,0edh,034h,032h,026h,027h,0ffh,0ech	; 485c  ...42&'...42&'..
	defb 0ech,026h,027h,02fh,02dh,032h,0ffh,0e8h,0ech,01dh,02eh,024h,02dh,034h,02fh,027h	; 486c  .&'/-2.....$-4/'
	defb 028h,023h,02fh,027h,021h,02eh,024h,02ch,0ffh,09dh,048h,0e8h,048h,0a4h,048h,0e8h	; 487c  (#/'!.$,..H.H.H.
	defb 048h,0b6h,048h,0e8h,048h,0c8h,048h,0e8h,048h,0e8h,048h,0dah,048h,0e8h,048h,0e8h	; 488c  H.H.H.H.H.H.H.H.
	defb 048h,00dh,026h,027h,02fh,01fh,01fh,0ffh,008h,02fh,022h,021h,02bh,024h,02fh,000h	; 489c  H.&'/..../"!+$/.
	defb 000h,000h,020h,021h,026h,02fh,032h,02bh,021h,0ffh,008h,020h,021h,034h,02eh,02bh	; 48ac  .. !&/2+!.. !4.+
	defb 01fh,000h,000h,000h,026h,02fh,027h,02eh,032h,02bh,027h,0ffh,008h,021h,026h,02fh	; 48bc  ....&/'.2+'..!&/
	defb 02eh,02bh,02fh,000h,000h,000h,02ah,02eh,026h,020h,021h,02bh,026h,0ffh,009h,01ah	; 48cc  .+/...*.& !+&...
	defb 022h,02eh,024h,02fh,031h,021h,000h,000h,000h,011h,019h,018h,016h,0ffh	; 48dc  ".$/1!........

; ======================================================================
; CODIGO 0x48ea..0x4910  (38 bytes)
; ======================================================================


sube_la_fuente:
	call borra_la_casilla_cero		;48ea   ; la casilla 0 en blanco
	ld de,04910h		;48ed   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la fuente
	ld hl,02080h		;48f0
	call sube_tal_cual		;48f3
	ld a,0f0h		;48f6   ; con color blanco sobre transparente
	ld hl,00080h		;48f8
	ld bc,00158h		;48fb
	jr L_490D		;48fe
borra_la_casilla_cero:
	ld hl,02000h		;4900   ; los patrones
	call borra_ocho_bytes		;4903
	ld hl,00000h		;4906   ; y el color
borra_ocho_bytes:
	ld bc,00008h		;4909
	xor a			;490c
L_490D:
	jp rellena_los_tres_bancos		;490d

; ----------------------------------------------------------------------
; DATOS fuente: Los 43 dibujos de la fuente, comprimidos. 0x49B3 del cartucho
;   los sube a 0x2080 -la casilla 0x10- en los tres bancos, y 0x48F6 les pone
;   color 0xF0, blanco sobre transparente. El alfabeto no esta entero: hay 0 a
;   9, el simbolo de copyright, un punto, una admiracion y solo las letras A B
;   C D E F G H I K L M N O P R S T U V W Y, que son las que hacen falta para
;   los rotulos de este cartucho
;   0x4910..0x4a28  (280 bytes)
DATA_fuente:
	defb 083h,000h,01ch,022h,003h,063h,085h,022h,01ch,000h,018h,038h,004h,018h,0aeh,07eh	; 4910  ...".c."...8...~
	defb 000h,03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h,00eh,003h,063h,03eh	; 4920  .>c..<p..>c...c>
	defb 000h,00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh,063h,003h,063h,03eh	; 4930  ...6ff....`~c.c>
	defb 000h,03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,003h,018h,0abh	; 4940  .>c`~cc>..c.....
	defb 000h,03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h,03fh,003h,063h,03eh	; 4950  .>cc>cc>.>cc?.c>
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,01ch,022h,02ah,063h,03eh,03eh,07fh,06bh	; 4960  <B....B<."*c>>.k
	defb 000h,07eh,063h,063h,07eh,063h,063h,07eh,000h,03eh,063h,003h,060h,085h,063h,03eh	; 4970  .~cc~cc~.>c.`.c>
	defb 000h,07ch,066h,003h,063h,087h,066h,07ch,000h,07fh,060h,060h,07eh,003h,060h,081h	; 4980  .|f.c.f|..``~.`.
	defb 000h,003h,063h,081h,07fh,003h,063h,082h,000h,03ch,005h,018h,08ah,03ch,000h,063h	; 4990  ..c...c..<...<.c
	defb 066h,06ch,078h,07ch,06eh,067h,000h,006h,060h,08bh,07fh,000h,063h,073h,07bh,07fh	; 49a0  flx|ng..`...cs{.
	defb 06fh,067h,063h,000h,07eh,003h,063h,08dh,07eh,060h,060h,000h,03eh,063h,060h,03eh	; 49b0  ogc.~.c.~``.>c`>
	defb 003h,063h,03eh,000h,07eh,006h,018h,081h,000h,006h,063h,08eh,03eh,000h,063h,063h	; 49c0  .c>.~.....c.>.cc
	defb 06bh,06bh,07fh,077h,022h,000h,066h,066h,07eh,03ch,003h,018h,006h,000h,002h,030h	; 49d0  kk.w".ff~<.....0
	defb 081h,018h,003h,03ch,084h,018h,000h,018h,018h,08ah,000h,03eh,063h,060h,067h,063h	; 49e0  ...<.......>c`gc
	defb 063h,03fh,000h,03eh,005h,063h,08ah,03eh,000h,01ch,036h,063h,063h,07fh,063h,063h	; 49f0  c?.>.c.>..6cc.cc
	defb 000h,004h,063h,0a3h,036h,01ch,008h,000h,063h,077h,07fh,07fh,06bh,063h,063h,000h	; 4a00  ..c.6...cw..kcc.
	defb 07fh,060h,060h,07eh,060h,060h,07fh,000h,07fh,060h,060h,07eh,060h,060h,07fh,000h	; 4a10  .``~``...``~``..
	defb 07eh,063h,063h,062h,07ch,066h,063h,000h	; 4a20  ~ccb|fc.

; ======================================================================
; CODIGO 0x4a28..0x4a7c  (84 bytes)
; ======================================================================


arranca_la_presentacion:		; Catorce pasos, empezando por la ultima fila
	ld a,00eh		;4a28
	ld (0e00ah),a		;4a2a
	ld hl,03aaah		;4a2d
	ld (0e00dh),hl		;4a30
	jp L_4003		;4a33   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
monta_el_cartel:
	ld de,04a7ch		;4a36   ; las 27 casillas del rotulo
	ld hl,02200h		;4a39
	call sube_tal_cual		;4a3c
	ld hl,00200h		;4a3f   ; y su color, blanco sobre transparente
	ld bc,000d8h		;4a42
	ld a,0f0h		;4a45
	jp rellena_los_tres_bancos		;4a47
baja_un_paso:		; Repinta el rotulo una fila mas arriba y borra la de abajo
	ld hl,(0e00dh)		;4a4a
	ld de,0ffe0h		;4a4d   ; 0x20 casillas atras: una fila mas arriba
	add hl,de			;4a50
	ld (0e00dh),hl		;4a51
	ld a,040h		;4a54   ; el rotulo, tres casillas
	ld b,003h		;4a56
	call escribe_seguidas		;4a58
	ld bc,00b0ch		;4a5b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | once del relleno
	call escribe_seguidas		;4a5e
	ld b,c			;4a61   ; y otras once
	call escribe_seguidas		;4a62
	xor a			;4a65   ; y la fila de abajo, a cero
	call 00056h		;4a66   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0e00ah		;4a69   ; un paso menos
	dec (hl)			;4a6c
	ret			;4a6d
escribe_seguidas:
	push hl			;4a6e
L_4A6F:
	call 0004dh		;4a6f   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4a72
	inc a			;4a73
	djnz L_4A6F		;4a74
	pop de			;4a76
	ld hl,00020h		;4a77
	add hl,de			;4a7a
	ret			;4a7b

; ----------------------------------------------------------------------
; DATOS logotipo: Las 27 casillas del rotulo TWIN BEE, comprimidas. 0x4AFC del
;   cartucho las sube a 0x2200 -la casilla 0x40- en los tres bancos, y 0x4A3F
;   les pone color 0xF0
;   0x4a7c..0x4b13  (151 bytes)
DATA_logotipo:
	defb 00fh,000h,001h,001h,006h,000h,082h,0ffh,0feh,008h,00fh,084h,0c3h,0c7h,0cfh,0dfh	; 4a7c  ................
	defb 003h,0ffh,089h,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,007h,007h,005h,000h,083h,003h	; 4a8c  ................
	defb 0cfh,0dfh,005h,000h,083h,0e1h,0f9h,07dh,005h,000h,083h,0efh,0ffh,0f7h,005h,000h	; 4a9c  .......}........
	defb 083h,007h,08fh,09eh,005h,000h,083h,0f0h,0f8h,078h,005h,000h,083h,0f7h,0ffh,0fbh	; 4aac  .........x......
	defb 005h,000h,08bh,08fh,0dfh,0f7h,00ch,01eh,01eh,00ch,000h,01eh,09eh,09eh,008h,00fh	; 4abc  ................
	defb 090h,0ffh,0ffh,0dfh,0cfh,0c7h,0c3h,0c1h,0c0h,007h,087h,0c7h,0efh,0ffh,0ffh,0ffh	; 4acc  ................
	defb 0fch,004h,0deh,084h,09eh,09fh,00fh,003h,005h,03dh,083h,07dh,0f9h,0e1h,008h,0e3h	; 4adc  .........=.}....
	defb 090h,0dch,0c0h,0c7h,0deh,0dch,0deh,0cfh,0c3h,03ch,07ch,0fch,03ch,03ch,07ch,0fch	; 4aec  .........<|.<<|.
	defb 0deh,008h,0f1h,008h,0e3h,008h,0deh,088h,038h,044h,0bah,0aah,0b2h,0aah,044h,038h	; 4afc  ........8D....D8
	defb 003h,000h,001h,0ffh,004h,000h,000h	; 4b0c

; ======================================================================
; CODIGO 0x4b13..0x4b75  (98 bytes)
; ======================================================================


monta_el_titulo:		; Fondo azul, pantalla limpia, la fuente, el dibujo grande y los dos rotulos
	ld b,0e4h		;4b13
	call pon_el_registro_siete		;4b15   ; fondo azul
	call limpia_la_pantalla		;4b18   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | pantalla limpia
	call sube_la_fuente		;4b1b   ; la fuente
	ld de,04b75h		;4b1e   ; el dibujo grande
	call sube_bloque		;4b21
	ld hl,00600h		;4b24   ; y su color, en un solo banco
	ld bc,00108h		;4b27
	ld a,080h		;4b2a
	call 00056h		;4b2c   ; BIOS FILVRM - Fills VRAM with value
	ld hl,038aah		;4b2f   ; tres filas de once casillas
	ld de,00020h		;4b32
	ld a,0c0h		;4b35
	ld c,003h		;4b37
L_4B39:
	ld b,00bh		;4b39
	push hl			;4b3b
L_4B3C:
	call 0004dh		;4b3c   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4b3f
	inc a			;4b40
	djnz L_4B3C		;4b41
	pop hl			;4b43
	add hl,de			;4b44
	dec c			;4b45
	jr nz,L_4B39		;4b46
	ld de,04805h		;4b48   ; y los dos rotulos
	call guion_de_texto		;4b4b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp guion_de_texto		;4b4e
parpadea_la_eleccion:
	ld hl,0e004h		;4b51
	bit 3,(hl)		;4b54
	ld c,0ffh		;4b56
	jr nz,marca_la_eleccion		;4b58
	inc c			;4b5a
marca_la_eleccion:
	ld hl,03a0bh		;4b5b   ; las dos filas de la eleccion
	ld de,03a4bh		;4b5e   ; la de abajo
	ld a,(0e062h)		;4b61   ; y la que este marcada
	or a			;4b64
	jr z,L_4B68		;4b65
	ex de,hl			;4b67
L_4B68:
	push de			;4b68   ; la que NO esta marcada, a salvo
	call escribe_la_flecha		;4b69   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | se le pinta la flecha
	pop hl			;4b6c
	ld c,000h		;4b6d   ; y con C a cero, se borra de la otra
escribe_la_flecha:
	ld de,0483ah		;4b6f   ; el guion de la flecha
	jp L_45EF		;4b72

; ----------------------------------------------------------------------
; DATOS guion_del_titulo: El dibujo grande de la pantalla del titulo -el
;   rotulo TwinBee dibujado y el (C) KONAMI 1986-, comprimido y con su destino
;   dentro (0x2600)
;   0x4b75..0x4c5e  (233 bytes)
DATA_guion_del_titulo:
	defb 000h,026h,003h,000h,085h,07fh,0ffh,0ffh,07fh,001h,003h,000h,004h,0ffh,081h,0f0h	; 4b75  .&..............
	defb 003h,000h,084h,0e0h,0f0h,0f0h,0e0h,005h,000h,003h,001h,004h,000h,081h,0c0h,003h	; 4b85  ................
	defb 0e0h,081h,0c0h,00bh,000h,085h,01fh,03fh,03fh,01fh,003h,003h,000h,004h,0ffh,081h	; 4b95  .......??.......
	defb 087h,004h,000h,002h,080h,002h,0c0h,010h,000h,083h,001h,003h,003h,003h,007h,002h	; 4ba5  ................
	defb 00fh,0a8h,0e0h,0e6h,0efh,0cfh,0ceh,08eh,08eh,09eh,000h,030h,079h,079h,07bh,0f3h	; 4bb5  ...........0yy{.
	defb 0f7h,0f7h,000h,0c3h,0e7h,0e7h,0cfh,09eh,09eh,03ch,000h,00ch,09dh,09fh,03fh,07ch	; 4bc5  .........<....?|
	defb 078h,0f1h,000h,070h,0f8h,0f8h,0f0h,0f1h,0f3h,0e7h,003h,007h,002h,00fh,0a5h,01fh	; 4bd5  x..p............
	defb 09eh,09eh,08fh,01fh,0feh,0fch,0feh,0feh,03fh,00fh,080h,007h,00fh,01ch,038h,030h	; 4be5  ........?.....80
	defb 070h,060h,000h,0e0h,0f1h,0f3h,077h,076h,06eh,0ech,000h,0fch,0feh,09eh,00eh,00eh	; 4bf5  p`....wvn.......
	defb 00ch,01ch,01fh,01fh,003h,03eh,083h,03ch,018h,000h,005h,01fh,0cbh,01eh,00ch,000h	; 4c05  .....>.<........
	defb 0efh,0feh,0fch,0fch,0f9h,0f9h,070h,000h,03ch,079h,0f3h,0f3h,0e7h,0e7h,0c3h,000h	; 4c15  ......p.<y......
	defb 0f1h,0e3h,0c3h,0c3h,083h,083h,001h,000h,0efh,0dfh,0feh,0fch,0f8h,0e0h,080h,000h	; 4c25  ................
	defb 03ch,03ch,078h,078h,0ffh,0ffh,07fh,000h,00fh,00fh,01eh,07eh,0fch,0f8h,0c0h,000h	; 4c35  <<xx.......~....
	defb 063h,07fh,07fh,07ch,07fh,03fh,01eh,000h,0d4h,0bbh,077h,0efh,0cfh,087h,003h,000h	; 4c45  c..|.?....w.....
	defb 07ah,0f7h,0efh,09eh,0fch,0f0h,0c0h,000h,000h	; 4c55  z........

; ======================================================================
; CODIGO 0x4c5e..0x504e  (1008 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; PEDIR UN SONIDO. Por aqui entra todo lo que suena. Hay dos puertas: 0x4C5E solo suena si el bit 6 de los bits de modo esta puesto -o sea, no en la demostracion- y 0x4C69 suena siempre. El numero que se pide lleva la melodia en los seis bits bajos y la PRIORIDAD en los dos altos: si lo que ya esta sonando manda mas, la peticion se descarta.
; ----------------------------------------------------------------------
pide_un_sonido_si_se_juega:
	di			;4c5e   ; el bit 6 de los bits de modo
	push hl			;4c5f
	ld hl,0e002h		;4c60
	bit 6,(hl)		;4c63
	jr z,L_4C74		;4c65   ; en la demostracion no suena nada
	jr L_4C6B		;4c67
pide_un_sonido:
	di			;4c69
	push hl			;4c6a
L_4C6B:
	push de			;4c6b
	push bc			;4c6c
	push af			;4c6d
	call elige_la_melodia		;4c6e   ; y se pide
	pop af			;4c71
	pop bc			;4c72
	pop de			;4c73
L_4C74:
	pop hl			;4c74
	ei			;4c75
	ret			;4c76
elige_la_melodia:
	cp 0d5h		;4c77   ; la melodia 0xD5 es la de la pausa
	jr nz,L_4C85		;4c79
	ld hl,0e036h		;4c7b   ; que se guarda el canal entero para devolverlo luego
	ld de,0e049h		;4c7e
	call guarda_el_canal		;4c81
	ld a,c			;4c84
L_4C85:
	ld c,a			;4c85   ; el numero pedido
	ld d,000h		;4c86
	ld hl,0e012h		;4c88
	cp 0c5h		;4c8b   ; las de 0xC5 y 0xD5
	jr z,L_4C9B		;4c8d
	cp 0d5h		;4c8f
	jr z,L_4C9B		;4c91
	and 0c0h		;4c93   ; y las de prioridad 0 o 3
	jr z,L_4C9D		;4c95
	cp 0c0h		;4c97
	jr z,L_4C9D		;4c99
L_4C9B:
	ld l,038h		;4c9b   ; van al canal de arriba
L_4C9D:
	ld b,002h		;4c9d   ; dos canales
	ld a,c			;4c9f
	and 03fh		;4ca0   ; la melodia sola
	cp 016h		;4ca2   ; las de menos de 0x16 gastan uno
	jr c,L_4CAD		;4ca4
	cp 022h		;4ca6   ; las de 0x22 arriba, tres
	jr c,L_4CAE		;4ca8
	inc b			;4caa
	jr L_4CAE		;4cab
L_4CAD:
	dec b			;4cad
L_4CAE:
	ld a,(hl)			;4cae   ; lo que esta sonando
	cp 08fh		;4caf   ; 0x8F es "no hay nada"
	jr nz,L_4CB4		;4cb1
	ld d,a			;4cb3
L_4CB4:
	and 03fh		;4cb4   ; la prioridad, sin los dos bits altos
	ld e,a			;4cb6   ; a E
	ld a,c			;4cb7   ; la melodia que se pide
	cp 0d5h		;4cb8   ; la de la pausa entra siempre
	jr z,L_4CD9		;4cba
	cp d			;4cbc   ; y si es la misma, no se repite
	ret z			;4cbd
	and 03fh		;4cbe   ; tambien sin los dos bits altos
	ld d,a			;4cc0
	cp 014h		;4cc1   ; tres melodias se cuelan una posicion mas arriba
	jr z,L_4CD4		;4cc3
	cp 016h		;4cc5
	jr z,L_4CCE		;4cc7
	cp 025h		;4cc9
	jr nz,L_4CD0		;4ccb
	inc a			;4ccd   ; una mas
L_4CCE:
	inc a			;4cce   ; y dos mas
	inc a			;4ccf
L_4CD0:
	cp e			;4cd0   ; y si la que suena manda mas, no se cambia
	ret c			;4cd1
	jr L_4CD8		;4cd2
L_4CD4:
	ld a,e			;4cd4
	cp 02bh		;4cd5
	ret nc			;4cd7
L_4CD8:
	ld a,d			;4cd8
L_4CD9:
	and 03fh		;4cd9
	add a,a			;4cdb
	ld de,05058h		;4cdc   ; la tabla de partituras
	call suma_a_a_de		;4cdf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec l			;4ce2
	dec l			;4ce3
monta_los_canales:
	ld (hl),001h		;4ce4   ; el canal, en marcha
	inc l			;4ce6   ; dos bytes adelante
	inc l			;4ce7
	ld (hl),c			;4ce8   ; con su numero
	inc l			;4ce9   ; al puntero de la partitura
	ld a,(de)			;4cea   ; y el puntero a la partitura
	ld (hl),a			;4ceb
	inc l			;4cec
	inc de			;4ced
	ld a,(de)			;4cee   ; y el alto
	ld (hl),a			;4cef
	ld a,006h		;4cf0   ; seis bytes mas alla
	add a,l			;4cf2
	ld l,a			;4cf3
	xor a			;4cf4   ; sin nota puesta
	ld (hl),a			;4cf5
	ld a,005h		;4cf6   ; cinco mas: el canal siguiente
	add a,l			;4cf8
	ld l,a			;4cf9
	ld (hl),001h		;4cfa   ; el siguiente canal
	inc l			;4cfc   ; dos bytes adelante
	inc l			;4cfd
	xor a			;4cfe   ; la nota, a cero
	ld (hl),a			;4cff
	inc l			;4d00
	ld (hl),a			;4d01
	inc l			;4d02
	inc de			;4d03   ; la partitura siguiente
	djnz monta_los_canales		;4d04   ; los canales que pidan
	ret			;4d06
guarda_el_canal:
	ld bc,00013h		;4d07   ; los 0x13 bytes del canal
	ldir		;4d0a   ; de un juego al otro
	ld c,a			;4d0c   ; el numero que traia
	xor a			;4d0d
	ld (0e05fh),a		;4d0e   ; y se suelta la marca de ocupado
	ret			;4d11
el_paso_de_la_nota:
	inc hl			;4d12   ; el byte de la partitura
	ld a,(hl)			;4d13
	or a			;4d14   ; un cero es un salto
	jr nz,L_4D26		;4d15
	ld a,003h		;4d17
	call suma_a_a_hl		;4d19   ; tres bytes atras: el bucle
	ld (ix+011h),l		;4d1c
	ld (ix+012h),h		;4d1f
	dec hl			;4d22
	dec hl			;4d23
	jr L_4D35		;4d24
L_4D26:
	ld a,(ix+00ah)		;4d26   ; el desliz hacia la nota nueva
	inc a			;4d29
	cp (hl)			;4d2a   ; al llegar
	jr z,L_4D40		;4d2b
	jp m,L_4D31		;4d2d
	dec a			;4d30
L_4D31:
	ld (ix+00ah),a		;4d31
	inc hl			;4d34
L_4D35:
	ld a,(hl)			;4d35   ; el byte de la nota
	ld (ix+003h),a		;4d36
	inc hl			;4d39   ; y el siguiente
	ld a,(hl)			;4d3a
	ld (ix+004h),a		;4d3b
	jr L_4D49		;4d3e
L_4D40:
	inc hl			;4d40
	inc hl			;4d41
	xor a			;4d42   ; se para el desliz
	ld (ix+00ah),a		;4d43
	call avanza_la_partitura		;4d46
L_4D49:
	inc (ix+000h)		;4d49   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y un paso mas de la partitura
	jp sigue_la_partitura		;4d4c
pon_el_mezclador:
	ld a,(0e05ch)		;4d4f   ; el mezclador que hay puesto
	ld e,a			;4d52
	ld a,(ix+005h)		;4d53
	and 003h		;4d56   ; los dos bits de este canal: tono y ruido
	ld d,a			;4d58
	ld a,c			;4d59
	cp 001h		;4d5a
	jr z,L_4D5F		;4d5c
	dec a			;4d5e
L_4D5F:
	ld b,a			;4d5f   ; el numero de canal
	bit 1,d		;4d60   ; el bit 1: hay tono
	call z,enciende_el_bit		;4d62   ; se enciende
	bit 1,d		;4d65   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call nz,apaga_el_bit		;4d67   ; o se apaga
	ld a,b			;4d6a
	rlca			;4d6b   ; tres huecos a la izquierda: los bits de ruido
	rlca			;4d6c
	rlca			;4d6d
	bit 0,d		;4d6e
	call z,enciende_el_bit		;4d70
	bit 0,d		;4d73
	call nz,apaga_el_bit		;4d75
escribe_el_mezclador:
	ld (0e05ch),a		;4d78   ; se guarda
	ld e,a			;4d7b
	ld a,007h		;4d7c   ; y al registro 7 del PSG
	jp 00093h		;4d7e   ; BIOS WRTPSG - Writes data to PSG-register
apaga_el_bit:
	cpl			;4d81
	and e			;4d82
	ld e,a			;4d83
	ret			;4d84
enciende_el_bit:
	or e			;4d85
	ld e,a			;4d86
	ret			;4d87
el_reproductor:		; Lo que suena en cada interrupcion: tres canales de tono y uno de ruido
	ld a,(0e05ch)		;4d88   ; el mezclador, otra vez
	call escribe_el_mezclador		;4d8b
	ld c,001h		;4d8e   ; el numero de registro del primer canal
	ld ix,0e010h		;4d90   ; el primer canal
	exx			;4d94   ; el juego de repuesto lleva la cuenta
	ld b,003h		;4d95   ; tres canales
	ld de,00013h		;4d97   ; de 0x13 bytes
L_4D9A:
	exx			;4d9a   ; y se vuelve al normal para trabajar
	ld a,c			;4d9b
	cp 005h		;4d9c   ; el canal 5, que es el del ruido
	jr nz,canal_de_la_pausa		;4d9e
	ld a,(0e05fh)		;4da0   ; con la pausa puesta
	or a			;4da3
	jr z,L_4DB5		;4da4
	ld h,000h		;4da6   ; con volumen cero
	call escribe_el_volumen		;4da8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,c			;4dab   ; el canal
	ld hl,0e049h		;4dac   ; se devuelve lo que se habia guardado
	ld de,0e036h		;4daf
	call guarda_el_canal		;4db2
L_4DB5:
	ld a,(ix+002h)		;4db5   ; la melodia que lleva
	or a			;4db8   ; sin melodia, se calla
	jr nz,L_4DC0		;4db9
	call acaba_la_melodia		;4dbb   ; se calla
	jr L_4DC3		;4dbe   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_4DC0:
	call sigue_la_partitura		;4dc0   ; y si la tiene, sigue su partitura
L_4DC3:
	inc c			;4dc3   ; dos numeros de registro por canal
	inc c			;4dc4
	exx			;4dc5   ; al de repuesto
	add ix,de		;4dc6   ; 0x13 bytes hasta el canal siguiente
	djnz L_4D9A		;4dc8
	ret			;4dca
canal_de_la_pausa:
	ld a,(0e079h)		;4dcb   ; en pausa no avanza nada
	or a			;4dce
	jr z,el_avance_de_la_melodia		;4dcf
	ld h,000h		;4dd1   ; con volumen cero: se calla
	call escribe_el_volumen		;4dd3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr L_4DC3		;4dd6
el_avance_de_la_melodia:
	ld a,(0e05eh)		;4dd8   ; la melodia de fondo
	or a			;4ddb
	jr z,L_4E21		;4ddc
	dec (ix+00fh)		;4dde   ; su reloj
	jr nz,L_4DB5		;4de1   ; mientras dure, la partitura sigue
	inc (ix+010h)		;4de3   ; un paso mas
	ld a,04ah		;4de6   ; con 0x4A cuadros por paso
	ld (ix+00fh),a		;4de8
	ld a,(ix+010h)		;4deb
	cp 003h		;4dee   ; tres pasos
	jr c,L_4DB5		;4df0
	ld a,015h		;4df2   ; y 0x15 a partir del tercero
	ld (ix+00fh),a		;4df4
	ld a,(ix+010h)		;4df7   ; el paso
	cp 004h		;4dfa   ; el cuarto baja el tono
	call z,baja_el_tono		;4dfc
	ld a,(ix+010h)		;4dff
	cp 005h		;4e02
	jr c,L_4DB5		;4e04
	ld a,(0e077h)		;4e06   ; y al quinto, se acaba
	and a			;4e09   ; con jugadores vivos no se apaga
	jr nz,L_4E0F		;4e0a
	ld (0e05eh),a		;4e0c
L_4E0F:
	ld a,(0e05eh)		;4e0f   ; la melodia de fondo pasa a primer plano
	ld (0e05dh),a		;4e12
	call pide_si_no_suena_ya		;4e15   ; y se pide, si no suena ya
	cp 0f7h		;4e18   ; y si era la del final, se calla
	ld a,000h		;4e1a
	jr nz,L_4E21		;4e1c
	ld (0e05dh),a		;4e1e
L_4E21:
	ld (ix+010h),a		;4e21   ; el paso, a cero
	ld (0e05eh),a		;4e24   ; y la melodia de fondo, fuera
	inc a			;4e27
	ld (ix+00fh),a		;4e28   ; con el reloj a uno
	jr L_4DB5		;4e2b
baja_el_tono:
	ld a,(ix+002h)		;4e2d
	and 03fh		;4e30   ; la melodia que suena
	cp 022h		;4e32   ; las de 0x22 arriba no bajan de tono
	ret nc			;4e34
	jp L_4F03		;4e35
sigue_la_partitura:
	ld a,(ix+002h)		;4e38   ; los dos bits altos del numero
	and 0c0h		;4e3b   ; los dos bits altos
	cp 0c0h		;4e3d   ; con los dos puestos, es efecto y no melodia
	jp z,el_paso_de_un_efecto		;4e3f
	dec (ix+000h)		;4e42   ; la cuenta de la nota
	ret nz			;4e45

; ----------------------------------------------------------------------
; EL LENGUAJE DE LAS PARTITURAS. Cada paso es un byte de mando y sus argumentos: 0xFE salta a otro sitio, 0xFF y arriba acaban la melodia, un byte de nibble alto 2 cambia la forma de la onda y de paso la duracion, uno de nibble alto 1 pone la envolvente del PSG, y cualquier otro es una NOTA -el nibble alto es el volumen y el bajo la octava, con el byte siguiente de codigo de nota-.
; ----------------------------------------------------------------------
lee_el_paso:
	ld l,(ix+003h)		;4e46   ; por donde va la partitura
	ld h,(ix+004h)		;4e49
	ld a,(hl)			;4e4c   ; el byte de mando
	cp 0feh		;4e4d   ; 0xFE es "salta"
	jp z,el_paso_de_la_nota		;4e4f
	jp nc,acaba_la_melodia		;4e52   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+002h)		;4e55   ; los dos bits altos del numero
	and 0c0h		;4e58
	cp 0c0h		;4e5a
	ld a,(hl)			;4e5c
	jp z,lee_una_nota		;4e5d   ; con los dos, es un efecto y va por otro lado
	and 0f0h		;4e60   ; el nibble alto del mando
	cp 020h		;4e62   ; el 2 cambia el instrumento
	jr nz,L_4E92		;4e64
	ld a,(hl)			;4e66
	ld (ix+005h),a		;4e67   ; la forma de la onda
	inc hl			;4e6a
	ld a,(hl)			;4e6b
	ld (ix+001h),a		;4e6c   ; y la duracion
	inc hl			;4e6f
	ld a,(ix+005h)		;4e70
	cp 020h		;4e73   ; con 0x20 exacto, solo silencio
	jr nz,L_4E7C		;4e75
	dec hl			;4e77   ; se retrocede un byte
	ld b,000h		;4e78   ; sin volumen
	jr L_4EAC		;4e7a
L_4E7C:
	bit 3,(ix+005h)		;4e7c   ; el bit 3 trae envolvente
	jr z,L_4E92		;4e80
	ld a,(hl)			;4e82
	ld e,a			;4e83   ; el periodo bajo
	ld a,00ch		;4e84   ; registro 12 del PSG: el periodo
	call 00093h		;4e86   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;4e89
	ld a,(hl)			;4e8a   ; y el alto
	ld e,a			;4e8b
	ld a,00bh		;4e8c   ; y el 11
	call 00093h		;4e8e   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;4e91
L_4E92:
	ld a,(hl)			;4e92
	and 0f0h		;4e93
	cp 010h		;4e95   ; el 1 pone el ruido
	jr nz,L_4EA4		;4e97
	ld a,(hl)			;4e99
	and 00fh		;4e9a   ; los cuatro bits bajos
	add a,a			;4e9c   ; por dos
	ld e,a			;4e9d
	ld a,006h		;4e9e   ; registro 6 del PSG
	call 00093h		;4ea0   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;4ea3
L_4EA4:
	ld a,(hl)			;4ea4
	and 0f0h		;4ea5   ; el volumen, en el nibble alto
	ld b,a			;4ea7   ; el volumen, a salvo en B
	xor (hl)			;4ea8   ; y la octava en el bajo
	ld d,a			;4ea9
	inc hl			;4eaa
	ld e,(hl)			;4eab   ; con el codigo de nota detras
L_4EAC:
	call avanza_la_partitura		;4eac   ; se traduce a periodo
	ex de,hl			;4eaf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call pon_el_periodo		;4eb0   ; y se escribe
	ld a,b			;4eb3
	rrca			;4eb4   ; el volumen, al nibble bajo
	rrca			;4eb5
	rrca			;4eb6
	rrca			;4eb7
	ld h,a			;4eb8
	ld a,(ix+001h)		;4eb9   ; la duracion que puso el instrumento
	ld (ix+000h),a		;4ebc   ; con la duracion que toque
	jp escribe_el_volumen		;4ebf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y a sonar
acaba_la_melodia:
	ld a,(ix+012h)		;4ec2   ; el sitio al que volver de un salto
	or a			;4ec5
	jr z,L_4EDE		;4ec6
	ld (ix+004h),a		;4ec8   ; se recupera
	ld a,(ix+011h)		;4ecb   ; y el bajo
	ld (ix+003h),a		;4ece
	xor a			;4ed1
	ld (ix+00ah),a		;4ed2   ; y el desliz se para
	ld (ix+011h),a		;4ed5
	ld (ix+012h),a		;4ed8
	jp L_4D49		;4edb   ; con un paso mas de partitura
L_4EDE:
	ld a,c			;4ede
	cp 005h		;4edf   ; el canal de ruido
	jr nz,L_4EED		;4ee1
	ld a,(ix+002h)		;4ee3   ; la melodia que suena
	cp 094h		;4ee6   ; con la melodia 0x94
	jr nz,L_4EED		;4ee8
	call pide_si_no_suena_ya		;4eea
L_4EED:
	ld a,c			;4eed
	cp 003h		;4eee   ; el canal 3
	jr nz,L_4F03		;4ef0
	ld a,(ix+002h)		;4ef2   ; la melodia
	and 03fh		;4ef5
	cp 022h		;4ef7   ; y las melodias de 0x22 arriba
	ld (ix+002h),000h		;4ef9   ; el canal se apaga
	call nc,pide_si_no_suena_ya		;4efd
	xor a			;4f00
	jr L_4F07		;4f01
L_4F03:
	xor a			;4f03
	ld (ix+002h),a		;4f04   ; el canal, callado
L_4F07:
	ld h,a			;4f07
	ld (ix+005h),a		;4f08   ; sin instrumento
	ld (ix+00ch),a		;4f0b   ; ni desafinado
	jr escribe_el_volumen		;4f0e
pide_si_no_suena_ya:
	ld a,(0e012h)		;4f10   ; lo que suena en el canal de arriba
	ld e,a			;4f13   ; a salvo
	ld a,(0e05dh)		;4f14
	cp e			;4f17   ; y si es la misma, no se pide otra vez
	ret z			;4f18
	jp 0c82bh		;4f19   ; DISCO: al gancho (pide_1) en vez de `jp pide_un_sonido_si_se_juega`
L_4F1C:
	dec (ix+009h)		;4f1c
L_4F1F:
	ld a,(ix+008h)		;4f1f   ; la cuenta de la nota
	dec a			;4f22
	ret m			;4f23   ; con la nota acabada, nada
	ld (ix+008h),a		;4f24
	ld h,a			;4f27
	ld a,(ix+002h)		;4f28
	and 03fh		;4f2b
	cp 022h		;4f2d   ; las melodias largas
	jr nc,escribe_el_volumen		;4f2f
	ld a,(0e05eh)		;4f31   ; y el fondo puesto
	or a			;4f34
	jr z,escribe_el_volumen		;4f35
	ld a,(ix+010h)		;4f37
	ld e,a			;4f3a   ; el desvanecido
	ld a,h			;4f3b
	sub e			;4f3c
	ld h,a			;4f3d
	jp m,L_4F43		;4f3e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | y por debajo de cero, se calla
	jr escribe_el_volumen		;4f41
L_4F43:
	ld h,000h		;4f43
escribe_el_volumen:
	call pon_el_mezclador		;4f45   ; el mezclador
	ld a,c			;4f48   ; el numero de canal
	rrca			;4f49   ; el registro de volumen del canal
	add a,088h		;4f4a
	ld d,a			;4f4c   ; 8, 9 o 10 segun el canal
	bit 3,(ix+005h)		;4f4d   ; con envolvente
	jr z,L_4F5C		;4f51
	ld e,h			;4f53   ; la forma va en H
	ld a,00dh		;4f54   ; registro 13 del PSG: la forma
	call 00093h		;4f56   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,010h		;4f59   ; y el volumen pasa a ser "envolvente"
	ld h,a			;4f5b
L_4F5C:
	ld a,d			;4f5c   ; el registro
	ld e,h			;4f5d   ; y el valor
	jp 00093h		;4f5e   ; BIOS WRTPSG - Writes data to PSG-register | registro 8, 9 o 10
el_paso_de_un_efecto:
	dec (ix+000h)		;4f61   ; la cuenta de la nota
	jp z,lee_el_paso		;4f64   ; acabada, al paso siguiente
	dec (ix+009h)		;4f67   ; y la del efecto
	ld a,(ix+009h)		;4f6a
	cp (ix+000h)		;4f6d   ; contra la de la nota
	jr nz,L_4F1C		;4f70
	ld e,a			;4f72
	ld a,(ix+00eh)		;4f73   ; y contra el escalon de desvanecido
	cp e			;4f76
	ld a,e			;4f77
	jr nc,L_4F1F		;4f78
	ret			;4f7a
lee_una_nota:
	ld a,(hl)			;4f7b   ; el nibble alto
	and 0f0h		;4f7c   ; el nibble alto
	cp 0d0h		;4f7e   ; el 0xD cambia el paso de la escala
	ld a,(hl)			;4f80
	jr nz,lee_la_duracion		;4f81
	and 00fh		;4f83
	ld (ix+00bh),a		;4f85   ; los cuatro bits bajos son el paso
	inc hl			;4f88
	ld a,(hl)			;4f89   ; y sigue el byte siguiente
lee_la_duracion:
	cp 0f0h		;4f8a   ; de 0xF0 arriba viene la duracion
	jr c,lee_el_ataque		;4f8c
	and 00fh		;4f8e   ; los cuatro bits bajos
	inc a			;4f90
	ld (ix+007h),a		;4f91   ; sus cuatro bits bajos, mas uno
	inc hl			;4f94
	ld a,(hl)			;4f95   ; el byte siguiente
	and 0f0h		;4f96
	rrca			;4f98   ; y el byte siguiente trae dos numeros
	rrca			;4f99
	rrca			;4f9a
	rrca			;4f9b
	ld d,a			;4f9c   ; el alto, en D
	ld a,(hl)			;4f9d
	and 00fh		;4f9e
	ld e,a			;4fa0   ; y el bajo, en E
	ld a,(ix+002h)		;4fa1   ; la melodia que suena
	cp 0d6h		;4fa4   ; dos melodias concretas
	jr z,L_4FAC		;4fa6
	cp 0d8h		;4fa8
	jr nz,L_4FBE		;4faa
L_4FAC:
	ld a,(0e05eh)		;4fac   ; con el fondo puesto
	or a			;4faf
	jr z,L_4FBE		;4fb0
	ld a,(ix+002h)		;4fb2
	cp 0d8h		;4fb5
	ld a,001h		;4fb7   ; cambian de duracion
	ld e,a			;4fb9
	jr nz,L_4FBD		;4fba
	inc e			;4fbc   ; o 2
L_4FBD:
	ld d,a			;4fbd
L_4FBE:
	ld a,d			;4fbe   ; los dos numeros, a su sitio
	ld (ix+00dh),a		;4fbf   ; el ataque
	ld a,e			;4fc2
	ld (ix+00eh),a		;4fc3   ; y el desvanecido
	inc hl			;4fc6
	ld a,(hl)			;4fc7
lee_el_ataque:
	cp 0e0h		;4fc8   ; de 0xE0 arriba viene el ataque
	jr c,pon_la_nota		;4fca
	and 00fh		;4fcc   ; los cuatro bits bajos
	bit 3,a		;4fce   ; el bit 3 lo separa del desvanecido
	jr z,L_4FD8		;4fd0
	ld (ix+00ch),a		;4fd2   ; con el bit 3, es el desvanecido
	inc hl			;4fd5
	jr lee_una_nota		;4fd6
L_4FD8:
	ld (ix+006h),a		;4fd8   ; y sin el, el ataque
	inc hl			;4fdb
	ld a,(hl)			;4fdc
pon_la_nota:
	and 00fh		;4fdd   ; la octava
	ld b,a			;4fdf   ; la octava, en B
	ld a,(ix+00bh)		;4fe0   ; el paso de escala
	jr z,L_4FEA		;4fe3   ; con octava cero, no se suma nada
L_4FE5:
	add a,(ix+00bh)		;4fe5   ; sumando el paso de escala tantas veces
	djnz L_4FE5		;4fe8
L_4FEA:
	ld (ix+001h),a		;4fea   ; y eso es la duracion base
	ld a,(hl)			;4fed   ; el codigo de nota
	call avanza_la_partitura		;4fee   ; el codigo de nota
	and 0f0h		;4ff1   ; su nibble alto
	rrca			;4ff3
	rrca			;4ff4
	rrca			;4ff5
	rrca			;4ff6
	ld b,a			;4ff7
	sub 00ch		;4ff8   ; la nota 12 no se alarga
	jr z,L_4FFF		;4ffa
	ld a,(ix+007h)		;4ffc
L_4FFF:
	ld (ix+008h),a		;4fff   ; la duracion de la nota
	ld d,a			;5002
	ld e,(ix+001h)		;5003   ; la duracion
	ld (ix+000h),e		;5006
	ld a,(ix+00dh)		;5009   ; mas el ataque
	add a,e			;500c
	ld (ix+009h),a		;500d
	ld a,b			;5010
	ld hl,0504eh		;5011   ; la tabla de periodos
	call suma_a_a_hl		;5014   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld l,(hl)			;5017
	ld h,000h		;5018
	ld a,(ix+006h)		;501a   ; la octava
	or a			;501d
	jr z,pon_el_periodo		;501e
	ld b,a			;5020
L_5021:
	add hl,hl			;5021   ; se dobla el periodo por cada una
	djnz L_5021		;5022
pon_el_periodo:
	ld a,(ix+00ch)		;5024   ; y el desafinado, si lo hay
	or a			;5027
	jr z,L_502B		;5028
	inc hl			;502a
L_502B:
	ld a,c			;502b   ; el registro del periodo, byte alto
	ld e,h			;502c   ; el valor
	call 00093h		;502d   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,c			;5030   ; y el byte bajo
	dec a			;5031
	ld e,l			;5032
	call 00093h		;5033   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(ix+002h)		;5036   ; el estado del canal
	and 0c0h		;5039   ; los dos bits altos
	cp 0c0h		;503b   ; con los dos puestos, se sigue
	ret nz			;503d
	ld h,d			;503e   ; el volumen que traia
	ld (ix+005h),002h		;503f   ; y el canal pasa al estado 2
	jp escribe_el_volumen		;5043
avanza_la_partitura:
	inc hl			;5046
	ld (ix+003h),l		;5047   ; el puntero de vuelta a la partitura
	ld (ix+004h),h		;504a
	ret			;504d

; ----------------------------------------------------------------------
; DATOS periodos_de_las_notas: Los DOCE semitonos, de 0x6B a 0x39. 0x5011
;   indexa aqui con el codigo de nota y luego baja de octava doblando el
;   periodo con `add hl,hl` (0x5021): con doce numeros se hacen las ocho
;   octavas
;   0x504e..0x505a  (12 bytes)
DATA_periodos_de_las_notas:
	defb 06bh	; 504e
	defb 065h	; 504f
	defb 05fh	; 5050
	defb 05ah	; 5051
	defb 055h	; 5052
	defb 050h	; 5053
	defb 04ch	; 5054
	defb 047h	; 5055
	defb 043h	; 5056
	defb 040h	; 5057
	defb 03ch	; 5058
	defb 039h	; 5059

; ----------------------------------------------------------------------
; DATOS tabla_de_melodias: Los 57 punteros a las partituras. 0x4CDC entra con
;   `ld de,0x5058` y el numero de melodia DOBLADO, asi que la melodia 1 es el
;   primer puntero de aqui y la 0 no existe (con 101 bytes distintos del
;   cartucho)
;   0x505a..0x50cc  (114 bytes)
DATA_tabla_de_melodias:
	defb 0cch,050h,0e1h,050h,0fch,050h,039h,051h,060h,051h,069h,051h,088h,051h,08fh,051h	; 505a  .P.P.P9Q`QiQ.Q.Q
	defb 0a4h,051h,0cah,051h,017h,052h,026h,052h,057h,052h,07ah,052h,015h,053h,01ch,053h	; 506a  .Q.Q.R&RWRzR.S.S
	defb 051h,053h,0d7h,052h,0c2h,053h,045h,054h,07dh,054h,08ah,054h,0e5h,055h,00dh,057h	; 507a  QS.R.SET}T.T.U.W	DISCO: datos distintos del cartucho (datos tabla_de_melodias) (desde 0x5086, 6 bytes)
	defb 0cch,057h,027h,058h,037h,058h,047h,058h,062h,058h,074h,058h,016h,059h,0ech,058h	; 508a  .W'X7XGXbXtX.Y.X	DISCO: datos distintos del cartucho (datos tabla_de_melodias) (desde 0x5092, 2 bytes)
	defb 06eh,059h,094h,059h,0bfh,059h,0fch,059h,037h,05ah,061h,05ah,08bh,05ah,0aeh,05ah	; 509a  nY.Y.Y.Y7ZaZ.Z.Z
	defb 0b3h,05ah,0bch,05ah,0dah,05ah,001h,05bh,026h,05bh,05fh,05bh,075h,05bh,093h,05bh	; 50aa  .Z.Z.Z.[&[_[u[.[	DISCO: datos distintos del cartucho (datos tabla_de_melodias) (desde 0x50AA, 2 bytes)
	defb 05fh,05ch,05fh,05ch,045h,054h,0b9h,05bh,0f8h,05bh,037h,05ch,05fh,05ch,05fh,05ch	; 50ba  _\_\ET.[.[7\_\_\
	defb 05fh,05ch	; 50ca

; ----------------------------------------------------------------------
; DATOS partituras (tramo): Las melodias y los efectos del cartucho, en el
;   lenguaje que interpreta 0x4E46: 0xFE salta, 0xFF acaba, el nibble alto 2
;   cambia de instrumento, el 1 pone el ruido y lo demas son notas con su
;   volumen y su octava
;   0x50cc..0x5611  (1349 bytes)  de 0x50cc..0x5c60 (2964 bytes)
DATA_partituras:
	defb 022h,001h,0a0h,080h,090h,011h,0c0h,040h,0c0h,060h,0b0h,080h,0b0h,09ah,0a0h,0b5h	; 50cc  "......@.`......
	defb 0a0h,0e0h,091h,00ah,0ffh,022h,001h,090h,00ch,0a0h,05ah,0c0h,02dh,0c0h,05ah,0a0h	; 50dc  ....."....Z.-.Z.
	defb 00ch,0b0h,060h,090h,030h,0a0h,060h,080h,030h,000h,000h,090h,060h,070h,030h,0ffh	; 50ec  ..`.0.`.0...`p0.
	defb 022h,001h,060h,0b0h,070h,0b8h,080h,0c0h,090h,0c8h,0a0h,0d0h,0b0h,0d8h,0c0h,0e0h	; 50fc  ".`.p...........
	defb 0d0h,0e8h,0d0h,0f0h,0d0h,0f8h,0d1h,000h,0d1h,008h,0c1h,010h,0c1h,018h,0b1h,020h	; 510c  ...............
	defb 0b1h,028h,0a1h,030h,0a1h,038h,091h,040h,091h,048h,081h,050h,081h,058h,071h,060h	; 511c  .(.0.8.@.H.P.Xq`
	defb 071h,068h,061h,070h,061h,078h,051h,080h,051h,088h,051h,090h,0ffh,022h,001h,0c0h	; 512c  qhapaxQ.Q.Q.."..
	defb 078h,0c0h,088h,0b0h,090h,0a0h,098h,0a0h,0a0h,090h,078h,090h,080h,090h,088h,090h	; 513c  x.........x.....
	defb 090h,090h,098h,090h,0a0h,080h,078h,080h,080h,080h,088h,080h,090h,080h,098h,080h	; 514c  ......x.........
	defb 0a0h,080h,0a8h,0ffh,0d2h,0fdh,08fh,0e1h,012h,0d4h,0e0h,016h,0ffh,022h,001h,0c0h	; 515c  ............."..
	defb 080h,0c0h,0c0h,0b1h,000h,0b1h,040h,0a1h,080h,0a1h,0c0h,092h,000h,092h,040h,082h	; 516c  ......@.......@.
	defb 080h,082h,0c0h,073h,000h,073h,040h,063h,080h,063h,0c0h,0ffh,02ah,005h,002h,050h	; 517c  ...s.s@c.c..*..P
	defb 090h,01eh,0ffh,022h,001h,0d1h,01bh,0a1h,009h,0d0h,0ddh,0b0h,0dch,0d0h,0c4h,0a0h	; 518c  ..."............
	defb 0adh,0d0h,09ah,0a0h,08ah,0d0h,08ah,0ffh,022h,001h,0d1h,000h,0e1h,080h,0e2h,080h	; 519c  ........".......
	defb 0d3h,080h,0c4h,080h,0b5h,080h,023h,004h,01fh,0e2h,000h,0d4h,000h,0c6h,000h,0b8h	; 51ac  ......#.........
	defb 000h,07ah,000h,09ch,000h,078h,000h,09ah,000h,08ch,000h,07eh,000h,0ffh,022h,001h	; 51bc  .z...x.....~..".
	defb 0d1h,020h,0d1h,010h,0d1h,000h,0d0h,0f0h,0d0h,0e0h,0d0h,0d0h,0d0h,0c0h,0d0h,0b0h	; 51cc  . ..............
	defb 0d0h,0a0h,0c1h,0e0h,0c1h,0d4h,0c1h,0c8h,0c1h,0bch,0c1h,0b0h,0c1h,0a4h,0c1h,098h	; 51dc  ................
	defb 0c1h,08ch,0c1h,080h,0c1h,074h,0c1h,068h,0c1h,05ch,0c1h,050h,0c1h,044h,0c1h,038h	; 51ec  .....t.h.\.P.D.8
	defb 0c1h,02eh,0c1h,024h,0c1h,01ah,0c1h,010h,0c1h,006h,0c0h,0fch,0c0h,0f2h,0b0h,0e8h	; 51fc  ...$............
	defb 0b0h,0e0h,0b0h,0d8h,0b0h,0d0h,0b0h,0c8h,0b0h,0c0h,0ffh,022h,001h,0d0h,02ah,0d0h	; 520c  ..........."..*.
	defb 01ch,0c0h,02dh,0c0h,01eh,0b0h,02ah,0b0h,01ch,0ffh,022h,001h,0c0h,074h,0c0h,094h	; 521c  ..-...*..."..t..
	defb 0d0h,0a4h,0d0h,0b4h,0d0h,0c4h,0d0h,0d4h,0c0h,0c4h,0c0h,0b4h,0c0h,0a4h,0b0h,094h	; 522c  ................
	defb 0b0h,084h,0b0h,074h,0b0h,064h,022h,002h,090h,054h,022h,003h,080h,054h,022h,004h	; 523c  ...t.d"..T"..T".
	defb 070h,054h,022h,002h,070h,054h,060h,054h,050h,054h,0ffh,022h,001h,0d0h,023h,030h	; 524c  pT".pT`TPT."..#0
	defb 013h,0d0h,026h,0d0h,013h,0c0h,026h,0c0h,013h,0b0h,027h,0b0h,014h,090h,027h,090h	; 525c  ..&...&...'...'.
	defb 014h,080h,027h,080h,014h,070h,027h,060h,014h,040h,013h,040h,013h,0ffh,022h,001h	; 526c  ..'..p'`.@.@..".
	defb 0d1h,0fch,0a1h,0fch,081h,0fch,0d1h,0c3h,0a1h,0c3h,081h,0c3h,0d1h,093h,0a1h,093h	; 527c  ................
	defb 081h,093h,0d1h,064h,0a1h,064h,081h,064h,0d1h,039h,0a1h,039h,081h,039h,0d1h,012h	; 528c  ...d.d.d.9.9.9..
	defb 0a1h,012h,081h,012h,0d0h,0f6h,0a0h,0f6h,080h,0f6h,0d0h,0d0h,0a0h,0d0h,080h,0d0h	; 529c  ................
	defb 0d0h,0b5h,0a0h,0b5h,080h,0b5h,0d0h,09eh,0a0h,09eh,080h,09eh,0d0h,08bh,0a0h,08bh	; 52ac  ................
	defb 080h,08bh,0d0h,07ch,0a0h,07ch,080h,07ch,0d0h,071h,0a0h,071h,080h,071h,0d0h,06ah	; 52bc  ...|.|.|.q.q.q.j
	defb 0a0h,06ah,080h,06ah,0d0h,067h,0a0h,067h,080h,067h,0ffh,023h,004h,015h,0f0h,015h	; 52cc  .j.j.g.g.g.#....
	defb 0f0h,010h,0f0h,02ah,0f0h,020h,000h,000h,0e0h,010h,0e0h,00ah,0e0h,025h,0e0h,01ah	; 52dc  ...*. .......%..
	defb 000h,000h,0b0h,015h,0b0h,010h,0b0h,02ah,0b0h,020h,000h,000h,0a0h,010h,0a0h,00ah	; 52ec  .......*. ......
	defb 0a0h,025h,0a0h,01ah,000h,000h,080h,015h,080h,010h,080h,02ah,080h,020h,000h,000h	; 52fc  .%.........*. ..
	defb 070h,010h,070h,00ah,070h,025h,070h,01ah,0ffh,022h,01eh,0b0h,07eh,0b0h,09fh,0ffh	; 530c  p.p.p%p.."..~...
	defb 022h,001h,0e0h,0beh,0e0h,03eh,0e0h,0beh,0d0h,03eh,0d0h,0beh,0d0h,03eh,0c0h,0beh	; 531c  "....>...>...>..
	defb 0c0h,03eh,0c0h,0beh,0b0h,03eh,0b0h,0beh,0b0h,03eh,0b0h,0beh,0a0h,03eh,0a0h,0beh	; 532c  .>...>...>...>..
	defb 0a0h,03eh,0a0h,0beh,090h,03eh,090h,0beh,090h,03eh,090h,0beh,080h,03eh,080h,0beh	; 533c  .>...>...>...>..
	defb 080h,03eh,080h,0beh,0ffh,022h,001h,0e0h,040h,0e0h,0c0h,0d0h,040h,0c0h,0c0h,0b0h	; 534c  .>..."..@...@...
	defb 040h,030h,000h,030h,000h,0e0h,0b0h,0e0h,060h,0e0h,0b0h,0e0h,060h,0d0h,0b0h,0d0h	; 535c  @0.0....`...`...
	defb 060h,0d0h,0b0h,0d0h,060h,0c0h,0b0h,0c0h,060h,0c0h,0b0h,0c0h,060h,0b0h,0b0h,0b0h	; 536c  `...`...`...`...
	defb 060h,0b0h,0b0h,0b0h,060h,0a0h,0b0h,0a0h,060h,0a0h,0b0h,0a0h,060h,090h,0b0h,090h	; 537c  `...`...`...`...
	defb 060h,090h,0b0h,090h,060h,080h,0b0h,080h,060h,080h,0b0h,080h,060h,070h,0b0h,070h	; 538c  `...`...`...`p.p
	defb 060h,070h,0b0h,070h,060h,060h,0b0h,060h,060h,060h,0b0h,060h,060h,050h,0b0h,050h	; 539c  `p.p``.```.``P.P
	defb 060h,050h,0b0h,050h,060h,040h,0b0h,040h,060h,040h,0b0h,040h,060h,030h,0b0h,030h	; 53ac  `P.P`@.@`@.@`0.0
	defb 060h,030h,0b0h,030h,060h,0ffh,022h,001h,0d1h,040h,0d1h,034h,0d1h,028h,0d1h,01ch	; 53bc  `0.0`."..@.4.(..
	defb 0d1h,010h,0d1h,004h,0d0h,0f8h,0d0h,0ech,0d0h,0e0h,0d0h,0d4h,0d1h,027h,0d1h,01bh	; 53cc  .............'..
	defb 0d1h,00fh,0d1h,003h,0d0h,0f7h,0d0h,0e8h,0d0h,0dfh,0d0h,0d3h,0d0h,0c7h,0d0h,0bbh	; 53dc  ................
	defb 0d1h,017h,0d1h,00bh,0d0h,0ddh,0d0h,0f3h,0d0h,0e7h,0d0h,0dbh,0d0h,0cfh,0d0h,0c3h	; 53ec  ................
	defb 0d0h,0b7h,0d0h,0abh,0d1h,007h,0d0h,0fbh,0d0h,0efh,0d0h,0e3h,0d0h,0d7h,0d0h,0cbh	; 53fc  ................
	defb 0d0h,0bfh,0d0h,0b3h,0d0h,0a7h,0d0h,09bh,0b0h,0f7h,0b0h,0ebh,0b0h,0dfh,0b0h,0d3h	; 540c  ................
	defb 0b0h,0c7h,0b0h,0bbh,0b0h,0afh,0b0h,0a3h,0b0h,097h,0b0h,08bh,0b0h,07fh,090h,0e0h	; 541c  ................
	defb 090h,0d4h,090h,0c8h,090h,0bch,090h,0b0h,090h,0a4h,090h,098h,090h,08ch,090h,080h	; 542c  ................
	defb 090h,074h,090h,068h,090h,05ch,090h,050h,0ffh,023h,001h,01fh,0e1h,080h,0f2h,080h	; 543c  .t.h.\.P.#......
	defb 0f3h,080h,0e4h,080h,0e5h,080h,0d6h,080h,0c7h,080h,0b8h,080h,0a9h,080h,021h,002h	; 544c  ..............!.
	defb 018h,0f0h,000h,0d0h,000h,0e0h,000h,0c0h,000h,021h,006h,01dh,0f0h,000h,0e0h,000h	; 545c  .........!......
	defb 0d0h,000h,0c0h,000h,0b0h,000h,0a0h,000h,090h,000h,080h,000h,070h,000h,060h,000h	; 546c  ............p.`.
	defb 0ffh,0d1h,0fch,088h,0e1h,004h,074h,044h,074h,0fch,023h,0e0h,009h,0ffh,0d6h,0f6h	; 547c  ......tDt.#.....
	defb 000h,0e1h,041h,0f7h,000h,041h,0f8h,000h,041h,0f9h,000h,041h,0fah,000h,04fh,0f9h	; 548c  ..A..A..A..A..O.
	defb 000h,041h,0f8h,000h,041h,0f7h,000h,041h,0f6h,000h,040h,0c0h,021h,0f7h,000h,021h	; 549c  .A..A..A..@.!..!
	defb 0f8h,000h,021h,0f9h,000h,021h,0fah,000h,02fh,0f9h,000h,021h,0f8h,000h,021h,0f7h	; 54ac  ..!..!../..!..!.
	defb 000h,021h,0f6h,000h,020h,0c0h,0feh,002h,08ah,054h,0d6h,0fbh,041h,0e2h,043h,001h	; 54bc  .!.. ....T..A.C.
	defb 0fbh,022h,073h,041h,051h,07dh,043h,0fbh,041h,023h,0fbh,022h,095h,051h,071h,099h	; 54cc  ."sAQ}C.A#.".Qq.
	defb 0fbh,041h,073h,053h,0feh,002h,0c6h,054h,0d6h,0fbh,036h,0e3h,091h,0feh,000h,0c2h	; 54dc  .AsS...T..6.....	DISCO: datos distintos del cartucho (datos partituras) (desde 0x54E4, 14 bytes)
	defb 056h,091h,0feh,000h,0c2h,056h,0fbh,041h,0e2h,043h,001h,0fbh,022h,073h,041h,051h	; 54ec  V....V.A.C.."sAQ
	defb 079h,0fbh,041h,093h,073h,0fbh,021h,055h,0dch,0e1h,000h,007h,0d6h,0e2h,091h,0e1h	; 54fc  y.A.s.!U........
	defb 053h,0fch,041h,055h,071h,0fbh,022h,043h,0fch,041h,001h,021h,041h,053h,071h,0fbh	; 550c  S.AUq."C.A.!ASq.
	defb 022h,043h,0fch,041h,001h,021h,041h,053h,071h,0fbh,021h,009h,0fch,041h,053h,071h	; 551c  "C.A.!ASq.!..ASq
	defb 0fbh,021h,009h,0fch,041h,053h,071h,0fbh,022h,043h,0fch,041h,001h,021h,041h,053h	; 552c  .!..ASq."C.A.!AS
	defb 071h,0fbh,022h,043h,0fch,041h,001h,021h,041h,053h,071h,0fbh,021h,009h,0fch,041h	; 553c  q."C.A.!ASq.!..A
	defb 053h,071h,0fbh,021h,009h,0f9h,000h,0e2h,0b1h,0fah,000h,0b1h,0fbh,000h,0b1h,0fbh	; 554c  Sq.!............
	defb 041h,0e1h,001h,0c3h,0f9h,000h,0e2h,0b1h,0fah,000h,0b1h,0f9h,000h,0b1h,0fch,041h	; 555c  A..............A
	defb 0e1h,001h,0c3h,023h,003h,0fbh,011h,025h,0dch,048h,0d6h,0fch,041h,023h,043h,0f9h	; 556c  ...#...%.H..A#C.
	defb 000h,0e2h,0b1h,0fah,000h,0b1h,0fbh,000h,0b1h,0fbh,041h,0e1h,001h,0c3h,0f9h,000h	; 557c  ..........A.....
	defb 0e2h,0b1h,0fah,000h,0b1h,0f9h,000h,0b1h,0fbh,041h,0e1h,001h,0c3h,023h,003h,0fbh	; 558c  .........A...#..
	defb 011h,025h,0dch,0fah,000h,04ah,0d4h,0f9h,000h,041h,0f8h,000h,040h,0f7h,000h,040h	; 559c  .%...J...A..@..@
	defb 0f6h,000h,040h,0f5h,000h,040h,0d6h,0fbh,036h,0e3h,091h,0feh,000h,0c2h,056h,091h	; 55ac  ..@..@..6.....V.	DISCO: datos distintos del cartucho (datos partituras) (desde 0x55B9, 33 bytes)
	defb 0feh,000h,0c2h,056h,051h,0feh,000h,0dfh,056h,071h,0feh,006h,0c5h,055h,020h,040h	; 55bc  ...VQ...Vq...U @
	defb 071h,081h,0feh,006h,0cdh,055h,030h,050h,081h,0a1h,0feh,006h,0d5h,055h,050h,070h	; 55cc  q....U0P.....UPp
	defb 0a1h,0e2h,002h,0cch,0cfh,0feh,0ffh,08ah,054h,0feh,000h,0ach,056h,0feh,000h,0bbh	; 55dc  ........T...V...	DISCO: datos distintos del cartucho (datos partituras) (desde 0x55E5, 19 bytes)
	defb 056h,0a0h,0a0h,0a1h,0a1h,0a1h,0feh,000h,0ach,056h,0feh,000h,0bbh,056h,0a0h,0a0h	; 55ec  V........V...V..
	defb 0a1h,0a0h,0a0h,0a1h,0feh,000h,0ach,056h,0feh,000h,0bbh,056h,0a0h,0a0h,0a1h,0a0h	; 55fc  .......V...V....	DISCO: datos distintos del cartucho (datos partituras) (desde 0x5602, 4 bytes)
	defb 0a0h,0a1h,0feh,000h,0ach	; 560c

; ======================================================================
; CODIGO 0x5611..0x5616  (5 bytes)
; ======================================================================


L_5611:
	ld d,(hl)			;5611   ; DISCO: cambia en datos partituras; en el cartucho, `ld a,004h / ld (0e3a1h),a / ld a,017h`
	cp 000h		;5612
L_5614:
	cp e			;5614
	ld d,(hl)			;5615

; ----------------------------------------------------------------------
; DATOS partituras (tramo): Las melodias y los efectos del cartucho, en el
;   lenguaje que interpreta 0x4E46: 0xFE salta, 0xFF acaba, el nibble alto 2
;   cambia de instrumento, el 1 pone el ruido y lo demas son notas con su
;   volumen y su octava
;   0x5616..0x5c60  (1610 bytes)  de 0x50cc..0x5c60 (2964 bytes)
DATA_partituras_5616:
	defb 0a0h,0a0h,0a1h,0a0h,0a0h,0a1h,0fbh,036h,0e4h,091h,0feh,000h,0c2h,056h,091h,0feh	; 5616  .......6.....V..	DISCO: datos distintos del cartucho (datos partituras) (desde 0x5622, 16 bytes)
	defb 000h,0c2h,056h,0feh,000h,0ach,056h,0e4h,051h,0feh,00ch,02eh,056h,050h,050h,051h	; 5626  ..V...V.Q...VPPQ
	defb 051h,051h,0feh,000h,0e8h,056h,0feh,000h,0e8h,056h,0fch,035h,051h,0feh,000h,0dfh	; 5636  QQ...V...V.5Q...	DISCO: datos distintos del cartucho (datos partituras) (desde 0x563C, 14 bytes)
	defb 056h,051h,0feh,000h,0dfh,056h,0fch,035h,001h,001h,001h,001h,001h,001h,000h,000h	; 5646  VQ...V.5........
	defb 001h,0feh,002h,04eh,056h,051h,0feh,000h,0dfh,056h,051h,0feh,000h,0dfh,056h,0fch	; 5656  ...NVQ...VQ...V.	DISCO: datos distintos del cartucho (datos partituras) (desde 0x565B, 17 bytes)
	defb 035h,001h,0feh,006h,067h,056h,000h,000h,001h,0fch,026h,0e4h,071h,0feh,006h,072h	; 5666  5...gV....&.q..r
	defb 056h,070h,070h,071h,0fbh,027h,0e4h,091h,0feh,000h,0c2h,056h,091h,0feh,000h,0c2h	; 5676  Vppq.'.....V....	DISCO: datos distintos del cartucho (datos partituras) (desde 0x5680, 33 bytes)
	defb 056h,051h,0feh,000h,0dfh,056h,071h,0feh,006h,08ch,056h,020h,040h,071h,081h,0feh	; 5686  VQ...Vq...V @q..
	defb 006h,094h,056h,030h,050h,081h,0a1h,0feh,006h,09ch,056h,050h,070h,0a1h,0e3h,002h	; 5696  ..V0P.....VPp...
	defb 0cch,0cfh,0feh,0ffh,0e5h,055h,0d6h,0fdh,035h,0e3h,001h,0feh,00ch,0b0h,056h,000h	; 56a6  .....U..5.....V.	DISCO: datos distintos del cartucho (datos partituras) (desde 0x56AC, 9 bytes)
	defb 000h,001h,001h,001h,0ffh,0e4h,0a1h,0feh,00ch,0bch,056h,0ffh,091h,0feh,005h,0c2h	; 56b6  ..........V.....	DISCO: datos distintos del cartucho (datos partituras) (desde 0x56C1, 13 bytes)
	defb 056h,040h,070h,091h,0feh,007h,0c9h,056h,040h,070h,091h,071h,071h,071h,071h,071h	; 56c6  V@p....V@p.qqqqq
	defb 071h,020h,040h,071h,0feh,002h,0d1h,056h,0ffh,051h,051h,051h,051h,051h,000h,020h	; 56d6  q @q...V.QQQQQ.
	defb 051h,0ffh,0fdh,032h,0e3h,001h,0fch,032h,0e2h,001h,0feh,008h,0e8h,056h,0fdh,032h	; 56e6  Q..2...2.....V.2
	defb 0e4h,051h,0fch,032h,0e3h,051h,0feh,004h,0f4h,056h,0fdh,032h,0e4h,071h,0fch,032h	; 56f6  .Q.2.Q...V.2.q.2
	defb 0e3h,071h,0feh,004h,000h,057h,0ffh,0d4h,0fdh,041h,0e2h,060h,0fah,000h,060h,0f9h	; 5706  .q...W...A.`..`.
	defb 000h,060h,0f8h,000h,060h,0f7h,081h,060h,0d5h,0fch,051h,061h,0d4h,0fch,000h,070h	; 5716  .`..`..`..Qa...p
	defb 0fah,000h,070h,0f9h,000h,070h,0f8h,000h,070h,0f7h,081h,070h,0d5h,0fch,051h,071h	; 5726  ..p..p..p..p..Qq
	defb 091h,0fch,021h,0e1h,023h,0e2h,091h,0e1h,021h,0d4h,0fah,000h,000h,0f9h,000h,000h	; 5736  ..!.#...!.......
	defb 0f8h,000h,000h,0f7h,000h,000h,0f6h,081h,000h,0d5h,0fch,021h,0e2h,091h,0e1h,021h	; 5746  ...........!...!
	defb 003h,0e2h,091h,0e1h,021h,0d4h,0fah,000h,000h,0f9h,000h,000h,0f8h,000h,000h,0f7h	; 5756  ....!...........
	defb 000h,000h,0f6h,081h,000h,0d5h,0fch,021h,0e2h,091h,0e1h,041h,023h,0e2h,091h,0e1h	; 5766  .......!...A#...
	defb 041h,0d4h,0fah,000h,020h,0f9h,000h,020h,0f8h,000h,020h,0f7h,000h,020h,0f6h,081h	; 5776  A... .. .. .. ..
	defb 020h,0d5h,0fch,011h,0e2h,091h,0e1h,071h,061h,0feh,002h,00dh,057h,0d5h,0fch,012h	; 5786   ......qa...W...
	defb 0e1h,045h,0fch,041h,023h,0fch,021h,021h,0fbh,001h,04bh,0fch,041h,023h,043h,0fch	; 5796  .E.A#.!!..K.A#C.
	defb 022h,045h,068h,0c0h,0d4h,0f6h,000h,060h,0f7h,000h,060h,0f8h,000h,060h,0f9h,000h	; 57a6  "Eh....`..`..`..
	defb 061h,0d5h,0fah,000h,061h,0fbh,000h,061h,0fch,000h,066h,0fbh,000h,060h,0feh,002h	; 57b6  a...a..a..f..`..
	defb 093h,057h,0feh,0ffh,00dh,057h,0feh,000h,00ch,058h,0feh,000h,01ah,058h,0fdh,024h	; 57c6  .W...W...X...X.$	DISCO: datos distintos del cartucho (datos partituras) (desde 0x57C8, 10 bytes)
	defb 0e3h,021h,0fch,041h,0e2h,021h,0feh,00ch,0d4h,057h,0feh,000h,01ah,058h,0fdh,024h	; 57d6  .!.A.!...W...X.$	DISCO: datos distintos del cartucho (datos partituras) (desde 0x57E0, 2 bytes)
	defb 0e3h,021h,0fch,041h,0e2h,021h,0feh,004h,0e4h,057h,0feh,000h,01ah,058h,0feh,000h	; 57e6  .!.A.!...W...X..	DISCO: datos distintos del cartucho (datos partituras) (desde 0x57F0, 26 bytes)
	defb 01ah,058h,0feh,000h,00ch,058h,0feh,000h,01ah,058h,0feh,000h,01ah,058h,0feh,000h	; 57f6  .X...X...X...X..
	defb 00ch,058h,0feh,0ffh,0cch,057h,0d5h,0fdh,024h,0e3h,021h,0fch,041h,0e2h,021h,0feh	; 5806  .X...W..$.!.A.!.
	defb 008h,00ch,058h,0ffh,0fdh,024h,0e3h,001h,0fch,041h,0e2h,001h,0feh,004h,01ah,058h	; 5816  ..X..$...A.....X
	defb 0ffh,0ddh,0fch,028h,0c0h,0e3h,000h,0e4h,070h,0e3h,010h,0e4h,070h,0feh,0ffh,02bh	; 5826  ...(....p...p..+
	defb 058h,0ddh,0fch,028h,0c0h,0e2h,000h,0e3h,070h,0e2h,010h,0e3h,070h,0feh,0ffh,03bh	; 5836  X..(....p...p...
	defb 058h,0d5h,0fbh,021h,0e1h,001h,0e2h,0b1h,091h,0b1h,0feh,010h,047h,058h,0e0h,001h	; 5846  X..!........GX..
	defb 0e1h,0b1h,091h,0b1h,0feh,010h,054h,058h,0feh,0ffh,047h,058h,0d5h,0fch,032h,0e3h	; 5856  ......TX..GX..2.	DISCO: datos distintos del cartucho (datos partituras) (desde 0x585E, 20 bytes)
	defb 051h,0feh,008h,062h,058h,071h,0feh,008h,06bh,058h,0feh,0ffh,062h,058h,0d6h,0fch	; 5866  Q..bXq..kX..bX..
	defb 000h,0e3h,074h,0c6h,0feh,008h,078h,058h,0d9h,0cfh,0cfh,0d6h,0f6h,000h,0e2h,053h	; 5876  ..t...xX.......S
	defb 0f7h,000h,053h,0f8h,000h,053h,0f9h,000h,053h,0fah,000h,053h,0fbh,000h,057h,0fah	; 5886  ..S..S..S..S..W.
	defb 000h,057h,0f9h,000h,053h,0f8h,000h,053h,0f7h,000h,053h,0d6h,0f6h,000h,0e2h,077h	; 5896  .W..S..S..S....w
	defb 0f7h,000h,073h,0f8h,000h,073h,0f9h,000h,073h,0fah,000h,073h,0fbh,000h,077h,0fah	; 58a6  ..s..s..s..s..w.
	defb 000h,073h,0f9h,000h,073h,0f8h,000h,073h,0f7h,000h,073h,0d2h,098h,0f8h,000h,098h	; 58b6  .s..s..s..s.....
	defb 0f9h,000h,098h,0d4h,0fah,000h,098h,0d2h,0f9h,000h,098h,0f8h,000h,098h,0f7h,000h	; 58c6  ................
	defb 098h,0b8h,0f8h,000h,0b8h,0f9h,000h,0b8h,0d4h,0fah,000h,0b8h,0d2h,0f9h,000h,0b8h	; 58d6  ................
	defb 0f8h,000h,0b8h,0f7h,000h,0b8h,0d1h,0fbh,0dfh,0e0h,050h,070h,050h,070h,051h,0c1h	; 58e6  ..........PpPpQ.
	defb 000h,020h,000h,020h,001h,0c1h,070h,090h,070h,090h,071h,0c1h,030h,050h,030h,050h	; 58f6  . . ..p.p.q.0P0P
	defb 031h,0c1h,000h,020h,000h,020h,001h,0ceh,0feh,002h,0ech,058h,0feh,0ffh,081h,058h	; 5906  1.. . .....X...X	DISCO: datos distintos del cartucho (datos partituras) (desde 0x5912, 2 bytes)
	defb 0dfh,0fch,003h,0e3h,0cfh,0d4h,0cbh,0feh,000h,076h,059h,0feh,000h,076h,059h,0feh	; 5916  .........vY..vY.	DISCO: datos distintos del cartucho (datos partituras) (desde 0x5921, 6 bytes)
	defb 000h,076h,059h,0e3h,030h,0e4h,0a0h,0e3h,030h,0e4h,0a0h,0e3h,010h,0e4h,0a0h,0e3h	; 5926  .vY.0...0.......
	defb 000h,0e4h,0a0h,0e3h,010h,0e4h,0a0h,0e3h,030h,0e4h,0a0h,0e3h,010h,0e4h,0a0h,0e3h	; 5936  ........0.......
	defb 000h,0e4h,0a0h,0feh,002h,029h,059h,0e3h,050h,000h,050h,000h,030h,000h,020h,000h	; 5946  .....)Y.P.P.0. .
	defb 030h,000h,050h,000h,030h,000h,020h,000h,070h,020h,070h,020h,050h,020h,040h,020h	; 5956  0.P.0. .p p P @
	defb 050h,020h,070h,020h,050h,020h,040h,020h,0dah,0c9h,0d6h,0c0h,0feh,0ffh,025h,059h	; 5966  P p P @ ......%Y
	defb 0d9h,0fdh,013h,0e3h,010h,0e4h,080h,0e3h,010h,0e4h,080h,0b0h,080h,0a0h,080h,0b0h	; 5976  ................
	defb 080h,0e3h,010h,0e4h,080h,0b0h,080h,0a0h,080h,0feh,002h,079h,059h,0ffh,0d8h,0fdh	; 5986  ...........yY...
	defb 061h,0e1h,071h,070h,070h,070h,070h,0feh,004h,094h,059h,0d4h,0fch,03fh,0e3h,0b0h	; 5996  a.qpppp...Y..?..
	defb 0c2h,0d1h,0c0h,0d4h,0e2h,000h,0c0h,0d4h,0fbh,020h,009h,0c1h,0fch,020h,0e3h,093h	; 59a6  ......... ... ..
	defb 0c1h,0d1h,0c0h,0d8h,0fbh,030h,0e2h,0b8h,0ffh,0d8h,0fah,051h,0e2h,070h,0c0h,070h	; 59b6  .....0.....Q.p.p
	defb 0fch,022h,0e3h,070h,0e2h,000h,070h,0d4h,0fch,033h,054h,0c0h,044h,0c0h,0d8h,050h	; 59c6  .".p..p..3T.D..P
	defb 040h,000h,0d8h,0fch,030h,0e3h,077h,0d7h,0c0h,0e8h,0d4h,0fdh,030h,0e1h,020h,0c2h	; 59d6  @...0.w.....0. .
	defb 0d2h,0fdh,03fh,041h,0c1h,0d8h,0fdh,020h,044h,0c0h,0d1h,0c0h,0d2h,009h,0c1h,0d1h	; 59e6  ..?A... D.......
	defb 0c0h,0d8h,0e1h,028h,0c6h,0ffh,0e8h,0d8h,0fdh,024h,0e2h,0c2h,070h,0e1h,000h,070h	; 59f6  ...(.....$..p..p
	defb 0d4h,0fdh,033h,054h,0c0h,044h,0c0h,0d8h,0fdh,033h,050h,040h,000h,0d8h,0fdh,03fh	; 5a06  ..3T.D...3P@...?
	defb 0e2h,078h,0d4h,0fch,030h,0e3h,070h,0c2h,0d2h,0fdh,035h,071h,0c1h,0d8h,0fch,030h	; 5a16  .x..0.p...5q...0
	defb 074h,0c0h,0d1h,0c0h,0d2h,0fch,030h,0e3h,049h,0c1h,0d1h,0c0h,0d8h,0fch,030h,078h	; 5a26  t.....0.I.....0x
	defb 0ffh,0d5h,0fbh,001h,0e2h,0c0h,0d1h,0c0h,0d5h,040h,060h,040h,080h,040h,060h,040h	; 5a36  .........@`@.@`@
	defb 0d5h,0fch,0f1h,080h,0d8h,0fch,03fh,0e3h,040h,0c0h,040h,0d5h,0fch,030h,047h,0c0h	; 5a46  ......?.@.@..0G.
	defb 0d8h,0fbh,012h,090h,080h,060h,0d6h,0fbh,030h,0b8h,0ffh,0e8h,0d5h,0fch,023h,0e1h	; 5a56  .....`..0.....#.
	defb 0c0h,040h,060h,040h,080h,040h,060h,040h,080h,0d1h,0c0h,0d8h,0fdh,03ch,0e2h,040h	; 5a66  .@`@.@`@.....<.@
	defb 0c0h,040h,0d4h,0fdh,030h,0bah,0d8h,0fdh,020h,0e1h,010h,0e2h,0b0h,090h,0d6h,0fdh	; 5a76  .@..0... .......
	defb 020h,0e1h,048h,0c7h,0ffh,0d5h,0fch,033h,0e1h,0c0h,040h,060h,040h,080h,040h,060h	; 5a86   .H....3..@`@.@`
	defb 040h,0d5h,080h,0d8h,0e3h,0b0h,0c0h,0b0h,0d5h,0fch,014h,0e2h,048h,0d8h,090h,0fbh	; 5a96  @...........H...
	defb 012h,080h,060h,0d6h,0fch,030h,0b8h,0ffh,0feh,000h,0cbh,05ah,0ffh,0e8h,0d3h,0c0h	; 5aa6  ..`..0.....Z....	DISCO: datos distintos del cartucho (datos partituras) (desde 0x5AB2, 6 bytes)
	defb 0feh,000h,0cbh,05ah,0c6h,0ffh,0d6h,0fbh,022h,0e0h,040h,0c0h,040h,040h,020h,000h	; 5ab6  ...Z....".@.@@ .
	defb 040h,0c0h,050h,078h,0ffh,0d6h,0fch,033h,0e1h,040h,0c0h,040h,040h,020h,000h,040h	; 5ac6  @.Px...3.@.@@ .@
	defb 0c0h,050h,078h,0ffh,022h,001h,0a4h,010h,0c4h,010h,022h,003h,0f4h,010h,0e4h,010h	; 5ad6  .Px.".....".....
	defb 0d4h,010h,0c4h,010h,0b4h,010h,022h,005h,0c4h,010h,0b4h,010h,0a4h,010h,0b4h,010h	; 5ae6  ......".........
	defb 0a4h,010h,094h,010h,0a4h,010h,094h,010h,084h,010h,0ffh,02ah,007h,000h,020h,080h	; 5af6  ...........*.. .
	defb 000h,02ah,003h,000h,020h,080h,055h,080h,080h,080h,080h,080h,0c5h,080h,0d5h,080h	; 5b06  .*.. .U.........
	defb 0eah,081h,010h,081h,020h,081h,020h,081h,030h,081h,030h,081h,040h,081h,040h,0ffh	; 5b16  .... . .0.0.@.@.
	defb 023h,003h,01fh,0f4h,000h,010h,0e4h,000h,012h,0d4h,000h,014h,0c4h,000h,016h,0b4h	; 5b26  #...............
	defb 000h,018h,0b4h,000h,01ah,0a4h,000h,01ch,0a4h,000h,016h,0b4h,000h,018h,0b4h,000h	; 5b36  ................
	defb 01ah,0a4h,000h,01ch,0a4h,000h,01eh,094h,000h,01fh,094h,000h,01ah,0a4h,000h,01ch	; 5b46  ................
	defb 0a4h,000h,01eh,094h,000h,01fh,094h,000h,0ffh,0e8h,0d6h,0fch,030h,0e1h,0cah,0d2h	; 5b56  ............0...
	defb 002h,0feh,000h,0adh,05bh,0c0h,0d2h,0e2h,072h,0c4h,052h,0c0h,0d4h,07ch,0ffh,0d6h	; 5b66  ....[...r.R..|..
	defb 0fch,031h,0e1h,0cah,0d2h,001h,0c5h,003h,003h,003h,003h,0feh,002h,07ah,05bh,0d2h	; 5b76  .1...........z[.
	defb 0fch,050h,002h,0c4h,0e2h,092h,0c0h,0d4h,0fah,000h,0bch,0cbh,0ffh,0d6h,0fbh,033h	; 5b86  .P.............3
	defb 0e1h,0cah,0d2h,0c0h,002h,0feh,000h,0adh,05bh,0d2h,0fch,030h,042h,0c4h,002h,0d1h	; 5b96  ........[..0B...
	defb 0c0h,0d4h,0fch,040h,0e1h,02ch,0ffh,0c4h,0e2h,072h,0c0h,0e1h,00ah,0c0h,0e1h,02ah	; 5ba6  ...@.,...r.....*
	defb 0c0h,07ah,0ffh,0d2h,0fbh,011h,0e2h,0cfh,0d8h,060h,030h,0e3h,0a0h,0e2h,0a0h,060h	; 5bb6  .z.......`0....`
	defb 030h,0e1h,010h,0e2h,0a0h,060h,0b0h,080h,040h,0e1h,030h,0e2h,0b0h,080h,0e1h,080h	; 5bc6  0....`..@.0.....
	defb 030h,0e2h,0b0h,090h,060h,0e1h,020h,0e2h,090h,0e1h,040h,020h,060h,040h,090h,0d8h	; 5bd6  0...`. ...@ `@..
	defb 0f9h,000h,0e1h,0b6h,0d1h,0f8h,000h,0b0h,0f7h,000h,0b0h,0f6h,000h,0b0h,0f5h,000h	; 5be6  ................
	defb 0b0h,0ffh,0e8h,0d2h,0fch,011h,0e1h,0ceh,0d2h,063h,033h,0e2h,0a3h,0e1h,0a3h,063h	; 5bf6  .........c3....c
	defb 033h,0e0h,013h,0e1h,0a3h,063h,0b3h,083h,043h,0e0h,033h,0e1h,0b3h,083h,0e0h,083h	; 5c06  3....c..C.3.....
	defb 033h,0e1h,0b3h,093h,063h,0e0h,023h,0e1h,093h,0e0h,043h,023h,063h,043h,093h,0d8h	; 5c16  3...c.#...C#cC..
	defb 0f8h,000h,0b6h,0d1h,0f7h,000h,0b0h,0f6h,000h,0b0h,0f5h,000h,0b0h,0f4h,000h,0b0h	; 5c26  ................
	defb 0ffh,0d2h,0fch,025h,0e2h,0ceh,0d6h,0a7h,0a3h,0d2h,0bah,0c0h,0bah,0c0h,0bah,0c0h	; 5c36  ...%............
	defb 0d8h,0fah,000h,0e1h,01eh,0d6h,0f9h,000h,010h,0f8h,000h,010h,0f7h,000h,010h,0f6h	; 5c46  ................
	defb 000h,010h,0f5h,000h,010h,0f4h,000h,010h,0ffh,0ffh	; 5c56  ..........

; ======================================================================
; CODIGO 0x5c60..0x5f56  (758 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EMPIEZA LA PARTIDA. Deja la RAM del juego en su estado de salida: por donde va el decorado, donde estan las dos naves, los enemigos apagados y los sprites fuera de la pantalla. Y al final descomprime el mapa y sube los patrones de sprite, que son los mismos en las cinco fases.
; ----------------------------------------------------------------------
empieza_la_partida:
	ld a,004h		;5c60   ; la altura a la que aparece el jefe
	ld (0e3a1h),a		;5c62
	ld a,017h		;5c65
	ld (0ebf0h),a		;5c67   ; por donde empieza el decorado: la fila 23
	ld a,021h		;5c6a
	ld (0ebb0h),a		;5c6c   ; el hito de la primera nube
	ld a,0edh		;5c6f
	ld (0ebb3h),a		;5c71   ; y el de la primera melodia
	ld hl,00105h		;5c74   ; donde arranca la nave
	ld (0ebb6h),hl		;5c77   ; el hito del jefe
	ld a,h			;5c7a   ; H vale uno: la semilla de la tabla de premios
	ld (0e087h),a		;5c7b   ; la bomba del primero, cargada
	ld (0e08dh),a		;5c7e   ; y la del segundo
	ld (0eb8ch),a		;5c81   ; la tabla de premios, escrita a mano: potencia en la casilla 4
	rlca			;5c84   ; doblando cada vez
	ld (0eb90h),a		;5c85   ; doble disparo en la 8
	rlca			;5c88
	ld (0eb98h),a		;5c89   ; el brazo en la 16
	rlca			;5c8c
	ld (0eb9ch),a		;5c8d   ; el arma en la 20
	rlca			;5c90
	ld (0eba8h),a		;5c91   ; y el escudo en la 32
	ld hl,00700h		;5c94   ; el patron y el color de la nave 1
	ld (0ef82h),hl		;5c97
	ld hl,00f04h		;5c9a   ; y su segundo sprite
	ld (0ef86h),hl		;5c9d
	ld a,030h		;5ca0
	ld (0e34bh),a		;5ca2   ; la cuenta del aviso
	call es_el_segundo_jugador		;5ca5   ; con dos jugadores
	jr nz,L_5CD3		;5ca8
	ld hl,00118h		;5caa   ; cada nave tiene su sitio
	ld (0ef8ah),hl		;5cad   ; los dos sprites del segundo
	ld (0ef8eh),hl		;5cb0
	ld a,(0f0ffh)		;5cb3   ; el truco que se apunto en 0xF0FF
	and 001h		;5cb6   ; el bit 0 del truco
	jr z,L_5CEC		;5cb8
	ld a,006h		;5cba   ; da potencia de salida
	ld (0e083h),a		;5cbc
	ld a,010h		;5cbf
	ld (0e095h),a		;5cc1   ; y dieciseis usos de arma
	ld hl,0e0b1h		;5cc4   ; y campanas ya cargadas
	ld a,078h		;5cc7   ; con dos tandas de veinte casillas
	call pon_veinte_alternas		;5cc9
	ld a,040h		;5ccc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call pon_veinte_alternas		;5cce
	jr L_5CEC		;5cd1
L_5CD3:
	ld hl,0060ch		;5cd3   ; y con uno solo, la nave va en medio
	ld (0ef8ah),hl		;5cd6   ; los dos sprites
	ld hl,00f10h		;5cd9
	ld (0ef8eh),hl		;5cdc
	ld a,001h		;5cdf
	ld (0e088h),a		;5ce1   ; con la bomba cargada
	ld (0e08eh),a		;5ce4
	ld a,030h		;5ce7
	ld (0e343h),a		;5ce9
L_5CEC:
	ld a,0e0h		;5cec   ; Y = 0xE0
	ld hl,0e104h		;5cee   ; los sprites de los premios
	ld de,00008h		;5cf1   ; ocho bytes por sprite
	ld b,006h		;5cf4   ; seis premios
L_5CF6:
	ld (hl),a			;5cf6
	add hl,de			;5cf7
	djnz L_5CF6		;5cf8
	ld hl,0e0a1h		;5cfa   ; y los de las naves
	ld b,004h		;5cfd   ; cuatro sprites
	ld e,b			;5cff
L_5D00:
	ld (hl),a			;5d00   ; los sprites de las dos naves
	add hl,de			;5d01
	djnz L_5D00		;5d02
	ld (0e143h),a		;5d04   ; y los de las bombas, las campanas y las nubes
	ld (0e14dh),a		;5d07
	ld (0e377h),a		;5d0a
	ld (0e387h),a		;5d0d
	ld (0e397h),a		;5d10
	ld (0e355h),a		;5d13
	ld (0e35dh),a		;5d16
	call pon_el_color_del_marcador		;5d19   ; el marcador
	ld ix,0e160h		;5d1c   ; los catorce enemigos
	ld de,00020h		;5d20
	ld b,00eh		;5d23
L_5D25:
	ld (ix+001h),0ffh		;5d25   ; los catorce enemigos, apagados
	ld (ix+007h),0e0h		;5d29   ; y sus sprites, fuera
	ld (ix+014h),008h		;5d2d   ; con su espera de disparo
	add ix,de		;5d31
	djnz L_5D25		;5d33
	ld hl,0e334h		;5d35   ; las dos nubes
	ld (hl),028h		;5d38
L_5D3A:
	inc hl			;5d3a
	ld (hl),028h		;5d3b
	call descomprime_el_mapa		;5d3d   ; el mapa, a la RAM
	ld de,06690h		;5d40   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los sprites del marcador
	call sube_bloque		;5d43
	ld hl,03b80h		;5d46   ; y se releen de la VRAM, que es donde estan colocados
	ld de,0eb00h		;5d49
	ld bc,00051h		;5d4c
	call 00059h		;5d4f   ; BIOS LDIRMV - Block transfers to memory from VRAM
	ld de,08dcfh		;5d52   ; los patrones de sprite comunes: las naves y los disparos
	ld hl,01800h		;5d55   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld bc,01100h		;5d58
	call sube_patrones_de_sprite		;5d5b
	ld de,08edfh		;5d5e   ; y las campanas
	ld hl,01a20h		;5d61
	ld bc,00501h		;5d64
	call sube_patrones_de_sprite		;5d67
	ld de,08f7fh		;5d6a   ; y un bloque suelto mas
	call sube_bloque		;5d6d
	ld hl,01d40h		;5d70   ; los ultimos, sin filtro
	ld de,049e9h		;5d73
	ld c,000h		;5d76
	call sube_bloque_a_hl		;5d78
	ld a,(0e002h)		;5d7b   ; el bit 6 de los bits de modo
	add a,a			;5d7e
	ret p			;5d7f   ; sin el no hay musica: es la demostracion
	ld a,0d6h		;5d80   ; y con el, arranca la de la fase
	ld (0e05dh),a		;5d82
	ld a,0e2h		;5d85
	jp 0c82bh		;5d87   ; DISCO: al gancho (pide_1) en vez de `jp pide_un_sonido_si_se_juega`
pon_veinte_alternas:
	ld b,014h		;5d8a   ; veinte casillas de dos en dos
L_5D8C:
	ld (hl),a			;5d8c
	inc l			;5d8d
	inc l			;5d8e
	djnz L_5D8C		;5d8f
	ret			;5d91

; ----------------------------------------------------------------------
; EL CUADRO DE JUEGO. Lo que corre entero en cada interrupcion mientras se juega: primero se sube a la VRAM lo que se calculo en el cuadro anterior -sprites y pantalla-, y luego se calcula el siguiente. Ese orden es lo que hace que el dibujo no parpadee.
; ----------------------------------------------------------------------
el_cuadro_de_juego:
	call sube_los_sprites		;5d92   ; los sprites, a la VRAM
	call sube_la_pantalla		;5d95   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y la pantalla
	call avanza_el_decorado		;5d98   ; el decorado avanza una fila
	call prepara_el_marcador		;5d9b   ; el marcador
	call mira_si_toca_nube		;5d9e
	call mira_si_toca_musica		;5da1
	call pasa_de_fase		;5da4
	ld a,(0e07fh)		;5da7   ; si se acabo la partida, no se calcula nada mas
	and a			;5daa
	ret nz			;5dab
	call saca_las_oleadas		;5dac   ; las oleadas
	call mueve_los_grandes		;5daf   ; y los enemigos
	call es_el_segundo_jugador		;5db2   ; el segundo jugador
	jr nz,el_cuadro_de_los_dos		;5db5
	ld a,(0e077h)		;5db7   ; mientras le quede partida
	and a			;5dba
	jp z,lo_que_corre_siempre		;5dbb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0e078h)		;5dbe
	rra			;5dc1
	jr nc,L_5DC9		;5dc2
	call se_estrella_la_uno		;5dc4   ; la nave en llamas
	jr L_5DE6		;5dc7
L_5DC9:
	ld a,(0e087h)		;5dc9   ; con potencia puesta
	and a			;5dcc
	jr z,L_5DD4		;5dcd
	call nace_el_disparo_uno		;5dcf   ; va por el guion de potencia
	jr L_5DE3		;5dd2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_5DD4:
	call mueve_el_marcador_de_potencia		;5dd4   ; y si no, se lee el mando
	call mueve_la_nave_uno		;5dd7   ; se mueve
	call la_nave_dos_sigue_a_la_uno		;5dda   ; se dispara
	call dispara_el_uno		;5ddd   ; las bombas
	call saca_el_arma_del_uno		;5de0   ; y los choques
L_5DE3:
	call dibuja_la_nave_uno		;5de3   ; y se colocan sus sprites
L_5DE6:
	ld a,(0e077h)		;5de6
	and a			;5de9
	jp z,lo_que_corre_siempre		;5dea
	jp lo_que_va_suelto		;5ded

; ----------------------------------------------------------------------
; CUANDO JUEGAN LOS DOS. Twin Bee tiene un truco que casi ningun juego de dos jugadores de la epoca: si las dos naves se dan la mano, se pegan y vuelan juntas. Aqui se mira si los dos mandos empujan en direcciones compatibles, y (0xE094) queda a cero en cuanto uno de los dos tira para otro lado, que es lo que las separa.
; ----------------------------------------------------------------------
el_cuadro_de_los_dos:
	ld a,(0e083h)		;5df0   ; los bits de estado de la pareja
	ld c,a			;5df3
	and 010h		;5df4   ; el bit 4: van agarradas
	jr z,mueve_la_nave_del_uno		;5df6
	rl c		;5df8
	ld de,0e007h		;5dfa   ; el mando del uno
	ld hl,0e009h		;5dfd   ; y el del dos
	jr c,L_5E03		;5e00
	ex de,hl			;5e02
L_5E03:
	ld a,(de)			;5e03
	ld c,a			;5e04
	ld b,(hl)			;5e05
	or (hl)			;5e06
	ld (0e094h),a		;5e07   ; lo que empujan los dos juntos
	bit 2,c		;5e0a   ; arriba uno y abajo el otro: se sueltan
	jr z,L_5E12		;5e0c
	bit 3,b		;5e0e
	jr nz,L_5E32		;5e10
L_5E12:
	rr c		;5e12   ; y cada direccion contraria
	jr nc,L_5E1A		;5e14
	bit 1,b		;5e16
	jr nz,L_5E2C		;5e18
L_5E1A:
	rr c		;5e1a
	jr nc,L_5E22		;5e1c
	bit 0,b		;5e1e
	jr nz,L_5E2C		;5e20
L_5E22:
	rr c		;5e22
	rr c		;5e24
	jr nc,mueve_la_nave_del_uno		;5e26
	bit 2,b		;5e28
	jr z,mueve_la_nave_del_uno		;5e2a
L_5E2C:
	xor a			;5e2c   ; deja la marca a cero
	ld (0e094h),a		;5e2d
	jr mueve_la_nave_del_uno		;5e30
L_5E32:
	ld hl,0e083h		;5e32   ; y al soltarse, los dos vuelven a su estado suelto
	ld a,(hl)			;5e35
	and 00fh		;5e36
	ld (hl),a			;5e38
	inc l			;5e39
	ld a,(hl)			;5e3a
	and 00fh		;5e3b
	ld (hl),a			;5e3d
mueve_la_nave_del_uno:
	ld a,(0e077h)		;5e3e   ; el bit 0: le queda partida al primero
	rra			;5e41
	jr nc,mueve_la_nave_del_dos		;5e42
	ld a,(0e078h)		;5e44   ; el bit 0 del estado: se esta muriendo
	rra			;5e47
	jr nc,L_5E4F		;5e48
	call se_estrella_la_uno		;5e4a   ; la nave en llamas
	jr mueve_la_nave_del_dos		;5e4d
L_5E4F:
	ld a,(0e087h)		;5e4f   ; con potencia
	and a			;5e52
	jr z,L_5E5A		;5e53
	call nace_el_disparo_uno		;5e55
	jr mueve_la_nave_del_dos		;5e58   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_5E5A:
	call mueve_la_nave_uno		;5e5a
	call dibuja_la_nave_uno		;5e5d
	call dispara_el_dos		;5e60
	call saca_el_arma_del_uno		;5e63
mueve_la_nave_del_dos:
	ld a,(0e077h)		;5e66   ; y lo mismo para el segundo, con el bit 1
	rra			;5e69
	rra			;5e6a
	jr nc,L_5E90		;5e6b
	ld a,(0e078h)		;5e6d
	rra			;5e70
	rra			;5e71
	jr nc,L_5E79		;5e72
	call se_estrella_la_dos		;5e74
	jr L_5E90		;5e77
L_5E79:
	ld a,(0e088h)		;5e79
	and a			;5e7c
	jr z,L_5E84		;5e7d
	call nace_el_disparo_dos		;5e7f
	jr L_5E90		;5e82   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_5E84:
	call mueve_la_nave_dos		;5e84
	call dibuja_la_nave_dos		;5e87
	call dispara_el_dos_de_verdad		;5e8a
	call saca_el_arma_del_dos		;5e8d
L_5E90:
	ld a,(0e077h)		;5e90
	and a			;5e93
	jr z,lo_que_corre_siempre		;5e94
	call el_uno_tiene_bomba		;5e96   ; los dos apagados
	ld c,a			;5e99
	call el_dos_tiene_bomba		;5e9a
	or c			;5e9d
	call z,mira_si_se_dan_la_mano		;5e9e   ; y entonces se acaba
lo_que_va_suelto:
	call coloca_los_sprites_de_las_naves		;5ea1   ; los disparos
	call mueve_los_disparos		;5ea4   ; las bombas
	call mueve_las_armas		;5ea7   ; los choques
	call coloca_los_disparos		;5eaa
	call coloca_las_armas		;5ead
lo_que_corre_siempre:
	call saca_la_bomba_del_uno		;5eb0   ; el decorado y las campanas van siempre, se juegue o no
	call mueve_las_bombas		;5eb3   ; las bombas
	call saca_las_nubes		;5eb6   ; y las nubes van siempre, se juegue o no
	call mueve_las_nubes		;5eb9
	call reparte_el_premio		;5ebc
	call mira_las_campanas_contra_la_nave		;5ebf   ; quien recoge la campana
	call mueve_las_campanas		;5ec2
	call saca_la_oleada_del_jefe		;5ec5   ; la oleada del jefe
	call mueve_los_catorce		;5ec8
	call mueve_los_enemigos		;5ecb   ; los enemigos se mueven
	call coloca_los_enemigos		;5ece   ; y se colocan
	call recupera_la_bomba		;5ed1
	call mira_los_disparos_contra_los_enemigos		;5ed4
	call mira_los_disparos_contra_el_jefe		;5ed7
	ld a,(0ebf2h)		;5eda   ; con el jefe puesto no hay nubes
	and a			;5edd
	jr nz,L_5EE9		;5ede
	call mira_si_le_dan_a_la_nube		;5ee0
	call mira_las_naves_contra_los_grandes		;5ee3
	call mira_el_arma_contra_los_grandes		;5ee6
L_5EE9:
	ld hl,0e097h		;5ee9   ; las dos cuentas de nave recien nacida
	ld b,002h		;5eec
L_5EEE:
	ld a,(hl)			;5eee
	and a			;5eef
	jr z,L_5EF3		;5ef0
	dec (hl)			;5ef2   ; una menos
L_5EF3:
	inc l			;5ef3
	djnz L_5EEE		;5ef4
	call mira_las_naves_contra_los_enemigos		;5ef6
	call mira_las_naves_contra_los_disparos		;5ef9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp mira_las_naves_contra_el_jefe		;5efc

; ----------------------------------------------------------------------
; LA DEMOSTRACION ES UNA PARTIDA GRABADA. La escena 2 monta una partida de verdad -misma RAM, misma fase, mismo codigo- y le mete el mando por la misma puerta por la que entra el del jugador: 0x5F4E salta a 0x475A con HL en 0xE007, que es donde 0x4761 deja lo que ha leido del mando. Lo que se juega son los 28 valores del guion de 0x5F56, uno cada 32 cuadros, hasta el 0xFF que corta la partida. Y para que la misma tira de pulsaciones de siempre la misma partida hace falta que el azar tambien sea el mismo: por eso 0x5F0F pone A CERO EL REGISTRO R del Z80, que es de donde el juego saca sus numeros al azar en 0xAEB5, 0xB20E, 0xB697, 0xBD4C y 0xBD76. Sin ese `ld r,a` la demostracion se descarrilaria sola.
; ----------------------------------------------------------------------
arranca_la_demostracion:
	ld hl,02000h		;5eff   ; por donde va el decorado
	ld (0e00bh),hl		;5f02
	ld hl,0e070h		;5f05   ; la RAM de partida entera
	ld de,0e071h		;5f08
	ld bc,00f0eh		;5f0b
	xor a			;5f0e
	ld r,a		;5f0f   ; el refresco a cero: asi el azar es el mismo en cada vuelta
	ld (hl),a			;5f11
	ldir		;5f12
	inc a			;5f14
	ld (0e076h),a		;5f15   ; fase 1
	ld (0e077h),a		;5f18   ; y una nave
	ld a,01eh		;5f1b   ; con el contador de cuadros puesto
	ld (0e003h),a		;5f1d
	call empieza_la_partida		;5f20   ; y a jugar como si hubiera alguien
monta_el_decorado:		; Sube los patrones, el color, los sprites de la fase y la primera pantalla
	call sube_los_patrones_del_decorado		;5f23   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los patrones del decorado
	call sube_el_color_del_decorado		;5f26   ; y su color
	call sube_los_sprites_de_la_fase		;5f29   ; los sprites de los enemigos de esta fase
	call sube_los_sprites		;5f2c
	call monta_las_veinticuatro_filas		;5f2f   ; las 24 filas
	jp sube_la_pantalla		;5f32
gasta_el_guion_de_la_demostracion:
	ld hl,0e00ch		;5f35   ; el reloj del guion
	dec (hl)			;5f38
	jr nz,L_5F40		;5f39
	ld (hl),020h		;5f3b   ; cada 32 cuadros
	dec hl			;5f3d
	inc (hl)			;5f3e   ; se avanza una pulsacion
	inc hl			;5f3f
L_5F40:
	dec hl			;5f40
	ld a,(hl)			;5f41
	ld hl,05f56h		;5f42   ; y se saca del guion
	call suma_a_a_hl		;5f45   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;5f48
	cp 0ffh		;5f49   ; con 0xFF se acabo la demostracion
	ld hl,0e007h		;5f4b
	jp nz,guarda_lo_que_acaba_de_pulsarse		;5f4e   ; y si no, entra como si fuera el mando
	xor a			;5f51
	ld (0e077h),a		;5f52
	ret			;5f55

; ----------------------------------------------------------------------
; DATOS guion_del_zumbido: Los valores que 0x5F42 va soltando, uno cada 32
;   cuadros, hasta el 0xFF que apaga el aviso
;   0x5f56..0x5f73  (29 bytes)
DATA_guion_del_zumbido:
	defb 000h	; 5f56
	defb 000h	; 5f57
	defb 008h	; 5f58
	defb 000h	; 5f59
	defb 000h	; 5f5a
	defb 014h	; 5f5b
	defb 000h	; 5f5c
	defb 018h	; 5f5d
	defb 014h	; 5f5e
	defb 018h	; 5f5f
	defb 018h	; 5f60
	defb 014h	; 5f61
	defb 038h	; 5f62
	defb 034h	; 5f63
	defb 018h	; 5f64
	defb 014h	; 5f65
	defb 010h	; 5f66
	defb 012h	; 5f67
	defb 014h	; 5f68
	defb 018h	; 5f69
	defb 014h	; 5f6a
	defb 008h	; 5f6b
	defb 000h	; 5f6c
	defb 008h	; 5f6d
	defb 011h	; 5f6e
	defb 014h	; 5f6f
	defb 014h	; 5f70
	defb 01ah	; 5f71
	defb 0ffh	; 5f72

; ======================================================================
; CODIGO 0x5f73..0x600d  (154 bytes)
; ======================================================================


niega_hl:
	xor a			;5f73   ; 0 - HL, con el prestamo
	sub l			;5f74
	ld l,a			;5f75
	ld a,000h		;5f76
	sbc a,h			;5f78
	ld h,a			;5f79
	ret			;5f7a
niega_de:
	ex de,hl			;5f7b
	call niega_hl		;5f7c
	ex de,hl			;5f7f
	ret			;5f80
niega_bc:
	xor a			;5f81   ; 0 - BC
	sub c			;5f82
	ld c,a			;5f83
	ld a,000h		;5f84
	sbc a,b			;5f86
	ld b,a			;5f87
	ret			;5f88
apaga_cuatro_sprites:
	push bc			;5f89   ; cuatro bytes a cero
	ld b,004h		;5f8a
	call borra_b_bytes		;5f8c
	ld (hl),0e0h		;5f8f   ; y la Y del sprite fuera
	inc l			;5f91
	ld (hl),a			;5f92
	jr L_5F9D		;5f93
apaga_siete_sprites:
	push bc			;5f95
	ld b,007h		;5f96
	call borra_b_bytes		;5f98
	ld (hl),0e0h		;5f9b
L_5F9D:
	inc l			;5f9d   ; los dos ultimos bytes
	ld (hl),a			;5f9e
	inc l			;5f9f
	ld (hl),a			;5fa0
	pop bc			;5fa1
	ret			;5fa2
apaga_y_borra:
	ld b,007h		;5fa3   ; siete bytes a cero
	call borra_b_bytes		;5fa5
	ld (hl),0e0h		;5fa8
	inc l			;5faa
	ld b,008h		;5fab
	jr borra_b_bytes		;5fad
borra_dieciseis:
	ld b,010h		;5faf
borra_b_bytes:
	xor a			;5fb1   ; A vale cero
L_5FB2:
	ld (hl),a			;5fb2
	inc l			;5fb3
	djnz L_5FB2		;5fb4
	ret			;5fb6
cambia_la_musica:
	ld a,(0e05eh)		;5fb7   ; que melodia esta sonando
	cp 0d6h		;5fba   ; la de la campana
	jr z,L_5FD6		;5fbc
	ld a,(0e05dh)		;5fbe
	cp 0e2h		;5fc1
	jr nc,L_5FDF		;5fc3
	cp 0dah		;5fc5   ; segun por donde vaya la fase
	jr c,L_5FDA		;5fc7
	ld c,0dch		;5fc9   ; cambia a la de mas ritmo
	jr z,L_5FD3		;5fcb
	cp 0deh		;5fcd
	jr nz,L_5FDF		;5fcf
	ld c,0e0h		;5fd1
L_5FD3:
	ld a,c			;5fd3
	jr L_5FDC		;5fd4
L_5FD6:
	xor a			;5fd6
	ld (0e05eh),a		;5fd7
L_5FDA:
	ld a,0d8h		;5fda
L_5FDC:
	ld (0e05dh),a		;5fdc
L_5FDF:
	ld a,0e5h		;5fdf   ; y suena el aviso
	jr $+55		;5fe1
L_5FE3:
	ld a,(0e012h)		;5fe3   ; lo que esta sonando en el otro canal
	cp 0dah		;5fe6   ; la de la fase
	ld c,0dch		;5fe8   ; se pasa a la siguiente
	jr z,$+40		;5fea
	cp 0deh		;5fec   ; o la de mas ritmo
	ld c,0e0h		;5fee   ; o a la de mas ritmo aun
	jr z,$+34		;5ff0
	ld a,(0e05eh)		;5ff2   ; y lo que suena en el de abajo
	cp 0dah		;5ff5
	ld c,0d6h		;5ff7   ; la de siempre
	jr nc,$+25		;5ff9
	ld a,(0e012h)		;5ffb   ; el de arriba otra vez
	cp 0d8h		;5ffe
	jr z,$+27		;6000
	ld a,(0e05dh)		;6002
	cp 0d8h		;6005
	ld c,0d6h		;6007
	jr z,$+9		;6009
	jr $+11		;600b

; ----------------------------------------------------------------------
; DATOS codigo_al_que_no_llega_nadie: `ld a,0D6h` y `ld (0E05Eh),a`: cinco
;   bytes que ningun salto alcanza. El `jr z` de 0x6009 cae en 0x6012 y el
;   `jr` de 0x600B en 0x6016, o sea justo por debajo y por encima. Hace lo
;   mismo que 0x601B, que si se usa
;   0x600d..0x6012  (5 bytes)
DATA_codigo_al_que_no_llega_nadie:
	defb 03eh,0d6h,032h,05eh,0e0h	; 600d

; ======================================================================
; CODIGO 0x6012..0x6072  (96 bytes)
; ======================================================================


L_6012:
	ld a,c			;6012
	ld (0e05dh),a		;6013
L_6016:
	ld a,094h		;6016
L_6018:
	jp 0c82bh		;6018   ; DISCO: al gancho (pide_1) en vez de `jp pide_un_sonido_si_se_juega`
L_601B:
	ld a,0d6h		;601b   ; la melodia de la campana, fuera
	ld (0e05eh),a		;601d
	jr L_6016		;6020
musica_de_vida_extra:
	ld a,(0e05dh)		;6022   ; la que suene ahora
	cp 0dah		;6025
	ld c,0dch		;6027
	jr z,L_6031		;6029
	cp 0deh		;602b
	ld c,0e0h		;602d
	jr nz,L_6035		;602f
L_6031:
	ld a,c			;6031
	ld (0e05dh),a		;6032
L_6035:
	ld a,0e8h		;6035   ; y encima el aviso de vida extra
	jr L_6018		;6037
suma_a_la_posicion:
	ld c,(hl)			;6039   ; la velocidad horizontal
	inc l			;603a   ; al byte alto
	ld b,(hl)			;603b   ; la velocidad horizontal, byte alto
	inc l			;603c
	ld a,e			;603d   ; la vertical, sumada con su fraccion
	add a,(hl)			;603e   ; la fraccion de la vertical
	ld (hl),a			;603f
	inc hl			;6040   ; y el byte entero
	ld a,d			;6041
	adc a,(hl)			;6042
	ld (hl),a			;6043
	ld d,a			;6044   ; la vertical nueva, a D
	inc l			;6045
	ld a,c			;6046   ; y luego la horizontal
	add a,(hl)			;6047   ; la fraccion de la horizontal
	ld (hl),a			;6048
	inc hl			;6049   ; y el byte entero
	ld a,b			;604a
	adc a,(hl)			;604b
	ld (hl),a			;604c
	ret			;604d
prepara_el_marcador:
	ld de,(0ebb6h)		;604e   ; el hito que espera el marcador
	ld hl,(0ebf0h)		;6052   ; por donde va el decorado
	rst 20h			;6055   ; y si no ha llegado, nada
	ret nz			;6056
	ld hl,0ebb8h		;6057   ; el contador de fase
	call avanza_hasta_cinco		;605a   ; el contador de fase, uno mas
	ld hl,06072h		;605d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el hito siguiente
	call palabra_de_tabla		;6060   ; la palabra que le toca
	ld (0ebb6h),de		;6063   ; y se guarda
	ld a,001h		;6067   ; con la marca del jefe
	ld (0ebf2h),a		;6069
	ld (0e155h),a		;606c   ; con la de que dispara
	jp L_9588		;606f   ; y sus sprites

; ----------------------------------------------------------------------
; DATOS tabla_de_fases: Cinco palabras, una por fase, que 0x611D del cartucho
;   y 0x4113 del cartucho meten en (0xEBB6): donde empieza cada una
;   0x6072..0x607c  (10 bytes)
DATA_tabla_de_fases:
	defw 00105h,00249h,003b1h,004f8h,006e0h	; 6072

; ======================================================================
; CODIGO 0x607c..0x6115  (153 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL BUCLE DE LAS FASES. Hay cinco escenarios y noventa y nueve fases: (0xE07D) es el numero que se ve, en BCD, y sube de uno en uno hasta 99, mientras que (0xE076) es el escenario, y cuando su nibble bajo llega a SEIS vuelve a 0x11, o sea a la primera con el nibble alto a uno. De ahi en adelante el juego da vueltas a los mismos cinco escenarios contando vueltas en el nibble alto. Al llegar a la fase 99 se acaba la partida, y esa es la unica manera de terminar Twin Bee.
; ----------------------------------------------------------------------
pasa_de_fase:
	ld a,(0e07ch)		;607c   ; la cuenta atras del final de fase
	dec a			;607f
	ret nz			;6080   ; mientras no llegue a cero, nada
	ld (0e07ch),a		;6081   ; la cuenta, a cero
	ld (0ebf2h),a		;6084   ; y el jefe, fuera
	ld a,(0e07dh)		;6087   ; el numero de fase, en BCD
	cp 099h		;608a   ; con 99 se acabo el juego
	jr z,L_60CE		;608c
	add a,001h		;608e   ; una mas
	daa			;6090
	ld (0e07dh),a		;6091
	ld hl,0e076h		;6094   ; y el escenario
	inc (hl)			;6097   ; uno mas
	ld a,(hl)			;6098
	and 00fh		;6099   ; su nibble bajo
	sub 006h		;609b   ; al llegar a seis
	jr nz,L_60B1		;609d
	ld (0e3a0h),a		;609f   ; el contador de oleadas, a cero
	inc a			;60a2
	ld (0e3a1h),a		;60a3   ; con una oleada pendiente
	ld (0ebfdh),a		;60a6   ; y sin aviso
	ld (hl),011h		;60a9   ; vuelve al 0x11: primer escenario, segunda vuelta
	ld hl,0001ah		;60ab   ; y el decorado, a la fila 26
	ld (0ebf0h),hl		;60ae
L_60B1:
	ld a,(0e07dh)		;60b1   ; el numero de fase
	cp 006h		;60b4   ; en la fase 6
	jr z,L_60BC		;60b6
	cp 011h		;60b8   ; y en la 17
	jr nz,L_60C0		;60ba
L_60BC:
	ld hl,0e07eh		;60bc
	inc (hl)			;60bf   ; sube la dificultad
L_60C0:
	ld a,0d6h		;60c0
	call suena_el_cambio		;60c2
	call sube_los_patrones_de_la_fase		;60c5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los patrones del escenario nuevo
	call sube_el_color_comun		;60c8   ; su color
	jp sube_los_sprites_de_la_fase		;60cb   ; y sus enemigos
L_60CE:
	ld a,001h		;60ce   ; la marca de partida acabada
	ld (0e07fh),a		;60d0
	ld a,0d8h		;60d3   ; con la melodia del final
suena_el_cambio:
	ld (0e05dh),a		;60d5
	ld a,0eeh		;60d8
	jp 0c82bh		;60da   ; DISCO: al gancho (pide_1) en vez de `jp pide_un_sonido_si_se_juega`
mira_si_toca_nube:
	ld de,(0ebb0h)		;60dd   ; por donde va el decorado
	ld hl,(0ebf0h)		;60e1   ; comparado con el siguiente hito
	rst 20h			;60e4
	ret nz			;60e5   ; si no ha llegado, nada
	ld hl,0ebb2h		;60e6
	ld c,00ah		;60e9
	call avanza_hasta_c		;60eb
	ld hl,06115h		;60ee   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el hito siguiente
	call palabra_de_tabla		;60f1
	ld a,d			;60f4
	and 07fh		;60f5   ; sin el bit 15, que es una bandera
	ld d,a			;60f7
	ld (0ebb0h),de		;60f8
	ld a,(hl)			;60fc   ; y ese bit dice si toca nube
	rlca			;60fd
	and 001h		;60fe
	ld (0e365h),a		;6100
	ld (0e154h),a		;6103
	ret z			;6106
pon_el_color_del_marcador:
	ld hl,0efbbh		;6107
	ld b,004h		;610a
L_610C:
	ld (hl),00fh		;610c   ; el color de las cuatro cifras
	inc l			;610e   ; cuatro bytes por sprite
	inc l			;610f
	inc l			;6110
	inc l			;6111
	djnz L_610C		;6112
	ret			;6114

; ----------------------------------------------------------------------
; DATOS tabla_de_fases_2: Cinco palabras mas, que 0x4131 del cartucho mete en
;   (0xEBB0)
;   0x6115..0x6129  (20 bytes)
DATA_tabla_de_fases_2:
	defw 00021h,080dfh,0010ch,08223h,00250h,0838bh,003b8h,084d2h	; 6115
	defw 004ffh,086bah	; 6125

; ======================================================================
; CODIGO 0x6129..0x6150  (39 bytes)
; ======================================================================


mira_si_toca_musica:
	ld de,(0ebb3h)		;6129   ; el hito de la musica
	ld hl,(0ebf0h)		;612d
	rst 20h			;6130
	ret nz			;6131
	ld hl,0ebb5h		;6132
	call avanza_hasta_cinco		;6135
	ld hl,06150h		;6138   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call palabra_de_tabla		;613b
	ld a,(0e076h)		;613e   ; el escenario
	rra			;6141
	ld a,0dah		;6142   ; uno de cada dos, una melodia
	jr c,L_6148		;6144
	ld a,0deh		;6146
L_6148:
	ld (0ebb3h),de		;6148
	ld (0e05eh),a		;614c   ; y se pide
	ret			;614f

; ----------------------------------------------------------------------
; DATOS tabla_de_fases_3: Y otras cinco, que 0x413F del cartucho mete en
;   (0xEBB3)
;   0x6150..0x615a  (10 bytes)
DATA_tabla_de_fases_3:
	defw 000ebh,0022fh,00397h,004deh,006c6h	; 6150

; ======================================================================
; CODIGO 0x615a..0x6256  (252 bytes)
; ======================================================================


avanza_hasta_cinco:
	ld c,005h		;615a
avanza_hasta_c:
	inc (hl)			;615c   ; uno mas
	ld a,(hl)			;615d
	cp c			;615e   ; y al llegar a C, vuelta a cero
	ret nz			;615f
	xor a			;6160
	ld (hl),a			;6161
	ret			;6162
mueve_el_marcador_de_potencia:
	ld hl,0e080h		;6163   ; la barra de potencia, de dos en dos
	inc (hl)			;6166   ; dos pixeles por cuadro
	inc (hl)			;6167
	ld a,(hl)			;6168
	sub 028h		;6169   ; y da la vuelta en 0x28
	ret nz			;616b
	ld (hl),a			;616c   ; y vuelve a cero
	ret			;616d
mueve_la_nave_dos:
	ld a,(0e084h)		;616e   ; el estado de la nave 2
	and 010h		;6171   ; el bit 4: agarradas
	ret nz			;6173
	ld ix,0e0ach		;6174   ; sus sprites
	ld iy,0e009h		;6178   ; su mando
	ld hl,0e090h		;617c   ; y su potencia
	ld a,002h		;617f
	ld (0ebc0h),a		;6181   ; con la marca del segundo
	ld a,(0e082h)		;6184   ; su potencia
	jr L_61A4		;6187
mueve_la_nave_uno:
	ld a,(0e083h)		;6189   ; y lo mismo para la 1
	and 010h		;618c   ; el bit 4 tambien
	jp nz,mueve_las_dos_agarradas		;618e
	ld ix,0e0a0h		;6191
	ld iy,0e007h		;6195
	ld hl,0e08fh		;6199
	ld a,001h		;619c
	ld (0ebc0h),a		;619e   ; con la marca del primero
	ld a,(0e081h)		;61a1   ; su potencia
L_61A4:
	push hl			;61a4   ; el puntero, a salvo
	ld hl,06256h		;61a5   ; la velocidad que le toca a esa potencia
	call palabra_de_tabla		;61a8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la palabra que le toca
	ld c,e			;61ab   ; la velocidad, en BC
	ld b,d			;61ac
	pop hl			;61ad
	ld a,(hl)			;61ae   ; si hay recuerdo de mando
	and a			;61af
	ld a,(iy+000h)		;61b0   ; lo que se lee ahora
	jr z,L_61B9		;61b3   ; se usa el del cuadro
	dec (hl)			;61b5   ; y si no, el que se guardo
	inc l			;61b6
	inc l			;61b7
	ld a,(hl)			;61b8
L_61B9:
	push af			;61b9   ; el mando entero, a salvo
	and 003h		;61ba   ; los bits de arriba y abajo
	jr nz,L_61C3		;61bc   ; ninguno o los dos: no se mueve
L_61BE:
	ld de,00000h		;61be   ; sin velocidad
	jr L_61CB		;61c1
L_61C3:
	cp 003h		;61c3
	jr z,L_61BE		;61c5   ; los dos: tampoco
	rra			;61c7   ; el bit 0: hacia arriba
	call c,niega_de		;61c8   ; hacia arriba, la velocidad cambia de signo
L_61CB:
	ld l,(ix+000h)		;61cb   ; la posicion vertical
	ld h,(ix+001h)		;61ce
	add hl,de			;61d1   ; mas la velocidad
	ld (ix+000h),l		;61d2   ; y de vuelta al bloque
	ld (ix+001h),h		;61d5
	ld a,h			;61d8
	cp 0afh		;61d9   ; con el tope de abajo
	jr c,L_61E8		;61db   ; por debajo de 0xAF
	ld hl,0af00h		;61dd   ; se clava en el tope
	ld (ix+000h),l		;61e0
	ld (ix+001h),h		;61e3
	jr L_61F5		;61e6
L_61E8:
	cp 010h		;61e8   ; y el de arriba
	jr nc,L_61F5		;61ea   ; por encima de 0x10
	ld hl,01000h		;61ec   ; y se clava en el de arriba
	ld (ix+000h),l		;61ef
	ld (ix+001h),h		;61f2
L_61F5:
	ld a,(0ebc0h)		;61f5   ; la nave 1
	dec a			;61f8   ; solo la 1 deja rastro
	jr nz,L_6207		;61f9
	ex de,hl			;61fb
	ld hl,0e0b0h		;61fc   ; deja rastro: donde estuvo, para que la 2 la siga
	ld a,(0e080h)		;61ff   ; por donde va el rastro
	add a,l			;6202
	ld l,a			;6203
	ld (hl),e			;6204   ; la vertical
	inc hl			;6205
	ld (hl),d			;6206
L_6207:
	pop af			;6207   ; el mando, de vuelta
	and 00ch		;6208   ; y ahora los bits de izquierda y derecha
	jr nz,L_6211		;620a
L_620C:
	ld bc,00000h		;620c   ; ninguno o los dos: quieta
	jr L_621A		;620f
L_6211:
	cp 00ch		;6211
	jr z,L_620C		;6213   ; los dos: tampoco
	bit 2,a		;6215   ; el bit 2: a la izquierda
	call nz,niega_bc		;6217   ; a la izquierda, la velocidad cambia de signo
L_621A:
	ld l,(ix+002h)		;621a   ; la posicion horizontal
	ld h,(ix+003h)		;621d
	add hl,bc			;6220   ; mas la velocidad
	ld (ix+002h),l		;6221
	ld (ix+003h),h		;6224
	ld a,h			;6227
	cp 0e8h		;6228   ; el tope de la derecha
	jr c,L_6237		;622a   ; por debajo de 0xE8
	ld hl,0e800h		;622c   ; se clava
	ld (ix+002h),l		;622f
	ld (ix+003h),h		;6232
	jr L_6244		;6235
L_6237:
	cp 008h		;6237   ; y el de la izquierda
	jr nc,L_6244		;6239
	ld hl,00800h		;623b
	ld (ix+002h),l		;623e
	ld (ix+003h),h		;6241
L_6244:
	ld a,(0ebc0h)		;6244   ; la nave 1 deja tambien aqui su rastro
	dec a			;6247
	ret nz			;6248
	ex de,hl			;6249
	ld hl,0e0d8h		;624a   ; deja rastro tambien de la horizontal
	ld a,(0e080h)		;624d
	add a,l			;6250
	ld l,a			;6251
	ld (hl),e			;6252
	inc hl			;6253
	ld (hl),d			;6254
	ret			;6255

; ----------------------------------------------------------------------
; DATOS velocidades_del_disparo: Ocho palabras que 0x61A5 indexa con (0xE081),
;   el nivel de potencia: cuanto avanza el disparo por cuadro
;   0x6256..0x6266  (16 bytes)
DATA_velocidades_del_disparo:
	defw 00280h,00300h,00380h,00400h,00500h,00600h,00700h,00800h	; 6256

; ======================================================================
; CODIGO 0x6266..0x6516  (688 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LAS DOS NAVES AGARRADAS SE MUEVEN COMO UNA. Cuando los dos jugadores se dan la mano, el mando que manda es (0xE094) -la suma de los dos, que 0x5E07 deja a cero en cuanto uno tira para el otro lado- y las dos naves comparten posicion. El bucle de 0x62C8 comprueba los topes de LAS DOS antes de mover: si a cualquiera de ellas se le acaba la pantalla, no se mueve ninguna.
; ----------------------------------------------------------------------
mueve_las_dos_agarradas:
	ld a,(0e081h)		;6266   ; la potencia del primero manda
	ld hl,06256h		;6269   ; la tabla de velocidades
	call palabra_de_tabla		;626c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,e			;626f   ; la velocidad, en BC
	ld b,d			;6270
	ld a,(0e094h)		;6271   ; el mando de la pareja
	push af			;6274   ; el mando, a salvo
	and 003h		;6275   ; los bits de arriba y abajo
	jr nz,L_627E		;6277
L_6279:
	ld de,00000h		;6279   ; ninguno o los dos: quieta
	jr L_6287		;627c
L_627E:
	cp 003h		;627e
	jr z,L_6279		;6280
	bit 0,a		;6282   ; el bit 0: hacia arriba
	call nz,niega_de		;6284
L_6287:
	pop af			;6287   ; el mando, de vuelta
	and 00ch		;6288   ; y los de izquierda y derecha
	jr nz,L_6291		;628a
L_628C:
	ld bc,00000h		;628c   ; ninguno o los dos: quieta
	jr L_629A		;628f
L_6291:
	cp 00ch		;6291
	jr z,L_628C		;6293
	bit 2,a		;6295   ; el bit 2: a la izquierda
	call nz,niega_bc		;6297
L_629A:
	ld hl,(0e0a0h)		;629a   ; la posicion vertical, compartida
	add hl,de			;629d   ; mas la velocidad
	ld (0e0a0h),hl		;629e   ; a las dos naves
	ld (0e0ach),hl		;62a1
	ld a,h			;62a4
	cp 0afh		;62a5   ; el tope de abajo
	jr c,L_62B4		;62a7
	ld hl,0af00h		;62a9   ; y se clavan las dos
	ld (0e0a0h),hl		;62ac
	ld (0e0ach),hl		;62af
	jr L_62C1		;62b2
L_62B4:
	cp 010h		;62b4   ; y el de arriba
	jr nc,L_62C1		;62b6
	ld hl,01000h		;62b8   ; igual arriba
	ld (0e0a0h),hl		;62bb
	ld (0e0ach),hl		;62be
L_62C1:
	ld hl,(0e0a2h)		;62c1   ; la horizontal de la primera
	ld e,c			;62c4   ; la velocidad, a DE
	ld d,b			;62c5
	ld b,002h		;62c6   ; y se miran las dos
L_62C8:
	ld a,h			;62c8
	cp 0e8h		;62c9   ; el tope de la derecha
	jr nc,L_62ED		;62cb
	cp 008h		;62cd   ; y el de la izquierda
	jr c,L_62F2		;62cf
	add hl,de			;62d1   ; si cabe el paso
	ld a,h			;62d2
	cp 0e8h		;62d3
	ret nc			;62d5   ; y si se sale, no se mueve ninguna
	cp 008h		;62d6
	ret c			;62d8
	ld hl,(0e0aeh)		;62d9   ; se mira la otra nave
	djnz L_62C8		;62dc   ; la segunda vuelta
L_62DE:
	ld hl,(0e0a2h)		;62de   ; y solo si caben las dos, se mueven
	add hl,de			;62e1   ; la primera se mueve
	ld (0e0a2h),hl		;62e2
	ld hl,(0e0aeh)		;62e5   ; y la segunda tambien
	add hl,de			;62e8
	ld (0e0aeh),hl		;62e9
	ret			;62ec
L_62ED:
	ld a,d			;62ed   ; contra el tope, se deja pasar si el paso va hacia dentro
	rla			;62ee   ; el bit 7 de D: el paso va hacia la izquierda
	jr c,L_62DE		;62ef
	ret			;62f1
L_62F2:
	ld a,d			;62f2
	rla			;62f3   ; y aqui al reves
	jr nc,L_62DE		;62f4
	ret			;62f6

; ----------------------------------------------------------------------
; EL SEGUNDO JUGADOR PUEDE IR A RASTRA. Con el bit 1 del estado puesto, la nave 2 no se mueve sola: copia la posicion que la 1 tenia hace unos cuadros, sacandola del rastro circular de 40 casillas que 0x61FC y 0x6249 van dejando. De ahi la sensacion de que va enganchada por detras.
; ----------------------------------------------------------------------
la_nave_dos_sigue_a_la_uno:
	ld a,(0e083h)		;62f7
	bit 1,a		;62fa   ; el bit 1: va a rastra
	ret z			;62fc
	ld de,0e0a4h		;62fd   ; los dos sprites de la nave 2
	ld bc,00208h		;6300   ; dos, y ocho de retraso
L_6303:
	push bc			;6303
	ld a,(0e080h)		;6304   ; por donde va el rastro
	sub c			;6307   ; ocho cuadros por detras
	jr nc,L_630C		;6308
	add a,028h		;630a   ; dando la vuelta a las 40 posiciones
L_630C:
	ld b,a			;630c   ; el sitio del rastro
	ld hl,0e0b0h		;630d   ; el rastro de verticales
	add a,l			;6310   ; la entrada que le toca
	ld l,a			;6311
	ldi		;6312   ; la vertical
	ldi		;6314   ; y la fraccion
	ld a,b			;6316
	ld hl,0e0d8h		;6317   ; y el rastro de horizontales
	add a,l			;631a
	ld l,a			;631b
	ldi		;631c   ; y la horizontal
	ldi		;631e
	pop bc			;6320
	ld a,c			;6321
	add a,008h		;6322   ; y ocho mas atras para el segundo sprite
	ld c,a			;6324
	djnz L_6303		;6325   ; los dos sprites de la nave
	ret			;6327
coloca_los_sprites_de_las_naves:
	ld a,(0e077h)		;6328   ; los jugadores vivos
	rra			;632b   ; el bit 0: le queda partida
	jr nc,L_633C		;632c
	ld ix,0e0a0h		;632e   ; los sprites de la nave 1
	ld iy,0ef80h		;6332
	ld hl,0e083h		;6336
	call coloca_una_nave		;6339
L_633C:
	call es_el_segundo_jugador		;633c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | con dos jugadores
	jr z,coloca_la_pareja		;633f   ; y agarradas, la 2 hereda los sprites de la 1
	ld a,(0e077h)		;6341   ; el bit 1: le queda partida al segundo
	rra			;6344
	rra			;6345
	ret nc			;6346
	ld ix,0e0ach		;6347
	ld iy,0ef88h		;634b
	ld hl,0e084h		;634f
coloca_una_nave:
	ld a,(ix+001h)		;6352   ; la Y, a los dos sprites de la nave
	ld (iy+000h),a		;6355
	ld (iy+004h),a		;6358
	bit 2,(hl)		;635b   ; el bit 2: se esta muriendo
	jr nz,L_6369		;635d
	ld a,(ix+003h)		;635f   ; y si no, la X normal
	ld (iy+001h),a		;6362
	ld (iy+005h),a		;6365
	ret			;6368
L_6369:
	ld a,(ix+003h)		;6369   ; muriendose, los dos sprites se separan
	sub 008h		;636c
	ld (iy+001h),a		;636e
	add a,010h		;6371
	ld (iy+005h),a		;6373
	ret			;6376
coloca_la_pareja:
	ld a,(0e077h)		;6377   ; agarradas, la 2 hereda los sprites de la 1
	rra			;637a
	ret nc			;637b
	ld l,(ix+005h)		;637c
	ld h,(ix+007h)		;637f
	ld (0ef88h),hl		;6382
	ld l,(ix+009h)		;6385
	ld h,(ix+00bh)		;6388
	ld (0ef8ch),hl		;638b
	ret			;638e
dibuja_la_nave_uno:
	ld a,(0e083h)		;638f   ; el estado de la nave 1
	bit 2,a		;6392   ; el bit 2: en llamas
	jr z,L_63A8		;6394
	ld a,(0e003h)		;6396   ; y el dibujo alterna cada dos cuadros
	and 002h		;6399   ; el bit 1 del contador
	ld de,00f4ch		;639b   ; con un par de dibujos
	ld bc,00f50h		;639e
	jr nz,L_63C5		;63a1
	ld d,007h		;63a3   ; o con el otro
	ld b,d			;63a5
	jr L_63C5		;63a6
L_63A8:
	ld a,(0e08dh)		;63a8   ; el bit 0 de sus banderas: mirando arriba o abajo
	rra			;63ab
	ld de,00700h		;63ac   ; el par de arriba
	ld bc,00f08h		;63af   ; y el de abajo
	jr nc,L_63C5		;63b2
	ld a,(0e13ch)		;63b4   ; con bomba cargada, el dibujo cambia
	and a			;63b7
	ld e,000h		;63b8   ; con otro patron
	ld c,004h		;63ba
	jr z,L_63C5		;63bc
	rla			;63be   ; el bit 7 dice cual
	ld c,044h		;63bf
	jr nc,L_63C5		;63c1
	ld c,048h		;63c3
L_63C5:
	ld hl,0ef82h		;63c5   ; el bloque de sprites de la nave 1
	call escribe_dos_sprites		;63c8
	call es_el_segundo_jugador		;63cb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y con dos jugadores
	ret nz			;63ce
	ld de,00118h		;63cf   ; la nave 1 lleva el color del uno
	ld c,e			;63d2
	ld b,d			;63d3
	jr L_640C		;63d4
dibuja_la_nave_dos:
	ld a,(0e084h)		;63d6   ; el estado de la nave 2
	bit 2,a		;63d9   ; el bit 2: en llamas
	jr z,L_63EF		;63db
	ld a,(0e003h)		;63dd   ; y el dibujo alterna cada dos cuadros
	and 002h		;63e0   ; el bit 1 del contador
	ld de,00f5ch		;63e2
	ld bc,00f60h		;63e5
	jr nz,L_640C		;63e8
	ld d,006h		;63ea
	ld b,d			;63ec
	jr L_640C		;63ed
L_63EF:
	ld a,(0e08eh)		;63ef   ; el bit 0 de sus banderas
	rra			;63f2
	ld de,0060ch		;63f3   ; el par de arriba
	ld bc,00f14h		;63f6   ; y el de abajo
	jr nc,L_640C		;63f9
	ld a,(0e146h)		;63fb   ; con bomba cargada, el dibujo cambia
	and a			;63fe
	ld e,00ch		;63ff
	ld c,010h		;6401
	jr z,L_640C		;6403
	rla			;6405   ; el bit 7 dice cual
	ld c,054h		;6406
	jr nc,L_640C		;6408
	ld c,058h		;640a
L_640C:
	ld hl,0ef8ah		;640c   ; el bloque de sprites de la nave 2
escribe_dos_sprites:
	ld (hl),e			;640f   ; el patron y el color de los dos sprites
	inc l			;6410
	ld (hl),d			;6411   ; y su color
	inc l			;6412
	inc l			;6413
	inc l			;6414
	ld (hl),c			;6415   ; el patron del segundo
	inc l			;6416
	ld (hl),b			;6417   ; y su color
	ret			;6418

; ----------------------------------------------------------------------
; CUANDO SE ESTRELLA UNA NAVE. Se pierde todo: la potencia, las campanas y las armas. Si quedan vidas, la nave vuelve entrando por abajo; y si no, se apaga su bit en (0xE077), y cuando los dos estan apagados se acaba la partida.
; ----------------------------------------------------------------------
se_estrella_la_uno:
	xor a			;6419
	ld (0e081h),a		;641a   ; la potencia, a cero
	ld (0e083h),a		;641d   ; y el estado
	ld (0e093h),a		;6420   ; las banderas
	ld (0e08fh),a		;6423   ; y las dos marcas de rastro
	ld (0e091h),a		;6426
	ld (0e362h),a		;6429   ; y el nivel de oleada
	ld de,0ef82h		;642c   ; su bloque de sprites
	ld hl,0e085h		;642f   ; y su cuenta
	dec (hl)			;6432   ; la cuenta de la explosion
	jr nz,L_644B		;6433
	ld hl,0e078h		;6435
	res 0,(hl)		;6438   ; fuera la marca de "muriendose"
	ld hl,0e070h		;643a   ; las vidas
	ld a,(hl)			;643d
	and a			;643e
	jr z,L_645E		;643f   ; sin vidas, se acabo
	sub 001h		;6441   ; una menos, en BCD
	daa			;6443
	ld (hl),a			;6444
	ld a,001h		;6445
	ld (0e087h),a		;6447   ; y a esperar a que vuelva
	ret			;644a
L_644B:
	call es_el_segundo_jugador		;644b   ; con dos jugadores
	ld a,(hl)			;644e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp nz,dibuja_la_explosion		;644f
	ld a,0e0h		;6452   ; los sprites de en medio se apartan
	ld (0e0a5h),a		;6454
	ld (0e0a9h),a		;6457
	ld a,(hl)			;645a
	jp dibuja_la_explosion		;645b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_645E:
	ld hl,01800h		;645e   ; la nave nueva entra por abajo
	ld (0ef90h),hl		;6461
	ld (0e104h),hl		;6464
	ld hl,00fa0h		;6467
	ld (0ef92h),hl		;646a
	ld (0e106h),hl		;646d
	ld de,0e07ah		;6470
	ld hl,0ef80h		;6473
	ld a,018h		;6476
	ld c,001h		;6478   ; y se apaga el bit 0 de (0xE077)
	jr pon_la_nave_nueva		;647a
se_estrella_la_dos:
	xor a			;647c   ; lo mismo para la nave 2
	ld (0e082h),a		;647d   ; la potencia del segundo, a cero
	ld (0e084h),a		;6480
	ld (0e093h),a		;6483
	ld (0e090h),a		;6486
	ld (0e092h),a		;6489
	ld (0e363h),a		;648c
	ld de,0ef8ah		;648f
	ld hl,0e086h		;6492
	dec (hl)			;6495   ; con su propia cuenta
	ld a,(hl)			;6496
	jr nz,dibuja_la_explosion		;6497
	ld hl,0e078h		;6499   ; fuera la marca de "muriendose"
	res 1,(hl)		;649c
	ld hl,0e073h		;649e   ; sus vidas
	ld a,(hl)			;64a1
	and a			;64a2
	jr z,L_64AF		;64a3   ; sin vidas, se acabo
	sub 001h		;64a5   ; una menos, en BCD
	daa			;64a7
	ld (hl),a			;64a8
	ld a,001h		;64a9
	ld (0e088h),a		;64ab   ; y a esperar
	ret			;64ae
L_64AF:
	ld hl,0c800h		;64af   ; la nave nueva entra por la derecha
	ld (0ef98h),hl		;64b2
	ld (0e114h),hl		;64b5
	ld hl,00fa4h		;64b8
	ld (0ef9ah),hl		;64bb
	ld (0e116h),hl		;64be
	ld de,0e07bh		;64c1
	ld hl,0ef88h		;64c4
	ld a,0c8h		;64c7
	ld c,002h		;64c9
pon_la_nave_nueva:
	ld (hl),010h		;64cb   ; los cuatro bytes de cada sprite de la nave
	inc l			;64cd   ; el dibujo
	ld (hl),a			;64ce
	inc l			;64cf   ; la horizontal
	ld (hl),0a8h		;64d0
	inc l			;64d2
	ld (hl),00fh		;64d3   ; en blanco
	inc l			;64d5
	ld (hl),010h		;64d6   ; el segundo sprite, misma fila
	inc l			;64d8
	add a,010h		;64d9   ; dieciseis dibujos mas alla
	ld (hl),a			;64db
	inc l			;64dc
	ld (hl),0ach		;64dd   ; ocho pixeles a la derecha
	inc l			;64df
	ld (hl),00fh		;64e0
	ld a,0c0h		;64e2   ; y el sprite siguiente, fuera
	ld (de),a			;64e4
	ld hl,0e077h		;64e5   ; los jugadores que quedan
	ld a,(hl)			;64e8
	xor c			;64e9   ; se apaga el bit del jugador
	ld (hl),a			;64ea
	ret nz			;64eb   ; y solo cuando se apagan los dos
	ld (0e05eh),a		;64ec
	ld (0e05dh),a		;64ef
	ld a,0f4h		;64f2
	jp 0c82bh		;64f4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | suena el final
dibuja_la_explosion:
	ld hl,06525h		;64f7   ; el fotograma de la explosion
	rra			;64fa   ; los bits 2 a 5 del contador
	rra			;64fb
	and 00fh		;64fc
	ld bc,06516h		;64fe
	add a,c			;6501
	ld c,a			;6502
	jr nc,L_6506		;6503
	inc b			;6505
L_6506:
	ld a,(bc)			;6506
	add a,a			;6507   ; la pareja de patrones
	call indexa_palabras		;6508
	ldi		;650b   ; el primer sprite
	ldi		;650d
	inc e			;650f
	inc e			;6510
	ldi		;6511   ; y el segundo
	ldi		;6513
	ret			;6515

; ----------------------------------------------------------------------
; DATOS fotogramas_de_la_explosion: Dieciseis valores que 0x65BE del cartucho
;   indexa con los bits 2 a 5 del contador de la explosion: cual de las
;   parejas de dibujos toca en cada momento
;   0x6516..0x6526  (16 bytes)
DATA_fotogramas_de_la_explosion:
	defb 001h	; 6516
	defb 000h	; 6517
	defb 001h	; 6518
	defb 000h	; 6519
	defb 001h	; 651a
	defb 000h	; 651b
	defb 002h	; 651c
	defb 002h	; 651d
	defb 000h	; 651e
	defb 001h	; 651f
	defb 000h	; 6520
	defb 001h	; 6521
	defb 000h	; 6522
	defb 001h	; 6523
	defb 000h	; 6524
	defb 000h	; 6525

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_explosion: Las parejas (patron, color) que 0x6508
;   indexa: los dos sprites de la nave estrellandose
;   0x6526..0x6531  (11 bytes)
DATA_dibujos_de_la_explosion:
	defb 00fh	; 6526
	defb 008h	; 6527
	defb 00fh	; 6528
	defb 01ch	; 6529
	defb 008h	; 652a
	defb 020h	; 652b
	defb 00fh	; 652c
	defb 024h	; 652d
	defb 008h	; 652e
	defb 028h	; 652f
	defb 00fh	; 6530

; ======================================================================
; CODIGO 0x6531..0x65b2  (129 bytes)
; ======================================================================


nace_el_disparo_uno:
	ld hl,0e087h		;6531   ; las banderas del brazo del primero
	ld de,065b2h		;6534   ; y su tanda de dibujos
	ld ix,0e0a0h		;6537
	ld iy,0ef80h		;653b
	jr reparte_el_estado_del_brazo		;653f
nace_el_disparo_dos:
	ld hl,0e088h		;6541
	ld de,065b7h		;6544
	ld ix,0e0ach		;6547
	ld iy,0ef88h		;654b
reparte_el_estado_del_brazo:
	ld a,(hl)			;654f
	rra			;6550   ; el bit 0: sale el brazo
	jr c,saca_el_brazo		;6551
	inc l			;6553
	inc l			;6554
	rra			;6555   ; el bit 1: se recoge
	jr c,recoge_el_brazo		;6556
	rra			;6558   ; y el bit 2: sube
	jr c,sube_el_brazo		;6559
	ret			;655b
saca_el_brazo:
	xor a			;655c   ; el brazo arranca arriba del todo
	ld (ix+000h),a		;655d   ; la vertical a cero
	ld (ix+001h),0c0h		;6560   ; y la horizontal fuera de pantalla
	ld (ix+002h),a		;6564   ; sin dibujo todavia
	ld a,(de)			;6567   ; con el dibujo de su tanda
	ld (ix+003h),a		;6568
	inc de			;656b   ; los cuatro sprites que lo forman
	ld a,(de)			;656c
	ld (iy+002h),a		;656d   ; el primero
	inc de			;6570
	ld a,(de)			;6571
	ld (iy+003h),a		;6572   ; el segundo
	inc de			;6575
	ld a,(de)			;6576
	ld (iy+006h),a		;6577   ; el tercero
	inc de			;657a
	ld a,(de)			;657b
	ld (iy+007h),a		;657c   ; y el cuarto
	ld (hl),002h		;657f   ; y a esperar 2 cuadros
	inc l			;6581   ; dos bytes adelante
	inc l			;6582
	ld (hl),010h		;6583   ; luego 0x10
	inc l			;6585   ; dos mas: el paso
	inc l			;6586
	ld (hl),000h		;6587
	inc l			;6589
	inc l			;658a
	ld (hl),001h		;658b   ; y en marcha
	ret			;658d
recoge_el_brazo:
	dec (hl)			;658e   ; la cuenta
	ret nz			;658f   ; hasta que se agote
	ld (hl),018h		;6590   ; y al llegar a cero se pasa a subir
	dec l			;6592   ; dos bytes atras
	dec l			;6593
	ld (hl),004h		;6594
	ld a,093h		;6596   ; con su ruido
	jp 0c82bh		;6598   ; DISCO: al gancho (pide_1) en vez de `jp pide_un_sonido_si_se_juega`
sube_el_brazo:
	ld a,(ix+001h)		;659b   ; tres pixeles por cuadro hacia arriba
	sub 003h		;659e
	ld (ix+001h),a		;65a0   ; la nueva vertical
	dec (hl)			;65a3   ; la cuenta de la subida
	ret nz			;65a4
	ld (hl),018h		;65a5   ; hasta que se acaba la cuenta
	dec l			;65a7
	dec l			;65a8
	ld (hl),000h		;65a9
	ld a,010h		;65ab
	add a,l			;65ad
	ld l,a			;65ae
	ld (hl),060h		;65af
	ret			;65b1

; ----------------------------------------------------------------------
; DATOS dos_guiones_de_disparo: Dos tandas de cinco bytes, la del primer
;   jugador (0x6534) y la del segundo (0x6544)
;   0x65b2..0x65bc  (10 bytes)
DATA_dos_guiones_de_disparo:
	defb 040h,000h,007h,004h,00fh	; 65b2
	defb 0b0h,00ch,006h,010h,00fh	; 65b7

; ======================================================================
; CODIGO 0x65bc..0x6690  (212 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL ABRAZO. Twin Bee tiene un truco que casi ningun juego de dos jugadores de la epoca: las dos naves pueden darse la mano y volar juntas. Aqui se mide la distancia entre las dos en las dos coordenadas y, si las dos caben en 0x22 pixeles, se enciende el bit 4 de los dos estados y a partir de ahi las mueve 0x6266 como si fueran una sola.
; ----------------------------------------------------------------------
mira_si_se_dan_la_mano:
	ld a,(0e077h)		;65bc   ; los jugadores vivos
	rra			;65bf   ; los dos jugadores tienen que estar vivos
	ret nc			;65c0
	rra			;65c1
	ret nc			;65c2
	xor a			;65c3   ; sin abrazo
	ld (0e093h),a		;65c4   ; la marca del abrazo, a cero
	ld a,(0e083h)		;65c7   ; el estado de la nave 1
	bit 4,a		;65ca   ; si ya estan agarradas, nada
	ret nz			;65cc
	ld a,(0e0a1h)		;65cd   ; la vertical de la 1
	ld c,a			;65d0   ; a salvo en C
	ld hl,0e0adh		;65d1   ; y la de la 2
	ld b,(hl)			;65d4   ; la de la 2, en B
	add a,010h		;65d5   ; dieciseis pixeles de margen
	sub (hl)			;65d7
	cp 022h		;65d8   ; tienen que caber en 0x22 pixeles
	ret nc			;65da
	inc l			;65db   ; dos bytes adelante
	inc l			;65dc
	ld a,(0e0a3h)		;65dd   ; lo mismo con la horizontal
	ld e,a			;65e0   ; a salvo en E
	ld d,(hl)			;65e1   ; y la de la 2 en D
	add a,010h		;65e2
	sub (hl)			;65e4
	cp 022h		;65e5
	ret nc			;65e7
	ld a,b			;65e8   ; y si ademas estan casi pegadas
	inc a			;65e9
	sub c			;65ea
	cp 004h		;65eb
	jr c,L_6654		;65ed   ; se agarran directamente

; ----------------------------------------------------------------------
; POR DONDE SE DAN LA MANO. La distancia entre las dos naves se parte en ocho pasos verticales y ocho horizontales, y con esos dos numeros se entra en la tabla de 0xEB00 -que es la de 0x6690, traida de la VRAM- para sacar el dibujo del brazo que corresponde. Los dos `rra` de 0x6608 y 0x6615 dividen entre dos, y el `add a,a` triple de 0x661A es el por ocho de la fila.
; ----------------------------------------------------------------------
L_65EF:
	ld hl,00000h		;65ef   ; por donde se estira el brazo
	ld (0ebc0h),hl		;65f2
	ld a,002h		;65f5   ; con el brazo en el paso 2
	ld (0e08fh),a		;65f7   ; y los dos brazos se ponen en marcha
	ld (0e090h),a		;65fa
	ld hl,0ebc0h		;65fd   ; los dos signos que se acaban de dejar
	ld a,c			;6600   ; la distancia vertical
	sub b			;6601
	jr nc,L_6608		;6602
	neg		;6604   ; en valor absoluto
	ld (hl),001h		;6606   ; y el signo, apuntado
L_6608:
	rra			;6608   ; entre dos, y ocho pasos
	and 00fh		;6609
	ld c,a			;660b   ; la fila, en C
	inc l			;660c   ; el signo de la horizontal
	ld a,e			;660d   ; ahora la horizontal
	sub d			;660e
	jr nc,L_6615		;660f
	neg		;6611
	ld (hl),001h		;6613   ; apuntado
L_6615:
	rra			;6615
	and 00fh		;6616
	ld b,a			;6618   ; la columna, en B
	ld a,c			;6619
	add a,a			;661a   ; fila por ocho
	add a,a			;661b
	add a,a			;661c
	add a,b			;661d   ; mas la columna
	ld de,0eb00h		;661e   ; la tabla, que vino de la VRAM
	call suma_a_a_de		;6621
	ld a,(de)			;6624   ; el codigo que sale de la tabla
	ld c,a			;6625
	ld b,002h		;6626   ; los dos signos
	ld d,00ch		;6628   ; la mascara del primero
L_662A:
	ld a,(hl)			;662a   ; el signo
	rra			;662b
	jr nc,L_6635		;662c
	ld a,c			;662e
	and d			;662f   ; y cada uno da la vuelta a su eje
	jr z,L_6635		;6630
	ld a,c			;6632
	xor d			;6633   ; se le da la vuelta
	ld c,a			;6634
L_6635:
	dec l			;6635   ; el otro signo
	ld d,003h		;6636   ; con su mascara
	djnz L_662A		;6638
	ld hl,0e091h		;663a   ; por donde se estira
	ld (hl),c			;663d   ; el codigo, guardado
	ld a,c			;663e
	ld de,066bdh		;663f   ; y el dibujo que le toca
	call suma_a_a_de		;6642   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;6645   ; el dibujo
	inc l			;6646
	ld (hl),a			;6647   ; al byte de al lado
	dec a			;6648   ; con el brazo recto
	ld c,009h		;6649   ; con color 9
	jr z,L_6651		;664b
	dec a			;664d
	ld c,001h		;664e   ; o color 1
	ret nz			;6650
L_6651:
	inc l			;6651
	ld (hl),c			;6652
	ret			;6653
L_6654:
	ld hl,0e081h		;6654   ; los dos tienen que llevar la misma potencia
	ld a,(hl)			;6657   ; la potencia del uno
	inc l			;6658
	sub (hl)			;6659   ; menos la del dos
	jr nz,L_65EF		;665a
	ld hl,0e08dh		;665c   ; y las mismas armas
	ld a,(hl)			;665f   ; las armas del uno
	inc l			;6660
	and (hl)			;6661   ; contra las del dos
	jp z,L_65EF		;6662
	ld hl,0e083h		;6665
	set 4,(hl)		;6668   ; y entonces si: agarradas
	inc l			;666a   ; y la segunda nave igual
	set 4,(hl)		;666b
	ld hl,(0e0a2h)		;666d   ; la que este a la izquierda manda
	ld a,e			;6670   ; la horizontal de una
	sub d			;6671   ; menos la de la otra
	ld de,01000h		;6672   ; el hueco entre las dos, 0x10 pixeles
	ld bc,0e083h		;6675
	jr c,L_667D		;6678
	inc c			;667a   ; la otra nave manda
	ld d,0f0h		;667b   ; y el hueco, al otro lado
L_667D:
	add hl,de			;667d   ; la posicion de la pareja
	ld (0e0aeh),hl		;667e
	ld hl,(0e0a0h)		;6681   ; y las dos comparten posicion
	ld (0e0ach),hl		;6684
	ld a,(bc)			;6687   ; el estado de la que manda
	or 080h		;6688   ; con el bit 7 del estado
	ld (bc),a			;668a
	ld a,08ch		;668b   ; y suena el enganche
	jp 0c82bh		;668d   ; DISCO: al gancho (pide_1) en vez de `jp pide_un_sonido_si_se_juega`

; ----------------------------------------------------------------------
; DATOS tabla_de_acercamiento: Los 0x51 valores que 0x6621 indexa para decidir
;   COMO se acercan las dos naves cuando van a darse la mano: nueve pasos de
;   distancia vertical por nueve de horizontal. Y como estan comprimidos, hay
;   que ver por donde llegan a la RAM: el descompresor de este cartucho solo
;   sabe escribir en la VRAM, asi que 0x5E03 del cartucho los suelta en 0x3B80
;   -un hueco de la tabla de atributos de sprites que nadie usa- y 0x5D4F los
;   trae de vuelta a 0xEB00 con LDIRMV. La VRAM hace de mesa de trabajo
;   0x6690..0x66bd  (45 bytes)
DATA_tabla_de_acercamiento:
	defb 080h,03bh,081h,00ah,008h,008h,083h,002h,00ah,00ah,006h,008h,081h,002h,004h,00ah	; 6690  ................
	defb 004h,008h,002h,002h,005h,00ah,002h,008h,002h,002h,007h,00ah,003h,002h,006h,00ah	; 66a0  ................
	defb 003h,002h,006h,00ah,004h,002h,005h,00ah,004h,002h,005h,00ah,000h	; 66b0  .............

; ----------------------------------------------------------------------
; DATOS dibujos_del_brazo: Los once codigos que 0x663F indexa con lo que salio
;   de la tabla de arriba: el dibujo del brazo estirado en cada direccion
;   0x66bd..0x66c8  (11 bytes)
DATA_dibujos_del_brazo:
	defb 000h	; 66bd
	defb 002h	; 66be
	defb 001h	; 66bf
	defb 000h	; 66c0
	defb 008h	; 66c1
	defb 00ah	; 66c2
	defb 009h	; 66c3
	defb 000h	; 66c4
	defb 004h	; 66c5
	defb 006h	; 66c6
	defb 005h	; 66c7

; ======================================================================
; CODIGO 0x66c8..0x68db  (531 bytes)
; ======================================================================


saca_la_bomba_del_uno:
	ld a,(0e08bh)		;66c8   ; la bomba del primero
	dec a			;66cb
	jr nz,saca_la_bomba_del_dos		;66cc
	ld a,(0e13ch)		;66ce   ; si ya hay una en el aire, no
	and a			;66d1
	jr nz,saca_la_bomba_del_dos		;66d2
	ld a,(0f0ffh)		;66d4   ; el truco de bombas
	and 002h		;66d7
	ld a,002h		;66d9
	jr z,L_66DE		;66db
	xor a			;66dd
L_66DE:
	ld (0e08bh),a		;66de
	ld a,(0e0a3h)		;66e1   ; la bomba sale de donde este la nave
	ld hl,0e348h		;66e4
	call pon_la_bomba		;66e7
saca_la_bomba_del_dos:
	call es_el_segundo_jugador		;66ea   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | con dos jugadores
	ret z			;66ed
	ld a,(0e08ch)		;66ee   ; la bomba del segundo
	dec a			;66f1
	ret nz			;66f2
	ld a,(0e146h)		;66f3   ; si ya hay una en el aire, no
	and a			;66f6
	ret nz			;66f7
	ld a,002h		;66f8
	ld (0e08ch),a		;66fa
	ld a,(0e0afh)		;66fd   ; sale de donde este la nave
	ld hl,0e340h		;6700
pon_la_bomba:
	ld (hl),001h		;6703   ; viva, cayendo, con su dibujo
	inc l			;6705
	ld (hl),0f0h		;6706
	inc l			;6708
	ld (hl),a			;6709
	inc l			;670a
	ld (hl),030h		;670b
	ret			;670d
apaga_la_bomba:
	xor a			;670e   ; los ocho bytes de la bomba, a cero
	ld (hl),a			;670f
	inc l			;6710
	ld (hl),0e0h		;6711   ; con el sprite fuera
	inc l			;6713
	ld (hl),a			;6714
	inc l			;6715
	ld (hl),030h		;6716   ; y su dibujo de reposo
	inc l			;6718
	ld (hl),a			;6719
	inc l			;671a
	ld (hl),a			;671b
	inc l			;671c
	ld (hl),a			;671d
	inc l			;671e
	ld (hl),a			;671f
	ret			;6720
mueve_las_bombas:
	call cuantas_bombas		;6721   ; una bomba por jugador
	ld hl,0e348h		;6724   ; la bomba del primer jugador
L_6727:
	push hl			;6727   ; el hueco, a la pila
	ld a,(hl)			;6728   ; si esa bomba no esta viva, nada
	and a			;6729
	jr z,L_6751		;672a
	inc l			;672c
	inc (hl)			;672d   ; una fila mas abajo
	ld a,(hl)			;672e
	dec l			;672f
	cp 0f0h		;6730   ; pasado el suelo
	jr nc,L_673D		;6732
	cp 0c0h		;6734   ; o antes de llegar
	jr c,L_673D		;6736
	call apaga_la_bomba		;6738   ; se apaga
	jr L_6751		;673b
L_673D:
	ld a,004h		;673d   ; y en la banda del suelo, parpadea
	add a,l			;673f
	ld l,a			;6740
	ld a,(0e003h)		;6741
	and 004h		;6744
	ld (hl),009h		;6746
	jr nz,L_674C		;6748
	ld (hl),00fh		;674a
L_674C:
	ld a,08fh		;674c   ; con su ruido
	call 0c82bh		;674e   ; DISCO: al gancho (pide_1) en vez de `call pide_un_sonido_si_se_juega`
L_6751:
	pop hl			;6751
	ld a,l			;6752
	sub 008h		;6753   ; la bomba del otro jugador, ocho bytes mas atras
	ld l,a			;6755
	djnz L_6727		;6756
	call cuantas_bombas		;6758
	ld de,0efa8h		;675b
	ld hl,0e348h		;675e
coloca_las_bombas:
	push hl			;6761   ; y las bombas vivas, a sus sprites
	push de			;6762
	ld a,(hl)			;6763
	and a			;6764
	jr z,L_6770		;6765
	inc l			;6767
	ldi		;6768
	ldi		;676a
	ldi		;676c
	ldi		;676e
L_6770:
	pop de			;6770   ; el sprite anterior
	pop hl			;6771
	ld a,e			;6772
	sub 004h		;6773
	ld e,a			;6775
	ld a,l			;6776   ; y la bomba anterior
L_6777:
	sub 008h		;6777
	ld l,a			;6779
	djnz coloca_las_bombas		;677a
	ret			;677c
dispara_el_uno:
	ld a,(0e006h)		;677d   ; el gatillo
	and 010h		;6780   ; el bit 4 del mando
	ret z			;6782   ; sin gatillo, nada
	ld a,(0e083h)		;6783   ; el estado de la nave
	rra			;6786   ; el bit 0: mira hacia arriba
	jp c,L_67B0		;6787   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	bit 2,a		;678a   ; el bit 2: en llamas
	jp nz,L_67D1		;678c
	rra			;678f   ; el bit 1: doble disparo
	jr c,L_679A		;6790   ; el bit 1 de sus banderas
L_6792:
	call hay_dos_huecos_del_uno		;6792   ; y si no hay hueco de disparo, nada
	ret nz			;6795
	ld b,001h		;6796   ; uno solo
	jr L_67A5		;6798   ; y a soltarlo
L_679A:
	call hay_hueco_arriba		;679a
	jr z,L_67A3		;679d   ; con hueco arriba
	call hay_hueco_abajo		;679f   ; o abajo
	ret nz			;67a2
L_67A3:
	ld b,003h		;67a3   ; o tres a la vez
L_67A5:
	ld ix,0e0a0h		;67a5   ; el bloque de la nave 1
L_67A9:
	ld hl,068dbh		;67a9   ; con el guion normal
	xor a			;67ac   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | sin sonido extra
	jp saca_los_disparos		;67ad
L_67B0:
	rra			;67b0   ; mirando arriba, el otro guion
	jr c,L_67BB		;67b1   ; con doble disparo, tres
L_67B3:
	call hay_dos_huecos_del_uno		;67b3
	ret nz			;67b6
	ld b,001h		;67b7
	jr L_67C6		;67b9   ; y a soltarlo
L_67BB:
	call hay_hueco_arriba		;67bb
	jr z,L_67C4		;67be   ; hueco arriba
	call hay_hueco_abajo		;67c0   ; o abajo
	ret nz			;67c3
L_67C4:
	ld b,003h		;67c4
L_67C6:
	ld ix,0e0a0h		;67c6   ; el bloque de la nave 1
L_67CA:
	ld hl,068e2h		;67ca   ; con el guion de mirar arriba
	xor a			;67cd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | sin sonido extra
	jp saca_los_disparos		;67ce
L_67D1:
	call hay_hueco_arriba		;67d1   ; y en llamas, el disparo grande
	jr z,L_67DA		;67d4
	call hay_hueco_abajo		;67d6
	ret nz			;67d9
L_67DA:
	ld hl,068e9h		;67da   ; el disparo grande
	ld ix,0e0a0h		;67dd   ; el bloque de la nave 1
	ld a,0fah		;67e1   ; con su ruido
	ld b,001h		;67e3   ; una tanda
	call saca_los_disparos		;67e5   ; tres tandas seguidas
	ld ix,0e0a0h		;67e8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y otras dos detras, sin ruido
	ld b,001h		;67ec   ; una cada una
	call saca_una_tanda		;67ee
	ld ix,0e0a0h		;67f1
	ld b,001h		;67f5
	jp saca_una_tanda		;67f7
dispara_el_dos:
	ld a,(0e093h)		;67fa   ; la nave 2
	and a			;67fd   ; si hay arma grande en marcha, esa manda
	jp nz,dispara_el_arma_grande		;67fe
	ld a,(0e006h)		;6801   ; el gatillo del primero
	and 010h		;6804
	ret z			;6806
	ld a,(0e083h)		;6807   ; el estado de la nave 1
	bit 4,a		;680a   ; agarradas, disparan las dos a la vez
	jr nz,dispara_la_pareja		;680c
	rra			;680e   ; el bit 0: mira arriba
	jp c,L_67B3		;680f
	jp L_6792		;6812   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
dispara_el_dos_de_verdad:
	ld a,(0e008h)		;6815
	and 010h		;6818   ; el gatillo del segundo
	ret z			;681a
	ld a,(0e084h)		;681b   ; el estado de la nave 2
	bit 4,a		;681e   ; agarradas: disparan juntas
	jr nz,dispara_la_pareja		;6820
	rra			;6822   ; el bit 0: mira arriba
	jp c,L_6833		;6823   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call hay_dos_huecos_del_dos		;6826   ; sin dos huecos, nada
	ret nz			;6829
	ld ix,0e0ach		;682a   ; el bloque de la nave 2
	ld b,001h		;682e   ; uno solo
	jp L_67A9		;6830
L_6833:
	call hay_dos_huecos_del_dos		;6833   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret nz			;6836
	ld ix,0e0ach		;6837   ; el bloque de la nave 2
	ld b,001h		;683b
	jp L_67CA		;683d
dispara_la_pareja:
	ld de,0e100h		;6840   ; los cuatro huecos de disparo
	ld b,004h		;6843
L_6845:
	ld a,(de)			;6845   ; se busca uno libre
	and a			;6846
	jr z,L_6850		;6847
	ld a,008h		;6849   ; ocho bytes hasta el siguiente
	add a,e			;684b
	ld e,a			;684c
	djnz L_6845		;684d
	ret			;684f   ; y sin hueco, no se dispara
L_6850:
	ld a,(0e083h)		;6850   ; el bit 7 dice cual de las dos manda
	rla			;6853   ; el bit 7, al acarreo
	ld ix,0e0a0h		;6854   ; la nave 1
	jr c,L_685E		;6858
	ld ix,0e0ach		;685a   ; o la nave 2
L_685E:
	xor a			;685e
	ld b,001h		;685f   ; una tanda
	ld hl,068f0h		;6861   ; con el guion de la pareja
	jr saca_los_disparos		;6864
dispara_el_arma_grande:
	rla			;6866   ; el arma grande sale de la que mande
	ld ix,0e0a0h		;6867   ; la nave 1
	jr nc,L_6871		;686b
	ld ix,0e0ach		;686d   ; o la nave 2
L_6871:
	ld (0ebc1h),ix		;6871   ; y se guarda cual es
	ld de,0e118h		;6875   ; los cuatro huecos tienen que estar libres
	ld b,004h		;6878   ; cuatro
L_687A:
	ld a,(de)			;687a   ; los cuatro huecos
	and a			;687b
	ret nz			;687c
	ld a,e			;687d   ; y hacen falta los cuatro libres
	sub 008h		;687e   ; ocho bytes atras
	ld e,a			;6880
	djnz L_687A		;6881
	ld de,0e100h		;6883   ; y ocupa los cuatro de golpe
	ld a,0fbh		;6886   ; con la marca del arma
	ld (0ebc0h),a		;6888
	ld hl,068f7h		;688b   ; y el guion del arma
	ld b,004h		;688e   ; cuatro
L_6890:
	push bc			;6890   ; cuatro tandas, una por hueco
	ld ix,(0ebc1h)		;6891   ; la nave que manda
	ld b,001h		;6895   ; uno por vuelta
	call saca_una_tanda		;6897
	pop bc			;689a
	djnz L_6890		;689b
	ret			;689d
saca_los_disparos:
	ld (0ebc0h),a		;689e   ; el sonido que hay que pedir
saca_una_tanda:
	ld c,0ffh		;68a1   ; sin sonido
L_68A3:
	push hl			;68a3
	ld a,001h		;68a4   ; el disparo, vivo
	ld (de),a			;68a6
	inc e			;68a7   ; su clase
	ldi		;68a8   ; su clase
	ld a,0f4h		;68aa   ; y su cuenta de vida
	ld (de),a			;68ac
	inc e			;68ad   ; y la posicion dentro de la tanda
	ld a,(0ebc0h)		;68ae   ; la posicion se corrige con lo que diga el guion
	add a,(hl)			;68b1
	ld (0ebc0h),a		;68b2
	ld (de),a			;68b5
	inc e			;68b6   ; al hueco
	inc hl			;68b7   ; el byte siguiente del guion
	ld a,(ix+001h)		;68b8   ; la vertical, la de la nave
	ld (de),a			;68bb
	inc e			;68bc   ; la vertical
	ld a,(ix+003h)		;68bd   ; y la horizontal, con su desvio
	add a,(hl)			;68c0
	ld (de),a			;68c1
	inc e			;68c2   ; y la horizontal
	inc hl			;68c3
	ldi		;68c4   ; el patron
	ldi		;68c6   ; y el color
	ld a,(hl)			;68c8
	add a,e			;68c9   ; el hueco siguiente
	ld e,a			;68ca
	inc hl			;68cb   ; y el ultimo byte es el ruido
	ld a,(hl)			;68cc
	call 0c82bh		;68cd   ; DISCO: al gancho (pide_1) en vez de `call pide_un_sonido_si_se_juega` | y el ruido que le toca
	push de			;68d0   ; el hueco, a salvo
	ld de,00004h		;68d1   ; cuatro bytes mas de la nave: el otro punto de salida
	add ix,de		;68d4
	pop de			;68d6
	pop hl			;68d7
	djnz L_68A3		;68d8
	ret			;68da

; ----------------------------------------------------------------------
; DATOS guion_de_los_disparos: Siete bytes por tanda: el desvio, el patron, el
;   color, el hueco siguiente y el ruido. 0x67A9, 0x67CA, 0x689A del cartucho,
;   0x6861 y 0x688B eligen por donde entrar segun el arma que lleve la nave
;   0x68db..0x68fe  (35 bytes)
DATA_guion_de_los_disparos:
	defb 001h,000h,006h,06ch,00fh,008h,081h	; 68db
	defb 002h,000h,003h,070h,00fh,008h,082h	; 68e2
	defb 001h,003h,006h,06ch,00fh,008h,084h	; 68e9
	defb 003h,000h,00ch,074h,008h,000h,086h	; 68f0
	defb 001h,002h,006h,06ch,00fh,000h,0c5h	; 68f7

; ======================================================================
; CODIGO 0x68fe..0x6a9c  (414 bytes)
; ======================================================================


mueve_los_disparos:
	call es_el_segundo_jugador		;68fe   ; con dos jugadores hay seis disparos, y con uno solo, cuatro
	ld b,006h		;6901   ; seis huecos
	jr z,L_6907		;6903
	ld b,004h		;6905   ; o cuatro
L_6907:
	ld hl,0e100h		;6907   ; el primero
L_690A:
	ld a,(hl)			;690a   ; si el hueco esta libre, se salta
	and a			;690b
	ld a,008h		;690c   ; ocho bytes hasta el siguiente
	jr z,L_692A		;690e
	inc l			;6910   ; dos bytes adelante
	inc l			;6911
	ld a,(hl)			;6912   ; la velocidad
	inc l			;6913   ; y la horizontal
	ld e,(hl)			;6914
	inc l			;6915
	add a,(hl)			;6916   ; y se le suma a la vertical
	ld (hl),a			;6917
	inc l			;6918   ; al byte de la horizontal
	cp 0f0h		;6919   ; pasado el borde de abajo, fuera
	jr nc,L_692F		;691b
	ld a,e			;691d
	add a,(hl)			;691e   ; la horizontal
	ld (hl),a			;691f
	cp 004h		;6920   ; con sus dos bordes
	jr c,L_692F		;6922
	cp 0fch		;6924
	jr nc,L_692F		;6926
	ld a,003h		;6928   ; tres bytes hasta el siguiente
L_692A:
	add a,l			;692a   ; se avanza al hueco que toque
	ld l,a			;692b
L_692C:
	djnz L_690A		;692c
	ret			;692e
L_692F:
	ld a,l			;692f   ; el disparo se apaga
	sub 005h		;6930
	ld l,a			;6932
	call apaga_cuatro_sprites		;6933
	inc l			;6936   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr L_692C		;6937
coloca_los_disparos:
	call es_el_segundo_jugador		;6939   ; los disparos vivos, a sus sprites
	ld b,006h		;693c
	jr z,L_6942		;693e
	ld b,004h		;6940
L_6942:
	ld hl,0e104h		;6942
	ld de,0ef90h		;6945
	ld c,0ffh		;6948
L_694A:
	ldi		;694a   ; los cuatro bytes del sprite
	ldi		;694c
	ldi		;694e
	ldi		;6950
	ld a,004h		;6952   ; cuatro mas hasta el siguiente disparo
	add a,l			;6954
	ld l,a			;6955
	djnz L_694A		;6956
	ret			;6958
hay_hueco_arriba:
	ld de,0e100h		;6959   ; los tres huecos de arriba
	ld a,(de)			;695c
	ld hl,0e110h		;695d
	or (hl)			;6960
	ld hl,0e120h		;6961
	or (hl)			;6964
	ret			;6965
hay_hueco_abajo:
	ld de,0e108h		;6966   ; los tres huecos de abajo
	ld a,(de)			;6969
	ld hl,0e118h		;696a
	or (hl)			;696d
	ld hl,0e128h		;696e
	or (hl)			;6971
	ret			;6972
hay_dos_huecos_del_uno:
	ld de,0e100h		;6973   ; uno de cada
	ld a,(de)			;6976
	and a			;6977
	ret z			;6978
	ld de,0e108h		;6979
	ld a,(de)			;697c
	and a			;697d
	ret			;697e
hay_dos_huecos_del_dos:
	ld de,0e110h		;697f   ; los dos huecos del segundo
	ld a,(de)			;6982
	and a			;6983
	ret z			;6984
	ld de,0e118h		;6985
	ld a,(de)			;6988
	and a			;6989
	ret			;698a
saca_el_arma_del_uno:
	ld a,(0e006h)		;698b   ; el segundo gatillo
	and 020h		;698e
	ret z			;6990
	ld a,(0e08dh)		;6991   ; y hace falta llevar el arma
	and a			;6994
	ret z			;6995
	ld hl,0e130h		;6996
	ld ix,0e13ch		;6999
	ld iy,0e0a0h		;699d
	jr pon_el_arma		;69a1
saca_el_arma_del_dos:
	ld a,(0e008h)		;69a3   ; el segundo gatillo del segundo jugador
	and 020h		;69a6
	ret z			;69a8
	ld a,(0e08eh)		;69a9   ; y hace falta llevar el arma
	and a			;69ac
	ret z			;69ad
	ld hl,0e131h		;69ae
	ld ix,0e146h		;69b1
	ld iy,0e0ach		;69b5
pon_el_arma:
	ld a,(ix+001h)		;69b9   ; si ya hay una en el aire, no
	and a			;69bc
	ret nz			;69bd
	ld (ix+001h),010h		;69be   ; dieciseis cuadros de vida
	inc (hl)			;69c2
	ld a,(hl)			;69c3
	rra			;69c4   ; y sale alternando a un lado y a otro
	ld bc,00100h		;69c5
	ld de,00060h		;69c8
	jr c,L_69D3		;69cb
	ld de,0ffa0h		;69cd
	ld bc,0810eh		;69d0
L_69D3:
	ld a,(iy+001h)		;69d3   ; desde donde este la nave
	add a,003h		;69d6   ; tres pixeles mas abajo
	ld (ix+007h),a		;69d8
	ld a,(iy+003h)		;69db   ; y la horizontal de la nave
	add a,c			;69de   ; con el desvio de C
	ld (ix+009h),a		;69df
	ld (ix+004h),e		;69e2   ; la velocidad que traia
	ld (ix+005h),d		;69e5
	ld hl,0fd00h		;69e8   ; cayendo deprisa
	ld (ix+002h),l		;69eb   ; la fraccion
	ld (ix+003h),h		;69ee   ; y el byte entero
	ld (ix+000h),b		;69f1   ; el hueco, ocupado
	ld a,083h		;69f4   ; con su ruido
	jp 0c82bh		;69f6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
mueve_las_armas:
	ld hl,0e13ch		;69f9
	exx			;69fc   ; el juego de registros de repuesto lleva la cuenta
	call cuantas_bombas		;69fd
L_6A00:
	exx			;6a00   ; se vuelve al juego principal
	ld a,(hl)			;6a01   ; el hueco tiene que estar ocupado
	and a			;6a02
	ld a,00ah		;6a03   ; diez bytes por bomba
	jr z,L_6A15		;6a05
	inc l			;6a07
	dec (hl)			;6a08   ; se le acaba la vida
	jr z,L_6A1C		;6a09
	inc l			;6a0b
	ld e,(hl)			;6a0c   ; la velocidad horizontal
	inc l			;6a0d
	ld d,(hl)			;6a0e   ; y la vertical
	inc l			;6a0f
	call suma_a_la_posicion		;6a10   ; y si no, se mueve
L_6A13:
	ld a,001h		;6a13   ; un byte hasta la siguiente
L_6A15:
	add a,l			;6a15   ; el arma siguiente
	ld l,a			;6a16
	exx			;6a17   ; la cuenta vuelve a B
	djnz L_6A00		;6a18
	exx			;6a1a
	ret			;6a1b
L_6A1C:
	dec l			;6a1c   ; un byte atras: la marca
	call apaga_siete_sprites		;6a1d   ; y se borra de la pantalla
	jr L_6A13		;6a20
coloca_las_armas:
	ld hl,0e143h		;6a22   ; el arma del primer jugador
	ld de,0efa8h		;6a25   ; a su sprite
	ldi		;6a28   ; la vertical
	inc l			;6a2a
	ldi		;6a2b   ; y la horizontal
	ld a,06ch		;6a2d   ; con su dibujo
	ld (de),a			;6a2f
	inc e			;6a30
	ld a,00fh		;6a31   ; en blanco
	ld (de),a			;6a33
	call es_el_segundo_jugador		;6a34   ; y si juegan dos
	ret z			;6a37
	ld hl,0e14dh		;6a38   ; tambien la del segundo
	ld de,0efa4h		;6a3b
	ldi		;6a3e
	inc l			;6a40
	ldi		;6a41
	ld a,06ch		;6a43
	ld (de),a			;6a45
	inc e			;6a46
	ld a,00fh		;6a47
	ld (de),a			;6a49
	ret			;6a4a

; ----------------------------------------------------------------------
; LAS NUBES, QUE SON LAS CAMPANAS. Twin Bee saca su premio de las nubes: al dispararles cae una campana que va cambiando de color y da potencia, velocidad o escudo segun de que color se coja. Aqui nacen: hasta dos a la vez, entrando por un lado o por el otro segun el bit 0 del byte que toque de 0x6A9C, y como mucho tres nubes por tramo, que es lo que cuenta (0xE360).
; ----------------------------------------------------------------------
saca_las_nubes:
	ld a,(0e365h)		;6a4b   ; la bandera de "toca nube", que puso 0x60FC
	and a			;6a4e
	ret z			;6a4f
	ld hl,0e350h		;6a50   ; los dos huecos de nube
	ld b,002h		;6a53
L_6A55:
	ld a,(hl)			;6a55   ; ocupado, se salta
	and a			;6a56
	ld a,008h		;6a57
	jr nz,L_6A97		;6a59
	ld (hl),001h		;6a5b   ; se marca ocupado
	inc l			;6a5d
	ld a,(0e360h)		;6a5e   ; cuantas nubes van en este tramo
	cp 003h		;6a61   ; con tres ya no cuentan
	jr z,L_6A6B		;6a63
	ld (hl),001h		;6a65   ; y esta nube si cuenta
	inc a			;6a67
	ld (0e360h),a		;6a68
L_6A6B:
	inc l			;6a6b   ; al tercer byte: la horizontal
	ld de,06a9ch		;6a6c   ; la ruleta de sentidos
	ld a,(0e361h)		;6a6f   ; la rueda de sentidos
	inc a			;6a72   ; una vuelta mas de la ruleta
	ld (0e361h),a		;6a73
	and 00fh		;6a76   ; dieciseis entradas
	call suma_a_a_de		;6a78
	ld a,(de)			;6a7b   ; el byte del sentido
	rra			;6a7c   ; el bit 0
	ld de,00140h		;6a7d   ; por la derecha
	jr c,L_6A85		;6a80
	ld de,000c0h		;6a82   ; o por la izquierda
L_6A85:
	ld (hl),e			;6a85   ; la horizontal, byte bajo
	inc l			;6a86
	ld (hl),d			;6a87   ; y el alto
	inc l			;6a88
	ld (hl),000h		;6a89   ; la vertical, byte bajo
	inc l			;6a8b
	ld (hl),0f0h		;6a8c   ; arriba del todo
	inc l			;6a8e
	sla a		;6a8f   ; el dibujo, doblado
	ld (hl),a			;6a91   ; el dibujo
	inc l			;6a92
	ld (hl),078h		;6a93   ; el color
	ld a,001h		;6a95   ; hasta el siguiente hueco
L_6A97:
	add a,l			;6a97   ; ocho bytes por nube
	ld l,a			;6a98
	djnz L_6A55		;6a99
	ret			;6a9b

; ----------------------------------------------------------------------
; DATOS sentidos_de_la_nube: Dieciseis bytes que 0x6A6C indexa con (0xE361):
;   el bit 0 elige entre 0x0140 y 0x00C0
;   0x6a9c..0x6aac  (16 bytes)
DATA_sentidos_de_la_nube:
	defb 050h	; 6a9c
	defb 0a1h	; 6a9d
	defb 020h	; 6a9e
	defb 080h	; 6a9f
	defb 0c1h	; 6aa0
	defb 0d0h	; 6aa1
	defb 061h	; 6aa2
	defb 0e0h	; 6aa3
	defb 071h	; 6aa4
	defb 090h	; 6aa5
	defb 041h	; 6aa6
	defb 0b1h	; 6aa7
	defb 030h	; 6aa8
	defb 011h	; 6aa9
	defb 060h	; 6aaa
	defb 091h	; 6aab

; ======================================================================
; CODIGO 0x6aac..0x6cb4  (520 bytes)
; ======================================================================


apaga_la_nube:
	ld a,l			;6aac   ; si contaba, se descuenta
	sub 004h		;6aad
	ld l,a			;6aaf
	ld a,(hl)			;6ab0
	and a			;6ab1
	jr z,L_6ABB		;6ab2
	ld a,(0e360h)		;6ab4
	dec a			;6ab7
	ld (0e360h),a		;6ab8
L_6ABB:
	dec l			;6abb   ; y el hueco queda libre
	xor a			;6abc   ; los ocho bytes de la nube
	ld (hl),a			;6abd
	inc l			;6abe
	ld (hl),a			;6abf
	inc l			;6ac0
	inc l			;6ac1
	inc l			;6ac2
	ld (hl),a			;6ac3
	inc l			;6ac4
	ld (hl),0e0h		;6ac5   ; y su sprite, fuera
	inc l			;6ac7
	ld (hl),a			;6ac8
	inc l			;6ac9
	ld (hl),a			;6aca
	inc l			;6acb
	jr L_6AFE		;6acc
mueve_las_nubes:
	ld hl,0e350h		;6ace
	ld b,002h		;6ad1
L_6AD3:
	ld a,(hl)			;6ad3   ; hueco vacio, nada
	and a			;6ad4
	ld a,008h		;6ad5   ; ocho bytes por nube
	jr z,L_6AFC		;6ad7
	inc l			;6ad9   ; dos bytes adelante
	inc l			;6ada
	ld a,(hl)			;6adb   ; la velocidad horizontal
	inc l			;6adc
	ld c,(hl)			;6add   ; y la vertical
	inc l			;6ade
	add a,(hl)			;6adf   ; la posicion mas la velocidad
	ld (hl),a			;6ae0
	inc hl			;6ae1   ; al byte alto
	ld a,c			;6ae2
	adc a,(hl)			;6ae3
	ld (hl),a			;6ae4
	cp 0d0h		;6ae5   ; pasada la banda de abajo
	jr nc,L_6AED		;6ae7
	cp 0c0h		;6ae9
	jr nc,apaga_la_nube		;6aeb
L_6AED:
	inc l			;6aed
	inc l			;6aee
	ld a,(0e003h)		;6aef   ; y el dibujo alterna cada 16 cuadros
	and 010h		;6af2
	ld (hl),078h		;6af4
	jr z,L_6AFA		;6af6
	ld (hl),080h		;6af8
L_6AFA:
	ld a,001h		;6afa
L_6AFC:
	add a,l			;6afc
	ld l,a			;6afd
L_6AFE:
	djnz L_6AD3		;6afe
	ld bc,0efb8h		;6b00   ; los dos sprites de la primera nube
	ld hl,0e355h		;6b03
	call coloca_una_nube		;6b06
	ld bc,0efc0h		;6b09
	ld hl,0e35dh		;6b0c
coloca_una_nube:
	ld e,(hl)			;6b0f   ; la posicion
	inc l			;6b10   ; al byte siguiente
	ld d,(hl)			;6b11   ; y la horizontal
	inc l			;6b12
	ld a,(hl)			;6b13   ; con su dibujo
	ld l,c			;6b14   ; el bloque de sprites, a HL
	ld h,b			;6b15
	ld (hl),e			;6b16   ; al primer sprite
	inc l			;6b17
	ld (hl),d			;6b18   ; la horizontal
	inc l			;6b19
	ld (hl),a			;6b1a   ; el dibujo
	inc l			;6b1b
	inc l			;6b1c   ; y el color, tal cual estaba
	ld (hl),e			;6b1d   ; y el segundo sprite, medio ancho a la derecha
	inc l			;6b1e   ; al byte de la horizontal
	ld e,a			;6b1f   ; el dibujo, a salvo
	ld a,010h		;6b20   ; dieciseis pixeles
	add a,d			;6b22
	ld (hl),a			;6b23
	inc l			;6b24
	ld a,004h		;6b25   ; y con el dibujo de al lado
	add a,e			;6b27
	ld (hl),a			;6b28
	ret			;6b29
mira_si_le_dan_a_la_nube:
	ld hl,0e350h		;6b2a   ; las dos nubes
	ld b,002h		;6b2d
L_6B2F:
	ld a,(hl)			;6b2f   ; el hueco tiene que estar ocupado
	and a			;6b30
	ld a,008h		;6b31   ; ocho bytes por nube
	jr z,L_6B59		;6b33
	inc l			;6b35
	ld a,(hl)			;6b36   ; sin nube, nada
	and a			;6b37
	jr z,L_6B57		;6b38
	ld a,004h		;6b3a   ; cuatro bytes adelante: la posicion
	add a,l			;6b3c
	ld l,a			;6b3d
	ld a,(hl)			;6b3e   ; la horizontal
	exx			;6b3f   ; a los registros de repuesto
	ld l,a			;6b40
	exx			;6b41
	inc l			;6b42
	ld a,(hl)			;6b43   ; y la vertical
	exx			;6b44
	add a,008h		;6b45   ; ocho pixeles mas abajo: el centro
	ld h,a			;6b47
	call mira_los_disparos_contra_la_nube		;6b48   ; se mira si algun disparo le da
	exx			;6b4b
	and a			;6b4c
	ld a,002h		;6b4d   ; dos bytes atras si no le dan
	jr z,L_6B59		;6b4f
	ld a,l			;6b51
	sub 005h		;6b52   ; cinco atras: la marca de entera
	ld l,a			;6b54
	ld (hl),000h		;6b55   ; y la nube se rompe: sale la campana
L_6B57:
	ld a,007h		;6b57   ; siete bytes hasta la siguiente
L_6B59:
	add a,l			;6b59   ; se avanza al hueco que toque
	ld l,a			;6b5a
	djnz L_6B2F		;6b5b
	ret			;6b5d
se_apaga_la_campana:
	ld a,00ah		;6b5e   ; la cuenta de la campana
	add a,l			;6b60
	ld l,a			;6b61
	dec (hl)			;6b62   ; mientras dure, nada
	ld a,006h		;6b63
	jr nz,L_6BD5		;6b65
	dec l			;6b67
	jr L_6B74		;6b68
la_campana_recogida:
	xor a			;6b6a   ; el nivel de la oleada, a cero
	ld (0e362h),a		;6b6b
	ld (0e363h),a		;6b6e
	ld (0e364h),a		;6b71
L_6B74:
	ld a,l			;6b74
	sub 009h		;6b75
	ld l,a			;6b77
	ld a,(0e360h)		;6b78
	dec a			;6b7b
	ld (0e360h),a		;6b7c   ; una nube menos
	call apaga_y_borra		;6b7f
	jr L_6BD7		;6b82

; ----------------------------------------------------------------------
; LA CAMPANA CAMBIA DE COLOR. Cada dieciseis cuadros, el color del sprite pasa al siguiente de una rueda de cuatro -0x2C, 0x64, 0x2C y 0x68-, y de que color este cuando se recoge sale el premio. Es la mecanica de la casa: la campana no se recoge, se PELOTEA a disparos hasta que se pone del color que interesa.
; ----------------------------------------------------------------------
mueve_las_campanas:
	ld hl,0e370h		;6b84   ; las tres campanas
	ld b,003h		;6b87
L_6B89:
	push bc			;6b89   ; la cuenta, a salvo
	ld a,(hl)			;6b8a   ; el estado de la campana
	and a			;6b8b   ; apagada, nada
	ld c,a			;6b8c   ; el estado, a C
	ld a,010h		;6b8d   ; dieciseis bytes por campana
	jr z,L_6BD5		;6b8f
	ld a,c			;6b91
	sub 003h		;6b92   ; con 3 se esta apagando
	jp z,se_apaga_la_campana		;6b94
	inc l			;6b97   ; dos bytes adelante
	inc l			;6b98
	ld e,(hl)			;6b99   ; la velocidad
	inc l			;6b9a
	ld d,(hl)			;6b9b   ; y el alto
	push hl			;6b9c
	ld hl,00020h		;6b9d   ; mas 0x20: caen acelerando
	add hl,de			;6ba0
	ex de,hl			;6ba1
	pop hl			;6ba2
	dec l			;6ba3   ; un byte atras
	ld (hl),e			;6ba4   ; la velocidad ya acelerada
	inc l			;6ba5
	ld (hl),d			;6ba6
	inc l			;6ba7
	call suma_a_la_posicion		;6ba8   ; y se mueve
	ld a,d			;6bab
	cp 0d1h		;6bac   ; pasado el borde de abajo
	jr nc,L_6BB4		;6bae
	cp 0c0h		;6bb0   ; dentro de la banda de recogida
	jr nc,la_campana_recogida		;6bb2
L_6BB4:
	inc l			;6bb4   ; al byte del color
	ld a,(0e003h)		;6bb5   ; cada dieciseis cuadros
	and 00fh		;6bb8
	ld a,006h		;6bba   ; seis bytes hasta la siguiente
	jr nz,L_6BD5		;6bbc
	inc (hl)			;6bbe   ; cambia de color
	ld a,(hl)			;6bbf   ; el color nuevo
	inc l			;6bc0
	and 003h		;6bc1   ; cuatro colores en rueda
	ld (hl),02ch		;6bc3   ; el primero
	jr z,L_6BD3		;6bc5
	dec a			;6bc7
	ld (hl),064h		;6bc8   ; el segundo
	jr z,L_6BD3		;6bca
	dec a			;6bcc
	ld (hl),02ch		;6bcd   ; otra vez el primero
	jr z,L_6BD3		;6bcf
	ld (hl),068h		;6bd1   ; y el cuarto
L_6BD3:
	ld a,005h		;6bd3
L_6BD5:
	add a,l			;6bd5
	ld l,a			;6bd6
L_6BD7:
	pop bc			;6bd7
	djnz L_6B89		;6bd8
	ld hl,0e377h		;6bda   ; y las tres, a sus sprites
	ld de,0efach		;6bdd
	ld b,003h		;6be0
	ld c,0ffh		;6be2
L_6BE4:
	ldi		;6be4   ; la vertical
	inc l			;6be6
	ldi		;6be7   ; la horizontal
	inc l			;6be9
	ldi		;6bea   ; el patron
	ldi		;6bec   ; y el color
	ld a,00ah		;6bee   ; 0x0A hasta la siguiente campana
	add a,l			;6bf0
	ld l,a			;6bf1
	djnz L_6BE4		;6bf2
	ret			;6bf4
reparte_el_premio:
	ld ix,0e370h		;6bf5
	ld b,003h		;6bf9
L_6BFB:
	ld a,(ix+000h)		;6bfb
	dec a			;6bfe
	jr z,L_6C04		;6bff
	dec a			;6c01
	jr nz,L_6C09		;6c02
L_6C04:
	exx			;6c04   ; y con 1 o 2, se mira si alguien la recoge
	call mira_los_disparos_contra_la_campana		;6c05
	exx			;6c08
L_6C09:
	ld de,00010h		;6c09
	add ix,de		;6c0c
	djnz L_6BFB		;6c0e
	ret			;6c10

; ----------------------------------------------------------------------
; EL DECORADO, QUE ES UNA TIRA DE FILAS. Cada fila de la pantalla es un bloque de 32 casillas de 0x6ECF, y el mapa es la lista de esos bloques. 0x6CA2 traduce el codigo a direccion con cinco `add hl,hl` -indice por 32- y 0x6C57 lo copia con treinta y dos `ldi` al buffer de nombres. La cuenta cierra sola: entre 0x6ECF y 0x8DCF hay 0x1F00 bytes, o sea 248 filas exactas, y el codigo mas alto que gastan los tramos es 0xF7 = 247.
; ----------------------------------------------------------------------
avanza_el_decorado:
	ld a,(0e003h)		;6c11   ; el contador de cuadros
	and 00fh		;6c14   ; una fila cada dieciseis: eso es el scroll
	jr nz,monta_las_veinticuatro_filas		;6c16
	ld a,(0ebf2h)		;6c18   ; con el jefe puesto, el decorado se para
	and a			;6c1b
	jr nz,monta_las_veinticuatro_filas		;6c1c
	ld hl,(0ebf0h)		;6c1e   ; una fila mas
	inc hl			;6c21   ; una fila mas de mapa
	ld (0ebf0h),hl		;6c22
	ld hl,0e3a1h		;6c25
	dec (hl)			;6c28   ; y una menos para la siguiente oleada
	ld hl,0e3b0h		;6c29   ; los cinco enemigos grandes
	ld c,005h		;6c2c   ; los cinco
L_6C2E:
	ld a,(hl)			;6c2e   ; su clase
	and a			;6c2f
	ld a,010h		;6c30   ; 0x10 bytes hasta el siguiente
	jr z,L_6C43		;6c32
	inc l			;6c34   ; dos adelante: el paso
	inc l			;6c35
	inc (hl)			;6c36   ; se les cuenta el paso
	ld a,(hl)			;6c37
	cp 01ah		;6c38   ; y al llegar a 0x1A se borran
	ld a,00eh		;6c3a   ; 0x0E hasta el siguiente
	jr nz,L_6C43		;6c3c
	dec l			;6c3e   ; dos atras: el bloque entero
	dec l			;6c3f
	call borra_dieciseis		;6c40
L_6C43:
	add a,l			;6c43   ; y al siguiente
	ld l,a			;6c44
	dec c			;6c45
	jr nz,L_6C2E		;6c46
monta_las_veinticuatro_filas:
	ld hl,(0ebf0h)		;6c48   ; por donde va el decorado
	ld de,0e400h		;6c4b   ; el mapa, en la RAM
	add hl,de			;6c4e   ; la fila del mapa
	call la_fila_numero		;6c4f   ; y la fila que toca
	ld de,0ec40h		;6c52   ; al buffer de la pantalla
	ld a,018h		;6c55   ; veinticuatro filas
L_6C57:
	ldi		;6c57   ; 32 casillas, una por `ldi`: sale mas barato que un bucle
	ldi		;6c59   ; 32 `ldi` seguidos, uno por casilla
	ldi		;6c5b
	ldi		;6c5d
	ldi		;6c5f
	ldi		;6c61
	ldi		;6c63
	ldi		;6c65
	ldi		;6c67
	ldi		;6c69
	ldi		;6c6b
	ldi		;6c6d
	ldi		;6c6f
	ldi		;6c71
	ldi		;6c73
	ldi		;6c75
	ldi		;6c77
	ldi		;6c79
	ldi		;6c7b
	ldi		;6c7d
	ldi		;6c7f
	ldi		;6c81
	ldi		;6c83
	ldi		;6c85
	ldi		;6c87
	ldi		;6c89
	ldi		;6c8b
	ldi		;6c8d
	ldi		;6c8f
	ldi		;6c91
	ldi		;6c93
	ldi		;6c95
	ld hl,(0ebc0h)		;6c97   ; y la fila de ABAJO en pantalla es la ANTERIOR del mapa
	dec hl			;6c9a   ; una fila mas atras
	call la_fila_numero		;6c9b   ; por eso el mapa esta guardado del reves
	dec a			;6c9e   ; una fila menos
	jr nz,L_6C57		;6c9f   ; hasta las veinticuatro
	ret			;6ca1
la_fila_numero:		; Guarda el puntero del mapa en (0xEBC0) y devuelve en HL el bloque de 32 casillas
	ld (0ebc0h),hl		;6ca2   ; el puntero, a salvo
	ld l,(hl)			;6ca5   ; el codigo de fila
	ld h,000h		;6ca6
	add hl,hl			;6ca8   ; por 32
	add hl,hl			;6ca9
	add hl,hl			;6caa
	add hl,hl			;6cab
	add hl,hl			;6cac
	push de			;6cad
	ld de,06ecfh		;6cae   ; y la tabla de bloques
	add hl,de			;6cb1
	pop de			;6cb2
	ret			;6cb3

; ----------------------------------------------------------------------
; DATOS guion_del_mapa: La lista de tramos del escenario, cerrada con 0xFF.
;   0x4550 la recorre: cada byte indexa la tabla de 0x6E01 del cartucho y el
;   tramo que saque se copia entero a 0xE400
;   0x6cb4..0x6d41  (141 bytes)
DATA_guion_del_mapa:
	defb 000h	; 6cb4
	defb 002h	; 6cb5
	defb 004h	; 6cb6
	defb 006h	; 6cb7
	defb 004h	; 6cb8
	defb 006h	; 6cb9
	defb 004h	; 6cba
	defb 006h	; 6cbb
	defb 004h	; 6cbc
	defb 006h	; 6cbd
	defb 004h	; 6cbe
	defb 006h	; 6cbf
	defb 004h	; 6cc0
	defb 006h	; 6cc1
	defb 004h	; 6cc2
	defb 008h	; 6cc3
	defb 000h	; 6cc4
	defb 000h	; 6cc5
	defb 002h	; 6cc6
	defb 004h	; 6cc7
	defb 00ah	; 6cc8
	defb 00ch	; 6cc9
	defb 00eh	; 6cca
	defb 010h	; 6ccb
	defb 00eh	; 6ccc
	defb 010h	; 6ccd
	defb 00eh	; 6cce
	defb 010h	; 6ccf
	defb 00eh	; 6cd0
	defb 010h	; 6cd1
	defb 00eh	; 6cd2
	defb 010h	; 6cd3
	defb 00eh	; 6cd4
	defb 010h	; 6cd5
	defb 00eh	; 6cd6
	defb 010h	; 6cd7
	defb 00eh	; 6cd8
	defb 000h	; 6cd9
	defb 012h	; 6cda
	defb 014h	; 6cdb
	defb 016h	; 6cdc
	defb 018h	; 6cdd
	defb 014h	; 6cde
	defb 01ah	; 6cdf
	defb 018h	; 6ce0
	defb 014h	; 6ce1
	defb 016h	; 6ce2
	defb 018h	; 6ce3
	defb 014h	; 6ce4
	defb 01ah	; 6ce5
	defb 018h	; 6ce6
	defb 014h	; 6ce7
	defb 016h	; 6ce8
	defb 018h	; 6ce9
	defb 014h	; 6cea
	defb 016h	; 6ceb
	defb 018h	; 6cec
	defb 014h	; 6ced
	defb 01ah	; 6cee
	defb 018h	; 6cef
	defb 014h	; 6cf0
	defb 016h	; 6cf1
	defb 018h	; 6cf2
	defb 014h	; 6cf3
	defb 01ah	; 6cf4
	defb 018h	; 6cf5
	defb 014h	; 6cf6
	defb 016h	; 6cf7
	defb 018h	; 6cf8
	defb 014h	; 6cf9
	defb 016h	; 6cfa
	defb 018h	; 6cfb
	defb 000h	; 6cfc
	defb 000h	; 6cfd
	defb 002h	; 6cfe
	defb 004h	; 6cff
	defb 00ah	; 6d00
	defb 01ch	; 6d01
	defb 01eh	; 6d02
	defb 020h	; 6d03
	defb 01ch	; 6d04
	defb 01eh	; 6d05
	defb 020h	; 6d06
	defb 01ch	; 6d07
	defb 01eh	; 6d08
	defb 020h	; 6d09
	defb 01ch	; 6d0a
	defb 022h	; 6d0b
	defb 020h	; 6d0c
	defb 01ch	; 6d0d
	defb 01eh	; 6d0e
	defb 020h	; 6d0f
	defb 01ch	; 6d10
	defb 022h	; 6d11
	defb 020h	; 6d12
	defb 01ch	; 6d13
	defb 01eh	; 6d14
	defb 020h	; 6d15
	defb 01ch	; 6d16
	defb 01eh	; 6d17
	defb 020h	; 6d18
	defb 024h	; 6d19
	defb 000h	; 6d1a
	defb 000h	; 6d1b
	defb 000h	; 6d1c
	defb 000h	; 6d1d
	defb 000h	; 6d1e
	defb 026h	; 6d1f
	defb 028h	; 6d20
	defb 028h	; 6d21
	defb 02ah	; 6d22
	defb 000h	; 6d23
	defb 000h	; 6d24
	defb 02ch	; 6d25
	defb 02eh	; 6d26
	defb 030h	; 6d27
	defb 032h	; 6d28
	defb 034h	; 6d29
	defb 02eh	; 6d2a
	defb 030h	; 6d2b
	defb 032h	; 6d2c
	defb 034h	; 6d2d
	defb 02eh	; 6d2e
	defb 030h	; 6d2f
	defb 032h	; 6d30
	defb 034h	; 6d31
	defb 02eh	; 6d32
	defb 030h	; 6d33
	defb 032h	; 6d34
	defb 034h	; 6d35
	defb 02eh	; 6d36
	defb 030h	; 6d37
	defb 032h	; 6d38
	defb 034h	; 6d39
	defb 02eh	; 6d3a
	defb 036h	; 6d3b
	defb 032h	; 6d3c
	defb 038h	; 6d3d
	defb 000h	; 6d3e
	defb 000h	; 6d3f
	defb 0ffh	; 6d40

; ----------------------------------------------------------------------
; DATOS tabla_de_tramos: Veintinueve punteros a los tramos de aqui abajo (con
;   52 bytes distintos del cartucho)
;   0x6d41..0x6d7b  (58 bytes)
DATA_tabla_de_tramos:
	defb 07bh,06dh,097h,06dh,09eh,06dh,0ach,06dh,0beh,06dh,0cah,06dh,0d6h,06dh,0d8h,06dh	; 6d41  {m.m.m.m.m.m.m.m	DISCO: datos distintos del cartucho (datos tabla_de_tramos) (desde 0x6D41, 2 bytes)
	defb 0f6h,06dh,0f8h,06dh,0fah,06dh,006h,06eh,010h,06eh,01bh,06eh,025h,06eh,030h,06eh	; 6d51  .m.m.m.n.n.n%n0n
	defb 03eh,06eh,046h,06eh,054h,06eh,058h,06eh,071h,06eh,08ah,06eh,099h,06eh,0a3h,06eh	; 6d61  >nFnTnXnqn.n.n.n
	defb 0b2h,06eh,0b6h,06eh,0bch,06eh,0c5h,06eh,0c9h,06eh	; 6d71  .n.n.n.n.n

; ----------------------------------------------------------------------
; DATOS tramos_del_mapa: Cada tramo es una lista de codigos de fila terminada
;   en 0xFF, y cada codigo indexa los bloques de 0x6F8F. Puestos en fila salen
;   las 1761 filas del escenario, que son 73 pantallas; en el cartucho,
;   0x6E3B: los mismos bytes, -192 (las direcciones del texto, las del
;   cartucho)
;   0x6d7b..0x6ecf  (340 bytes)
DATA_tramos_del_mapa:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,003h,004h	; 6d7b  ................	DISCO: datos distintos del cartucho (datos cabecera_del_game_master) (desde 0x6D87, 1 bytes)
	defb 005h,006h,007h,008h,009h,00ah,00bh,000h,000h,000h,000h,0ffh,00ch,00dh,00eh,00fh	; 6d8b  ................
	defb 010h,011h,0ffh,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh,01eh	; 6d9b  ................
	defb 0ffh,01fh,020h,021h,022h,023h,024h,02ah,02bh,02ch,02dh,02eh,02fh,030h,031h,032h	; 6dab  .. !"#$*+,-./012
	defb 033h,034h,0ffh,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,03fh,0ffh,01fh	; 6dbb  34.56789:.<=>?..
	defb 020h,021h,022h,023h,024h,025h,026h,027h,028h,029h,0ffh,040h,0ffh,042h,043h,044h	; 6dcb   !"#$%&'().@.BCD
	defb 045h,046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h,051h,052h,053h,054h	; 6ddb  EFGHIJKLMNOPQRST
	defb 055h,056h,057h,058h,059h,05ah,05bh,05ch,05dh,05eh,0ffh,041h,0ffh,05fh,0ffh,062h	; 6deb  UVWXYZ[\]^.A._.b
	defb 063h,064h,065h,066h,067h,068h,069h,06ah,06bh,06ch,0ffh,06dh,06eh,06fh,070h,071h	; 6dfb  cdefghijkl.mnopq
	defb 072h,073h,074h,075h,0ffh,076h,077h,078h,079h,07ah,07bh,07ch,07dh,060h,061h,0ffh	; 6e0b  rstu.vwxyz{|}`a.
	defb 07eh,07fh,080h,080h,080h,080h,080h,081h,082h,0ffh,083h,084h,085h,086h,087h,088h	; 6e1b  ~...............
	defb 089h,08ah,08bh,08ch,0ffh,08dh,08eh,08fh,090h,091h,092h,093h,094h,095h,096h,097h	; 6e2b  ................
	defb 098h,099h,0ffh,09ah,09bh,09ch,09dh,09eh,09fh,0a0h,0ffh,0a1h,0a2h,0a3h,0a4h,0a4h	; 6e3b  ................
	defb 0a4h,0a5h,0a6h,0a7h,0a8h,0a9h,0aah,099h,0ffh,0abh,0ach,0adh,0ffh,0aeh,0afh,0afh	; 6e4b  ................
	defb 0b0h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,0b8h,0b9h,0bah,0bbh,0bch,0bdh,0beh,0bbh	; 6e5b  ................
	defb 0b6h,0bbh,0b6h,0bbh,0b6h,0ffh,0bbh,0b6h,0bbh,0b6h,0bbh,0b6h,0b7h,0bfh,0bbh,0b6h	; 6e6b  ................
	defb 0bbh,0bch,0bdh,0beh,0bbh,0b6h,0bbh,0b6h,0bbh,0b6h,0bbh,0b6h,0bbh,0b6h,0ffh,0bbh	; 6e7b  ................
	defb 0b6h,0bbh,0b6h,0bbh,0c0h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c7h,0c8h,0ffh,0c9h,0cah	; 6e8b  ................
	defb 0cbh,0cch,0cdh,0ceh,0cfh,0d0h,0d1h,0ffh,0d2h,0d3h,0d4h,0d5h,0d6h,0d7h,0d8h,0d9h	; 6e9b  ................
	defb 0dah,0dbh,0dch,0ddh,0deh,0dfh,0ffh,0e0h,0e1h,0e2h,0ffh,0e3h,0e4h,0e5h,0e6h,0e7h	; 6eab  ................
	defb 0ffh,0e8h,0e9h,0eah,0ebh,0ech,0edh,0eeh,0efh,0ffh,0f0h,0f1h,0f2h,0ffh,0f3h,0f4h	; 6ebb  ................
	defb 0f5h,0f6h,0f7h,0ffh	; 6ecb

; ----------------------------------------------------------------------
; DATOS filas_del_decorado: Los 248 bloques de 32 casillas con los que se
;   monta el escenario entero. Una fila de la pantalla cada uno
;   0x6ecf..0x8dcf  (7936 bytes)
DATA_filas_del_decorado:
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6ecf  vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6eef  vvvvvvvvvvvvv..vvvvvvvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08fh,099h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6f0f  vvvvvvvvvvvvv..vvvvvvvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,094h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6f2f  vvvvvvvvvvvvv..vvvvvvvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,076h,076h,092h,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6f4f  vvvvvvvv..vvvvvvvvvvvvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,076h,092h,08fh,099h,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6f6f  vvvvvvv....vvvvvvvvvvvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,092h,08fh,07ah,07eh,099h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6f8f  vvvvvv..z~.vvvvvvvvvvvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,08fh,079h,079h,07dh,079h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6faf  vvvvvv.yy}yvvvvvvvvvvvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,089h,079h,079h,079h,094h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6fcf  vvvvvv.yyy.vvvvvvvvvvvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,08bh,079h,079h,099h,09ch,076h,076h,076h,076h,076h,076h,092h,085h,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 6fef  vvvvvv.yy..vvvvvv...vvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,099h,076h,076h,076h,076h,076h,076h,08fh,079h,099h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 700f  vvvvvvv.yy.vvvvvv.y.vvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,094h,076h,076h,076h,076h,076h,076h,08ah,079h,094h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 702f  vvvvvvv.yy.vvvvvv.y.vvvvvvvvvvvv
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,085h,085h,085h,085h,085h,085h,085h	; 704f  vvvvvvvvvvvvvvvvvvvvvvvv........
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh	; 706f  vvvvvvvvvvvvvvvvvvvvvvvv........
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,07ah,07eh,079h,079h,079h	; 708f  vvvvvvvvvvvvvvvvvvvvvvvv.yyz~yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,07dh,079h,079h,079h	; 70af  vvvvvvvvvvvvvvvvvvvvvvvv.yyy}yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,09dh,09eh,0b6h,0a7h,0bah,079h	; 70cf  vvvvvvvvvvvvvvvvvvvvvvvvv......y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,0bch,0b1h,088h,079h,088h,079h	; 70ef  vvvvvvvvvvvvvvvvvvvvvvvvv....y.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,088h,079h,088h,079h	; 710f  vvvvvvvvvvvvvvvvvvvvvvvvvv.y.y.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,079h,088h,079h,0b0h,0a7h	; 712f  vvvvvvvvvvvvvvvvvvvvvvvvvv.y.y..
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,088h,079h,09dh,09eh	; 714f  vvvvvvvvvvvvvvvvvvvvvvvvv..y.y..
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,088h,079h,0bch,0b1h	; 716f  vvvvvvvvvvvvvvvvvvvvvvvv..yy.y..
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,0ach,0bbh,079h,079h,079h	; 718f  vvvvvvvvvvvvvvvvvvvvvvv..yy..yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,0aeh,0adh,079h,079h,079h,079h	; 71af  vvvvvvvvvvvvvvvvvvvvvv..yy..yyyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,0aeh,0adh,079h,079h,079h,0afh,0a7h	; 71cf  vvvvvvvvvvvvvvvvvvvvv..yy..yyy..
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08fh,079h,079h,0aah,0adh,079h,079h,079h,079h,088h,079h	; 71ef  vvvvvvvvvvvvvvvvvvvvv.yy..yyyy.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,079h,088h,079h,079h,079h,079h,079h,088h,079h	; 720f  vvvvvvvvvvvvvvvvvvvvv.yy.yyyyy.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,0b0h,0a7h,0a7h,0a7h,0bah,079h,088h,079h	; 722f  vvvvvvvvvvvvvvvvvvvvvv.y.....y.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,079h,079h,079h,088h,079h,088h,079h	; 724f  vvvvvvvvvvvvvvvvvvvvvvv.yyyy.y.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,079h,079h,0b0h,0a7h,0abh,079h	; 726f  vvvvvvvvvvvvvvvvvvvvvvvv.yyy...y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,079h,079h,079h,079h,079h,088h,079h	; 728f  vvvvvvvvvvvvvvvvvvvvvvvv.yyyyy.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,079h,079h,0ach,0bbh,079h	; 72af  vvvvvvvvvvvvvvvvvvvvvvv..yyyy..y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,079h,079h,0aah,0adh,079h,079h	; 72cf  vvvvvvvvvvvvvvvvvvvvvv..yyyy..yy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,081h,08fh,079h,079h,079h,0afh,0a7h,0bbh,079h,079h,079h	; 72ef  vvvvvvvvvvvvvvvvvvvvv..yyy...yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,080h,079h,079h,09dh,09eh,088h,079h,079h,079h,079h,079h	; 730f  vvvvvvvvvvvvvvvvvvvvv.yy...yyyyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,081h,07fh,079h,079h,0bch,0b1h,088h,079h,079h,079h,079h,0afh	; 732f  vvvvvvvvvvvvvvvvvvvv..yy...yyyy.
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,080h,079h,07ah,07eh,079h,079h,0b0h,0a7h,0a7h,0a7h,0bah,088h	; 734f  vvvvvvvvvvvvvvvvvvvv.yz~yy......
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,07fh,079h,079h,07dh,079h,079h,079h,079h,079h,079h,0b6h,0bbh	; 736f  vvvvvvvvvvvvvvvvvvv..yy}yyyyyy..
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,088h,079h	; 738f  vvvvvvvvvvvvvvvvvv..yyy.yyyyyy.y
	defb 085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,08fh,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,088h,079h	; 73af  ...................yyyy.yyyyyy.y
	defb 09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,079h,079h,079h,079h,079h,088h,079h,079h,09dh,09eh,0afh,0a7h,0bbh,079h	; 73cf  ..................yyyyy.yy.....y
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0afh,0a7h,0a7h,0a7h,0a7h,0bbh,079h,079h,0bch,0b1h,088h,079h,079h,079h	; 73ef  yyyyyyyyyyyyyyyyyy......yy...yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,07fh,079h,079h,07dh,079h,079h,079h,079h,079h,079h,0b6h,0bbh	; 740f  vvvvvvvvvvvvvvvvvvvv.yy}yyyyyy..
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h	; 742f  vvvvvvvvvvvvvvvvvvvv.yyyyyyyyy.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h	; 744f  vvvvvvvvvvvvvvvvvvvvv.yyyyyyyy.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,079h,09dh,09eh,0afh,0a7h,0bbh,079h	; 746f  vvvvvvvvvvvvvvvvvvvvvv.yyy.....y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,0bch,0b1h,088h,079h,079h,079h	; 748f  vvvvvvvvvvvvvvvvvvvvvv.yyy...yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,079h,079h,088h,09dh,09eh,079h	; 74af  vvvvvvvvvvvvvvvvvvvvvvv.yyyy...y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,079h,088h,0bch,0b1h,079h	; 74cf  vvvvvvvvvvvvvvvvvvvvvvv.yyyy...y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,079h,088h,079h,079h,079h	; 74ef  vvvvvvvvvvvvvvvvvvvvvvvv.yyy.yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,088h,079h,079h,079h	; 750f  vvvvvvvvvvvvvvvvvvvvvvvv.yyy.yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,09dh,09eh,0b6h,0a7h,0bah,079h	; 752f  vvvvvvvvvvvvvvvvvvvvvvvvv......y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,0bch,0b1h,088h,079h,088h,079h	; 754f  vvvvvvvvvvvvvvvvvvvvvvvvv....y.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,0afh,0a7h,0a7h,0a7h,0bbh,079h	; 756f  vvvvvvvvvvvvvvvvvvvvvvv..y.....y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,088h,079h,079h,079h,079h,079h	; 758f  vvvvvvvvvvvvvvvvvvvvvv..yy.yyyyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,081h,08fh,079h,079h,079h,0b0h,0a7h,0a7h,0a7h,0a7h,0a7h	; 75af  vvvvvvvvvvvvvvvvvvvvv..yyy......
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,080h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 75cf  vvvvvvvvvvvvvvvvvvvvv.yyyyyyyyyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,081h,07fh,079h,079h,0c5h,0cah,0cbh,0cfh,0ceh,079h,079h,079h	; 75ef  vvvvvvvvvvvvvvvvvvvv..yy.....yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,080h,079h,079h,079h,0c4h,0c7h,0c8h,0c9h,0c6h,079h,0afh,0a7h	; 760f  vvvvvvvvvvvvvvvvvvvv.yyy.....y..
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,07fh,079h,079h,079h,079h,0d1h,0c2h,0c3h,0cdh,079h,088h,079h	; 762f  vvvvvvvvvvvvvvvvvvvv.yyyy....y.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,07ah,07eh,079h,079h,0c0h,0c1h,079h,079h,088h,079h	; 764f  vvvvvvvvvvvvvvvvvvvv.yz~yy..yy.y
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,07dh,079h,079h,0cch,0d0h,079h,079h,0b0h,0a7h	; 766f  vvvvvvvvvvvvvvvvvvvvv.y}yy..yy..
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 768f  vvvvvvvvvvvvvvvvvvvvvv.yyyyyyyyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 76af  vvvvvvvvvvvvvvvvvvvvvv.yyyyyyyyy
	defb 09dh,09eh,0afh,0a7h,0a7h,0b4h,0bfh,079h,079h,079h,079h,079h,079h,0afh,0a7h,0a7h,0a7h,0a7h,0bbh,079h,079h,079h,09dh,09eh,079h,079h,079h,079h,0b0h,0bah,079h,079h	; 76cf  .......yyyyyy......yyy..yyyy..yy
	defb 09dh,09eh,0afh,0a7h,0a7h,0bbh,079h,079h,079h,079h,079h,079h,079h,0afh,0a7h,0bbh,079h,079h,079h,079h,079h,079h,09dh,09eh,079h,079h,079h,079h,079h,088h,079h,079h	; 76ef  ......yyyyyyy...yyyyyy..yyyyy.yy
	defb 0bch,0b1h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,0bch,0b1h,079h,079h,079h,079h,079h,088h,079h,079h	; 770f  ...yyyyyyyyyy.yyyyyyyy..yyyyy.yy
	defb 079h,079h,088h,079h,079h,079h,079h,079h,0afh,0a7h,0a7h,0a7h,0a9h,0bbh,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0b4h,0bfh,079h,079h,079h,088h,079h,079h	; 772f  yy.yyyyy......yyyyyyyyyy..yyy.yy
	defb 079h,079h,0b6h,0a7h,0bah,079h,0afh,0a7h,0bbh,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,0b3h,076h,076h,0beh,079h,079h,079h,079h,079h,088h,079h,079h	; 774f  yy...y...yyy.yyyyyyy.vv.yyyyy.yy
	defb 079h,079h,088h,079h,088h,079h,088h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,0b2h,077h,077h,0bdh,079h,079h,09dh,09eh,0afh,0bbh,079h,079h	; 776f  yy.y.y.yyyyy.yyyyyyy.ww.yy....yy
	defb 0a7h,0a7h,0bbh,079h,0b0h,0a7h,0bbh,079h,079h,079h,0ach,0a7h,0a8h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0bah,079h,079h,079h,079h,079h,079h,0bch,0b1h,088h,079h,079h,079h	; 778f  ...y...yyy..........yyyyyy...yyy
	defb 0a4h,0a4h,0a3h,0a3h,079h,079h,079h,079h,079h,0aeh,0adh,079h,0c8h,0c7h,0cch,0c2h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h	; 77af  ....yyyyy..y....yyy.yyyyyyyy.yyy
	defb 0a4h,0a4h,0a3h,0a3h,079h,079h,079h,079h,0aeh,0adh,079h,079h,0a0h,0c6h,0cbh,0c1h,0afh,0a7h,0a7h,0bbh,079h,0afh,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a8h,0a7h,0bah,079h	; 77cf  ....yyyy..yy........y..........y
	defb 0a3h,0a3h,0a4h,0a4h,079h,079h,079h,0aeh,0adh,079h,09dh,09eh,079h,0c5h,0cbh,0c0h,088h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h	; 77ef  ....yyy..y..y....yyyy.yyyyyyyy.y
	defb 0a3h,0a3h,0a4h,0a4h,079h,079h,0aah,0adh,079h,079h,0bch,0b1h,079h,0c3h,0cah,079h,088h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h	; 780f  ....yy..yy..y..y.yyyy.yyyyyyyy.y
	defb 09dh,09eh,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0b0h,0a7h,0bah,079h,079h,088h,079h,0a1h,0c8h,0c7h,0cch,0c2h,079h,079h,088h,079h	; 782f  ..yyyy.yyyyyyyyy...yy.y.....yy.y
	defb 0bch,0b1h,079h,079h,079h,079h,088h,079h,0b3h,076h,076h,0beh,079h,079h,079h,079h,079h,079h,088h,079h,079h,088h,079h,0a0h,0c7h,0c6h,0cbh,0c1h,079h,079h,0b0h,0a7h	; 784f  ..yyyy.y.vv.yyyyyy.yy.y.....yy..
	defb 079h,079h,079h,079h,079h,079h,088h,079h,0b2h,077h,077h,0bdh,079h,079h,079h,079h,079h,079h,088h,079h,079h,088h,079h,079h,0c6h,0c6h,0cbh,0c1h,079h,079h,09dh,09eh	; 786f  yyyyyy.y.ww.yyyyyy.yy.yy....yy..
	defb 079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,088h,079h,079h,0c6h,0c6h,0cbh,0c1h,079h,079h,0bch,0b1h	; 788f  yyyyyy.yyyyyyyyyyy.yy.yy....yy..
	defb 079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0b0h,0a7h,0a7h,0abh,09dh,09eh,0c6h,0c6h,0cbh,0c1h,079h,079h,079h,079h	; 78af  yyyyyy.yyyyyyyyyyy..........yyyy
	defb 079h,0afh,0a7h,0a7h,0a7h,0a7h,0a8h,0a7h,0a7h,0a7h,0bah,079h,0b4h,0bfh,079h,079h,079h,079h,079h,079h,079h,088h,0bch,0b1h,0c4h,0c5h,0cbh,0c0h,0b3h,076h,076h,0beh	; 78cf  y..........y..yyyyyyy........vv.
	defb 079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,09dh,09eh,079h,079h,079h,079h,079h,0b0h,0a7h,0bah,0cfh,0c9h,0cdh,0ceh,0b2h,077h,077h,0bdh	; 78ef  y.yyyyyyyy.yyy..yyyyy........ww.
	defb 079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,0bch,0b1h,079h,079h,079h,079h,079h,079h,079h,088h,079h,0c3h,0cah,079h,079h,079h,079h,079h	; 790f  y.yyyyyyyy.yyy..yyyyyyy.y..yyyyy
	defb 079h,088h,079h,0a1h,0c8h,0c7h,0cch,0c2h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h	; 792f  y.y.....yy.yyyyyyyyyyyy.yyyyyyyy
	defb 079h,088h,079h,0a0h,0c7h,0c6h,0cbh,0c1h,079h,079h,088h,079h,079h,0afh,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0bah,079h,079h,088h,079h,0afh,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h	; 794f  y.y.....yy.yy........yy.y.......
	defb 079h,088h,079h,079h,0c6h,0c6h,0cbh,0c1h,079h,079h,088h,079h,079h,088h,079h,079h,079h,079h,079h,079h,088h,079h,079h,088h,079h,088h,079h,079h,079h,079h,079h,079h	; 796f  y.yy....yy.yy.yyyyyy.yy.y.yyyyyy
	defb 079h,088h,079h,079h,0c6h,0c6h,0cbh,0c1h,079h,079h,088h,079h,079h,088h,079h,079h,079h,079h,079h,079h,0b0h,0a7h,0a7h,0abh,079h,088h,079h,079h,079h,079h,079h,079h	; 798f  y.yy....yy.yy.yyyyyy....y.yyyyyy
	defb 0a7h,0abh,09dh,09eh,0c6h,0c6h,0cbh,0c1h,079h,079h,088h,079h,079h,088h,079h,0a1h,0c8h,0c7h,0cch,0c2h,079h,079h,079h,088h,079h,088h,079h,079h,0a4h,0a4h,0a3h,0a3h	; 79af  ........yy.yy.y.....yyy.y.yy....
	defb 079h,088h,0bch,0b1h,0c4h,0c5h,0cbh,0c0h,079h,079h,088h,079h,079h,088h,079h,0a0h,0c7h,0c6h,0cbh,0c1h,079h,079h,079h,0b6h,0a7h,0bbh,079h,079h,0a4h,0a4h,0a3h,0a3h	; 79cf  y.......yy.yy.y.....yyy...yy....
	defb 079h,0b0h,0a7h,0bah,0cfh,0c9h,0cdh,0ceh,079h,079h,088h,079h,079h,088h,079h,079h,0c6h,0c6h,0cbh,0c1h,079h,079h,079h,088h,079h,079h,079h,079h,0a3h,0a3h,0a4h,0a4h	; 79ef  y.......yy.yy.yy....yyy.yyyy....
	defb 079h,079h,079h,088h,079h,0c3h,0cah,079h,079h,079h,088h,079h,079h,088h,079h,079h,0c6h,0c6h,0cbh,0c1h,079h,079h,079h,088h,079h,079h,079h,079h,0a3h,0a3h,0a4h,0a4h	; 7a0f  yyy.y..yyy.yy.yy....yyy.yyyy....
	defb 079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,0b0h,0a7h,0a7h,0abh,09dh,09eh,0c6h,0c6h,0cbh,0c1h,09dh,09eh,079h,0b0h,0a7h,0a7h,0a7h,0a7h,0a7h,0bah,079h,079h	; 7a2f  yyy.yyyyyy............y.......yy
	defb 079h,0b4h,0bfh,088h,079h,0afh,0a7h,0a7h,0b4h,0bfh,079h,079h,079h,088h,0bch,0b1h,0c4h,0c5h,0cbh,0c0h,0bch,0b1h,079h,079h,0b4h,0bfh,079h,079h,079h,088h,079h,079h	; 7a4f  y...y.....yyy.........yy..yyy.yy
	defb 079h,079h,079h,088h,079h,088h,079h,079h,079h,079h,09dh,09eh,079h,0b0h,0a7h,0bah,0cfh,0c9h,0cdh,0ceh,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h	; 7a6f  yyy.y.yyyy..y.......yyyyyyyyy.yy
	defb 0a7h,0a7h,0a7h,0bbh,079h,088h,079h,079h,079h,079h,0bch,0b1h,079h,079h,079h,088h,079h,0c3h,0cah,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h	; 7a8f  ....y.yyyy..yyy.y..yyyyyyyyyy.yy
	defb 085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h	; 7aaf  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0a1h,0c5h,0cdh,0ceh,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h	; 7acf  ................................
	defb 0a7h,0a7h,0a7h,0a7h,0a9h,0a7h,0a7h,0a7h,0a7h,0bbh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0a0h,0c1h,0cbh,0c8h,0c9h,0b0h,0a7h,0a7h,0a7h,0bah,0c9h,0c9h	; 7aef  ................................
	defb 0a4h,0a4h,0a3h,0a3h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7b0f  ................................
	defb 0a4h,0a4h,0a3h,0a3h,0b0h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0bah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7b2f  ................................
	defb 0a3h,0a3h,0a4h,0a4h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0b3h,076h,076h,0beh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7b4f  .............vv.................
	defb 0a3h,0a3h,0a4h,0a4h,0c9h,0c9h,0c9h,0c9h,0c9h,0afh,0a7h,0bbh,0b2h,077h,077h,0bdh,0c9h,0c9h,0afh,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0abh,0c9h,0c9h	; 7b6f  .............ww.................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7b8f  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0afh,0a7h,0a7h,0bbh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7baf  ................................
	defb 0c9h,0c9h,0a1h,0c5h,0c4h,0cdh,0ceh,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0b3h,076h,076h,0beh,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7bcf  .....................vv.........
	defb 0c9h,0c9h,0a0h,0c0h,0c3h,0cch,0c6h,0c9h,0c9h,0b0h,0a7h,0a9h,0a7h,0a7h,0a7h,0bbh,0c9h,0c9h,0c9h,0c9h,0b2h,077h,077h,0bdh,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7bef  .....................ww.........
	defb 0c9h,0c9h,0c9h,0c9h,0c3h,0c7h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7c0f  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c2h,0c7h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0b4h,0bfh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7c2f  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0d2h,0d3h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,09dh,09eh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7c4f  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0ach,0bbh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0bch,0b1h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7c6f  ................................
	defb 0a7h,0bah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0aeh,0adh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7c8f  ................................
	defb 0c9h,0cah,0c9h,0c9h,0c9h,0afh,0a7h,0a7h,0d1h,0adh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7caf  ................................
	defb 0c9h,0cah,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0a1h,0c5h,0c4h,0cdh,0ceh,0c9h,0c9h,0cah,0c9h,0c9h	; 7ccf  ................................
	defb 0c9h,0b0h,0a7h,0a7h,0a7h,0abh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0a0h,0c0h,0c3h,0cch,0c6h,0c9h,0c9h,0cah,0c9h,0c9h	; 7cef  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c3h,0c7h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7d0f  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0b6h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0bah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c2h,0c7h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h	; 7d2f  ................................
	defb 0b3h,076h,076h,0beh,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0d2h,0d3h,0c9h,0c9h,0afh,0bbh,0c9h,0c9h	; 7d4f  .vv.............................
	defb 0b2h,077h,077h,0bdh,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0b4h,0bfh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h	; 7d6f  .ww.............................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0a1h,0c5h,0cdh,0ceh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h	; 7d8f  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0a0h,0c1h,0cbh,0c8h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0afh,0a7h,0a7h,0a8h,0a7h,0bah,0c9h	; 7daf  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0a1h,0c5h,0c4h,0cdh,0ceh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0cah,0c9h	; 7dcf  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0a0h,0c0h,0c3h,0cch,0c6h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0cah,0c9h	; 7def  ................................
	defb 0a7h,0a7h,0a7h,0a7h,0a7h,0a8h,0a7h,0a7h,0a7h,0bah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c3h,0c7h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0cah,0c9h	; 7e0f  ................................
	defb 0b4h,0bfh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c2h,0c7h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0b0h,0a7h	; 7e2f  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0d2h,0d3h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,09dh,09eh	; 7e4f  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0cah,0c9h,0c9h,0c9h,0c9h,0bch,0b1h	; 7e6f  ................................
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0afh,0a7h,0a7h,0a7h,0a7h,0a7h,0bbh,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0bch,0b1h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0afh,0bbh,0c9h,0c9h	; 7e8f  ................................
	defb 0a2h,0a2h,0a2h,0a2h,0a2h,0a6h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a6h,0a2h,0a2h,0a2h	; 7eaf  ................................
	defb 076h,076h,076h,076h,076h,0cfh,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,0cfh,076h,076h,076h	; 7ecf  vvvvv.vvvvvvvvvvvvvvvvvvvvvv.vvv
	defb 085h,085h,085h,085h,085h,0d0h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,0d0h,085h,085h,085h	; 7eef  ................................
	defb 09fh,09fh,09fh,09fh,09fh,0a5h,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,0a5h,09fh,09fh,09fh	; 7f0f  ................................
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0afh,0a7h,0a7h,0a7h,0bbh,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,078h,079h	; 7f2f  yyyyyyyyyyyyyy.....yyyyyyyyy.yxy
	defb 0a7h,0a7h,0a7h,0a7h,0a9h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0bbh,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0afh,0bbh,079h,079h,079h	; 7f4f  ...............yyyyyyyyyyyy..yyy
	defb 079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h	; 7f6f  yyyy.yyyyyyyyyyyyyyyyyyyyyy.yyyy
	defb 0b3h,076h,076h,0beh,0b6h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0bah,079h,079h,079h,088h,079h,079h,079h,079h	; 7f8f  .vv.....................yyy.yyyy
	defb 0b2h,077h,077h,0bdh,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,0afh,0a7h,0a8h,0a7h,0a7h,0a7h,0a7h	; 7faf  .ww..yyyyyyyyyyyyyyyyyy.y.......
	defb 079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0b0h,0a7h,0abh,079h,079h,079h,079h,079h,079h	; 7fcf  yyyy.yyyyyyyyyyyyyyyyyy...yyyyyy
	defb 079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,07ch,086h,087h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h	; 7fef  yyyy.yyyyyyy|..yyyyyyyyyy.yyyyyy
	defb 079h,0afh,0a7h,0a7h,0a8h,0a7h,0bah,079h,079h,079h,079h,079h,079h,08ch,096h,079h,079h,079h,079h,079h,0b3h,076h,076h,0beh,079h,088h,079h,079h,07ch,082h,083h,079h	; 800f  y......yyyyyy..yyyyy.vv.y.yy|..y
	defb 079h,088h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,0b2h,077h,077h,0bdh,0afh,0bbh,079h,079h,079h,08eh,098h,079h	; 802f  y.yyyy.yyyyyy.yyyyyy.ww...yyy..y
	defb 079h,088h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,078h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h	; 804f  y.yyyy.yyyyyy.yyyxyyyyyy.yyyyyyy
	defb 079h,088h,079h,079h,079h,079h,0b0h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0abh,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,07bh,091h,084h,084h,084h,084h	; 806f  y.yyyy........yyyyyyyyyy.y{.....
	defb 079h,088h,079h,079h,079h,079h,079h,079h,0b4h,0bfh,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,0afh,0a7h,0a7h,0bbh,07bh,091h,08fh,09fh,09fh,09fh,09fh	; 808f  y.yyyyyy..yyy.yyyyyyy....{......
	defb 079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0b0h,0a7h,0bah,079h,079h,079h,079h,079h,088h,079h,079h,07bh,091h,08fh,079h,079h,079h,079h,079h	; 80af  y.yyyyyyyyyyy...yyyyy.yy{..yyyyy
	defb 079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,088h,079h,079h,07ch,08fh,079h,079h,079h,079h,079h,079h	; 80cf  y.yyyyyyyyyyyyy.yyyyy.yy|.yyyyyy
	defb 0a7h,0abh,09dh,09eh,07bh,091h,084h,084h,084h,084h,09ah,079h,0afh,0a7h,0a7h,0bbh,079h,079h,079h,079h,079h,0c3h,079h,079h,079h,0c5h,079h,079h,079h,079h,079h,079h	; 80ef  ....{......y....yyyyy.yyy.yyyyyy
	defb 079h,088h,0bch,0b1h,07ch,08fh,09fh,09fh,09fh,09fh,099h,079h,0c3h,079h,079h,079h,0b3h,076h,076h,0beh,079h,0b8h,0b9h,079h,079h,079h,0c5h,079h,079h,079h,079h,079h	; 810f  y...|......y.yyy.vv.y..yyy.yyyyy
	defb 079h,0b0h,0a7h,0bah,079h,0c5h,079h,079h,079h,079h,0c1h,079h,0b8h,0b9h,079h,079h,0b2h,077h,077h,0bdh,079h,079h,0b8h,0b9h,079h,079h,079h,0c5h,0a2h,0a2h,0a2h,0a2h	; 812f  y...y.yyyy.y..yy.ww.yy..yyy.....
	defb 079h,079h,079h,088h,079h,079h,0c5h,0a2h,0a2h,0a2h,0c4h,079h,079h,0b8h,0b5h,079h,079h,079h,079h,079h,079h,079h,079h,0b8h,0b5h,079h,079h,079h,079h,079h,079h,079h	; 814f  yyy.yy.....yy..yyyyyyyy..yyyyyyy
	defb 0b4h,0bfh,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h	; 816f  ..y.yyyyyyyyyy.yyyyyyyyy.yyyyyyy
	defb 079h,079h,079h,088h,07ch,082h,083h,079h,079h,079h,079h,079h,079h,079h,0b0h,0a7h,0a7h,0a7h,0a7h,0bah,079h,079h,079h,079h,0b0h,0a7h,0a7h,0a7h,0bah,079h,079h,079h	; 818f  yyy.|..yyyyyyy......yyyy.....yyy
	defb 079h,079h,079h,088h,079h,08eh,098h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,078h,079h,079h,079h,079h,079h,088h,07ch,086h,087h	; 81af  yyy.y..yyyyyyyyyyyy.yyxyyyyy.|..
	defb 0a7h,0a7h,0a7h,0bbh,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0b4h,0bfh,079h,0afh,0a7h,0bbh,079h,078h,079h,078h,079h,079h,079h,079h,088h,079h,08ch,096h	; 81cf  ....yyyyyyyyyy..y...yxyxyyyy.y..
	defb 084h,084h,084h,084h,084h,084h,084h,084h,084h,084h,084h,084h,09ah,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h	; 81ef  .............yyyy.yyyyyyyyyy.yyy
	defb 09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,099h,09ah,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,0afh,0a7h,0a7h,0a8h,0a7h,0bah,079h	; 820f  ..............yyy.yyyyyyy......y
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,099h,09ah,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,088h,079h	; 822f  yyyyyyyyyyyyy..yy.yyyyyyy.yyyy.y
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,099h,079h,079h,0b0h,0a7h,0a9h,0a7h,0a7h,0a7h,0a7h,0a7h,0abh,079h,079h,079h,079h,088h,079h	; 824f  yyyyyyyyyyyyyy.yy.........yyyy.y
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0c4h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,088h,079h	; 826f  yyyyyyyyyyyyyy.yyyy.yyyyy.yyyy.y
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0c4h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,0b0h,0a7h,0a7h,0bah,079h,0b0h,0a7h	; 828f  yyyyyyyyyyyyy.yyyyy.yyyyy....y..
	defb 0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0c4h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,09dh,09eh	; 82af  .............yyyyyy.yyyyyyyy.y..
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0afh,0bbh,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,0bch,0b1h	; 82cf  yyyyyyyyyyyyyyyyyy..yyyyyyyy.y..
	defb 0a7h,0bbh,079h,079h,079h,079h,0b0h,0a7h,0a9h,0a7h,0a7h,0a7h,0a7h,0bbh,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h	; 82ef  ..yyyy........yyyyyyyyyy.yyyyyyy
	defb 079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h	; 830f  yyyyyyyy.yyyyyyyyyyyyyyy.yyyyyyy
	defb 0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a6h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a6h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h	; 832f  ................................
	defb 076h,076h,076h,076h,076h,076h,076h,076h,0c0h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,0c0h,076h,076h,076h,076h,076h,076h,076h	; 834f  vvvvvvvv.vvvvvvvvvvvvvvv.vvvvvvv
	defb 085h,085h,085h,085h,085h,085h,085h,085h,0c2h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,0c2h,085h,085h,085h,085h,085h,085h,085h	; 836f  ................................
	defb 09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,0a5h,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,0a5h,09fh,09fh,09fh,09fh,09fh,09fh,09fh	; 838f  ................................
	defb 079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h	; 83af  yyyyyyyy.yyyyyyyyyyyyyyy.yyyyyyy
	defb 079h,079h,079h,079h,079h,079h,079h,079h,0b0h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0bah,079h,079h,079h,079h,0b0h,0a7h,0a7h,0a7h,0bah,079h,079h,079h	; 83cf  yyyyyyyy............yyyy.....yyy
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,0b3h,076h,076h,0beh,079h,079h,079h,088h,07ch,086h,087h	; 83ef  yyyyyyyyyyyyyyyyyyy.y.vv.yyy.|..
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0b4h,0bfh,079h,0afh,0a7h,0bbh,079h,0b2h,077h,077h,0bdh,079h,079h,079h,088h,079h,08ch,096h	; 840f  yyyyyyyyyyyyyy..y...y.ww.yyy.y..
	defb 079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h,079h,079h,079h,079h,079h,079h,088h,079h,079h,079h	; 842f  yyyyyyyyyyyyyyyyyy.yyyyyyyyy.yyy
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,079h,079h,0b0h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a8h,0a7h,0a7h,0a7h	; 844f  vvvvvvvvvvvvv.yyyy..............
	defb 076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 846f  vvvvvvvvvvvvv.yyyyyyyyyyyyyyyyyy
	defb 0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh	; 848f  ................................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 84af  ................................
	defb 0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h	; 84cf  ................................
	defb 079h,079h,079h,09dh,09eh,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,09dh,09eh,079h,079h,079h,079h,079h,079h	; 84ef  yyy..yyyyyyyyyyyyyyyyyyy..yyyyyy
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0bch,0b1h,079h,079h,079h,079h,079h,079h	; 850f  yyy..yyyyyyyyyyyyyyyyyyy..yyyyyy
	defb 079h,079h,079h,09dh,09eh,079h,079h,079h,0e0h,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0e8h,079h,09dh,09eh,079h,079h,079h,079h,079h,079h	; 852f  yyy..yyy...............y..yyyyyy
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0e7h,079h,0bch,0b1h,079h,079h,079h,079h,079h,079h	; 854f  yyy..yyy...............y..yyyyyy
	defb 079h,079h,079h,09dh,09eh,079h,079h,079h,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0cch,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0e7h,079h,09dh,09eh,079h,0e0h,0cdh,0e8h,079h,079h	; 856f  yyy..yyy...............y..y...yy
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0e7h,079h,0bch,0b1h,079h,0dfh,0c8h,0e7h,079h,079h	; 858f  yyy..yyy...............y..y...yy
	defb 079h,079h,079h,09dh,09eh,079h,079h,079h,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0cch,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0e7h,079h,09dh,09eh,079h,0dfh,0c8h,0c1h,0cdh,0cdh	; 85af  yyy..yyy...............y..y.....
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,0dfh,0c3h,0ceh,0c5h,0c9h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0e7h,079h,0bch,0b1h,079h,0dfh,0c8h,0c1h,0c7h,0c7h	; 85cf  yyy..yyy...............y..y.....
	defb 079h,079h,079h,09dh,09eh,079h,079h,079h,0dfh,0c2h,0c4h,0c6h,0cbh,0c1h,0c1h,0cch,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0e7h,079h,09dh,09eh,079h,0dfh,0c8h,0e7h,079h,079h	; 85ef  yyy..yyy...............y..y...yy
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,0dfh,0c1h,0c0h,0cah,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0e7h,079h,0bch,0b1h,079h,0dfh,0c8h,0e7h,079h,079h	; 860f  yyy..yyy...............y..y...yy
	defb 079h,079h,079h,09dh,09eh,079h,079h,079h,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0cch,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0e7h,079h,09dh,09eh,079h,0dfh,0c8h,0e7h,079h,079h	; 862f  yyy..yyy...............y..y...yy
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c3h,0ceh,0c5h,0c9h,0c1h,0c1h,0e7h,079h,0bch,0b1h,079h,0dfh,0c8h,0e7h,079h,079h	; 864f  yyy..yyy...............y..y...yy
	defb 079h,079h,079h,09dh,09eh,079h,079h,079h,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0cch,0c2h,0c4h,0c6h,0cbh,0c1h,0c1h,0e7h,079h,09dh,09eh,079h,0dfh,0c8h,0e7h,079h,079h	; 866f  yyy..yyy...............y..y...yy
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c0h,0cah,0c1h,0c1h,0c1h,0e7h,079h,0bch,0b1h,079h,0dfh,0c8h,0e7h,079h,079h	; 868f  yyy..yyy...............y..y...yy
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0e7h,079h,0bch,0b1h,079h,0dfh,0c8h,0c1h,0c7h,0c7h	; 86af  yyy..yyy...............y..y.....
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,0deh,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0e6h,079h,0bch,0b1h,079h,0dfh,0c8h,0e7h,079h,079h	; 86cf  yyy..yyy...............y..y...yy
	defb 079h,079h,079h,09dh,09eh,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,09dh,09eh,079h,0dfh,0c8h,0e7h,079h,079h	; 86ef  yyy..yyyyyyyyyyyyyyyyyyy..y...yy
	defb 079h,079h,079h,0bch,0b1h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,0bch,0b1h,079h,0dfh,0c8h,0e7h,079h,079h	; 870f  yyy..yyyyyyyyyyyyyyyyyyy..y...yy
	defb 0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0c1h,0c1h,0c1h,0cdh,0cdh	; 872f  ................................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h	; 874f  ................................
	defb 0c1h,0c1h,0c1h,0c1h,0e7h,0c1h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h	; 876f  ................................
	defb 0c7h,0c7h,0c7h,0c7h,0e6h,0e7h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 878f  ......yyyyyyyyyyyyyyyyyyyyyyyyyy
	defb 0c7h,0c7h,0c7h,0c7h,0c7h,0e6h,079h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 87af  ......yvvvvvvvvvvvvvvvvvvvvvvvvv
	defb 079h,079h,079h,079h,079h,079h,079h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 87cf  yyyyyyyvvvvvvvvvvvvvvvvvvvvvvvvv
	defb 085h,085h,085h,085h,085h,085h,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,085h,085h,085h,085h,085h,085h,085h,085h,085h	; 87ef  .......vvvvvvvvvvvvvvv..........
	defb 09fh,09fh,09fh,09fh,09fh,09fh,099h,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh	; 880f  ........vvvvvvvvvvvvv...........
	defb 079h,079h,07ah,07eh,079h,079h,079h,099h,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,09dh,09eh,079h,079h,079h,079h,079h,079h,079h,079h	; 882f  yyz~yyy..vvvvvvvvvvv....yyyyyyyy
	defb 079h,079h,079h,07dh,079h,079h,079h,079h,099h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08fh,079h,0bch,0b1h,079h,07bh,000h,0d2h,0d1h,0d0h,0d1h,0cfh	; 884f  yyy}yyyy.vvvvvvvvvvv.y..y{......
	defb 079h,079h,079h,079h,079h,079h,079h,079h,094h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,079h,07bh,000h,0d2h,0d1h,0cfh,0d1h,0cfh,0d0h	; 886f  yyyyyyyy.vvvvvvvvvvv.yyy{.......
	defb 085h,085h,085h,085h,09ah,079h,079h,08dh,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,0dah,000h,0d1h,0d0h,08fh,09fh,09fh,09fh	; 888f  .....yy.vvvvvvvvvvvv.yyy........
	defb 09fh,09fh,09fh,09fh,099h,079h,079h,08eh,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,079h,079h,079h,0d9h,000h,0cfh,08fh,079h,079h,079h,079h	; 88af  .....yy..vvvvvvvvvvv.yyy....yyyy
	defb 079h,079h,079h,079h,0e1h,079h,079h,079h,099h,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,079h,079h,0d8h,08fh,079h,079h,079h,078h,079h	; 88cf  yyyy.yyy..vvvvvvvvv..yyyy..yyyxy
	defb 079h,079h,079h,0a2h,0e2h,079h,079h,078h,079h,099h,076h,076h,076h,076h,092h,085h,085h,085h,085h,08fh,079h,079h,079h,079h,079h,0d9h,0d7h,079h,079h,079h,079h,079h	; 88ef  yyy..yyxy.vvvv......yyyyy..yyyyy
	defb 079h,079h,0e1h,079h,079h,079h,079h,079h,079h,094h,076h,076h,076h,076h,08fh,09fh,09fh,09fh,09fh,079h,079h,079h,079h,079h,079h,0d9h,0d6h,079h,078h,079h,079h,079h	; 890f  yy.yyyyyy.vvvv.....yyyyyy..yxyyy
	defb 079h,079h,0e2h,079h,09dh,09eh,093h,076h,076h,076h,076h,076h,076h,076h,089h,079h,0b4h,0bfh,079h,079h,079h,07ch,082h,083h,079h,079h,0d8h,0d6h,079h,079h,079h,079h	; 892f  yy.y...vvvvvvv.y..yyy|..yy..yyyy
	defb 079h,0e1h,079h,079h,0bch,0b1h,095h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,079h,079h,079h,079h,08eh,098h,079h,079h,079h,0d8h,0d7h,079h,079h,079h	; 894f  y.yy...vvvvvvv.yyyyyyy..yyy..yyy
	defb 079h,0e2h,079h,078h,079h,093h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,079h,078h,079h,079h,079h,09dh,09eh,079h,07bh,0d6h,079h,079h,079h	; 896f  y.yxy.vvvvvvvvv.yyyyxyyy..y{.yyy
	defb 079h,09ah,079h,079h,079h,095h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,079h,079h,079h,079h,079h,079h,079h,079h,0bch,0b1h,07bh,000h,0d2h,079h,079h,079h	; 898f  y.yyy.vvvvvvvvv.yyyyyyyy..{..yyy
	defb 09ah,099h,09ah,079h,08dh,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,0b3h,076h,076h,0beh,079h,079h,079h,079h,079h,07bh,000h,0d2h,0d1h,097h,079h,079h	; 89af  ...y.vvvvvvvvv...vv.yyyyy{....yy
	defb 099h,09ah,099h,09ah,08eh,09ch,076h,076h,076h,076h,076h,076h,076h,076h,08fh,079h,0b2h,077h,077h,0bdh,079h,079h,079h,079h,07bh,000h,0d2h,0d0h,0d0h,08fh,079h,079h	; 89cf  ......vvvvvvvv.y.ww.yyyy{.....yy
	defb 079h,099h,079h,099h,09ah,099h,085h,085h,09ch,076h,076h,076h,076h,076h,089h,079h,079h,079h,079h,079h,079h,079h,079h,07bh,000h,0d2h,0d1h,0cfh,08fh,079h,079h,079h	; 89ef  y.y......vvvvv.yyyyyyyy{.....yyy
	defb 079h,0e1h,079h,079h,099h,09ah,09fh,09fh,099h,09ch,076h,076h,076h,076h,08bh,079h,079h,079h,079h,079h,079h,079h,07bh,000h,0d2h,0d0h,0d0h,08fh,079h,079h,079h,079h	; 8a0f  y.yy......vvvv.yyyyyyy{.....yyyy
	defb 079h,0e2h,079h,079h,079h,099h,09ah,079h,079h,099h,09ch,076h,076h,076h,076h,089h,079h,079h,09dh,09eh,079h,07bh,000h,0d2h,0d1h,0cfh,08fh,079h,079h,079h,078h,079h	; 8a2f  y.yyy..yy..vvvv.yy..y{.....yyyxy
	defb 0e1h,07ch,086h,087h,079h,079h,099h,079h,079h,079h,099h,076h,076h,076h,076h,08bh,079h,079h,0bch,0b1h,07bh,000h,0d2h,0d0h,0d0h,08fh,079h,079h,079h,079h,079h,079h	; 8a4f  .|..yy.yyy.vvvv.yy..{.....yyyyyy
	defb 0e2h,079h,08ch,096h,079h,079h,0e1h,079h,0b4h,0bfh,093h,076h,076h,076h,076h,081h,079h,079h,079h,07bh,000h,0d2h,0d1h,0cfh,08fh,079h,079h,079h,079h,079h,079h,079h	; 8a6f  .y..yy.y...vvvv.yyy{.....yyyyyyy
	defb 079h,079h,079h,079h,079h,079h,0e2h,079h,079h,079h,095h,076h,076h,076h,076h,080h,079h,079h,079h,0dah,000h,0d1h,0d0h,08fh,079h,079h,079h,079h,079h,079h,079h,079h	; 8a8f  yyyyyy.yyy.vvvv.yyy.....yyyyyyyy
	defb 09ah,079h,079h,078h,079h,0e1h,079h,079h,079h,093h,076h,076h,076h,076h,092h,07fh,079h,079h,079h,0d9h,000h,0cfh,08fh,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 8aaf  .yyxy.yyy.vvvv..yyy....yyyyyyyyy
	defb 099h,09ah,079h,079h,079h,0e2h,079h,079h,079h,095h,076h,076h,076h,076h,08fh,079h,09dh,09eh,079h,0d9h,000h,08fh,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 8acf  ..yyy.yyy.vvvv.y..y...yyyyyyyyyy
	defb 079h,099h,09ah,079h,079h,09ah,079h,079h,08dh,076h,076h,076h,076h,076h,08ah,079h,0bch,0b1h,079h,079h,0d8h,0d7h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 8aef  y..yy.yy.vvvvv.y..yy..yyyyyyyyyy
	defb 079h,079h,099h,09ah,079h,099h,09ah,079h,099h,09ch,076h,076h,076h,076h,076h,089h,079h,079h,079h,079h,0d9h,0d6h,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 8b0f  yy..y..y..vvvvv.yyyy..yyyyyyyyyy
	defb 079h,079h,079h,099h,079h,079h,099h,09ah,079h,099h,09ch,076h,076h,076h,076h,08bh,079h,079h,079h,079h,079h,0d8h,0d7h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 8b2f  yyy.yy..y..vvvv.yyyyy..yyyyyyyyy
	defb 0b4h,0bfh,079h,0e1h,079h,079h,079h,099h,079h,079h,099h,09ch,076h,076h,076h,076h,08ah,079h,079h,079h,079h,0d9h,0d6h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 8b4f  ..y.yyy.yy..vvvv.yyyy..yyyyyyyyy
	defb 079h,079h,079h,0e2h,0a2h,0a2h,079h,0e1h,079h,079h,079h,099h,076h,076h,076h,076h,076h,089h,079h,079h,079h,079h,0d8h,0d7h,079h,079h,078h,079h,079h,079h,079h,079h	; 8b6f  yyy...y.yyy.vvvvv.yyyy..yyxyyyyy
	defb 079h,079h,0e1h,0e1h,079h,0eah,0a2h,0e2h,079h,079h,079h,094h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,079h,0d9h,0d6h,079h,079h,079h,079h,079h,079h,079h,079h	; 8b8f  yy..y...yyy.vvvvv.yyyy..yyyyyyyy
	defb 079h,079h,0e2h,0e2h,079h,079h,079h,079h,079h,079h,093h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,079h,0d8h,0d7h,079h,079h,079h,079h,079h,079h,079h	; 8baf  yy..yyyyyy.vvvvvvvv.yyy..yyyyyyy
	defb 079h,0e1h,079h,09ah,079h,0b3h,076h,076h,0beh,079h,095h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,09dh,09eh,0eah,0a2h,0a2h,079h,079h,079h,079h,079h	; 8bcf  y.y.y.vv.y.vvvvvvvv.yy.....yyyyy
	defb 079h,0e2h,079h,099h,09ah,0b2h,077h,077h,0bdh,094h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,0bch,0b1h,079h,079h,07bh,000h,0d6h,079h,079h,079h	; 8bef  y.y...ww..vvvvvvvvvv.y..yy{..yyy
	defb 079h,09ah,079h,079h,099h,09ah,079h,079h,093h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,079h,079h,07bh,000h,0d2h,0d1h,097h,079h,079h	; 8c0f  y.yy..yy.vvvvvvvvvvv.yyyy{....yy
	defb 079h,099h,079h,079h,079h,099h,079h,079h,095h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,089h,079h,079h,07bh,000h,0d2h,0d1h,0cfh,08fh,079h,079h	; 8c2f  y.yyy.yy.vvvvvvvvvvvv.yy{.....yy
	defb 078h,0e1h,079h,079h,079h,0e1h,079h,08dh,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,0dah,000h,0cfh,0d0h,08fh,079h,079h,079h	; 8c4f  x.yyy.y.vvvvvvvvvvvvv.yy.....yyy
	defb 079h,0e2h,079h,079h,079h,0e2h,079h,08eh,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,085h,079h,079h,0dah,000h,0d0h,08fh,079h,079h,079h,079h	; 8c6f  y.yyy.y..vvvvvvvvvvv..yy....yyyy
	defb 0e1h,079h,079h,079h,0e1h,079h,079h,079h,099h,09ch,076h,076h,076h,076h,076h,076h,076h,076h,076h,092h,08fh,079h,079h,079h,0d9h,000h,08fh,079h,079h,079h,078h,079h	; 8c8f  .yyy.yyy..vvvvvvvvv..yyy...yyyxy
	defb 0e2h,079h,079h,0a2h,0e2h,079h,079h,078h,079h,099h,076h,076h,076h,076h,092h,085h,085h,085h,085h,08fh,079h,079h,079h,079h,079h,0dah,0d7h,079h,079h,079h,079h,079h	; 8caf  .yy..yyxy.vvvv......yyyyy..yyyyy
	defb 099h,09ah,079h,079h,079h,0e2h,079h,079h,079h,095h,076h,076h,076h,076h,08fh,079h,09dh,09eh,079h,0d9h,000h,08fh,079h,079h,000h,0dch,0d5h,0e4h,079h,079h,079h,079h	; 8ccf  ..yyy.yyy.vvvv.y..y...yy....yyyy
	defb 079h,099h,09ah,079h,079h,09ah,079h,079h,08dh,076h,076h,076h,076h,076h,08ah,079h,0bch,0b1h,079h,079h,0d8h,0d7h,079h,079h,0d8h,0dbh,0d4h,0e3h,079h,079h,079h,079h	; 8cef  y..yy.yy.vvvvv.y..yy..yy....yyyy
	defb 079h,079h,099h,09ah,079h,099h,09ah,079h,099h,09ch,076h,076h,076h,076h,076h,089h,079h,079h,079h,079h,0d9h,0d6h,079h,079h,079h,0ddh,0d3h,0e5h,079h,079h,079h,079h	; 8d0f  yy..y..y..vvvvv.yyyy..yyy...yyyy
	defb 079h,0e1h,079h,09ah,079h,079h,079h,079h,079h,079h,095h,076h,076h,076h,076h,076h,076h,076h,076h,08bh,079h,079h,09dh,09eh,0eah,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h	; 8d2f  y.y.yyyyyy.vvvvvvvv.yy..........
	defb 0a2h,0e2h,079h,099h,079h,079h,079h,079h,079h,094h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,0bch,0b1h,079h,079h,079h,079h,079h,079h,079h,079h	; 8d4f  ..y.yyyyy.vvvvvvvvvv.y..yyyyyyyy
	defb 079h,079h,078h,0e1h,079h,079h,079h,079h,093h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,08ah,079h,079h,079h,079h,079h,079h,079h,079h,079h,079h	; 8d6f  yyx.yyyy.vvvvvvvvvvvv.yyyyyyyyyy
	defb 0a2h,0a2h,0a2h,0e2h,07ah,07eh,079h,079h,095h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 8d8f  ....z~yy.vvvvvvvvvvvvvvvvvvvvvvv
	defb 079h,079h,079h,079h,079h,07dh,079h,094h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h,076h	; 8daf  yyyyy}y.vvvvvvvvvvvvvvvvvvvvvvvv

; ----------------------------------------------------------------------
; DATOS sprites_comunes: Los patrones de sprite que no dependen de la fase:
;   las dos naves, los disparos y las campanas. 0x5E1B del cartucho y 0x5E27
;   del cartucho los suben a 0x1800 y 0x1A20 con 0x4680, que calcula la mitad
;   derecha invirtiendo la izquierda, y 0x5E2D del cartucho remata con un
;   bloque suelto
;   0x8dcf..0x90b7  (744 bytes)
DATA_sprites_comunes:
	defb 003h,00ch,008h,018h,018h,018h,01ch,01fh,01fh,01eh,00eh,006h,002h,002h,000h,03ch	; 8dcf  ...............<
	defb 000h,000h,001h,003h,003h,001h,0c0h,0e0h,000h,001h,001h,019h,01dh,03dh,03dh,001h	; 8ddf  .............==.
	defb 000h,000h,001h,003h,003h,001h,000h,000h,000h,001h,001h,019h,01dh,03dh,03dh,001h	; 8def  .............==.
	defb 001h,001h,001h,011h,011h,013h,01fh,01fh,01fh,01eh,00eh,006h,002h,002h,000h,03ch	; 8dff  ...............<
	defb 000h,006h,00eh,00eh,00eh,00ch,0c0h,0e0h,000h,001h,001h,019h,01dh,03dh,03dh,001h	; 8e0f  .............==.
	defb 000h,006h,00eh,00eh,00eh,00ch,000h,000h,000h,001h,001h,019h,01dh,03dh,03dh,001h	; 8e1f  .............==.
	defb 003h,00ch,00bh,012h,014h,0d4h,0b3h,090h,0f0h,010h,018h,014h,024h,047h,045h,07dh	; 8e2f  ............$GE}
	defb 000h,002h,004h,002h,010h,010h,010h,010h,021h,009h,000h,000h,0aah,060h,000h,008h	; 8e3f  ........!....`..
	defb 000h,001h,003h,005h,009h,009h,009h,089h,046h,030h,01fh,006h,015h,00dh,005h,000h	; 8e4f  ........F0......
	defb 000h,000h,000h,000h,000h,004h,004h,021h,011h,00ah,001h,016h,008h,000h,000h,000h	; 8e5f  .......!........
	defb 000h,000h,000h,001h,003h,001h,001h,002h,008h,005h,002h,001h,000h,000h,000h,000h	; 8e6f  ................
	defb 001h,002h,003h,007h,00fh,00fh,01fh,01fh,01fh,01fh,03fh,03fh,07fh,061h,03bh,001h	; 8e7f  ..........??.a..
	defb 01fh,039h,07fh,0f0h,0e7h,0aeh,0aeh,0e8h,0e8h,0aeh,0aeh,0e7h,0f0h,07fh,039h,01fh	; 8e8f  .9............9.
	defb 009h,000h,025h,011h,085h,028h,001h,0bbh,0bbh,001h,024h,089h,011h,025h,000h,009h	; 8e9f  ..%..(....$..%..
	defb 000h,040h,001h,000h,008h,005h,000h,025h,025h,000h,005h,008h,000h,001h,040h,000h	; 8eaf  .@.....%%.....@.
	defb 000h,003h,007h,00fh,01bh,019h,03dh,03fh,07bh,075h,06eh,07fh,03fh,03fh,01fh,007h	; 8ebf  ......=?{un.??..
	defb 003h,007h,00fh,01bh,019h,03dh,03bh,071h,060h,040h,064h,06eh,03fh,03fh,01fh,007h	; 8ecf  .....=.q`@dn??..
	defb 000h,000h,001h,003h,0c3h,0e1h,020h,000h,000h,001h,001h,019h,01dh,03dh,03dh,001h	; 8edf  ...... ......==.
	defb 000h,000h,080h,0c0h,0c0h,080h,003h,007h,000h,080h,080h,098h,0b8h,0bch,0bch,080h	; 8eef  ................
	defb 007h,01ah,03dh,06ah,077h,0aah,0dch,0aah,0f6h,0abh,0ddh,02ah,077h,02ah,01dh,007h	; 8eff  ..=jw......*w*..
	defb 083h,08ch,089h,09bh,01bh,019h,0dch,0ffh,01fh,01ch,08dh,085h,015h,099h,03dh,0bdh	; 8f0f  ..............=.
	defb 000h,006h,00eh,00eh,0ceh,0ech,020h,000h,000h,001h,001h,019h,01dh,03dh,03dh,001h	; 8f1f  ...... ......==.
	defb 000h,060h,070h,070h,070h,030h,003h,007h,000h,080h,080h,098h,0b8h,0bch,0bch,080h	; 8f2f  .`ppp0..........
	defb 007h,01ah,03dh,06ah,077h,0aah,0dch,0aah,0f6h,0abh,0ddh,02ah,077h,02ah,01dh,007h	; 8f3f  ..=jw......*w*..
	defb 081h,087h,089h,091h,011h,011h,0d3h,0ffh,01fh,01ch,08dh,085h,015h,099h,03dh,0bdh	; 8f4f  ..............=.
	defb 000h,000h,001h,00fh,07fh,07fh,05fh,04fh,027h,01bh,01dh,00ch,002h,001h,000h,000h	; 8f5f  ......_O'.......
	defb 00eh,079h,0fdh,0ffh,0feh,0feh,0feh,0fch,0fch,0f8h,0f8h,0f0h,070h,060h,0e0h,000h	; 8f6f  .y..........p`..
	defb 060h,01bh,084h,060h,0f0h,0f0h,060h,01ch,000h,084h,061h,0f3h,0f3h,061h,00ch,000h	; 8f7f  `..`..`...a..a..
	defb 084h,080h,0c0h,0c0h,080h,00ch,000h,082h,03ch,07eh,003h,0fdh,08bh,0beh,0b6h,07eh	; 8f8f  ........<~.....~
	defb 07ah,05ch,03ah,02ch,010h,024h,000h,008h,011h,000h,091h,001h,01fh,03dh,07bh,073h	; 8f9f  z\:,.$.......={s
	defb 0fch,0ffh,0dfh,0dfh,06fh,01fh,007h,002h,000h,000h,003h,0f7h,007h,0ffh,08ch,0feh	; 8faf  ....o...........
	defb 0ffh,0dfh,0ceh,0bch,061h,000h,080h,0f0h,0ddh,0bch,0feh,003h,0ffh,087h,08fh,03eh	; 8fbf  ....a..........>
	defb 07fh,0ffh,0feh,0fch,061h,003h,000h,08dh,0e0h,0f8h,0fch,0fah,0fah,0f5h,0fdh,0f9h	; 8fcf  ....a...........
	defb 07ah,062h,044h,0b8h,0c0h,003h,000h,08ch,003h,00fh,01eh,03dh,03ch,027h,02fh,01fh	; 8fdf  zbD........=<'/.
	defb 01fh,00fh,003h,001h,003h,000h,082h,003h,06fh,005h,0ffh,087h,0feh,0ffh,0f7h,0cfh	; 8fef  ........o.......
	defb 0eeh,074h,061h,003h,000h,08dh,0f0h,0f3h,0e7h,0feh,0feh,0ffh,07fh,03fh,0ffh,0ffh	; 8fff  .ta..........?..
	defb 0f4h,0cfh,0feh,004h,000h,094h,0c0h,070h,0b8h,0fch,0fch,0f4h,0b4h,08ch,078h,040h	; 900f  .......p......x@
	defb 080h,000h,000h,01eh,010h,01ch,002h,002h,012h,00ch,00ah,000h,081h,06ch,004h,092h	; 901f  .............l..
	defb 081h,06ch,009h,000h,082h,010h,033h,004h,014h,081h,013h,00ah,000h,081h,06ch,004h	; 902f  .l....3.......l.
	defb 092h,081h,06ch,009h,000h,087h,078h,041h,072h,04ah,00ah,04ah,031h,00ah,000h,081h	; 903f  ..l...xArJ.J1...
	defb 0b6h,004h,049h,081h,0b6h,009h,000h,082h,040h,0cdh,004h,052h,081h,04dh,00ah,000h	; 904f  ..I.....@..R.M..
	defb 081h,0b6h,004h,049h,081h,0b6h,00ah,000h,086h,060h,0fch,0ffh,0ffh,07fh,003h,00ch	; 905f  ...I.....`......
	defb 000h,086h,080h,0e0h,0feh,0f9h,009h,006h,010h,000h,083h,003h,007h,00fh,003h,01fh	; 906f  ................
	defb 081h,00eh,003h,000h,08bh,006h,009h,009h,01eh,078h,0f0h,0f0h,0e0h,0c0h,0c0h,080h	; 907f  .........x......
	defb 00bh,000h,082h,018h,038h,004h,018h,081h,07eh,009h,000h,081h,07eh,003h,063h,083h	; 908f  ....8...~...~.c.
	defb 07eh,060h,060h,009h,000h,087h,03eh,063h,003h,00eh,03ch,070h,07fh,009h,000h,081h	; 909f  ~``...>c..<p....
	defb 07eh,003h,063h,083h,07eh,060h,060h,000h	; 90af  ~.c.~``.

; ======================================================================
; CODIGO 0x90b7..0x90d1  (26 bytes)
; ======================================================================


sube_los_sprites_de_la_fase:
	ld a,(0e076h)		;90b7   ; la fase, sin la vuelta
	and 00fh		;90ba
	dec a			;90bc
	ld hl,090d1h		;90bd   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la tabla de sprites de enemigo
	call palabra_de_tabla		;90c0
	ld a,(de)			;90c3   ; el primer byte dice cuantas parejas trae
	inc de			;90c4
	ld b,a			;90c5
	ld c,000h		;90c6
	ld hl,01d80h		;90c8   ; a 0x1D80
	call sube_patrones_de_sprite		;90cb
	jp sube_bloque		;90ce   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y detras, un bloque suelto

; ----------------------------------------------------------------------
; DATOS tabla_de_sprites_por_fase: Cinco punteros, uno por fase, que 0x90BD
;   usa para subir los enemigos que le tocan (con sus punteros recolocados)
;   0x90d1..0x90e6  (21 bytes)
DATA_tabla_de_sprites_por_fase:
	defb 0dbh,090h,080h,091h,027h,092h,0e8h,092h,0ach,093h,004h,01dh,00dh,005h,004h,09fh	; 90d1  ....'...........
	defb 0f5h,0bfh,0bch,02bh,03bh	; 90e1

; ----------------------------------------------------------------------
; DATOS sprites_de_los_enemigos: Los patrones de los enemigos de cada fase.
;   Cada bloque empieza por el numero de parejas que trae y sigue con los
;   datos que se comen 0x4680 y 0x464E
;   0x90e6..0x9588  (1186 bytes)
DATA_sprites_de_los_enemigos:
	defb 019h,01ch,00eh,007h,001h,000h,03ch,01dh,009h,00fh,01fh,033h,0dfh,0dch,05fh,03fh	; 90e6  ......<....3.._?
	defb 013h,01fh,00fh,007h,003h,001h,001h,001h,001h,00fh,01fh,03ch,03fh,033h,03fh,03fh	; 90f6  ...........<?3??
	defb 01ch,01fh,00fh,007h,003h,001h,001h,007h,08fh,09fh,0dfh,0ffh,0ffh,0bfh,09ch,09dh	; 9106  ................
	defb 00dh,00eh,007h,007h,003h,000h,000h,01eh,002h,000h,09ch,003h,007h,007h,0efh,0ffh	; 9116  ................
	defb 06fh,00bh,00bh,00dh,007h,001h,003h,001h,000h,000h,0c0h,0e0h,0e0h,0f0h,0f0h,0f7h	; 9126  o...............
	defb 0ffh,0f6h,0f0h,0f0h,0e0h,000h,080h,003h,000h,08eh,003h,005h,007h,00fh,00fh,0efh	; 9136  ................
	defb 0efh,06bh,00bh,00dh,007h,001h,01fh,001h,003h,000h,086h,0c0h,0e0h,0e0h,0f7h,0ffh	; 9146  .k..............
	defb 0f6h,003h,0f0h,0a5h,0e0h,000h,0f0h,000h,000h,080h,080h,084h,0c4h,0a6h,0bfh,0e7h	; 9156  ................
	defb 0f6h,0d7h,04fh,07dh,03eh,01fh,007h,000h,000h,001h,001h,021h,023h,065h,0fdh,0f7h	; 9166  ..O}>......!#e..
	defb 07bh,0abh,0b2h,0beh,07ch,0f8h,0e0h,000h,000h,000h,008h,01ch,005h,01dh,03dh,07dh	; 9176  {...|.........=}
	defb 079h,0f5h,0f5h,0f6h,0f7h,0fbh,07ch,07fh,03fh,01fh,007h,000h,000h,000h,001h,003h	; 9186  y.....|.?.......
	defb 00fh,01ch,0dfh,0efh,030h,03fh,03fh,02fh,02fh,017h,00fh,001h,003h,00fh,01ch,01fh	; 9196  ....0??//.......
	defb 00fh,010h,0e0h,0e0h,030h,03fh,03fh,02fh,02fh,017h,00fh,000h,000h,020h,027h,0ffh	; 91a6  ....0??//.... '.
	defb 000h,07fh,07fh,05fh,05fh,03fh,02fh,01fh,007h,000h,000h,007h,017h,017h,057h,057h	; 91b6  ...__?/.......WW
	defb 0d7h,0d6h,0d5h,0d5h,0d6h,0d7h,057h,057h,017h,017h,007h,001h,0e3h,0e3h,0ffh,0e3h	; 91c6  ......WW........
	defb 043h,003h,00fh,01dh,01dh,01dh,01dh,01dh,00dh,00dh,005h,001h,003h,003h,003h,003h	; 91d6  C...............
	defb 003h,001h,001h,003h,003h,003h,003h,003h,003h,003h,001h,000h,001h,00ah,0ffh,099h	; 91e6  ................
	defb 099h,0ffh,07fh,07fh,03fh,00fh,004h,007h,000h,000h,000h,080h,01eh,010h,000h,004h	; 91f6  ....?...........
	defb 007h,081h,03fh,007h,02eh,002h,016h,092h,00ah,006h,030h,070h,078h,038h,038h,01ch	; 9206  ..?.......0px88.
	defb 0fch,05ch,05eh,02eh,02eh,017h,01bh,00dh,007h,001h,00dh,000h,002h,080h,081h,0c0h	; 9216  .\^.............
	defb 000h,00ah,001h,001h,001h,041h,047h,047h,07fh,07fh,07fh,07fh,07ch,03dh,03dh,01ch	; 9226  .....AGG....|==.
	defb 00fh,003h,021h,013h,00fh,04eh,033h,05ch,023h,05ch,023h,01ch,0ffh,00bh,005h,003h	; 9236  ..!..N3\#\#.....
	defb 00ch,000h,001h,003h,016h,02fh,01ch,023h,05ch,023h,05ch,023h,05fh,01bh,025h,043h	; 9246  ...../.#\#\#_.%C
	defb 004h,008h,047h,07fh,0bah,07dh,0ffh,07fh,0ffh,0dfh,0efh,0f7h,0f3h,0d8h,0d8h,06ch	; 9256  ..G..}.........l
	defb 074h,038h,003h,06fh,0ddh,03ah,07fh,0ffh,09fh,0e7h,0fbh,0fch,0c6h,062h,070h,03ch	; 9266  t8.o.:.......bp<
	defb 018h,000h,000h,007h,00ch,00fh,01ch,01fh,01bh,01bh,00eh,00eh,077h,0c0h,08dh,03dh	; 9276  ............w..=
	defb 031h,021h,007h,00ch,00fh,01ch,01fh,01fh,01bh,00eh,00eh,007h,008h,00dh,00dh,005h	; 9286  1!..............
	defb 005h,005h,0e0h,0f0h,038h,03bh,01fh,00fh,01fh,01fh,01fh,01fh,00dh,02dh,037h,071h	; 9296  ....8........-7q
	defb 021h,001h,000h,000h,060h,0f3h,0ffh,0ffh,08fh,097h,01fh,01dh,06dh,06fh,035h,001h	; 92a6  !...`.......mo5.
	defb 001h,000h,03dh,01dh,00fh,002h,003h,004h,007h,004h,007h,00fh,00fh,00dh,004h,086h	; 92b6  ..=.............
	defb 04bh,031h,0c0h,01eh,003h,000h,083h,010h,013h,013h,005h,01fh,002h,00fh,083h,007h	; 92c6  K1..............
	defb 003h,001h,003h,0c0h,083h,0c4h,0f4h,0f4h,004h,0fch,086h,03ch,038h,038h,030h,0e0h	; 92d6  ...........<880.
	defb 0c0h,000h,007h,0efh,0f0h,0efh,007h,00fh,01fh,03fh,03fh,03fh,03eh,01ch,01ch,00ch	; 92e6  .........???>...
	defb 006h,002h,001h,000h,000h,0dfh,0e0h,0dfh,00fh,01fh,07fh,0ffh,0ffh,0fch,0f8h,078h	; 92f6  ...............x
	defb 01ch,006h,001h,03dh,002h,007h,018h,03fh,03fh,03fh,0ffh,080h,0ffh,03fh,03fh,03fh	; 9306  ...=...???...???
	defb 03fh,03fh,000h,005h,005h,005h,005h,002h,007h,018h,03fh,03fh,03fh,0ffh,080h,0ffh	; 9316  ??........???...
	defb 03fh,03fh,000h,000h,001h,003h,00bh,035h,076h,077h,06ch,01bh,03bh,03bh,01dh,02eh	; 9326  ??.....5vwl.....
	defb 033h,018h,000h,018h,024h,024h,032h,012h,00fh,001h,003h,007h,00eh,00eh,01ch,01ch	; 9336  3...$$2.........
	defb 018h,018h,010h,006h,009h,009h,009h,009h,007h,001h,001h,003h,003h,007h,007h,007h	; 9346  ................
	defb 003h,003h,001h,060h,01eh,081h,07ch,006h,07ah,081h,07ch,004h,07fh,085h,03fh,010h	; 9356  ...`..|.z.|...?.
	defb 00fh,000h,07ch,006h,07ah,004h,0fah,093h,0f6h,0ech,018h,0f0h,000h,000h,080h,080h	; 9366  ..|.z...........
	defb 0c0h,0c0h,0a0h,0a0h,0d0h,06ch,073h,03ch,03fh,01fh,007h,007h,000h,08ch,081h,0c1h	; 9376  .....ls<?.......
	defb 0c2h,0c5h,0dbh,0c6h,0deh,0dch,0d0h,0c0h,0c0h,000h,003h,010h,002h,018h,088h,014h	; 9386  ................
	defb 00ch,00ah,00dh,006h,007h,003h,001h,007h,000h,08bh,008h,088h,088h,098h,0a8h,098h	; 9396  ................
	defb 0b0h,0b0h,0a0h,080h,080h,000h,006h,003h,007h,00fh,00eh,00eh,01eh,03eh,03fh,00fh	; 93a6  .............>?.
	defb 00fh,01fh,005h,005h,005h,005h,005h,000h,000h,000h,003h,007h,00fh,00eh,00eh,01eh	; 93b6  ................
	defb 03fh,00fh,00fh,01fh,005h,00dh,071h,003h,003h,003h,003h,001h,007h,00fh,0feh,04dh	; 93c6  ?.....q........M
	defb 02dh,01eh,00fh,00fh,007h,007h,003h,018h,019h,01fh,019h,001h,007h,00fh,0feh,04dh	; 93d6  -..............M
	defb 02dh,01eh,00fh,00fh,007h,007h,003h,006h,01dh,03dh,07dh,0fdh,0feh,085h,07bh,07bh	; 93e6  -........=}...{{
	defb 085h,0feh,0fdh,07dh,03dh,01dh,006h,007h,01fh,007h,05bh,05dh,0edh,0f2h,0fdh,0fdh	; 93f6  ...}=.....[]....
	defb 0f2h,0edh,05dh,05bh,007h,01fh,007h,040h,01eh,0a9h,061h,063h,07fh,063h,027h,00ah	; 9406  ..][...@..ac.c'.
	defb 00ah,012h,011h,010h,010h,008h,008h,006h,001h,000h,0c3h,0e3h,0ffh,0e3h,0f2h,028h	; 9416  ...............(
	defb 028h,0a4h,044h,004h,004h,008h,008h,030h,0c0h,000h,061h,063h,07fh,063h,027h,00ah	; 9426  (.D....0..ac.c'.
	defb 012h,012h,021h,003h,020h,002h,010h,09ah,00ch,003h,0c3h,0e3h,0ffh,0e3h,0f2h,028h	; 9436  ..!. ..........(
	defb 024h,0a4h,04ah,00ah,002h,00ah,014h,004h,018h,0e0h,010h,014h,014h,097h,09ch,0dfh	; 9446  $.J.............
	defb 07bh,032h,006h,010h,08ah,008h,007h,010h,050h,050h,0d2h,072h,0f6h,0bch,098h,006h	; 9456  {2......PP.r....
	defb 010h,0b0h,020h,0c0h,004h,014h,014h,097h,09ch,0dfh,07bh,032h,014h,012h,015h,015h	; 9466  .. .......{2....
	defb 014h,012h,008h,007h,040h,050h,050h,0d2h,072h,0f6h,0bch,098h,050h,090h,010h,050h	; 9476  ....@PP.r...P..P
	defb 010h,090h,020h,0c0h,000h,000h,007h,01fh,03ch,07bh,0f7h,097h,097h,0f3h,078h,03ch	; 9486  .. .....<{....x<
	defb 01fh,007h,004h,000h,0dch,0e0h,0f8h,03ch,09eh,0cfh,0c9h,0c9h,08fh,01eh,03ch,0f8h	; 9496  .......<......<.
	defb 0e0h,000h,000h,00fh,00fh,00dh,00dh,00ch,00dh,00ch,00dh,00ch,00dh,00ch,00dh,00ch	; 94a6  ................
	defb 00ch,00fh,00fh,0f0h,0f0h,030h,030h,0b0h,030h,0b0h,030h,0b0h,030h,0b0h,030h,0b0h	; 94b6  .....00.0.0.0.0.
	defb 0b0h,0f0h,0f0h,000h,000h,001h,003h,007h,00eh,01ch,038h,073h,0e2h,0ceh,0c8h,069h	; 94c6  ..........8s...i
	defb 033h,01fh,00eh,070h,0f8h,0cch,086h,03bh,023h,0e7h,08eh,09ch,038h,070h,0e0h,0c0h	; 94d6  3..p....#...8p..
	defb 080h,000h,000h,00eh,01fh,033h,061h,0dch,0c4h,0e7h,071h,039h,01ch,00eh,007h,003h	; 94e6  .....3a...q9....
	defb 001h,004h,000h,0adh,080h,0c0h,0e0h,070h,038h,01ch,0ceh,047h,073h,013h,096h,0cch	; 94f6  .......p8..Gs...
	defb 0f8h,070h,000h,001h,03ah,02eh,026h,013h,03eh,07dh,045h,03eh,01bh,033h,027h,03bh	; 9506  .p..:.&.>}E>.3'.
	defb 001h,000h,000h,080h,0dch,0e4h,0c8h,0d8h,07ch,0a2h,0beh,07ch,0c8h,064h,074h,05ch	; 9516  ........|..|.dt\
	defb 080h,003h,000h,08bh,060h,051h,029h,015h,00fh,01ch,02ch,05eh,05eh,03ch,024h,004h	; 9526  ....`Q)...,^^<$.
	defb 000h,0ach,003h,005h,08ah,094h,0a8h,0f0h,03ch,05eh,0bfh,0bfh,0ffh,07eh,03ch,03ch	; 9536  ........<^...~<<
	defb 066h,000h,0c0h,0a0h,051h,029h,015h,00fh,03ch,05eh,0bfh,0bfh,0ffh,07eh,03ch,03ch	; 9546  f...Q)..<^...~<<
	defb 066h,000h,000h,006h,08ah,094h,0a8h,0f0h,038h,02ch,05eh,05eh,03eh,024h,003h,000h	; 9556  f.......8,^^>$..
	defb 0a0h,003h,013h,03bh,07ch,031h,017h,0e7h,0efh,0efh,0e7h,017h,031h,07ch,03bh,013h	; 9566  ....|1......1|..
	defb 003h,0c0h,0c8h,0dch,03eh,08ch,0e8h,0e7h,0f7h,0f7h,0e7h,0e8h,08ch,03eh,0dch,0c8h	; 9576  ....>........>..
	defb 0c0h,000h	; 9586

; ======================================================================
; CODIGO 0x9588..0x95b1  (41 bytes)
; ======================================================================


L_9588:
	ld de,095b1h		;9588   ; los sprites del jefe, iguales en las cinco fases
	ld hl,01d80h		;958b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | a los patrones de sprite de 0x1D80
	ld bc,00401h		;958e   ; cuatro dibujos
	call sube_patrones_de_sprite		;9591
L_9594:
	ld a,(0e076h)		;9594   ; y los de esta fase
	and 00fh		;9597   ; sin la decena
	dec a			;9599   ; la tabla arranca en la fase 1
	ld hl,09631h		;959a   ; los sprites propios de cada jefe
	call palabra_de_tabla		;959d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,01e80h		;95a0   ; detras de los comunes
	ld bc,00201h		;95a3   ; dos dibujos
	call sube_patrones_de_sprite		;95a6
	ld hl,01f00h		;95a9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | con un bloque suelto detras
	ld c,000h		;95ac
	jp sube_bloque_a_hl		;95ae

; ----------------------------------------------------------------------
; DATOS sprites_del_jefe: Los que 0x9588 sube a 0x1D80 en todas las fases
;   0x95b1..0x9631  (128 bytes)
DATA_sprites_del_jefe:
	defb 000h,000h,000h,002h,000h,000h,000h,000h,004h,000h,040h,000h,002h,010h,000h,00bh	; 95b1  ..........@.....
	defb 000h,000h,002h,000h,041h,000h,001h,021h,081h,045h,031h,039h,019h,003h,007h,0ffh	; 95c1  ....A..!.E19....
	defb 00bh,000h,010h,002h,000h,040h,000h,004h,000h,000h,000h,000h,002h,000h,000h,000h	; 95d1  .....@..........
	defb 0ffh,007h,003h,019h,039h,031h,045h,081h,021h,001h,000h,041h,000h,002h,000h,000h	; 95e1  ....91E.!..A....
	defb 000h,000h,004h,000h,000h,004h,002h,001h,000h,008h,044h,000h,003h,030h,007h,0ffh	; 95f1  ..........D..0..
	defb 001h,001h,005h,001h,081h,043h,00bh,00bh,0c3h,0e3h,067h,00fh,017h,03fh,0ffh,0ffh	; 9601  .....C....g..?..
	defb 0ffh,007h,020h,003h,000h,000h,004h,008h,001h,002h,024h,000h,000h,000h,000h,000h	; 9611  .. .......$.....
	defb 0ffh,0ffh,03fh,017h,00fh,067h,0e3h,0c3h,00bh,00bh,023h,041h,005h,005h,021h,001h	; 9621  ..?..g....#A..!.

; ----------------------------------------------------------------------
; DATOS tabla_de_sprites_del_jefe: Cinco punteros, uno por fase, que 0x965A
;   del cartucho usa para el bloque de 0x1E80 (con sus punteros recolocados)
;   0x9631..0x963b  (10 bytes)
DATA_tabla_de_sprites_del_jefe:
	defb 03bh,096h,09dh,096h,02dh,097h,0adh,097h,00fh,098h	; 9631  ....-.....

; ----------------------------------------------------------------------
; DATOS sprites_del_jefe_por_fase: Y sus datos
;   0x963b..0x988a  (591 bytes)
DATA_sprites_del_jefe_por_fase:
	defb 0c0h,0c8h,0c8h,0c8h,0cch,0cch,0aeh,0afh,0b7h,0b7h,0b6h,0b4h,0d4h,0d4h,0cfh,080h	; 963b  ................
	defb 001h,001h,003h,003h,023h,037h,037h,037h,0f7h,0f7h,077h,0f7h,0fbh,038h,0f3h,007h	; 964b  ....#777..w..8..
	defb 00fh,00ch,006h,007h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 965b  ................
	defb 0ffh,0ffh,07fh,037h,09bh,0ech,03fh,00fh,003h,007h,009h,013h,026h,004h,00ch,008h	; 966b  ...7..?.....&...
	defb 086h,000h,003h,00fh,01fh,03fh,03fh,003h,07fh,097h,05fh,03fh,02fh,013h,00ch,003h	; 967b  .....??..._?/...
	defb 000h,000h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh,0fah,0fah,0f4h,0c4h,008h,030h,0c0h	; 968b  ..............0.
	defb 000h,000h,000h,020h,010h,018h,00ch,00eh,007h,01bh,03dh,07eh,05fh,05fh,04fh,023h	; 969b  ... ......=~__O#
	defb 01eh,003h,080h,047h,028h,017h,02ch,0b3h,07fh,0b0h,0e7h,0cch,05bh,0b7h,0afh,06bh	; 96ab  ...G(.,.....[..k
	defb 0abh,0a9h,007h,005h,006h,006h,006h,006h,006h,006h,002h,002h,000h,000h,000h,000h	; 96bb  ................
	defb 000h,000h,0b4h,0d3h,0d8h,0ech,0efh,077h,0f7h,0b8h,0dfh,0cfh,0c7h,0c4h,0c6h,0c2h	; 96cb  .......w........
	defb 040h,040h,005h,000h,086h,003h,006h,005h,005h,006h,003h,00ah,000h,086h,0c0h,060h	; 96db  @@.............`
	defb 0a0h,0a0h,060h,0c0h,008h,000h,08ah,001h,007h,009h,009h,01fh,01fh,009h,009h,007h	; 96eb  ..`.............
	defb 001h,006h,000h,08ah,080h,0e0h,090h,090h,0f8h,0f8h,090h,090h,0e0h,080h,003h,000h	; 96fb  ................
	defb 0a0h,003h,00fh,01fh,039h,071h,061h,0e1h,0ffh,0ffh,0e1h,061h,071h,039h,01fh,00fh	; 970b  ....9qa....aq9..
	defb 003h,0c0h,0f0h,0f8h,09ch,08eh,086h,087h,0ffh,0ffh,087h,086h,08eh,09ch,0f8h,0f0h	; 971b  ................
	defb 0c0h,000h,070h,02eh,011h,00eh,007h,002h,001h,001h,001h,001h,001h,000h,000h,003h	; 972b  ..p.............
	defb 003h,007h,000h,000h,0dfh,0b9h,071h,0f9h,0edh,0e7h,0e3h,0e1h,0f3h,0f6h,0fch,078h	; 973b  ......q........x
	defb 0bch,09ch,007h,00fh,00eh,01ch,01ch,039h,032h,065h,059h,0e0h,080h,000h,000h,000h	; 974b  .......92eY.....
	defb 000h,000h,01eh,01eh,03eh,05fh,0afh,06fh,0efh,0e7h,0e7h,0c3h,0c3h,0c3h,0c1h,041h	; 975b  ....>_.o.......A
	defb 041h,040h,08ch,019h,03fh,075h,0edh,0ddh,05fh,013h,030h,070h,078h,067h,023h,004h	; 976b  A@..?u.._.0pxg#.
	defb 000h,08ch,098h,0fch,0aeh,0b7h,0bbh,0fah,0c8h,02ch,0ceh,01eh,0e6h,0c4h,004h,000h	; 977b  .........,......
	defb 0a0h,018h,038h,078h,0b8h,01dh,01fh,00dh,01dh,01dh,01fh,013h,030h,070h,078h,067h	; 978b  ..8x........0pxg
	defb 023h,018h,01ch,01eh,01dh,0b8h,0f8h,0b0h,0b8h,0b8h,0f8h,0c8h,02ch,0ceh,01eh,0e6h	; 979b  #...........,...
	defb 0c4h,000h,000h,003h,00ch,033h,02eh,02dh,02eh,017h,00bh,005h,002h,001h,002h,005h	; 97ab  .....3.-........
	defb 009h,01eh,007h,0dah,0dah,0cdh,007h,0f8h,007h,0e6h,0f6h,0f2h,0fah,07ah,0bbh,058h	; 97bb  .............z.X
	defb 0aeh,0d5h,001h,000h,01fh,011h,017h,017h,017h,017h,017h,017h,01bh,00dh,007h,003h	; 97cb  ................
	defb 001h,000h,06ah,0b5h,06bh,057h,017h,02bh,035h,072h,0f1h,051h,099h,08ch,0c7h,0e2h	; 97db  ..j.kW.+5r.Q....
	defb 0c2h,081h,0a0h,075h,0b7h,0b9h,0b7h,059h,02eh,01dh,06ah,0f5h,00bh,064h,0aah,0adh	; 97eb  ...u...Y..j..d..
	defb 052h,039h,011h,0aeh,0edh,09dh,0edh,09ah,074h,0b8h,056h,02fh,010h,026h,055h,0b5h	; 97fb  R9......t.V/.&U.
	defb 04ah,09ch,088h,000h,000h,000h,007h,00eh,076h,056h,056h,056h,055h,05eh,033h,00dh	; 980b  J.......vVVVU^3.
	defb 000h,007h,00fh,017h,000h,07fh,0cch,0cch,0cch,0cch,0cch,0bbh,0ddh,0eeh,060h,09bh	; 981b  ..............`.
	defb 075h,06bh,097h,0dfh,017h,009h,007h,030h,078h,058h,078h,05ah,05bh,059h,059h,079h	; 982b  uk.....0xXxZ[YYy
	defb 078h,078h,078h,030h,0dfh,091h,057h,0ebh,0f5h,0fbh,0f8h,07dh,07bh,0bah,0dbh,0cah	; 983b  xxx0..W....}{...
	defb 0e2h,033h,00bh,001h,007h,000h,002h,001h,00eh,000h,002h,080h,00ch,000h,086h,001h	; 984b  .3..............
	defb 002h,005h,005h,002h,001h,00ah,000h,086h,080h,040h,0a0h,0a0h,040h,080h,007h,000h	; 985b  .........@..@...
	defb 08ch,001h,009h,01fh,00ch,009h,03bh,03bh,009h,00ch,01fh,009h,001h,004h,000h,08eh	; 986b  ................
	defb 080h,090h,0f8h,030h,090h,0dch,0dch,090h,030h,0f8h,090h,080h,000h,000h,000h	; 987b  ...0....0......

; ======================================================================
; CODIGO 0x988a..0x98d4  (74 bytes)
; ======================================================================


sube_los_patrones_del_decorado:
	ld de,098f2h		;988a   ; los patrones de la nave y del decorado comun
	ld hl,021e0h		;988d   ; DISCO: cambia en sube_los_patrones_del_decorado; en el cartucho, `ld hl,021e0h / call sube_tal_cual / ld de,09be7h`
	call sube_tal_cual		;9890
	ld de,09b27h		;9893   ; con su tramo espejado
	ld hl,02498h		;9896
	call sube_espejado		;9899
	ld de,09b77h		;989c
	ld hl,024e8h		;989f
	call sube_tal_cual		;98a2   ; el resto
	ld de,09bcch		;98a5
	ld hl,025a8h		;98a8
	call sube_espejado		;98ab   ; y su espejo
sube_los_patrones_de_la_fase:
	ld a,(0e076h)		;98ae   ; la fase, sin la vuelta
	and 00fh		;98b1   ; sin la decena
	dec a			;98b3   ; la tabla arranca en la fase 1
	ld hl,098d4h		;98b4   ; la tabla de patrones
	call palabra_de_tabla		;98b7
	ld hl,02600h		;98ba   ; a la casilla 0xC0
	call sube_tal_cual		;98bd
	ld a,(0e076h)		;98c0   ; otra vez la fase
	and 00fh		;98c3
	dec a			;98c5
	ld hl,098deh		;98c6   ; y la pareja, que va ESPEJADA
	call palabra_de_tabla_de_cuatro		;98c9
	inc hl			;98cc   ; el segundo puntero del par: el destino
	ld a,(hl)			;98cd   ; el byte bajo
	inc hl			;98ce
	ld h,(hl)			;98cf   ; y el alto
	ld l,a			;98d0
	jp sube_espejado		;98d1

; ----------------------------------------------------------------------
; DATOS tabla_de_patrones_por_fase: Cinco punteros: el bloque de casillas que
;   cada fase sube a 0x2600 (con sus punteros recolocados)
;   0x98d4..0x98de  (10 bytes)
DATA_tabla_de_patrones_por_fase:
	defb 01bh,09ch,085h,09ch,003h,09dh,089h,09dh,0a1h,09dh	; 98d4  ..........

; ----------------------------------------------------------------------
; DATOS tabla_de_patrones_espejados: Cinco parejas (guion, destino) que
;   sube_los_patrones_de_la_fase lee con entradas de CUATRO bytes, y van
;   espejadas (las del cartucho, 0x999E, con sus punteros recolocados)
;   0x98de..0x98f2  (20 bytes)
DATA_tabla_de_patrones_espejados:
	defb 067h,09ch,070h,026h,002h,09dh,080h,026h,080h,09dh,098h,026h,097h,09dh,028h,026h	; 98de  g.p&...&...&..(&
	defb 046h,09eh,018h,027h	; 98ee

; ----------------------------------------------------------------------
; DATOS patrones_del_decorado: Las casillas del escenario, comprimidas. Las de
;   la 0x3C a la 0xBF son iguales en las cinco fases; de la 0xC0 arriba, cada
;   fase sube las suyas
;   0x98f2..0x9e6f  (1405 bytes)
DATA_patrones_del_decorado:
	defb 083h,000h,03fh,060h,005h,040h,089h,000h,0feh,003h,081h,001h,081h,001h,081h,055h	; 98f2  ..?`.@.........U
	defb 005h,040h,08ah,060h,03fh,055h,081h,001h,081h,001h,081h,003h,0feh,003h,000h,005h	; 9902  .@.`?U..........
	defb 001h,002h,000h,086h,0feh,0c0h,0ffh,000h,091h,0f7h,005h,001h,085h,07fh,03fh,00fh	; 9912  ..............?.
	defb 0e7h,0ffh,004h,0e7h,002h,0feh,002h,000h,0cfh,0feh,0c0h,0ffh,0ffh,000h,091h,0f7h	; 9922  ................
	defb 0e7h,0ffh,0c3h,0bdh,018h,0feh,0feh,000h,000h,001h,007h,00fh,01fh,01fh,03fh,000h	; 9932  ..............?.
	defb 000h,0e0h,0f8h,0fch,0feh,0feh,0ffh,037h,03bh,01eh,007h,001h,039h,07fh,03fh,0fdh	; 9942  .......7....9.?.
	defb 0fbh,0deh,0f8h,0e0h,0e0h,0c0h,0c0h,000h,000h,001h,003h,007h,007h,00fh,00fh,000h	; 9952  ................
	defb 000h,0e0h,0f0h,0f8h,0f8h,0fch,0fch,00bh,00dh,00fh,003h,001h,007h,00fh,007h,0f4h	; 9962  ................
	defb 0ach,0fch,0f0h,0e0h,0e0h,0c0h,0c0h,000h,004h,001h,09bh,00dh,00eh,007h,0a8h,0a8h	; 9972  ................
	defb 0aah,0aah,0abh,0abh,0ffh,07fh,007h,003h,003h,001h,03eh,0ffh,0ffh,07fh,0bfh,0dfh	; 9982  ..........>.....
	defb 0deh,0feh,0feh,0fch,0fch,0f8h,003h,000h,002h,001h,08bh,000h,003h,003h,000h,000h	; 9992  ................
	defb 0a8h,0aah,0abh,02bh,0c9h,0d7h,003h,003h,08ah,001h,000h,03fh,07fh,03fh,004h,00eh	; 99a2  ...+.......?.?..
	defb 003h,002h,002h,003h,001h,003h,000h,087h,080h,040h,020h,010h,008h,003h,007h,003h	; 99b2  .........@ .....
	defb 00fh,093h,007h,003h,03fh,09ch,0feh,042h,042h,084h,0feh,09ch,0feh,07fh,0feh,0fch	; 99c2  ....?..BB.......
	defb 078h,07bh,077h,02fh,01fh,004h,000h,084h,080h,0e0h,0f0h,0d0h,003h,01fh,002h,00fh	; 99d2  x{w/............
	defb 0aah,007h,001h,07fh,0e8h,0e9h,0fbh,0f7h,0efh,0f7h,0e3h,000h,000h,001h,001h,003h	; 99e2  ................
	defb 003h,007h,07fh,01fh,000h,080h,080h,0c0h,0c0h,0e0h,0feh,0f8h,007h,007h,00fh,00eh	; 99f2  ................
	defb 00ch,018h,010h,000h,0e0h,0e0h,0f0h,070h,030h,018h,008h,00ah,000h,087h,03ch,066h	; 9a02  .......p0.....<f
	defb 03ch,07eh,0ffh,0ffh,07eh,003h,000h,090h,0bfh,0ffh,0ffh,0bfh,000h,000h,03ch,000h	; 9a12  <~..~.........<.
	defb 081h,0f0h,0ffh,07eh,000h,000h,010h,033h,003h,012h,081h,03bh,003h,000h,081h,0deh	; 9a22  ...~...3........
	defb 003h,052h,089h,0deh,000h,000h,078h,043h,07ah,00ah,00ah,07bh,005h,000h,084h,001h	; 9a32  .R....xCz..{....
	defb 003h,003h,007h,004h,000h,089h,0c0h,0f0h,0d8h,0ech,007h,007h,003h,003h,001h,003h	; 9a42  ................
	defb 000h,085h,0fch,0e8h,09ch,0fch,098h,006h,000h,002h,001h,090h,006h,00fh,00fh,000h	; 9a52  ................
	defb 000h,0c0h,0d8h,0fch,0fch,0feh,0f3h,00fh,00fh,005h,006h,003h,003h,000h,0b8h,0dah	; 9a62  ................
	defb 0e5h,0f1h,0e2h,086h,0fch,030h,000h,001h,003h,027h,06fh,0efh,0ffh,0fbh,0fdh,080h	; 9a72  .....0...'o.....
	defb 0c0h,0e4h,0f6h,0f7h,0ffh,0dfh,0bfh,000h,001h,003h,007h,00fh,00fh,03fh,07fh,000h	; 9a82  .............?..
	defb 080h,0c0h,0e0h,0f0h,0f0h,0fch,0feh,07fh,07fh,03fh,03fh,07fh,07fh,03fh,00fh,0feh	; 9a92  .........??..?..
	defb 0feh,0fch,0fch,0feh,0feh,0fch,0f0h,008h,0ffh,002h,000h,006h,0ffh,088h,027h,007h	; 9aa2  ..............'.
	defb 08fh,007h,027h,0dfh,057h,08fh,00ch,0ffh,090h,0d0h,080h,080h,0d0h,0e0h,0e0h,0f0h	; 9ab2  ..'.W...........
	defb 0f8h,0fch,0fch,0feh,0ffh,0ffh,0feh,0fch,0f0h,003h,0e0h,095h,0f0h,018h,0e7h,081h	; 9ac2  ................
	defb 000h,03ch,024h,024h,03ch,03ch,024h,024h,03ch,03ch,07eh,03ch,001h,07fh,03fh,01fh	; 9ad2  .<$$<<$$<<~<..?.
	defb 01fh,003h,00fh,08ah,007h,003h,001h,001h,077h,077h,035h,035h,015h,00fh,003h,007h	; 9ae2  ........ww55....
	defb 096h,003h,001h,001h,000h,032h,047h,067h,077h,037h,017h,007h,000h,07eh,09eh,0c6h	; 9af2  .....2Ggw7...~..
	defb 0e2h,0ech,0eeh,0ech,003h,0feh,0dfh,004h,0dbh,084h,0c1h,01eh,0ffh,0dfh,004h,0dbh	; 9b02  ................
	defb 092h,0c1h,01eh,00fh,01eh,03ch,018h,007h,00eh,006h,000h,078h,03ch,01eh,00ch,070h	; 9b12  .....<.....x<..p
	defb 070h,060h,001h,008h,0e7h,004h,01fh,002h,03fh,08dh,07fh,0ffh,001h,007h,00fh,01fh	; 9b22  p`......?.......
	defb 03fh,07fh,0ffh,0ffh,000h,001h,003h,003h,007h,002h,00fh,089h,0dfh,08fh,0c7h,0e3h	; 9b32  ?...............
	defb 0f1h,0f8h,0fch,0f8h,0f0h,003h,0f8h,094h,0fch,0feh,0feh,0ffh,0fch,0f8h,0f0h,0f0h	; 9b42  ................
	defb 0e0h,0c0h,080h,000h,07fh,03fh,03fh,01fh,01fh,007h,003h,0efh,003h,0edh,085h,080h	; 9b52  .....??.........
	defb 0c0h,0f0h,0f8h,0feh,003h,0edh,085h,07fh,03fh,00fh,007h,001h,003h,0edh,085h,07fh	; 9b62  ........?.......
	defb 03fh,00fh,007h,001h,000h,090h,0dfh,0ebh,0f1h,0feh,0feh,003h,080h,0e0h,0fbh,0f7h	; 9b72  ?...............
	defb 08fh,07fh,07fh,03fh,01fh,03fh,006h,0ffh,082h,083h,078h,005h,0ffh,088h,0f8h,0c0h	; 9b82  ...?.?....x.....
	defb 000h,000h,080h,0e0h,0f8h,0feh,003h,0ffh,083h,020h,08dh,0f7h,005h,0ffh,095h,0aah	; 9b92  ......... ......
	defb 055h,0ffh,0ffh,0aah,055h,0ffh,0ffh,0bbh,0ddh,0bbh,0ddh,0bbh,0ddh,0bbh,0ddh,018h	; 9ba2  U...U...........
	defb 066h,07eh,03ch,03ch,006h,018h,002h,03ch,083h,07eh,066h,018h,003h,0ffh,002h,000h	; 9bb2  f~<<...<.~f.....
	defb 006h,0ffh,002h,000h,006h,0e7h,002h,000h,003h,0ffh,003h,0e7h,085h,0f3h,0f9h,0fch	; 9bc2  ................
	defb 0feh,0ffh,003h,0e7h,002h,007h,003h,0e7h,085h,09fh,0cfh,0e7h,0f0h,0f8h,009h,0ffh	; 9bd2  ................
	defb 08fh,07fh,03fh,09fh,0cfh,0e7h,0f3h,0f9h,0fch,0feh,0ffh,0e7h,0e7h,0e3h,0f0h,0f8h	; 9be2  ..?.............
	defb 006h,0ffh,0a5h,0f8h,0f0h,0e3h,0e7h,0e7h,0ffh,07fh,09fh,0efh,0f7h,0d7h,0f7h,0fbh	; 9bf2  ................
	defb 0ffh,0f8h,0e0h,0c0h,080h,080h,0c0h,0e0h,0c0h,0c0h,0e0h,0f0h,0e0h,0e0h,0f8h,0ffh	; 9c02  ................
	defb 040h,0e0h,03fh,07fh,07fh,0c0h,035h,035h,000h,081h,07fh,003h,07bh,08ch,0fbh,0f7h	; 9c12  @.?...55....{...
	defb 0f7h,0efh,0deh,0deh,0eeh,06eh,07fh,077h,0b7h,0fbh,003h,0ffh,085h,0dfh,08fh,00eh	; 9c22  .....n.w........
	defb 008h,000h,003h,0ffh,085h,03fh,03dh,018h,008h,000h,005h,0ffh,085h,0f8h,0c0h,000h	; 9c32  .....?=.........
	defb 0e0h,0f8h,006h,0ffh,0a0h,00fh,02fh,027h,017h,013h,009h,004h,000h,0f0h,0f0h,0e0h	; 9c42  ....../'........
	defb 0e0h,03bh,076h,0f5h,0eeh,0ffh,0dfh,0dfh,0bfh,0b7h,077h,075h,0e5h,077h,077h,07bh	; 9c52  ..v.......wu.ww{
	defb 07bh,07fh,0bfh,0bfh,0bbh,083h,079h,000h,000h,005h,0ffh,084h,0cdh,00bh,007h,000h	; 9c62  {.....y.........
	defb 004h,0ffh,003h,000h,085h,00fh,03fh,07fh,077h,048h,003h,080h,002h,0c0h,083h,0e0h	; 9c72  ......?.wH......
	defb 01fh,01fh,000h,097h,03fh,09fh,01fh,08fh,02fh,02fh,04fh,097h,027h,087h,027h,057h	; 9c82  ....?...//O.'.'W
	defb 087h,027h,057h,087h,067h,087h,0a7h,04fh,08fh,01fh,03fh,003h,0ffh,0a4h,0feh,0fdh	; 9c92  .'W.g..O..?.....
	defb 0f9h,0f6h,0f2h,0edh,0f8h,0f7h,0ceh,095h,0abh,0afh,052h,06dh,0cdh,0d6h,0ddh,0cbh	; 9ca2  ..........Rm....
	defb 0cch,09bh,0aeh,0b3h,02bh,05dh,02fh,055h,03fh,06bh,037h,04dh,075h,02dh,03bh,012h	; 9cb2  ....+]/U?k7Mu-..
	defb 00dh,002h,007h,000h,0bbh,080h,0f8h,0ffh,0cbh,0d9h,0cbh,0deh,0f7h,0adh,035h,0eeh	; 9cc2  ..............5.
	defb 0ffh,007h,053h,091h,0b7h,05fh,0abh,0d7h,0ffh,05dh,0bfh,057h,0bfh,06bh,0bfh,0d7h	; 9cd2  ..S.._...].W.k..
	defb 0bbh,06bh,0d5h,06fh,0bah,055h,000h,000h,0cbh,055h,0e7h,09bh,0f5h,0ffh,07eh,0aeh	; 9ce2  .k.o.U...U....~.
	defb 0c0h,070h,018h,038h,0b8h,0f0h,0d0h,000h,003h,00eh,018h,01ch,01dh,00fh,00bh,000h	; 9cf2  .p.8............
	defb 000h,002h,001h,086h,003h,002h,006h,00ch,00dh,019h,003h,000h,0b5h,001h,003h,007h	; 9d02  ................
	defb 00eh,01dh,05ch,05ch,06dh,068h,07ah,066h,06eh,066h,074h,076h,06eh,06eh,0edh,0edh	; 9d12  ..\\mhzfnftvnn..
	defb 0ddh,09dh,09dh,099h,0bbh,093h,037h,007h,000h,000h,01dh,03dh,03bh,01bh,007h,0c0h	; 9d22  ......7....=....
	defb 0f8h,0ffh,080h,0c0h,040h,060h,0b0h,098h,0c8h,0cch,0dfh,0dfh,0cfh,0cfh,06fh,065h	; 9d32  ....@`........oe
	defb 04eh,096h,004h,000h,084h,080h,0c0h,0f0h,0b8h,008h,000h,008h,018h,08bh,000h,078h	; 9d42  N..............x
	defb 09ch,016h,013h,049h,04ch,056h,0b6h,0b7h,0b3h,003h,0bbh,092h,099h,0cch,017h,016h	; 9d52  ...ILV..........
	defb 013h,011h,031h,030h,030h,000h,0dch,073h,019h,098h,09ch,0f0h,00fh,01fh,008h,018h	; 9d62  ..100..s........
	defb 081h,05ah,006h,0dbh,081h,018h,003h,0ffh,085h,003h,001h,0fch,0feh,0ffh,003h,0ffh	; 9d72  .Z..............
	defb 085h,0c0h,01fh,030h,01fh,040h,000h,008h,018h,008h,0fch,081h,05ah,006h,0dbh,083h	; 9d82  ...0.@......Z...
	defb 018h,0fah,0f3h,006h,0e7h,088h,03fh,0dfh,0cfh,0f7h,0f3h,0fdh,0fch,0feh,000h,081h	; 9d92  ......?.........
	defb 0feh,007h,0fch,00bh,0ffh,082h,0feh,0fch,007h,0f8h,004h,0ffh,094h,0f0h,0c0h,012h	; 9da2  ................
	defb 016h,01eh,03eh,07eh,0feh,0e1h,0e0h,0e0h,0e8h,0e8h,04ch,044h,007h,0e0h,0e0h,0e9h	; 9db2  ..>~......LD....
	defb 0edh,004h,0efh,082h,000h,0ffh,006h,000h,004h,008h,004h,000h,082h,0f0h,030h,006h	; 9dc2  ..............0.
	defb 000h,081h,040h,007h,0e0h,005h,000h,083h,080h,0c0h,0e0h,008h,018h,006h,000h,08fh	; 9dd2  ..@.............
	defb 0ffh,000h,0f0h,080h,000h,002h,002h,006h,004h,0e0h,0eeh,0e8h,0e3h,0f7h,0f7h,003h	; 9de2  ................
	defb 0fbh,08eh,07bh,0f9h,0fdh,0f9h,0fbh,0fbh,0e3h,0cbh,0d3h,0bdh,07dh,07dh,0fbh,0fbh	; 9df2  ..{.........}}..
	defb 003h,0f7h,084h,077h,00fh,00fh,006h,003h,000h,002h,0ffh,099h,0d3h,0cfh,0d5h,0d9h	; 9e02  ...w............
	defb 0ffh,000h,000h,07eh,042h,07eh,042h,07eh,042h,07eh,042h,07eh,042h,07eh,000h,07ch	; 9e12  ...~B~B~B~B~B~.|
	defb 0ffh,0ffh,000h,001h,003h,003h,007h,002h,00fh,004h,01fh,002h,03fh,08ch,07fh,0ffh	; 9e22  ............?...
	defb 0fch,0f8h,0f0h,0f0h,0e0h,0c0h,080h,000h,0ffh,0ffh,004h,0feh,002h,0fch,003h,0f8h	; 9e32  ................
	defb 003h,0f0h,002h,0e0h,08fh,03eh,000h,03fh,03fh,021h,03fh,021h,03fh,021h,03fh,021h	; 9e42  .....>.??!?!?!?!
	defb 03fh,021h,03fh,000h,004h,0ffh,005h,07fh,081h,000h,016h,07fh,081h,000h,004h,0f7h	; 9e52  ?!?.............
	defb 002h,0fbh,085h,0fdh,0feh,07fh,07fh,0bfh,003h,0dfh,002h,0efh,000h	; 9e62  .............

; ======================================================================
; CODIGO 0x9e6f..0x9eee  (127 bytes)
; ======================================================================


sube_el_color_del_decorado:
	ld de,09f9ah		;9e6f   ; el color de la nave y del decorado comun
	ld hl,003b0h		;9e72   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call sube_tal_cual		;9e75
	ld de,09fc7h		;9e78
	ld hl,00498h		;9e7b
	call sube_tal_cual		;9e7e

; ----------------------------------------------------------------------
; LA FASE 3 NO TIENE COLOR PROPIO. Sube el mismo bloque que las demas, pero con el bit 7 del registro C puesto, que enciende la permuta de nibbles de 0x46F2: el 12 pasa a 6, el 6 a 12 y el 5 a 9. Con eso, la misma hoja de casillas sale con otra paleta y el cartucho se ahorra un juego entero de color.
; ----------------------------------------------------------------------
sube_el_color_comun:
	ld a,(0e076h)		;9e81   ; la fase 3
	and 00fh		;9e84   ; la fase, sin la decena
	cp 003h		;9e86
	jr z,L_9EA7		;9e88
	ld de,09f0ch		;9e8a   ; las demas suben su color tal cual
	ld hl,001e0h		;9e8d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | a 0x01E0 de la VRAM
	call sube_tal_cual		;9e90
	ld de,09fd6h		;9e93   ; el segundo
	ld hl,004e8h		;9e96
	call sube_tal_cual		;9e99
	ld de,09ff6h		;9e9c   ; y el tercero
	ld hl,005a8h		;9e9f
	call sube_tal_cual		;9ea2
	jr sube_el_color_de_la_fase		;9ea5
L_9EA7:
	ld de,09f0ch		;9ea7   ; la fase 3, con la permuta puesta
	ld hl,001e0h		;9eaa
	ld c,080h		;9ead   ; y la 3 lo sube con el bit 7 de C: la permuta de paleta
	call sube_tres_bancos		;9eaf
	ld de,09fd6h		;9eb2
	ld hl,004e8h		;9eb5
	ld c,081h		;9eb8
	call sube_tres_bancos		;9eba
	ld de,09ff6h		;9ebd
	ld hl,005a8h		;9ec0
	ld c,081h		;9ec3
	call sube_tres_bancos		;9ec5
sube_el_color_de_la_fase:
	ld a,(0e076h)		;9ec8   ; la fase
	and 00fh		;9ecb   ; sin la decena
	dec a			;9ecd   ; la tabla arranca en la fase 1
	ld hl,09eeeh		;9ece   ; la tabla de color
	call palabra_de_tabla		;9ed1
	ld hl,00600h		;9ed4   ; a la casilla 0xC0
	call sube_tal_cual		;9ed7   ; y encima, el suyo
	ld a,(0e076h)		;9eda   ; otra vez la fase
	and 00fh		;9edd
	dec a			;9edf
	ld hl,09ef8h		;9ee0   ; y la pareja, que aqui NO va espejada
	call palabra_de_tabla_de_cuatro		;9ee3
	inc hl			;9ee6   ; se salta el primer puntero
	ld a,(hl)			;9ee7   ; el byte bajo del segundo
	inc hl			;9ee8
	ld h,(hl)			;9ee9   ; y el alto
	ld l,a			;9eea
	jp sube_tal_cual		;9eeb

; ----------------------------------------------------------------------
; DATOS tabla_de_color_por_fase: Cinco punteros, la pareja de la de 0x9994 del
;   cartucho para el color (con sus punteros recolocados)
;   0x9eee..0x9ef8  (10 bytes)
DATA_tabla_de_color_por_fase:
	defb 006h,0a0h,01dh,0a0h,02ch,0a0h,04fh,0a0h,05ah,0a0h	; 9eee  ....,.O.Z.

; ----------------------------------------------------------------------
; DATOS tabla_de_color_extra: Cinco parejas mas para el color, que aqui NO van
;   espejadas (las del cartucho, 0x9FB8, con sus punteros recolocados)
;   0x9ef8..0x9f0c  (20 bytes)
DATA_tabla_de_color_extra:
	defb 010h,0a0h,070h,006h,02bh,0a0h,080h,006h,04ah,0a0h,098h,006h,057h,0a0h,028h,006h	; 9ef8  ..p.+...J...W.(.	DISCO: datos distintos del cartucho (datos tabla_de_color_extra) (desde 0x9EFA, 14 bytes)
	defb 07ah,0a0h,018h,007h	; 9f08

; ----------------------------------------------------------------------
; DATOS color_del_decorado: El color de las mismas casillas. La fase 3 no
;   tiene el suyo: 0x9F67 del cartucho sube el de las demas con el bit 7 de C
;   puesto, que enciende la PERMUTA de 0x46F2 y le cambia la paleta
;   0x9f0c..0xa08b  (383 bytes)
DATA_color_del_decorado:
	defb 020h,0ach,008h,04ch,003h,05ch,082h,0f5h,05ch,003h,041h,004h,04ch,081h,041h,003h	; 9f0c   ..L.\..\.A.L.A.
	defb 01ch,005h,051h,083h,05eh,051h,01ch,003h,05ch,085h,0f5h,05ch,05ch,041h,041h,005h	; 9f1c  ..Q.^Q..\..\\AA.
	defb 051h,083h,0f5h,051h,01ch,003h,07ch,005h,0ach,003h,07ch,009h,0ach,081h,0dch,003h	; 9f2c  Q..Q..|...|.....
	defb 01ch,004h,0ach,003h,0dch,081h,01ch,003h,07ch,005h,0ach,003h,07ch,009h,0ach,081h	; 9f3c  ........|...|...
	defb 0dch,003h,01ch,004h,0ach,003h,0dch,081h,01ch,014h,0fch,004h,01ch,007h,0fch,081h	; 9f4c  ................
	defb 01ch,015h,0fch,013h,01ch,006h,08ch,084h,081h,01ch,08ch,08ch,003h,0f8h,083h,08ch	; 9f5c  ................
	defb 081h,01ch,016h,0fch,082h,0f1h,01ch,003h,0fch,005h,0f1h,020h,0fch,008h,0cch,007h	; 9f6c  ........... ....
	defb 0fch,081h,0f4h,008h,01ch,005h,0f4h,002h,0f1h,048h,0fch,081h,0feh,008h,0fch,005h	; 9f7c  .........H......
	defb 0feh,003h,0fch,006h,01ch,002h,01fh,006h,01ch,002h,01fh,020h,01ch,000h,010h,041h	; 9f8c  ........... ...A
	defb 005h,0c8h,023h,0c1h,084h,0fch,0c4h,0c4h,044h,008h,0fch,003h,0f1h,081h,0c1h,00bh	; 9f9c  ..#.....D.......
	defb 0c9h,00dh,094h,00fh,091h,081h,0c1h,007h,091h,081h,0c1h,007h,091h,081h,041h,004h	; 9fac  ..............A.
	defb 081h,004h,0f1h,004h,081h,003h,0f1h,081h,0c1h,008h,0c5h,018h,0c4h,008h,0c8h,017h	; 9fbc  ................
	defb 0c9h,004h,091h,005h,0c9h,00bh,091h,005h,094h,000h,003h,0c1h,002h,0c9h,081h,091h	; 9fcc  ................
	defb 005h,0c1h,003h,0c9h,009h,0c1h,081h,091h,028h,0c1h,083h,09ch,091h,091h,004h,09ch	; 9fdc  ........(.......
	defb 002h,091h,004h,09ch,002h,091h,081h,09ch,018h,0c5h,038h,0c5h,00bh,0c1h,00dh,0c4h	; 9fec  ..........8.....
	defb 082h,0fch,0c1h,003h,04ch,083h,0c1h,0fch,0f1h,000h,010h,0fch,010h,0f5h,010h,0c1h	; 9ffc  ....L...........
	defb 00ch,0c5h,014h,051h,003h,051h,005h,0c1h,004h,051h,004h,0c1h,00eh,0fch,002h,0c5h	; a00c  ...Q.Q...Q......
	defb 000h,016h,0c2h,036h,0c1h,004h,0f1h,004h,0c2h,018h,021h,004h,0f1h,010h,0fch,000h	; a01c  ...6......!.....
	defb 005h,086h,003h,081h,005h,086h,020h,081h,003h,061h,02ch,096h,012h,098h,002h,091h	; a02c  ...... ..a,.....
	defb 081h,096h,004h,098h,083h,091h,061h,061h,008h,094h,008h,091h,008h,069h,004h,061h	; a03c  ......aa.....i.a
	defb 004h,091h,000h,008h,094h,008h,0c9h,008h,091h,008h,0c5h,008h,0c1h,000h,022h,0e1h	; a04c  ..............".
	defb 00dh,0f1h,081h,0e1h,004h,0feh,005h,0f1h,036h,0feh,003h,0f1h,081h,0e1h,004h,0f1h	; a05c  ........6.......
	defb 081h,0e1h,020h,091h,081h,0c1h,007h,0f4h,002h,0f1h,00ah,0f4h,02ch,0c1h,002h,041h	; a06c  .. .........,..A
	defb 00dh,0f1h,004h,0c1h,005h,0fch,002h,0f1h,014h,0e1h,081h,0f1h,011h,0c1h,000h	; a07c  ...............

; ======================================================================
; CODIGO 0xa08b..0xa2eb  (608 bytes)
; ======================================================================


mira_los_disparos_contra_la_nube:
	call cuantos_disparos		;a08b   ; cuatro disparos con un jugador, seis con dos
	ld de,0e100h		;a08e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call recorre_los_disparos		;a091   ; los del primero
	and a			;a094
	ret nz			;a095
	call es_el_segundo_jugador		;a096   ; y si juegan dos
	jr z,L_A0B6		;a099
	ld de,0e110h		;a09b
	ld b,002h		;a09e
recorre_los_disparos:
	ld a,(de)			;a0a0   ; hueco vacio, se salta
	and a			;a0a1
	ld a,008h		;a0a2
	jr z,L_A0B2		;a0a4
	call cabe_en_horizontal		;a0a6   ; el marco horizontal
	jr nc,L_A0B0		;a0a9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call cabe_en_vertical		;a0ab   ; y el vertical
	jr c,rompe_la_nube		;a0ae
L_A0B0:
	ld a,003h		;a0b0
L_A0B2:
	add a,e			;a0b2
	ld e,a			;a0b3
	djnz recorre_los_disparos		;a0b4
L_A0B6:
	xor a			;a0b6
	ret			;a0b7
rompe_la_nube:
	ex de,hl			;a0b8   ; el disparo se gasta
	ld a,l			;a0b9
	sub 005h		;a0ba
	ld l,a			;a0bc
	call apaga_cuatro_sprites		;a0bd
	ld hl,0e370h		;a0c0   ; se busca un hueco de campana
	ld a,(hl)			;a0c3
	and a			;a0c4
	jr z,L_A0D1		;a0c5
	ld hl,0e380h		;a0c7   ; el segundo hueco
	ld a,(hl)			;a0ca
	and a			;a0cb
	jr z,L_A0D1		;a0cc
	ld hl,0e390h		;a0ce   ; o el tercero
L_A0D1:
	xor a			;a0d1
	ld (hl),001h		;a0d2   ; y nace ahi
	inc l			;a0d4
	ld (hl),a			;a0d5
	inc l			;a0d6
	ld (hl),a			;a0d7
	inc l			;a0d8
	ld (hl),0feh		;a0d9   ; con la clase 0xFE
	inc l			;a0db
	ld (hl),080h		;a0dc   ; y velocidad 0x80
	inc l			;a0de
	ld (hl),a			;a0df
	ld a,d			;a0e0
	cp 078h		;a0e1   ; mas abajo de la mitad, cae mas despacio
	jr c,L_A0E6		;a0e3
	dec (hl)			;a0e5   ; con velocidad 0x7F
L_A0E6:
	inc l			;a0e6
	xor a			;a0e7
	ld (hl),a			;a0e8
	inc l			;a0e9
	ld (hl),e			;a0ea   ; la horizontal
	inc l			;a0eb
	ld (hl),a			;a0ec
	inc l			;a0ed
	ld (hl),d			;a0ee   ; y la vertical
	inc l			;a0ef
	ld (hl),a			;a0f0
	inc l			;a0f1
	ld (hl),02ch		;a0f2   ; con el primer color
	inc l			;a0f4
	ld (hl),00ah		;a0f5   ; y su dibujo
	ld a,08dh		;a0f7   ; y su ruido
	call 0c877h		;a0f9   ; DISCO: al gancho (pide_2) en vez de `call pide_un_sonido`
	ld a,001h		;a0fc   ; devuelve 1: la nube se rompio
	ret			;a0fe
mira_los_disparos_contra_la_campana:
	ld l,(ix+007h)		;a0ff   ; donde esta la campana
	ld h,(ix+009h)		;a102
	call cuantos_disparos		;a105   ; cuatro con uno, seis con dos
	ld de,0e100h		;a108   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los disparos del primero
	call recorre_los_disparos_2		;a10b
	call es_el_segundo_jugador		;a10e
	ret z			;a111
	ld de,0e110h		;a112   ; y los del segundo
	ld b,002h		;a115
recorre_los_disparos_2:
	push bc			;a117   ; la cuenta, a salvo
	ld a,(de)			;a118   ; hueco vacio, se salta
	and a			;a119
	ld a,008h		;a11a   ; tres bytes hasta el siguiente
	jr z,L_A131		;a11c
	call cabe_en_horizontal		;a11e   ; el marco horizontal
	jr nc,L_A12F		;a121   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call cabe_en_vertical		;a123   ; y el vertical
	jr nc,L_A12F		;a126
	push hl			;a128   ; la campana y el hueco, a salvo
	push de			;a129
	call recoge_la_campana		;a12a   ; y entonces la recoge
	pop de			;a12d
	pop hl			;a12e
L_A12F:
	ld a,003h		;a12f
L_A131:
	add a,e			;a131   ; tres bytes hasta el siguiente
	ld e,a			;a132
	pop bc			;a133
	djnz recorre_los_disparos_2		;a134
	ret			;a136

; ----------------------------------------------------------------------
; QUE DA CADA CAMPANA. El premio no sale del color que se ve: sale de un contador de 32 pasos, (0xE364), que avanza una posicion cada vez que se recoge una campana y entra en una tabla de 32 casillas que empieza en 0xEB88. Esa tabla NO esta en la ROM: la escribe a mano `empieza_la_partida` con cinco `ld` y cuatro `rlca` (0x5C81 a 0x5C91), o sea que solo cinco de las treinta y dos posiciones traen premio -1 potencia, 2 doble disparo, 4 el brazo, 8 el arma y 0x10 el escudo- y las otras veintisiete solo dan puntos. Verificado en el emulador: en 0xEB88 hay 00 00 00 00 01 00 00 00 02 ... 04 ... 08, exactamente eso.
; ----------------------------------------------------------------------
recoge_la_campana:
	ex de,hl			;a137   ; el disparo se gasta
	ld a,l			;a138
	sub 005h		;a139   ; cinco bytes atras
	ld l,a			;a13b
	call apaga_cuatro_sprites		;a13c
	ld a,(ix+001h)		;a13f   ; y el premio depende del color que llevara
	cp 010h		;a142   ; la campana de 0x10 no da premio
	ld a,087h		;a144
	jp z,0c877h		;a146   ; DISCO: al gancho (pide_2) en vez de `jp z,pide_un_sonido`
	ld hl,0e364h		;a149   ; el contador de campanas recogidas
	inc (hl)			;a14c   ; uno mas
	ld a,(hl)			;a14d
	cp 020h		;a14e   ; vuelve a cero a las 32
	jr nz,L_A154		;a150
	ld (hl),000h		;a152   ; y vuelve a cero
L_A154:
	ld hl,0eb88h		;a154   ; y la tabla que escribio 0x5C81
	call suma_a_a_hl		;a157   ; la entrada que le toca
	ld c,(hl)			;a15a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el premio, en C
	call es_el_segundo_jugador		;a15b   ; con dos jugadores, cada uno tiene lo suyo
	ld iy,0e081h		;a15e   ; la potencia del primero
	ld hl,0e083h		;a162   ; y su estado
	jr z,L_A175		;a165
	ld a,(0e077h)		;a167   ; con dos jugadores
	rra			;a16a   ; el bit 0: vive el primero
	jr nc,L_A172		;a16b
	rra			;a16d   ; y el bit 1: vive el segundo
	jr nc,L_A175		;a16e
	jr L_A1A3		;a170   ; con los dos, van agarradas
L_A172:
	inc iy		;a172
	inc l			;a174
L_A175:
	bit 0,c		;a175   ; el bit 0: potencia
	jr z,L_A180		;a177
	ld a,(iy+000h)		;a179
	cp 007h		;a17c   ; que no pase de siete
	jr L_A1B1		;a17e
L_A180:
	bit 1,c		;a180   ; el bit 1: doble disparo
	jr z,L_A189		;a182
	ld a,(hl)			;a184
	and 001h		;a185
	jr L_A19E		;a187
L_A189:
	bit 2,c		;a189   ; el bit 2: el brazo, y solo para el primero
	jr z,L_A197		;a18b
	call es_el_segundo_jugador		;a18d
	jr nz,L_A197		;a190
	ld a,(hl)			;a192
	and 00eh		;a193
	jr L_A19E		;a195
L_A197:
	bit 3,c		;a197   ; el bit 3: el arma
	jr z,L_A1D2		;a199
	ld a,(hl)			;a19b
	and 006h		;a19c
L_A19E:
	ld a,c			;a19e
	jr z,L_A1DC		;a19f
	jr L_A1B4		;a1a1
L_A1A3:
	bit 0,c		;a1a3   ; agarradas, los dos tienen que poder
	jr z,L_A1B7		;a1a5
	ld a,(0e081h)		;a1a7
	ld b,a			;a1aa
	ld a,(0e082h)		;a1ab
	and b			;a1ae
	cp 007h		;a1af
L_A1B1:
	ld a,c			;a1b1
	jr c,L_A1DC		;a1b2
L_A1B4:
	xor a			;a1b4
	jr L_A1DC		;a1b5
L_A1B7:
	ld a,(0e083h)		;a1b7   ; el estado de las dos naves
	ld b,a			;a1ba
	ld a,(0e084h)		;a1bb
	and b			;a1be   ; lo que tienen las dos
	ld b,a			;a1bf
	bit 1,c		;a1c0   ; el bit 1: doble disparo
	jr z,L_A1C9		;a1c2
	ld a,b			;a1c4
	and 001h		;a1c5
	jr L_A19E		;a1c7
L_A1C9:
	bit 3,c		;a1c9   ; y el bit 3: el arma
	jr z,L_A1D2		;a1cb
	ld a,b			;a1cd
	and 004h		;a1ce
	jr L_A19E		;a1d0
L_A1D2:
	xor a			;a1d2   ; el bit 4: el escudo
	bit 4,c		;a1d3
	jr z,L_A1DC		;a1d5
	ld (ix+000h),002h		;a1d7
	ld a,c			;a1db
L_A1DC:
	ld (ix+001h),a		;a1dc   ; el premio, apuntado
	and a			;a1df   ; el premio 0 es el primero
	ld c,00ah		;a1e0   ; y cada uno tiene su color de aviso
	jr z,L_A1FA		;a1e2
	rra			;a1e4   ; el bit 0
	ld c,007h		;a1e5   ; blanco
	jr c,L_A1FA		;a1e7
	rra			;a1e9   ; el bit 1
	ld c,00fh		;a1ea   ; gris
	jr c,L_A1FA		;a1ec
	rra			;a1ee   ; el bit 2
	ld c,003h		;a1ef   ; verde
	jr c,L_A1FA		;a1f1
	rra			;a1f3   ; el bit 3
	ld c,008h		;a1f4   ; rojo
	jr c,L_A1FA		;a1f6
	ld c,001h		;a1f8   ; y azul para el resto
L_A1FA:
	ld (ix+00ch),c		;a1fa   ; el dibujo del cartel
	ld c,000h		;a1fd   ; sin fraccion
	ld (ix+002h),c		;a1ff
	ld (ix+003h),0feh		;a202   ; dos pixeles por cuadro hacia arriba
	ld a,(ix+009h)		;a206   ; la vertical donde nace
	cp 078h		;a209   ; mas abajo de la mitad, sube en vez de bajar
	jr c,L_A20E		;a20b
	dec c			;a20d   ; hacia abajo
L_A20E:
	ld (ix+004h),080h		;a20e
	ld (ix+005h),c		;a212
	ld a,08dh		;a215   ; y suena
	jp 0c877h		;a217   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
mira_las_campanas_contra_la_nave:
	ld a,(0e077h)		;a21a   ; el primer jugador
	rra			;a21d   ; el bit 0: le queda partida
	jr nc,L_A22E		;a21e
	call el_uno_tiene_bomba		;a220   ; vivo y sin morirse
	jr nz,L_A22E		;a223
	call donde_esta_la_nave_uno		;a225   ; donde esta su nave
	ld bc,00301h		;a228   ; tres campanas, y el jugador 1
	call recorre_las_campanas		;a22b
L_A22E:
	call es_el_segundo_jugador		;a22e   ; con dos jugadores
	ret z			;a231
	ld a,(0e077h)		;a232
	rra			;a235   ; el bit 1: le queda partida al segundo
	rra			;a236
	ret nc			;a237
	call el_dos_tiene_bomba		;a238   ; el segundo, vivo
	ret nz			;a23b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call donde_esta_la_nave_dos		;a23c   ; donde esta su nave
	ld bc,00302h		;a23f   ; tres campanas, y el jugador 2
recorre_las_campanas:
	ld de,0e370h		;a242   ; la primera campana
L_A245:
	push bc			;a245   ; la cuenta, a salvo
	ld a,(de)			;a246   ; campana apagada, nada
	and a			;a247
	ld a,010h		;a248   ; 0x10 hasta la siguiente
	jr z,L_A277		;a24a
	ld a,(de)			;a24c
	cp 003h		;a24d   ; o apagandose
	ld a,010h		;a24f
	jr z,L_A277		;a251
	ld a,(de)			;a253
	ld b,a			;a254   ; la clase, en B
	ld a,007h		;a255   ; siete adelante: la posicion
	add a,e			;a257
	ld e,a			;a258
	ld a,(de)			;a259
	inc e			;a25a
	inc e			;a25b
	add a,00fh		;a25c   ; el marco: 0x1F pixeles
	sub l			;a25e   ; menos la de la nave
	cp 01fh		;a25f
	jr nc,L_A275		;a261
	ld a,(de)			;a263   ; y la vertical
	add a,00fh		;a264
	sub h			;a266
	cp 01fh		;a267
	jr nc,L_A275		;a269
	djnz L_A272		;a26b   ; con B a uno, la recoge
	call recoge_una_campana		;a26d   ; la primera nave la recoge
	jr L_A279		;a270   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_A272:
	call choca_con_la_campana		;a272   ; y la segunda tambien
L_A275:
	ld a,007h		;a275   ; siete hasta la siguiente
L_A277:
	add a,e			;a277
	ld e,a			;a278
L_A279:
	pop bc			;a279
	djnz L_A245		;a27a
	ret			;a27c
recoge_una_campana:
	push hl			;a27d   ; la campana recogida
	ld a,e			;a27e   ; ocho bytes atras: el premio
	sub 008h		;a27f
	ld e,a			;a281
	push de			;a282   ; el hueco, a salvo
	ld a,(de)			;a283
	rra			;a284   ; el bit 0: la de velocidad
	jr c,$+110		;a285
	rra			;a287   ; el bit 1: doble disparo
	jp c,campana_de_doble_disparo		;a288
	rra			;a28b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el bit 2: el brazo
	jp c,campana_del_brazo		;a28c
	rra			;a28f   ; el bit 3: el arma
	jp c,campana_del_arma		;a290
	ld a,c			;a293
	dec a			;a294   ; a que jugador
	ld hl,0e362h		;a295   ; y si no, es la de puntos
	jr z,L_A29B		;a298
	inc l			;a29a
L_A29B:
	inc (hl)			;a29b   ; el nivel de puntos, uno mas
	ld a,(hl)			;a29c
	cp 004h		;a29d   ; con tope en tres
	jr c,L_A2A3		;a29f
	ld (hl),003h		;a2a1
L_A2A3:
	ld hl,0a2ebh		;a2a3   ; los puntos que da cada nivel
	dec a			;a2a6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la entrada de la tabla
	ld b,a			;a2a7
	call indexa_palabras		;a2a8
	dec c			;a2ab   ; a que jugador
	push bc			;a2ac
	ld c,(hl)			;a2ad   ; los puntos que da
	inc hl			;a2ae
	ld b,(hl)			;a2af
	jr nz,L_A2B7		;a2b0
	call suma_al_primero		;a2b2   ; al primer jugador
	jr L_A2BA		;a2b5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_A2B7:
	call suma_al_segundo		;a2b7   ; o al segundo
L_A2BA:
	pop bc			;a2ba   ; el hueco de la campana
	ld a,08eh		;a2bb   ; con su ruido
	call 0c82bh		;a2bd
	pop hl			;a2c0   ; la posicion, de vuelta
	pop de			;a2c1
	dec l			;a2c2   ; la campana pasa a "apagandose"
	ld (hl),003h		;a2c3   ; y la campana se apaga
	ld a,006h		;a2c5   ; seis bytes mas alla: el cartel
	add a,l			;a2c7
	ld l,a			;a2c8
	xor a			;a2c9
	ld (0e364h),a		;a2ca   ; el contador de campanas, a cero
	ld (hl),a			;a2cd   ; sin fraccion
	inc l			;a2ce
	ld a,e			;a2cf   ; ocho pixeles a la izquierda
	sub 008h		;a2d0   ; centrado sobre la campana
	ld (hl),a			;a2d2
	inc l			;a2d3
	ld (hl),000h		;a2d4   ; sin fraccion tampoco
	inc l			;a2d6
	ld (hl),d			;a2d7   ; y a la misma altura
	inc l			;a2d8
	ld (hl),010h		;a2d9   ; con dieciseis cuadros de cartel
	inc l			;a2db
	ld a,b			;a2dc   ; el premio, por cuatro
	add a,a			;a2dd
	add a,a			;a2de
	add a,088h		;a2df   ; mas 0x88: el dibujo que le toca
	ld (hl),a			;a2e1
	inc l			;a2e2
	ld (hl),00fh		;a2e3   ; en blanco
	ld a,004h		;a2e5
	add a,l			;a2e7
	ld l,a			;a2e8
	ex de,hl			;a2e9
	ret			;a2ea

; ----------------------------------------------------------------------
; DATOS velocidades_del_enemigo: Cuatro palabras que 0xA2A3 indexa con
;   (0xE362), el nivel de la oleada
;   0xa2eb..0xa2f3  (8 bytes)
DATA_velocidades_del_enemigo:
	defw 00005h,00010h,00050h,00100h	; a2eb

; ======================================================================
; CODIGO 0xa2f3..0xa382  (143 bytes)
; ======================================================================


campana_de_velocidad:
	dec c			;a2f3   ; el jugador que la cogio
	ld hl,0e081h		;a2f4
	jr z,L_A2FA		;a2f7
	inc l			;a2f9
L_A2FA:
	ld a,(hl)			;a2fa
	cp 007h		;a2fb   ; con siete ya no sube mas
	jr nc,remata_la_campana		;a2fd
	inc (hl)			;a2ff   ; una mas
	ld hl,0e083h		;a300
	ld a,(hl)			;a303
	and 06fh		;a304   ; y se apagan las armas de los dos
	ld (hl),a			;a306
	inc l			;a307
	ld a,(hl)			;a308
	and 06fh		;a309
	ld (hl),a			;a30b
	jr remata_la_campana		;a30c
campana_de_doble_disparo:
	dec c			;a30e   ; el doble disparo
	ld hl,0e083h		;a30f
	jr z,L_A315		;a312
	inc l			;a314
L_A315:
	res 3,(hl)		;a315   ; quita el arma
	set 0,(hl)		;a317   ; y pone el disparo doble
	jr remata_la_campana		;a319
campana_del_brazo:
	ld hl,0e083h		;a31b   ; con el brazo o el arma puestos, no
	bit 1,(hl)		;a31e
	jr nz,remata_la_campana		;a320
	bit 2,(hl)		;a322
	jr nz,remata_la_campana		;a324
	set 1,(hl)		;a326   ; y si no, el brazo
	jr remata_la_campana		;a328
campana_del_arma:
	dec c			;a32a   ; el arma
	ld de,0e095h		;a32b
	ld hl,0e083h		;a32e
	jr z,L_A335		;a331
	inc e			;a333
	inc l			;a334
L_A335:
	set 2,(hl)		;a335   ; con su marca
	ld a,(0f0ffh)		;a337   ; el truco de armas
	and 004h		;a33a
	ld a,010h		;a33c   ; dieciseis usos
	jr z,L_A341		;a33e
	rlca			;a340   ; o treinta y dos con el truco
L_A341:
	ld (de),a			;a341
	ld a,001h		;a342
	ld (0e151h),a		;a344
remata_la_campana:
	call cambia_la_musica		;a347   ; se cambia la musica
	pop hl			;a34a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec l			;a34b
	call apaga_y_borra		;a34c   ; y la campana se apaga
	push hl			;a34f
	ld hl,0e360h		;a350
	dec (hl)			;a353   ; una nube menos
	pop hl			;a354
	ex de,hl			;a355
	pop hl			;a356
	ret			;a357

; ----------------------------------------------------------------------
; EL ESCUDO AGUANTA EL GOLPE. Si la nave lleva el arma -bit 2 del estado-, un choque no la mata: se le descuentan dos usos del contador de 0xE095, y solo cuando se acaban se apaga la marca. Sin arma, el choque va directo a 0xA89D, que es la muerte.
; ----------------------------------------------------------------------
choca_con_la_campana:
	push hl			;a358   ; el jugador que choco
	ld a,c			;a359
	dec a			;a35a
	ld hl,0e083h		;a35b
	jr z,L_A361		;a35e
	inc l			;a360
L_A361:
	bit 2,(hl)		;a361   ; el bit 2: lleva arma
	jr z,L_A37B		;a363
	push de			;a365
	ex de,hl			;a366
	ld a,c			;a367
	dec a			;a368
	ld hl,0e095h		;a369
	jr z,L_A36F		;a36c
	inc l			;a36e
L_A36F:
	dec (hl)			;a36f   ; dos usos menos
	jr z,L_A375		;a370
	dec (hl)			;a372
	jr nz,L_A37F		;a373
L_A375:
	ld a,(de)			;a375
	and 0fbh		;a376   ; y al acabarse, se apaga
	ld (de),a			;a378
	jr L_A37F		;a379
L_A37B:
	push de			;a37b
	call se_muere_la_nave		;a37c   ; sin arma, la nave se estrella
L_A37F:
	pop de			;a37f
	pop hl			;a380
	ret			;a381

; ----------------------------------------------------------------------
; DATOS marco_del_enemigo: Seis parejas (minimo, maximo) que 0xA396 indexa:
;   hasta donde puede moverse cada clase
;   0xa382..0xa38e  (12 bytes)
DATA_marco_del_enemigo:
	defb 003h	; a382
	defb 013h	; a383
	defb 003h	; a384
	defb 013h	; a385
	defb 003h	; a386
	defb 013h	; a387
	defb 009h	; a388
	defb 019h	; a389
	defb 007h	; a38a
	defb 017h	; a38b
	defb 007h	; a38c
	defb 017h	; a38d

; ======================================================================
; CODIGO 0xa38e..0xa6ce  (832 bytes)
; ======================================================================


cabe_en_horizontal:
	inc e			;a38e   ; el marco de choque de esa clase de enemigo
	ld a,(de)			;a38f   ; la clase del enemigo
	inc e			;a390   ; tres bytes adelante: la posicion
	inc e			;a391
	inc e			;a392
	dec a			;a393   ; por dos: la entrada de la tabla
	add a,a			;a394
	push hl			;a395
	ld hl,0a382h		;a396
	call indexa_palabras		;a399   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la entrada de la tabla de marcos
	push hl			;a39c
	pop iy		;a39d   ; en IY, que es donde se lee comodo
	pop hl			;a39f
	ld a,(de)			;a3a0   ; la horizontal del disparo
cabe_en_el_marco:		; La posicion mas el minimo del marco, comparada con el maximo
	inc e			;a3a1   ; la posicion, mas el minimo
	add a,(iy+000h)		;a3a2
	sub l			;a3a5   ; menos la del blanco
	cp (iy+001h)		;a3a6   ; contra el maximo
	ret			;a3a9
cabe_en_vertical:
	ld a,(de)			;a3aa   ; y ahora la vertical
	add a,(iy+002h)		;a3ab
	sub h			;a3ae   ; menos la del blanco
	cp (iy+003h)		;a3af   ; contra su maximo
	ret			;a3b2
mira_el_arma_contra_los_grandes:
	ld de,0e13ch		;a3b3   ; el arma del primer jugador
	ld hl,0e0a1h		;a3b6   ; y donde esta su nave
	call recorre_los_grandes		;a3b9
	call es_el_segundo_jugador		;a3bc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y si juegan dos
	ret z			;a3bf
	ld de,0e146h		;a3c0   ; el arma del segundo
	ld hl,0e0adh		;a3c3
recorre_los_grandes:
	ld a,(de)			;a3c6   ; sin arma en el aire, nada
	and a			;a3c7
	ret z			;a3c8
	inc e			;a3c9   ; la clase del arma
	ld a,(de)			;a3ca
	cp 00fh		;a3cb   ; solo cuenta cuando esta abajo del todo
	ret nz			;a3cd
	ld a,(hl)			;a3ce   ; la vertical de la nave
	inc l			;a3cf
	inc l			;a3d0
	ld h,(hl)			;a3d1   ; y la horizontal
	sub 030h		;a3d2   ; 0x30 pixeles mas arriba
	ld l,a			;a3d4   ; ese es el punto que se compara
	ld de,0e3b0h		;a3d5   ; los cinco huecos de enemigo grande
	ld b,005h		;a3d8   ; los cinco enemigos grandes
L_A3DA:
	ld a,(de)			;a3da
	and a			;a3db   ; hueco vacio, se salta
	ld a,010h		;a3dc   ; 0x10 bytes hasta el siguiente
	jr z,L_A3FF		;a3de
	inc e			;a3e0   ; su clase
	ld a,(de)			;a3e1
	cp 005h		;a3e2   ; y las clases 5 arriba no valen
	ld a,00fh		;a3e4
	jr nc,L_A3FF		;a3e6
	ld a,004h		;a3e8   ; cuatro bytes adelante: la posicion
	add a,e			;a3ea
	ld e,a			;a3eb
	ld a,(de)			;a3ec
	inc e			;a3ed
	add a,00fh		;a3ee   ; el marco horizontal: 0x17
	sub l			;a3f0
	cp 017h		;a3f1
	jr nc,L_A3FD		;a3f3   ; fuera del marco, el siguiente
	ld a,(de)			;a3f5   ; y el vertical: 0x1F
	add a,00fh		;a3f6
	sub h			;a3f8
	cp 01fh		;a3f9
	jr c,rompe_el_grande		;a3fb
L_A3FD:
	ld a,00ah		;a3fd   ; 0x0A bytes hasta el siguiente
L_A3FF:
	add a,e			;a3ff
	ld e,a			;a400
	djnz L_A3DA		;a401
	ret			;a403
rompe_el_grande:
	ex de,hl			;a404   ; el hueco del grande
	ld a,l			;a405
	sub 005h		;a406   ; cinco bytes atras
	ld l,a			;a408
	ld (hl),005h		;a409   ; el grande, reventado
	inc l			;a40b   ; tres adelante
	inc l			;a40c
	inc l			;a40d
	ld (hl),001h		;a40e   ; con el paso a uno
	inc l			;a410
	inc l			;a411
	inc l			;a412
	ld (hl),010h		;a413   ; con su cuenta
	inc l			;a415
	xor a			;a416   ; y las dos velocidades a cero
	ld (hl),a			;a417
	inc l			;a418
	ld (hl),a			;a419
	ret			;a41a
mira_las_naves_contra_los_grandes:
	ld a,(0e077h)		;a41b   ; el primer jugador
	rra			;a41e   ; el bit 0: le queda partida
	jr nc,L_A42E		;a41f
	call el_uno_tiene_bomba		;a421   ; y no puede estar muriendose
	jr nz,L_A42E		;a424   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call donde_esta_la_nave_uno		;a426
	ld c,001h		;a429   ; con la marca del primer jugador
	call recorre_los_grandes_2		;a42b
L_A42E:
	call es_el_segundo_jugador		;a42e   ; y si juegan dos
	ret z			;a431
	ld a,(0e077h)		;a432
	rra			;a435   ; el bit 1: le queda partida al segundo
	rra			;a436
	ret nc			;a437
	call el_dos_tiene_bomba		;a438
	ret nz			;a43b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call donde_esta_la_nave_dos		;a43c
	ld c,002h		;a43f
recorre_los_grandes_2:
	ld de,0e3b0h		;a441
	ld b,005h		;a444   ; los cinco huecos de enemigo
L_A446:
	push bc			;a446   ; la cuenta, a salvo
	ld a,(de)			;a447   ; hueco vacio, se salta
	and a			;a448
	ld a,010h		;a449   ; dieciseis bytes por enemigo
	jr z,L_A47D		;a44b
	inc e			;a44d   ; el segundo byte es la clase
	ld a,(de)			;a44e
	cp 006h		;a44f   ; las clases 6 a 9 son las que chocan
	ld a,00fh		;a451   ; quince: ya se avanzo uno
	jr c,L_A47D		;a453
	ld a,(de)			;a455
	cp 00ah		;a456
	ld a,00fh		;a458
	jr nc,L_A47D		;a45a
	ld a,(de)			;a45c   ; la clase, a salvo
	ld b,a			;a45d   ; la clase, a B
	ld a,004h		;a45e   ; cuatro bytes mas alla: la posicion
	add a,e			;a460
	ld e,a			;a461
	ld a,(de)			;a462   ; la horizontal
	inc e			;a463   ; y luego la vertical
	add a,00fh		;a464   ; el marco: 0x1F en las dos
	sub l			;a466   ; contra la del disparo
	cp 01fh		;a467   ; fuera del marco, no le da
	jr nc,L_A47B		;a469
	ld a,(de)			;a46b
	add a,00fh		;a46c   ; el mismo marco en vertical
	sub h			;a46e
	cp 01fh		;a46f
	jr nc,L_A47B		;a471
	ld a,b			;a473   ; con la clase en A
	push hl			;a474
	push de			;a475
	call reparte_el_choque		;a476   ; y se reparte el choque
	pop de			;a479
	pop hl			;a47a
L_A47B:
	ld a,00ah		;a47b   ; diez bytes hasta el siguiente
L_A47D:
	add a,e			;a47d   ; se avanza al hueco que toque
	ld e,a			;a47e
	pop bc			;a47f
	djnz L_A446		;a480
	ret			;a482
reparte_el_choque:
	sub 007h		;a483   ; la clase 7 es el arma
	jr z,recoge_el_arma_del_suelo		;a485
	dec a			;a487   ; la 8, el jefe
	jr z,revienta_al_jefe		;a488
	dec a			;a48a   ; y la 9, la vida extra
	jr z,recoge_una_vida		;a48b
	ex de,hl			;a48d   ; el hueco del grande
	ld a,l			;a48e
	sub 005h		;a48f   ; cinco bytes atras: su clase
	ld l,a			;a491
	ld e,c			;a492   ; quien le dio
	ld a,(0e003h)		;a493   ; y las demas revientan, alternando dibujo
	and 003h		;a496   ; dos bits del contador de cuadros
	ld (hl),00bh		;a498   ; con el primer dibujo de explosion
	ld bc,00005h		;a49a   ; y 5 puntos
	jr z,L_A4A3		;a49d
	ld (hl),00ah		;a49f   ; o el segundo
	ld c,001h		;a4a1   ; y 1 punto
L_A4A3:
	ld a,006h		;a4a3
	add a,l			;a4a5
	ld l,a			;a4a6
	ld (hl),020h		;a4a7   ; con 0x20 cuadros de explosion
	dec e			;a4a9   ; y dan puntos al que le dio
	jr nz,L_A4B1		;a4aa
	call suma_al_primero		;a4ac   ; al primero
	jr L_A4B4		;a4af   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_A4B1:
	call suma_al_segundo		;a4b1   ; o al segundo
L_A4B4:
	ld a,08ah		;a4b4   ; con su ruido
	jp 0c82bh		;a4b6
recoge_el_arma_del_suelo:
	ex de,hl			;a4b9
	ld a,l			;a4ba   ; seis bytes atras
	sub 006h		;a4bb
	ld l,a			;a4bd
	call borra_dieciseis		;a4be   ; el enemigo se borra
	ld hl,0e083h		;a4c1
	ld a,(hl)			;a4c4   ; el estado de la nave
	and 00ah		;a4c5   ; con doble disparo o brazo, no
	jr nz,L_A4D2		;a4c7
	res 0,(hl)		;a4c9   ; y si no, se pone el arma
	ld a,008h		;a4cb   ; y el bit 3: el arma
	or (hl)			;a4cd
	ld (hl),a			;a4ce
	call cambia_la_musica		;a4cf   ; la musica cambia
L_A4D2:
	ret			;a4d2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
revienta_al_jefe:
	ex de,hl			;a4d3
	ld a,l			;a4d4
	sub 006h		;a4d5   ; seis bytes atras
	ld l,a			;a4d7
	call borra_dieciseis		;a4d8   ; el jefe se borra
	call apaga_todos_los_enemigos		;a4db   ; y con el se van todos sus enemigos
	ld a,092h		;a4de   ; con su ruido
	jp 0c82bh		;a4e0
recoge_una_vida:
	ex de,hl			;a4e3
	ld a,l			;a4e4
	sub 006h		;a4e5   ; seis bytes atras
	ld l,a			;a4e7
	call borra_dieciseis		;a4e8   ; y la vida extra
	dec c			;a4eb   ; a que jugador
	ld hl,0e070h		;a4ec
	jr z,L_A4F2		;a4ef
	inc l			;a4f1
L_A4F2:
	ld a,(hl)			;a4f2
	cp 099h		;a4f3   ; con 99 no caben mas
	jr z,L_A4FB		;a4f5
	add a,001h		;a4f7   ; una vida mas, en BCD
	daa			;a4f9
	ld (hl),a			;a4fa
L_A4FB:
	call musica_de_vida_extra		;a4fb   ; con su musica
	ret			;a4fe

; ----------------------------------------------------------------------
; LA BOMBA SE PUEDE RECOGER. Si la nave pasa por encima de su propia bomba antes de que llegue al suelo, se la vuelve a guardar: (0xE08D) queda a uno y ya puede volver a tirarla. Es lo que permite encadenar bombas sin esperar.
; ----------------------------------------------------------------------
recupera_la_bomba:
	ld a,(0e077h)		;a4ff
	rra			;a502   ; el bit 0: le queda partida
	jr nc,L_A535		;a503
	call el_uno_tiene_bomba		;a505   ; el primer jugador, vivo
	jr nz,L_A535		;a508   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call donde_esta_la_nave_uno		;a50a   ; donde esta su nave
	ld a,(0e348h)		;a50d   ; y su bomba, en el aire
	and a			;a510
	jr z,L_A535		;a511
	ld de,(0e349h)		;a513   ; y donde su bomba
	ld a,e			;a517
	add a,00fh		;a518   ; el marco: 0x1F en las dos
	sub l			;a51a
	cp 01fh		;a51b
	jr nc,L_A535		;a51d
	ld a,d			;a51f
	add a,00fh		;a520
	sub h			;a522
	cp 01fh		;a523
	jr nc,L_A535		;a525
	ld hl,0e348h		;a527
	call apaga_la_bomba		;a52a   ; la bomba se recoge
	ld a,001h		;a52d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (0e08dh),a		;a52f   ; y vuelve a estar cargada
	call suena_la_bomba		;a532   ; y su ruido
L_A535:
	call es_el_segundo_jugador		;a535   ; y lo mismo para el segundo
	ret z			;a538
	ld a,(0e077h)		;a539   ; los jugadores vivos
	rra			;a53c   ; el bit 1: el segundo
	rra			;a53d
	ret nc			;a53e
	call el_dos_tiene_bomba		;a53f   ; si le queda bomba
	ret nz			;a542   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call donde_esta_la_nave_dos		;a543   ; y donde esta su nave, en HL
	ld a,(0e340h)		;a546   ; la bomba del segundo
	and a			;a549
	ret z			;a54a
	ld de,(0e341h)		;a54b   ; la posicion de la bomba
	ld a,e			;a54f
	add a,00fh		;a550   ; el mismo marco de 0x1F
	sub l			;a552   ; contra la de la nave
	cp 01fh		;a553   ; fuera del marco, no le da
	ret nc			;a555
	ld a,d			;a556
	add a,00fh		;a557   ; el mismo marco en vertical
	sub h			;a559
	cp 01fh		;a55a
	ret nc			;a55c
	ld hl,0e340h		;a55d   ; el hueco de la bomba del dos
	call apaga_la_bomba		;a560   ; se recoge
	ld a,001h		;a563
	ld (0e08eh),a		;a565   ; y vuelve a estar cargada
suena_la_bomba:
	ld a,091h		;a568
	jp 0c82bh		;a56a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
mira_las_naves_contra_los_disparos:
	ld a,(0e077h)		;a56d
	rra			;a570   ; el bit 0: le queda partida al primero
	jr nc,L_A586		;a571
	call el_uno_tiene_bomba		;a573
	jr nz,L_A586		;a576
	ld a,(0e097h)		;a578   ; y no puede estar recien nacido
	and a			;a57b
	jr nz,L_A586		;a57c
	call donde_esta_la_nave_uno		;a57e
	ld c,001h		;a581   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call recorre_los_disparos_del_enemigo		;a583
L_A586:
	call es_el_segundo_jugador		;a586   ; con dos jugadores
	ret z			;a589
	ld a,(0e077h)		;a58a
	rra			;a58d
	rra			;a58e
	ret nc			;a58f
	call el_dos_tiene_bomba		;a590
	ret nz			;a593
	ld a,(0e098h)		;a594   ; con la nave recien nacida no cuenta
	and a			;a597
	ret nz			;a598
	call donde_esta_la_nave_dos		;a599
	ld c,002h		;a59c
recorre_los_disparos_del_enemigo:
	ld de,0e240h		;a59e   ; los siete disparos del enemigo
	ld b,007h		;a5a1
L_A5A3:
	push bc			;a5a3
	ld a,(de)			;a5a4   ; el hueco del disparo
	and a			;a5a5
	ld a,020h		;a5a6   ; hueco vacio, se salta
	jr nz,L_A5D3		;a5a8
	inc e			;a5aa
	ld a,(de)			;a5ab   ; su clase
	dec a			;a5ac   ; y solo la clase 1 hace dano
	ld a,01fh		;a5ad
	jr nz,L_A5D3		;a5af
	ld a,006h		;a5b1   ; seis bytes adelante: la posicion
	add a,e			;a5b3
	ld e,a			;a5b4
	ld a,(de)			;a5b5
	inc e			;a5b6
	inc e			;a5b7
	add a,003h		;a5b8   ; el marco: 0x13 en horizontal
	sub l			;a5ba   ; menos la de la nave
	cp 013h		;a5bb
	jr nc,L_A5D1		;a5bd
	ld a,(de)			;a5bf   ; la vertical
	sub h			;a5c0
	cp 00dh		;a5c1   ; y 0x0D en vertical, que es mas estrecho
	jr nc,L_A5D1		;a5c3
	push de			;a5c5   ; el hueco y la nave, a salvo
	push hl			;a5c6
	call le_dan_a_la_nave		;a5c7
	pop hl			;a5ca
	pop de			;a5cb
	dec a			;a5cc   ; si devuelve 1, la nave se murio
	jr nz,L_A5D1		;a5cd
	pop bc			;a5cf
	ret			;a5d0
L_A5D1:
	ld a,017h		;a5d1   ; 0x17 bytes hasta el siguiente
L_A5D3:
	call suma_a_a_de		;a5d3   ; y se avanza
	pop bc			;a5d6
	djnz L_A5A3		;a5d7
	ret			;a5d9
le_dan_a_la_nave:
	ex de,hl			;a5da   ; el disparo se gasta
	ld a,l			;a5db   ; nueve bytes atras: el bloque entero
	sub 009h		;a5dc
	ld l,a			;a5de
	call apaga_ese_enemigo		;a5df
	ld a,c			;a5e2   ; el jugador al que le dieron
	dec a			;a5e3
	ld hl,0e083h		;a5e4   ; su estado
	ld de,0e08dh		;a5e7   ; y su marca de brazo
	jr z,L_A5EE		;a5ea
	inc l			;a5ec   ; el segundo, un byte mas alla
	inc e			;a5ed
L_A5EE:
	ld a,(hl)			;a5ee   ; su estado
	bit 2,a		;a5ef   ; el bit 2: lleva arma
	jr nz,gasta_el_escudo		;a5f1
	ld a,(de)			;a5f3   ; con el brazo puesto
	and a			;a5f4
	jr z,L_A61C		;a5f5
	xor a			;a5f7
	ld (de),a			;a5f8   ; solo se pierde el brazo
	dec e			;a5f9
	dec e			;a5fa
	ld a,(de)			;a5fb   ; y el estado vuelve a uno si estaba a cero
	and a			;a5fc
	jr nz,L_A601		;a5fd
	inc a			;a5ff
	ld (de),a			;a600
L_A601:
	ld a,090h		;a601   ; con su ruido
	call 0c82bh		;a603   ; DISCO: al gancho (pide_1) en vez de `call pide_un_sonido_si_se_juega`
L_A606:
	xor a			;a606   ; y devuelve 0: la nave sigue viva
	ret			;a607
gasta_el_escudo:
	ex de,hl			;a608   ; sus usos de arma
	ld a,c			;a609
	dec a			;a60a
	ld hl,0e095h		;a60b
	jr z,L_A611		;a60e
	inc l			;a610
L_A611:
	dec (hl)			;a611   ; y con arma, se gastan usos
	jr z,L_A616		;a612   ; al llegar a cero
	jr nc,L_A606		;a614   ; o pasarse
L_A616:
	ld a,(de)			;a616
	and 0fbh		;a617   ; hasta que se acaba
	ld (de),a			;a619   ; se apaga la marca del arma
	jr L_A606		;a61a
L_A61C:
	call se_muere_la_nave		;a61c   ; y sin nada, la nave se estrella
	ld a,001h		;a61f   ; DISCO: al gancho en vez de `ld a,001h` | y devuelve 1
	ret			;a621
mira_los_disparos_contra_los_enemigos:
	call cuantos_disparos		;a622   ; cuatro disparos con uno, seis con dos
	ld hl,0e100h		;a625   ; los disparos del primer jugador
	ld a,001h		;a628   ; con la marca del primer jugador
	ld (0ebc0h),a		;a62a
	call recorre_los_disparos_3		;a62d
	call es_el_segundo_jugador		;a630   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret z			;a633
	ld hl,0e110h		;a634   ; y los del segundo
	ld b,002h		;a637   ; dos vueltas
	ld a,b			;a639
	ld (0ebc0h),a		;a63a
recorre_los_disparos_3:
	push hl			;a63d   ; el hueco, a IX
	pop ix		;a63e   ; en IX, que es como se lee comodo
	ld a,(hl)			;a640   ; hueco de disparo vacio
	and a			;a641
	ld a,008h		;a642   ; ocho bytes por disparo
	jr z,L_A68F		;a644
	inc l			;a646   ; el segundo byte es la clase
	ld a,(hl)			;a647   ; la clase del disparo
	exx			;a648
	ld c,a			;a649   ; la clase, a salvo en C
	dec a			;a64a   ; la tabla arranca en la clase 1
	add a,a			;a64b   ; dos bytes por entrada
	ld hl,0a6ceh		;a64c   ; el marco de esa clase de enemigo
	call indexa_palabras		;a64f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el marco de la clase, a HL
	push hl			;a652
	pop iy		;a653   ; y a IY, que se lee comodo
	exx			;a655
	inc l			;a656   ; y su posicion
	inc l			;a657
	inc l			;a658
	ld a,(hl)			;a659   ; la horizontal
	inc l			;a65a
	exx			;a65b
	ld l,a			;a65c
	exx			;a65d
	ld a,(hl)			;a65e   ; y la vertical
	exx			;a65f
	ld h,a			;a660
	ld de,0e176h		;a661   ; los catorce enemigos
	ld b,00eh		;a664
recorre_los_catorce:
	ld a,(de)			;a666   ; la clase del enemigo
	and a			;a667   ; clase cero es hueco vacio
	ld a,020h		;a668   ; hueco vacio, se salta
	jr z,L_A687		;a66a   ; treinta y dos bytes por enemigo
	ld a,e			;a66c   ; quince bytes atras: la posicion del enemigo
	sub 00fh		;a66d
	ld e,a			;a66f
	ld a,(de)			;a670   ; su horizontal
	inc e			;a671
	call cabe_en_el_marco		;a672   ; el marco horizontal
	jr nc,L_A685		;a675   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call cabe_en_vertical		;a677   ; y el vertical
	jr nc,L_A685		;a67a
	ld a,(0ebc0h)		;a67c   ; que jugador disparo
	ld b,a			;a67f   ; en B, que es lo que espera la de abajo
	call le_dan_al_enemigo		;a680
	jr L_A68C		;a683
L_A685:
	ld a,02dh		;a685   ; 0x2D adelante: el siguiente enemigo
L_A687:
	call suma_a_a_de		;a687
	djnz recorre_los_catorce		;a68a   ; el enemigo siguiente
L_A68C:
	exx			;a68c
	ld a,003h		;a68d   ; tres bytes hasta el disparo siguiente
L_A68F:
	add a,l			;a68f
	ld l,a			;a690
	djnz recorre_los_disparos_3		;a691
	ret			;a693
le_dan_al_enemigo:
	push de			;a694   ; el hueco, a salvo
	dec c			;a695   ; con las dos agarradas
	dec c			;a696
	dec c			;a697
	ld a,b			;a698
	ld bc,00001h		;a699   ; el enemigo vale un punto
	jr z,L_A6A6		;a69c
	dec a			;a69e   ; con C a 1
	jr nz,L_A6AB		;a69f
	call suma_al_primero		;a6a1   ; los puntos van a los dos
	jr L_A6AE		;a6a4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_A6A6:
	push bc			;a6a6   ; el punto, a salvo para el segundo reparto
	call suma_al_primero		;a6a7
	pop bc			;a6aa
L_A6AB:
	call suma_al_segundo		;a6ab   ; o al que fuera
L_A6AE:
	pop de			;a6ae
	ld a,e			;a6af   ; nueve bytes atras
	sub 009h		;a6b0
	ld e,a			;a6b2
	ld a,(de)			;a6b3   ; la clase del enemigo
	ld c,08bh		;a6b4
	cp 007h		;a6b6   ; las de 7 a 0x0B suenan distinto
	jr c,L_A6BE		;a6b8
	cp 00ch		;a6ba
	jr c,L_A6C0		;a6bc
L_A6BE:
	ld c,088h		;a6be
L_A6C0:
	ld a,c			;a6c0
	call 0c82bh		;a6c1   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push ix		;a6c4
	pop hl			;a6c6   ; el hueco del disparo
	call apaga_cuatro_sprites		;a6c7   ; y el enemigo se apaga
	ex de,hl			;a6ca
	jp marca_para_apagar		;a6cb   ; y el enemigo, marcado

; ----------------------------------------------------------------------
; DATOS marco_del_enemigo_grande: Lo mismo para los de 0xA64C, con el minimo a
;   0x0F
;   0xa6ce..0xa6da  (12 bytes)
DATA_marco_del_enemigo_grande:
	defb 00fh	; a6ce
	defb 013h	; a6cf
	defb 00fh	; a6d0
	defb 013h	; a6d1
	defb 00fh	; a6d2
	defb 013h	; a6d3
	defb 00fh	; a6d4
	defb 019h	; a6d5
	defb 00fh	; a6d6
	defb 017h	; a6d7
	defb 00fh	; a6d8
	defb 017h	; a6d9

; ======================================================================
; CODIGO 0xa6da..0xa846  (364 bytes)
; ======================================================================


mira_las_naves_contra_los_enemigos:
	ld a,(0e077h)		;a6da   ; el primer jugador
	rra			;a6dd   ; el bit 0: le queda partida
	jr nc,L_A6F3		;a6de
	call el_uno_tiene_bomba		;a6e0   ; y no puede estar muriendose
	jr nz,L_A6F3		;a6e3
	ld a,(0e097h)		;a6e5   ; con la nave recien nacida no cuenta
	and a			;a6e8
	jr nz,L_A6F3		;a6e9
	call donde_esta_la_nave_uno		;a6eb   ; donde esta su nave
	ld c,001h		;a6ee   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | con su marca
	call recorre_los_catorce_2		;a6f0
L_A6F3:
	call es_el_segundo_jugador		;a6f3   ; con dos jugadores
	ret z			;a6f6
	ld a,(0e077h)		;a6f7
	rra			;a6fa   ; el bit 1: le queda partida al segundo
	rra			;a6fb
	ret nc			;a6fc
	call el_dos_tiene_bomba		;a6fd
	ret nz			;a700
	ld a,(0e098h)		;a701   ; y la nave sin estrenar no choca
	and a			;a704
	ret nz			;a705
	call donde_esta_la_nave_dos		;a706   ; donde esta
	ld c,002h		;a709
recorre_los_catorce_2:
	ld de,0e160h		;a70b   ; los catorce enemigos
	ld b,00eh		;a70e
L_A710:
	push bc			;a710
	ld a,(de)			;a711   ; la clase del enemigo
	and a			;a712
	ld a,020h		;a713   ; hueco vacio, se salta
	jr z,L_A750		;a715
	ld a,016h		;a717   ; 0x16 adelante: su marca de choque
	add a,e			;a719
	ld e,a			;a71a
	ld a,(de)			;a71b   ; y los que no chocan tampoco
	and a			;a71c
	ld a,00ah		;a71d   ; 0x0A hasta el siguiente
	jr z,L_A750		;a71f
	ld a,e			;a721   ; quince atras: la posicion
	sub 00fh		;a722
	ld e,a			;a724
	ld a,(de)			;a725
	inc e			;a726
	inc e			;a727
	add a,00fh		;a728   ; el marco: 0x1F horizontal
	sub l			;a72a   ; menos la de la nave
	cp 01fh		;a72b
	jr nc,L_A74E		;a72d
	ld a,(de)			;a72f
	add a,009h		;a730   ; y mas estrecho en vertical
	sub h			;a732
	cp 019h		;a733
	jr nc,L_A74E		;a735
	ld a,(0e078h)		;a737   ; y si esa nave ya se estaba muriendo, tampoco
	and c			;a73a   ; el bit de esa nave
	jr nz,L_A74E		;a73b
	push bc			;a73d   ; el hueco, la posicion y la cuenta, a salvo
	push de			;a73e
	push hl			;a73f
	call choca_con_el_enemigo		;a740
	pop hl			;a743
	pop de			;a744
	pop bc			;a745
	ld a,(0e078h)		;a746   ; y si la nave acaba de morir
	and c			;a749
	jr z,L_A74E		;a74a
	pop bc			;a74c   ; se sale sin mirar mas
	ret			;a74d
L_A74E:
	ld a,017h		;a74e   ; 0x17 hasta el enemigo siguiente
L_A750:
	call suma_a_a_de		;a750
	pop bc			;a753
	djnz L_A710		;a754
	ret			;a756
choca_con_el_enemigo:
	ld a,c			;a757   ; el jugador que choco
	dec a			;a758
	ld hl,0e083h		;a759
	jr z,L_A75F		;a75c
	inc l			;a75e
L_A75F:
	bit 2,(hl)		;a75f   ; el bit 2: lleva arma
	jp z,se_muere_la_nave		;a761   ; sin ella, la nave se estrella
	push de			;a764   ; el estado, a salvo
	ex de,hl			;a765
	dec c			;a766
	ld hl,0e095h		;a767   ; sus usos de arma
	jr z,L_A76D		;a76a
	inc l			;a76c
L_A76D:
	dec (hl)			;a76d   ; dos usos menos
	dec (hl)			;a76e
	jr z,L_A775		;a76f   ; al llegar a cero
	bit 7,(hl)		;a771   ; o desbordar por debajo
	jr z,L_A779		;a773
L_A775:
	ld a,(de)			;a775
	and 0fbh		;a776   ; y al acabarse, se apaga
	ld (de),a			;a778
L_A779:
	pop de			;a779
	ex de,hl			;a77a
	ld a,l			;a77b   ; nueve bytes atras: el bloque del enemigo
	sub 009h		;a77c
	ld l,a			;a77e
	push hl			;a77f   ; y a salvo
	call marca_para_apagar		;a780   ; el enemigo tambien revienta
	pop hl			;a783
	ld a,(hl)			;a784   ; su clase
	ld c,08bh		;a785
	cp 007h		;a787   ; las clases de 7 a 0x0B suenan distinto
	jr c,L_A78F		;a789
	cp 00ch		;a78b
	jr c,L_A791		;a78d
L_A78F:
	ld c,088h		;a78f
L_A791:
	ld a,c			;a791
	jp 0c82bh		;a792   ; DISCO: al gancho (pide_1) en vez de `jp pide_un_sonido_si_se_juega`
mira_los_disparos_contra_el_jefe:
	ld a,(0e336h)		;a795   ; si no hay jefe, nada
	and a			;a798
	ret z			;a799
	ld (0ebc0h),a		;a79a   ; la marca del jefe
	ld a,(0e327h)		;a79d   ; donde esta, menos 0x10
	sub 010h		;a7a0
	ld l,a			;a7a2   ; ese es el punto de comparacion
	ld a,(0e329h)		;a7a3
	sub 010h		;a7a6
	ld h,a			;a7a8
	ld de,0e100h		;a7a9   ; los disparos del primero
	call cuantos_disparos		;a7ac   ; cuatro con uno, seis con dos
	ld a,(0e077h)		;a7af   ; los disparos del primero
	rra			;a7b2   ; el bit 0: le queda partida
	jr nc,L_A7BA		;a7b3
	call recorre_los_disparos_del_jugador		;a7b5
	and a			;a7b8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret nz			;a7b9
L_A7BA:
	call es_el_segundo_jugador		;a7ba
	ret z			;a7bd
	ld de,0e110h		;a7be   ; y los del segundo
	ld b,002h		;a7c1
	ld a,b			;a7c3
	ld (0ebc0h),a		;a7c4
	ld a,(0e077h)		;a7c7
	rra			;a7ca
	rra			;a7cb
	ret nc			;a7cc
recorre_los_disparos_del_jugador:
	push de			;a7cd   ; el hueco de disparo
	pop ix		;a7ce
	ld a,(de)			;a7d0   ; vacio, se salta
	and a			;a7d1
	ld a,008h		;a7d2
	jr z,L_A803		;a7d4
	inc e			;a7d6
	ld a,(de)			;a7d7   ; su clase
	ld c,a			;a7d8
	dec a			;a7d9
	add a,a			;a7da   ; por dos: la entrada de la tabla
	push hl			;a7db
	ld hl,0a846h		;a7dc   ; el marco del jefe
	call indexa_palabras		;a7df   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la entrada que le toca
	push hl			;a7e2
	pop iy		;a7e3   ; en IY
	pop hl			;a7e5
	inc e			;a7e6   ; tres bytes adelante: la posicion
	inc e			;a7e7
	inc e			;a7e8
	ld a,(de)			;a7e9
	call cabe_en_el_marco		;a7ea   ; el horizontal
	jr nc,L_A801		;a7ed   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call cabe_en_vertical		;a7ef   ; y el vertical
	jr nc,L_A801		;a7f2
	push bc			;a7f4
	ld a,(0ebc0h)		;a7f5   ; que jugador disparo
	ld b,a			;a7f8
	push hl			;a7f9
	call le_dan_al_jefe		;a7fa
	pop hl			;a7fd
	pop bc			;a7fe
	and a			;a7ff   ; si el jefe murio, se sale
	ret nz			;a800
L_A801:
	ld a,003h		;a801   ; tres bytes hasta el disparo siguiente
L_A803:
	add a,e			;a803
	ld e,a			;a804
	djnz recorre_los_disparos_del_jugador		;a805
	xor a			;a807   ; y devuelve 0: el jefe sigue vivo
	ret			;a808
le_dan_al_jefe:
	push ix		;a809
	pop hl			;a80b   ; el hueco del disparo
	call apaga_cuatro_sprites		;a80c   ; el disparo se gasta
	ld hl,0e335h		;a80f   ; la vida del jefe
	dec (hl)			;a812
	jr z,L_A81C		;a813   ; y al llegar a cero, se acabo
	ld a,087h		;a815
	call 0c82bh		;a817   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	xor a			;a81a   ; y devuelve 0
	ret			;a81b
L_A81C:
	push bc			;a81c   ; quien disparo, a salvo
	call marca_al_jefe_para_apagar		;a81d   ; el jefe revienta
	pop bc			;a820
	dec c			;a821   ; con C a 3, van agarradas
	dec c			;a822
	dec c			;a823
	ld a,b			;a824
	ld bc,00100h		;a825   ; y da 100 puntos
	jr z,L_A832		;a828
	dec a			;a82a   ; con C a 1
	jr nz,L_A837		;a82b
	call suma_al_primero		;a82d
	jr L_A83A		;a830   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_A832:
	push bc			;a832   ; los puntos, a salvo para el segundo reparto
	call suma_al_primero		;a833
	pop bc			;a836
L_A837:
	call suma_al_segundo		;a837
L_A83A:
	xor a			;a83a   ; la musica de fondo, fuera
	ld (0e05dh),a		;a83b
	ld a,02bh		;a83e   ; con la del jefe muerto
	call 0c82bh		;a840
	ld a,001h		;a843   ; y devuelve 1
	ret			;a845

; ----------------------------------------------------------------------
; DATOS marco_del_enemigo_del_jefe: Y la tercera pareja de la misma tabla, la
;   de 0xA7DC
;   0xa846..0xa852  (12 bytes)
DATA_marco_del_enemigo_del_jefe:
	defb 003h	; a846
	defb 013h	; a847
	defb 003h	; a848
	defb 022h	; a849
	defb 003h	; a84a
	defb 013h	; a84b
	defb 009h	; a84c
	defb 029h	; a84d
	defb 007h	; a84e
	defb 017h	; a84f
	defb 007h	; a850
	defb 027h	; a851

; ======================================================================
; CODIGO 0xa852..0xab13  (705 bytes)
; ======================================================================


mira_las_naves_contra_el_jefe:
	ld a,(0e077h)		;a852   ; el primer jugador, vivo
	rra			;a855   ; el bit 0: le queda partida
	jr nc,L_A86B		;a856
	call el_uno_tiene_bomba		;a858   ; y no puede estar muriendose
	jr nz,L_A86B		;a85b
	ld a,(0e097h)		;a85d   ; con la nave recien nacida no cuenta
	and a			;a860
	jr nz,L_A86B		;a861
	call donde_esta_la_nave_uno		;a863
	ld c,001h		;a866   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call choca_con_el_jefe		;a868
L_A86B:
	call es_el_segundo_jugador		;a86b   ; con dos jugadores
	ret z			;a86e
	ld a,(0e077h)		;a86f   ; el segundo, vivo
	rra			;a872
	rra			;a873
	ret nc			;a874
	call el_dos_tiene_bomba		;a875
	ret nz			;a878
	ld a,(0e098h)		;a879   ; y sin estrenar no choca
	and a			;a87c
	ret nz			;a87d
	call donde_esta_la_nave_dos		;a87e
	ld c,002h		;a881
choca_con_el_jefe:
	ld de,0e336h		;a883   ; si no hay jefe, nada
	ld a,(de)			;a886
	and a			;a887
	ret z			;a888
	ld a,e			;a889   ; quince bytes atras: la posicion del jefe
	sub 00fh		;a88a
	ld e,a			;a88c
	ld a,(de)			;a88d   ; su horizontal
	inc e			;a88e
	inc e			;a88f
	add a,00fh		;a890   ; el marco: 0x1F horizontal
	sub l			;a892   ; menos la de la nave
	cp 01fh		;a893
	ret nc			;a895
	ld a,(de)			;a896   ; y su vertical
	add a,009h		;a897   ; y 0x19 vertical
	sub h			;a899
	cp 019h		;a89a
	ret nc			;a89c

; ----------------------------------------------------------------------
; SE MUERE LA NAVE. Aqui llega todo lo que la mata: el choque con un enemigo, con el jefe o con un disparo. Se enciende su bit en (0xE078) -que es lo que hace que 0x5E44 la mande a la rutina de la explosion-, se le quitan las armas, se le tira la bomba y, si era el ultimo con vidas, se calla la musica y suena el final.
; ----------------------------------------------------------------------
se_muere_la_nave:
	ld a,c			;a89d   ; el jugador que se muere
	dec a			;a89e   ; a que jugador
	ld de,0e348h		;a89f   ; su bomba
	ld hl,0e085h		;a8a2   ; y su cuenta de explosion
	ld ix,0e08bh		;a8a5   ; y su marca de bomba
	jr z,L_A8B1		;a8a9
	ld de,0e340h		;a8ab   ; las del segundo, todas un byte mas alla
	inc l			;a8ae
	inc ix		;a8af
L_A8B1:
	ld (hl),03ch		;a8b1   ; 0x3C cuadros de explosion
	ex de,hl			;a8b3
	call apaga_la_bomba		;a8b4   ; la bomba se pierde
	ld (ix+000h),000h		;a8b7   ; y la marca de bomba, a cero
	ld a,(0e078h)		;a8bb   ; y se apunta que se esta muriendo
	or c			;a8be
	ld (0e078h),a		;a8bf
	ld a,c			;a8c2   ; solo el primer jugador
	dec a			;a8c3
	jr nz,L_A8CA		;a8c4
	xor a			;a8c6
	ld (0e364h),a		;a8c7   ; el contador de campanas, a cero
L_A8CA:
	ld hl,0e083h		;a8ca
	ld a,(hl)			;a8cd
	and 00fh		;a8ce   ; se le quitan las armas
	ld (hl),a			;a8d0
	inc l			;a8d1   ; y las del otro tambien
	ld a,(hl)			;a8d2
	and 00fh		;a8d3
	ld (hl),a			;a8d5
	ld a,(0e077h)		;a8d6   ; cuantos jugadores quedan
	dec a			;a8d9   ; si queda algun jugador vivo
	jr z,L_A8FB		;a8da
	dec a			;a8dc
	jr z,L_A8FB		;a8dd
	ld a,(0e070h)		;a8df   ; o vidas
	ld hl,0e073h		;a8e2
	or (hl)			;a8e5   ; juntas
	jr nz,L_A8F8		;a8e6
	ld hl,0e078h		;a8e8
	dec c			;a8eb   ; si murio el segundo
	jr nz,L_A8F4		;a8ec
	bit 1,(hl)		;a8ee   ; se mira el bit del primero
	jr nz,L_A8FB		;a8f0
	jr L_A8F8		;a8f2
L_A8F4:
	bit 0,(hl)		;a8f4   ; y al reves
	jr nz,L_A8FB		;a8f6
L_A8F8:
	jp L_5FE3		;a8f8   ; solo cambia la musica
L_A8FB:
	ld a,(0e070h)		;a8fb
	ld hl,0e073h		;a8fe   ; las del otro
	or (hl)			;a901   ; si queda alguna, sigue la partida
	jr nz,L_A8F8		;a902
	ld (0e05dh),a		;a904   ; y si no, se calla
	ld a,031h		;a907   ; y suena el final
	jp 0c82bh		;a909   ; DISCO: al gancho (pide_1) en vez de `jp pide_un_sonido_si_se_juega`
mueve_los_grandes:
	ld hl,0e3b0h		;a90c   ; los cinco enemigos grandes
	ld b,005h		;a90f   ; los cinco huecos
L_A911:
	push bc			;a911
	push hl			;a912
	ld a,(hl)			;a913   ; la clase
	and a			;a914   ; hueco vacio, se salta
	jr z,L_A952		;a915
	inc l			;a917
	ld a,(hl)			;a918   ; y cada clase tiene su tamano
	dec a			;a919
	ld de,00700h		;a91a   ; la clase 1 mide 7 de alto
	jr z,L_A93B		;a91d
	dec a			;a91f
	ld de,00905h		;a920   ; la 2, 9 por 5
	jr z,L_A93B		;a923
	dec a			;a925
	ld de,00a0ah		;a926   ; la 3, 10 por 10
	jr z,L_A93B		;a929
	dec a			;a92b   ; la 4
	jr z,L_A940		;a92c
	dec a			;a92e   ; la 5
	jr z,L_A945		;a92f
	cp 005h		;a931   ; las 5 y 6
	jr c,L_A94A		;a933
	cp 007h		;a935   ; y las de 7 arriba
	jr c,L_A94F		;a937
	jr L_A952		;a939   ; y las demas no se mueven
L_A93B:
	call el_grande_que_baja		;a93b   ; las tres primeras bajan y disparan
	jr L_A952		;a93e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_A940:
	call el_grande_que_serpentea		;a940   ; la 4 serpentea
	jr L_A952		;a943
L_A945:
	call el_grande_que_late		;a945   ; la 5 late
	jr L_A952		;a948
L_A94A:
	call el_grande_quieto		;a94a   ; las 5 y 6 se quedan quietas
	jr L_A952		;a94d
L_A94F:
	call el_grande_que_se_apaga		;a94f   ; y las de 7 arriba se estan apagando
L_A952:
	pop hl			;a952
	pop bc			;a953
	ld de,00010h		;a954   ; dieciseis bytes hasta el siguiente
	add hl,de			;a957
	djnz L_A911		;a958
	ld de,0e3f0h		;a95a   ; y ahora, a dibujarlos
	ld b,005h		;a95d   ; los cinco

; ----------------------------------------------------------------------
; LOS GRANDES SE DIBUJAN CON CASILLAS, NO CON SPRITES. Un enemigo grande no cabe en un sprite de 16x16, asi que se pinta escribiendo casillas en el buffer de la pantalla: 0xA967 saca su guion de la tabla de 0xACCB del cartucho, 0xA981 convierte su fila en un desplazamiento -cinco `add hl,hl`, o sea por 32- y los cuatro `ldi` escriben dos casillas arriba y dos 0x1E mas alla, o sea justo debajo. Cuatro casillas por cuadro.
; ----------------------------------------------------------------------
coloca_los_grandes:
	ld a,(de)			;a95f   ; la clase
	dec a			;a960   ; solo la clase 1 se dibuja asi
	jr nz,L_A9A1		;a961
	push de			;a963
	inc e			;a964
	ld a,(de)			;a965   ; el dibujo que le toca
	dec a			;a966
	ld hl,0ac0bh		;a967   ; la tabla de guiones
	call indexa_palabras		;a96a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la entrada de la tabla
	ld a,(hl)			;a96d   ; y el guion que sale de ella
	inc hl			;a96e
	ld h,(hl)			;a96f
	ld l,a			;a970
	inc e			;a971
	inc e			;a972
	inc e			;a973
	ld a,(de)			;a974   ; el paso
	dec a			;a975
	add a,a			;a976   ; por dos
	call indexa_palabras		;a977   ; el paso dentro del guion
	ex de,hl			;a97a
	dec l			;a97b   ; la columna
	ld c,(hl)			;a97c
	dec l			;a97d
	ld l,(hl)			;a97e   ; y la fila
	ld h,000h		;a97f
	add hl,hl			;a981   ; la fila, por 32
	add hl,hl			;a982
	add hl,hl			;a983
	add hl,hl			;a984
	add hl,hl			;a985
	push de			;a986
	ld de,0ec00h		;a987   ; y el buffer de la pantalla
	add hl,de			;a98a
	pop de			;a98b
	ex de,hl			;a98c
	ld a,c			;a98d   ; mas la columna
	call suma_a_a_de		;a98e
	ld c,0ffh		;a991   ; sin mascara
	ldi		;a993   ; dos casillas arriba
	ldi		;a995
	ld a,01eh		;a997   ; y una fila mas abajo
	call suma_a_a_de		;a999
	ldi		;a99c
	ldi		;a99e   ; las otras dos
	pop de			;a9a0
L_A9A1:
	ld a,e			;a9a1
	sub 010h		;a9a2   ; 0x10 bytes atras: el grande anterior
	ld e,a			;a9a4
	djnz coloca_los_grandes		;a9a5
	ret			;a9a7
saca_las_oleadas:
	ld a,(0e3a1h)		;a9a8   ; mientras no toque esperar
	and a			;a9ab   ; con espera pendiente, nada
	ret nz			;a9ac
	call saca_una_oleada		;a9ad   ; y mientras no haya, se sacan seguidas
	jr saca_las_oleadas		;a9b0
saca_una_oleada:
	ld hl,0e3a0h		;a9b2   ; la oleada siguiente
	inc (hl)			;a9b5   ; uno mas
	ld a,(hl)			;a9b6
	ld c,a			;a9b7
	ld hl,0ab13h		;a9b8   ; lo que hay que esperar hasta la de despues
	call suma_a_a_hl		;a9bb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la tabla de esperas
	ld a,(hl)			;a9be
	ld (0e3a1h),a		;a9bf
	ld de,0ab87h		;a9c2   ; y la formacion que toca
	ld l,c			;a9c5
	ld h,000h		;a9c6
	add hl,de			;a9c8   ; la entrada que le toca
	ld a,(hl)			;a9c9
	and a			;a9ca   ; con cero, no hay oleada
	ret z			;a9cb
	and 0f0h		;a9cc   ; el nibble alto: la clase
	rra			;a9ce   ; por dos, y luego se corre a la derecha
	rra			;a9cf
	rra			;a9d0
	inc a			;a9d1   ; mas uno: la clase de verdad
	ld c,a			;a9d2
	ld a,(hl)			;a9d3   ; el mismo byte otra vez
	and 008h		;a9d4   ; el bit 3 pide segunda vuelta
	jr z,L_A9DE		;a9d6
	ld a,(0e076h)		;a9d8   ; y en la primera no sale
	and 0f0h		;a9db   ; el nibble alto del escenario dice la vuelta
	ret z			;a9dd
L_A9DE:
	ld a,(hl)			;a9de
	and 007h		;a9df   ; los tres bits bajos: el recorrido
	ld l,a			;a9e1
	ld h,000h		;a9e2
	ld e,l			;a9e4
	ld d,h			;a9e5
	add hl,hl			;a9e6   ; por tres, que es lo que ocupa cada uno
	add hl,de			;a9e7
	ld de,0abfch		;a9e8
	add hl,de			;a9eb
	ld de,0e3b0h		;a9ec
	ld b,005h		;a9ef   ; los cinco huecos de enemigo grande
L_A9F1:
	ld a,(de)			;a9f1
	and a			;a9f2
	jr z,monta_el_grande		;a9f3   ; se busca uno libre
	ld a,010h		;a9f5
	add a,e			;a9f7
	ld e,a			;a9f8
	djnz L_A9F1		;a9f9
	ret			;a9fb
monta_el_grande:
	ld b,c			;a9fc   ; la clase, en B
	ld c,0ffh		;a9fd   ; sin recorrido todavia
	ld a,001h		;a9ff   ; el hueco, ocupado
	ld (de),a			;aa01   ; y ahi nace
	inc e			;aa02
	ldi		;aa03   ; con su recorrido
	xor a			;aa05   ; sin paso
	ld (de),a			;aa06
	inc e			;aa07
	ld a,b			;aa08
	ld (de),a			;aa09   ; y su clase
	inc e			;aa0a
	ld a,001h		;aa0b   ; y en marcha
	ld (de),a			;aa0d
	inc e			;aa0e
	inc e			;aa0f   ; dos bytes adelante
	ld a,b			;aa10   ; la clase otra vez
	rla			;aa11   ; por ocho: el dibujo
	rla			;aa12
	rla			;aa13
	ld (de),a			;aa14
	inc e			;aa15   ; dos bytes adelante
	inc e			;aa16
	ldi		;aa17   ; y donde nace
	ldi		;aa19   ; la vertical
	ret			;aa1b
el_grande_que_serpentea:
	ld a,004h		;aa1c   ; la posicion
	add a,l			;aa1e   ; cuatro bytes adelante
	ld l,a			;aa1f
	ld a,(hl)			;aa20
	add a,009h		;aa21   ; nueve pixeles a la derecha
	ld e,a			;aa23   ; la horizontal, en E
	inc l			;aa24
	ld a,(hl)			;aa25
	add a,006h		;aa26   ; y seis mas abajo
	ld d,a			;aa28   ; y la vertical, en D
	inc l			;aa29   ; tres mas: la cuenta
	inc l			;aa2a
	inc l			;aa2b
	dec (hl)			;aa2c   ; la cuenta del recorrido
	ld a,(hl)			;aa2d
	cp 030h		;aa2e   ; en 0x30, 0x20 y 0x10 dispara
	jr z,el_grande_que_dispara		;aa30
	cp 028h		;aa32   ; y en 0x28 y 0x18 cambia de paso
	jr z,el_grande_de_paso_uno		;aa34
	cp 020h		;aa36
	jr z,el_grande_que_dispara		;aa38
	cp 018h		;aa3a
	jr z,el_grande_de_paso_uno		;aa3c
	cp 010h		;aa3e
	jr z,el_grande_que_dispara		;aa40
	and a			;aa42
	jr z,se_para_el_grande		;aa43   ; acabada la cuenta, se para
	jr avanza_el_grande		;aa45   ; y si no, sigue como iba
el_grande_que_baja:
	ld a,004h		;aa47
	add a,l			;aa49   ; cuatro bytes adelante
	ld l,a			;aa4a
	ld a,(hl)			;aa4b
	add a,e			;aa4c   ; su velocidad
	ld e,a			;aa4d
	inc l			;aa4e
	ld a,(hl)			;aa4f
	add a,d			;aa50   ; y la vertical igual
	ld d,a			;aa51
	inc l			;aa52   ; tres mas: la cuenta
	inc l			;aa53
	inc l			;aa54
	dec (hl)			;aa55   ; y su cuenta
	jr z,se_para_el_grande		;aa56
	ld a,(hl)			;aa58
	cp 020h		;aa59   ; en 0x20 dispara
	jr z,el_grande_que_dispara		;aa5b
avanza_el_grande:
	ld a,l			;aa5d
	sub 007h		;aa5e   ; siete bytes atras: el bloque
	ld l,a			;aa60
	jp pon_el_dibujo_del_grande		;aa61
se_para_el_grande:
	dec l			;aa64   ; la clase vuelve a su valor de reposo
	ld a,(hl)			;aa65   ; la clase original
	inc l			;aa66
	ld (hl),a			;aa67   ; al byte del paso
el_grande_de_paso_uno:
	ld a,l			;aa68
	sub 005h		;aa69   ; cinco bytes atras
	ld l,a			;aa6b
	ld (hl),001h		;aa6c   ; paso uno
	dec l			;aa6e   ; dos atras: la posicion
	dec l			;aa6f
	jr pon_el_dibujo_del_grande		;aa70
el_grande_que_dispara:
	ld a,l			;aa72
	sub 005h		;aa73   ; cinco bytes atras
	ld l,a			;aa75
	ld (hl),002h		;aa76   ; paso dos
	dec l			;aa78
	dec l			;aa79
	call pon_el_dibujo_del_grande		;aa7a
	jp busca_hueco_de_disparo		;aa7d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y suelta un disparo
el_grande_que_late:
	inc l			;aa80   ; tres bytes adelante
	inc l			;aa81
	inc l			;aa82
	ld c,(hl)			;aa83   ; la clase
	inc l			;aa84   ; tres mas: la cuenta
	inc l			;aa85
	inc l			;aa86
	dec c			;aa87   ; solo la clase 1 late
	jr nz,L_AA93		;aa88
	dec (hl)			;aa8a   ; su cuenta
	ret nz			;aa8b
	ld a,089h		;aa8c   ; con su ruido
	call 0c82bh		;aa8e   ; DISCO: al gancho (pide_1) en vez de `call pide_un_sonido_si_se_juega`
	ld (hl),011h		;aa91   ; y 0x11 cuadros de latido
L_AA93:
	dec (hl)			;aa93   ; la cuenta del latido
	jr z,L_AAA6		;aa94
	ld a,(hl)			;aa96
	and 004h		;aa97   ; el bit 2: alterna los dos dibujos
	ld c,002h		;aa99   ; con el dibujo 2
	jr nz,L_AA9E		;aa9b
	inc c			;aa9d   ; o el 3
L_AA9E:
	dec l			;aa9e   ; el paso, tres bytes atras
	dec l			;aa9f
	dec l			;aaa0
	ld (hl),c			;aaa1
	dec l			;aaa2
	dec l			;aaa3
	jr pon_el_dibujo_del_grande		;aaa4
L_AAA6:
	ld a,(0e3a2h)		;aaa6   ; el contador del recorrido largo
	inc a			;aaa9
	ld (0e3a2h),a		;aaaa
	cp 008h		;aaad   ; en el octavo paso
	jr z,elige_el_grande_final		;aaaf
	cp 010h		;aab1   ; en el 0x10 pasa a la clase 8
	ld c,008h		;aab3
	jr z,L_AAC2		;aab5
	sub 018h		;aab7   ; y en el 0x18 vuelve a empezar con la 9
	ld c,006h		;aab9
	jr nz,L_AAC2		;aabb
	ld (0e3a2h),a		;aabd
	ld c,009h		;aac0
L_AAC2:
	ld a,l			;aac2   ; seis bytes atras: la clase
	sub 006h		;aac3   ; seis bytes atras
	ld l,a			;aac5
	ld (hl),c			;aac6   ; se le cambia
	inc l			;aac7   ; tres bytes adelante
	inc l			;aac8
	inc l			;aac9
	ld (hl),001h		;aaca   ; y se le da un paso
	ld a,l			;aacc
	add a,004h		;aacd   ; cuatro mas: las velocidades
	ld l,a			;aacf
	xor a			;aad0   ; con las dos velocidades a cero
	ld (hl),a			;aad1
	inc l			;aad2   ; y la otra
	ld (hl),a			;aad3
	ld a,l			;aad4
	sub 007h		;aad5   ; siete atras: la clase
	ld l,a			;aad7
	jr pon_el_dibujo_del_grande		;aad8
elige_el_grande_final:
	call es_el_segundo_jugador		;aada   ; con dos jugadores
	ld c,006h		;aadd   ; el grande 6
	jr nz,L_AAC2		;aadf
	ld a,(0e083h)		;aae1   ; o con armas puestas
	and 00ah		;aae4
	jr nz,L_AAC2		;aae6
	ld c,007h		;aae8   ; sale el de la clase 7
	jr L_AAC2		;aaea
el_grande_quieto:
	inc l			;aaec
pon_el_dibujo_del_grande:
	ld a,(hl)			;aaed   ; las clases 0 y 1 no se ven
	cp 002h		;aaee
	ld c,0e0h		;aaf0
	jr c,L_AAFA		;aaf2
	sub 002h		;aaf4   ; y las demas, por ocho: cuatro casillas por dibujo
	add a,a			;aaf6
	add a,a			;aaf7
	add a,a			;aaf8
	ld c,a			;aaf9
L_AAFA:
	inc l			;aafa
	inc l			;aafb
	inc l			;aafc
	ld (hl),c			;aafd
	ret			;aafe
el_grande_que_se_apaga:
	ld a,006h		;aaff
	add a,l			;ab01
	ld l,a			;ab02
	dec (hl)			;ab03   ; su cuenta
	jr z,L_AB0C		;ab04
	ld a,l			;ab06
	sub 005h		;ab07
	ld l,a			;ab09
	jr pon_el_dibujo_del_grande		;ab0a
L_AB0C:
	ld a,l			;ab0c
	sub 007h		;ab0d
	ld l,a			;ab0f
	jp borra_dieciseis		;ab10   ; y al acabarse se borra

; ----------------------------------------------------------------------
; DATOS niveles_de_la_oleada: 0xA9B8 indexa aqui con (0xE3A0), que cuenta
;   oleadas, y lo que saca va a (0xE3A1)
;   0xab13..0xab87  (116 bytes)
DATA_niveles_de_la_oleada:
	defb 004h	; ab13
	defb 00ch	; ab14
	defb 00eh	; ab15
	defb 004h	; ab16
	defb 015h	; ab17
	defb 015h	; ab18
	defb 00dh	; ab19
	defb 000h	; ab1a
	defb 016h	; ab1b
	defb 00dh	; ab1c
	defb 02ah	; ab1d
	defb 004h	; ab1e
	defb 005h	; ab1f
	defb 01dh	; ab20
	defb 050h	; ab21
	defb 00dh	; ab22
	defb 000h	; ab23
	defb 010h	; ab24
	defb 000h	; ab25
	defb 016h	; ab26
	defb 00ch	; ab27
	defb 012h	; ab28
	defb 008h	; ab29
	defb 011h	; ab2a
	defb 00ah	; ab2b
	defb 009h	; ab2c
	defb 013h	; ab2d
	defb 005h	; ab2e
	defb 016h	; ab2f
	defb 00ch	; ab30
	defb 01ah	; ab31
	defb 000h	; ab32
	defb 016h	; ab33
	defb 004h	; ab34
	defb 03ah	; ab35
	defb 000h	; ab36
	defb 002h	; ab37
	defb 01ah	; ab38
	defb 014h	; ab39
	defb 006h	; ab3a
	defb 021h	; ab3b
	defb 00bh	; ab3c
	defb 00ah	; ab3d
	defb 014h	; ab3e
	defb 013h	; ab3f
	defb 00dh	; ab40
	defb 008h	; ab41
	defb 018h	; ab42
	defb 00ch	; ab43
	defb 010h	; ab44
	defb 012h	; ab45
	defb 010h	; ab46
	defb 018h	; ab47
	defb 006h	; ab48
	defb 007h	; ab49
	defb 05ch	; ab4a
	defb 00eh	; ab4b
	defb 00ah	; ab4c
	defb 006h	; ab4d
	defb 008h	; ab4e
	defb 010h	; ab4f
	defb 000h	; ab50
	defb 014h	; ab51
	defb 00ah	; ab52
	defb 015h	; ab53
	defb 00bh	; ab54
	defb 011h	; ab55
	defb 002h	; ab56
	defb 01ch	; ab57
	defb 00dh	; ab58
	defb 010h	; ab59
	defb 00ch	; ab5a
	defb 010h	; ab5b
	defb 00eh	; ab5c
	defb 00ch	; ab5d
	defb 059h	; ab5e
	defb 01bh	; ab5f
	defb 01bh	; ab60
	defb 00ch	; ab61
	defb 002h	; ab62
	defb 005h	; ab63
	defb 00bh	; ab64
	defb 00dh	; ab65
	defb 014h	; ab66
	defb 00bh	; ab67
	defb 00ch	; ab68
	defb 000h	; ab69
	defb 036h	; ab6a
	defb 00bh	; ab6b
	defb 00bh	; ab6c
	defb 005h	; ab6d
	defb 003h	; ab6e
	defb 006h	; ab6f
	defb 007h	; ab70
	defb 009h	; ab71
	defb 005h	; ab72
	defb 003h	; ab73
	defb 006h	; ab74
	defb 016h	; ab75
	defb 004h	; ab76
	defb 004h	; ab77
	defb 000h	; ab78
	defb 00dh	; ab79
	defb 009h	; ab7a
	defb 004h	; ab7b
	defb 004h	; ab7c
	defb 018h	; ab7d
	defb 002h	; ab7e
	defb 004h	; ab7f
	defb 010h	; ab80
	defb 004h	; ab81
	defb 008h	; ab82
	defb 002h	; ab83
	defb 003h	; ab84
	defb 018h	; ab85
	defb 0ffh	; ab86

; ----------------------------------------------------------------------
; DATOS formaciones: 0xAA82 del cartucho indexa aqui con el mismo contador: el
;   nibble alto elige la clase y el bajo, el recorrido
;   0xab87..0xabfc  (117 bytes)
DATA_formaciones:
	defb 000h	; ab87
	defb 000h	; ab88
	defb 0d1h	; ab89
	defb 0bah	; ab8a
	defb 0cah	; ab8b
	defb 0d1h	; ab8c
	defb 0d1h	; ab8d
	defb 0bah	; ab8e
	defb 0cah	; ab8f
	defb 0c1h	; ab90
	defb 0c1h	; ab91
	defb 0d1h	; ab92
	defb 0c1h	; ab93
	defb 0dah	; ab94
	defb 0b1h	; ab95
	defb 0c1h	; ab96
	defb 031h	; ab97
	defb 041h	; ab98
	defb 031h	; ab99
	defb 08ch	; ab9a
	defb 091h	; ab9b
	defb 051h	; ab9c
	defb 0b1h	; ab9d
	defb 08bh	; ab9e
	defb 071h	; ab9f
	defb 01ch	; aba0
	defb 051h	; aba1
	defb 061h	; aba2
	defb 031h	; aba3
	defb 0d1h	; aba4
	defb 0d1h	; aba5
	defb 011h	; aba6
	defb 031h	; aba7
	defb 09bh	; aba8
	defb 011h	; aba9
	defb 05ch	; abaa
	defb 07ch	; abab
	defb 08ch	; abac
	defb 0abh	; abad
	defb 072h	; abae
	defb 082h	; abaf
	defb 0a2h	; abb0
	defb 0a4h	; abb1
	defb 062h	; abb2
	defb 0a2h	; abb3
	defb 062h	; abb4
	defb 0d4h	; abb5
	defb 0b2h	; abb6
	defb 062h	; abb7
	defb 0c2h	; abb8
	defb 0a2h	; abb9
	defb 064h	; abba
	defb 054h	; abbb
	defb 0a2h	; abbc
	defb 05bh	; abbd
	defb 022h	; abbe
	defb 0dah	; abbf
	defb 0cah	; abc0
	defb 03bh	; abc1
	defb 08ch	; abc2
	defb 042h	; abc3
	defb 034h	; abc4
	defb 044h	; abc5
	defb 014h	; abc6
	defb 084h	; abc7
	defb 0a2h	; abc8
	defb 042h	; abc9
	defb 0d4h	; abca
	defb 074h	; abcb
	defb 042h	; abcc
	defb 042h	; abcd
	defb 092h	; abce
	defb 0d2h	; abcf
	defb 0c2h	; abd0
	defb 034h	; abd1
	defb 0a4h	; abd2
	defb 034h	; abd3
	defb 033h	; abd4
	defb 03ah	; abd5
	defb 0dch	; abd6
	defb 0dch	; abd7
	defb 023h	; abd8
	defb 023h	; abd9
	defb 023h	; abda
	defb 023h	; abdb
	defb 023h	; abdc
	defb 054h	; abdd
	defb 093h	; abde
	defb 033h	; abdf
	defb 023h	; abe0
	defb 0a3h	; abe1
	defb 0d3h	; abe2
	defb 033h	; abe3
	defb 093h	; abe4
	defb 013h	; abe5
	defb 0ach	; abe6
	defb 0dch	; abe7
	defb 0c2h	; abe8
	defb 092h	; abe9
	defb 084h	; abea
	defb 0c4h	; abeb
	defb 04ah	; abec
	defb 09ah	; abed
	defb 084h	; abee
	defb 08ah	; abef
	defb 0c4h	; abf0
	defb 044h	; abf1
	defb 0d3h	; abf2
	defb 0b2h	; abf3
	defb 044h	; abf4
	defb 0a4h	; abf5
	defb 0e4h	; abf6
	defb 084h	; abf7
	defb 043h	; abf8
	defb 024h	; abf9
	defb 033h	; abfa
	defb 000h	; abfb

; ----------------------------------------------------------------------
; DATOS recorridos: Ocho grupos de tres bytes que 0xA9E8 reparte entre los
;   cinco enemigos grandes
;   0xabfc..0xac0b  (15 bytes)
DATA_recorridos:
	defb 000h,000h,000h	; abfc
	defb 001h,0c0h,080h	; abff
	defb 002h,090h,060h	; ac02
	defb 003h,060h,040h	; ac05
	defb 004h,080h,080h	; ac08

; ----------------------------------------------------------------------
; DATOS tabla_de_dibujos_de_los_grandes: Doce punteros a los guiones de aqui
;   abajo, que 0xA967 indexa con la clase del enemigo grande (con sus punteros
;   recolocados)
;   0xac0b..0xac23  (24 bytes)
DATA_tabla_de_dibujos_de_los_grandes:
	defb 021h,0ach,029h,0ach,031h,0ach,039h,0ach,041h,0ach,04dh,0ach,051h,0ach,055h,0ach	; ac0b  !.).1.9.A.M.Q.U.
	defb 059h,0ach,05dh,0ach,061h,0ach,04ah,04bh	; ac1b  Y.].a.JK

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_grandes: Los guiones de casillas de cada enemigo
;   grande: cuatro codigos por dibujo -dos arriba y dos abajo- que 0xA993
;   escribe en el buffer de la pantalla. Un enemigo grande no cabe en un
;   sprite de 16x16, asi que se pinta con la tabla de nombres
;   0xac23..0xac65  (66 bytes)
DATA_dibujos_de_los_grandes:
	defb 04ch,04dh,046h,047h	; ac23
	defb 048h,049h,052h,053h	; ac27
	defb 054h,051h,04eh,04fh	; ac2b
	defb 050h,051h,040h,044h	; ac2f
	defb 042h,045h,040h,041h	; ac33
	defb 042h,043h,072h,073h	; ac37
	defb 074h,075h,070h,071h	; ac3b
	defb 074h,075h,03ch,03dh	; ac3f
	defb 03eh,03fh,068h,069h	; ac43
	defb 06ah,06bh,06ch,06dh	; ac47
	defb 06eh,06fh,055h,056h	; ac4b
	defb 057h,058h,059h,05ah	; ac4f
	defb 05bh,05ch,05dh,05eh	; ac53
	defb 05fh,060h,061h,062h	; ac57
	defb 063h,064h,065h,066h	; ac5b
	defb 061h,061h,067h,066h	; ac5f
	defb 061h,061h	; ac63

; ======================================================================
; CODIGO 0xac65..0xaca0  (59 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LOS CATORCE ENEMIGOS. Cada uno ocupa 0x20 bytes desde 0xE160, y el byte 1 de su bloque dice QUE ES: ese numero entra en la tabla de cuarenta punteros de 0xAD60 del cartucho y de ahi sale la rutina que lo mueve. Los valores 0xFF y 0xFE estan reservados -el primero apaga el hueco y el segundo lo deja quieto-, y por eso 0xAC82 y 0xAC91 hacen dos `inc a` antes de repartir.
; ----------------------------------------------------------------------
mueve_los_catorce:
	ld a,(0e155h)		;ac65   ; con la marca del jefe puesta, se atiende al jefe
	rra			;ac68
	jp c,L_ACF0		;ac69
	ld ix,0e160h		;ac6c   ; los catorce huecos
	ld b,00eh		;ac70   ; de 0x20 bytes cada uno
L_AC72:
	push bc			;ac72
	push ix		;ac73
	ld a,(ix+000h)		;ac75   ; su clase
	ld c,a			;ac78
	and a			;ac79   ; hueco vacio, nada
	jr z,L_AC86		;ac7a
	ld a,(ix+001h)		;ac7c   ; y su comportamiento
	and a			;ac7f
	jr z,L_AC86		;ac80
	inc a			;ac82
	call nz,le_toca_a_este_enemigo		;ac83
L_AC86:
	pop ix		;ac86   ; 0x20 bytes hasta el enemigo siguiente
	ld de,00020h		;ac88
	add ix,de		;ac8b
	pop bc			;ac8d
	djnz L_AC72		;ac8e
	ret			;ac90
le_toca_a_este_enemigo:
	inc a			;ac91   ; y 0xFE, que se esta muriendo
	jp z,revienta_el_enemigo		;ac92
	inc (ix+010h)		;ac95   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | un cuadro mas de vida
	call cuenta_para_disparar		;ac98   ; se coloca
	ld a,c			;ac9b
	dec a			;ac9c
	call reparte_por_tabla		;ac9d   ; y se le da su vuelta

; ----------------------------------------------------------------------
; DATOS tabla_de_los_cuarenta_enemigos: Los cuarenta comportamientos que
;   reparte el `call 40ABh` de 0xAD5D del cartucho, con (ix+1) de indice (con
;   69 bytes distintos del cartucho)
;   0xaca0..0xacf0  (80 bytes)
DATA_tabla_de_los_cuarenta_enemigos:
	defb 094h,0b3h,0bah,0b3h,034h,0b7h,084h,0b1h,0d1h,0b2h,0b2h,0b5h,0d2h,0b1h,000h,0b3h	; aca0  ....4...........	DISCO: datos distintos del cartucho (datos tabla_de_los_cuarenta_enemigos) (desde 0xACA6, 2 bytes)
	defb 09dh,0b0h,0d3h,0b3h,026h,0b6h,06ah,0afh,095h,0b0h,0b4h,0afh,0ddh,0afh,060h,0b2h	; acb0  ....&.j.......`.	DISCO: datos distintos del cartucho (datos tabla_de_los_cuarenta_enemigos) (desde 0xACBE, 26 bytes)
	defb 0e3h,0b0h,069h,0b2h,051h,0b1h,080h,0b2h,05fh,0b3h,0a8h,0b2h,00eh,0b5h,0e4h,0b6h	; acc0  ..i.Q..._.......
	defb 05dh,0b7h,026h,0b1h,08bh,0b3h,02ah,0b4h,0f2h,0b4h,01ch,0b0h,02ah,0b7h,0edh,0b6h	; acd0  ].&...*.....*...	DISCO: datos distintos del cartucho (datos tabla_de_los_cuarenta_enemigos) (desde 0xACDC, 2 bytes)
	defb 010h,0afh,049h,0b4h,0aeh,0b4h,067h,0b4h,083h,0b3h,012h,0b7h,088h,0b4h,034h,0afh	; ace0  ..I...g.......4.	DISCO: datos distintos del cartucho (datos tabla_de_los_cuarenta_enemigos) (desde 0xACE4, 6 bytes)

; ======================================================================
; CODIGO 0xacf0..0xad0c  (28 bytes)
; ======================================================================


L_ACF0:
	ld ix,0e320h		;acf0   ; el jefe tiene su propio bloque
	ld a,(ix+001h)		;acf4
	inc a			;acf7
	ret z			;acf8
	inc a			;acf9
	jr z,$+28		;acfa
	inc (ix+010h)		;acfc
	ld a,(0e07eh)		;acff   ; de la fase 2 en adelante se mueve
	and a			;ad02
	call nz,cuenta_para_disparar		;ad03
	call la_fase_de_uno_a_cinco		;ad06   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call reparte_por_tabla		;ad09   ; y su comportamiento, de cinco

; ----------------------------------------------------------------------
; DATOS tabla_de_los_cinco_jefes: Los cinco del `call 40ABh` de 0xADC9 del
;   cartucho (con 7 bytes distintos del cartucho)
;   0xad0c..0xad16  (10 bytes)
DATA_tabla_de_los_cinco_jefes:
	defb 048h,0b0h,02ch,0b2h,029h,0b3h,001h,0b4h,0c0h,0b6h	; ad0c  H.,.).....	DISCO: datos distintos del cartucho (datos tabla_de_los_cinco_jefes) (desde 0xAD12, 2 bytes)

; ======================================================================
; CODIGO 0xad16..0xadc9  (179 bytes)
; ======================================================================


acaba_la_fase:
	ld hl,0e160h		;ad16   ; los catorce enemigos
	ld de,0e161h		;ad19
	xor a			;ad1c
	ld (hl),a			;ad1d
	ld bc,001bfh		;ad1e   ; se borran de golpe: 0x1C0 bytes
	ldir		;ad21
	ld (ix+016h),a		;ad23
	bit 2,(ix+014h)		;ad26   ; el bit 2 del estado del jefe
	jr z,L_AD2D		;ad2a
	inc a			;ad2c
L_AD2D:
	ld (ix+00ah),a		;ad2d   ; el dibujo que toca
	dec (ix+014h)		;ad30   ; la cuenta del jefe
	jr nz,L_AD71		;ad33   ; mientras dure, nada
	ld hl,0e155h		;ad35   ; y al acabarse, la marca del jefe se apaga
	xor a			;ad38   ; se borra el estado
	ld (hl),a			;ad39
	ld de,0e156h		;ad3a   ; y de ahi arrastra el resto
	ld c,00ah		;ad3d   ; once bytes en total
	ldir		;ad3f
	ld (0e151h),a		;ad41   ; la marca de jefe en pantalla
	ld hl,0e321h		;ad44
	ld (hl),a			;ad47   ; su estado
	inc l			;ad48
	inc l			;ad49
	ld (hl),a			;ad4a   ; su paso
	inc l			;ad4b
	ld (hl),a			;ad4c
	inc l			;ad4d
	call borra_cuatro		;ad4e   ; se limpian sus disparos
	ld (ix+007h),0e0h		;ad51   ; y su sprite se aparta
	inc a			;ad55   ; uno
	ld (0e07ch),a		;ad56   ; la cuenta del final de fase
	ld a,(0e07dh)		;ad59   ; de la fase 0x10 en adelante
	cp 010h		;ad5c   ; la mitad del recorrido
	ld a,030h		;ad5e   ; la espera baja a la mitad
	jr c,L_AD63		;ad60
	rrca			;ad62
L_AD63:
	ld (ix+00eh),a		;ad63
	ld (ix+00fh),a		;ad66
	ld (ix+014h),028h		;ad69   ; y 0x28 cuadros de aviso
	ld (ix+015h),028h		;ad6d
L_AD71:
	call apaga_todos_los_enemigos		;ad71
	jp coloca_al_jefe		;ad74   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
saca_los_disparos_del_jefe:
	ld a,(0e155h)		;ad77
	and 002h		;ad7a   ; el bit 1 del estado del jefe
	ret z			;ad7c
	ld de,0e158h		;ad7d   ; cuantos disparos lleva
	ld b,007h		;ad80   ; siete huecos
	ld a,(de)			;ad82
	cp b			;ad83   ; con siete ya no caben mas
	jr nc,mueve_los_disparos_del_jefe		;ad84
	ld ix,0e160h		;ad86   ; la tabla de disparos del jefe
	ld hl,0e157h		;ad8a   ; la cuenta que decide cuando sale otro
	inc (hl)			;ad8d   ; la cuenta del destello
	push hl			;ad8e
	call la_fase_de_uno_a_cinco		;ad8f   ; la fase, de 1 a 5
	ld hl,0adc9h		;ad92   ; DISCO: al gancho en vez de `ld hl,0ae89h` | y lo que dura cada uno
	call suma_a_a_hl		;ad95   ; se indexa por fase
	ld b,(hl)			;ad98   ; la espera de esta fase
	pop hl			;ad99
	ld a,(hl)			;ad9a
	sub b			;ad9b   ; todavia no toca
	jr nz,mueve_los_disparos_del_jefe		;ad9c
	ld (hl),a			;ad9e   ; la cuenta vuelve a cero
	ld h,a			;ad9f   ; y H tambien
	ld a,(de)			;ada0   ; el hueco que toca, por 0x20
	ld l,a			;ada1
	add hl,hl			;ada2   ; por dos
	add hl,hl			;ada3   ; por cuatro
	add hl,hl			;ada4   ; por ocho
	add hl,hl			;ada5   ; por dieciseis
	add hl,hl			;ada6   ; por treinta y dos
	ex de,hl			;ada7
	add ix,de		;ada8   ; al hueco que toca
	ld (ix+001h),000h		;adaa   ; y ahi nace
	inc (hl)			;adae   ; un disparo mas en el aire
	call pon_la_espera_de_disparo		;adaf
mueve_los_disparos_del_jefe:
	ld b,007h		;adb2   ; los siete disparos
	ld ix,0e160h		;adb4
L_ADB8:
	push bc			;adb8
	ld a,(ix+001h)		;adb9   ; el segundo byte dice si vuela
	inc a			;adbc   ; hueco vacio, se salta
	call nz,mueve_un_disparo_del_jefe		;adbd
	ld de,00020h		;adc0
	add ix,de		;adc3
	pop bc			;adc5
	djnz L_ADB8		;adc6
	ret			;adc8

; ----------------------------------------------------------------------
; DATOS duracion_del_destello: Cinco valores que 0xAE53 del cartucho indexa
;   con 0x4018
;   0xadc9..0xadce  (5 bytes)
DATA_duracion_del_destello:
	defb 004h	; adc9
	defb 00ch	; adca
	defb 010h	; adcb
	defb 004h	; adcc
	defb 00ch	; adcd

; ======================================================================
; CODIGO 0xadce..0xadde  (16 bytes)
; ======================================================================


mueve_un_disparo_del_jefe:
	inc (ix+010h)		;adce   ; un cuadro mas
	ld a,(ix+001h)		;add1
	inc a			;add4
	inc a			;add5
	jr z,$+43		;add6   ; 0xFE quiere decir que se esta apagando
	call la_fase_de_uno_a_cinco		;add8
	call reparte_por_tabla		;addb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS tabla_de_los_cinco_disparos: Los cinco del `call 40ABh` de 0xAE9B del
;   cartucho (con 8 bytes distintos del cartucho)
;   0xadde..0xade8  (10 bytes)
DATA_tabla_de_los_cinco_disparos:
	defb 09dh,0b0h,0d2h,0b1h,000h,0b3h,0d3h,0b3h,026h,0b6h	; adde  ........&.	DISCO: datos distintos del cartucho (datos tabla_de_los_cinco_disparos) (desde 0xADE2, 4 bytes)

; ======================================================================
; CODIGO 0xade8..0xb224  (1084 bytes)
; ======================================================================


cuenta_para_disparar:
	ld a,(ix+00fh)		;ade8   ; la cuenta hasta el proximo disparo
	and a			;adeb
	ret z			;adec
	dec (ix+00fh)		;aded   ; una menos
	push bc			;adf0
	push ix		;adf1
	call z,recarga_la_espera		;adf3   ; y al llegar a cero, dispara
	pop ix		;adf6
	pop bc			;adf8
	ret			;adf9
la_fase_de_uno_a_cinco:
	ld a,(0e076h)		;adfa   ; la fase, de 1 a 5, sin la vuelta
	and 00fh		;adfd
	dec a			;adff
	ret			;ae00
revienta_el_enemigo:
	ld (ix+016h),000h		;ae01   ; el dibujo de la explosion
	ld a,(ix+014h)		;ae05
	and 002h		;ae08
	ld b,034h		;ae0a   ; alternando dos
	jr z,L_AE10		;ae0c
	ld b,038h		;ae0e
L_AE10:
	ld c,00fh		;ae10
	call pon_el_dibujo		;ae12
	dec (ix+014h)		;ae15   ; mientras dure
	ret nz			;ae18
	jr apaga_el_enemigo		;ae19
apaga_ese_enemigo:
	push hl			;ae1b
	pop ix		;ae1c
apaga_el_enemigo:
	ld b,020h		;ae1e   ; los 0x20 bytes del hueco
	push ix		;ae20
	pop hl			;ae22
	ld a,(hl)			;ae23
L_AE24:
	ld (hl),000h		;ae24   ; a cero
	inc l			;ae26
	djnz L_AE24		;ae27
	sub 007h		;ae29   ; las clases 7 a 0x0B se quedan quietas
	cp 005h		;ae2b
	jr c,L_AE33		;ae2d
	ld (ix+001h),0ffh		;ae2f   ; y las demas se apagan del todo
L_AE33:
	ld (ix+007h),0e0h		;ae33   ; sprite fuera
	ld (ix+014h),008h		;ae37
	ret			;ae3b
recarga_la_espera:
	ld a,(ix+000h)		;ae3c   ; la clase 0x21 no recarga
	cp 021h		;ae3f
	ret z			;ae41
	ld a,(ix+00eh)		;ae42   ; y las demas vuelven a su espera
	ld (ix+00fh),a		;ae45
dispara_el_enemigo:
	ld a,(0e07eh)		;ae48
	and a			;ae4b   ; en la fase 1
	jr nz,L_AE56		;ae4c
	ld hl,(0ebf0h)		;ae4e   ; no se dispara hasta pasada la fila 0x60
	ld de,00060h		;ae51
	rst 20h			;ae54
	ret c			;ae55
L_AE56:
	ld d,(ix+009h)		;ae56   ; donde esta el enemigo
	ld e,(ix+007h)		;ae59
busca_hueco_de_disparo:
	ld ix,0e240h		;ae5c   ; los siete disparos del enemigo
	ld h,007h		;ae60
L_AE62:
	ld a,(ix+001h)		;ae62
	inc a			;ae65   ; se busca uno libre
	jr z,L_AE71		;ae66
	ld bc,00020h		;ae68
	add ix,bc		;ae6b
	dec h			;ae6d
	jr nz,L_AE62		;ae6e
	ret			;ae70
L_AE71:
	call apunta_a_la_nave		;ae71   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y se apunta
	ld a,(ix+001h)		;ae74   ; el segundo byte: si esta vivo
	and a			;ae77
	ret nz			;ae78
	ld bc,06c0ah		;ae79   ; con su dibujo
	call pon_el_dibujo		;ae7c
	ld (ix+000h),a		;ae7f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y el hueco queda ocupado
	call apunta_y_avanza		;ae82
	call al_paso_siguiente		;ae85
	ld a,(0e076h)		;ae88   ; la fase
	cp 003h		;ae8b   ; en las fases 1 y 2
	ret nc			;ae8d
	ld a,(ix+003h)		;ae8e   ; los enemigos con el bit 7 se apagan al disparar
	rla			;ae91   ; el bit 7 al acarreo
	ret nc			;ae92
	jp apaga_el_enemigo		;ae93
apunta_a_la_nave:
	call donde_esta_la_nave_uno		;ae96   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | donde esta la nave 1
	call esta_cerca		;ae99   ; si esta cerca, se le dispara
	ret c			;ae9c
	call es_el_segundo_jugador		;ae9d
	jr z,L_AEA9		;aea0
	call donde_esta_la_nave_dos		;aea2   ; y si no, se prueba con la 2
	call esta_cerca		;aea5
	ret c			;aea8
L_AEA9:
	ld (ix+001h),000h		;aea9
	ld b,e			;aead
	ld c,d			;aeae
	call pon_la_posicion		;aeaf   ; el rumbo hacia la nave
	call elige_a_quien_apuntar		;aeb2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; EL AZAR SALE DEL REGISTRO R. El Z80 lleva un contador de refresco que avanza con cada instruccion, y este cartucho lo usa de dado en cinco sitios -aqui, en 0xB20E, 0xB697, 0xBD4C y 0xBD76-. Aqui desvia el disparo del enemigo unos grados a un lado o a otro: el `add a,a` y el `sra a` dejan el valor entre -64 y +63.
; ----------------------------------------------------------------------
	ld a,r		;aeb5   ; el refresco del Z80, que es lo mas parecido a un dado que hay aqui
	add a,a			;aeb7   ; doblado y con signo
	sra a		;aeb8
	add a,(ix+013h)		;aeba   ; se le suma al rumbo
	ld (ix+013h),a		;aebd
	ret			;aec0
esta_cerca:
	ld a,e			;aec1   ; 0x20 arriba y 0x20 abajo: 0x40 de margen
	add a,020h		;aec2
	sub l			;aec4
	cp 040h		;aec5
	ret nc			;aec7
	ld a,d			;aec8
	add a,020h		;aec9
	sub h			;aecb
	cp 040h		;aecc
	ret			;aece
pon_el_dibujo:
	ld (ix+00ah),b		;aecf
	ld (ix+00bh),c		;aed2
	ret			;aed5

; ----------------------------------------------------------------------
; EL BLOQUE DE UN ENEMIGO. Son 0x20 bytes desde 0xE160, y siempre los mismos: (ix+0) el dibujo, (ix+1) la clase -que es el indice en la tabla de cuarenta-, (ix+2,3) la velocidad vertical y (ix+4,5) la horizontal, (ix+6,7) la posicion vertical con su parte fraccionaria y (ix+8,9) la horizontal, (ix+10,11) el patron y el color del sprite, (ix+14) la espera entre disparos, (ix+16) el contador de cuadros y (ix+19) el rumbo en la circunferencia de 256 grados.
; ----------------------------------------------------------------------
mueve_los_enemigos:
	ld b,00eh		;aed6   ; los catorce
	ld ix,0e160h		;aed8
L_AEDC:
	ld a,(ix+001h)		;aedc
	and a			;aedf   ; hueco vacio, nada
	jr z,L_AEE6		;aee0
	inc a			;aee2
	call nz,mueve_uno		;aee3
L_AEE6:
	ld de,00020h		;aee6
	add ix,de		;aee9
	djnz L_AEDC		;aeeb
	ret			;aeed
mueve_uno:
	push ix		;aeee
	call suma_la_velocidad		;aef0   ; la vertical
	inc ix		;aef3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	inc ix		;aef5
	call suma_la_velocidad		;aef7   ; y la horizontal, dos bytes mas alla
	pop ix		;aefa
	ret			;aefc
suma_la_velocidad:
	ld a,(ix+002h)		;aefd   ; la velocidad se suma con su fraccion
	add a,(ix+006h)		;af00
	ld (ix+006h),a		;af03
	ld a,(ix+003h)		;af06
	adc a,(ix+007h)		;af09
	ld (ix+007h),a		;af0c
	ret			;af0f

; ----------------------------------------------------------------------
; LOS CUARENTA COMPORTAMIENTOS. La tabla de 0xAD60 del cartucho reparte por (ix+1), y cada rutina es un enemigo distinto: por donde entra, como se mueve y cuando dispara. Cinco de ellas hacen doble papel -son tambien los disparos del jefe, que la tabla de 0xAE9E del cartucho vuelve a nombrar-, y las cinco de 0xADCC del cartucho son los jefes de fase. Aqui van bautizadas por su numero en la tabla, que es lo unico que se puede afirmar sin jugarse cada una: el comportamiento concreto se lee en su codigo.
; ----------------------------------------------------------------------
comportamiento_32:
	ld bc,03c40h		;af10   ; rebota en el borde de abajo
	ld e,00ah		;af13
	call alterna_cada_ocho		;af15
L_AF18:
	ld a,(ix+007h)		;af18
	sub 0afh		;af1b
	cp 010h		;af1d
	jr nc,L_AF29		;af1f
	ld a,(ix+003h)		;af21
	neg		;af24   ; cambiando el signo de la velocidad
	ld (ix+003h),a		;af26
L_AF29:
	ld a,(ix+009h)		;af29   ; y fuera de la pantalla, se apaga
	sub 008h		;af2c
	cp 0e0h		;af2e
	ret c			;af30
	jp L_B277		;af31
comportamiento_39:
	ld bc,0989ch		;af34   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el dibujo, alternando cada cuatro
	ld e,008h		;af37
	call alterna_cada_cuatro		;af39
	ld b,(ix+001h)		;af3c
	djnz L_AF4C		;af3f
	ld a,(ix+007h)		;af41
	cp 010h		;af44
	ret nc			;af46
	call apunta_y_arranca		;af47
	jr al_paso_siguiente		;af4a
L_AF4C:
	djnz L_AF57		;af4c
	ld a,(ix+010h)		;af4e
	cp 018h		;af51
	ret c			;af53
	jp cambia_el_sentido_vertical		;af54
L_AF57:
	dec b			;af57
	ret nz			;af58
	ld a,(ix+010h)		;af59   ; en el cuadro 0x18
	cp 018h		;af5c
	ret c			;af5e
	call apunta_y_arranca		;af5f   ; apunta y arranca
al_paso_siguiente:		; Pone el contador a cero y sube (ix+1)
	ld (ix+010h),000h		;af62   ; el contador, a cero
	inc (ix+001h)		;af66   ; y al paso siguiente
	ret			;af69
comportamiento_11:
	ld bc,0b008h		;af6a   ; los dos codigos del dibujo
	call pon_el_dibujo		;af6d   ; el dibujo
	ld b,(ix+001h)		;af70   ; el paso
	djnz L_AF8B		;af73   ; paso 2 para abajo
	ld a,(ix+011h)		;af75   ; el bit 0 de sus banderas
	rra			;af78
	ld b,008h		;af79   ; ocho pixeles a un lado
	call nc,niega_bc		;af7b   ; o al otro
	ld a,(ix+013h)		;af7e   ; lo que le falta para la nave
	add a,b			;af81   ; con ese desvio
	sub (ix+009h)		;af82
	cp 004h		;af85   ; con cuatro pixeles de margen
	ret nc			;af87   ; fuera del margen, todavia no
	jp L_B508		;af88   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | y dentro, dispara
L_AF8B:
	djnz L_AFA7		;af8b   ; paso 3 para abajo
	ld a,(ix+011h)		;af8d   ; el bit 0 de sus banderas
	and a			;af90
	ld b,0fdh		;af91   ; y va a un lado o al otro
	call nz,niega_bc		;af93
	ld (ix+005h),b		;af96   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | esa es su velocidad horizontal
	xor a			;af99   ; sin velocidad vertical: se queda a esa altura
	ld h,a			;af9a
	ld l,a			;af9b
	call pon_la_vertical		;af9c
	ld a,(ix+010h)		;af9f   ; y en el cuadro 0x0C
	cp 00ch		;afa2
	ret nz			;afa4
	jr al_paso_siguiente		;afa5
L_AFA7:
	dec b			;afa7   ; paso 3
	ret nz			;afa8
	call baja_veinte		;afa9   ; se lanza
	ld a,(ix+010h)		;afac
	cp 018h		;afaf
	ret nz			;afb1
L_AFB2:
	jr al_paso_siguiente		;afb2
comportamiento_13:
	ld bc,0c0c4h		;afb4   ; los dos dibujos, alternando cada ocho
	ld e,00dh		;afb7
	call alterna_cada_ocho		;afb9
L_AFBC:
	ld b,(ix+001h)		;afbc   ; el paso
	djnz L_AFCD		;afbf   ; paso 2 para abajo
	ld a,(ix+007h)		;afc1   ; y a la altura que le toca
	add a,028h		;afc4   ; 0x28 pixeles de adelanto
	sub (ix+012h)		;afc6   ; contra la altura de destino
	ret c			;afc9   ; antes de llegar, nada
	jp L_B508		;afca   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | y al llegar, dispara
L_AFCD:
	dec b			;afcd   ; segundo paso
	ret nz			;afce
	ld de,00030h		;afcf   ; baja 0x30
	call baja_lo_que_diga_de		;afd2
	ld a,(ix+010h)		;afd5   ; su contador
	cp 030h		;afd8   ; y en el cuadro 0x30, al paso siguiente
	ret nz			;afda
	jr L_AFB2		;afdb
comportamiento_14:
	ld bc,0bc03h		;afdd   ; el dibujo
	call pon_el_dibujo		;afe0
	ld b,(ix+001h)		;afe3   ; el paso
	djnz L_AFF9		;afe6   ; paso 2 para abajo
	ld a,(ix+007h)		;afe8   ; por debajo de la fila 0x30
	cp 030h		;afeb   ; antes de la fila 0x30 no hace nada
	ret c			;afed
	ld a,(ix+013h)		;afee   ; y con la nave a menos de ocho pixeles
	sub (ix+009h)		;aff1   ; menos donde esta
	cp 008h		;aff4
	ret nc			;aff6   ; fuera de esos ocho, tampoco
L_AFF7:
	jr L_AFB2		;aff7
L_AFF9:
	dec b			;aff9   ; segundo paso
	ret nz			;affa
	ld a,(ix+012h)		;affb   ; el bit 0 de sus banderas
	rra			;affe   ; el bit 0 de su segunda bandera
	ld bc,00030h		;afff   ; 0x30 de paso
	jr nc,L_B009		;b002
	call va_a_la_derecha_deprisa		;b004   ; a la derecha, deprisa
	jr L_B00E		;b007   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B009:
	ld e,c			;b009
	ld d,b			;b00a
	call va_a_la_izquierda		;b00b   ; o a la izquierda
L_B00E:
	ld de,00030h		;b00e   ; baja 0x30
	call baja_lo_que_diga_de		;b011
	ld a,(ix+010h)		;b014   ; y en el cuadro 0x28
	cp 028h		;b017
	ret nz			;b019
	jr L_AFF7		;b01a
comportamiento_29:
	ld bc,0c803h		;b01c
	call pon_el_dibujo		;b01f   ; el dibujo
	ld b,(ix+001h)		;b022   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el paso
	djnz L_B045		;b025   ; paso 2 para abajo
	call acerca_en_horizontal		;b027   ; se acerca en horizontal
	ld a,(ix+007h)		;b02a   ; por debajo del borde
	cp 0e0h		;b02d   ; por debajo de 0xE0 no cuenta
	ret nc			;b02f
	cp 038h		;b030   ; o por encima de la fila 0x38
	ret c			;b032
	ld de,00140h		;b033   ; sale hacia abajo
	ld bc,00400h		;b036   ; con velocidad 0x0140 y 0x0400
	ld a,(ix+009h)		;b039   ; por el lado que le toque
	rla			;b03c   ; el bit 7 dice de que lado esta
	call c,niega_bc		;b03d
	call pon_las_dos_velocidades		;b040   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B043:
	jr L_AFF7		;b043
L_B045:
	jp acerca_en_horizontal		;b045   ; y en el segundo paso, solo persigue
jefe_de_la_fase_1:
	ld b,(ix+001h)		;b048
	djnz L_B05B		;b04b   ; paso 2 para abajo
L_B04D:
	inc (ix+007h)		;b04d   ; el jefe baja un pixel por cuadro
	ld a,(ix+007h)		;b050
	cp 024h		;b053   ; hasta la fila 0x24
	call z,al_paso_siguiente		;b055   ; y ahi pasa al paso siguiente
	jp coloca_al_jefe		;b058   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y se dibuja
L_B05B:
	djnz L_B07A		;b05b   ; paso 3 para abajo
	ld de,00018h		;b05d   ; velocidad de entrada 0x0018 y 0x0300
	ld bc,00300h		;b060
	call pon_las_dos_velocidades		;b063
L_B066:
	ld de,03480h		;b066   ; y su destino, la fila 0x34 columna 0x80
pon_el_destino_del_jefe:
	ld (ix+00ch),d		;b069   ; a donde va el jefe
	ld (ix+00dh),e		;b06c   ; el destino horizontal
	ld hl,0e155h		;b06f   ; y la marca de que dispara
	set 1,(hl)		;b072
	ld (ix+016h),001h		;b074   ; y se pone a repartir disparos
	jr L_B043		;b078
L_B07A:
	djnz L_B08D		;b07a   ; paso 3 para abajo
	call acerca_en_horizontal		;b07c
	ld c,002h		;b07f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | con la vertical dividida entre cuatro: mas suave
	call acerca_en_vertical		;b081
L_B084:
	call mueve_uno		;b084   ; se mueve
	call coloca_al_jefe		;b087   ; se dibuja
	jp saca_los_disparos_del_jefe		;b08a   ; y suelta sus disparos
L_B08D:
	ld bc,0e080h		;b08d   ; en el ultimo paso se aparta a la esquina
	call pon_la_posicion		;b090
L_B093:
	jr L_B043		;b093
comportamiento_12:
	ld bc,0b4b8h		;b095   ; los dos dibujos, alternando cada cuatro
	ld e,00fh		;b098
	jp alterna_cada_cuatro		;b09a
comportamiento_8:		; Tambien es disparo del jefe de la fase 1
	ld (ix+000h),009h		;b09d
	ld b,(ix+001h)		;b0a1   ; el paso
	djnz L_B0DD		;b0a4   ; paso 2 para abajo
apunta_al_jefe:
	ld a,(0e327h)		;b0a6   ; donde esta el jefe
	sub 008h		;b0a9   ; ocho pixeles arriba
	ld (ix+00ch),a		;b0ab   ; el destino vertical
	ld a,(0e329h)		;b0ae
	sub 008h		;b0b1   ; y ocho a la izquierda
	ld (ix+00dh),a		;b0b3
	ld (ix+00bh),00fh		;b0b6   ; el disparo, en blanco
	ld (ix+016h),001h		;b0ba   ; y se pone a moverse
	ld de,00a03h		;b0be   ; con velocidad 0x0A03
	call velocidad_por_el_angulo		;b0c1   ; el rumbo se convierte en posicion
	ld a,(0e07eh)		;b0c4   ; la vuelta
	and a			;b0c7
	ld b,01fh		;b0c8
	jr z,L_B0CE		;b0ca
	ld b,00fh		;b0cc   ; en la segunda y siguientes, el doble de a menudo
L_B0CE:
	inc (ix+00fh)		;b0ce   ; la cuenta del disparo
	ld a,(ix+00fh)		;b0d1   ; la cuenta
	and b			;b0d4   ; y cada 0x1F -o 0x0F- cuadros, uno
	push ix		;b0d5   ; el bloque, a salvo del `call`
	call z,dispara_el_enemigo		;b0d7
	pop ix		;b0da
	ret			;b0dc
L_B0DD:
	ld (ix+00ah),0e0h		;b0dd   ; y en el ultimo paso, el sprite fuera
	jr L_B093		;b0e1
comportamiento_16:
	ld bc,0d0d4h		;b0e3   ; el dibujo, alternando cada cuatro
	ld e,00fh		;b0e6
	call pon_el_dibujo_y_el_paso		;b0e8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y el paso, en B
	djnz L_B0F8		;b0eb   ; paso 2 para abajo
	ld a,(ix+007h)		;b0ed   ; la vertical
	sub 020h		;b0f0   ; contra la fila 0x20
	cp 008h		;b0f2
	ret nc			;b0f4   ; fuera de esos ocho pixeles, nada
	jp L_B508		;b0f5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_B0F8:
	djnz L_B108		;b0f8   ; paso 3 para abajo
cambia_el_sentido_vertical:
	ld l,(ix+002h)		;b0fa
	ld h,(ix+003h)		;b0fd   ; la velocidad vertical
	call niega_hl		;b100   ; cambiada de signo: sube
	call pon_la_vertical		;b103   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr L_B123		;b106
L_B108:
	dec b			;b108   ; tercer paso: baja 0x68
	ret nz			;b109
	ld de,00068h		;b10a
	call suma_a_la_vertical		;b10d   ; se le suma de golpe
	ld bc,0000ch		;b110   ; y se va de lado
	ld a,(ix+011h)		;b113
	rra			;b116   ; al lado que le toque
	call c,niega_bc		;b117
	call suma_a_la_horizontal		;b11a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+010h)		;b11d   ; su contador
	cp 018h		;b120   ; y a los 0x18 cuadros, al paso siguiente
	ret c			;b122
L_B123:
	jp al_paso_siguiente		;b123
comportamiento_25:
	ld bc,0bc07h		;b126   ; los dos dibujos
	ld a,(ix+001h)		;b129
	cp 002h		;b12c   ; en el paso 2
	jr nz,L_B133		;b12e
	ld bc,0c00fh		;b130   ; cambia a otro par
L_B133:
	call pon_el_dibujo		;b133
L_B136:
	ld b,(ix+001h)		;b136
	dec b			;b139   ; solo hace algo en el paso 1
	ret nz			;b13a
L_B13B:
	ld a,(ix+012h)		;b13b   ; donde quiere estar
	ld b,(ix+007h)		;b13e   ; donde esta
	sub b			;b141
	cp 008h		;b142   ; con ocho pixeles de margen
	ret nc			;b144
	xor a			;b145   ; se para en seco
	ld h,a			;b146
	ld l,a			;b147
	call pon_la_horizontal		;b148
	call cambia_el_sentido_vertical		;b14b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | da la vuelta en vertical
	jp dispara_el_enemigo		;b14e
comportamiento_18:
	ld bc,0b4b8h		;b151   ; el dibujo, alternando cada cuatro
	ld e,003h		;b154
	call pon_el_dibujo_y_el_paso		;b156   ; el dibujo y el paso
	djnz L_B16B		;b159   ; paso 2 para abajo
	ld a,(ix+009h)		;b15b
	sub (ix+013h)		;b15e   ; menos el destino
	cp 008h		;b161   ; con ocho pixeles de margen, se para
	jr c,L_B123		;b163
	ld de,0ffd0h		;b165   ; y si no, sube 0x30
	jp suma_a_la_vertical		;b168   ; de golpe
L_B16B:
	djnz L_B178		;b16b   ; paso 3 para abajo
	ld de,00000h		;b16d   ; se para en vertical
	ld bc,00300h		;b170
	call pon_las_dos_velocidades		;b173   ; y se va de lado
L_B176:
	jr L_B123		;b176   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B178:
	ld de,00040h		;b178   ; luego baja 0x40
	call suma_a_la_vertical		;b17b   ; de golpe
	ld bc,0ffd0h		;b17e   ; y se va hacia la izquierda
	jp suma_a_la_horizontal		;b181
comportamiento_3:
	ld bc,0c4c8h		;b184   ; el dibujo, alternando cada cuatro
	ld e,00fh		;b187
	call alterna_cada_cuatro		;b189
	ld b,(ix+001h)		;b18c   ; el paso
	djnz L_B19B		;b18f   ; paso 2 para abajo
	ld a,(ix+007h)		;b191   ; la vertical
	sub 030h		;b194   ; contra la fila 0x30
	cp 010h		;b196
	ret nc			;b198   ; fuera de esos 0x10 pixeles, nada
	jr L_B176		;b199
L_B19B:
	dec b			;b19b   ; paso 2
	ret nz			;b19c
	push ix		;b19d   ; dispara
	call dispara_el_enemigo		;b19f
	pop ix		;b1a2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el bloque, de vuelta
	call al_paso_siguiente		;b1a4   ; y al paso siguiente
	call cuenta_de_enemigo		;b1a7   ; el dado barato
	and 003h		;b1aa   ; dos bits: cuatro salidas
	ld l,(ix+004h)		;b1ac   ; la velocidad horizontal
	ld h,(ix+005h)		;b1af
	jr z,L_B1BE		;b1b2   ; con 0, a la mitad de velocidad
	dec a			;b1b4
	jr z,L_B1C5		;b1b5   ; con 1, se frena en vertical
	dec a			;b1b7
	ret z			;b1b8   ; con 2, no cambia nada
	call niega_hl		;b1b9   ; y con 3 da la vuelta
	jr L_B1C2		;b1bc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B1BE:
	sra h		;b1be   ; `sra` conserva el signo
	rr l		;b1c0
L_B1C2:
	jp pon_la_horizontal		;b1c2
L_B1C5:
	ld l,(ix+002h)		;b1c5   ; la velocidad vertical
	ld h,(ix+003h)		;b1c8
	sra h		;b1cb   ; a la mitad
	rr l		;b1cd
	jp pon_la_vertical		;b1cf
comportamiento_6:		; Tambien es disparo del jefe de la fase 2
	ld (ix+000h),007h		;b1d2   ; el dibujo del disparo
	ld b,(ix+001h)		;b1d6   ; el paso
	djnz L_B1F5		;b1d9   ; paso 2 para abajo
	ld bc,0e003h		;b1db   ; con su dibujo
	call pon_el_dibujo		;b1de
	call cuanto_tarda_en_saltar		;b1e1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp b			;b1e4   ; antes de la cuenta, nada
	ret c			;b1e5
L_B1E6:
	jr L_B176		;b1e6
cuanto_tarda_en_saltar:
	ld a,(0e07eh)		;b1e8   ; la vuelta
	and a			;b1eb   ; en la primera vuelta tarda 0x10 cuadros
	ld a,(ix+010h)		;b1ec   ; su contador
	ld b,010h		;b1ef
	ret z			;b1f1
	ld b,00ah		;b1f2   ; y en las siguientes, 0x0A
	ret			;b1f4
L_B1F5:
	djnz L_B206		;b1f5   ; paso 2
	ld (ix+00ah),0e4h		;b1f7   ; con su dibujo
	call cuanto_tarda_en_saltar		;b1fb
	cp b			;b1fe   ; contra la cuenta que toque
	ret c			;b1ff
	ld (ix+016h),001h		;b200   ; y se pone a moverse
	jr L_B1E6		;b204
L_B206:
	djnz L_B20E		;b206   ; paso 3 para abajo
	ld bc,0e80fh		;b208   ; con el tercer dibujo
	jp pon_el_dibujo		;b20b
L_B20E:
	ld a,r		;b20e   ; el refresco del Z80, de dado
	ld (ix+007h),a		;b210   ; y con el sale a una altura al azar
	and 007h		;b213   ; tres bits: ocho rumbos
	ld hl,0b224h		;b215
	call suma_a_a_hl		;b218   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la tabla de rumbos
	ld a,(hl)			;b21b
	ld (ix+009h),a		;b21c   ; y ese es su angulo de salida
	call apunta_y_arranca		;b21f   ; apunta y arranca
	jr L_B1E6		;b222

; ----------------------------------------------------------------------
; DATOS ocho_rumbos: 0xB215 indexa con los tres bits bajos de A: el angulo con
;   el que sale el enemigo
;   0xb224..0xb22c  (8 bytes)
DATA_ocho_rumbos:
	defb 0c0h	; b224
	defb 060h	; b225
	defb 080h	; b226
	defb 020h	; b227
	defb 0a0h	; b228
	defb 040h	; b229
	defb 080h	; b22a
	defb 0e0h	; b22b

; ======================================================================
; CODIGO 0xb22c..0xb480  (596 bytes)
; ======================================================================


jefe_de_la_fase_2:
	ld b,(ix+001h)		;b22c   ; el paso del jefe
	dec b			;b22f
	jp z,L_B04D		;b230
	djnz L_B241		;b233
	ld de,00280h		;b235
	ld bc,00180h		;b238
	call pon_las_dos_velocidades		;b23b
	jp L_B066		;b23e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B241:
	djnz L_B25D		;b241
	call acerca_en_vertical_lento		;b243
	ld a,(ix+009h)		;b246
	sub 0e0h		;b249   ; y al llegar al borde derecho
	cp 030h		;b24b
	jr nc,L_B25A		;b24d
	ld de,(0e324h)		;b24f   ; da la vuelta
	call niega_de		;b253
	ld (0e324h),de		;b256   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_B25A:
	jp L_B084		;b25a
L_B25D:
	jp L_B08D		;b25d
comportamiento_15:
	ld bc,0b00fh		;b260   ; el dibujo, sin alternar
	call pon_el_dibujo		;b263
	jp L_AFBC		;b266
comportamiento_17:
	ld bc,0cc0ah		;b269   ; los dos, alternando cada ocho
	call pon_el_dibujo		;b26c
	ld a,(ix+009h)		;b26f   ; pasado el borde
	sub 008h		;b272   ; ocho pixeles de margen
	cp 0e0h		;b274
	ret c			;b276
L_B277:
	ld a,(ix+005h)		;b277   ; la velocidad horizontal cambia de signo: rebota
	neg		;b27a   ; cambiado de signo
	ld (ix+005h),a		;b27c
	ret			;b27f
comportamiento_19:
	ld bc,0b0d8h		;b280   ; los dos dibujos
	ld e,00ah		;b283
	call pon_el_dibujo_y_el_paso		;b285   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y el paso, en B
	djnz L_B29C		;b288   ; paso 2 para abajo
	ld a,(ix+007h)		;b28a   ; por debajo de la fila 0x10
	sub 010h		;b28d   ; contra la fila 0x10
	cp 008h		;b28f
	ret nc			;b291
	ld de,00500h		;b292   ; se para y baja despacio
	ld b,e			;b295   ; y sin horizontal
	ld c,e			;b296
	call pon_las_dos_velocidades		;b297
	jr L_B2CF		;b29a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_B29C:
	dec b			;b29c   ; paso 2
	jp z,L_B5C6		;b29d
	dec b			;b2a0   ; paso 3
	ret nz			;b2a1
	call apunta_y_arranca		;b2a2   ; y luego dispara
	jp L_B508		;b2a5
comportamiento_21:
	ld bc,0bcc0h		;b2a8
	ld e,00eh		;b2ab
	call pon_el_dibujo_y_el_paso		;b2ad   ; el dibujo y el paso
	dec b			;b2b0   ; solo hace algo en el paso 1
	ret nz			;b2b1
	call elige_a_quien_apuntar		;b2b2   ; apunta a la nave
	ld a,(ix+007h)		;b2b5   ; hasta la altura que le toca
	sub (ix+012h)		;b2b8   ; menos su destino
	sub 008h		;b2bb   ; ocho pixeles de margen
	cp 008h		;b2bd
	ret nc			;b2bf
	ld bc,00400h		;b2c0   ; velocidad 0x0400
	ld e,c			;b2c3   ; y sin vertical
	ld d,c			;b2c4
	ld a,(ix+011h)		;b2c5   ; y sale a un lado o a otro
	rra			;b2c8
	call c,niega_bc		;b2c9
	call pon_las_dos_velocidades		;b2cc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B2CF:
	jr L_B319		;b2cf
comportamiento_4:
	ld bc,0c4c8h		;b2d1
	ld e,00fh		;b2d4
	call pon_el_dibujo_y_el_paso		;b2d6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el dibujo y el paso
	djnz L_B2F8		;b2d9   ; paso 2 para abajo
	ld a,(ix+007h)		;b2db   ; por debajo de la fila 0x60
	sub 060h		;b2de   ; contra la fila 0x60
	cp 008h		;b2e0
	ret nc			;b2e2
	call apunta_y_arranca		;b2e3   ; dispara
	ld a,(ix+009h)		;b2e6
	cp 078h		;b2e9   ; y en la mitad derecha da la vuelta
	ld b,000h		;b2eb   ; con la marca a cero
	jr c,L_B2F1		;b2ed
	ld b,008h		;b2ef   ; o a ocho
L_B2F1:
	ld (ix+010h),b		;b2f1   ; y esa es su cuenta de partida
	inc (ix+001h)		;b2f4   ; al paso siguiente
	ret			;b2f7
L_B2F8:
	ld a,(ix+010h)		;b2f8   ; su contador
	and 008h		;b2fb   ; el bit 3 dice el sentido
	jp L_B37A		;b2fd
comportamiento_7:		; Tambien es disparo del jefe de la fase 3
	ld bc,0e0e4h		;b300   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,003h		;b303
	call pon_el_dibujo_y_el_paso		;b305   ; el dibujo y el paso
	ld (ix+000h),008h		;b308   ; el dibujo del disparo
	djnz L_B31C		;b30c   ; paso 2 para abajo
	ld a,(ix+007h)		;b30e   ; por debajo de la fila 0x40
	sub 040h		;b311   ; contra la fila 0x40
	cp 008h		;b313
	ret nc			;b315
	call apunta_y_arranca		;b316   ; dispara
L_B319:
	jp al_paso_siguiente		;b319   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_B31C:
	dec b			;b31c   ; paso 2
	jp z,L_B375		;b31d
	call rumbo_al_azar		;b320   ; y luego persigue
	ld (ix+016h),001h		;b323
	jr L_B319		;b327
jefe_de_la_fase_3:
	ld b,(ix+001h)		;b329
	dec b			;b32c
	jp z,L_B04D		;b32d
	djnz L_B341		;b330
	ld de,00140h		;b332   ; el jefe de la fase 3 coge velocidad
	ld bc,00600h		;b335
	call pon_las_dos_velocidades		;b338
	ld de,02880h		;b33b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp pon_el_destino_del_jefe		;b33e
L_B341:
	dec b			;b341
	jp nz,L_B08D		;b342
	call acerca_en_horizontal		;b345   ; se acerca en horizontal
	ld a,(ix+007h)		;b348
	sub 010h		;b34b   ; y al llegar abajo del todo
	cp 080h		;b34d
	jr c,L_B35C		;b34f
	ld de,(0e322h)		;b351   ; da la vuelta
	call niega_de		;b355
	ld (0e322h),de		;b358   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_B35C:
	jp L_B084		;b35c
comportamiento_20:
	ld bc,0b4b8h		;b35f
	ld e,00fh		;b362
	call alterna_cada_ocho		;b364
	ld a,(ix+007h)		;b367   ; a la altura 0xA0
	sub 0a0h		;b36a
	cp 004h		;b36c
	push ix		;b36e
	call c,dispara_el_enemigo		;b370   ; dispara
	pop ix		;b373
L_B375:
	ld a,(ix+010h)		;b375   ; el bit 2 del contador
	and 004h		;b378
L_B37A:
	ld bc,00080h		;b37a   ; y con el, va a un lado o al otro
	jp z,L_BA6E		;b37d
	jp va_a_la_derecha_deprisa		;b380   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
comportamiento_36:
	ld bc,0ccd0h		;b383
	ld e,00fh		;b386
	jp alterna_cada_ocho		;b388
comportamiento_26:
	ld bc,0d40eh		;b38b
	call pon_el_dibujo		;b38e
	jp L_B136		;b391
comportamiento_0:
	call comportamiento_37		;b394   ; hace lo mismo que el 37
	ld (ix+00ah),0c0h		;b397   ; con otro dibujo
	ld b,(ix+001h)		;b39b
	djnz L_B3B3		;b39e
	ld a,(ix+007h)		;b3a0   ; llegado al borde de abajo
	sub 0afh		;b3a3
	cp 010h		;b3a5
	jr c,L_B3FE		;b3a7
	ld a,(ix+009h)		;b3a9   ; o al de la derecha
	sub 008h		;b3ac
	cp 0e0h		;b3ae
	ret c			;b3b0
	jr L_B3FE		;b3b1
L_B3B3:
	dec b			;b3b3
	ret nz			;b3b4
	call apunta_y_arranca		;b3b5   ; dispara
	jr L_B3FE		;b3b8
comportamiento_1:
	ld bc,0d0d4h		;b3ba
	ld e,00fh		;b3bd
	call pon_el_dibujo_y_el_paso		;b3bf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | el dibujo, alternando
	dec b			;b3c2
	jp z,L_B13B		;b3c3
	dec b			;b3c6
	ret nz			;b3c7
	ld a,(ix+010h)		;b3c8   ; en el cuadro 0x14
	cp 014h		;b3cb
	ret nz			;b3cd
	call apunta_y_arranca		;b3ce   ; dispara
	jr L_B3FE		;b3d1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
comportamiento_9:		; Tambien es disparo del jefe de la fase 4
	ld bc,0e00fh		;b3d3
	call pon_el_dibujo		;b3d6
	ld (ix+000h),00ah		;b3d9   ; el dibujo del disparo
	ld b,(ix+001h)		;b3dd
	djnz L_B3E7		;b3e0
	call apunta_y_arranca		;b3e2   ; dispara al nacer
	jr L_B3FE		;b3e5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B3E7:
	dec b			;b3e7
	ret z			;b3e8
	call apunta_al_jefe		;b3e9   ; y luego se pone donde el jefe
	ld a,(0e003h)		;b3ec   ; cada 0x20 cuadros
	and 01fh		;b3ef
	ret nz			;b3f1
	inc (ix+018h)		;b3f2   ; avanza su contador propio
	ld a,(ix+018h)		;b3f5
	sub 004h		;b3f8   ; que da la vuelta cada cuatro
	ret nz			;b3fa
	ld (ix+018h),a		;b3fb
L_B3FE:
	jp al_paso_siguiente		;b3fe
jefe_de_la_fase_4:
	ld b,(ix+001h)		;b401   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el paso del jefe
	dec b			;b404
	jp z,L_B04D		;b405
	djnz L_B415		;b408
	ld bc,00800h		;b40a   ; el jefe de la fase 4 arranca despacio
	ld e,c			;b40d
	ld d,c			;b40e
	call pon_las_dos_velocidades		;b40f
	jp L_B066		;b412   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_B415:
	dec b			;b415
	jp nz,L_B08D		;b416
	ld a,(ix+010h)		;b419   ; el bit 7 del contador
	rla			;b41c
	jr nc,L_B424		;b41d
	call va_a_la_izquierda		;b41f   ; y con el va a un lado o a otro
	jr L_B427		;b422
L_B424:
	call va_a_la_derecha		;b424
L_B427:
	jp L_B084		;b427
comportamiento_27:
	ld bc,0b0b4h		;b42a   ; los dibujos 0xB0 y 0xB4
	ld e,00fh		;b42d   ; cada quince cuadros
	call pon_el_dibujo_y_el_paso		;b42f   ; el dibujo, alternando
	dec b			;b432   ; el paso 1
	jp z,L_B13B		;b433
	dec b			;b436   ; y el paso 2
	ret nz			;b437
	ld bc,00300h		;b438   ; sale hacia el lado por el que este
	ld e,c			;b43b   ; sin vertical
	ld d,c			;b43c
	ld a,(ix+009h)		;b43d   ; el bit 7 de la horizontal dice el lado
	rla			;b440
	call nc,niega_bc		;b441
	call pon_las_dos_velocidades		;b444   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B447:
	jr L_B3FE		;b447
comportamiento_33:
	ld bc,0b8bch		;b449   ; los dibujos 0xB8 y 0xBC
	ld e,007h		;b44c   ; cada siete cuadros
	call alterna_cada_ocho		;b44e
	ld a,(ix+010h)		;b451   ; la cuenta del salto
	sub 00eh		;b454   ; catorce pasos de subida
	jr nc,L_B461		;b456
	ld (ix+010h),a		;b458   ; mientras dure, sube
	ld l,a			;b45b
	ld h,0fch		;b45c   ; hacia arriba
	jp pon_la_vertical		;b45e
L_B461:
	ld de,00080h		;b461   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y luego baja
	jp suma_a_la_vertical		;b464
comportamiento_35:
	ld bc,0cc09h		;b467
	call pon_el_dibujo		;b46a
	ld a,(ix+010h)		;b46d   ; los tres bits bajos del contador
	and 007h		;b470
	ld hl,0b480h		;b472   ; y la tabla del zigzag
	call suma_a_a_hl		;b475
	ld a,(hl)			;b478
	add a,(ix+009h)		;b479   ; se le suma a la horizontal
	ld (ix+009h),a		;b47c
	ret			;b47f

; ----------------------------------------------------------------------
; DATOS giro_de_ocho_pasos: Lo que 0xB532 del cartucho suma al angulo (ix+9):
;   cuatro pasos a un lado y cuatro al otro
;   0xb480..0xb488  (8 bytes)
DATA_giro_de_ocho_pasos:
	defb 004h	; b480
	defb 003h	; b481
	defb 002h	; b482
	defb 001h	; b483
	defb 0ffh	; b484
	defb 0feh	; b485
	defb 0fdh	; b486
	defb 0fch	; b487

; ======================================================================
; CODIGO 0xb488..0xb4e2  (90 bytes)
; ======================================================================


comportamiento_38:
	ld bc,0c4c8h		;b488
	ld e,00eh		;b48b
	call pon_el_dibujo_y_el_paso		;b48d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec b			;b490
	ret nz			;b491
	ld a,(0e154h)		;b492   ; si toca nube, no dispara
	and a			;b495
	jr z,L_B4A9		;b496
	inc (ix+00fh)		;b498
	ld a,(ix+00fh)		;b49b   ; y cada 0x10 cuadros
	cp 010h		;b49e
	call z,dispara_el_enemigo		;b4a0   ; suelta uno
	call acerca_en_vertical_lento		;b4a3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y persigue en los dos ejes
	jp acerca_en_horizontal		;b4a6
L_B4A9:
	call apunta_y_arranca		;b4a9
	jr $-101		;b4ac
comportamiento_34:
	ld bc,0f40ah		;b4ae   ; el dibujo
	call pon_el_dibujo		;b4b1
	ld b,(ix+001h)		;b4b4
	djnz L_B4C7		;b4b7
	ld a,(ix+010h)		;b4b9   ; en el cuadro 8
	cp 008h		;b4bc
	ret nz			;b4be
	xor a			;b4bf   ; se para en seco
	ld h,a			;b4c0
	ld l,a			;b4c1
	call pon_la_vertical		;b4c2
	jr $+67		;b4c5
L_B4C7:
	ld a,(ix+010h)		;b4c7   ; en el cuadro 0x20
	cp 020h		;b4ca
	jr z,L_B4D4		;b4cc
	ld hl,0b4e2h		;b4ce   ; y si no, va por la tabla de recorrido
	jp recorrido_por_tabla		;b4d1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B4D4:
	dec (ix+001h)		;b4d4   ; vuelve al paso anterior
	ld bc,00500h		;b4d7
	ld (ix+010h),c		;b4da
	ld e,c			;b4dd
	ld d,c			;b4de
	jp pon_las_dos_velocidades		;b4df

; ----------------------------------------------------------------------
; DATOS ocho_velocidades: Ocho palabras con signo que 0xB4CE gasta como
;   recorrido de entrada
;   0xb4e2..0xb4f2  (16 bytes)
DATA_ocho_velocidades:
	defw 0ff80h,0ff60h,00080h,0ff60h,00070h,000a0h,0ff70h,000a0h	; b4e2

; ======================================================================
; CODIGO 0xb4f2..0xb5a2  (176 bytes)
; ======================================================================


comportamiento_28:
	ld bc,0ecf0h		;b4f2
	ld e,009h		;b4f5
	call pon_el_dibujo_y_el_paso		;b4f7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec b			;b4fa
	ret nz			;b4fb
	ld a,(ix+012h)		;b4fc   ; hasta la altura que le toca
	sub (ix+007h)		;b4ff
	cp 018h		;b502
	ret nc			;b504
	call da_la_vuelta_deprisa		;b505
L_B508:
	call al_paso_siguiente		;b508   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y entonces dispara
	jp dispara_el_enemigo		;b50b
comportamiento_22:
	ld bc,0b0b4h		;b50e
	ld e,003h		;b511   ; cada tres cuadros
	call pon_el_dibujo_y_el_paso		;b513
	djnz L_B54E		;b516   ; solo en el paso 0
	ld a,(ix+010h)		;b518   ; en el cuadro 0x78
	cp 078h		;b51b
	jp z,L_B543		;b51d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	and 01fh		;b520   ; y cada 0x20
	jr nz,L_B533		;b522
	ld a,(ix+01ch)		;b524   ; cambia de sentido
	dec a			;b527
	ld bc,0fb00h		;b528   ; cinco pixeles por cuadro
	call nz,niega_bc		;b52b
	ld d,c			;b52e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | sin fraccion
	ld e,c			;b52f
	call pon_las_dos_velocidades		;b530
L_B533:
	ld hl,0b5a2h		;b533   ; con la tabla de velocidades
	call saca_dos_velocidades		;b536
	ld a,h			;b539   ; el byte alto
	call suma_a_la_vertical		;b53a
	ld hl,0b5aah		;b53d   ; y la tabla vertical
	jp L_B56D		;b540
L_B543:
	ld de,0fb00h		;b543   ; y al final se va hacia arriba
	ld c,e			;b546
	ld b,e			;b547
	call pon_las_dos_velocidades		;b548
L_B54B:
	jp al_paso_siguiente		;b54b
L_B54E:
	djnz L_B57D		;b54e
	ld a,(ix+010h)		;b550   ; cada 0x20 cuadros
	and 01fh		;b553
	jr nz,L_B55D		;b555
	ld de,0fb00h		;b557   ; dispara y frena
	call dispara_y_frena		;b55a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B55D:
	ld hl,0b5aah		;b55d   ; la otra tabla, y al reves
	call saca_dos_velocidades		;b560
	call niega_de		;b563
	ld a,h			;b566
	call suma_a_la_vertical		;b567
	ld hl,0b5a2h		;b56a
L_B56D:
	call suma_a_a_hl		;b56d
	ld c,(hl)			;b570
	inc hl			;b571
	ld b,(hl)			;b572
	ld a,(ix+01ch)		;b573   ; con el signo que le toque
	dec a			;b576
	call z,niega_bc		;b577
	jp suma_a_la_horizontal		;b57a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B57D:
	ld a,(ix+013h)		;b57d   ; hasta la mitad de la pantalla
	cp 078h		;b580
	ret nc			;b582
	jr L_B54B		;b583
saca_dos_velocidades:
	ld a,(ix+010h)		;b585   ; los bits 3 y 4 del contador: cuatro tramos
	and 018h		;b588
	rra			;b58a
	rra			;b58b
	push af			;b58c
	rra			;b58d
	call palabra_de_tabla		;b58e
	pop hl			;b591   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret			;b592
dispara_y_frena:
	ld c,e			;b593   ; sin velocidad vertical
	ld b,e			;b594
	call pon_las_dos_velocidades		;b595
	push af			;b598
	push ix		;b599
	call dispara_el_enemigo		;b59b   ; y dispara
	pop ix		;b59e
	pop af			;b5a0
	ret			;b5a1

; ----------------------------------------------------------------------
; DATOS ocho_velocidades_del_jefe: La misma forma para 0xB5F3 del cartucho y
;   0xB62A del cartucho
;   0xb5a2..0xb5b2  (16 bytes)
DATA_ocho_velocidades_del_jefe:
	defw 00030h,00030h,0ffe0h,0ffe0h,0ffb4h,0ffb0h,0ffb0h,0ffb0h	; b5a2

; ======================================================================
; CODIGO 0xb5b2..0xb60a  (88 bytes)
; ======================================================================


comportamiento_5:
	ld bc,0d0d4h		;b5b2
	ld e,00fh		;b5b5
	call pon_el_dibujo_y_el_paso		;b5b7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	djnz L_B5C4		;b5ba
	ld a,(ix+010h)		;b5bc   ; en el cuadro 8
	cp 008h		;b5bf
	ret nz			;b5c1
L_B5C2:
	jr $-119		;b5c2
L_B5C4:
	djnz L_B5EC		;b5c4
L_B5C6:
	ld a,(ix+010h)		;b5c6   ; en el 0x18
	cp 018h		;b5c9
	jr z,L_B5E1		;b5cb
	ld hl,0b60ah		;b5cd
recorrido_por_tabla:
	and 018h		;b5d0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la entrada que toque de la tabla
	rra			;b5d2
	rra			;b5d3
	call palabra_de_tabla		;b5d4
	inc hl			;b5d7
	ld c,(hl)			;b5d8
	inc hl			;b5d9
	ld b,(hl)			;b5da
	call suma_a_la_vertical		;b5db
	jp suma_a_la_horizontal		;b5de
L_B5E1:
	ld de,00500h		;b5e1   ; y luego se va
	ld bc,0fb00h		;b5e4
	call pon_las_dos_velocidades		;b5e7
	jr L_B5C2		;b5ea
L_B5EC:
	djnz L_B5F6		;b5ec
	ld a,(ix+010h)		;b5ee
	cp 018h		;b5f1
	ret nz			;b5f3
L_B5F4:
	jr L_B5C2		;b5f4
L_B5F6:
	dec b			;b5f6
	ret nz			;b5f7
	ld a,(ix+010h)		;b5f8   ; en el cuadro 0x20
	cp 020h		;b5fb
	jr z,L_B604		;b5fd
	ld hl,0b616h		;b5ff
	jr recorrido_por_tabla		;b602   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_B604:
	call apunta_y_arranca		;b604   ; dispara
	jp L_B508		;b607

; ----------------------------------------------------------------------
; DATOS dos_recorridos: Dos tandas de siete palabras, la de 0xB5CD y la de
;   0xB5FF
;   0xb60a..0xb626  (28 bytes)
DATA_dos_recorridos:
	defw 0ff60h,00080h,0ff60h,0ff80h,000a0h,0ff80h,0ff60h,00020h	; b60a
	defw 0ff60h,00080h,00040h,00080h,00040h,0ff80h	; b61a

; ======================================================================
; CODIGO 0xb626..0xb6b8  (146 bytes)
; ======================================================================


comportamiento_10:		; Tambien es disparo del jefe de la fase 5
	ld (ix+000h),00bh		;b626   ; el dibujo
	ld b,(ix+001h)		;b62a
	djnz L_B653		;b62d
	ld a,(ix+010h)		;b62f   ; en el cuadro 8
	cp 008h		;b632
	jr z,L_B64E		;b634
	cp 010h		;b636   ; y en el 0x10
	ret nz			;b638
	call elige_a_quien_apuntar		;b639   ; apunta a la nave
	ld (ix+00ah),0e8h		;b63c
	ld a,(ix+013h)		;b640   ; y se apunta por que lado la tiene
	cp (ix+009h)		;b643
	jr c,$-82		;b646
	ld (ix+01ch),001h		;b648
	jr $-88		;b64c
L_B64E:
	ld (ix+00ah),0e4h		;b64e
	ret			;b652
L_B653:
	djnz L_B695		;b653
	ld a,(ix+010h)		;b655   ; en el cuadro 0x20
	cp 020h		;b658
	jr z,L_B67A		;b65a
	ld de,00040h		;b65c   ; y si no, baja
	call suma_a_la_vertical		;b65f
	and 018h		;b662   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los bits 3 y 4: cuatro tramos
	rra			;b664   ; se baja al bit 0
	rra			;b665
	rra			;b666
	ld hl,0b6bch		;b667   ; la tabla de pasos
	call suma_a_a_hl		;b66a   ; la tabla de pasos
	ld c,(hl)			;b66d   ; el paso de este tramo
	ld b,000h		;b66e   ; sin fraccion
	ld a,(ix+01ch)		;b670   ; con el signo del lado
	dec a			;b673
	call nz,niega_bc		;b674
	jp suma_a_la_horizontal		;b677   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B67A:
	ld de,00500h		;b67a   ; y al final se va hacia abajo
	ld a,(ix+01ch)		;b67d   ; otra vez el lado
	dec a			;b680
	ld bc,00300h		;b681
	call nz,niega_bc		;b684
	call pon_las_dos_velocidades		;b687   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+00ah),0f4h		;b68a
	ld (ix+016h),001h		;b68e
L_B692:
	jp L_B5F4		;b692
L_B695:
	dec b			;b695   ; un paso menos
	ret z			;b696
	ld a,r		;b697   ; el refresco del Z80, de dado
	rla			;b699   ; se descarta el bit 7
	ld c,a			;b69a   ; el dado, a salvo
	and 003h		;b69b   ; dos bits: cuatro rumbos
	ld hl,0b6b8h		;b69d
	call suma_a_a_hl		;b6a0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la tabla de rumbos
	ld a,(hl)			;b6a3   ; el angulo
	ld b,a			;b6a4
	call pon_la_posicion		;b6a5   ; y sale con el
	ld de,0fb00h		;b6a8   ; y su paso
	ld b,e			;b6ab
	ld c,e			;b6ac
	call pon_las_dos_velocidades		;b6ad
	ld bc,0e00ah		;b6b0
	call pon_el_dibujo		;b6b3
	jr L_B692		;b6b6

; ----------------------------------------------------------------------
; DATOS rumbos_y_pasos: Cuatro angulos y cuatro pasos que gastan 0xB727 del
;   cartucho y 0xB69D
;   0xb6b8..0xb6c0  (8 bytes)
DATA_rumbos_y_pasos:
	defb 080h	; b6b8
	defb 090h	; b6b9
	defb 0a0h	; b6ba
	defb 0b0h	; b6bb
	defb 008h	; b6bc
	defb 010h	; b6bd
	defb 010h	; b6be
	defb 008h	; b6bf

; ======================================================================
; CODIGO 0xb6c0..0xb890  (464 bytes)
; ======================================================================


jefe_de_la_fase_5:
	ld b,(ix+001h)		;b6c0
	dec b			;b6c3
	jp z,L_B04D		;b6c4
	djnz L_B6D4		;b6c7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,06480h		;b6c9   ; el jefe de la fase 5 se queda quieto
	call pon_el_destino_del_jefe		;b6cc
	ld (ix+010h),040h		;b6cf   ; con el contador a 0x40
	ret			;b6d3
L_B6D4:
	dec b			;b6d4
	jp nz,L_B08D		;b6d5
	ld de,00302h		;b6d8   ; y suelta disparos de dos en dos
	call velocidad_por_el_angulo		;b6db
	call coloca_al_jefe		;b6de
	jp saca_los_disparos_del_jefe		;b6e1
comportamiento_23:
	ld bc,0d80fh		;b6e4
	call pon_el_dibujo		;b6e7
	jp L_AFBC		;b6ea
comportamiento_31:
	ld a,(0e003h)		;b6ed   ; cada ocho cuadros
	and 007h		;b6f0
	jr nz,L_B70F		;b6f2
	inc (ix+01ah)		;b6f4   ; cambia de dibujo
	ld a,(ix+01ah)		;b6f7
	dec a			;b6fa
	ld b,0dch		;b6fb
	jr z,L_B70A		;b6fd
	dec a			;b6ff
	ld b,0e0h		;b700
	jr z,L_B70A		;b702
	ld (ix+01ah),000h		;b704   ; y da la vuelta cada tres
	ld b,0e4h		;b708
L_B70A:
	ld c,00fh		;b70a
	call pon_el_dibujo		;b70c
L_B70F:
	jp L_AF18		;b70f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
comportamiento_37:
	ld a,(0e003h)		;b712   ; el dibujo sale del contador de cuadros
	rra			;b715
	rra			;b716
	and 003h		;b717   ; dos bits: tres dibujos
	ld c,008h		;b719
	rra			;b71b
	jr c,L_B725		;b71c
	ld c,006h		;b71e
	rra			;b720
	jr nc,L_B725		;b721
	ld c,009h		;b723
L_B725:
	ld b,0e8h		;b725
	jp pon_el_dibujo		;b727
comportamiento_30:
	ld bc,0c0c4h		;b72a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,00dh		;b72d
	call alterna_cada_ocho		;b72f
	jr L_B70F		;b732
comportamiento_2:
	ld bc,0c8cch		;b734   ; los dos dibujos, alternando cada ocho cuadros
	ld e,00fh		;b737
	call alterna_cada_ocho		;b739
	ld a,(ix+00ah)		;b73c   ; el dibujo que lleve
	cp 0c8h		;b73f   ; con el primero de los dos
	ld a,001h		;b741   ; la marca de "este dispara" se enciende
	jr z,L_B746		;b743
	dec a			;b745
L_B746:
	ld (ix+016h),a		;b746   ; y con el otro se apaga
	ld a,(ix+007h)		;b749   ; llegado al borde de abajo
	sub 0afh		;b74c   ; 0x10 pixeles de margen contra el borde
	cp 010h		;b74e
	jr c,L_B75A		;b750
	ld a,(ix+009h)		;b752   ; o al de la derecha
	sub 008h		;b755   ; y ocho contra el de la derecha
	cp 0e0h		;b757
	ret c			;b759
L_B75A:
	jp apunta_y_arranca		;b75a   ; dispara
comportamiento_24:
	ld bc,0b8bch		;b75d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los dos dibujos, alternando cada ocho
	ld e,002h		;b760
	call pon_el_dibujo_y_el_paso		;b762   ; y el paso, en B
	djnz L_B778		;b765   ; paso 2 para abajo
	ld a,(ix+007h)		;b767   ; llegado abajo
	sub 0afh		;b76a   ; 0x10 pixeles de margen
	cp 010h		;b76c
	ret nc			;b76e
	call velocidad_al_reves		;b76f   ; da la vuelta
	call pon_la_horizontal		;b772   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la horizontal, cambiada de signo
	jp cambia_el_sentido_vertical		;b775   ; y tambien la vertical: rebota en la esquina
L_B778:
	dec b			;b778   ; paso 2
	ret nz			;b779
	ld a,(ix+010h)		;b77a   ; su contador
	cp 018h		;b77d   ; y en el cuadro 0x18
	ret nz			;b77f
da_la_vuelta_deprisa:
	call velocidad_al_reves		;b780
	add hl,hl			;b783   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y al doble de velocidad
	jp pon_la_horizontal		;b784
velocidad_al_reves:
	ld l,(ix+004h)		;b787   ; la velocidad horizontal
	ld h,(ix+005h)		;b78a
	jp niega_hl		;b78d   ; del reves
angulo_hacia_la_nave:
	ld l,(ix+012h)		;b790   ; donde quiere estar
	ld a,(ix+000h)		;b793   ; la clase del enemigo
	cp 009h		;b796   ; las clases de 9 arriba apuntan a la nave
	jr nc,L_B7AA		;b798
	and a			;b79a   ; la clase 0 apunta al sitio fijo
	ld h,000h		;b79b
	jr z,L_B7AC		;b79d
	dec a			;b79f   ; y las clases 1 a 4
	cp 004h		;b7a0
	jr nc,L_B7AC		;b7a2
	ld a,(ix+001h)		;b7a4   ; solo si estan en su primer paso
	and a			;b7a7
	jr nz,L_B7AC		;b7a8
L_B7AA:
	ld h,001h		;b7aa   ; las demas apuntan a donde este la nave
L_B7AC:
	ld d,001h		;b7ac   ; el signo de la diferencia
	push de			;b7ae
	ld de,00008h		;b7af   ; ocho pixeles de margen
	add hl,de			;b7b2   ; la altura de destino, con su margen
	ld e,(ix+007h)		;b7b3
	or a			;b7b6   ; menos donde esta
	sbc hl,de		;b7b7   ; lo que le falta en vertical
	ld a,l			;b7b9   ; la diferencia, sin signo
	ld b,000h		;b7ba
	pop de			;b7bc
	jr z,L_B7C6		;b7bd   ; si es cero, no hay que girar
	ld b,a			;b7bf
	jr nc,L_B7C6		;b7c0   ; con acarreo, la diferencia es negativa
	dec d			;b7c2   ; se apunta el signo
	neg		;b7c3   ; y se pasa a valor absoluto
	ld b,a			;b7c5
L_B7C6:
	ld h,(ix+013h)		;b7c6   ; y lo que le falta en horizontal
	ld a,h			;b7c9   ; igual con la horizontal
	add a,008h		;b7ca   ; ocho pixeles de margen
	sub (ix+009h)		;b7cc
	ld e,000h		;b7cf
	ld c,e			;b7d1
	jr z,L_B7DB		;b7d2
	ld c,a			;b7d4   ; el valor
	jr nc,L_B7DB		;b7d5
	inc e			;b7d7   ; y su signo
	neg		;b7d8
	ld c,a			;b7da
L_B7DB:
	ld a,d			;b7db   ; los dos signos dicen el cuadrante
	add a,e			;b7dc
	cp 001h		;b7dd   ; con los dos signos a uno
	jr nz,L_B7E6		;b7df   ; con uno solo
	dec d			;b7e1   ; o los dos a cero
	jr nz,L_B7E6		;b7e2
	ld a,003h		;b7e4   ; es el tercero
L_B7E6:
	ld d,a			;b7e6   ; los dos signos, juntos
	ld l,b			;b7e7
	ld h,000h		;b7e8
	ld b,c			;b7ea
	push de			;b7eb
	call divide_con_fraccion		;b7ec   ; el cociente dy/dx, con ocho bits de fraccion
	ld hl,0b8d1h		;b7ef   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la tabla de ocho tangentes
	ld b,040h		;b7f2   ; se arranca en el grado 0x40
L_B7F4:
	ld a,(hl)			;b7f4   ; la tangente que toca
	inc hl			;b7f5   ; la palabra siguiente
	push hl			;b7f6
	ld h,(hl)			;b7f7
	ld l,a			;b7f8
	rst 20h			;b7f9   ; se compara con el cociente
	pop hl			;b7fa
	jr c,L_B804		;b7fb   ; en cuanto una es menor, ese es el angulo
	inc hl			;b7fd   ; la siguiente tangente
	ld a,b			;b7fe
	sub 008h		;b7ff   ; y ocho grados menos por cada una que no pasa
	ld b,a			;b801
	jr nz,L_B7F4		;b802
L_B804:
	pop de			;b804   ; el cuadrante
	dec d			;b805   ; el primer cuadrante se devuelve tal cual
	jr nz,L_B80C		;b806
	ld a,080h		;b808   ; y el segundo, restado de 0x80
	sub b			;b80a
	ret			;b80b
L_B80C:
	dec d			;b80c   ; el tercero, sumado a 0x80
	jr nz,L_B813		;b80d
	ld a,080h		;b80f
	add a,b			;b811
	ret			;b812
L_B813:
	ld a,b			;b813   ; y el cuarto, cambiado de signo
	dec d			;b814
	ret nz			;b815
	neg		;b816
	ret			;b818
divide_hl_entre_b:		; Ocho vueltas de restar y desplazar: el cociente sale en L y el resto en H
	ld c,008h		;b819   ; ocho bits de cociente
	xor a			;b81b
L_B81C:
	adc hl,hl		;b81c   ; el dividendo se dobla
	ld a,h			;b81e   ; la mitad alta
	jr c,L_B824		;b81f
	cp b			;b821   ; y si cabe el divisor
	jr c,L_B827		;b822
L_B824:
	sub b			;b824   ; se resta
	ld h,a			;b825
	xor a			;b826
L_B827:
	ccf			;b827   ; el bit del cociente, invertido por el `ccf`
	dec c			;b828   ; una vuelta menos
	jr nz,L_B81C		;b829
	rl l		;b82b   ; y el ultimo bit entra a empujones
	ret			;b82d
divide_con_fraccion:
	ld a,b			;b82e   ; con divisor cero
	or a			;b82f
	jr z,L_B840		;b830
	ld de,00000h		;b832   ; la parte entera
	call divide_hl_entre_b		;b835
	ld d,l			;b838   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el cociente, a la parte entera
	ld l,000h		;b839   ; y el resto se dobla ocho veces mas
	call divide_hl_entre_b		;b83b   ; y con el resto, otra vuelta: la fraccion
	ld e,l			;b83e   ; para sacar los ocho bits de fraccion
	ret			;b83f
L_B840:
	dec a			;b840   ; 0xFFFF: lo mas grande que hay
	ld d,a			;b841   ; 0xFF en las dos mitades
	ld e,a			;b842
	ret			;b843
seno_y_coseno_del_contador:
	ld b,a			;b844   ; el angulo
	ld c,000h		;b845   ; y el cuadrante, en C
	cp 041h		;b847   ; primer cuadrante
	jr c,seno_y_coseno		;b849
	inc c			;b84b   ; cuadrante 1
	cp 080h		;b84c   ; segundo: 0x80 - a
	jr nc,L_B855		;b84e
	ld a,080h		;b850
	sub b			;b852
	jr seno_y_coseno		;b853
L_B855:
	inc c			;b855   ; cuadrante 2
	cp 0c0h		;b856   ; tercero
	jr nc,L_B85E		;b858
	sub 080h		;b85a   ; el angulo, menos 0x80
	jr seno_y_coseno		;b85c
L_B85E:
	inc c			;b85e   ; cuadrante 3
	neg		;b85f   ; y 0x100 - a
seno_y_coseno:
	ld b,a			;b861
	ex af,af'			;b862   ; el angulo, a salvo en el juego de repuesto
	ld a,b			;b863
	ex af,af'			;b864
	ld hl,0b890h		;b865   ; la tabla del coseno
	call suma_a_a_hl		;b868   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | HL apunta a su entrada
	ld d,000h		;b86b
	ld e,(hl)			;b86d   ; el coseno de ese angulo
	ld a,c			;b86e   ; los cuadrantes 1 y 2
	sub 001h		;b86f   ; o sea C igual a 1 o a 2
	cp 002h		;b871
	ld a,e			;b873
	jr nc,L_B879		;b874
	dec d			;b876   ; con D a 0xFF, que es el signo
	neg		;b877   ; llevan el coseno cambiado de signo
L_B879:
	ld e,a			;b879
	ld hl,0b890h		;b87a   ; y el seno sale de la MISMA tabla
	ld a,040h		;b87d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | entrando por 0x40 - k
	sub b			;b87f   ; 0x40 - k es el complemento del angulo
	call suma_a_a_hl		;b880
	ld b,000h		;b883
	ld a,c			;b885
	cp 002h		;b886   ; los cuadrantes 2 y 3
	ld a,(hl)			;b888
	jr nc,L_B88E		;b889
	dec b			;b88b   ; llevan el seno cambiado de signo
	neg		;b88c
L_B88E:
	ld c,a			;b88e   ; y sale en BC
	ret			;b88f

; ----------------------------------------------------------------------
; DATOS tabla_del_coseno: Los 65 valores de un cuadrante: 255 * cos(k *
;   90/64). 0xB865 la indexa con el angulo y 0xB86E arregla el signo segun el
;   cuadrante, asi que con esta sola tabla se hacen los cuatro y tambien el
;   seno, entrando por 0x40 - k. ES LA MISMA TABLA QUE LA DE KNIGHTMARE
;   (RC-739), que la tiene en 0x838E: de los 65 bytes solo se diferencian
;   TRES. Y esos tres son justo los que Konami arreglo -ver abajo-
;   0xb890..0xb8d1  (65 bytes)
DATA_tabla_del_coseno:
	defb 0ffh	; b890
	defb 0ffh	; b891
	defb 0ffh	; b892
	defb 0ffh	; b893
	defb 0feh	; b894
	defb 0feh	; b895
	defb 0fdh	; b896
	defb 0fch	; b897
	defb 0fbh	; b898
	defb 0f9h	; b899
	defb 0f8h	; b89a
	defb 0f6h	; b89b
	defb 0f4h	; b89c
	defb 0f3h	; b89d
	defb 0f1h	; b89e
	defb 0eeh	; b89f
	defb 0ech	; b8a0
	defb 0eah	; b8a1
	defb 0e7h	; b8a2
	defb 0e4h	; b8a3
	defb 0e1h	; b8a4
	defb 0deh	; b8a5
	defb 0dch	; b8a6
	defb 0d9h	; b8a7
	defb 0d4h	; b8a8
	defb 0d1h	; b8a9
	defb 0cdh	; b8aa
	defb 0c9h	; b8ab
	defb 0c5h	; b8ac
	defb 0c1h	; b8ad
	defb 0bdh	; b8ae
	defb 0b9h	; b8af
	defb 0b5h	; b8b0
	defb 0b0h	; b8b1
	defb 0abh	; b8b2
	defb 0a7h	; b8b3
	defb 0a2h	; b8b4
	defb 09dh	; b8b5
	defb 098h	; b8b6
	defb 093h	; b8b7
	defb 08eh	; b8b8
	defb 088h	; b8b9
	defb 083h	; b8ba
	defb 07eh	; b8bb
	defb 078h	; b8bc
	defb 073h	; b8bd
	defb 069h	; b8be
	defb 067h	; b8bf
	defb 061h	; b8c0
	defb 05ch	; b8c1
	defb 056h	; b8c2
	defb 050h	; b8c3
	defb 04ah	; b8c4
	defb 044h	; b8c5
	defb 03eh	; b8c6
	defb 038h	; b8c7
	defb 030h	; b8c8
	defb 02bh	; b8c9
	defb 025h	; b8ca
	defb 01fh	; b8cb
	defb 019h	; b8cc
	defb 012h	; b8cd
	defb 00ch	; b8ce
	defb 006h	; b8cf
	defb 000h	; b8d0

; ----------------------------------------------------------------------
; DATOS tangentes_del_arcotangente: Ocho palabras que 0xB8AF del cartucho
;   recorre de mayor a menor comparando contra el cociente: es la busqueda que
;   convierte una pareja (dx, dy) en un angulo. El `ld b,040h` y el `sub 008h`
;   de 0xB7FF dicen que cada acierto vale ocho grados de los 256 de la
;   circunferencia
;   0xb8d1..0xb8e1  (16 bytes)
DATA_tangentes_del_arcotangente:
	defw 004f6h,00266h,0017dh,000ffh,000aah,00069h,00032h,00000h	; b8d1

; ======================================================================
; CODIGO 0xb8e1..0xba58  (375 bytes)
; ======================================================================


acerca_en_horizontal:
	ld c,000h		;b8e1   ; sin dividir: se acerca a saco
	ld a,(ix+009h)		;b8e3   ; donde esta en horizontal
	sub (ix+00dh)		;b8e6   ; menos donde quiere estar
	call divide_con_signo		;b8e9   ; partido entre lo que diga C
	ld b,d			;b8ec   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y eso es lo que se le suma
	ld c,e			;b8ed
	jp suma_a_la_horizontal		;b8ee
acerca_en_vertical_lento:
	ld c,000h		;b8f1   ; sin dividir tampoco
acerca_en_vertical:
	ld a,(ix+007h)		;b8f3   ; donde esta en vertical
	sub (ix+00ch)		;b8f6   ; menos su destino
	call divide_con_signo		;b8f9
	jp suma_a_la_vertical		;b8fc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
divide_con_signo:
	ld e,a			;b8ff   ; la diferencia, en la mitad baja
	ld d,000h		;b900   ; y la alta a cero
	add a,a			;b902   ; el bit 7 dice si es negativa
	jr nc,L_B906		;b903
	dec d			;b905   ; y entonces la alta va a 0xFF
L_B906:
	ld a,c			;b906   ; C es cuantas veces se parte
	and a			;b907
	jr z,L_B90F		;b908   ; con cero, se deja como esta
L_B90A:
	sra e		;b90a   ; `sra` conserva el signo al dividir
	dec a			;b90c
	jr nz,L_B90A		;b90d
L_B90F:
	jp niega_de		;b90f   ; y sale con el signo puesto
sale_por_el_lado_contrario:
	ld a,(ix+013h)		;b912   ; el rumbo
	ld b,010h		;b915   ; mirando a la derecha, sale por la izquierda
	ld c,000h		;b917
	cp 080h		;b919   ; con el rumbo por debajo de 0x80
	jr nc,L_B920		;b91b
	ld b,0e0h		;b91d   ; y al reves
	inc c			;b91f
L_B920:
	ld (ix+009h),b		;b920   ; la posicion horizontal
	ld (ix+011h),c		;b923   ; y la bandera del lado
	ret			;b926
velocidad_por_el_angulo:
	ld a,(ix+010h)		;b927   ; el contador hace de angulo
	ld hl,0b890h		;b92a   ; la tabla del coseno
	cp 040h		;b92d   ; cada cuadrante entra en la tabla por su lado
	ld c,001h		;b92f   ; el signo, positivo
	jr c,L_B94E		;b931
	cp 080h		;b933
	jr nc,L_B93F		;b935
	sub 080h		;b937   ; el segundo cuadrante entra por 0x80 - a
	neg		;b939
	ld c,000h		;b93b   ; y con el signo cambiado
	jr L_B94E		;b93d
L_B93F:
	cp 0c0h		;b93f
	jr nc,L_B949		;b941
	ld c,000h		;b943
	sub 080h		;b945   ; el tercero, restando 0x80
	jr L_B94E		;b947
L_B949:
	ld c,001h		;b949   ; y el cuarto, negado
	ld b,a			;b94b
	xor a			;b94c
	sub b			;b94d
L_B94E:
	call pon_el_angulo_y_la_posicion		;b94e   ; el valor de la tabla, escalado
	jr c,L_B958		;b951   ; y se suma o se resta al centro
	add a,(ix+00dh)		;b953
	jr angulo_a_posicion		;b956
L_B958:
	ld b,a			;b958
	ld a,(ix+00dh)		;b959
	sub b			;b95c
angulo_a_posicion:
	ld (ix+009h),a		;b95d   ; la horizontal
	ld a,(ix+010h)		;b960   ; ahora el otro eje
	ld hl,0b890h		;b963   ; la tabla del coseno
	cp 040h		;b966   ; y el cuadrante decide por donde
	jr nc,L_B972		;b968
	ld c,001h		;b96a
	ld b,a			;b96c
	ld a,040h		;b96d   ; el primer cuadrante entra por 0x40 - a
	sub b			;b96f
	jr L_B98C		;b970
L_B972:
	cp 080h		;b972
	jr nc,L_B97C		;b974
	ld c,001h		;b976
	sub 040h		;b978   ; el segundo, restando 0x40
	jr L_B98C		;b97a
L_B97C:
	cp 0c0h		;b97c   ; tercer cuadrante
	jr nc,L_B988		;b97e
	ld c,000h		;b980
	ld b,a			;b982
	ld a,0c0h		;b983   ; 0xC0 - a
	sub b			;b985
	jr L_B98C		;b986
L_B988:
	ld c,000h		;b988   ; y el cuarto, restando 0xC0
	sub 0c0h		;b98a
L_B98C:
	call pon_el_angulo_y_la_posicion		;b98c
	jr c,L_B996		;b98f
	add a,(ix+00ch)		;b991
	jr L_B99B		;b994
L_B996:
	ld b,a			;b996
	ld a,(ix+00ch)		;b997
	sub b			;b99a
L_B99B:
	ld (ix+007h),a		;b99b   ; la vertical
	ld a,(ix+010h)		;b99e   ; y el angulo avanza
	add a,d			;b9a1
	ld (ix+010h),a		;b9a2
	ret			;b9a5
pon_el_angulo_y_la_posicion:
	call suma_a_a_hl		;b9a6   ; la entrada de la tabla
	ld a,(hl)			;b9a9
	ld b,e			;b9aa
L_B9AB:
	srl a		;b9ab   ; el radio: dividir el coseno entre 2^E
	djnz L_B9AB		;b9ad
	rr c		;b9af   ; y el signo sale por el acarreo
	ret			;b9b1

; ----------------------------------------------------------------------
; A QUIEN APUNTAN LOS ENEMIGOS CON DOS JUGADORES. No eligen la mas cerca ni la que mas moleste: van turnandose. (0xE150) se conmuta con un `xor 1` en cada llamada, asi que un enemigo apunta a la primera nave y el siguiente a la segunda. Con un solo jugador vivo, todos van a por el.
; ----------------------------------------------------------------------
elige_a_quien_apuntar:
	call donde_esta_la_nave_uno		;b9b2   ; donde esta la nave 1
	ex de,hl			;b9b5   ; la posicion, a DE
	ld a,(0e077h)		;b9b6   ; con los dos vivos
	dec a			;b9b9   ; con uno solo vivo
	jr z,L_B9D3		;b9ba
	dec a			;b9bc
	jr z,L_B9C8		;b9bd
	ld hl,0e150h		;b9bf   ; la marca del turno
	ld a,(hl)			;b9c2
	xor 001h		;b9c3   ; se turna: un cuadro a uno y otro al otro
	ld (hl),a			;b9c5   ; y se guarda para el siguiente
	jr nz,L_B9D3		;b9c6
L_B9C8:
	call donde_esta_la_nave_dos		;b9c8   ; y si no, a la que quede
	ex de,hl			;b9cb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | su posicion
	call el_dos_tiene_bomba		;b9cc   ; y si ese esta muriendose
	jr nz,L_B9D8		;b9cf
	jr L_B9DB		;b9d1
L_B9D3:
	call el_uno_tiene_bomba		;b9d3
	jr z,L_B9DB		;b9d6
L_B9D8:
	ld de,08060h		;b9d8   ; se apunta a un sitio fijo fuera de la pantalla
L_B9DB:
	ld a,e			;b9db
	sub 010h		;b9dc   ; 0x10 pixeles mas arriba
	ld (ix+012h),a		;b9de   ; el destino vertical
	ld (ix+013h),d		;b9e1   ; y el horizontal
	ret			;b9e4
marca_para_apagar:
	inc l			;b9e5
	ld (hl),0feh		;b9e6   ; la clase pasa a 0xFE
	xor a			;b9e8   ; y el resto, a cero
borra_cuatro:
	inc l			;b9e9   ; los cuatro bytes que quedan
	ld (hl),a			;b9ea
	inc l			;b9eb
	ld (hl),a			;b9ec
	inc l			;b9ed
	ld (hl),a			;b9ee
	inc l			;b9ef
	ld (hl),a			;b9f0
	ret			;b9f1
apaga_todos_los_enemigos:
	ld hl,0e161h		;b9f2
	ld b,00eh		;b9f5   ; los catorce huecos
L_B9F7:
	push hl			;b9f7
	push bc			;b9f8
	ld a,(hl)			;b9f9   ; 0xFF: hueco vacio
	inc a			;b9fa
	jr z,L_BA0A		;b9fb
	dec l			;b9fd
	ld a,(hl)			;b9fe   ; si ademas la clase es cero
	and a			;b9ff
	push hl			;ba00
	push af			;ba01
	call z,apaga_ese_enemigo		;ba02   ; se borra del todo
	pop af			;ba05   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;ba06
	call nz,marca_para_apagar		;ba07   ; y si no, se marca para apagar
L_BA0A:
	pop bc			;ba0a
	pop hl			;ba0b
	ld de,00020h		;ba0c   ; 0x20 bytes hasta el siguiente
	add hl,de			;ba0f
	djnz L_B9F7		;ba10
	ret			;ba12
marca_al_jefe_para_apagar:
	ld hl,0e320h		;ba13   ; el hueco del jefe
	jr marca_para_apagar		;ba16
suma_a_la_vertical:
	ld l,(ix+002h)		;ba18   ; la velocidad vertical que lleva
	ld h,(ix+003h)		;ba1b
	add hl,de			;ba1e   ; mas lo que se le suma
pon_la_vertical:
	ld (ix+002h),l		;ba1f
	ld (ix+003h),h		;ba22
	ret			;ba25
suma_a_la_horizontal:
	ld l,(ix+004h)		;ba26   ; y lo mismo con la horizontal
	ld h,(ix+005h)		;ba29
	add hl,bc			;ba2c
pon_la_horizontal:
	ld (ix+004h),l		;ba2d
	ld (ix+005h),h		;ba30
	ret			;ba33
pon_las_dos_velocidades:		; DE la vertical y BC la horizontal
	push ix		;ba34   ; DE la vertical y BC la horizontal
	pop hl			;ba36   ; el bloque, en HL
	inc l			;ba37   ; dos bytes: la velocidad vertical
	inc l			;ba38
	ld (hl),e			;ba39
	inc l			;ba3a
	ld (hl),d			;ba3b
	inc l			;ba3c
	ld (hl),c			;ba3d   ; y otros dos: la horizontal
	inc l			;ba3e
	ld (hl),b			;ba3f
	ret			;ba40
cuenta_de_enemigo:		; Un contador que no vuelve nunca a cero: el dado barato del cartucho
	ld hl,0e152h		;ba41
	inc (hl)			;ba44   ; uno mas, y da la vuelta sola en 256
	ld a,(hl)			;ba45
	ret			;ba46
alterna_cada_ocho:
	ld d,008h		;ba47   ; el bit 3 del contador de cuadros
	jr L_BA4D		;ba49
alterna_cada_cuatro:
	ld d,004h		;ba4b   ; o el bit 2, que alterna el doble de deprisa
L_BA4D:
	ld a,(0e003h)		;ba4d   ; el contador
	and d			;ba50
	jr nz,L_BA54		;ba51   ; con el bit puesto se queda B
	ld b,c			;ba53   ; y sin el, C
L_BA54:
	ld c,e			;ba54   ; el color va en E
	jp pon_el_dibujo		;ba55

; ----------------------------------------------------------------------
; DATOS codigo_al_que_no_llega_nadie_2: `ld de,0010h` y un `jr` a 0xBA5D, o
;   sea la variante de 0x10 de lo que hay justo debajo. Ningun salto entra
;   aqui
;   0xba58..0xba5d  (5 bytes)
DATA_codigo_al_que_no_llega_nadie_2:
	defb 011h,010h,000h,018h,003h	; ba58

; ======================================================================
; CODIGO 0xba5d..0xba65  (8 bytes)
; ======================================================================


baja_veinte:
	ld de,00020h		;ba5d
baja_lo_que_diga_de:
	call niega_de		;ba60
	jr $-75		;ba63

; ----------------------------------------------------------------------
; DATOS codigo_al_que_no_llega_nadie_3: `ld a,(ix+011h)`, `rra` y un `jr nc`:
;   seis bytes que tampoco alcanza nadie
;   0xba65..0xba6b  (6 bytes)
DATA_codigo_al_que_no_llega_nadie_3:
	defb 0ddh,07eh,011h,01fh,030h,005h	; ba65

; ======================================================================
; CODIGO 0xba6b..0xba78  (13 bytes)
; ======================================================================


va_a_la_izquierda:
	ld bc,00020h		;ba6b
L_BA6E:
	jr $-72		;ba6e
va_a_la_derecha:
	ld bc,00020h		;ba70
va_a_la_derecha_deprisa:
	call niega_bc		;ba73
	jr $-80		;ba76

; ----------------------------------------------------------------------
; DATOS codigo_al_que_no_llega_nadie_4: Y once mas, con la misma forma. Los
;   cuatro trozos huerfanos del cartucho suman 27 bytes
;   0xba78..0xba83  (11 bytes)
DATA_codigo_al_que_no_llega_nadie_4:
	defb 0ddh,07eh,011h,01fh,001h,010h,000h,038h,0f2h,018h,0ebh	; ba78  .~.....8...

; ======================================================================
; CODIGO 0xba83..0xbb53  (208 bytes)
; ======================================================================


apunta_y_avanza:
	call angulo_hacia_la_nave		;ba83   ; el rumbo, en seno y coseno
	call seno_y_coseno_del_contador		;ba86   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el seno y el coseno de ese rumbo
	push de			;ba89   ; el seno, a salvo
	ld e,c			;ba8a   ; y el coseno primero
	ld d,b			;ba8b
	call escala_la_velocidad		;ba8c   ; se escala
	call pon_la_vertical		;ba8f   ; y se le pone a los dos ejes
	pop de			;ba92
	call escala_la_velocidad		;ba93
	jp pon_la_horizontal		;ba96
escala_la_velocidad:
	bit 7,d		;ba99   ; el signo aparte
	push af			;ba9b   ; el signo, a la pila
	call nz,niega_de		;ba9c   ; y el valor, en positivo
	ld l,e			;ba9f   ; la velocidad base
	ld h,d			;baa0
	add hl,hl			;baa1   ; por dos
	ld a,(ix+000h)		;baa2   ; la clase del enemigo
	and a			;baa5
	add hl,de			;baa6   ; mas uno: van tres veces la base
	jr z,L_BAB5		;baa7
	cp 007h		;baa9   ; la clase 7 no lleva el tercer sumando
	jr z,L_BAAE		;baab
	add hl,de			;baad   ; las demas llevan cuatro
L_BAAE:
	ld a,(0e07eh)		;baae   ; y de la fase 2 en adelante, uno mas: van mas deprisa
	and a			;bab1   ; en la primera vuelta, no
	jr z,L_BAB5		;bab2
	add hl,de			;bab4   ; y en las siguientes, cinco
L_BAB5:
	pop af			;bab5
	call nz,niega_hl		;bab6   ; y se le devuelve el signo
	ret			;bab9   ; DISCO: al gancho en vez de `ret`
pon_el_dibujo_y_el_paso:
	call alterna_cada_ocho		;baba   ; el dibujo y, de paso, el paso en B
	ld b,(ix+001h)		;babd   ; y el paso, en B
	ret			;bac0
coloca_los_enemigos:
	ld b,00eh		;bac1   ; los catorce
	ld ix,0e160h		;bac3
	ld de,0efc8h		;bac7   ; al bloque de sprites que les toca
L_BACA:
	push bc			;baca   ; los catorce
	push ix		;bacb
	pop hl			;bacd
	ld a,007h		;bace   ; siete bytes: la posicion
	add a,l			;bad0
	ld l,a			;bad1
	call coloca_uno		;bad2
	ld bc,00020h		;bad5   ; 0x20 hasta el siguiente
	add ix,bc		;bad8
	pop bc			;bada
	djnz L_BACA		;badb
	ret			;badd
coloca_uno:
	push hl			;bade
	ld a,(hl)			;badf   ; la vertical
	sub 0c0h		;bae0   ; fuera de la pantalla por abajo
	cp 020h		;bae2   ; 0x20 pixeles de margen por abajo
	call c,apaga_el_enemigo		;bae4   ; y el enemigo se apaga
	ld a,(ix+000h)		;bae7
	cp 00ah		;baea   ; la clase 0x0A
	jr nz,L_BAF4		;baec
	ld a,(ix+001h)		;baee
	and a			;baf1
	jr z,L_BAFE		;baf2
L_BAF4:
	ld a,(ix+009h)		;baf4   ; y por la derecha, igual
	sub 0f8h		;baf7   ; ocho pixeles de margen por la derecha
	cp 008h		;baf9
	call c,apaga_el_enemigo		;bafb
L_BAFE:
	pop hl			;bafe
	ldi		;baff   ; los cuatro bytes del sprite
	inc l			;bb01   ; saltando el byte de en medio
	ldi		;bb02   ; la horizontal, el patron y el color
	ldi		;bb04
	ldi		;bb06
	ret			;bb08
coloca_al_jefe:
	ld hl,0bb58h		;bb09   ; el guion de casillas del jefe
	ld bc,0bb53h		;bb0c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los codigos de casilla
	ld de,0efb8h		;bb0f   ; y el bloque de sprites del jefe
	ld a,(0e321h)		;bb12   ; con 0xFE, el jefe se esta muriendo
	cp 0feh		;bb15
	jr nz,L_BB25		;bb17
	ld bc,0bb65h		;bb19   ; con el juego de casillas de "muriendose"
	ld a,(0e32ah)		;bb1c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y si ademas lleva la marca
	and a			;bb1f
	jr z,L_BB25		;bb20
	ld bc,0bb6ah		;bb22   ; el tercero
L_BB25:
	ld a,(0e327h)		;bb25   ; la posicion, mas el desvio de cada casilla
	add a,(hl)			;bb28   ; el desvio de esta casilla
	ld (de),a			;bb29   ; al bloque de sprites
	inc hl			;bb2a   ; a la siguiente
	inc de			;bb2b
	ld a,(0e329h)		;bb2c   ; y la vertical igual
	add a,(hl)			;bb2f
	ld (de),a			;bb30
	inc hl			;bb31
	inc de			;bb32
	ld a,(bc)			;bb33   ; y su patron
	ld (de),a			;bb34
	inc bc			;bb35
	inc de			;bb36
	push hl			;bb37
	ld hl,0bb60h		;bb38   ; el color, que depende de la fase
	call la_fase_de_uno_a_cinco		;bb3b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la fase, de 1 a 5
	call suma_a_a_hl		;bb3e
	ld a,(0e321h)		;bb41   ; el estado del jefe
	cp 0feh		;bb44   ; 0xFE es muriendose
	ld a,(hl)			;bb46   ; y muriendose, blanco
	jr nz,L_BB4B		;bb47
	ld a,00fh		;bb49
L_BB4B:
	ld (de),a			;bb4b   ; el color, al bloque
	pop hl			;bb4c
	inc de			;bb4d
	ld a,(bc)			;bb4e
	inc a			;bb4f   ; hasta el 0xFF que cierra el guion
	ret z			;bb50
	jr L_BB25		;bb51

; ----------------------------------------------------------------------
; DATOS tres_juegos_de_casillas: Tres tandas cerradas por 0xFF que 0xBB09
;   elige segun (0xE321) y (0xE32A): las casillas con las que se dibuja el
;   jefe
;   0xbb53..0xbb6f  (28 bytes)
DATA_tres_juegos_de_casillas:
	defb 0d0h	; bb53
	defb 0d8h	; bb54
	defb 0d4h	; bb55
	defb 0dch	; bb56
	defb 0ffh	; bb57
	defb 0f0h	; bb58
	defb 0f0h	; bb59
	defb 000h	; bb5a
	defb 0f0h	; bb5b
	defb 0f0h	; bb5c
	defb 000h	; bb5d
	defb 000h	; bb5e
	defb 000h	; bb5f
	defb 003h	; bb60
	defb 00fh	; bb61
	defb 007h	; bb62
	defb 00fh	; bb63
	defb 007h	; bb64
	defb 0b0h	; bb65
	defb 0b8h	; bb66
	defb 0b4h	; bb67
	defb 0bch	; bb68
	defb 0ffh	; bb69
	defb 0c0h	; bb6a
	defb 0c8h	; bb6b
	defb 0c4h	; bb6c
	defb 0cch	; bb6d
	defb 0ffh	; bb6e

; ======================================================================
; CODIGO 0xbb6f..0xbcac  (317 bytes)
; ======================================================================


saca_la_oleada_del_jefe:
	ld a,(0e154h)		;bb6f   ; la marca de que hay jefe
	and a			;bb72   ; sin jefe, nada
	ret z			;bb73
	ld a,(0e151h)		;bb74   ; la marca de la tanda final
	and a			;bb77
	jp nz,la_tanda_del_final		;bb78
	ld hl,0e15bh		;bb7b
	ld a,(hl)			;bb7e   ; la espera hasta la oleada siguiente
	and a			;bb7f
	jr z,el_siguiente_paso_del_jefe		;bb80
	dec (hl)			;bb82   ; uno menos
L_BB83:
	ld hl,0e15dh		;bb83   ; y la espera entre uno y otro
	ld a,(hl)			;bb86   ; el reloj de entre enemigos
	and a			;bb87
	jr z,reparte_los_que_nacen		;bb88
	dec (hl)			;bb8a   ; uno menos
	ret			;bb8b
reparte_los_que_nacen:
	call elige_cuantos_huecos		;bb8c
recorre_los_catorce_3:
	ld a,(ix+001h)		;bb8f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el paso del enemigo
	and a			;bb92   ; solo los que estan a cero
	jr nz,L_BBBC		;bb93
	call al_paso_siguiente		;bb95   ; el enemigo arranca
	ld a,(ix+000h)		;bb98
	cp 017h		;bb9b   ; la clase 0x17
	jr nz,L_BBAD		;bb9d
	ld a,(ix+009h)		;bb9f   ; se apunta por que lado esta la nave
	cp 078h		;bba2   ; contra la mitad de la pantalla
	ld (ix+01ch),000h		;bba4   ; con la marca a cero
	jr c,L_BBAD		;bba8
	inc (ix+01ch)		;bbaa   ; o a uno
L_BBAD:
	ld a,(ix+000h)		;bbad   ; su clase
	cp 021h		;bbb0   ; la clase 0x21 no gasta espera
	jr z,L_BBBC		;bbb2
	ld a,(0e15ch)		;bbb4   ; y los demas recargan la espera
	ld (0e15dh),a		;bbb7
	and a			;bbba
	ret nz			;bbbb
L_BBBC:
	ld de,00020h		;bbbc   ; 0x20 bytes hasta el siguiente
	add ix,de		;bbbf
	djnz recorre_los_catorce_3		;bbc1
	ret			;bbc3
el_siguiente_paso_del_jefe:
	call la_fase_de_uno_a_cinco		;bbc4   ; el guion del jefe de esta fase
	ld hl,0be51h		;bbc7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la tabla de guiones
	call palabra_de_tabla		;bbca
	ld a,(0e156h)		;bbcd   ; por donde va
	call suma_a_a_de		;bbd0   ; se avanza hasta el paso
	ld a,(de)			;bbd3
	inc a			;bbd4   ; y al llegar al 0xFF, vuelta a empezar
	jr nz,L_BBDD		;bbd5
	xor a			;bbd7
	ld (0e156h),a		;bbd8   ; el paso, a cero
	jr el_siguiente_paso_del_jefe		;bbdb
L_BBDD:
	dec a			;bbdd   ; menos uno, por dos
	add a,a			;bbde   ; dos bytes por oleada
	ld de,0bef1h		;bbdf   ; la tabla de velocidades
	call suma_a_a_de		;bbe2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;bbe5   ; el primer byte
	and 03fh		;bbe6   ; los seis bits bajos: la clase
	ld (0e15ah),a		;bbe8   ; la clase que sale
	ld a,(de)			;bbeb
	and 0c0h		;bbec   ; y los dos altos, rotados: cuantos vienen
	rlca			;bbee   ; una vuelta
	rlca			;bbef   ; dos vueltas
	rlca			;bbf0   ; tres: ya son los bits 0 y 1
	ld (0e159h),a		;bbf1   ; cuantos salen
	inc de			;bbf4   ; y el byte siguiente
	ld a,(de)			;bbf5   ; los cuatro bits bajos, por ocho: lo que se espera hasta la oleada siguiente
	and 00fh		;bbf6
	add a,a			;bbf8   ; por dos
	add a,a			;bbf9   ; por cuatro
	add a,a			;bbfa   ; por ocho
	ld (0e15bh),a		;bbfb
	ld a,(de)			;bbfe
	and 030h		;bbff   ; y los bits 4 y 5: lo que se espera entre uno y otro
	rrca			;bc01   ; una vuelta
	rrca			;bc02   ; dos: ya son los bits 2 y 3
	ld (0e15ch),a		;bc03
	ld (0e15dh),a		;bc06   ; y la cuenta arranca ahi
	ld a,(de)			;bc09   ; el mismo byte otra vez
	rla			;bc0a   ; el bit 7
	jr nc,L_BC1B		;bc0b
	rla			;bc0d   ; y el 6
	jr nc,L_BC17		;bc0e
	ld a,(0e07eh)		;bc10   ; solo en la fase 3
	cp 002h		;bc13
	jr nz,L_BC1B		;bc15
L_BC17:
	ld a,001h		;bc17
	jr L_BC1C		;bc19
L_BC1B:
	xor a			;bc1b
L_BC1C:
	ld (0e366h),a		;bc1c   ; deciden si estos disparan
	ld hl,0e156h		;bc1f
	inc (hl)			;bc22   ; un paso mas del guion
	ld a,(hl)			;bc23
	inc a			;bc24   ; y si desborda, se queda arriba
	jr nz,L_BC28		;bc25
	ld (hl),a			;bc27
L_BC28:
	ld hl,0e161h		;bc28   ; los siete primeros huecos
	ld de,00020h		;bc2b
	ld bc,00700h		;bc2e
L_BC31:
	ld a,(hl)			;bc31
	inc a			;bc32   ; se cuentan los libres
	jr nz,L_BC36		;bc33
	inc c			;bc35
L_BC36:
	add hl,de			;bc36
	djnz L_BC31		;bc37
	ld a,c			;bc39
	cp 003h		;bc3a   ; y con menos de tres no se saca la tanda
	ret c			;bc3c
	call saca_la_tanda		;bc3d
	jp L_BB83		;bc40   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
elige_cuantos_huecos:
	ld a,(0e151h)		;bc43   ; con el final puesto, los catorce
	and a			;bc46
	ld b,00eh		;bc47
	jr nz,L_BC4D		;bc49
	ld b,007h		;bc4b   ; y si no, solo los siete primeros
L_BC4D:
	ld ix,0e160h		;bc4d
	ret			;bc51
saca_la_tanda:
	call elige_cuantos_huecos		;bc52
L_BC55:
	push bc			;bc55   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+001h)		;bc56   ; se busca un hueco libre
	inc a			;bc59
	call z,nace_el_enemigo		;bc5a
	pop bc			;bc5d
	ld a,(0e159h)		;bc5e   ; hasta colocarlos todos
	and a			;bc61
	ret z			;bc62
	ld de,00020h		;bc63   ; treinta y dos bytes por hueco
	add ix,de		;bc66
	djnz L_BC55		;bc68
	ret			;bc6a
la_tanda_del_final:
	ld a,(0e15fh)		;bc6b   ; la espera entre tandas
	and a			;bc6e
	jr nz,L_BC96		;bc6f   ; todavia no toca
	ld a,021h		;bc71   ; la clase 0x21, uno cada vez
	ld (0e15ah),a		;bc73   ; la clase que se va a sacar
	ld a,001h		;bc76
	ld (0e159h),a		;bc78   ; uno solo
	call saca_la_tanda		;bc7b
	call reparte_los_que_nacen		;bc7e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,008h		;bc81   ; y ocho cuadros de espera
	ld (0e15fh),a		;bc83
	ld hl,0e15eh		;bc86   ; dieciseis tandas
	inc (hl)			;bc89   ; una tanda mas
	ld a,(hl)			;bc8a
	cp 010h		;bc8b   ; y se acaba
	ret c			;bc8d
	xor a			;bc8e   ; se reinicia la cuenta
	ld (hl),a			;bc8f
	inc l			;bc90   ; y la espera tambien
	ld (hl),a			;bc91
	ld (0e151h),a		;bc92   ; y se suelta la bandera del final
	ret			;bc95
L_BC96:
	ld hl,0e15fh		;bc96
	dec (hl)			;bc99   ; un cuadro menos de espera
	ret			;bc9a
pon_la_espera_de_disparo:
	ld a,(0e07eh)		;bc9b   ; la fase manda la espera entre disparos
	ld hl,0bcach		;bc9e
	call suma_a_a_hl		;bca1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;bca4
	ld (ix+00eh),a		;bca5
	ld (ix+00fh),a		;bca8
	ret			;bcab

; ----------------------------------------------------------------------
; DATOS tres_esperas: 0xBC9E indexa con (0xE07E), la vuelta: cuanto tarda un
;   enemigo en disparar
;   0xbcac..0xbcaf  (3 bytes)
DATA_tres_esperas:
	defb 020h	; bcac
	defb 018h	; bcad
	defb 010h	; bcae

; ======================================================================
; CODIGO 0xbcaf..0xbd19  (106 bytes)
; ======================================================================


nace_el_enemigo:
	ld hl,0e159h		;bcaf
	dec (hl)			;bcb2   ; uno menos por colocar
	ld (ix+001h),000h		;bcb3
	ld (ix+016h),001h		;bcb7
	ld a,(0e366h)		;bcbb   ; con la marca puesta, se le da espera de disparo
	and a			;bcbe
	call nz,pon_la_espera_de_disparo		;bcbf
	ld a,(0e15ah)		;bcc2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+000h),a		;bcc5   ; su clase
	ld hl,0be28h		;bcc8   ; y cuantos pasos da
	call suma_a_a_hl		;bccb
	ld b,(hl)			;bcce
	djnz $+78		;bccf
	call elige_a_quien_apuntar		;bcd1   ; apunta a la nave
	call sale_por_el_lado_contrario		;bcd4
rumbo_al_azar:
	call cuenta_de_enemigo		;bcd7   ; el dado barato
	and 003h		;bcda   ; dos bits: cuatro rumbos
	ld hl,0bd19h		;bcdc   ; la tabla de rumbos
	call suma_a_a_hl		;bcdf
	ld a,(hl)			;bce2   ; el angulo
	ld (ix+00dh),a		;bce3   ; apuntado en el enemigo
	ld b,0e8h		;bce6   ; arriba del todo
	ld c,a			;bce8   ; con ese rumbo
	call pon_la_posicion		;bce9
	ld a,(ix+000h)		;bcec   ; la clase 0x1E
	cp 01eh		;bcef   ; la mariposa
	jr z,L_BD01		;bcf1
	cp 008h		;bcf3   ; la 8
	jp z,baja_despacio		;bcf5
	sub 01fh		;bcf8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 003h		;bcfa
	jr c,L_BD09		;bcfc
	jp apunta_y_avanza		;bcfe
L_BD01:
	ld de,00060h		;bd01   ; la vertical
	ld bc,00100h		;bd04   ; y la horizontal
	jr L_BD16		;bd07
L_BD09:
	ld a,(ix+011h)		;bd09   ; salen a un lado o al otro
	and a			;bd0c
	ld de,00200h		;bd0d
	ld bc,00400h		;bd10
	call nz,niega_bc		;bd13
L_BD16:
	jp pon_las_dos_velocidades		;bd16   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS cuatro_rumbos: 0xBD9C del cartucho indexa con los dos bits bajos del
;   contador de 0xBA41
;   0xbd19..0xbd1d  (4 bytes)
DATA_cuatro_rumbos:
	defb 020h	; bd19
	defb 060h	; bd1a
	defb 0a0h	; bd1b
	defb 0e0h	; bd1c

; ======================================================================
; CODIGO 0xbd1d..0xbe28  (267 bytes)
; ======================================================================


L_BD1D:
	djnz nace_con_rumbo_al_azar		;bd1d
nace_por_arriba_o_por_abajo:
	call cuenta_de_enemigo		;bd1f   ; el dado barato
	rra			;bd22   ; y sale por arriba
	ld a,030h		;bd23
	jr c,L_BD28		;bd25
	rlca			;bd27   ; o por abajo
L_BD28:
	ld (ix+007h),a		;bd28
	ld a,(ix+000h)		;bd2b
	cp 022h		;bd2e   ; la clase 0x22
	jr z,L_BD37		;bd30
	ld bc,00805h		;bd32
	jr L_BD43		;bd35
L_BD37:
	ld a,(0e152h)		;bd37   ; alterna dos sitios
	rra			;bd3a
	ld bc,00403h		;bd3b
	jr c,L_BD43		;bd3e
	ld bc,0ecfdh		;bd40
L_BD43:
	ld (ix+009h),b		;bd43
	ld (ix+005h),c		;bd46
	ret			;bd49
nace_con_rumbo_al_azar:
	djnz L_BD68		;bd4a
L_BD4C:
	ld a,r		;bd4c   ; el refresco del Z80, de dado
	add a,a			;bd4e
	sub 0d0h		;bd4f   ; se busca un valor entre 0x30 y 0x70
	cp 040h		;bd51
	jr c,L_BD4C		;bd53   ; y si no cae ahi, otra vuelta
	ld b,0e8h		;bd55
	ld c,a			;bd57
	call pon_la_posicion		;bd58
	ld a,(ix+000h)		;bd5b
	cp 025h		;bd5e   ; la clase 0x25 solo baja
	jr z,baja_despacio		;bd60
apunta_y_arranca:
	call elige_a_quien_apuntar		;bd62   ; apunta a la nave y arranca
	jp apunta_y_avanza		;bd65   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_BD68:
	djnz L_BDA6		;bd68
	call cuenta_de_enemigo		;bd6a   ; el dado barato
	rra			;bd6d
	ld bc,00305h		;bd6e
	jr c,L_BD76		;bd71
	ld bc,0fdech		;bd73
L_BD76:
	ld a,r		;bd76   ; el refresco, otra vez de dado
	cp 0b0h		;bd78   ; hasta que salga por debajo de 0xB0
	jr nc,L_BD76		;bd7a
	ld l,000h		;bd7c
	ld h,b			;bd7e
	call pon_la_horizontal		;bd7f
	ld b,a			;bd82   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr pon_la_posicion		;bd83
nace_por_un_lado:
	call cuenta_de_enemigo		;bd85   ; arriba
	rra			;bd88
	ld b,0e8h		;bd89
	jr c,L_BD8F		;bd8b
	ld b,010h		;bd8d   ; o abajo
L_BD8F:
	ld (ix+009h),b		;bd8f
baja_despacio:
	ld (ix+003h),003h		;bd92   ; tres pixeles por cuadro
	ret			;bd96
nace_por_el_lado_contrario:
	ld a,(ix+013h)		;bd97   ; segun por que lado tenga la nave
	cp 078h		;bd9a
	ld bc,00805h		;bd9c
	jr c,L_BD43		;bd9f
	ld bc,0e8fbh		;bda1
	jr L_BD43		;bda4
L_BDA6:
	djnz L_BDB1		;bda6
	ld (ix+003h),005h		;bda8   ; cinco por cuadro
	ld bc,0e8c0h		;bdac
	jr pon_la_posicion		;bdaf
L_BDB1:
	djnz L_BDCD		;bdb1
	ld bc,00300h		;bdb3
	ld e,c			;bdb6
	ld d,c			;bdb7
	call pon_las_dos_velocidades		;bdb8
	ld (ix+00ch),020h		;bdbb   ; y va hacia una esquina
	ld (ix+00dh),080h		;bdbf
	ld bc,00880h		;bdc3
pon_la_posicion:
	ld (ix+007h),b		;bdc6
	ld (ix+009h),c		;bdc9
	ret			;bdcc
L_BDCD:
	djnz L_BDE5		;bdcd
	ld (ix+003h),0fdh		;bdcf   ; sube deprisa
	ld b,0bfh		;bdd3
	ld hl,0e153h		;bdd5
	ld a,(hl)			;bdd8   ; y alterna los dos lados
	and a			;bdd9
	ld c,0e0h		;bdda
	jr z,L_BDE0		;bddc
	ld c,010h		;bdde
L_BDE0:
	xor 001h		;bde0
	ld (hl),a			;bde2
	jr pon_la_posicion		;bde3
L_BDE5:
	call elige_a_quien_apuntar		;bde5
	ld (ix+007h),0e8h		;bde8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | arriba del todo
	call sale_por_el_lado_contrario		;bdec
	ld a,(ix+000h)		;bdef   ; la clase 5
	cp 005h		;bdf2
	jr z,nace_por_un_lado		;bdf4
	cp 016h		;bdf6   ; la 0x16
	jr z,baja_despacio		;bdf8
	cp 012h		;bdfa   ; la 0x12
	jr z,L_BE09		;bdfc
	cp 013h		;bdfe   ; la 0x13
	jr z,L_BE19		;be00
	cp 017h		;be02   ; y la 0x17
	jr z,nace_por_el_lado_contrario		;be04
	jp apunta_y_avanza		;be06
L_BE09:
	ld a,(ix+011h)		;be09
	and a			;be0c
	ld de,00100h		;be0d
	ld bc,00800h		;be10
	call nz,niega_bc		;be13
L_BE16:
	jp pon_las_dos_velocidades		;be16   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_BE19:
	ld de,00700h		;be19   ; baja deprisa
	ld bc,00300h		;be1c
	ld a,(ix+011h)		;be1f
	rra			;be22
	call c,niega_bc		;be23
	jr L_BE16		;be26

; ----------------------------------------------------------------------
; DATOS pasos_de_entrada: 41 valores, uno por clase de enemigo: cuantos pasos
;   da al nacer antes de ponerse a lo suyo. 0xBD88 del cartucho indexa aqui
;   con la clase y lo que saca es la cuenta del `djnz` de 0xBD8F del cartucho
;   0xbe28..0xbe51  (41 bytes)
DATA_pasos_de_entrada:
	defb 000h	; be28
	defb 003h	; be29
	defb 003h	; be2a
	defb 001h	; be2b
	defb 000h	; be2c
	defb 000h	; be2d
	defb 005h	; be2e
	defb 000h	; be2f
	defb 000h	; be30
	defb 000h	; be31
	defb 000h	; be32
	defb 000h	; be33
	defb 000h	; be34
	defb 000h	; be35
	defb 000h	; be36
	defb 000h	; be37
	defb 000h	; be38
	defb 000h	; be39
	defb 000h	; be3a
	defb 000h	; be3b
	defb 000h	; be3c
	defb 000h	; be3d
	defb 000h	; be3e
	defb 000h	; be3f
	defb 000h	; be40
	defb 000h	; be41
	defb 001h	; be42
	defb 001h	; be43
	defb 001h	; be44
	defb 001h	; be45
	defb 001h	; be46
	defb 001h	; be47
	defb 001h	; be48
	defb 001h	; be49
	defb 002h	; be4a
	defb 002h	; be4b
	defb 003h	; be4c
	defb 003h	; be4d
	defb 004h	; be4e
	defb 006h	; be4f
	defb 007h	; be50

; ----------------------------------------------------------------------
; DATOS tabla_de_guiones_del_jefe: Cinco punteros, uno por fase (con sus
;   punteros recolocados)
;   0xbe51..0xbe5b  (10 bytes)
DATA_tabla_de_guiones_del_jefe:
	defb 05bh,0beh,075h,0beh,096h,0beh,0afh,0beh,0c8h,0beh	; be51  [.u.......

; ----------------------------------------------------------------------
; DATOS guiones_del_jefe: La lista de clases que va soltando el jefe de cada
;   fase, cerrada con 0xFF: 0xBC8D del cartucho la recorre con (0xE156) y
;   vuelve a empezar al llegar al final
;   0xbe5b..0xbef1  (150 bytes)
DATA_guiones_del_jefe:
	defb 000h	; be5b
	defb 000h	; be5c
	defb 000h	; be5d
	defb 000h	; be5e
	defb 001h	; be5f
	defb 001h	; be60
	defb 001h	; be61
	defb 002h	; be62
	defb 002h	; be63
	defb 002h	; be64
	defb 003h	; be65
	defb 003h	; be66
	defb 004h	; be67
	defb 021h	; be68
	defb 000h	; be69
	defb 001h	; be6a
	defb 002h	; be6b
	defb 003h	; be6c
	defb 004h	; be6d
	defb 000h	; be6e
	defb 001h	; be6f
	defb 002h	; be70
	defb 003h	; be71
	defb 004h	; be72
	defb 021h	; be73
	defb 0ffh	; be74
	defb 005h	; be75
	defb 005h	; be76
	defb 005h	; be77
	defb 006h	; be78
	defb 006h	; be79
	defb 007h	; be7a
	defb 007h	; be7b
	defb 006h	; be7c
	defb 021h	; be7d
	defb 007h	; be7e
	defb 008h	; be7f
	defb 008h	; be80
	defb 009h	; be81
	defb 009h	; be82
	defb 021h	; be83
	defb 00ah	; be84
	defb 00ah	; be85
	defb 00ah	; be86
	defb 005h	; be87
	defb 006h	; be88
	defb 007h	; be89
	defb 005h	; be8a
	defb 006h	; be8b
	defb 008h	; be8c
	defb 005h	; be8d
	defb 006h	; be8e
	defb 007h	; be8f
	defb 009h	; be90
	defb 00ah	; be91
	defb 008h	; be92
	defb 007h	; be93
	defb 021h	; be94
	defb 0ffh	; be95
	defb 00bh	; be96
	defb 00bh	; be97
	defb 00bh	; be98
	defb 00ch	; be99
	defb 00ch	; be9a
	defb 00dh	; be9b
	defb 00dh	; be9c
	defb 00dh	; be9d
	defb 00eh	; be9e
	defb 00eh	; be9f
	defb 00eh	; bea0
	defb 00fh	; bea1
	defb 00fh	; bea2
	defb 010h	; bea3
	defb 010h	; bea4
	defb 010h	; bea5
	defb 00bh	; bea6
	defb 00ch	; bea7
	defb 00dh	; bea8
	defb 00eh	; bea9
	defb 00fh	; beaa
	defb 010h	; beab
	defb 00eh	; beac
	defb 00fh	; bead
	defb 0ffh	; beae
	defb 011h	; beaf
	defb 011h	; beb0
	defb 011h	; beb1
	defb 012h	; beb2
	defb 012h	; beb3
	defb 012h	; beb4
	defb 013h	; beb5
	defb 013h	; beb6
	defb 014h	; beb7
	defb 014h	; beb8
	defb 014h	; beb9
	defb 021h	; beba
	defb 021h	; bebb
	defb 016h	; bebc
	defb 016h	; bebd
	defb 016h	; bebe
	defb 011h	; bebf
	defb 012h	; bec0
	defb 013h	; bec1
	defb 014h	; bec2
	defb 015h	; bec3
	defb 016h	; bec4
	defb 021h	; bec5
	defb 013h	; bec6
	defb 0ffh	; bec7
	defb 017h	; bec8
	defb 017h	; bec9
	defb 017h	; beca
	defb 017h	; becb
	defb 018h	; becc
	defb 018h	; becd
	defb 018h	; bece
	defb 021h	; becf
	defb 019h	; bed0
	defb 019h	; bed1
	defb 019h	; bed2
	defb 01ah	; bed3
	defb 01ah	; bed4
	defb 01ah	; bed5
	defb 01ah	; bed6
	defb 01bh	; bed7
	defb 01bh	; bed8
	defb 01bh	; bed9
	defb 01bh	; beda
	defb 01ch	; bedb
	defb 01ch	; bedc
	defb 01ch	; bedd
	defb 01dh	; bede
	defb 01dh	; bedf
	defb 01dh	; bee0
	defb 01eh	; bee1
	defb 01eh	; bee2
	defb 021h	; bee3
	defb 01fh	; bee4
	defb 01fh	; bee5
	defb 020h	; bee6
	defb 019h	; bee7
	defb 01ah	; bee8
	defb 01bh	; bee9
	defb 01ch	; beea
	defb 01dh	; beeb
	defb 01eh	; beec
	defb 01fh	; beed
	defb 020h	; beee
	defb 021h	; beef
	defb 0ffh	; bef0

; ----------------------------------------------------------------------
; DATOS velocidades_del_jefe: los 68 primeros bytes de velocidades_del_jefe
;   del cartucho (0xBFB1), los mismos: los seis bits bajos de cada uno van a
;   (0xE15A) y los dos altos, rotados, a (0xE159)
;   0xbef1..0xbf35  (68 bytes)
DATA_velocidades_del_jefe:
	defb 08ch	; bef1
	defb 018h	; bef2
	defb 08dh	; bef3
	defb 098h	; bef4
	defb 08eh	; bef5
	defb 028h	; bef6
	defb 08fh	; bef7
	defb 0d8h	; bef8
	defb 09eh	; bef9
	defb 0c8h	; befa
	defb 090h	; befb
	defb 018h	; befc
	defb 0d1h	; befd
	defb 018h	; befe
	defb 084h	; beff
	defb 018h	; bf00
	defb 09ah	; bf01
	defb 018h	; bf02
	defb 092h	; bf03
	defb 098h	; bf04
	defb 0d3h	; bf05
	defb 0d8h	; bf06
	defb 094h	; bf07
	defb 018h	; bf08
	defb 095h	; bf09
	defb 018h	; bf0a
	defb 096h	; bf0b
	defb 0efh	; bf0c
	defb 0c5h	; bf0d
	defb 01fh	; bf0e
	defb 09bh	; bf0f
	defb 028h	; bf10
	defb 0e5h	; bf11
	defb 0f8h	; bf12
	defb 09ch	; bf13
	defb 028h	; bf14
	defb 0e2h	; bf15
	defb 0b8h	; bf16
	defb 0c1h	; bf17
	defb 028h	; bf18
	defb 0e4h	; bf19
	defb 0a8h	; bf1a
	defb 067h	; bf1b
	defb 018h	; bf1c
	defb 0c2h	; bf1d
	defb 0e8h	; bf1e
	defb 0e6h	; bf1f
	defb 038h	; bf20
	defb 0e3h	; bf21
	defb 038h	; bf22
	defb 0dfh	; bf23
	defb 0e8h	; bf24
	defb 0ddh	; bf25
	defb 028h	; bf26
	defb 0c3h	; bf27
	defb 028h	; bf28
	defb 0d7h	; bf29
	defb 018h	; bf2a
	defb 0c6h	; bf2b
	defb 018h	; bf2c
	defb 0d8h	; bf2d
	defb 018h	; bf2e
	defb 0a0h	; bf2f
	defb 0e8h	; bf30
	defb 0d9h	; bf31
	defb 0d8h	; bf32
	defb 0a8h	; bf33
	defb 0e8h	; bf34

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final de la imagen: los dos ultimos bytes de
;   las velocidades y la marca de Konami del cartucho (0xBFF7) no estan
;   0xbf35..0xc000  (203 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf35  ................	DISCO: datos distintos del cartucho (datos pasos_de_entrada) (desde 0xBF41, 191 bytes)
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
