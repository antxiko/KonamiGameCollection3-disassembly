; ==========================================================================
; Konami Game Collection - vol3 - scc_j2 (se ejecuta en 0x4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x420e  (526 bytes)
; ======================================================================


entrada_inicio:		; tabla de entradas: 0x4000 arranque, 0x4003 orden de sonido, 0x4006 un cuadro, 0x4009 la otra orden (aqui la misma)
	jp L_400C		;4000
entrada_suena:		; -> suena (A = el sonido); la llama el gancho (suena_scc)
	jp pide_si_se_juega		;4003
entrada_cuadro:		; -> cuadro; la llama el gancho cada cuadro (motor_scc)
	jp cuadro		;4006
entrada_suena_2:		; -> suena, igual que 0x4003
	jp pide		;4009
L_400C:
	ld a,0ffh		;400c   ; 0xFF
	ld hl,0d2a0h		;400e   ; en 0xD2A0...
	ld (hl),a			;4011
	inc hl			;4012
	ld (hl),a			;4013   ; ...y 0xD2A1
	inc hl			;4014
	ld de,0d2a3h		;4015   ; 0xD2A3-0xD2B1...
	ld (hl),001h		;4018   ; ...a 1
	ld bc,0000eh		;401a   ; 14 bytes mas
	ldir		;401d   ; ...a 1
	call escribe_marcados		;401f   ; el SCC
	ld a,0bfh		;4022   ; el mezclador del PSG: 0xBF (los tonos y el ruido fuera)
	ld (0d298h),a		;4024   ; guardado en 0xD298
	ld e,a			;4027   ; E = el valor
	ld a,007h		;4028   ; registro 7
	jp 00093h		;402a   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG y vuelve
cuadro:		; un cuadro: los efectos por el PSG; si hay una musica pedida (0xD2BB), la empieza; y la musica por el SCC
	call efectos		;402d   ; los efectos del PSG
	ld a,(0d2bbh)		;4030   ; 0xD2BB: hay musica pedida?
	or a			;4033
	jp z,L_4041		;4034   ; no
	xor a			;4037   ; se atiende...
	ld (0d2bbh),a		;4038   ; ...0xD2BB a cero
	ld a,(0d2bch)		;403b   ; la musica pedida (0xD2BC)
	call empieza_musica		;403e   ; la empieza
L_4041:
	jp L_4399		;4041   ; la musica, un cuadro

; ----------------------------------------------------------------------
; -----  Los efectos por el PSG (3 canales de 14 bytes en 0xE018; registro 7 en 0xE03C)  -----
; ----------------------------------------------------------------------
repite:		; orden 0xFE: repite el tramo (ix+9 cuenta las vueltas; el byte siguiente, cuantas; detras, la direccion)
	inc hl			;4044   ; el byte de las vueltas
	ld a,(ix+009h)		;4045   ; las dadas
	inc a			;4048   ; una mas
	cp (hl)			;4049   ; ya estan todas
	jp z,CALLA_EL_CANAL		;404a   ; Si coinciden, la orden de repetir se salta
	jp m,mira_si_toca_cambiar_de_melodia_si_no		;404d   ; Por debajo, se deja como estaba
	dec a			;4050
mira_si_toca_cambiar_de_melodia_si_no:		; Dentro de mira_si_toca_cambiar_de_melodia
	ex af,af'			;4051
	ld a,(ix+002h)		;4052   ; La altura nueva
	push bc			;4055
	ld d,001h		;4056   ; D = 1: esta vez si se mira la prioridad
	call pide		;4058   ; el mismo codigo otra vez: eso rearranca el guion
	pop bc			;405b
	ex af,af'			;405c
	ld (ix+009h),a		;405d   ; Y se guarda en el canal
	ret			;4060

; ----------------------------------------------------------------------
; EL MEZCLADOR. OJO: los bits que toca son el 3, el 4 y el 5, o sea los
; del RUIDO, no los del tono. La copia del registro 7 (0xE03C) arranca a
; que escribe el registro 7, asi que el tono de las tres voces queda
; abierto de principio a fin: para callar una voz se le baja el volumen,
; no se cierra aqui.
; Y el sentido de D es el contrario del que parece: el `dec d` manda al
; `or e` con D=1, y el registro 7 del PSG va al reves, asi que con D=1
; el bit se PONE y el ruido se APAGA.
; ----------------------------------------------------------------------
mezclador:		; el bit del canal (C) en el registro 7 del PSG: D = 0 lo enciende (lo pone a 0), D = 1 lo apaga
	ld a,(0e03ch)		;4061   ; el registro 7 como esta
	ld e,a			;4064
	ld a,c			;4065   ; C = el registro de tono alto (1, 3, 5)
	cp 001h		;4066   ; el canal 1 se queda como esta...
	jr z,enciende_o_apaga_el_tono_si_no		;4068
	dec a			;406a   ; el numero del canal (0, 2, 4)
enciende_o_apaga_el_tono_si_no:		; Dentro de enciende_o_apaga_el_tono
	rlca			;406b   ; tres mas alla: el bit del ruido
	rlca			;406c
	rlca			;406d
	dec d			;406e   ; D = 1?
	jr z,enciende_o_apaga_el_tono_si_no_2		;406f
	cpl			;4071   ; D = 0: el bit a cero
	and e			;4072
	jr MEZCLA_AJUSTA		;4073
enciende_o_apaga_el_tono_si_no_2:		; Dentro de enciende_o_apaga_el_tono
	or e			;4075   ; D = 1: el bit a uno
MEZCLA_AJUSTA:		; Ajusta el ruido para que tono y ruido no se pisen
	set 2,a		;4076   ; el tono del canal C se apaga si su ruido esta encendido...
	bit 5,a		;4078
	jr z,pon_mezclador		;407a
	res 2,a		;407c   ; ...y se vuelve a encender si no
	set 0,a		;407e   ; lo mismo con el canal A
	bit 3,a		;4080
	jr z,pon_mezclador		;4082
	res 0,a		;4084
pon_mezclador:		; el registro 7 = A (y su copia en 0xE03C)
	ld (0e03ch),a		;4086   ; la copia, guardada
	ld e,a			;4089
	ld a,007h		;408a   ; registro 7
	jp 00093h		;408c   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; EL SONIDO DE CADA CUADRO
; ----------------------------------------------------------------------
efectos:		; una vez por cuadro: los tres canales de efectos
	ld a,(0e03ch)		;408f   ; el registro 7, otra vez
	call pon_mezclador		;4092
	ld c,001h		;4095   ; C = 1: el tono alto del canal A
	ld ix,0e018h		;4097   ; el canal A
	exx			;409b   ; los de recambio: B y DE
	ld b,003h		;409c   ; 3 canales
	ld de,0000ch		;409e   ; doce bytes por canal
VUELTA_DE_UN_CANAL:		; Con el estado a cero, ese canal esta callado
	exx			;40a1
	ld a,(ix+002h)		;40a2   ; el numero de sonido: cero es canal libre
	or a			;40a5
	call nz,canal		;40a6   ; con algo, se toca
	inc c			;40a9   ; el registro del canal siguiente
	inc c			;40aa
	exx			;40ab
	add ix,de		;40ac   ; IX + 14
	djnz VUELTA_DE_UN_CANAL		;40ae   ; los 3
	ret			;40b0
canal:		; un canal: bit 6 del efecto a cero, el tono encendido; luego como canal_sigue
	bit 6,a		;40b1   ; El bit 6 dice que ese canal es el del ruido
	ld d,001h		;40b3   ; D = 1: apagar (el bit del ruido)
	call z,mezclador		;40b5   ; Callar la voz
	ld a,(ix+002h)		;40b8   ; la melodia otra vez
	or a			;40bb
	jp m,caida		;40bc   ; bit 7: con caida
	dec (ix+000h)		;40bf   ; la cuenta
	ret nz			;40c2   ; aun suena la nota
lee_orden:		; la orden siguiente del canal: 0xFE repite, 0xFF fin, 0x20 envolvente, 0x2x duracion, 0x1x ruido, el resto nota
	ld l,(ix+003h)		;40c3   ; la posicion
	ld h,(ix+004h)		;40c6   ; ...y el alto
	ld a,(hl)			;40c9   ; la orden
	cp 0feh		;40ca   ; 0xFE: repetir
	jp z,repite		;40cc
	jp nc,CALLA_EL_CANAL		;40cf
	bit 7,(ix+002h)		;40d2   ; Con el bit 7 del estado, las ordenes son las de 0x4186
	jp nz,orden_caida		;40d6
	and 0f0h		;40d9   ; el nibble alto de la orden
	cp 020h		;40db   ; 0x2N: N es lo que dura la nota
	ld a,(hl)			;40dd
	jr nz,ORDEN_RUIDO		;40de
	and 00fh		;40e0   ; x
	ld (ix+001h),a		;40e2   ; +1
	inc hl			;40e5   ; la orden siguiente
	ld a,(hl)			;40e6
ORDEN_RUIDO:		; 0x1n: pone el periodo del ruido y enciende el sobre
	ld b,a			;40e7   ; B se queda el byte por si no era una orden
	and 0f0h		;40e8   ; el nibble alto
	cp 010h		;40ea   ; 0x1x: ruido
	jr nz,ORDEN_NOTA		;40ec
	ld a,(hl)			;40ee   ; x...
	and 01fh		;40ef   ; ...deja cinco bits...
	ld e,a			;40f1
	ld a,c			;40f2   ; en el canal C el periodo va tal cual
	cp 003h		;40f3
	jr z,ORDEN_RUIDO_MANDA		;40f5
	inc hl			;40f7
	bit 4,(hl)		;40f8   ; bit 4 del byte siguiente: si esta puesto, el periodo no se toca
	ld b,(hl)			;40fa
	jr nz,ORDEN_RUIDO_ATRAS		;40fb
	ld a,e			;40fd
	sub 010h		;40fe   ; y si no, se le restan 16
	ld e,a			;4100
ORDEN_RUIDO_ATRAS:		; Retrocede al byte de la orden
	dec hl			;4101   ; el dec hl devuelve el puntero al byte de la orden
ORDEN_RUIDO_MANDA:		; Manda el periodo del ruido y el sobre al PSG
	ld a,006h		;4102   ; registro 6 del PSG: el periodo del ruido
	call 00093h		;4104   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00dh		;4107   ; registro 13: el sobre, en modo 15
	ld e,00fh		;4109
	call 00093h		;410b   ; BIOS WRTPSG - Writes data to PSG-register
	ld d,000h		;410e   ; D a 0 apaga la mezcla de este canal
	call mezclador		;4110
	inc hl			;4113
ORDEN_NOTA:		; La nota y su duracion
	bit 6,(ix+002h)		;4114   ; bit 6 del codigo
	jr z,PARTE_LA_NOTA		;4118
	ld a,c			;411a
	cp 003h		;411b   ; el canal C se salta el atajo
	ld a,(hl)			;411d
	jr z,PARTE_LA_NOTA		;411e
	call avanza		;4120   ; los demas se quedan con la duracion y no tocan el periodo
	ld a,b			;4123
	jr GUARDA_LA_DURACION		;4124

; ----------------------------------------------------------------------
; LA NOTA
; ----------------------------------------------------------------------
PARTE_LA_NOTA:		; El nibble alto es el volumen y el bajo la nota; el byte de detras, la octava
	and 0f0h		;4126   ; la nota: nibble alto el volumen...
	ld b,a			;4128
	xor (hl)			;4129   ; ...nibble bajo el periodo alto
	ld d,a			;412a
	inc hl			;412b
	ld e,(hl)			;412c   ; y el periodo bajo
	call avanza		;412d   ; guarda la posicion
	ex de,hl			;4130   ; HL = el periodo
	call ESCRIBE_EL_PERIODO		;4131   ; al PSG
	ld a,b			;4134   ; el volumen...
	rrca			;4135   ; el volumen baja a los cuatro bits de abajo
	rrca			;4136
	rrca			;4137
	rrca			;4138
GUARDA_LA_DURACION:		; Deja lo que dura la nota en el contador, y tres mas en la cuenta del apagado
	ld h,a			;4139   ; H = el volumen
	ld a,(ix+001h)		;413a   ; la duracion...
	ld (ix+000h),a		;413d   ; ...a la cuenta
	ld (ix+008h),002h		;4140   ; byte +8: dos pasos hasta que el volumen empiece a bajar
	ld a,(ix+002h)		;4144
	or a			;4147
	jp p,pon_volumen		;4148
	cp 088h		;414b
	jp z,volumen_0		;414d
	bit 4,a		;4150
	jp nz,volumen_0		;4152
	jr pon_volumen		;4155

; ----------------------------------------------------------------------
; CALLAR LA VOZ Y DEJARLA LIBRE
; ----------------------------------------------------------------------
CALLA_EL_CANAL:		; Cierra el canal, borra el estado y baja el volumen a cero
	xor a			;4157   ; byte +9: sin vueltas pendientes
	ld (ix+009h),a		;4158   ; La altura y el desafine a cero
	ld (ix+00bh),a		;415b   ; y byte +11: sin afinado
	ld d,001h		;415e   ; D a uno: el canal se cierra
	call mezclador		;4160
	xor a			;4163
	ld (ix+002h),a		;4164   ; Y el estado a cero: el canal queda libre
	ld h,a			;4167   ; volumen 0
	jr pon_volumen		;4168

; ----------------------------------------------------------------------
; LA ENVOLVENTE
; ----------------------------------------------------------------------
caida:		; efectos con caida: cuando acaba la nota, la siguiente; si no, baja el volumen uno de cada dos cuadros hasta 3 cuadros del final
	dec (ix+000h)		;416a   ; la cuenta
	jp z,lee_orden		;416d   ; acabo: la siguiente
	dec (ix+008h)		;4170   ; la cuenta de la caida
	ret nz			;4173
baja_el_volumen_de_verdad:		; El byte 7 es el volumen que se manda al PSG; con el en negativo ya no se toca
	ld a,(ix+007h)		;4174   ; el volumen
	dec a			;4177   ; uno menos
	ret m			;4178   ; por debajo de 0: nada
	ld (ix+007h),a		;4179   ; guardado
volumen_0:		; volumen 0
	xor a			;417c
	ld h,a			;417d   ; y ese es el que va al PSG
pon_volumen:		; el volumen H al canal (registro 8 + el canal)
	ld a,c			;417e   ; el canal (1, 3, 5)...
	rrca			;417f   ; ...a 0, 1, 2
	add a,088h		;4180   ; + 8: el registro de volumen
	ld e,h			;4182   ; el volumen
	jp 00093h		;4183   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG

; ----------------------------------------------------------------------
; LAS ORDENES LARGAS
; ----------------------------------------------------------------------
orden_caida:		; las ordenes de los efectos con caida: 0xDx la unidad de duracion, 0xFx el volumen, 0xEx (bit 3) desafina o la octava, y la nota
	ld a,(hl)			;4186   ; La orden
	and 0f0h		;4187   ; el nibble alto
	cp 0d0h		;4189   ; 0xDx: la unidad de duracion
	ld a,(hl)			;418b
	jr nz,mira_si_hay_decaimiento		;418c
	and 00fh		;418e   ; x
	ld (ix+00ah),a		;4190   ; +10
	inc hl			;4193   ; la orden siguiente
	ld a,(hl)			;4194
mira_si_hay_decaimiento:		; El 0xF- deja su nibble bajo en el byte 6
	cp 0f0h		;4195   ; 0xFx: el volumen
	jr c,mira_si_hay_octava		;4197
	and 00fh		;4199   ; ...la envolvente
	ld (ix+006h),a		;419b   ; +6
	inc hl			;419e
	ld a,(hl)			;419f
mira_si_hay_octava:		; El 0xE- con el bit 3 puesto va al byte 11 y vuelve a empezar; sin el, es la octava y va al byte 5
	cp 0e0h		;41a0   ; 0xEx
	jr c,ALTURA_DE_LA_NOTA		;41a2
	and 00fh		;41a4   ; El nibble bajo de la orden
	bit 3,a		;41a6   ; bit 3 a uno...
	jr z,mira_si_hay_octava_si_no		;41a8
	ld (ix+00bh),a		;41aa   ; ...al byte 11, el medio tono
	inc hl			;41ad
	jr orden_caida		;41ae   ; otra orden
mira_si_hay_octava_si_no:		; Dentro de mira_si_hay_octava
	ld (ix+005h),a		;41b0   ; si no, +5: la octava
	inc hl			;41b3
	ld a,(hl)			;41b4
ALTURA_DE_LA_NOTA:		; La nota por el desafine, sumandolo tantas veces como diga el nibble bajo
	and 00fh		;41b5   ; la nota: nibble bajo, cuantas unidades dura
	ld b,a			;41b7   ; las veces
	ld a,(ix+00ah)		;41b8   ; la unidad
	jr z,ELIGE_EL_VOLUMEN		;41bb   ; 0: una
la_duracion_de_la_nota_otra_vuelta:		; Dentro de la_duracion_de_la_nota
	add a,(ix+00ah)		;41bd   ; por n
	djnz la_duracion_de_la_nota_otra_vuelta		;41c0
ELIGE_EL_VOLUMEN:		; Guarda la nota, avanza el flujo y saca el volumen: con 0xC0 el de fondo o el del contador
	ld (ix+001h),a		;41c2   ; +1: la duracion
la_nota_y_su_volumen:		; El nibble alto del byte siguiente es la nota; menos 0x0c da el volumen de partida, y si no sale cero se usa el decaimiento del byte 6
	ld a,(hl)			;41c5   ; y detras, ya, la nota
	call avanza		;41c6   ; guarda la posicion
	and 0f0h		;41c9   ; nibble alto: la nota (0-11; 12 silencio)
	rrca			;41cb   ; ...bajado a las unidades: el volumen
	rrca			;41cc
	rrca			;41cd
	rrca			;41ce
	ld b,a			;41cf
	sub 00ch		;41d0   ; 12: silencio, volumen 0
	jr z,PERIODO_DE_LA_NOTA		;41d2
	ld a,(ix+006h)		;41d4   ; si no, el volumen
PERIODO_DE_LA_NOTA:		; Del indice sale el periodo de 0x420E, se baja tantas octavas como diga la octava y se escribe en el PSG
	ld (ix+007h),a		;41d7   ; +7: el de ahora
	call GUARDA_LA_DURACION		;41da   ; la duracion y el volumen al PSG
	ld a,b			;41dd
	ld hl,0420eh		;41de   ; el periodo de la nota (0x420E)
	add a,l			;41e1
	ld l,a			;41e2
	jp nc,L_41E7		;41e3
	inc h			;41e6
L_41E7:
	ld l,(hl)			;41e7   ; ...a HL
	ld h,000h		;41e8
	ld a,(ix+005h)		;41ea   ; la octava
	or a			;41ed   ; 0: la mas alta
	jr z,ESCRIBE_EL_PERIODO		;41ee   ; La cero es la de la tabla
	ld b,a			;41f0
BAJA_UNA_OCTAVA:		; Doblar el periodo es bajar una octava
	add hl,hl			;41f1   ; el periodo por 2, una vez por octava
	djnz BAJA_UNA_OCTAVA		;41f2
	ld a,(ix+00bh)		;41f4   ; Y el desafine suma uno al periodo
	or a			;41f7
	jr z,ESCRIBE_EL_PERIODO		;41f8
	inc hl			;41fa   ; periodo + 1
ESCRIBE_EL_PERIODO:		; Los dos registros del canal: primero el alto y luego el bajo
	ld a,c			;41fb   ; el registro alto
	ld e,h			;41fc   ; el byte alto del divisor
	call 00093h		;41fd   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,c			;4200   ; el registro bajo
	dec a			;4201   ; y c-1 el bajo
	ld e,l			;4202
	jp 00093h		;4203   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
avanza:		; guarda HL + 1 como la posicion del canal (+3 y +4)
	inc hl			;4206   ; el guion avanza un byte
	ld (ix+003h),l		;4207
	ld (ix+004h),h		;420a   ; y queda apuntado
	ret			;420d

; ----------------------------------------------------------------------
; DATOS periodos: el periodo de las 12 notas de la octava mas alta, para el
;   motor de efectos del cartucho (se dobla una vez por octava)
;   0x420e..0x421a  (12 bytes)
DATA_periodos:
	defb 06ah,064h,05fh,059h,054h,050h,04bh,047h,043h,03fh,03ch,038h	; 420e  jd_YTPKGC?<8

; ======================================================================
; CODIGO 0x421a..0x435d  (323 bytes)
; ======================================================================


pide_si_se_juega:		; la segunda orden (0x4009): solo con el bit 6 de 0xE002 (jugando) y 0xE1DD a cero
	ex af,af'			;421a   ; guarda el numero
	ld a,(0e002h)		;421b   ; 0xE002, los bits de modo
	and 040h		;421e   ; bit 6: jugando
	ret z			;4220   ; no: nada
	ld a,(0e1ddh)		;4221   ; 0xE1DD
	and a			;4224   ; distinto de cero...
	ret nz			;4225   ; ...nada
	ex af,af'			;4226   ; el numero
pide:		; el canal por el numero (como en el cartucho): menos de 9, uno (0xE032); 9-11, uno (0xE026); el 0x11, dos desde 0xE026; 12-18, uno (0xE01A); de 19 en adelante, tres
	di			;4227   ; sin interrupciones
	ld c,a			;4228   ; C = el numero entero
	and 03fh		;4229   ; sin la prioridad
	ld b,002h		;422b   ; dos canales
	ld hl,0e032h		;422d   ; el canal 0xE032
	cp 009h		;4230   ; menos de 9...
	jr c,un_canal		;4232   ; ...uno
	ld hl,0e026h		;4234   ; el canal 0xE026
	cp 00ch		;4237   ; menos de 12...
	jr c,un_canal		;4239   ; ...uno
	cp 011h		;423b   ; el 0x11...
	jr z,SOLO_SI_PESA_MAS		;423d   ; ...dos
	ld hl,0e01ah		;423f   ; el canal 0xE01A
	cp 013h		;4242   ; menos de 19...
	jr c,un_canal		;4244   ; ...uno
	inc b			;4246   ; de 19 en adelante, tres
	jr SOLO_SI_PESA_MAS		;4247
un_canal:		; un canal
	dec b			;4249   ; uno
SOLO_SI_PESA_MAS:		; Los seis bits bajos son el peso: si el que suena pesa mas, el nuevo no entra
	ld a,(hl)			;424a
	and 03fh		;424b   ; Los seis bits bajos del que ya suena
	ld e,a			;424d
	ld a,c			;424e
	and 03fh		;424f
	cp e			;4251   ; Si ese pesa mas, el nuevo no entra
	ret c			;4252
	add a,a			;4253   ; 2 bytes por canal
	ld de,0641eh		;4254   ; la tabla de los efectos
	add a,e			;4257
	ld e,a			;4258
	jp nc,L_425D		;4259
	inc d			;425c
L_425D:
	dec hl			;425d   ; HL = +0 del canal
	dec hl			;425e
MONTA_UN_CANAL:		; Los cinco bytes de arranque de un canal
	ld (hl),001h		;425f   ; +0: cuenta 1 (empieza ya)
	inc hl			;4261
	ld (hl),001h		;4262   ; +1: duracion 1
	inc hl			;4264
	ld (hl),c			;4265   ; +2: el sonido
	inc hl			;4266
	ld a,(de)			;4267   ; +3 y +4: la direccion de sus ordenes
	ld (hl),a			;4268
	inc hl			;4269
	inc de			;426a
	ld a,(de)			;426b
	ld (hl),a			;426c
	ld a,008h		;426d   ; +8: el canal siguiente
	add a,l			;426f
	ld l,a			;4270
	inc de			;4271   ; la entrada siguiente
	djnz MONTA_UN_CANAL		;4272   ; los canales del efecto
	ld a,c			;4274   ; el numero entero
	bit 7,a		;4275   ; sin el bit 7...
	jp z,L_428E		;4277   ; ...nada mas
	cp 088h		;427a   ; el 0x88...
	jp z,pide_musica_scc		;427c   ; ...pide musica
	bit 4,a		;427f   ; y los que llevan el bit 4
	jp z,L_428E		;4281   ; sin el, nada
pide_musica_scc:		; la musica SCC numero A and 0x3F, para el cuadro siguiente (0xD2BC, y 0xD2BB = 1)
	and 03fh		;4284   ; el numero de la musica
	ld (0d2bch),a		;4286   ; 0xD2BC
	ld a,001h		;4289   ; 0xD2BB = 1: pedida
	ld (0d2bbh),a		;428b
L_428E:
	ret			;428e
empieza_musica:		; A = la musica: copia su cabecera (18 bytes, tabla 0x6134) a 0xD282 y pone en marcha los canales que marca su primer byte (bit 7 el canal 0xD000 ... bit 0 el 0xD1C0)
	ld c,a			;428f
	ld hl,0d281h		;4290   ; 0xD281: la musica
	ld (hl),c			;4293   ; el sonido que arranca
	ld hl,06134h		;4294   ; la tabla de las musicas
	ld a,c			;4297   ; 2 bytes por musica
	add a,c			;4298
	ld e,a			;4299
	ld d,000h		;429a
	add hl,de			;429c
	ld e,(hl)			;429d   ; la direccion de su cabecera
	inc hl			;429e
	ld d,(hl)			;429f
	ex de,hl			;42a0   ; HL = la cabecera
	ld de,0d282h		;42a1   ; a 0xD282
	ld bc,00012h		;42a4   ; 18 bytes: los canales, la prioridad y 8 direcciones
	ldir		;42a7
	ld ix,0d284h		;42a9   ; IX = la primera direccion
	ld hl,0d282h		;42ad   ; bit 7: el canal 0xD000
	bit 7,(hl)		;42b0   ; bit 7: el canal 1 (0xD000)
	jr z,L_42C0		;42b2
	inc hl			;42b4   ; la prioridad
	ld a,(hl)			;42b5
	ld hl,0d001h		;42b6   ; el canal
	call pon_canal		;42b9   ; lo pone en marcha
	inc ix		;42bc   ; la direccion siguiente
	inc ix		;42be
L_42C0:
	ld hl,0d282h		;42c0   ; bit 6: el canal 0xD040
	bit 6,(hl)		;42c3   ; bit 6: el canal 2 (0xD040)
	jr z,L_42D3		;42c5
	inc hl			;42c7
	ld a,(hl)			;42c8
	ld hl,0d041h		;42c9
	call pon_canal		;42cc   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x435D
	inc ix		;42cf
	inc ix		;42d1
L_42D3:
	ld hl,0d282h		;42d3   ; bit 5: el canal 0xD080
	bit 5,(hl)		;42d6
	jr z,L_42E6		;42d8
	inc hl			;42da
	ld a,(hl)			;42db
	ld hl,0d081h		;42dc
	call pon_canal		;42df   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x435D
	inc ix		;42e2
	inc ix		;42e4
L_42E6:
	ld hl,0d282h		;42e6   ; bit 4: el canal 0xD0C0
	bit 4,(hl)		;42e9   ; bit 4: el canal 4 (0xD0C0)
	jr z,L_42F9		;42eb
	inc hl			;42ed
	ld a,(hl)			;42ee
	ld hl,0d0c1h		;42ef
	call pon_canal		;42f2   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x435D
	inc ix		;42f5
	inc ix		;42f7
L_42F9:
	ld hl,0d282h		;42f9   ; bit 3: el canal 0xD100
	bit 3,(hl)		;42fc   ; bit 3: el canal 5 (0xD100)
	jr z,L_430C		;42fe
	inc hl			;4300
	ld a,(hl)			;4301
	ld hl,0d101h		;4302
	call pon_canal		;4305   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x435D
	inc ix		;4308
	inc ix		;430a
L_430C:
	ld hl,0d282h		;430c   ; bit 2: el canal 0xD140
	bit 2,(hl)		;430f
	jr z,L_431F		;4311
	inc hl			;4313
	ld a,(hl)			;4314
	ld hl,0d141h		;4315
	call pon_canal		;4318   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x435D
	inc ix		;431b
	inc ix		;431d
L_431F:
	ld hl,0d282h		;431f   ; bit 1: el canal 0xD180
	bit 1,(hl)		;4322
	jr z,L_4332		;4324
	inc hl			;4326
	ld a,(hl)			;4327
	ld hl,0d181h		;4328
	call pon_canal		;432b   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x435D
	inc ix		;432e
	inc ix		;4330
L_4332:
	ld hl,0d282h		;4332   ; bit 0: el canal 0xD1C0
	bit 0,(hl)		;4335
	ret z			;4337
	inc hl			;4338
	ld a,(hl)			;4339
	ld hl,0d1c1h		;433a
pon_canal:		; el canal HL (+1) con la prioridad A: si la que tiene es mayor, nada; si no, la musica, la prioridad, la direccion (IX) y el resto como en 0x435D
	ld b,(hl)			;433d   ; la prioridad de ahora
	cp b			;433e   ; la nueva es menor...
	ret c			;433f   ; ...nada
	ex de,hl			;4340   ; DE = el canal + 1
	ld (de),a			;4341   ; +1: la prioridad
	dec de			;4342   ; el byte de antes...
	ld hl,0d281h		;4343   ; la musica...
	ld a,(hl)			;4346   ; ...el numero de sonido
	ld (de),a			;4347   ; ...+0
	inc de			;4348   ; el canal + 2
	inc de			;4349
	ld a,(ix+000h)		;434a   ; +2 y +3: la direccion de sus notas
	ld (de),a			;434d
	inc de			;434e
	ld a,(ix+001h)		;434f   ; alto
	ld (de),a			;4352
	inc de			;4353
	ld hl,0435dh		;4354   ; el resto del canal...
	ld bc,0003ch		;4357   ; ...60 bytes
	ldir		;435a
	ret			;435c

; ----------------------------------------------------------------------
; DATOS canal_inicial: como empieza un canal: los 60 bytes de +4 a +0x3F
;   0x435d..0x4399  (60 bytes)
DATA_canal_inicial:
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 435d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 436d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 437d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 438d  ............

; ======================================================================
; CODIGO 0x4399..0x44c6  (301 bytes)
; ======================================================================


L_4399:
	ld hl,0d280h		;4399   ; 0xD280: como va la musica
	bit 1,(hl)		;439c   ; bit 1: solo un canal
	jp nz,solo_un_canal		;439e
	ld a,(0d280h)		;43a1   ; en pausa...
	bit 0,a		;43a4   ; bit 0...
	call nz,L_4B5A		;43a6   ; ...0x4B5A
	ld a,001h		;43a9   ; el canal 1...
	ld (0d299h),a		;43ab   ; guarda el bit del canal que se esta tocando
	ld ix,0d000h		;43ae   ; ...0xD000
	call canal_nada		;43b2   ; (los tres primeros no hacen nada: 0x4415 es un ret)
	ld a,002h		;43b5   ; el canal 2: 0xD040
	ld (0d299h),a		;43b7   ; guarda el bit del canal que se esta tocando
	ld ix,0d040h		;43ba
	call canal_nada		;43be   ; canal_del_cuadro: si el canal suena, un paso (0x442E)
	ld a,004h		;43c1   ; el canal 4: 0xD080
	ld (0d299h),a		;43c3   ; guarda el bit del canal que se esta tocando
	ld ix,0d080h		;43c6
	call canal_nada		;43ca   ; canal_del_cuadro: si el canal suena, un paso (0x442E)
	ld a,008h		;43cd   ; el canal 8: 0xD0C0, el primero del SCC
	ld (0d299h),a		;43cf   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c0h		;43d2
	call canal_musica		;43d6   ; un cuadro del canal
	ld a,010h		;43d9   ; 0x10: 0xD100
	ld (0d299h),a		;43db   ; guarda el bit del canal que se esta tocando
	ld ix,0d100h		;43de
	call canal_musica		;43e2   ; canal_del_cuadro: si el canal suena, un paso (0x442E)
	ld a,020h		;43e5   ; 0x20: 0xD140
	ld (0d299h),a		;43e7   ; guarda el bit del canal que se esta tocando
	ld ix,0d140h		;43ea
	call canal_musica		;43ee   ; canal_del_cuadro: si el canal suena, un paso (0x442E)
	ld a,040h		;43f1   ; 0x40: 0xD180
	ld (0d299h),a		;43f3   ; guarda el bit del canal que se esta tocando
	ld ix,0d180h		;43f6
	call canal_musica		;43fa   ; canal_del_cuadro: si el canal suena, un paso (0x442E)
	ld a,080h		;43fd   ; 0x80: 0xD1C0
	ld (0d299h),a		;43ff   ; guarda el bit del canal que se esta tocando
	ld ix,0d1c0h		;4402
	call canal_musica		;4406   ; canal_del_cuadro: si el canal suena, un paso (0x442E)
	call L_5053		;4409   ; todo al SCC
	ret			;440c
canal_musica:		; si el canal tiene musica (+0), un cuadro suyo
	ld a,(ix+000h)		;440d   ; lee el sonido del canal (0: callado; 0x4347)
	or a			;4410   ; 0: parado
	call nz,cuadro_canal		;4411
	ret			;4414
canal_nada:		; `ret`: los canales 0xD000, 0xD040 y 0xD080 no suenan en esta imagen
	ret			;4415
solo_un_canal:		; 0xD280 con el bit 1: solo el canal 0xD0C0, el registro de canales del SCC a 0xBF y la salida
	ld a,008h		;4416   ; el canal 8
	ld (0d299h),a		;4418   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c0h		;441b
	call canal_musica		;441f   ; canal_del_cuadro: si el canal suena, un paso (0x442E)
	ld a,0bfh		;4422   ; 0xBF
	ld (0d298h),a		;4424   ; a 0xD298
	call L_4CFE		;4427   ; sin_envolvente_psg: 0xD29C = 0 y el canal sin envolvente
	call L_5053		;442a   ; todo al SCC
	ret			;442d
cuadro_canal:		; la cuenta de la nota (+4); al acabar, lee las ordenes desde +2/+3
	dec (ix+004h)		;442e   ; la cuenta
	jp nz,efectos_nota		;4431   ; aun suena: los efectos de la nota
	ld l,(ix+002h)		;4434   ; la posicion
	ld h,(ix+003h)		;4437   ; lee por donde va la partitura (alto)
lee_musica:		; 0xFF fin, 0xD0-0xFE una orden (tablas 0x4C2C y 0x4EF6); si no, la nota segun el modo (+9: bit 0 normal, bit 1, bits 2-4)
	ld a,(hl)			;443a   ; el byte de la partitura
	cp 0ffh		;443b   ; 0xFF: fin
	jp z,para_canal		;443d   ; calla_canal: calla el canal IX
	cp 0d0h		;4440   ; 0xD0 en adelante: orden
	jr c,L_444B		;4442
	call orden		;4444
	inc hl			;4447   ; la siguiente
	jp lee_musica		;4448
L_444B:
	bit 0,(ix+009h)		;444b   ; +9 bit 0
	jp nz,nota		;444f   ; bit 0: el PSG con la nota en la cifra alta
	bit 1,(ix+009h)		;4452   ; +9 bit 1
	jp nz,nota_modo_1		;4456   ; nota_scc: la nota del SCC segun IX+0D: 0 un silencio, 1 solo el volumen, 2 nota y volumen, 3 nota sola
	ld a,(ix+009h)		;4459   ; +9 bits 2-4
	and 01ch		;445c
	jp nz,nota_bateria		;445e   ; nota_bateria: la bateria: su guion segun la octava (0x4583) y su primera nota
	ret			;4461   ; ninguno: no lee
nota:		; nibble bajo: la duracion en unidades (+0x14); nibble alto: la nota (0-11), o 12 en adelante silencio
	ld a,(hl)			;4462   ; la cifra baja: la duracion
	and 00fh		;4463
	ld b,a			;4465
	ld a,(ix+014h)		;4466   ; la unidad
	jr z,L_446F		;4469   ; 0: una
	ld e,a			;446b   ; duracion x tempo, con el acarreo al byte alto
L_446C:
	add a,e			;446c   ; por n
	djnz L_446C		;446d
L_446F:
	ld (ix+004h),a		;446f   ; +4: la cuenta
	ld a,(hl)			;4472   ; la cifra alta: la nota
	and 0f0h		;4473   ; la nota...
	rrca			;4475   ; y el byte siguiente trae dos numeros
	rrca			;4476
	rrca			;4477
	rrca			;4478
	call avanza_m		;4479   ; guarda la posicion
	bit 7,(ix+009h)		;447c   ; +9 bit 7: solo la duracion
	ret nz			;4480   ; con el bit 7 (una lista) no hay periodo
	cp 00ch		;4481   ; 12 en adelante: silencio
	jr nc,silencio		;4483
	ld hl,044c6h		;4485   ; el periodo de la nota (0x44C6)
	ld e,a			;4488   ; la nota en la tabla
	ld d,000h		;4489
	add hl,de			;448b
	ld l,(hl)			;448c   ; a HL
	ld h,000h		;448d   ; HL = el periodo de la octava mas alta
	ld a,(ix+016h)		;448f   ; +0x16: la octava
	or a			;4492   ; la octava 0: tal cual
	jr z,L_4499		;4493   ; 0: la mas alta
	ld b,a			;4495
L_4496:
	add hl,hl			;4496   ; por 2, una vez por octava
	djnz L_4496		;4497
L_4499:
	ld (ix+010h),l		;4499   ; +0x10 y +0x11: el periodo
	ld (ix+011h),h		;449c   ; guarda el divisor de la nota (alto)
	ld e,(ix+015h)		;449f   ; +0x15: el volumen
	ld a,(0d280h)		;44a2   ; 0xD280 bits 0 y 4...
	and 011h		;44a5
	call nz,baja_por_fundido		;44a7   ; ...0x4BBA lo cambia
	ld (ix+012h),e		;44aa   ; +0x12: el volumen de la nota
	ld a,(ix+00dh)		;44ad   ; +0x0D: los bits 0-3 a cero...
	and 0f0h		;44b0
	ld (ix+00dh),a		;44b2   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 1,(ix+00dh)		;44b5   ; ...y el bit 1: nota
	call empieza_nota		;44b9   ; la nota empieza
	ret			;44bc
silencio:		; +0x0D: los bits 0-3 a cero
	ld a,(ix+00dh)		;44bd   ; lee las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	and 0f0h		;44c0
	ld (ix+00dh),a		;44c2   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;44c5

; ----------------------------------------------------------------------
; DATOS notas_scc: el periodo de las 12 notas de la octava mas alta en el SCC
;   (y uno mas)
;   0x44c6..0x44d3  (13 bytes)
DATA_notas_scc:
	defb 06ah,064h,05eh,059h,054h,04fh,04ah,046h,042h,03fh,03bh,038h,035h	; 44c6  jd^YTOJFB?.85

; ======================================================================
; CODIGO 0x44d3..0x4a5b  (1416 bytes)
; ======================================================================


nota_modo_1:		; +9 bit 1: segun +0x0D bits 0-1 (0 solo la duracion; 1 volumen en el nibble bajo; 2-3 con periodo de 12 bits, o solo el bajo, o volumen y periodo alto, segun +0x0E bits 5-6)
	ld a,(ix+00dh)		;44d3   ; el SCC: IX+0D & 3
	and 003h		;44d6   ; +0x0D bits 0-1
	jr z,L_453D		;44d8   ; 0: solo la duracion
	cp 001h		;44da   ; 1: volumen
	jr z,L_4514		;44dc
	ld a,(hl)			;44de   ; el byte de la nota
	bit 6,(ix+00eh)		;44df   ; +0x0E bit 6: el byte es el periodo bajo
	jr nz,L_4500		;44e3
	bit 5,(ix+00eh)		;44e5   ; +0x0E bit 5: volumen y periodo alto
	jr nz,L_4505		;44e9
	and 0f0h		;44eb   ; nibble alto: el volumen; bajo: el periodo alto
	ld b,a			;44ed
	xor (hl)			;44ee   ; ...la baja el periodo alto
	ld d,a			;44ef
	inc hl			;44f0   ; el periodo bajo
	ld a,(hl)			;44f1   ; y el byte siguiente, el bajo
	ld (ix+010h),a		;44f2   ; +0x10
	ld (ix+011h),d		;44f5   ; +0x11
	ld a,b			;44f8   ; el volumen...
	rrca			;44f9
	rrca			;44fa
	rrca			;44fb
	rrca			;44fc
	ld b,a			;44fd   ; ...a B
	jr L_4518		;44fe
L_4500:
	ld (ix+010h),a		;4500   ; +0x10
	jr L_452C		;4503
L_4505:
	and 0f0h		;4505   ; el volumen...
	rrca			;4507
	rrca			;4508
	rrca			;4509
	rrca			;450a
	ld b,a			;450b
	ld a,(hl)			;450c   ; el periodo alto...
	and 00fh		;450d
	ld (ix+011h),a		;450f   ; ...+0x11
	jr L_4518		;4512
L_4514:
	ld a,(hl)			;4514   ; el volumen, nibble bajo
	and 00fh		;4515
	ld b,a			;4517
L_4518:
	ld a,(0d299h)		;4518   ; el canal de turno
	cp 008h		;451b   ; los del PSG (1, 2, 4)...
	jr nc,L_4527		;451d
	bit 2,(ix+00dh)		;451f   ; ...con +0x0D bit 2...
	jr z,L_4527		;4523
	ld b,010h		;4525   ; ...volumen 16 (envolvente)
L_4527:
	inc b			;4527   ; + 2
	inc b			;4528
	ld (ix+012h),b		;4529   ; +0x12: el volumen de la nota
L_452C:
	ld e,(ix+012h)		;452c   ; el volumen
	ld a,(0d280h)		;452f   ; 0xD280 bits 0 y 4...
	and 011h		;4532
	call nz,baja_por_fundido		;4534   ; ...0x4BBA lo cambia
	ld (ix+012h),e		;4537   ; guarda el volumen de la nota
	call empieza_nota		;453a   ; la nota empieza
L_453D:
	bit 7,(ix+009h)		;453d   ; +9 bit 7: solo la duracion
	ret nz			;4541
	call avanza_m		;4542   ; guarda la posicion
	ld a,(ix+013h)		;4545   ; +0x13: la duracion...
	ld (ix+004h),a		;4548   ; ...a la cuenta
	ret			;454b
nota_bateria:		; +9 bits 2-4: la nota elige una secuencia de la tabla de 0x4583; se lee como musica (+9 bit 1) y se vuelve detras (+0x17/+0x18)
	set 7,(ix+009h)		;454c   ; +9 bit 7: solo la duracion
	call nota		;4550   ; la duracion y la nota
	ld b,a			;4553   ; B = la nota
	call tabla_bateria		;4554   ; HL = la tabla
	ld a,b			;4557   ; 2 bytes por nota
	add a,a			;4558
	ld e,a			;4559
	ld d,000h		;455a
	add hl,de			;455c
	ld e,(hl)			;455d   ; la direccion de su secuencia
	inc hl			;455e
	ld d,(hl)			;455f
	ex de,hl			;4560   ; HL = el guion
	ld a,(hl)			;4561   ; su primer byte
L_4562:
	set 1,(ix+009h)		;4562   ; +9 bit 1: se lee como musica
	call lee_musica		;4566   ; la lee
	res 1,(ix+009h)		;4569   ; fuera el bit 1...
	res 7,(ix+009h)		;456d   ; ...y el 7
	ld a,(ix+013h)		;4571   ; la duracion...
	ld (ix+019h),a		;4574   ; ...+0x19
	inc hl			;4577   ; por donde va el guion
	ld (ix+017h),l		;4578   ; +0x17/+0x18: donde se sigue
	ld (ix+018h),h		;457b   ; guarda por donde va el guion de bateria (alto)
	set 0,(ix+00eh)		;457e   ; +0x0E bit 0: dentro de una secuencia
	ret			;4582
tabla_bateria:		; HL = la tabla de secuencias: por +9 (bit 2, 3 o 4) y +0x29 (0 o 1)
	bit 2,(ix+009h)		;4583   ; +9 bit 2
	jp nz,L_4598		;4587
	bit 3,(ix+009h)		;458a   ; +9 bit 3
	jp nz,tabla_b3		;458e
	bit 4,(ix+009h)		;4591   ; +9 bit 4
	jp nz,tabla_b4		;4595
L_4598:
	ld a,(ix+029h)		;4598   ; +0x29
	cp 000h		;459b   ; la octava 0
	jp z,tabla_b2_0		;459d
	cp 001h		;45a0   ; la 1
	jp z,tabla_b2_1		;45a2
tabla_b2_0:		; 0x6200
	ld hl,06200h		;45a5
	ret			;45a8
tabla_b2_1:		; 0x62E7
	ld hl,062e7h		;45a9
	ret			;45ac
tabla_b3:		; +9 bit 3, por +0x29
	ld a,(ix+029h)		;45ad   ; lee la octava, para elegir el guion de bateria
	cp 000h		;45b0   ; la octava 0
	jp z,tabla_b3_0		;45b2
	cp 001h		;45b5   ; la 1
	jp z,tabla_b3_1		;45b7
tabla_b3_0:		; 0x63D5
	ld hl,063d5h		;45ba
	ret			;45bd
tabla_b3_1:		; 0x63EE
	ld hl,063eeh		;45be
	ret			;45c1
tabla_b4:		; +9 bit 4, por +0x29
	ld a,(ix+029h)		;45c2   ; lee la octava, para elegir el guion de bateria
	cp 000h		;45c5   ; la octava 0
	jp z,tabla_b4_0		;45c7
	cp 001h		;45ca   ; la 1
	jp z,tabla_b4_1		;45cc
tabla_b4_0:		; 0x6407
	ld hl,06407h		;45cf
	ret			;45d2
tabla_b4_1:		; 0x6407 (la misma)
	ld hl,06407h		;45d3
	ret			;45d6
avanza_m:		; guarda HL + 1 como la posicion (+2 y +3)
	inc hl			;45d7
	ld (ix+002h),l		;45d8   ; guarda por donde va la partitura (bajo)
	ld (ix+003h),h		;45db   ; guarda por donde va la partitura (alto)
	ret			;45de
empieza_nota:		; pone a cero los efectos de la nota (+0x1D, +0x1E, +0x1F, +0x20, +0x31, +0x33 y varios bits de +0x0E, +0x0F, +0x30, +0x3C) y el volumen (+0x0C)
	call periodo_actual		;45df   ; la forma de onda
	res 4,(ix+00eh)		;45e2   ; +0x0E bit 4 fuera
	bit 4,(ix+03ch)		;45e6   ; +0x3C bit 4...
	jp z,L_45F1		;45ea
	set 6,(ix+03ch)		;45ed   ; ...pasa a bit 6
L_45F1:
	res 5,(ix+03ch)		;45f1   ; +0x3C bit 5 fuera
	ld a,(ix+00fh)		;45f5   ; +0x0F: fuera los bits 3 y 5
	and 0d7h		;45f8
	ld (ix+00fh),a		;45fa   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	xor a			;45fd   ; A = 0
	ld (ix+01dh),a		;45fe   ; +0x1D
	ld (ix+01eh),a		;4601   ; +0x1E
	ld (ix+031h),a		;4604   ; +0x31
	ld (ix+033h),a		;4607   ; +0x33
	res 6,(ix+030h)		;460a   ; +0x30 bit 6
	res 7,(ix+030h)		;460e   ; +0x30 bit 7
	res 7,(ix+00dh)		;4612   ; +0x0D bit 7
	res 5,(ix+030h)		;4616   ; +0x30 bit 5
	res 3,(ix+030h)		;461a   ; +0x30 bit 3
	ld (ix+01fh),a		;461e   ; +0x1F
	ld (ix+020h),a		;4621   ; +0x20
	set 2,(ix+00fh)		;4624   ; +0x0F bit 2
	ld a,(ix+012h)		;4628   ; el volumen de la nota
	bit 7,(ix+00eh)		;462b   ; +0x0E bit 7: menos +0x15
	jr z,L_4638		;462f
	ld e,(ix+015h)		;4631
	sub e			;4634
	call m,cero		;4635   ; si sale negativo, 0
L_4638:
	ld (ix+00ch),a		;4638   ; +0x0C: el volumen
	set 1,(ix+030h)		;463b   ; +0x30 bit 1
	ld a,(0d299h)		;463f   ; el canal de turno
	cp 008h		;4642   ; los del PSG...
	jr nc,L_464B		;4644
	bit 2,(ix+00dh)		;4646   ; ...con envolvente: ya esta
	ret nz			;464a   ; ...no
L_464B:
	bit 0,(ix+030h)		;464b   ; +0x30 bit 0
	jr z,L_465E		;464f
	res 2,(ix+030h)		;4651   ; fuera +0x30 bits 2 y 1...
	res 1,(ix+030h)		;4655   ; pone a cero el bit 1 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	res 2,(ix+00fh)		;4659   ; ...y +0x0F bit 2
	ret			;465d
L_465E:
	bit 1,(ix+00fh)		;465e   ; +0x0F bit 1
	ret z			;4662
	ld a,(ix+025h)		;4663   ; +0x25...
	ld (ix+00ch),a		;4666   ; ...al volumen
	res 2,(ix+00fh)		;4669   ; +0x0F bit 2 fuera
	ret			;466d
cero:		; A = 0
	xor a			;466e
	ret			;466f
efectos_nota:		; mientras suena la nota, cada cuadro: dentro de una secuencia, su paso; si no, segun los bits: +0x3C bit 4 deslizamiento, +0x0E bit 2 vibrato, +0x0F bit 0 y bit 6 el volumen, +0x0D bit 6 0x49FD
	bit 0,(ix+00eh)		;4670   ; +0x0E bit 0: secuencia
	jp nz,paso_secuencia		;4674   ; golpe_de_bateria: la bateria: al acabar la cuenta del golpe, el siguiente del guion
	bit 4,(ix+03ch)		;4677   ; +0x3C bit 4
	call nz,deslizamiento		;467b   ; deslizamiento
	bit 2,(ix+00eh)		;467e   ; +0x0E bit 2
	call nz,vibrato		;4682   ; vibrato
	bit 0,(ix+00fh)		;4685   ; +0x0F bit 0
	call nz,envolvente		;4689   ; volumen (envolvente)
	bit 6,(ix+00fh)		;468c   ; +0x0F bit 6
	call nz,envolvente_2		;4690   ; volumen (la otra envolvente)
	bit 6,(ix+00dh)		;4693   ; +0x0D bit 6
	call nz,cambia_onda		;4697
	ret			;469a
paso_secuencia:		; la cuenta de la secuencia (+0x19); al acabar, la nota siguiente de la secuencia (+0x17/+0x18); con 0xFF, fin
	dec (ix+019h)		;469b   ; la cuenta
	ret nz			;469e   ; aun no
	ld l,(ix+017h)		;469f   ; la posicion en la secuencia
	ld h,(ix+018h)		;46a2   ; lee por donde va el guion de bateria (alto)
	ld a,(hl)			;46a5   ; el byte
	cp 0ffh		;46a6   ; 0xFF: fin
	jr z,fin_secuencia		;46a8
	set 7,(ix+009h)		;46aa   ; +9 bit 7: solo la duracion
	call L_4562		;46ae   ; la nota siguiente
	ret			;46b1
fin_secuencia:		; fuera de la secuencia: volumen 0 y +0x0D bits 0-3 a cero
	res 0,(ix+00eh)		;46b2   ; +0x0E bit 0 fuera
	xor a			;46b6   ; volumen y modo a 0
	ld (ix+00ch),a		;46b7   ; volumen 0
	ld a,(ix+00dh)		;46ba   ; +0x0D bits 0-3...
	and 0f0h		;46bd
	ld (ix+00dh),a		;46bf   ; ...a cero
	ret			;46c2
periodo_actual:		; +0x0A/+0x0B = el periodo (+0x10/+0x11), mas +0x26 si +0x0E bit 1
	ld e,(ix+010h)		;46c3   ; el periodo
	ld d,(ix+011h)		;46c6   ; lee el divisor de la nota (alto)
	bit 1,(ix+00eh)		;46c9   ; +0x0E bit 1: desplazado
	jr z,L_46D7		;46cd
	ld a,(ix+026h)		;46cf   ; + 0x26
	add a,e			;46d2
	ld e,a			;46d3
	jr nc,L_46D7		;46d4
	inc d			;46d6
L_46D7:
	ld (ix+00ah),e		;46d7   ; al de ahora
	ld (ix+00bh),d		;46da   ; guarda el periodo (alto)
	ret			;46dd
vibrato:		; +0x1E cuenta cuadros: la primera vez espera +0x1A (si +0x0E bit 3), luego cada +0x1B cuadros suma y resta por turnos +0x1C al periodo de ahora
	inc (ix+01eh)		;46de   ; un cuadro mas
	ld a,(ix+01eh)		;46e1   ; lee la cuenta del vibrato
	ld b,(ix+00eh)		;46e4   ; +0x0E
	bit 4,b		;46e7   ; bit 4: ya paso la espera
	jr nz,L_46FD		;46e9
	bit 3,b		;46eb   ; bit 3: con espera
	jr z,L_46FD		;46ed
	cp (ix+01ah)		;46ef   ; la espera
	ret nz			;46f2
	ld (ix+01eh),000h		;46f3   ; a cero
	set 4,(ix+00eh)		;46f7   ; espera pasada
	jr L_4701		;46fb
L_46FD:
	cp (ix+01bh)		;46fd   ; cada +0x1B cuadros
	ret nz			;4700
L_4701:
	ld e,(ix+00ah)		;4701   ; el periodo de ahora
	ld d,(ix+00bh)		;4704   ; lee el periodo (alto)
	ld b,(ix+01ch)		;4707   ; cuanto
	ld a,(ix+01dh)		;470a   ; +0x1D: arriba o abajo, por turnos
	cpl			;470d   ; el vibrato va y viene
	ld (ix+01dh),a		;470e   ; guarda hacia donde va el vibrato
	and a			;4711
	ld a,e			;4712   ; sube o baja el periodo
	jr nz,L_471C		;4713
	add a,b			;4715   ; suma
	ld e,a			;4716
	jr nc,L_4721		;4717
	inc d			;4719
	jr L_4721		;471a
L_471C:
	sub b			;471c   ; resta
	ld e,a			;471d
	jr nc,L_4721		;471e
	dec d			;4720
L_4721:
	ld (ix+00ah),e		;4721   ; guardado
	ld (ix+00bh),d		;4724   ; guarda el periodo (alto)
	ld (ix+01eh),000h		;4727   ; la cuenta a cero
	ret			;472b
envolvente:		; el volumen de ahora (+0x0C) por la envolvente; los canales del PSG con envolvente del PSG no
	ld a,(0d299h)		;472c   ; el canal de turno
	cp 008h		;472f   ; los del PSG...
	jr nc,L_4738		;4731
	bit 2,(ix+00dh)		;4733   ; ...con envolvente
	ret nz			;4737   ; los del PSG, si no llevan envolvente
L_4738:
	call paso_envolvente		;4738   ; la envolvente
	ld (ix+00ch),e		;473b   ; el volumen nuevo
	ret			;473e
paso_envolvente:		; E = el volumen; +0x1F cuenta los cuadros de la fase; las fases por +0x0F (bits 2, 3, 4, 5) y +0x30 (bits 1, 2)
	ld e,(ix+00ch)		;473f   ; el volumen de ahora
	inc (ix+01fh)		;4742   ; un cuadro mas
	ld b,(ix+01fh)		;4745   ; B = los de la fase
	ld a,(ix+024h)		;4748   ; +0x24: cuando se suelta
	cp (ix+004h)		;474b   ; comparado con lo que queda de nota
	call nc,a_suelta		;474e   ; a la fase final
	bit 5,(ix+00fh)		;4751   ; +0x0F bit 5: fase final
	jp nz,suelta		;4755
	bit 3,(ix+00fh)		;4758   ; +0x0F bit 3
	jr nz,sostiene		;475c
	bit 2,(ix+00fh)		;475e   ; +0x0F bit 2
	jr nz,baja		;4762
	bit 1,(ix+030h)		;4764   ; +0x30 bit 1: subida
	jr nz,sube		;4768
	bit 2,(ix+030h)		;476a   ; +0x30 bit 2
	jr nz,sube_a		;476e
	ld a,(ix+035h)		;4770   ; baja +0x35...
	ld d,a			;4773
	ld a,e			;4774   ; ...del volumen
	sub d			;4775
	jp c,L_477F		;4776   ; no por debajo de +0x34
	cp (ix+034h)		;4779
	jp nc,L_4782		;477c
L_477F:
	ld a,(ix+034h)		;477f   ; el minimo
L_4782:
	ld e,a			;4782   ; E = el volumen
	ld a,b			;4783   ; a los +0x25 cuadros...
	cp (ix+025h)		;4784
	ret nz			;4787
	set 2,(ix+030h)		;4788   ; ...+0x30 bit 2
	ret			;478c
sube_a:		; sube de uno en uno hasta +0x12 - +0x36; luego +0x0F bit 2
	ld a,(ix+012h)		;478d   ; el volumen de la nota
	sub (ix+036h)		;4790   ; menos +0x36
	ld c,a			;4793
	ld a,e			;4794   ; uno mas
	inc a			;4795   ; sube uno
	ld e,a			;4796
	cp c			;4797   ; llego?
	ret c			;4798   ; aun no ha llegado
	set 2,(ix+00fh)		;4799   ; si: la fase siguiente
	ld (ix+01fh),000h		;479d   ; la cuenta a cero
	ld e,c			;47a1   ; el tope
	ret			;47a2
sube:		; sube de uno en uno hasta +0x12; luego +0x0F bit 2
	ld a,e			;47a3   ; el ataque: sube 1...
	inc a			;47a4   ; uno mas
	ld e,a			;47a5
	cp (ix+012h)		;47a6   ; llego?
	ret c			;47a9
	set 2,(ix+00fh)		;47aa   ; si: la fase siguiente
	ld e,(ix+012h)		;47ae   ; el tope
	ld (ix+01fh),000h		;47b1   ; la cuenta a cero
	ret			;47b5
baja:		; baja de uno en uno sin pasar de +0x34; a los +0x21 cuadros, +0x0F bit 3
	ld a,e			;47b6   ; baja 1...
	dec a			;47b7   ; uno menos
	jp m,L_47C4		;47b8   ; por debajo de 0...
	cp (ix+034h)		;47bb   ; ...o de +0x34...
	jp c,L_47C4		;47be
	ld e,a			;47c1   ; bien
	jr L_47C8		;47c2
L_47C4:
	ld a,(ix+034h)		;47c4   ; ...el minimo
	ld e,a			;47c7
L_47C8:
	ld a,b			;47c8   ; los cuadros de la fase
	cp (ix+021h)		;47c9   ; +0x21
	ret c			;47cc
	ld (ix+01fh),000h		;47cd   ; la cuenta a cero
	set 3,(ix+00fh)		;47d1   ; la fase siguiente
	ret			;47d5
sostiene:		; cada +0x22 cuadros uno menos (sin pasar de +0x34), +0x23 veces; luego +0x0F bit 5
	bit 4,(ix+00fh)		;47d6   ; +0x0F bit 4: otra forma
	jp nz,sostiene_2		;47da
	ld a,b			;47dd   ; cada +0x22 cuadros
	cp (ix+022h)		;47de
	ret nz			;47e1
	ld a,e			;47e2   ; ...baja 1
	dec a			;47e3   ; uno menos
	jp m,L_4800		;47e4
	cp (ix+034h)		;47e7
	jr c,L_4800		;47ea
	ld e,a			;47ec   ; E = el volumen
	inc (ix+020h)		;47ed   ; una vez mas
	ld a,(ix+020h)		;47f0   ; lee la segunda cuenta de la envolvente
	cp (ix+023h)		;47f3   ; +0x23 veces
	ld (ix+01fh),000h		;47f6   ; la cuenta a cero
	ret nz			;47fa
	set 5,(ix+00fh)		;47fb   ; a la fase final
	ret			;47ff
L_4800:
	ld a,(ix+034h)		;4800   ; el minimo
	ld e,a			;4803
	ret			;4804
sostiene_2:		; baja +0x22 cada cuadro (sin pasar de +0x34); a los +0x23 cuadros, la fase final
	ld a,(ix+022h)		;4805   ; de golpe: el volumen menos IX+22, sin pasar de IX+34; a los IX+23 cuadros, la caida final
	ld d,a			;4808   ; D = lo que baja
	ld a,e			;4809   ; menos +0x22
	sub d			;480a   ; el volumen menos D, sin pasar del minimo
	jp c,L_4814		;480b
	cp (ix+034h)		;480e
	jp nc,L_4817		;4811
L_4814:
	ld a,(ix+034h)		;4814   ; el minimo
L_4817:
	ld e,a			;4817   ; E = el volumen
	ld a,b			;4818   ; a los +0x23 cuadros...
	cp (ix+023h)		;4819
	ret nz			;481c
	set 5,(ix+00fh)		;481d   ; ...la fase final
	ret			;4821
suelta:		; fase final: cuando lo que queda de nota es +0x24 o menos, baja de uno en uno (sin pasar de +0x34)
	ld a,(ix+024h)		;4822   ; la caida: cuando la nota llega a IX+24...
	cp (ix+004h)		;4825   ; lo que queda de nota
	jr nc,L_482B		;4828   ; aun no
	ret			;482a
L_482B:
	ld a,e			;482b   ; baja uno, sin pasar del minimo
	dec a			;482c   ; uno menos
	jp m,L_4837		;482d
	cp (ix+034h)		;4830   ; sin pasar de +0x34
	jr c,L_4837		;4833
	jr L_483A		;4835
L_4837:
	ld a,(ix+034h)		;4837   ; el minimo
L_483A:
	ld e,a			;483a
	ret			;483b
a_suelta:		; +0x0F bit 5: la fase final
	set 5,(ix+00fh)		;483c   ; pone a uno el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4840
deslizamiento:		; +0x3C bit 6: el periodo va hacia el de la nota en +0x3A pasos de +0x39 (bit 7 hacia abajo, bit 5 ya empezado)
	bit 6,(ix+03ch)		;4841   ; +0x3C bit 6: en marcha
	ret z			;4845
	bit 7,(ix+03ch)		;4846   ; bit 7: hacia abajo
	jp nz,desliza_abajo		;484a
	bit 5,(ix+03ch)		;484d   ; bit 5: ya empezado
	jp nz,L_486D		;4851
	ld l,(ix+010h)		;4854   ; el periodo de la nota
	ld h,(ix+011h)		;4857   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;485a   ; +0x3A pasos
L_485D:
	ld d,000h		;485d   ; el periodo mas el paso, B veces
	ld e,(ix+039h)		;485f   ; de +0x39
	add hl,de			;4862   ; suma...
	jp nc,L_4868		;4863   ; si da la vuelta, se deshace
	sbc hl,de		;4866   ; ...no
L_4868:
	djnz L_485D		;4868   ; los pasos
	jp desliza_empieza		;486a
L_486D:
	ld a,(ix+00ah)		;486d   ; el de ahora...
	ld d,(ix+00bh)		;4870   ; lee el periodo (alto)
	sbc a,(ix+039h)		;4873   ; ...menos el paso
	ld e,a			;4876   ; el periodo menos el paso
	jp nc,L_4884		;4877   ; sin pasar de 0...
	ld a,d			;487a   ; sin bajar de 1
	or a			;487b
	jr nz,L_4883		;487c
	ld de,00001h		;487e   ; ...1
	jr L_4884		;4881
L_4883:
	dec d			;4883
L_4884:
	ld (ix+00ah),e		;4884   ; guardado
	ld (ix+00bh),d		;4887   ; guarda el periodo (alto)
	dec (ix+03ah)		;488a   ; un paso menos
	ld a,(ix+03ah)		;488d   ; lee la cuenta del deslizamiento
	or a			;4890
	ret nz			;4891   ; aun quedan
	jp desliza_fin		;4892   ; acabado
desliza_abajo:		; como deslizamiento, al reves
	bit 5,(ix+03ch)		;4895   ; bit 7: al reves, desde el divisor - IX+39 x IX+3A y subiendo IX+39 cada cuadro
	jp nz,desliza_paso		;4899
	ld l,(ix+010h)		;489c   ; el periodo de la nota
	ld h,(ix+011h)		;489f   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;48a2   ; +0x3A pasos
L_48A5:
	ld d,000h		;48a5   ; el periodo menos el paso, B veces
	ld e,(ix+039h)		;48a7
	sbc hl,de		;48aa   ; resta...
	jp nc,L_48B0		;48ac   ; ...sin pasar de 0
	add hl,de			;48af
L_48B0:
	djnz L_48A5		;48b0   ; los pasos
desliza_empieza:		; el periodo de salida; +0x3C bit 5
	ld (ix+00ah),l		;48b2   ; el de ahora
	ld (ix+00bh),h		;48b5   ; guarda el periodo (alto)
	set 5,(ix+03ch)		;48b8   ; empezado
	ret			;48bc
desliza_paso:		; un paso hacia arriba
	ld l,(ix+00ah)		;48bd   ; el de ahora
	ld h,(ix+00bh)		;48c0   ; lee el periodo (alto)
	ld d,000h		;48c3
	ld e,(ix+039h)		;48c5   ; + el paso
	add hl,de			;48c8
	ld (ix+00ah),l		;48c9   ; guardado
	ld (ix+00bh),h		;48cc   ; guarda el periodo (alto)
	dec (ix+03ah)		;48cf   ; un paso menos
	ld a,(ix+03ah)		;48d2   ; lee la cuenta del deslizamiento
	or a			;48d5
	ret nz			;48d6   ; aun quedan
desliza_fin:		; fuera +0x3C bit 6, el periodo de la nota y los pasos otra vez de +0x3B
	res 6,(ix+03ch)		;48d7   ; parado
	ld e,(ix+010h)		;48db   ; el periodo de la nota...
	ld d,(ix+011h)		;48de   ; lee el divisor de la nota (alto)
	ld (ix+00ah),e		;48e1   ; ...el de ahora
	ld (ix+00bh),d		;48e4   ; guarda el periodo (alto)
	ld a,(ix+03bh)		;48e7   ; +0x3B...
	ld (ix+03ah),a		;48ea   ; ...los pasos
	ret			;48ed
envolvente_2:		; como envolvente, con paso_envolvente_2
	ld a,(0d299h)		;48ee   ; el canal de turno
	cp 008h		;48f1   ; los del PSG...
	jr nc,L_48FA		;48f3
	bit 2,(ix+00dh)		;48f5   ; ...con envolvente
	ret nz			;48f9
L_48FA:
	call paso_envolvente_2		;48fa   ; sube (0x47A3) y baja (0x47B6) como la primera; despues, con decimales
	ld (ix+00ch),e		;48fd   ; el volumen nuevo
	ret			;4900
paso_envolvente_2:		; +0x0F bit 3 sostiene; bit 2 baja; si no, sube
	ld e,(ix+00ch)		;4901   ; el volumen de ahora
	inc (ix+01fh)		;4904   ; un cuadro mas
	ld b,(ix+01fh)		;4907   ; lee la cuenta de la envolvente
	bit 3,(ix+00fh)		;490a   ; +0x0F bit 3
	jr nz,L_491A		;490e
	bit 2,(ix+00fh)		;4910   ; +0x0F bit 2
	jp nz,baja		;4914
	jp sube		;4917   ; si no, sube
L_491A:
	bit 3,(ix+030h)		;491a   ; +0x30 bit 3: acabada
	ret nz			;491e
	bit 5,(ix+00fh)		;491f   ; +0x0F bit 5: sube
	jp nz,sube_fino		;4923
baja_fino:		; baja con fraccion (+0x37, 4 bits de fraccion) +0x23 cada cuadro, desde el volumen menos +0x38, sin pasar de +0x34; a los +0x22 cuadros sube
	ld a,(ix+023h)		;4926   ; el paso
	ld d,a			;4929   ; D = el sosten
	bit 5,(ix+030h)		;492a   ; +0x30 bit 5: ya empezado
	ld a,(ix+037h)		;492e   ; la fraccion de ahora
	jr nz,L_494D		;4931
	set 5,(ix+030h)		;4933   ; empieza
	ld a,e			;4937   ; el volumen menos +0x38...
	sub (ix+038h)		;4938   ; el volumen menos ix+0x38, sin pasar del minimo
	jr c,L_4942		;493b   ; ...sin pasar de +0x34...
	cp (ix+034h)		;493d
	jr nc,L_4945		;4940
L_4942:
	ld a,(ix+034h)		;4942   ; ...el minimo
L_4945:
	ld (ix+020h),a		;4945   ; +0x20: hasta donde sube luego
	ld a,e			;4948   ; el volumen con su fraccion (x 16)
	rlca			;4949
	rlca			;494a
	rlca			;494b
	rlca			;494c
L_494D:
	sub d			;494d   ; menos el paso
	jp c,bajada_minimo		;494e   ; por debajo de 0
	ld (ix+037h),a		;4951   ; la fraccion nueva
	rrca			;4954   ; el volumen entero
	rrca			;4955
	rrca			;4956
	rrca			;4957
	and 00fh		;4958   ; la parte entera, contra el minimo
	cp (ix+034h)		;495a   ; por debajo de +0x34
	jp c,bajada_minimo		;495d
	ld a,(ix+037h)		;4960   ; redondea...
	bit 3,a		;4963
	jr z,L_4969		;4965
	add a,010h		;4967   ; ...media unidad arriba
L_4969:
	rrca			;4969
	rrca			;496a
	rrca			;496b
	rrca			;496c
	and 00fh		;496d   ; E = el volumen
	ld e,a			;496f   ; el volumen
	cp (ix+034h)		;4970   ; llego al minimo
	jr nz,fin_bajada		;4973
en_minimo:		; +0x30 bit 4
	set 4,(ix+030h)		;4975   ; pone a uno el bit 4 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
fin_bajada:		; a los +0x22 cuadros: a subir (+0x0F bit 5), cuenta a cero
	ld a,b			;4979   ; los cuadros
	cp (ix+022h)		;497a
	ret nz			;497d
	set 5,(ix+00fh)		;497e   ; a subir
	res 5,(ix+030h)		;4982   ; de nuevas
	ld (ix+01fh),000h		;4986   ; la cuenta a cero
	ret			;498a
bajada_minimo:		; el minimo, con su fraccion
	ld a,(ix+034h)		;498b   ; el minimo...
	rlca			;498e   ; el minimo con fraccion
	rlca			;498f
	rlca			;4990
	rlca			;4991
	ld (ix+037h),a		;4992   ; ...x 16
	ld a,(ix+034h)		;4995
	ld e,a			;4998
	jr en_minimo		;4999
sube_fino:		; sube con fraccion +0x24 cada cuadro hasta +0x20 (si +0x30 bit 4) o 15; a los +0x22 cuadros, a bajar
	ld a,(ix+024h)		;499b   ; el paso
	ld d,a			;499e   ; D = el paso del final
	bit 5,(ix+030h)		;499f   ; ya empezado
	ld a,(ix+037h)		;49a3   ; la fraccion de ahora
	jr nz,L_49BC		;49a6
	set 5,(ix+030h)		;49a8   ; empieza
	ld a,e			;49ac   ; el volumen
	bit 4,(ix+030h)		;49ad   ; +0x30 bit 4: con tope +0x20
	jr z,L_49B8		;49b1
	cp (ix+020h)		;49b3   ; ya esta arriba
	jr nc,arriba		;49b6
L_49B8:
	rlca			;49b8   ; x 16
	rlca			;49b9
	rlca			;49ba
	rlca			;49bb
L_49BC:
	add a,d			;49bc   ; mas el paso
	ld (ix+037h),a		;49bd   ; la fraccion nueva
	jp c,tope_15		;49c0   ; se pasa de 15
	bit 3,a		;49c3   ; redondea
	jr z,L_49CB		;49c5
	add a,010h		;49c7
	jr c,tope_15		;49c9
L_49CB:
	rrca			;49cb   ; el volumen entero
	rrca			;49cc
	rrca			;49cd
	rrca			;49ce
	and 00fh		;49cf
pon_subida:		; E = el volumen; con tope +0x20 o a los +0x22 cuadros, a bajar
	ld e,a			;49d1   ; E = el volumen
	bit 4,(ix+030h)		;49d2   ; con tope?
	jr z,L_49DD		;49d6
	cp (ix+020h)		;49d8   ; llego al tope
	jr nc,a_bajar		;49db
L_49DD:
	ld a,b			;49dd   ; los cuadros
	cp (ix+022h)		;49de
	ret nz			;49e1
a_bajar:		; +0x0F bit 5 y +0x30 bit 5 fuera, la cuenta a cero
	res 5,(ix+00fh)		;49e2   ; pone a cero el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 5,(ix+030h)		;49e6   ; pone a cero el bit 5 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld (ix+01fh),000h		;49ea   ; la cuenta de la envolvente = 0x00
	ret			;49ee
tope_15:		; volumen 15
	ld (ix+037h),0f0h		;49ef   ; el volumen con decimales de la segunda envolvente = 0xF0
	ld a,00fh		;49f3
	jr pon_subida		;49f5
arriba:		; +0x30 bit 3: acabada
	set 3,(ix+030h)		;49f7   ; pone a uno el bit 3 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr a_bajar		;49fb
cambia_onda:		; +0x0D bit 6: cambia la forma de onda (+0x27/+0x28) segun +0x0D bits 4-5, con la cuenta +0x31 (paso +0x32 en +0x33)
	bit 7,(ix+030h)		;49fd   ; +0x30 bit 7: acabado
	ret nz			;4a01
	bit 7,(ix+00dh)		;4a02   ; +0x0D bit 7: ya empezado
	jr nz,L_4A14		;4a06
	ld (ix+033h),010h		;4a08   ; empieza: +0x33 = 0x10
	res 6,(ix+030h)		;4a0c   ; +0x30 bit 6 fuera
	set 7,(ix+00dh)		;4a10   ; empezado
L_4A14:
	ld a,(ix+00dh)		;4a14   ; +0x0D bits 4-5: la forma
	and 030h		;4a17   ; los bits 4 y 5 de ix+0x0D
	jr z,$+82		;4a19   ; 0: tabla 0x4AA0 hasta la 14
	cp 010h		;4a1b
	jr z,$+90		;4a1d   ; 0x10: tabla 0x4AA0 hasta la 8
	cp 020h		;4a1f
	jr z,$+81		;4a21   ; 0x20: tabla 0x4ABF hasta la 8
	ld e,(ix+032h)		;4a23   ; 0x30: el paso
	ld a,(ix+033h)		;4a26   ; la fraccion
	add a,e			;4a29   ; mas el paso
	jr nc,L_4A30		;4a2a
	set 6,(ix+030h)		;4a2c   ; se paso: +0x30 bit 6
L_4A30:
	ld (ix+033h),a		;4a30   ; guardada
	and 0f0h		;4a33   ; la parte entera...
	rrca			;4a35
	rrca			;4a36
	rrca			;4a37
	rrca			;4a38
	bit 6,(ix+030h)		;4a39   ; se paso?
	jr z,pon_cuenta_onda		;4a3d
	bit 4,(ix+031h)		;4a3f   ; +0x31 bit 4
	jr z,L_4A4D		;4a43
	res 6,(ix+030h)		;4a45   ; sin pasarse
	and 00fh		;4a49
	jr pon_cuenta_onda		;4a4b
L_4A4D:
	add a,010h		;4a4d   ; 16 mas
pon_cuenta_onda:		; +0x31 = A, sin pasar de 0x1F
	ld (ix+031h),a		;4a4f   ; guarda por donde va la onda que cambia (0-0x1F)
	cp 020h		;4a52   ; menos de 0x20: vale
	ret c			;4a54
	and 01fh		;4a55   ; si no, los 5 bits
	ld (ix+031h),a		;4a57   ; guarda por donde va la onda que cambia (0-0x1F)
	ret			;4a5a

; ----------------------------------------------------------------------
; DATOS suelto: `ld a,(ix+0x31) / cp 8` (el mismo trozo que en el Vol. 1 y el
;   Vol. 2): ni el trazado ni la ejecucion pasan por aqui
;   0x4a5b..0x4a60  (5 bytes)
DATA_suelto:
	defb 0ddh,07eh,031h,0feh,008h	; 4a5b

; ======================================================================
; CODIGO 0x4a60..0x4aa0  (64 bytes)
; ======================================================================


onda_de_tabla:		; DE = 0x4AA0; con la cuenta en la ultima, a cero
	ld de,04aa0h		;4a60
	jr nz,lee_onda		;4a63   ; no es la ultima
	xor a			;4a65   ; vuelta a la 0
	ld (ix+031h),a		;4a66
	jr lee_onda		;4a69
onda_14:		; +0x0D bits 4-5 = 0: tabla 0x4AA0, 14 pasos
	ld a,(ix+031h)		;4a6b   ; la cuenta
	cp 00eh		;4a6e   ; la 14?
	jr onda_de_tabla		;4a70
onda_b07:		; tabla 0x4ABF, 8 pasos
	ld de,04abfh		;4a72
	jr onda_8		;4a75
onda_ae8:		; tabla 0x4AA0, 8 pasos
	ld de,04aa0h		;4a77
onda_8:		; la cuenta; en la 8, acabado
	ld a,(ix+031h)		;4a7a
	cp 008h		;4a7d   ; la 8: acabado
	jr z,onda_acabada		;4a7f
lee_onda:		; la cuenta elige un numero de la tabla, y ese numero una direccion de forma de onda (0x4AA0 + 2n) a +0x27/+0x28
	add a,e			;4a81   ; tabla + la cuenta
	ld e,a			;4a82
	jr nc,L_4A86		;4a83
	inc d			;4a85
L_4A86:
	ld a,(de)			;4a86   ; el numero...
	add a,a			;4a87   ; ...x 2
	add a,e			;4a88
	ld e,a			;4a89
	jr nc,L_4A8D		;4a8a
	inc d			;4a8c
L_4A8D:
	ld a,(de)			;4a8d   ; la direccion de la forma de onda
	ld (ix+027h),a		;4a8e   ; +0x27
	inc de			;4a91
	ld a,(de)			;4a92
	ld (ix+028h),a		;4a93   ; +0x28
	ld (ix+030h),000h		;4a96   ; +0x30 a cero
	ret			;4a9a
onda_acabada:		; +0x30 bit 7
	set 7,(ix+030h)		;4a9b
	ret			;4a9f

; ----------------------------------------------------------------------
; DATOS tablas_onda: las tablas de cambio de forma de onda (0x4AA0, 0x4ABF) y
;   sus direcciones
;   0x4aa0..0x4b5a  (186 bytes)
DATA_tablas_onda:
	defb 000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,002h,002h,002h	; 4aa0  ................
	defb 002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,004h,004h,004h,004h,000h	; 4ab0  ................
	defb 001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h,007h,007h,008h,008h	; 4ac0  ................
	defb 009h,009h,00ah,00ah,00bh,00bh,00ch,00ch,00dh,00dh,00eh,00eh,00fh,00fh,001h,003h	; 4ad0  ................
	defb 004h,006h,007h,009h,00ah,00ch,00dh,00fh,010h,012h,013h,015h,016h,018h,019h,01bh	; 4ae0  ................
	defb 01ch,01eh,01fh,001h,002h,004h,005h,007h,008h,00ah,00bh,00dh,00eh,002h,004h,006h	; 4af0  ................
	defb 008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,000h,002h,004h,006h,008h	; 4b00  ................
	defb 00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh,000h,002h,005h,007h,00ah	; 4b10  ................
	defb 00ch,00fh,011h,014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,00fh,011h	; 4b20  ................
	defb 014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,003h,006h,009h,00ch,00fh	; 4b30  ................
	defb 012h,015h,018h,01bh,01eh,001h,004h,007h,00ah,00dh,010h,013h,016h,019h,01ch,01fh	; 4b40  ................
	defb 002h,005h,008h,00bh,00eh,011h,014h,017h,01ah,01dh	; 4b50  ..........

; ======================================================================
; CODIGO 0x4b5a..0x4c2c  (210 bytes)
; ======================================================================


L_4B5A:
	ld de,0d294h		;4b5a   ; 0xD294: cada cuantos cuadros
	ld a,(de)			;4b5d   ; B = cuadros por paso
	ld b,a			;4b5e
	inc de			;4b5f
	ld a,(de)			;4b60
	ld c,a			;4b61   ; C = pasos
	ld hl,0d296h		;4b62   ; la cuenta de cuadros
	inc (hl)			;4b65   ; uno mas
	ld a,(hl)			;4b66
	cp b			;4b67   ; aun no
	ret nz			;4b68   ; aun no
	ld (hl),000h		;4b69   ; a cero
	inc hl			;4b6b   ; la cuenta de veces: 0xD297
	inc (hl)			;4b6c
	ld a,(hl)			;4b6d
	cp c			;4b6e   ; todos: se acaba
	ret nz			;4b6f   ; aun no
	ld hl,0d280h		;4b70   ; acabado
	res 0,(hl)		;4b73
	xor a			;4b75   ; las dos cuentas a cero
	ld hl,0d296h		;4b76   ; apunta a la cuenta del fundido (y 0xD297, los pasos dados)
	ld (hl),a			;4b79
	inc hl			;4b7a
	ld (hl),a			;4b7b
	ld a,(0d040h)		;4b7c   ; la musica del canal 0xD040...
	ld e,a			;4b7f
	ld a,(0d080h)		;4b80   ; ...y la del 0xD080
	cp e			;4b83
	jr nz,L_4B94		;4b84   ; distintas: no se paran esos dos
	ld ix,0d080h		;4b86   ; para el 0xD080...
	call para_canal		;4b8a   ; acaba el canal: todo a 0
	ld ix,0d0c0h		;4b8d   ; ...y el 0xD0C0
	call para_canal		;4b91   ; acaba el canal: todo a 0
L_4B94:
	ld de,00040h		;4b94   ; 0x40 bytes por canal
	ld ix,0d000h		;4b97   ; para el 0xD000...
	call para_canal		;4b9b   ; acaba el canal: todo a 0
	add ix,de		;4b9e   ; ...el 0xD040
	call para_canal		;4ba0   ; acaba el canal: todo a 0
	ld ix,0d100h		;4ba3   ; el 0xD100...
	call para_canal		;4ba7   ; acaba el canal: todo a 0
	add ix,de		;4baa   ; ...0xD140...
	call para_canal		;4bac   ; acaba el canal: todo a 0
	add ix,de		;4baf   ; ...0xD180...
	call para_canal		;4bb1   ; acaba el canal: todo a 0
	add ix,de		;4bb4   ; ...y 0xD1C0
	call para_canal		;4bb6   ; acaba el canal: todo a 0
	ret			;4bb9
baja_por_fundido:		; E = el volumen menos 0xD297 (el fundido), o 0
	ld a,(0d040h)		;4bba   ; si los canales 0xD040 y 0xD080 llevan la misma musica...
	ld b,a			;4bbd
	ld a,(0d080h)		;4bbe
	cp b			;4bc1   ; ...distinto del del 3...
	jr z,L_4BCA		;4bc2
	ld a,(0d299h)		;4bc4   ; ...o el de turno no es el 4 ni el 8: nada
	and 0f3h		;4bc7   ; ...los efectos (canales 3 y 4) no bajan con el fundido
	ret z			;4bc9
L_4BCA:
	bit 2,(ix+00dh)		;4bca   ; +0x0D bit 2: callado
	jr nz,callado		;4bce   ; con envolvente, el volumen a 0
	ld a,(0d297h)		;4bd0   ; la cuenta del fundido
	ld b,a			;4bd3
	ld a,e			;4bd4   ; el volumen menos la cuenta
	sub b			;4bd5
	ld e,000h		;4bd6
	ret m			;4bd8   ; negativo: 0
	ld e,a			;4bd9
	ret			;4bda
callado:		; E = 0
	ld e,000h		;4bdb
	ret			;4bdd
para_canal:		; el canal a cero (+0, +1, +5, +6, +0x0A-+0x0F); en los del PSG, los bits de 0xD29C
	xor a			;4bde   ; acaba el canal: todo a 0
	ld (ix+000h),a		;4bdf   ; +0: sin musica
	ld (ix+001h),a		;4be2   ; +1: sin prioridad
	ld (ix+005h),a		;4be5
	ld (ix+006h),a		;4be8
	ld (ix+00ah),a		;4beb   ; guarda el periodo (bajo)
	ld (ix+00bh),a		;4bee   ; guarda el periodo (alto)
	ld (ix+00ch),a		;4bf1   ; guarda el volumen de ahora
	ld (ix+00dh),a		;4bf4
	ld (ix+00eh),a		;4bf7   ; guarda las banderas de los efectos del canal
	ld (ix+00fh),a		;4bfa   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(0d299h)		;4bfd   ; el canal de turno
	cp 008h		;4c00   ; los del SCC: ya esta
	ret nc			;4c02
	cp 001h		;4c03   ; el canal 1
	ld hl,0d29ch		;4c05   ; 0xD29C: el ruido
	jr nz,para_canal_2		;4c08
	res 1,(hl)		;4c0a   ; fuera el bit 1
	bit 3,(hl)		;4c0c   ; bit 3...
	ret z			;4c0e
	res 3,(hl)		;4c0f   ; ...pasa a bit 2
	set 2,(hl)		;4c11
	ret			;4c13
para_canal_2:		; 0xD29C bit 3 fuera
	res 3,(hl)		;4c14
	ret			;4c16
orden:		; 0xD0-0xDF a la tabla corta (0x4EE6); 0xE0-0xFE, la tabla 0x4C2C por los 5 bits bajos
	cp 0e0h		;4c17   ; menos de 0xE0
	jp c,L_4EE6		;4c19
	and 01fh		;4c1c   ; los 5 bits
	push hl			;4c1e   ; la partitura se guarda en la pila
	ld hl,04c2ch		;4c1f   ; la tabla de ordenes
	add a,a			;4c22   ; 2 bytes por orden
	ld e,a			;4c23
	ld d,000h		;4c24
	add hl,de			;4c26
	ld e,(hl)			;4c27   ; la direccion
	inc hl			;4c28
	ld d,(hl)			;4c29
	ex de,hl			;4c2a   ; a la orden, con el puntero de la partitura en la pila
	jp (hl)			;4c2b   ; salta alli (el destino saca HL de la pila)

; ----------------------------------------------------------------------
; DATOS tabla_ordenes: las ordenes 0xE0-0xFE (31)
;   0x4c2c..0x4c6a  (62 bytes)
DATA_tabla_ordenes:
	defb 06ah,04ch,080h,04ch,06ah,04ch,080h,04ch,09dh,04ch,0c7h,04ch,0dbh,04ch,0ebh,04ch	; 4c2c  jL.LjL.L.L.L.L.L
	defb 0fdh,04ch,00eh,04dh,015h,04dh,034h,04dh,087h,04dh,091h,04dh,0b4h,04dh,0bfh,04dh	; 4c3c  .L.M.M4M.M.M.M.M
	defb 0c5h,04dh,0cfh,04dh,0eah,04dh,0f9h,04dh,0ffh,04dh,001h,04eh,003h,04eh,005h,04eh	; 4c4c  .M.M.M.M.M.N.N.N
	defb 007h,04eh,06bh,04eh,076h,04eh,07eh,04eh,098h,04eh,0adh,04eh,0b0h,04eh	; 4c5c  .NkNvN~N.N.N.N

; ======================================================================
; CODIGO 0x4c6a..0x4ef6  (652 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  Las ordenes de la partitura (0xD0-0xFE): cada una saca de la pila el puntero de la partitura (HL)  -----
; ----------------------------------------------------------------------
orden_E0_E2:		; 0xE0, 0xE2: tono y ruido (IX+0D bits 0-1) y la duracion fija (IX+13)
	pop hl			;4c6a
L_4C6B:
	res 7,(ix+00eh)		;4c6b   ; pone a cero el bit 7 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4c6f   ; la clase: bits 0-1
	and 003h		;4c70
	ld (ix+00dh),a		;4c72   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld b,a			;4c75
	inc hl			;4c76   ; la duracion fija
	ld a,(hl)			;4c77
	ld (ix+013h),a		;4c78
	ld a,b			;4c7b   ; con clase 0, la duracion es de la nota
	or a			;4c7c
	ret nz			;4c7d
	dec hl			;4c7e
	ret			;4c7f
orden_E1_E3:		; 0xE1, 0xE3: lo mismo, con el ruido del canal en 0xD29C
	pop hl			;4c80   ; HL en la orden
	ld a,(0d299h)		;4c81   ; lee el bit del canal que se esta tocando
	cp 001h		;4c84
	ld a,(0d29ch)		;4c86   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr nz,L_4C94		;4c89
	set 0,a		;4c8b   ; el ruido de los efectos
	res 1,a		;4c8d
	ld (0d29ch),a		;4c8f   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4C6B		;4c92
L_4C94:
	set 2,a		;4c94   ; el ruido de la musica
	res 3,a		;4c96
	ld (0d29ch),a		;4c98   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4C6B		;4c9b
orden_E4:		; 0xE4: el periodo del ruido (0xD29A en el canal 3, 0xD29B en los demas)
	pop hl			;4c9d   ; el periodo del ruido
	inc hl			;4c9e
	ld a,(hl)			;4c9f
	and 01fh		;4ca0   ; 5 bits
	ld b,a			;4ca2
	ld a,(0d299h)		;4ca3   ; lee el bit del canal que se esta tocando
	cp 001h		;4ca6
	ld a,b			;4ca8
	jr nz,L_4CB9		;4ca9
	ld (0d29ah),a		;4cab   ; ...a 0xD29A, con el bit 0 de 0xD29C y sin el 1
	ld a,(0d29ch)		;4cae   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	set 0,a		;4cb1   ; se manda
	res 1,a		;4cb3
	ld (0d29ch),a		;4cb5   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4cb8
L_4CB9:
	ld (0d29bh),a		;4cb9   ; en los demas, a 0xD29B...
	ld a,(0d29ch)		;4cbc   ; ...con el bit 2 de 0xD29C y sin el 3
	set 2,a		;4cbf
	res 3,a		;4cc1
	ld (0d29ch),a		;4cc3   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4cc6
orden_E5:		; 0xE5: la envolvente del PSG: la forma (0xD29D) y su periodo (0xD29F y 0xD29E)
	pop hl			;4cc7
	inc hl			;4cc8   ; el byte siguiente
	res 3,(ix+00dh)		;4cc9   ; pone a cero el bit 3 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld a,(hl)			;4ccd
	ld (0d29dh),a		;4cce   ; guarda la forma de la envolvente del PSG (registro 13)
	ld de,0d29ch		;4cd1   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4cd4   ; se manda la forma
	set 5,a		;4cd5
	ld (de),a			;4cd7
	jp L_4CDC		;4cd8
orden_E6:		; 0xE6: el periodo de la envolvente del PSG, dos bytes: el alto (0xD29F, se manda con 0xD29C bit 6) y sigue como la 0xE7 con el bajo
	pop hl			;4cdb
L_4CDC:
	inc hl			;4cdc   ; un byte del periodo de la envolvente (0xD29F)...
	ld a,(hl)			;4cdd   ; el byte siguiente
	ld (0d29fh),a		;4cde   ; guarda el periodo de la envolvente del PSG, alto (registro 12)
	ld de,0d29ch		;4ce1   ; ...con el bit 6 de 0xD29C
	ld a,(de)			;4ce4   ; se manda el periodo alto
	set 6,a		;4ce5
	ld (de),a			;4ce7
	jp L_4CEC		;4ce8   ; y el otro (0x4CEC)
orden_E7:		; 0xE7: el periodo bajo de la envolvente del PSG (0xD29E, se manda con 0xD29C bit 7) y el canal con envolvente (IX+0D bit 2)
	pop hl			;4ceb
L_4CEC:
	inc hl			;4cec
	ld a,(hl)			;4ced   ; el byte siguiente
	ld (0d29eh),a		;4cee   ; guarda el periodo de la envolvente del PSG, bajo (registro 11)
	ld de,0d29ch		;4cf1   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4cf4   ; se manda el periodo bajo
	set 7,a		;4cf5
	ld (de),a			;4cf7
	set 2,(ix+00dh)		;4cf8   ; pone a uno el bit 2 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;4cfc
orden_E8:		; 0xE8: sin ruido ni envolvente del PSG
	pop hl			;4cfd
L_4CFE:
	ld de,0d29ch		;4cfe   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4d01
	and 01fh		;4d02
	ld (de),a			;4d04
	ld a,(ix+00dh)		;4d05   ; IX+0D bits 2-3 a cero
	and 0f3h		;4d08
	ld (ix+00dh),a		;4d0a
	ret			;4d0d
orden_E9:		; 0xE9: la unidad de duracion
	pop hl			;4d0e
	inc hl			;4d0f   ; el tempo
	ld a,(hl)			;4d10
	ld (ix+014h),a		;4d11
	ret			;4d14
orden_EA:		; 0xEA: el volumen (cifra baja) y lo que queda por debajo (cifra alta, IX+36)
	pop hl			;4d15
	inc hl			;4d16
	ld a,(hl)			;4d17   ; el nibble alto: con el, ataque
	and 0f0h		;4d18
	jr z,L_4D29		;4d1a
	rrca			;4d1c
	rrca			;4d1d
	rrca			;4d1e
	rrca			;4d1f
	ld (ix+036h),a		;4d20   ; lo que sube en el ataque
	set 0,(ix+030h)		;4d23   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr L_4D2D		;4d27
L_4D29:
	res 0,(ix+030h)		;4d29   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
L_4D2D:
	ld a,(hl)			;4d2d   ; el nibble bajo: el volumen
	and 00fh		;4d2e
	ld (ix+015h),a		;4d30
	ret			;4d33
orden_EB:		; 0xEB: la primera envolvente: ataque, paso, cuanto baja y la caida final
	pop hl			;4d34
	inc hl			;4d35   ; el byte siguiente
	ld a,(ix+00fh)		;4d36   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4d39
	ld (ix+00fh),a		;4d3b   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4d3e   ; el ataque, nibble alto
	and 0f0h		;4d3f
	rrca			;4d41
	rrca			;4d42
	rrca			;4d43
	rrca			;4d44
	cp 008h		;4d45   ; 8 o mas: subiendo
	jp nc,L_4D4E		;4d47
	set 2,(ix+00fh)		;4d4a   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4D4E:
	res 3,a		;4d4e   ; los 3 bits + 1
	inc a			;4d50
	bit 2,(ix+00fh)		;4d51   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4D5C		;4d55
	set 1,(ix+00fh)		;4d58   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4D5C:
	ld (ix+021h),a		;4d5c
	ld a,(hl)			;4d5f   ; la caida, nibble bajo
	and 00fh		;4d60
	cp 008h		;4d62
	jp c,L_4D6B		;4d64
	set 4,(ix+00fh)		;4d67   ; pone a uno el bit 4 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4D6B:
	res 3,a		;4d6b   ; los 3 bits + 1
	inc a			;4d6d
	ld (ix+022h),a		;4d6e
	inc hl			;4d71
	ld a,(hl)			;4d72   ; el sosten y el final
	and 0f0h		;4d73
	rrca			;4d75
	rrca			;4d76
	rrca			;4d77
	rrca			;4d78
	ld (ix+023h),a		;4d79
	ld a,(hl)			;4d7c
	and 00fh		;4d7d
	ld (ix+024h),a		;4d7f
	set 0,(ix+00fh)		;4d82   ; pone a uno el bit 0 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4d86
orden_EC:		; 0xEC: sin envolvente
	pop hl			;4d87
	ld a,(ix+00fh)		;4d88   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4d8b
	ld (ix+00fh),a		;4d8d   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4d90
orden_ED:		; 0xED: el volumen de arranque (cifra baja) y cuanto baja (alta, IX+35)
	pop hl			;4d91
	inc hl			;4d92
	ld a,(hl)			;4d93
	and 0f0h		;4d94
	rrca			;4d96
	rrca			;4d97
	rrca			;4d98
	rrca			;4d99
	jp z,L_4DAB		;4d9a
	ld (ix+035h),a		;4d9d   ; con el, el bit 0 de ix+0x30
	ld a,(hl)			;4da0   ; el bajo: ix+0x25
	and 00fh		;4da1
	ld (ix+025h),a		;4da3
	set 0,(ix+030h)		;4da6   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ret			;4daa
L_4DAB:
	res 0,(ix+030h)		;4dab   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld a,(hl)			;4daf
	ld (ix+025h),a		;4db0
	ret			;4db3
orden_EE:		; 0xEE: lo que se suma al periodo
	pop hl			;4db4
	inc hl			;4db5   ; el tempo
	ld a,(hl)			;4db6   ; el ajuste
	ld (ix+026h),a		;4db7
	set 1,(ix+00eh)		;4dba   ; pone a uno el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4dbe
orden_EF:		; 0xEF: sin sumar
	pop hl			;4dbf
	res 1,(ix+00eh)		;4dc0   ; pone a cero el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4dc4
orden_F0:		; 0xF0: sin vibrato
	pop hl			;4dc5
	ld a,(ix+00eh)		;4dc6   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	and 0e2h		;4dc9
	ld (ix+00eh),a		;4dcb   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4dce
orden_F1:		; 0xF1: el vibrato: el paso (cifra alta) y cuanto mueve (baja)
	pop hl			;4dcf
	inc hl			;4dd0
	ld a,(ix+00eh)		;4dd1   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 014h		;4dd4
	ld (ix+00eh),a		;4dd6   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4dd9   ; la amplitud, nibble bajo
	and 00fh		;4dda
	ld (ix+01ch),a		;4ddc
	ld a,(hl)			;4ddf   ; la velocidad, nibble alto
	and 0f0h		;4de0
	rrca			;4de2
	rrca			;4de3
	rrca			;4de4
	rrca			;4de5
	ld (ix+01bh),a		;4de6
	ret			;4de9
orden_F2:		; 0xF2: la espera del vibrato
	pop hl			;4dea
	inc hl			;4deb
	ld a,(hl)			;4dec   ; el retardo
	ld (ix+01ah),a		;4ded
	ld a,(ix+00eh)		;4df0   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 00ch		;4df3
	ld (ix+00eh),a		;4df5   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4df8
orden_F3:		; 0xF3: IX+0E bit 3 a cero
	pop hl			;4df9
	res 3,(ix+00eh)		;4dfa   ; pone a cero el bit 3 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4dfe
orden_F4:		; 0xF4: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4dff
	ret			;4e00
orden_F5:		; 0xF5: nada (pop hl / ret); en Nemesis 3 es el volumen y el periodo alto en una cifra cada uno (IX+0E bit 5)
	pop hl			;4e01
	ret			;4e02
orden_F6:		; 0xF6: nada (pop hl / ret); en Nemesis 3 quita lo de la 0xF5 (IX+0E bits 5 y 6)
	pop hl			;4e03
	ret			;4e04
orden_F7:		; 0xF7: nada (pop hl / ret); en Nemesis 3 resta IX+2F al volumen
	pop hl			;4e05
	ret			;4e06
orden_F8:		; 0xF8: la forma de onda del SCC (tabla 0x5476); con el bit 7, la onda que cambia y su velocidad
	pop hl			;4e07
	inc hl			;4e08
	ld a,(hl)			;4e09
	bit 7,a		;4e0a
	jr nz,L_4E31		;4e0c
	set 7,(ix+00fh)		;4e0e   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 7,(ix+00dh)		;4e12   ; pone a cero el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 6,(ix+00dh)		;4e16   ; pone a cero el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4e1a   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
L_4E1E:
	ld de,05476h		;4e1e   ; la entrada A de la tabla de 0x5476 (2 bytes)
	add a,a			;4e21   ; 2 bytes por forma
	add a,e			;4e22
	ld e,a			;4e23
	jr nc,L_4E27		;4e24
	inc d			;4e26
L_4E27:
	ld a,(de)			;4e27   ; la direccion de la forma de onda
	ld (ix+027h),a		;4e28
	inc de			;4e2b
	ld a,(de)			;4e2c
	ld (ix+028h),a		;4e2d   ; guarda la forma de onda del SCC (alta)
	ret			;4e30
L_4E31:
	set 7,(ix+00fh)		;4e31   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	set 6,(ix+00dh)		;4e35   ; pone a uno el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 7,(ix+00dh)		;4e39   ; pone a uno el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4e3d   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ld a,(hl)			;4e41
	and 07fh		;4e42
	call L_4E1E		;4e44   ; la entrada A de la tabla de 0x5476 (2 bytes)
	inc hl			;4e47
	ld a,(hl)			;4e48
	bit 7,a		;4e49
	jr nz,L_4E53		;4e4b
	res 4,(ix+00dh)		;4e4d   ; pone a cero el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4E57		;4e51
L_4E53:
	set 4,(ix+00dh)		;4e53   ; pone a uno el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4E57:
	bit 6,a		;4e57   ; el bit 6: el bit 5 de ix+0x0D
	jr nz,L_4E61		;4e59
	res 5,(ix+00dh)		;4e5b   ; pone a cero el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4E65		;4e5f
L_4E61:
	set 5,(ix+00dh)		;4e61   ; pone a uno el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4E65:
	and 03fh		;4e65
	ld (ix+032h),a		;4e67
	ret			;4e6a
orden_F9:		; 0xF9: salta y guarda la vuelta (IX+7/8)
	pop hl			;4e6b
	call L_4E8A		;4e6c   ; salta_partitura: HL = la direccion de detras - 1
	ld (ix+007h),e		;4e6f
	ld (ix+008h),d		;4e72
	ret			;4e75
orden_FA:		; 0xFA: vuelve alli
	pop hl			;4e76
	ld l,(ix+007h)		;4e77
	ld h,(ix+008h)		;4e7a
	ret			;4e7d
orden_FB:		; 0xFB: repite: las veces y la direccion (cuenta en IX+5)
	pop hl			;4e7e
	inc hl			;4e7f   ; el byte siguiente: cuantas vueltas
	ld a,(ix+005h)		;4e80
	inc a			;4e83   ; una vuelta mas
	cp (hl)			;4e84
	jr z,L_4E91		;4e85   ; ya estan todas: sigue
	ld (ix+005h),a		;4e87
L_4E8A:
	inc hl			;4e8a   ; la direccion de la vuelta (2 bytes)...
	ld e,(hl)			;4e8b
	inc hl			;4e8c
	ld d,(hl)			;4e8d
	ex de,hl			;4e8e   ; ...a HL, uno antes (se suma al leer)
	dec hl			;4e8f
	ret			;4e90
L_4E91:
	inc hl			;4e91
	inc hl			;4e92
	ld (ix+005h),000h		;4e93
	ret			;4e97
orden_FC:		; 0xFC: otro bucle (cuenta en IX+6)
	pop hl			;4e98
	inc hl			;4e99
	ld a,(ix+006h)		;4e9a
	inc a			;4e9d   ; una vuelta mas
	cp (hl)			;4e9e
	jr z,L_4EA6		;4e9f   ; ya estan todas: sigue detras
	ld (ix+006h),a		;4ea1
	jr L_4E8A		;4ea4
L_4EA6:
	inc hl			;4ea6   ; sigue detras de la direccion
	inc hl			;4ea7
	ld (ix+006h),000h		;4ea8
	ret			;4eac
orden_FD:		; 0xFD: salta
	pop hl			;4ead
	jr L_4E8A		;4eae
orden_FE:		; 0xFE: el modo del canal; al pasar al 1 guarda IX+0E/0F y al salir los devuelve
	pop hl			;4eb0
	inc hl			;4eb1   ; el byte siguiente: la clase
	ld b,(ix+009h)		;4eb2
	ld a,(hl)			;4eb5
	ld (ix+009h),a		;4eb6
	cp 001h		;4eb9   ; a la clase 1: se guardan las banderas
	ld a,b			;4ebb
	jp z,L_4ED6		;4ebc
	cp 001h		;4ebf   ; de la clase 1: se devuelven
	ret nz			;4ec1
	ld a,(ix+00eh)		;4ec2   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+02ah),a		;4ec5
	ld a,(ix+00fh)		;4ec8   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld (ix+02bh),a		;4ecb
	xor a			;4ece   ; los efectos a 0
	ld (ix+00eh),a		;4ecf   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+00fh),a		;4ed2   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4ed5
L_4ED6:
	cp 001h		;4ed6
	ret z			;4ed8
	ld a,(ix+02ah)		;4ed9
	ld (ix+00eh),a		;4edc   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(ix+02bh)		;4edf
	ld (ix+00fh),a		;4ee2   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4ee5
L_4EE6:
	and 00fh		;4ee6   ; el numero de la orden
	push hl			;4ee8
	ld hl,04ef6h		;4ee9   ; su manejador
	add a,a			;4eec   ; x 2: su palabra
	ld e,a			;4eed
	ld d,000h		;4eee
	add hl,de			;4ef0
	ld e,(hl)			;4ef1
	inc hl			;4ef2
	ld d,(hl)			;4ef3
	ex de,hl			;4ef4   ; HL = el destino
	jp (hl)			;4ef5   ; la orden

; ----------------------------------------------------------------------
; DATOS tabla_ordenes_D0: las ordenes 0xD0-0xDF (16): la rutina de cada una,
;   que 0x4EE6 toma con (orden and 0x0F) x 2
;   0x4ef6..0x4f16  (32 bytes)
DATA_tabla_ordenes_D0:
	defw 04f16h,04f16h,04f16h,04f16h,04f16h,04f16h,04f21h,04f3ch	; 4ef6
	defw 04f53h,04f5dh,04f5fh,04f61h,04f68h,04f6eh,05051h,05051h	; 4f06

; ======================================================================
; CODIGO 0x4f16..0x5124  (526 bytes)
; ======================================================================


orden_D0_D5:		; 0xD0-0xD5: la octava (y su copia en IX+29)
	pop hl			;4f16
	ld a,(hl)			;4f17   ; el nibble bajo de la orden: la octava
	and 00fh		;4f18
	ld (ix+016h),a		;4f1a
	ld (ix+029h),a		;4f1d   ; guarda la octava, para elegir el guion de bateria
	ret			;4f20
orden_D6:		; 0xD6: el deslizamiento: IX+39 el paso, IX+3A los cuadros
	pop hl			;4f21
	ld a,(ix+03ch)		;4f22   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 050h		;4f25
	ld (ix+03ch),a		;4f27   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	res 7,(ix+03ch)		;4f2a   ; pone a cero el bit 7 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;4f2e
	ld a,(hl)			;4f2f
	ld (ix+039h),a		;4f30
	inc hl			;4f33
	ld a,(hl)			;4f34
	ld (ix+03ah),a		;4f35   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;4f38   ; guarda los cuadros del deslizamiento
	ret			;4f3b
orden_D7:		; 0xD7: lo mismo hacia el otro lado (IX+3C bit 7)
	pop hl			;4f3c   ; HL en la orden
	ld a,(ix+03ch)		;4f3d   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 0d0h		;4f40
	ld (ix+03ch),a		;4f42   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;4f45   ; el paso del deslizamiento
	ld a,(hl)			;4f46
	ld (ix+039h),a		;4f47
	inc hl			;4f4a
	ld a,(hl)			;4f4b   ; cuantos pasos
	ld (ix+03ah),a		;4f4c   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;4f4f   ; guarda los cuadros del deslizamiento
	ret			;4f52
orden_D8:		; 0xD8: sin deslizamiento
	pop hl			;4f53
	ld a,(ix+03ch)		;4f54   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	and 00fh		;4f57   ; sin las banderas de deslizamiento
	ld (ix+03ch),a		;4f59   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ret			;4f5c
orden_D9:		; 0xD9: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4f5d
	ret			;4f5e
orden_DA:		; 0xDA: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4f5f
	ret			;4f60
orden_DB:		; 0xDB: el volumen minimo
	pop hl			;4f61
	inc hl			;4f62
	ld a,(hl)			;4f63   ; el volumen minimo
	ld (ix+034h),a		;4f64
	ret			;4f67
orden_DC:		; 0xDC: sin volumen minimo
	pop hl			;4f68
	xor a			;4f69
	ld (ix+034h),a		;4f6a
	ret			;4f6d
orden_DD:		; 0xDD: la segunda envolvente: ataque y paso de la cifra alta y baja; las bajadas del byte siguiente, en dieciseisavos (divididas por IX+22)
	pop hl			;4f6e
	inc hl			;4f6f   ; el byte siguiente
	ld a,(ix+00fh)		;4f70   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4f73
	ld (ix+00fh),a		;4f75   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4f78   ; el ataque
	and 0f0h		;4f79
	rrca			;4f7b
	rrca			;4f7c
	rrca			;4f7d
	rrca			;4f7e
	cp 008h		;4f7f   ; 8 o mas: subiendo
	jp nc,L_4F88		;4f81
	set 2,(ix+00fh)		;4f84   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4F88:
	res 3,a		;4f88   ; los 3 bits + 1
	inc a			;4f8a
	bit 2,(ix+00fh)		;4f8b   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4F96		;4f8f
	set 1,(ix+00fh)		;4f92   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4F96:
	ld (ix+021h),a		;4f96
	ld a,(hl)			;4f99   ; la caida
	and 00fh		;4f9a
	ld (ix+022h),a		;4f9c
	inc hl			;4f9f
	ld a,(hl)			;4fa0   ; el sosten y el final
	and 0f0h		;4fa1
	rrca			;4fa3
	rrca			;4fa4
	rrca			;4fa5
	rrca			;4fa6
	ld (ix+023h),a		;4fa7
	ld a,(hl)			;4faa
	and 00fh		;4fab
	ld (ix+024h),a		;4fad
	ld b,a			;4fb0
	ld a,(ix+023h)		;4fb1
	sub b			;4fb4   ; lo que baja entre el sosten y el final
	ld (ix+038h),a		;4fb5
	ld e,000h		;4fb8   ; D:E = el sosten / la caida, con fraccion
	ld d,000h		;4fba
	ld b,(ix+022h)		;4fbc
	ld a,(ix+023h)		;4fbf
L_4FC2:
	sub b			;4fc2   ; la parte entera
	jr c,L_4FCE		;4fc3
	inc d			;4fc5
	ld (ix+023h),a		;4fc6
	or a			;4fc9
	jr z,L_4FEB		;4fca
	jr L_4FC2		;4fcc
L_4FCE:
	ld a,b			;4fce   ; la fraccion, de 16 en 16
	ld b,(ix+023h)		;4fcf
	sub b			;4fd2
	rlca			;4fd3
	rlca			;4fd4
	rlca			;4fd5
	rlca			;4fd6
	and 0f0h		;4fd7
	ld (ix+023h),a		;4fd9
	ld b,(ix+022h)		;4fdc
divide_bajada_1:		; orden 0xDD: E = cuantas veces cabe B (IX+22) en A, restando; lo que queda, en IX+23
	sub b			;4fdf   ; resta una vez
	jr c,L_4FEB		;4fe0   ; no cabe: acabado
	inc e			;4fe2   ; una mas
	ld (ix+023h),a		;4fe3   ; lo que queda, en IX+23
	or a			;4fe6   ; exacto?
	jr z,L_4FEB		;4fe7   ; si: acabado
	jr divide_bajada_1		;4fe9   ; otra vuelta
L_4FEB:
	ld a,e			;4feb   ; la fraccion (complemento)
	or a			;4fec
	jr z,L_4FF2		;4fed
	cpl			;4fef
	and 00fh		;4ff0
L_4FF2:
	ld (ix+023h),a		;4ff2
	ld a,d			;4ff5   ; la parte entera en el nibble alto
	rlca			;4ff6
	rlca			;4ff7
	rlca			;4ff8
	rlca			;4ff9
	and 0f0h		;4ffa
	or (ix+023h)		;4ffc
	ld (ix+023h),a		;4fff
	ld e,000h		;5002   ; lo mismo con el final
	ld d,000h		;5004
	ld b,(ix+022h)		;5006
	ld a,(ix+024h)		;5009
L_500C:
	sub b			;500c   ; la parte entera
	jr c,L_5018		;500d
	inc d			;500f
	ld (ix+024h),a		;5010
	or a			;5013
	jr z,L_5035		;5014
	jr L_500C		;5016
L_5018:
	ld a,b			;5018   ; la fraccion
	ld b,(ix+024h)		;5019
	sub b			;501c
	rlca			;501d
	rlca			;501e
	rlca			;501f
	rlca			;5020
	and 0f0h		;5021
	ld (ix+024h),a		;5023
	ld b,(ix+022h)		;5026
divide_bajada_2:		; lo mismo con la segunda bajada: E veces, lo que queda en IX+24
	sub b			;5029   ; resta una vez
	jr c,L_5035		;502a   ; no cabe: acabado
	inc e			;502c   ; una mas
	ld (ix+024h),a		;502d   ; lo que queda, en IX+24
	or a			;5030   ; exacto?
	jr z,L_5035		;5031   ; si: acabado
	jr divide_bajada_2		;5033   ; otra vuelta
L_5035:
	ld a,e			;5035   ; la fraccion (complemento)
	or a			;5036
	jr z,L_503C		;5037
	cpl			;5039
	and 00fh		;503a
L_503C:
	ld (ix+024h),a		;503c
	ld a,d			;503f   ; la parte entera en el nibble alto
	rlca			;5040
	rlca			;5041
	rlca			;5042
	rlca			;5043
	and 0f0h		;5044
	or (ix+024h)		;5046
	ld (ix+024h),a		;5049
	set 6,(ix+00fh)		;504c   ; pone a uno el bit 6 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;5050
orden_DE_DF:		; 0xDE, 0xDF: nada (pop hl / ret); en Nemesis 3 la 0xDE tampoco, pero la 0xDF si hace algo
	pop hl			;5051
	ret			;5052
L_5053:
	call registros_scc		;5053   ; registros_scc: los periodos que cambian, los volumenes, los canales y las ondas nuevas al SCC
	ret			;5056

; ----------------------------------------------------------------------
; -----  La salida al PSG de los canales 1-3: en esta imagen SI se llama (cada cuadro, antes de la del SCC)  -----
; ----------------------------------------------------------------------
salida_psg_sin_llamar:		; los tres canales del PSG por WRTPSG (periodos y volumenes, el ruido, la envolvente y el mezclador): nadie la llama
	call psg_tres_canales		;5057   ; periodos y volumenes
	call psg_ruido		;505a   ; el ruido
	call psg_envolvente		;505d   ; la envolvente
	call psg_mezclador		;5060   ; el mezclador
	ret			;5063
psg_tres_canales:		; los registros 0-5 y 8-10 desde +0x0A, +0x0B y +0x0C de cada canal
	ld b,000h		;5064   ; registro 0...
	ld c,008h		;5066   ; ...y el volumen en el 8
	ld hl,0d00ah		;5068   ; el canal 1
	call psg_un_canal		;506b   ; el periodo bajo
	ld hl,0d04ah		;506e   ; el 2
	call psg_un_canal		;5071   ; el periodo bajo
	ld hl,0d08ah		;5074   ; el 3
	call psg_un_canal		;5077   ; el periodo bajo
	ret			;507a
psg_un_canal:		; el periodo (registros B y B+1) y el volumen (registro C); el volumen no va si +0x0D bit 3 (envolvente ya puesta), y con el bit 2 lo marca
	ld e,(hl)			;507b   ; periodo bajo
	ld a,b			;507c
	call 00093h		;507d   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;5080
	inc b			;5081
	ld e,(hl)			;5082   ; periodo alto
	ld a,b			;5083
	call 00093h		;5084   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;5087
	ld e,(hl)			;5088   ; el volumen
	ld a,c			;5089
	inc b			;508a
	inc c			;508b
	inc hl			;508c
	bit 3,(hl)		;508d   ; con la envolvente ya puesta, nada
	ret nz			;508f   ; ...no se escribe
	call 00093h		;5090   ; BIOS WRTPSG - Writes data to PSG-register | el volumen
	bit 2,(hl)		;5093   ; con envolvente...
	ret z			;5095
	set 3,(hl)		;5096   ; ...queda puesta
	ret			;5098
psg_ruido:		; el periodo del ruido al registro 6: 0xD29A (0xD29C bit 0) o 0xD29B (bit 2)
	ld hl,0d29ch		;5099   ; que hay que mandar
	bit 0,(hl)		;509c   ; el de 0xD29A?
	jr z,L_50AE		;509e
	res 0,(hl)		;50a0   ; atendido; pasa al bit 1
	set 1,(hl)		;50a2
	ld a,(0d29ah)		;50a4   ; 0xD29A
	ld e,a			;50a7
	ld a,006h		;50a8   ; registro 6
	call 00093h		;50aa   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;50ad
L_50AE:
	bit 1,(hl)		;50ae   ; con el bit 1 puesto, el otro no
	ret nz			;50b0
	bit 2,(hl)		;50b1   ; el de 0xD29B?
	ret z			;50b3
	res 2,(hl)		;50b4   ; ...pasa al 3...
	set 3,(hl)		;50b6
	ld a,(0d29bh)		;50b8   ; 0xD29B
	ld e,a			;50bb
	ld a,006h		;50bc   ; registro 6
	call 00093h		;50be   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;50c1
psg_envolvente:		; registros 11 (0xD29E, bit 7 de 0xD29C), 12 (0xD29F, bit 6) y 13 (0xD29D, bit 5)
	ld hl,0d29ch		;50c2   ; la envolvente del PSG: bit 7?
	bit 7,(hl)		;50c5   ; el bajo?
	ret z			;50c7
	res 7,(hl)		;50c8
	ld a,(0d29eh)		;50ca   ; el periodo bajo (0xD29E)...
	ld e,a			;50cd
	ld a,00bh		;50ce   ; registro 11
	call 00093h		;50d0   ; BIOS WRTPSG - Writes data to PSG-register
	bit 6,(hl)		;50d3   ; el alto?
	ret z			;50d5
	res 6,(hl)		;50d6
	ld a,(0d29fh)		;50d8   ; ...el alto (0xD29F) al 12
	ld e,a			;50db
	ld a,00ch		;50dc   ; registro 12
	call 00093h		;50de   ; BIOS WRTPSG - Writes data to PSG-register
	bit 5,(hl)		;50e1   ; la forma?
	ret z			;50e3
	res 5,(hl)		;50e4
	ld a,(0d29dh)		;50e6   ; ...la forma (0xD29D) al 13
	ld e,a			;50e9
	ld a,00dh		;50ea   ; registro 13
	call 00093h		;50ec   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;50ef
psg_mezclador:		; el registro 7 con la clase de cada canal (+0x0D bits 0-1) por las tablas de 0x5124; copia en 0xD298
	ld hl,0d00dh		;50f0   ; la clase del canal 1
	ld a,(hl)			;50f3
	ld hl,05124h		;50f4   ; su tabla
	call suma_clase		;50f7
	ld b,(hl)			;50fa   ; B
	ld hl,0d04dh		;50fb   ; la del 2
	ld a,(hl)			;50fe
	ld hl,05128h		;50ff
	call suma_clase		;5102
	ld c,(hl)			;5105   ; C
	ld hl,0d08dh		;5106   ; la del 3
	ld a,(hl)			;5109
	ld hl,0512ch		;510a
	call suma_clase		;510d
	ld a,(hl)			;5110   ; los tres juntos
	or b			;5111   ; todos juntos
	or c			;5112
	ld e,a			;5113   ; en E
	ld (0d298h),a		;5114   ; la copia
	ld a,007h		;5117   ; registro 7
	call 00093h		;5119   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;511c
suma_clase:		; HL + (A and 3)
	and 003h		;511d   ; IX+0D & 3...
	ld e,a			;511f
	ld d,000h		;5120
	add hl,de			;5122   ; ...en la tabla HL
	ret			;5123

; ----------------------------------------------------------------------
; DATOS mezclador_por_clase: el registro 7 por clase (un bit a 1 apaga: 0
;   nada, 1 solo ruido, 2 solo tono, 3 los dos; el bit 7, el puerto B de
;   salida), 4 bytes por canal: 0x89 0x81 0x88 0x80 / 0x92 0x82 0x90 0x80 /
;   0xA4 0x84 0xA0 0x80
;   0x5124..0x5130  (12 bytes)
DATA_mezclador_por_clase:
	defb 089h,081h,088h,080h	; 5124
	defb 092h,082h,090h,080h	; 5128
	defb 0a4h,084h,0a0h,080h	; 512c

; ======================================================================
; CODIGO 0x5130..0x5476  (838 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La salida al SCC: copia de sus 16 registros (0xD2A2-0xD2B1) y, de cada uno, una marca de si cambio (0xD2A0-0xD2A1)  -----
; -----  La salida al SCC: copia de sus registros y, de cada uno, una marca de si cambio  -----
; ----------------------------------------------------------------------
registros_scc:		; al SCC: marca los periodos y volumenes que cambian, los canales que suenan, los registros marcados y las ondas nuevas
	call marca_cambios		;5130   ; los periodos y volumenes que cambian
	call canales_que_suenan		;5133   ; los canales que suenan (0xB8AF)
	call escribe_marcados		;5136   ; los registros marcados, al SCC
	call ondas_nuevas		;5139   ; las ondas nuevas
	ret			;513c
marca_cambios:		; de cada canal del SCC (0xD0C0, 0xD100, 0xD140, 0xD180, 0xD1C0) el periodo (+0x0A, +0x0B) y el volumen (+0x0C) contra la copia: si cambia, copia nueva y su marca (0xD2A0 bits 0-7 y 0xD2A1 bits 0-1 los periodos; 0xD2A1 bits 2-6 los volumenes)
	ld ix,0d2a0h		;513d   ; las marcas
	ld bc,0d2ach		;5141   ; las copias de los volumenes
	ld de,0d2a2h		;5144   ; las copias de los periodos
	ld hl,0d0cah		;5147   ; el canal 1 del SCC (0xD0C0): su periodo, bajo
	ld a,(de)			;514a   ; la copia
	res 0,(ix+000h)		;514b   ; sin marca...
	cp (hl)			;514f   ; igual?
	jr z,L_5158		;5150
	set 0,(ix+000h)		;5152   ; no: la marca...
	ld a,(hl)			;5156   ; ...y la copia nueva
	ld (de),a			;5157
L_5158:
	inc de			;5158   ; el periodo, alto
	inc hl			;5159
	ld a,(de)			;515a
	res 1,(ix+000h)		;515b   ; sin marca
	cp (hl)			;515f   ; igual?
	jr z,L_5168		;5160
	set 1,(ix+000h)		;5162   ; no: marca y copia
	ld a,(hl)			;5166
	ld (de),a			;5167
L_5168:
	inc de			;5168   ; el volumen
	inc hl			;5169
	res 2,(ix+001h)		;516a   ; sin marca (0xD2A1 bit 2)
	ld a,(bc)			;516e   ; la copia del volumen: igual?
	cp (hl)			;516f
	jr z,L_5178		;5170
	set 2,(ix+001h)		;5172   ; no: marca y copia
	ld a,(hl)			;5176
	ld (bc),a			;5177
L_5178:
	inc bc			;5178   ; el canal 2 (0xD100): igual, con los bits 2-3 y el 3 de 0xD2A1
	ld hl,0d10ah		;5179
	ld a,(de)			;517c
	res 2,(ix+000h)		;517d   ; igual?
	cp (hl)			;5181
	jr z,L_518A		;5182
	set 2,(ix+000h)		;5184   ; no: marca y copia
	ld a,(hl)			;5188
	ld (de),a			;5189
L_518A:
	inc de			;518a   ; el siguiente
	inc hl			;518b
	ld a,(de)			;518c   ; el periodo alto del canal 5: distinto de la copia?
	res 3,(ix+000h)		;518d   ; igual?
	cp (hl)			;5191
	jr z,L_519A		;5192
	set 3,(ix+000h)		;5194   ; si: la marca (0xD2A0 bit 3)...
	ld a,(hl)			;5198   ; ...y la copia nueva
	ld (de),a			;5199
L_519A:
	inc de			;519a   ; el siguiente
	inc hl			;519b
	res 3,(ix+001h)		;519c   ; el volumen: 0xD2A1 bit 3
	ld a,(bc)			;51a0   ; distinto?
	cp (hl)			;51a1
	jr z,L_51AA		;51a2
	set 3,(ix+001h)		;51a4   ; no: marca y copia
	ld a,(hl)			;51a8   ; la copia nueva
	ld (bc),a			;51a9
L_51AA:
	inc bc			;51aa   ; el canal 3 (0xD140): bits 4-5 y el 4 de 0xD2A1
	ld hl,0d14ah		;51ab
	ld a,(de)			;51ae
	res 4,(ix+000h)		;51af   ; igual?
	cp (hl)			;51b3
	jr z,L_51BC		;51b4
	set 4,(ix+000h)		;51b6   ; no: marca y copia
	ld a,(hl)			;51ba
	ld (de),a			;51bb
L_51BC:
	inc de			;51bc
	inc hl			;51bd
	ld a,(de)			;51be   ; el periodo alto del canal 6: distinto?
	res 5,(ix+000h)		;51bf
	cp (hl)			;51c3
	jr z,L_51CC		;51c4
	set 5,(ix+000h)		;51c6   ; la marca (0xD2A0 bit 5)...
	ld a,(hl)			;51ca   ; ...y la copia nueva
	ld (de),a			;51cb
L_51CC:
	inc de			;51cc
	inc hl			;51cd
	res 4,(ix+001h)		;51ce   ; el volumen: 0xD2A1 bit 4
	ld a,(bc)			;51d2   ; distinto?
	cp (hl)			;51d3
	jr z,L_51DC		;51d4
	set 4,(ix+001h)		;51d6
	ld a,(hl)			;51da   ; la copia nueva
	ld (bc),a			;51db
L_51DC:
	inc bc			;51dc   ; el canal 4 (0xD180): bits 6-7 y el 5 de 0xD2A1
	ld hl,0d18ah		;51dd
	ld a,(de)			;51e0
	res 6,(ix+000h)		;51e1   ; igual?
	cp (hl)			;51e5
	jr z,L_51EE		;51e6
	set 6,(ix+000h)		;51e8   ; no: marca y copia
	ld a,(hl)			;51ec
	ld (de),a			;51ed
L_51EE:
	inc de			;51ee
	inc hl			;51ef
	ld a,(de)			;51f0   ; el periodo alto del canal 7: distinto?
	res 7,(ix+000h)		;51f1
	cp (hl)			;51f5
	jr z,L_51FE		;51f6
	set 7,(ix+000h)		;51f8   ; la marca (0xD2A0 bit 7)...
	ld a,(hl)			;51fc   ; ...y la copia nueva
	ld (de),a			;51fd
L_51FE:
	inc de			;51fe
	inc hl			;51ff
	res 5,(ix+001h)		;5200   ; el volumen: 0xD2A1 bit 5
	ld a,(bc)			;5204   ; distinto?
	cp (hl)			;5205
	jr z,L_520E		;5206
	set 5,(ix+001h)		;5208
	ld a,(hl)			;520c   ; la copia nueva
	ld (bc),a			;520d
L_520E:
	inc bc			;520e   ; el canal 5 (0xD1C0): 0xD2A1 bits 0-1 y el 6
	ld hl,0d1cah		;520f
	ld a,(de)			;5212
	res 0,(ix+001h)		;5213   ; igual?
	cp (hl)			;5217
	jr z,L_5220		;5218
	set 0,(ix+001h)		;521a   ; no: marca y copia
	ld a,(hl)			;521e
	ld (de),a			;521f
L_5220:
	inc de			;5220
	inc hl			;5221
	ld a,(de)			;5222   ; el periodo alto del canal 8: distinto?
	res 1,(ix+001h)		;5223
	cp (hl)			;5227
	jr z,L_5230		;5228
	set 1,(ix+001h)		;522a   ; la marca (0xD2A1 bit 1)...
	ld a,(hl)			;522e   ; ...y la copia nueva
	ld (de),a			;522f
L_5230:
	inc de			;5230
	inc hl			;5231
	res 6,(ix+001h)		;5232   ; el volumen: 0xD2A1 bit 6
	ld a,(bc)			;5236   ; distinto?
	cp (hl)			;5237
	jr z,L_5240		;5238
	set 6,(ix+001h)		;523a
	ld a,(hl)			;523e   ; la copia nueva
	ld (bc),a			;523f
L_5240:
	inc bc			;5240
	ret			;5241
canales_que_suenan:		; E = un bit por canal del SCC con algo puesto en +0x0D; si no es lo de la copia (0xD2B1), copia nueva y 0xD2A1 bit 7
	ld e,000h		;5242   ; ninguno
	ld hl,0d0cdh		;5244   ; el canal 1 (0xD0CD)
	ld c,001h		;5247   ; su bit
	ld a,(hl)			;5249   ; algo puesto?
	or a			;524a
	jr z,L_524E		;524b
	ld a,c			;524d   ; si: su bit a E
L_524E:
	or e			;524e
	ld e,a			;524f
	ld hl,0d10dh		;5250   ; el 2 (0xD10D)
	sla c		;5253   ; el bit siguiente
	ld a,(hl)			;5255
	or a			;5256
	jr z,L_525A		;5257
	ld a,c			;5259
L_525A:
	or e			;525a
	ld e,a			;525b
	ld hl,0d14dh		;525c   ; el modo del canal 6 (0xD14D)
	sla c		;525f   ; su bit
	ld a,(hl)			;5261
	or a			;5262
	jr z,L_5266		;5263
	ld a,c			;5265
L_5266:
	or e			;5266
	ld e,a			;5267
	ld hl,0d18dh		;5268   ; el del 7 (0xD18D)
	sla c		;526b   ; su bit
	ld a,(hl)			;526d
	or a			;526e
	jr z,L_5272		;526f
	ld a,c			;5271
L_5272:
	or e			;5272
	ld e,a			;5273
	ld hl,0d1cdh		;5274   ; el del 8 (0xD1CD)
	sla c		;5277   ; su bit
	ld a,(hl)			;5279
	or a			;527a
	jr z,L_527E		;527b
	ld a,c			;527d
L_527E:
	or e			;527e
	ld e,a			;527f
	ld hl,0d2b1h		;5280   ; la copia
	ld a,(hl)			;5283
	cp e			;5284   ; igual?
	jr z,L_528E		;5285
	ld (hl),e			;5287   ; no: la nueva...
	ld hl,0d2a1h		;5288   ; ...y su marca (0xD2A1 bit 7)
	set 7,(hl)		;528b
	ret			;528d
L_528E:
	ld hl,0d2a1h		;528e   ; igual: sin marca
	res 7,(hl)		;5291
	ret			;5293
escribe_marcados:		; los 16 registros 0xB8A0-0xB8AF: el que tenga la marca puesta, de la copia al SCC
	ld ix,0d2a0h		;5294   ; las marcas
	ld hl,0d2a2h		;5298   ; las copias
	ld de,0b8a0h		;529b   ; el primer registro: el periodo del canal 1 (0xB8A0)
	bit 0,(ix+000h)		;529e   ; cambio?
	jr z,L_52A7		;52a2
	call escribe_registro		;52a4   ; si: lo escribe
L_52A7:
	inc hl			;52a7   ; el siguiente
	inc de			;52a8
	bit 1,(ix+000h)		;52a9   ; y asi con los 16 (bits de 0xD2A0 y luego 0xD2A1)
	jr z,L_52B2		;52ad
	call escribe_registro		;52af
L_52B2:
	inc hl			;52b2
	inc de			;52b3
	bit 2,(ix+000h)		;52b4
	jr z,L_52BD		;52b8
	call escribe_registro		;52ba
L_52BD:
	inc hl			;52bd
	inc de			;52be
	bit 3,(ix+000h)		;52bf
	jr z,L_52C8		;52c3
	call escribe_registro		;52c5
L_52C8:
	inc hl			;52c8
	inc de			;52c9
	bit 4,(ix+000h)		;52ca
	jr z,L_52D3		;52ce
	call escribe_registro		;52d0
L_52D3:
	inc hl			;52d3
	inc de			;52d4
	bit 5,(ix+000h)		;52d5
	jr z,L_52DE		;52d9
	call escribe_registro		;52db
L_52DE:
	inc hl			;52de
	inc de			;52df
	bit 6,(ix+000h)		;52e0
	jr z,L_52E9		;52e4
	call escribe_registro		;52e6
L_52E9:
	inc hl			;52e9
	inc de			;52ea
	bit 7,(ix+000h)		;52eb
	jr z,L_52F4		;52ef
	call escribe_registro		;52f1
L_52F4:
	inc hl			;52f4
	inc de			;52f5
	bit 0,(ix+001h)		;52f6
	jr z,L_52FF		;52fa
	call escribe_registro		;52fc
L_52FF:
	inc hl			;52ff
	inc de			;5300
	bit 1,(ix+001h)		;5301
	jr z,L_530A		;5305
	call escribe_registro		;5307
L_530A:
	inc hl			;530a
	inc de			;530b
	bit 2,(ix+001h)		;530c
	jr z,L_5315		;5310
	call escribe_registro		;5312
L_5315:
	inc hl			;5315
	inc de			;5316
	bit 3,(ix+001h)		;5317
	jr z,L_5320		;531b
	call escribe_registro		;531d
L_5320:
	inc hl			;5320
	inc de			;5321
	bit 4,(ix+001h)		;5322
	jr z,L_532B		;5326
	call escribe_registro		;5328
L_532B:
	inc hl			;532b
	inc de			;532c
	bit 5,(ix+001h)		;532d
	jr z,L_5336		;5331
	call escribe_registro		;5333
L_5336:
	inc hl			;5336
	inc de			;5337
	bit 6,(ix+001h)		;5338
	jr z,L_5341		;533c
	call escribe_registro		;533e
L_5341:
	inc hl			;5341
	inc de			;5342
	bit 7,(ix+001h)		;5343   ; el ultimo, 0xB8AF (los que suenan)
	ret z			;5347
	call escribe_registro		;5348   ; ...lo escribe
	ret			;534b
escribe_registro:		; (DE) = (HL) en el SCC: 0x80 en 0xB000 abre sus registros en 0xB800 y 3 vuelve a poner el banco 3 de RAM
	ld a,080h		;534c   ; 0x80...
	ld (0b000h),a		;534e   ; ...en el banco de 0xB000: los registros del SCC
	ld a,(hl)			;5351   ; la copia
	ld (de),a			;5352   ; al registro
	ld a,003h		;5353   ; y el banco 3 de RAM otra vez
	ld (0b000h),a		;5355
	ret			;5358
ondas_nuevas:		; canal a canal del SCC: con +0x0F bit 7 (onda nueva) copia la onda de +0x27-+0x28 a sus 32 bytes (0xB800, 0xB820... 0xB880); con +0x0D bit 6 (la que cambia) la marca sigue puesta y se copia saltando +0x31
	ld ix,0d0c0h		;5359   ; el canal 1
	bit 7,(ix+00fh)		;535d   ; onda nueva?
	jr z,L_5388		;5361
	res 7,(ix+00fh)		;5363   ; ya se atiende
	ld e,(ix+027h)		;5367   ; la onda
	ld d,(ix+028h)		;536a
	bit 6,(ix+00dh)		;536d   ; la que cambia?
	jr z,L_5381		;5371
	set 7,(ix+00fh)		;5373   ; si: se volvera a copiar el cuadro siguiente
	ex de,hl			;5377
	ld de,0b800h		;5378   ; la onda del canal 1
	call onda_que_cambia_al_scc		;537b   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
	jp L_5388		;537e
L_5381:
	ex de,hl			;5381   ; no: la onda tal cual
	ld de,0b800h		;5382
	call onda_al_scc		;5385   ; copia entera
L_5388:
	ld ix,0d100h		;5388   ; el canal 2, igual (0xB820)
	bit 7,(ix+00fh)		;538c   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_53B7		;5390
	res 7,(ix+00fh)		;5392   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;5396
	ld d,(ix+028h)		;5399
	bit 6,(ix+00dh)		;539c   ; con la onda que cambia (IX+0D bit 6), saltando IX+31 entre muestras, y otra vez al cuadro siguiente
	jr z,L_53B0		;53a0
	set 7,(ix+00fh)		;53a2   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;53a6
	ld de,0b820h		;53a7
	call onda_que_cambia_al_scc		;53aa   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_53B7		;53ad
L_53B0:
	ex de,hl			;53b0
	ld de,0b820h		;53b1
	call onda_al_scc		;53b4
L_53B7:
	ld ix,0d140h		;53b7   ; el 3 (0xB840)
	bit 7,(ix+00fh)		;53bb   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_53E6		;53bf
	res 7,(ix+00fh)		;53c1   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;53c5
	ld d,(ix+028h)		;53c8
	bit 6,(ix+00dh)		;53cb   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_53DF		;53cf
	set 7,(ix+00fh)		;53d1   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;53d5
	ld de,0b840h		;53d6
	call onda_que_cambia_al_scc		;53d9   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_53E6		;53dc
L_53DF:
	ex de,hl			;53df
	ld de,0b840h		;53e0
	call onda_al_scc		;53e3   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_53E6:
	ld ix,0d180h		;53e6   ; el 4 (0xB860)
	bit 7,(ix+00fh)		;53ea   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_5415		;53ee
	res 7,(ix+00fh)		;53f0   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;53f4
	ld d,(ix+028h)		;53f7
	bit 6,(ix+00dh)		;53fa   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_540E		;53fe
	set 7,(ix+00fh)		;5400   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;5404
	ld de,0b860h		;5405
	call onda_que_cambia_al_scc		;5408   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_5415		;540b
L_540E:
	ex de,hl			;540e
	ld de,0b860h		;540f
	call onda_al_scc		;5412   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_5415:
	ld ix,0d1c0h		;5415   ; el 5 (0xB880: en este modo tiene onda propia)
	bit 7,(ix+00fh)		;5419   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret z			;541d
	res 7,(ix+00fh)		;541e   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;5422
	ld d,(ix+028h)		;5425
	bit 6,(ix+00dh)		;5428   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_5439		;542c
	set 7,(ix+00fh)		;542e   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;5432
	ld de,0b880h		;5433
	jp onda_que_cambia_al_scc		;5436   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
L_5439:
	ex de,hl			;5439
	ld de,0b880h		;543a
onda_al_scc:		; los 32 bytes de HL al SCC en DE, con los canales callados mientras (0xB8AF = 0) y luego los de la copia 0xD2B1
	ld a,080h		;543d   ; 0x80...
	ld (0b000h),a		;543f   ; ...en 0xB000: los registros del SCC
	xor a			;5442   ; ninguno suena...
	ld (0b8afh),a		;5443   ; ...mientras se cambia la onda
	ld b,020h		;5446   ; 32 bytes
L_5448:
	ld a,(hl)			;5448   ; uno
	ld (de),a			;5449
	inc hl			;544a
	inc de			;544b
	djnz L_5448		;544c   ; los 32
	ld hl,0b8afh		;544e   ; los que suenan...
	ld de,0d2b1h		;5451   ; ...los de la copia
	ld a,(de)			;5454
	ld (hl),a			;5455
	ld a,003h		;5456   ; y el banco 3 de RAM
	ld (0b000h),a		;5458
	ret			;545b
onda_que_cambia_al_scc:		; 32 bytes de HL al SCC en DE, sumando +0x31 a L tras cada uno
	ld a,080h		;545c   ; 0x80...
	ld (0b000h),a		;545e   ; ...en 0xB000: los registros del SCC
	ld b,020h		;5461   ; 32 bytes
L_5463:
	ld a,(hl)			;5463   ; uno
	ld (de),a			;5464
	ld a,l			;5465   ; el siguiente: +0x31 mas alla
	add a,(ix+031h)		;5466
	ld l,a			;5469
	jr nc,L_546D		;546a   ; con acarreo
	inc h			;546c
L_546D:
	inc de			;546d
	djnz L_5463		;546e   ; los 32
	ld a,003h		;5470   ; el banco 3 de RAM
	ld (0b000h),a		;5472
	ret			;5475

; ----------------------------------------------------------------------
; DATOS tabla_ondas: 140 punteros a las ondas (orden 0xF8); leidos 18 de 280
;   bytes con todas las piezas y efectos que pide el juego
;   (tools/lee_datos_scc.py)
;   0x5476..0x558e  (280 bytes)
DATA_tabla_ondas:
	defw 05ab6h,05ad6h,05af6h,05b16h,05b36h,05b56h,05b76h,05b96h	; 5476
	defw 05bb6h,05bd6h,05bf6h,05c16h,05c36h,05c56h,05c76h,05c96h	; 5486
	defw 05cb6h,05cd6h,05cf6h,05d16h,05d36h,05d56h,05d76h,05d96h	; 5496
	defw 05db6h,05dd6h,05df6h,05e16h,05e36h,05e56h,05e76h,05e96h	; 54a6
	defw 05eb6h,05ed6h,05ef6h,05f16h,05f36h,05f56h,05f76h,05f96h	; 54b6
	defw 05fb6h,05fd6h,05ff6h,06016h,06036h,06056h,06076h,06096h	; 54c6
	defw 060b6h,060d6h,060f6h,06116h,06116h,06116h,06116h,06116h	; 54d6
	defw 06116h,06116h,06116h,06116h,06116h,06116h,06116h,06116h	; 54e6
	defw 0558eh,055aeh,055ceh,055eeh,0560eh,0562eh,0564eh,0566eh	; 54f6
	defw 0568eh,056aeh,056ceh,056eeh,0570eh,0572eh,0574eh,0576eh	; 5506
	defw 0578eh,057aeh,057ceh,057eeh,0580eh,0582eh,0584eh,0586eh	; 5516
	defw 0588eh,058aeh,058ceh,058eeh,0590eh,0592eh,0594eh,0596eh	; 5526
	defw 0598eh,059aeh,059ceh,059eeh,05a0eh,05a2eh,0558eh,055aeh	; 5536
	defw 055ceh,055eeh,0560eh,0562eh,0564eh,0566eh,0568eh,056aeh	; 5546
	defw 056ceh,056eeh,0570eh,0572eh,0574eh,0576eh,0578eh,057aeh	; 5556
	defw 057ceh,057eeh,0580eh,0582eh,0584eh,0586eh,0588eh,058aeh	; 5566
	defw 058ceh,058eeh,0590eh,0592eh,0594eh,0596eh,0598eh,059aeh	; 5576
	defw 059ceh,059eeh,05a0eh,05a2eh	; 5586

; ----------------------------------------------------------------------
; DATOS ondas: las formas de onda del SCC: 32 muestras desde cada puntero (los
;   punteros van de 32 en 32 y alguno se solapa); leidos 613 de 2984 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x558e..0x6136  (2984 bytes)
DATA_ondas:
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,080h	; 558e  ..pp``@ ........
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,000h	; 559e  ..pp``@ ........
	defb 080h,07fh,080h,070h,080h,060h,080h,050h,080h,040h,080h,030h,080h,020h,080h,010h	; 55ae  ...p.`.P.@.0. ..
	defb 080h,000h,080h,0f0h,080h,0e0h,080h,0d0h,080h,0c0h,080h,0b0h,080h,0a0h,080h,090h	; 55be  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 55ce  ................
	defb 080h,07fh,080h,060h,080h,040h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 55de  ...`.@..........
	defb 000h,080h,020h,080h,040h,080h,060h,080h,07fh,080h,060h,080h,040h,080h,020h,080h	; 55ee  .. .@.`...`.@. .
	defb 000h,080h,0e0h,080h,0c0h,080h,0a0h,080h,0a0h,080h,0c0h,080h,0e0h,080h,000h,080h	; 55fe  ................
	defb 080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; 560e  ................
	defb 090h,060h,090h,040h,080h,020h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h,080h,080h	; 561e  .`.@. ..........
	defb 000h,07fh,000h,080h,020h,0d0h,080h,0b0h,080h,088h,0a0h,0e0h,020h,048h,060h,070h	; 562e  .... ....... H`p
	defb 07fh,070h,060h,048h,020h,0e0h,0a0h,088h,080h,0b0h,080h,0d0h,020h,080h,000h,07fh	; 563e  .p`H ....... ...
	defb 000h,07fh,07ah,072h,06ah,060h,052h,042h,030h,010h,0f0h,0c0h,0a8h,098h,08ah,084h	; 564e  ..zrj`RB0.......
	defb 080h,07fh,000h,080h,060h,000h,080h,030h,0e0h,080h,000h,0c0h,080h,0d0h,0b0h,080h	; 565e  ....`..0........
	defb 080h,000h,07fh,07dh,07ah,077h,075h,072h,070h,000h,080h,082h,085h,087h,08ah,08ch	; 566e  ...}zwurp.......
	defb 090h,050h,090h,0a0h,090h,0c0h,000h,030h,060h,070h,07fh,050h,020h,0f0h,0c0h,090h	; 567e  .P.....0`p.P ...
	defb 080h,080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 568e  ................
	defb 070h,080h,050h,080h,028h,080h,008h,080h,0e8h,080h,0c8h,080h,0a8h,080h,088h,080h	; 569e  p.P.(...........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,080h,080h,080h,080h,080h,080h,080h	; 56ae  ................
	defb 080h,090h,080h,0b8h,080h,0e0h,080h,008h,080h,008h,080h,0e0h,080h,0b8h,080h,090h	; 56be  ................
	defb 080h,098h,0b8h,0e0h,020h,050h,068h,07fh,068h,050h,020h,0f0h,0d0h,0b8h,0a8h,090h	; 56ce  .... Ph.hP .....
	defb 090h,0b8h,080h,000h,080h,040h,080h,07fh,080h,040h,080h,000h,080h,0c0h,090h,090h	; 56de  .....@...@......
	defb 080h,000h,07fh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,088h	; 56ee  ................
	defb 0a0h,0b8h,0e0h,010h,030h,044h,05ah,06ah,078h,07fh,080h,080h,080h,080h,080h,080h	; 56fe  ....0DZjx.......
	defb 080h,080h,080h,080h,07fh,080h,090h,0c0h,0e8h,010h,030h,010h,0e8h,0c0h,090h,080h	; 570e  ..........0.....
	defb 07fh,080h,07fh,080h,07fh,080h,040h,080h,010h,080h,0d0h,080h,0a0h,080h,080h,080h	; 571e  ......@.........
	defb 080h,07fh,080h,060h,080h,038h,080h,018h,080h,0f8h,080h,0d0h,080h,0b0h,080h,090h	; 572e  ...`.8..........
	defb 080h,084h,08ah,09ah,0b2h,0e0h,000h,018h,020h,018h,080h,080h,080h,080h,080h,080h	; 573e  ........ .......
	defb 080h,0f0h,070h,000h,080h,0d0h,028h,0d0h,080h,0b0h,0e0h,0b0h,080h,090h,0a0h,090h	; 574e  ..p...(.........
	defb 080h,086h,090h,0a0h,0c0h,0e8h,008h,01ah,020h,01ah,008h,0e8h,0c0h,0a0h,090h,086h	; 575e  ........ .......
	defb 000h,010h,020h,02ch,038h,044h,050h,058h,060h,050h,040h,034h,028h,01ch,010h,008h	; 576e  .. ,8DPX`P@4(...
	defb 000h,0f0h,0e0h,0d4h,0c8h,0bch,0b0h,0a8h,0a0h,0b0h,0c0h,0cch,0d8h,0e4h,0f0h,0f8h	; 577e  ................
	defb 080h,060h,050h,024h,00ch,018h,000h,0d0h,0dah,0e0h,0c4h,0c0h,0c0h,0bah,0e6h,0f0h	; 578e  .`P$............
	defb 0e6h,0c4h,0b0h,0bah,0dah,0e0h,0d0h,0dah,0c4h,0bah,0c4h,0bah,092h,090h,0a0h,090h	; 579e  ................
	defb 080h,0b0h,0f0h,005h,0bah,0c0h,030h,013h,0d0h,0b0h,050h,0f4h,010h,040h,05ch,060h	; 57ae  ......0...P..@\`
	defb 090h,0b0h,0f8h,008h,0e4h,0b2h,036h,01ah,0b2h,020h,05ah,0f8h,020h,0f8h,040h,060h	; 57be  ......6.. Z. .@`
	defb 080h,0d0h,020h,07fh,040h,000h,0c0h,080h,0d0h,020h,07fh,030h,0d0h,080h,0d0h,030h	; 57ce  .. .@.... .0...0
	defb 07fh,030h,0d0h,080h,0b0h,0e0h,018h,0e0h,0b0h,080h,090h,0a0h,0b0h,0a0h,090h,080h	; 57de  .0..............
	defb 0a0h,090h,0a0h,0ach,0f0h,00ah,016h,000h,090h,000h,020h,040h,060h,050h,038h,01ch	; 57ee  .......... @`P8.
	defb 0f2h,0e2h,0d6h,0d0h,0d0h,0dah,0dch,0e0h,0e2h,0e2h,0e2h,0e0h,0dch,0d8h,0d0h,0b0h	; 57fe  ................
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 580e  ....$@\p.jJ&....
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 581e  ....$@\p.jJ&....
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 582e  ................
	defb 080h,070h,080h,050h,080h,030h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 583e  .p.P.0..........
	defb 080h,07fh,080h,090h,0a6h,0c8h,0e2h,000h,01ah,030h,042h,054h,062h,06ch,076h,07ch	; 584e  .........0BTblv|
	defb 07fh,07ch,076h,06ch,062h,054h,042h,030h,01ah,000h,0e2h,0c8h,0a6h,090h,08ch,084h	; 585e  .|vlbTB0........
	defb 080h,0c8h,020h,07fh,030h,0c8h,080h,090h,0a8h,0c0h,0e0h,000h,020h,038h,050h,060h	; 586e  .. .0....... 8P`
	defb 070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,038h,020h,000h,0e0h,0c0h,0a8h,090h	; 587e  px|.|xp`P8 .....
	defb 080h,0c8h,010h,000h,0fah,0fch,0f0h,000h,0e0h,0a0h,0f0h,002h,012h,026h,020h,012h	; 588e  .............& .
	defb 010h,008h,006h,000h,0fah,0f5h,0f2h,0f5h,00ch,002h,0fch,0f5h,0e5h,0dah,0d0h,09ah	; 589e  ................
	defb 000h,068h,040h,004h,000h,026h,040h,0f5h,010h,040h,020h,0d0h,0f0h,000h,0c0h,080h	; 58ae  .h@..&@..@ .....
	defb 0d0h,030h,0c0h,0a0h,0b0h,0c0h,080h,0d0h,0f0h,040h,010h,0c0h,0d4h,000h,0c0h,0e0h	; 58be  .0.......@......
	defb 080h,000h,000h,000h,070h,070h,000h,000h,080h,080h,080h,000h,000h,000h,000h,070h	; 58ce  ....pp.........p
	defb 070h,070h,080h,07fh,080h,080h,0c0h,000h,020h,034h,040h,034h,020h,000h,0c0h,080h	; 58de  pp...... 4@4 ...
	defb 040h,070h,040h,018h,048h,050h,0e8h,0c8h,0e8h,000h,000h,0c8h,0d8h,0e0h,0c0h,096h	; 58ee  @p@.HP..........
	defb 0c0h,018h,0c0h,0b0h,0b4h,0b0h,098h,088h,060h,07fh,060h,018h,030h,050h,030h,038h	; 58fe  ........`.`.0P08
	defb 090h,088h,090h,09ch,0b0h,0c0h,0e0h,026h,070h,07ch,070h,056h,040h,020h,010h,0fch	; 590e  .......&p|pV@ ..
	defb 0e0h,0fch,010h,024h,040h,054h,072h,07fh,070h,026h,0e0h,0c0h,0b0h,09ch,090h,088h	; 591e  ...$@Tr.p&......
	defb 090h,0d0h,020h,00ch,0bch,0aah,0e6h,0dch,0bch,0e3h,040h,030h,0e0h,0d0h,010h,006h	; 592e  .. .......@0....
	defb 0e4h,00ch,070h,050h,0e0h,0d0h,010h,000h,0d0h,0f0h,040h,020h,0c4h,0c0h,0f0h,090h	; 593e  ..pP......@ ....
	defb 080h,000h,060h,070h,05ch,050h,040h,042h,032h,012h,0f6h,010h,000h,0c0h,0b4h,0ach	; 594e  ..`p\P@B2.......
	defb 0bch,0d3h,0f0h,002h,000h,0f0h,0c3h,09ch,0bch,0bch,09ch,098h,0a0h,0ach,0b4h,094h	; 595e  ................
	defb 080h,000h,070h,023h,0f2h,0e0h,0dch,0cch,0c4h,0c4h,0d0h,0d4h,0e0h,0f0h,0f4h,0feh	; 596e  ..p#............
	defb 010h,01ah,026h,034h,030h,034h,034h,02ch,03ch,022h,014h,0fch,0ech,0cch,0b0h,090h	; 597e  ..&4044,<"......
	defb 080h,0c4h,0c0h,0c0h,006h,0e4h,030h,01ah,070h,03ah,040h,040h,0fch,016h,0c0h,090h	; 598e  ......0.p:@@....
	defb 0c4h,0c0h,0c0h,004h,0e8h,030h,018h,070h,03ch,040h,040h,0feh,013h,0e0h,0a0h,090h	; 599e  .....0.p<@@.....
	defb 080h,0a0h,0c0h,0cch,0c0h,0bch,0c0h,0c4h,0e0h,024h,0f0h,058h,04ch,04ah,03ch,050h	; 59ae  .........$.XLJ<P
	defb 07fh,060h,040h,030h,040h,046h,040h,046h,03ch,020h,0c6h,0f2h,0a4h,0b4h,0b6h,0a0h	; 59be  .`@0@F@F< ......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,07fh,07fh,040h,000h,000h,000h	; 59ce  ........@...@...
	defb 0c0h,080h,080h,080h,080h,080h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 59de  ................
	defb 000h,07fh,07ah,078h,06ch,05ch,03ch,024h,000h,0e0h,0c6h,0a8h,092h,08ah,084h,080h	; 59ee  ..zxl\<$........
	defb 000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,000h,080h,080h,080h,080h,080h,080h,080h	; 59fe  ................
	defb 080h,080h,0e8h,018h,038h,066h,078h,07fh,080h,080h,080h,080h,080h,080h,080h,09ch	; 5a0e  ....8fx.........
	defb 080h,0dch,080h,020h,0d0h,080h,07fh,080h,0d0h,020h,080h,0dch,080h,09ch,080h,088h	; 5a1e  ... ..... ......
	defb 080h,07fh,050h,0f0h,0a2h,0a0h,0a6h,0d0h,0f4h,022h,020h,044h,044h,010h,024h,022h	; 5a2e  ..P......" DD.$"
	defb 0e0h,0e2h,0fch,0dch,0e0h,00ch,014h,03ch,05ch,070h,060h,030h,0f0h,090h,0f0h,0a0h	; 5a3e  .......<\p`0....
	defb 0b6h,05ah,0d6h,05ah,0f6h,05ah,016h,05bh,036h,05bh,056h,05bh,076h,05bh,096h,05bh	; 5a4e  .Z.Z.Z.[6[V[v[.[
	defb 0b6h,05bh,0d6h,05bh,0f6h,05bh,016h,05ch,036h,05ch,056h,05ch,076h,05ch,096h,05ch	; 5a5e  .[.[.[.\6\V\v\.\
	defb 0b6h,05ch,0d6h,05ch,0f6h,05ch,016h,05dh,036h,05dh,056h,05dh,076h,05dh,096h,05dh	; 5a6e  .\.\.\.]6]V]v].]
	defb 0b6h,05dh,0d6h,05dh,0f6h,05dh,016h,05eh,036h,05eh,056h,05eh,076h,05eh,096h,05eh	; 5a7e  .].].].^6^V^v^.^
	defb 0b6h,05eh,0d6h,05eh,0f6h,05eh,016h,05fh,036h,05fh,056h,05fh,076h,05fh,096h,05fh	; 5a8e  .^.^.^._6_V_v_._
	defb 0b6h,05fh,0d6h,05fh,0f6h,05fh,016h,060h,036h,060h,056h,060h,076h,060h,096h,060h	; 5a9e  ._._._.`6`V`v`.`
	defb 0b6h,060h,0d6h,060h,0f6h,060h,016h,061h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5aae  .`.`.`.a........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h	; 5abe  ................
	defb 080h,080h,080h,080h,080h,080h,080h,000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5ace  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5ade  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 5aee  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h	; 5afe  .........xph`XPH
	defb 040h,038h,030h,028h,020h,018h,010h,008h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5b0e  @80( ...........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5b1e  .p`P@0 .........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,04eh,062h,06dh,075h,07ah,07dh,07eh	; 5b2e  .p`P@0 ..Nbmuz}~
	defb 07fh,07eh,07dh,07ah,075h,06dh,062h,04eh,000h,0b1h,09dh,092h,08ah,085h,082h,081h	; 5b3e  .~}zumbN........
	defb 080h,081h,082h,085h,08ah,092h,09dh,0b1h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5b4e  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e7h,0cfh,0b9h,0a6h,096h,08bh,083h	; 5b5e  .}ujZG1.........
	defb 080h,083h,08bh,096h,0a6h,0b9h,0cfh,0e7h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5b6e  ................
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,010h,020h,030h,040h,050h,060h,070h	; 5b7e  .......... 0@P`p
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5b8e  .p`P@0 .........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5b9e  . @`.`@ ........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5bae  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5bbe  .}ujZG1.........
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5bce  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5bde  .}ujZG1.........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5bee  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h	; 5bfe  .}ujZG1.........
	defb 000h,010h,020h,030h,040h,050h,060h,070h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5c0e  .. 0@P`p..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h	; 5c1e  .}ujZG1...... @`
	defb 080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,001h,02ah,040h,050h,05ch,068h,070h,078h	; 5c2e  ..... @`.*@P\hpx
	defb 07fh,078h,070h,068h,05ch,050h,040h,02ah,0ffh,0d6h,0c0h,0b0h,0a4h,098h,090h,088h	; 5c3e  .xph\P@*........
	defb 081h,088h,090h,098h,0a4h,0b0h,0c0h,0d6h,000h,040h,07fh,040h,001h,0c0h,081h,0c0h	; 5c4e  .........@.@....
	defb 001h,040h,07fh,040h,001h,0c0h,001h,040h,001h,0e0h,001h,020h,001h,0f0h,001h,010h	; 5c5e  .@.@...@... ....
	defb 001h,0ffh,0ffh,0ffh,0ffh,040h,040h,040h,078h,070h,068h,060h,058h,050h,048h,040h	; 5c6e  .....@@@xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,078h,070h,068h,060h,058h,050h,048h,040h	; 5c7e  80( ....xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 5c8e  80( ............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c9e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,040h,001h,010h,020h,02dh	; 5cae  .........@.@.. -
	defb 037h,044h,04eh,059h,063h,06ch,073h,078h,07ch,07fh,07ch,078h,073h,06ch,059h,04eh	; 5cbe  7DNYclsx|.|xslYN
	defb 044h,037h,02dh,020h,010h,003h,002h,001h,000h,040h,07fh,040h,010h,001h,0eah,0d6h	; 5cce  D7- .....@.@....
	defb 0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,08ah,086h,083h,081h,083h,086h,08ah,08fh,095h	; 5cde  ................
	defb 09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,0ffh,000h,040h,07fh,040h,000h,0c0h,0ffh,0c0h	; 5cee  .........@.@....
	defb 005h,0ebh,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,089h,084h,081h,084h,089h,08fh	; 5cfe  ................
	defb 095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5d0e  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5d1e  ................
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,030h,050h,060h,070h,060h,050h,030h	; 5d2e  .p`P@0 ..0P`p`P0
	defb 000h,0d0h,0b0h,0a0h,090h,0a0h,0b0h,0d0h,000h,040h,060h,070h,060h,040h,000h,0c0h	; 5d3e  .........@`p`@..
	defb 0a0h,090h,0a0h,0c0h,000h,070h,000h,090h,030h,050h,050h,030h,000h,000h,010h,040h	; 5d4e  .....p..0PP0...@
	defb 060h,070h,060h,030h,0f0h,0e0h,0e0h,000h,020h,020h,010h,0c0h,0a0h,090h,0a0h,0c0h	; 5d5e  `p`0....  ......
	defb 000h,000h,0d0h,0b0h,0b0h,0d0h,000h,000h,0a0h,090h,090h,0a0h,0a0h,0b0h,0b0h,0b0h	; 5d6e  ................
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 5d7e  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 5d8e  @@PP```P........
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 5d9e  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5dae  0 ..............
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5dbe  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5dce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5dde  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5dee  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5dfe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e0e  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5e1e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,08eh,0a0h,0c0h,0e0h,000h,020h,03fh	; 5e2e  .............. ?
	defb 03eh,03ch,03ah,037h,031h,029h,020h,01ch,010h,000h,0e6h,0c0h,0d0h,000h,020h,03fh	; 5e3e  ><:71) ....... ?
	defb 010h,0e0h,080h,0c0h,000h,020h,000h,090h,000h,070h,050h,020h,050h,070h,030h,000h	; 5e4e  ..... ...pP Pp0.
	defb 050h,07fh,060h,010h,030h,040h,000h,0b0h,010h,060h,000h,0e0h,0f0h,000h,0b0h,090h	; 5e5e  P.`.0@...`......
	defb 0c0h,010h,0e0h,0a0h,0c0h,0f0h,0c0h,0a0h,080h,088h,090h,098h,0a0h,0b0h,0b0h,0b8h	; 5e6e  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,000h,008h,010h,018h,020h,028h,030h,038h	; 5e7e  ............ (08
	defb 040h,048h,050h,058h,060h,068h,070h,078h,000h,020h,030h,040h,050h,060h,068h,070h	; 5e8e  @HPX`hpx. 0@P`hp
	defb 078h,070h,068h,060h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 5e9e  xph`P@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,078h,078h,000h	; 5eae  .............xx.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,078h,078h,078h,000h,080h,080h,000h,000h	; 5ebe  ........xxx.....
	defb 000h,000h,078h,078h,000h,000h,080h,080h,078h,078h,078h,078h,080h,080h,080h,080h	; 5ece  ..xx....xxxx....
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5ede  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,078h,078h,078h,078h,078h,078h,078h,078h	; 5eee  ........xxxxxxxx
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5efe  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,0b0h,0c0h,010h,01ah,02ah,02ch,01ah	; 5f0e  .............*,.
	defb 000h,0e0h,0d0h,0e0h,022h,053h,070h,075h,070h,031h,0eah,080h,088h,08ah,08ch,08eh	; 5f1e  ...."Spup1......
	defb 000h,07fh,075h,073h,062h,000h,0c0h,090h,000h,020h,030h,040h,050h,058h,060h,068h	; 5f2e  ..usb.... 0@PX`h
	defb 070h,068h,060h,058h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 5f3e  ph`XP@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,070h,070h,000h	; 5f4e  .............pp.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,070h,070h,070h,000h,080h,080h,000h,000h	; 5f5e  ........ppp.....
	defb 000h,000h,070h,070h,000h,000h,080h,080h,000h,000h,000h,080h,000h,070h,070h,070h	; 5f6e  ..pp.........ppp
	defb 000h,000h,000h,080h,000h,000h,000h,080h,080h,080h,080h,000h,080h,000h,000h,000h	; 5f7e  ................
	defb 000h,080h,080h,080h,000h,080h,080h,080h,000h,030h,0f0h,030h,040h,050h,060h,060h	; 5f8e  .........0.0@P``
	defb 070h,079h,070h,078h,040h,000h,000h,00eh,070h,083h,060h,050h,000h,000h,000h,026h	; 5f9e  pypx@...p.`P...&
	defb 074h,082h,084h,065h,064h,0e4h,093h,084h,070h,070h,070h,070h,070h,070h,070h,070h	; 5fae  t..ed...pppppppp
	defb 080h,080h,080h,080h,080h,080h,080h,080h,070h,070h,070h,080h,080h,080h,070h,070h	; 5fbe  ........ppp...pp
	defb 070h,070h,080h,080h,080h,080h,080h,080h,0a0h,090h,090h,090h,0a0h,0a0h,0b0h,0b0h	; 5fce  pp..............
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 5fde  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,070h,070h,060h,080h,090h,090h,080h,080h	; 5fee  @@PP```Ppp`.....
	defb 040h,040h,030h,080h,090h,090h,080h,080h,020h,020h,010h,080h,090h,090h,080h,080h	; 5ffe  @@0.....  ......
	defb 000h,000h,0f0h,080h,090h,090h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 600e  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,088h,090h,098h,0a0h,0a8h,0b0h,0b8h	; 601e  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,078h,070h,068h,060h,058h,050h,040h,040h	; 602e  ........xph`XP@@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 603e  80( ............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h,0c0h	; 604e  ................
	defb 0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h,040h	; 605e  ........xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,005h,00ah,010h,015h,01ah,020h,025h	; 606e  80( .......... %
	defb 030h,035h,03ah,040h,045h,04ah,050h,055h,060h,065h,06ah,065h,06ah,070h,075h,07ah	; 607e  05:@EJPU`ejejpuz
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 608e  .p`P@0 .........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 609e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ah,015h,020h,02ah,035h,040h,04ah	; 60ae  ........... *5@J
	defb 055h,060h,06ah,075h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,08ah,095h,0a0h	; 60be  U`ju.`@ ........
	defb 0aah,0b5h,0c0h,0cah,0d5h,0e0h,0eah,0f5h,080h,080h,080h,080h,080h,080h,080h,080h	; 60ce  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 60de  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 60ee  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 60fe  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 610e  ................
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 611e  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h	; 612e  0 ......

; ----------------------------------------------------------------------
; DATOS tabla_musicas: 29 punteros, uno por musica (A and 0x7F) desde la 1, a
;   su cabecera: empieza_musica lee en 0x6134 + 2A y la entrada 0 no se pide;
;   leidos 30 de 58 bytes con todas las piezas y efectos que pide el juego
;   (tools/lee_datos_scc.py)
;   0x6136..0x6170  (58 bytes)
DATA_tabla_musicas:
	defw 06170h,0617ch,0617ch,0617ch,06188h,06194h,06194h,06194h	; 6136
	defw 061a0h,061ach,061ach,061ach,061ach,061ach,061b8h,061c4h	; 6146
	defw 061c4h,061f4h,061d0h,061f4h,061f4h,061dch,061f4h,061f4h	; 6156
	defw 061e8h,061f4h,061f4h,061f4h,061f4h	; 6166

; ----------------------------------------------------------------------
; DATOS cabeceras_musicas: las cabeceras: empieza_musica copia 18 bytes de
;   cada una (canales, prioridad y una direccion por canal); se solapan (la
;   ultima sigue en envolventes); leidos 78 de 144 bytes con todas las piezas
;   y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x6170..0x6200  (144 bytes)
DATA_cabeceras_musicas:
	defb 01fh,010h,086h,06ch,086h,06ch,086h,06ch,086h,06ch,086h,06ch,01fh,010h,086h,06ch	; 6170  ...l.l.l.l.l...l
	defb 086h,06ch,086h,06ch,086h,06ch,086h,06ch,01fh,010h,086h,06ch,086h,06ch,086h,06ch	; 6180  .l.l.l.l...l.l.l
	defb 086h,06ch,086h,06ch,01fh,010h,0f5h,06bh,030h,06ch,048h,06ch,084h,06ch,084h,06ch	; 6190  .l.l...k0lHl.l.l
	defb 01fh,010h,086h,06ch,086h,06ch,086h,06ch,086h,06ch,086h,06ch,01fh,010h,086h,06ch	; 61a0  ...l.l.l.l.l...l
	defb 086h,06ch,086h,06ch,086h,06ch,086h,06ch,01fh,010h,086h,06ch,086h,06ch,086h,06ch	; 61b0  .l.l.l.l...l.l.l
	defb 086h,06ch,086h,06ch,01fh,010h,07dh,06bh,0b0h,06bh,0c1h,06bh,0f4h,06bh,0f4h,06bh	; 61c0  .l.l..}k.k.k.k.k
	defb 01fh,010h,02eh,068h,07bh,068h,0cah,068h,016h,069h,040h,069h,01fh,010h,08bh,069h	; 61d0  ...h{h.h.i@i...i
	defb 0aah,069h,0cdh,069h,0f5h,069h,018h,06ah,01fh,010h,03dh,06ah,079h,06ah,0b8h,06ah	; 61e0  .i.i.i.j..=jyj.j
	defb 0f8h,06ah,035h,06bh,01fh,010h,085h,06ch,085h,06ch,085h,06ch,085h,06ch,085h,06ch	; 61f0  .j5k...l.l.l.l.l

; ----------------------------------------------------------------------
; DATOS envolventes: las tablas de envolventes de volumen (tabla_b2_0 a
;   tabla_b4, segun +9 bits 2-4) y sus pasos; leidos 6 de 542 bytes con todas
;   las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x6200..0x641e  (542 bytes)
DATA_envolventes:
	defb 014h,062h,01bh,062h,028h,062h,03dh,062h,056h,062h,06eh,062h,087h,062h,0a0h,062h	; 6200  .b.b(b=bVbnb.b.b
	defb 0bbh,062h,0d8h,062h,0e1h,001h,0e4h,000h,007h,005h,0ffh,0e3h,001h,0e4h,000h,08ah	; 6210  .b.b............
	defb 000h,0e1h,004h,006h,005h,004h,003h,0ffh,0e1h,001h,0e4h,014h,007h,0e2h,001h,072h	; 6220  ...............r
	defb 000h,0e1h,002h,0e4h,010h,003h,002h,0e1h,001h,0e4h,006h,002h,0ffh,0e2h,001h,0e5h	; 6230  ................
	defb 00ah,000h,042h,0c1h,0b0h,0e8h,0e1h,001h,0e4h,008h,008h,007h,006h,005h,004h,003h	; 6240  ..B.............
	defb 002h,002h,001h,001h,000h,0ffh,0e2h,002h,0e5h,009h,000h,0d0h,0a2h,080h,0e1h,002h	; 6250  ................
	defb 0e4h,007h,006h,0e1h,001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h	; 6260  ................
	defb 0a1h,02ah,091h,04ah,081h,055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah	; 6270  .*.J.Uq`ajQuA.1.
	defb 021h,095h,011h,0a0h,001h,0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h,081h,08ah,071h	; 6280  !.........Z....q
	defb 095h,061h,0a0h,051h,0aah,041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h,001h,0e0h,0ffh	; 6290  .a.Q.A.1.!......
	defb 0e2h,001h,0b1h,095h,0a1h,0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h,0eah,051h,0f5h	; 62a0  ..........q.a.Q.
	defb 042h,000h,032h,00ah,022h,015h,012h,020h,002h,030h,0ffh,0e2h,001h,0c1h,0e0h,0b2h	; 62b0  B.2.".. .0......
	defb 010h,0a2h,01ah,092h,025h,082h,030h,072h,03ah,062h,045h,052h,050h,042h,05ah,032h	; 62c0  ....%.0r:bERPBZ2
	defb 065h,022h,070h,012h,07ah,002h,085h,0ffh,0e2h,001h,0e5h,009h,001h,0a0h,094h,050h	; 62d0  e"p.z..........P
	defb 096h,000h,097h,000h,098h,000h,0ffh,0fbh,062h,002h,063h,013h,063h,022h,063h,03ah	; 62e0  ........b.c.c"c:
	defb 063h,051h,063h,069h,063h,082h,063h,09dh,063h,0b4h,063h,0e1h,001h,0e4h,000h,007h	; 62f0  cQcic.c.c.c.....
	defb 005h,0ffh,0e3h,001h,0e4h,000h,098h,000h,0e1h,003h,007h,006h,005h,004h,003h,002h	; 6300  ................
	defb 001h,000h,0ffh,0e2h,001h,0e5h,009h,003h,000h,093h,0d0h,096h,000h,097h,000h,098h	; 6310  ................
	defb 000h,0ffh,0e2h,002h,0e5h,009h,001h,020h,0a3h,000h,0e1h,002h,0e4h,007h,006h,0e1h	; 6320  ....... ........
	defb 001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e3h,001h,0e4h,008h,0a2h,000h	; 6330  ................
	defb 0e4h,000h,0e2h,001h,082h,0a0h,0e0h,005h,0e1h,001h,006h,005h,004h,003h,002h,001h	; 6340  ................
	defb 0ffh,0e2h,002h,0e5h,009h,000h,090h,0a2h,080h,0e1h,002h,0e4h,007h,006h,0e1h,001h	; 6350  ................
	defb 0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h,0a1h,02ah,091h,04ah,081h	; 6360  ............*.J.
	defb 055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah,021h,095h,011h,0a0h,001h	; 6370  Uq`ajQuA.1.!....
	defb 0b0h,0ffh,0e2h,001h,0a1h,000h,091h,00ah,081h,015h,071h,020h,071h,02ah,071h,035h	; 6380  ..........q q*q5
	defb 071h,040h,071h,04ah,071h,055h,071h,060h,071h,06ah,071h,075h,0ffh,0e2h,001h,0c1h	; 6390  q@qJqUq`qjqu....
	defb 095h,0b1h,08ah,0a1h,080h,091h,075h,091h,06ah,091h,060h,091h,055h,091h,04ah,091h	; 63a0  ......u.j.`.U.J.
	defb 040h,081h,035h,0ffh,0e2h,001h,0c2h,000h,0c2h,00ah,0b2h,015h,0a2h,020h,0a2h,02ah	; 63b0  @.5.......... .*
	defb 0a2h,035h,0a2h,040h,0a2h,04ah,0a2h,055h,0a2h,060h,0a2h,06ah,0a2h,075h,0a2h,080h	; 63c0  .5.@.J.U.`.j.u..
	defb 0a2h,08ah,092h,095h,0ffh,0edh,063h,0edh,063h,0edh,063h,0edh,063h,0edh,063h,0edh	; 63d0  ......c.c.c.c.c.
	defb 063h,0edh,063h,0edh,063h,0edh,063h,0edh,063h,0edh,063h,0edh,063h,0ffh,006h,064h	; 63e0  c.c.c.c.c.c.c..d
	defb 006h,064h,006h,064h,006h,064h,006h,064h,006h,064h,006h,064h,006h,064h,006h,064h	; 63f0  .d.d.d.d.d.d.d.d
	defb 006h,064h,006h,064h,006h,064h,0ffh,01fh,064h,01fh,064h,01fh,064h,01fh,064h,01fh	; 6400  .d.d.d..d.d.d.d.
	defb 064h,01fh,064h,01fh,064h,01fh,064h,01fh,064h,01fh,064h,01fh,064h,01fh	; 6410  d.d.d.d.d.d.d.

; ----------------------------------------------------------------------
; DATOS tabla_efectos: la tabla de los efectos del cartucho (su motor PSG): 32
;   punteros a sus guiones; la entrada 0 no se pide; leidos 62 de 64 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x641e..0x645e  (64 bytes)
DATA_tabla_efectos:
	defw 0ff64h,06480h,064d9h,0649eh,064bch,065b6h,06488h,0659ch	; 641e
	defw 067f1h,06461h,0664eh,065c7h,0646eh,06517h,064ffh,06529h	; 642e
	defw 06617h,067a5h,067eah,06662h,06665h,066a9h,0670dh,0670eh	; 643e
	defw 06722h,0673bh,0675eh,06781h,065e1h,0645eh,0645eh,0645eh	; 644e

; ----------------------------------------------------------------------
; DATOS efectos_645E: datos de los efectos del cartucho (los lee su motor de
;   efectos por el PSG); leidos 826 de 976 bytes con todas las piezas y
;   efectos que pide el juego (tools/lee_datos_scc.py)
;   0x645e..0x682e  (976 bytes)
DATA_efectos_645E:
	defb 0ffh,0feh,0ffh,0d1h,0fdh,0e2h,050h,0e1h,090h,0e2h,020h,0e1h,090h,0c0h,0feh,002h	; 645e  ......P... .....
	defb 021h,0d0h,0c0h,0c0h,0d0h,0c0h,0e0h,0c0h,0f0h,0b1h,000h,0b1h,010h,0b1h,020h,0b1h	; 646e  !............. .
	defb 030h,0ffh,0d2h,0fdh,0e3h,040h,050h,060h,050h,0ffh,022h,0d0h,070h,021h,0c0h,072h	; 647e  0....@P`P.".p!.r
	defb 0b0h,070h,0c0h,050h,022h,0b0h,052h,0a0h,050h,0b0h,050h,0a0h,052h,090h,050h,0ffh	; 648e  .p.P".R.P.P.R.P.
	defb 021h,080h,0a0h,090h,098h,0a0h,090h,0b0h,088h,022h,0b0h,088h,0b0h,078h,0b0h,070h	; 649e  !........"...x.p
	defb 0b0h,078h,0b0h,080h,021h,0b0h,088h,0a0h,090h,090h,098h,080h,0a0h,0ffh,0d1h,0fbh	; 64ae  .x..!...........
	defb 0e3h,010h,030h,060h,080h,0a0h,0fch,0e2h,000h,020h,040h,060h,080h,090h,0b0h,070h	; 64be  ..0`..... @`...p
	defb 050h,030h,010h,0fbh,0e3h,0a0h,080h,060h,030h,010h,0ffh,023h,0a0h,040h,0a0h,044h	; 64ce  P0.....`0..#.@.D
	defb 0a0h,048h,0a0h,04bh,0a0h,050h,0b0h,055h,0b0h,05ah,0b0h,060h,0b0h,068h,0b0h,070h	; 64de  .H.K.P.U.Z.`.h.p
	defb 0b0h,078h,0b0h,080h,0b0h,088h,0b0h,090h,0b0h,098h,0b0h,0a0h,0b0h,0a8h,0b0h,0b0h	; 64ee  .x..............
	defb 0ffh,0d1h,0fdh,0e1h,000h,030h,060h,030h,060h,080h,0a0h,0e0h,000h,020h,040h,0c2h	; 64fe  .....0`0`.... @.
	defb 0e1h,0b0h,080h,060h,030h,060h,030h,000h,0ffh,021h,0f0h,01ch,080h,01ch,080h,01ch	; 650e  ...`0`0..!......
	defb 0e0h,01ch,0c0h,01ch,0b0h,01ch,0a0h,01ch,090h,01ch,0ffh,0d1h,0fbh,0e3h,020h,000h	; 651e  .............. .
	defb 030h,010h,040h,020h,050h,030h,060h,040h,070h,050h,080h,060h,090h,070h,0a0h,080h	; 652e  0.@ P0`@pP.`.p..
	defb 0b0h,090h,0fch,0e2h,000h,0e3h,000h,0e3h,0a0h,0e2h,010h,0e3h,0b0h,0e2h,020h,000h	; 653e  .............. .
	defb 030h,010h,040h,020h,050h,030h,060h,040h,070h,050h,080h,060h,090h,070h,0a0h,080h	; 654e  0.@ P0`@pP.`.p..
	defb 0b0h,090h,0fdh,0e1h,000h,0e2h,0a0h,0e1h,010h,0e2h,0b0h,0e1h,020h,000h,030h,010h	; 655e  ............ .0.
	defb 040h,020h,050h,030h,060h,040h,070h,050h,080h,060h,090h,070h,0a0h,080h,0b0h,090h	; 656e  @ P0`@pP.`.p....
	defb 0e0h,000h,0e1h,0a0h,0e0h,010h,0e1h,0b0h,0e0h,020h,000h,030h,010h,040h,020h,050h	; 657e  ......... .0.@ P
	defb 030h,060h,040h,070h,050h,080h,060h,090h,070h,0a0h,080h,0b0h,090h,0ffh,021h,01fh	; 658e  0`@pP.`.p.....!.
	defb 00ah,01bh,01ch,017h,00eh,013h,01ah,022h,000h,021h,011h,00ah,014h,01ch,016h,00eh	; 659e  .......".!......
	defb 01ah,01bh,01eh,00ah,022h,000h,0feh,002h,0d1h,0fdh,0e2h,070h,0fch,040h,0fbh,000h	; 65ae  ...."......p.@..
	defb 0fdh,070h,0fch,040h,0fbh,000h,0c0h,0feh,006h,022h,0d0h,05fh,0c0h,061h,0b0h,05fh	; 65be  .p.@....."._.a._
	defb 0d0h,04bh,0c0h,04dh,0b0h,04bh,0d0h,05fh,0c0h,061h,0b0h,05fh,0d0h,03fh,0c0h,041h	; 65ce  .K.M.K._.a._.?.A
	defb 0b0h,03fh,0ffh,022h,01dh,01fh,00eh,00fh,01ch,01fh,00eh,00fh,01bh,01eh,00dh,00eh	; 65de  .?."............
	defb 01ah,01eh,00dh,00eh,019h,01dh,00ch,00dh,018h,01ch,00bh,00ch,019h,01bh,00ah,00bh	; 65ee  ................
	defb 01ah,01ah,009h,00ah,01bh,019h,008h,009h,01ch,018h,007h,008h,01dh,017h,006h,005h	; 65fe  ................
	defb 01eh,016h,005h,006h,01fh,015h,004h,005h,0ffh,022h,01dh,00fh,000h,00eh,01ch,00fh	; 660e  ........."......
	defb 000h,00eh,01bh,00eh,000h,00dh,01ah,00eh,000h,00dh,019h,00dh,000h,00ch,018h,00ch	; 661e  ................
	defb 000h,00bh,019h,00bh,000h,00ah,01ah,00ah,000h,009h,01bh,009h,000h,008h,01ch,008h	; 662e  ................
	defb 000h,007h,01dh,007h,000h,006h,01eh,006h,000h,005h,01fh,005h,000h,004h,0ffh,0ffh	; 663e  ................
	defb 022h,0d0h,0cah,0d0h,0c8h,000h,000h,0d0h,0cah,0c0h,0c8h,000h,000h,0b0h,0cbh,0b0h	; 664e  "...............
	defb 0cah,0a0h,0c8h,0ffh,0d3h,0c0h,0e8h,0d6h,0fch,0e2h,000h,050h,070h,0e1h,000h,0e2h	; 665e  ...........Pp...
	defb 070h,050h,000h,050h,070h,0e1h,000h,0e2h,070h,050h,040h,090h,0b0h,0e1h,040h,0e2h	; 666e  pP.Pp...pP@...@.
	defb 0b0h,090h,040h,090h,0b0h,0e1h,040h,0e2h,0b0h,090h,000h,050h,070h,0e1h,000h,0e2h	; 667e  ..@...@....Pp...
	defb 070h,050h,000h,050h,070h,0e1h,000h,0e2h,070h,050h,040h,090h,0b0h,0e1h,040h,0e2h	; 668e  pP.Pp...pP@...@.
	defb 0b0h,090h,040h,090h,0b0h,0e1h,040h,0e2h,0b0h,090h,0ffh,0d3h,0fch,0e3h,000h,0c0h	; 669e  ..@...@.........
	defb 000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h	; 66ae  ................
	defb 000h,0c0h,000h,0c0h,000h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h	; 66be  ......@.@.@.@.@.
	defb 040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,000h,0c0h	; 66ce  @.@.@.@.@.@.@...
	defb 000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h	; 66de  ................
	defb 000h,0c0h,000h,0c0h,000h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h	; 66ee  ......@.@.@.@.@.
	defb 040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,040h,0c0h,0ffh,0e8h	; 66fe  @.@.@.@.@.@.@...
	defb 0d4h,0c2h,0fch,0e1h,026h,0c0h,046h,0c0h,056h,0c0h,042h,0c0h,052h,0c0h,076h,0c0h	; 670e  ....&.F.V.B.R.v.
	defb 046h,0c0h,05fh,0ffh,0d4h,0c2h,0fdh,0e2h,096h,0c0h,0b6h,0c0h,0e1h,006h,0c0h,0e2h	; 671e  F._.............
	defb 0b2h,0c0h,0e1h,002h,0c0h,026h,0c0h,0e2h,0b6h,0c0h,0e1h,00fh,0ffh,0d7h,0c3h,0fch	; 672e  .....&..........
	defb 0e1h,020h,010h,020h,040h,050h,040h,020h,010h,020h,050h,040h,070h,050h,040h,020h	; 673e  . . @P@ . P@pP@
	defb 010h,0d8h,021h,0dah,0e2h,091h,0dbh,071h,0dch,0a1h,0d6h,020h,090h,0e1h,025h,0ffh	; 674e  ..!....q... ..%.
	defb 0d7h,0c3h,0fch,0e3h,021h,091h,090h,070h,050h,040h,050h,070h,0a0h,090h,070h,050h	; 675e  ....!..pP@Pp..pP
	defb 040h,0e2h,020h,0d8h,0e3h,090h,0e2h,050h,0dah,020h,040h,0dbh,0e3h,0a0h,070h,0dch	; 676e  @. ....P. @...p.
	defb 041h,024h,0ffh,0d7h,0c3h,0fbh,0e2h,090h,070h,090h,0a0h,0e1h,000h,0e2h,0a0h,090h	; 677e  A$......p.......
	defb 070h,090h,0e1h,000h,0e2h,0a0h,0e1h,020h,000h,0e2h,0a0h,090h,070h,0d8h,091h,0dah	; 678e  p...... ....p...
	defb 051h,0dbh,041h,0dch,071h,054h,0ffh,0d1h,0fdh,0e1h,070h,0c3h,070h,0c3h,070h,0c3h	; 679e  Q.A.qT....p.p.p.
	defb 070h,0c3h,070h,0c3h,070h,0c3h,070h,0c3h,070h,0c3h,0a0h,0c3h,0a0h,0c3h,0a0h,0c3h	; 67ae  p.p.p.p.p.......
	defb 0a0h,0c3h,0a0h,0c3h,0a0h,0c3h,0a0h,0c3h,0a0h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h	; 67be  ..........`.`.`.
	defb 060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h	; 67ce  `.`.`.`.`.`.`.`.
	defb 060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,060h,0c3h,0feh,002h,0d8h,0fdh,0e3h,074h	; 67de  `.`.`.`.`......t
	defb 0a4h,069h,0ffh,0d4h,0fdh,0e3h,052h,072h,082h,0a2h,0b2h,0a2h,082h,072h,0d2h,0e2h	; 67ee  .i....Rr.....r..
	defb 050h,0c0h,050h,0c0h,050h,0c0h,070h,0c0h,070h,0c0h,070h,0c0h,080h,0c0h,080h,0c0h	; 67fe  P.P.P.p.p.p.....
	defb 080h,0c0h,0a0h,0c0h,0a0h,0c0h,0a0h,0c0h,0b0h,0c0h,0b0h,0c0h,0b0h,0c0h,0a0h,0c0h	; 680e  ................
	defb 0a0h,0c0h,0a0h,0c0h,080h,0c0h,080h,0c0h,080h,0c0h,070h,0c0h,070h,0c0h,070h,0ffh	; 681e  ..........p.p.p.

; ----------------------------------------------------------------------
; DATOS partituras_682E: partituras de la musica (las leen las rutinas del
;   motor de la imagen); leidos 1112 de 1113 bytes con todas las piezas y
;   efectos que pide el juego (tools/lee_datos_scc.py)
;   0x682e..0x6c87  (1113 bytes)
DATA_partituras_682E:
	defb 0feh,001h,0f8h,01dh,0e9h,006h,0eah,00bh,0ddh,024h,042h,0d2h,000h,050h,070h,0d1h	; 682e  .........$B..Pp.
	defb 000h,0d2h,070h,050h,000h,050h,070h,0d1h,000h,0d2h,070h,050h,040h,090h,0b0h,0d1h	; 683e  ..pP.Pp...pP@...
	defb 040h,0d2h,0b0h,090h,040h,090h,0b0h,0d1h,040h,0d2h,0b0h,090h,000h,050h,070h,0d1h	; 684e  @...@...@....Pp.
	defb 000h,0d2h,070h,050h,000h,050h,070h,0d1h,000h,0d2h,070h,050h,040h,090h,0b0h,0d1h	; 685e  ..pP.Pp...pP@...
	defb 040h,0d2h,0b0h,090h,040h,090h,0b0h,0d1h,040h,0d2h,0b0h,090h,0ffh,0feh,001h,0eeh	; 686e  @...@...@.......
	defb 001h,0f8h,01dh,0e9h,006h,0eah,006h,0ebh,001h,010h,0c0h,0d2h,000h,050h,070h,0d1h	; 687e  .............Pp.
	defb 000h,0d2h,070h,050h,000h,050h,070h,0d1h,000h,0d2h,070h,050h,040h,090h,0b0h,0d1h	; 688e  ..pP.Pp...pP@...
	defb 040h,0d2h,0b0h,090h,040h,090h,0b0h,0d1h,040h,0d2h,0b0h,090h,000h,050h,070h,0d1h	; 689e  @...@...@....Pp.
	defb 000h,0d2h,070h,050h,000h,050h,070h,0d1h,000h,0d2h,070h,050h,040h,090h,0b0h,0d1h	; 68ae  ..pP.Pp...pP@...
	defb 040h,0d2h,0b0h,090h,040h,090h,0b0h,0d1h,040h,0d2h,0b0h,0ffh,0feh,001h,0f8h,01dh	; 68be  @...@...@.......
	defb 0e9h,006h,0eah,00ah,0ebh,031h,070h,0d3h,070h,0d2h,000h,000h,070h,000h,000h,0d3h	; 68ce  .....1p.p...p...
	defb 070h,0d2h,000h,000h,070h,000h,000h,0d3h,090h,0d2h,040h,040h,090h,040h,040h,0d3h	; 68de  p...p.....@@.@@.
	defb 090h,0d2h,040h,040h,090h,040h,040h,0d3h,070h,0d2h,000h,000h,070h,000h,000h,0d3h	; 68ee  ..@@.@@.p...p...
	defb 070h,0d2h,000h,000h,070h,000h,000h,0d3h,090h,0d2h,040h,040h,090h,040h,040h,0d3h	; 68fe  p...p.....@@.@@.
	defb 090h,0d2h,040h,040h,090h,040h,040h,0ffh,0feh,001h,0f8h,023h,0e9h,006h,0eah,00ch	; 690e  ..@@.@@....#....
	defb 0ebh,009h,040h,0d4h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 691e  ..@.............
	defb 0d4h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fbh,002h,021h	; 692e  .@@@@@@@@@@@@..!
	defb 069h,0ffh,0feh,001h,0f8h,014h,0e9h,006h,0eah,002h,0ech,0d2h,001h,0eah,003h,001h	; 693e  i...............
	defb 0eah,004h,001h,0eah,005h,001h,0eah,003h,0e9h,002h,0d3h,010h,020h,030h,040h,050h	; 694e  ............ 0@P
	defb 060h,070h,080h,090h,0a0h,0b0h,0d2h,000h,0e9h,006h,0eah,002h,0d2h,041h,0eah,003h	; 695e  `p...........A..
	defb 041h,0eah,004h,041h,0eah,005h,041h,0e9h,002h,0eah,004h,000h,0d3h,0b0h,0a0h,090h	; 696e  A..A..A.........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,0fbh,002h,040h,069h,0ffh,0feh,001h,0f8h	; 697e  .p`P@0 ...@i....
	defb 028h,0e9h,004h,0eah,00bh,0ddh,016h,032h,0d4h,02fh,0eah,00ah,0ebh,016h,051h,097h	; 698e  (......2./....Q.
	defb 073h,053h,07fh,02bh,0ech,0eah,002h,021h,0eah,001h,021h,0ffh,0feh,001h,0f8h,002h	; 699e  sS.+...!..!.....
	defb 0e9h,004h,0f2h,016h,0f1h,052h,0eah,00bh,0ddh,016h,032h,0d1h,027h,047h,057h,043h	; 69ae  .....R....2.'GWC
	defb 053h,077h,047h,0ebh,015h,060h,05bh,0ech,0eah,003h,051h,0eah,001h,051h,0ffh,0feh	; 69be  SwG..`[...Q..Q..
	defb 001h,0f8h,002h,0e9h,004h,0f2h,016h,0f1h,053h,0eah,00ah,0ddh,016h,032h,0d2h,097h	; 69ce  ........S....2..
	defb 0b7h,0d1h,007h,0d2h,0b3h,0d1h,003h,027h,0d2h,0b7h,0ebh,015h,050h,0d1h,00bh,0ech	; 69de  .......'....P...
	defb 0eah,003h,001h,0eah,001h,001h,0ffh,0feh,001h,0f8h,002h,0e9h,004h,0f2h,016h,0f1h	; 69ee  ................
	defb 052h,0eah,00ah,0ddh,016h,032h,0d2h,057h,077h,097h,073h,093h,0b7h,077h,0ebh,015h	; 69fe  R....2.Ww.s..w..
	defb 050h,09bh,0ech,0eah,003h,091h,0eah,001h,091h,0ffh,0feh,001h,0eeh,001h,0f8h,05ch	; 6a0e  P..............\
	defb 0e9h,004h,0f2h,016h,0f1h,052h,0eah,00bh,0ddh,016h,032h,0d1h,027h,047h,057h,043h	; 6a1e  .....R....2.'GWC
	defb 053h,077h,047h,0ebh,015h,050h,05bh,0ech,0eah,003h,051h,0eah,001h,051h,0ffh,0feh	; 6a2e  SwG..P[...Q..Q..
	defb 001h,0f8h,023h,0e9h,007h,0eah,00dh,0ddh,036h,042h,0c3h,0d4h,021h,091h,090h,070h	; 6a3e  ..#.....6B..!..p
	defb 050h,040h,050h,070h,0a0h,090h,070h,050h,040h,0d3h,020h,0e9h,008h,0d4h,090h,0d3h	; 6a4e  P@Pp..pP@. .....
	defb 050h,0e9h,00ah,020h,040h,0e9h,00bh,0d4h,0a0h,070h,0e9h,00ch,041h,0ebh,013h,050h	; 6a5e  P.. @....p..A..P
	defb 0e9h,006h,025h,0ech,0eah,003h,021h,0eah,001h,021h,0ffh,0feh,001h,0f8h,00bh,0e9h	; 6a6e  ..%...!..!......
	defb 007h,0eah,00bh,0ddh,026h,042h,0c3h,0f1h,061h,0d1h,020h,010h,020h,040h,050h,040h	; 6a7e  ....&B..a. . @P@
	defb 020h,010h,020h,050h,040h,070h,050h,040h,020h,010h,0e9h,008h,0ddh,016h,042h,021h	; 6a8e   . P@pP@ .....B!
	defb 0e9h,00ah,0d2h,091h,0e9h,00bh,071h,0e9h,00ch,0a1h,0e9h,006h,0eah,00ah,0ddh,016h	; 6a9e  ......q.........
	defb 032h,056h,0ech,0eah,003h,050h,0eah,001h,051h,0ffh,0feh,001h,0f8h,00bh,0e9h,007h	; 6aae  2V...P..Q.......
	defb 0eah,00ah,0ddh,026h,042h,0c3h,0d2h,090h,070h,090h,0a0h,0d1h,000h,0d2h,0a0h,090h	; 6abe  ...&B...p.......
	defb 070h,090h,0d1h,000h,0d2h,0a0h,0d1h,020h,000h,0d2h,0a0h,090h,070h,0e9h,008h,0ddh	; 6ace  p...... ....p...
	defb 016h,042h,091h,0e9h,00ah,051h,0e9h,00bh,021h,0e9h,00ch,071h,0e9h,006h,0ebh,002h	; 6ade  .B...Q..!..q....
	defb 030h,025h,0ech,0eah,003h,021h,0eah,001h,021h,0ffh,0feh,001h,0eeh,001h,0f8h,00bh	; 6aee  0%...!..!.......
	defb 0e9h,007h,0eah,006h,0ebh,001h,010h,0c4h,0d1h,020h,010h,020h,040h,050h,040h,020h	; 6afe  ......... . @P@
	defb 010h,020h,050h,040h,070h,050h,040h,020h,010h,0e9h,008h,021h,0e9h,00ah,0d2h,091h	; 6b0e  . P@pP@ ...!....
	defb 0e9h,00bh,071h,0e9h,011h,0a0h,0e9h,006h,0eah,00ah,0ddh,016h,032h,0c0h,095h,0ech	; 6b1e  ..q.........2...
	defb 0eah,003h,090h,0eah,001h,091h,0ffh,0feh,001h,0f8h,01dh,0e9h,007h,0eah,00bh,0ddh	; 6b2e  ................
	defb 026h,042h,0c3h,0f1h,061h,0d2h,020h,010h,020h,040h,050h,040h,020h,010h,020h,050h	; 6b3e  &B..a. . @P@ . P
	defb 040h,070h,050h,040h,020h,010h,0e9h,008h,0f8h,00bh,0eah,00ah,0ddh,016h,042h,051h	; 6b4e  @pP@ .........BQ
	defb 0e9h,00ah,021h,0e9h,00bh,0d3h,0a1h,0e9h,00ch,0d2h,021h,0e9h,006h,0ddh,016h,032h	; 6b5e  ..!.......!....2
	defb 0c1h,0f8h,00bh,0eah,00bh,0d1h,024h,0ech,0eah,002h,020h,0eah,001h,021h,0ffh,0feh	; 6b6e  ......$... ..!..
	defb 001h,0f8h,00bh,0e9h,001h,0eah,00ah,0ebh,001h,010h,0d1h,070h,0f8h,05ch,0eah,003h	; 6b7e  ...........p.\..
	defb 073h,0fbh,008h,07dh,06bh,0f8h,00bh,0eah,00ah,0a0h,0f8h,05ch,0eah,003h,0a3h,0fbh	; 6b8e  s..}k......\....
	defb 008h,093h,06bh,0f8h,00bh,0eah,00ah,060h,0f8h,05ch,0eah,003h,063h,0fbh,010h,0a1h	; 6b9e  ..k....`.\..c...
	defb 06bh,0ffh,0feh,001h,0f8h,0c5h,0c3h,0e9h,008h,0eah,009h,0ebh,081h,010h,0d4h,074h	; 6bae  k..............t
	defb 0a4h,069h,0ffh,0feh,001h,0f8h,002h,0e9h,001h,0eah,00ah,0ebh,001h,010h,0d1h,020h	; 6bbe  .i.............
	defb 0f8h,05ch,0eah,003h,023h,0fbh,008h,0c1h,06bh,0f8h,002h,0eah,00ah,050h,0f8h,05ch	; 6bce  .\..#...k....P.\
	defb 0eah,003h,053h,0fbh,008h,0d7h,06bh,0f8h,002h,0eah,00ah,010h,0f8h,05ch,0eah,003h	; 6bde  ..S...k......\..
	defb 013h,0fbh,010h,0e5h,06bh,0ffh,0ffh,0feh,001h,0f8h,00bh,0f2h,008h,0f1h,052h,0e9h	; 6bee  ....k.........R.
	defb 004h,0eah,00ah,0ddh,026h,042h,0d3h,052h,072h,082h,0a2h,0b2h,0a2h,082h,072h,0e9h	; 6bfe  ....&B.Rr.....r.
	defb 002h,0f8h,01dh,0eah,00ah,0ebh,009h,080h,0d2h,051h,051h,051h,071h,071h,071h,081h	; 6c0e  .........QQQqqq.
	defb 081h,081h,0a1h,0a1h,0a1h,0b1h,0b1h,0b1h,0a1h,0a1h,0a1h,081h,081h,081h,071h,071h	; 6c1e  ..............qq
	defb 071h,0ffh,0feh,001h,0f8h,085h,0c3h,0e9h,008h,0eah,009h,0edh,004h,0ddh,009h,032h	; 6c2e  q..............2
	defb 0d4h,055h,0d3h,005h,0f8h,085h,0c2h,0d3h,0bbh,0ffh,0feh,001h,0eeh,001h,0f8h,00bh	; 6c3e  .U..............
	defb 0f2h,008h,0f1h,052h,0e9h,004h,0eah,005h,0ebh,001h,010h,0c2h,0d3h,052h,072h,082h	; 6c4e  ...R.........Rr.
	defb 0a2h,0b2h,0a2h,082h,0e9h,002h,0f8h,01dh,0eah,005h,0ebh,001h,010h,0d2h,053h,051h	; 6c5e  ..............SQ
	defb 051h,071h,071h,071h,081h,081h,081h,0a1h,0a1h,0a1h,0b1h,0b1h,0b1h,0a1h,0a1h,0a1h	; 6c6e  Qqqq............
	defb 081h,081h,081h,071h,071h,0ffh,0ffh,0ffh,0ffh	; 6c7e  ...qq....

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final de la imagen
;   0x6c87..0x8000  (4985 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6c87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6c97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ca7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6cb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6cc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6cd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ce7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6cf7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6da7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6db7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6dc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6dd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6de7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6df7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ea7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6eb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ec7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ed7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ee7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ef7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6fa7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6fb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6fc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6fd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6fe7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ff7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7007  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7017  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7027  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7037  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7047  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7057  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7067  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7077  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7087  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7097  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 70a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 70b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 70c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 70d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 70e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 70f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7107  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7117  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7127  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7137  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7147  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7157  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7167  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7177  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7187  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7197  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 71a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 71b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 71c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 71d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 71e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 71f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7207  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7217  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7227  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7237  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7247  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7257  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7267  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7277  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7287  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7297  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 72a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 72b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 72c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 72d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 72e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 72f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7307  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7317  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7327  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7337  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7347  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7357  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7367  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7377  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7387  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7397  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 73a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 73b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 73c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 73d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 73e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 73f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7407  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7417  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7427  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7437  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7447  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7457  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7467  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7477  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7487  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7497  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 74a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 74b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 74c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 74d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 74e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 74f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7507  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7517  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7527  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7537  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7547  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7557  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7567  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7577  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7587  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7597  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 75a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 75b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 75c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 75d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 75e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 75f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7607  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7617  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7627  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7637  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7647  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7657  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7667  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7677  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7687  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7697  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 76a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 76b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 76c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 76d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 76e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 76f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7707  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7717  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7727  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7737  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7747  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7757  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7767  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7777  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7787  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7797  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7807  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7817  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7827  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7837  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7847  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7857  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7867  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7877  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7887  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7897  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7907  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7917  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7927  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7937  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7947  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7957  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7967  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7977  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7987  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7997  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7aa7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ab7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ac7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ad7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ae7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7af7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ba7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7be7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bf7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ca7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ce7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cf7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7da7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7db7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7de7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7df7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ea7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7eb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ec7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ed7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ee7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ef7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fa7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fe7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ff7  .........
