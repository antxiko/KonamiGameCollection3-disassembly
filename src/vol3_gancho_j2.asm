; ==========================================================================
; Konami Game Collection - vol3 - gancho_j2 (se ejecuta en 0xC800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c800


; ======================================================================
; CODIGO 0xc800..0xc8fa  (250 bytes)
; ======================================================================


interrupcion:		; H.KEYI (lo pone el juego: jp 0xC800), una vez por cuadro: el motor de sonido y, si el juego acabo su paso anterior, sus dos rutinas de cada cuadro (0x4B27 y 0x4078)
	call 0013eh		;c800   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP (borra la interrupcion)
	di			;c803   ; sin interrupciones
	ld hl,0d506h		;c804   ; 0xD506: 1 mientras corre el motor
	ld a,(hl)			;c807   ; la marca
	and a			;c808   ; cero: libre
	jr nz,L_C826		;c809   ; ya dentro: solo se sale
	inc (hl)			;c80b   ; marca: dentro
	call motor		;c80c
	xor a			;c80f   ; 0xD506 = 0...
	ld (0d506h),a		;c810   ; ...libre
	ld hl,0e006h		;c813   ; 0xE006: la marca del juego (1 mientras corre su paso)
	bit 0,(hl)		;c816   ; el paso anterior
	jr nz,L_C826		;c818   ; ya dentro: solo se sale
	inc (hl)			;c81a   ; marca: dentro
	ei			;c81b   ; se deja entrar la interrupcion siguiente (para el sonido)
	call 04b27h		;c81c   ; el juego: 0x4B27 (lee mandos y prepara el paso)
	call 04078h		;c81f   ; el juego: PASO_DE_ESTADO
	xor a			;c822   ; la marca del juego...
	ld (0e006h),a		;c823   ; ...a cero
L_C826:
	call 0013eh		;c826   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP (borra la interrupcion)
	ei			;c829   ; se deja entrar la interrupcion siguiente (para el sonido)
	ret			;c82a   ; vuelta
pide_1:		; la primera orden de sonido del juego (en lugar de PIDE_SONIDO: 7 call y 8 jp a 0xC82B): guarda todos los registros, la pasa a la imagen SCC (0x4003) o, sin el cartucho, a la de la ROM (0x6AC6)
	push af			;c82b   ; guarda AF, BC, HL y DE...
	push bc			;c82c
	push hl			;c82d
	push de			;c82e
	exx			;c82f   ; ...y los de recambio
	push bc			;c830
	push hl			;c831
	push de			;c832
	push ix		;c833   ; y IX
	push iy		;c835   ; y IY
	call pide_1_a		;c837   ; el trabajo
	pop iy		;c83a   ; saca IY
	pop ix		;c83c   ; saca IX
	pop de			;c83e
	pop hl			;c83f
	pop bc			;c840
	exx			;c841   ; los normales
	pop de			;c842
	pop hl			;c843
	pop bc			;c844
	pop af			;c845   ; el numero
	ei			;c846   ; interrupciones abiertas
	ret			;c847   ; vuelta
pide_1_a:		; con el cartucho: su ranura en las paginas 1 y 2, 0xD507 = 1 mientras dura y la orden; luego la RAM otra vez; sin el, la de la ROM
	push af			;c848   ; guarda el numero
	ld a,(0d514h)		;c849   ; el cartucho de sonido
	cp 0ffh		;c84c
	jr z,pide_1_rom		;c84e   ; no esta: la orden de la ROM
	ld h,040h		;c850   ; el cartucho en la pagina 1
	call 00024h		;c852   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,001h		;c855   ; 0xD507 = 1: dentro de una orden (el motor no devuelve la RAM a las paginas)
	ld (0d507h),a		;c857   ; 0xD507
	ld a,(0d514h)		;c85a   ; la ranura del cartucho
	ld h,080h		;c85d   ; el cartucho en la pagina 2
	call 00024h		;c85f   ; BIOS ENASLT - Switches to specified slot and page definitively
	pop af			;c862   ; el numero
	call 04003h		;c863   ; la orden de la imagen SCC (04003)
	xor a			;c866   ; 0xD507 = 0...
	ld (0d507h),a		;c867   ; ...fuera
	ld a,(0f342h)		;c86a   ; la RAM (RAMAD1)...
	ld h,040h		;c86d   ; en la pagina 1
	call 00024h		;c86f   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c872   ; la RAM (RAMAD2)...
	ld h,080h		;c875   ; en la pagina 2
	call 00024h		;c877   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c87a   ; vuelta
pide_1_rom:		; sin cartucho: la orden de la ROM (0x6AC6)
	pop af			;c87b   ; el numero
	jp 06ac6h		;c87c   ; la orden de la ROM: PIDE_SONIDO
pide_2:		; la segunda orden de sonido del juego (en lugar de 0x6AD3: 3 call y 2 jp a 0xC87F): guarda todos los registros, la pasa a la imagen SCC (0x4009) o, sin el cartucho, a la de la ROM (0x6AD3)
	push af			;c87f   ; guarda AF, BC, HL y DE...
	push bc			;c880
	push hl			;c881
	push de			;c882
	exx			;c883   ; ...y los de recambio
	push bc			;c884
	push hl			;c885
	push de			;c886
	push ix		;c887   ; y IX
	push iy		;c889   ; y IY
	call pide_2_a		;c88b   ; el trabajo
	pop iy		;c88e   ; saca IY
	pop ix		;c890   ; saca IX
	pop de			;c892
	pop hl			;c893
	pop bc			;c894
	exx			;c895   ; los normales
	pop de			;c896
	pop hl			;c897
	pop bc			;c898
	pop af			;c899   ; el numero
	ei			;c89a   ; interrupciones abiertas
	ret			;c89b   ; vuelta
pide_2_a:		; con el cartucho: su ranura en las paginas 1 y 2, 0xD507 = 1 mientras dura y la orden; luego la RAM otra vez; sin el, la de la ROM
	push af			;c89c   ; guarda el numero
	ld a,(0d514h)		;c89d   ; el cartucho de sonido
	cp 0ffh		;c8a0
	jr z,pide_2_rom		;c8a2   ; no esta: la orden de la ROM
	ld h,040h		;c8a4   ; el cartucho en la pagina 1
	call 00024h		;c8a6   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,001h		;c8a9   ; 0xD507 = 1: dentro de una orden (el motor no devuelve la RAM a las paginas)
	ld (0d507h),a		;c8ab   ; 0xD507
	pop af			;c8ae   ; el numero
	call 04009h		;c8af   ; la orden de la imagen SCC (04009)
	xor a			;c8b2   ; 0xD507 = 0...
	ld (0d507h),a		;c8b3   ; ...fuera
	ld a,(0f342h)		;c8b6   ; la RAM (RAMAD1)...
	ld h,040h		;c8b9   ; en la pagina 1
	call 00024h		;c8bb   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c8be   ; la RAM (RAMAD2)...
	ld h,080h		;c8c1   ; en la pagina 2
	call 00024h		;c8c3   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c8c6   ; vuelta
pide_2_rom:		; sin cartucho: la orden de la ROM (0x6AD3)
	pop af			;c8c7   ; el numero
	jp 06ad3h		;c8c8   ; la orden de la ROM: 0x6AD3 (la orden que suena siempre)
motor:		; una vez por cuadro: el motor de la imagen SCC (0x4006) con el cartucho en las paginas 1 y 2; sin el, el reproductor de la ROM (0x6B6A)
	di			;c8cb   ; sin interrupciones
	ld a,(0d514h)		;c8cc   ; el cartucho de sonido
	cp 0ffh		;c8cf
	jp z,06b6ah		;c8d1   ; no esta: el de la ROM, VUELCA_SONIDO
	ld h,040h		;c8d4   ; el cartucho en la pagina 1
	call 00024h		;c8d6   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c8d9   ; la ranura del cartucho
	ld h,080h		;c8dc   ; el cartucho en la pagina 2
	call 00024h		;c8de   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 04006h		;c8e1   ; imagen SCC: el motor, un cuadro
	ld a,(0d507h)		;c8e4   ; si la interrupcion cayo dentro de una orden (0xD507 = 1)...
	and a			;c8e7
	ret nz			;c8e8   ; ...el cartucho se queda: la orden lo quitara al acabar
	ld a,(0f342h)		;c8e9   ; si no, la RAM (RAMAD1)...
	ld h,040h		;c8ec   ; en la pagina 1
	call 00024h		;c8ee   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c8f1   ; la RAM (RAMAD2)...
	ld h,080h		;c8f4   ; en la pagina 2
	call 00024h		;c8f6   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c8f9   ; y vuelve

; ----------------------------------------------------------------------
; DATOS inicia_suelto: `ld a,(0xD514) / cp 0xFF / ret z / call 0x4000 / ret`:
;   el arranque de la imagen SCC sin poner el cartucho en las paginas (el
;   inicia_scc de los otros ganchos); el juego no lo llama (ningun call ni jp
;   a 0xC8FA)
;   0xc8fa..0xc904  (10 bytes)
DATA_inicia_suelto:
	defb 03ah,014h,0d5h,0feh,0ffh,0c8h,0cdh,000h,040h,0c9h	; c8fa  :.......@.

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final del sector
;   0xc904..0xca00  (252 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c904  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c914  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c924  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c934  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c944  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c954  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c964  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c974  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c984  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c994  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9a4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9b4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9c4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9f4  ............
