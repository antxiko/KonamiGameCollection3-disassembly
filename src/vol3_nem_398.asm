; ==========================================================================
; Konami Game Collection - vol3 - nem_398 (se ejecuta en 0x9800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09800


; ======================================================================
; CODIGO 0x9800..0x984b  (75 bytes)
; ======================================================================


corre_y_dibuja_el_jefe_3:		; Un paso de este jefe y su dibujo
	call paso_del_jefe_3		;9800
	jp corre_las_ocho_piezas_3		;9803
paso_del_jefe_3:		; En el paso 0 calcula lo que dura y cada cuantos cuadros suelta pieza, y luego las va soltando
	ld a,(0c190h)		;9806   ; el paso del jefe
	dec a			;9809   ; paso 1: soltar piezas
	jr z,suelta_una_pieza_3		;980a
	jp p,mira_si_se_acabo_el_jefe_3		;980c   ; mas de 1: mira si se acabo
	ld hl,00258h		;980f   ; 0x258 cuadros
	ld (0c153h),hl		;9812
	ld a,(0c111h)		;9815   ; 0x48 menos dos veces la dificultad: los cuadros entre pieza y pieza
	add a,a			;9818   ; 0x48 menos dos veces la dificultad
	sub 048h		;9819
	neg		;981b
	ld hl,0c156h		;981d
	ld (hl),a			;9820
	inc l			;9821
	ld (hl),a			;9822
	jp 07220h		;9823   ; y sigue el juego (0x7220)
suelta_una_pieza_3:		; Cada tantos cuadros busca hueco entre las ocho ranuras y copia ahi los diez bytes de 0x984B
	ld hl,(0c153h)		;9826   ; 0xC153: los cuadros que le quedan al jefe
	dec hl			;9829   ; un cuadro menos
	ld a,h			;982a
	or l			;982b
	jp z,07220h		;982c   ; acabado: sigue el juego (0x7220)
	ld (0c153h),hl		;982f
	ld hl,0c156h		;9832   ; 0xC156: los cuadros hasta la pieza siguiente
	dec (hl)			;9835
	ret nz			;9836
	inc l			;9837
	ld a,(hl)			;9838
	dec l			;9839
	ld (hl),a			;983a
	ld b,008h		;983b   ; Ocho ranuras
	call 04a71h		;983d   ; una ranura libre (0x4A71 del juego)
	ret nz			;9840   ; ninguna: nada
	ld de,0984bh		;9841   ; Los diez bytes de arranque
	ex de,hl			;9844
	ld bc,0000ah		;9845
	ldir		;9848
	ret			;984a

; ----------------------------------------------------------------------
; DATOS ficha_de_la_pieza_3: Los diez bytes de arranque de una pieza de este
;   jefe, que 0x9841 copia tal cual a la ranura libre.
;   0x984b..0x9855  (10 bytes)
DATA_ficha_de_la_pieza_3:
	defb 006h,000h,000h,018h,000h,0f8h,000h,000h,000h,028h	; 984b  .........(

; ======================================================================
; CODIGO 0x9855..0x9880  (43 bytes)
; ======================================================================


mira_si_se_acabo_el_jefe_3:		; Cuando no queda ninguna pieza ni ninguna explosion, el jefe se da por muerto
	ld b,008h		;9855   ; Ocho ranuras de pieza
	call 04a7eh		;9857   ; piezas vivas (0x4A7E)
	ret nz			;985a
	call 04a8bh		;985b   ; explosiones (0x4A8B)
	ret nz			;985e
	jp 072b4h		;985f   ; muerto: 0x72B4
corre_las_ocho_piezas_3:		; Las ocho ranuras de 0xC780, cada una por su paso
	ld ix,0c780h		;9862
	ld b,008h		;9866   ; Ocho ranuras
L_9868:
	push bc			;9868
	call L_9875		;9869
	ld de,00010h		;986c   ; Dieciseis bytes: la siguiente
	add ix,de		;986f   ; Dieciseis bytes: la siguiente
	pop bc			;9871   ; Dieciseis bytes
	djnz L_9868		;9872
	ret			;9874
L_9875:
	ld a,(ix+000h)		;9875
	or a			;9878
	ret z			;9879
	ld a,(ix+001h)		;987a
	call 0400dh		;987d

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_9880: Tabla de saltos de la despachadora 0x400D tras
;   el call de 0x987D: 12 punteros a rutinas (0x9898, 0x98A3, 0x98AF, 0x98BA,
;   0x98C6, 0x98D1, 0x98DD, 0x98E8, 0x98F5, 0x9901, 0x990C, 0x9930)
;   0x9880..0x9898  (24 bytes)
DATA_tabla_de_saltos_9880:
	defb 098h,098h,0a3h,098h,0afh,098h,0bah,098h,0c6h,098h,0d1h,098h,0ddh,098h,0e8h,098h	; 9880  ................
	defb 0f5h,098h,001h,099h,00ch,099h,030h,099h	; 9890  ......0.

; ======================================================================
; CODIGO 0x9898..0x997b  (227 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL RECORRIDO DE LA PIEZA, ESCRITO PASO A PASO
; Esta pieza no persigue a nadie: hace un recorrido fijo, escrito como doce
; pasos. Cada uno le suma una velocidad constante -dos bytes con signo- y
; espera a que llegue a una coordenada exacta; cuando llega, pasa al paso
; siguiente. El unico que mira a la nave es el 0x0A, que elige hacia que
; lado va antes de seguir.
; ----------------------------------------------------------------------
paso_0_dos_a_la_izquierda:		; Dos a la izquierda hasta la X 0xE6
	ld de,000feh		;9898
	call suma_a_los_campos_3_y_5		;989b
	cp 0e6h		;989e
	ret nz			;98a0
	jr paso_siguiente_del_recorrido		;98a1
paso_1_en_diagonal:		; Dos a la izquierda y dos abajo hasta la Y 0x30
	ld de,002feh		;98a3   ; Dos a la izquierda y dos abajo
	call suma_a_los_campos_3_y_5		;98a6   ; Dos a la izquierda y dos abajo
	ld a,d			;98a9   ; La Y 0x30
	cp 030h		;98aa
	ret nz			;98ac
	jr paso_siguiente_del_recorrido		;98ad
paso_2_dos_a_la_izquierda:		; Hasta la X 0x98
	ld de,000feh		;98af
	call suma_a_los_campos_3_y_5		;98b2
	cp 098h		;98b5
	ret nz			;98b7
	jr paso_siguiente_del_recorrido		;98b8
paso_3_en_diagonal_arriba:		; Dos a la izquierda y dos arriba hasta la Y 0x18
	ld de,0fefeh		;98ba   ; Dos a la izquierda y dos arriba
	call suma_a_los_campos_3_y_5		;98bd   ; Dos a la izquierda y dos arriba
	ld a,d			;98c0   ; La Y 0x18
	cp 018h		;98c1
	ret nz			;98c3
	jr paso_siguiente_del_recorrido		;98c4
paso_4_dos_a_la_izquierda:		; Hasta la X 0x66
	ld de,000feh		;98c6
	call suma_a_los_campos_3_y_5		;98c9
	cp 066h		;98cc
	ret nz			;98ce
	jr paso_siguiente_del_recorrido		;98cf
paso_5_en_diagonal:		; Hasta la Y 0x30
	ld de,002feh		;98d1   ; Dos a la izquierda y dos abajo
	call suma_a_los_campos_3_y_5		;98d4   ; Dos a la izquierda y dos abajo
	ld a,d			;98d7   ; La Y 0x30
	cp 030h		;98d8
	ret nz			;98da
	jr paso_siguiente_del_recorrido		;98db
paso_6_dos_a_la_izquierda:		; Hasta la X 0x18
	ld de,000feh		;98dd
	call suma_a_los_campos_3_y_5		;98e0
	cp 018h		;98e3
	ret nz			;98e5
	jr paso_siguiente_del_recorrido		;98e6
paso_7_en_diagonal_arriba:		; Hasta la X 0x08
	ld de,0fefeh		;98e8
	call suma_a_los_campos_3_y_5		;98eb
	cp 008h		;98ee
	ret nz			;98f0
paso_siguiente_del_recorrido:		; El byte 1 sube
	inc (ix+001h)		;98f1
	ret			;98f4
paso_8_dos_abajo:		; Hasta la Y 0x78
	ld de,00200h		;98f5   ; Dos abajo
	call suma_a_los_campos_3_y_5		;98f8   ; Dos abajo
	ld a,d			;98fb   ; La Y 0x78
	cp 078h		;98fc
	ret nz			;98fe
	jr paso_siguiente_del_recorrido		;98ff
paso_9_dos_a_la_derecha:		; Hasta la X 0xE0
	ld de,00002h		;9901
	call suma_a_los_campos_3_y_5		;9904
	cp 0e0h		;9907
	ret nz			;9909
	jr paso_siguiente_del_recorrido		;990a
paso_10_hacia_la_nave:		; Se acerca a la fila de la nave; a menos de 0x11 o fuera del tramo 0x30-0x88, pasa al siguiente
	ld a,(0c204h)		;990c   ; 0xC204: la fila de la nave
	sub (ix+003h)		;990f
	push af			;9912
	add a,008h		;9913
	cp 011h		;9915   ; A menos de 0x11 ya esta encima
	jr c,L_992D		;9917
	pop af			;9919
	ld de,0fe00h		;991a   ; Dos a la izquierda...
	jr c,L_9922		;991d
	ld de,00200h		;991f   ; ...o dos a la derecha
L_9922:
	call suma_a_los_campos_3_y_5		;9922   ; Dos a un lado o al otro
	ld a,d			;9925
	sub 030h		;9926
	cp 058h		;9928
	ret c			;992a
	jr paso_siguiente_del_recorrido		;992b
L_992D:
	pop af			;992d
	jr paso_siguiente_del_recorrido		;992e
paso_11_se_va:		; Dos a la izquierda hasta pasar la X 0xF0, y la ranura se libera
	ld de,000feh		;9930   ; Dos a la izquierda
	call suma_a_los_campos_3_y_5		;9933
	cp 0f0h		;9936
	ret c			;9938
	ld (ix+000h),000h		;9939
	ret			;993d
suma_a_los_campos_3_y_5:		; Suma D al byte (IX+3) y E al (IX+5), y devuelve en D lo que quedo en el primero.
	push ix		;993e   ; Los bytes 3 y 5: la X y la Y
	pop hl			;9940   ; Tres bytes mas alla: la X
	inc l			;9941   ; Se le suma D
	inc l			;9942
	inc l			;9943
	ld a,(hl)			;9944
	add a,d			;9945
	ld (hl),a			;9946
	ld d,a			;9947
	inc l			;9948
	inc l			;9949
	ld a,(hl)			;994a
	add a,e			;994b
	ld (hl),a			;994c
	ret			;994d
recorre_los_ocho:		; Las ocho fichas de dieciseis bytes desde 0xC780
	ld hl,0c780h		;994e
	ld b,008h		;9951   ; Ocho fichas
L_9953:
	push bc			;9953
	push hl			;9954
	call dibuja_la_pieza_parpadeando		;9955
	pop hl			;9958
	ld de,00010h		;9959   ; Dieciseis bytes: la siguiente
	add hl,de			;995c   ; 0x10: la fila de abajo
	pop bc			;995d
	djnz L_9953		;995e
	ret			;9960
dibuja_la_pieza_parpadeando:		; Cuatro por tres caracteres, alternando cada cuatro cuadros entre los dos dibujos
	ld a,(hl)			;9961
	or a			;9962
	ret z			;9963
	call 04a9ah		;9964
	ld a,(0c003h)		;9967   ; Un bit del contador: los dos dibujos se alternan
	and 004h		;996a
	ld hl,0997bh		;996c
	jr z,L_9974		;996f
	ld hl,09987h		;9971
L_9974:
	ex de,hl			;9974
	ld bc,00403h		;9975   ; Cuatro de ancho por tres de alto
	jp 0497bh		;9978

; ----------------------------------------------------------------------
; DATOS caracteres_8E5F: Doce bytes que lee 0x8E50 del cartucho.
;   0x997b..0x9987  (12 bytes)
DATA_997B:
	defb 000h,0bah,0bbh,000h	; 997b
	defb 0bch,0bdh,0beh,0bfh	; 997f
	defb 000h,0c0h,0c1h,000h	; 9983

; ----------------------------------------------------------------------
; DATOS caracteres_8E6B: Doce bytes que lee 0x8E55 del cartucho.
;   0x9987..0x9993  (12 bytes)
DATA_caracteres_8E6B:
	defb 000h,0bah,0bbh,000h	; 9987
	defb 0c2h,0c3h,0c4h,0c5h	; 998b
	defb 000h,0c0h,0c1h,000h	; 998f

; ----------------------------------------------------------------------
; DATOS ceros: a cero (1645 bytes)
;   0x9993..0xa000  (1645 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9993  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99a3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99b3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99c3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99d3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99e3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 99f3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a03  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a33  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a43  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a53  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a73  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a83  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a93  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9aa3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ab3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ac3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ad3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ae3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9af3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b03  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b33  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b43  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b53  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b73  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b83  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b93  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ba3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bb3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bc3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bd3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9be3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bf3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c03  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c33  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c43  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c53  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c73  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c83  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c93  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ca3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cb3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cc3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cd3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ce3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cf3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d03  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d33  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d43  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d53  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d73  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d83  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d93  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9da3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9db3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dc3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dd3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9de3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9df3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e03  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e33  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e43  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e53  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e73  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e83  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e93  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ea3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9eb3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ec3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ed3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ee3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ef3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f03  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f33  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f43  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f53  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f73  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f83  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f93  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fa3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fb3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fc3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fd3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fe3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ff3  .............
