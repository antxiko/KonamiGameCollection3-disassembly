; ==========================================================================
; Konami Game Collection - vol3 - gancho_j0 (se ejecuta en 0xC800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c800


; ======================================================================
; CODIGO 0xc800..0xc90f  (271 bytes)
; ======================================================================


interrupcion:		; H.KEYI (lo pone el juego: jp 0xC800), una vez por cuadro: el motor de sonido y, si el juego acabo su paso anterior, sus dos rutinas de cada cuadro (0x4740 y 0x4098)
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
	ld hl,0e005h		;c813   ; 0xE005: la marca del juego (1 mientras corre su paso)
	bit 0,(hl)		;c816   ; el paso anterior
	jr nz,L_C826		;c818   ; ya dentro: solo se sale
	inc (hl)			;c81a   ; marca: dentro
	ei			;c81b   ; se deja entrar la interrupcion siguiente (para el sonido)
	call 04740h		;c81c   ; el juego: lo_de_cada_cuadro
	call 04098h		;c81f   ; el juego: reparte_la_escena
	xor a			;c822   ; la marca del juego...
	ld (0e005h),a		;c823   ; ...a cero
L_C826:
	call 0013eh		;c826   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP (borra la interrupcion)
	ei			;c829   ; se deja entrar la interrupcion siguiente (para el sonido)
	ret			;c82a   ; vuelta
pide_1:		; la orden de pedir de sonido del juego (en lugar de pide_un_sonido_si_se_juega: 9 call y 13 jp a 0xC82B): guarda todos los registros, la pasa a la imagen SCC (0x4003) o, sin el cartucho, a la de la ROM (0x4C5E)
	push af			;c82b   ; guarda AF, BC, HL y DE...
	push bc			;c82c
	push hl			;c82d
	push de			;c82e
	exx			;c82f   ; ...y los de recambio
	push bc			;c830
	push hl			;c831
	push de			;c832
	call pide_1_a		;c833   ; el trabajo
	pop de			;c836
	pop hl			;c837
	pop bc			;c838
	exx			;c839   ; los normales
	pop de			;c83a
	pop hl			;c83b
	pop bc			;c83c
	pop af			;c83d   ; el numero
	ei			;c83e   ; interrupciones abiertas
	ret			;c83f   ; vuelta
pide_1_a:		; con el cartucho: su ranura en las paginas 1 y 2, 0xD507 = 1 mientras dura y la orden; luego la RAM otra vez; sin el, la de la ROM
	push af			;c840   ; guarda el numero
	ld a,(0d514h)		;c841   ; el cartucho de sonido
	cp 0ffh		;c844
	jr z,pide_1_rom		;c846   ; no esta: la orden de la ROM
	ld h,080h		;c848   ; el cartucho en la pagina 2
	call 00024h		;c84a   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c84d   ; la ranura del cartucho
	ld h,040h		;c850   ; el cartucho en la pagina 1
	call 00024h		;c852   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,001h		;c855   ; 0xD507 = 1: dentro de una orden (el motor no devuelve la RAM a las paginas)
	ld (0d507h),a		;c857   ; 0xD507
	pop af			;c85a   ; el numero
	call 04003h		;c85b   ; la orden de la imagen SCC (04003)
	xor a			;c85e   ; 0xD507 = 0...
	ld (0d507h),a		;c85f   ; ...fuera
	ld a,(0f342h)		;c862   ; la RAM (RAMAD1)...
	ld h,040h		;c865   ; en la pagina 1
	call 00024h		;c867   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c86a   ; la RAM (RAMAD2)...
	ld h,080h		;c86d   ; en la pagina 2
	call 00024h		;c86f   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c872   ; vuelta
pide_1_rom:		; sin cartucho: la orden de la ROM (0x4C5E)
	pop af			;c873   ; el numero
	jp 04c5eh		;c874   ; la orden de la ROM: pide_un_sonido_si_se_juega
pide_2:		; la orden segunda de sonido del juego (en lugar de pide_un_sonido: 2 call y 3 jp a 0xC877): guarda todos los registros, la pasa a la imagen SCC (0x4009) o, sin el cartucho, a la de la ROM (0x4C69)
	push af			;c877   ; guarda AF, BC, HL y DE...
	push bc			;c878
	push hl			;c879
	push de			;c87a
	exx			;c87b   ; ...y los de recambio
	push bc			;c87c
	push hl			;c87d
	push de			;c87e
	call pide_2_a		;c87f   ; el trabajo
	pop de			;c882
	pop hl			;c883
	pop bc			;c884
	exx			;c885   ; los normales
	pop de			;c886
	pop hl			;c887
	pop bc			;c888
	pop af			;c889   ; el numero
	ei			;c88a   ; interrupciones abiertas
	ret			;c88b   ; vuelta
pide_2_a:		; con el cartucho: su ranura en las paginas 1 y 2, 0xD507 = 1 mientras dura y la orden; luego la RAM otra vez; sin el, la de la ROM
	push af			;c88c   ; guarda el numero
	ld a,(0d514h)		;c88d   ; el cartucho de sonido
	cp 0ffh		;c890
	jr z,pide_2_rom		;c892   ; no esta: la orden de la ROM
	ld h,080h		;c894   ; el cartucho en la pagina 2
	call 00024h		;c896   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c899   ; la ranura del cartucho
	ld h,040h		;c89c   ; el cartucho en la pagina 1
	call 00024h		;c89e   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,001h		;c8a1   ; 0xD507 = 1: dentro de una orden (el motor no devuelve la RAM a las paginas)
	ld (0d507h),a		;c8a3   ; 0xD507
	pop af			;c8a6   ; el numero
	call 04009h		;c8a7   ; la orden de la imagen SCC (04009)
	xor a			;c8aa   ; 0xD507 = 0...
	ld (0d507h),a		;c8ab   ; ...fuera
	ld a,(0f342h)		;c8ae   ; la RAM (RAMAD1)...
	ld h,040h		;c8b1   ; en la pagina 1
	call 00024h		;c8b3   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c8b6   ; la RAM (RAMAD2)...
	ld h,080h		;c8b9   ; en la pagina 2
	call 00024h		;c8bb   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c8be   ; vuelta
pide_2_rom:		; sin cartucho: la orden de la ROM (0x4C69)
	pop af			;c8bf   ; el numero
	jp 04c69h		;c8c0   ; la orden de la ROM: pide_un_sonido
motor:		; una vez por cuadro: el motor de la imagen SCC (0x4006) con el cartucho en las paginas 1 y 2; sin el, el reproductor de la ROM (0x4D88)
	di			;c8c3   ; sin interrupciones
	ld a,(0d514h)		;c8c4   ; el cartucho de sonido
	cp 0ffh		;c8c7
	jp z,04d88h		;c8c9   ; no esta: el de la ROM, el_reproductor
	ld h,080h		;c8cc   ; el cartucho en la pagina 2
	call 00024h		;c8ce   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c8d1   ; la ranura del cartucho
	ld h,040h		;c8d4   ; el cartucho en la pagina 1
	call 00024h		;c8d6   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 04006h		;c8d9   ; imagen SCC: el motor, un cuadro
	ld a,(0d507h)		;c8dc   ; si la interrupcion cayo dentro de una orden (0xD507 = 1)...
	and a			;c8df
	ret nz			;c8e0   ; ...el cartucho se queda: la orden lo quitara al acabar
	ld a,(0f342h)		;c8e1   ; si no, la RAM (RAMAD1)...
	ld h,040h		;c8e4   ; en la pagina 1
	call 00024h		;c8e6   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c8e9   ; la RAM (RAMAD2)...
	ld h,080h		;c8ec   ; en la pagina 2
	jp 00024h		;c8ee   ; BIOS ENASLT - Switches to specified slot and page definitively | y vuelve
inicia_scc:		; la llama el juego una vez, al preparar el sonido (un call desde 0x470B, antes de prepara_la_maquina): con el cartucho, CALSLT a 0x4000 de la imagen SCC (su arranque)
	ld a,(0d514h)		;c8f1   ; el cartucho de sonido
	cp 0ffh		;c8f4
	ret z			;c8f6   ; no esta: nada
	ld h,080h		;c8f7   ; el cartucho en la pagina 2
	call 00024h		;c8f9   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld iy,(0d513h)		;c8fc   ; IY alto = la ranura (0xD514)
	ld ix,04000h		;c900   ; 0x4000 de la imagen SCC: su arranque
	call 0001ch		;c904   ; BIOS CALSLT - Executes inter-slot call | CALSLT
	ld a,(0f343h)		;c907   ; la RAM otra vez (RAMAD2)...
	ld h,080h		;c90a   ; en la pagina 2
	jp 00024h		;c90c   ; BIOS ENASLT - Switches to specified slot and page definitively | ...en la pagina 2, y vuelve

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final del sector
;   0xc90f..0xca00  (241 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c90f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c91f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c92f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c93f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c94f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c95f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c96f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c97f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c98f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c99f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9af  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9bf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9cf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9df  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9ef  ................
	defb 000h	; c9ff
