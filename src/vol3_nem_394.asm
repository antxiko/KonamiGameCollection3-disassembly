; ==========================================================================
; Konami Game Collection - vol3 - nem_394 (se ejecuta en 0x9800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09800


; ======================================================================
; CODIGO 0x9800..0x98ae  (174 bytes)
; ======================================================================


corre_y_dibuja_el_jefe:		; Un paso del jefe y su dibujo
	call paso_del_jefe		;9800   ; Un paso y su dibujo
	jp corre_las_ocho_piezas		;9803
corre_y_dibuja_el_jefe_2:		; Lo mismo con la otra pareja de rutinas
	call arranca_o_acaba_el_jefe		;9806
	jp corre_una_pieza		;9809
arranca_o_acaba_el_jefe:		; En el paso 0 monta la primera pieza, y a partir de ahi espera a que 0xC780 se apague
	ld a,(0c190h)		;980c
	or a			;980f
	jr nz,L_9829		;9810
	ld hl,0c780h		;9812
	call monta_la_ficha_de_la_pieza		;9815   ; Monta la ficha de la pieza
	ld a,004h		;9818   ; Tipo 4
	ld (de),a			;981a
	ld a,e			;981b
	sub 004h		;981c
	ld e,a			;981e
	ld a,0f0h		;981f   ; 0xF0 en la Y
	ld (de),a			;9821
	dec e			;9822
	ld a,03ch		;9823   ; Y 0x3C cuadros
	ld (de),a			;9825
	jp 07220h		;9826
L_9829:
	ld hl,0c780h		;9829
	ld a,(hl)			;982c   ; Con 0xC780 a cero, el jefe se acabo
	or a			;982d
	ret nz			;982e
	jp 072b4h		;982f
paso_del_jefe:		; En el paso 0 calcula cuanto dura y cada cuantos cuadros suelta pieza, todo desde la dificultad
	ld a,(0c190h)		;9832
	dec a			;9835
	jr z,suelta_una_pieza		;9836
	jp p,mira_si_se_acabo_el_jefe		;9838
	ld a,(0c111h)		;983b   ; La dificultad mas 0x14...
	add a,014h		;983e
	ld h,a			;9840
	ld e,01eh		;9841   ; ...por 0x1E: los cuadros que dura el jefe
	call 05c76h		;9843
	ld (0c153h),hl		;9846
	ld a,(0c111h)		;9849   ; Y 0x3C menos dos veces la dificultad: los cuadros entre pieza y pieza
	add a,a			;984c   ; Los cuadros entre pieza y pieza
	sub 03ch		;984d
	neg		;984f
	ld hl,0c156h		;9851
	ld (hl),a			;9854
	inc l			;9855
	ld (hl),a			;9856
	inc l			;9857
	ld (hl),000h		;9858   ; 0xC158 a cero
	ld hl,00000h		;985a
	ld (0c15bh),hl		;985d
	ld (0c15dh),hl		;9860
	jp 07220h		;9863
suelta_una_pieza:		; Baja la cuenta larga y, cada tantos cuadros, busca hueco entre las ocho ranuras y monta una pieza
	ld hl,(0c153h)		;9866   ; 0xC153: los cuadros que le quedan al jefe
	dec hl			;9869
	ld a,h			;986a
	or l			;986b
	jp z,07220h		;986c
	ld (0c153h),hl		;986f
	ld hl,0c156h		;9872   ; 0xC156: los cuadros hasta la pieza siguiente
	dec (hl)			;9875
	ret nz			;9876
	inc l			;9877
	ld a,(hl)			;9878
	dec l			;9879
	ld (hl),a			;987a
	ld b,008h		;987b   ; Ocho ranuras
	call 04a71h		;987d
	ret nz			;9880
	push hl			;9881
	call elige_altura_de_la_pieza		;9882
	pop hl			;9885
	ret c			;9886
monta_la_ficha_de_la_pieza:		; Copia los once bytes de 0x98AE y le pone la Y que diga la tabla de 0x98B9
	ld de,098aeh		;9887   ; Los once bytes de 0x98AE
	ex de,hl			;988a
	ldi		;988b
	ldi		;988d
	ldi		;988f
	ld a,(0c159h)		;9891   ; 0xC159: cual de las cuatro alturas
	exx			;9894
	ld b,a			;9895
	ld hl,098b9h		;9896   ; La tabla de 0x98B9: las cuatro alturas
	add a,l			;9899
	ld l,a			;989a
	jr nc,L_989E		;989b
	inc h			;989d
L_989E:
	ld a,(hl)			;989e   ; Ocho bytes mas de ficha
	exx			;989f
	ld (de),a			;98a0
	inc e			;98a1
	ld bc,00008h		;98a2   ; Ocho bytes mas de ficha
	ldir		;98a5   ; Ocho bytes mas
	inc e			;98a7
	inc e			;98a8
	exx			;98a9
	ld a,b			;98aa
	exx			;98ab
	ld (de),a			;98ac
	ret			;98ad

; ----------------------------------------------------------------------
; DATOS ficha_de_la_pieza: Los once bytes de arranque de una pieza del jefe,
;   que 0x9887 copia tal cual a la ranura libre.
;   0x98ae..0x98b9  (11 bytes)
DATA_ficha_de_la_pieza:
	defb 002h,000h,000h,000h,0f8h,000h,000h,001h,028h,01eh,000h	; 98ae  ........(..

; ----------------------------------------------------------------------
; DATOS alturas_de_la_pieza: Las cuatro alturas por las que puede salir una
;   pieza del jefe: 0x08, 0x34, 0x60 y 0x8C. Las lee 0x9896 con (0xC159).
;   0x98b9..0x98bd  (4 bytes)
DATA_alturas_de_la_pieza:
	defb 008h,034h,060h,08ch	; 98b9

; ======================================================================
; CODIGO 0x98bd..0x99b3  (246 bytes)
; ======================================================================


mira_si_se_acabo_el_jefe:		; Cuando no queda ninguna pieza viva ni ninguna explosion, el jefe se da por muerto
	ld b,008h		;98bd   ; Ocho ranuras de pieza
	call 04a7eh		;98bf
	ret nz			;98c2
	call 04a8bh		;98c3
	ret nz			;98c6
	jp 072b4h		;98c7
elige_altura_de_la_pieza:		; El registro R elige una de las cuatro alturas, saltandose la de la vez anterior y las que ya tengan dos piezas
	ld a,(0c158h)		;98ca   ; 0xC158: la altura de la vez anterior
	ld c,a			;98cd
	ld d,004h		;98ce   ; Cuatro intentos
	ld a,r		;98d0   ; El registro R: una de las cuatro alturas
L_98D2:
	and 003h		;98d2
	ld b,a			;98d4
	cp c			;98d5   ; La misma que la anterior, no
	jr z,L_98E2		;98d6
	ld hl,0c15bh		;98d8   ; 0xC15B: cuantas piezas hay ya en esa altura
	add a,l			;98db
	ld l,a			;98dc
	ld a,(hl)			;98dd
	cp 002h		;98de   ; Dos por altura como mucho
	jr c,L_98E9		;98e0
L_98E2:
	scf			;98e2   ; Se apunta la altura elegida
	dec d			;98e3
	ret z			;98e4
	ld a,b			;98e5
	inc a			;98e6
	jr L_98D2		;98e7
L_98E9:
	inc (hl)			;98e9   ; Se apunta la altura elegida
	ld a,b			;98ea
	ld (0c159h),a		;98eb
	ld (0c158h),a		;98ee
	xor a			;98f1
	ret			;98f2
corre_una_pieza:		; Una sola
	ld a,001h		;98f3
	jp L_98FA		;98f5
corre_las_ocho_piezas:		; Las ocho ranuras de 0xC780
	ld a,008h		;98f8   ; Ocho ranuras
L_98FA:
	ld (0c159h),a		;98fa
	ld ix,0c780h		;98fd
L_9901:
	call paso_de_una_pieza		;9901
	ld de,00010h		;9904   ; Dieciseis bytes: la siguiente
	add ix,de		;9907   ; Dieciseis bytes: la siguiente
	ld hl,0c159h		;9909   ; 0xC159 cuenta las ranuras
	dec (hl)			;990c
	jp nz,L_9901		;990d
	ret			;9910
paso_de_una_pieza:		; Segun el byte 1: entrando, andando, o ya dentro; el byte 14 en 4 la manda por otro camino
	ld a,(ix+000h)		;9911
	or a			;9914
	ret z			;9915
	ld a,(ix+001h)		;9916
	dec a			;9919   ; El paso 1 es el de andar
	jp z,anda_la_pieza		;991a
	jp p,L_994D		;991d
	call corre_la_pieza_un_punto		;9920   ; Y el 0: entrando por el borde
	cp 0e1h		;9923   ; Hasta pasar la X 0xE1, sigue entrando
	ret nc			;9925
paso_siguiente_de_la_pieza:		; El byte 1 sube
	inc (ix+001h)		;9926
	ret			;9929
anda_la_pieza:		; Baja el contador del byte 10; al agotarse, apaga el dibujo y pasa al paso siguiente
	dec (ix+00ah)		;992a
	jp nz,L_9937		;992d
	ld (ix+006h),000h		;9930
	jp paso_siguiente_de_la_pieza		;9934
L_9937:
	call la_pieza_dispara		;9937   ; Se mueve, se acerca y dispara
	ld a,(ix+00eh)		;993a
	cp 004h		;993d   ; El byte 14 en 4 lleva otro motor
	jr z,L_9947		;993f   ; El byte 14 en 4 lleva otro motor
	call persigue_la_fila_de_la_nave		;9941   ; Se mueve y dispara
	jp persigue_la_columna_de_la_nave		;9944
L_9947:
	call persigue_deprisa_la_fila		;9947
	jp persigue_deprisa_la_columna		;994a
L_994D:
	ld a,(ix+00eh)		;994d
	cp 004h		;9950
	jp z,L_9A61		;9952
	call corre_la_pieza_un_punto		;9955
	ret nc			;9958
libera_la_altura:		; La pieza se apaga y su altura vuelve a quedar libre en 0xC15B
	ld a,(ix+00eh)		;9959   ; El byte 14 dice de que altura era
	ld hl,0c15bh		;995c
	add a,l			;995f
	ld l,a			;9960
	dec (hl)			;9961
	ld (ix+000h),000h		;9962
	ret			;9966
persigue_la_fila_de_la_nave:		; Cada ocho cuadros se acerca a la FILA de la nave, sin salirse de la banda que le toca por altura; a menos de 0x11 se queda quieta
	ld a,(ix+00ah)		;9967   ; Uno de cada ocho cuadros
	and 007h		;996a
	ret nz			;996c
	ld a,(0c204h)		;996d   ; 0xC204, la fila de la nave, menos la suya
	sub (ix+003h)		;9970
	push af			;9973
	add a,008h		;9974
	cp 011h		;9976   ; A menos de 0x11 ya esta a su altura
	jp c,L_99B1		;9978
	pop af			;997b
	jp c,L_9998		;997c
	ld de,00200h		;997f   ; Dos puntos hacia abajo
	call suma_de_a_la_fila		;9982
	ld b,a			;9985
	ld a,(ix+00eh)		;9986
	ld hl,099b3h		;9989   ; La tabla de 0x99B3: el suelo de su banda
	add a,l			;998c   ; El byte 14 dice en que banda va
	ld l,a			;998d   ; Con tope
	jr nc,L_9991		;998e
	inc h			;9990
L_9991:
	ld a,(hl)			;9991
	cp b			;9992
	ret nc			;9993
	ld (ix+003h),a		;9994
	ret			;9997
L_9998:
	ld de,0fe00h		;9998   ; O dos puntos hacia arriba
	call suma_de_a_la_fila		;999b
	ld b,a			;999e
	ld a,(ix+00eh)		;999f
	ld hl,099b7h		;99a2   ; Y la de 0x99B7: el techo de su banda
	add a,l			;99a5   ; El techo de su banda
	ld l,a			;99a6   ; Con tope
	jr nc,L_99AA		;99a7
	inc h			;99a9
L_99AA:
	ld a,(hl)			;99aa
	cp b			;99ab
	ret c			;99ac
	ld (ix+003h),a		;99ad
	ret			;99b0
L_99B1:
	pop af			;99b1
	ret			;99b2

; ----------------------------------------------------------------------
; DATOS suelo_de_la_banda: Hasta que fila puede bajar la pieza, una por banda:
;   0x0B, 0x37, 0x63 y 0x8F. Los lee 0x9989. Con los cuatro techos de 0x99B7
;   salen cuatro carriles de once puntos separados 0x2C.
;   0x99b3..0x99b7  (4 bytes)
DATA_suelo_de_la_banda:
	defb 00bh,037h,063h,08fh	; 99b3

; ----------------------------------------------------------------------
; DATOS techo_de_la_banda: Los cuatro techos: 0x00, 0x2C, 0x58 y 0x84. Los lee
;   0x99A2.
;   0x99b7..0x99bb  (4 bytes)
DATA_techo_de_la_banda:
	defb 000h,02ch,058h,084h	; 99b7

; ======================================================================
; CODIGO 0x99bb..0x9b29  (366 bytes)
; ======================================================================


persigue_la_columna_de_la_nave:		; Cada cuatro cuadros se acerca a la COLUMNA de la nave; el margen sale de la dificultad, y al salirse por la izquierda la pieza se va
	ld a,(ix+00ah)		;99bb   ; Uno de cada cuatro cuadros
	and 003h		;99be
	dec a			;99c0
	ret nz			;99c1
	ld a,(0c111h)		;99c2   ; La dificultad por cuatro, restada de 0x60: cuanto se queda por delante
	add a,a			;99c5   ; La columna de la pieza, menos ese margen
	add a,a			;99c6   ; 0xC206 es la columna de la nave
	sub 060h		;99c7
	neg		;99c9
	ld b,a			;99cb
	ld a,(ix+005h)		;99cc
	sub b			;99cf
	jp nc,L_99D5		;99d0
	neg		;99d3
L_99D5:
	ld c,a			;99d5
	ld a,(0c206h)		;99d6
	sub c			;99d9
	push af			;99da
	add a,008h		;99db
	cp 011h		;99dd   ; A menos de 0x11 ya esta en su columna
	jp c,L_99B1		;99df
	pop af			;99e2
	jp c,L_99F4		;99e3
	ld de,0fe00h		;99e6   ; Dos puntos a la derecha
	call resta_de_a_la_columna		;99e9
	cp 0f0h		;99ec   ; Con tope en la columna 0xF0
	ret c			;99ee
	ld (ix+005h),0f0h		;99ef
	ret			;99f3
L_99F4:
	ld de,00200h		;99f4   ; O dos a la izquierda, y al salirse por ese borde la pieza se va
	call resta_de_a_la_columna		;99f7
	ret nc			;99fa
	jp libera_la_altura		;99fb
persigue_deprisa_la_fila:		; Igual pero cada dos cuadros y de cuatro en cuatro puntos, entre las filas 0x00 y 0x90
	bit 0,(ix+00ah)		;99fe   ; Uno de cada dos cuadros
	ret nz			;9a02   ; La fila de la nave
	ld a,(0c204h)		;9a03   ; 0xC204: la fila de la nave
	sub (ix+003h)		;9a06
	push af			;9a09
	add a,008h		;9a0a
	cp 011h		;9a0c
	jp c,L_99B1		;9a0e
	pop af			;9a11
	jp c,L_9A24		;9a12
	ld de,00400h		;9a15   ; Cuatro puntos hacia abajo
	call suma_de_a_la_fila		;9a18
	ld b,a			;9a1b
	ld a,090h		;9a1c   ; Con tope en la fila 0x90
	cp b			;9a1e
	ret nc			;9a1f
	ld (ix+003h),a		;9a20
	ret			;9a23
L_9A24:
	ld de,0fc00h		;9a24   ; O cuatro hacia arriba, con tope en la fila 0
	call suma_de_a_la_fila		;9a27
	ld b,a			;9a2a
	ld a,000h		;9a2b
	cp b			;9a2d
	ret c			;9a2e
	ld (ix+003h),a		;9a2f
	ret			;9a32
persigue_deprisa_la_columna:		; Cada dos cuadros se acerca a la columna de la nave de cuatro en cuatro, quedandose 0x40 por delante
	bit 0,(ix+00ah)		;9a33   ; Uno de cada dos cuadros
	ret z			;9a37
	ld a,(ix+005h)		;9a38
	sub 040h		;9a3b   ; 0x40 por delante de la nave
	jp nc,L_9A42		;9a3d
	neg		;9a40
L_9A42:
	ld c,a			;9a42
	ld a,(0c206h)		;9a43
	sub c			;9a46
	push af			;9a47
	add a,008h		;9a48
	cp 011h		;9a4a   ; A menos de 0x11 ya esta en su columna
	jp c,L_99B1		;9a4c
	pop af			;9a4f
	jp c,L_9A61		;9a50
	ld de,0fc00h		;9a53   ; Cuatro puntos a la derecha
	call resta_de_a_la_columna		;9a56
	cp 0f0h		;9a59
	ret c			;9a5b
	ld (ix+005h),0f0h		;9a5c
	ret			;9a60
L_9A61:
	ld de,00400h		;9a61   ; O cuatro a la izquierda, y al salirse se va
	call resta_de_a_la_columna		;9a64
	ret nc			;9a67
	jp libera_la_altura		;9a68
suma_de_a_la_fila:		; Suma DE a la palabra de 16 bits de (IX+2, IX+3): la fila de la pieza, con su parte decimal.
	ld a,(ix+002h)		;9a6b   ; El byte bajo...
	add a,e			;9a6e
	ld (ix+002h),a		;9a6f
	ld a,(ix+003h)		;9a72   ; ...y el alto con el acarreo
	adc a,d			;9a75
	ld (ix+003h),a		;9a76
	ret			;9a79
corre_la_pieza_un_punto:		; Entra a 0x9A7D con DE = 0x0100: un punto a la izquierda.
	ld de,00100h		;9a7a
resta_de_a_la_columna:		; Resta DE a la palabra de 16 bits de (IX+4, IX+5): la columna de la pieza, con su parte decimal.
	ld a,(ix+004h)		;9a7d   ; El byte bajo...
	sub e			;9a80
	ld (ix+004h),a		;9a81
	ld a,(ix+005h)		;9a84   ; ...y el alto con el acarreo
	sbc a,d			;9a87
	ld (ix+005h),a		;9a88
	ret			;9a8b
la_pieza_dispara:		; Cada tantos cuadros -menos cuantos mas dificil- suelta tres disparos del tipo 0x0B, si caben en la pantalla
	ld a,(ix+007h)		;9a8c
	dec a			;9a8f   ; El byte 7 es el paso del disparo
	jr z,L_9AAC		;9a90
	jp p,L_9AB9		;9a92
	dec (ix+008h)		;9a95
	ret nz			;9a98
	ld a,(0c126h)		;9a99   ; Con diez objetos o mas en pantalla no dispara
	cp 00ah		;9a9c
	jr nc,L_9AC4		;9a9e
	ld (ix+00bh),00ah		;9aa0   ; Diez cuadros de aviso
	ld (ix+006h),001h		;9aa4
paso_siguiente_del_disparo:		; El byte 7 sube
	inc (ix+007h)		;9aa8
	ret			;9aab
L_9AAC:
	dec (ix+00bh)		;9aac   ; Los diez cuadros, y entonces dispara
	ret nz			;9aaf
	ld (ix+00bh),00ah		;9ab0
	call suelta_tres_disparos		;9ab4
	jr paso_siguiente_del_disparo		;9ab7
L_9AB9:
	dec (ix+00bh)		;9ab9   ; Y otros diez para volver al dibujo de siempre
	ret nz			;9abc
	xor a			;9abd
	ld (ix+006h),a		;9abe
	ld (ix+007h),a		;9ac1
L_9AC4:
	ld a,(0c111h)		;9ac4   ; 0x22 menos dos veces la dificultad: los cuadros hasta la tanda siguiente
	add a,a			;9ac7
	sub 022h		;9ac8
	neg		;9aca
	ld (ix+008h),a		;9acc
	ret			;9acf
suelta_tres_disparos:		; Tres del tipo 0x0B, uno detras de otro
	ld a,003h		;9ad0   ; Tres
	ld (0c15ah),a		;9ad2
L_9AD5:
	call suelta_uno		;9ad5
	ld hl,0c15ah		;9ad8
	dec (hl)			;9adb
	jr nz,L_9AD5		;9adc
	ret			;9ade
suelta_uno:		; Sale ocho a la derecha y ocho por encima de la pieza
	ld a,(ix+003h)		;9adf   ; Ocho a la derecha
	add a,008h		;9ae2
	ld e,a			;9ae4
	ld a,(ix+005h)		;9ae5   ; Y ocho por encima
	sub 008h		;9ae8
	ret c			;9aea
	ld d,a			;9aeb
	ld c,000h		;9aec
	ld a,00bh		;9aee   ; Tipo 0x0B
	push ix		;9af0
	call 05faah		;9af2
	pop ix		;9af5
	ret			;9af7
dibuja_una_pieza_sola:
	ld hl,0c780h		;9af8
	jp dibuja_la_pieza		;9afb
dibuja_las_ocho_piezas:		; Las ocho ranuras de 0xC780
	ld b,008h		;9afe   ; Ocho ranuras
	ld hl,0c780h		;9b00
L_9B03:
	push bc			;9b03
	push hl			;9b04
	call dibuja_la_pieza		;9b05
	pop hl			;9b08
	ld de,00010h		;9b09   ; Dieciseis bytes: la siguiente
	add hl,de			;9b0c   ; El bit 0 del byte 1
	pop bc			;9b0d   ; Con el primer byte a cero, no hay pieza
	djnz L_9B03		;9b0e
	ret			;9b10
dibuja_la_pieza:		; Cuatro por cuatro caracteres, con uno de los dos dibujos de 0x9B29 y 0x9B39 segun el byte 1
	ld a,(hl)			;9b11
	or a			;9b12
	ret z			;9b13
	call 04a9ah		;9b14
	inc l			;9b17
	ld a,(hl)			;9b18
	or a			;9b19
	ld hl,09b29h		;9b1a   ; El byte 1 elige entre los dos dibujos
	jr z,L_9B22		;9b1d
	ld hl,09b39h		;9b1f
L_9B22:
	ex de,hl			;9b22
	ld bc,00404h		;9b23   ; Cuatro por cuatro caracteres
	jp 0497bh		;9b26

; ----------------------------------------------------------------------
; DATOS caracteres_86F1: Dieciseis caracteres que lee 0x86E2 del cartucho.
;   0x9b29..0x9b39  (16 bytes)
DATA_9B29:
	defb 0a6h,0a7h,0a8h,0a9h	; 9b29
	defb 0aah,0abh,0ach,0adh	; 9b2d
	defb 0b6h,0b7h,0b8h,0b9h	; 9b31
	defb 0b2h,0b3h,0b4h,0b5h	; 9b35

; ----------------------------------------------------------------------
; DATOS caracteres_8701: Dieciseis caracteres que lee 0x86E7 del cartucho.
;   0x9b39..0x9b49  (16 bytes)
DATA_caracteres_8701:
	defb 0aeh,0a7h,0a8h,0a9h	; 9b39
	defb 0afh,0abh,0ach,0adh	; 9b3d
	defb 0bbh,0b7h,0b8h,0b9h	; 9b41
	defb 0bah,0b3h,0b4h,0b5h	; 9b45

; ----------------------------------------------------------------------
; DATOS sin_rom_9B49: 36 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x9b49..0x9b6d  (36 bytes)
DATA_sin_rom_9B49:
	defb 03ah,06ah,0c0h,0b7h,001h,000h,0feh,021h,067h,09bh,028h,006h,001h,000h,0fdh,021h	; 9b49  :j.....!g.(....!
	defb 06dh,09bh,03ah,05ah,0c1h,0cdh,04fh,048h,0cdh,0f7h,061h,050h,059h,0c3h,0feh,061h	; 9b59  m.:Z..OH..aPY..a
	defb 000h,0ffh,000h,000h	; 9b69

; ----------------------------------------------------------------------
; DATOS tabla_ADDD: Ocho bytes que lee 0xADC8 del cartucho.
;   0x9b6d..0x9b75  (8 bytes)
DATA_tabla_ADDD:
	defb 000h,001h,080h,0feh,000h,000h,080h,001h	; 9b6d  ........

; ----------------------------------------------------------------------
; DATOS sin_rom_9B75: 30 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x9b75..0x9b93  (30 bytes)
DATA_sin_rom_9B75:
	defb 001h,004h,003h,021h,093h,09bh,0cdh,026h,07ch,03ah,06ah,0c0h,0feh,002h,0d8h,03ah	; 9b75  ...!...&|:j....:
	defb 003h,0c0h,0e6h,01fh,0c0h,03ah,008h,0c0h,0e6h,010h,0c8h,0c3h,088h,078h	; 9b85  .....:.......x

; ----------------------------------------------------------------------
; DATOS tabla_AE03: Cuatro bytes (0xDC, 0xE0, 0xE4, 0xE8) que lee 0xADE8 del
;   cartucho.
;   0x9b93..0x9b97  (4 bytes)
DATA_tabla_AE03:
	defb 0dch,0e0h,0e4h,0e8h	; 9b93

; ----------------------------------------------------------------------
; DATOS ceros: a cero (1129 bytes)
;   0x9b97..0xa000  (1129 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ba7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9be7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bf7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ca7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ce7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cf7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9da7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9db7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9de7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9df7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ea7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9eb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ec7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ed7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ee7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ef7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fa7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fe7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ff7  .........
