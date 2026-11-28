; ==========================================================================
; Konami Game Collection - vol3 - nem_3b0 (se ejecuta en 0x9800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09800


; ======================================================================
; CODIGO 0x9800..0x9806  (6 bytes)
; ======================================================================


despacha_el_paso_del_jefe_4:		; Seis pasos, contados en 0xC190
	ld a,(0c190h)		;9800
	call 0400dh		;9803

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_9806: Tabla de saltos de la despachadora 0x400D tras
;   el call de 0x9803: 6 punteros a rutinas (0x9812, 0x983C, 0x9861, 0x988D,
;   0x989C, 0x98C7)
;   0x9806..0x9812  (12 bytes)
DATA_tabla_de_saltos_9806:
	defb 012h,098h,03ch,098h,061h,098h,08dh,098h,09ch,098h,0c7h,098h	; 9806  ..<.a.......

; ======================================================================
; CODIGO 0x9812..0x981f  (13 bytes)
; ======================================================================


monta_las_dos_piezas:		; Los 0x1D bytes de 0x981F a 0xC780: las fichas de arranque de dos piezas seguidas
	ld de,0c780h		;9812
	ld hl,0981fh		;9815
	ld bc,0001dh		;9818
	ldir		;981b
	jr $+122		;981d

; ----------------------------------------------------------------------
; DATOS rom_04812: de la ROM de Nemesis, 0x04812-0x0482F (banco 2, en el
;   cartucho p02:8812): 29 de 29 bytes iguales; alli, tabla_8812
;   0x981f..0x983c  (29 bytes)
DATA_rom_04812:
	defb 007h,000h,000h,078h,000h,0f8h,000h,010h,010h,020h,000h,000h,000h,000h,000h,000h	; 981f  ...x..... ......
	defb 007h,001h,000h,020h,000h,0f8h,000h,010h,018h,020h,007h,007h,000h	; 982f  ... ..... ...

; ======================================================================
; CODIGO 0x983c..0x985c  (32 bytes)
; ======================================================================


L_983C:
	call corre_las_dos_piezas		;983c
	ld hl,(0c063h)		;983f
	ld de,00178h		;9842
	call 0d360h		;9845
	ret c			;9848
	ld hl,001e0h		;9849   ; 0x1E0 cuadros
	ld (0c153h),hl		;984c
	ld hl,0985ch		;984f   ; Los cinco bytes de arranque
	ld de,0c9a0h		;9852
	ld bc,00005h		;9855
	ldir		;9858
	jr $+61		;985a

; ----------------------------------------------------------------------
; DATOS tabla_884D: Cinco bytes que lee 0x984F.
;   0x985c..0x9861  (5 bytes)
DATA_tabla_884D:
	defb 001h,038h,0f8h,020h,000h	; 985c

; ======================================================================
; CODIGO 0x9861..0x9907  (166 bytes)
; ======================================================================


espera_a_que_la_nave_suba:		; Sigue hasta que se acaba la cuenta, o hasta que la nave pasa de la Y 0xC8, y entonces suelta el limite
	call corre_las_dos_piezas		;9861
	ld hl,(0c153h)		;9864   ; 0xC153: los cuadros que quedan
	dec hl			;9867
	ld (0c153h),hl		;9868
	ld a,l			;986b
	or h			;986c
	jr z,L_987B		;986d
	ld a,(0c206h)		;986f   ; O que la nave pase de la columna 0xC8
	cp 0c8h		;9872
	jr nc,L_987B		;9874
	ld a,(0c10ah)		;9876   ; O que el submodo se ponga
	and a			;9879
	ret z			;987a
L_987B:
	ld hl,0c9a0h		;987b   ; 0xC9A0 pasa al paso 2
	ld a,(hl)			;987e
	cp 002h		;987f
	jr nc,L_9885		;9881
	ld (hl),002h		;9883
L_9885:
	ld hl,0019fh		;9885   ; El desplazamiento llega hasta 0x19F
	ld (0c105h),hl		;9888   ; El desplazamiento hasta 0x19F
	jr paso_siguiente_del_jefe		;988b   ; Al paso siguiente
arranca_la_cuenta_larga:		; 0xCC1B a cero y otros 0x1E0 cuadros
	xor a			;988d
	ld (0cc1bh),a		;988e
	ld hl,001e0h		;9891   ; Y el desplazamiento se para en 0x1C2
	ld (0c153h),hl		;9894
paso_siguiente_del_jefe:		; 0xC190 + 1
	ld hl,0c190h		;9897
	inc (hl)			;989a
	ret			;989b
suelta_lo_del_guion:		; En los pasos con columna nueva mira el guion de 0x9907 y, al agotarse todo, apaga el aviso
	call corre_las_dos_piezas		;989c
	ld a,(0c100h)		;989f   ; Solo en los pasos con columna
	and a			;98a2
	call nz,mira_el_guion_del_jefe		;98a3
	ld a,(0c107h)		;98a6   ; Y solo en los pasos con columna nueva
	and a			;98a9
	ret z			;98aa
	ld a,(0c126h)		;98ab   ; 0xC126: si no queda ningun objeto vivo, se acaba ya
	and a			;98ae   ; Sin objetos vivos, se acaba ya
	jr z,acaba_este_jefe		;98af
	ld hl,(0c153h)		;98b1
	dec hl			;98b4
	ld (0c153h),hl		;98b5
	ld a,h			;98b8
	or l			;98b9
	ret nz			;98ba
acaba_este_jefe:		; 0xC1A0 a cero y 0xC114 a uno
	ld a,03bh		;98bb   ; 0xC1A0 a cero y 0xC114 a uno
	xor a			;98bd
	ld (0c1a0h),a		;98be
	inc a			;98c1
	ld (0c114h),a		;98c2
	jr paso_siguiente_del_jefe		;98c5
espera_al_banco_3:		; Cuando 0xC1A3 se pone, borra los 0x180 bytes de objetos y da el jefe por muerto
	call 08d22h		;98c7   ; El banco 3 monta el final
	ld a,(0c1a3h)		;98ca
	and a			;98cd
	ret z			;98ce
	ld hl,0c300h		;98cf   ; Los 0x180 bytes de objetos, a cero
	ld de,0c301h		;98d2
	ld bc,0017fh		;98d5
	ld (hl),000h		;98d8
	ldir		;98da
	ld a,001h		;98dc   ; 0xC150 a uno: el jefe se acabo
	ld (0c150h),a		;98de
	ret			;98e1
mira_el_guion_del_jefe:		; Recorre la tabla de tres en tres buscando la distancia exacta; cuando cuadra, suelta un objeto del tipo 0x11
	ld hl,09907h		;98e2
	ld a,(0c063h)		;98e5   ; La distancia recorrida
L_98E8:
	cp (hl)			;98e8
	call z,L_98F2		;98e9
	ret c			;98ec
	inc hl			;98ed   ; Tres bytes por renglon
	inc hl			;98ee
	inc hl			;98ef
	jr L_98E8		;98f0
L_98F2:
	push af			;98f2
	push hl			;98f3
	inc hl			;98f4
	ld e,(hl)			;98f5   ; La X y el dibujo
	inc hl			;98f6
	ld a,(hl)			;98f7
	ld (0cc1bh),a		;98f8
	ld d,0f8h		;98fb   ; Sale por la Y 0xF8
	ld c,000h		;98fd
	ld a,011h		;98ff   ; Tipo 0x11
	call 05faah		;9901
	pop hl			;9904
	pop af			;9905
	ret			;9906

; ----------------------------------------------------------------------
; DATOS rom_048F8: de la ROM de Nemesis, 0x048F8-0x04953 (banco 2, en el
;   cartucho p02:88F8): 80 de 91 bytes iguales; alli, tabla_88F8
;   0x9907..0x9962  (91 bytes)
DATA_rom_048F8:
	defb 08ah,010h,033h	; 9907
	defb 08bh,090h,034h	; 990a
	defb 08fh,010h,033h	; 990d
	defb 08fh,090h,034h	; 9910
	defb 093h,090h,036h	; 9913
	defb 095h,010h,035h	; 9916
	defb 0ffh,03ah,0a0h	; 9919
	defb 0c9h,04fh,0a7h	; 991c
	defb 0c8h,021h,0a2h	; 991f
	defb 0c9h,03ah,000h	; 9922
	defb 0c1h,0a7h,028h	; 9925
	defb 006h,07eh,0d6h	; 9928
	defb 008h,077h,038h	; 992b
	defb 00fh,079h,0feh	; 992e
	defb 002h,0c0h,023h	; 9931
	defb 035h,0c0h,036h	; 9934
	defb 020h,02ch,034h	; 9937
	defb 07eh,0feh,006h	; 993a
	defb 0d8h,03eh,003h	; 993d
	defb 032h,0a0h,0c9h	; 9940
	defb 0c9h,03ah,0a0h	; 9943
	defb 0c9h,0feh,002h	; 9946
	defb 0c0h,02ah,0a1h	; 9949
	defb 0c9h,03ah,0a4h	; 994c
	defb 0c9h,087h,087h	; 994f
	defb 087h,04fh,087h	; 9952
	defb 081h,001h,006h	; 9955
	defb 004h,011h,062h	; 9958
	defb 099h,0cdh,008h	; 995b
	defb 040h,0c3h,07bh	; 995e
	defb 049h	; 9961

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_pieza: Seis dibujos de cuatro por seis caracteres, uno
;   por paso de la animacion. Los lee 0x894A del cartucho con (0xE9A4).
;   0x9962..0x99f2  (144 bytes)
DATA_dibujos_de_la_pieza:
	defb 05dh,05dh,05dh,05dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9962  ]]]]............
	defb 000h,000h,000h,000h,05bh,05bh,05bh,05bh,05ch,05ch,05ch,05ch,000h,000h,000h,000h	; 9972  ....[[[[\\\\....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05ah,05ah,05ah,05ah	; 9982  ............ZZZZ
	defb 05ch,05ch,05ch,05ch,05dh,05dh,05dh,05dh,000h,000h,000h,000h,000h,000h,000h,000h	; 9992  \\\\]]]]........
	defb 05bh,05bh,05bh,05bh,05ah,05ah,05ah,05ah,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch	; 99a2  [[[[ZZZZ\\\\\\\\
	defb 000h,000h,000h,000h,000h,000h,000h,000h,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch	; 99b2  ........\\\\\\\\
	defb 05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05dh,05dh,05dh,05dh,05bh,05bh,05bh,05bh	; 99c2  \\\\\\\\]]]][[[[
	defb 05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch	; 99d2  ZZZZZZZZ\\\\\\\\
	defb 05ch,05ch,05ch,05ch,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah	; 99e2  \\\\ZZZZZZZZZZZZ

; ----------------------------------------------------------------------
; DATOS rom_049E3: de la ROM de Nemesis, 0x049E3-0x04A5C (banco 2, en el
;   cartucho p02:89E3): 99 de 121 bytes iguales
;   0x99f2..0x9a6b  (121 bytes)
DATA_rom_049E3:
	defb 0afh,032h,000h,0cch,0ddh,021h,080h,0c7h,0cdh,001h,09ah,0ddh,021h,090h,0c7h,0ddh	; 99f2  .2...!......!...
	defb 07eh,000h,0a7h,0c8h,0ddh,07eh,00ch,0a7h,028h,039h,0ddh,036h,000h,000h,03dh,0c0h	; 9a02  ~....~..(9.6..=.
	defb 0cdh,045h,09ah,0ddh,036h,000h,000h,0ddh,0cbh,001h,046h,03eh,0f0h,028h,002h,03eh	; 9a12  .E..6.....F>.(.>
	defb 010h,0ddh,086h,003h,05fh,0ddh,07eh,005h,0c6h,010h,057h,0c3h,09ah,070h,03eh,001h	; 9a22  ...._.~...W..p>.
	defb 032h,000h,0cch,0ddh,021h,080h,0c7h,0cdh,040h,09ah,0ddh,021h,090h,0c7h,0ddh,07eh	; 9a32  2...!...@..!...~
	defb 000h,0a7h,0c8h,0ddh,07eh,00ah,021h,05bh,09bh,0cdh,04fh,048h,0ebh,07eh,0ddh,086h	; 9a42  ....~.![..OH.~..
	defb 003h,05fh,023h,07eh,0ddh,086h,005h,0d8h,057h,023h,04eh,023h,046h,023h,0ebh,03ah	; 9a52  ._#~....W#N#F#.:
	defb 000h,0cch,0a7h,0cah,066h,049h,0c3h,07bh,049h	; 9a62  ....fI.{I

; ======================================================================
; CODIGO 0x9a6b..0x9aa2  (55 bytes)
; ======================================================================


corre_las_dos_piezas:		; Un paso para cada una de las dos ranuras
	ld ix,0c780h		;9a6b
	call paso_de_esta_pieza		;9a6f
	ld ix,0c790h		;9a72
paso_de_esta_pieza:		; Se mueve, dispara, y cada 0x10 cuadros cambia de dibujo con la tabla de 0x9AA2
	ld a,(ix+000h)		;9a76
	and a			;9a79
	ret z			;9a7a
	call sube_la_pieza		;9a7b
	call hacia_donde_mira		;9a7e
	call gira_la_pieza		;9a81
	dec (ix+008h)		;9a84   ; 0x10 cuadros por dibujo
	ret nz			;9a87
	ld (ix+008h),010h		;9a88
	ld a,(ix+00ah)		;9a8c
	ld hl,09aa2h		;9a8f   ; La tabla de 0x9AA2: donde cae cada dibujo
	call 0484fh		;9a92   ; La tabla de 0x9AA2
	ld a,(ix+003h)		;9a95
	add a,e			;9a98
	ld e,a			;9a99
	ld a,(ix+005h)		;9a9a
	add a,d			;9a9d
	ld d,a			;9a9e
	jp 05b46h		;9a9f

; ----------------------------------------------------------------------
; DATOS rom_04A93: de la ROM de Nemesis, 0x04A93-0x04AAF (banco 2, en el
;   cartucho p02:8A93): 28 de 28 bytes iguales; alli, salida_del_disparo
;   0x9aa2..0x9abe  (28 bytes)
DATA_rom_04A93:
	defb 0fch,0feh	; 9aa2
	defb 0f4h,0feh	; 9aa4
	defb 0f4h,0feh	; 9aa6
	defb 0e8h,004h	; 9aa8
	defb 0e0h,008h	; 9aaa
	defb 0d0h,01ah	; 9aac
	defb 0d0h,020h	; 9aae
	defb 0f8h,0feh	; 9ab0
	defb 000h,0feh	; 9ab2
	defb 000h,0feh	; 9ab4
	defb 008h,004h	; 9ab6
	defb 012h,00ah	; 9ab8
	defb 020h,01ah	; 9aba
	defb 022h,022h	; 9abc

; ======================================================================
; CODIGO 0x9abe..0x9b3b  (125 bytes)
; ======================================================================


gira_la_pieza:		; Cada seis cuadros da un paso hacia el dibujo que quiere alcanzar, uno arriba o uno abajo
	dec (ix+007h)		;9abe
	ret nz			;9ac1
	ld (ix+007h),006h		;9ac2   ; Seis cuadros por paso
	ld a,(ix+00ah)		;9ac6   ; El byte 10 es el dibujo de ahora y el 11 el que persigue
	cp (ix+00bh)		;9ac9
	ret z			;9acc
	ld c,001h		;9acd   ; Un paso hacia el
	jr c,L_9AD3		;9acf
	ld c,0ffh		;9ad1
L_9AD3:
	add a,c			;9ad3
	ld (ix+00ah),a		;9ad4
	ret			;9ad7
sube_la_pieza:		; En los pasos con columna nueva sube ocho puntos; al llegar a cero se da por reventada
	ld a,(0c100h)		;9ad8   ; Solo en los pasos con columna
	and a			;9adb
	ret z			;9adc
	ld a,(ix+005h)		;9add
	sub 008h		;9ae0   ; Ocho puntos mas arriba
	ld (ix+005h),a		;9ae2
	ret nz			;9ae5
	ld (ix+00ch),002h		;9ae6   ; Al llegar a cero, el byte 12 a dos
	ret			;9aea
hacia_donde_mira:		; Mide el angulo hasta la nave y de ahi saca el dibujo al que tiene que girar, mas un temblor del registro R
	ld e,(ix+003h)		;9aeb
	ld a,(ix+005h)		;9aee   ; 0x38 por debajo de la pieza
	add a,038h		;9af1
	ld d,a			;9af3
	call 05c08h		;9af4   ; El banco 1 mide el angulo
	ld a,(0cc18h)		;9af7
	bit 0,(ix+001h)		;9afa   ; El bit 0 del byte 1: una de las dos tablas
	jr z,hacia_donde_mira_la_otra		;9afe
	ld c,008h		;9b00
	sub 040h		;9b02   ; Fuera del cuarto de vuelta que alcanza, se queda como esta
	jr c,L_9B15		;9b04
	cp 040h		;9b06
	jr nc,L_9B15		;9b08
	ld hl,09b4bh		;9b0a   ; La tabla de 0x9B4B
	rra			;9b0d
	rra			;9b0e
	and 00fh		;9b0f
	call 04003h		;9b11
	ld c,(hl)			;9b14
L_9B15:
	ld a,r		;9b15   ; El registro R: menos uno, cero o uno de temblor
	and 003h		;9b17   ; Cuatro bits del angulo
	dec a			;9b19
	cp 002h		;9b1a
	jr nz,L_9B1F		;9b1c
	xor a			;9b1e
L_9B1F:
	add a,c			;9b1f
	ld (ix+00bh),a		;9b20
	ret			;9b23
hacia_donde_mira_la_otra:		; Lo mismo con la tabla de 0x9B3B y el otro cuadrante
	ld c,001h		;9b24   ; El otro cuadrante
	sub 080h		;9b26   ; Medio giro
	jr c,L_9B15		;9b28
	cp 040h		;9b2a
	jr nc,L_9B15		;9b2c
	ld hl,09b3bh		;9b2e   ; La tabla de 0x9B3B
	rra			;9b31
	rra			;9b32
	and 00fh		;9b33
	call 04003h		;9b35
	ld c,(hl)			;9b38
	jr L_9B15		;9b39

; ----------------------------------------------------------------------
; DATOS tabla_8B2C: Dieciseis bytes que lee 0x9B2E.
;   0x9b3b..0x9b4b  (16 bytes)
DATA_tabla_8B2C:
	defb 001h,002h,003h,004h,004h,004h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 9b3b  ................

; ----------------------------------------------------------------------
; DATOS rom_04B3C: de la ROM de Nemesis, 0x04B3C-0x04F43 (banco 2, en el
;   cartucho p02:8B3C): 405 de 1031 bytes iguales; alli, tabla_8B3C,
;   tabla_8B4C, ficha_de_la_pieza_3, tabla_del_despachador_8D61,
;   caracteres_8E5F, caracteres_8E6B
;   0x9b4b..0x9f52  (1031 bytes)
DATA_rom_04B3C:
	defb 00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00bh,00ch,00ah,00ah,009h,008h	; 9b4b  ................
	defb 077h,09bh,090h,09bh,0a9h,09bh,0c2h,09bh,0dbh,09bh,0f7h,09bh,019h,09ch,035h,09ch	; 9b5b  w.............5.
	defb 04eh,09ch,067h,09ch,080h,09ch,099h,09ch,0b5h,09ch,0d7h,09ch,0f8h,000h,003h,007h	; 9b6b  N.g.............
	defb 000h,000h,000h,000h,070h,070h,000h,06eh,068h,06eh,064h,06fh,06fh,064h,06dh,067h	; 9b7b  ....pp.nhndoodmg
	defb 06dh,000h,000h,000h,000h,0f8h,000h,003h,007h,06eh,070h,000h,000h,000h,000h,000h	; 9b8b  m........np.....
	defb 06dh,06fh,06eh,068h,068h,06eh,064h,000h,000h,06dh,067h,067h,06dh,000h,0f8h,000h	; 9b9b  monhhnd..mggm...
	defb 003h,007h,06eh,06eh,068h,070h,000h,000h,000h,06dh,06dh,067h,06fh,06eh,068h,064h	; 9bab  ..nnhp...mmgonhd
	defb 000h,000h,000h,000h,06dh,067h,000h,0f0h,000h,003h,007h,065h,066h,000h,000h,000h	; 9bbb  ....mg.....ef...
	defb 000h,000h,000h,064h,068h,000h,000h,000h,000h,000h,000h,067h,064h,064h,064h,064h	; 9bcb  ...dh......gdddd
	defb 0e8h,008h,004h,006h,069h,06ah,000h,000h,000h,000h,065h,066h,000h,000h,000h,000h	; 9bdb  ....ij....ef....
	defb 000h,064h,068h,070h,000h,000h,000h,000h,067h,06fh,064h,064h,0d8h,010h,006h,005h	; 9beb  .dhp....godd....
	defb 000h,069h,06ah,000h,000h,06bh,06ch,000h,000h,000h,06bh,06ch,000h,000h,000h,000h	; 9bfb  .ij..kl...kl....
	defb 06eh,000h,000h,000h,000h,06dh,064h,068h,000h,000h,000h,000h,067h,064h,0d8h,018h	; 9c0b  n....mdh....gd..
	defb 006h,004h,000h,069h,06ah,000h,06bh,06ch,000h,000h,069h,06ah,000h,000h,065h,066h	; 9c1b  ...ij.kl..ij..ef
	defb 000h,000h,000h,064h,070h,000h,000h,000h,06fh,064h,0f8h,000h,003h,007h,030h,028h	; 9c2b  ...dp...od....0(
	defb 030h,000h,000h,000h,000h,02fh,027h,02fh,024h,02eh,02eh,024h,000h,000h,000h,000h	; 9c3b  0..../'/$..$....
	defb 02dh,02dh,000h,0f8h,000h,003h,007h,000h,000h,030h,028h,028h,030h,000h,030h,02eh	; 9c4b  --.......0((0.0.
	defb 02fh,027h,027h,02fh,024h,02fh,02dh,000h,000h,000h,000h,000h,0f8h,000h,003h,007h	; 9c5b  /''/$/-.........
	defb 000h,000h,000h,000h,030h,028h,000h,030h,030h,028h,02eh,02fh,027h,024h,02fh,02fh	; 9c6b  ....0(.00(./'$//
	defb 027h,02dh,000h,000h,000h,000h,000h,003h,007h,000h,000h,028h,024h,024h,024h,024h	; 9c7b  '-.........($$$$
	defb 000h,024h,027h,000h,000h,000h,000h,025h,026h,000h,000h,000h,000h,000h,000h,008h	; 9c8b  .$'....%&.......
	defb 004h,006h,000h,000h,028h,02eh,024h,024h,000h,024h,027h,02dh,000h,000h,025h,026h	; 9c9b  ....(.$$.$'-..%&
	defb 000h,000h,000h,000h,029h,02ah,000h,000h,000h,000h,000h,010h,006h,005h,000h,000h	; 9cab  ....)*..........
	defb 000h,028h,024h,000h,030h,024h,027h,000h,000h,02fh,000h,000h,000h,02bh,02ch,000h	; 9cbb  .($.0$'../...+,.
	defb 000h,000h,06bh,06ch,000h,000h,000h,000h,069h,06ah,000h,000h,000h,018h,006h,004h	; 9ccb  ..kl....ij......
	defb 000h,000h,02eh,024h,000h,024h,02dh,000h,025h,026h,000h,000h,029h,02ah,000h,000h	; 9cdb  ...$.$-.%&..)*..
	defb 06bh,06ch,000h,000h,000h,069h,06ah,000h,02ah,0d0h,0c1h,07dh,0a7h,0c8h,07ch,0cdh	; 9ceb  kl...ij.*..}..|.
	defb 00dh,040h,011h,09dh,032h,09dh,082h,09dh,0a4h,09dh,0fah,09dh,038h,09eh,04dh,09eh	; 9cfb  .@..2.......8.M.
	defb 076h,09eh,08dh,09eh,09ah,09eh,02ah,0d3h,0c1h,011h,040h,000h,019h,022h,0d3h,0c1h	; 9d0b  v.....*...@.."..
	defb 021h,000h,008h,022h,008h,0c0h,03ah,006h,0c2h,0feh,0f0h,0d8h,0cdh,0ach,049h,0cdh	; 9d1b  !.."..:.......I.
	defb 077h,09dh,021h,0d1h,0c1h,034h,0c9h,03ah,012h,0c0h,0a7h,0c0h,0cdh,0d1h,040h,0cdh	; 9d2b  w.!..4.:......@.
	defb 091h,050h,021h,018h,024h,011h,000h,002h,0cdh,0fah,049h,021h,018h,004h,011h,019h	; 9d3b  .P!.$.....I!....
	defb 005h,0cdh,0fah,049h,021h,000h,018h,011h,0a8h,007h,0cdh,02bh,04ah,0cdh,077h,09dh	; 9d4b  ...I!......+J.w.
	defb 011h,0c6h,0a1h,0cdh,00ah,04ah,0afh,032h,0d2h,0c1h,021h,0c0h,000h,022h,0d5h,0c1h	; 9d5b  .....J.2..!.."..
	defb 03eh,003h,032h,0d7h,0c1h,03eh,038h,0cdh,000h,0ach,018h,0b6h,021h,080h,0cch,006h	; 9d6b  >.2..>8.....!...
	defb 080h,036h,0e0h,023h,010h,0fbh,0c9h,0cdh,0ddh,09eh,0cdh,092h,09fh,0cdh,007h,0a0h	; 9d7b  .6.#............
	defb 0cdh,0dah,09fh,03ah,0d5h,0c1h,0b7h,0c0h,03eh,010h,032h,0d2h,0c1h,0afh,032h,0d9h	; 9d8b  ...:....>.2...2.
	defb 0c1h,03eh,03bh,0cdh,000h,0ach,0c3h,02dh,09dh,0cdh,092h,09fh,0cdh,007h,0a0h,0cdh	; 9d9b  .>.....-........
	defb 0dah,09fh,021h,0d2h,0c1h,035h,020h,00bh,036h,010h,021h,0d9h,0c1h,034h,07eh,0feh	; 9dab  ..!..5 .6.!..4~.
	defb 003h,028h,025h,03ah,0d9h,0c1h,011h,071h,058h,087h,087h,087h,087h,0cdh,008h,040h	; 9dbb  .(%:...qX......@
	defb 00eh,004h,021h,0aeh,038h,006h,004h,01ah,0cdh,0f7h,0d3h,013h,023h,010h,0f8h,03eh	; 9dcb  ..!.8.......#..>
	defb 01ch,0cdh,003h,040h,00dh,020h,0eeh,0c9h,011h,0e2h,0a1h,0cdh,00ah,04ah,0afh,032h	; 9ddb  ...@. .......J.2
	defb 0d9h,0c1h,03eh,040h,032h,0d2h,0c1h,03eh,044h,0cdh,000h,0ach,0c3h,02dh,09dh,0cdh	; 9deb  ..>@2..>D....-..
	defb 092h,09fh,0cdh,007h,0a0h,0cdh,0dah,09fh,021h,0d2h,0c1h,035h,020h,013h,021h,0d9h	; 9dfb  ........!..5 .!.
	defb 0c1h,034h,07eh,0feh,006h,028h,016h,011h,032h,09eh,0cdh,008h,040h,01ah,032h,0d2h	; 9e0b  .4~..(..2...@.2.
	defb 0c1h,03ah,0d9h,0c1h,021h,0eeh,0a0h,0cdh,04fh,048h,0c3h,00ah,04ah,0cdh,077h,09dh	; 9e1b  .:..!...OH..J.w.
	defb 03eh,020h,032h,0d2h,0c1h,0c3h,02dh,09dh,028h,010h,00ch,008h,004h,0cdh,0a2h,0a0h	; 9e2b  > 2...-.(.......
	defb 021h,0d2h,0c1h,035h,0c0h,006h,000h,0cdh,0a2h,04fh,03eh,028h,032h,0d2h,0c1h,0c3h	; 9e3b  !..5.....O>(2...
	defb 02dh,09dh,0cdh,0ach,049h,0cdh,091h,050h,021h,070h,0c0h,04eh,079h,03ch,0feh,005h	; 9e4b  -...I..P!p.Ny<..
	defb 038h,001h,0afh,077h,079h,0feh,004h,020h,000h,021h,0feh,0a1h,0cdh,04fh,048h,0ebh	; 9e5b  8..wy.. .!...OH.
	defb 0cdh,0b0h,0a0h,03eh,0a9h,0cdh,000h,0ach,0c3h,02dh,09dh,0cdh,0c1h,0a0h,0c0h,021h	; 9e6b  ...>.....-.....!
	defb 001h,060h,022h,044h,0c0h,0afh,032h,046h,0c0h,021h,054h,0a2h,0cdh,0b0h,0a0h,0c3h	; 9e7b  .`"D..2F.!T.....
	defb 02dh,09dh,0cdh,0c1h,0a0h,0c0h,011h,000h,005h,0cdh,0f2h,04dh,0c3h,02dh,09dh,03ah	; 9e8b  -..........M.-.:
	defb 012h,0c0h,0a7h,0c0h,0cdh,0ach,049h,03eh,001h,032h,050h,0c1h,011h,04ah,050h,07bh	; 9e9b  ......I>.2P..JP{
	defb 032h,004h,0c2h,07ah,032h,006h,0c2h,021h,024h,0c2h,0cdh,0cch,09eh,021h,044h,0c2h	; 9eab  2..z2..!$....!D.
	defb 0cdh,0cch,09eh,021h,000h,0c3h,011h,001h,0c3h,001h,07fh,001h,036h,000h,0edh,0b0h	; 9ebb  ...!........6...
	defb 0c9h,073h,02ch,02ch,072h,001h,00ah,000h,009h,006h,008h,073h,02ch,072h,02ch,010h	; 9ecb  .s,,r......s,r,.
	defb 0fah,0c9h,021h,0d7h,0c1h,035h,0c0h,036h,003h,02ah,0d5h,0c1h,07dh,0b4h,0c8h,02bh	; 9edb  ..!..5.6.*..}..+
	defb 022h,0d5h,0c1h,0edh,05fh,01fh,00eh,001h,030h,001h,00ch,021h,000h,0c3h,006h,020h	; 9eeb  "..._...0..!...
	defb 0afh,011h,010h,000h,0beh,028h,004h,019h,010h,0fah,0c9h,071h,02ch,036h,000h,02ch	; 9efb  .....(.....q,6.,
	defb 02ch,036h,038h,02ch,02ch,036h,080h,02ch,0edh,05fh,0e6h,00fh,087h,087h,0e5h,021h	; 9f0b  ,68,,6.,._.....!
	defb 052h,09fh,0cdh,003h,040h,05eh,023h,056h,023h,07eh,023h,046h,0e1h,00dh,04fh,028h	; 9f1b  R...@^#V#~#F..O(
	defb 008h,0cbh,02ah,0cbh,01bh,0cbh,028h,0cbh,019h,0edh,05fh,0cdh,008h,040h,073h,02ch	; 9f2b  ..*...(..._..@s,
	defb 072h,0edh,05fh,059h,050h,0cdh,008h,040h,02ch,073h,02ch,072h,02ch,036h,02ch,02ch	; 9f3b  r._YP..@,s,r,6,,
	defb 036h,007h,021h,0d8h,0c1h,034h,0c9h	; 9f4b

; ----------------------------------------------------------------------
; DATOS direcciones_de_la_metralla: Dieciseis direcciones, dos palabras cada
;   una: el paso en X y el paso en Y, en coma fija de 8.8 -el 0x0200 son dos
;   puntos por cuadro-. Las indexa 0x4D06 del cartucho con cuatro bits del
;   registro R por cuatro. Son las dieciseis direcciones de la rosa, con sus
;   signos.
;   0x9f52..0x9f92  (64 bytes)
DATA_direcciones_de_la_metralla:
	defb 000h,000h,000h,002h,0c4h,000h,0d9h,001h,06ah,001h,06ah,001h,0d9h,001h,0c4h,000h	; 9f52  ........j.j.....
	defb 000h,002h,000h,000h,0d9h,001h,03ch,0ffh,06ah,001h,096h,0feh,0c4h,000h,027h,0feh	; 9f62  ......<.j.....'.
	defb 000h,000h,000h,0feh,03ch,0ffh,027h,0feh,096h,0feh,096h,0feh,027h,0feh,03ch,0ffh	; 9f72  ....<.'.....'.<.
	defb 000h,0feh,000h,000h,027h,0feh,0c4h,000h,096h,0feh,06ah,001h,03ch,0ffh,0d9h,001h	; 9f82  ....'.....j.<...

; ----------------------------------------------------------------------
; DATOS rom_00D7E: de la ROM de Nemesis, 0x00D7E-0x00EE6 (banco 0, en el
;   cartucho p00:4D7E): 316 de 360 bytes iguales; alli,
;   codigo_al_que_no_llega_nadie, tabla_del_medidor
;   0x9f92..0xa0fa  (360 bytes)
DATA_rom_00D7E:
	defb 0ddh,021h,000h,0c3h,006h,020h,0ddh,07eh,000h,0a7h,028h,034h,0ddh,07eh,002h,0ddh	; 9f92  .!... .~..(4.~..
	defb 086h,006h,0ddh,077h,002h,0ddh,07eh,003h,0ddh,08eh,007h,0feh,0c0h,030h,019h,0ddh	; 9fa2  ...w..~......0..
	defb 077h,003h,0ddh,07eh,004h,0ddh,086h,008h,0ddh,077h,004h,0ddh,07eh,005h,0ddh,08eh	; 9fb2  w..~.....w..~...
	defb 009h,0ddh,077h,005h,0feh,0f8h,038h,008h,0ddh,036h,000h,000h,021h,0d8h,0c1h,035h	; 9fc2  ..w...8..6..!..5
	defb 011h,010h,000h,0ddh,019h,010h,0bfh,0c9h,0ddh,021h,000h,0c3h,021h,080h,0cch,006h	; 9fd2  .........!..!...
	defb 020h,0ddh,04eh,003h,0ddh,07eh,000h,0a7h,020h,002h,00eh,0e0h,071h,023h,0ddh,07eh	; 9fe2   .N..~.. ...q#.~
	defb 005h,077h,023h,0ddh,07eh,00ah,077h,023h,0ddh,07eh,00bh,077h,023h,011h,010h,000h	; 9ff2  .w#.~.w#.~.w#...
	defb 0ddh,019h,010h,0ddh,0c9h,006h,020h,0ddh,021h,000h,0c3h,0ddh,07eh,000h,0a7h,028h	; a002  ...... .!...~..(
	defb 00ch,0ddh,034h,001h,03dh,0f5h,0cch,027h,0a0h,0f1h,0c4h,042h,0a0h,011h,010h,000h	; a012  ..4.=..'...B....
	defb 0ddh,019h,010h,0e7h,0c9h,0ddh,07eh,001h,00eh,02ch,0feh,00ch,038h,00eh,00eh,030h	; a022  ......~..,..8..0
	defb 0feh,018h,038h,008h,00eh,034h,0feh,024h,038h,002h,00eh,038h,0ddh,071h,00ah,0c9h	; a032  ..8..4.$8..8.q..
	defb 0ddh,07eh,001h,00eh,02ch,0feh,060h,038h,0f3h,00eh,030h,018h,0efh,03ah,0d2h,0c1h	; a042  .~..,.`8..0..:..
	defb 03dh,021h,096h,0a0h,028h,011h,021h,08ah,0a0h,0feh,009h,038h,00ah,021h,07eh,0a0h	; a052  =!..(.!....8.!~.
	defb 0feh,013h,038h,003h,021h,072h,0a0h,011h,080h,0cch,001h,00ch,000h,0edh,0b0h,0c9h	; a062  ..8.!r..........
	defb 040h,060h,000h,004h,040h,070h,004h,005h,040h,080h,024h,006h,040h,060h,00ch,004h	; a072  @`..@p..@.$.@`..
	defb 040h,070h,010h,004h,040h,080h,028h,006h,040h,070h,018h,006h,040h,070h,01ch,005h	; a082  @p..@.(.@p..@p..
	defb 0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a092  ................
	defb 03ah,0d2h,0c1h,01fh,01fh,006h,003h,038h,002h,006h,009h,0c3h,0a2h,04fh,05eh,023h	; a0a2  :......8.....O^#
	defb 056h,023h,0edh,053h,0dbh,0c1h,022h,0ddh,0c1h,03eh,001h,032h,0dah,0c1h,0c9h,021h	; a0b2  V#.S.."..>.2...!
	defb 0dah,0c1h,035h,0c0h,036h,006h,02ah,0dbh,0c1h,0edh,05bh,0ddh,0c1h,01ah,0feh,0ffh	; a0c2  ..5.6.*...[.....
	defb 0c8h,0feh,0feh,020h,008h,013h,0ebh,05eh,023h,056h,0ebh,013h,01ah,013h,0edh,053h	; a0d2  ... ...^#V.....S
	defb 0ddh,0c1h,0cdh,0f7h,0d3h,023h,022h,0dbh,0c1h,0f6h,0ffh,0c9h,0fah,0a0h,0ffh,0a0h	; a0e2  .....#".........
	defb 008h,0a1h,01ch,0a1h,03fh,0a1h,077h,0a1h	; a0f2  ....?.w.

; ----------------------------------------------------------------------
; DATOS dibujos_del_medidor: Los seis dibujos que apunta la tabla de arriba,
;   en el formato de 0x4998 del cartucho: dos bytes de direccion de VRAM, y
;   detras los caracteres (0xFE = viene otra direccion, 0xFF = fin). Se
;   cuentan, no se estiman: los seis miden 5, 9, 20, 35, 56 y 79 bytes y
;   encajan exactamente de 0xA0FA a 0x4FB1 del cartucho. Escriben en la tabla
;   de nombres alrededor de 0x38EA-0x390E, que es la fila del medidor.
;   0xa0fa..0xa1c6  (204 bytes)
DATA_dibujos_del_medidor:
	defb 0efh,038h,0a1h,0a2h,0ffh,0cfh,038h,0a3h,0feh,0efh,038h,0a4h,0a5h,0ffh,0ceh,038h	; a0fa  .8....8...8....8
	defb 000h,0a6h,0a7h,000h,0feh,0eeh,038h,0a8h,0a9h,0aah,0abh,0feh,00eh,039h,000h,0ach	; a10a  ......8......9..
	defb 0adh,0ffh,0cch,038h,000h,000h,000h,0aeh,0feh,0ech,038h,000h,000h,000h,0afh,0b0h	; a11a  ...8......8.....
	defb 000h,000h,0feh,00ch,039h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,0feh,02ch,039h,000h	; a12a  ....9........,9.
	defb 000h,000h,0b8h,0b9h,0ffh,0cbh,038h,000h,000h,000h,000h,0bah,000h,000h,000h,0feh	; a13a  ......8.........
	defb 0ebh,038h,000h,000h,000h,000h,0bbh,0bch,000h,000h,000h,0feh,00bh,039h,0bdh,0beh	; a14a  .8...........9..
	defb 0bfh,0c0h,0c1h,0c2h,0c3h,0bfh,0c4h,0feh,02bh,039h,000h,0c5h,0c6h,0c7h,0c8h,0c9h	; a15a  ........+9......
	defb 0cah,0cbh,0cch,0feh,04bh,039h,000h,000h,000h,000h,0cdh,0ceh,0ffh,0cah,038h,000h	; a16a  ....K9........8.
	defb 000h,000h,000h,000h,0cfh,000h,000h,000h,0feh,0eah,038h,000h,000h,000h,000h,000h	; a17a  ..........8.....
	defb 0d0h,000h,000h,000h,000h,0feh,00ah,039h,000h,000h,000h,000h,000h,0d1h,0d2h,000h	; a18a  .......9........
	defb 000h,000h,000h,0feh,02ah,039h,0d3h,0d4h,000h,0d5h,0d6h,0d7h,0d8h,0d9h,0dah,000h	; a19a  ....*9..........
	defb 0dbh,0dch,0feh,04ah,039h,000h,0ddh,0deh,0dfh,0e0h,0e1h,0e2h,0e3h,0e4h,0e5h,0e6h	; a1aa  ...J9...........
	defb 0feh,06ah,039h,000h,000h,000h,000h,0e7h,0e8h,0e9h,0eah,0ffh	; a1ba  .j9.........

; ----------------------------------------------------------------------
; DATOS dibujo_de_cuatro_por_cuatro: Cuatro filas de cuatro caracteres (del
;   0xEB al 0xF8) en la fila 5 y la columna 14, en el formato de 0x4998 del
;   cartucho: un dibujo hecho con caracteres en mitad de la pantalla. Lo pide
;   0x4B39 del cartucho.
;   0xa1c6..0xa1e2  (28 bytes)
DATA_dibujo_de_cuatro_por_cuatro:
	defb 0aeh,038h,000h,0ebh,0ech,000h,0feh,0ceh,038h,0edh,0eeh,0efh,0f0h,0feh,0eeh,038h	; a1c6  .8......8......8
	defb 0f1h,0f2h,0f3h,0f4h,0feh,00eh,039h,0f5h,0f6h,0f7h,0f8h,0ffh	; a1d6  ......9.....

; ----------------------------------------------------------------------
; DATOS borra_el_dibujo: El mismo dibujo pero con ceros, o sea el borrado. Lo
;   pide 0x4BC1 del cartucho.
;   0xa1e2..0xa1fe  (28 bytes)
DATA_borra_el_dibujo:
	defb 0aeh,038h,000h,000h,000h,000h,0feh,0ceh,038h,000h,000h,000h,000h,0feh,0eeh,038h	; a1e2  .8......8......8
	defb 000h,000h,000h,000h,0feh,00eh,039h,000h,000h,000h,000h,0ffh	; a1f2  ......9.....

; ----------------------------------------------------------------------
; DATOS rom_00FEA: de la ROM de Nemesis, 0x00FEA-0x015EC (banco 0, en el
;   cartucho p00:4FEA): 159 de 1538 bytes iguales; alli, tablas_de_4C4B,
;   marca_del_rc740, textos_por_fase, textos, alfabeto, tabla_de_estados
;   0xa1fe..0xa800  (1538 bytes)
DATA_rom_00FEA:
	defb 008h,0a2h,00fh,0a2h,016h,0a2h,01dh,0a2h,025h,0a2h,00eh,039h,027h,02fh,02fh,024h	; a1fe  ........%..9'//$
	defb 0ffh,00eh,039h,02eh,029h,023h,025h,0ffh,00eh,039h,026h,029h,02eh,025h,0ffh,00dh	; a20e  ..9.)#%..9&).%..
	defb 039h,027h,032h,025h,021h,034h,0ffh,002h,039h,039h,02fh,032h,02fh,02bh,02fh,02eh	; a21e  9'2%!4..99/2/+/.
	defb 024h,025h,000h,029h,034h,021h,024h,021h,02bh,025h,02dh,021h,033h,028h,029h,034h	; a22e  $%.)4!$!+%-!3()4
	defb 021h,02bh,021h,0ffh,008h,039h,023h,02fh,02eh,027h,032h,021h,034h,035h,02ch,021h	; a23e  !+!..9#/.'2!45,!
	defb 034h,029h,02fh,02eh,033h,0ffh,062h,039h,000h,000h,000h,000h,000h,022h,02fh,02eh	; a24e  4)/.3.b9....."/.
	defb 035h,033h,000h,015h,010h,010h,010h,010h,000h,030h,02fh,029h,02eh,034h,033h,0ffh	; a25e  53.......0/).43.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a26e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a27e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a28e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a29e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2be  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2fe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a30e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a31e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a32e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a33e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a34e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a35e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a36e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a37e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a38e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a39e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3be  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3fe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a40e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a41e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a42e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a43e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a44e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a45e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a46e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a47e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a48e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a49e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4be  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4fe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a50e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a51e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a52e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a53e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a54e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a55e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a56e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a57e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a58e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a59e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5be  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5fe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a60e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a61e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a62e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a63e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a64e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a65e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a66e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a67e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a68e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a69e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6be  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6fe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a70e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a71e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a72e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a73e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a74e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a75e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a76e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a77e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a78e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a79e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7be  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7ee  ................
	defb 000h,000h	; a7fe
