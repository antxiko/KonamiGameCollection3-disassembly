; ==========================================================================
; Konami Game Collection - vol3 - nem_int (se ejecuta en 0xD300)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0d300


; ======================================================================
; CODIGO 0xd300..0xd43e  (318 bytes)
; ======================================================================


interrupcion:		; la interrupcion (0x0038 = jp 0xD300): guarda todos los registros, interrupcion_trabajo y los saca
	push af			;d300   ; guarda AF, BC, DE, HL, IX, IY...
	push bc			;d301
	push de			;d302
	push hl			;d303
	push ix		;d304
	push iy		;d306
	ex af,af'			;d308   ; ...y los de recambio
	push af			;d309
	exx			;d30a
	push bc			;d30b
	push de			;d30c
	push hl			;d30d
	call interrupcion_trabajo		;d30e   ; el trabajo
	pop hl			;d311   ; los saca en orden inverso
	pop de			;d312
	pop bc			;d313
	exx			;d314
	pop af			;d315
	ex af,af'			;d316
	pop iy		;d317
	pop ix		;d319
	pop hl			;d31b
	pop de			;d31c
	pop bc			;d31d
	pop af			;d31e
	ei			;d31f   ; interrupciones abiertas
	ret			;d320
salta_fase:		; jp 0x980E: al codigo de la fase de 0x9800
	jp 0980eh		;d321
interrupcion_trabajo:		; lee el estado del VDP; leyendo el disco (0xD1F8) solo el H.TIMI del disco; si no, una vez (0xD1F5) el motor de sonido (0xACCC) y, si el juego acabo su paso (0xC005), sus dos rutinas de cada cuadro (0x4FA7 y 0x4B0E)
	call rdvdp		;d324   ; lee el estado del VDP (borra la interrupcion)
	ld a,(0d1f8h)		;d327   ; 0xD1F8: leyendo el disco
	and a			;d32a
	jr nz,interrupcion_disco		;d32b   ; si: a interrupcion_disco
	ld hl,0d1f5h		;d32d   ; 0xD1F5: 1 mientras corre el sonido
	ld a,(hl)			;d330
	and a			;d331
	jr nz,L_D353		;d332   ; ya dentro: fuera
	inc (hl)			;d334   ; marca: dentro
	call 0accch		;d335   ; el motor de sonido, un cuadro (nem_sonido)
	xor a			;d338   ; fuera
	ld (0d1f5h),a		;d339
	inc a			;d33c   ; 0xD1F9 = 1: paso una interrupcion
	ld (0d1f9h),a		;d33d
	ld hl,0c005h		;d340   ; 0xC005: la marca del juego
	bit 0,(hl)		;d343   ; su paso anterior...
	jr nz,L_D353		;d345   ; ...aun no acabo
	inc (hl)			;d347   ; marca del juego
	ei			;d348   ; interrupciones abiertas
	call 04fa7h		;d349   ; el juego: 0x4FA7
	call 04b0eh		;d34c   ; el juego: 0x4B0E
	xor a			;d34f   ; la marca a cero
	ld (0c005h),a		;d350
L_D353:
	call rdvdp		;d353   ; lee el estado del VDP
	ei			;d356
	ret			;d357
interrupcion_disco:		; leyendo el disco: el H.TIMI del disco (el cargador lo copio en 0xD200) y fuera
	call 0d200h		;d358   ; el H.TIMI del disco
	jr L_D353		;d35b   ; a leer el estado y salir
salta_wrtvdp:		; jp wrtvdp (0xD379)
	jp wrtvdp		;d35d
dcompr:		; compara HL con DE (DCOMPR de la BIOS): Z si iguales, acarreo si HL < DE
	ld a,h			;d360   ; H contra D
	sub d			;d361
	ret nz			;d362   ; distintos: ya esta
	ld a,l			;d363   ; L contra E
	sub e			;d364   ; Z si iguales
	ret			;d365
setwrt:		; la VRAM a escribir desde HL (SETWRT de la BIOS)
	push bc			;d366
	ld a,(0d1f7h)		;d367   ; el puerto de lectura del VDP (0xD1F6)...
	inc a			;d36a   ; ...el de registros es el de al lado (el de datos + 1)
	ld c,a			;d36b
	di			;d36c   ; sin interrupciones entre los dos bytes
	out (c),l		;d36d   ; el byte bajo
	ld a,h			;d36f   ; el alto...
	and 03fh		;d370   ; ...14 bits...
	or 040h		;d372   ; ...y el bit 6: escribir
	out (c),a		;d374
	ei			;d376
	pop bc			;d377
	ret			;d378
wrtvdp:		; el registro C del VDP con B y su copia en RG0SAV + C (WRTVDP de la BIOS)
	push bc			;d379
	ld a,c			;d37a   ; el registro, a A'
	ex af,af'			;d37b
	ld a,(0d1f7h)		;d37c   ; el puerto de registros
	inc a			;d37f
	ld c,a			;d380
	ld a,b			;d381   ; el valor
	di			;d382
	out (c),a		;d383   ; al VDP
	ex af,af'			;d385   ; el registro...
	or 080h		;d386   ; ...con el bit 7
	out (c),a		;d388
	ei			;d38a
	push hl			;d38b
	ld hl,0f3dfh		;d38c   ; RG0SAV (0xF3DF)
	and 07fh		;d38f
	add a,l			;d391
	ld l,a			;d392
	ld (hl),b			;d393   ; la copia
	pop hl			;d394
	pop bc			;d395
	ret			;d396
setrd:		; la VRAM a leer desde HL (SETRD de la BIOS)
	push bc			;d397
	ld a,(0d1f7h)		;d398   ; el puerto de registros
	inc a			;d39b
	ld c,a			;d39c
	di			;d39d   ; sin interrupciones
	ld a,l			;d39e   ; el byte bajo
	out (c),a		;d39f
	ld a,h			;d3a1   ; el alto, 14 bits (leer)
	and 03fh		;d3a2
	out (c),a		;d3a4
	ei			;d3a6
	pop bc			;d3a7
	ret			;d3a8
ldirmv:		; BC bytes de la VRAM (HL) a la RAM (DE) (LDIRMV de la BIOS)
	call setrd		;d3a9   ; la VRAM a leer desde HL
	push hl			;d3ac
	ld l,c			;d3ad   ; HL = cuantos
	ld h,b			;d3ae
	ex af,af'			;d3af
	ld a,(0d1f6h)		;d3b0   ; el puerto de datos
	ld c,a			;d3b3
	ex af,af'			;d3b4
L_D3B5:
	in a,(c)		;d3b5   ; un byte de la VRAM...
	ld (de),a			;d3b7   ; ...a la RAM
	inc de			;d3b8
	dec hl			;d3b9   ; uno menos
	ld a,l			;d3ba
	or h			;d3bb
	jr nz,L_D3B5		;d3bc
	pop hl			;d3be
	ret			;d3bf
rdvdp:		; el estado del VDP (RDVDP de la BIOS): el puerto de lectura + 1
	ld a,(0d1f6h)		;d3c0   ; el puerto de lectura...
	inc a			;d3c3   ; ...+ 1: el de estado
	ld c,a			;d3c4
	in a,(c)		;d3c5   ; el estado
	ret			;d3c7
ldirvm:		; BC bytes de la RAM (HL) a la VRAM (DE) (LDIRVM de la BIOS)
	ex de,hl			;d3c8   ; DE = la RAM, HL = la VRAM
	call setwrt		;d3c9   ; la VRAM a escribir
	push hl			;d3cc
	ld l,c			;d3cd   ; HL = cuantos
	ld h,b			;d3ce
	ex af,af'			;d3cf
	ld a,(0d1f7h)		;d3d0   ; el puerto de datos (el de escritura)
	ld c,a			;d3d3
	ex af,af'			;d3d4
L_D3D5:
	ld a,(de)			;d3d5   ; un byte de la RAM...
	out (c),a		;d3d6   ; ...al VDP
	inc de			;d3d8
	dec hl			;d3d9   ; uno menos
	ld a,l			;d3da
	or h			;d3db
	jr nz,L_D3D5		;d3dc
	pop hl			;d3de
	ret			;d3df
filvrm:		; BC bytes de la VRAM desde HL con A (FILVRM de la BIOS)
	push de			;d3e0
	push af			;d3e1
	call setwrt		;d3e2   ; la VRAM a escribir
	ld e,c			;d3e5   ; DE = cuantos
	ld d,b			;d3e6
	ld a,(0d1f7h)		;d3e7   ; el puerto de datos
	ld c,a			;d3ea
	pop af			;d3eb
	ld b,a			;d3ec   ; B = el byte
L_D3ED:
	out (c),b		;d3ed   ; al VDP
	dec de			;d3ef   ; uno menos
	ld a,d			;d3f0
	or e			;d3f1
	jr nz,L_D3ED		;d3f2
	ld a,b			;d3f4
	pop de			;d3f5
	ret			;d3f6
wrtvrm:		; A en la VRAM (HL) (WRTVRM de la BIOS)
	push bc			;d3f7
	push af			;d3f8
	call setwrt		;d3f9   ; la VRAM a escribir
	ld a,(0d1f7h)		;d3fc   ; el puerto de datos
	ld c,a			;d3ff
	pop af			;d400
	out (c),a		;d401   ; el byte
	pop bc			;d403
	ret			;d404
rdvrm:		; A = la VRAM (HL) (RDVRM de la BIOS)
	push bc			;d405   ; (nadie la llama en los modulos del disco)
	call setrd		;d406   ; la VRAM a leer
	ld a,(0d1f6h)		;d409   ; el puerto de lectura
	ld c,a			;d40c
	in a,(c)		;d40d   ; el byte
	pop bc			;d40f
	ret			;d410
wrtpsg:		; el registro A del PSG con E (WRTPSG de la BIOS), por los puertos 0xA0 y 0xA1
	di			;d411
	out (0a0h),a		;d412   ; el registro
	push af			;d414
	ld a,e			;d415   ; el valor
	out (0a1h),a		;d416
	ei			;d418
	pop af			;d419
	ret			;d41a
rdpsg:		; A = el registro A del PSG (RDPSG de la BIOS), puerto 0xA2
	di			;d41b
	out (0a0h),a		;d41c   ; el registro
	in a,(0a2h)		;d41e   ; su valor
	ei			;d420
	ret			;d421
snsmat:		; A = la fila A del teclado (SNSMAT de la BIOS): la fila en los 4 bits bajos del puerto 0xAA y la lectura del 0xA9
	ld c,a			;d422   ; la fila
	di			;d423
	in a,(0aah)		;d424   ; el puerto C del PPI...
	and 0f0h		;d426   ; ...sin la fila de antes
	add a,c			;d428   ; con la nueva
	out (0aah),a		;d429   ; al PPI
	in a,(0a9h)		;d42b   ; la fila, a 0 las pulsadas
	ei			;d42d
	ret			;d42e
calslt:		; CALSLT con IY = la ranura de la ROM principal (EXPTBL, 0xFCC1) y saca IX (que el que llama dejo en la pila)
	push iy		;d42f   ; (nadie la llama en los modulos del disco)
	ld iy,(0fcc0h)		;d431   ; IYH = 0xFCC1: la ROM principal
	call 0001ch		;d435   ; BIOS CALSLT - Executes inter-slot call | CALSLT
	pop iy		;d438
	pop ix		;d43a
	ei			;d43c
	ret			;d43d

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final del sector
;   0xd43e..0xd500  (194 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d43e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d44e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d45e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d46e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d47e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d48e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d49e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d4ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d4be  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d4ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d4de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d4ee  ................
	defb 000h,000h	; d4fe
