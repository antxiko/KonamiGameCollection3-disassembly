; ==========================================================================
; Konami Game Collection - vol3 - gancho_j1 (se ejecuta en 0xC800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c800


; ======================================================================
; CODIGO 0xc800..0xc8c4  (196 bytes)
; ======================================================================


interrupcion:		; H.KEYI (lo pone el juego: jp 0xC800), una vez por cuadro: el motor de sonido y, si el juego acabo su paso anterior, sus dos rutinas de cada cuadro (0x4809 y 0x466C)
	di			;c800   ; sin interrupciones
	call 0013eh		;c801   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP (borra la interrupcion)
	ld hl,0d506h		;c804   ; 0xD506: 1 mientras corre el motor
	ld a,(hl)			;c807   ; la marca
	and a			;c808   ; cero: libre
	jr nz,L_C827		;c809   ; ya dentro: solo se sale
	inc (hl)			;c80b   ; marca: dentro
	call motor		;c80c
	xor a			;c80f   ; 0xD506 = 0...
	ld (0d506h),a		;c810   ; ...libre
	ld hl,0e005h		;c813   ; 0xE005: la marca del juego (1 mientras corre su paso)
	bit 0,(hl)		;c816   ; el paso anterior
	jr nz,L_C827		;c818   ; ya dentro: solo se sale
	inc (hl)			;c81a   ; marca: dentro
	ei			;c81b   ; se deja entrar la interrupcion siguiente (para el sonido)
	call 04809h		;c81c   ; el juego: 0x4809 (el puerto del mando en el registro 15 del PSG)
	call 0466ch		;c81f   ; el juego: UN_PASO
	di			;c822   ; sin interrupciones
	xor a			;c823   ; la marca del juego...
	ld (0e005h),a		;c824   ; ...a cero
L_C827:
	call 0013eh		;c827   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP (borra la interrupcion)
	ei			;c82a   ; se deja entrar la interrupcion siguiente (para el sonido)
	ret			;c82b   ; vuelta
pide_1:		; la primera orden de sonido del juego (en lugar de SUENA_ESTO: 7 call y 4 jp a 0xC82C): guarda todos los registros, la pasa a la imagen SCC (0x4003) o, sin el cartucho, a la de la ROM (0x5C6A)
	push af			;c82c   ; guarda AF, BC, HL y DE...
	push bc			;c82d
	push hl			;c82e
	push de			;c82f
	exx			;c830   ; ...y los de recambio
	push bc			;c831
	push hl			;c832
	push de			;c833
	call pide_1_a		;c834   ; el trabajo
	pop de			;c837
	pop hl			;c838
	pop bc			;c839
	exx			;c83a   ; los normales
	pop de			;c83b
	pop hl			;c83c
	pop bc			;c83d
	pop af			;c83e   ; el numero
	ei			;c83f   ; interrupciones abiertas
	ret			;c840   ; vuelta
pide_1_a:		; con el cartucho: su ranura en las paginas 1 y 2, 0xD507 = 1 mientras dura y la orden; luego la RAM otra vez; sin el, la de la ROM
	push af			;c841   ; guarda el numero
	ld a,(0d514h)		;c842   ; el cartucho de sonido
	cp 0ffh		;c845
	jr z,pide_1_rom		;c847   ; no esta: la orden de la ROM
	ld h,080h		;c849   ; el cartucho en la pagina 2
	call 00024h		;c84b   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c84e   ; la ranura del cartucho
	ld h,040h		;c851   ; el cartucho en la pagina 1
	call 00024h		;c853   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,001h		;c856   ; 0xD507 = 1: dentro de una orden (el motor no devuelve la RAM a las paginas)
	ld (0d507h),a		;c858   ; 0xD507
	pop af			;c85b   ; el numero
	call 04003h		;c85c   ; la orden de la imagen SCC (04003)
	xor a			;c85f   ; 0xD507 = 0...
	ld (0d507h),a		;c860   ; ...fuera
	ld a,(0f342h)		;c863   ; la RAM (RAMAD1)...
	ld h,040h		;c866   ; en la pagina 1
	call 00024h		;c868   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c86b   ; la RAM (RAMAD2)...
	ld h,080h		;c86e   ; en la pagina 2
	call 00024h		;c870   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c873   ; vuelta
pide_1_rom:		; sin cartucho: la orden de la ROM (0x5C6A)
	pop af			;c874   ; el numero
	jp 05c6ah		;c875   ; la orden de la ROM: SUENA_ESTO
motor:		; una vez por cuadro: el motor de la imagen SCC (0x4006) con el cartucho en las paginas 1 y 2; sin el, el reproductor de la ROM (0x5D07)
	di			;c878   ; sin interrupciones
	ld a,(0d514h)		;c879   ; el cartucho de sonido
	cp 0ffh		;c87c
	jp z,05d07h		;c87e   ; no esta: el de la ROM, SUENA
	ld h,080h		;c881   ; el cartucho en la pagina 2
	call 00024h		;c883   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c886   ; la ranura del cartucho
	ld h,040h		;c889   ; el cartucho en la pagina 1
	call 00024h		;c88b   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 04006h		;c88e   ; imagen SCC: el motor, un cuadro
	ld a,(0d507h)		;c891   ; si la interrupcion cayo dentro de una orden (0xD507 = 1)...
	and a			;c894
	ret nz			;c895   ; ...el cartucho se queda: la orden lo quitara al acabar
	ld a,(0f342h)		;c896   ; si no, la RAM (RAMAD1)...
	ld h,040h		;c899   ; en la pagina 1
	call 00024h		;c89b   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c89e   ; la RAM (RAMAD2)...
	ld h,080h		;c8a1   ; en la pagina 2
	jp 00024h		;c8a3   ; BIOS ENASLT - Switches to specified slot and page definitively | y vuelve
inicia_scc:		; la llama el juego una vez, al preparar el sonido (un call desde 0x47D6): con el cartucho, CALSLT a 0x4000 de la imagen SCC (su arranque)
	ld a,(0d514h)		;c8a6   ; el cartucho de sonido
	cp 0ffh		;c8a9
	ret z			;c8ab   ; no esta: nada
	ld h,080h		;c8ac   ; el cartucho en la pagina 2
	call 00024h		;c8ae   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld iy,(0d513h)		;c8b1   ; IY alto = la ranura (0xD514)
	ld ix,04000h		;c8b5   ; 0x4000 de la imagen SCC: su arranque
	call 0001ch		;c8b9   ; BIOS CALSLT - Executes inter-slot call | CALSLT
	ld a,(0f343h)		;c8bc   ; la RAM otra vez (RAMAD2)...
	ld h,080h		;c8bf   ; en la pagina 2
	jp 00024h		;c8c1   ; BIOS ENASLT - Switches to specified slot and page definitively | ...en la pagina 2, y vuelve

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final del sector
;   0xc8c4..0xca00  (316 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c8c4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c8d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c8e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c8f4  ................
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
