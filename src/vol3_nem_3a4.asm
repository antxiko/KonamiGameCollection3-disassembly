; ==========================================================================
; Konami Game Collection - vol3 - nem_3a4 (se ejecuta en 0x9800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09800


; ======================================================================
; CODIGO 0x9800..0x98bd  (189 bytes)
; ======================================================================


paso_del_jefe_de_la_fase_5:		; Espera a que se vacien las doce ranuras, deja 0x40 cuadros y arranca el jefe de esa fase
	ld a,(0c190h)		;9800
	dec a			;9803
	jr z,L_9837		;9804
	dec a			;9806
	jr z,acaba_el_jefe_de_la_fase_5		;9807
	ld hl,0c300h		;9809   ; Las doce ranuras de 0xC300
	ld de,00020h		;980c
	ld b,00ch		;980f
L_9811:
	ld a,(hl)			;9811
	and a			;9812
	ret nz			;9813
	add hl,de			;9814
	djnz L_9811		;9815
	ld a,040h		;9817   ; 0x40 cuadros
	ld (0c153h),a		;9819
	ld hl,00000h		;981c
	ld (0c116h),hl		;981f
	ld hl,(0c063h)		;9822   ; Pasada la distancia 0xFF, arranca en el paso 2
	ld de,000ffh		;9825   ; La distancia 0xFF
	call 0d360h		;9828
	jr c,L_9832		;982b
	ld a,002h		;982d
	ld (0c116h),a		;982f
L_9832:
	ld hl,0c190h		;9832
	inc (hl)			;9835
	ret			;9836
L_9837:
	call arranca_o_avanza		;9837
	call apunta_las_dos_torretas		;983a
	call corre_las_seis_piezas		;983d
	call corre_los_cinco_de_e7a0		;9840
	ld a,(0c117h)		;9843   ; 0xC117: el jefe ya esta en marcha
	and a			;9846
	ret z			;9847
	ld a,(0c790h)		;9848   ; Hasta que las dos casillas no esten a cero, sigue
	ld hl,0c7c0h		;984b   ; Y 0xC7C0
	or (hl)			;984e
	ret nz			;984f
	jr L_9832		;9850
acaba_el_jefe_de_la_fase_5:		; 0xC150 a uno
	ld a,001h		;9852
	ld (0c150h),a		;9854
	ret			;9857
arranca_o_avanza:		; Pasada la distancia 0x1A0 se enciende 0xC117; si no, cada 0xC0 cuadros avanza el guion de 0xC116
	ld hl,(0c063h)		;9858
	ld de,001a0h		;985b   ; La distancia 0x1A0
	call 0d360h		;985e
	jr c,L_9869		;9861
	ld a,001h		;9863
	ld (0c117h),a		;9865
	ret			;9868
L_9869:
	ld hl,0c153h		;9869   ; 0xC153: los cuadros que faltan
	dec (hl)			;986c
	ret nz			;986d
	ld (hl),0c0h		;986e   ; Otros 0xC0
	ld hl,0c116h		;9870
	ld a,(hl)			;9873
	inc (hl)			;9874
	and 00fh		;9875   ; Dieciseis pasos en redondo
	ld c,a			;9877
	ld b,000h		;9878
	ld hl,098bdh		;987a

; ----------------------------------------------------------------------
; EL BANCO DE LOS JEFES Y DE LOS CHOQUES CON EL MAPA
; En este banco viven los motores de los jefes de fase, la rutina que dice
; si un punto choca con el mapa, y buena parte del dibujado. Empieza de una
; forma rara: la primera instruccion NO esta entera aqui, sino que sus dos
; primeros bytes son los ultimos del banco 1.
; ----------------------------------------------------------------------
	add hl,bc			;987d   ; Aqui llega HL desde el banco 1
	ld a,(hl)			;987e
	exx			;987f
	ld c,a			;9880   ; El byte se guarda en el C alternativo
	exx			;9881
	ld de,0c790h		;9882   ; 0xC790 y 0xC7C0: si el jefe ya esta montado, no se vuelve a montar
	ld a,(de)			;9885
	and a			;9886
	jr z,L_988F		;9887
	ld de,0c7c0h		;9889
	ld a,(de)			;988c
	and a			;988d
	ret nz			;988e
L_988F:
	ld hl,098cdh		;988f   ; Diez bytes de 0x98CD a la ficha
	ld bc,0000ah		;9892
	ldir		;9895
	ld a,006h		;9897
	call 04008h		;9899
	exx			;989c
	bit 0,c		;989d   ; El bit 0 de C: la primera pieza
	exx			;989f
	push de			;98a0
	call nz,L_98B4		;98a1
	pop de			;98a4
	ld a,010h		;98a5
	call 04008h		;98a7
	exx			;98aa
	bit 1,c		;98ab   ; Y el bit 1: la segunda
	exx			;98ad
	ret z			;98ae
	ld hl,098e3h		;98af
	jr L_98B7		;98b2
L_98B4:
	ld hl,098d7h		;98b4
L_98B7:
	ld bc,0000ch		;98b7   ; Doce bytes de ficha
	ldir		;98ba
	ret			;98bc

; ----------------------------------------------------------------------
; DATOS tabla_8041: Cincuenta bytes a los que apunta el `ld hl,0x98BD` de la
;   instruccion partida: es lo primero que el codigo carga al entrar en este
;   banco.
;   0x98bd..0x98ef  (50 bytes)
DATA_tabla_8041:
	defb 002h,001h,001h,002h,003h,002h,001h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 98bd  ................
	defb 003h,000h,000h,040h,000h,0f0h,000h,000h,00ah,07fh,004h,000h,000h,000h,000h,000h	; 98cd  ...@............
	defb 021h,018h,006h,010h,006h,006h,004h,000h,000h,000h,000h,000h,016h,014h,006h,010h	; 98dd  !...............
	defb 020h,020h	; 98ed

; ======================================================================
; CODIGO 0x98ef..0x992c  (61 bytes)
; ======================================================================


corre_los_cinco_de_e7a0:		; Las cinco ranuras de 0xC7A0; solo las del tipo 4 hacen algo
	ld ix,0c7a0h		;98ef
	ld b,005h		;98f3   ; Cinco ranuras
L_98F5:
	push bc			;98f5
	ld a,(ix+000h)		;98f6
	cp 004h		;98f9   ; El tipo 4
	call z,dispara_la_pieza		;98fb
	pop bc			;98fe
	ld de,00010h		;98ff   ; Dieciseis bytes: la ranura siguiente
	add ix,de		;9902
	djnz L_98F5		;9904
	ret			;9906
dispara_la_pieza:		; Cada tantos cuadros -menos cuantos mas dificil- suelta un disparo desde donde diga la tabla de 0x992C
	dec (ix+007h)		;9907
	ret nz			;990a
	ld a,01bh		;990b   ; 0x1B menos la dificultad, partido por dos: los cuadros entre disparos
	ld hl,0c111h		;990d
	sub (hl)			;9910
	sra a		;9911
	ld (ix+007h),a		;9913
	ld a,(ix+006h)		;9916
	ld hl,0992ch		;9919   ; La tabla de 0x992C: de donde le sale el disparo a cada dibujo
	call 0484fh		;991c
	ld a,(ix+003h)		;991f
	add a,e			;9922
	ld e,a			;9923
	ld a,(ix+005h)		;9924
	add a,d			;9927
	ld d,a			;9928
	jp 05b46h		;9929   ; Y el banco 1 lo monta

; ----------------------------------------------------------------------
; DATOS tabla_80B0: Ochenta bytes que lee 0x9919.
;   0x992c..0x997c  (80 bytes)
DATA_tabla_80B0:
	defb 0f8h,004h,0f8h,00eh,0f8h,00eh,0fch,010h,0fah,018h,002h,028h,003h,028h,000h,028h	; 992c  ...........(.(.(
	defb 000h,030h,008h,030h,029h,006h,029h,00dh,029h,00dh,024h,00fh,01eh,018h,00eh,028h	; 993c  .0.0).).).$....(
	defb 006h,028h,000h,028h,000h,030h,0f8h,030h,029h,009h,029h,002h,029h,002h,024h,000h	; 994c  .(.(.0.0).).).$.
	defb 01eh,000h,00eh,000h,006h,000h,000h,000h,000h,000h,0f8h,000h,0f8h,00ah,0f8h,002h	; 995c  ................
	defb 0f8h,002h,0fch,000h,0fch,000h,002h,000h,002h,000h,00ch,000h,000h,000h,008h,000h	; 996c  ................

; ======================================================================
; CODIGO 0x997c..0x9a29  (173 bytes)
; ======================================================================


corre_las_seis_piezas:		; Las seis ranuras de 0xC790: cada una con su motor segun el tipo
	ld ix,0c790h		;997c
	ld b,006h		;9980   ; Seis ranuras
L_9982:
	push bc			;9982
	call paso_de_la_pieza		;9983
	pop bc			;9986
	ld de,00010h		;9987   ; Dieciseis bytes: la ranura siguiente
	add ix,de		;998a
	djnz L_9982		;998c
	ret			;998e
paso_de_la_pieza:		; Los tipos 3 y mas: el 3 se retira, y los demas giran hacia el dibujo que les toca
	ld a,(ix+000h)		;998f
	sub 003h		;9992   ; Por debajo del tipo 3 no hace nada
	ret m			;9994
	jr z,retira_la_pieza		;9995   ; El tipo 3 se retira
	dec (ix+008h)		;9997
	ret nz			;999a
	ld a,r		;999b   ; El registro R: de cinco a ocho cuadros por paso
	and 003h		;999d
	add a,005h		;999f
	ld (ix+008h),a		;99a1
	ld c,001h		;99a4
	ld a,(ix+00ah)		;99a6   ; El byte 10 es el dibujo de ahora y el 11 el que quiere alcanzar
	cp (ix+00bh)		;99a9
	ret z			;99ac
	jr c,L_99B1		;99ad
	ld c,0ffh		;99af
L_99B1:
	add a,c			;99b1   ; Un paso hacia el, arriba o abajo
	ld (ix+00ah),a		;99b2
	ld hl,09a29h		;99b5   ; La rampa de 0x9A29: el dibujo de verdad
	call 04003h		;99b8
	ld a,(hl)			;99bb
	ld (ix+006h),a		;99bc
	ret			;99bf
retira_la_pieza:		; Se va subiendo y apartandose de la nave, cambiando de dibujo, hasta salir por arriba
	dec (ix+00ah)		;99c0
	bit 4,(ix+00ah)		;99c3   ; El bit 4 del contador: alterna el dibujo
	ld c,001h		;99c7
	jr nz,L_99CC		;99c9
	dec c			;99cb
L_99CC:
	ld a,(ix+001h)		;99cc
	cp 002h		;99cf   ; Del paso 2 en adelante, sin alternar
	jr c,L_99D5		;99d1
	ld c,000h		;99d3
L_99D5:
	add a,a			;99d5
	add a,c			;99d6
	ld (ix+006h),a		;99d7
	dec (ix+008h)		;99da
	ret nz			;99dd
	ld (ix+008h),00ah		;99de   ; Diez cuadros por paso
	ld a,(ix+005h)		;99e2
	sub 008h		;99e5   ; Ocho puntos mas arriba
	cp 010h		;99e7   ; Por encima de la Y 0x10 se acaba
	jr c,apaga_la_pieza		;99e9
	ld (ix+005h),a		;99eb
	ld a,(ix+003h)		;99ee
	ld c,a			;99f1
	add a,010h		;99f2
	ld hl,0c204h		;99f4   ; 0xC204: hacia donde esta la nave
	cp (hl)			;99f7
	jr nc,L_9A0D		;99f8
	ld a,(ix+020h)		;99fa   ; El byte 32 dice hasta donde puede irse
	and a			;99fd
	ld b,090h		;99fe
	jr z,L_9A04		;9a00
	ld b,04eh		;9a02
L_9A04:
	ld a,008h		;9a04   ; Ocho a la derecha
	add a,c			;9a06   ; Ocho a la derecha
	cp b			;9a07   ; Con tope por la derecha
	ret nc			;9a08
	ld (ix+003h),a		;9a09
	ret			;9a0c
L_9A0D:
	ld a,(ix+010h)		;9a0d
	and a			;9a10
	jr z,L_9A15		;9a11
	ld b,038h		;9a13
L_9A15:
	ld a,0f8h		;9a15   ; U ocho a la izquierda
	add a,c			;9a17   ; El byte 16: hasta donde llega
	cp b			;9a18   ; Con tope
	ret c			;9a19
	ld (ix+003h),a		;9a1a
	ret			;9a1d
apaga_la_pieza:		; La ranura y sus dos marcas, a cero
	xor a			;9a1e
	ld (ix+000h),a		;9a1f
	ld (ix+010h),a		;9a22
	ld (ix+020h),a		;9a25
	ret			;9a28

; ----------------------------------------------------------------------
; DATOS rampa_81AD (tramo): Cuarenta bytes que lee 0x99B5: una cuesta abajo
;   (0x27, 0x26, 0x25, ...) y detras una cuesta arriba.
;   0x9a29..0x9a33  (10 bytes)  de 0x9a29..0x9a51 (40 bytes)
DATA_rampa_81AD:
	defb 027h,026h,025h,024h,023h,022h,021h,020h,01fh,01eh	; 9a29  '&%$#"! ..

; ----------------------------------------------------------------------
; DATOS tabla_A933: Cuatro bytes (0, 1, 2, 3) que lee 0xA92D del cartucho.
;   0x9a33..0x9a37  (4 bytes)
DATA_tabla_A933:
	defb 000h,001h,002h,003h	; 9a33

; ----------------------------------------------------------------------
; DATOS rampa_81AD (tramo): Cuarenta bytes que lee 0x99B5: una cuesta abajo
;   (0x27, 0x26, 0x25, ...) y detras una cuesta arriba.
;   0x9a37..0x9a51  (26 bytes)  de 0x9a29..0x9a51 (40 bytes)
DATA_rampa_81AD_9A37:
	defb 004h,005h,006h,007h,008h,009h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,00bh,00ah	; 9a37  ................
	defb 014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh	; 9a47  ..........

; ======================================================================
; CODIGO 0x9a51..0x9acc  (123 bytes)
; ======================================================================


apunta_las_dos_torretas:		; Las dos piezas de 0xC790 y 0xC7C0 miran hacia la nave: el angulo elige el dibujo de la torreta
	ld ix,0c790h		;9a51
	call apunta_una_torreta		;9a55
	ld ix,0c7c0h		;9a58
apunta_una_torreta:		; Mide hacia donde esta la nave y, con el angulo, saca de la tabla el dibujo que le toca a cada torreta
	ld a,(ix+000h)		;9a5c
	and a			;9a5f
	ret z			;9a60
	ld e,(ix+003h)		;9a61   ; La posicion de la pieza
	ld d,(ix+005h)		;9a64
	call 05c08h		;9a67   ; El banco 1 mide el angulo hasta la nave
	call apunta_la_otra		;9a6a
	ld a,(ix+020h)		;9a6d   ; El byte 32: la segunda torreta
	and a			;9a70
	ret z			;9a71
	bit 6,(ix+00ah)		;9a72   ; El bit 6 del dibujo: si esta girada, no apunta
	jr z,L_9A85		;9a76
	ld hl,09acch		;9a78   ; La tabla de 0x9ACC
	call dibujo_del_angulo		;9a7b   ; El dibujo de la torreta
	ld (ix+02bh),c		;9a7e   ; Se guarda el dibujo
	call esta_en_angulo		;9a81
	ret nc			;9a84
L_9A85:
	ld (ix+02bh),01dh		;9a85
	ret			;9a89
apunta_la_otra:		; Lo mismo para la torreta del byte 16, con la tabla de 0x9AEC
	ld a,(ix+010h)		;9a8a
	and a			;9a8d
	ret z			;9a8e
	bit 6,(ix+00ah)		;9a8f
	jr nz,L_9AA2		;9a93
	ld hl,09aech		;9a95   ; La tabla de 0x9AEC
	call dibujo_del_angulo		;9a98
	ld (ix+01bh),c		;9a9b
	call esta_en_angulo		;9a9e
	ret nc			;9aa1
L_9AA2:
	ld (ix+01bh),00ah		;9aa2
	ret			;9aa6
esta_en_angulo:		; Por encima de la Y 0x40, y con el dibujo entre 0x0A y 0x1E, la torreta puede apuntar
	ld a,(ix+005h)		;9aa7
	cp 040h		;9aaa   ; Por encima de la Y 0x40 no
	ret nc			;9aac
	ld a,c			;9aad
	sub 00ah		;9aae
	cp 014h		;9ab0
	ccf			;9ab2
	ret			;9ab3
dibujo_del_angulo:		; El angulo de 0xCC18 partido por ocho indexa la tabla, y el registro R le suma un pellizco de menos uno a uno
	ld a,(0cc18h)		;9ab4   ; 0xCC18: el angulo hasta la nave
	rra			;9ab7   ; Partido por ocho: treinta y dos pasos
	rra			;9ab8
	rra			;9ab9
	and 01fh		;9aba
	call 04003h		;9abc
	ld a,r		;9abf   ; El registro R otra vez: menos uno, cero o uno de temblor
	and 003h		;9ac1   ; La tabla, indexada por el angulo
	dec a			;9ac3
	cp 002h		;9ac4
	jr nz,L_9AC9		;9ac6
	xor a			;9ac8
L_9AC9:
	add a,(hl)			;9ac9
	ld c,a			;9aca
	ret			;9acb

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_torreta_A: Treinta y dos dibujos, uno por cada octavo de
;   angulo: los que ensena la torreta de 0xC7C0 segun hacia donde apunte. Los
;   lee 0x9A78.
;   0x9acc..0x9aec  (32 bytes)
DATA_dibujos_de_la_torreta_A:
	defb 015h,016h,018h,019h,01ah,01bh,01ch,01ch,01fh,01fh,020h,021h,022h,023h,025h,026h	; 9acc  .......... !"#%&
	defb 026h,026h,026h,026h,024h,025h,024h,023h,018h,017h,016h,017h,015h,015h,015h,015h	; 9adc  &&&&$%$#........

; ----------------------------------------------------------------------
; DATOS rom_04270: de la ROM de Nemesis, 0x04270-0x0434F (banco 2, en el
;   cartucho p02:8270): 50 de 223 bytes iguales; alli, dibujos_de_la_torreta_B
;   0x9aec..0x9bcb  (223 bytes)
DATA_rom_04270:
	defb 012h,012h,012h,012h,010h,011h,012h,011h,003h,002h,004h,002h,001h,001h,001h,001h	; 9aec  ................
	defb 001h,002h,004h,005h,006h,007h,008h,008h,00bh,00bh,00ch,00dh,00eh,00fh,011h,012h	; 9afc  ................
	defb 0afh,018h,002h,03eh,001h,032h,000h,0cch,0cdh,05ch,09bh,0ddh,021h,090h,0c7h,006h	; 9b0c  ...>.2...\..!...
	defb 006h,0c5h,0cdh,02eh,09bh,011h,010h,000h,0ddh,019h,0c1h,010h,0f4h,0c9h,0afh,032h	; 9b1c  ...............2
	defb 000h,0cch,0ddh,07eh,000h,0d6h,003h,0f8h,021h,0cbh,09ch,028h,003h,021h,0d5h,09ch	; 9b2c  ...~....!..(.!..
	defb 0ddh,07eh,006h,0cdh,04fh,048h,0ebh,046h,023h,04eh,023h,023h,0ebh,0ddh,06eh,003h	; 9b3c  .~..OH.F#N##..n.
	defb 0ddh,066h,005h,03ah,000h,0cch,0a7h,0f5h,0cch,066h,049h,0f1h,0c4h,07bh,049h,0c9h	; 9b4c  .f.:.....fI..{I.
	defb 0ddh,021h,090h,0c7h,0cdh,067h,09bh,0ddh,021h,0c0h,0c7h,0ddh,07eh,000h,0a7h,0c8h	; 9b5c  .!...g..!...~...
	defb 0ddh,07eh,006h,021h,0cbh,09ch,0cdh,04fh,048h,0ebh,023h,07eh,087h,087h,087h,047h	; 9b6c  .~.!...OH.#~...G
	defb 023h,04eh,0ddh,07eh,010h,0a7h,0c4h,0a3h,09bh,0ddh,07eh,020h,0a7h,0c8h,0ddh,07eh	; 9b7c  #N.~......~ ...~
	defb 026h,021h,0cbh,09bh,0cdh,003h,040h,07eh,0ddh,086h,005h,081h,0ddh,077h,025h,0ddh	; 9b8c  &!....@~.....w%.
	defb 07eh,003h,080h,0ddh,077h,023h,0c9h,021h,0d5h,09ch,0ddh,07eh,016h,0cdh,04fh,048h	; 9b9c  ~...w#.!...~..OH
	defb 013h,01ah,087h,087h,087h,0edh,044h,0ddh,086h,003h,0ddh,077h,013h,021h,0cbh,09bh	; 9bac  ......D....w.!..
	defb 0ddh,07eh,016h,0cdh,003h,040h,07eh,0ddh,086h,005h,081h,0ddh,077h,015h,0c9h	; 9bbc  .~...@~.....w..

; ----------------------------------------------------------------------
; DATOS desplazamiento_de_la_torreta: Cuarenta bytes, uno por dibujo: cuanto
;   se corre en Y la torreta respecto al centro de la pieza. Los leen 0x8339
;   del cartucho y 0x8365 del cartucho.
;   0x9bcb..0x9bf3  (40 bytes)
DATA_desplazamiento_de_la_torreta:
	defb 0f8h,0f8h,0f8h,000h,000h,000h,000h,000h,000h,000h,0f8h,0f8h,0f8h,000h,000h,000h	; 9bcb  ................
	defb 000h,000h,000h,000h,0f8h,0f8h,0f8h,0f0h,0e8h,0d8h,0d8h,0d8h,0d0h,0d0h,0f8h,0f8h	; 9bdb  ................
	defb 0f8h,0f0h,0e8h,0d8h,0d8h,0d8h,0d0h,0d0h	; 9beb  ........

; ----------------------------------------------------------------------
; DATOS rom_06E07: de la ROM de Nemesis, 0x06E07-0x06ED9 (banco 3, en el
;   cartucho p03:AE07): 159 de 210 bytes iguales; alli,
;   tabla_del_despachador_AE26
;   0x9bf3..0x9cc5  (210 bytes)
DATA_rom_06E07:
	defb 0ddh,07eh,004h,0b7h,0f2h,0feh,09bh,0ddh,036h,001h,080h,0cdh,05fh,07bh,011h,000h	; 9bf3  .~......6..._{..
	defb 0feh,0c3h,0feh,061h,0cdh,0bch,09ch,0cdh,084h,078h,0ddh,07eh,001h,0e6h,07fh,0cdh	; 9c03  ...a.....x.~....
	defb 00dh,040h,027h,09ch,045h,09ch,058h,09ch,065h,09ch,074h,09ch,08ch,09ch,09fh,09ch	; 9c13  .@'.E.X.e.t.....
	defb 0ach,09ch,0bbh,09ch,0ddh,07eh,006h,0feh,041h,0d0h,0ddh,034h,001h,011h,000h,002h	; 9c23  .....~..A..4....
	defb 0ddh,0cbh,001h,07eh,028h,003h,011h,000h,0feh,0cdh,0f7h,061h,011h,000h,0feh,0c3h	; 9c33  ...~(......a....
	defb 0feh,061h,0ddh,07eh,006h,0feh,009h,0d0h,0ddh,034h,001h,0ddh,036h,002h,011h,011h	; 9c43  .a.~.....4..6...
	defb 000h,000h,0c3h,0feh,061h,0ddh,035h,002h,0c0h,0ddh,034h,001h,011h,000h,002h,0c3h	; 9c53  ....a.5...4.....
	defb 0feh,061h,0ddh,07eh,006h,0feh,040h,0d8h,0ddh,034h,001h,011h,000h,000h,0c3h,0f7h	; 9c63  .a.~..@..4......
	defb 061h,0ddh,07eh,006h,0feh,0aeh,0d8h,0ddh,034h,001h,011h,000h,0feh,0ddh,0cbh,001h	; 9c73  a.~.....4.......
	defb 07eh,028h,003h,011h,000h,002h,0c3h,0f7h,061h,0ddh,07eh,006h,0feh,0e8h,0d8h,0ddh	; 9c83  ~(......a.~.....
	defb 034h,001h,0ddh,036h,002h,00fh,011h,000h,000h,0c3h,0feh,061h,0ddh,035h,002h,0c0h	; 9c93  4..6.......a.5..
	defb 0ddh,034h,001h,011h,000h,0feh,0c3h,0feh,061h,0ddh,07eh,006h,0feh,0b1h,0d0h,0ddh	; 9ca3  .4......a.~.....
	defb 034h,001h,011h,000h,000h,0c3h,0f7h,061h,0c9h,001h,006h,007h,021h,0c5h,09ch,0c3h	; 9cb3  4......a....!...
	defb 026h,07ch	; 9cc3

; ----------------------------------------------------------------------
; DATOS tabla_AED9: Seis bytes que lee 0xAED3 del cartucho.
;   0x9cc5..0x9ccb  (6 bytes)
DATA_tabla_AED9:
	defb 029h,02ah,02bh,02ch,02bh,02ah	; 9cc5

; ----------------------------------------------------------------------
; DATOS rom_14AA6: de la ROM de Nemesis, 0x14AA6-0x155DB (banco 10, en el
;   cartucho p10:AAA6): 1065 de 2869 bytes iguales; alli, tabla_AAA6,
;   datos_AAB0, relleno
;   0x9ccb..0xa800  (2869 bytes)
DATA_rom_14AA6:
	defb 025h,09dh,038h,09dh,04bh,09dh,052h,09dh,059h,09dh,05eh,09dh,076h,09dh,08eh,09dh	; 9ccb  %.8.K.R.Y.^.v...
	defb 0a6h,09dh,0beh,09dh,0d9h,09dh,0fah,09dh,015h,09eh,02ah,09eh,042h,09eh,05ah,09eh	; 9cdb  ..........*.B.Z.
	defb 072h,09eh,08ah,09eh,0a2h,09eh,0bah,09eh,0d5h,09eh,0f6h,09eh,011h,09fh,026h,09fh	; 9ceb  r.............&.
	defb 03eh,09fh,056h,09fh,06eh,09fh,086h,09fh,09eh,09fh,0b6h,09fh,0d1h,09fh,0f2h,09fh	; 9cfb  >.V.n...........
	defb 00dh,0a0h,022h,0a0h,03ah,0a0h,052h,0a0h,06ah,0a0h,082h,0a0h,09ah,0a0h,0b2h,0a0h	; 9d0b  ..".:.R.j.......
	defb 0cdh,0a0h,0eeh,0a0h,009h,0a1h,01eh,0a1h,036h,0a1h,004h,004h,008h,000h,0a2h,0a8h	; 9d1b  ........6.......
	defb 000h,0a3h,05eh,05fh,0a4h,0a5h,060h,061h,0a6h,000h,0a1h,0a7h,000h,004h,004h,008h	; 9d2b  ..^_..`a........
	defb 000h,0aah,0ach,000h,0adh,062h,063h,0aeh,0afh,064h,065h,0b0h,000h,0a9h,0abh,000h	; 9d3b  .....bc..de.....
	defb 002h,002h,000h,066h,067h,068h,069h,002h,002h,000h,06ah,0b1h,06bh,0b2h,001h,002h	; 9d4b  ...fghi...j.k...
	defb 000h,0b3h,0b4h,003h,007h,015h,04dh,04eh,000h,047h,048h,000h,04dh,04eh,000h,000h	; 9d5b  ......MN.GH.MN..
	defb 051h,000h,000h,04fh,050h,000h,04fh,050h,000h,044h,000h,003h,007h,015h,000h,04dh	; 9d6b  Q..OP.OP.D.....M
	defb 04eh,000h,04fh,050h,04dh,04eh,000h,054h,055h,000h,047h,048h,000h,04dh,04eh,000h	; 9d7b  N.OPMN.TU.GH.MN.
	defb 000h,044h,000h,003h,007h,015h,000h,04dh,04eh,000h,04dh,04eh,000h,047h,048h,000h	; 9d8b  .D.....MN.MN.GH.
	defb 05ch,05dh,04dh,04eh,000h,047h,048h,000h,000h,044h,000h,003h,007h,015h,000h,000h	; 9d9b  \]MN.GH..D......
	defb 045h,000h,044h,046h,047h,048h,000h,051h,000h,000h,044h,000h,000h,044h,000h,000h	; 9dab  E.DFGH.Q..D..D..
	defb 044h,000h,000h,004h,006h,018h,000h,000h,045h,049h,000h,044h,046h,04ah,054h,055h	; 9dbb  D.......EI.DFJTU
	defb 000h,000h,04fh,050h,000h,000h,044h,000h,000h,000h,044h,000h,000h,000h,006h,005h	; 9dcb  ..OP..D...D.....
	defb 01eh,000h,000h,000h,04bh,04bh,000h,000h,05ah,05bh,04ch,04ch,049h,000h,044h,000h	; 9ddb  ....KK..Z[LLI.D.
	defb 000h,000h,04ah,047h,048h,000h,000h,000h,000h,044h,000h,000h,000h,000h,000h,006h	; 9deb  ..JGH....D......
	defb 004h,018h,000h,000h,052h,049h,04bh,000h,000h,044h,053h,04ah,04ch,049h,04fh,050h	; 9dfb  ....RIK..DSJLIOP
	defb 000h,000h,000h,04ah,044h,000h,000h,000h,000h,000h,006h,003h,012h,000h,049h,051h	; 9e0b  ...JD.........IQ
	defb 044h,049h,000h,044h,04ah,000h,000h,04ah,044h,044h,000h,000h,000h,000h,000h,007h	; 9e1b  DI.DJ..JDD......
	defb 003h,015h,000h,000h,045h,056h,049h,04bh,000h,04dh,04eh,046h,057h,04ah,04ch,044h	; 9e2b  ....EVIK.MNFWJLD
	defb 04fh,050h,000h,000h,000h,000h,000h,007h,003h,015h,000h,000h,04bh,058h,000h,000h	; 9e3b  OP..........KX..
	defb 000h,000h,044h,04ch,059h,044h,045h,000h,04fh,050h,000h,000h,000h,046h,044h,003h	; 9e4b  ..DLYDE.OP...FD.
	defb 007h,015h,000h,044h,000h,000h,04fh,050h,000h,04fh,050h,000h,051h,000h,04dh,04eh	; 9e5b  ...D..OP.OP.Q.MN
	defb 000h,047h,048h,000h,04dh,04eh,000h,003h,007h,015h,000h,044h,000h,04dh,04eh,000h	; 9e6b  .GH.MN.....D.MN.
	defb 047h,048h,000h,054h,055h,000h,04dh,04eh,000h,000h,04fh,050h,000h,04dh,04eh,003h	; 9e7b  GH.TU.MN..OP.MN.
	defb 007h,015h,000h,044h,000h,047h,048h,000h,04dh,04eh,000h,000h,05ch,050h,000h,047h	; 9e8b  ...D.GH.MN..\P.G
	defb 048h,000h,04dh,04eh,000h,04dh,04eh,003h,007h,015h,044h,000h,000h,044h,000h,000h	; 9e9b  H.MN.MN...D..D..
	defb 044h,000h,000h,051h,000h,000h,047h,048h,000h,000h,044h,045h,000h,000h,046h,004h	; 9eab  D..Q..GH..DE..F.
	defb 006h,018h,044h,000h,000h,000h,044h,000h,000h,000h,04fh,050h,000h,000h,054h,055h	; 9ebb  ..D...D...OP..TU
	defb 000h,000h,000h,044h,045h,04bh,000h,000h,046h,04ch,006h,005h,01eh,044h,000h,000h	; 9ecb  ...DEK..FL...D..
	defb 000h,000h,000h,047h,048h,000h,000h,000h,000h,000h,044h,000h,000h,000h,04bh,000h	; 9edb  ...GH.....D...K.
	defb 05ah,05bh,049h,049h,04ch,000h,000h,000h,04ah,04ah,000h,006h,004h,018h,044h,000h	; 9eeb  Z[IIL...JJ....D.
	defb 000h,000h,000h,000h,04fh,050h,000h,000h,000h,04bh,000h,044h,052h,04bh,049h,04ch	; 9efb  ....OP...K.DRKIL
	defb 000h,000h,053h,04ch,04ah,000h,006h,003h,012h,044h,000h,000h,000h,000h,000h,044h	; 9f0b  ..SLJ....D.....D
	defb 04bh,000h,000h,04bh,044h,000h,04ch,051h,044h,04ch,000h,007h,003h,015h,04fh,050h	; 9f1b  K..KD.LQDL....OP
	defb 000h,000h,000h,000h,000h,04dh,04eh,045h,058h,04bh,049h,044h,000h,000h,046h,059h	; 9f2b  .....MNEXKID..FY
	defb 04ch,04ah,000h,007h,003h,015h,04fh,050h,000h,000h,000h,045h,044h,000h,044h,049h	; 9f3b  LJ....OP...ED.DI
	defb 056h,044h,046h,000h,000h,000h,04ah,057h,000h,000h,000h,003h,007h,015h,000h,044h	; 9f4b  VDF...JW.......D
	defb 000h,04dh,04eh,000h,04dh,04eh,000h,000h,051h,000h,000h,04fh,050h,000h,047h,048h	; 9f5b  .MN.MN..Q..OP.GH
	defb 000h,04fh,050h,003h,007h,015h,000h,044h,000h,000h,04fh,050h,000h,047h,048h,000h	; 9f6b  .OP....D..OP.GH.
	defb 054h,055h,000h,04fh,050h,04dh,04eh,000h,04fh,050h,000h,003h,007h,015h,000h,044h	; 9f7b  TU.OPMN.OP.....D
	defb 000h,000h,047h,048h,000h,04fh,050h,05ah,05bh,000h,047h,048h,000h,04fh,050h,000h	; 9f8b  ..GH.OPZ[.GH.OP.
	defb 04fh,050h,000h,003h,007h,015h,000h,000h,044h,000h,000h,044h,000h,000h,044h,000h	; 9f9b  OP......D..D..D.
	defb 000h,051h,000h,047h,048h,045h,044h,000h,046h,000h,000h,004h,006h,018h,000h,000h	; 9fab  .Q.GHED.F.......
	defb 000h,044h,000h,000h,000h,044h,000h,000h,04dh,04eh,000h,000h,054h,055h,04bh,045h	; 9fbb  .D...D..MN..TUKE
	defb 044h,000h,04ch,046h,000h,000h,006h,005h,01eh,000h,000h,000h,000h,000h,044h,000h	; 9fcb  D.LF..........D.
	defb 000h,000h,000h,047h,048h,04bh,000h,000h,000h,044h,000h,04ch,049h,049h,05ch,05dh	; 9fdb  ...GHK...D.LII\]
	defb 000h,000h,04ah,04ah,000h,000h,000h,006h,004h,018h,000h,000h,000h,000h,000h,044h	; 9feb  ..JJ...........D
	defb 04bh,000h,000h,000h,04dh,04eh,04ch,049h,04bh,052h,044h,000h,000h,04ah,04ch,053h	; 9ffb  K...MNLIKRD..JLS
	defb 000h,000h,006h,003h,012h,000h,000h,000h,000h,000h,044h,044h,04bh,000h,000h,04bh	; a00b  ..........DDK..K
	defb 044h,000h,04ch,044h,051h,04ch,000h,007h,003h,015h,000h,000h,000h,000h,000h,04dh	; a01b  D.LDQL.........M
	defb 04eh,044h,049h,04bh,058h,045h,04fh,050h,000h,04ah,04ch,059h,046h,000h,000h,007h	; a02b  NDIKXEOP.JLYF...
	defb 003h,015h,044h,045h,000h,000h,000h,04dh,04eh,000h,046h,044h,056h,049h,044h,000h	; a03b  ..DE...MN.FDVID.
	defb 000h,000h,000h,057h,04ah,000h,000h,003h,007h,015h,000h,04fh,050h,000h,047h,048h	; a04b  ...WJ......OP.GH
	defb 000h,04fh,050h,000h,051h,000h,04dh,04eh,000h,04dh,04eh,000h,000h,044h,000h,003h	; a05b  .OP.Q.MN.MN..D..
	defb 007h,015h,04fh,050h,000h,04dh,04eh,000h,000h,04fh,050h,000h,054h,055h,000h,047h	; a06b  ..OP.MN..OP.TU.G
	defb 048h,000h,04fh,050h,000h,044h,000h,003h,007h,015h,04fh,050h,000h,04fh,050h,000h	; a07b  H.OP.D....OP.OP.
	defb 047h,048h,000h,05ah,05bh,000h,000h,04fh,050h,000h,047h,048h,000h,044h,000h,003h	; a08b  GH.Z[..OP.GH.D..
	defb 007h,015h,045h,000h,000h,046h,044h,000h,000h,047h,048h,000h,000h,051h,000h,000h	; a09b  ..E..FD..GH..Q..
	defb 044h,000h,000h,044h,000h,000h,044h,004h,006h,018h,049h,045h,000h,000h,04ah,046h	; a0ab  D..D..D...IE..JF
	defb 044h,000h,000h,000h,054h,055h,000h,000h,04dh,04eh,000h,000h,000h,044h,000h,000h	; a0bb  D...TU..MN...D..
	defb 000h,044h,006h,005h,01eh,000h,04bh,04bh,000h,000h,000h,049h,04ch,04ch,05ch,05dh	; a0cb  .D....KK...ILL\]
	defb 000h,04ah,000h,000h,000h,044h,000h,000h,000h,000h,000h,047h,048h,000h,000h,000h	; a0db  .J...D.....GH...
	defb 000h,000h,044h,006h,004h,018h,000h,04bh,049h,052h,000h,000h,049h,04ch,04ah,053h	; a0eb  ..D....KIR..ILJS
	defb 044h,000h,04ah,000h,000h,000h,04dh,04eh,000h,000h,000h,000h,000h,044h,006h,003h	; a0fb  D.J...MN.....D..
	defb 012h,000h,049h,044h,051h,049h,000h,044h,04ah,000h,000h,04ah,044h,000h,000h,000h	; a10b  ..IDQI.DJ..JD...
	defb 000h,000h,044h,007h,003h,015h,000h,04bh,049h,056h,045h,000h,000h,044h,04ch,04ah	; a11b  ..D....KIVE..DLJ
	defb 057h,046h,04fh,050h,000h,000h,000h,000h,000h,04dh,04eh,007h,003h,015h,000h,000h	; a12b  WFOP.....MN.....
	defb 000h,058h,04bh,000h,000h,000h,045h,044h,059h,04ch,044h,000h,044h,046h,000h,000h	; a13b  .XK...EDYLD.DF..
	defb 000h,04dh,04eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a14b  .MN.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a15b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a16b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a17b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a18b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a19b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1ab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1bb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1cb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1db  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1eb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1fb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a20b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a21b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a22b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a23b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a24b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a25b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a26b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a27b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a28b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a29b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2ab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2bb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2cb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2db  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2eb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2fb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a30b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a31b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a32b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a33b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a34b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a35b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a36b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a37b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a38b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a39b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3ab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3bb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3cb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3db  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3eb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3fb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a40b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a41b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a42b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a43b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a44b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a45b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a46b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a47b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a48b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a49b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4ab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4bb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4cb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4db  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4eb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4fb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a50b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a51b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a52b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a53b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a54b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a55b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a56b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a57b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a58b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a59b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5ab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5bb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5cb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5db  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5eb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5fb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a60b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a61b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a62b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a63b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a64b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a65b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a66b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a67b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a68b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a69b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6ab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6bb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6cb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6db  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6eb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6fb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a70b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a71b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a72b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a73b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a74b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a75b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a76b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a77b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a78b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a79b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7ab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7bb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7cb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7db  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7eb  ................
	defb 000h,000h,000h,000h,000h	; a7fb
