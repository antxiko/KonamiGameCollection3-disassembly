; ==========================================================================
; Konami Game Collection - vol3 - nem_sonido (se ejecuta en 0xAC00)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0ac00


; ======================================================================
; CODIGO 0xac00..0xad42  (322 bytes)
; ======================================================================


pide_sonido:		; pedir el sonido A (jp 0xAC00 del juego): guarda los registros, reparte y abre las interrupciones
	di			;ac00   ; sin interrupciones
	push hl			;ac01   ; guarda HL, DE, BC y AF
	push de			;ac02
	push bc			;ac03
	push af			;ac04
	call reparte_sonido		;ac05   ; el trabajo
	pop af			;ac08   ; los saca
	pop bc			;ac09
	pop de			;ac0a
	pop hl			;ac0b
	ei			;ac0c   ; interrupciones abiertas
	ret			;ac0d
reparte_sonido:		; segun el numero (sin el bit 7): menos de 0x16, un canal (el de 0xC034); de 0x16 a 0x25, dos desde 0xC012 (y 0xC044 a cero); de 0x26 en adelante, tres; si el que suena pesa mas (sus 7 bits), no entra; la direccion de sus ordenes, de la tabla de 0xAF91
	ld c,a			;ac0e   ; C = el numero entero
	and 07fh		;ac0f   ; sin el bit 7
	ld b,002h		;ac11   ; dos canales
	ld hl,0c012h		;ac13   ; desde el canal 0xC012
	cp 016h		;ac16   ; menos de 0x16...
	jr c,un_canal		;ac18   ; ...un canal
	xor a			;ac1a   ; 0xC044 a cero
	ld (0c044h),a		;ac1b
	ld a,c			;ac1e   ; el numero
	and 07fh		;ac1f
	cp 026h		;ac21   ; de 0x26 en adelante...
	jr c,mira_peso		;ac23   ; ...no: dos
	inc b			;ac25   ; tres canales
	jr mira_peso		;ac26
un_canal:		; un canal, el de 0xC034
	ld l,034h		;ac28   ; HL = 0xC034
	dec b			;ac2a   ; uno
mira_peso:		; el que suena en el canal...
	ld a,(hl)			;ac2b   ; lo que suena
	and 07fh		;ac2c   ; su peso, 7 bits
	ld e,a			;ac2e
	ld a,c			;ac2f   ; el nuevo
	and 07fh		;ac30
	cp e			;ac32   ; contra el que suena...
	ret c			;ac33   ; ...pesa menos: nada
	add a,a			;ac34   ; 2 bytes por sonido
	ld de,0af91h		;ac35   ; la tabla de los sonidos
	add a,e			;ac38
	ld e,a			;ac39
	jr nc,L_AC3D		;ac3a
	inc d			;ac3c
L_AC3D:
	dec hl			;ac3d   ; HL = +0 del canal
	dec hl			;ac3e
monta_canal:		; los bytes de arranque de cada canal: cuenta 1, el sonido y la direccion de sus ordenes; +10 a cero
	ld (hl),001h		;ac3f   ; +0: cuenta 1
	inc hl			;ac41
	inc hl			;ac42
	ld (hl),c			;ac43   ; +2: el sonido
	inc hl			;ac44
	ld a,(de)			;ac45   ; +3 y +4: la direccion de sus ordenes
	ld (hl),a			;ac46
	inc hl			;ac47
	inc de			;ac48
	ld a,(de)			;ac49
	ld (hl),a			;ac4a
	ld a,006h		;ac4b   ; +10...
	add a,l			;ac4d
	ld l,a			;ac4e
	jr nc,monta_canal_b		;ac4f
	inc h			;ac51
monta_canal_b:		; ...a cero (las vueltas) y al canal siguiente (+0x11)
	xor a			;ac52   ; cero
	ld (hl),a			;ac53
	ld a,007h		;ac54   ; el canal siguiente
	add a,l			;ac56
	ld l,a			;ac57
	jr nc,L_AC5B		;ac58
	inc h			;ac5a
L_AC5B:
	inc de			;ac5b   ; la entrada siguiente
	djnz monta_canal		;ac5c   ; los canales del sonido
	ret			;ac5e
wrtpsg:		; el registro A del PSG con E, por los puertos 0xA0 y 0xA1 (WRTPSG, sin la BIOS)
	di			;ac5f   ; sin interrupciones
	out (0a0h),a		;ac60   ; el registro
	push af			;ac62
	ld a,e			;ac63   ; el valor
	out (0a1h),a		;ac64   ; al PSG
	ei			;ac66
	pop af			;ac67
	ret			;ac68

; ----------------------------------------------------------------------
; UN CANAL ES UNA FICHA DE 0x11 BYTES Y UN FLUJO DE MANDOS
; de 0x11 bytes cada una: el byte 0 es la cuenta atras de la nota que
; suena, el 1 lo que dura, el 2 el modo, los 3 y 4 por donde va su flujo
; de mandos, el 5 los interruptores -tono, ruido y envolvente-, el 6 el
; salto de octava, del 7 al 9 el volumen y su caida, el 0x0B la unidad de
; tiempo, el 0x0C el sostenido, el 0x0D y el 0x0E los tiempos de la
; envolvente, y el 0x0F y el 0x10 el ultimo periodo escrito. Todo lo que
; suena sale de leer esos flujos byte a byte.
; ----------------------------------------------------------------------
repite_el_flujo:		; La orden 0xFE: la palabra de detras dice adonde se vuelve, y el byte 10 cuenta las vueltas dadas
	inc hl			;ac69   ; El byte 10: las vueltas que lleva
	ld a,(ix+00ah)		;ac6a
	inc a			;ac6d
	cp (hl)			;ac6e   ; Contra las que pide la orden
	jr z,ya_ha_dado_las_vueltas		;ac6f
	jp m,L_AC75		;ac71
	dec a			;ac74
L_AC75:
	ld (ix+00ah),a		;ac75   ; Una vuelta mas
	inc hl			;ac78
	ld a,(hl)			;ac79   ; Y el flujo se vuelve adonde diga la palabra
	ld (ix+003h),a		;ac7a
	inc hl			;ac7d
	ld a,(hl)			;ac7e
	ld (ix+004h),a		;ac7f
	jr L_AC8D		;ac82
ya_ha_dado_las_vueltas:		; El contador a cero y el flujo sigue por detras de la orden
	inc hl			;ac84
	inc hl			;ac85
	xor a			;ac86
	ld (ix+00ah),a		;ac87   ; Las vueltas, a cero
	call guarda_el_puntero		;ac8a
L_AC8D:
	inc (ix+000h)		;ac8d   ; El byte 0 sube uno: la nota de ahora se acaba ya
	jp anda_un_canal		;ac90
pon_la_mezcla:		; Arma el registro 7 del PSG: por cada canal, si suena tono, si suena ruido, o ninguno
	ld a,(0c043h)		;ac93   ; 0xC043: la mezcla de ahora
	ld e,a			;ac96
	ld a,(ix+005h)		;ac97   ; Los dos bits bajos del byte 5: tono y ruido
	and 003h		;ac9a
	ld d,a			;ac9c
	ld a,c			;ac9d   ; El numero de canal
	cp 001h		;ac9e
	jr z,L_ACA3		;aca0
	dec a			;aca2
L_ACA3:
	ld b,a			;aca3
	bit 1,d		;aca4   ; El bit 1: el ruido de este canal
	call z,enciende_ese_bit		;aca6
	bit 1,d		;aca9
	call nz,apaga_ese_bit		;acab
	ld a,b			;acae
	rlca			;acaf   ; Tres bits mas arriba estan los del ruido
	rlca			;acb0
	rlca			;acb1
	bit 0,d		;acb2   ; Y el bit 0: su tono
	call z,enciende_ese_bit		;acb4
	bit 0,d		;acb7
	call nz,apaga_ese_bit		;acb9
L_ACBC:
	ld (0c043h),a		;acbc   ; La mezcla nueva, apuntada
	ld e,a			;acbf
	ld a,007h		;acc0   ; El registro 7 del PSG
	jp wrtpsg		;acc2
apaga_ese_bit:		; El bit puesto a cero: ese canal suena
	cpl			;acc5
	and e			;acc6
	ld e,a			;acc7
	ret			;acc8
enciende_ese_bit:		; El bit puesto a uno: ese canal calla
	or e			;acc9
	ld e,a			;acca
	ret			;accb
L_ACCC:
	ld a,(0c047h)		;accc   ; 0xC047: con el efecto de ruido en marcha, manda el
	or a			;accf
	jp z,devuelve_los_registros		;acd0
	ld a,001h		;acd3   ; 0xC04C a uno: al acabar hay que devolver los registros
	ld (0c04ch),a		;acd5
	ld e,0b8h		;acd8   ; Mezcla 0xB8: los tres tonos callados y el ruido en C
	ld a,007h		;acda
	call wrtpsg		;acdc
	ld hl,0c048h		;acdf   ; 0xC048: el primer cuadro del efecto
	ld a,(hl)			;ace2
	or a			;ace3
	jr z,anda_el_efecto_de_ruido		;ace4
	ld (hl),000h		;ace6
	inc hl			;ace8
	ld (hl),007h		;ace9
	inc hl			;aceb
	ld (hl),005h		;acec
	inc hl			;acee
	ld (hl),010h		;acef
	call calla_los_canales		;acf1   ; Los tres canales callados...
	ld e,0d6h		;acf4   ; ...y el periodo 0xD6 en A y B
pon_tono_a_y_b:		; Escribe los registros 0, 2, 1 y 3 del PSG: los periodos de los canales A y B.
	xor a			;acf6
	call wrtpsg		;acf7   ; registro 0
	inc e			;acfa
	ld a,002h		;acfb   ; registro 2
	call wrtpsg		;acfd
	ld e,000h		;ad00
	ld a,001h		;ad02
	call wrtpsg		;ad04   ; registro 1
	ld a,003h		;ad07
	jp wrtpsg		;ad09
anda_el_efecto_de_ruido:		; Baja las dos cuentas del efecto: la de dentro le va quitando volumen y la de fuera le cambia el registro de ruido
	ld a,(0c04ah)		;ad0c   ; 0xC04A: solo con el efecto puesto
	or a			;ad0f
	ret z			;ad10
	inc hl			;ad11
	dec (hl)			;ad12   ; La cuenta de dentro
	jr z,pasa_de_paso_el_ruido		;ad13
	ld a,(hl)			;ad15
	and 001h		;ad16   ; Un cuadro de cada dos
	ret nz			;ad18
	ld a,(0c04bh)		;ad19   ; 0xC04B: un escalon menos de volumen
	dec a			;ad1c
	ld (0c04bh),a		;ad1d
	ld e,a			;ad20
	jp L_AD4D		;ad21
pasa_de_paso_el_ruido:		; Agotada la cuenta de fuera, el efecto pasa al registro siguiente de 0xAD42; al acabarse, los canales callan
	inc hl			;ad24
	dec (hl)			;ad25   ; La cuenta de fuera
	jp z,calla_los_canales		;ad26   ; Y con ella agotada, se acabo el efecto
	ld a,(hl)			;ad29
	dec hl			;ad2a
	ld (hl),006h		;ad2b   ; Seis cuadros para el paso siguiente
	dec a			;ad2d
	ld e,a			;ad2e
	ld d,000h		;ad2f
	ld hl,0ad42h		;ad31   ; La tabla de 0xAD42: el periodo de cada paso
	add hl,de			;ad34
	ld e,(hl)			;ad35
	call pon_tono_a_y_b		;ad36
	ld a,00fh		;ad39   ; Y el volumen vuelve a 0x0F
	ld (0c04bh),a		;ad3b
	ld e,a			;ad3e
	jp L_AD4D		;ad3f

; ----------------------------------------------------------------------
; DATOS registros_del_ruido: Cuatro bytes que 0xAD31 indexa con `ld hl,0xAD42
;   / add hl,de / ld e,(hl)`: el valor que se le pasa al PSG en cada paso del
;   efecto.
;   0xad42..0xad46  (4 bytes)
DATA_registros_del_ruido:
	defb 06bh,08eh,0aah,08eh	; ad42

; ======================================================================
; CODIGO 0xad46..0xaf87  (577 bytes)
; ======================================================================


calla_los_canales:		; Pone E a cero y cae en 0xAD4D, o sea deja a cero el volumen de los tres canales.
	ld e,000h		;ad46   ; Volumen cero
	ld a,00ah		;ad48   ; El registro 10: el volumen de C
	call wrtpsg		;ad4a
L_AD4D:
	ld a,009h		;ad4d
	call wrtpsg		;ad4f
	dec a			;ad52
	jp wrtpsg		;ad53
devuelve_los_registros:		; Al acabarse el efecto de ruido, los cuatro periodos y los tres volumenes vuelven a lo que tenian los canales
	ld a,(0c04ch)		;ad56   ; 0xC04C: solo si el efecto habia pisado los registros
	or a			;ad59
	jp z,L_AD97		;ad5a
	xor a			;ad5d   ; Y ya no hay nada que devolver
	ld (0c04ch),a		;ad5e
	ld hl,0c01fh		;ad61   ; Los periodos guardados en las fichas
	ld e,(hl)			;ad64
	call wrtpsg		;ad65   ; al PSG
	inc hl			;ad68
	inc a			;ad69
	ld e,(hl)			;ad6a
	call wrtpsg		;ad6b   ; al PSG
	ld hl,0c030h		;ad6e
	inc a			;ad71
	ld e,(hl)			;ad72
	call wrtpsg		;ad73   ; al PSG
	inc hl			;ad76
	inc a			;ad77
	ld e,(hl)			;ad78
	call wrtpsg		;ad79   ; al PSG
	ld a,(0c018h)		;ad7c   ; el mezclador guardado
	ld e,a			;ad7f
	ld a,008h		;ad80
	call wrtpsg		;ad82
	ld a,(0c029h)		;ad85
	ld e,a			;ad88
	ld a,009h		;ad89
	call wrtpsg		;ad8b
	ld a,(0c03ah)		;ad8e
	ld e,a			;ad91
	ld a,00ah		;ad92
	call wrtpsg		;ad94
L_AD97:
	ld a,(0c043h)		;ad97   ; Y la mezcla que hubiera
	call L_ACBC		;ad9a
anda_los_tres_canales:		; Las tres fichas de 0x11 bytes de 0xC010, una detras de otra
	ld c,001h		;ad9d   ; El canal A: registro 1
	ld ix,0c010h		;ad9f   ; 0xC010: la primera ficha
	ld hl,0c044h		;ada3   ; 0xC044: la cuenta de callar
	ld a,(hl)			;ada6
	or a			;ada7
	jr z,L_ADCD		;ada8
	inc hl			;adaa
	dec (hl)			;adab
	jr nz,L_ADCD		;adac
	ld (hl),060h		;adae   ; 0x60 cuadros por paso
	inc hl			;adb0
	inc (hl)			;adb1
	ld a,006h		;adb2   ; Seis pasos y se calla del todo
	cp (hl)			;adb4
	jr nz,L_ADCD		;adb5
	ld a,(ix+002h)		;adb7
	cp 0a9h		;adba   ; El canal que lleva el 0xA9 tiene ficha aparte
	jr nz,L_ADC2		;adbc
	ld (ix+024h),000h		;adbe
L_ADC2:
	xor a			;adc2
	ld (hl),a			;adc3
	ld (0c044h),a		;adc4
	ld (ix+002h),a		;adc7
	ld (ix+013h),a		;adca
L_ADCD:
	exx			;adcd
	ld b,003h		;adce
	ld de,00011h		;add0   ; 0x11 bytes: la ficha siguiente
L_ADD3:
	exx			;add3
	ld a,(ix+002h)		;add4   ; El byte 2 a cero: este canal no suena
	or a			;add7
	jr nz,L_ADDF		;add8
	call calla_este_canal		;adda
	jr L_ADE2		;addd
L_ADDF:
	call anda_un_canal		;addf
L_ADE2:
	inc c			;ade2   ; Dos registros de PSG por canal
	inc c			;ade3
	exx			;ade4
	add ix,de		;ade5
	djnz L_ADD3		;ade7
	ret			;ade9
anda_un_canal:		; El interprete de un canal: saca el siguiente mando del flujo que apunta (IX+3, IX+4). 0xFE y los codigos por encima son ordenes; los de abajo, nota y duracion.
	ld a,(ix+002h)		;adea   ; El byte 2: el modo
	bit 7,a		;aded   ; Con el bit 7 puesto, el canal va por otro lado
	jp nz,anda_el_canal_de_melodia		;adef
	dec (ix+000h)		;adf2   ; El byte 0: los cuadros que le quedan a la nota
	ret nz			;adf5
L_ADF6:
	ld l,(ix+003h)		;adf6   ; Los bytes 3 y 4: por donde va el flujo
	ld h,(ix+004h)		;adf9
	ld a,(hl)			;adfc   ; El byte de mando del canal.
	cp 0feh		;adfd   ; 0xFE es la orden que salta al principio del banco.
	jp z,repite_el_flujo		;adff
	jp nc,calla_este_canal		;ae02   ; Y por encima de 0xFE, el canal se calla
	ld a,(ix+002h)		;ae05
	bit 7,a		;ae08   ; El bit 7 del modo
	ld a,(hl)			;ae0a
	jp nz,lee_el_mando_de_melodia		;ae0b
	and 0f0h		;ae0e   ; Los mandos 0x2x son los interruptores
	cp 020h		;ae10
	jr nz,L_AE40		;ae12
	ld a,(hl)			;ae14
	ld (ix+005h),a		;ae15   ; El byte 5: tono, ruido y envolvente
	inc hl			;ae18
	ld a,(hl)			;ae19
	ld (ix+001h),a		;ae1a   ; Y el byte 1: la duracion
	inc hl			;ae1d
	ld a,(ix+005h)		;ae1e
	cp 020h		;ae21   ; El 0x20 pelado no lleva nada detras
	jr nz,L_AE2A		;ae23
	dec hl			;ae25
	ld b,000h		;ae26
	jr pon_la_nota		;ae28
L_AE2A:
	bit 3,(ix+005h)		;ae2a   ; El bit 3 del byte 5: lleva envolvente
	jr z,L_AE40		;ae2e
	ld a,(hl)			;ae30   ; el periodo de la envolvente, bajo...
	ld e,a			;ae31
	ld a,00ch		;ae32   ; ...registro 12
	call wrtpsg		;ae34
	inc hl			;ae37
	ld a,(hl)			;ae38   ; y el alto...
	ld e,a			;ae39
	ld a,00bh		;ae3a   ; ...registro 11
	call wrtpsg		;ae3c
	inc hl			;ae3f
L_AE40:
	ld a,(hl)			;ae40   ; El mando 0x1x: el periodo del ruido
	and 0f0h		;ae41
	cp 010h		;ae43
	jr nz,L_AE52		;ae45
	ld a,(hl)			;ae47
	and 00fh		;ae48   ; Su nibble bajo, por dos
	add a,a			;ae4a
	ld e,a			;ae4b
	ld a,006h		;ae4c
	call wrtpsg		;ae4e
	inc hl			;ae51
L_AE52:
	ld a,(hl)			;ae52   ; El nibble alto: la nota
	and 0f0h		;ae53
	ld b,a			;ae55
	xor (hl)			;ae56   ; Y el bajo, con el byte de detras: el periodo
	ld d,a			;ae57
	inc hl			;ae58
	ld e,(hl)			;ae59
pon_la_nota:		; Escribe el periodo en los dos registros del canal y arranca la cuenta de la nota
	call guarda_el_puntero		;ae5a
	ex de,hl			;ae5d
	call L_AF59		;ae5e
	ld a,b			;ae61
	rrca			;ae62   ; El nibble alto, abajo: el volumen
	rrca			;ae63
	rrca			;ae64
	rrca			;ae65
	ld h,a			;ae66
	ld a,(ix+001h)		;ae67
	ld (ix+000h),a		;ae6a   ; (IX+1) es la duracion, y se recarga en (IX+0), que es la cuenta atras.
	jr escribe_volumen_y_mezcla		;ae6d
calla_este_canal:		; El byte 2 a cero, sin dibujo y sin interruptores
	xor a			;ae6f   ; El byte 2 a cero: el canal no suena
	ld (ix+002h),a		;ae70
	ld (ix+00ch),a		;ae73
	ld h,a			;ae76
	ld (ix+005h),a		;ae77
	jr escribe_volumen_y_mezcla		;ae7a
baja_un_escalon_mas:		; Un escalon de mas en la caida
	dec (ix+009h)		;ae7c
baja_el_volumen:		; El byte 8 baja de uno en uno hasta cero
	ld a,(ix+008h)		;ae7f   ; El byte 8: el volumen de ahora
	dec a			;ae82
	ret m			;ae83   ; Por debajo de cero ya no
	ld (ix+008h),a		;ae84
	ld h,a			;ae87
escribe_volumen_y_mezcla:		; La mezcla, y el volumen del canal -o la envolvente, si la lleva-
	call pon_la_mezcla		;ae88   ; La mezcla, por si ha cambiado
	ld a,c			;ae8b   ; El registro de volumen de este canal: 8, 9 o 10
	rrca			;ae8c
	add a,088h		;ae8d
	ld d,a			;ae8f
	bit 3,(ix+005h)		;ae90   ; El bit 3 del byte 5: lleva envolvente
	jr z,L_AE9F		;ae94
	ld e,h			;ae96
	ld a,00dh		;ae97   ; El registro 13: la forma de la envolvente
	call wrtpsg		;ae99
	ld a,010h		;ae9c
	ld h,a			;ae9e
L_AE9F:
	ld a,d			;ae9f
	ld e,h			;aea0
	jp wrtpsg		;aea1
anda_el_canal_de_melodia:		; Con el bit 7 del modo puesto, la nota ademas se va apagando sola: el byte 9 dice cuando empieza a caer
	dec (ix+000h)		;aea4   ; Los cuadros que le quedan a la nota
	jp z,L_ADF6		;aea7   ; Agotada, al mando siguiente
	dec (ix+009h)		;aeaa   ; El byte 9: cuando empieza a caer
	ld a,(ix+009h)		;aead
	cp (ix+000h)		;aeb0
	jr nz,baja_un_escalon_mas		;aeb3
	ld e,a			;aeb5
	ld a,(ix+00eh)		;aeb6   ; El byte 14: el suelo de la caida
	cp e			;aeb9
	ld a,e			;aeba
	jr nc,baja_el_volumen		;aebb
	ret			;aebd
lee_el_mando_de_melodia:		; Los mandos 0xDx, 0xFx y 0xEx ajustan tiempo, volumen, envolvente y octava; el ultimo nibble es la nota
	ld a,(hl)			;aebe   ; El mando 0xDx: la unidad de tiempo
	and 0f0h		;aebf
	cp 0d0h		;aec1
	ld a,(hl)			;aec3
	jr nz,L_AECD		;aec4
	and 00fh		;aec6
	ld (ix+00bh),a		;aec8   ; El byte 11: lo que dura una figura
	inc hl			;aecb
	ld a,(hl)			;aecc
L_AECD:
	cp 0f0h		;aecd   ; El mando 0xFx: el volumen
	jr c,L_AEEB		;aecf
	and 00fh		;aed1
	inc a			;aed3
	inc a			;aed4
	ld (ix+007h),a		;aed5   ; El byte 7: el volumen de partida
	inc hl			;aed8
	ld a,(hl)			;aed9
	and 0f0h		;aeda   ; Y el byte de detras trae los dos tiempos
	rrca			;aedc
	rrca			;aedd
	rrca			;aede
	rrca			;aedf
	ld (ix+00dh),a		;aee0   ; El nibble alto, al byte 13...
	ld a,(hl)			;aee3
	and 00fh		;aee4   ; ...y el bajo, al 14
	ld (ix+00eh),a		;aee6
	inc hl			;aee9
	ld a,(hl)			;aeea
L_AEEB:
	cp 0e0h		;aeeb   ; El mando 0xEx: sostenido u octava
	jr c,L_AF00		;aeed
	and 00fh		;aeef
	bit 3,a		;aef1   ; El bit 3: sostenido
	jr z,L_AEFB		;aef3
	ld (ix+00ch),a		;aef5   ; El byte 12: medio tono mas
	inc hl			;aef8
	jr lee_el_mando_de_melodia		;aef9
L_AEFB:
	ld (ix+006h),a		;aefb   ; Y si no, el byte 6: el salto de octava
	inc hl			;aefe
	ld a,(hl)			;aeff
L_AF00:
	and 00fh		;af00   ; El nibble bajo: cuantas figuras dura
	ld b,a			;af02
	ld a,(ix+00bh)		;af03
	jr z,L_AF0D		;af06
L_AF08:
	add a,(ix+00bh)		;af08   ; La unidad de tiempo, sumada tantas veces
	djnz L_AF08		;af0b
L_AF0D:
	ld (ix+001h),a		;af0d   ; El byte 1: lo que dura la nota
	ld a,(hl)			;af10
	call guarda_el_puntero		;af11
	and 0f0h		;af14   ; El nibble alto: la nota
	rrca			;af16
	rrca			;af17
	rrca			;af18
	rrca			;af19
	ld b,a			;af1a
	sub 00ch		;af1b   ; La nota 0x0C es el silencio
	jr z,L_AF32		;af1d
	ld e,(ix+007h)		;af1f
	ld a,(0c044h)		;af22   ; 0xC044: callando, el volumen baja de golpe
	or a			;af25
	ld a,e			;af26
	jr z,L_AF32		;af27
	ld a,(0c046h)		;af29
	ld d,a			;af2c
	ld a,e			;af2d
	sub d			;af2e
	jr nc,L_AF32		;af2f
	xor a			;af31
L_AF32:
	ld (ix+008h),a		;af32   ; El byte 8: el volumen de ahora
	ld d,a			;af35
	ld e,(ix+001h)		;af36
	ld (ix+000h),e		;af39   ; El byte 0: la cuenta atras de la nota
	ld a,(ix+00dh)		;af3c   ; Y el byte 9: cuando empieza a caer
	add a,e			;af3f
	ld (ix+009h),a		;af40
	ld a,b			;af43
	ld hl,0af87h		;af44   ; La tabla de 0xAF87: el periodo de las doce notas
	add a,l			;af47
	ld l,a			;af48
	jr nc,L_AF4C		;af49
	inc h			;af4b
L_AF4C:
	ld l,(hl)			;af4c
	ld h,000h		;af4d
	ld a,(ix+006h)		;af4f   ; El byte 6: cada octava, el periodo por dos
	or a			;af52
	jr z,L_AF59		;af53
	ld b,a			;af55
L_AF56:
	add hl,hl			;af56
	djnz L_AF56		;af57
L_AF59:
	ld a,(ix+00ch)		;af59   ; El byte 12: el sostenido sube uno el periodo
	or a			;af5c
	jr z,L_AF60		;af5d
	inc hl			;af5f
L_AF60:
	ld a,c			;af60   ; El registro alto del canal...
	ld e,h			;af61
	ld (ix+010h),e		;af62
	call wrtpsg		;af65
	ld a,c			;af68
	dec a			;af69
	ld e,l			;af6a
	ld (ix+00fh),e		;af6b
	call wrtpsg		;af6e
	ld a,(ix+002h)		;af71   ; El bit 7 del modo: en melodia, se sigue por otro lado
	bit 7,a		;af74
	ret z			;af76
	ld h,d			;af77
	ld (ix+005h),002h		;af78   ; El byte 5 a dos: solo tono
	jp escribe_volumen_y_mezcla		;af7c
guarda_el_puntero:		; Deja en (IX+3, IX+4) por donde se ha quedado el flujo del canal.
	inc hl			;af7f
	ld (ix+003h),l		;af80
	ld (ix+004h),h		;af83
	ret			;af86

; ----------------------------------------------------------------------
; DATOS rom_0F779: de la ROM de Nemesis, 0x0F779-0x103F2 (banco 7, en el
;   cartucho p07:9779): 1502 de 3193 bytes iguales; alli, datos_de_sonido,
;   sonido_continuacion, relleno
;   0xaf87..0xbc00  (3193 bytes)
DATA_rom_0F779:
	defb 06bh,065h,05fh,05ah,055h,050h,04ch,047h,043h,040h	; af87  ke_ZUPLGC@
	defb 03ch,039h,0b5h,0b0h,0b5h,0b0h,0e0h,0b0h,000h,0bch	; af91  <9........
	defb 08eh,0b0h,0edh,0b0h,0fch,0b0h,035h,0b1h,01dh,0bch	; af9b  ......5...
	defb 04ch,0b1h,02fh,0bch,000h,0bch,089h,0b1h,0a4h,0b1h	; afa5  L./.......
	defb 031h,0b0h,000h,0bch,041h,0b2h,0deh,0b1h,076h,0b2h	; afaf  1...A...v.
	defb 0bah,0b2h,0fbh,0b2h,000h,0bch,0ddh,0bch,000h,0bch	; afb9  ..........
	defb 0a8h,0bch,000h,0bch,083h,0bch,000h,0bch,09bh,0bch	; afc3  ..........
	defb 04ah,0bch,0e8h,0bch,000h,0bch,071h,0bch,062h,0bch	; afcd  J.....q.b.
	defb 073h,0beh,045h,0bch,075h,0beh,000h,0bch,0c9h,0bch	; afd7  s.E.u.....
	defb 08fh,0bdh,000h,0bch,03bh,0bch,049h,0bch,0f7h,0b3h	; afe1  ......I...
	defb 090h,0b4h,0f6h,0b4h,000h,0bch,07ah,0bch,034h,0bdh	; afeb  ......z.4.
	defb 01ah,0b3h,065h,0b3h,0aah,0b3h,011h,0b5h,08fh,0b5h	; aff5  ..e.......
	defb 0afh,0b5h,082h,0bch,0a5h,0bch,0c8h,0bch,0c2h,0b5h	; afff  ..........
	defb 02dh,0b6h,098h,0b6h,003h,0b7h,046h,0b7h,089h,0b7h	; b009  -.....F...
	defb 0cdh,0b7h,042h,0b8h,06bh,0b8h,0a8h,0b8h,008h,0b9h	; b013  ..B.k.....
	defb 068h,0b9h,0d4h,0b9h,057h,0bah,0dah,0bah,067h,0bbh	; b01d  h...W...g.
	defb 098h,0bbh,0cch,0bbh,0ech,0bbh,0ech,0bbh,0ech,0bbh	; b027  ..........
	defb 022h,001h,0f0h,020h,0f0h,0a0h,0f1h,010h,0f1h,070h	; b031  ".. .....p
	defb 0f1h,0c0h,0f2h,000h,0f2h,030h,0f2h,050h,0f2h,060h	; b03b  .....0.P.`
	defb 0e0h,060h,0e0h,0a0h,0e1h,010h,0e1h,070h,0e1h,0c0h	; b045  .`.....p..
	defb 0e2h,000h,0e2h,030h,0e2h,050h,0e2h,060h,0c0h,060h	; b04f  ...0.P.`.`
	defb 0c0h,0a0h,0c1h,010h,0c1h,070h,0c1h,0c0h,0c2h,000h	; b059  .....p....
	defb 0c2h,030h,0c2h,050h,0c2h,060h,0d0h,060h,0d0h,0a0h	; b063  .0.P.`.`..
	defb 0d1h,010h,0d1h,070h,0d1h,0c0h,0d2h,000h,0d2h,030h	; b06d  ...p.....0
	defb 0d2h,050h,0d2h,060h,0c0h,060h,0c0h,0a0h,0c1h,010h	; b077  .P.`.`....
	defb 0c1h,070h,0c1h,0c0h,0c2h,000h,0c2h,030h,0c2h,050h	; b081  .p.....0.P
	defb 0c2h,060h,0ffh,022h,001h,0f0h,040h,0f0h,0c0h,0f1h	; b08b  .`."..@...
	defb 040h,0f1h,0c0h,0f2h,040h,0f2h,0c0h,0e0h,040h,0e1h	; b095  @...@...@.
	defb 000h,0e1h,0c0h,0e2h,080h,0e3h,040h,0d0h,040h,0d1h	; b09f  ......@.@.
	defb 040h,0d2h,040h,0d3h,040h,0c0h,040h,0c1h,0c0h,0c3h	; b0a9  @.@.@.@...
	defb 040h,0ffh,022h,001h,0c0h,050h,0c0h,054h,0c0h,058h	; b0b3  @."..P.T.X
	defb 0c0h,060h,0b0h,054h,0b0h,058h,0b0h,060h,0c0h,050h	; b0bd  .`.T.X.`.P
	defb 0c0h,054h,0c0h,058h,0c0h,060h,0b0h,054h,0b0h,058h	; b0c7  .T.X.`.T.X
	defb 0b0h,060h,0a0h,058h,0a0h,060h,090h,058h,090h,060h	; b0d1  .`.X.`.X.`
	defb 080h,060h,070h,060h,0ffh,02ah,003h,000h,008h,0e0h	; b0db  .`p`.*....
	defb 012h,0e0h,010h,0e0h,00eh,0e0h,00ch,0ffh,022h,001h	; b0e5  ........".
	defb 0f0h,020h,080h,060h,0f0h,020h,080h,060h,0c0h,020h	; b0ef  . .`. .`.
	defb 040h,060h,0ffh,022h,001h,0f1h,0ach,0f1h,0e1h,0f2h	; b0f9  @`."......
	defb 03ah,0f1h,03fh,0f1h,067h,0f1h,0abh,0f1h,00fh,0f0h	; b103  :.?.g.....
	defb 0efh,0f1h,01eh,0f0h,0d5h,0f0h,06ah,0f0h,065h,0f0h	; b10d  ......j.e.
	defb 06ah,0f0h,065h,0f0h,0a9h,0f0h,08fh,0f0h,054h,0f0h	; b117  j.e.....T.
	defb 054h,0f0h,054h,0f0h,0d6h,0f0h,0cah,0f0h,0beh,0f0h	; b121  T.T.......
	defb 0b4h,0f0h,0aah,0e0h,06bh,0e0h,035h,0e0h,06bh,0ffh	; b12b  ....k.5.k.
	defb 022h,002h,0d0h,040h,0d0h,050h,0d0h,070h,0d0h,0a0h	; b135  "..@.P.p..
	defb 0c0h,040h,0c0h,050h,0c0h,070h,0b0h,030h,0b0h,040h	; b13f  .@.P.p.0.@
	defb 0a0h,030h,0ffh,022h,001h,0f0h,080h,0e1h,000h,0f1h	; b149  .0."......
	defb 080h,0f2h,000h,0d1h,000h,0e2h,080h,0e3h,000h,0d1h	; b153  ..........
	defb 000h,0d3h,080h,0d4h,000h,0d1h,000h,0c4h,080h,0d1h	; b15d  ..........
	defb 000h,0c5h,000h,0e1h,080h,0e1h,040h,0d1h,000h,0d0h	; b167  ......@...
	defb 0c0h,0c0h,080h,0c0h,040h,0b0h,020h,0d1h,000h,0d0h	; b171  ....@. ...
	defb 0c0h,0c0h,080h,0c0h,040h,0b0h,020h,0c0h,080h,0c0h	; b17b  ....@. ...
	defb 040h,0b0h,020h,0ffh,022h,001h,0f0h,080h,0f1h,000h	; b185  @. .".....
	defb 0e1h,080h,0e2h,000h,0d2h,080h,0d3h,000h,0e1h,080h	; b18f  ..........
	defb 0e1h,040h,0d1h,000h,080h,0c0h,080h,080h,080h,060h	; b199  .@.......`
	defb 0ffh,022h,001h,0f0h,020h,0f0h,0a0h,0f1h,010h,0f1h	; b1a3  .".. .....
	defb 070h,0e1h,0c0h,0e2h,000h,0e2h,030h,0d2h,050h,0d2h	; b1ad  p.....0.P.
	defb 060h,023h,002h,01dh,0f2h,080h,0e3h,080h,0d4h,080h	; b1b7  `#........
	defb 023h,001h,01fh,0f2h,080h,0d3h,080h,0b4h,080h,023h	; b1c1  #........#
	defb 006h,01fh,0e3h,000h,0c3h,040h,0a3h,080h,083h,0c0h	; b1cb  .....@....
	defb 074h,000h,064h,040h,054h,080h,044h,0c0h,0ffh,022h	; b1d5  t.d@T.D.."
	defb 001h,0f2h,000h,0f1h,0a0h,0f1h,040h,0f0h,0e0h,0f0h	; b1df  ......@...
	defb 080h,0f0h,060h,0f0h,040h,0f0h,020h,0e2h,000h,0e1h	; b1e9  ..`.@. ...
	defb 0a0h,0e1h,040h,0e0h,0e0h,0e0h,080h,0e0h,060h,0e0h	; b1f3  ..@.....`.
	defb 040h,0e0h,020h,0d2h,000h,0d1h,0a0h,0d1h,040h,0d0h	; b1fd  @. .....@.
	defb 0e0h,0d0h,080h,0d0h,060h,0d0h,040h,0d0h,020h,0c2h	; b207  ....`.@. .
	defb 000h,0c1h,0a0h,0c1h,040h,0c0h,0e0h,0c0h,080h,0c0h	; b211  ....@.....
	defb 060h,0c0h,040h,0c0h,020h,0b2h,000h,0b1h,0a0h,0b1h	; b21b  `.@. .....
	defb 040h,0b0h,0e0h,0b0h,080h,0b0h,060h,0b0h,040h,0b0h	; b225  @.....`.@.
	defb 020h,092h,000h,091h,0a0h,091h,040h,090h,0e0h,090h	; b22f   .....@...
	defb 080h,090h,060h,090h,040h,090h,020h,0ffh,022h,002h	; b239  ..`.@. .".
	defb 0f0h,082h,0f0h,08fh,0f0h,082h,0f0h,08fh,0f0h,082h	; b243  ..........
	defb 0f0h,08fh,022h,001h,0f0h,08ch,0f0h,084h,0f0h,08ch	; b24d  ..".......
	defb 0e0h,080h,0e0h,088h,0e0h,080h,0e0h,078h,0e0h,088h	; b257  .......x..
	defb 0d0h,078h,0d0h,070h,0d0h,078h,0c0h,070h,0c0h,068h	; b261  .x.p.x.p.h
	defb 0c0h,070h,0a0h,068h,0a0h,060h,0a0h,068h,090h,05ch	; b26b  .p.h.`.h.\
	defb 0ffh,023h,001h,018h,0f1h,000h,0f2h,000h,0f3h,000h	; b275  .#........
	defb 0e4h,000h,0e5h,000h,0e6h,000h,0d7h,000h,0c8h,000h	; b27f  ..........
	defb 023h,001h,01fh,0f6h,000h,0f2h,080h,0f3h,000h,0e3h	; b289  #.........
	defb 080h,0e4h,000h,0e4h,080h,0d5h,000h,0d5h,080h,023h	; b293  .........#
	defb 006h,01fh,0f3h,000h,0f3h,040h,0e3h,080h,0e3h,0c0h	; b29d  .....@....
	defb 0d4h,000h,0c4h,040h,0c4h,080h,0b4h,0c0h,0a5h,000h	; b2a7  ...@......
	defb 095h,040h,085h,080h,075h,0c0h,066h,000h,0ffh,022h	; b2b1  .@..u.f.."
	defb 005h,0f0h,054h,022h,002h,0f0h,090h,022h,005h,0f0h	; b2bb  ..T"..."..
	defb 054h,022h,002h,0f0h,090h,022h,005h,0f0h,054h,022h	; b2c5  T"..."..T"
	defb 002h,0f0h,090h,022h,005h,0e0h,054h,022h,002h,0e0h	; b2cf  ..."..T"..
	defb 090h,022h,005h,0d0h,054h,022h,002h,0d0h,090h,022h	; b2d9  ."..T"..."
	defb 005h,0c0h,054h,022h,002h,0c0h,090h,022h,005h,0b0h	; b2e3  ..T"..."..
	defb 054h,022h,002h,0b0h,090h,022h,005h,0a0h,054h,022h	; b2ed  T"..."..T"
	defb 002h,0a0h,090h,0ffh,022h,005h,0f0h,0ddh,0f0h,01dh	; b2f7  ....".....
	defb 0e0h,0ddh,0e0h,01dh,0d0h,0ddh,0d0h,01dh,0b0h,0ddh	; b301  ..........
	defb 0b0h,01dh,090h,0ddh,090h,01dh,070h,0ddh,070h,01dh	; b30b  ......p.p.
	defb 060h,0ddh,060h,01dh,0ffh,023h,001h,018h,0f1h,000h	; b315  `.`..#....
	defb 0f2h,000h,0f3h,000h,0e4h,000h,0e5h,000h,0e6h,000h	; b31f  ..........
	defb 0d7h,000h,0d8h,000h,023h,001h,01fh,0f6h,000h,0e2h	; b329  ....#.....
	defb 080h,0e3h,000h,0e3h,080h,0e4h,000h,0e4h,080h,0d5h	; b333  ..........
	defb 000h,0d5h,080h,023h,006h,01fh,0f4h,060h,0f4h,060h	; b33d  ...#...`.`
	defb 0f4h,060h,0f4h,060h,0e4h,060h,0e4h,060h,023h,008h	; b347  .`.`.`.`#.
	defb 01eh,0d4h,080h,0c4h,0c0h,0b5h,000h,0a5h,040h,095h	; b351  ........@.
	defb 080h,085h,0c0h,076h,000h,066h,040h,056h,080h,0ffh	; b35b  ...v.f@V..
	defb 022h,001h,0f2h,000h,0f3h,000h,0f4h,000h,0e5h,000h	; b365  ".........
	defb 0e6h,000h,0e7h,000h,0d8h,000h,0d9h,000h,0f7h,000h	; b36f  ..........
	defb 0e3h,080h,0e4h,000h,0e4h,080h,0e5h,000h,0e5h,080h	; b379  ..........
	defb 0d6h,000h,0d6h,080h,022h,006h,0f5h,060h,0e5h,060h	; b383  ...."..`.`
	defb 0d5h,060h,0c5h,060h,0b5h,060h,0b5h,060h,022h,008h	; b38d  .`.`.`.`".
	defb 0b5h,080h,0a5h,080h,095h,080h,085h,080h,075h,080h	; b397  ........u.
	defb 065h,080h,065h,080h,065h,080h,055h,080h,0ffh,022h	; b3a1  e.e.e.U.."
	defb 001h,0f0h,010h,0f0h,030h,0f0h,050h,0e1h,000h,0e2h	; b3ab  ....0.P...
	defb 000h,0e3h,000h,0d4h,000h,0d5h,000h,0f5h,000h,0e0h	; b3b5  ..........
	defb 080h,0e1h,000h,0e1h,080h,0e2h,000h,0e2h,080h,0d3h	; b3bf  ..........
	defb 000h,0d3h,080h,0f0h,050h,0f0h,080h,0f0h,0c0h,022h	; b3c9  ....P...."
	defb 003h,000h,000h,022h,006h,0e3h,000h,0d3h,000h,0c3h	; b3d3  ..."......
	defb 000h,0b3h,000h,0a3h,000h,022h,008h,0a3h,080h,0a3h	; b3dd  ....."....
	defb 0c0h,094h,000h,084h,040h,074h,080h,064h,0c0h,065h	; b3e7  ....@t.d.e
	defb 000h,055h,040h,045h,080h,0ffh,0d1h,0fbh,033h,0e1h	; b3f1  .U@E....3.
	defb 0c0h,0d4h,041h,0e2h,0c1h,0e1h,041h,063h,0b3h,063h	; b3fb  ..A...Ac.c
	defb 043h,0e2h,0b1h,0e1h,041h,0e2h,0c1h,0e1h,041h,061h	; b405  C...A...Aa
	defb 041h,0e2h,0b1h,0e1h,041h,063h,0b3h,063h,043h,0e2h	; b40f  A...Ac.cC.
	defb 0b1h,0e1h,041h,0e2h,0b1h,0e1h,041h,061h,0feh,003h	; b419  ..A...Aa..
	defb 00fh,0b4h,0d8h,0fch,033h,0e2h,080h,060h,080h,0a1h	; b423  ....3..`..
	defb 0b1h,0a1h,081h,060h,080h,060h,080h,0c0h,080h,060h	; b42d  ...`.`...`
	defb 080h,0a1h,0b1h,0a1h,081h,060h,080h,060h,080h,0c0h	; b437  .....`.`..
	defb 060h,040h,060h,081h,091h,081h,061h,080h,060h,04ah	; b441  `@`...a.`J
	defb 010h,030h,040h,061h,040h,030h,010h,080h,060h,080h	; b44b  .0@a@0..`.
	defb 0a1h,0b1h,0a1h,081h,060h,080h,060h,080h,0c0h,0feh	; b455  ....`.`...
	defb 002h,052h,0b4h,060h,040h,060h,081h,091h,082h,061h	; b45f  .R.`@`...a
	defb 080h,044h,060h,040h,024h,040h,020h,000h,000h,040h	; b469  .D`@$@ ..@
	defb 060h,081h,060h,080h,0a1h,0b1h,0a1h,081h,060h,080h	; b473  `.`.....`.
	defb 060h,080h,0c0h,080h,060h,080h,0a1h,0b1h,0a1h,081h	; b47d  `...`.....
	defb 060h,080h,060h,080h,0c0h,0feh,0ffh,041h,0b4h,0d8h	; b487  `.`....A..
	defb 0fdh,02ch,0e2h,0bdh,0b1h,09dh,091h,07dh,071h,09fh	; b491  .,.....}q.
	defb 0fch,024h,0e3h,0b0h,0b0h,0e2h,040h,040h,0e3h,0b0h	; b49b  .$....@@..
	defb 0b0h,0e2h,040h,040h,0feh,007h,0a3h,0b4h,0e3h,090h	; b4a5  ..@@......
	defb 090h,0e2h,020h,020h,0feh,003h,0adh,0b4h,0e3h,040h	; b4af  ..  .....@
	defb 040h,090h,090h,040h,040h,090h,090h,0feh,004h,0bch	; b4b9  @..@@.....
	defb 0b4h,0e3h,0b0h,0b0h,0e2h,040h,040h,0feh,008h,0c4h	; b4c3  .....@@...
	defb 0b4h,0e3h,090h,090h,0e2h,020h,020h,0feh,003h,0ceh	; b4cd  .....  ...
	defb 0b4h,0e3h,070h,070h,0e2h,000h,000h,0e3h,070h,070h	; b4d7  ..pp....pp
	defb 0e2h,000h,000h,0e3h,050h,050h,0a0h,0a0h,0e3h,050h	; b4e1  ....PP...P
	defb 050h,0a0h,0a0h,030h,030h,080h,080h,0feh,0ffh,09bh	; b4eb  P..00.....
	defb 0b4h,0d4h,0fch,044h,0e0h,041h,0e1h,0b1h,0e0h,041h	; b4f5  ...D.A...A
	defb 063h,0b3h,063h,043h,0e1h,0b1h,0e0h,041h,0e1h,0b1h	; b4ff  c.cC...A..
	defb 0e0h,041h,061h,0feh,004h,0f9h,0b4h,0ffh,0d6h,0fch	; b509  .Aa.......
	defb 022h,0e3h,000h,010h,020h,030h,040h,050h,060h,070h	; b513  "... 0@P`p
	defb 080h,090h,0a0h,0b0h,0e2h,000h,0fbh,012h,0e2h,030h	; b51d  .........0
	defb 0e1h,030h,0e2h,0a0h,0e1h,000h,0feh,002h,025h,0b5h	; b527  .0......%.
	defb 0e2h,070h,0e1h,030h,0e2h,0a0h,0e1h,000h,0e2h,050h	; b531  .p.0.....P
	defb 0e1h,030h,0e2h,0a0h,0e1h,000h,0e2h,030h,0e1h,030h	; b53b  .0.....0.0
	defb 0e2h,0a0h,0e1h,000h,0e2h,050h,0e1h,030h,0e2h,0a0h	; b545  .....P.0..
	defb 0e1h,000h,0e2h,070h,0e1h,030h,0e2h,0a0h,0e1h,000h	; b54f  ...p.0....
	defb 0e2h,050h,0e1h,030h,0e2h,0a0h,0e1h,000h,0fbh,002h	; b559  .P.0......
	defb 070h,070h,050h,070h,070h,070h,050h,0feh,003h,066h	; b563  ppPpppP..f
	defb 0b5h,070h,0a0h,0a0h,080h,0a0h,0a0h,0a0h,080h,0a0h	; b56d  .p........
	defb 0feh,002h,06fh,0b5h,0e2h,030h,0e1h,030h,0e2h,0a0h	; b577  ..o..0.0..
	defb 0e1h,000h,0e2h,050h,0e1h,030h,0e2h,0a0h,0e1h,000h	; b581  ...P.0....
	defb 0feh,0ffh,031h,0b5h,0d6h,0fah,000h,0e2h,000h,010h	; b58b  ..1.......
	defb 020h,030h,040h,050h,060h,070h,080h,090h,0a0h,0b0h	; b595   0@P`p....
	defb 0e1h,000h,0fdh,035h,0e3h,031h,030h,030h,0feh,010h	; b59f  ...5.100..
	defb 0a4h,0b5h,0feh,0ffh,0a1h,0b5h,0d6h,0fch,011h,0e1h	; b5a9  ..........
	defb 000h,010h,020h,030h,040h,050h,060h,070h,080h,090h	; b5b3  .. 0@P`p..
	defb 0a0h,0b0h,0e0h,000h,0ffh,022h,001h,0f0h,020h,0f0h	; b5bd  .....".. .
	defb 0a0h,0f1h,010h,0f1h,070h,0d1h,0c0h,0d2h,000h,0d2h	; b5c7  ....p.....
	defb 030h,0d2h,050h,0d2h,060h,0e0h,060h,0e0h,0a0h,0e1h	; b5d1  0.P.`.`...
	defb 010h,0e1h,070h,0e1h,0c0h,022h,002h,0f2h,000h,0f2h	; b5db  ..p.."....
	defb 030h,0f2h,050h,0f2h,060h,0e0h,060h,0e0h,0a0h,0e1h	; b5e5  0.P.`.`...
	defb 010h,0e1h,070h,0e1h,0c0h,0d2h,000h,0d2h,030h,0d2h	; b5ef  ..p.....0.
	defb 050h,0d0h,060h,0d0h,0a0h,0b1h,010h,0b1h,070h,0b1h	; b5f9  P.`.....p.
	defb 0c0h,0b2h,000h,0b2h,030h,0a0h,060h,0a0h,0a0h,0a1h	; b603  ....0.`...
	defb 010h,0a1h,070h,0a1h,0c0h,092h,000h,090h,060h,090h	; b60d  ..p.....`.
	defb 0a0h,091h,010h,091h,070h,081h,0c0h,080h,060h,080h	; b617  ....p...`.
	defb 0a0h,081h,010h,081h,070h,070h,060h,070h,0a0h,071h	; b621  ....pp`p.q
	defb 010h,0ffh,022h,001h,0f0h,010h,0f0h,050h,0f0h,090h	; b62b  .."....P..
	defb 0f0h,0b8h,0f0h,0e0h,0f1h,000h,0f1h,018h,0f1h,028h	; b635  .........(
	defb 0f1h,030h,0d0h,030h,0d0h,050h,0d0h,090h,0d0h,0b8h	; b63f  .0.0.P....
	defb 0d0h,0e0h,022h,002h,0f1h,000h,0f1h,018h,0f1h,028h	; b649  .."......(
	defb 0f1h,030h,0f0h,030h,0e0h,050h,0e0h,090h,0e0h,0b8h	; b653  .0.0.P....
	defb 0e0h,0e0h,0e1h,000h,0d1h,018h,0d1h,028h,0d0h,030h	; b65d  .......(.0
	defb 0d0h,050h,0d0h,090h,0b0h,0b8h,0b0h,0e0h,0b1h,000h	; b667  .P........
	defb 0b1h,018h,0a0h,030h,0a0h,050h,0a0h,090h,0a0h,0b8h	; b671  ...0.P....
	defb 0a0h,0e0h,091h,000h,090h,030h,090h,050h,090h,090h	; b67b  .....0.P..
	defb 090h,0b8h,080h,0e0h,080h,030h,080h,050h,080h,090h	; b685  .....0.P..
	defb 080h,0b8h,070h,030h,070h,050h,070h,090h,0ffh,022h	; b68f  ..p0pPp.."
	defb 001h,0f0h,040h,0f1h,040h,0f2h,020h,0f2h,0e0h,0d3h	; b699  ..@.@. ...
	defb 080h,0d4h,000h,0d4h,060h,0d4h,0a0h,0d4h,0c0h,0e0h	; b6a3  ....`.....
	defb 0c0h,0e1h,040h,0e2h,020h,0e2h,0e0h,0e3h,080h,022h	; b6ad  ..@. ...."
	defb 002h,0f4h,000h,0f4h,060h,0f4h,0a0h,0f4h,0c0h,0f0h	; b6b7  ....`.....
	defb 0c0h,0e1h,040h,0e2h,020h,0e2h,0e0h,0e3h,080h,0e4h	; b6c1  ..@. .....
	defb 000h,0d4h,060h,0d4h,0a0h,0d0h,0c0h,0d1h,040h,0d2h	; b6cb  ..`.....@.
	defb 020h,0b2h,0e0h,0b3h,080h,0b4h,000h,0b4h,060h,0a0h	; b6d5   .......`.
	defb 0c0h,0a1h,040h,0a2h,020h,0a2h,0e0h,0a3h,080h,094h	; b6df  ..@. .....
	defb 000h,090h,0c0h,091h,040h,092h,020h,092h,0e0h,083h	; b6e9  ....@. ...
	defb 080h,080h,0c0h,081h,040h,082h,020h,082h,0e0h,070h	; b6f3  ....@. ..p
	defb 0c0h,071h,040h,072h,020h,0ffh,022h,001h,0f1h,000h	; b6fd  .q@r ."...
	defb 0f0h,080h,0feh,020h,005h,0b7h,0e1h,000h,0e0h,080h	; b707  ... ......
	defb 0feh,01ch,00dh,0b7h,0d1h,000h,0d0h,080h,0feh,018h	; b711  ..........
	defb 015h,0b7h,0c1h,000h,0c0h,080h,0feh,014h,01dh,0b7h	; b71b  ..........
	defb 0b1h,000h,0b0h,080h,0feh,010h,025h,0b7h,0a1h,000h	; b725  ......%...
	defb 0a0h,080h,0feh,00ch,02dh,0b7h,091h,000h,090h,080h	; b72f  ....-.....
	defb 0feh,008h,035h,0b7h,081h,000h,080h,080h,0feh,004h	; b739  ..5.......
	defb 03dh,0b7h,0ffh,022h,001h,0f0h,080h,0f0h,040h,0feh	; b743  =.."....@.
	defb 020h,048h,0b7h,0e0h,080h,0e0h,040h,0feh,01ch,050h	; b74d   H....@..P
	defb 0b7h,0d0h,080h,0d0h,040h,0feh,018h,058h,0b7h,0c0h	; b757  ....@..X..
	defb 080h,0c0h,040h,0feh,014h,060h,0b7h,0b0h,080h,0b0h	; b761  ..@..`....
	defb 040h,0feh,010h,068h,0b7h,0a0h,080h,0a0h,040h,0feh	; b76b  @..h....@.
	defb 00ch,070h,0b7h,090h,080h,090h,040h,0feh,008h,078h	; b775  .p....@..x
	defb 0b7h,080h,080h,080h,040h,0feh,004h,080h,0b7h,0ffh	; b77f  ....@.....
	defb 021h,001h,010h,0f0h,000h,0f0h,000h,0feh,020h,08ch	; b789  !....... .
	defb 0b7h,0e0h,000h,0e0h,000h,0feh,01ch,094h,0b7h,0d0h	; b793  ..........
	defb 000h,0d0h,000h,0feh,018h,09ch,0b7h,0c0h,000h,0c0h	; b79d  ..........
	defb 000h,0feh,014h,0a4h,0b7h,0b0h,000h,0b0h,000h,0feh	; b7a7  ..........
	defb 010h,0ach,0b7h,0a0h,000h,0a0h,000h,0feh,00ch,0b4h	; b7b1  ..........
	defb 0b7h,090h,000h,090h,000h,0feh,008h,0bch,0b7h,080h	; b7bb  ..........
	defb 000h,080h,000h,0feh,004h,0c4h,0b7h,0ffh,021h,001h	; b7c5  ........!.
	defb 01fh,0f0h,000h,001h,01eh,0f0h,000h,01dh,0f0h,000h	; b7cf  ..........
	defb 01ch,0f0h,000h,01bh,0f0h,000h,01ah,0f0h,000h,019h	; b7d9  ..........
	defb 0f0h,000h,018h,0f0h,000h,021h,005h,017h,0f0h,000h	; b7e3  .....!....
	defb 016h,0f0h,000h,021h,001h,01fh,0f0h,000h,01eh,0f0h	; b7ed  ...!......
	defb 000h,01dh,0f0h,000h,01ch,0f0h,000h,01bh,0f0h,000h	; b7f7  ..........
	defb 01ah,0f0h,000h,019h,0f0h,000h,018h,0f0h,000h,021h	; b801  .........!
	defb 005h,017h,0e0h,000h,016h,0f0h,000h,01fh,0f0h,000h	; b80b  ..........
	defb 01eh,0f0h,000h,01dh,0f0h,000h,01ch,0f0h,000h,01bh	; b815  ..........
	defb 0f0h,000h,01ah,0e0h,000h,019h,0d0h,000h,018h,0c0h	; b81f  ..........
	defb 000h,017h,0b0h,000h,016h,0a0h,000h,015h,090h,000h	; b829  ..........
	defb 014h,080h,000h,013h,070h,000h,012h,070h,000h,011h	; b833  ....p..p..
	defb 060h,000h,060h,000h,0ffh,022h,028h,000h,000h,022h	; b83d  `.`.."(.."
	defb 005h,0f8h,0eeh,022h,00ah,0e8h,0eeh,022h,005h,0d8h	; b847  ..."..."..
	defb 0eeh,022h,00ah,0b9h,0eeh,022h,005h,0a9h,0eeh,022h	; b851  ."..."..."
	defb 00ah,099h,0e9h,022h,005h,079h,0eeh,022h,005h,099h	; b85b  ...".y."..
	defb 0eeh,022h,005h,049h,0eeh,0ffh,022h,028h,000h,000h	; b865  .".I.."(..
	defb 022h,005h,0e0h,018h,022h,00ah,0e0h,018h,022h,005h	; b86f  "..."...".
	defb 0e0h,018h,022h,00ah,0e0h,018h,022h,005h,0e0h,018h	; b879  .."..."...
	defb 022h,00ch,0e0h,018h,022h,002h,0d0h,018h,0d0h,018h	; b883  "...".....
	defb 022h,001h,0c0h,018h,022h,002h,0c0h,018h,0c0h,018h	; b88d  "...".....
	defb 0c0h,018h,0b0h,018h,0b0h,018h,022h,002h,0a0h,018h	; b897  ......"...
	defb 0a0h,018h,022h,001h,0a0h,018h,0ffh,022h,006h,068h	; b8a1  .."....".h
	defb 0eeh,078h,0eeh,022h,007h,088h,0eeh,098h,0eeh,022h	; b8ab  .x."....."
	defb 008h,0a8h,0eeh,0b8h,0eeh,022h,009h,0c8h,0eeh,0d8h	; b8b5  ....."....
	defb 0eeh,022h,00ah,0e8h,0eeh,022h,038h,0d8h,0eeh,022h	; b8bf  ."..."8.."
	defb 00ch,0c8h,0eeh,0ffh,022h,001h,0c1h,040h,0c0h,0a0h	; b8c9  ...."..@..
	defb 0feh,00ch,0cfh,0b8h,0d1h,040h,0d0h,0a0h,0feh,010h	; b8d3  .....@....
	defb 0d7h,0b8h,0f1h,040h,0f0h,0a0h,0feh,01ch,0dfh,0b8h	; b8dd  ...@......
	defb 0d1h,040h,0d0h,0a0h,0feh,018h,0e7h,0b8h,0b1h,040h	; b8e7  .@.......@
	defb 0b0h,0a0h,0feh,010h,0efh,0b8h,091h,040h,090h,0a0h	; b8f1  .......@..
	defb 0feh,008h,0f7h,0b8h,071h,040h,070h,0a0h,0feh,004h	; b8fb  ....q@p...
	defb 0ffh,0b8h,0ffh,022h,006h,070h,020h,080h,020h,022h	; b905  ...".p . "
	defb 007h,090h,020h,0a0h,020h,022h,008h,0b0h,020h,0c0h	; b90f  .. . ".. .
	defb 020h,022h,009h,0d0h,020h,0e0h,020h,022h,00ah,0f0h	; b919   ".. . "..
	defb 020h,022h,038h,0f0h,020h,022h,00ch,0d0h,020h,0ffh	; b923   "8. ".. .
	defb 022h,001h,0c0h,0a0h,0c0h,050h,0feh,00ch,02fh,0b9h	; b92d  "....P../.
	defb 0d0h,0a0h,0d0h,050h,0feh,010h,037h,0b9h,0f0h,0a0h	; b937  ...P..7...
	defb 0f0h,050h,0feh,01ch,03fh,0b9h,0d0h,0a0h,0d0h,050h	; b941  .P..?....P
	defb 0feh,018h,047h,0b9h,0b0h,0a0h,0b0h,050h,0feh,010h	; b94b  ..G....P..
	defb 04fh,0b9h,090h,0a0h,090h,050h,0feh,008h,057h,0b9h	; b955  O....P..W.
	defb 070h,0a0h,070h,050h,0feh,004h,05fh,0b9h,0ffh,021h	; b95f  p.pP.._..!
	defb 006h,011h,070h,000h,012h,080h,000h,021h,007h,013h	; b969  ..p....!..
	defb 090h,000h,014h,0a0h,000h,021h,008h,016h,0b0h,000h	; b973  .....!....
	defb 018h,0c0h,000h,021h,009h,01ah,0d0h,000h,01ch,0e0h	; b97d  ...!......
	defb 000h,021h,00ah,01dh,0f0h,000h,021h,038h,01fh,0f0h	; b987  .!....!8..
	defb 000h,021h,00ch,01fh,0d0h,000h,0ffh,021h,001h,010h	; b991  .!.....!..
	defb 0c0h,000h,0c0h,000h,0feh,00ch,09bh,0b9h,0d0h,000h	; b99b  ..........
	defb 0d0h,000h,0feh,010h,0a3h,0b9h,0f0h,000h,0f0h,000h	; b9a5  ..........
	defb 0feh,01ch,0abh,0b9h,0d0h,000h,0d0h,000h,0feh,018h	; b9af  ..........
	defb 0b3h,0b9h,0b0h,000h,0b0h,000h,0feh,010h,0bbh,0b9h	; b9b9  ..........
	defb 090h,000h,090h,000h,0feh,008h,0c3h,0b9h,070h,000h	; b9c3  ........p.
	defb 070h,000h,0feh,004h,0cbh,0b9h,0ffh,022h,002h,0d0h	; b9cd  p......"..
	defb 000h,0d0h,0f0h,0d0h,000h,0f0h,010h,0f0h,030h,0f0h	; b9d7  ........0.
	defb 060h,0f0h,0a0h,0f0h,0f0h,0f0h,000h,0f0h,0f0h,0f0h	; b9e1  `.........
	defb 000h,0e0h,010h,0e0h,030h,0e0h,060h,0e0h,0a0h,0e0h	; b9eb  ....0.`...
	defb 0f0h,0e0h,000h,0e0h,0f0h,0e0h,000h,0d0h,010h,0d0h	; b9f5  ..........
	defb 030h,0d0h,060h,0d0h,0a0h,0d0h,0f0h,0d0h,000h,0d0h	; b9ff  0.`.......
	defb 0f0h,0d0h,000h,0c0h,010h,0c0h,030h,0c0h,060h,0c0h	; ba09  ......0.`.
	defb 0a0h,0c0h,0f0h,0c0h,000h,0c0h,0f0h,0c0h,000h,0b0h	; ba13  ..........
	defb 010h,0b0h,030h,0b0h,060h,0b0h,0a0h,0b0h,0f0h,0b0h	; ba1d  ..0.`.....
	defb 000h,0b0h,0f0h,0b0h,000h,0a0h,010h,0a0h,030h,0a0h	; ba27  ........0.
	defb 060h,0a0h,0a0h,0a0h,0f0h,0a0h,000h,0a0h,0f0h,0a0h	; ba31  `.........
	defb 000h,090h,010h,090h,030h,090h,060h,090h,0a0h,090h	; ba3b  ....0.`...
	defb 0f0h,090h,000h,090h,0f0h,090h,000h,070h,010h,070h	; ba45  .......p.p
	defb 030h,070h,060h,070h,0a0h,070h,0f0h,0ffh,022h,002h	; ba4f  0p`p.p..".
	defb 0d0h,000h,0d0h,078h,0d0h,000h,0f0h,008h,0f0h,018h	; ba59  ...x......
	defb 0f0h,030h,0f0h,050h,0f0h,078h,0f0h,000h,0f0h,078h	; ba63  .0.P.x...x
	defb 0f0h,000h,0e0h,008h,0e0h,018h,0e0h,030h,0e0h,050h	; ba6d  .......0.P
	defb 0e0h,078h,0e0h,000h,0e0h,078h,0e0h,000h,0d0h,008h	; ba77  .x...x....
	defb 0d0h,018h,0d0h,030h,0d0h,050h,0d0h,078h,0d0h,000h	; ba81  ...0.P.x..
	defb 0d0h,078h,0d0h,000h,0c0h,008h,0c0h,018h,0c0h,030h	; ba8b  .x.......0
	defb 0c0h,050h,0c0h,078h,0c0h,000h,0c0h,078h,0c0h,000h	; ba95  .P.x...x..
	defb 0b0h,008h,0b0h,018h,0b0h,030h,0b0h,050h,0b0h,078h	; ba9f  .....0.P.x
	defb 0b0h,000h,0b0h,078h,0b0h,000h,0a0h,008h,0a0h,018h	; baa9  ...x......
	defb 0a0h,030h,0a0h,050h,0a0h,078h,0a0h,000h,0a0h,078h	; bab3  .0.P.x...x
	defb 0a0h,000h,090h,008h,090h,018h,090h,030h,090h,050h	; babd  .......0.P
	defb 090h,078h,090h,000h,090h,078h,090h,000h,070h,008h	; bac7  .x...x..p.
	defb 070h,018h,070h,030h,070h,050h,070h,078h,0ffh,022h	; bad1  p.p0pPpx."
	defb 001h,0e0h,080h,0e0h,0e0h,0e1h,040h,0e1h,0a0h,0e2h	; badb  ......@...
	defb 000h,0e2h,060h,0f0h,0c0h,0f0h,0e0h,0f1h,000h,0f1h	; bae5  ..`.......
	defb 020h,0f1h,040h,0f1h,060h,0f1h,080h,0f1h,0a0h,0f1h	; baef   .@.`.....
	defb 0c0h,0f1h,0e0h,0f2h,000h,0e0h,0c0h,0e1h,020h,0e1h	; baf9  ........ .
	defb 080h,0e1h,0e0h,0e2h,040h,0e2h,0a0h,0d0h,0c0h,0d0h	; bb03  ....@.....
	defb 0e0h,0d1h,000h,0d1h,020h,0d1h,040h,0d1h,060h,0d1h	; bb0d  .... .@.`.
	defb 080h,0d1h,0a0h,0d1h,0c0h,0d1h,0e0h,0d2h,000h,0c0h	; bb17  ..........
	defb 0c0h,0c1h,020h,0c1h,080h,0c1h,0e0h,0c2h,040h,0c2h	; bb21  .. .....@.
	defb 0a0h,0b0h,0c0h,0b0h,0e0h,0b1h,000h,0b1h,020h,0b1h	; bb2b  ........ .
	defb 040h,0b1h,060h,0b1h,080h,0b1h,0a0h,0b1h,0c0h,0b1h	; bb35  @.`.......
	defb 0e0h,0b2h,000h,0a0h,0c0h,0a1h,020h,0a1h,080h,0a1h	; bb3f  ...... ...
	defb 0e0h,0a2h,040h,0a2h,0a0h,080h,0c0h,080h,0e0h,081h	; bb49  ..@.......
	defb 000h,081h,020h,081h,040h,081h,060h,081h,080h,081h	; bb53  .. .@.`...
	defb 0a0h,081h,0c0h,081h,0e0h,082h,000h,020h,060h,0ffh	; bb5d  ....... `.
	defb 0d6h,0fdh,013h,0e1h,060h,030h,0e2h,0b0h,0feh,004h	; bb67  ....`0....
	defb 06ah,0bbh,0e1h,0b0h,060h,030h,0feh,004h,074h,0bbh	; bb71  j...`0..t.
	defb 0e0h,030h,0e1h,0b0h,060h,030h,060h,0b0h,0e0h,060h	; bb7b  .0..`0`..`
	defb 030h,0e1h,0b0h,060h,0b0h,0e0h,030h,0b0h,060h,030h	; bb85  0..`..0.`0
	defb 060h,030h,0e1h,0b0h,0fdh,039h,0e0h,033h,0ffh,0d6h	; bb8f  `0...9.3..
	defb 0fdh,024h,0e2h,030h,0e3h,0b0h,060h,0feh,004h,09bh	; bb99  .$.0..`...
	defb 0bbh,0e2h,060h,030h,0e3h,0b0h,0feh,004h,0a4h,0bbh	; bba3  ..`0......
	defb 0e2h,0b0h,060h,030h,0e3h,0b0h,0e2h,030h,060h,0e1h	; bbad  ..`0...0`.
	defb 030h,0e2h,0b0h,060h,030h,060h,0b0h,0e1h,060h,030h	; bbb7  0..`0`..`0
	defb 0e2h,0b0h,0e1h,030h,0e2h,0b0h,060h,0fdh,039h,0b3h	; bbc1  ...0..`.9.
	defb 0ffh,0d6h,0fdh,024h,0e4h,0b3h,0b0h,0b0h,0b2h,062h	; bbcb  ...$.....b
	defb 0e3h,033h,030h,030h,032h,0e4h,0b2h,0fdh,024h,0e3h	; bbd5  .3002...$.
	defb 063h,060h,060h,062h,0e4h,0b2h,0e3h,0b3h,0e4h,0b0h	; bbdf  c``b......
	defb 0b0h,0b3h,0ffh,0ffh,000h,000h,000h,000h,000h,000h	; bbe9  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbf3  ..........
	defb 000h,000h,000h	; bbfd
