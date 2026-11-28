; ==========================================================================
; Konami Game Collection - vol3 - nem_39c (se ejecuta en 0x9800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09800


; ======================================================================
; CODIGO 0x9800..0x9925  (293 bytes)
; ======================================================================


corre_los_cuatro_de_e880:		; Las cuatro fichas de ocho bytes de 0xC880, una por una
	ld ix,0c880h		;9800
	ld b,004h		;9804   ; Cuatro fichas
L_9806:
	push bc			;9806
	ld a,(ix+000h)		;9807
	and a			;980a
	call nz,paso_de_uno_de_e880		;980b
	pop bc			;980e
	ld de,00008h		;980f   ; Ocho bytes por ficha
	add ix,de		;9812
	djnz L_9806		;9814
	ret			;9816
paso_de_uno_de_e880:		; Se corre con el scroll y, al salirse, se apaga; si no, le toca su paso
	ld a,(0c100h)		;9817   ; Solo en los pasos con columna nueva
	and a			;981a
	jr z,L_982C		;981b
	ld a,(ix+003h)		;981d
	sub 008h		;9820   ; Ocho puntos a la izquierda
	ld (ix+003h),a		;9822
	jr nc,L_982C		;9825
	ld (ix+000h),000h		;9827   ; Fuera de pantalla, la ficha se apaga
	ret			;982b
L_982C:
	ld a,(ix+001h)		;982c   ; El byte 1: por que paso va
	dec a			;982f
	jr z,paso_1_de_e880		;9830
	dec a			;9832
	jr z,paso_2_de_e880		;9833
	dec a			;9835
	jr z,paso_3_de_e880		;9836
	dec (ix+004h)		;9838   ; El byte 4: los cuadros que faltan
	ret nz			;983b
	bit 0,(ix+000h)		;983c   ; El bit 0 del tipo: unos se corren y otros no
	jr z,L_984A		;9840
	ld a,(ix+002h)		;9842
	sub 008h		;9845
	ld (ix+002h),a		;9847
L_984A:
	ld (ix+004h),005h		;984a   ; Cinco cuadros hasta el siguiente
	inc (ix+005h)		;984e   ; El byte 5: tres pasos y cambia
	ld a,(ix+005h)		;9851
	cp 003h		;9854
	ret c			;9856
	inc (ix+001h)		;9857
	ret			;985a
paso_1_de_e880:		; Cada cinco cuadros da un paso de ocho puntos, arriba o abajo segun el bit 0 del tipo, y al agotar el byte 7 se para 0x18 cuadros
	dec (ix+004h)		;985b   ; El byte 4: los cuadros hasta el paso siguiente
	ret nz			;985e
	ld (ix+004h),005h		;985f   ; Cinco cuadros por paso
	dec (ix+007h)		;9863   ; El byte 7: los pasos que le quedan
	jr nz,un_paso_de_ocho		;9866
	inc (ix+001h)		;9868
	ld (ix+004h),018h		;986b   ; 0x18 cuadros parado, y el byte 5 a 0x30
	ld (ix+005h),030h		;986f
	ret			;9873
un_paso_de_ocho:		; El bit 0 del tipo dice si sube o si baja
	bit 0,(ix+000h)		;9874   ; El bit 0 del tipo
	jr z,L_9883		;9878
	ld a,(ix+002h)		;987a   ; Ocho puntos hacia arriba...
	sub 008h		;987d
	ld (ix+002h),a		;987f
	ret			;9882
L_9883:
	ld a,(ix+002h)		;9883   ; ...u ocho hacia abajo
	add a,008h		;9886
	ld (ix+002h),a		;9888
	ret			;988b
paso_2_de_e880:		; El byte 6 a cero y 0x20 cuadros de espera
	ld (ix+006h),000h		;988c   ; El byte 6 a cero: la torreta se mete
	dec (ix+004h)		;9890   ; 0x20 cuadros dentro
	ret nz			;9893
	inc (ix+001h)		;9894
	ld (ix+004h),020h		;9897
	ret			;989b
paso_3_de_e880:		; El byte 6 a uno, y al agotarse la espera suelta el abanico y vuelve al paso 2
	ld (ix+006h),001h		;989c   ; El byte 6 a uno: la torreta asoma
	dec (ix+004h)		;98a0
	ret nz			;98a3
	call suelta_el_abanico		;98a4   ; Y suelta el abanico
	dec (ix+001h)		;98a7
	ld a,(0c111h)		;98aa   ; La dificultad partida por dos, restada de 0x18: lo que tarda en volver a disparar
	sra a		;98ad
	ld c,a			;98af
	ld a,018h		;98b0
	sub c			;98b2
	ld (ix+004h),a		;98b3
	ret			;98b6

; ----------------------------------------------------------------------
; EL ABANICO DE TRES DISPAROS
; Este bicho no dispara uno: dispara tres, abiertos en abanico alrededor
; de la nave. Se mide el angulo hasta ella -0xCC18-, se queda con su
; nibble alto, que son dieciseis direcciones en redondo, y se sueltan tres
; disparos con ese numero, con el de al lado y con el de antes. Las dos
; velocidades de cada direccion estan hechas de antemano en la tabla de
; 0x9925: cuatro bytes por direccion, dos palabras.
; ----------------------------------------------------------------------
suelta_el_abanico:		; Mide el angulo hasta la nave y suelta tres disparos: el de ese angulo, el de al lado y el de antes
	ld a,(ix+002h)		;98b7   ; Su fila y su columna, mas 0x10: del centro del bicho
	add a,010h		;98ba
	ld e,a			;98bc
	ld a,(ix+003h)		;98bd
	add a,010h		;98c0
	ld d,a			;98c2
	call 05c08h		;98c3   ; De ahi sale el angulo hasta la nave, en 0xCC18
	ld c,000h		;98c6   ; El de en medio...
	call mete_un_disparo		;98c8
	ld c,001h		;98cb   ; ...el de al lado...
	call mete_un_disparo		;98cd
	ld c,0ffh		;98d0   ; ...y el de antes
mete_un_disparo:		; Busca ranura libre en las diez de 0xC500 y la rellena con la posicion y con la velocidad que le toca a esa direccion
	ld a,(0cc18h)		;98d2   ; El nibble alto del angulo: dieciseis direcciones
	rra			;98d5
	rra			;98d6
	rra			;98d7
	rra			;98d8
	add a,c			;98d9   ; Mas el desvio del abanico
	and 00fh		;98da
	ld (0cc00h),a		;98dc
	ld hl,0c500h		;98df   ; Las diez ranuras de 0xC500, de 0x20 en 0x20
	ld de,00020h		;98e2
	ld b,00ah		;98e5
	xor a			;98e7
L_98E8:
	cp (hl)			;98e8   ; La primera con el primer byte a cero
	jr z,L_98EF		;98e9
	add hl,de			;98eb
	djnz L_98E8		;98ec
	ret			;98ee
L_98EF:
	ld (hl),001h		;98ef   ; Ocupada
	inc l			;98f1
	inc l			;98f2
	inc l			;98f3
	inc l			;98f4
	ld a,(ix+002h)		;98f5   ; La fila del bicho mas 0x10
	add a,010h		;98f8
	ld (hl),a			;98fa
	inc l			;98fb
	inc l			;98fc
	ld a,(ix+003h)		;98fd   ; Y su columna
	add a,010h		;9900
	ld (hl),a			;9902
	ld de,09925h		;9903   ; La tabla de 0x9925: cuatro bytes por direccion
	ld a,(0cc00h)		;9906
	add a,a			;9909
	add a,a			;990a
	call 04008h		;990b
	inc l			;990e
	ex de,hl			;990f
	ld bc,00004h		;9910
	ldir		;9913   ; Las dos velocidades, de un tiron
	ex de,hl			;9915
	ld (hl),000h		;9916   ; El patron y el color
	inc l			;9918
	ld (hl),088h		;9919   ; El dibujo 0x88 en color 9
	inc l			;991b
	ld (hl),009h		;991c
	ld de,0000eh		;991e   ; Catorce bytes mas alla, la marca de vivo
	add hl,de			;9921
	ld (hl),001h		;9922
	ret			;9924

; ----------------------------------------------------------------------
; DATOS rom_0726A: de la ROM de Nemesis, 0x0726A-0x073C7 (banco 3, en el
;   cartucho p03:B26A): 325 de 349 bytes iguales; alli, tabla_B26A, tabla_B366
;   0x9925..0x9a82  (349 bytes)
DATA_rom_0726A:
	defw 00000h,00280h	; 9925
	defw 000f5h,0024fh	; 9929
	defw 001c5h,001c5h	; 992d
	defw 0024fh,000f5h	; 9931
	defw 00280h,00000h	; 9935
	defw 0024fh,0ff0bh	; 9939
	defw 001c5h,0fe3bh	; 993d
	defw 000f5h,0fdb1h	; 9941
	defw 00000h,0fd80h	; 9945
	defw 0ff0bh,0fdb1h	; 9949
	defw 0fe3bh,0fe3bh	; 994d
	defw 0fdb1h,0ff0bh	; 9951
	defw 0fd80h,00000h	; 9955
	defw 0fdb1h,000f5h	; 9959
	defw 0fe3bh,001c5h	; 995d
	defw 0ff0bh,0024fh	; 9961
	defw 021ddh,0c700h	; 9965
	defw 00806h,0cdc5h	; 9969
	defw 09978h,011c1h	; 996d
	defw 00008h,019ddh	; 9971
	defw 0f410h,0ddc9h	; 9975
	defw 0007eh,0c8a7h	; 9979
	defw 095cdh,03a99h	; 997d
	defw 0c100h,0c8a7h	; 9981
	defw 07eddh,0d603h	; 9985
	defw 03008h,0dd05h	; 9989
	defw 00036h,0c900h	; 998d
	defw 077ddh,0c903h	; 9991
	defw 07eddh,0fe00h	; 9995
	defw 0d205h,09a2bh	; 9999
	defw 07eddh,03d01h	; 999d
	defw 01b28h,0283dh	; 99a1
	defw 0dd25h,00435h	; 99a5
	defw 0ddc0h,00436h	; 99a9
	defw 0dd08h,00634h	; 99ad
	defw 034ddh,0dd07h	; 99b1
	defw 0077eh,004feh	; 99b5
	defw 0ddd8h,00134h	; 99b9
	defw 0cdc9h,099e7h	; 99bd
	defw 0ddd8h,00634h	; 99c1
	defw 036ddh,00804h	; 99c5
	defw 0ef18h,0e7cdh	; 99c9
	defw 03899h,0dd10h	; 99cd
	defw 00435h,0ddc0h	; 99d1
	defw 00436h,0dd08h	; 99d5
	defw 0cde5h,09a07h	; 99d9
	defw 0e1ddh,0ddc9h	; 99dd
	defw 00635h,035ddh	; 99e1
	defw 0c901h,056ddh	; 99e5
	defw 03a03h,0c206h	; 99e9
	defw 0dd67h,0007eh	; 99ed
	defw 0283dh,03d0dh	; 99f1
	defw 00328h,0283dh	; 99f5
	defw 07a07h,030c6h	; 99f9
	defw 094d8h,0c93fh	; 99fd
	defw 0d67ah,0d820h	; 9a01
	defw 0c994h,07eddh	; 9a05
	defw 08700h,02121h	; 9a09
	defw 0cd9ah,04003h	; 9a0d
	defw 07eddh,08602h	; 9a11
	defw 0235fh,07eddh	; 9a15
	defw 08603h,00e57h	; 9a19
	defw 03e00h,0c31ch	; 9a1d
	defw 05faah,0f010h	; 9a21
	defw 02810h,0f010h	; 9a25
	defw 02810h,07eddh	; 9a29
	defw 0fe00h,0d009h	; 9a2d
	defw 07eddh,0a704h	; 9a31
	defw 0ddc8h,00435h	; 9a35
	defw 021c0h,0c880h	; 9a39
	defw 00406h,00811h	; 9a3d
	defw 0af00h,028beh	; 9a41
	defw 01907h,0fa10h	; 9a45
	defw 034ddh,0c904h	; 9a49
	defw 0cbddh,04600h	; 9a4d
	defw 0013eh,00120h	; 9a51
	defw 0773ch,0362ch	; 9a55
	defw 02c00h,07eddh	; 9a59
	defw 0d600h,01105h	; 9a5d
	defw 09a82h,0cd87h	; 9a61  -> DATA_tabla_B3C7 0xcd87
	defw 04008h,0131ah	; 9a65
	defw 086ddh,07702h	; 9a69
	defw 01a2ch,086ddh	; 9a6d
	defw 07703h,0362ch	; 9a71
	defw 02c05h,00036h	; 9a75
	defw 0362ch,02c00h	; 9a79
	defw 07eddh,07707h	; 9a7d
	defb 0c9h	; 9a81

; ----------------------------------------------------------------------
; DATOS tabla_B3C7: Once bytes que lee 0xB3A5 del cartucho con `ld de,0x9A82`.
;   0x9a82..0x9a8d  (11 bytes)
DATA_tabla_B3C7:
	defb 000h,008h,018h,008h,0f8h,000h,008h,000h,0afh,018h,002h	; 9a82  ...........

; ----------------------------------------------------------------------
; DATOS rom_073D0: de la ROM de Nemesis, 0x073D0-0x07729 (banco 3, en el
;   cartucho p03:B3D0): 550 de 857 bytes iguales; alli, tabla_B3C7, tabla_B537
;   0x9a8d..0x9de6  (857 bytes)
DATA_rom_073D0:
	defb 03eh,0ffh,0ddh,021h,000h,0c7h,006h,008h,032h,000h,0cch,0c5h,0cdh,0a5h,09ah,0c1h	; 9a8d  >..!....2.......
	defb 011h,008h,000h,0ddh,019h,010h,0f4h,0c9h,0ddh,07eh,000h,0a7h,0c8h,0feh,005h,0d2h	; 9a9d  .........~......
	defb 0d1h,09ah,0ddh,07eh,006h,021h,0f4h,09bh,0cdh,04fh,048h,001h,005h,005h,0ddh,06eh	; 9aad  ...~.!...OH....n
	defb 002h,0ddh,066h,003h,03ah,000h,0cch,0a7h,0cah,066h,049h,0c3h,07bh,049h,0afh,032h	; 9abd  ..f.:....fI.{I.2
	defb 000h,0cch,018h,0e7h,03ah,000h,0cch,0a7h,0c8h,0ddh,07eh,000h,0d6h,005h,021h,006h	; 9acd  ....:.....~...!.
	defb 09eh,0cdh,04fh,048h,0ebh,04eh,023h,046h,023h,0ebh,018h,0d2h,0afh,018h,008h,03ah	; 9add  ..OH.N#F#......:
	defb 061h,0c0h,0feh,005h,0c0h,03eh,0ffh,032h,000h,0cch,0ddh,021h,080h,0c8h,006h,004h	; 9aed  a....>.2...!....
	defb 0c5h,0ddh,07eh,000h,0a7h,0c4h,00eh,09bh,0c1h,011h,008h,000h,0ddh,019h,010h,0f0h	; 9afd  ..~.............
	defb 0c9h,0ddh,07eh,001h,0a7h,028h,01fh,0ddh,07eh,006h,011h,0e6h,09dh,0a7h,028h,003h	; 9b0d  ..~..(..~.....(.
	defb 011h,0f6h,09dh,001h,004h,004h,0ddh,06eh,002h,0ddh,066h,003h,03ah,000h,0cch,0a7h	; 9b1d  .......n..f.:...
	defb 0cah,066h,049h,0c3h,07bh,049h,0ddh,07eh,000h,03dh,020h,00bh,011h,0e6h,09dh,006h	; 9b2d  .fI.{I.~.= .....
	defb 004h,0ddh,04eh,005h,00ch,018h,0dfh,011h,0e6h,09dh,0ddh,07eh,005h,04fh,0d6h,003h	; 9b3d  ..N........~.O..
	defb 0edh,044h,087h,087h,0cdh,008h,040h,006h,004h,00ch,018h,0cah,0cdh,075h,09bh,028h	; 9b4d  .D....@......u.(
	defb 0fbh,0d8h,021h,009h,0c1h,034h,018h,0f4h,03ah,000h,0c1h,0a7h,0c8h,03eh,0f8h,032h	; 9b5d  ..!..4..:....>.2
	defb 004h,0cch,0cdh,075h,09bh,028h,0fbh,0c9h,03ah,009h,0c1h,087h,087h,021h,07ch,09eh	; 9b6d  ...u.(..:....!|.
	defb 0cdh,003h,040h,05eh,023h,056h,023h,04eh,023h,046h,02ah,063h,0c0h,0cdh,060h,0d3h	; 9b7d  ..@^#V#N#F*c..`.
	defb 0c0h,021h,009h,0c1h,034h,021h,000h,0c7h,01eh,008h,0afh,07eh,0a7h,028h,009h,03eh	; 9b8d  .!..4!.....~.(.>
	defb 008h,085h,06fh,01dh,020h,0f5h,0afh,0c9h,078h,03ch,0e6h,00fh,077h,0feh,005h,030h	; 9b9d  ..o. ...x<..w..0
	defb 029h,03ah,004h,0cch,0feh,0f8h,028h,003h,036h,000h,0c9h,02ch,036h,000h,02ch,071h	; 9bad  ):....(.6..,6.,q
	defb 02ch,036h,0c0h,02ch,036h,008h,02ch,036h,00fh,02ch,078h,087h,05fh,087h,083h,077h	; 9bbd  ,6.,6.,6.,x._..w
	defb 02ch,036h,000h,03eh,00ch,0cdh,000h,0ach,0afh,0c9h,02ch,036h,000h,02ch,071h,02ch	; 9bcd  ,6.>......,6.,q,
	defb 03ah,004h,0cch,077h,02ch,036h,030h,02ch,036h,00ch,02ch,077h,02ch,078h,01fh,01fh	; 9bdd  :..w,60,6.,w,x..
	defb 01fh,01fh,0e6h,00fh,077h,0afh,0c9h,024h,09ch,03dh,09ch,056h,09ch,06fh,09ch,088h	; 9bed  ....w..$.=.V.o..
	defb 09ch,0a1h,09ch,0bah,09ch,0bah,09ch,0bah,09ch,0bah,09ch,0bah,09ch,0bah,09ch,0bah	; 9bfd  ................
	defb 09ch,0d3h,09ch,0ech,09ch,005h,09dh,01eh,09dh,037h,09dh,050h,09dh,069h,09dh,082h	; 9c0d  .........7.P.i..
	defb 09dh,09bh,09dh,0b4h,09dh,0cdh,09dh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a1h,044h,0a8h,0a9h,000h	; 9c2d  ............D...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a1h	; 9c3d  ................
	defb 044h,0a8h,0a9h,000h,045h,0aeh,049h,04ah,000h,000h,000h,000h,000h,000h,000h,000h	; 9c4d  D...E.IJ........
	defb 000h,000h,000h,0a1h,044h,0a8h,0a9h,000h,045h,0aeh,049h,04ah,000h,0a2h,0a3h,0abh	; 9c5d  ....D...E.IJ....
	defb 04bh,0afh,000h,000h,000h,000h,000h,0a1h,044h,0a8h,0a9h,000h,045h,0aeh,049h,04ah	; 9c6d  K.......D...E.IJ
	defb 000h,0a2h,0a3h,0abh,04bh,0afh,0a5h,047h,0ach,0aah,04ch,0a1h,044h,0a8h,0a9h,000h	; 9c7d  ....K..G..L.D...
	defb 045h,0aeh,049h,04ah,000h,0a2h,0a3h,0abh,04bh,0afh,0a5h,047h,0ach,0aah,04ch,0a6h	; 9c8d  E.IJ....K..G..L.
	defb 0a7h,048h,0adh,04dh,0a1h,044h,0a8h,0a9h,000h,045h,0aeh,049h,04ah,000h,046h,0a4h	; 9c9d  .H.M.D...E.IJ.F.
	defb 0abh,04bh,0afh,0a5h,047h,0ach,0aah,04ch,0a6h,0a7h,048h,0adh,04dh,0c1h,024h,0c8h	; 9cad  .K..G..L..H.M.$.
	defb 0c9h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cbd  ................
	defb 000h,000h,000h,000h,000h,000h,025h,0ceh,029h,02ah,000h,0c1h,024h,0c8h,0c9h,000h	; 9ccd  ......%.)*..$...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c2h	; 9cdd  ................
	defb 0c3h,0cbh,02bh,0cfh,025h,0ceh,029h,02ah,000h,0c1h,024h,0c8h,0c9h,000h,000h,000h	; 9ced  ..+.%.)*..$.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c5h,027h,0cch,0cah,02ch,0c2h,0c3h,0cbh	; 9cfd  .........'..,...
	defb 02bh,0cfh,025h,0ceh,029h,02ah,000h,0c1h,024h,0c8h,0c9h,000h,000h,000h,000h,000h	; 9d0d  +.%.)*..$.......
	defb 000h,0c6h,0c7h,028h,0cdh,02dh,0c5h,027h,0cch,0cah,02ch,0c2h,0c3h,0cbh,02bh,0cfh	; 9d1d  ...(.-.'..,...+.
	defb 025h,0ceh,029h,02ah,000h,0c1h,024h,0c8h,0c9h,000h,0c6h,0c7h,028h,0cdh,02dh,0c5h	; 9d2d  %.)*..$.....(.-.
	defb 027h,0cch,0cah,02ch,026h,0c4h,0cbh,02bh,0cfh,025h,0ceh,029h,02ah,000h,0c1h,024h	; 9d3d  '..,&..+.%.)*..$
	defb 0c8h,0c9h,000h,000h,0dah,0d9h,069h,0d2h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d4d  ......i.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,06fh,06eh,0dfh	; 9d5d  .............on.
	defb 06ah,000h,0dah,0d9h,069h,0d2h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d6d  j...i...........
	defb 000h,000h,000h,000h,000h,0e0h,070h,0dch,0d4h,0d3h,000h,06fh,06eh,0dfh,06ah,000h	; 9d7d  ......p....on.j.
	defb 0dah,0d9h,069h,0d2h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,071h,0dbh	; 9d8d  ..i...........q.
	defb 0ddh,06ch,0d6h,0e0h,070h,0dch,0d4h,0d3h,000h,06fh,06eh,0dfh,06ah,000h,0dah,0d9h	; 9d9d  .l..p....on.j...
	defb 069h,0d2h,000h,000h,000h,000h,000h,072h,0deh,06dh,0d8h,0d7h,071h,0dbh,0ddh,06ch	; 9dad  i......r.m..q..l
	defb 0d6h,0e0h,070h,0dch,0d4h,0d3h,000h,06fh,06eh,0dfh,06ah,000h,0dah,0d9h,069h,0d2h	; 9dbd  ..p....on.j...i.
	defb 072h,0deh,06dh,0d8h,0d7h,071h,0dbh,0ddh,06ch,0d6h,0e0h,070h,0dch,0d5h,06bh,000h	; 9dcd  r.m..q..l..p..k.
	defb 06fh,06eh,0dfh,06ah,000h,0dah,0d9h,069h,0d2h	; 9ddd  on.j...i.

; ----------------------------------------------------------------------
; DATOS tabla_B729: Dieciseis bytes que leen 0xB45C del cartucho, 0xB47E del
;   cartucho y 0xB489 del cartucho.
;   0x9de6..0x9df6  (16 bytes)
DATA_tabla_B729:
	defb 0b2h,04eh,052h,0b5h,0b3h,04fh,053h,0b6h,0b4h,050h,054h,0b7h,000h,051h,055h,000h	; 9de6  .NR..OS..PT..QU.

; ----------------------------------------------------------------------
; DATOS tabla_B739: Dieciseis bytes que lee 0xB462 del cartucho.
;   0x9df6..0x9e06  (16 bytes)
DATA_tabla_B739:
	defb 0b2h,04eh,052h,0b5h,0b3h,04fh,053h,0b6h,0b4h,056h,057h,0b7h,000h,058h,059h,000h	; 9df6  .NR..OS..VW..XY.

; ----------------------------------------------------------------------
; DATOS rom_07749: de la ROM de Nemesis, 0x07749-0x077BF (banco 3, en el
;   cartucho p03:B749): 102 de 118 bytes iguales; alli, tabla_B749
;   0x9e06..0x9e7c  (118 bytes)
DATA_rom_07749:
	defb 016h,09eh,030h,09eh,04ah,09eh,050h,09eh,056h,09eh,056h,09eh,070h,09eh,076h,09eh	; 9e06  ..0.J.P.V.V.p.v.
	defb 004h,006h,05ah,000h,000h,000h,000h,05fh,05bh,05ch,05dh,062h,061h,060h,05eh,005h	; 9e16  ..Z...._[\]ba`^.
	defb 002h,007h,00ah,063h,000h,006h,004h,009h,00bh,000h,004h,006h,000h,03ch,03ah,03fh	; 9e26  ...c.........<:?
	defb 041h,000h,068h,03bh,038h,03dh,040h,011h,065h,066h,067h,010h,00fh,00eh,064h,000h	; 9e36  A.h.8=@.efg...d.
	defb 000h,000h,000h,00dh,001h,004h,05ch,05dh,062h,061h,001h,004h,066h,067h,010h,00fh	; 9e46  ......\]ba..fg..
	defb 004h,006h,0bch,000h,000h,000h,000h,000h,005h,002h,007h,00ah,007h,0bfh,006h,004h	; 9e56  ................
	defb 009h,00bh,009h,008h,000h,000h,000h,000h,000h,000h,001h,004h,064h,065h,066h,067h	; 9e66  ............defg
	defb 001h,004h,012h,013h,014h,015h	; 9e76

; ----------------------------------------------------------------------
; DATOS tabla_B7BF: Ciento treinta y cuatro bytes que lee 0xB4BF del cartucho.
;   0x9e7c..0x9f02  (134 bytes)
DATA_tabla_B7BF:
	defb 08dh,000h,078h,000h,096h,000h,008h,002h,099h,000h,058h,002h,0a2h,000h,078h,000h	; 9e7c  ..x.......X...x.
	defb 0a6h,000h,008h,002h,0ach,000h,058h,002h,0b6h,000h,078h,000h,0beh,000h,008h,002h	; 9e8c  ......X...x.....
	defb 0c2h,000h,040h,000h,0c5h,000h,078h,003h,0c9h,000h,008h,003h,0d2h,000h,058h,002h	; 9e9c  ..@...x.......X.
	defb 0deh,000h,078h,000h,0e1h,000h,008h,002h,0e6h,000h,028h,045h,002h,001h,060h,044h	; 9eac  ..x.......(E..`D
	defb 010h,001h,000h,077h,01ah,001h,040h,025h,022h,001h,040h,024h,02ch,001h,0a0h,036h	; 9ebc  ...w..@%".@$,..6
	defb 036h,001h,048h,015h,038h,001h,000h,027h,087h,001h,078h,000h,08bh,001h,008h,002h	; 9ecc  6.H.8..'..x.....
	defb 093h,001h,078h,000h,095h,001h,008h,003h,0a1h,001h,078h,003h,0a3h,001h,008h,002h	; 9edc  ..x.......x.....
	defb 0abh,001h,078h,000h,0b6h,001h,078h,000h,0b9h,001h,040h,003h,0c2h,001h,078h,000h	; 9eec  ..x...x...@...x.
	defb 0bch,001h,000h,047h,0ffh,0ffh	; 9efc

; ----------------------------------------------------------------------
; DATOS sin_rom_9F02: 113 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x9f02..0x9f73  (113 bytes)
DATA_sin_rom_9F02:
	defb 03ah,061h,0c0h,0feh,005h,0c0h,0cdh,02dh,09fh,0cah,002h,09fh,0d8h,021h,07dh,0c9h	; 9f02  :a.....-.....!}.
	defb 034h,0c3h,002h,09fh,03ah,061h,0c0h,0feh,005h,0c0h,03ah,000h,0c1h,0a7h,0c8h,03eh	; 9f12  4...:a....:....>
	defb 0f8h,032h,004h,0cch,0cdh,02dh,09fh,0cah,026h,09fh,0c9h,0cdh,05eh,09fh,0c0h,021h	; 9f22  .2...-..&...^..!
	defb 07dh,0c9h,034h,079h,01fh,01fh,0e6h,01fh,032h,07eh,0c9h,01fh,01eh,008h,030h,00ch	; 9f32  }.4y....2~....0.
	defb 01fh,01fh,0e6h,003h,04fh,006h,000h,021h,05bh,09fh,009h,05eh,03ah,004h,0cch,057h	; 9f42  ....O..![..^:..W
	defb 00eh,000h,03eh,01bh,0cdh,0aah,05fh,0afh,0c9h,090h,058h,020h,021h,073h,09fh,03ah	; 9f52  ..>..._...X !s.:
	defb 07dh,0c9h,0cdh,04fh,048h,04ah,07ah,0e6h,003h,057h,02ah,063h,0c0h,0cdh,060h,0d3h	; 9f62  }..OHJz..W*c..`.
	defb 0c9h	; 9f72

; ----------------------------------------------------------------------
; DATOS tabla_B8B4: Treinta y ocho bytes que lee 0xB8A1 del cartucho, en
;   parejas.
;   0x9f73..0x9f99  (38 bytes)
DATA_tabla_B8B4:
	defb 042h,001h,048h,011h,04eh,009h,053h,015h,058h,005h,05dh,00dh,061h,001h,065h,011h	; 9f73  B.H.N.S.X.].a.e.
	defb 069h,009h,06ch,01dh,070h,001h,073h,00dh,076h,011h,079h,01dh,08ah,035h,08dh,035h	; 9f83  i.l.p.s.v.y..5.5
	defb 0aeh,055h,0b4h,04dh,0ffh,0ffh	; 9f93

; ----------------------------------------------------------------------
; DATOS rom_078DA: de la ROM de Nemesis, 0x078DA-0x07909 (banco 3, en el
;   cartucho p03:B8DA): 35 de 47 bytes iguales
;   0x9f99..0x9fc8  (47 bytes)
DATA_rom_078DA:
	defb 03ah,07eh,0c9h,047h,01fh,01fh,01fh,0e6h,003h,0ddh,077h,013h,078h,0e6h,007h,0cbh	; 9f99  :~.G......w.x...
	defb 03fh,0f5h,047h,03ah,06ah,0c0h,0b7h,028h,002h,004h,004h,078h,021h,0c8h,09fh,0cdh	; 9fa9  ?.G:j..(...x!...
	defb 04fh,048h,0f1h,0dch,05ch,05ch,0cdh,0f7h,061h,011h,000h,0ffh,0c3h,0feh,061h	; 9fb9  OH..\\..a.....a

; ----------------------------------------------------------------------
; DATOS tabla_B909: Doce bytes que lee 0xB8F6 del cartucho, en palabras.
;   0x9fc8..0x9fd4  (12 bytes)
DATA_tabla_B909:
	defb 080h,000h,000h,001h,080h,001h,000h,002h,000h,003h,000h,004h	; 9fc8  ............

; ----------------------------------------------------------------------
; DATOS sin_rom_9FD4: 41 bytes que no salen de la ROM de Nemesis (ni un trozo
;   de 16 bytes en comun)
;   0x9fd4..0x9ffd  (41 bytes)
DATA_sin_rom_9FD4:
	defb 001h,008h,003h,021h,0fdh,09fh,0cdh,026h,07ch,00eh,008h,0ddh,05eh,013h,016h,000h	; 9fd4  ...!...&|...^...
	defb 021h,05bh,09fh,019h,046h,0ddh,07eh,008h,0b7h,0ddh,07eh,004h,0fah,0f8h,09fh,0b8h	; 9fe4  ![..F.~...~.....
	defb 0d8h,0c3h,0e1h,07bh,0b9h,0d0h,0c3h,0e1h,07bh	; 9ff4  ...{....{

; ----------------------------------------------------------------------
; DATOS caracteres_de_5ED6: Cuatro bytes (0xF0, 0xF4, 0xF8, 0xFC) que 0x5ED6
;   del cartucho indexa con (A AND 3).
;   0x9ffd..0xa001  (4 bytes)
DATA_caracteres_de_5ED6:
	defb 0f0h,0f4h,0f8h,0fch	; 9ffd

; ----------------------------------------------------------------------
; DATOS rom_07942: de la ROM de Nemesis, 0x07942-0x07B31 (banco 3, en el
;   cartucho p03:B942): 420 de 495 bytes iguales; alli, tabla_B93E
;   0xa001..0xa1f0  (495 bytes)
DATA_rom_07942:
	defb 0fch,0f8h,0f4h,0f0h,03eh,001h,032h,088h,0c9h,03ah,011h,0c1h,0c6h,014h,067h,01eh	; a001  ....>.2..:....g.
	defb 01eh,0cdh,076h,05ch,022h,089h,0c9h,03ah,011h,0c1h,0d6h,01fh,0edh,044h,067h,06fh	; a011  ..v\"..:.....Dgo
	defb 022h,08bh,0c9h,0c9h,03ah,0c0h,0c1h,0a7h,0c0h,03ah,088h,0c9h,0b7h,0c8h,02ah,089h	; a021  "...:....:....*.
	defb 0c9h,02bh,022h,089h,0c9h,07dh,0b4h,0cah,0b4h,072h,021h,08ch,0c9h,035h,0c0h,02dh	; a031  .+"..}...r!..5.-
	defb 07eh,02ch,077h,02ch,07eh,034h,0e6h,007h,0cch,05dh,0a0h,02ch,077h,038h,006h,021h	; a041  ~,w,~4...].,w8.!
	defb 0f4h,0a1h,0cdh,04fh,048h,00eh,000h,03eh,01dh,0c3h,0aah,05fh,047h,03ah,004h,0c2h	; a051  ...OH..>..._G:..
	defb 0feh,008h,038h,007h,0feh,090h,030h,00dh,0afh,078h,0c9h,03ah,006h,0c2h,057h,01eh	; a061  ..8...0..x.:..W.
	defb 00ch,03eh,008h,037h,0c9h,03ah,006h,0c2h,057h,01eh,08eh,03eh,009h,037h,0c9h,03ah	; a071  .>.7.:..W..>.7.:
	defb 08eh,0c9h,0ddh,077h,013h,087h,087h,021h,004h,0a2h,05fh,016h,000h,019h,05eh,023h	; a081  ...w...!.._...^#
	defb 056h,03ah,08eh,0c9h,0feh,008h,038h,006h,0ddh,07eh,006h,0d6h,004h,057h,0ddh,073h	; a091  V:....8..~...W.s
	defb 015h,0ddh,072h,016h,023h,07eh,0ddh,077h,01ch,023h,07eh,0ddh,077h,01eh,0ddh,036h	; a0a1  ..r.#~.w.#~.w..6
	defb 014h,0ffh,0ddh,036h,002h,032h,0ddh,036h,01bh,000h,0c3h,05fh,07bh,001h,004h,003h	; a0b1  ...6.2.6..._{...
	defb 0ddh,07eh,001h,0b7h,020h,002h,006h,001h,021h,0f0h,0a1h,0cdh,026h,07ch,0ddh,06eh	; a0c1  .~.. ...!...&|.n
	defb 004h,0ddh,066h,006h,0cdh,0ach,07eh,0dah,01eh,068h,0ddh,07eh,001h,03dh,0cah,005h	; a0d1  ..f...~..h.~.=..
	defb 0a1h,0f0h,0ddh,035h,002h,028h,011h,0ddh,07eh,002h,0feh,01eh,0d0h,006h,008h,0feh	; a0e1  ...5.(..~.......
	defb 00ah,030h,001h,004h,0ddh,070h,00dh,0c9h,0ddh,036h,002h,03ch,0ddh,036h,01bh,003h	; a0f1  .0...p...6.<.6..
	defb 0ddh,034h,001h,0c9h,0cdh,02ah,0a1h,0ddh,035h,01ch,0c2h,05ch,0a1h,0ddh,034h,001h	; a101  .4...*..5..\..4.
	defb 021h,02ch,0a2h,0ddh,07eh,013h,087h,087h,05fh,016h,000h,019h,05eh,023h,056h,0cdh	; a111  !,..~..._...^#V.
	defb 0f7h,061h,023h,05eh,023h,056h,0c3h,0feh,061h,03ah,00bh,0c2h,03dh,006h,03fh,028h	; a121  .a#^#V..a:..=.?(
	defb 01ch,006h,01fh,0f2h,04eh,0a1h,03ah,06ah,0c0h,0b7h,0c2h,084h,078h,03ah,000h,0c2h	; a131  ....N.:j....x:..
	defb 0feh,003h,0cah,084h,078h,03ah,00eh,0c2h,0b7h,0c2h,084h,078h,0c9h,03ah,003h,0c0h	; a141  ....x:.....x.:..
	defb 0a0h,0c0h,03ah,008h,0c0h,0e6h,010h,0c8h,0c3h,088h,078h,0ddh,0cbh,01eh,046h,028h	; a151  ..:.......x...F(
	defb 047h,0ddh,07eh,004h,0ddh,096h,015h,0cbh,02fh,0cbh,02fh,0cbh,02fh,0ddh,086h,006h	; a161  G.~...../././...
	defb 067h,0ddh,05eh,014h,0cdh,076h,05ch,0d9h,0ddh,07eh,006h,0ddh,096h,016h,0cbh,02fh	; a171  g.^..v\..~...../
	defb 0cbh,02fh,0cbh,02fh,0edh,044h,0ddh,086h,004h,067h,0ddh,05eh,014h,0cdh,076h,05ch	; a181  ././.D...g.^..v\
	defb 0ddh,074h,004h,0d9h,0ddh,074h,006h,0ddh,035h,002h,0c0h,0ddh,036h,002h,03ch,0ddh	; a191  .t...t..5...6.<.
	defb 07eh,014h,0d6h,001h,0ddh,077h,014h,0c9h,0ddh,07eh,004h,0ddh,096h,015h,0cbh,02fh	; a1a1  ~....w...~...../
	defb 0cbh,02fh,0cbh,02fh,0edh,044h,0ddh,086h,006h,067h,0ddh,05eh,014h,0cdh,076h,05ch	; a1b1  ././.D...g.^..v\
	defb 0d9h,0ddh,07eh,006h,0ddh,096h,016h,0cbh,02fh,0cbh,02fh,0cbh,02fh,0ddh,086h,004h	; a1c1  ..~...../././...
	defb 067h,0ddh,05eh,014h,0cdh,076h,05ch,0ddh,074h,004h,0d9h,0ddh,074h,006h,0ddh,035h	; a1d1  g.^..v\.t...t..5
	defb 002h,0c0h,0ddh,036h,002h,03ch,0ddh,07eh,014h,0d6h,001h,0ddh,077h,014h,0c9h	; a1e1  ...6.<.~....w..

; ----------------------------------------------------------------------
; DATOS tabla_A9D0: Cuatro bytes (0xA0, 0xA4, 0xA8, 0xAC) que lee 0xA9CA del
;   cartucho.
;   0xa1f0..0xa1f4  (4 bytes)
DATA_tabla_A9D0:
	defb 0a0h,0a4h,0a8h,0ach	; a1f0

; ----------------------------------------------------------------------
; DATOS rom_07B35: de la ROM de Nemesis, 0x07B35-0x07BE9 (banco 3, en el
;   cartucho p03:BB35): 160 de 180 bytes iguales; alli, tabla_BB31
;   0xa1f4..0xa2a8  (180 bytes)
DATA_rom_07B35:
	defb 068h,0c8h,044h,020h,030h,058h,078h,080h,028h,0b0h,070h,090h,06ch,018h,040h,0d0h	; a1f4  h.D 0Xx.(.p.l.@.
	defb 060h,0b0h,0c0h,000h,04ch,030h,0c0h,000h,038h,050h,0d4h,001h,058h,090h,0a6h,001h	; a204  `...L0..8P..X...
	defb 030h,0a0h,0b8h,001h,060h,070h,0b2h,000h,064h,020h,090h,000h,030h,0c8h,09ch,001h	; a214  0...`p..d ..0...
	defb 01ch,00ch,0ffh,000h,08ah,004h,0ffh,000h,000h,002h,000h,002h,000h,000h,000h,0fch	; a224  ................
	defb 000h,000h,000h,0fch,000h,0feh,000h,003h,080h,001h,080h,004h,000h,0fdh,000h,003h	; a234  ................
	defb 0c0h,000h,000h,0fbh,000h,0fbh,0c0h,0ffh,000h,0fch,0c0h,0ffh,000h,004h,0c0h,0ffh	; a244  ................
	defb 03eh,001h,032h,090h,0c9h,03ah,011h,0c1h,0c6h,014h,067h,01eh,01eh,0cdh,076h,05ch	; a254  >.2..:....g...v\
	defb 022h,091h,0c9h,03ah,011h,0c1h,087h,0d6h,028h,0edh,044h,067h,06fh,022h,093h,0c9h	; a264  "..:....(.Dgo"..
	defb 0c9h,03ah,0c0h,0c1h,0a7h,0c0h,03ah,090h,0c9h,0b7h,0c8h,02ah,091h,0c9h,02bh,022h	; a274  .:....:....*..+"
	defb 091h,0c9h,07dh,0b4h,0cah,0b4h,072h,021h,094h,0c9h,035h,0c0h,02dh,07eh,02ch,077h	; a284  ..}...r!..5.-~,w
	defb 02ch,034h,07eh,0e6h,003h,02ch,077h,021h,0a8h,0a2h,0cdh,04fh,048h,00eh,000h,03eh	; a294  ,4~..,w!...OH..>
	defb 01eh,0c3h,0aah,05fh	; a2a4

; ----------------------------------------------------------------------
; DATOS tabla_BBE9: Ocho bytes que lee 0xBBDC del cartucho, en parejas.
;   0xa2a8..0xa2b0  (8 bytes)
DATA_tabla_BBE9:
	defb 048h,012h,018h,0deh,048h,0deh,070h,0deh	; a2a8  H...H.p.

; ----------------------------------------------------------------------
; DATOS rom_07BF1: de la ROM de Nemesis, 0x07BF1-0x07C43 (banco 3, en el
;   cartucho p03:BBF1): 65 de 82 bytes iguales
;   0xa2b0..0xa302  (82 bytes)
DATA_rom_07BF1:
	defb 03ah,096h,0c9h,0b7h,020h,00eh,03ah,004h,0c2h,0feh,050h,03eh,018h,030h,002h,03eh	; a2b0  :... .:...P>.0.>
	defb 078h,0ddh,077h,004h,0cdh,05fh,07bh,0ddh,036h,01dh,000h,0cdh,05ah,0a3h,0cdh,06ch	; a2c0  x.w.._{.6...Z..l
	defb 0a3h,0afh,0cdh,02bh,0a3h,0ddh,036h,014h,001h,0ddh,036h,002h,05ah,0ddh,036h,013h	; a2d0  ...+..6...6.Z.6.
	defb 000h,0ddh,036h,033h,001h,0ddh,036h,053h,002h,03ah,096h,0c9h,087h,087h,05fh,016h	; a2e0  ..63..6S.:...._.
	defb 000h,021h,002h,0a3h,019h,05eh,023h,056h,0cdh,0f7h,061h,023h,05eh,023h,056h,0c3h	; a2f0  .!...^#V..a#^#V.
	defb 0feh,061h	; a300

; ----------------------------------------------------------------------
; DATOS tabla_BC43: Dieciseis bytes que lee 0xBC32 del cartucho, en palabras.
;   0xa302..0xa312  (16 bytes)
DATA_tabla_BC43:
	defb 000h,000h,040h,000h,000h,000h,040h,0ffh,000h,000h,0c0h,0ffh,000h,000h,080h,0ffh	; a302  ..@...@.........

; ----------------------------------------------------------------------
; DATOS rom_07C53: de la ROM de Nemesis, 0x07C53-0x07C83 (banco 3, en el
;   cartucho p03:BC53): 44 de 48 bytes iguales
;   0xa312..0xa342  (48 bytes)
DATA_rom_07C53:
	defb 0ddh,035h,014h,0c0h,006h,00fh,0edh,05fh,0e6h,001h,020h,002h,006h,005h,0ddh,070h	; a312  .5....._.. ....p
	defb 014h,0ddh,07eh,01dh,0eeh,001h,0ddh,077h,01dh,021h,042h,0a3h,028h,003h,021h,045h	; a322  ..~....w.!B.(.!E
	defb 0a3h,07eh,0ddh,077h,00ch,023h,07eh,0ddh,077h,02ch,023h,07eh,0ddh,077h,04ch,0c9h	; a332  .~.w.#~.w,#~.wL.

; ----------------------------------------------------------------------
; DATOS tabla_BC83: Seis bytes que leen 0xBC6C del cartucho (0xA342) y 0xBC71
;   del cartucho (0xBC86 del cartucho).
;   0xa342..0xa348  (6 bytes)
DATA_tabla_BC83:
	defb 0d0h,0d4h,0d8h,0dch,0e0h,0e4h	; a342

; ----------------------------------------------------------------------
; DATOS rom_07C89: de la ROM de Nemesis, 0x07C89-0x07D71 (banco 3, en el
;   cartucho p03:BC89): 205 de 232 bytes iguales
;   0xa348..0xa430  (232 bytes)
DATA_rom_07C89:
	defb 0cbh,057h,03eh,007h,028h,002h,03eh,005h,0ddh,077h,00dh,0ddh,077h,02dh,0ddh,077h	; a348  .W>.(.>..w..w-.w
	defb 04dh,0c9h,0ddh,0e5h,0e1h,054h,05dh,03eh,020h,083h,05fh,030h,001h,014h,001h,040h	; a358  M....T]> ._0...@
	defb 000h,0edh,0b0h,0c9h,0ddh,07eh,004h,0c6h,010h,057h,0ddh,072h,024h,0ddh,07eh,006h	; a368  .....~...W.r$.~.
	defb 0d6h,008h,05fh,0ddh,073h,026h,0ddh,072h,044h,07bh,0c6h,010h,0ddh,077h,046h,0c9h	; a378  .._.s&.rD{...wF.
	defb 03ah,06ah,0c0h,0b7h,0c8h,03ah,00bh,0c2h,0feh,002h,0d8h,03ah,003h,0c0h,0e6h,01fh	; a388  :j...:.....:....
	defb 0c0h,03ah,008h,0c0h,0e6h,010h,0c8h,0c3h,088h,078h,0ddh,07eh,013h,0b7h,0c0h,0ddh	; a398  .:.......x.~....
	defb 035h,002h,028h,046h,0ddh,07eh,002h,0feh,01eh,0dch,048h,0a3h,0cdh,012h,0a3h,0cdh	; a3a8  5.(F.~....H.....
	defb 088h,0a3h,03ah,004h,0c2h,0ddh,096h,004h,011h,020h,000h,030h,003h,011h,0e0h,0ffh	; a3b8  ..:...... .0....
	defb 0cdh,0f7h,061h,0cdh,0adh,054h,03eh,070h,0ddh,0beh,004h,030h,005h,0ddh,077h,004h	; a3c8  ..a..T>p...0..w.
	defb 018h,00ah,03eh,010h,0ddh,0beh,004h,038h,003h,0ddh,077h,004h,0cdh,06ch,0a3h,0ddh	; a3d8  ..>....8..w..l..
	defb 07eh,006h,0d6h,010h,0feh,0d0h,0d8h,0c3h,0d1h,07bh,021h,030h,0a4h,0d9h,006h,003h	; a3e8  ~........{!0....
	defb 0d9h,0ddh,036h,000h,01fh,0ddh,036h,00ch,0e8h,0afh,0ddh,077h,002h,0ddh,077h,01dh	; a3f8  ..6...6....w..w.
	defb 03ch,0ddh,077h,00fh,03ch,03ch,0ddh,077h,01bh,0ddh,077h,014h,05eh,023h,056h,0cdh	; a408  <.w.<<.w..w.^#V.
	defb 0f7h,061h,023h,05eh,023h,056h,023h,0cdh,0feh,061h,001h,020h,000h,0ddh,009h,0d9h	; a418  .a#^#V#..a. ....
	defb 010h,0ceh,001h,0a0h,0ffh,0ddh,009h,0c9h	; a428  ........

; ----------------------------------------------------------------------
; DATOS tabla_BD71: Doce bytes que lee 0xBD33 del cartucho, en palabras con
;   signo.
;   0xa430..0xa43c  (12 bytes)
DATA_tabla_BD71:
	defb 080h,0ffh,000h,000h,080h,000h,080h,0ffh,080h,000h,080h,000h	; a430  ............

; ----------------------------------------------------------------------
; DATOS rom_07D7D: de la ROM de Nemesis, 0x07D7D-0x08141 (banco 3, en el
;   cartucho p03:BD7D): 108 de 964 bytes iguales; alli, tabla_BE19,
;   tabla_BE62, relleno, marca_de_konami, graficos_cadena_6000
;   0xa43c..0xa800  (964 bytes)
DATA_rom_07D7D:
	defb 0cdh,064h,0a4h,0dah,01eh,068h,0cdh,077h,0a4h,03ah,090h,0c9h,0b7h,028h,009h,0cdh	; a43c  .d...h.w.:...(..
	defb 040h,07ch,0cdh,08bh,07bh,0c3h,09fh,07bh,0ddh,07eh,004h,0feh,058h,011h,000h,002h	; a44c  @|..{..{.~..X...
	defb 030h,003h,011h,000h,0feh,0c3h,0f7h,061h,0ddh,06eh,004h,0ddh,066h,006h,0ddh,0cbh	; a45c  0......a.n..f...
	defb 008h,07eh,020h,004h,07dh,0c6h,010h,06fh,0c3h,0ach,07eh,0ddh,035h,014h,0c0h,006h	; a46c  .~ .}..o..~.5...
	defb 00ah,0edh,05fh,0e6h,001h,020h,002h,006h,003h,0ddh,070h,014h,0ddh,07eh,00ch,0eeh	; a47c  .._.. ....p..~..
	defb 004h,0ddh,077h,00ch,0c9h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a48c  ..w.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a49c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a50c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a51c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a52c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a53c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a54c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a55c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a56c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a57c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a58c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a59c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a60c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a61c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a62c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a63c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a64c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a65c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a66c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a67c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a68c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a69c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a70c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a71c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a72c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a73c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a74c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a75c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a76c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a77c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a78c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a79c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7ec  ................
	defb 000h,000h,000h,000h	; a7fc
