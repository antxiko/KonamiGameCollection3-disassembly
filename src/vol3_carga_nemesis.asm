; ==========================================================================
; Konami Game Collection - vol3 - carga_nemesis (se ejecuta en 0xD500)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0d500


; ======================================================================
; CODIGO 0xd500..0xd68c  (396 bytes)
; ======================================================================


copiate:		; (se ejecuta en 0xC800) se copia entero a 0xD500 y sigue alli
	di			;d500   ; sin interrupciones
	ld hl,0c800h		;d501   ; desde 0xC800...
	ld de,copiate		;d504   ; ...a 0xD500
	ld bc,00200h		;d507   ; el sector entero (y otro de detras)
	ldir		;d50a
	jp arranca		;d50c   ; a la copia
arranca:		; pila en 0xD1F0, el motor SCC en la RAM, el juego en el cartucho y a Nemesis (0x401A de su banco 0)
	ld sp,0d1f0h		;d50f   ; pila bajo 0xD1F0
	call motor_a_ram		;d512   ; el motor SCC a la RAM
	call juego_a_cartucho		;d515   ; el juego al cartucho
	jp 0401ah		;d518   ; al juego: la entrada de su banco 0 (detras de la tabla de 0x4000)
motor_a_ram:		; la RAM en las paginas 1 y 2 y el motor SCC: 0x20 sectores desde el 0x250 a 0x4000 y 0x20 desde el 0x270 a 0x8000; luego las 256 llamadas al H.TIMI del disco
	ld a,(0f342h)		;d51b   ; RAMAD1: la RAM de la pagina 1...
	ld h,040h		;d51e   ; ...en 0x4000
	call 00024h		;d520   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;d523   ; RAMAD2...
	ld h,080h		;d526   ; ...en 0x8000
	call 00024h		;d528   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,04000h		;d52b   ; las lecturas a 0x4000
	ld c,01ah		;d52e   ; BDOS 0x1A
	call bdos		;d530
	ld de,00250h		;d533   ; desde el sector 0x250
	ld hl,02000h		;d536   ; H = 0x20 sectores (16 KB), L = unidad A
	ld c,02fh		;d539   ; BDOS 0x2F
	call bdos		;d53b
	ld de,08000h		;d53e   ; las lecturas a 0x8000
	ld c,01ah		;d541
	call bdos		;d543
	ld de,00270h		;d546   ; desde el 0x270
	ld hl,02000h		;d549   ; otros 16 KB
	ld c,02fh		;d54c
	call bdos		;d54e
	call llama_timi_256		;d551   ; 256 llamadas al H.TIMI del disco
	ret			;d554
juego_a_cartucho:		; el cartucho de sonido en las paginas 1 y 2 y, banco a banco (8 KB por la ventana de 0x8000), el juego: los bancos 0-3 desde 0x210, 0x220, 0x230 y 0x240, el 6 desde 0x2D0 y el 7 desde 0x2E0; luego los bancos 0-3 a la vista, en 0x4000-0xBFFF, como un cartucho de Konami
	ld a,(0d700h)		;d555   ; la ranura del cartucho (la guardo el cargador en 0xD700)
	ld h,040h		;d558   ; en la pagina 1...
	push af			;d55a
	call 00024h		;d55b   ; BIOS ENASLT - Switches to specified slot and page definitively
	pop af			;d55e
	ld h,080h		;d55f   ; ...y en la 2
	call 00024h		;d561   ; BIOS ENASLT - Switches to specified slot and page definitively
	xor a			;d564   ; banco 0...
	call elige_banco		;d565   ; ...en la ventana de 0x8000, escribible
	ld de,00210h		;d568   ; sus 8 KB desde el sector 0x210
	call lee_banco		;d56b   ; a 0x8000
	ld a,001h		;d56e   ; banco 1
	call elige_banco		;d570
	ld de,00220h		;d573   ; desde el 0x220
	call lee_banco		;d576
	ld a,002h		;d579   ; banco 2
	call elige_banco		;d57b
	ld de,00230h		;d57e   ; desde el 0x230
	call lee_banco		;d581
	ld a,003h		;d584   ; banco 3
	call elige_banco		;d586
	ld de,00240h		;d589   ; desde el 0x240
	call lee_banco		;d58c
	ld a,006h		;d58f   ; banco 6
	call elige_banco		;d591
	ld de,002d0h		;d594   ; desde el 0x2D0
	call lee_banco		;d597
	ld a,007h		;d59a   ; banco 7
	call elige_banco		;d59c
	ld de,002e0h		;d59f   ; desde el 0x2E0
	call lee_banco		;d5a2
	ld a,020h		;d5a5   ; 0xBFFE = 0x20: los registros de banco, sin escribir la RAM
	ld (0bffeh),a		;d5a7
	xor a			;d5aa   ; banco 0...
	ld (05000h),a		;d5ab   ; ...en 0x4000
	inc a			;d5ae   ; banco 1 en 0x6000
	ld (07000h),a		;d5af
	inc a			;d5b2   ; banco 2 en 0x8000
	ld (09000h),a		;d5b3
	inc a			;d5b6   ; banco 3 en 0xA000
	ld (0b000h),a		;d5b7
	call llama_timi_256		;d5ba   ; 256 llamadas al H.TIMI del disco
	ret			;d5bd
lee_banco:		; 16 sectores (8 KB) desde el sector DE a 0x8000 (la ventana del banco elegido)
	push de			;d5be   ; el sector
	ld de,08000h		;d5bf   ; a 0x8000
	ld c,01ah		;d5c2   ; BDOS 0x1A
	call bdos		;d5c4
	pop de			;d5c7
	ld hl,01000h		;d5c8   ; H = 0x10 sectores (8 KB), L = unidad A
	ld c,02fh		;d5cb   ; BDOS 0x2F
	call bdos		;d5cd
	ret			;d5d0
llama_timi_256:		; 256 llamadas al H.TIMI del disco (copiado en 0xD703 por el cargador)
	ld b,000h		;d5d1   ; B = 0: 256 vueltas
L_D5D3:
	push bc			;d5d3
	call 0d703h		;d5d4   ; el H.TIMI del disco
	pop bc			;d5d7
	djnz L_D5D3		;d5d8
	ret			;d5da
bdos:		; la BDOS (0xF37D) con 0xD702 = 1 mientras dura: la interrupcion del juego no hace nada en ese rato
	ld a,001h		;d5db   ; 0xD702 = 1: leyendo el disco
	ld (0d702h),a		;d5dd
	call 0f37dh		;d5e0   ; la BDOS
	ex af,af'			;d5e3   ; guarda lo que devuelve
	xor a			;d5e4   ; 0xD702 = 0
	ld (0d702h),a		;d5e5
	ex af,af'			;d5e8
	ret			;d5e9
elige_banco:		; el banco A en la ventana de 0x8000 (registro 0x9000) con la RAM escribible (0xBFFE = 0x3F)
	push af			;d5ea
	ld a,020h		;d5eb   ; 0xBFFE = 0x20: se puede cambiar el banco...
	ld (0bffeh),a		;d5ed
	pop af			;d5f0   ; el banco...
	ld (09000h),a		;d5f1   ; ...en 0x9000 (0x8000-0x9FFF)
	ld a,03fh		;d5f4   ; 0xBFFE = 0x3F: la RAM de ese banco, escribible
	ld (0bffeh),a		;d5f6
	ret			;d5f9
pon_error_disco:		; DISKVE (0xF323) apunta a 0xD70D y 0xD70D a error_disco
	ld hl,0d70dh		;d5fa   ; DISKVE...
	ld (0f323h),hl		;d5fd   ; ...a 0xD70D
	ld hl,error_disco		;d600   ; error_disco...
	ld (0d70dh),hl		;d603   ; ...en 0xD70D
	ret			;d606
error_disco:		; el error de disco: C = 1 (reintentar) salvo con el codigo 0 o 1 en C, que da 0
	ld a,c			;d607   ; el codigo del error
	and 0feh		;d608   ; sin el bit 0
	ld c,001h		;d60a   ; 1: reintentar...
	ret nz			;d60c   ; ...con los demas
	ld c,000h		;d60d   ; si no, 0
	ret			;d60f
interrupcion:		; H.KEYI del juego: si se esta leyendo el disco (0xD702) solo el H.TIMI del disco; si no, una vez (0xD701) el sonido, y si el juego acabo su paso (0xC005) sus dos rutinas de cada cuadro (0x5892 y 0x5406 del banco 0)
	call 0013eh		;d610   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	ld a,(0d702h)		;d613   ; 0xD702: leyendo el disco
	and a			;d616
	jr nz,interrupcion_disco		;d617   ; si: solo el H.TIMI del disco
	ld hl,0d701h		;d619   ; 0xD701: ya dentro
	ld a,(hl)			;d61c
	and a			;d61d   ; si: fuera
	jr nz,L_D63F		;d61e
	inc (hl)			;d620   ; marca: dentro
	call sonido		;d621   ; el sonido (motor SCC en la RAM)
	xor a			;d624   ; fuera
	ld (0d701h),a		;d625
	inc a			;d628   ; 0xD708 = 1: paso una interrupcion (lo espera la carga de fase de 0x40C1)
	ld (0d708h),a		;d629
	ld hl,0c005h		;d62c   ; 0xC005: la marca del juego
	bit 0,(hl)		;d62f   ; su paso anterior...
	jr nz,L_D63F		;d631   ; ...aun no acabo
	inc (hl)			;d633   ; marca del juego
	ei			;d634   ; interrupciones abiertas
	call 05892h		;d635   ; el juego: 0x5892
	call 05406h		;d638   ; el juego: 0x5406
	xor a			;d63b   ; la marca a cero
	ld (0c005h),a		;d63c
L_D63F:
	call 0013eh		;d63f   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	ei			;d642   ; interrupciones abiertas
	ret			;d643
interrupcion_disco:		; leyendo el disco: el H.TIMI del disco y fuera
	call 0d703h		;d644   ; el H.TIMI del disco (0xD703)
	jr L_D63F		;d647
sonido:		; la RAM en las paginas 2 y 1, un cuadro del motor SCC (0x4003); el cartucho en la pagina 2 (sus registros SCC a la vista) y la salida al SCC (0x4000 del motor, aun en la RAM); el cartucho en la pagina 1 y los bancos que tenia el juego (0xD1F2, 0xD1F3)
	di			;d649   ; sin interrupciones
	ld a,(0f343h)		;d64a   ; RAMAD2...
	ld h,080h		;d64d   ; ...en 0x8000
	call 00024h		;d64f   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f342h)		;d652   ; RAMAD1...
	ld h,040h		;d655   ; ...en 0x4000
	call 00024h		;d657   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 04003h		;d65a   ; el motor SCC, un cuadro
	ld a,(0d700h)		;d65d   ; el cartucho...
	ld h,080h		;d660   ; ...en la pagina 2
	call 00024h		;d662   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 04000h		;d665   ; la salida al SCC (el motor, en la pagina 1)
	ld a,(0d700h)		;d668   ; el cartucho...
	ld h,040h		;d66b   ; ...en la pagina 1
	call 00024h		;d66d   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d1f3h)		;d670   ; el banco que el juego tenia en 0xA000 (0xD1F3)...
	ld (0b000h),a		;d673   ; ...otra vez
	ld a,(0d1f2h)		;d676   ; y el de 0x8000 (0xD1F2)
	ld (09000h),a		;d679
	ret			;d67c
calslt_marcado:		; CALSLT con 0xD701 = 1 mientras dura: la interrupcion no toca el sonido (lo usa el juego para llamar al motor de la RAM)
	push af			;d67d
	ld a,001h		;d67e   ; 0xD701 = 1
	ld (0d701h),a		;d680
	pop af			;d683
	call 0001ch		;d684   ; BIOS CALSLT - Executes inter-slot call | CALSLT (IY, IX)
	xor a			;d687   ; 0xD701 = 0
	ld (0d701h),a		;d688
	ret			;d68b

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final del sector (la copia sigue en 0xD700 con
;   lo que haya: 0xD700 es la ranura del cartucho que dejo el cargador, y
;   0xD703 el H.TIMI del disco)
;   0xd68c..0xd700  (116 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d68c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d69c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d6ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d6bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d6cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d6dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d6ec  ................
	defb 000h,000h,000h,000h	; d6fc
