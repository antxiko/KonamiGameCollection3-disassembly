; ==========================================================================
; Konami Game Collection - vol3 - nem_3ac (se ejecuta en 0x9800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09800


; ======================================================================
; CODIGO 0x9800..0x980b  (11 bytes)
; ======================================================================


despacha_el_paso_del_jefe_3:		; Cuatro pasos, contados en 0xC190
	ld a,(0c1c0h)		;9800   ; Con la pantalla parada, no
	and a			;9803
	ret nz			;9804
	ld a,(0c190h)		;9805
	call 0400dh		;9808

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_980b: Tabla de saltos de la despachadora 0x400D tras
;   el call de 0x9808: 4 punteros a rutinas (0x9813, 0x9839, 0x98C0, 0x98CC)
;   0x980b..0x9813  (8 bytes)
DATA_tabla_de_saltos_980b:
	defb 013h,098h,039h,098h,0c0h,098h,0cch,098h	; 980b  ..9.....

; ======================================================================
; CODIGO 0x9813..0x982f  (28 bytes)
; ======================================================================


monta_este_jefe:		; 0x258 cuadros, los diez bytes de 0x982F a la ranura y dos caracteres en la pantalla
	ld hl,00258h		;9813   ; 0x258 cuadros
	ld (0c153h),hl		;9816
	ld hl,0982fh		;9819   ; Los diez bytes de arranque
	ld de,0c780h		;981c   ; Los diez bytes de arranque
	ld bc,0000ah		;981f
	ldir		;9822
	ld de,03e3fh		;9824
	call escribe_dos_caracteres		;9827
paso_siguiente_de_este_jefe:		; 0xC190 + 1
	ld hl,0c190h		;982a
	inc (hl)			;982d
	ret			;982e

; ----------------------------------------------------------------------
; DATOS tabla_8748: Diez bytes que lee 0x9819.
;   0x982f..0x9839  (10 bytes)
DATA_tabla_8748:
	defb 005h,000h,000h,050h,000h,0b7h,000h,000h,000h,040h	; 982f  ...P.....@

; ======================================================================
; CODIGO 0x9839..0x9896  (93 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL JEFE QUE ESCUPE DISPAROS: OTRA VEZ EL REGISTRO R
; Este jefe suelta un disparo cada dos cuadros mientras le dura la cuenta,
; y la direccion NO se calcula: se saca de la tabla de 0x9896, dieciseis
; parejas de velocidad, con el indice puesto por cinco bits del registro R.
; Ademas, un bit del contador de cuadros le da la vuelta al signo, asi que
; el abanico sale a los dos lados.
; ----------------------------------------------------------------------
este_jefe_dispara:		; Cada dos cuadros suelta un disparo del tipo 0x10 con una de las dieciseis velocidades de 0x9896
	ld a,(0c789h)		;9839   ; 0xC789: hasta que no este montado, no dispara
	and a			;983c
	jr z,cobra_el_jefe		;983d
	ld hl,(0c153h)		;983f   ; 0xC153: los cuadros que le quedan
	dec hl			;9842
	ld (0c153h),hl		;9843
	ld a,l			;9846
	or h			;9847
	jr z,se_acaba_la_cuenta		;9848
	ld a,(0c003h)		;984a
	ld c,a			;984d
	rra			;984e   ; Uno de cada dos cuadros
	ret c			;984f
	ld a,r		;9850   ; El registro R: una de las dieciseis parejas
	and 01eh		;9852
	ld hl,09896h		;9854
	call 04003h		;9857
	ld e,(hl)			;985a
	inc hl			;985b
	ld d,(hl)			;985c
	ld hl,0a440h		;985d
	bit 1,c		;9860   ; Y un bit del contador le da la vuelta
	jr z,L_9869		;9862
	ld l,06fh		;9864
	call 05c5ch		;9866
L_9869:
	ex de,hl			;9869
	ld (0cc12h),hl		;986a   ; 0xCC12: la velocidad vertical
	ld hl,0f900h		;986d   ; Y 0xF900 en Y
	ld (0cc14h),hl		;9870
	ld a,010h		;9873   ; Tipo 0x10
	ld c,000h		;9875
	jp 05faah		;9877
cobra_el_jefe:		; Cien puntos y cambia los dos caracteres
	ld de,00100h		;987a   ; Cien puntos
	call 04df2h		;987d
	ld de,05f60h		;9880
	jr L_9888		;9883
se_acaba_la_cuenta:		; Cambia los caracteres y deja 0x5A cuadros
	ld de,04041h		;9885
L_9888:
	call escribe_dos_caracteres		;9888
	ld a,05ah		;988b
	ld (0c153h),a		;988d   ; 0x5A cuadros
	xor a			;9890
	ld (0c1c1h),a		;9891
	jr $-106		;9894

; ----------------------------------------------------------------------
; DATOS velocidades_del_abanico: Dieciseis parejas de velocidad de 16 bits que
;   0x9854 indexa con cinco bits del registro R: las direcciones con las que
;   este jefe escupe disparos.
;   0x9896..0x98b6  (32 bytes)
DATA_velocidades_del_abanico:
	defw 00100h,00280h	; 9896
	defw 00200h,00500h	; 989a
	defw 00340h,00400h	; 989e
	defw 00380h,001a0h	; 98a2
	defw 00580h,00240h	; 98a6
	defw 00300h,00480h	; 98aa
	defw 00600h,00180h	; 98ae
	defw 00160h,001a0h	; 98b2

; ======================================================================
; CODIGO 0x98b6..0x993c  (134 bytes)
; ======================================================================


escribe_dos_caracteres:		; Deja D y E en dos casillas del mapa, una encima de la otra
	ld hl,0ce5bh		;98b6   ; Dos casillas del mapa, una encima de la otra
	ld (hl),d			;98b9
	ld bc,00020h		;98ba   ; 0x20: la fila de abajo
	add hl,bc			;98bd
	ld (hl),e			;98be
	ret			;98bf
espera_a_que_se_vaya:		; Al agotarse la cuenta, apaga 0xC1A0 y pasa al paso siguiente
	ld hl,0c153h		;98c0   ; 0xC153: los cuadros que faltan
	dec (hl)			;98c3
	ret nz			;98c4
	xor a			;98c5
	ld (0c1a0h),a		;98c6   ; 0xC1A0 a cero
	jp z,paso_siguiente_de_este_jefe		;98c9
espera_al_banco_10:		; Llama al banco 3 y, cuando 0xC1A3 se pone, da el jefe por muerto
	call 08d22h		;98cc   ; El banco 3 monta el final
	ld a,(0c1a3h)		;98cf   ; 0xC1A3: hasta que no se ponga, no
	and a			;98d2
	ret z			;98d3
	ld a,001h		;98d4
	ld (0c150h),a		;98d6
	ret			;98d9

; ----------------------------------------------------------------------
; LA FASE 7 VA POR GUION, Y CADA APARICION CABE EN UNA PALABRA
; Las demas fases sueltan bichos por rachas; la septima los tiene
; ESCRITOS uno a uno en la lista de 0x993C, cuarenta y tres apariciones en
; ochenta y seis bytes. Cada una es una sola palabra bien apretada: el byte
; bajo y el bit 0 del alto son la distancia -nueve bits- a la que sale, los
; bits 1 y 2 del alto son la variante, y los cinco de arriba, la fila. La
; ----------------------------------------------------------------------
despacha_el_paso_del_jefe_4:		; Seis pasos, contados en 0xC190
	ld a,(0c061h)		;98da
	cp 007h		;98dd
	ret nz			;98df
	call saca_esta_aparicion		;98e0
	jp z,despacha_el_paso_del_jefe_4		;98e3   ; Mientras vayan cayendo, se siguen sacando
	ret c			;98e6   ; Pasada la distancia de la que toca, se para
	ld hl,0c968h		;98e7
	inc (hl)			;98ea   ; Y las que quedan detras, se saltan
	jp despacha_el_paso_del_jefe_4		;98eb
mira_el_guion:		; Cada paso con columna nueva saca todas las apariciones que caigan en esta distancia
	ld a,(0c061h)		;98ee   ; Solo la fase 7
	cp 007h		;98f1
	ret nz			;98f3
	ld a,(0c100h)		;98f4   ; Y solo en los pasos con columna nueva
	and a			;98f7
	ret z			;98f8
	ld a,0f8h		;98f9   ; 0xCC04 a 0xF8: todas entran por la derecha
	ld (0cc04h),a		;98fb
saca_las_que_toquen:		; Una detras de otra mientras coincidan
	call saca_esta_aparicion		;98fe
	jp z,saca_las_que_toquen		;9901
	ret			;9904
saca_esta_aparicion:		; Si la distancia de la lista es la de ahora, adelanta el cursor y suelta el bicho
	call esta_es_la_distancia		;9905   ; Sin coincidir, no hay nada que hacer
	ret nz			;9908
	ld hl,0c968h		;9909
	inc (hl)			;990c   ; Una aparicion menos en la lista
	ld a,c			;990d   ; Los cinco bits de arriba: la fila
	and 0f8h		;990e
	ld e,a			;9910
	ld a,(0cc04h)		;9911   ; Con la columna por debajo de 0x80 no se saca nada
	cp 080h		;9914
	jr nc,saca_el_tipo_0D		;9916
	xor a			;9918
	ret			;9919
saca_el_tipo_0D:		; La columna, la fila y la variante ya desempaquetadas
	ld d,a			;991a
	ld a,c			;991b   ; Los bits 1 y 2: la variante
	rra			;991c
	and 003h		;991d
	ld c,a			;991f
	ld a,00dh		;9920   ; El tipo 0x0D
	call 05faah		;9922
	xor a			;9925
	ret			;9926
esta_es_la_distancia:		; Desempaqueta la palabra del guion y compara sus nueve bits de distancia con la recorrida
	ld hl,0993ch		;9927   ; La palabra que toca de la lista
	ld a,(0c968h)		;992a
	call 0484fh		;992d
	ld c,d			;9930   ; El byte alto se guarda entero...
	ld a,d			;9931
	and 001h		;9932   ; ...y de el solo el bit 0 es distancia
	ld d,a			;9934
	ld hl,(0c063h)		;9935   ; DCOMPR contra la distancia recorrida
	call 0d360h		;9938
	ret			;993b

; ----------------------------------------------------------------------
; DATOS tabla_AF3F: Ochenta y seis bytes que lee 0x9927, en parejas.
;   0x993c..0x9992  (86 bytes)
DATA_tabla_AF3F:
	defb 094h,028h	; 993c
	defb 0ach,068h	; 993e
	defb 0b3h,018h	; 9940
	defb 0b5h,028h	; 9942
	defb 0b7h,018h	; 9944
	defb 0b9h,03ah	; 9946
	defb 0c1h,018h	; 9948
	defb 0c8h,032h	; 994a
	defb 0c9h,070h	; 994c
	defb 0cdh,038h	; 994e
	defb 0cdh,072h	; 9950
	defb 0d5h,03ah	; 9952
	defb 0d6h,050h	; 9954
	defb 0d6h,064h	; 9956
	defb 0d8h,050h	; 9958
	defb 0d8h,060h	; 995a
	defb 0dbh,068h	; 995c
	defb 0ddh,038h	; 995e
	defb 0e9h,01ah	; 9960
	defb 0eah,030h	; 9962
	defb 0eah,040h	; 9964
	defb 0ech,030h	; 9966
	defb 0ech,040h	; 9968
	defb 0eeh,062h	; 996a
	defb 0f1h,038h	; 996c
	defb 0f3h,068h	; 996e
	defb 001h,009h	; 9970
	defb 006h,055h	; 9972
	defb 006h,061h	; 9974
	defb 008h,051h	; 9976
	defb 008h,063h	; 9978
	defb 009h,019h	; 997a
	defb 013h,069h	; 997c
	defb 015h,079h	; 997e
	defb 025h,019h	; 9980
	defb 026h,033h	; 9982
	defb 026h,041h	; 9984
	defb 028h,031h	; 9986
	defb 028h,041h	; 9988
	defb 029h,07bh	; 998a
	defb 03dh,039h	; 998c
	defb 05ch,089h	; 998e
	defb 0ffh,0ffh	; 9990

; ----------------------------------------------------------------------
; DATOS rom_06F95: de la ROM de Nemesis, 0x06F95-0x07000 (banco 3, en el
;   cartucho p03:AF95): 89 de 107 bytes iguales
;   0x9992..0x99fd  (107 bytes)
DATA_rom_06F95:
	defb 0afh,0ddh,077h,01dh,03ch,0ddh,077h,014h,0ddh,036h,002h,00ah,0ddh,036h,01ch,0ffh	; 9992  ..w.<.w..6...6..
	defb 0c3h,05fh,07bh,0ddh,036h,001h,002h,0ddh,036h,00ch,0dch,0ddh,036h,00dh,00dh,0cdh	; 99a2  ._{.6...6...6...
	defb 05fh,07bh,011h,000h,0ffh,0c3h,0feh,061h,0ddh,07eh,001h,0feh,002h,0d0h,0ddh,035h	; 99b2  _{.....a.~.....5
	defb 01ch,028h,0e0h,0cdh,00dh,09ah,0ddh,07eh,001h,03dh,028h,011h,0ddh,035h,002h,0c0h	; 99c2  .(.....~.=(..5..
	defb 0ddh,034h,001h,0ddh,036h,002h,00ah,0cdh,0edh,099h,0c3h,099h,061h,0ddh,035h,002h	; 99d2  .4..6.......a.5.
	defb 0c0h,0ddh,035h,001h,0ddh,036h,002h,00ah,0c3h,05fh,07bh,03ah,011h,0c1h,021h,0fdh	; 99e2  ..5..6..._{:..!.
	defb 099h,085h,06fh,030h,001h,024h,07eh,032h,010h,0c1h,0c9h	; 99f2  ..o0.$~2...

; ----------------------------------------------------------------------
; DATOS rampa_B000: Dieciseis bytes de dos en dos (0x1A, 0x1C, 0x1E, ...) que
;   lee 0xAFF3 del cartucho.
;   0x99fd..0x9a0d  (16 bytes)
DATA_rampa_B000:
	defb 01ah,01ch,01eh,020h,022h,024h,026h,028h,02ah,02ch,02eh,030h,032h,034h,036h,038h	; 99fd  ... "$&(*,.02468

; ----------------------------------------------------------------------
; DATOS rom_07010: de la ROM de Nemesis, 0x07010-0x0703C (banco 3, en el
;   cartucho p03:B010): 42 de 44 bytes iguales
;   0x9a0d..0x9a39  (44 bytes)
DATA_rom_07010:
	defb 0ddh,035h,014h,0c0h,006h,00fh,0edh,05fh,0e6h,001h,020h,002h,006h,003h,0ddh,070h	; 9a0d  .5....._.. ....p
	defb 014h,0ddh,034h,01dh,0ddh,07eh,01dh,0feh,006h,038h,004h,0afh,0ddh,077h,01dh,021h	; 9a1d  ..4..~...8...w.!
	defb 039h,09ah,085h,06fh,030h,001h,024h,07eh,0ddh,077h,00ch,0c9h	; 9a2d  9..o0.$~.w..

; ----------------------------------------------------------------------
; DATOS tabla_B03C: Seis bytes que lee 0xB02F del cartucho.
;   0x9a39..0x9a3f  (6 bytes)
DATA_tabla_B03C:
	defb 0e0h,0e4h,0e8h,0ech,0e8h,0e4h	; 9a39

; ----------------------------------------------------------------------
; DATOS ceros: a cero (1473 bytes)
;   0x9a3f..0xa000  (1473 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a3f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a5f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a6f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a7f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a8f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9aaf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9abf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9acf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9adf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9aef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9aff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b0f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b1f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b2f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b3f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b5f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b6f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b7f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b8f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9baf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bbf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bcf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bdf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c0f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c1f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c2f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c3f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c5f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c6f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c7f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c8f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9caf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cbf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ccf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cdf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d0f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d1f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d2f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d3f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d5f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d6f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d7f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d8f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9daf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dbf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dcf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ddf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9def  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e0f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e1f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e2f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e3f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e5f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e6f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e7f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e8f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9eaf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ebf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ecf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9edf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9eef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9eff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f0f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f1f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f2f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f3f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f5f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f6f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f7f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f8f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9faf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fbf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fcf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fdf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fef  ................
	defb 000h	; 9fff
