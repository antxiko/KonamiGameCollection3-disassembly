; ==========================================================================
; Konami Game Collection - vol3 - cargador (se ejecuta en 0xC100)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c100


; ======================================================================
; CODIGO 0xc100..0xc1cd  (205 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El cargador (sectores 1-8 en 0xC100): menu, proteccion y carga de los juegos  =====
; ----------------------------------------------------------------------
cargador:		; lo salta el arranque: prepara la RAM y el VDP, busca el cartucho de sonido, mira la proteccion y deja el menu andando por el gancho de interrupcion
	di			;c100
	im 1		;c101
	ld sp,0d7f0h		;c103   ; pila bajo 0xD7F0
	ld hl,0fd9fh		;c106   ; copia los 5 bytes de H.TIMI (0xFD9F) a 0xD7F0: el gancho del disco, para llamarlo luego
	ld de,0d7f0h		;c109   ; a 0xD7F0
	ld bc,00005h		;c10c   ; 5 bytes (un salto y un ret)
	ldir		;c10f   ; copia
	ld a,0c9h		;c111   ; 0xC9 = ret
	ld (0fd9ah),a		;c113   ; H.KEYI (0xFD9A) sin nada
	ld (0fd9fh),a		;c116   ; H.TIMI (0xFD9F) sin nada
	ld hl,0d300h		;c119
	ld de,0d301h		;c11c   ; de uno al siguiente
	ld bc,003ffh		;c11f   ; 0x400 bytes
	ld (hl),000h		;c122   ; el primero a cero
	ldir		;c124   ; y se arrastra
	ld hl,0d000h		;c126
	ld de,0d001h		;c129
	ld bc,002ffh		;c12c
	ld (hl),000h		;c12f   ; el primero a cero
	ldir		;c131   ; y se arrastra
	ld hl,0d553h		;c133   ; DISKVE (0xF323) apunta a 0xD553...
	ld (0f323h),hl		;c136
	ld hl,error_disco		;c139   ; ...y 0xD553 a error_disco: si una lectura falla, se reintenta
	ld (0d553h),hl		;c13c   ; la direccion de la rutina, en 0xD553
	call inicio_vdp_psg		;c13f   ; VDP y PSG iniciales
	call busca_scc		;c142
	ld a,(0f342h)		;c145
	ld h,040h		;c148   ; pagina 1
	call 00024h		;c14a   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c14d
	ld h,080h		;c150   ; pagina 2
	call 00024h		;c152   ; BIOS ENASLT - Switches to specified slot and page definitively
	call proteccion		;c155   ; la proteccion (proteccion): en este disco no lee nada, ver lee_proteccion
	di			;c158   ; sin interrupciones
	call llama_timi_256		;c159   ; 256 llamadas al H.TIMI del disco
	ld a,0c3h		;c15c   ; H.KEYI = jp interrupcion: el menu va por interrupciones
	ld (0fd9ah),a		;c15e   ; H.KEYI = 0xC3 (jp)...
	ld hl,interrupcion		;c161   ; ...interrupcion
	ld (0fd9bh),hl		;c164   ; la direccion del salto
	xor a			;c167   ; 0xD550 a cero (aqui nadie la mira: es la marca de la proteccion del Vol. 2)
	ld (0d550h),a		;c168
	call 0013eh		;c16b   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP (borra la interrupcion pendiente)
	ei			;c16e   ; y las interrupciones abiertas
espera:		; el cargador se queda aqui: todo lo demas lo hace la interrupcion
	jr espera		;c16f   ; para siempre
interrupcion:		; H.KEYI, una vez por cuadro: el sonido y, si no se esta ya dentro, las teclas y el paso del menu
	call 0013eh		;c171   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	di			;c174   ; sin interrupciones mientras se mira
	ld hl,0d506h		;c175   ; 0xD506: 1 mientras se atiende una interrupcion
	ld a,(hl)			;c178   ; la de antes
	and a			;c179   ; cero: no habia otra
	ld (hl),001h		;c17a   ; marca: dentro
	jp nz,sal_interrupcion		;c17c   ; si ya habia una a medias, se sale
	call motor_sonido		;c17f   ; el motor de sonido del menu
	xor a			;c182   ; fuera
	ld (0d506h),a		;c183   ; 0xD506 = 0
	di			;c186   ; sin interrupciones
	ld hl,0d505h		;c187   ; 0xD505: 1 mientras corre el paso del menu
	ld a,(hl)			;c18a   ; el de antes
	and a			;c18b   ; cero: no habia otro paso a medias
	jr nz,sal_interrupcion		;c18c   ; el paso anterior aun no acabo: solo sonido
	inc (hl)			;c18e   ; marca: dentro
	ei			;c18f   ; se deja entrar la siguiente interrupcion (para el sonido)
	call lee_controles		;c190   ; lee mando y teclado
	call paso_menu		;c193   ; un paso de la maquina de estados del menu
	xor a			;c196   ; fuera
	ld (0d505h),a		;c197   ; 0xD505 = 0
sal_interrupcion:		; lee el estado del VDP y vuelve con las interrupciones abiertas
	call 0013eh		;c19a   ; BIOS RDVDP - Reads VDP status register
	ei			;c19d   ; interrupciones abiertas
	ret			;c19e   ; vuelta
suma_hl:		; HL += A
	add a,l			;c19f
	ld l,a			;c1a0   ; a L
	ret nc			;c1a1   ; sin acarreo, ya esta
	inc h			;c1a2   ; con acarreo, H + 1
	ret			;c1a3
suma_de:		; DE += A
	add a,e			;c1a4
	ld e,a			;c1a5   ; a E
	ret nc			;c1a6   ; sin acarreo, ya esta
	inc d			;c1a7   ; con acarreo, D + 1
	ret			;c1a8
salta_tabla:		; salta a la entrada A de la tabla de direcciones que va justo detras del call
	pop hl			;c1a9   ; HL = la tabla (la vuelta del call)
	add a,a			;c1aa   ; 2 bytes por entrada
	call suma_hl		;c1ab   ; HL = tabla + 2A
	ld a,(hl)			;c1ae   ; la palabra: el byte bajo...
	inc hl			;c1af
	ld h,(hl)			;c1b0   ; ...y el alto
	ld l,a			;c1b1   ; HL = el destino
	jp (hl)			;c1b2   ; a la entrada A
llama_timi_256:		; 256 llamadas seguidas al H.TIMI del disco copiado en 0xD7F0 (probablemente para que el Disk BASIC cuente su tiempo y pare el motor)
	ld b,000h		;c1b3   ; B = 0: 256 vueltas
L_C1B5:
	push bc			;c1b5   ; guarda la cuenta
	call 0d7f0h		;c1b6   ; el H.TIMI del disco
	pop bc			;c1b9
	dec b			;c1ba   ; una menos
	jr nz,L_C1B5		;c1bb   ; hasta 256
	ret			;c1bd
error_disco:		; DISKVE (por 0xD553): C = 1, reintentar la lectura
	ld c,001h		;c1be   ; C = 1: reintentar
	ret			;c1c0

; ----------------------------------------------------------------------
; -----  El menu: maquina de estados (0xD500 estado, 0xD501 subestado)  -----
; ----------------------------------------------------------------------
paso_menu:		; un paso del menu por cuadro: cuenta el cuadro y salta por el estado
	ld hl,0d503h		;c1c1   ; 0xD503: cuadros desde que empezo
	inc (hl)			;c1c4   ; un cuadro mas
	ld bc,(0d500h)		;c1c5   ; C = estado, B = subestado
	ld a,c			;c1c9   ; A = el estado
	call salta_tabla		;c1ca   ; por el estado: 0 portada, 1 "push space key", 2 prepara el menu, 3 el menu

; ----------------------------------------------------------------------
; DATOS tabla_estados: Tabla de saltos de la despachadora 0xC1A9 tras el call
;   de 0xC1CA: 4 punteros a rutinas (0xC1D5, 0xC219, 0xC224, 0xC238)
;   0xc1cd..0xc1d5  (8 bytes)
DATA_tabla_estados:
	defb 0d5h,0c1h,019h,0c2h,024h,0c2h,038h,0c2h	; c1cd  ....$.8.

; ======================================================================
; CODIGO 0xc1d5..0xc1d9  (4 bytes)
; ======================================================================


portada:		; estado 0: la portada, por el subestado (0xD501)
	ld a,b			;c1d5   ; el subestado
	call salta_tabla		;c1d6   ; 0 pinta, 1 descubre el logotipo, 2 espera

; ----------------------------------------------------------------------
; DATOS tabla_portada: Tabla de saltos de la despachadora 0xC1A9 tras el call
;   de 0xC1D6: 3 punteros a rutinas (0xC1DF, 0xC1EA, 0xC1FD)
;   0xc1d9..0xc1df  (6 bytes)
DATA_tabla_portada:
	defb 0dfh,0c1h,0eah,0c1h,0fdh,0c1h	; c1d9

; ======================================================================
; CODIGO 0xc1df..0xc20f  (48 bytes)
; ======================================================================


portada_pinta:		; subestado 0: VDP, pantalla en blanco y el logotipo sin colores
	call pon_vdp		;c1df   ; los registros del VDP
	call borra_pantalla		;c1e2   ; borra sprites y tabla de nombres
	call pinta_logotipo		;c1e5   ; pinta_logotipo
	jr $+44		;c1e8   ; subestado + 1 (subestado_mas)
portada_descubre:		; subestado 1: cada dos cuadros, una linea mas de color del logotipo; con espacio o disparo se salta al final
	ld a,(0d508h)		;c1ea   ; bits 4-5: espacio o disparo, recien pulsado
	and 030h		;c1ed   ; 0x30: bits 4 y 5
	jr nz,portada_acaba		;c1ef   ; pulsado: se acaba la portada
	ld a,(0d503h)		;c1f1   ; solo los cuadros impares
	rra			;c1f4   ; el bit 0 al acarreo
	ret nc			;c1f5   ; cuadro par: nada
	call descubre_linea		;c1f6   ; una linea mas de color
	ret nz			;c1f9   ; aun faltan lineas
	xor a			;c1fa   ; el logotipo esta entero: espera 256 cuadros
	jr $+22		;c1fb   ; 256 cuadros en 0xD504 y subestado + 1 (subestado_mas_cuenta)
portada_espera:		; subestado 2: espera 0xD504 cuadros o espacio o disparo
	ld a,(0d508h)		;c1fd
	and 030h		;c200   ; bits 4 y 5
	jr nz,portada_acaba		;c202   ; pulsado: se acaba
	ld hl,0d504h		;c204   ; la cuenta
	dec (hl)			;c207   ; una menos
	ret nz			;c208   ; aun no
portada_acaba:		; la pantalla del titulo (pinta_titulo, 0xA000, del modulo de graficos, que pinta tambien la fuente) y al estado 1
	call 0a000h		;c209
	jp estado_mas		;c20c

; ----------------------------------------------------------------------
; DATOS suelto: ld a,0x20: dos bytes de codigo a los que no salta nada
;   (portada_descubre salta detras, a subestado_mas_cuenta, con A = 0)
;   0xc20f..0xc211  (2 bytes)
DATA_suelto:
	defb 03eh,020h	; c20f

; ======================================================================
; CODIGO 0xc211..0xc249  (56 bytes)
; ======================================================================


subestado_mas_cuenta:		; 0xD504 = A y subestado + 1
	ld (0d504h),a		;c211
subestado_mas:		; subestado + 1
	ld hl,0d501h		;c214
	inc (hl)			;c217
	ret			;c218
espera_espacio:		; estado 1: el "PUSH SPACE KEY" parpadea y, con el espacio o el disparo (bits 4 y 5 de 0xD508), al estado 2
	call parpadea_pulsa		;c219   ; el texto, encendido o apagado
mira_espacio:		; espacio o disparo: al estado 2
	ld a,(0d508h)		;c21c   ; espacio o disparo
	and 030h		;c21f   ; bits 4 y 5
	ret z			;c221   ; nada pulsado
	jr estado_mas		;c222   ; al estado 2
prepara_menu:		; estado 2: borra, pinta la lista de juegos y el cursor
	call borra_pantalla		;c224   ; borra sprites y nombres
	call pinta_menu		;c227   ; pinta el menu
	ld a,020h		;c22a   ; 32 cuadros
	ld (0d504h),a		;c22c   ; 0xD504
estado_mas:		; al estado siguiente, subestado 0
	ld hl,0d500h		;c22f
	inc (hl)			;c232   ; estado + 1
	xor a			;c233
	ld (0d501h),a		;c234   ; subestado 0
	ret			;c237
menu:		; estado 3: el menu, por su paso (0xD541)
	jp menu_por_paso		;c238
parpadea_pulsa:		; "PUSH SPACE KEY" (0xC249) a la vista los 32 cuadros con el bit 5 de 0xD503 a cero y borrado los otros 32
	ld de,0c249h		;c23b   ; el texto
	ld a,(0d503h)		;c23e   ; la cuenta de cuadros
	and 020h		;c241   ; bit 5: 32 cuadros de cada 64
	jp z,texto		;c243   ; a cero: se escribe
borra_pulsa:		; si no, se borra
	jp borra_texto		;c246   ; se borra

; ----------------------------------------------------------------------
; DATOS texto_pulsa: "PUSH SPACE KEY" en 0x3A48 (fila 18, columna 8) para
;   texto(): cada letra es su ASCII menos 0x20 (la fuente va desde el caracter
;   0x10); 0xFF de fin
;   0xc249..0xc25a  (17 bytes)
DATA_texto_pulsa:
	defb 048h,03ah,030h,035h,033h,028h,000h,033h,030h,021h,023h,025h,000h,02bh,025h,039h	; c249  H:053(.30!#%.+%9
	defb 0ffh	; c259

; ======================================================================
; CODIGO 0xc25a..0xc290  (54 bytes)
; ======================================================================


esconde_sprites:		; los 128 bytes de atributos de sprite (0x3B00) a 0xC3: los 32 fuera de la pantalla
	ld hl,03b00h		;c25a   ; la tabla de atributos de sprite
	ld bc,00080h		;c25d   ; 128 bytes (32 sprites x 4)
	ld a,0c3h		;c260   ; Y = 0xC3: por debajo de la pantalla
	call 00056h		;c262   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	xor a			;c265   ; A = 0
	ret			;c266
lee_tabla:		; HL = la palabra A de la tabla HL
	add a,a			;c267   ; 2 bytes por entrada
	add a,l			;c268   ; + L
	ld l,a			;c269
	jr nc,L_C26D		;c26a   ; sin acarreo
	inc h			;c26c   ; con acarreo, H + 1
L_C26D:
	ld a,(hl)			;c26d   ; la palabra: el byte bajo...
	inc hl			;c26e
	ld h,(hl)			;c26f   ; ...y el alto
	ld l,a			;c270
	ret			;c271
lee_byte:		; A = el byte A de la tabla HL
	call suma_hl		;c272   ; HL + A
	ld a,(hl)			;c275   ; A = el byte
	ret			;c276
borra_pantalla:		; sprites fuera y la tabla de nombres (0x3800, 0x300 bytes) a cero
	call esconde_sprites		;c277
	ld hl,03800h		;c27a   ; la tabla de nombres
	ld bc,00300h		;c27d   ; 0x300 bytes (32 x 24)
	xor a			;c280   ; a cero
	jp 00056h		;c281   ; BIOS FILVRM - Fills VRAM with value | FILVRM y vuelve
setwrt_puerto:		; SETWRT en HL y el puerto de escritura del VDP (el byte 7 de la BIOS) en C', guardando A
	ex af,af'			;c284   ; guarda A
	call 00053h		;c285   ; BIOS SETWRT - Enables VDP to write | la VRAM a escribir desde HL
	exx			;c288   ; los registros de recambio
	ld a,(00007h)		;c289   ; el puerto de escritura del VDP, en la BIOS (0x0007)
	ld c,a			;c28c   ; en C'
	exx			;c28d
	ex af,af'			;c28e   ; A otra vez
	ret			;c28f

; ----------------------------------------------------------------------
; DATOS rutinas_vram_sueltas: las tres rutinas de VRAM del Vol. 2 (0xC451) y
;   del Vol. 1 (0xC25A): SETRD y puerto de lectura; LDIRVM con DE y HL
;   cambiados; ese LDIRVM en los tres tercios. Nada las llama ni las apunta
;   0xc290..0xc2b1  (33 bytes)
DATA_rutinas_vram_sueltas:
	defb 0cdh,050h,000h,0d9h,03ah,006h,000h,04fh,0d9h,0c9h,0ebh,0c3h,05ch,000h,0d9h,006h	; c290  .P..:..O....\...
	defb 003h,0d9h,0c5h,0d5h,0cdh,09ah,0c2h,011h,000h,008h,019h,0d1h,0c1h,0d9h,010h,0f1h	; c2a0  ................
	defb 0c9h	; c2b0

; ======================================================================
; CODIGO 0xc2b1..0xc318  (103 bytes)
; ======================================================================


filvrm_tercios:		; FILVRM de BC bytes con A en HL y en los dos tercios siguientes (+0x800 y +0x1000)
	ld d,003h		;c2b1   ; tres tercios
L_C2B3:
	push bc			;c2b3
	push de			;c2b4
	call 00056h		;c2b5   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld de,00800h		;c2b8   ; el tercio siguiente: + 0x800
	add hl,de			;c2bb
	pop de			;c2bc
	pop bc			;c2bd
	dec d			;c2be   ; uno menos
	jr nz,L_C2B3		;c2bf
	ret			;c2c1
rle_tercios:		; rle_vram de DE en HL y en los dos tercios siguientes
	ld b,003h		;c2c2   ; tres tercios
L_C2C4:
	push bc			;c2c4
	push de			;c2c5
	call rle_vram		;c2c6   ; descomprime DE en HL
	ld de,00800h		;c2c9   ; el tercio siguiente: + 0x800
	add hl,de			;c2cc
	pop de			;c2cd   ; DE otra vez al principio de los datos
	pop bc			;c2ce
	djnz L_C2C4		;c2cf   ; uno menos
	ret			;c2d1
texto:		; escribe en VRAM la lista de textos DE (palabra = direccion, bytes, 0xFE otra direccion, 0xFF fin)
	ld c,0ffh		;c2d2   ; C = 0xFF: el texto se ve
texto_dir:		; la direccion VRAM de la palabra DE
	ex de,hl			;c2d4
	ld e,(hl)			;c2d5   ; la direccion VRAM (palabra en DE)
	inc hl			;c2d6
	ld d,(hl)			;c2d7
	ex de,hl			;c2d8
	inc de			;c2d9   ; DE = el primer byte del texto
texto_byte:		; cada byte AND C a la VRAM (C = 0xFF se ve, C = 0 se borra)
	ld a,(de)			;c2da   ; el byte
	inc de			;c2db
	ld b,a			;c2dc
	inc b			;c2dd
	ret z			;c2de
	inc b			;c2df
	jr z,texto_dir		;c2e0
	and c			;c2e2   ; AND C: el byte o cero
	call 0004dh		;c2e3   ; BIOS WRTVRM - Writes data in VRAM | a la VRAM
	inc hl			;c2e6   ; la posicion siguiente
	jr texto_byte		;c2e7
borra_texto:		; la lista de textos DE, escrita a cero
	ld c,000h		;c2e9   ; C = 0: el texto se borra
	jr texto_dir		;c2eb
rle_vram_dir:		; rle_vram con la direccion VRAM delante, en la palabra DE
	ex de,hl			;c2ed
	ld e,(hl)			;c2ee   ; la direccion VRAM, palabra en DE
	inc hl			;c2ef
	ld d,(hl)			;c2f0
	ex de,hl			;c2f1
	inc de			;c2f2   ; DE = el primer byte comprimido
rle_vram:		; descomprime DE a la VRAM (HL): n = 1-0x7F repite el byte siguiente n veces; 0x81-0xFF copia n - 0x80 bytes; 0x80 cambia de direccion (palabra detras); 0 fin
	call setwrt_puerto		;c2f3   ; SETWRT en HL; C' el puerto
L_C2F6:
	ld a,(de)			;c2f6   ; 0: fin
	and a			;c2f7
	ret z			;c2f8   ; 0: fin
	inc de			;c2f9
	ld b,a			;c2fa   ; B = el byte entero
	and 07fh		;c2fb   ; bit 7 a cero: repeticion
	cp b			;c2fd   ; igual que antes: bit 7 a cero
	jr z,rle_repite		;c2fe
	and a			;c300
	jr z,rle_vram_dir		;c301
	ld b,a			;c303
rle_copia:		; n bytes tal cual
	ld a,(de)			;c304   ; el byte siguiente
	inc de			;c305
	exx			;c306
	out (c),a		;c307   ; a la VRAM (C' = el puerto)
	exx			;c309
	djnz rle_copia		;c30a   ; n veces
	jr L_C2F6		;c30c   ; al byte de control siguiente
rle_repite:		; el byte siguiente, n veces
	ld a,(de)			;c30e   ; el byte a repetir
	inc de			;c30f
L_C310:
	exx			;c310
	out (c),a		;c311   ; a la VRAM
	exx			;c313
	djnz L_C310		;c314   ; n veces
	jr L_C2F6		;c316   ; al byte de control siguiente

; ----------------------------------------------------------------------
; DATOS espejo_suelto: las dos rutinas que copian patrones dandoles la vuelta
;   (bit 0 por bit 7), las del Vol. 1 (0xC2E2) con sus direcciones
;   recolocadas: nada las llama ni las apunta
;   0xc318..0xc34b  (51 bytes)
DATA_espejo_suelto:
	defb 0cdh,024h,0c3h,03eh,020h,0cdh,0a4h,0c1h,00dh,020h,0f5h,0c9h,0d5h,006h,010h,0cdh	; c318  .$.> .... ......
	defb 04ah,000h,0cdh,040h,0c3h,0ebh,0cdh,04dh,000h,0ebh,01ch,023h,010h,0f1h,07bh,0d6h	; c328  J..@...M...#..{.
	defb 020h,05fh,0cbh,063h,028h,0e7h,0d1h,0c9h,0c5h,04fh,006h,008h,0cbh,019h,017h,010h	; c338   _.c(....O......
	defb 0fbh,0c1h,0c9h	; c348

; ======================================================================
; CODIGO 0xc34b..0xc386  (59 bytes)
; ======================================================================


inicio_vdp_psg:		; mezclador del PSG (0xB8), sonido 0xD5 (callar), VRAM a cero y los registros del VDP
	ld a,0b8h		;c34b   ; registro 7 del PSG = 0xB8: tonos de los canales A, B y C, sin ruido
	call pon_mezclador		;c34d
	ld a,0d5h		;c350   ; sonido 0xD5: todo callado
	call suena		;c352
	ld hl,00000h		;c355   ; los 16 KB de VRAM a cero
	ld bc,04000h		;c358   ; 16 KB
	xor a			;c35b   ; a cero
	call 00056h		;c35c   ; BIOS FILVRM - Fills VRAM with value | FILVRM
pon_vdp:		; los registros 0-7 del VDP desde 0xC386
	ld hl,0c386h		;c35f   ; los valores de los registros
	ld d,008h		;c362   ; 8 registros
	ld c,000h		;c364   ; desde el 0
L_C366:
	ld b,(hl)			;c366   ; B = el valor
	call 00047h		;c367   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP: registro C = B
	inc hl			;c36a
	inc c			;c36b   ; registro siguiente
	dec d			;c36c   ; uno menos
	jr nz,L_C366		;c36d
	ld a,(0002dh)		;c36f   ; la version del MSX (byte 0x2D de la BIOS): 0, MSX1
	and a			;c372   ; en un MSX1, ya esta
	ret z			;c373
	ld a,(00007h)		;c374   ; en un MSX2: el puerto de registros del VDP (el de escritura + 1)
	inc a			;c377   ; + 1
	ld c,a			;c378
	di			;c379   ; sin interrupciones
	ld a,(0ffe7h)		;c37a   ; RG8SAV (0xFFE7): lo que la BIOS dejo en el registro 8...
	res 5,a		;c37d   ; ...sin el bit 5 (TP): el color 0 transparente, como en un MSX1
	out (c),a		;c37f   ; el valor...
	ld a,088h		;c381   ; ...al registro 8 (0x80 + 8)
	out (c),a		;c383   ; escrito
	ret			;c385   ; (sin guardarlo en RG8SAV)

; ----------------------------------------------------------------------
; DATOS registros_vdp: 0x02 0xE2 0x0E 0x7F 0x07 0x76 0x03 (0xEF: el 7 lo pone
;   pon_borde): SCREEN 2, sprites 16x16; nombres en 0x3800, colores en 0x0000,
;   patrones en 0x2000, atributos de sprite en 0x3B00, patrones de sprite en
;   0x1800
;   0xc386..0xc38e  (8 bytes)
DATA_registros_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0efh	; c386  .....v..

; ======================================================================
; CODIGO 0xc38e..0xc73c  (942 bytes)
; ======================================================================


pon_borde:		; registro 7 del VDP = B
	ld c,007h		;c38e   ; registro 7: color del borde y del texto
	jp 00047h		;c390   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
lee_controles:		; mando y teclado a 0xD509/0xD508; las teclas de funcion a 0xD511/0xD510
	call lee_mando		;c393   ; A = mando y teclado
	call guarda_controles		;c396   ; a 0xD509/0xD508
	call lee_funciones		;c399   ; A = las teclas de funcion
	ld hl,0d511h		;c39c
	jr guarda_pulsado		;c39f
guarda_controles:		; 0xD509 = A; 0xD508 = lo que esta en A y no estaba antes
	ld hl,0d509h		;c3a1
guarda_pulsado:		; (HL) = A, (HL-1) = lo recien pulsado
	ld c,(hl)			;c3a4   ; C = lo de antes
	ld (hl),a			;c3a5   ; lo de ahora
	xor c			;c3a6   ; lo que cambio...
	and (hl)			;c3a7   ; ...y esta pulsado ahora
	dec hl			;c3a8
	ld (hl),a			;c3a9   ; a la casilla de antes (HL - 1)
	ret			;c3aa
lee_mando:		; A = mando 1 (RDPSG 14) OR teclado (filas 4 y 8): bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 espacio o disparo A, 5 disparo B o la M
	ld e,08fh		;c3ab   ; registro 15 del PSG = 0x8F: lee el puerto del mando 1
	ld a,00fh		;c3ad   ; registro 15
	call 00093h		;c3af   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,00eh		;c3b2   ; registro 14: el mando, bits a 0 los pulsados
	di			;c3b4   ; sin interrupciones mientras se lee
	call 00096h		;c3b5   ; BIOS RDPSG - Reads value from PSG-register | RDPSG: el mando
	ei			;c3b8
	cpl			;c3b9   ; a 1 los pulsados, 6 bits
	and 03fh		;c3ba
	push af			;c3bc   ; guarda el mando
	ld a,004h		;c3bd   ; fila 4 del teclado
	call 00141h		;c3bf   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cpl			;c3c2   ; a 1 las pulsadas
	rlca			;c3c3   ; el bit 2 (M) al bit 5
	rlca			;c3c4
	rlca			;c3c5
	and 020h		;c3c6   ; solo ese bit
	ld e,a			;c3c8
	ld a,008h		;c3c9   ; fila 8: cursores y espacio
	call 00141h		;c3cb   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cpl			;c3ce   ; a 1 las pulsadas
	rrca			;c3cf   ; dos a la derecha: espacio al bit 6, izquierda al 2, arriba al 3, abajo al 4, derecha al 5
	rrca			;c3d0
	ld b,a			;c3d1
	and 004h		;c3d2   ; la izquierda, bit 2
	or e			;c3d4   ; con la M
	ld c,a			;c3d5
	ld a,b			;c3d6
	rrca			;c3d7   ; dos mas: arriba al 1, abajo al 2, derecha al 3, espacio al 4
	rrca			;c3d8
	ld b,a			;c3d9
	and 018h		;c3da   ; derecha (bit 3) y espacio (bit 4)
	or c			;c3dc
	ld c,a			;c3dd
	ld a,b			;c3de
	rrca			;c3df   ; uno mas: arriba al bit 0, abajo al 1
	and 003h		;c3e0   ; arriba y abajo
	or c			;c3e2
	pop bc			;c3e3   ; B = el mando
	or b			;c3e4   ; mando OR teclado
	ret			;c3e5
lee_funciones:		; A = teclas de las filas 6 y 7 (F1-F5 y las de al lado), a 1 las pulsadas
	ld a,006h		;c3e6   ; fila 6
	call 00141h		;c3e8   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cpl			;c3eb   ; a 1 las pulsadas
	and 0e0h		;c3ec   ; los bits 5-7 (F1, F2, F3)
	ld e,a			;c3ee
	ld a,007h		;c3ef   ; fila 7
	call 00141h		;c3f1   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cpl			;c3f4   ; a 1 las pulsadas
	and 003h		;c3f5   ; bits 0-1 (F4, F5)
	or e			;c3f7   ; juntas
	rlca			;c3f8   ; a los bits 0-4
	rlca			;c3f9
	rlca			;c3fa
	and 01fh		;c3fb
	ret			;c3fd

; ----------------------------------------------------------------------
; -----  El cartucho de sonido con RAM  -----
; ----------------------------------------------------------------------
busca_scc:		; recorre las 4 ranuras (y sus 4 subranuras si estan expandidas) buscando un cartucho de sonido con RAM; deja la ranura en 0xD514, o 0xFF
	ld bc,00400h		;c3fe   ; 4 ranuras (B), desde la 0 (C)
	ld hl,0fcc1h		;c401   ; EXPTBL: bit 7, ranura expandida
L_C404:
	push bc			;c404   ; guarda cuenta y puntero
	push hl			;c405
	ld a,(hl)			;c406   ; EXPTBL de la ranura C
	bit 7,a		;c407
	jr nz,L_C411		;c409   ; expandida: las 4 subranuras
	ld a,c			;c40b   ; sin expandir: la ranura C
	call prueba_ranura		;c40c   ; la prueba
	jr L_C414		;c40f
L_C411:
	call prueba_subranuras		;c411
L_C414:
	pop hl			;c414
	pop bc			;c415
	ret c			;c416   ; encontrado (acarreo)
	inc hl			;c417   ; la entrada de EXPTBL siguiente
	inc c			;c418   ; la ranura siguiente
	djnz L_C404		;c419   ; las 4
	ld a,0ffh		;c41b   ; en ninguna: 0xFF
	ld (0d514h),a		;c41d   ; 0xD514 = 0xFF: no hay cartucho
	ret			;c420
prueba_subranuras:		; las 4 subranuras de la ranura C
	and 080h		;c421   ; el bit 7 (expandida)...
	or c			;c423   ; ...y la ranura: subranura 0
	ld b,004h		;c424   ; 4 subranuras
L_C426:
	push bc			;c426
	call prueba_ranura		;c427   ; la prueba
	pop bc			;c42a
	ret c			;c42b   ; encontrado
	add a,004h		;c42c   ; la subranura siguiente (bits 2-3)
	djnz L_C426		;c42e
	ret			;c430
prueba_ranura:		; prueba la ranura A; vuelve con acarreo si tiene el cartucho, y la pagina 2 otra vez con la RAM
	ld (0d514h),a		;c431   ; la ranura que se prueba
	call prueba_ram		;c434   ; la prueba (acarreo: si)
	push af			;c437   ; guarda el acarreo
	ld a,(0f342h)		;c438   ; la RAM otra vez en la pagina 2 (0xF342)
	ld h,080h		;c43b   ; pagina 2
	call 00024h		;c43d   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	pop af			;c440
	jr nc,L_C448		;c441   ; sin acarreo: no esta
	ld a,(0d514h)		;c443   ; A = la ranura...
	scf			;c446   ; ...y acarreo: encontrado
	ret			;c447
L_C448:
	ld a,(0d514h)		;c448   ; A = la ranura...
	and a			;c44b   ; ...sin acarreo
	ret			;c44c
prueba_ram:		; la ranura A en la pagina 2, escribe sus 8 bancos y los relee
	ld h,080h		;c44d   ; pagina 2
	call 00024h		;c44f   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: la ranura A en 0x8000
	call L_C484		;c452   ; escribe los 8 bancos
	call L_C459		;c455   ; y los relee
	ret			;c458
L_C459:
	ld a,020h		;c459   ; 0x20
	ld (0bffeh),a		;c45b   ; en 0xBFFE
	ld c,000h		;c45e   ; banco 0
	ld b,008h		;c460   ; 8 bancos
L_C462:
	ld a,c			;c462   ; el banco C...
	ld (09000h),a		;c463
	call L_C46F		;c466   ; tiene su numero?
	ret nc			;c469   ; no: sin acarreo
	inc c			;c46a   ; el siguiente
	djnz L_C462		;c46b
	scf			;c46d   ; los 8: acarreo
	ret			;c46e
L_C46F:
	ld hl,(09000h)		;c46f   ; las dos primeras palabras
	call mira_palabra		;c472   ; la primera
	ret nc			;c475   ; no
	ld hl,(09002h)		;c476   ; la segunda
mira_palabra:		; L = H = C: acarreo
	ld a,l			;c479   ; el byte bajo...
	cp h			;c47a   ; ...igual que el alto
	jr nz,L_C482		;c47b
	cp c			;c47d   ; y que el banco
	jr nz,L_C482		;c47e
	scf			;c480   ; si: acarreo
	ret			;c481
L_C482:
	and a			;c482   ; no: sin acarreo
	ret			;c483
L_C484:
	ld c,000h		;c484   ; banco 0
	ld b,008h		;c486   ; 8 bancos
L_C488:
	push bc			;c488
	call elige_banco		;c489   ; el banco C en 0x8000, escribible
	ld l,c			;c48c   ; HL = el banco, dos veces
	ld h,c			;c48d
	ld (09000h),hl		;c48e
	ld (09002h),hl		;c491
	pop bc			;c494
	inc c			;c495   ; el siguiente
	djnz L_C488		;c496
	ld a,020h		;c498   ; al acabar, 0xBFFE = 0x20
	ld (0bffeh),a		;c49a
	ret			;c49d
elige_banco:		; 0xBFFE = 0x20, 0x9000 = banco C, 0xBFFE = 0x3F
	ld a,020h		;c49e
	ld (0bffeh),a		;c4a0   ; en 0xBFFE
	ld a,c			;c4a3
	ld (09000h),a		;c4a4
	ld a,03fh		;c4a7
	ld (0bffeh),a		;c4a9   ; en 0xBFFE
	ret			;c4ac
carga_j4:		; Nemesis: con el cartucho de sonido con RAM, lee su gancho (sector 0x204) y salta a el, que carga el Nemesis del cartucho; sin el, el Nemesis del disco (sectores 0x300-0x32B en 0x4000-0x97FF)
	ld a,(0d514h)		;c4ad   ; la ranura del cartucho de sonido
	cp 0ffh		;c4b0   ; 0xFF: no hay
	jr z,nemesis_disco		;c4b2   ; sin el: el Nemesis del disco
	push af			;c4b4   ; guarda la ranura
	ld de,00204h		;c4b5   ; el gancho, sector 0x204
	call lee_gancho		;c4b8   ; a 0xC800
	pop af			;c4bb   ; la ranura...
	ld (0d700h),a		;c4bc   ; ...en 0xD700, para el gancho de Nemesis
	call llama_timi_200		;c4bf   ; las 256 llamadas al H.TIMI del disco
	ld hl,0d7f0h		;c4c2   ; el H.TIMI del disco (copiado en 0xD7F0)...
	ld de,0d703h		;c4c5   ; ...a 0xD703, donde lo llama el gancho de Nemesis
	ld bc,00005h		;c4c8   ; 5 bytes
	ldir		;c4cb
	jp 0c800h		;c4cd   ; al gancho: carga el Nemesis del cartucho y lo arranca
nemesis_disco:		; sin cartucho de sonido: el Nemesis del disco, 16 KB (0x300-0x31F) a 0x4000 y 6 KB (0x320-0x32B) a 0x8000; el resto lo lee el juego, fase a fase
	ld a,(0f342h)		;c4d0   ; la RAM (la ranura de 0xF342)
	ld h,040h		;c4d3   ; en la pagina 1, 0x4000
	call 00024h		;c4d5   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,08000h		;c4d8   ; las lecturas a 0x8000
	ld c,01ah		;c4db   ; BDOS 0x1A: la direccion de transferencia
	call 0f37dh		;c4dd
	ld l,000h		;c4e0   ; L = 0 (unidad A)
	ld h,020h		;c4e2   ; H = 0x20 sectores (16 KB)
	ld de,00300h		;c4e4   ; desde el 0x300
	ld c,02fh		;c4e7   ; BDOS 0x2F: lee sectores
	call 0f37dh		;c4e9
	ld hl,08000h		;c4ec   ; de 0x8000...
	ld de,04000h		;c4ef   ; ...a 0x4000
	ld bc,04000h		;c4f2   ; 16 KB
	ldir		;c4f5
	ld l,000h		;c4f7   ; L = 0 (unidad A)
	ld h,00ch		;c4f9   ; H = 0x0C sectores (6 KB)
	ld de,00320h		;c4fb   ; desde el 0x320, a 0x8000
	ld c,02fh		;c4fe   ; BDOS 0x2F
	call 0f37dh		;c500
	ld hl,0d7f0h		;c503   ; el H.TIMI del disco (0xD7F0)...
	ld de,0d200h		;c506   ; ...a 0xD200, para el juego
	ld bc,00005h		;c509   ; 5 bytes
	ldir		;c50c
	ld hl,(00006h)		;c50e   ; el puerto de lectura del VDP (bytes 6 y 7 de la BIOS)...
	ld (0d1f6h),hl		;c511   ; ...en 0xD1F6, para el juego (que quitara la BIOS de la pagina 0)
	call llama_timi_200		;c514   ; las 256 llamadas al H.TIMI del disco
	jp 04000h		;c517   ; al juego
carga_j0:		; TwinBee: imagen SCC 0x060 (si esta el cartucho), gancho 0x200 y el juego, 32 KB (0x020-0x05F) en 0x4000-0xBFFF
	ld de,00060h		;c51a   ; la imagen SCC desde el sector 0x060
	call carga_scc		;c51d   ; si hay cartucho de sonido
	ld de,00200h		;c520   ; el gancho, sector 0x200
	call lee_gancho		;c523   ; a 0xC800
	ld a,(0f342h)		;c526   ; la RAM (la ranura de 0xF342)
	ld h,040h		;c529   ; en la pagina 1, 0x4000
	call 00024h		;c52b   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,08000h		;c52e   ; las lecturas a 0x8000
	ld c,01ah		;c531   ; BDOS 0x1A: la direccion de transferencia
	call 0f37dh		;c533
	ld l,000h		;c536   ; L = 0 (unidad A)
	ld h,020h		;c538   ; H = 0x20 sectores (16 KB)
	ld de,00020h		;c53a   ; desde el 0x020
	ld c,02fh		;c53d   ; BDOS 0x2F: lee sectores
	call 0f37dh		;c53f
	ld hl,08000h		;c542   ; de 0x8000...
	ld de,04000h		;c545   ; ...a 0x4000
	ld bc,04000h		;c548   ; 16 KB
	ldir		;c54b
	ld l,000h		;c54d   ; y los 0x20 sectores siguientes...
	ld h,020h		;c54f
	ld de,00040h		;c551   ; ...desde el 0x040, que se quedan en 0x8000-0xBFFF
	ld c,02fh		;c554   ; BDOS 0x2F
	call 0f37dh		;c556
	call llama_timi_200		;c559   ; las 256 llamadas al H.TIMI del disco
	jp 04000h		;c55c   ; al juego
carga_j3:		; Time Pilot: sin imagen SCC; el sector 0x203 (sin escribir: no hay gancho) y el juego, 16 KB (0x150-0x16F) en 0x4000
	ld de,00203h		;c55f   ; el sector 0x203: sin escribir (0xE5)
	call lee_gancho		;c562   ; a 0xC800
	ld a,(0f342h)		;c565   ; la RAM (la ranura de 0xF342)
	ld h,040h		;c568   ; en la pagina 1, 0x4000
	call 00024h		;c56a   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,08000h		;c56d   ; las lecturas a 0x8000
	ld c,01ah		;c570   ; BDOS 0x1A
	call 0f37dh		;c572
	ld l,000h		;c575   ; L = 0 (unidad A)
	ld h,020h		;c577   ; H = 0x20 sectores (16 KB)
	ld de,00150h		;c579   ; desde el 0x150
	ld c,02fh		;c57c   ; BDOS 0x2F
	call 0f37dh		;c57e
	ld hl,08000h		;c581   ; de 0x8000...
	ld de,04000h		;c584   ; ...a 0x4000
	ld bc,04000h		;c587   ; 16 KB
	ldir		;c58a
	call llama_timi_200		;c58c   ; las 256 llamadas al H.TIMI del disco
	jp 04000h		;c58f   ; al juego
carga_j1:		; Super Cobra: imagen SCC 0x0B0, gancho 0x201 y el juego, 8 KB (0x0A0-0x0AF) en 0x4000
	ld de,000b0h		;c592   ; la imagen SCC desde el sector 0x0B0
	call carga_scc		;c595   ; si hay cartucho de sonido
	ld de,00201h		;c598   ; el gancho, sector 0x201
	call lee_gancho		;c59b   ; a 0xC800
	ld a,(0f342h)		;c59e   ; la RAM (la ranura de 0xF342)
	ld h,040h		;c5a1   ; en la pagina 1, 0x4000
	call 00024h		;c5a3   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,08000h		;c5a6   ; las lecturas a 0x8000
	ld c,01ah		;c5a9   ; BDOS 0x1A
	call 0f37dh		;c5ab
	ld l,000h		;c5ae   ; L = 0 (unidad A)
	ld h,010h		;c5b0   ; H = 0x10 sectores (8 KB)
	ld de,000a0h		;c5b2   ; desde el 0x0A0
	ld c,02fh		;c5b5   ; BDOS 0x2F
	call 0f37dh		;c5b7
	ld hl,08000h		;c5ba   ; de 0x8000...
	ld de,04000h		;c5bd   ; ...a 0x4000
	ld bc,04000h		;c5c0   ; 16 KB: los 8 del juego y, detras, lo que hubiera en 0xA000 (el modulo de graficos)
	ldir		;c5c3
	call llama_timi_200		;c5c5   ; las 256 llamadas al H.TIMI del disco
	jp 04000h		;c5c8   ; al juego
carga_j2:		; Sky Jaguar: imagen SCC de 16 KB (0x120), gancho 0x202 y el juego, 20 KB: 0x0F0-0x10F en 0x4000 y 0x110-0x117 en 0x8000
	ld de,00120h		;c5cb   ; la imagen SCC desde el sector 0x120
	call carga_scc_16		;c5ce   ; si hay cartucho de sonido (solo sus bancos 0 y 1)
	ld de,00202h		;c5d1   ; el gancho, sector 0x202
	call lee_gancho		;c5d4   ; a 0xC800
	ld a,(0f342h)		;c5d7   ; la RAM (la ranura de 0xF342)
	ld h,040h		;c5da   ; en la pagina 1, 0x4000
	call 00024h		;c5dc   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,08000h		;c5df   ; las lecturas a 0x8000
	ld c,01ah		;c5e2   ; BDOS 0x1A
	call 0f37dh		;c5e4
	ld l,000h		;c5e7   ; L = 0 (unidad A)
	ld h,020h		;c5e9   ; H = 0x20 sectores (16 KB)
	ld de,000f0h		;c5eb   ; desde el 0x0F0
	ld c,02fh		;c5ee   ; BDOS 0x2F
	call 0f37dh		;c5f0
	ld hl,08000h		;c5f3   ; de 0x8000...
	ld de,04000h		;c5f6   ; ...a 0x4000
	ld bc,04000h		;c5f9   ; 16 KB
	ldir		;c5fc
	ld de,08000h		;c5fe   ; las lecturas a 0x8000 (otra vez)
	ld c,01ah		;c601   ; BDOS 0x1A
	call 0f37dh		;c603
	ld hl,00800h		;c606   ; H = 8 sectores (4 KB), L = unidad A
	ld de,00110h		;c609   ; desde el 0x110: se quedan en 0x8000-0x8FFF
	ld c,02fh		;c60c   ; BDOS 0x2F
	call 0f37dh		;c60e
	call llama_timi_200		;c611   ; las 256 llamadas al H.TIMI del disco
	jp 04000h		;c614   ; al juego
llama_timi_200:		; BC = 0x200 llamadas al H.TIMI del disco copiado en 0xD7F0, con las interrupciones cerradas; pero el fin mira solo C (ld a,c / or c): sale a las 256 (BC = 0x100)
	di			;c617   ; sin interrupciones
	ld bc,00200h		;c618   ; BC = 0x200
L_C61B:
	push bc			;c61b   ; guarda la cuenta
	call 0d7f0h		;c61c   ; el H.TIMI del disco
	pop bc			;c61f
	dec bc			;c620   ; una menos
	ld a,c			;c621   ; ld a,c / or c: solo C (seria or b)...
	or c			;c622
	jr nz,L_C61B		;c623   ; ...asi que sale con C = 0, a las 256 vueltas
	ret			;c625
lee_gancho:		; lee el sector DE en 0xC800 (el gancho de interrupcion del juego)
	push de			;c626
	ld de,0c800h		;c627   ; destino 0xC800
	ld c,01ah		;c62a   ; BDOS 0x1A
	call 0f37dh		;c62c
	pop de			;c62f   ; el sector, otra vez en DE
	ld hl,00100h		;c630   ; H = 1 sector, L = unidad A
	ld c,02fh		;c633   ; BDOS 0x2F
	call 0f37dh		;c635
	ret			;c638
carga_scc_16:		; la imagen SCC de 16 KB (Sky Jaguar): si hay cartucho, 32 sectores desde DE a sus bancos 0 y 1, y el cartucho como en carga_scc
	ld a,(0d514h)		;c639   ; la ranura del cartucho de sonido
	inc a			;c63c   ; 0xFF + 1 = 0...
	ret z			;c63d   ; ...no hay: nada
	push de			;c63e   ; guarda el sector
	call cartucho_bancos_0_1		;c63f   ; el cartucho en la pagina 1, con sus bancos 0 y 1
	ld de,08000h		;c642   ; las lecturas a 0x8000
	ld c,01ah		;c645   ; BDOS 0x1A
	call 0f37dh		;c647
	pop de			;c64a   ; el sector
	ld hl,02000h		;c64b   ; H = 0x20 sectores (16 KB), L = unidad A
	ld c,02fh		;c64e   ; BDOS 0x2F
	call 0f37dh		;c650
	jr scc_copia_y_bancos		;c653   ; a copiarlo al cartucho y dejarlo como MegaROM
carga_scc:		; si hay cartucho de sonido: lee 64 sectores desde DE en dos mitades, los escribe en el cartucho (bancos 0-1 y 2-3) y lo deja como una MegaROM de Konami (bancos 0-3 en 0x5000, 0x7000, 0x9000 y 0xB000)
	ld a,(0d514h)		;c655   ; la ranura del cartucho de sonido
	inc a			;c658   ; 0xFF + 1 = 0...
	ret z			;c659   ; ...no hay: nada
	push de			;c65a   ; guarda el sector
	call cartucho_bancos_0_1		;c65b   ; el cartucho en la pagina 1, con sus bancos 0 y 1
	ld de,08000h		;c65e   ; las lecturas a 0x8000
	ld c,01ah		;c661   ; BDOS 0x1A
	call 0f37dh		;c663
	pop de			;c666   ; el sector
	push de			;c667   ; otra vez guardado
	ld hl,02000h		;c668   ; H = 0x20 sectores (16 KB), L = unidad A
	ld c,02fh		;c66b   ; BDOS 0x2F
	call 0f37dh		;c66d
	ld hl,08000h		;c670   ; y de 0x8000 al cartucho, en 0x4000
	ld de,04000h		;c673   ; a 0x4000 (el cartucho)
	ld bc,04000h		;c676   ; 16 KB
	ldir		;c679
	call cartucho_bancos_2_3		;c67b   ; ahora sus bancos 2 y 3
	ld de,08000h		;c67e   ; las lecturas a 0x8000
	ld c,01ah		;c681   ; BDOS 0x1A
	call 0f37dh		;c683
	pop de			;c686   ; el sector
	ld hl,00020h		;c687   ; los 0x20 sectores siguientes
	add hl,de			;c68a   ; + 0x20
	ex de,hl			;c68b   ; a DE
	ld hl,02000h		;c68c   ; H = 0x20 sectores, L = unidad A
	ld c,02fh		;c68f   ; BDOS 0x2F
	call 0f37dh		;c691
scc_copia_y_bancos:		; copia 0x8000 al cartucho (0x4000) y lo deja como MegaROM: modo 0x20 en 0xBFFE y los bancos 0-3 en sus registros
	ld hl,08000h		;c694   ; otra vez a 0x4000 del cartucho
	ld de,04000h		;c697   ; a 0x4000
	ld bc,04000h		;c69a   ; 16 KB
	ldir		;c69d
	ld e,020h		;c69f   ; 0x20 en 0xBFFE: el modo del cartucho
	ld hl,0bffeh		;c6a1   ; 0xBFFE
	call escribe_cartucho		;c6a4   ; escrito por WRSLT
	ld e,000h		;c6a7   ; y los bancos 0, 1, 2 y 3 en sus registros
	ld hl,05000h		;c6a9   ; 0x5000: banco 0
	call escribe_cartucho		;c6ac
	ld hl,07000h		;c6af   ; 0x7000: banco 1
	call escribe_cartucho		;c6b2
	ld hl,09000h		;c6b5   ; 0x9000: banco 2
	call escribe_cartucho		;c6b8
	ld hl,0b000h		;c6bb   ; 0xB000: banco 3
escribe_cartucho:		; escribe E en HL del cartucho de sonido (WRSLT) y deja E + 1
	push de			;c6be
	ld a,(0d514h)		;c6bf   ; la ranura del cartucho
	call 00014h		;c6c2   ; BIOS WRSLT - Writes a value to an address in another slot
	pop de			;c6c5
	inc e			;c6c6   ; el banco siguiente
	ret			;c6c7
cartucho_bancos_2_3:		; el cartucho en la pagina 1 con los bancos 2 y 3 a la vista
	ld a,002h		;c6c8   ; desde el banco 2
	jr L_C6CD		;c6ca
cartucho_bancos_0_1:		; lo mismo con los bancos 0 y 1
	xor a			;c6cc   ; desde el banco 0
L_C6CD:
	push af			;c6cd   ; el primer banco
	ld a,(0d514h)		;c6ce   ; el cartucho de sonido...
	ld h,040h		;c6d1   ; ...en la pagina 1
	call 00024h		;c6d3   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld hl,0bffeh		;c6d6   ; y sus registros: 0xBFFE = 0x20 (los bancos se pueden cambiar)
	ld e,020h		;c6d9   ; 0x20
	ld a,(0d514h)		;c6db   ; por WRSLT, en la ranura del cartucho
	call 00014h		;c6de   ; BIOS WRSLT - Writes a value to an address in another slot
	pop af			;c6e1   ; el primer banco...
	ld (05000h),a		;c6e2   ; ...en 0x5000 (0x4000-0x5FFF)
	inc a			;c6e5   ; el siguiente...
	ld (07000h),a		;c6e6   ; ...en 0x7000 (0x6000-0x7FFF)
	ld hl,0bffeh		;c6e9   ; y 0xBFFE = 0x3F: la RAM de esos bancos se puede escribir
	ld e,03fh		;c6ec   ; 0x3F
	ld a,(0d514h)		;c6ee   ; por WRSLT
	call 00014h		;c6f1   ; BIOS WRSLT - Writes a value to an address in another slot
	ret			;c6f4

; ----------------------------------------------------------------------
; -----  El menu de los juegos  -----
; ----------------------------------------------------------------------
pinta_menu:		; borra; la lista de juegos (patrones de 0xB23B, colores de 0xB5BB y nombres de 0xB671, del modulo de graficos); el cursor (3 sprites) en el primer juego
	call borra_pantalla		;c6f5
	ld hl,0d680h		;c6f8   ; los 32 sprites fuera (Y = 0xE0)
	ld b,080h		;c6fb   ; 128 bytes: 32 sprites
L_C6FD:
	ld (hl),0e0h		;c6fd   ; Y = 0xE0: fuera de la pantalla
	inc hl			;c6ff
	djnz L_C6FD		;c700   ; los 128
	ld hl,02008h		;c702   ; patrones a partir del 1 (0x2008)
	ld de,0b23bh		;c705   ; los patrones comprimidos (modulo de graficos)
	call rle_tercios		;c708   ; en los tres tercios
	ld hl,00008h		;c70b
	ld de,0b5bbh		;c70e   ; los colores comprimidos
	call rle_tercios		;c711   ; en los tres tercios
	ld de,03800h		;c714   ; la tabla de nombres entera
	ld hl,0b671h		;c717   ; la tabla de nombres del menu (modulo de graficos)
	ld bc,00300h		;c71a   ; 0x300 bytes
	call 0005ch		;c71d   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	xor a			;c720   ; el juego 0
	ld (0d540h),a		;c721   ; 0xD540 = 0: el primer juego
	ld hl,0c73ch		;c724   ; los 3 sprites del cursor
	ld de,0d680h		;c727   ; a los 3 primeros sprites
	ld bc,0000ch		;c72a   ; 12 bytes
	ldir		;c72d
	ld de,01800h		;c72f   ; sus patrones de sprite, 3 de 16x16 (0x60 bytes)
	ld hl,0c748h		;c732   ; a la tabla de patrones de sprite
	ld bc,00060h		;c735   ; 0x60 bytes
	call 0005ch		;c738   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;c73b

; ----------------------------------------------------------------------
; DATOS sprites_cursor: los 3 sprites del cursor: Y 0x30, X 0x26, patrones 0,
;   4 y 8, colores 10, 9 y 8 (en el Vol. 2, 7, 5 y 4)
;   0xc73c..0xc748  (12 bytes)
DATA_sprites_cursor:
	defb 030h,026h,000h,00ah,030h,026h,004h,009h,030h,026h,008h,008h	; c73c  0&..0&..0&..

; ----------------------------------------------------------------------
; DATOS patrones_cursor: los patrones de sprite del cursor (3 de 16x16)
;   0xc748..0xc7a8  (96 bytes)
DATA_patrones_cursor:
	defb 000h,000h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c748  ................
	defb 000h,000h,000h,000h,000h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c758  ................
	defb 000h,000h,000h,000h,000h,000h,001h,01fh,000h,000h,000h,000h,000h,000h,000h,000h	; c768  ................
	defb 000h,000h,000h,000h,000h,000h,0f0h,0fch,000h,000h,000h,000h,000h,000h,000h,000h	; c778  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,01fh,001h,001h,001h,000h,000h,000h,000h	; c788  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0fch,0f0h,0c0h,000h,000h,000h,000h,000h	; c798  ................

; ======================================================================
; CODIGO 0xc7a8..0xc7ae  (6 bytes)
; ======================================================================


menu_por_paso:		; el menu, por su paso (0xD541): 0 elige, 1 espera, 2 carga (el 3, espera_reinicio, no lo pone nadie)
	ld a,(0d541h)		;c7a8   ; el paso del menu
	call salta_tabla		;c7ab   ; por el paso

; ----------------------------------------------------------------------
; DATOS tabla_menu: Tabla de saltos de la despachadora 0xC1A9 tras el call de
;   0xC7AB: 4 punteros a rutinas (0xC7B6, 0xC7E0, 0xC7EC, 0xC801)
;   0xc7ae..0xc7b6  (8 bytes)
DATA_tabla_menu:
	defb 0b6h,0c7h,0e0h,0c7h,0ech,0c7h,001h,0c8h	; c7ae  ........

; ======================================================================
; CODIGO 0xc7b6..0xc7f7  (65 bytes)
; ======================================================================


menu_elige:		; paso 0: el cursor, los sprites y, con espacio o disparo, la proteccion (que aqui siempre pasa), el sonido 2 y al paso 1
	call mueve_cursor		;c7b6   ; arriba y abajo
	call vuelca_sprites		;c7b9   ; los sprites a la VRAM
	ld a,(0d508h)		;c7bc   ; espacio o disparo
	and 030h		;c7bf   ; bits 4 y 5
	ret z			;c7c1   ; nada pulsado
	call lee_proteccion		;c7c2   ; lee_proteccion: A = 4 siempre (ya cambiada por un ld a,4 / ret)
	cp 004h		;c7c5   ; 4: pasada
	jr z,juego_elegido		;c7c7   ; a jugar
	ld c,001h		;c7c9   ; si no, registro 1 del VDP = 0: pantalla apagada
	ld b,000h		;c7cb   ; valor 0
	call 00047h		;c7cd   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ret			;c7d0
juego_elegido:		; el sonido 2, 64 cuadros de espera y al paso 1
	ld a,002h		;c7d1   ; sonido 2: juego elegido
	call suena		;c7d3
	ld a,040h		;c7d6   ; 64 cuadros
	ld (0d504h),a		;c7d8   ; en 0xD504
paso_mas:		; el paso siguiente del menu
	ld hl,0d541h		;c7db   ; el paso del menu
	inc (hl)			;c7de   ; + 1
	ret			;c7df
menu_espera:		; paso 1: espera los 64 cuadros, calla el sonido (0xD5) y al paso 2
	ld hl,0d504h		;c7e0   ; la cuenta
	dec (hl)			;c7e3   ; una menos
	ret nz			;c7e4   ; aun no
	ld a,0d5h		;c7e5   ; sonido 0xD5: todo callado
	call suena		;c7e7   ; al motor
	jr paso_mas		;c7ea   ; al paso 2
menu_carga:		; paso 2: H.KEYI otra vez con ret (se acaba el menu por interrupciones) y a la carga del juego 0xD540
	ld a,0c9h		;c7ec   ; 0xC9 = ret
	ld (0fd9ah),a		;c7ee   ; en H.KEYI
carga_juego:		; la carga del juego elegido, por la tabla
	ld a,(0d540h)		;c7f1   ; el juego elegido
	call salta_tabla		;c7f4   ; a su carga

; ----------------------------------------------------------------------
; DATOS tabla_juegos: la carga de cada juego: TwinBee 0xC51A, Super Cobra
;   0xC592, Sky Jaguar 0xC5CB, Time Pilot 0xC55F, Nemesis 0xC4AD (el orden del
;   menu)
;   0xc7f7..0xc801  (10 bytes)
DATA_tabla_juegos:
	defb 01ah,0c5h,092h,0c5h,0cbh,0c5h,05fh,0c5h,0adh,0c4h	; c7f7  ......_...

; ======================================================================
; CODIGO 0xc801..0xc840  (63 bytes)
; ======================================================================


espera_reinicio:		; paso 3 del menu: con el espacio (bit 4 de 0xD508), jp 0x0000. Es la espera del disco B del Vol. 1 (0xC75E); aqui nadie pone el paso 3 (solo menu_elige y menu_espera suben el paso, hasta el 2)
	ld a,(0d508h)		;c801   ; lo recien pulsado
	and 010h		;c804   ; el espacio
	ret z			;c806   ; no
	jp 00000h		;c807   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT] | el MSX vuelve a arrancar
mueve_cursor:		; arriba: juego anterior (del 0 pasa al 4); abajo: siguiente (del 4 vuelve al 0); pone la Y del cursor y suena el 1
	ld hl,0d540h		;c80a   ; el juego elegido
	ld a,(0d508h)		;c80d   ; bit 0 arriba, bit 1 abajo
	rra			;c810   ; bit 0 (arriba) al acarreo
	jr c,L_C817		;c811   ; arriba
	rra			;c813   ; bit 1 (abajo)
	jr c,L_C823		;c814   ; abajo
	ret			;c816   ; ni uno ni otro
L_C817:
	ld a,(hl)			;c817   ; el juego
	dec a			;c818   ; el anterior
	cp 004h		;c819
	jr c,L_C81F		;c81b   ; 0-3: vale
	ld a,004h		;c81d   ; si no, el 4
L_C81F:
	ld (hl),a			;c81f   ; guardado
	jp pon_cursor		;c820   ; pon el cursor
L_C823:
	ld a,(hl)			;c823   ; el juego
	inc a			;c824   ; el siguiente
	cp 005h		;c825   ; 5 juegos
	jr c,L_C82A		;c827   ; 0-4: vale
	xor a			;c829   ; si no, el 0
L_C82A:
	ld (hl),a			;c82a   ; guardado
pon_cursor:		; la Y del cursor (0xC840) en los 3 sprites y sonido 1
	ld hl,0c840h		;c82b   ; la Y de cada juego
	call lee_byte		;c82e   ; A = la del juego A
	ld (0d680h),a		;c831   ; la Y del sprite 0...
	ld (0d684h),a		;c834   ; ...del 1...
	ld (0d688h),a		;c837   ; ...y del 2
	ld a,001h		;c83a   ; sonido 1: el cursor
	call suena		;c83c
	ret			;c83f

; ----------------------------------------------------------------------
; DATOS y_cursor: la Y del cursor en cada juego: 0x30 0x48 0x60 0x78 0x90
;   0xc840..0xc845  (5 bytes)
DATA_y_cursor:
	defb 030h,048h,060h,078h,090h	; c840

; ======================================================================
; CODIGO 0xc845..0xc86f  (42 bytes)
; ======================================================================


vuelca_sprites:		; los 32 sprites de 0xD680 a la tabla de atributos (0x3B00), cada cuadro empezando por otro (0xD507 + 0x1C, de 4 en 4 bytes y saltando de 12 en 12): los que caen en la misma linea se turnan en vez de desaparecer
	ld hl,03b00h		;c845   ; la tabla de atributos de sprite
	call setwrt_puerto		;c848   ; setwrt_puerto: SETWRT y el puerto en C'
	exx			;c84b   ; los de recambio: C = el puerto
	ld hl,0d507h		;c84c   ; el desplazamiento del cuadro anterior
	ld a,(hl)			;c84f
	add a,01ch		;c850   ; + 0x1C (7 sprites)...
	and 07ch		;c852   ; ...dentro de los 128 bytes, de 4 en 4
	ld (hl),a			;c854   ; guardado para el cuadro siguiente
	ld e,a			;c855   ; E = el primero
	ld d,020h		;c856   ; D = 32 sprites
vuelca_uno:		; un sprite: sus 4 bytes de 0xD680 + E
	ld a,e			;c858   ; el desplazamiento
	ld hl,0d680h		;c859   ; en la copia de 0xD680
	add a,l			;c85c
	ld l,a			;c85d
	ld b,004h		;c85e   ; 4 bytes
vuelca_byte:		; OUTI: (HL) al VDP
	outi		;c860   ; un byte al VDP
	jp nz,vuelca_byte		;c862   ; los 4
	ld a,e			;c865   ; el sprite siguiente: + 12 bytes (3 sprites)
	add a,00ch		;c866   ; + 0x0C
	and 07ch		;c868   ; dentro de los 128
	ld e,a			;c86a
	dec d			;c86b   ; uno menos
	jr nz,vuelca_uno		;c86c   ; los 32
	ret			;c86e

; ----------------------------------------------------------------------
; DATOS vuelca_suelto: ld hl,0xD680 / ld b,0x80 / outi / jp nz,0xC874 / ret:
;   los 128 bytes de atributos de una vez, sin turno; nada lo llama ni lo
;   apunta
;   0xc86f..0xc87a  (11 bytes)
DATA_vuelca_suelto:
	defb 021h,080h,0d6h,006h,080h,0edh,0a3h,0c2h,074h,0c8h,0c9h	; c86f  !.......t..

; ----------------------------------------------------------------------
; DATOS texto_suelto: "PUSH SPACE KEY" en 0x3A29 (para texto()), como el
;   texto_pulsa del Vol. 1: ninguna instruccion lo nombra (el que se usa es el
;   de 0xC249)
;   0xc87a..0xc88b  (17 bytes)
DATA_texto_suelto:
	defb 029h,03ah,030h,035h,033h,028h,000h,033h,030h,021h,023h,025h,000h,02bh,025h,039h	; c87a  ):053(.30!#%.+%9
	defb 0ffh	; c88a

; ======================================================================
; CODIGO 0xc88b..0xc911  (134 bytes)
; ======================================================================


pinta_logotipo:		; los patrones del logotipo (con su color a cero: no se ve) y sus nombres, 21 x 6 caracteres desde el 0x40, en la fila 8, columna 7
	ld hl,00000h		;c88b   ; 0xD50E y 0xD50F a cero: linea 0, fila 0
	ld (0d50eh),hl		;c88e
	ld de,0c949h		;c891   ; los patrones del logotipo
	call rle_vram_dir		;c894
	ld hl,00a00h		;c897
	ld bc,003f0h		;c89a   ; 0x3F0 bytes
	xor a			;c89d   ; ...a cero: el logotipo no se ve
	call 00056h		;c89e   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,03907h		;c8a1   ; fila 8, columna 7 de la tabla de nombres
	ld a,040h		;c8a4   ; desde el caracter 0x40
	ld c,006h		;c8a6   ; 6 filas
	ld de,0000bh		;c8a8   ; 32 - 21 de una fila a la siguiente
L_C8AB:
	ld b,015h		;c8ab   ; 21 columnas
L_C8AD:
	call 0004dh		;c8ad   ; BIOS WRTVRM - Writes data in VRAM | a la VRAM
	inc hl			;c8b0   ; la columna siguiente
	inc a			;c8b1   ; el caracter siguiente
	djnz L_C8AD		;c8b2   ; las 21
	add hl,de			;c8b4   ; la fila siguiente
	dec c			;c8b5   ; una menos
	jr nz,L_C8AB		;c8b6
	ret			;c8b8

; ----------------------------------------------------------------------
; -----  El logotipo, linea a linea  -----
; ----------------------------------------------------------------------
descubre_linea:		; una linea de pixeles mas del color del logotipo; Z cuando ya estan las 6 filas
	ld a,(0d50fh)		;c8b9   ; 0xD50F: la fila de caracteres (0-5)
	cp 006h		;c8bc   ; las 6 hechas...
	ld c,a			;c8be
	ret z			;c8bf   ; ...Z: acabado
	ld a,(0d50eh)		;c8c0   ; 0xD50E: la linea dentro de la fila (0-7)
	and 007h		;c8c3   ; linea 0: fila nueva
	ld a,c			;c8c5   ; A = la fila
	push af			;c8c6
	call z,colores_fila		;c8c7   ; al empezar fila: sus colores, a 0x8000
	pop af			;c8ca   ; A = la fila
	ld hl,0c91dh		;c8cb   ; la direccion de color de la fila (0xC91D)
	call lee_tabla		;c8ce   ; HL = la direccion de color de la fila
	ex de,hl			;c8d1   ; a DE
	ld hl,0d50eh		;c8d2
	ld a,(hl)			;c8d5   ; la linea
	and 007h		;c8d6
	ld c,a			;c8d8   ; C = la linea
	cp 007h		;c8d9   ; la 7: la ultima de la fila
	jr nz,L_C8DF		;c8db
	inc hl			;c8dd   ; la fila...
	inc (hl)			;c8de   ; ...siguiente
L_C8DF:
	inc a			;c8df   ; la linea siguiente...
	and 007h		;c8e0   ; ...de 8
	ld (0d50eh),a		;c8e2
	ld a,c			;c8e5   ; DE = color de la fila + la linea
	call suma_de		;c8e6
	ld a,c			;c8e9   ; y HL = 0x8000 + la linea
	ld hl,08000h		;c8ea
	call suma_hl		;c8ed
	ex de,hl			;c8f0   ; HL = la VRAM, DE = los colores
	ld b,015h		;c8f1   ; 21 caracteres
L_C8F3:
	ld a,(de)			;c8f3   ; el color de esa linea del caracter
	call 0004dh		;c8f4   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ld a,008h		;c8f7   ; el caracter siguiente en VRAM (8 bytes)
	call suma_de		;c8f9
	ld a,008h		;c8fc   ; y en los colores leidos
	call suma_hl		;c8fe
	djnz L_C8F3		;c901   ; los 21
	inc b			;c903   ; B = 1: NZ, aun no se acabo
	ret			;c904
colores_fila:		; descomprime los colores de la fila A (tabla 0xC911) en 0x8000
	ld hl,0c911h		;c905
	call lee_tabla		;c908   ; HL = los colores de la fila A
	ld de,08000h		;c90b   ; a 0x8000
	jp rle_ram		;c90e   ; descomprime

; ----------------------------------------------------------------------
; DATOS tabla_colores: los colores de cada una de las 6 filas del logotipo,
;   comprimidos (rle_ram)
;   0xc911..0xc91d  (12 bytes)
DATA_tabla_colores:
	defb 0c8h,0cah,0cdh,0cah,0d2h,0cah,0d9h,0cah,0e0h,0cah,0e5h,0cah	; c911  ............

; ----------------------------------------------------------------------
; DATOS tabla_filas: la direccion de color de cada fila: 0x0A00, 0x0AA8,
;   0x0B50, 0x0BF8, 0x0CA0, 0x0D48
;   0xc91d..0xc929  (12 bytes)
DATA_tabla_filas:
	defb 000h,00ah,0a8h,00ah,050h,00bh,0f8h,00bh,0a0h,00ch,048h,00dh	; c91d  ....P.....H.

; ======================================================================
; CODIGO 0xc929..0xc949  (32 bytes)
; ======================================================================


rle_ram_dir:		; cambia de destino: la palabra en HL
	ld e,(hl)			;c929   ; el destino nuevo, la palabra en HL
	inc hl			;c92a
	ld d,(hl)			;c92b
	inc hl			;c92c
rle_ram:		; como rle_vram, pero a la RAM (DE)
	ld a,(hl)			;c92d   ; el byte de control
	and a			;c92e
	ret z			;c92f   ; 0: fin
	inc hl			;c930
	ld b,a			;c931   ; B = el byte entero
	and 07fh		;c932   ; sin el bit 7
	cp b			;c934   ; igual: bit 7 a cero, repeticion
	jr z,rle_ram_repite		;c935
	and a			;c937
	jr z,rle_ram_dir		;c938
	ld c,a			;c93a
	ld b,000h		;c93b
	ldir		;c93d   ; copia los n bytes
	jr rle_ram		;c93f   ; al byte de control siguiente
rle_ram_repite:		; el byte siguiente, n veces
	ld a,(hl)			;c941   ; el byte a repetir
	inc hl			;c942
L_C943:
	ld (de),a			;c943   ; n veces
	inc de			;c944
	djnz L_C943		;c945
	jr rle_ram		;c947   ; al byte de control siguiente

; ----------------------------------------------------------------------
; DATOS logotipo: los patrones del logotipo, comprimidos (rle_vram, con la
;   direccion 0x2A00 delante)
;   0xc949..0xcaab  (354 bytes)
DATA_logotipo:
	defb 000h,02ah,018h,000h,002h,007h,003h,00fh,002h,01fh,081h,03fh,008h,0ffh,002h,0f8h	; c949  .*.........?....
	defb 003h,0f0h,003h,0e0h,07fh,000h,00dh,000h,087h,001h,003h,00fh,07fh,03fh,07fh,07fh	; c959  .............?..
	defb 00ah,0ffh,082h,0fch,0f0h,003h,0c0h,002h,080h,07fh,000h,083h,001h,003h,007h,003h	; c969  ................
	defb 00fh,081h,03fh,009h,0ffh,087h,0feh,0fch,0f8h,0f8h,0f0h,0f8h,0c0h,00bh,000h,002h	; c979  ..?.............
	defb 001h,083h,003h,07fh,07fh,00bh,0ffh,002h,0feh,083h,0fch,080h,080h,006h,000h,002h	; c989  ................
	defb 03ch,002h,078h,092h,079h,0f3h,0f7h,0ffh,01fh,03eh,07ch,0f9h,0f3h,0e3h,0c3h,087h	; c999  <.x.y....>|.....
	defb 01fh,07fh,0f8h,0f0h,0e0h,0e0h,003h,0c0h,084h,0f0h,0f8h,078h,078h,003h,079h,002h	; c9a9  ...........xx.y.
	defb 07fh,083h,0ffh,0f7h,0f7h,003h,0e7h,002h,00fh,003h,01eh,003h,03ch,088h,003h,007h	; c9b9  ............<...
	defb 00fh,00eh,01eh,03ch,038h,078h,005h,0e0h,003h,0e1h,002h,07eh,083h,0feh,0f6h,0f6h	; c9c9  ...<8x.....~....
	defb 003h,0eeh,002h,00fh,088h,01fh,01dh,03dh,03bh,07bh,073h,0f1h,0f1h,003h,0e3h,003h	; c9d9  .......=.{s.....
	defb 0c7h,002h,0e0h,003h,0c0h,003h,080h,008h,000h,003h,01fh,003h,03fh,002h,07fh,008h	; c9e9  ............?...
	defb 0ffh,083h,0f0h,0e0h,0e0h,003h,0c0h,002h,080h,007h,000h,087h,007h,003h,007h,007h	; c9f9  ................
	defb 00fh,01fh,03fh,009h,0ffh,089h,0f8h,0fch,0f8h,0f8h,0f0h,0e0h,0c0h,000h,000h,003h	; ca09  ..?.............
	defb 001h,003h,003h,002h,007h,088h,0efh,0e7h,0e7h,0c7h,0c7h,0c3h,083h,083h,003h,087h	; ca19  ................
	defb 003h,0c7h,092h,0e3h,0e0h,080h,080h,081h,081h,083h,0c7h,0ffh,0feh,0fbh,0f3h,0f3h	; ca29  ................
	defb 0f7h,0e7h,0c7h,08fh,00fh,003h,0c7h,003h,087h,002h,007h,002h,078h,088h,079h,0f1h	; ca39  ............x.y.
	defb 0f3h,0f7h,0e7h,0efh,070h,0f0h,003h,0ffh,002h,081h,081h,001h,003h,0e3h,003h,0e7h	; ca49  ....p...........
	defb 002h,0efh,002h,0ceh,081h,0cfh,003h,08fh,002h,00fh,088h,0f7h,0e7h,0c7h,0cfh,08fh	; ca59  ................
	defb 08fh,01eh,01eh,003h,08fh,003h,01eh,002h,03ch,090h,007h,008h,017h,014h,017h,014h	; ca69  ........<.......
	defb 008h,007h,080h,040h,020h,0a0h,020h,0a0h,040h,080h,011h,000h,085h,003h,00fh,01fh	; ca79  ...@ . .@.......
	defb 03fh,07fh,00bh,0ffh,086h,0fch,0f0h,0e0h,0c0h,080h,080h,07fh,000h,00ah,000h,003h	; ca89  ?...............
	defb 001h,003h,003h,002h,007h,009h,0ffh,002h,0feh,003h,0fch,002h,0f8h,07fh,000h,009h	; ca99  ................
	defb 000h,000h	; caa9

; ----------------------------------------------------------------------
; DATOS colores_sueltos: un bloque mas de colores comprimidos (rle_ram, 29
;   bytes): ni tabla_colores ni ninguna instruccion apuntan aqui
;   0xcaab..0xcac8  (29 bytes)
DATA_colores_sueltos:
	defb 07fh,090h,029h,090h,07fh,090h,029h,090h,020h,090h,020h,060h,068h,0e0h,018h,090h	; caab  ..)...). . `h...
	defb 020h,060h,070h,0e0h,07fh,060h,029h,060h,07fh,060h,029h,060h,000h	; cabb   `p..`)`.`)`.

; ----------------------------------------------------------------------
; DATOS colores_logotipo: los colores de las 6 filas (tabla_colores)
;   0xcac8..0xcaea  (34 bytes)
DATA_colores_logotipo:
	defb 07fh,090h,029h,090h,000h,07fh,090h,029h,090h,000h,020h,090h,020h,060h,068h,0e0h	; cac8  ..)....).. . `h.
	defb 000h,018h,090h,020h,060h,070h,0e0h,000h,07fh,060h,029h,060h,000h,07fh,060h,029h	; cad8  ... `p...`)`..`)
	defb 060h,000h	; cae8

; ======================================================================
; CODIGO 0xcaea..0xcd5e  (628 bytes)
; ======================================================================


suena:		; hace sonar el sonido A, guardando los registros
	di			;caea   ; sin interrupciones (el motor corre en ellas)
	push hl			;caeb
	push de			;caec
	push bc			;caed
	push af			;caee
	call suena_a		;caef   ; el trabajo
	pop af			;caf2
	pop bc			;caf3
	pop de			;caf4
	pop hl			;caf5
	ei			;caf6   ; interrupciones abiertas
	ret			;caf7
suena_a:		; bits 6-7 de A, el canal en que empieza; bits 0-5, el numero (tabla 0xCD68): del 9 en adelante usa 2 o 3 canales; si el canal ya tiene uno de numero mayor, no suena
	ld c,a			;caf8   ; C = el sonido entero
	and 0c0h		;caf9   ; bits 6-7
	ld hl,0d302h		;cafb   ; 0 (o 0xC0): desde el canal A (0xD302)
	jr z,L_CB0C		;cafe
	cp 0c0h		;cb00
	jr z,L_CB0C		;cb02
	bit 6,a		;cb04
	ld l,011h		;cb06
	jr nz,L_CB0C		;cb08
	ld l,020h		;cb0a
L_CB0C:
	ld b,002h		;cb0c   ; B = 2 canales
	ld a,c			;cb0e
	and 03fh		;cb0f   ; el numero
	cp 009h		;cb11   ; del 0 al 8: 1 canal
	jr c,L_CB1C		;cb13
	cp 00bh		;cb15   ; 9 y 10: 2 canales
	jr c,L_CB1D		;cb17
	inc b			;cb19   ; del 11 en adelante: 3 canales
	jr L_CB1D		;cb1a
L_CB1C:
	dec b			;cb1c   ; 1 canal
L_CB1D:
	ld a,(hl)			;cb1d   ; el sonido que ya suena en el canal
	and 03fh		;cb1e   ; su numero
	ld e,a			;cb20
	ld a,c			;cb21
	and 03fh		;cb22   ; el nuevo
	cp e			;cb24   ; no suena encima de uno de numero mayor
	ret c			;cb25   ; menor que el que suena: no
	add a,a			;cb26   ; 2 bytes por canal
	ld de,0cd68h		;cb27   ; la tabla de sonidos
	call suma_de		;cb2a   ; DE = la entrada del sonido
	dec l			;cb2d   ; HL = la duracion del canal (+0)
	dec l			;cb2e
suena_canal:		; por canal: duracion 1, numero, y la direccion de sus notas
	ld (hl),001h		;cb2f   ; +0: cuenta 1 (empieza ya)
	inc l			;cb31
	ld (hl),001h		;cb32   ; +1: duracion 1
	inc l			;cb34
	ld (hl),c			;cb35   ; +2: el sonido
	inc l			;cb36
	ld a,(de)			;cb37   ; +3 y +4: la direccion de las notas
	ld (hl),a			;cb38
	inc l			;cb39
	inc de			;cb3a
	ld a,(de)			;cb3b
	ld (hl),a			;cb3c
	ld a,006h		;cb3d   ; +10...
	add a,l			;cb3f
	ld l,a			;cb40
	xor a			;cb41   ; ...a cero: las vueltas
	ld (hl),a			;cb42
	ld a,005h		;cb43   ; al canal siguiente (15 bytes)
	add a,l			;cb45
	ld l,a			;cb46
	inc de			;cb47   ; la entrada siguiente
	djnz suena_canal		;cb48   ; los canales del sonido
	ret			;cb4a
repite:		; 0xFE: repite el tramo (ix+10 cuenta las vueltas)
	inc hl			;cb4b   ; el numero de vueltas
	ld a,(ix+00ah)		;cb4c   ; las dadas
	inc a			;cb4f   ; una mas
	cp (hl)			;cb50   ; ya estan todas
	jr z,L_CB66		;cb51
	jp m,L_CB57		;cb53   ; con 0: para siempre
	dec a			;cb56
L_CB57:
	ld (ix+00ah),a		;cb57   ; guardada
	inc hl			;cb5a   ; la direccion a la que se vuelve
	ld a,(hl)			;cb5b
	ld (ix+003h),a		;cb5c   ; +3
	inc hl			;cb5f
	ld a,(hl)			;cb60
	ld (ix+004h),a		;cb61   ; +4
	jr L_CB6F		;cb64
L_CB66:
	inc hl			;cb66   ; se salta la direccion
	inc hl			;cb67
	xor a			;cb68   ; las vueltas a cero
	ld (ix+00ah),a		;cb69
	call avanza		;cb6c   ; y se sigue detras
L_CB6F:
	inc (ix+000h)		;cb6f   ; cuenta + 1, para que canal la baje y lea ya
	jr canal		;cb72   ; a leer
mezclador:		; pone tono o ruido del canal en el registro 7 del PSG (copia en 0xD32D)
	ld a,(0d32dh)		;cb74   ; el registro 7 como esta
	ld e,a			;cb77
	ld a,(ix+005h)		;cb78   ; bits 0-1 del instrumento: tono y ruido
	and 003h		;cb7b
	ld d,a			;cb7d
	ld a,c			;cb7e   ; C = el registro de tono del canal (1, 3 o 5)
	cp 001h		;cb7f
	jr z,L_CB84		;cb81
	dec a			;cb83   ; el numero del canal (0, 2, 4)...
L_CB84:
	ld b,a			;cb84   ; ...en B
	bit 1,d		;cb85   ; bit 1 a 0: el tono, apagado
	call z,L_CBAA		;cb87
	bit 1,d		;cb8a   ; bit 1 a 1: encendido
	call nz,L_CBA6		;cb8c
	ld a,b			;cb8f   ; el bit del canal...
	rlca			;cb90   ; ...tres mas alla: el del ruido
	rlca			;cb91
	rlca			;cb92
	bit 0,d		;cb93   ; bit 0 a 0: el ruido, apagado
	call z,L_CBAA		;cb95
	bit 0,d		;cb98   ; bit 0 a 1: encendido
	call nz,L_CBA6		;cb9a
pon_mezclador:		; registro 7 del PSG = A (y su copia 0xD32D)
	ld (0d32dh),a		;cb9d   ; la copia
	ld e,a			;cba0
	ld a,007h		;cba1   ; registro 7
	jp 00093h		;cba3   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
L_CBA6:
	cpl			;cba6   ; el bit a cero (encendido)
	and e			;cba7
	ld e,a			;cba8
	ret			;cba9
L_CBAA:
	or e			;cbaa   ; el bit a uno (apagado)
	ld e,a			;cbab
	ret			;cbac
motor_sonido:		; una vez por cuadro: los tres canales
	ld a,(0d32dh)		;cbad   ; el registro 7, otra vez
	call pon_mezclador		;cbb0
	ld c,001h		;cbb3   ; C = 1: el registro de tono alto del canal A
	ld ix,0d300h		;cbb5   ; el canal A
	exx			;cbb9   ; los registros de recambio: B y DE
	ld b,003h		;cbba   ; tres canales de 15 bytes
	ld de,0000fh		;cbbc   ; 15 bytes por canal
L_CBBF:
	exx			;cbbf   ; el canal
	ld a,(ix+002h)		;cbc0   ; +2: el sonido
	or a			;cbc3   ; 0: nada
	jr nz,L_CBCB		;cbc4
	call calla_canal		;cbc6   ; calla
	jr L_CBCE		;cbc9
L_CBCB:
	call canal		;cbcb   ; lo hace sonar
L_CBCE:
	inc c			;cbce   ; el registro del canal siguiente
	inc c			;cbcf
	exx			;cbd0
	add ix,de		;cbd1   ; IX + 15
	djnz L_CBBF		;cbd3   ; los 3
	ret			;cbd5
canal:		; un canal: si acabo la nota, lee la siguiente
	ld a,(ix+002h)		;cbd6   ; el sonido
	and 0c0h		;cbd9   ; bits 6-7
	cp 0c0h		;cbdb   ; 0xC0: una musica
	jp z,caida		;cbdd
	dec (ix+000h)		;cbe0   ; los efectos: la cuenta
	ret nz			;cbe3   ; aun suena la nota
lee_nota:		; lee las ordenes del canal: 0xFE repite, 0xFF fin, 0x2x instrumento y duracion, 0x1x ruido, el resto nota
	ld l,(ix+003h)		;cbe4   ; la posicion
	ld h,(ix+004h)		;cbe7
	ld a,(hl)			;cbea   ; la orden
	cp 0feh		;cbeb   ; 0xFE: repetir
	jp z,repite		;cbed
	jp nc,calla_canal		;cbf0
	ld a,(ix+002h)		;cbf3   ; musica?
	and 0c0h		;cbf6
	cp 0c0h		;cbf8
	ld a,(hl)			;cbfa
	jp z,nota_musica		;cbfb
	and 0f0h		;cbfe   ; el nibble alto
	cp 020h		;cc00   ; 0x2x: instrumento y duracion
	jr nz,L_CC2E		;cc02
	ld a,(hl)			;cc04   ; +5: el instrumento
	ld (ix+005h),a		;cc05
	inc hl			;cc08
	ld a,(hl)			;cc09   ; +1: la duracion
	ld (ix+001h),a		;cc0a
	inc hl			;cc0d
	ld a,(ix+005h)		;cc0e   ; el instrumento
	cp 020h		;cc11   ; 0x20 justo: silencio
	jr nz,L_CC1A		;cc13
	dec hl			;cc15   ; la siguiente orden es la que se acaba de leer
	xor a			;cc16   ; volumen 0
	ld b,a			;cc17
	jr L_CC48		;cc18
L_CC1A:
	bit 3,a		;cc1a   ; bit 3: con envolvente
	jr z,L_CC2E		;cc1c
	ld a,(hl)			;cc1e   ; el periodo de la envolvente
	ld e,a			;cc1f
	ld a,00ch		;cc20   ; registro 12
	call 00093h		;cc22   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc hl			;cc25
	ld a,(hl)			;cc26   ; el byte bajo
	ld e,a			;cc27
	ld a,00bh		;cc28   ; registro 11
	call 00093h		;cc2a   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc hl			;cc2d
L_CC2E:
	ld a,(hl)			;cc2e   ; la orden siguiente
	and 0f0h		;cc2f
	cp 010h		;cc31   ; 0x1x: ruido
	jr nz,L_CC40		;cc33
	ld a,(hl)			;cc35   ; el periodo del ruido...
	and 00fh		;cc36
	add a,a			;cc38   ; ...por 2
	ld e,a			;cc39
	ld a,006h		;cc3a   ; registro 6
	call 00093h		;cc3c   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc hl			;cc3f
L_CC40:
	ld a,(hl)			;cc40   ; la nota: nibble alto el volumen...
	and 0f0h		;cc41
	ld b,a			;cc43
	xor (hl)			;cc44   ; ...nibble bajo, el periodo alto
	ld d,a			;cc45
	inc hl			;cc46
	ld e,(hl)			;cc47   ; y el periodo bajo
L_CC48:
	call avanza		;cc48   ; guarda la posicion
	ex de,hl			;cc4b   ; HL = el periodo
	call pon_tono		;cc4c   ; al PSG
	ld a,b			;cc4f   ; el volumen...
	rrca			;cc50
	rrca			;cc51
	rrca			;cc52
	rrca			;cc53
	ld h,a			;cc54   ; ...a H
	ld a,(ix+001h)		;cc55   ; la duracion...
	ld (ix+000h),a		;cc58   ; ...a la cuenta
	jr volumen		;cc5b   ; y el volumen al PSG
calla_canal:		; el canal sin sonido
	xor a			;cc5d   ; nada
	ld (ix+002h),a		;cc5e   ; +2: sin sonido
	ld h,a			;cc61   ; volumen 0
	ld (ix+005h),a		;cc62   ; +5: sin instrumento
	ld (ix+00ch),a		;cc65   ; +12
	jr volumen		;cc68
L_CC6A:
	dec (ix+009h)		;cc6a   ; la cuenta de la caida
L_CC6D:
	ld a,(ix+008h)		;cc6d   ; el volumen de ahora
	dec a			;cc70   ; uno menos
	ret m			;cc71   ; por debajo de 0: nada
	ld (ix+008h),a		;cc72   ; guardado
	ld h,a			;cc75   ; en H
volumen:		; pone el volumen del canal (registro 8-10, o la envolvente)
	call mezclador		;cc76   ; el mezclador del canal
	ld a,c			;cc79   ; el registro de volumen: 8 + canal
	rrca			;cc7a
	add a,088h		;cc7b
	ld d,a			;cc7d
	bit 3,(ix+005h)		;cc7e   ; bit 3: envolvente
	jr z,L_CC8D		;cc82
	ld e,h			;cc84   ; la forma de la envolvente (H)
	ld a,00dh		;cc85   ; registro 13
	call 00093h		;cc87   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,010h		;cc8a   ; volumen 16: por envolvente
	ld h,a			;cc8c
L_CC8D:
	ld a,d			;cc8d   ; el registro de volumen
	ld e,h			;cc8e   ; el volumen
	jp 00093h		;cc8f   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
caida:		; la caida de volumen de la nota
	dec (ix+000h)		;cc92   ; musica: la cuenta
	jp z,lee_nota		;cc95   ; acabo la nota: la siguiente
	dec (ix+009h)		;cc98   ; la cuenta de la caida
	ld a,(ix+009h)		;cc9b
	cp (ix+000h)		;cc9e   ; llega a la cuenta de la nota?
	jr nz,L_CC6A		;cca1   ; no: baja el volumen
	ld e,a			;cca3
	ld a,(ix+00eh)		;cca4   ; el volumen minimo
	cp e			;cca7   ; comparado con el de ahora
	ld a,e			;cca8
	jr nc,L_CC6D		;cca9   ; aun queda: baja
	ret			;ccab
nota_musica:		; la nota de una musica (canales con los bits 6-7 a 1)
	ld a,(hl)			;ccac   ; la orden de musica
	and 0f0h		;ccad
	cp 0d0h		;ccaf   ; 0xDx: la unidad de duracion
	ld a,(hl)			;ccb1
	jr nz,L_CCBB		;ccb2
	and 00fh		;ccb4   ; x
	ld (ix+00bh),a		;ccb6   ; +11
	inc hl			;ccb9
	ld a,(hl)			;ccba
L_CCBB:
	cp 0f0h		;ccbb   ; 0xFx: volumen y caida
	jr c,L_CCD7		;ccbd
	and 00fh		;ccbf   ; x
	ld (ix+007h),a		;ccc1   ; +7: el volumen
	inc hl			;ccc4
	ld a,(hl)			;ccc5   ; el byte siguiente
	and 0f0h		;ccc6
	rrca			;ccc8
	rrca			;ccc9
	rrca			;ccca
	rrca			;cccb
	ld (ix+00dh),a		;cccc   ; nibble alto: +13, cuando empieza la caida
	ld a,(hl)			;cccf
	and 00fh		;ccd0
	ld (ix+00eh),a		;ccd2   ; nibble bajo: +14, el volumen minimo
	inc hl			;ccd5
	ld a,(hl)			;ccd6
L_CCD7:
	cp 0e0h		;ccd7   ; 0xEx: octava o desafinado
	jr c,L_CCEC		;ccd9
	and 00fh		;ccdb
	bit 3,a		;ccdd   ; bit 3 a uno...
	jr z,L_CCE7		;ccdf
	ld (ix+00ch),a		;cce1   ; ...+12: desafina (periodo + 1)
	inc hl			;cce4
	jr nota_musica		;cce5   ; otra orden
L_CCE7:
	ld (ix+006h),a		;cce7   ; +6: la octava
	inc hl			;ccea
	ld a,(hl)			;cceb
L_CCEC:
	and 00fh		;ccec   ; la nota: nibble bajo, cuantas unidades dura
	ld b,a			;ccee
	ld a,(ix+00bh)		;ccef   ; la unidad
	jr z,L_CCF9		;ccf2   ; 0: una unidad
L_CCF4:
	add a,(ix+00bh)		;ccf4   ; por n
	djnz L_CCF4		;ccf7
L_CCF9:
	ld (ix+001h),a		;ccf9   ; +1: la duracion
	ld a,(hl)			;ccfc
	call avanza		;ccfd   ; guarda la posicion
	and 0f0h		;cd00   ; nibble alto: la nota (0-11; 12 silencio)
	rrca			;cd02
	rrca			;cd03
	rrca			;cd04
	rrca			;cd05
	ld b,a			;cd06
	sub 00ch		;cd07   ; 12: silencio (volumen 0)
	jr z,L_CD0E		;cd09
	ld a,(ix+007h)		;cd0b   ; si no, el volumen
L_CD0E:
	ld (ix+008h),a		;cd0e   ; +8: el de ahora
	ld d,a			;cd11
	ld e,(ix+001h)		;cd12   ; la duracion...
	ld (ix+000h),e		;cd15   ; ...a la cuenta
	ld a,(ix+00dh)		;cd18   ; + cuando empieza la caida
	add a,e			;cd1b
	ld (ix+009h),a		;cd1c   ; +9
	ld a,b			;cd1f
	ld hl,0cd5eh		;cd20   ; el periodo de la nota...
	call suma_hl		;cd23
	ld l,(hl)			;cd26   ; ...a HL
	ld h,000h		;cd27
	ld a,(ix+006h)		;cd29   ; la octava
	or a			;cd2c   ; 0: la mas alta
	jr z,pon_tono		;cd2d
	ld b,a			;cd2f
L_CD30:
	add hl,hl			;cd30   ; el periodo por 2, una vez por octava
	djnz L_CD30		;cd31
pon_tono:		; el periodo HL al tono del canal (registros 0-5 del PSG)
	ld a,(ix+00ch)		;cd33   ; desafinado?
	or a			;cd36
	jr z,L_CD3A		;cd37
	inc hl			;cd39   ; periodo + 1
L_CD3A:
	ld a,c			;cd3a   ; el registro alto del tono
	ld e,h			;cd3b   ; H
	call 00093h		;cd3c   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,c			;cd3f   ; el registro bajo
	dec a			;cd40
	ld e,l			;cd41   ; L
	call 00093h		;cd42   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,(ix+002h)		;cd45   ; musica?
	and 0c0h		;cd48
	cp 0c0h		;cd4a
	ret nz			;cd4c   ; no: ya esta
	ld h,d			;cd4d   ; el volumen
	ld a,002h		;cd4e   ; instrumento 2: tono
	ld (ix+005h),a		;cd50
	jp volumen		;cd53   ; el volumen al PSG
avanza:		; guarda HL + 1 como la posicion del canal
	inc hl			;cd56
	ld (ix+003h),l		;cd57   ; +3 y +4: la posicion
	ld (ix+004h),h		;cd5a
	ret			;cd5d

; ----------------------------------------------------------------------
; DATOS notas: el periodo de las 12 notas de la octava mas alta (se dobla una
;   vez por octava)
;   0xcd5e..0xcd68  (10 bytes)
DATA_notas:
	defb 06bh,065h,05fh,05ah,055h,050h,04ch,047h,043h,040h	; cd5e  ke_ZUPLGC@

; ----------------------------------------------------------------------
; DATOS tabla_sonidos: la direccion de las notas de cada sonido del menu
;   (suena_a), 24 entradas: el 0 (0x393C) no se pide nunca; el 1 en 0xCD98 (el
;   cursor), el 2 en 0xCDCD (juego elegido) y del 3 al 23, 0xCE02 (el fin:
;   calla el canal; el 0xD5 de callar es el 21)
;   0xcd68..0xcd98  (48 bytes)
DATA_tabla_sonidos:
	defb 03ch,039h,098h,0cdh,0cdh,0cdh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh	; cd68  <9..............
	defb 002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh	; cd78  ................
	defb 002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh,002h,0ceh	; cd88  ................

; ----------------------------------------------------------------------
; DATOS sonido_1: las notas del sonido 1 (mover el cursor), en el formato de
;   motor_sonido
;   0xcd98..0xcdcd  (53 bytes)
DATA_sonido_1:
	defb 022h,001h,0b0h,030h,0b0h,037h,0b0h,033h,0c0h,02fh,0c0h,029h,0b0h,025h,0a0h,021h	; cd98  "..0.7.3./.).%.!
	defb 090h,024h,080h,021h,060h,030h,060h,037h,060h,033h,060h,02fh,060h,029h,050h,025h	; cda8  .$.!`0`7`3`/`)P%
	defb 050h,021h,050h,024h,040h,030h,030h,037h,040h,02fh,030h,029h,030h,025h,030h,021h	; cdb8  P!P$@007@/0)0%0!
	defb 030h,024h,030h,021h,0ffh	; cdc8

; ----------------------------------------------------------------------
; DATOS sonido_2: las notas del sonido 2 (juego elegido)
;   0xcdcd..0xce02  (53 bytes)
DATA_sonido_2:
	defb 022h,001h,040h,0d8h,0a0h,0cfh,0c0h,0b0h,0c0h,094h,0c0h,06fh,0c0h,053h,0c0h,03eh	; cdcd  ".@........o.S.>
	defb 0c0h,02eh,0b0h,023h,080h,01ah,060h,0b0h,070h,094h,080h,06fh,090h,053h,080h,03eh	; cddd  ...#..`.p..o.S.>
	defb 070h,02eh,060h,023h,060h,01ah,050h,094h,050h,06fh,050h,053h,050h,03eh,040h,02eh	; cded  p.`#`.P.PoPSP>@.
	defb 040h,023h,030h,01ah,0ffh	; cdfd

; ----------------------------------------------------------------------
; DATOS fin: 0xFF: el fin (lo apuntan los sonidos del 3 al 23)
;   0xce02..0xce03  (1 bytes)
DATA_fin:
	defb 0ffh	; ce02

; ----------------------------------------------------------------------
; DATOS ret_4: ld a,4 / ret: lo que quita_lectura copia encima de
;   lee_proteccion
;   0xce03..0xce06  (3 bytes)
DATA_ret_4:
	defb 03eh,004h,0c9h	; ce03

; ======================================================================
; CODIGO 0xce06..0xce46  (64 bytes)
; ======================================================================


proteccion:		; lee_proteccion (A = 4: pasada) y la quita para las veces siguientes; con otro valor, la pantalla apagada
	call lee_proteccion		;ce06   ; la lectura (que no lee nada)
	cp 004h		;ce09   ; 4: pasada
	jr z,proteccion_ok		;ce0b   ; si
	jr proteccion_mal		;ce0d   ; si no, mal
proteccion_ok:		; pasada: se quita la lectura
	call quita_lectura		;ce0f   ; quita_lectura
	ret			;ce12
proteccion_mal:		; la proteccion no pasada: pantalla apagada
	call quita_lectura		;ce13   ; quita_lectura
	ld c,001h		;ce16
	ld b,000h		;ce18   ; registro 1 del VDP = 0: pantalla apagada
	call 00047h		;ce1a   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ret			;ce1d
quita_lectura:		; copia 0x27 bytes desde 0xCE03 encima de lee_proteccion: empieza a ser ld a,4 / ret
	ld hl,0ce03h		;ce1e   ; desde 0xCE03 (ld a,4 / ret y lo que sigue)
	ld de,lee_proteccion		;ce21   ; encima de lee_proteccion
	ld bc,00027h		;ce24   ; 0x27 bytes
	ldir		;ce27   ; copia
	ret			;ce29
lee_proteccion:		; prepara los registros para PHYDIO (la BIOS del disco, 0x0144): unidad 0, 1 sector, F9 (720 KB), el sector 14 a 0x8000; pero no llama a nada: un jr salta el byte de la ranura y vuelve con A = 4. El sector 14 no se lee nunca (en el Vol. 2 si: ver su lee_proteccion)
	push bc			;ce2a   ; guarda BC, DE, HL, IX e IY
	push de			;ce2b
	push hl			;ce2c
	push ix		;ce2d
	push iy		;ce2f
	ld a,(0fcc1h)		;ce31   ; la ranura de la ROM principal (EXPTBL)...
	ld (0ce46h),a		;ce34   ; ...en 0xCE46, el byte que salta el jr
	ld a,000h		;ce37   ; A = unidad 0
	ld b,001h		;ce39   ; B = 1 sector
	ld c,0f9h		;ce3b   ; C = 0xF9 (720 KB)
	ld e,00eh		;ce3d   ; E = 14...
	ld d,000h		;ce3f   ; ...D = 0: el sector 14
	ld hl,08000h		;ce41   ; HL = 0x8000, el destino
	jr $+3		;ce44   ; salta el byte de la ranura: no se llama a PHYDIO

; ----------------------------------------------------------------------
; DATOS ranura: la ranura de la ROM principal, la escribe lee_proteccion (y
;   nadie la lee)
;   0xce46..0xce47  (1 bytes)
DATA_ranura:
	defb 000h	; ce46

; ======================================================================
; CODIGO 0xce47..0xce89  (66 bytes)
; ======================================================================


proteccion_pasa:		; A = 4 y saca los registros
	ld a,004h		;ce47   ; A = 4: pasada
	pop iy		;ce49   ; saca IY, IX, HL, DE y BC
	pop ix		;ce4b
	pop hl			;ce4d
	pop de			;ce4e
	pop bc			;ce4f
	ret			;ce50
pinta_fuente:		; la fuente (0xCE89) en los patrones desde el 0x2080 (caracter 0x10) de los tres tercios
	call fuente_colores		;ce51   ; patrones a cero y los colores de 0 a 15
	ld de,0ce89h		;ce54   ; la fuente comprimida
	ld hl,02080h		;ce57
	call rle_tercios		;ce5a   ; en los tres tercios
	ld a,0f0h		;ce5d   ; y sus colores a 0xF0 (blanco)...
	ld hl,00080h		;ce5f
	ld bc,00158h		;ce62   ; 0x158 bytes: 43 caracteres
	jp filvrm_tercios		;ce65
fuente_colores:		; los patrones 0-15 a cero (tres tercios) y los colores de los caracteres 0-15 de 0 a 15, uno por caracter
	ld hl,02000h		;ce68   ; los patrones de los caracteres 0-15
	ld bc,00080h		;ce6b   ; 0x80 bytes
	xor a			;ce6e   ; a cero
	call filvrm_tercios		;ce6f
	ld hl,00000h		;ce72
	ld de,00008h		;ce75   ; de 8 en 8
	ld b,010h		;ce78   ; dieciseis grupos
L_CE7A:
	push bc			;ce7a
	ld bc,00008h		;ce7b   ; un caracter
	push hl			;ce7e
	call filvrm_tercios		;ce7f   ; del color A
	pop hl			;ce82
	add hl,de			;ce83
	inc a			;ce84   ; el color siguiente
	pop bc			;ce85
	djnz L_CE7A		;ce86   ; los dieciseis
	ret			;ce88

; ----------------------------------------------------------------------
; DATOS fuente: la fuente del menu, comprimida (rle_vram)
;   0xce89..0xcfab  (290 bytes)
DATA_fuente:
	defb 08bh,000h,01ch,022h,063h,063h,063h,022h,01ch,000h,018h,038h,004h,018h,0c9h,07eh	; ce89  ..."ccc"...8...~
	defb 000h,03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h,00eh,003h,063h,03eh	; ce99  .>c..<p..>c...c>
	defb 000h,00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh,063h,003h,063h,03eh	; cea9  ...6ff....`~c.c>
	defb 000h,03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,018h,018h,018h	; ceb9  .>c`~cc>..c.....
	defb 000h,03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h,03fh,003h,063h,03eh	; cec9  .>cc>cc>.>cc?.c>
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,028h,000h,004h,000h,001h,07eh,004h,000h	; ced9  <B....B<(....~..
	defb 0c1h,01ch,036h,063h,063h,07fh,063h,063h,000h,07eh,063h,063h,07eh,063h,063h,07eh	; cee9  ..6cc.cc.~cc~cc~
	defb 000h,03eh,063h,060h,060h,060h,063h,03eh,000h,07ch,066h,063h,063h,063h,066h,07ch	; cef9  .>c```c>.|fcccf|
	defb 000h,07fh,060h,060h,07eh,060h,060h,07fh,000h,07fh,060h,060h,07eh,060h,060h,060h	; cf09  ..``~``...``~```
	defb 000h,03eh,063h,060h,067h,063h,063h,03fh,000h,063h,063h,063h,07fh,063h,063h,063h	; cf19  .>c`gcc?.ccc.ccc
	defb 000h,03ch,005h,018h,083h,03ch,000h,01fh,004h,006h,08bh,066h,03ch,000h,063h,066h	; cf29  .<...<.....f<.cf
	defb 06ch,078h,07ch,06eh,067h,000h,006h,060h,093h,07fh,000h,063h,077h,07fh,07fh,06bh	; cf39  lx|ng..`...cw..k
	defb 063h,063h,000h,063h,073h,07bh,07fh,06fh,067h,063h,000h,03eh,005h,063h,0a3h,03eh	; cf49  cc.cs{.ogc.>.c.>
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h,000h,03eh,063h,063h,063h,06fh,066h,03dh	; cf59  .~ccc~``.>cccof=
	defb 000h,07eh,063h,063h,062h,07ch,066h,063h,000h,03eh,063h,060h,03eh,003h,063h,03eh	; cf69  .~ccb|fc.>c`>.c>
	defb 000h,07eh,006h,018h,001h,000h,006h,063h,082h,03eh,000h,004h,063h,0a3h,036h,01ch	; cf79  .~.....c.>..c.6.
	defb 008h,000h,063h,063h,06bh,06bh,07fh,077h,022h,000h,063h,076h,03ch,01ch,01eh,037h	; cf89  ..cckk.w".cv<..7
	defb 063h,000h,066h,066h,07eh,03ch,018h,018h,018h,000h,07fh,007h,00eh,01ch,038h,070h	; cf99  c.ff~<........8p
	defb 07fh,000h	; cfa9

; ----------------------------------------------------------------------
; DATOS restos: 6 bytes tras el final de la fuente (su 0 de fin esta en
;   0xCFAA) que ningun puntero nombra
;   0xcfab..0xcfb1  (6 bytes)
DATA_restos:
	defb 078h,020h,078h,040h,068h,060h	; cfab

; ----------------------------------------------------------------------
; DATOS ceros: a cero hasta el final del cargador
;   0xcfb1..0xd100  (335 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cfb1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cfc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cfd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cfe1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cff1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d001  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d011  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d021  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d031  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d041  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d051  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d061  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d071  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d081  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d091  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0f1  ...............
