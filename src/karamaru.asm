; ==========================================================================
; Karamaru Chindou-chuu - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB", sin INIT (0000), la rutina de los CALL (0x8010), sin
;   DEVICE y el programa en BASIC (0xBE00)
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h	; 8000
	defw 00000h,08010h,00000h,0be00h	; 8002  -> 0x0000 llamada 0x0000 DATA_antes_del_basic
	defb 000h,000h,000h,000h,000h,000h	; 800a

; ======================================================================
; CODIGO 0x8010..0x8054  (68 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS ORDENES NUEVAS DEL BASIC =====
; ----------------------------------------------------------------------
llamada:		; STATEMENT: el BASIC viene aqui con cada CALL. Busca el nombre, recoge los parametros y salta a su rutina
	push hl			;8010   ; por donde va el programa
	ld c,008h		;8011   ; cuatro nombres, a dos bytes cada uno en la tabla
	ld hl,08091h		;8013   ; los nombres
busca_nombre:
	ld de,0fd89h		;8016   ; PROCNM: el nombre que ha encontrado el BASIC
busca_letra:
	ld a,(de)			;8019   ; la del BASIC
	cp (hl)			;801a   ; es la misma letra?
	jr nz,busca_siguiente		;801b
	and a			;801d   ; y el 0 del final?
	jr z,encontrada		;801e   ; es esta
	inc de			;8020
	inc hl			;8021
	jr busca_letra		;8022   ; la siguiente
busca_siguiente:
	ld a,(hl)			;8024   ; hasta el 0 de este nombre
	and a			;8025
	inc hl			;8026
	jr nz,busca_siguiente		;8027
	dec c			;8029   ; dos menos
	dec c			;802a
	jr nz,busca_nombre		;802b   ; quedan nombres
	pop hl			;802d   ; no es de las nuestras
	scf			;802e   ; acarreo: el BASIC sigue buscando, y dara el error
	ret			;802f
encontrada:
	ld hl,080b1h		;8030   ; el final de la tabla de direcciones
	and a			;8033   ; para restar sin acarreo
	sbc hl,bc		;8034   ; menos lo que faltaba: la suya
	ld a,(hl)			;8036   ; su direccion
	inc hl			;8037
	ld h,(hl)			;8038
	ld l,a			;8039
	ex (sp),hl			;803a   ; a la pila, y el puntero del programa de vuelta
	call recoge_parametros		;803b   ; los parametros, a 0xEAE2
	ex (sp),hl			;803e   ; el puntero, a la pila otra vez
	ld de,vuelve_al_basic		;803f   ; por donde vuelve
	push de			;8042   ; debajo de la rutina
	push hl			;8043   ; y encima, la rutina
	ld hl,0eae2h		;8044   ; los parametros del CALL
	ei			;8047   ; las interrupciones, abiertas
	ret			;8048   ; a la rutina
vuelve_al_basic:
	pop hl			;8049   ; por donde sigue el programa
	and a			;804a   ; sin acarreo: atendida
	ret			;804b
recoge_parametros:		; Lo que va entre parentesis: valores hasta el punto y coma, y desde ahi las variables donde dejar los resultados. Dos bytes cada uno, en 0xEAE2. Las ordenes de este programa solo llevan variables
	dec hl			;804c   ; un caracter atras
	rst 10h			;804d   ; CHRGTR: el siguiente que no sea un espacio
	ret z			;804e   ; no lleva parametros
	ld ix,0eae2h		;804f   ; los parametros del CALL
	rst 8			;8053   ; SYNCHR: tiene que venir un "("

; ----------------------------------------------------------------------
; DATOS parentesis: La letra "(" que comprueba el rst 8 de 0x8053
;   0x8054..0x8055  (1 bytes)
DATA_parentesis:
	defb 028h	; 8054

; ======================================================================
; CODIGO 0x8055..0x8091  (60 bytes)
; ======================================================================


parametro:
	cp 03bh		;8055   ; un ";"?
	jr z,parametro_variables		;8057
	cp 029h		;8059   ; o el final?
	jr z,parametros_fin		;805b
parametro_valor:
	call 0542fh		;805d   ; FRMQNT de la ROM del BASIC: calcula la expresion, y la da entera en DE
	ld (ix+000h),e		;8060   ; guardada
	ld (ix+001h),d		;8063   ; el byte alto
	inc ix		;8066
	inc ix		;8068
	ld a,(hl)			;806a
	cp 02ch		;806b   ; otro mas?
	jr nz,parametro		;806d
	rst 10h			;806f   ; se salta la coma
	jr parametro_valor		;8070
parametro_variables:
	rst 10h			;8072   ; se salta el punto y coma
parametro_variable:
	cp 029h		;8073   ; el final?
	jr z,parametros_fin		;8075
parametro_direccion:
	call 05ea4h		;8077   ; PTRGET de la ROM del BASIC: donde esta la variable
	ld (ix+000h),e		;807a   ; su direccion
	ld (ix+001h),d		;807d   ; el byte alto
	inc ix		;8080
	inc ix		;8082
	ld a,(hl)			;8084
	cp 02ch		;8085   ; otra mas?
	jr nz,parametro_variable		;8087
	rst 10h			;8089   ; se salta la coma
	jr parametro_direccion		;808a
parametros_fin:
	rst 10h			;808c   ; lo que hay detras del ")"
	ret z			;808d   ; nada mas: bien
	jp 04055h		;808e   ; sobra algo: "Syntax error"

; ----------------------------------------------------------------------
; DATOS n_ordenes: Los cuatro nombres, acabados en 0: PRGTOP, JPGET, TITLE e
;   IDLE
;   0x8091..0x80a9  (24 bytes)
DATA_n_ordenes:
	defb 050h,052h,047h,054h,04fh,050h,000h,04ah,050h,047h,045h,054h,000h,054h,049h,054h	; 8091  PRGTOP.JPGET.TIT
	defb 04ch,045h,000h,049h,044h,04ch,045h,000h	; 80a1  LE.IDLE.

; ----------------------------------------------------------------------
; DATOS t_ordenes: Y sus rutinas, en el mismo orden
;   0x80a9..0x80b1  (8 bytes)
DATA_t_ordenes:
	defw 080b1h,0810dh,08129h,081f5h	; 80a9  -> c_prgtop c_jpget c_title c_idle

; ======================================================================
; CODIGO 0x80b1..0x814d  (156 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== CALL PRGTOP: EL ARRANQUE =====
; ----------------------------------------------------------------------
c_prgtop:		; Comprueba la ROM, prepara el VDP, cuelga la interrupcion y borra la RAM
	ld hl,0bfffh		;80b1   ; del ultimo byte hacia atras
	xor a			;80b4   ; la suma, a cero
suma_rom:
	add a,(hl)			;80b5   ; todos sumados tienen que dar 0. El ultimo de la ROM, C3, esta para eso
	dec hl			;80b6
	push af			;80b7   ; guarda la suma mientras mira
	ld a,h			;80b8   ; ya por debajo de 0x8000?
	cp 07fh		;80b9
	jr z,suma_rom_fin		;80bb
	pop af			;80bd
	jr suma_rom		;80be   ; el anterior
suma_rom_fin:
	pop af			;80c0
	jr z,arranca		;80c1   ; da 0: esta entera
	ld b,080h		;80c3   ; si no, 128 pitidos
pitidos:
	push bc			;80c5
	call 000c0h		;80c6   ; BIOS BEEP - Generates beep
	pop bc			;80c9   ; los que faltan
	djnz pitidos		;80ca
arranca:
	xor a			;80cc
	ld (0f3deh),a		;80cd   ; CNSDFG: sin la linea de las teclas de funcion
	dec a			;80d0   ; FF
	ld (0fca9h),a		;80d1   ; CSRSW: el cursor, siempre a la vista
	ld bc,0000ah		;80d4   ; diez bytes
	ld de,0f3c7h		;80d7   ; T32..GRP: donde pondra las tablas el SCREEN 2 del BASIC
	ld hl,09650h		;80da   ; las suyas: nombres en 0x3800 y sprites en 0x1800
	ldir		;80dd   ; copiadas
	ld a,0c3h		;80df   ; un jp
	ld (0fd9fh),a		;80e1   ; H.TIMI: cada interrupcion
	ld hl,092d4h		;80e4   ; a la nuestra
	ld (0fda0h),hl		;80e7   ; la direccion del jp
	call 00090h		;80ea   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	ld bc,00adah		;80ed   ; 2.778 bytes
	ld hl,0e005h		;80f0   ; desde aqui, la RAM del juego
	call a_cero		;80f3   ; a cero
	ld a,003h		;80f6   ; tres vidas
	ld (0e302h),a		;80f8   ; las vidas
	call hay_bola		;80fb   ; hay una bola conectada?
	ld a,000h		;80fe   ; 0: no
	jr c,sin_bola		;8100
	dec a			;8102   ; FF: si
sin_bola:
	ld (0e037h),a		;8103   ; si hay una bola (trackball) en el puerto 2
	ld bc,0e201h		;8106   ; R#1: sprites de 16 x 16 y pantalla encendida
	call 00047h		;8109   ; BIOS WRTVDP - Writes data in the VDP-register
	ret			;810c

; ----------------------------------------------------------------------
; ===== CALL JPGET: EL SIGUIENTE PUNTO DEL MAPA =====
; ----------------------------------------------------------------------
c_jpget:		; CALL JPGET (;X,Y): el punto que toca del contorno de Japon. El programa en BASIC los une con LINE
	call calla		;810d   ; sin musica mientras dibuja
	ld hl,(0eae0h)		;8110   ; por donde va leyendo el contorno
	ex de,hl			;8113   ; en DE
	ld hl,(0eae2h)		;8114   ; la primera variable: la X
	call pasa_un_byte		;8117   ; la deja en la variable
	ex de,hl			;811a
	ld hl,(0eae4h)		;811b   ; la segunda: la Y
pasa_un_byte:		; Un byte del contorno a una variable entera del BASIC
	ld a,(de)			;811e   ; el dato
	ld (hl),a			;811f   ; el byte bajo
	inc hl			;8120   ; las variables enteras son de dos bytes
	ld (hl),000h		;8121   ; y el alto, a cero
	inc de			;8123   ; el siguiente
	ex de,hl			;8124
	ld (0eae0h),hl		;8125   ; por donde va leyendo el contorno
	ret			;8128

; ----------------------------------------------------------------------
; ===== CALL TITLE: LA PORTADA =====
; ----------------------------------------------------------------------
c_title:		; Pinta la portada y espera 255 cuadros o un boton
	ld a,0ffh		;8129   ; 255 cuadros
	ld (0e30eh),a		;812b   ; cuenta atras de la escena
portada_cuadro:
	call calla		;812e   ; sin musica
	ld a,(0e301h)		;8131   ; aviso: ha pasado un cuadro
	and a			;8134
	jr z,portada_cuadro		;8135   ; hasta que pase un cuadro
	call portada_paso		;8137   ; uno
	push af			;813a   ; guarda el acarreo
	xor a			;813b
	ld (0e301h),a		;813c   ; atendido
	pop af			;813f
	jr nc,portada_cuadro		;8140   ; acarreo: se acabo la portada
	xor a			;8142   ; el juego, desde el principio
	ld (0e310h),a		;8143   ; en que parte va el juego
	ret			;8146
portada_paso:
	ld a,(0e310h)		;8147   ; en que parte va el juego
	call salta		;814a   ; salta segun el numero

; ----------------------------------------------------------------------
; DATOS t_portada: 0: pintarla. 1: esperar
;   0x814d..0x8151  (4 bytes)
DATA_t_portada:
	defw 08151h,081e1h	; 814d  -> portada_pinta portada_espera

; ======================================================================
; CODIGO 0x8151..0x8219  (200 bytes)
; ======================================================================


portada_pinta:
	ld hl,03800h		;8151   ; la tabla de nombres
	ld bc,00300h		;8154   ; entera
	xor a			;8157   ; en blanco
	call 00056h		;8158   ; BIOS FILVRM - Fills VRAM with value
	ld a,0f4h		;815b   ; blanco sobre azul
	call letras		;815d   ; las letras de la BIOS
	ld hl,0b684h		;8160   ; los dibujos del titulo
	ld de,0e38ch		;8163   ; el punto del mapa: Y, X, dibujo y color
	push de			;8166   ; se guarda para luego
	ld bc,001d0h		;8167   ; 58 casillas
	ldir		;816a   ; a la RAM
	pop hl			;816c
	ld de,00008h		;816d   ; desde la casilla 1
	ld bc,001d8h		;8170   ; los tres tercios
	call tres_tercios		;8173   ; las casillas del titulo
	ld hl,0b854h		;8176   ; sus colores, comprimidos
	ld de,0e38ch		;8179   ; el punto del mapa: Y, X, dibujo y color
	push de			;817c
portada_color:
	ld a,(hl)			;817d
	and a			;817e   ; un 0: el final
	jr z,portada_letras		;817f
	ld b,a			;8181   ; cuantas veces
	inc hl			;8182
	ld a,(hl)			;8183   ; que color
	inc hl			;8184
portada_color_mas:
	ld (de),a			;8185
	inc de			;8186
	djnz portada_color_mas		;8187
	jr portada_color		;8189
portada_letras:
	pop hl			;818b
	ld de,02008h		;818c   ; los colores
	ld bc,001d8h		;818f   ; 59 casillas de colores
	call tres_tercios		;8192
	ld hl,094eah		;8195   ; donde va cada casilla
	ld de,038c8h		;8198   ; "KARA" y el kanji de maru, en 15 x 3
	ld bc,00f03h		;819b
	call pon_bloque		;819e
	ld de,0394eh		;81a1   ; "chindouchuu" en tres kanji, 9 x 3
	ld bc,00903h		;81a4
	call pon_bloque		;81a7
	ld de,039cah		;81aa   ; "(C) HAL  1984"
	ld b,00bh		;81ad
	call pon_fila		;81af
	ld de,03a10h		;81b2   ; "BY "
	ld b,003h		;81b5
	call pon_fila		;81b7
	ld de,03a13h		;81ba   ; "KATSUHIKO.K"
	ld b,00bh		;81bd
	call pon_fila		;81bf
	ld de,03a33h		;81c2   ; "NORICO.Y"
	ld b,008h		;81c5
	call pon_fila		;81c7
	ld de,03a53h		;81ca   ; "ISAO.D"
	ld b,006h		;81cd
	call pon_fila		;81cf
	ld de,03a88h		;81d2   ; "1 PLAYER ONLY"
	ld b,00fh		;81d5
	call pon_fila		;81d7
	ld a,001h		;81da   ; ahora, a esperar
	ld (0e310h),a		;81dc   ; en que parte va el juego
	and a			;81df   ; sin acarreo: sigue
	ret			;81e0
portada_espera:
	ld hl,0e30eh		;81e1   ; cuenta atras de la escena
	dec (hl)			;81e4   ; un cuadro menos
	jr z,portada_fin		;81e5   ; se acabo: a la demostracion
	call juega_alguien		;81e7   ; o han pulsado?
	jr nz,portada_fin		;81ea   ; han pulsado: a jugar
	ret			;81ec
portada_fin:
	scf			;81ed   ; acarreo: fuera
contorno_al_principio:		; JPGET volvera a dar el mapa desde el primer punto
	ld hl,0ac8eh		;81ee   ; el contorno de Japon
	ld (0eae0h),hl		;81f1   ; por donde va leyendo el contorno
	ret			;81f4

; ----------------------------------------------------------------------
; ===== CALL IDLE: EL JUEGO =====
; ----------------------------------------------------------------------
c_idle:		; CALL IDLE (;A,B): el juego entero, cuadro a cuadro. Solo vuelve al BASIC con A=1 (a la portada), con A=0 (las 47 visitadas: a dibujar el mapa otra vez) o con un punto (A,B) para que PAINT coloree la provincia
	ld a,(0e301h)		;81f5   ; ha pasado un cuadro?
	and a			;81f8
	jr z,c_idle		;81f9   ; hasta que pase
	ld hl,0e314h		;81fb   ; han pulsado en la demostracion?
	ld a,(hl)			;81fe   ; a cero si no
	and a			;81ff
	jr z,juego_cuadro		;8200
	inc (hl)			;8202   ; ya no
	ld hl,00000h		;8203   ; el juego, desde la primera parte
	ld (0e310h),hl		;8206   ; en que parte va el juego
juego_cuadro:
	call juego_parte		;8209   ; la parte que toca
	xor a			;820c
	ld (0e301h),a		;820d   ; atendido
	jp c_idle		;8210   ; y vuelta
juego_parte:
	ld a,(0e310h)		;8213   ; en que parte va el juego
	call salta		;8216   ; salta segun el numero

; ----------------------------------------------------------------------
; DATOS t_partes: 0 la pantalla del mapa, 1 elegir la salida, 2 sortear el
;   destino, 3 el despegue, 4 el vuelo, 5 la llegada o el golpe, 6 el final
;   0x8219..0x8227  (14 bytes)
DATA_t_partes:
	defw 08227h,083c5h,08479h,0856fh,08752h,08942h,08bc2h	; 8219

; ======================================================================
; CODIGO 0x8227..0x857d  (854 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PARTE 0: LA PANTALLA DEL MAPA =====
; ----------------------------------------------------------------------
parte_mapa:		; Pinta todo lo que rodea al mapa, monta los dibujos de Karamaru y de las aguilas, y pone el punto en Tokio
	call calla		;8227   ; callado
	ld a,001h		;822a   ; la que viene: elegir la salida
	ld (0e310h),a		;822c   ; en que parte va el juego
	xor a			;822f
	ld (0e31eh),a		;8230   ; ningun sonido
	call borra_hueco		;8233   ; borra el hueco de la izquierda
	xor a			;8236
	ld hl,03ab6h		;8237   ; diez casillas mas, abajo
	ld bc,0000ah		;823a
	call 00056h		;823d   ; BIOS FILVRM - Fills VRAM with value
	call juega_alguien		;8240   ; en la demostracion no se explica nada
	jr z,mapa_dibujos		;8243
	ld hl,095d9h		;8245   ; las instrucciones
	ld de,03883h		;8248   ; "START POINT"
	ld b,00bh		;824b
	call pon_fila		;824d
	ld de,038aah		;8250   ; "SELECT"
	ld b,006h		;8253
	call pon_fila		;8255
	ld de,038c3h		;8258   ; "USE"
	ld b,003h		;825b
	call pon_fila		;825d
	ld de,038e3h		;8260   ; "JOY STICK"
	ld b,009h		;8263
	call pon_fila		;8265
	ld de,03907h		;8268   ; "OR CURSOL", asi escrito
	ld b,009h		;826b
	call pon_fila		;826d
	ld de,03945h		;8270   ; "GAME START"
	ld b,00ah		;8273
	call pon_fila		;8275
	ld de,03963h		;8278   ; "ATTACK OR SPACE"
	ld b,00fh		;827b
	call pon_fila		;827d
mapa_dibujos:
	xor a			;8280
	ld bc,00080h		;8281   ; ocho casillas de dos letras
	push bc			;8284
	ld hl,00300h		;8285   ; el nombre del destino, en blanco
	call 00056h		;8288   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;828b
	ld hl,00400h		;828c   ; y el de su capital
	xor a			;828f
	call 00056h		;8290   ; BIOS FILVRM - Fills VRAM with value
	ld hl,00105h		;8293   ; cada 5 cuadros, y hacia arriba
	ld (0e327h),hl		;8296   ; cada cuantos cuadros avanza
	call letras_azules		;8299   ; blanco sobre azul claro
	ld hl,0e38ch		;829c   ; el punto del mapa: Y, X, dibujo y color
	push hl			;829f
	ld de,0af70h		;82a0   ; los colores de las casillas 1 a 16
	call colores_varios		;82a3   ; los monta
	ld bc,00080h		;82a6
	pop hl			;82a9
	push de			;82aa
	ld de,02008h		;82ab   ; en su sitio, tres veces
	call tres_tercios		;82ae   ; los pone
	pop de			;82b1   ; y otros 96, que no copia nadie a la pantalla: se pisan ahora mismo
	ld hl,0e38ch		;82b2   ; el punto del mapa: Y, X, dibujo y color
	push hl			;82b5
	call colores_varios		;82b6
	pop hl			;82b9
	ld a,044h		;82ba   ; azul entero
	ld hl,0e38ch		;82bc   ; el punto del mapa: Y, X, dibujo y color
	ld bc,00008h		;82bf
	push hl			;82c2
	push bc			;82c3
	call rellena		;82c4
	pop bc			;82c7
	pop hl			;82c8
	ld de,02080h		;82c9   ; la casilla 16: el cielo
	call tres_tercios		;82cc
	ld hl,0af9eh		;82cf   ; las casillas 4 a 15
	ld de,00020h		;82d2
	ld bc,00060h		;82d5
	call tres_tercios		;82d8
	ld hl,0e3ffh		;82db   ; las alas, primera postura
	ld bc,006e0h		;82de   ; 1.760 bytes
	call a_cero		;82e1   ; en blanco
	ld hl,0a875h		;82e4   ; los dibujos comprimidos de Karamaru
	push hl			;82e7   ; la direccion, para despues
	ld de,01820h		;82e8   ; 32 bytes tal cual, sin descomprimir, en el sprite 4. Ese sprite no se usa nunca: sobra
	ld bc,00020h		;82eb
	call 0005ch		;82ee   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;82f1
	ld de,0e3ffh		;82f2   ; las alas, primera postura
	ld b,004h		;82f5   ; dos posturas de las alas, y dos capas de cada una
monta_alas:
	push bc			;82f7
	push de			;82f8
	ld c,00ch		;82f9   ; tres dibujos: arriba, en diagonal y de lado
	call descomprime		;82fb   ; los descomprime
	pop bc			;82fe   ; donde empieza esta postura
	push hl			;82ff
	ld hl,00040h		;8300   ; los otros cinco salen de estos: del reves
	call del_reves		;8303   ; el segundo dibujo
	ld hl,00020h		;8306
	call del_reves		;8309   ; y el primero
	ld hl,00080h		;830c
	push bc			;830f
	call en_espejo		;8310   ; el de arriba a la izquierda...
	pop bc			;8313
	ld hl,00060h		;8314   ; y en espejo
	push bc			;8317
	call en_espejo		;8318   ; el de la izquierda...
	pop bc			;831b
	ld hl,00040h		;831c
	call en_espejo		;831f   ; y el que queda
	pop hl			;8322
	pop bc			;8323
	djnz monta_alas		;8324   ; la capa que sigue
	ld c,018h		;8326   ; seis dibujos mas: posado, estrellado y dos nubes
	call descomprime		;8328   ; los descomprime detras
	ld b,002h		;832b   ; las aguilas: dos posturas de las alas
monta_aguila:
	push bc			;832d
	push hl			;832e
	ld bc,00040h		;832f   ; dos dibujos tal cual: arriba y a la izquierda
	ldir		;8332   ; 32 bytes por dibujo
	pop bc			;8334
	push hl			;8335
	ld hl,00020h		;8336   ; abajo: el primero del reves
	call del_reves		;8339   ; hacia abajo
	pop bc			;833c
	push bc			;833d
	ld hl,00000h		;833e   ; a la derecha: el segundo en espejo
	call en_espejo		;8341   ; hacia la derecha
	pop hl			;8344
	pop bc			;8345
	djnz monta_aguila		;8346   ; la otra postura
	ld c,01ch		;8348   ; y siete mas: el rodillo, el avion y el guia
	call descomprime		;834a   ; los descomprime detras
	ld a,0e0h		;834d   ; tres puntos en cada una de las tres filas de arriba
	ld (de),a			;834f   ; el punto del mapa, que no esta en la ROM: se hace aqui
	inc de			;8350
	ld (de),a			;8351
	inc de			;8352
	ld (de),a			;8353
	ld hl,0e87fh		;8354   ; las nubes y lo que sigue
	ld de,01840h		;8357   ; desde el sprite 8
	ld bc,00280h		;835a
	call 0005ch		;835d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0ab0eh		;8360   ; los fuegos y las dos caras de la nube enfadada
	ld de,01ae0h		;8363   ; en los sprites 5C, 60 y 64
	ld bc,00060h		;8366
	call 0005ch		;8369   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,01bc0h		;836c   ; el sprite 78
	ld bc,00020h		;836f
	ld a,0ffh		;8372   ; todo lleno: tapa
	call 00056h		;8374   ; BIOS FILVRM - Fills VRAM with value
	call pon_posado		;8377   ; Karamaru posado, en el 50 y el 54
	ld hl,0e38ch		;837a   ; el punto del mapa: Y, X, dibujo y color
	push hl			;837d
	ld bc,0006bh		;837e   ; 107 bytes
	ld a,0d1h		;8381   ; D1: escondidos
	call rellena		;8383   ; las rellena
	pop de			;8386
	ld hl,09580h		;8387   ; el punto, en Tokio
	ld c,004h		;838a
	ldir		;838c   ; los cuatro bytes del punto
	ld hl,09590h		;838e   ; el hueco de los nombres
	ld de,03873h		;8391   ; arriba a la derecha
	ld bc,00805h		;8394
	call pon_bloque		;8397
	ld de,03a97h		;839a   ; y otro abajo, para la provincia que hay debajo
	ld bc,00802h		;839d
	call pon_bloque		;83a0
	ld de,03833h		;83a3   ; "TARGET"
	ld b,006h		;83a6
	call pon_fila		;83a8
	ld a,(0e302h)		;83ab   ; las vidas
	call pon_vidas		;83ae   ; las vidas, abajo a la derecha
	ret			;83b1
calla:		; Las tres voces, al final de lo suyo
	ld hl,0e00eh		;83b2   ; la voz A: cuanto mide
	call calla_voz		;83b5   ; la A
	ld hl,0e01ch		;83b8   ; la voz B: cuanto mide
	call calla_voz		;83bb   ; la B
	ld hl,0e02ah		;83be   ; la voz C: cuanto mide
calla_voz:
	ld a,(hl)			;83c1   ; lo que mide
	inc hl			;83c2   ; por donde va
	ld (hl),a			;83c3   ; = lo que mide: se ha acabado
	ret			;83c4

; ----------------------------------------------------------------------
; ===== PARTE 1: ELEGIR LA SALIDA =====
; ----------------------------------------------------------------------
parte_salida:		; El punto se mueve por el mapa con los cursores; el boton empieza, si debajo hay una provincia
	ld hl,0e89fh		;83c5   ; una marca por provincia visitada
	ld bc,00030h		;83c8   ; 48 marcas
	call a_cero		;83cb   ; ninguna visitada
	call calla		;83ce   ; callado
	call juega_alguien		;83d1
	jr z,salida_elegida		;83d4   ; en la demostracion sale de Tokio sin preguntar
	xor a			;83d6
	ld (0e316h),a		;83d7   ; ninguna visitada
	ld hl,0e32fh		;83da   ; cuenta para mover las alas
	ld a,(hl)			;83dd
	dec (hl)			;83de   ; la cuenta atras
	and a			;83df   ; un paso cada once cuadros
	ret nz			;83e0
	ld (hl),00ah		;83e1   ; otra vez a contar
	ld a,(0e30dh)		;83e3   ; lo que pide el jugador: direccion y boton
	ld b,a			;83e6
	and 0f0h		;83e7   ; el boton?
	jr nz,salida_elegida		;83e9   ; pulsado: a volar
	ld a,b			;83eb   ; la direccion
	and a			;83ec   ; ninguna direccion
	jr z,salida_ensena		;83ed
	ld de,09658h		;83ef   ; los pasos de las ocho direcciones
salida_direccion:
	inc de			;83f2   ; dos bytes por direccion
	inc de			;83f3
	djnz salida_direccion		;83f4   ; el de esta
	ld hl,0e38ch		;83f6   ; el punto del mapa: Y, X, dibujo y color
	ld a,(de)			;83f9   ; lo que baja
	add a,(hl)			;83fa   ; la Y nueva, a prueba
	cp 007h		;83fb   ; no por encima de la linea 7
	jr c,salida_x		;83fd
	cp 0b8h		;83ff   ; ni por debajo de la 183
	jr nc,salida_x		;8401
	ld (hl),a			;8403   ; la Y nueva
salida_x:
	inc hl			;8404
	inc de			;8405
	ld a,(de)			;8406   ; lo que va a la derecha
	add a,(hl)			;8407   ; la X nueva, a prueba
	cp 090h		;8408   ; no mas a la izquierda de 144
	jr c,salida_ensena		;840a
	cp 0f8h		;840c   ; ni mas a la derecha de 247
	jr nc,salida_ensena		;840e
	ld (hl),a			;8410   ; la X nueva
salida_ensena:
	call busca_provincia		;8411   ; que hay debajo?
	call pon_nombre_debajo		;8414   ; su nombre
	jp pon_sprites		;8417   ; el punto
salida_elegida:
	call calla		;841a
	call busca_provincia		;841d   ; que hay debajo?
	ret c			;8420   ; mar: no vale
	dec hl			;8421   ; al principio de la ficha
	dec hl			;8422
	ld e,(hl)			;8423   ; la Y del centro
	inc hl			;8424
	ld d,(hl)			;8425   ; la X
	ld h,e			;8426   ; con decimales
	ld l,000h		;8427
	ld (0e329h),hl		;8429   ; donde esta en el mapa, la Y con decimales
	ld h,d			;842c
	ld (0e32bh),hl		;842d   ; donde esta en el mapa, la X con decimales
	call contorno_al_principio		;8430   ; el mapa, para la vez que viene
	ld a,005h		;8433   ; la musica de la salida
	ld (0e31dh),a		;8435   ; que musica toca al salir
	ld a,00fh		;8438
	ld (0e315h),a		;843a   ; 15 sorteos ya gastados
	ld hl,0e310h		;843d   ; en que parte va el juego
	inc (hl)			;8440   ; la que viene: sortear el destino
	call suma_vuelta		;8441   ; una vuelta mas
	call juega_alguien		;8444
	jr nz,salida_prepara		;8447   ; jugando
	xor a			;8449   ; en la demostracion no cuenta
	ld (0e303h),a		;844a   ; la vuelta por la que va
	ret			;844d
salida_prepara:
	ld hl,0967ah		;844e   ; Karamaru, posado
	ld de,0e333h		;8451   ; en la pagina de tierra
	ld bc,00008h		;8454
	ldir		;8457   ; a la RAM
	call siguiente_es		;8459   ; el letrero de "SIGUIENTE"
	ld hl,00000h		;845c   ; ninguna visitada
	ld (0e317h),hl		;845f   ; las visitadas, en dos cifras
	xor a			;8462
	ld (0e309h),a		;8463   ; el paisaje de montes
	inc a			;8466
	call pon_alas		;8467   ; las alas, hacia arriba
	ld hl,094c2h		;846a   ; el primer nivel
	ld de,0e304h		;846d   ; lo que cambia con el nivel: cinco bytes
	ld bc,00005h		;8470   ; cinco bytes
	ldir		;8473   ; a la RAM
	call pagina_tierra		;8475   ; la pagina de tierra
	ret			;8478

; ----------------------------------------------------------------------
; ===== PARTE 2: SORTEAR EL DESTINO =====
; ----------------------------------------------------------------------
parte_sorteo:		; Un sorteo por cuadro. Tras 30 sin suerte (15 la primera vez), la primera que quede sin visitar
	ld a,(0e316h)		;8479   ; cuantas provincias lleva visitadas
	cp 02fh		;847c   ; las 47?
	jp z,sorteo_agotado		;847e   ; se acabo la vuelta
	ld hl,0e315h		;8481   ; cuantas veces ha probado a sortear
	ld a,(hl)			;8484
	inc (hl)			;8485   ; uno mas
	cp 01eh		;8486   ; ya van 30?
	jp z,sorteo_agotado		;8488
	ld a,(0e300h)		;848b   ; el azar
	cp 02fh		;848e   ; de 0 a 46
	ret nc			;8490   ; mayor: otra vez en el cuadro que viene
	ld bc,00015h		;8491   ; 21 bytes por ficha
	ld hl,09936h		;8494   ; la primera ficha, por el tercer byte
	ld de,0e8ceh		;8497   ; y su marca
sorteo_ficha:
	and a			;849a
	jr z,sorteo_libre		;849b
	dec a			;849d   ; las marcas van hacia atras
	dec de			;849e
	add hl,bc			;849f   ; la ficha siguiente
	jr sorteo_ficha		;84a0
sorteo_libre:
	ld a,(de)			;84a2
	and a			;84a3   ; ya visitada: otra vez
	ret nz			;84a4
destino_es:		; HL = la ficha elegida, por su tercer byte
	ld (0e320h),hl		;84a5   ; la ficha de la provincia de destino
	dec hl			;84a8   ; dos bytes mas atras esta el centro
	ld d,(hl)			;84a9   ; la X
	dec hl			;84aa
	ld e,(hl)			;84ab   ; la Y
	ld a,(0e32ah)		;84ac   ; donde esta en el mapa, la Y
	cp e			;84af   ; la misma Y?
	jr nz,destino_pon		;84b0   ; no es donde esta
	ld a,(0e32ch)		;84b2   ; donde esta en el mapa, la X
	cp d			;84b5   ; y la misma X?
	ret z			;84b6   ; es donde esta: otra vez
destino_pon:
	ld bc,00014h		;84b7
	add hl,bc			;84ba   ; el ultimo byte
	ld a,(hl)			;84bb
	ld (0e309h),a		;84bc   ; el paisaje
	ex de,hl			;84bf
	ld (0e32dh),hl		;84c0   ; el centro del destino
	ld hl,0e310h		;84c3   ; en que parte va el juego
	inc (hl)			;84c6   ; la que viene: el despegue
	ld a,(0e316h)		;84c7   ; las visitadas
	rrca			;84ca   ; entre cuatro
	rrca			;84cb
	and 007h		;84cc   ; ocho niveles, y vuelta a empezar
	inc a			;84ce   ; de 1 a 8
	ld hl,094bdh		;84cf   ; cinco antes de la tabla
destino_nivel:
	ld bc,00005h		;84d2
	add hl,bc			;84d5   ; el nivel siguiente
	dec a			;84d6
	jr nz,destino_nivel		;84d7
	ld de,0e304h		;84d9   ; los cinco bytes del nivel
	ldir		;84dc   ; copiados
	ld a,003h		;84de   ; cada tres cuadros
	ld (0e331h),a		;84e0   ; cuadros hasta el proximo paso
	ld b,002h		;84e3   ; dos cifras
	ld hl,0e317h		;84e5   ; las visitadas, en dos cifras
	ld de,002a0h		;84e8   ; en las casillas 54
	call pon_cifras		;84eb   ; cuantas lleva
siguiente_es:		; Prepara el avion que arrastra el letrero "SIGUIENTE" con el destino
	ld hl,03c80h		;84ee   ; cinco filas de cielo
	ld bc,000a0h		;84f1
	ld a,010h		;84f4   ; azul
	call 00056h		;84f6   ; BIOS FILVRM - Fills VRAM with value
	ld de,0e33bh		;84f9   ; los sprites del avion
	ld hl,0968eh		;84fc   ; el avion: dos sprites
	ld bc,00008h		;84ff
	ldir		;8502   ; los pone en la lista
	ld hl,0ab6eh		;8504   ; "tsugi wa": siguiente
	ld de,00200h		;8507
	ld bc,00040h		;850a
	call tres_tercios		;850d   ; casillas 40 a 47
	xor a			;8510
	ld bc,00020h		;8511   ; cuatro casillas mas
	ld hl,00240h		;8514
	call 00056h		;8517   ; BIOS FILVRM - Fills VRAM with value | en blanco
	ld hl,(0e320h)		;851a   ; la ficha
	ld de,00300h		;851d
	push de			;8520
	call pon_nombre		;8521   ; el nombre de la provincia
	pop hl			;8524
	call pon_nubes		;8525   ; y sus nubes, segun el nivel
	ld hl,096dch		;8528   ; donde cae cada trozo
	ld (0e385h),hl		;852b   ; donde cae el trozo siguiente
	ld hl,096f0h		;852e   ; y cuales son
	ld (0e387h),hl		;8531   ; que trozo es
	ret			;8534
sorteo_agotado:
	ld a,(0e316h)		;8535   ; cuantas provincias lleva visitadas
	cp 02fh		;8538   ; las 47?
	jr nz,primera_libre		;853a   ; quedan: la primera sin visitar
	pop hl			;853c   ; fuera del bucle de IDLE
	ld hl,(0eae2h)		;853d   ; A = 0
	call deja_cero		;8540   ; A
	ld hl,(0eae4h)		;8543   ; y B = 0: el BASIC dibuja otro mapa
deja_cero:
	xor a			;8546
	ld (hl),a			;8547   ; 0, en dos bytes
	inc hl			;8548
	ld (hl),a			;8549
	ld (0e310h),a		;854a   ; y el juego, desde la parte 0
	ret			;854d
primera_libre:
	ld hl,09936h		;854e   ; la primera ficha
	ld de,0e8ceh		;8551   ; y su marca
primera_libre_otra:
	ex de,hl			;8554
	ld a,(hl)			;8555
	ex de,hl			;8556   ; visitada?
	and a			;8557   ; no: esta
	jp z,destino_es		;8558   ; esta
	dec de			;855b   ; la siguiente
	ld bc,00015h		;855c
	add hl,bc			;855f
	jr primera_libre_otra		;8560
pon_posado:		; Los dos sprites de Karamaru posado, en el 50 y el 54
	ld hl,0e7ffh		;8562   ; KARA posado
	ld de,01a80h		;8565
	ld bc,00040h		;8568
	call 0005ch		;856b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;856e

; ----------------------------------------------------------------------
; ===== PARTE 3: EL DESPEGUE =====
; ----------------------------------------------------------------------
parte_despegue:
	ld bc,00010h		;856f   ; cuatro sprites
	call sprites_tierra		;8572   ; a la pantalla
	ld hl,0e310h		;8575   ; en que parte va el juego
	inc hl			;8578   ; el paso
	ld a,(hl)			;8579
	call salta		;857a

; ----------------------------------------------------------------------
; DATOS t_despegue: 0: "PLAYER READY". 1: pasa el avion y despega
;   0x857d..0x8581  (4 bytes)
DATA_t_despegue:
	defw 08581h,085a4h	; 857d  -> despegue_listo despegue_avion

; ======================================================================
; CODIGO 0x8581..0x894e  (973 bytes)
; ======================================================================


despegue_listo:
	call juega_alguien		;8581
	jr z,vuelo_empieza		;8584   ; en la demostracion, a volar ya
	call voz_a_acabada		;8586   ; sigue la musica de antes?
	ret nz			;8589   ; si: espera
	call pon_posado		;858a   ; posado
	ld a,001h		;858d   ; el segundo paso
	ld (0e311h),a		;858f   ; el paso dentro de esa parte
	ld a,010h		;8592   ; dieciseis cuadros
	ld (0e331h),a		;8594   ; cuadros hasta el proximo paso
	ld hl,0e31dh		;8597   ; que musica toca al salir
	ld a,(hl)			;859a
	inc hl			;859b   ; donde se pide el sonido
	ld (hl),a			;859c   ; la musica que toca
	ld hl,09618h		;859d   ; "PLAYER READY"
	call mensaje		;85a0   ; en el centro
	ret			;85a3
despegue_avion:
	call voz_a_acabada		;85a4   ; ha acabado la musica?
	ld hl,0e331h		;85a7   ; cuadros hasta el proximo paso
	jr z,despegue_sube		;85aa
	dec (hl)			;85ac   ; cada tres cuadros
	ret nz			;85ad
	ld (hl),003h		;85ae   ; cada tres cuadros
	call avion		;85b0   ; el avion y su letrero
	call borra_mensaje		;85b3   ; borra el "PLAYER READY"
	ret			;85b6
despegue_sube:
	dec (hl)			;85b7
	ret nz			;85b8
	ld (hl),003h		;85b9   ; cada tres cuadros
	call avion		;85bb   ; que siga pasando
	call borra_mensaje		;85be
	ld hl,0e32fh		;85c1   ; cuenta para mover las alas
	inc (hl)			;85c4   ; mueve las alas
	bit 0,(hl)		;85c5
	ld hl,0e3ffh		;85c7   ; una postura
	jr z,despegue_sube_mas		;85ca
	ld hl,0e4ffh		;85cc   ; o la otra
despegue_sube_mas:
	ld bc,0fcf0h		;85cf   ; cuatro puntos hacia arriba, hasta 240
	call mueve_karamaru		;85d2   ; sube
	ret nz			;85d5   ; aun se ve
vuelo_empieza:		; La pantalla del vuelo: el mapa a la derecha y el cielo a la izquierda
	ld hl,03c00h		;85d6   ; la pagina de tierra
	ld bc,00300h		;85d9
	xor a			;85dc   ; en blanco
	call 00056h		;85dd   ; BIOS FILVRM - Fills VRAM with value
	ld a,0f5h		;85e0   ; blanco sobre azul claro
	push af			;85e2
	call color_letras		;85e3   ; todas las letras
	pop af			;85e6
	call letras_propias		;85e7
	ld hl,0e32ah		;85ea   ; cuanto hay que bajar o subir
	ld a,(hl)			;85ed
	inc hl			;85ee
	inc hl			;85ef
	inc hl			;85f0
	sub (hl)			;85f1   ; la diferencia
	bit 7,a		;85f2   ; negativo?
	jr z,distancia_x		;85f4
	neg		;85f6   ; siempre positiva
distancia_x:
	ld c,a			;85f8
	ld hl,0e32ch		;85f9   ; y a lo ancho
	ld a,(hl)			;85fc
	inc hl			;85fd
	inc hl			;85fe
	sub (hl)			;85ff   ; la diferencia
	bit 7,a		;8600
	jr z,distancia_suma		;8602
	neg		;8604   ; siempre positiva
distancia_suma:
	add a,c			;8606   ; las dos sumadas
	and a			;8607
	rra			;8608   ; entre dos
	add a,00ah		;8609   ; y diez mas: los segundos
	ld b,a			;860b
	and 0e0h		;860c   ; 32 o mas?
	jr z,vuelo_tiempo		;860e
	ld a,b			;8610   ; los que salen
	add a,00ah		;8611   ; otros diez
	ld b,a			;8613
vuelo_tiempo:
	call juega_alguien		;8614
	ld a,b			;8617
	jr nz,tiempo_a_cifras		;8618   ; jugando: los calculados
	ld a,01eh		;861a   ; en la demostracion, treinta
tiempo_a_cifras:
	ld hl,0e31ah		;861c   ; el tiempo, en tres cifras
	ld b,003h		;861f   ; tres cifras
tiempo_a_cero:
	ld (hl),000h		;8621   ; a cero
	inc hl			;8623
	djnz tiempo_a_cero		;8624
	ld b,a			;8626   ; los segundos
tiempo_suma:
	push bc			;8627
	ld hl,0e31ch		;8628   ; por la ultima
	ld b,003h		;862b
	call suma_uno		;862d   ; una a una
	pop bc			;8630
	djnz tiempo_suma		;8631   ; tantas como segundos
	ld a,03ch		;8633   ; un segundo: 60 cuadros
	ld (0e319h),a		;8635   ; cuadros que faltan para el segundo siguiente
	call pon_tiempo		;8638   ; el tiempo, en pantalla
	ld hl,0e9ffh		;863b   ; sitio para montar los colores
	ld bc,00008h		;863e
	ld a,(0e308h)		;8641   ; el color del nivel
	push hl			;8644
	push bc			;8645
	call rellena		;8646
	pop bc			;8649
	pop hl			;864a
	ld de,02080h		;864b   ; la casilla 16: el cielo
	call tres_tercios		;864e   ; el cielo, en su sitio
	ld a,010h		;8651   ; el hueco del vuelo
	call borra_hueco		;8653   ; lleno de cielo
	call juega_alguien		;8656   ; jugando no se pone letrero
	jr nz,vuelo_sprites		;8659
	ld hl,09532h		;865b   ; en la demostracion: "(C) HAL  1984"
	ld de,03904h		;865e
	ld b,00bh		;8661
	call pon_fila		;8663
	ld hl,09559h		;8666   ; y "1 PLAYER ONLY"
	ld de,039c2h		;8669
	ld b,00fh		;866c
	call pon_fila		;866e
vuelo_sprites:
	ld a,001h		;8671   ; un cuadro
	ld hl,0e389h		;8673   ; cada cuanto se mueven las nubes
	ld (hl),a			;8676   ; las nubes
	inc hl			;8677   ; las aguilas
	ld (hl),a			;8678   ; en el cuadro que viene
	ld (0e331h),a		;8679   ; cuadros hasta el proximo paso
	ld bc,00061h		;867c   ; 97 bytes
	ld a,0d1h		;867f   ; D1: escondidos
	ld hl,0e396h		;8681   ; las seis aguilas
	call rellena		;8684   ; escondidos
	ld a,(0e308h)		;8687   ; nivel: el color del cielo
	and 00fh		;868a   ; el color del cielo
	or 010h		;868c   ; detras de Karamaru, que es negro
	ld c,020h		;868e
	ld hl,02900h		;8690   ; las casillas 20 a 23 del segundo tercio
	call 00056h		;8693   ; BIOS FILVRM - Fills VRAM with value
	ld a,(0e308h)		;8696   ; nivel: el color del cielo
	or 0f0h		;8699   ; blanco sobre el cielo
	call color_numeros		;869b   ; el tiempo y los numeros
	ld hl,09584h		;869e   ; la capa blanca de Karamaru: sprite 0, en el centro
	ld de,03b00h		;86a1
	ld bc,00004h		;86a4
	call 0005ch		;86a7   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld bc,00c00h		;86aa   ; doce sprites
	ld de,03b0ch		;86ad   ; desde el tercero
vuelo_tapa:		; Una columna de sprites en x = 136, del color del mapa: por detras de ella se van las aguilas y las nubes
	push de			;86b0
	push bc			;86b1
	ld hl,09588h		;86b2   ; siempre los mismos
	ld bc,00004h		;86b5
	call 0005ch		;86b8   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;86bb
	pop hl			;86bc
	ld a,c			;86bd   ; la altura que toca
	call 0004dh		;86be   ; BIOS WRTVRM - Writes data in VRAM | su Y
	ld a,c			;86c1
	add a,010h		;86c2   ; cada 16 puntos
	ld c,a			;86c4
	inc hl			;86c5   ; el sprite que sigue
	inc hl			;86c6
	inc hl			;86c7
	inc hl			;86c8
	ex de,hl			;86c9
	djnz vuelo_tapa		;86ca   ; los doce
	ld hl,0958ch		;86cc   ; Karamaru: cuatro casillas
	ld de,03968h		;86cf   ; en el centro del hueco
	ld bc,00202h		;86d2
	call pon_bloque		;86d5   ; a la pantalla
	ld hl,(0e320h)		;86d8   ; el destino
	ld de,00300h		;86db
	call pon_nombre		;86de   ; su nombre
	ld c,000h		;86e1   ; con el kanji de ciudad
	ld de,00400h		;86e3
	call pon_tres_letras		;86e6   ; y su capital
	ld hl,00300h		;86e9
	call pon_nubes		;86ec   ; las nubes que tapan el nombre
	ld hl,0e310h		;86ef   ; en que parte va el juego
	inc (hl)			;86f2   ; la que viene: el vuelo
	inc hl			;86f3
	xor a			;86f4
	ld (hl),a			;86f5   ; desde el primer paso
	inc hl			;86f6
	ld (hl),a			;86f7   ; a cero
	ld (0e322h),a		;86f8   ; sin guia
	ld a,006h		;86fb   ; cada seis cuadros
	ld (0e327h),a		;86fd   ; cada cuantos cuadros avanza
	ld a,0d1h		;8700
	ld (0e391h),a		;8702   ; el guia, escondido
	ld hl,09568h		;8705   ; los numeros grandes
	ld de,03801h		;8708   ; la vuelta: una cifra
	ld bc,00202h		;870b
	call pon_bloque		;870e
	ld de,03804h		;8711   ; las visitadas: dos
	ld bc,00402h		;8714
	call pon_bloque		;8717
	ld de,03809h		;871a   ; el tiempo: tres
	ld bc,00602h		;871d
	call pon_bloque		;8720
	ld a,(0e302h)		;8723   ; las vidas
	dec a			;8726   ; la vida que esta gastando no se cuenta
	call pon_vidas		;8727   ; las que quedan
	ld hl,00000h		;872a
	ld (0e325h),hl		;872d   ; ninguna provincia debajo, todavia
	ld bc,00e02h		;8730   ; R#2: la pagina del mapa
	call 00047h		;8733   ; BIOS WRTVDP - Writes data in the VDP-register
	ret			;8736
pon_nubes:		; Tapa con una nube las letras del nombre que diga el nivel
	ld b,003h		;8737   ; tres letras
	ld a,(0e307h)		;8739   ; un bit por letra
pon_nubes_letra:
	rlca			;873c   ; el bit de esta letra
	push af			;873d
	push bc			;873e
	push hl			;873f   ; esta se ve
	jr nc,pon_nubes_sigue		;8740
	ld a,065h		;8742   ; la nube
	ex de,hl			;8744   ; donde va
	call pon_letra		;8745   ; encima de la letra
pon_nubes_sigue:
	ld de,00020h		;8748   ; la letra siguiente
	pop hl			;874b
	pop bc			;874c
	pop af			;874d
	add hl,de			;874e
	djnz pon_nubes_letra		;874f   ; las tres
	ret			;8751

; ----------------------------------------------------------------------
; ===== PARTE 4: EL VUELO =====
; ----------------------------------------------------------------------
parte_vuelo:
	call avanza		;8752   ; el jugador
	ld a,(0e324h)		;8755   ; si acaba de cambiar de provincia
	and a			;8758   ; si hay que cambiar el nombre, este cuadro no da para mas
	jr nz,vuelo_resto		;8759   ; al resto
	ld hl,0e30fh		;875b   ; un cuadro las aguilas y otro las nubes
	dec (hl)			;875e   ; uno si
	bit 0,(hl)		;875f   ; y otro no
	jr z,vuelo_nubes		;8761   ; este toca nubes
	call aguilas		;8763   ; las aguilas
	jr vuelo_resto		;8766
vuelo_nubes:
	call nubes		;8768   ; las nubes
vuelo_resto:
	call guia		;876b   ; el guia
	call golpes		;876e   ; los golpes
	ret			;8771
avanza:		; Karamaru no para nunca de volar. El boton lo acelera poco a poco, y sin el vuelve a frenarse
	ld hl,0e331h		;8772   ; cuadros hasta el proximo paso
	dec (hl)			;8775   ; cuando toca
	ret nz			;8776   ; aun no
	ld a,(0e30dh)		;8777   ; lo que pide el jugador: direccion y boton
	push af			;877a   ; guarda lo que pide
	ld bc,0010ah		;877b   ; sin boton: un cuadro mas cada vez, hasta 10
	and 0f0h		;877e   ; el boton
	jr z,avanza_ritmo		;8780   ; no lo pulsa
	ld bc,0ff04h		;8782   ; con el: uno menos, hasta 4
avanza_ritmo:
	ld de,0e327h		;8785   ; cada cuantos cuadros avanza
	ld a,(de)			;8788
	ld (hl),a			;8789   ; los del paso siguiente
	ex de,hl			;878a
	cp c			;878b   ; ya esta donde quiere
	jr z,avanza_direccion		;878c
	and 0f0h		;878e   ; va muy frenado?
	jr z,avanza_cambia		;8790   ; mas de 15: viene de una nube enfadada
	ld b,0ffh		;8792   ; se recupera solo
avanza_cambia:
	ld a,b			;8794
	add a,(hl)			;8795   ; uno mas o uno menos
	ld (hl),a			;8796
avanza_direccion:
	pop af			;8797
	inc hl			;8798   ; la direccion
	and 00fh		;8799   ; sin el boton
	jr z,avanza_alas		;879b   ; ninguna: sigue como iba
	ld (hl),a			;879d   ; la direccion nueva
avanza_alas:
	ld a,(hl)			;879e
	ld b,a			;879f   ; la que lleva
	push bc			;87a0
	call pon_alas		;87a1   ; las alas
	pop bc			;87a4
	ld hl,09658h		;87a5   ; los pasos de las ocho direcciones
avanza_paso:
	inc hl			;87a8   ; dos bytes por direccion
	inc hl			;87a9
	djnz avanza_paso		;87aa
	ld c,(hl)			;87ac   ; lo que baja
	inc hl			;87ad
	ld e,(hl)			;87ae   ; lo que va a la derecha
	ld d,b			;87af   ; siempre se suma al byte bajo
	ld a,e			;87b0   ; en 256 partes de punto
	rlca			;87b1
	jr nc,avanza_signo_y		;87b2   ; positivo
	dec d			;87b4   ; o negativo
avanza_signo_y:
	ld a,c			;87b5
	rlca			;87b6
	jr nc,avanza_diez		;87b7   ; positivo
	dec b			;87b9   ; o negativo
avanza_diez:
	ld a,00ah		;87ba   ; diez veces
avanza_una:
	push af			;87bc
	ld hl,(0e329h)		;87bd   ; donde esta en el mapa, la Y con decimales
	add hl,bc			;87c0   ; la Y nueva, a prueba
	ld a,h			;87c1
	cp 007h		;87c2   ; no por encima de la linea 7
	jr c,avanza_x		;87c4
	cp 0b8h		;87c6   ; ni por debajo de la 183
	jr nc,avanza_x		;87c8
	ld (0e329h),hl		;87ca   ; donde esta en el mapa, la Y con decimales
avanza_x:
	ld hl,(0e32bh)		;87cd   ; donde esta en el mapa, la X con decimales
	add hl,de			;87d0   ; la X nueva, a prueba
	ld a,h			;87d1
	cp 090h		;87d2   ; no mas a la izquierda de 144
	jr c,avanza_sigue		;87d4
	cp 0f8h		;87d6   ; ni mas a la derecha de 247
	jr nc,avanza_sigue		;87d8
	ld (0e32bh),hl		;87da   ; donde esta en el mapa, la X con decimales
avanza_sigue:
	pop af			;87dd
	dec a			;87de
	jr nz,avanza_una		;87df   ; las diez
	ld hl,0e38ch		;87e1   ; el punto del mapa
	ld a,(0e32ah)		;87e4   ; donde esta en el mapa, la Y
	ld (hl),a			;87e7   ; la Y
	inc hl			;87e8
	ld a,(0e32ch)		;87e9   ; donde esta en el mapa, la X
	ld (hl),a			;87ec   ; la X
	inc hl			;87ed   ; su dibujo
	ld (hl),04ch		;87ee
	inc hl			;87f0
	ld b,(hl)			;87f1   ; y el color
	inc b			;87f2   ; cambia cada vez, para que se vea
	ld a,(0e322h)		;87f3   ; si va el pajaro guia
	and a			;87f6
	jr nz,avanza_color		;87f7
	inc b			;87f9   ; de dos en dos si no hay guia
avanza_color:
	ld a,b			;87fa
	and 00fh		;87fb   ; de 0 a 15
	ld (hl),a			;87fd
	call que_hay_debajo		;87fe   ; que hay debajo?
	ret			;8801
aguilas:		; Las seis aguilas: cruzan el hueco en linea recta, y ademas se van con el paisaje
	ld hl,0e38ah		;8802   ; cada cuanto se mueven las aguilas
	dec (hl)			;8805
	ret nz			;8806   ; aun no
	ld (hl),004h		;8807   ; cada cuatro cuadros
	ld hl,0e396h		;8809   ; las seis aguilas
	ld b,006h		;880c   ; seis
	push hl			;880e
	push bc			;880f
aguila:
	push hl			;8810
	inc hl			;8811
	inc hl			;8812   ; al color
	inc hl			;8813
	ld a,(hl)			;8814   ; su color
	dec hl			;8815
	ld e,002h		;8816   ; la azul claro: dos puntos
	cp 087h		;8818
	jr z,aguila_nivel		;881a
	inc e			;881c   ; la blanca: tres
aguila_nivel:
	ld a,(0e306h)		;881d   ; nivel: las aguilas, mas rapidas
	rrca			;8820   ; el nivel las hace un punto mas rapidas?
	jr nc,aguila_sentido		;8821
	inc e			;8823   ; uno mas
aguila_sentido:
	ld a,e			;8824
	bit 3,(hl)		;8825   ; abajo o a la derecha
	jr nz,aguila_eje		;8827
	neg		;8829   ; arriba o a la izquierda
aguila_eje:
	ld de,00000h		;882b   ; quieta en los dos ejes
	bit 2,(hl)		;882e   ; a lo ancho?
	jr z,aguila_eje_y		;8830
	ld d,a			;8832   ; en X
	jr aguila_mueve		;8833
aguila_eje_y:
	ld e,a			;8835   ; en Y
aguila_mueve:
	pop hl			;8836
	call mueve_sprite		;8837   ; la mueve
	inc hl			;883a
	ld a,030h		;883b   ; la otra postura de las alas
	xor (hl)			;883d
	ld (hl),a			;883e   ; cambiado
	inc hl			;883f
	inc hl			;8840
	djnz aguila		;8841   ; las seis
	pop bc			;8843
	pop de			;8844
	ld hl,0e38bh		;8845   ; lo que ha avanzado y falta por descontar
aguilas_paisaje:
	ld a,(hl)			;8848
	and a			;8849
	jr z,aguila_nueva		;884a   ; nada mas que descontar
	dec (hl)			;884c   ; una menos
	push hl			;884d
	push de			;884e
	push bc			;884f
	ex de,hl			;8850   ; HL = la primera aguila
	call mueve_al_reves		;8851   ; todas, al reves de como vuela el
	pop bc			;8854
	pop de			;8855
	pop hl			;8856
	jr aguilas_paisaje		;8857   ; hasta que no quede
aguila_nueva:
	call por_donde_entra		;8859   ; por donde entra?
	ret c			;885c   ; no cabe
	call juega_alguien		;885d
	jr nz,aguila_hueco		;8860   ; jugando, siempre
	ld a,r		;8862   ; en la demostracion, una de cada cuatro
	and 003h		;8864
	ret nz			;8866   ; las otras tres veces, nada
aguila_hueco:
	ld b,006h		;8867   ; seis
	ld hl,0e396h		;8869   ; las seis aguilas
	push de			;886c
	ld de,00004h		;886d
	call hueco		;8870   ; una que este escondida
	pop de			;8873
	ret nz			;8874   ; no hay
	ld (hl),e			;8875   ; su Y
	inc hl			;8876
	ld (hl),d			;8877   ; su X
	inc hl			;8878
	ld a,c			;8879   ; hacia donde va
	and 00ch		;887a
	or 010h		;887c   ; el dibujo
	ld (hl),a			;887e   ; el dibujo de su direccion
	inc hl			;887f
	ld (hl),087h		;8880   ; azul claro: la lenta
	ld a,(0e300h)		;8882   ; el azar de este cuadro
	ld b,a			;8885
	ld a,(0e304h)		;8886   ; lo que cambia con el nivel: cinco bytes
	and b			;8889   ; segun el nivel
	ret z			;888a
	ld (hl),08fh		;888b   ; blanca: la rapida
	ret			;888d
nubes:		; Las diez nubes: quietas en el aire, se mueven con el paisaje
	ld hl,0e389h		;888e   ; cada cuanto se mueven las nubes
	dec (hl)			;8891
	ret nz			;8892   ; aun no
	ld a,(0e327h)		;8893   ; cada cuantos cuadros avanza
	ld (hl),a			;8896   ; al mismo paso que el
	ld hl,0e38bh		;8897   ; lo que ha avanzado y falta por descontar
	inc (hl)			;889a   ; y las aguilas tendran que descontarlo
	ld b,00ah		;889b   ; diez
	ld hl,0e3aeh		;889d   ; las diez nubes
	call mueve_al_reves		;88a0   ; al reves de como vuela el
	ld b,00ah		;88a3   ; diez
	ld hl,0e3b0h		;88a5   ; los dibujos
nube_cara:
	ld a,(hl)			;88a8
	and 0f0h		;88a9   ; una enfadada?
	cp 060h		;88ab
	jr nz,nube_siguiente		;88ad   ; no: no cambia
	ld a,004h		;88af   ; cambia de cara
	xor (hl)			;88b1
	ld (hl),a			;88b2   ; la otra
nube_siguiente:
	inc hl			;88b3
	inc hl			;88b4
	inc hl			;88b5
	inc hl			;88b6
	djnz nube_cara		;88b7   ; las diez
	call por_donde_entra		;88b9   ; por donde entra?
	ret c			;88bc   ; no cabe
	ld b,00ah		;88bd   ; diez
	ld hl,0e3aeh		;88bf   ; las diez nubes
	push de			;88c2
	ld de,00008h		;88c3
	call hueco		;88c6   ; una que este escondida
	pop de			;88c9
	ret nz			;88ca   ; no hay
	ld (hl),e			;88cb   ; su Y
	inc hl			;88cc
	ld (hl),d			;88cd   ; su X
	inc hl			;88ce
	ld a,b			;88cf
	ld (hl),008h		;88d0   ; la grande
	ld b,08fh		;88d2   ; blanca
	rrca			;88d4
	jr nc,nube_color		;88d5   ; una de cada dos
	ld (hl),00ch		;88d7   ; la pequena
	ld a,r		;88d9   ; al azar
	rrca			;88db
	jr nc,nube_color		;88dc   ; la mitad son blancas
	ld a,(0e322h)		;88de   ; si va el pajaro guia
	and a			;88e1
	jr nz,nube_color		;88e2   ; si ya hay guia, no sale otra
	ld b,08dh		;88e4   ; rosa: trae al pajaro guia
nube_color:
	inc hl			;88e6
	ld (hl),b			;88e7   ; puesto
	ld a,(0e300h)		;88e8   ; el azar de este cuadro
	ld b,a			;88eb
	ld a,(0e305h)		;88ec   ; nivel: cuantas nubes salen enfadadas
	and b			;88ef   ; segun el nivel
	ret z			;88f0   ; normal
	ld (hl),08eh		;88f1   ; gris y enfadada: frena
	dec hl			;88f3
	ld (hl),060h		;88f4   ; con cara
	ret			;88f6
guia:		; El pajaro que sale de la nube rosa: va por el mapa hasta el destino, y alli se queda un rato
	ld a,(0e322h)		;88f7   ; si va el pajaro guia
	and a			;88fa
	ret z			;88fb   ; no hay
	ld hl,(0e32dh)		;88fc   ; el centro de la provincia de destino
	ld a,010h		;88ff   ; el destino. Son 32 menos en pantalla, por el bit 7 de su color: queda a la izquierda
	add a,h			;8901
	ld d,a			;8902   ; X + 16
	ld a,l			;8903
	add a,0f9h		;8904   ; y un poco mas arriba
	ld e,a			;8906   ; Y - 7
	ld hl,0e394h		;8907   ; el color del guia
	ld a,(0e390h)		;890a   ; un cuadro el punto y otro el guia
	and 001h		;890d   ; un cuadro de cada dos
	jr z,guia_alas		;890f
	ld a,006h		;8911   ; rojo o blanco
	xor (hl)			;8913
	ld (hl),a			;8914   ; parpadea
guia_alas:
	dec hl			;8915
	ld a,00ch		;8916   ; mueve las alas
	xor (hl)			;8918
	ld (hl),a			;8919   ; la otra ala
	dec hl			;891a
	dec hl			;891b
	ld a,(hl)			;891c
	cp e			;891d   ; ya esta a su altura?
	jr nz,guia_acerca		;891e   ; no
	inc hl			;8920
	ld a,(hl)			;8921
	dec hl			;8922
	cp d			;8923   ; y a lo ancho?
	jr z,guia_llegado		;8924   ; las dos: ha llegado
guia_acerca:
	ld a,e			;8926
	call guia_un_punto		;8927   ; a lo alto
	inc hl			;892a
	ld a,d			;892b   ; y a lo ancho
guia_un_punto:		; Un punto mas cerca
	cp (hl)			;892c   ; ya esta en su sitio?
	ret z			;892d   ; ya esta
	ld a,001h		;892e   ; hacia abajo, o a la derecha
	jr nc,guia_un_punto_mas		;8930   ; se queda corto
	ld a,0ffh		;8932   ; o al reves
guia_un_punto_mas:
	add a,(hl)			;8934
	ld (hl),a			;8935   ; movido
	ret			;8936
guia_llegado:
	ld hl,0e322h		;8937   ; si va el pajaro guia
	dec (hl)			;893a   ; 254 cuadros en el sitio
	ret nz			;893b   ; aun no
	ld a,0d1h		;893c
	ld (0e391h),a		;893e   ; y se va
	ret			;8941

; ----------------------------------------------------------------------
; ===== PARTE 5: LA LLEGADA Y EL GOLPE =====
; ----------------------------------------------------------------------
parte_llegada:
	call juega_alguien		;8942
	jp z,a_la_portada		;8945   ; la demostracion se acaba aqui
	ld a,(0e311h)		;8948   ; el paso dentro de esa parte
	call salta		;894b

; ----------------------------------------------------------------------
; DATOS t_llegada: 0: que ha pasado. 1: golpeado, da vueltas. 2: la pagina de
;   tierra. 3: el aterrizaje
;   0x894e..0x8956  (8 bytes)
DATA_t_llegada:
	defw 08956h,08994h,089aeh,08abeh	; 894e  -> llegada_que golpe_vueltas llegada_tierra llegada_aterriza

; ======================================================================
; CODIGO 0x8956..0x8af1  (411 bytes)
; ======================================================================


llegada_que:
	xor a			;8956
	ld (0e31fh),a		;8957   ; la musica de tierra, sin pedir
	ld (0e315h),a		;895a   ; y los sorteos, a cero
	ld hl,0e31dh		;895d   ; que musica toca al salir
	ld a,006h		;8960   ; la musica del despegue siguiente
	ld (hl),a			;8962
	inc hl			;8963   ; la de haber llegado
	inc a			;8964
	ld (hl),a			;8965   ; 7
	ld a,(0e332h)		;8966   ; si ha perdido la vida
	and a			;8969
	jr z,llegada_pinta		;896a   ; ha llegado
	ld (hl),00ah		;896c   ; la del golpe
	call paso_siguiente		;896e   ; al paso que viene
	ret			;8971
llegada_pinta:
	xor a			;8972
	ld (0e301h),a		;8973   ; atendido
	ld a,030h		;8976   ; 48 cuadros de espera
	ld (0e30eh),a		;8978   ; cuenta atras de la escena
	pop hl			;897b   ; fuera del bucle de IDLE
	call busca_provincia		;897c   ; la provincia de debajo
	dec hl			;897f   ; el centro, para PAINT
	ex de,hl			;8980
	ld hl,(0eae2h)		;8981   ; A = la X
	call deja_byte		;8984   ; la deja en la variable
	ld hl,(0eae4h)		;8987   ; B = la Y. El BASIC pinta la provincia y vuelve a llamar a IDLE
deja_byte:
	ld a,(de)			;898a
	dec de			;898b
	ld (hl),a			;898c   ; el byte bajo
	inc hl			;898d
	ld (hl),000h		;898e   ; y el alto
	call paso_siguiente		;8990   ; el paso que viene. Como por aqui pasa dos veces, una por variable, se salta las vueltas
	ret			;8993
golpe_vueltas:
	ld hl,0e331h		;8994   ; cuadros hasta el proximo paso
	dec (hl)			;8997
	ret nz			;8998   ; aun no
	ld (hl),003h		;8999   ; cada tres cuadros
	ld hl,0e30eh		;899b   ; cuenta atras de la escena
	dec (hl)			;899e   ; ya van quince
	jr z,golpe_vueltas_fin		;899f
	ld a,(hl)			;89a1
	and 007h		;89a2   ; las ocho direcciones, una detras de otra
	inc a			;89a4
	call pon_alas		;89a5   ; da vueltas
	ret			;89a8
golpe_vueltas_fin:
	ld (hl),001h		;89a9
	jp paso_siguiente		;89ab   ; al paso que viene
llegada_tierra:
	ld hl,0e30eh		;89ae   ; cuenta atras de la escena
	dec (hl)			;89b1
	ret nz			;89b2   ; un cuadro, o los que falten
	call pagina_tierra		;89b3   ; la pagina de tierra
	ld bc,00008h		;89b6   ; ocho bytes: solo Karamaru
	ld a,(0e332h)		;89b9   ; si ha perdido la vida
	and a			;89bc
	jp nz,tierra_sprites		;89bd   ; golpeado: no hay letreros
	ld hl,02010h		;89c0   ; diez casillas
	ld bc,00050h		;89c3
	ld a,(0e308h)		;89c6   ; nivel: el color del cielo
	or 0f0h		;89c9   ; blanco sobre el cielo
	call 00056h		;89cb   ; BIOS FILVRM - Fills VRAM with value
	ld hl,(0e320h)		;89ce   ; la ficha de la provincia de destino
	push hl			;89d1
	ld de,00300h		;89d2
	call pon_nombre		;89d5   ; el nombre de la provincia
	pop hl			;89d8
	ld bc,00007h		;89d9
	add hl,bc			;89dc   ; lo famoso: diez letras de la BIOS
	ld b,00ah		;89dd   ; diez
	ld de,00010h		;89df   ; desde la casilla 2
famoso_letra:
	push bc			;89e2
	ld a,(hl)			;89e3
	inc hl			;89e4   ; la que sigue
	push hl			;89e5
	push de			;89e6
	ld hl,(00004h)		;89e7   ; la letra de la BIOS
	ex de,hl			;89ea
	ld l,a			;89eb
	ld h,000h		;89ec   ; el numero de la letra
	add hl,hl			;89ee   ; por ocho
	add hl,hl			;89ef
	add hl,hl			;89f0
	add hl,de			;89f1
	pop de			;89f2
	ld bc,00008h		;89f3
	push de			;89f6
	push bc			;89f7
	call 0005ch		;89f8   ; BIOS LDIRVM - Block transfers to VRAM from memory | a su casilla
	pop bc			;89fb
	pop hl			;89fc
	add hl,bc			;89fd
	ex de,hl			;89fe   ; la casilla siguiente
	pop hl			;89ff
	pop bc			;8a00
	djnz famoso_letra		;8a01   ; las diez
	ld b,(hl)			;8a03   ; que es: un sitio, una fiesta o una cosa
	ld hl,0a841h		;8a04
famoso_icono:
	ld de,0000dh		;8a07   ; 13 bytes cada dibujo
	add hl,de			;8a0a
	djnz famoso_icono		;8a0b   ; el que toca
	push hl			;8a0d
	ld c,008h		;8a0e
	push bc			;8a10
	ld de,00780h		;8a11   ; la casilla F0
	call 0005ch		;8a14   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;8a17
	pop hl			;8a18
	add hl,bc			;8a19
	ld a,001h		;8a1a   ; y su color
	ld de,02780h		;8a1c
	call color_comprimido		;8a1f   ; puesto
	ld hl,0e318h		;8a22   ; dos cifras
	ld b,002h		;8a25
	push hl			;8a27   ; la ultima
	call suma_uno		;8a28   ; una provincia mas
	pop hl			;8a2b
	dec hl			;8a2c
	ld b,002h		;8a2d
	ld de,002a0h		;8a2f   ; en las casillas 54
	call pon_cifras		;8a32   ; en pantalla
	ld hl,03d6ah		;8a35   ; el edificio
	push hl			;8a38
	ld b,005h		;8a39   ; cinco pisos
edificio_piso:
	push bc			;8a3b   ; las que faltan
	call edificio_fila		;8a3c   ; una fila lisa
	ld b,00bh		;8a3f   ; once casillas
	ld a,02fh		;8a41   ; pared, ventana, pared...
edificio_ventana:
	push af			;8a43
	call 0004dh		;8a44   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;8a47   ; cambia una por otra
	xor 02fh		;8a48   ; 47 o 0
	inc hl			;8a4a
	djnz edificio_ventana		;8a4b
	ld bc,00015h		;8a4d   ; la fila de abajo
	add hl,bc			;8a50
	pop bc			;8a51
	djnz edificio_piso		;8a52   ; las cinco
	call edificio_fila		;8a54   ; y dos filas lisas
	call edificio_fila		;8a57   ; la ultima
	ld de,03eaeh		;8a5a   ; la puerta
	ld hl,08e43h		;8a5d   ; 3 x 2
	ld bc,00302h		;8a60
	call pon_bloque		;8a63   ; en pantalla
	pop de			;8a66   ; las dos esquinas de arriba
	ld hl,08e4ah		;8a67   ; 2 x 4
	ld bc,00204h		;8a6a
	push hl			;8a6d
	push bc			;8a6e
	call pon_bloque		;8a6f   ; el de la izquierda
	ld de,03d73h		;8a72   ; y la otra
	pop bc			;8a75
	pop hl			;8a76
	call pon_bloque		;8a77   ; el de la derecha
	ld hl,0972bh		;8a7a   ; de la ultima a la primera
	ld b,010h		;8a7d   ; dieciseis personas
gente:
	ld d,(hl)			;8a7f   ; donde esta
	dec hl			;8a80
	ld e,(hl)			;8a81
	dec hl			;8a82
	push hl			;8a83
	push bc			;8a84
	ld a,b			;8a85
	ld hl,0972ch		;8a86   ; la cabeza y el cuerpo
	dec a			;8a89
	and 0fch		;8a8a   ; las cuatro primeras
	jr z,gente_que		;8a8c
	inc hl			;8a8e   ; las demas, con otro color detras
	inc hl			;8a8f
gente_que:
	ld a,b			;8a90
	cp 00bh		;8a91   ; las seis ultimas?
	ld bc,00102h		;8a93   ; 1 x 2
	jr c,gente_pon		;8a96
	dec hl			;8a98   ; las seis ultimas
	dec hl			;8a99
	dec c			;8a9a   ; solo la cabeza
gente_pon:
	call pon_bloque		;8a9b   ; en pantalla
	pop bc			;8a9e
	pop hl			;8a9f
	djnz gente		;8aa0   ; las dieciseis
	ld bc,00056h		;8aa2   ; 86 bytes: con el rodillo y los fuegos
tierra_sprites:
	push bc			;8aa5
	ld hl,0e333h		;8aa6   ; los sprites de la pagina de tierra
	push hl			;8aa9
	ld bc,00056h		;8aaa
	ld a,0d1h		;8aad   ; D1: escondidos
	call rellena		;8aaf
	pop de			;8ab2
	pop bc			;8ab3
	ld hl,09686h		;8ab4   ; como empiezan
	ldir		;8ab7   ; copiados
paso_siguiente:		; El paso que viene dentro de esta parte
	ld hl,0e311h		;8ab9   ; el paso dentro de esa parte
	inc (hl)			;8abc   ; uno mas
	ret			;8abd
llegada_aterriza:
	call fuegos		;8abe   ; los fuegos, si ya estan las 47
	ld hl,0e331h		;8ac1   ; cuadros hasta el proximo paso
	dec (hl)			;8ac4
	ret nz			;8ac5   ; aun no
	ld (hl),003h		;8ac6   ; cada tres cuadros
	ld a,(0e332h)		;8ac8   ; si ha perdido la vida
	and a			;8acb
	call z,avion		;8acc   ; el avion y su letrero
	call aterriza_paso		;8acf   ; lo que haga Karamaru
	ld a,(0e311h)		;8ad2   ; el paso dentro de esa parte
	and a			;8ad5
	ret z			;8ad6   ; ha acabado
	ld bc,0003ch		;8ad7   ; quince sprites
sprites_tierra:		; BC bytes de 0xE333, desde el sprite 2
	ld hl,0e333h		;8ada   ; los sprites de la pagina de tierra
	ld de,03b08h		;8add
	call 0005ch		;8ae0   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la VRAM
	ret			;8ae3
aterriza_paso:
	ld a,(0e332h)		;8ae4   ; si ha perdido la vida
	and a			;8ae7
	call z,anima_gente		;8ae8   ; la gente
	ld a,(0e312h)		;8aeb   ; el paso dentro del aterrizaje
	call salta		;8aee

; ----------------------------------------------------------------------
; DATOS t_aterriza: 0: baja. 1: el rodillo pinta la capital. 2: espera a la
;   musica
;   0x8af1..0x8af7  (6 bytes)
DATA_t_aterriza:
	defw 08af7h,08b36h,08b7bh	; 8af1  -> aterriza_baja aterriza_escribe aterriza_espera

; ======================================================================
; CODIGO 0x8af7..0x8e43  (844 bytes)
; ======================================================================


aterriza_baja:
	ld a,(0e332h)		;8af7   ; si ha perdido la vida
	and a			;8afa
	ld bc,00470h		;8afb   ; cuatro puntos cada vez, hasta 112
	ld de,0e57fh		;8afe   ; cayendo
	jr nz,aterriza_baja_mas		;8b01   ; golpeado
	ld c,048h		;8b03   ; hasta 72: encima del edificio
	ld hl,0e32fh		;8b05   ; cuenta para mover las alas
	inc (hl)			;8b08   ; mueve las alas
	bit 0,(hl)		;8b09
	jr z,aterriza_baja_mas		;8b0b   ; par: esta
	ld de,0e47fh		;8b0d   ; la otra postura
aterriza_baja_mas:
	ex de,hl			;8b10
	call mueve_karamaru		;8b11   ; y lo mueve
	ret nz			;8b14   ; aun baja
	ld hl,0e332h		;8b15   ; si ha perdido la vida
	ld a,(hl)			;8b18
	and a			;8b19
	ld de,0e7ffh		;8b1a   ; posado
	ld a,010h		;8b1d   ; 16 cuadros
	jr z,aterriza_quieto		;8b1f   ; bien
	ld de,0e83fh		;8b21   ; o estrellado
	ld a,001h		;8b24   ; y sin esperar
aterriza_quieto:
	ld (0e30eh),a		;8b26   ; cuenta atras de la escena
	ex de,hl			;8b29
	ld de,01a80h		;8b2a
	ld bc,00040h		;8b2d
	call 0005ch		;8b30   ; BIOS LDIRVM - Block transfers to VRAM from memory | los dos sprites
	jp aterriza_siguiente		;8b33
aterriza_escribe:
	ld hl,0e30eh		;8b36   ; cuenta atras de la escena
	dec (hl)			;8b39
	ret nz			;8b3a   ; aun no
	ld (hl),004h		;8b3b   ; cada cuatro pasos
	ld hl,0e332h		;8b3d   ; si ha perdido la vida
	ld a,(hl)			;8b40
	and a			;8b41
	jr nz,aterriza_escrito		;8b42   ; golpeado: nada que escribir
	ld hl,0e380h		;8b44   ; lo que le queda por pintar al rodillo
	dec (hl)			;8b47   ; una pasada menos
	jr z,aterriza_escrito		;8b48   ; ha acabado
	bit 0,(hl)		;8b4a   ; una vez si y otra no
	jr nz,aterriza_rodillo		;8b4c   ; solo mueve el rodillo
	ld hl,(0e383h)		;8b4e   ; en que casilla va
	ex de,hl			;8b51
	ld hl,(0e381h)		;8b52   ; que trozo del letrero toca
	ld b,002h		;8b55   ; dos casillas: media letra
	call pon_fila		;8b57   ; a la pantalla
	ld (0e381h),hl		;8b5a   ; lo que viene despues
	ex de,hl			;8b5d
	ld (0e383h),hl		;8b5e   ; la fila de abajo
aterriza_rodillo:
	ld hl,0e343h		;8b61   ; los sprites del rodillo
	ld b,003h		;8b64   ; los tres sprites del rodillo
aterriza_rodillo_baja:
	ld a,004h		;8b66   ; cuatro puntos hacia abajo
	add a,(hl)			;8b68
	ld (hl),a			;8b69   ; bajada
	inc hl			;8b6a
	inc hl			;8b6b
	inc hl			;8b6c
	inc hl			;8b6d
	djnz aterriza_rodillo_baja		;8b6e   ; los tres
	ret			;8b70
aterriza_escrito:
	ld a,030h		;8b71   ; 48 pasos
	ld (0e30eh),a		;8b73   ; cuenta atras de la escena
aterriza_siguiente:
	ld hl,0e312h		;8b76   ; el paso dentro del aterrizaje
	inc (hl)			;8b79   ; uno mas
	ret			;8b7a
aterriza_espera:
	call voz_a_acabada		;8b7b
	ret nz			;8b7e   ; hasta que acabe la musica
	xor a			;8b7f
	ld hl,0e312h		;8b80   ; el paso dentro del aterrizaje
	ld (hl),a			;8b83   ; el aterrizaje, desde el principio
	dec hl			;8b84
	ld (hl),a			;8b85   ; y la llegada
	dec hl			;8b86
	ld (hl),002h		;8b87   ; sortear otro destino
	ld de,0e332h		;8b89   ; si ha perdido la vida
	ld a,(de)			;8b8c
	and a			;8b8d
	ret z			;8b8e   ; ha llegado bien
	xor a			;8b8f
	ld (de),a			;8b90   ; golpeado
	inc (hl)			;8b91   ; el mismo destino: al despegue
	ex de,hl			;8b92
	ld hl,0e302h		;8b93   ; las vidas
	dec (hl)			;8b96   ; una vida menos
	ret nz			;8b97   ; quedan
	ld a,00bh		;8b98   ; la 11
	ld (0e31eh),a		;8b9a   ; la musica del final
	ld a,006h		;8b9d   ; la parte 6
	ld (de),a			;8b9f
	ld hl,09682h		;8ba0   ; el sprite 4C
	ld de,0e33bh		;8ba3   ; los sprites del avion
	ld bc,00004h		;8ba6
	ldir		;8ba9   ; el tercer sprite
	ld hl,0b85fh		;8bab   ; tres dibujos: Karamaru con una aureola
	ld de,01a60h		;8bae
	ld c,060h		;8bb1
	call 0005ch		;8bb3   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09624h		;8bb6   ; "GAME  OVER"
mensaje:		; Doce letras de HL en el centro de la pagina de tierra
	ld de,03c4ah		;8bb9
	ld b,00ch		;8bbc
	call pon_fila		;8bbe   ; a la pantalla
	ret			;8bc1

; ----------------------------------------------------------------------
; ===== PARTE 6: EL FINAL =====
; ----------------------------------------------------------------------
parte_final:		; Karamaru sube al cielo mientras dura la musica
	call voz_a_acabada		;8bc2   ; suena la del final?
	jr z,a_la_portada		;8bc5   ; acabada: a la portada
	ld hl,0e333h		;8bc7   ; los sprites de la pagina de tierra
	ld b,003h		;8bca   ; tres sprites
	ld a,(hl)			;8bcc
	cp 0e0h		;8bcd   ; ya se ha ido
	ret z			;8bcf
final_sube:
	ld a,0ffh		;8bd0   ; un punto hacia arriba
	add a,(hl)			;8bd2
	ld (hl),a			;8bd3   ; subido
	inc hl			;8bd4
	inc hl			;8bd5
	inc hl			;8bd6
	inc hl			;8bd7
	djnz final_sube		;8bd8   ; los tres
	ld bc,0000ch		;8bda   ; doce bytes
	call sprites_tierra		;8bdd   ; a la pantalla
	ret			;8be0
a_la_portada:
	pop hl			;8be1   ; fuera del bucle de IDLE
	ld hl,(0eae2h)		;8be2   ; los parametros del CALL
	ld a,001h		;8be5   ; A = 1: el programa vuelve a la linea 20
	call deja_a		;8be7   ; en la primera variable
	ld hl,(0eae4h)		;8bea   ; el segundo parametro del CALL
deja_a:
	ld (hl),a			;8bed   ; el byte bajo
	inc hl			;8bee
	ld (hl),000h		;8bef   ; y el alto
	ret			;8bf1
musica_tierra:		; Cuando calla la de la llegada empieza la de tierra; si son las 47, la de la vuelta completa y una vida mas
	call voz_a_acabada		;8bf2   ; suena la de la llegada?
	ret nz			;8bf5   ; aun suena
	ld hl,0e31fh		;8bf6   ; si ya se ha pedido la musica del aterrizaje
	ld a,(hl)			;8bf9
	and a			;8bfa
	ret nz			;8bfb   ; ya esta pedida
	dec (hl)			;8bfc   ; pedida
	ld hl,0e31eh		;8bfd   ; que sonido hay que empezar
	ld a,(0e316h)		;8c00   ; cuantas provincias lleva visitadas
	ld (hl),008h		;8c03   ; la de siempre
	cp 02fh		;8c05   ; las 47?
	ret nz			;8c07   ; no: ya esta
	inc (hl)			;8c08   ; la de la vuelta entera
	ld hl,0e302h		;8c09   ; las vidas
	ld a,(hl)			;8c0c   ; seis?
	cp 006h		;8c0d   ; es el maximo
	jr z,enhorabuena		;8c0f   ; ya tiene seis
	inc (hl)			;8c11   ; una vida mas
enhorabuena:
	ld hl,0abaeh		;8c12   ; "shuku": enhorabuena
	ld de,00200h		;8c15   ; en el hueco de "siguiente"
	ld bc,00060h		;8c18
	push hl			;8c1b
	push bc			;8c1c
	call 0005ch		;8c1d   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la VRAM
	pop bc			;8c20
	pop hl			;8c21
	add hl,bc			;8c22
	ld de,00300h		;8c23   ; "nihon isshuu": la vuelta a Japon
	ld c,080h		;8c26   ; en el del nombre
	call 0005ch		;8c28   ; BIOS LDIRVM - Block transfers to VRAM from memory | cuatro kanji
	ret			;8c2b
suma_vuelta:
	ld hl,0e303h		;8c2c   ; la vuelta por la que va
	ld de,00280h		;8c2f   ; en las casillas 50
	ld b,001h		;8c32   ; una cifra: tras la 9, la 0
	push hl			;8c34
	push bc			;8c35
	call suma_uno		;8c36   ; uno mas
	pop bc			;8c39
	pop hl			;8c3a
	call pon_cifras		;8c3b   ; y a la pantalla
	ret			;8c3e
suma_uno:		; Uno mas en un numero de B cifras; HL, la ultima
	inc (hl)			;8c3f   ; uno mas
	ld a,(hl)			;8c40
	cp 00ah		;8c41   ; se pasa de 9?
	ret nz			;8c43   ; sin llevarse nada
	ld (hl),000h		;8c44   ; un 0, y a la de delante
	dec hl			;8c46
	djnz suma_uno		;8c47   ; si la hay
	ret			;8c49
pon_vidas:		; A cuervos, abajo a la derecha
	push af			;8c4a
	ld hl,03ad7h		;8c4b   ; la fila 22
	push hl			;8c4e
	xor a			;8c4f
	ld bc,00007h		;8c50   ; siete casillas
	call 00056h		;8c53   ; BIOS FILVRM - Fills VRAM with value | en blanco
	pop hl			;8c56
	pop af			;8c57
	and a			;8c58   ; ninguna
	ret z			;8c59
	ld b,a			;8c5a
pon_vidas_otra:
	ld a,00fh		;8c5b   ; un cuervo
	call 0004dh		;8c5d   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8c60
	djnz pon_vidas_otra		;8c61   ; los que sean
	ret			;8c63
borra_mensaje:
	ld hl,03ceah		;8c64   ; en el centro
	ld a,010h		;8c67   ; cielo
	ld bc,0000ch		;8c69   ; doce casillas
	call 00056h		;8c6c   ; BIOS FILVRM - Fills VRAM with value | borradas
	ret			;8c6f
avion:		; Cuatro puntos a la derecha. Cada dieciseis deja detras un trozo del letrero
	ld b,002h		;8c70   ; los dos sprites
	ld hl,0e33ch		;8c72   ; la X del avion
	ld c,(hl)			;8c75   ; donde estaba el primero
avion_sprite:
	ld a,004h		;8c76
	add a,(hl)			;8c78   ; mas a la derecha
	ld (hl),a			;8c79
	cp 020h		;8c7a   ; ha pasado de 32?
	jr nz,avion_borde		;8c7c   ; no
	push hl			;8c7e
	inc hl			;8c7f
	inc hl			;8c80
	ld a,(hl)			;8c81
	rlca			;8c82   ; aun con el bit que le resta 32?
	jr nc,avion_sprite_x		;8c83
	res 7,(hl)		;8c85   ; fuera
	pop hl			;8c87
	ld (hl),000h		;8c88   ; y otra vez desde 0: es el mismo sitio
	push hl			;8c8a
avion_sprite_x:
	pop hl			;8c8b
avion_borde:
	ld a,(hl)			;8c8c
	cp 0fch		;8c8d   ; el final de la pantalla?
	jr nz,avion_otro		;8c8f
	dec hl			;8c91
	ld (hl),0d1h		;8c92   ; escondido
	inc hl			;8c94
avion_otro:
	inc hl			;8c95
	inc hl			;8c96
	inc hl			;8c97
	inc hl			;8c98
	djnz avion_sprite		;8c99   ; los dos
	ld a,c			;8c9b
	cp 020h		;8c9c
	ret c			;8c9e   ; aun no asoma
	and 00fh		;8c9f   ; cada 16 puntos
	ret nz			;8ca1   ; aun no toca
	ld hl,(0e385h)		;8ca2   ; donde cae el trozo siguiente
	ld e,(hl)			;8ca5   ; donde cae
	inc hl			;8ca6
	ld d,(hl)			;8ca7
	inc hl			;8ca8
	ld a,d			;8ca9   ; el final?
	cp 0ffh		;8caa
	jr z,avion_mensaje		;8cac
	or e			;8cae
	ret z			;8caf   ; nada mas
	ld (0e385h),hl		;8cb0   ; donde cae el trozo siguiente
	ld hl,(0e387h)		;8cb3   ; que trozo es
	ld bc,00202h		;8cb6   ; una letra: 2 x 2
	call pon_bloque		;8cb9   ; detras del avion
	ld (0e387h),hl		;8cbc   ; que trozo es
	ret			;8cbf
avion_mensaje:
	ld e,(hl)			;8cc0   ; y lo que va al centro: el icono y lo famoso
	inc hl			;8cc1
	ld d,(hl)			;8cc2
	inc hl			;8cc3
	ld (0e385h),hl		;8cc4   ; donde cae el trozo siguiente
	ex de,hl			;8cc7
	ld de,03ceah		;8cc8
	ld b,00ch		;8ccb
	jp pon_fila		;8ccd   ; a la pantalla
que_hay_debajo:		; Busca la provincia que hay bajo el punto. Si es el destino, ha llegado. Si ha cambiado, escribe su nombre
	ld a,(0e38eh)		;8cd0   ; el dibujo del punto
	cp 04ch		;8cd3   ; el punto?
	ret nz			;8cd5   ; no: esta escondido
	call busca_provincia		;8cd6   ; la busca
	push hl			;8cd9
	dec hl			;8cda
	ld de,0e32eh		;8cdb   ; la X del destino
	ld a,(de)			;8cde
	cp (hl)			;8cdf   ; la X?
	jr nz,debajo_cambia		;8ce0   ; no es el destino
	dec hl			;8ce2
	dec de			;8ce3
	ld a,(de)			;8ce4
	cp (hl)			;8ce5   ; la Y?
	jr nz,debajo_cambia		;8ce6   ; tampoco
	ld c,b			;8ce8   ; las que faltaban por mirar
	ld b,000h		;8ce9
	ld hl,0e89fh		;8ceb   ; una marca por provincia visitada
	add hl,bc			;8cee   ; su sitio
	dec (hl)			;8cef   ; su marca: visitada
	ld hl,0e310h		;8cf0   ; en que parte va el juego
	ld (hl),005h		;8cf3   ; la parte 5
	ld hl,0e316h		;8cf5   ; cuantas provincias lleva visitadas
	inc (hl)			;8cf8   ; una mas
	dec hl			;8cf9
	ld (hl),00fh		;8cfa   ; 15 sorteos ya gastados
debajo_cambia:
	pop hl			;8cfc
	xor a			;8cfd   ; sin cambios
	ld de,0e324h		;8cfe   ; si acaba de cambiar de provincia
	ld (de),a			;8d01
	ld a,(0e325h)		;8d02   ; la provincia que tenia debajo
	cp l			;8d05
	jr nz,debajo_nombre		;8d06   ; distinta
	ld a,(0e326h)		;8d08   ; la provincia que tenia debajo, byte alto
	cp h			;8d0b
	jr z,debajo_apunta		;8d0c   ; es la misma
debajo_nombre:
	ld a,0ffh		;8d0e   ; ha cambiado
	ld (de),a			;8d10
	push hl			;8d11
	call pon_nombre_debajo		;8d12   ; su nombre, abajo
	pop hl			;8d15
debajo_apunta:
	ld (0e325h),hl		;8d16   ; la provincia que tenia debajo
	ret			;8d19
le_toca:		; Acarreo si el sprite de HL no toca el centro (D, E)
	ld a,(hl)			;8d1a   ; la Y del sprite
	inc hl			;8d1b
	cp d			;8d1c   ; mas abajo
	jr c,no_le_toca		;8d1d
	add a,0f0h		;8d1f   ; 16 puntos antes
	cp d			;8d21
	jr nc,no_le_toca		;8d22   ; mas arriba
	ld a,(hl)			;8d24   ; la X del sprite
	cp e			;8d25
	jr c,no_le_toca		;8d26   ; mas a la derecha
	add a,0f0h		;8d28   ; 16 puntos antes
	cp e			;8d2a
	jr nc,no_le_toca		;8d2b   ; mas a la izquierda
	and a			;8d2d   ; le toca
	ret			;8d2e
no_le_toca:
	scf			;8d2f
	ret			;8d30

; ----------------------------------------------------------------------
; ===== LOS GOLPES =====
; ----------------------------------------------------------------------
golpes:
	call pon_tiempo		;8d31   ; el tiempo, en pantalla
	ld a,(0e332h)		;8d34   ; se ha acabado?
	and a			;8d37
	jr nz,golpeado		;8d38   ; como si le hubieran dado
	ld de,05058h		;8d3a   ; el sitio de Karamaru, 8 puntos antes; las aguilas llevan 32 de mas en la X porque su color tiene el bit 7
	ld b,006h		;8d3d   ; las aguilas
	ld hl,0e396h		;8d3f   ; las seis aguilas
golpe_aguila:
	call le_toca		;8d42   ; le da?
	jr c,golpe_aguila_otra		;8d45   ; no le toca
golpeado:
	ld hl,0e310h		;8d47   ; en que parte va el juego
	ld (hl),005h		;8d4a   ; la parte 5
	ld a,0ffh		;8d4c
	ld (0e332h),a		;8d4e   ; ha perdido la vida
	and 00fh		;8d51   ; 15 cuadros quieto
	ld (0e30eh),a		;8d53   ; cuenta atras de la escena
	jr pon_sprites		;8d56   ; y a la pantalla
golpe_aguila_otra:
	inc hl			;8d58
	inc hl			;8d59
	inc hl			;8d5a
	djnz golpe_aguila		;8d5b   ; las seis
	ld b,00ah		;8d5d   ; las nubes
	ld hl,0e3aeh		;8d5f   ; las diez nubes
golpe_nube:
	call le_toca		;8d62   ; le da?
	jr c,golpe_nube_otra3		;8d65   ; no le toca
	inc hl			;8d67
	inc hl			;8d68
	ld a,(hl)			;8d69   ; su color
	cp 08fh		;8d6a   ; blanca: la atraviesa
	jr z,golpe_nube_otra		;8d6c
	cp 08dh		;8d6e   ; rosa?
	jr z,golpe_guia		;8d70   ; trae al guia
	ld (hl),08fh		;8d72   ; enfadada: se le pasa
	dec hl			;8d74
	ld (hl),008h		;8d75   ; y es una nube grande
	ld a,020h		;8d77   ; 32 cuadros por paso
	ld (0e327h),a		;8d79   ; Karamaru, frenado
	jr golpe_nube_otra2		;8d7c
golpe_guia:
	ld a,0ffh		;8d7e
	ld (0e322h),a		;8d80   ; hay guia, y para un buen rato
	ld de,0e391h		;8d83   ; sale de donde estaba la nube
	dec hl			;8d86
	dec hl			;8d87
	dec hl			;8d88
	ld a,(hl)			;8d89
	ld (hl),0d1h		;8d8a   ; que desaparece
	ld (de),a			;8d8c   ; su Y
	inc hl			;8d8d
	inc de			;8d8e
	ld a,(hl)			;8d8f
	ld (de),a			;8d90   ; y su X
	inc de			;8d91
	ex de,hl			;8d92
	ld (hl),048h		;8d93   ; el dibujo del pajaro
	inc hl			;8d95
	ld (hl),089h		;8d96   ; y su color, el rojo
	jr pon_sprites		;8d98
golpe_nube_otra3:
	inc hl			;8d9a
golpe_nube_otra2:
	inc hl			;8d9b
golpe_nube_otra:
	inc hl			;8d9c
	djnz golpe_nube		;8d9d   ; las diez
pon_sprites:		; A la VRAM: el punto del mapa (o el guia, uno cada cuadro), las aguilas y las nubes
	ld de,0e38ch		;8d9f   ; el punto del mapa: Y, X, dibujo y color
	ld a,(0e322h)		;8da2   ; si va el pajaro guia
	and a			;8da5
	jr z,pon_punto		;8da6   ; solo el punto
	ld hl,0e390h		;8da8   ; un cuadro el punto y otro el guia
	dec (hl)			;8dab   ; un cuadro
	bit 0,(hl)		;8dac   ; par o impar?
	jr z,pon_punto		;8dae   ; el punto
	ld de,0e391h		;8db0   ; y otro el guia
pon_punto:
	ex de,hl			;8db3
	ld de,03b04h		;8db4   ; el sprite 1
	ld bc,00004h		;8db7
	call 0005ch		;8dba   ; BIOS LDIRVM - Block transfers to VRAM from memory | cuatro bytes
	ld hl,0e396h		;8dbd   ; las seis aguilas
	ld de,03b3ch		;8dc0   ; del 15 en adelante
	ld bc,00040h		;8dc3   ; dieciseis sprites
	call 0005ch		;8dc6   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la VRAM
	ret			;8dc9
salta:		; Detras de cada call a esta rutina va una tabla de direcciones: salta a la numero A
	pop hl			;8dca   ; la tabla
	add a,a			;8dcb   ; a dos bytes
	ld c,a			;8dcc
	ld b,000h		;8dcd
	add hl,bc			;8dcf   ; la entrada
	ld e,(hl)			;8dd0   ; la direccion
	inc hl			;8dd1
	ld d,(hl)			;8dd2
	ex de,hl			;8dd3
	jp (hl)			;8dd4   ; y no vuelve
pon_tiempo:
	ld hl,0e31ah		;8dd5   ; el tiempo, en tres cifras
	ld de,00120h		;8dd8   ; las casillas 24
	ld b,003h		;8ddb   ; tres cifras
pon_cifras:		; B cifras de HL, en grande, desde la casilla de DE
	ld a,(hl)			;8ddd   ; la cifra
	inc hl			;8dde
	push hl			;8ddf
	push bc			;8de0
	ld hl,0b8bfh		;8de1   ; los diez dibujos
	ld bc,00020h		;8de4   ; 32 bytes cada uno
pon_cifras_busca:
	and a			;8de7
	jr z,pon_cifras_una		;8de8
	add hl,bc			;8dea   ; el siguiente
	dec a			;8deb
	jr pon_cifras_busca		;8dec
pon_cifras_una:
	push bc			;8dee
	push de			;8def
	call 0005ch		;8df0   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la VRAM
	pop hl			;8df3
	pop bc			;8df4
	add hl,bc			;8df5   ; la siguiente
	ex de,hl			;8df6
	pop bc			;8df7
	pop hl			;8df8
	djnz pon_cifras		;8df9   ; las que sean
	ret			;8dfb
por_donde_entra:		; Da la Y en E y la X en D de lo que va a entrar, desde un borde. Acarreo si alli ya hay bastantes sprites
	ld a,(0e300h)		;8dfc   ; el azar de este cuadro
	scf			;8dff   ; impar
	rla			;8e00
	ld c,a			;8e01
	bit 2,a		;8e02   ; por los lados?
	jr nz,entra_de_lado		;8e04   ; si
	call bordes_libres		;8e06   ; hay sitio?
	ret c			;8e09
	ld d,c			;8e0a   ; la X, al azar
	ld e,0f0h		;8e0b   ; por arriba
	bit 3,c		;8e0d
	jr nz,entra_vale		;8e0f   ; hacia abajo
	ld e,0c0h		;8e11   ; o por abajo
	jr entra_vale		;8e13
entra_de_lado:
	call altura_libre		;8e15   ; una altura libre
	ret c			;8e18
	ld e,a			;8e19
	ld d,000h		;8e1a   ; por la izquierda
	bit 3,c		;8e1c
	jr nz,entra_comprueba		;8e1e   ; desde ella
	ld d,0a7h		;8e20   ; o por la derecha
entra_comprueba:
	cp 0c0h		;8e22   ; fuera de la pantalla?
	jr c,entra_vale		;8e24
	scf			;8e26   ; no vale
	ret			;8e27
entra_vale:
	and a			;8e28
	ret			;8e29
hueco:		; Busca un sprite escondido entre B, cada DE bytes. Z si lo hay
	ld a,(hl)			;8e2a
	and 0f0h		;8e2b
	cp 0d0h		;8e2d   ; D0-DF: escondido
	ret z			;8e2f
	add hl,de			;8e30
	djnz hueco		;8e31   ; el siguiente
	or 001h		;8e33   ; ninguno
	ret			;8e35
edificio_fila:		; Once casillas de pared, y a la fila de abajo
	ld a,02fh		;8e36   ; la pared
	ld bc,0000bh		;8e38   ; once casillas
	call 00056h		;8e3b   ; BIOS FILVRM - Fills VRAM with value | puestas
	ld bc,00020h		;8e3e
	add hl,bc			;8e41
	ret			;8e42

; ----------------------------------------------------------------------
; DATOS t_puerta: La puerta del edificio: 3 x 2 casillas (la septima no se
;   usa)
;   0x8e43..0x8e4a  (7 bytes)
DATA_t_puerta:
	defb 002h,002h,002h	; 8e43
	defb 001h,001h,001h,001h	; 8e46

; ----------------------------------------------------------------------
; DATOS t_esquina: Cada esquina de arriba del edificio, recortada: 2 x 4
;   casillas de cielo
;   0x8e4a..0x8e52  (8 bytes)
DATA_t_esquina:
	defb 010h,010h	; 8e4a
	defb 010h,010h	; 8e4c
	defb 010h,010h	; 8e4e
	defb 010h,010h	; 8e50

; ======================================================================
; CODIGO 0x8e52..0x902c  (474 bytes)
; ======================================================================


fuegos:		; Con las 47 visitadas: ocho fuegos artificiales que cambian de color
	ld a,(0e316h)		;8e52   ; cuantas provincias lleva visitadas
	cp 02fh		;8e55   ; las 47?
	ret nz			;8e57   ; aun no
	ld hl,0e36fh		;8e58   ; fuegos: cuando parpadean
	dec (hl)			;8e5b   ; el reloj de los fuegos
	bit 1,(hl)		;8e5c   ; parpadean
	ret z			;8e5e
	ld b,008h		;8e5f   ; ocho
	ld de,0e352h		;8e61   ; el color del primero
	inc hl			;8e64
fuego:
	dec (hl)			;8e65   ; le toca?
	jr nz,fuego_otro		;8e66   ; aun no
	inc hl			;8e68
	ld c,001h		;8e69   ; cada vez
	dec (hl)			;8e6b   ; el color que sigue
	ld a,(hl)			;8e6c
	jr nz,fuego_color		;8e6d
	ld (hl),00fh		;8e6f   ; desde el blanco
	ld c,01fh		;8e71   ; y espera 31
fuego_color:
	dec hl			;8e73
	ld (hl),c			;8e74   ; lo que espera
	ld (de),a			;8e75   ; a su sprite
fuego_otro:
	inc hl			;8e76
	inc hl			;8e77
	inc de			;8e78
	inc de			;8e79
	inc de			;8e7a
	inc de			;8e7b
	djnz fuego		;8e7c   ; los ocho
	ret			;8e7e
anima_gente:		; Cada vez, una de las dieciseis personas, al azar, levanta o baja un brazo
	call musica_tierra		;8e7f   ; la musica
	ld a,(0e300h)		;8e82   ; el azar de este cuadro
	ld b,a			;8e85
	and 00fh		;8e86   ; de 0 a 15
	push af			;8e88
	ld hl,0970ch		;8e89   ; donde esta cada una
anima_cual:
	and a			;8e8c
	jr z,anima_donde		;8e8d
	dec a			;8e8f
	inc hl			;8e90   ; dos bytes por persona
	inc hl			;8e91
	jr anima_cual		;8e92
anima_donde:
	ld a,(hl)			;8e94
	inc hl			;8e95
	ld h,(hl)			;8e96
	ld l,a			;8e97   ; su cabeza
	dec hl			;8e98   ; la casilla de antes
	ld c,008h		;8e99   ; el brazo izquierdo
	bit 4,b		;8e9b   ; que brazo?
	jr z,anima_quita		;8e9d   ; ese brazo
	inc hl			;8e9f   ; o la de despues
	inc hl			;8ea0
	inc c			;8ea1   ; el derecho
anima_quita:
	bit 5,b		;8ea2   ; arriba o abajo?
	jr z,anima_clase		;8ea4   ; lo levanta
	ld c,001h		;8ea6   ; lo baja
anima_clase:
	pop af			;8ea8
	ld b,a			;8ea9
	and 0fch		;8eaa   ; de la 4 en adelante?
	jr z,anima_pon		;8eac   ; las cuatro primeras
	dec c			;8eae
	jr nz,anima_clase_2		;8eaf
	ld c,028h		;8eb1   ; bajarlo: la casilla del suelo
anima_clase_2:
	inc c			;8eb3
	inc c			;8eb4
	inc c			;8eb5
	ld a,b			;8eb6
	cp 00ah		;8eb7   ; de la 4 a la 9
	jr c,anima_pon		;8eb9   ; detras hay cielo o suelo
	ld a,c			;8ebb
	inc c			;8ebc
	inc c			;8ebd
	ld a,c			;8ebe
	cp 02dh		;8ebf   ; era bajarlo?
	jr nz,anima_pon		;8ec1   ; se queda levantado
	ld c,02fh		;8ec3   ; pues la pared
anima_pon:
	ld a,c			;8ec5
	cp 001h		;8ec6
	jr nz,anima_escribe		;8ec8   ; el 1 es el cielo
	ld a,010h		;8eca
anima_escribe:
	call 0004dh		;8ecc   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8ecf

; ----------------------------------------------------------------------
; ===== LA PAGINA DE TIERRA =====
; ----------------------------------------------------------------------
pagina_tierra:		; La segunda tabla de nombres, en 0x3C00: el paisaje de la provincia, cinco nubes y los numeros
	ld hl,03c00h		;8ed0
	ld a,010h		;8ed3   ; cielo
	ld bc,00300h		;8ed5   ; 768 casillas
	call 00056h		;8ed8   ; BIOS FILVRM - Fills VRAM with value
	ld a,0d1h		;8edb   ; D1: escondidas
	ld bc,00018h		;8edd   ; las seis aguilas
	ld hl,0e396h		;8ee0   ; las seis aguilas
	call rellena		;8ee3   ; escondidas
	ld hl,03b00h		;8ee6   ; y todos los sprites
	ld bc,00080h		;8ee9
	call 00056h		;8eec   ; BIOS FILVRM - Fills VRAM with value
	ld bc,00f02h		;8eef   ; R#2: esta pagina
	call 00047h		;8ef2   ; BIOS WRTVDP - Writes data in the VDP-register | la ensena
	ld a,(0e308h)		;8ef5   ; nivel: el color del cielo
	or 0f0h		;8ef8   ; blanco sobre el cielo
	push af			;8efa
	ld d,003h		;8efb   ; tres grupos de 16 casillas
	ld hl,02500h		;8efd
	call color_grupos		;8f00   ; los pone
	pop af			;8f03
	push af			;8f04   ; y dos mas
	ld d,002h		;8f05
	ld hl,02200h		;8f07
	call color_grupos		;8f0a   ; los pone
	pop af			;8f0d
	ld bc,00040h		;8f0e   ; ocho casillas
	ld hl,0e9ffh		;8f11   ; sitio para montar los colores
	push bc			;8f14
	push hl			;8f15
	call rellena		;8f16
	pop hl			;8f19
	pop bc			;8f1a
	ld de,02240h		;8f1b   ; las 48 a 4F: el fondo de "siguiente"
	call tres_tercios		;8f1e   ; en su sitio
	ld a,01fh		;8f21   ; negro sobre blanco
	ld d,001h		;8f23
	ld hl,02400h		;8f25   ; las 80 a 8F: el letrero de la capital
	call color_grupos		;8f28   ; en su sitio
	ld hl,09d12h		;8f2b   ; "youkoso": bienvenido
	ld de,00200h		;8f2e
	ld c,066h		;8f31   ; y una nube
	call pon_tres_letras		;8f33   ; en su sitio
	ld a,(0e309h)		;8f36   ; el paisaje de la provincia
	ld b,a			;8f39
	ld a,(0e332h)		;8f3a   ; si ha perdido la vida
	and a			;8f3d   ; golpeado?
	jr z,tierra_paisaje		;8f3e
	ld b,000h		;8f40   ; siempre en el monte
tierra_paisaje:
	inc b			;8f42
	ld hl,0aff2h		;8f43   ; las seis palabras de cada paisaje
	ld de,0000ch		;8f46   ; a 12 bytes
tierra_paisaje_busca:
	add hl,de			;8f49
	djnz tierra_paisaje_busca		;8f4a   ; el que toca
	call lee_palabra		;8f4c   ; 1: los dibujos
	push de			;8f4f
	ld de,00920h		;8f50   ; las casillas 24 a 2E
	ld bc,00058h		;8f53
	push hl			;8f56
	push bc			;8f57
	ld a,002h		;8f58   ; en los dos tercios de abajo
	call varios_tercios		;8f5a   ; a la VRAM
	pop bc			;8f5d
	pop hl			;8f5e
	add hl,bc			;8f5f
	ld bc,00080h		;8f60   ; y las A0 a AF
	ld de,00d00h		;8f63
	ld a,002h		;8f66
	call varios_tercios		;8f68   ; a la VRAM
	pop hl			;8f6b
	call lee_palabra		;8f6c   ; 2: los colores de las primeras
	push de			;8f6f
	ld de,02920h		;8f70
	ld bc,00060h		;8f73
	ld a,002h		;8f76
	call color_comprimido		;8f78   ; a la VRAM
	pop hl			;8f7b
	call lee_palabra		;8f7c   ; 3: y los de las otras
	push de			;8f7f
	ld de,02d00h		;8f80
	ld bc,00080h		;8f83
	ld a,002h		;8f86
	call color_comprimido		;8f88   ; a la VRAM
	pop hl			;8f8b
	call lee_palabra		;8f8c   ; 4: cuantas casillas
	push hl			;8f8f
	pop bc			;8f90
	ex de,hl			;8f91
	call lee_palabra		;8f92   ; 5: donde empiezan
	push hl			;8f95
	ex de,hl			;8f96
	call lee_palabra		;8f97   ; 6: y cuales son
	pop de			;8f9a
	call 0005ch		;8f9b   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la tabla de nombres
	ld a,(0e332h)		;8f9e   ; si ha perdido la vida
	and a			;8fa1
	ld a,005h		;8fa2   ; cinco nubes
	jr z,tierra_nubes		;8fa4
	rlca			;8fa6   ; diez, si le han dado
tierra_nubes:
	ld b,a			;8fa7
	ld hl,09734h		;8fa8   ; donde van
tierra_nube:
	ld e,(hl)			;8fab
	inc hl			;8fac
	ld d,(hl)			;8fad
	inc hl			;8fae
	push hl			;8faf
	push bc			;8fb0
	ld hl,09730h		;8fb1   ; 2 x 2
	ld bc,00202h		;8fb4
	call pon_bloque		;8fb7   ; en su sitio
	pop bc			;8fba
	pop hl			;8fbb
	djnz tierra_nube		;8fbc   ; las que sean
	ld hl,09568h		;8fbe   ; los numeros grandes
	ld bc,00202h		;8fc1
	ld de,03c01h		;8fc4   ; la vuelta
	call pon_bloque		;8fc7
	ld bc,00402h		;8fca
	ld de,03c04h		;8fcd   ; y las visitadas
	call pon_bloque		;8fd0   ; en su sitio
	ld a,(0e308h)		;8fd3   ; nivel: el color del cielo
	or 0f0h		;8fd6   ; blanco sobre el cielo
color_numeros:		; A: el color de las casillas del tiempo, de la vuelta y de las visitadas; y los de la gente
	ld bc,00060h		;8fd8
	ld hl,02120h		;8fdb
	push bc			;8fde
	push af			;8fdf
	call 00056h		;8fe0   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02280h		;8fe3   ; y las 50 a 5B: la vuelta y las visitadas
	pop af			;8fe6
	pop bc			;8fe7
	call 00056h		;8fe8   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0902ch		;8feb   ; los colores de las casillas 4 y 5
	ld de,02820h		;8fee
	ld bc,00010h		;8ff1   ; en el segundo y el tercer tercio
	ld a,002h		;8ff4
	call color_comprimido		;8ff6
	ld hl,09037h		;8ff9   ; y los de la 8 y la 9
	ld de,02840h		;8ffc
	ld bc,00010h		;8fff
	ld a,002h		;9002
color_comprimido:		; Lee cuantos y que color hasta un 0, y lo pone A veces. Donde el fondo es 0 pone el color del cielo
	push af			;9004
	push de			;9005
	ld de,0e9ffh		;9006   ; sitio para montar los colores
	push de			;9009
	push bc			;900a
color_comprimido_otro:
	ld a,(hl)			;900b
	and a			;900c
	jr z,color_comprimido_fin		;900d   ; el final
	ld b,a			;900f
	inc hl			;9010
	ld a,(hl)			;9011
	and 00fh		;9012   ; lleva fondo?
	ld a,(hl)			;9014   ; el color entero
	jr nz,color_comprimido_pon		;9015
	ld a,(0e308h)		;9017   ; nivel: el color del cielo
	and 00fh		;901a   ; no: el del cielo
	or (hl)			;901c   ; con el del cielo detras
color_comprimido_pon:
	inc hl			;901d
color_comprimido_mas:
	ld (de),a			;901e
	inc de			;901f
	djnz color_comprimido_mas		;9020   ; tantas veces
	jr color_comprimido_otro		;9022
color_comprimido_fin:
	pop bc			;9024
	pop hl			;9025
	pop de			;9026
	pop af			;9027
	call varios_tercios		;9028   ; a la VRAM
	ret			;902b

; ----------------------------------------------------------------------
; DATOS color_gente: Las casillas 4 y 5, una persona de pie: pelo, cara y
;   ropa, con el cielo detras
;   0x902c..0x9037  (11 bytes)
DATA_color_gente:
	defb 006h,0e0h	; 902c
	defb 002h,0ebh	; 902e
	defb 003h,0b0h	; 9030
	defb 003h,020h	; 9032
	defb 002h,0a0h	; 9034
	defb 000h	; 9036

; ----------------------------------------------------------------------
; DATOS color_brazos: Las casillas 8 y 9, los brazos levantados
;   0x9037..0x903a  (3 bytes)
DATA_color_brazos:
	defb 010h,0e0h,000h	; 9037

; ======================================================================
; CODIGO 0x903a..0x93f2  (952 bytes)
; ======================================================================


lee_palabra:		; HL = la palabra a la que apunta HL. DE, detras
	ld e,(hl)			;903a
	inc hl			;903b
	ld d,(hl)			;903c
	inc hl			;903d
	ex de,hl			;903e   ; la palabra, en HL
	ret			;903f
juega_alguien:		; Z si es la demostracion
	ld a,(0e313h)		;9040   ; si juega alguien (cero: demostracion)
	and a			;9043
	ret			;9044
pon_alas:		; Karamaru volando hacia A (de 1 a 8), cada vez con las alas de otra forma
	ld hl,0ffe0h		;9045   ; un sprite antes
	ld de,00020h		;9048   ; 32 bytes por direccion
	ld b,a			;904b
pon_alas_busca:
	add hl,de			;904c
	djnz pon_alas_busca		;904d   ; la que toca
	ex de,hl			;904f
	ld hl,0e32fh		;9050   ; cuenta para mover las alas
	inc (hl)			;9053
	ld a,(hl)			;9054   ; par o impar
	ld hl,0e3ffh		;9055   ; una postura
	rrca			;9058
	jr c,pon_alas_ya		;9059
	ld hl,0e4ffh		;905b   ; o la otra
pon_alas_ya:
	add hl,de			;905e
	push hl			;905f
	ld de,00100h		;9060   ; el cuerpo, negro: las casillas 20 a 23
	ld bc,00020h		;9063
	push bc			;9066
	call tres_tercios		;9067   ; a la VRAM
	pop bc			;906a
	pop hl			;906b
	ld de,00200h		;906c   ; la otra capa
	add hl,de			;906f
	ld de,01800h		;9070   ; lo blanco: el sprite 0
	call 0005ch		;9073   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la VRAM
	ret			;9076
mueve_karamaru:		; Los dos sprites de HL y HL+200, al 50 y al 54, y los mueve B puntos. Z si ya estan en C
	ld de,01a80h		;9077   ; el sprite 50
	push bc			;907a
	ld bc,00020h		;907b   ; 32 bytes
	push bc			;907e
	push de			;907f
	push hl			;9080
	call 0005ch		;9081   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la VRAM
	pop hl			;9084
	ld bc,00200h		;9085   ; la otra capa
	add hl,bc			;9088
	pop de			;9089
	ex de,hl			;908a
	pop bc			;908b
	add hl,bc			;908c
	ex de,hl			;908d
	call 0005ch		;908e   ; BIOS LDIRVM - Block transfers to VRAM from memory | el 54
	pop bc			;9091
	ld hl,0e333h		;9092   ; los sprites de la pagina de tierra
	ld a,b			;9095
	add a,(hl)			;9096   ; los dos a la vez
	ld (hl),a			;9097
	inc hl			;9098
	inc hl			;9099
	inc hl			;909a
	inc hl			;909b
	ld a,b			;909c
	add a,(hl)			;909d
	ld (hl),a			;909e
	cp c			;909f   ; ya?
	ret			;90a0

; ----------------------------------------------------------------------
; ===== QUE PROVINCIA HAY DEBAJO =====
; ----------------------------------------------------------------------
busca_provincia:		; La primera de las 47 cuyo rectangulo contiene el punto. HL queda en su tercer byte; acarreo si es mar
	ld b,02fh		;90a1
	ld hl,09934h		;90a3   ; las fichas
busca_provincia_otra:
	ld d,(hl)			;90a6   ; la Y del centro
	inc hl			;90a7
	inc hl			;90a8
	ld a,(0e38ch)		;90a9   ; la del punto
	ld e,a			;90ac
	ld a,(hl)			;90ad   ; cuanto se puede apartar, en los cuatro bits altos
	rrca			;90ae   ; a los bajos
	rrca			;90af
	rrca			;90b0
	rrca			;90b1
	call esta_cerca		;90b2   ; se aparta mas?
	jr c,busca_provincia_no		;90b5
	dec hl			;90b7
	ld d,(hl)			;90b8   ; la X del centro
	inc hl			;90b9
	ld a,(0e38dh)		;90ba   ; la del punto
	ld e,a			;90bd
	ld a,(hl)			;90be   ; en los cuatro bajos
	call esta_cerca		;90bf
	ret nc			;90c2   ; es esta
busca_provincia_no:
	ld de,00013h		;90c3   ; la ficha siguiente
	add hl,de			;90c6
	djnz busca_provincia_otra		;90c7   ; las 47
	dec hl			;90c9   ; las tres nubes que hay detras de la ultima ficha
	scf			;90ca   ; mar
	ret			;90cb
esta_cerca:		; Sin acarreo si E esta entre D-A y D+A
	and 00fh		;90cc
	ld c,a			;90ce
	ld a,d			;90cf
	sub c			;90d0   ; por abajo
	cp e			;90d1   ; justo el centro?
	jr z,si_esta_cerca		;90d2
	jp p,no_vale		;90d4   ; no llega
	add a,c			;90d7   ; por arriba
	add a,c			;90d8
	cp e			;90d9
	jr z,si_esta_cerca		;90da
	jp m,no_vale		;90dc   ; se pasa
si_esta_cerca:
	and a			;90df
	ret			;90e0
bordes_libres:		; Acarreo si algun sprite esta por debajo de la linea 128
	ld b,010h		;90e1   ; las aguilas y las nubes
	ld hl,0e396h		;90e3   ; las seis aguilas
bordes_libres_otro:
	ld a,(hl)			;90e6
	and 0f0h		;90e7
	bit 7,a		;90e9
	jr z,bordes_libres_sigue		;90eb   ; por arriba: vale
	cp 0d0h		;90ed
	jr z,bordes_libres_sigue		;90ef   ; escondido: vale
	cp 0c0h		;90f1   ; entre 128 y 191?
	jr nc,no_vale		;90f3
bordes_libres_sigue:
	inc hl			;90f5
	inc hl			;90f6
	inc hl			;90f7
	inc hl			;90f8
	djnz bordes_libres_otro		;90f9   ; los dieciseis
	and a			;90fb
	ret			;90fc
altura_libre:		; A = C + 16 si ningun sprite cae por esa altura. Acarreo si alguno molesta
	ld b,010h		;90fd
	ld hl,0e396h		;90ff   ; las seis aguilas
altura_libre_otro:
	ld e,(hl)			;9102
	ld a,c			;9103
	cp e			;9104   ; comparadas
	jr z,altura_libre_32		;9105   ; la misma
	jp p,altura_libre_sigue		;9107   ; aun mas abajo que el
altura_libre_32:
	add a,020h		;910a   ; 32 puntos
	cp e			;910c
	jp p,no_vale		;910d   ; cae dentro
altura_libre_sigue:
	inc hl			;9110
	inc hl			;9111
	inc hl			;9112
	inc hl			;9113
	djnz altura_libre_otro		;9114   ; los dieciseis
	ld a,c			;9116
	add a,010h		;9117   ; en medio del hueco
	and a			;9119
	ret			;911a
no_vale:
	scf			;911b
	ret			;911c

; ----------------------------------------------------------------------
; ===== EL PAISAJE QUE SE MUEVE =====
; ----------------------------------------------------------------------
mueve_al_reves:		; B sprites desde HL, lo contrario de lo que vuela Karamaru
	push hl			;911d
	ld a,(hl)			;911e
	ld hl,09658h		;911f   ; los pasos de las ocho direcciones
	ld a,(0e328h)		;9122   ; hacia donde va, de 1 a 8
mueve_al_reves_busca:
	inc hl			;9125
	inc hl			;9126
	dec a			;9127
	jr nz,mueve_al_reves_busca		;9128   ; la que lleva
	ld a,(hl)			;912a
	neg		;912b   ; del reves
	ld e,a			;912d
	inc hl			;912e
	ld a,(hl)			;912f
	neg		;9130   ; y a lo ancho tambien
	ld d,a			;9132
	pop hl			;9133
mueve_varios:
	push bc			;9134
	push hl			;9135
	call mueve_sprite		;9136   ; uno
	pop hl			;9139
	pop bc			;913a
	inc hl			;913b
	inc hl			;913c
	inc hl			;913d
	inc hl			;913e
	djnz mueve_varios		;913f   ; los que sean
	ret			;9141
mueve_sprite:		; Suma E a la Y y D a la X. Si se sale del hueco, lo esconde
	ld a,(hl)			;9142
	cp 0d1h		;9143   ; ya escondido
	jr z,mueve_sprite_esconde		;9145
	add a,e			;9147   ; la Y
	ld (hl),a			;9148   ; movido
	and 0f0h		;9149   ; cae en la D0?
	cp 0d0h		;914b
	jr nz,mueve_sprite_x		;914d   ; no
mueve_sprite_esconde:
	ld (hl),0d1h		;914f
mueve_sprite_x:
	inc hl			;9151
	ld a,(hl)			;9152
	add a,d			;9153   ; la X
	ld (hl),a			;9154   ; movido
	sub 0a8h		;9155   ; mas de 168?
	ret c			;9157   ; aun se ve
	dec hl			;9158
	ld (hl),0d1h		;9159   ; escondido
	inc hl			;915b
	ret			;915c

; ----------------------------------------------------------------------
; ===== LOS DIBUJOS =====
; ----------------------------------------------------------------------
descomprime:		; C grupos de ocho bytes, de HL a DE. Un bit por byte: 1, viene uno nuevo; 0, el mismo de antes
	ld a,(hl)			;915d   ; los ocho bits
	ld b,008h		;915e
descomprime_bit:
	rlca			;9160
	push af			;9161
	jr nc,descomprime_igual		;9162   ; no
	inc hl			;9164   ; el nuevo
	ld a,(hl)			;9165
	jr descomprime_pon		;9166
descomprime_igual:
	dec de			;9168   ; el de antes
	ld a,(de)			;9169
	inc de			;916a
descomprime_pon:
	ld (de),a			;916b
	inc de			;916c
	pop af			;916d
	djnz descomprime_bit		;916e   ; los ocho
	inc hl			;9170
	dec c			;9171   ; el grupo siguiente
	jr nz,descomprime		;9172
	ret			;9174
colores_varios:		; Cuantos y que color, hasta un 0
	ld a,(de)			;9175
	inc de			;9176
	and a			;9177
	ret z			;9178   ; el final
	ld c,a			;9179
	ld b,000h		;917a
	ld a,(de)			;917c
	inc de			;917d
	push de			;917e
	call rellena		;917f   ; tantas veces
	pop de			;9182
	inc hl			;9183
	jr colores_varios		;9184   ; el siguiente
del_reves:		; El dibujo de 32 bytes que hay en BC + HL, de arriba abajo
	push bc			;9186
	add hl,bc			;9187
	push hl			;9188
	ld bc,0fff0h		;9189   ; la columna izquierda
	add hl,bc			;918c
	call del_reves_columna		;918d   ; 16 bytes, de atras adelante
	pop hl			;9190   ; y la derecha
	pop bc			;9191
del_reves_columna:
	push bc			;9192
	ld b,010h		;9193   ; 16 filas
del_reves_fila:
	dec hl			;9195
	ld a,(hl)			;9196
	ld (de),a			;9197
	inc de			;9198
	djnz del_reves_fila		;9199   ; las 16
	pop bc			;919b
	ret			;919c
en_espejo:		; El dibujo de 32 bytes que hay en HL + BC - 32, de derecha a izquierda
	add hl,bc			;919d
	push hl			;919e
	ld bc,0fff0h		;919f
	call en_espejo_columna		;91a2   ; la columna derecha pasa a la izquierda
	pop bc			;91a5
	ld bc,0ffe0h		;91a6   ; y la izquierda a la derecha
en_espejo_columna:
	add hl,bc			;91a9
	ld b,010h		;91aa
en_espejo_fila:
	ld a,(hl)			;91ac
	push bc			;91ad
	ld b,008h		;91ae   ; ocho puntos
en_espejo_punto:
	rla			;91b0
	rr c		;91b1   ; al otro lado
	djnz en_espejo_punto		;91b3   ; los ocho
	ld a,c			;91b5
	pop bc			;91b6
	ld (de),a			;91b7
	inc hl			;91b8
	inc de			;91b9
	djnz en_espejo_fila		;91ba   ; las dieciseis
	ret			;91bc
pon_nombre_debajo:		; El nombre de la provincia, en las casillas 40 a 4F
	ld de,00200h		;91bd
pon_nombre:		; Tres letras y el kanji de provincia. HL, el byte de antes de la primera
	inc hl			;91c0
	ld c,004h		;91c1   ; "ken": provincia
pon_tres_letras:		; Tres letras y detras C. Si la primera es 0, 1, 2 o 3, esa es la que va detras
	ld a,(hl)			;91c3
	and 0fch		;91c4   ; de 0 a 3?
	ld a,(hl)			;91c6
	jr nz,pon_letras		;91c7
	ld c,a			;91c9   ; va detras: "to", "dou" o "fu"
	ld a,064h		;91ca   ; y en su sitio, un hueco
pon_letras:
	ld b,003h		;91cc
pon_letras_otra:
	push bc			;91ce
	call pon_letra		;91cf   ; la pone
	pop bc			;91d2
	inc hl			;91d3
	ld a,(hl)			;91d4
	djnz pon_letras_otra		;91d5   ; las tres
	ld a,c			;91d7   ; la que va detras
pon_letra:		; El dibujo A, de 16 x 16, en DE de los tres tercios
	push hl			;91d8
	push de			;91d9
	inc a			;91da
	ld hl,09d15h		;91db   ; el primer dibujo
	ld de,0a7e4h		;91de   ; lo que ocupa cada uno
pon_letra_busca:
	push af			;91e1
	ld a,(de)			;91e2
	ld c,a			;91e3
	ld b,000h		;91e4
	add hl,bc			;91e6
	inc de			;91e7
	pop af			;91e8
	dec a			;91e9
	jr nz,pon_letra_busca		;91ea   ; hasta el que toca
	ld de,0e87fh		;91ec   ; donde se montan los dibujos
	push de			;91ef
	ld c,004h		;91f0   ; cuatro casillas
	call descomprime		;91f2   ; descomprimido
	pop hl			;91f5
	pop de			;91f6
	ld c,020h		;91f7   ; 32 bytes
	call tres_tercios		;91f9   ; a la VRAM
	pop hl			;91fc
	ret			;91fd
letras_azules:		; Blanco sobre azul claro
	ld a,0f5h		;91fe
letras:		; Copia las letras de la BIOS a las casillas A0, C0 y E0. A, el color
	push af			;9200
	call color_letras		;9201   ; las casillas, de su color
	ld hl,(00004h)		;9204   ; donde tiene las letras la BIOS
	ld bc,00180h		;9207   ; desde el "0"
	add hl,bc			;920a
	ld de,00500h		;920b   ; la casilla A0
	ld b,003h		;920e   ; tres grupos
letras_grupo:
	push bc			;9210
	ld bc,00080h		;9211   ; 16 letras
	push de			;9214
	call tres_tercios		;9215   ; a la VRAM
	ex de,hl			;9218
	pop hl			;9219   ; 32 casillas mas alla
	add hl,bc			;921a
	add hl,bc			;921b
	ex de,hl			;921c
	pop bc			;921d
	djnz letras_grupo		;921e   ; los tres
	pop af			;9220
letras_propias:
	push af			;9221
	ld hl,0b83ch		;9222   ; la flecha, el (C) y el punto
	ld de,00758h		;9225   ; las casillas EB, EC y ED
	ld bc,00018h		;9228
	call tres_tercios		;922b   ; a la VRAM
	ld hl,0e9ffh		;922e   ; sitio para montar los colores
	ld bc,00008h		;9231
	pop af			;9234
	and 00fh		;9235
	or 080h		;9237   ; la flecha, en rojo
	push hl			;9239
	call rellena		;923a
	pop hl			;923d
	ld c,008h		;923e
	ld de,02758h		;9240
	call tres_tercios		;9243   ; a la VRAM
	ret			;9246
color_letras:		; Los seis grupos de casillas, del color A
	ld hl,02200h		;9247
	ld d,006h		;924a   ; seis grupos
color_grupos:		; D grupos de 16 casillas, uno de cada dos, en los tres tercios
	ld b,003h		;924c
color_grupos_tercio:
	push de			;924e
	push bc			;924f
	push hl			;9250
color_grupos_uno:
	ld bc,00080h		;9251
	push af			;9254
	push bc			;9255
	call 00056h		;9256   ; BIOS FILVRM - Fills VRAM with value | ocho bytes por casilla
	pop bc			;9259
	pop af			;925a
	add hl,bc			;925b   ; el siguiente, dos mas alla
	add hl,bc			;925c
	dec d			;925d
	jr nz,color_grupos_uno		;925e
	pop hl			;9260
	ld bc,00800h		;9261   ; el otro tercio
	add hl,bc			;9264
	pop bc			;9265
	pop de			;9266
	djnz color_grupos_tercio		;9267   ; los tres
	ret			;9269
tres_tercios:		; BC bytes de HL a DE, en los tres tercios de la pantalla
	ld a,003h		;926a
varios_tercios:
	push de			;926c
varios_tercios_otro:
	push af			;926d
	push hl			;926e
	push bc			;926f
	push de			;9270
	call 0005ch		;9271   ; BIOS LDIRVM - Block transfers to VRAM from memory | a la VRAM
	pop hl			;9274
	ld bc,00800h		;9275   ; el tercio siguiente
	add hl,bc			;9278
	ex de,hl			;9279
	pop bc			;927a
	pop hl			;927b
	pop af			;927c
	dec a			;927d
	jr nz,varios_tercios_otro		;927e   ; los que sean
	pop de			;9280
	add hl,bc			;9281   ; HL y DE, detras de lo copiado
	ex de,hl			;9282
	add hl,bc			;9283
	ex de,hl			;9284
	ret			;9285
borra_hueco:		; Las 17 columnas de la izquierda, a A. Y un trozo de la fila 2, en blanco
	ld hl,03800h		;9286
	ld b,018h		;9289   ; 24 filas
borra_hueco_fila:
	push hl			;928b
	push bc			;928c
	ld bc,00011h		;928d   ; 17 casillas
	push af			;9290
	call 00056h		;9291   ; BIOS FILVRM - Fills VRAM with value | rellena
	pop af			;9294
	pop bc			;9295
	pop hl			;9296
	ld de,00020h		;9297
	add hl,de			;929a
	djnz borra_hueco_fila		;929b   ; las 24
	xor a			;929d
	ld hl,03851h		;929e   ; lo que hay detras del tiempo
	ld c,00bh		;92a1
	call 00056h		;92a3   ; BIOS FILVRM - Fills VRAM with value | borradas
	ld hl,03b00h		;92a6   ; todos los sprites
	ld bc,00080h		;92a9
	ld a,0d1h		;92ac   ; escondidos
	call 00056h		;92ae   ; BIOS FILVRM - Fills VRAM with value | puestos
	ret			;92b1
pon_fila:		; B casillas de HL en DE
	ld c,001h		;92b2
pon_bloque:		; B casillas por C filas, de HL a DE
	push bc			;92b4
	push hl			;92b5
	ld c,b			;92b6
	ld b,000h		;92b7
	push bc			;92b9
	push de			;92ba
	call 0005ch		;92bb   ; BIOS LDIRVM - Block transfers to VRAM from memory | una fila
	pop hl			;92be
	ld c,020h		;92bf   ; la de abajo
	add hl,bc			;92c1
	ex de,hl			;92c2
	pop hl			;92c3
	pop bc			;92c4
	add hl,bc			;92c5   ; y lo que sigue en la ROM
	pop bc			;92c6
	dec c			;92c7
	jr nz,pon_bloque		;92c8   ; las que sean
	ret			;92ca
a_cero:		; BC bytes desde HL
	xor a			;92cb
rellena:		; BC bytes desde HL, con A
	ld d,h			;92cc
	ld e,l			;92cd
	inc de			;92ce
	ld (hl),a			;92cf   ; el primero
	dec bc			;92d0
	ldir		;92d1   ; y el resto, copiando el de antes
	ret			;92d3

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; H.TIMI: el azar, el reloj, los mandos y la musica
	di			;92d4   ; que no entre otra
	ld a,r		;92d5   ; R: lo que han ido gastando las instrucciones
	ld (0e300h),a		;92d7   ; el azar de este cuadro
	ld a,(0e310h)		;92da   ; en que parte va el juego
	cp 004h		;92dd   ; volando?
	jr nz,int_sonido		;92df
	ld hl,0e319h		;92e1   ; cuadros que faltan para el segundo siguiente
	dec (hl)			;92e4   ; un cuadro menos
	jr nz,int_sonido		;92e5   ; aun no ha pasado un segundo
	ld (hl),03ch		;92e7   ; otros 60 cuadros
	ld hl,0e31ch		;92e9   ; los segundos, la ultima cifra
	ld b,003h		;92ec   ; tres cifras
reloj_cifra:
	ld a,(hl)			;92ee
	and a			;92ef
	jr nz,reloj_quita		;92f0   ; de esta se puede quitar
	dec hl			;92f2   ; la de delante
	djnz reloj_cifra		;92f3   ; y si tambien es 0, la otra
	ld a,0ffh		;92f5   ; todo ceros: se acabo el tiempo
	ld (0e332h),a		;92f7   ; si ha perdido la vida
	jr int_sonido		;92fa
reloj_quita:
	dec (hl)			;92fc   ; uno menos
	ld a,b			;92fd
reloj_nueves:
	cp 003h		;92fe   ; era la ultima?
	jr z,reloj_aviso		;9300
	inc hl			;9302
	ld (hl),009h		;9303   ; un 9 en las de detras
	inc a			;9305
	jr reloj_nueves		;9306
reloj_aviso:
	ld hl,(0e31ah)		;9308   ; el tiempo, en tres cifras
	ex de,hl			;930b
	ld hl,0e31eh		;930c   ; que sonido hay que empezar
	ld a,(0e31ch)		;930f   ; los segundos, la ultima cifra
	and a			;9312
	jr nz,reloj_ultimos		;9313   ; no acaba en 0
	ld (hl),002h		;9315   ; cada diez segundos, un aviso
reloj_ultimos:
	ld a,e			;9317
	or d			;9318   ; decenas y centenas a 0?
	jr nz,int_sonido		;9319   ; quedan mas de nueve
	push hl			;931b
	ld hl,0e02bh		;931c   ; la voz C: por donde va
	call voz_acabada		;931f   ; acabado el anterior?
	pop hl			;9322
	jr nz,int_sonido		;9323
	ld (hl),001h		;9325   ; los nueve ultimos, uno por segundo
int_sonido:
	call juega_alguien		;9327
	ld hl,0e31eh		;932a   ; que sonido hay que empezar
	jr z,int_mandos		;932d   ; en la demostracion, sin musica
	ld a,(0e314h)		;932f   ; aviso: han pulsado en la demostracion
	and a			;9332
	jr nz,int_mandos		;9333   ; acaban de pulsar
	ld a,(0e310h)		;9335   ; en que parte va el juego
	cp 004h		;9338
	jr nz,int_sonido_pide		;933a   ; no esta volando
	ld a,(hl)			;933c
	and a			;933d
	jr nz,int_sonido_pide		;933e   ; algo ya pedido
	ld (hl),003h		;9340   ; el fondo del vuelo
int_sonido_pide:
	ld a,(0e310h)		;9342   ; en que parte va el juego
	inc a			;9345
	and 0fch		;9346   ; en la pantalla del mapa y en la salida, nada
	call nz,empieza_sonido		;9348   ; lo empieza
int_mandos:
	ld b,000h		;934b   ; sin pulsar nada
	ld a,(0e037h)		;934d   ; si hay una bola (trackball) en el puerto 2
	and a			;9350
	jr nz,int_mando2		;9351   ; con la bola no se mira el teclado
	xor a			;9353
	ld (0e038h),a		;9354   ; la bola: lo leido antes
	call mando		;9357   ; los cursores y la barra
	ld a,001h		;935a
	call mando		;935c   ; y el mando 1
int_mando2:
	ld a,002h		;935f
	call mando		;9361   ; el mando 2. Con la bola, ella
	call juega_alguien		;9364
	ld a,b			;9367
	call z,mueve_solo		;9368   ; en la demostracion se mueve solo
	ld (0e30dh),a		;936b   ; lo que pide el jugador: direccion y boton
	call musica_cuadro		;936e   ; la musica
	ld a,0ffh		;9371
	ld (0e301h),a		;9373   ; ha pasado un cuadro
	ei			;9376   ; abiertas otra vez
	ret			;9377
mueve_solo:		; Lo que hace la demostracion: una direccion al azar cada 48 cuadros, y corriendo
	ld hl,0e32fh		;9378   ; cuenta para mover las alas
	ld a,(hl)			;937b
	dec (hl)			;937c   ; la cuenta atras
	and a			;937d
	jr z,mueve_solo_nueva		;937e   ; ya toca
	xor a			;9380   ; nada
	ret			;9381
mueve_solo_nueva:
	ld (hl),030h		;9382
	ld a,r		;9384   ; al azar
	and 047h		;9386   ; de 0 a 7
	inc a			;9388   ; de 1 a 8
	or 040h		;9389   ; y el boton
	ret			;938b
empieza_sonido:		; Pone en las voces lo que pida 0xE31E
	ld a,(0e313h)		;938c   ; si juega alguien (cero: demostracion)
	ld de,0e31eh		;938f   ; que sonido hay que empezar
	and a			;9392
	jr nz,empieza_sonido_hay		;9393   ; en la demostracion, nada
	ld (de),a			;9395
	ret			;9396
empieza_sonido_hay:
	ld a,(de)			;9397
	dec a			;9398
	and 0feh		;9399
	jr z,empieza_sonido_ya		;939b   ; el 1 y el 2, sin esperar
	ld a,(de)			;939d
	dec a			;939e
	and 0fch		;939f   ; el 3 y el 4
	jr nz,empieza_sonido_ya		;93a1
	call voz_a_acabada		;93a3   ; solo cuando ha acabado el anterior
	ret nz			;93a6   ; aun suena
empieza_sonido_ya:
	ex de,hl			;93a7
	ld a,(hl)			;93a8
	and a			;93a9
	ret z			;93aa   ; nada pedido
	ld (hl),000h		;93ab   ; atendido
	ld b,a			;93ad
	ld hl,voz_acabada_mira		;93ae   ; cuatro antes de la tabla, menos lo que se suma ahora
empieza_sonido_busca:
	inc hl			;93b1
	inc hl			;93b2
	djnz empieza_sonido_busca		;93b3   ; el que toca
	ld e,(hl)			;93b5   ; su ficha
	inc hl			;93b6
	ld h,(hl)			;93b7
	ld l,e			;93b8
	dec a			;93b9
	ld c,a			;93ba
	and 0feh		;93bb
	jr z,empieza_voz_c		;93bd   ; el 1 y el 2: solo la voz C
	ld a,c			;93bf
	and 0fch		;93c0
	jr z,empieza_voces_ab		;93c2   ; el 3 y el 4: la B y la A
empieza_voz_c:
	push af			;93c4
	ld de,0e028h		;93c5   ; la voz C
	ld c,004h		;93c8   ; que, cuanto mide y por donde va
	ldir		;93ca   ; copiada
	pop af			;93cc
	ret z			;93cd   ; los avisos no llevan mas
	push hl			;93ce
	ld hl,00101h		;93cf   ; que suenen ya
	ld (0e018h),hl		;93d2   ; la voz A: lo que le queda a la nota
	ld (0e026h),hl		;93d5   ; la voz B: lo que le queda a la nota
	ld (0e034h),hl		;93d8   ; la voz C: lo que le queda a la nota
	pop hl			;93db
empieza_voces_ab:
	ld c,004h		;93dc
	ld de,0e01ah		;93de   ; la voz B
	ldir		;93e1   ; la B
	ld c,004h		;93e3
	ld de,0e00ch		;93e5   ; la voz A
	ldir		;93e8   ; y la A
	ret			;93ea
voz_a_acabada:		; Z si la voz A ha llegado al final
	ld hl,0e00fh		;93eb   ; la voz A: por donde va
voz_acabada:
	ld a,(hl)			;93ee
	dec hl			;93ef   ; lo que mide
voz_acabada_mira:
	cp (hl)			;93f0   ; iguales?
	ret			;93f1

; ----------------------------------------------------------------------
; DATOS t_sonidos: Donde esta la ficha de cada sonido, del 1 al 11
;   0x93f2..0x9408  (22 bytes)
DATA_t_sonidos:
	defw 09768h,0976ch,09760h,09760h,09748h,09754h,09770h,0977ch	; 93f2
	defw 09788h,09794h,097a0h	; 9402

; ======================================================================
; CODIGO 0x9408..0x949a  (146 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS MANDOS =====
; ----------------------------------------------------------------------
mando:		; Suma a B lo que pide el mando A: direccion y boton. El boton en la demostracion empieza a jugar
	push af			;9408
	push bc			;9409
	ld b,a			;940a
	ld a,(0e037h)		;940b   ; si hay una bola (trackball) en el puerto 2
	and a			;940e
	ld a,b			;940f   ; sin bola
	jr z,mando_normal		;9410
	call bola		;9412   ; la bola
	jr mando_boton		;9415
mando_normal:
	call 000d5h		;9417   ; BIOS GTSTCK - Returns the joystick status
mando_boton:
	pop bc			;941a
	or b			;941b   ; con lo de los otros
	ld b,a			;941c
	pop af			;941d
	push bc			;941e
	call 000d8h		;941f   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;9422   ; lo que lleva
	and a			;9423
	ret z			;9424   ; sin pulsar
	ld a,040h		;9425   ; el bit 6
	or b			;9427
	ld b,a			;9428   ; y el boton
	ld hl,0e313h		;9429   ; si juega alguien (cero: demostracion)
	ld a,(hl)			;942c
	and a			;942d   ; jugando
	ret nz			;942e
	dec (hl)			;942f   ; era la demostracion: ahora se juega
	inc hl			;9430
	dec (hl)			;9431   ; y avisa
	ret			;9432
bola:		; La direccion que lleva la bola, de 1 a 8. Cada eje se lee aparte
	call bola_lee		;9433   ; lo que ha rodado
	call bola_suaviza		;9436   ; a lo ancho
	rlca			;9439   ; el bit 7: rueda a un lado
	jr nc,bola_derecha		;943a
	ld a,007h		;943c   ; izquierda
	jr bola_alto		;943e
bola_derecha:
	rlca			;9440
	jr nc,bola_alto		;9441
	ld a,003h		;9443   ; derecha
bola_alto:
	ld b,a			;9445
	push bc			;9446
	ld a,00fh		;9447   ; R#15
	ld e,0efh		;9449   ; la patilla 8, al otro eje
	call 00093h		;944b   ; BIOS WRTPSG - Writes data to PSG-register | puesta
	call bola_lee		;944e   ; lo que ha rodado
	call bola_suaviza		;9451   ; a lo alto
	rlca			;9454
	jr nc,bola_abajo		;9455
	ld a,001h		;9457   ; arriba
	jr bola_junta		;9459
bola_abajo:
	rlca			;945b
	jr nc,bola_junta		;945c
	ld a,005h		;945e   ; abajo
bola_junta:
	pop bc			;9460
	add a,b			;9461   ; las dos sumadas
	bit 0,a		;9462   ; suma impar?
	jr nz,bola_fin		;9464   ; impar: solo una de las dos
	cp 008h		;9466   ; 8: arriba y a la izquierda, o derecha y abajo
	jr nz,bola_media		;9468
	bit 2,b		;946a
	jr nz,bola_fin		;946c
bola_media:
	rrca			;946e   ; la mitad: la diagonal
bola_fin:
	push af			;946f
	ld a,00fh		;9470
	ld e,0cfh		;9472   ; la patilla 8, como estaba
	call 00093h		;9474   ; BIOS WRTPSG - Writes data to PSG-register | puesta
	pop af			;9477
	ret			;9478
bola_lee:		; Lo rodado, con signo: de -8 a 7
	ld a,00eh		;9479   ; R#14: las cuatro lineas
	call 00096h		;947b   ; BIOS RDPSG - Reads value from PSG-register
	and 00fh		;947e
	xor 008h		;9480   ; el 8 es estar quieta
	bit 3,a		;9482
	ret z			;9484
	or 0f0h		;9485   ; negativo
	ret			;9487
bola_suaviza:		; De lo rodado a parado, a un lado o a otro, segun esta vez y la anterior
	add a,008h		;9488   ; de 0 a 15
	ld hl,0949ah		;948a   ; la tabla
	ld c,a			;948d
	ld b,000h		;948e
	add hl,bc			;9490
	ld a,(hl)			;9491   ; parada, a un lado o a otro
	ld hl,0e038h		;9492   ; lo de la otra vez
	rrd		;9495   ; lo de ahora, para la que viene
	and 0f0h		;9497   ; parada, 80 o 40
	ret			;9499

; ----------------------------------------------------------------------
; DATOS t_bola: Que es cada velocidad de la bola: 8, 4 o nada
;   0x949a..0x94aa  (16 bytes)
DATA_t_bola:
	defb 08fh,08fh,08fh,08fh,080h,080h,080h,000h,000h,000h,040h,040h,040h,04fh,04fh,04fh	; 949a  ..........@@@OOO

; ======================================================================
; CODIGO 0x94aa..0x94c2  (24 bytes)
; ======================================================================


hay_bola:		; Sin acarreo si en el mando 2 contesta una bola
	ld a,00fh		;94aa
	ld e,0efh		;94ac   ; la patilla 8
	call 00093h		;94ae   ; BIOS WRTPSG - Writes data to PSG-register | arriba
	ld e,0cfh		;94b1   ; y otra vez abajo
	call 00093h		;94b3   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;94b6
	call 00096h		;94b8   ; BIOS RDPSG - Reads value from PSG-register | leidas
	and 00fh		;94bb   ; las cuatro lineas
	cp 008h		;94bd   ; parada contesta un 8
	ret z			;94bf
	scf			;94c0   ; no la hay
	ret			;94c1

; ----------------------------------------------------------------------
; DATOS t_niveles: Ocho niveles de cinco bytes: aguilas rapidas, nubes
;   enfadadas, un punto mas de velocidad, letras tapadas y color del cielo
;   0x94c2..0x94ea  (40 bytes)

; ----------------------------------------------------------------------
; ===== DATOS =====
; ----------------------------------------------------------------------
DATA_t_niveles:
	defb 000h,000h,002h,000h,044h	; 94c2
	defb 010h,000h,002h,020h,099h	; 94c7
	defb 030h,000h,002h,020h,011h	; 94cc
	defb 030h,000h,002h,060h,011h	; 94d1
	defb 010h,010h,001h,060h,044h	; 94d6
	defb 030h,010h,001h,060h,044h	; 94db
	defb 030h,030h,001h,0e0h,099h	; 94e0
	defb 030h,070h,001h,0e0h,011h	; 94e5

; ----------------------------------------------------------------------
; DATOS n_kara: KARA y el kanji de maru: 15 x 3 casillas
;   0x94ea..0x9517  (45 bytes)
DATA_n_kara:
	defb 001h,004h,007h,00ah,00bh,00eh,011h,00bh,012h,00ah,00bh,00eh,014h,017h,01ah	; 94ea  ...............
	defb 002h,005h,008h,002h,00ch,00fh,002h,00ch,013h,002h,00ch,00fh,015h,018h,01bh	; 94f9  ...............
	defb 003h,006h,009h,003h,00dh,010h,003h,006h,009h,003h,00dh,010h,016h,019h,01ch	; 9508  ...............

; ----------------------------------------------------------------------
; DATOS n_chindouchuu: Los tres kanji de chindouchuu: 9 x 3
;   0x9517..0x9532  (27 bytes)
DATA_n_chindouchuu:
	defb 01dh,020h,023h,026h,029h,02ch,02fh,032h,035h	; 9517  . #&),/25
	defb 01eh,021h,024h,027h,02ah,02dh,030h,033h,036h	; 9520  .!$'*-036
	defb 01fh,022h,025h,028h,02bh,02eh,031h,034h,037h	; 9529  ."%(+.147

; ----------------------------------------------------------------------
; DATOS t_hal: "(C) HAL  1984"
;   0x9532..0x953d  (11 bytes)
DATA_t_hal:
	defb 0ech,000h,0c8h,0c1h,0cch,000h,000h,0a1h,0a9h,0a8h,0a4h	; 9532  ...........

; ----------------------------------------------------------------------
; DATOS t_by: "BY "
;   0x953d..0x9540  (3 bytes)
DATA_t_by:
	defb 0c2h,0e9h,000h	; 953d

; ----------------------------------------------------------------------
; DATOS t_katsuhiko: "KATSUHIKO.K"
;   0x9540..0x954b  (11 bytes)
DATA_t_katsuhiko:
	defb 0cbh,0c1h,0e4h,0e3h,0e5h,0c8h,0c9h,0cbh,0cfh,0edh,0cbh	; 9540  ...........

; ----------------------------------------------------------------------
; DATOS t_norico: "NORICO.Y"
;   0x954b..0x9553  (8 bytes)
DATA_t_norico:
	defb 0ceh,0cfh,0e2h,0c9h,0c3h,0cfh,0edh,0e9h	; 954b  ........

; ----------------------------------------------------------------------
; DATOS t_isao: "ISAO.D"
;   0x9553..0x9559  (6 bytes)
DATA_t_isao:
	defb 0c9h,0e3h,0c1h,0cfh,0edh,0c4h	; 9553

; ----------------------------------------------------------------------
; DATOS t_un_jugador: "1 PLAYER ONLY", con su flecha
;   0x9559..0x9568  (15 bytes)
DATA_t_un_jugador:
	defb 0ebh,000h,0a1h,000h,0e0h,0cch,0c1h,0e9h,0c5h,0e2h,000h,0cfh,0ceh,0cch,0e9h	; 9559  ...............

; ----------------------------------------------------------------------
; DATOS n_vuelta: La vuelta: una cifra de 2 x 2 casillas
;   0x9568..0x956c  (4 bytes)
DATA_n_vuelta:
	defb 050h,052h	; 9568
	defb 051h,053h	; 956a

; ----------------------------------------------------------------------
; DATOS n_visitadas: Las visitadas: dos cifras
;   0x956c..0x9574  (8 bytes)
DATA_n_visitadas:
	defb 054h,056h,058h,05ah	; 956c
	defb 055h,057h,059h,05bh	; 9570

; ----------------------------------------------------------------------
; DATOS n_tiempo: El tiempo: tres cifras
;   0x9574..0x9580  (12 bytes)
DATA_n_tiempo:
	defb 024h,026h,028h,02ah,02ch,02eh	; 9574
	defb 025h,027h,029h,02bh,02dh,02fh	; 957a

; ----------------------------------------------------------------------
; DATOS s_punto: El punto del mapa al empezar: Y, X, dibujo y color. Esta en
;   Tokio
;   0x9580..0x9584  (4 bytes)
DATA_s_punto:
	defb 06ch,0e7h,04ch,001h	; 9580

; ----------------------------------------------------------------------
; DATOS s_karamaru: La capa blanca de Karamaru, en el centro del hueco
;   0x9584..0x9588  (4 bytes)
DATA_s_karamaru:
	defb 057h,040h,000h,00fh	; 9584

; ----------------------------------------------------------------------
; DATOS s_tapa: Los que tapan el borde del hueco: el sprite 78, en x = 136
;   0x9588..0x958c  (4 bytes)
DATA_s_tapa:
	defb 000h,088h,078h,005h	; 9588

; ----------------------------------------------------------------------
; DATOS n_karamaru: La capa negra: cuatro casillas
;   0x958c..0x9590  (4 bytes)
DATA_n_karamaru:
	defb 020h,022h	; 958c
	defb 021h,023h	; 958e

; ----------------------------------------------------------------------
; DATOS n_destino: El nombre del destino y el de su capital: 8 x 5
;   0x9590..0x95b8  (40 bytes)
DATA_n_destino:
	defb 060h,062h,064h,066h,068h,06ah,06ch,06eh	; 9590  `bdfhjln
	defb 061h,063h,065h,067h,069h,06bh,06dh,06fh	; 9598  acegikmo
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 95a0  ........
	defb 080h,082h,084h,086h,088h,08ah,08ch,08eh	; 95a8  ........
	defb 081h,083h,085h,087h,089h,08bh,08dh,08fh	; 95b0  ........

; ----------------------------------------------------------------------
; DATOS n_debajo: El de la provincia que hay debajo: 8 x 2
;   0x95b8..0x95c8  (16 bytes)
DATA_n_debajo:
	defb 040h,042h,044h,046h,048h,04ah,04ch,04eh	; 95b8  @BDFHJLN
	defb 041h,043h,045h,047h,049h,04bh,04dh,04fh	; 95c0  ACEGIKMO

; ----------------------------------------------------------------------
; DATOS t_target: "TARGET"
;   0x95c8..0x95ce  (6 bytes)
DATA_t_target:
	defb 0e4h,0c1h,0e2h,0c7h,0c5h,0e4h	; 95c8

; ----------------------------------------------------------------------
; DATOS t_no_usado: "1 PLAY ONLY". No lo escribe nadie
;   0x95ce..0x95d9  (11 bytes)
DATA_t_no_usado:
	defb 0a1h,001h,0e0h,0cch,0c1h,0e9h,001h,0cfh,0ceh,0cch,0e9h	; 95ce  ...........

; ----------------------------------------------------------------------
; DATOS t_start_point: "START POINT"
;   0x95d9..0x95e4  (11 bytes)
DATA_t_start_point:
	defb 0e3h,0e4h,0c1h,0e2h,0e4h,000h,0e0h,0cfh,0c9h,0ceh,0e4h	; 95d9  ...........

; ----------------------------------------------------------------------
; DATOS t_select: "SELECT"
;   0x95e4..0x95ea  (6 bytes)
DATA_t_select:
	defb 0e3h,0c5h,0cch,0c5h,0c3h,0e4h	; 95e4

; ----------------------------------------------------------------------
; DATOS t_use: "USE"
;   0x95ea..0x95ed  (3 bytes)
DATA_t_use:
	defb 0e5h,0e3h,0c5h	; 95ea

; ----------------------------------------------------------------------
; DATOS t_joy_stick: "JOY STICK"
;   0x95ed..0x95f6  (9 bytes)
DATA_t_joy_stick:
	defb 0cah,0cfh,0e9h,000h,0e3h,0e4h,0c9h,0c3h,0cbh	; 95ed  .........

; ----------------------------------------------------------------------
; DATOS t_or_cursol: "OR CURSOL"
;   0x95f6..0x95ff  (9 bytes)
DATA_t_or_cursol:
	defb 0cfh,0e2h,000h,0c3h,0e5h,0e2h,0e3h,0cfh,0cch	; 95f6  .........

; ----------------------------------------------------------------------
; DATOS t_game_start: "GAME START"
;   0x95ff..0x9609  (10 bytes)
DATA_t_game_start:
	defb 0c7h,0c1h,0cdh,0c5h,000h,0e3h,0e4h,0c1h,0e2h,0e4h	; 95ff  ..........

; ----------------------------------------------------------------------
; DATOS t_attack: "ATTACK OR SPACE"
;   0x9609..0x9618  (15 bytes)
DATA_t_attack:
	defb 0c1h,0e4h,0e4h,0c1h,0c3h,0cbh,000h,0cfh,0e2h,000h,0e3h,0e0h,0c1h,0c3h,0c5h	; 9609  ...............

; ----------------------------------------------------------------------
; DATOS t_ready: "PLAYER READY"
;   0x9618..0x9624  (12 bytes)
DATA_t_ready:
	defb 0e0h,0cch,0c1h,0e9h,0c5h,0e2h,010h,0e2h,0c5h,0c1h,0c4h,0e9h	; 9618  ............

; ----------------------------------------------------------------------
; DATOS t_game_over: "GAME  OVER  "
;   0x9624..0x9630  (12 bytes)
DATA_t_game_over:
	defb 0c7h,0c1h,0cdh,0c5h,010h,010h,0cfh,0e6h,0c5h,0e2h,010h,010h	; 9624  ............

; ----------------------------------------------------------------------
; DATOS n_capital: El letrero de la capital, de arriba abajo: dos casillas
;   cada vez
;   0x9630..0x9644  (20 bytes)
DATA_n_capital:
	defb 080h,082h	; 9630
	defb 081h,083h	; 9632
	defb 084h,086h	; 9634
	defb 085h,087h	; 9636
	defb 088h,08ah	; 9638
	defb 089h,08bh	; 963a
	defb 08ch,08eh	; 963c
	defb 08dh,08fh	; 963e
	defb 003h,003h	; 9640
	defb 003h,003h	; 9642

; ----------------------------------------------------------------------
; DATOS n_famoso: El icono y las diez letras de lo famoso
;   0x9644..0x9650  (12 bytes)
DATA_n_famoso:
	defb 0f0h,010h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh	; 9644  ............

; ----------------------------------------------------------------------
; DATOS t_tablas_vdp: Las direcciones del SCREEN 2: nombres 3800, color 2000,
;   dibujos 0000, atributos 3B00 y sprites 1800
;   0x9650..0x965a  (10 bytes)
DATA_t_tablas_vdp:
	defw 03800h,02000h,00000h,03b00h,01800h	; 9650

; ----------------------------------------------------------------------
; DATOS t_pasos: Los pasos de las ocho direcciones, desde arriba y como las
;   agujas del reloj: lo que baja y lo que va a la derecha
;   0x965a..0x966a  (16 bytes)
DATA_t_pasos:
	defb 0fdh,000h	; 965a
	defb 0feh,002h	; 965c
	defb 000h,003h	; 965e
	defb 002h,002h	; 9660
	defb 003h,000h	; 9662
	defb 002h,0feh	; 9664
	defb 000h,0fdh	; 9666
	defb 0feh,0feh	; 9668

; ----------------------------------------------------------------------
; DATOS t_pasos_resto: Otros ocho pasos parecidos, un punto mas largos. No los
;   lee nadie
;   0x966a..0x967a  (16 bytes)
DATA_t_pasos_resto:
	defb 0fch,000h	; 966a
	defb 0fdh,003h	; 966c
	defb 000h,004h	; 966e
	defb 003h,003h	; 9670
	defb 004h,000h	; 9672
	defb 003h,0fdh	; 9674
	defb 000h,0fch	; 9676
	defb 0fdh,0fdh	; 9678

; ----------------------------------------------------------------------
; DATOS s_posado: Karamaru posado en el suelo
;   0x967a..0x9682  (8 bytes)
DATA_s_posado:
	defb 0a8h,078h,050h,001h	; 967a
	defb 0a8h,078h,054h,00fh	; 967e

; ----------------------------------------------------------------------
; DATOS s_alma: La aureola, encima de Karamaru
;   0x9682..0x9686  (4 bytes)
DATA_s_alma:
	defb 05ch,078h,04ch,00fh	; 9682

; ----------------------------------------------------------------------
; DATOS s_llega: Karamaru entrando por arriba
;   0x9686..0x968e  (8 bytes)
DATA_s_llega:
	defb 0f0h,078h,050h,001h	; 9686
	defb 0f0h,078h,054h,00fh	; 968a

; ----------------------------------------------------------------------
; DATOS s_avion: El avion, por la izquierda
;   0x968e..0x9696  (8 bytes)
DATA_s_avion:
	defb 020h,000h,03ch,08ch	; 968e
	defb 020h,000h,040h,08fh	; 9692

; ----------------------------------------------------------------------
; DATOS s_rodillo: El rodillo de pintar: tres sprites
;   0x9696..0x96a2  (12 bytes)
DATA_s_rodillo:
	defb 057h,06fh,030h,00ah	; 9696
	defb 057h,07fh,034h,00ah	; 969a
	defb 057h,06fh,038h,006h	; 969e

; ----------------------------------------------------------------------
; DATOS s_fuegos: Los ocho fuegos artificiales
;   0x96a2..0x96c2  (32 bytes)
DATA_s_fuegos:
	defb 010h,078h,05ch,000h	; 96a2
	defb 018h,070h,05ch,000h	; 96a6
	defb 030h,038h,05ch,000h	; 96aa
	defb 028h,030h,05ch,000h	; 96ae
	defb 040h,0b0h,05ch,000h	; 96b2
	defb 048h,0a8h,05ch,000h	; 96b6
	defb 040h,0d0h,05ch,000h	; 96ba
	defb 048h,0c0h,05ch,000h	; 96be

; ----------------------------------------------------------------------
; DATOS t_fuegos: Cuando cambia cada fuego y el color por el que va
;   0x96c2..0x96d3  (17 bytes)
DATA_t_fuegos:
	defb 000h	; 96c2
	defb 00fh,00dh	; 96c3
	defb 00dh,00fh	; 96c5
	defb 001h,00fh	; 96c7
	defb 003h,00fh	; 96c9
	defb 00fh,00fh	; 96cb
	defb 00dh,00fh	; 96cd
	defb 001h,00fh	; 96cf
	defb 003h,00fh	; 96d1

; ----------------------------------------------------------------------
; DATOS t_rodillo: Lo que empieza en 0xE380: 19 pasos, el letrero (9630), la
;   casilla (3D6F), el letrero del avion (96DC) y sus trozos (96F0)
;   0x96d3..0x96dc  (9 bytes)
DATA_t_rodillo:
	defb 013h,030h,096h,06fh,03dh,0dch,096h,0f0h,096h	; 96d3  .0.o=....

; ----------------------------------------------------------------------
; DATOS t_avion: Donde cae cada trozo del letrero; FFFF y lo que va al centro;
;   0
;   0x96dc..0x96f0  (20 bytes)
DATA_t_avion:
	defw 03c84h,03c86h,03c88h,03c8ah,03c8ch,03c8eh,03c90h,0ffffh	; 96dc
	defw 09644h,00000h	; 96ec  -> DATA_n_famoso 0x0000

; ----------------------------------------------------------------------
; DATOS n_avion: Los siete trozos, de 2 x 2 casillas: siguiente, y el nombre
;   0x96f0..0x970c  (28 bytes)
DATA_n_avion:
	defb 040h,042h,041h,043h	; 96f0
	defb 044h,046h,045h,047h	; 96f4
	defb 048h,04ah,049h,04bh	; 96f8
	defb 060h,062h,061h,063h	; 96fc
	defb 064h,066h,065h,067h	; 9700
	defb 068h,06ah,069h,06bh	; 9704
	defb 06ch,06eh,06dh,06fh	; 9708

; ----------------------------------------------------------------------
; DATOS t_gente: Donde esta cada una de las dieciseis personas. Seis estan en
;   0x3801, en la otra pagina: no se ven
;   0x970c..0x972c  (32 bytes)
DATA_t_gente:
	defw 03d2ch,03d32h,03daah,03db4h,03801h,03801h,03801h,03801h	; 970c
	defw 03801h,03801h,03e0bh,03e4bh,03e8bh,03e13h,03e53h,03e93h	; 971c

; ----------------------------------------------------------------------
; DATOS n_gente: Cabeza y cuerpo; dos veces, con distinto color detras
;   0x972c..0x9730  (4 bytes)
DATA_n_gente:
	defb 004h,005h	; 972c
	defb 006h,007h	; 972e

; ----------------------------------------------------------------------
; DATOS n_nube: Una nube: 2 x 2 casillas
;   0x9730..0x9734  (4 bytes)
DATA_n_nube:
	defb 04ch,04eh	; 9730
	defb 04dh,04fh	; 9732

; ----------------------------------------------------------------------
; DATOS t_nubes: Donde van las nubes: cinco, o las diez si se ha estrellado
;   0x9734..0x9748  (20 bytes)
DATA_t_nubes:
	defw 03c08h,03d57h,03d79h,03d67h,03d41h,03c36h,03c7ch,03ca4h	; 9734
	defw 03d0bh,03d14h	; 9744

; ----------------------------------------------------------------------
; DATOS fichas_sonido: Las fichas de los sonidos: donde empieza cada voz,
;   cuanto mide y por donde va. Los largos llevan tres (C, B y A), el fondo
;   dos y los avisos una
;   0x9748..0x97ac  (100 bytes)
DATA_fichas_sonido:
	defw 097b3h,00028h	; 9748  -> DATA_musica 0x0028
	defw 097dbh,0001bh	; 974c
	defw 097f6h,0001fh	; 9750
	defw 097c8h,00013h	; 9754
	defw 097e9h,0000dh	; 9758
	defw 09806h,0000fh	; 975c
	defw 09815h,00040h	; 9760
	defw 09855h,0002bh	; 9764
	defw 09880h,00009h	; 9768
	defw 09889h,00006h	; 976c
	defw 0988fh,00016h	; 9770
	defw 098b5h,0000dh	; 9774
	defw 098d0h,0000dh	; 9778
	defw 098a5h,00003h	; 977c
	defw 098c2h,00003h	; 9780
	defw 098ddh,00003h	; 9784
	defw 098a8h,000e7h	; 9788
	defw 098c5h,0000bh	; 978c
	defw 098e0h,00009h	; 9790
	defw 098e9h,0001eh	; 9794
	defw 09915h,00008h	; 9798
	defw 09925h,00008h	; 979c
	defw 09907h,0000eh	; 97a0
	defw 0991dh,00008h	; 97a4
	defw 0992dh,00007h	; 97a8

; ----------------------------------------------------------------------
; DATOS t_duraciones: Las duraciones de los bits 4 a 6 de una nota
;   0x97ac..0x97b3  (7 bytes)
DATA_t_duraciones:
	defb 008h,009h,00bh,016h,021h,042h,037h	; 97ac

; ----------------------------------------------------------------------
; DATOS musica: Las melodias, en ordenes de un byte
;   0x97b3..0x9934  (385 bytes)
DATA_musica:
	defb 024h,010h,03fh,0ffh,056h,0b3h,0b3h,0b3h,0f3h,023h,0bch,024h,0c1h,0b3h,0d1h,023h	; 97b3  $.?.V....#.$...#
	defb 0bch,0b0h,0bch,0eah,023h,023h,010h,03fh,0ffh,056h,0d8h,0b8h,0b0h,0bah,0dch,0bdh	; 97c3  ....##.?.V......
	defb 0bch,0bdh,024h,058h,0e3h,056h,0e3h,050h,03dh,023h,056h,0bch,0bch,0bch,0fch,0b8h	; 97d3  ..$X.V.P=#V.....
	defb 0cah,0bch,0dah,0d8h,0e7h,023h,03dh,023h,056h,0e5h,0d8h,0dah,0cch,0bah,0b8h,0b0h	; 97e3  .....#=#V.......
	defb 0b8h,0e7h,050h,03dh,023h,056h,088h,02ch,0b0h,0b7h,0e5h,0d7h,0d5h,0c3h,0b5h,0c3h	; 97f3  ..P=#V.,........
	defb 022h,0bch,023h,03dh,023h,056h,0d1h,023h,0d2h,0c3h,0b4h,0d5h,0d7h,0b5h,0b0h,0b5h	; 9803  ".#=#V.#........
	defb 0e3h,050h,03dh,056h,023h,090h,09ch,024h,091h,0a3h,081h,011h,093h,095h,0d3h,090h	; 9813  .P=V#..$........
	defb 093h,095h,0a7h,088h,010h,083h,011h,085h,011h,091h,023h,09ch,08ah,010h,024h,083h	; 9823  ..........#...$.
	defb 011h,023h,085h,011h,098h,09ah,0dch,08ch,011h,024h,091h,093h,0d1h,082h,011h,093h	; 9833  .#.......$......
	defb 095h,083h,010h,086h,011h,085h,011h,091h,023h,09ch,0dah,024h,093h,091h,023h,09ch	; 9843  ........#..$..#.
	defb 09ah,023h,03dh,056h,023h,0d8h,0dah,0bch,024h,0b1h,023h,0bch,0dah,0dch,024h,081h	; 9853  .#=V#...$.#...$.
	defb 011h,023h,08ah,010h,0d7h,0d3h,096h,095h,094h,0a5h,0d9h,09ah,098h,097h,0a8h,0dbh	; 9863  .#..............
	defb 0dch,024h,091h,023h,09ch,09ah,0a8h,097h,095h,097h,0a8h,0d7h,023h,03fh,024h,056h	; 9873  .$.#........#?$V
	defb 09ch,090h,09ch,025h,0a1h,024h,03fh,056h,024h,0cah,0b0h,024h,03dh,056h,024h,0b7h	; 9883  ...%.$?V$..$=V$.
	defb 0b8h,0bah,0bch,0c0h,0d0h,098h,095h,097h,0a3h,085h,011h,081h,031h,057h,0e1h,058h	; 9893  ............1W.X
	defb 0e1h,056h,03dh,0e1h,056h,03dh,0d1h,0b1h,0b3h,0b5h,0d6h,0b9h,0b0h,0b9h,058h,0e8h	; 98a3  .V=.V=........X.
	defb 0e8h,056h,03dh,056h,0e0h,0e0h,0e0h,023h,0dch,0dah,0d8h,0bah,0b0h,0bah,056h,03dh	; 98b3  .V=V...#......V=
	defb 0e8h,056h,03dh,0e8h,024h,0d1h,0b6h,0b0h,0b6h,058h,0e5h,0e5h,056h,03dh,056h,0e0h	; 98c3  .V=.$....X..V=V.
	defb 0e0h,0e0h,023h,0d8h,0d6h,0d5h,0b6h,0b0h,0b6h,056h,03dh,0e5h,056h,03dh,0e5h,0dah	; 98d3  ..#......V=.V=..
	defb 024h,0d3h,058h,0e1h,0e1h,056h,024h,010h,03fh,0ffh,056h,0b7h,0b8h,0bah,0bch,0b7h	; 98e3  $.X..V$.?.V.....
	defb 0b8h,0bah,0b8h,097h,096h,095h,0a4h,023h,09bh,09ah,099h,0a8h,097h,090h,022h,09ch	; 98f3  .......#......".
	defb 0abh,0dbh,0e0h,056h,03dh,023h,0d6h,0c6h,0b6h,0d6h,0c6h,0b6h,0c6h,0b2h,0c4h,0b2h	; 9903  ...V=#..........
	defb 0e1h,056h,023h,0d0h,0e0h,0e0h,0e0h,0e0h,0c0h,023h,056h,03ch,0e2h,0e1h,022h,0ebh	; 9913  .V#......#V<..".
	defb 0eah,023h,022h,0e0h,0e0h,0e0h,0e0h,0d0h,0c0h,022h,056h,03ch,0ebh,0e9h,0e7h,0e6h	; 9923  .#"......"V<....
	defb 022h	; 9933

; ----------------------------------------------------------------------
; DATOS provincias: Las 47 provincias, de 21 bytes: Y, X, cuanto se puede
;   apartar el punto, tres letras del nombre, tres de la capital, diez de lo
;   famoso (en letras de la BIOS), que es (1 un sitio, 2 una fiesta, 3 una
;   cosa) y el paisaje
;   0x9934..0x9d0f  (987 bytes)
DATA_provincias:
	defb 01fh,0eah,0ffh,002h,005h,006h,064h,04ch,04dh,0f5h,097h,000h,0efh,0e2h,0f8h,000h,000h,000h,000h,002h,002h	; 9934  ......dLM............
	defb 03ah,0e5h,045h,064h,007h,008h,064h,007h,008h,0f8h,0fdh,09ah,0deh,000h,000h,000h,000h,000h,000h,003h,001h	; 9949  :.Ed..d..............
	defb 044h,0ebh,064h,064h,009h,00ah,064h,04eh,02ch,0e5h,0fdh,0ech,0deh,000h,0e3h,0e2h,0ebh,0deh,0fdh,003h,000h	; 995e  D.dd..dN,............
	defb 050h,0ebh,063h,064h,00bh,00ch,064h,04fh,050h,0e0h,0e5h,0eah,0deh,0e0h,000h,0efh,0e2h,0f8h,000h,002h,002h	; 9973  P.cd..dOP............
	defb 044h,0e4h,064h,064h,00dh,00eh,064h,00dh,00eh,0e5h,0efh,0eah,099h,0deh,000h,000h,000h,000h,000h,002h,000h	; 9988  D.dd..d..............
	defb 051h,0e5h,052h,064h,00fh,010h,064h,00fh,010h,09bh,098h,0f7h,0fdh,0eeh,0deh,000h,000h,000h,000h,003h,000h	; 999d  Q.Rd..d..............
	defb 05ah,0e8h,045h,064h,011h,012h,064h,011h,012h,0eah,0deh,0fdh,0e0h,0deh,092h,000h,09bh,0fdh,000h,001h,000h	; 99b2  Z.Ed..d..............
	defb 062h,0ech,032h,064h,013h,00ch,064h,051h,052h,0e5h,08fh,0e4h,093h,000h,000h,000h,000h,000h,000h,003h,002h	; 99c7  b.2d..dQR............
	defb 062h,0e7h,033h,064h,014h,015h,053h,001h,00bh,0e4h,093h,09ch,08eh,093h,098h,0deh,093h,000h,000h,001h,000h	; 99dc  b.3d..S..............
	defb 065h,0e1h,032h,064h,016h,017h,064h,054h,055h,0e0h,0deh,0f9h,0efh,000h,000h,000h,000h,000h,000h,003h,000h	; 99f1  e.2d..dTU............
	defb 06ah,0e5h,014h,064h,018h,019h,064h,056h,038h,09fh,093h,096h,000h,09eh,0fdh,0edh,0deh,092h,000h,003h,002h	; 9a06  j..d..dV8............
	defb 06bh,0ech,043h,064h,01ah,01bh,064h,01ah,01bh,0f7h,08fh,096h,09eh,092h,000h,000h,000h,000h,000h,003h,001h	; 9a1b  k.Cd..d..............
	defb 06ch,0e7h,013h,001h,01ch,01dh,001h,01ch,01dh,09ah,093h,097h,08eh,000h,000h,000h,000h,000h,000h,001h,003h	; 9a30  l....................
	defb 06fh,0e7h,023h,01eh,01fh,020h,064h,057h,058h,0e0h,0deh,092h,0ech,0deh,0e2h,000h,000h,000h,000h,001h,001h	; 9a45  o.#.. dWX............
	defb 05ah,0dfh,075h,064h,021h,022h,064h,021h,022h,09bh,0e4h,0deh,000h,097h,0fdh,09bh,0deh,0fdh,000h,001h,001h	; 9a5a  Z.ud!"d!"............
	defb 066h,0d6h,023h,064h,023h,00fh,064h,023h,00fh,098h,09dh,0f8h,000h,000h,000h,000h,000h,000h,000h,003h,001h	; 9a6f  f.#d#.d#.............
	defb 063h,0d0h,082h,064h,024h,020h,064h,059h,05ah,099h,0fdh,0fbh,098h,000h,094h,0fdh,000h,000h,000h,001h,001h	; 9a84  c..d$ dYZ............
	defb 070h,0cfh,033h,064h,011h,025h,064h,011h,025h,0e4h,093h,09ch,0deh,0fdh,0eeh,0deh,093h,000h,000h,001h,001h	; 9a99  p.3d.%d.%............
	defb 06dh,0e1h,033h,064h,00fh,026h,064h,05bh,003h,0ech,0deh,0e4h,0deh,093h,000h,000h,000h,000h,000h,003h,000h	; 9aae  m.3d.&d[.............
	defb 06bh,0dbh,063h,064h,027h,028h,064h,027h,028h,09eh,0deh,0fdh,09ah,093h,000h,09ch,0deh,000h,000h,001h,000h	; 9ac3  k.cd'(d'(............
	defb 06eh,0d5h,052h,064h,029h,02ah,064h,029h,02ah,096h,0deh,08fh,09ch,08eh,093h,000h,0e2h,098h,0f8h,001h,000h	; 9ad8  n.Rd)*d)*............
	defb 074h,0e0h,034h,064h,02bh,02ch,064h,02bh,02ch,093h,0e5h,097h,0deh,000h,000h,000h,000h,000h,000h,003h,001h	; 9aed  t.4d+,d+,............
	defb 076h,0d7h,024h,064h,02dh,02eh,05ch,05dh,05eh,0e5h,09ah,0deh,0f4h,000h,09ch,0deh,08eh,093h,000h,001h,002h	; 9b02  v.$d-.\]^............
	defb 07dh,0d3h,062h,064h,02fh,030h,064h,064h,05fh,09ch,0fdh,09ch,0deh,08dh,000h,000h,000h,000h,000h,003h,001h	; 9b17  }.bd/0dd_............
	defb 076h,0cfh,032h,064h,031h,032h,064h,033h,05fh,0ebh,0deh,0fch,09ah,000h,000h,000h,000h,000h,000h,001h,000h	; 9b2c  v.2d12d3_............
	defb 075h,0cah,032h,003h,01dh,001h,064h,01dh,001h,097h,0f6h,0f0h,09dh,0deh,000h,0e3h,0deh,0f7h,000h,001h,002h	; 9b41  u.2...d..............
	defb 07ch,0cch,031h,003h,033h,034h,064h,033h,034h,095h,095h,09bh,096h,000h,09ch,0deh,08eh,093h,000h,001h,003h	; 9b56  |.1.34d34............
	defb 078h,0c6h,053h,064h,035h,036h,064h,01eh,052h,0ebh,0f2h,09ch,0deh,000h,09ch,0deh,08eh,093h,000h,001h,001h	; 9b6b  x.Sd56d.R............
	defb 07eh,0cfh,042h,064h,01fh,037h,064h,01fh,037h,0e5h,0f7h,000h,0e0h,0deh,092h,0ech,0deh,0e2h,000h,001h,000h	; 9b80  ~.Bd.7d.7............
	defb 084h,0ceh,014h,038h,039h,00fh,038h,039h,00fh,09ah,093h,0f4h,000h,09bh,0fdh,000h,000h,000h,000h,001h,001h	; 9b95  ...89.89.............
	defb 077h,0bfh,024h,064h,03ah,03bh,064h,03ah,03bh,09bh,097h,08dh,093h,000h,000h,000h,000h,000h,000h,001h,001h	; 9baa  w.$d:;d:;............
	defb 080h,0b7h,024h,064h,03dh,012h,064h,03dh,012h,0f0h,0f4h,09ch,0deh,0efh,000h,000h,000h,000h,000h,001h,002h	; 9bbf  ..$d=.d=.............
	defb 07dh,0b4h,055h,064h,012h,03ch,064h,060h,061h,092h,09dh,0deh,0f3h,000h,0e0h,092h,09ch,08ch,000h,001h,000h	; 9bd4  }.Ud.<d`a............
	defb 07ch,0bfh,033h,064h,02ch,00fh,064h,02ch,00fh,09ah,093h,0f7h,098h,094h,0fdh,000h,000h,000h,000h,001h,002h	; 9be9  |.3d,.d,.............
	defb 084h,0afh,024h,064h,00fh,03eh,064h,00fh,03eh,091h,097h,0f6h,09ch,0e4h,0deh,093h,000h,000h,000h,001h,001h	; 9bfe  ..$d.>d.>............
	defb 085h,0c5h,022h,064h,03fh,012h,064h,03fh,012h,091h,0fch,000h,095h,0e4h,0deh,0f8h,000h,000h,000h,002h,001h	; 9c13  .."d?.d?.............
	defb 083h,0c2h,022h,064h,040h,020h,064h,042h,060h,09ah,0fdh,0ebh,0dfh,0f7h,000h,098h,0deh,093h,000h,001h,001h	; 9c28  .."d@ dB`............
	defb 088h,0bah,023h,064h,02dh,041h,064h,060h,00fh,0e4h,0deh,093h,09ah,0deh,000h,095h,0fdh,09eh,0fdh,001h,001h	; 9c3d  ..#d-Ad`.............
	defb 08bh,0beh,055h,064h,042h,02eh,064h,042h,02eh,0eah,0f8h,0efh,0f4h,000h,0eah,0deh,09ch,000h,000h,001h,001h	; 9c52  ..UdB.dB.............
	defb 08ch,0a9h,032h,064h,011h,02ch,064h,011h,02ch,0eah,096h,0e0h,000h,0e4h,0deh,0fdh,0e0h,098h,000h,002h,002h	; 9c67  ..2d.,d.,............
	defb 08eh,0a5h,021h,064h,043h,032h,064h,043h,032h,096h,0f7h,0e2h,000h,0f4h,097h,000h,000h,000h,000h,003h,000h	; 9c7c  ..!dC2dC2............
	defb 092h,0a3h,032h,064h,027h,044h,064h,027h,044h,0e3h,0deh,09ch,0deh,0efh,000h,000h,000h,000h,000h,001h,001h	; 9c91  ..2d'Dd'D............
	defb 095h,0aah,052h,064h,045h,046h,064h,045h,046h,091h,09fh,000h,09bh,0deh,0fdh,000h,000h,000h,000h,001h,000h	; 9ca6  ..RdEFdEF............
	defb 08eh,0afh,033h,064h,033h,047h,064h,033h,047h,09eh,097h,000h,0ech,0deh,0e2h,000h,000h,000h,000h,001h,001h	; 9cbb  ..3d3Gd3G............
	defb 096h,0b0h,043h,064h,00bh,044h,064h,00bh,044h,0e6h,0e1h,0e5h,0fdh,000h,096h,092h,096h,0deh,0fdh,001h,001h	; 9cd0  ..Cd.Dd.D............
	defb 09eh,0abh,033h,048h,049h,012h,048h,049h,012h,09bh,098h,0f7h,000h,09ch,0deh,0efh,000h,000h,000h,001h,001h	; 9ce5  ..3HI.HI.............
	defb 0b4h,0a7h,033h,064h,04ah,04bh,064h,062h,063h,09ch,08dh,0fah,092h,000h,0f3h,0fdh,000h,000h,000h,001h,001h	; 9cfa  ..3dJKdbc............

; ----------------------------------------------------------------------
; DATOS t_mar: Tres nubes: el nombre del mar
;   0x9d0f..0x9d12  (3 bytes)
DATA_t_mar:
	defb 065h,065h,065h	; 9d0f

; ----------------------------------------------------------------------
; DATOS t_bienvenido: "youkoso" en tres dibujos: bienvenido
;   0x9d12..0x9d15  (3 bytes)
DATA_t_bienvenido:
	defb 067h,068h,069h	; 9d12

; ----------------------------------------------------------------------
; DATOS letras_grandes: 106 dibujos de 16 x 16, comprimidos: los kanji de las
;   provincias y las capitales, un hueco, dos nubes y "youkoso"
;   0x9d15..0xa7e4  (2767 bytes)
DATA_letras_grandes:
	defb 0dbh,000h,001h,0ffh,001h,03fh,021h,002h,001h,09bh,000h,0feh,000h,0f8h,008h,006h	; 9d15  .....?!.........
	defb 018h,000h,0bfh,008h,07fh,009h,00ah,0ffh,008h,010h,0fbh,03fh,061h,091h,03fh,021h	; 9d25  ...........?a.?!
	defb 03fh,021h,0eeh,000h,07eh,042h,044h,0c8h,050h,0e6h,048h,044h,042h,05ch,040h,0fdh	; 9d35  ?!..~BD.P.HDB\@.
	defb 001h,030h,017h,000h,003h,002h,0e3h,0b7h,022h,023h,022h,0d3h,088h,007h,0fdh,008h	; 9d45  .0......"#".....
	defb 090h,0feh,040h,0fch,004h,0fch,0b7h,004h,0fch,004h,0fch,000h,0feh,0b7h,001h,07fh	; 9d55  ..@.............
	defb 044h,04ch,04dh,048h,0e3h,059h,068h,048h,088h,008h,0b3h,000h,0feh,008h,0feh,008h	; 9d65  DLMH.YhH........
	defb 071h,088h,048h,008h,038h,0fbh,00fh,008h,048h,04fh,048h,04fh,048h,07fh,04fh,040h	; 9d75  q.H.8...HOHOH.O@
	defb 07fh,001h,011h,021h,041h,0dbh,0f0h,010h,0f0h,010h,0f0h,010h,07fh,0f0h,000h,0fch	; 9d85  ...!A...........
	defb 000h,010h,008h,004h,086h,004h,0fch,004h,00fh,00ch,034h,0c4h,000h,08fh,040h,044h	; 9d95  ..........4...@D
	defb 048h,050h,060h,08bh,040h,042h,03eh,000h,0ffh,002h,022h,032h,007h,008h,083h,0d2h	; 9da5  HP`.@B>..."2....
	defb 012h,0feh,022h,02fh,022h,062h,0c2h,047h,040h,09eh,000h,0fch,000h,0f8h,048h,067h	; 9db5  .."/"b.G@.....Hg
	defb 0feh,048h,0feh,008h,030h,0bfh,001h,07fh,001h,03fh,001h,0ffh,000h,0fch,01fh,010h	; 9dc5  .H..0....?......
	defb 01fh,010h,01fh,010h,0bfh,000h,0fch,000h,0f8h,000h,0feh,000h,0fdh,0f0h,010h,0f0h	; 9dd5  ................
	defb 010h,0f0h,010h,030h,0bfh,001h,07fh,003h,005h,019h,061h,009h,0ffh,008h,07fh,008h	; 9de5  ...0......a.....
	defb 01ch,02ah,049h,08ah,004h,0bfh,000h,0fch,080h,040h,030h,00ch,020h,07fh,0fch,020h	; 9df5  .*I......@0. .. 
	defb 070h,0a8h,024h,022h,020h,0cfh,001h,021h,03fh,021h,000h,0ffh,0bfh,008h,01fh,030h	; 9e05  p.$" ..!?!.....0
	defb 050h,090h,010h,01fh,0cfh,000h,008h,0f8h,008h,000h,0feh,0b1h,000h,0f8h,008h,0f8h	; 9e15  P...............
	defb 0f6h,000h,007h,039h,001h,03fh,001h,061h,0ffh,001h,007h,0e6h,070h,080h,000h,0f8h	; 9e25  ...9.?.a....p...
	defb 000h,060h,0feh,000h,0beh,001h,07fh,040h,080h,01fh,010h,0f9h,01fh,002h,004h,03fh	; 9e35  .`.....@.......?
	defb 020h,03fh,0beh,000h,0feh,002h,004h,0f0h,010h,0d9h,0f0h,000h,0f8h,008h,0f8h,08fh	; 9e45   ?..............
	defb 020h,023h,0fah,022h,023h,09fh,022h,03ah,0e5h,004h,008h,013h,0ffh,020h,028h,024h	; 9e55   #."#.":..... ($
	defb 020h,0feh,020h,022h,0a2h,07fh,0a4h,094h,098h,090h,02ah,0cah,006h,0edh,038h,0e0h	; 9e65   . "......*...8.
	defb 020h,0f8h,022h,074h,0cbh,068h,0a0h,021h,022h,02ch,08bh,040h,042h,044h,048h,0abh	; 9e75   ."t.h.!",.@BDH.
	defb 040h,0a0h,010h,008h,006h,0e1h,000h,07fh,041h,07fh,083h,041h,07fh,000h,061h,0fch	; 9e85  @.......A..A..a.
	defb 004h,0fch,083h,004h,0fch,000h,0c8h,000h,001h,041h,003h,07fh,040h,088h,000h,004h	; 9e95  .........A..@...
	defb 003h,0fch,004h,0e3h,000h,0ffh,024h,0ffh,024h,00bh,044h,084h,004h,0ffh,000h,008h	; 9ea5  ......$.$.D.....
	defb 010h,020h,0c0h,000h,004h,008h,0ffh,030h,0c0h,000h,002h,004h,008h,030h,0c0h,0fdh	; 9eb5  . .....0.....0..
	defb 020h,023h,020h,0f8h,009h,011h,021h,0edh,070h,0abh,022h,023h,022h,023h,0edh,000h	; 9ec5   # ...!.p."#"#..
	defb 0feh,000h,0fch,004h,0fch,0edh,000h,0feh,022h,0feh,022h,0feh,0ffh,004h,008h,03fh	; 9ed5  ........"."....?
	defb 020h,03fh,020h,03fh,020h,0fbh,03fh,020h,03fh,004h,084h,0ffh,000h,03fh,0f8h,008h	; 9ee5   ? ? .? ?....?..
	defb 0f8h,008h,0f8h,000h,0fbh,0fch,000h,0feh,002h,022h,0e2h,00ch,0bbh,008h,0ffh,008h	; 9ef5  ........."......
	defb 004h,0f7h,004h,0ffh,008h,000h,009h,031h,0c1h,004h,008h,030h,0bbh,020h,0feh,020h	; 9f05  .......1...0. . 
	defb 000h,0feh,084h,0efh,088h,080h,040h,020h,010h,008h,006h,0edh,020h,023h,022h,0fbh	; 9f15  ......@ .... #".
	defb 022h,072h,0cbh,06ah,0a2h,024h,029h,020h,0ech,01ch,0e0h,000h,0feh,040h,0cbh,07ch	; 9f25  "r.j.$) .....@.|
	defb 044h,084h,008h,030h,0cfh,000h,001h,0ffh,001h,003h,005h,05fh,009h,011h,021h,0c1h	; 9f35  D..0......._..!.
	defb 001h,000h,08fh,000h,0feh,000h,080h,040h,05eh,020h,010h,008h,006h,000h,0edh,000h	; 9f45  .......@^ ......
	defb 07eh,012h,0ffh,012h,07eh,0fbh,010h,020h,07eh,0a2h,022h,03eh,022h,0b9h,044h,028h	; 9f55  ~...~.. ~.">".D(
	defb 0feh,010h,07ch,098h,010h,0feh,010h,0dbh,03fh,020h,03fh,020h,03fh,020h,075h,03fh	; 9f65  ..|.....? ? ? u?
	defb 000h,049h,084h,000h,0dbh,0fch,080h,0f8h,080h,0f8h,080h,075h,0feh,002h,022h,092h	; 9f75  .I.........u..".
	defb 00ch,0b7h,020h,027h,020h,0f9h,022h,02fh,0feh,020h,023h,022h,03ah,0e3h,002h,000h	; 9f85  .. ' ."/. #":...
	defb 0bfh,020h,0fch,020h,0a0h,010h,008h,0feh,0efh,008h,0c8h,048h,0c8h,048h,008h,018h	; 9f95  . . .......H.H..
	defb 0e0h,000h,07fh,001h,0c1h,03fh,001h,0ffh,0e0h,000h,0fch,000h,0fbh,0f8h,000h,020h	; 9fa5  .....?......... 
	defb 010h,008h,000h,0feh,0f1h,000h,007h,079h,001h,0ffh,081h,001h,000h,0e1h,038h,0c0h	; 9fb5  .......y......8.
	defb 000h,0feh,080h,000h,0fch,004h,0ffh,004h,011h,0ffh,011h,0ffh,010h,01fh,001h,0ffh	; 9fc5  ................
	defb 005h,009h,031h,0c1h,0fdh,040h,0feh,040h,010h,0feh,010h,0f0h,0ffh,000h,0fch,000h	; 9fd5  ..1..@.@........
	defb 0feh,040h,020h,018h,006h,0bdh,001h,0ffh,001h,03fh,021h,03fh,0bfh,021h,03fh,003h	; 9fe5  .@ ......?!?.!?.
	defb 005h,009h,031h,0c1h,0bdh,000h,0feh,000h,0f8h,008h,0f8h,0bfh,008h,0f8h,080h,040h	; 9ff5  ..1............@
	defb 020h,018h,006h,0dbh,000h,001h,0ffh,000h,01fh,010h,07fh,01fh,001h,009h,011h,021h	; a005   ..............!
	defb 041h,007h,09bh,000h,0feh,000h,0f0h,010h,07dh,0f0h,000h,030h,008h,004h,000h,09fh	; a015  A.......}..0....
	defb 010h,07eh,002h,004h,018h,030h,0e0h,058h,094h,010h,019h,0feh,092h,0feh,098h,092h	; a025  .~...0.X........
	defb 0feh,010h,0bfh,001h,0ffh,002h,004h,008h,010h,027h,0fbh,0c0h,000h,03fh,001h,011h	; a035  .........'...?..
	defb 021h,003h,0bfh,000h,0feh,080h,040h,020h,010h,0c8h,0fdh,006h,000h,0f8h,000h,010h	; a045  !.....@ ........
	defb 008h,000h,080h,010h,005h,020h,040h,0c0h,004h,084h,002h,004h,0b7h,010h,0feh,044h	; a055  ..... @........D
	defb 028h,0feh,010h,07fh,0feh,010h,038h,035h,051h,092h,000h,0f1h,000h,00ch,0f0h,080h	; a065  (.....85Q.......
	defb 0feh,088h,088h,008h,0efh,021h,036h,004h,087h,0d4h,014h,027h,0ffh,022h,024h,06fh	; a075  .....!6....'."$o
	defb 0d0h,045h,044h,048h,040h,0edh,080h,03ch,004h,0bch,004h,0fch,0bfh,000h,0feh,002h	; a085  .EDH@..<........
	defb 052h,0aah,0a2h,00ch,0bfh,001h,07fh,040h,09fh,000h,01fh,010h,0ffh,01fh,000h,03fh	; a095  R......@.......?
	defb 021h,03fh,021h,03fh,020h,0bfh,000h,0feh,002h,0f4h,000h,0f0h,010h,0ffh,0f0h,000h	; a0a5  !?!? ...........
	defb 0f8h,008h,0f8h,008h,0f8h,008h,0eah,000h,0ffh,002h,004h,008h,0fbh,01fh,018h,028h	; a0b5  ...............(
	defb 048h,008h,00fh,008h,0e0h,000h,0feh,000h,0c3h,0f8h,008h,0f8h,008h,08ch,008h,07fh	; a0c5  H...............
	defb 008h,06ah,0ffh,008h,010h,020h,08ch,020h,0fch,020h,061h,0feh,020h,020h,0ffh,00eh	; a0d5  .j... . . a.  ..
	defb 078h,008h,07fh,018h,02ch,04ah,088h,0ffh,009h,001h,0ffh,003h,005h,009h,031h,0c1h	; a0e5  x...,J........1.
	defb 0c1h,004h,024h,004h,0ffh,00ch,000h,0feh,080h,040h,020h,018h,006h,0dbh,01fh,010h	; a0f5  ..$......@ .....
	defb 01fh,010h,01fh,010h,077h,0ffh,011h,010h,013h,01ch,070h,0dbh,0f8h,000h,0f0h,000h	; a105  ....w.....p.....
	defb 0f0h,000h,07fh,0feh,010h,0a0h,040h,020h,018h,006h,0edh,000h,0feh,092h,0feh,092h	; a115  ......@ ........
	defb 0feh,0b7h,010h,0fch,010h,010h,01eh,0f0h,0ffh,000h,0feh,004h,048h,030h,010h,0feh	; a125  ............H0..
	defb 012h,0c1h,014h,010h,070h,098h,020h,0abh,0a8h,00fh,0f8h,080h,001h,006h,099h,020h	; a135  ....p. ........ 
	defb 0feh,020h,0fch,0ffh,084h,088h,048h,050h,020h,050h,088h,006h,0f7h,001h,002h,01fh	; a145  . ....HP P......
	defb 010h,01fh,010h,01fh,0bch,010h,01fh,001h,0ffh,001h,0b7h,000h,0f0h,010h,0f0h,000h	; a155  ................
	defb 0f8h,0bch,008h,0f8h,000h,0feh,000h,0bfh,010h,0feh,010h,07dh,010h,0feh,000h,0fdh	; a165  ...........}....
	defb 07dh,044h,07ch,044h,07ch,044h,04ch,0beh,040h,078h,088h,010h,0fch,024h,0d9h,0feh	; a175  }D|D|DL.@x...$..
	defb 024h,0fch,020h,060h,0eeh,000h,07fh,048h,044h,05fh,041h,08eh,049h,04fh,048h,040h	; a185  $. `...HD_A.IOH@
	defb 0eeh,000h,0fch,024h,044h,0f4h,004h,08fh,024h,0e4h,024h,004h,00ch,0ffh,000h,07fh	; a195  ...$D...$.$.....
	defb 012h,009h,07fh,041h,089h,028h,0ffh,047h,004h,00fh,014h,022h,041h,006h,0f8h,0ffh	; a1a5  ...A.(.G..."A...
	defb 03ch,0c0h,008h,010h,0feh,002h,094h,028h,0ffh,070h,000h,0f0h,020h,040h,080h,060h	; a1b5  <......(.p.. @.`
	defb 01eh,09fh,020h,07fh,048h,088h,008h,0ffh,097h,008h,014h,022h,042h,080h,098h,000h	; a1c5  .. .H......"B...
	defb 07eh,042h,007h,07eh,042h,000h,0b0h,000h,07fh,000h,0c3h,03fh,000h,0ffh,000h,030h	; a1d5  ~B.~B......?...0
	defb 0fch,000h,0c3h,0f8h,000h,0feh,000h,0feh,001h,07fh,001h,0ffh,001h,03fh,021h,0dfh	; a1e5  .............?!.
	defb 03fh,021h,03fh,001h,03fh,001h,0ffh,0deh,0fch,000h,0feh,000h,0f8h,008h,0dfh,0f8h	; a1f5  ?!?.?...........
	defb 008h,0f8h,000h,0f8h,000h,0feh,0ffh,020h,032h,001h,00fh,081h,0d1h,012h,024h,0fbh	; a205  ....... 2.....$.
	defb 028h,025h,062h,0c2h,044h,04fh,040h,0fbh,000h,008h,010h,0feh,008h,010h,020h,0efh	; a215  (%b.DO@....... .
	defb 0c4h,028h,010h,020h,0a4h,0feh,002h,0efh,010h,0feh,012h,022h,04ch,080h,01fh,0ffh	; a225  .(. ......."L...
	defb 010h,01fh,010h,01fh,010h,01fh,008h,070h,0e7h,000h,0fch,084h,0fch,000h,0f0h,0ffh	; a235  .......p........
	defb 010h,0f0h,010h,0f0h,010h,0f0h,020h,01ch,087h,001h,0ffh,001h,002h,057h,004h,008h	; a245  ...... ......W..
	defb 010h,020h,0c0h,087h,000h,0feh,000h,080h,057h,040h,020h,010h,008h,006h,0e7h,000h	; a255  . ......W@ .....
	defb 0f3h,092h,0a3h,0c3h,0a2h,0dfh,092h,08ah,094h,0e4h,084h,088h,083h,0e7h,000h,0feh	; a265  ................
	defb 000h,0fch,004h,084h,0fbh,088h,048h,050h,020h,050h,088h,006h,0e6h,000h,01fh,010h	; a275  ......HP P......
	defb 01fh,010h,01fh,0ffh,004h,008h,030h,0c0h,0c6h,0f0h,000h,0fch,040h,01fh,0feh,040h	; a285  ......0.....@..@
	defb 020h,018h,006h,0b7h,000h,07fh,040h,05fh,040h,04fh,0ffh,048h,04fh,048h,04fh,040h	; a295   .....@_@O.HOHO@
	defb 09fh,080h,000h,0b7h,080h,0feh,080h,0fch,080h,0f8h,0feh,088h,0f8h,088h,0f8h,080h	; a2a5  ................
	defb 0fch,080h,0b6h,001h,01fh,010h,01fh,010h,0d3h,01fh,011h,010h,01fh,0f0h,0b6h,000h	; a2b5  ................
	defb 0f0h,010h,0f0h,010h,0ffh,0f0h,004h,018h,0e0h,080h,040h,030h,00eh,0e6h,01ch,0f0h	; a2c5  ..........@0....
	defb 010h,0feh,010h,0fch,038h,034h,052h,050h,090h,010h,098h,000h,0feh,082h,007h,0feh	; a2d5  ....84RP........
	defb 082h,000h,0fbh,000h,0ffh,002h,07ah,04ah,07ah,006h,0fbh,000h,0ffh,002h,07ah,04ah	; a2e5  ......zJz.....zJ
	defb 07ah,006h,08fh,040h,07eh,092h,012h,014h,0a9h,010h,028h,044h,082h,0ffh,002h,004h	; a2f5  z..@~.....(D....
	defb 01fh,010h,01fh,010h,01fh,010h,0ffh,01fh,010h,01fh,000h,049h,044h,084h,000h,03fh	; a305  ...........ID..?
	defb 0f0h,010h,0f0h,010h,0f0h,000h,0fdh,0fch,000h,0feh,002h,022h,092h,00ch,0e6h,000h	; a315  ..........."....
	defb 0ffh,044h,07ch,044h,06fh,07ch,044h,05ch,0e4h,004h,005h,0beh,000h,0feh,002h,082h	; a325  .D|Do|D\........
	defb 042h,044h,0efh,024h,028h,010h,028h,024h,044h,082h,0edh,020h,023h,022h,0fbh,022h	; a335  BD.$(.($D.. #"."
	defb 073h,0cbh,06ah,0a2h,022h,023h,02eh,0edh,000h,0f8h,008h,0f8h,008h,0f8h,0ffh,084h	; a345  s.j."#..........
	defb 088h,050h,060h,020h,010h,0c8h,006h,0b2h,000h,07fh,040h,041h,04bh,042h,044h,05fh	; a355  .P` ......@AKBD_
	defb 080h,03ah,0feh,000h,080h,000h,037h,008h,004h,07eh,082h,002h,0b0h,000h,07fh,040h	; a365  .:....7..~.....@
	defb 007h,07fh,040h,000h,030h,0fch,004h,007h,0fch,004h,000h,0bfh,020h,047h,080h,010h	; a375  ..@.0....... G..
	defb 017h,024h,064h,0fbh,0a4h,027h,020h,021h,025h,029h,020h,0b6h,040h,0feh,040h,0feh	; a385  .$d..' !%) .@.@.
	defb 092h,07fh,0feh,000h,040h,024h,002h,00ah,0f8h,0efh,001h,07fh,001h,0ffh,003h,005h	; a395  ....@$..........
	defb 009h,0edh,031h,0dfh,010h,01fh,010h,01fh,0cfh,0f0h,000h,0fch,080h,040h,020h,0edh	; a3a5  ..1..........@ .
	defb 018h,0f6h,010h,0f0h,010h,0f0h,0cfh,040h,041h,0fah,049h,048h,04bh,09fh,048h,0a9h	; a3b5  .......@A.IHK.H.
	defb 012h,02ch,048h,083h,0f7h,03ch,0c0h,044h,022h,0fch,040h,0feh,0ffh,040h,080h,0fch	; a3c5  .,H..<.D".@..@..
	defb 088h,050h,020h,0d8h,006h,0fbh,001h,0ffh,000h,01fh,010h,01fh,000h,0f7h,07fh,040h	; a3d5  .P ............@
	defb 04fh,048h,04fh,048h,040h,0fbh,000h,0feh,000h,0f0h,010h,0f0h,000h,0f7h,0fch,004h	; a3e5  OHOH@...........
	defb 0e4h,024h,0e4h,024h,00ch,0afh,010h,030h,027h,020h,060h,061h,0fbh,0a1h,0a3h,024h	; a3f5  .$.$...0' `a...$
	defb 028h,020h,027h,020h,08dh,040h,0fch,080h,000h,063h,0fch,040h,0feh,000h,0fbh,000h	; a405  ( ' .@...c.@....
	defb 020h,021h,020h,0a8h,0a9h,0afh,0ceh,0a8h,0a9h,0f9h,081h,000h,0bfh,020h,0fch,020h	; a415   ! .......... . 
	defb 050h,088h,004h,0feh,0efh,004h,0e4h,024h,0e4h,024h,004h,00ch,0ffh,010h,020h,022h	; a425  P......$.$.... "
	defb 0ffh,001h,07eh,042h,07eh,0ffh,042h,07eh,042h,046h,000h,048h,044h,084h,0ffh,040h	; a435  ..~B~.B~BF.HD..@
	defb 04ch,070h,040h,042h,03eh,000h,04ch,0feh,070h,040h,042h,03eh,000h,084h,042h,08fh	; a445  Lp@B>.L.p@B>..B.
	defb 001h,07fh,001h,003h,005h,0bch,009h,011h,02fh,0c1h,001h,08fh,000h,0fch,000h,080h	; a455  ......../.......
	defb 040h,0bch,020h,010h,0e8h,006h,000h,0d7h,000h,008h,010h,020h,040h,0bfh,097h,002h	; a465  @. ........ @...
	defb 004h,008h,030h,0c0h,0d7h,0e0h,020h,010h,008h,004h,0fah,083h,008h,010h,0e0h,0edh	; a475  ..0... .........
	defb 001h,07fh,044h,07fh,044h,07fh,0b3h,048h,04fh,048h,08fh,038h,0edh,000h,0feh,040h	; a485  ..D.D..HOH.8...@
	defb 0fch,044h,0fch,0bbh,040h,04ch,070h,040h,042h,03eh,0e6h,000h,027h,024h,027h,024h	; a495  .D..@Lp@B>..'$'$
	defb 063h,027h,004h,030h,0c0h,0e6h,000h,0f8h,008h,0f8h,008h,065h,0f8h,080h,082h,07eh	; a4a5  c'.0.......e...~
	defb 0ffh,020h,030h,000h,003h,082h,0d2h,012h,022h,079h,063h,042h,0c0h,040h,000h,098h	; a4b5  . 0....."ycB.@..
	defb 020h,0feh,022h,070h,0feh,022h,020h,0ffh,020h,021h,041h,089h,051h,021h,040h,088h	; a4c5   ."p." . !A.Q!@.
	defb 0feh,0fbh,022h,0abh,0aah,0abh,0a0h,020h,0feh,000h,0fch,024h,0fch,024h,0fch,020h	; a4d5  ..".... ...$.$. 
	defb 0ffh,0feh,022h,0feh,022h,0feh,020h,022h,03eh,09bh,010h,0feh,010h,038h,034h,0cdh	; a4e5  ..".". ">....84.
	defb 052h,050h,090h,010h,000h,080h,040h,085h,040h,042h,03eh,0cfh,020h,021h,0f9h,0a9h	; a4f5  RP....@.@B>. !..
	defb 0a8h,0a9h,0b3h,0a8h,0abh,020h,021h,026h,0ffh,000h,0fch,004h,0fch,004h,0fch,020h	; a505  ..... !&....... 
	defb 024h,0f7h,0a8h,020h,0feh,050h,090h,012h,00eh,0b6h,001h,07fh,041h,07ch,044h,07dh	; a515  $.. .P......A|D}
	defb 099h,006h,000h,03fh,024h,0ffh,0ffh,030h,010h,0fch,000h,010h,090h,0a0h,060h,0fdh	; a525  ...?$..0......`.
	defb 0a2h,01ah,006h,000h,0f8h,048h,0feh,0aah,010h,030h,024h,064h,0a3h,0a4h,024h,027h	; a535  .....H...0$d..$'
	defb 024h,088h,040h,044h,003h,0fch,004h,0d7h,002h,004h,008h,010h,0ffh,000h,063h,03fh	; a545  $.@D..........c?
	defb 020h,03fh,020h,09fh,000h,008h,004h,07ch,082h,002h,0e3h,000h,0f8h,008h,0f8h,008h	; a555   ? ....|........
	defb 08ch,001h,07dh,005h,0afh,009h,011h,021h,041h,081h,003h,08fh,000h,004h,008h,090h	; a565  ..}....!A.......
	defb 060h,0d7h,040h,020h,010h,008h,006h,000h,0ech,000h,0ffh,000h,03fh,020h,065h,03fh	; a575  `.@ ........? e?
	defb 020h,040h,080h,0ech,000h,0feh,000h,0f8h,008h,060h,0f8h,000h,0beh,001h,07fh,040h	; a585   @.......`.....@
	defb 080h,01fh,001h,061h,0ffh,001h,007h,0beh,000h,0feh,002h,004h,0f0h,000h,060h,0feh	; a595  ...a..........`.
	defb 000h,0f6h,008h,004h,0ffh,000h,07ch,044h,0dbh,07ch,044h,07ch,044h,04ch,000h,0f6h	; a5a5  ......|D.|D|DL..
	defb 020h,040h,0feh,000h,004h,044h,007h,004h,01ch,000h,0ffh,020h,023h,020h,027h,0f9h	; a5b5   @...D..... # '.
	defb 023h,025h,071h,0e8h,068h,0a3h,0a2h,022h,0ffh,038h,0c0h,040h,0fch,010h,0f8h,016h	; a5c5  #%q.h..".8.@....
	defb 0f0h,0ffh,000h,0fch,004h,0f4h,094h,0f4h,004h,00ch,0ffh,020h,030h,000h,00fh,080h	; a5d5  ........... 0...
	defb 0d7h,014h,024h,0f8h,027h,024h,064h,0c7h,044h,0feh,040h,048h,044h,0feh,040h,0fch	; a5e5  ..$.'$d.D.@HD.@.
	defb 044h,0d9h,0fch,044h,0fch,044h,04ch,0bfh,020h,023h,020h,0f8h,027h,020h,073h,0ffh	; a5f5  D..D.DL. # .' s.
	defb 06ah,0a2h,0a3h,0a2h,022h,023h,020h,027h,0b7h,088h,0fch,088h,0feh,020h,0feh,0b7h	; a605  j..."# '..... ..
	defb 022h,0feh,022h,0feh,090h,00eh,0efh,040h,030h,003h,082h,0d3h,012h,022h,03bh,06fh	; a615  "."....@0....";o
	defb 0c0h,042h,044h,048h,0f6h,000h,038h,0c0h,000h,0fch,010h,03eh,0feh,000h,008h,004h	; a625  .BDH..8....>....
	defb 002h,0dfh,000h,001h,002h,004h,008h,010h,02fh,0fbh,0c1h,001h,03fh,001h,009h,005h	; a635  ......../...?...
	defb 0ffh,09fh,000h,080h,040h,020h,010h,0e8h,0fbh,006h,000h,0f8h,000h,020h,040h,0feh	; a645  ....@ ....... @.
	defb 0efh,020h,037h,004h,084h,0d4h,017h,024h,03dh,064h,0c4h,044h,048h,050h,0e3h,000h	; a655  . 7....$=d.DHP..
	defb 0f8h,008h,0f8h,080h,057h,040h,020h,010h,008h,006h,0e6h,000h,07fh,041h,07fh,041h	; a665  ....W@ ......A.A
	defb 061h,07fh,001h,000h,0e6h,000h,0fch,004h,0fch,004h,060h,0fch,000h,0bfh,004h,007h	; a675  a.........`.....
	defb 008h,010h,018h,044h,002h,0f9h,003h,00fh,034h,0c4h,004h,007h,0bfh,000h,0fch,008h	; a685  ...D....4.......
	defb 010h,020h,040h,080h,0e1h,000h,0fch,004h,0fch,0cch,000h,001h,0ffh,001h,063h,03fh	; a695  . @...........c?
	defb 020h,03fh,020h,08ch,000h,0feh,000h,063h,0f8h,008h,0f8h,008h,0efh,000h,07fh,040h	; a6a5   ? ....c.......@
	defb 07fh,040h,05fh,042h,0efh,044h,05fh,040h,04fh,040h,080h,03fh,0efh,000h,0fch,004h	; a6b5  .@_B.D_@O@.?....
	defb 0fch,000h,0f8h,020h,0edh,070h,088h,080h,0f8h,080h,0feh,0efh,020h,037h,000h,08fh	; a6c5  ... .p...... 7..
	defb 0d0h,010h,027h,0beh,020h,067h,0c0h,040h,04fh,040h,06dh,0fch,044h,0feh,044h,0fch	; a6d5  ..'. g.@O@m.D.D.
	defb 0b6h,040h,0fch,040h,0feh,040h,08fh,020h,0f8h,020h,021h,071h,0cdh,06ah,0a0h,020h	; a6e5  .@.@.@. . !q.j. 
	defb 021h,003h,0bfh,000h,070h,010h,090h,088h,008h,004h,0dfh,042h,040h,080h,090h,008h	; a6f5  !...p......B@...
	defb 03ch,0c4h,0ffh,020h,030h,007h,000h,080h,0d0h,010h,020h,03bh,060h,0c0h,040h,04fh	; a705  <.. 0..... ;`.@O
	defb 040h,0b0h,000h,0fch,040h,003h,0feh,000h,0e6h,000h,0feh,012h,0ffh,012h,06bh,0ffh	; a715  @...@.........k.
	defb 012h,022h,044h,098h,0edh,000h,07ch,044h,048h,050h,048h,0a6h,044h,042h,05ch,040h	; a725  ."D...|DHPH.DB\@
	defb 0ffh,0ffh,004h,07fh,044h,07fh,022h,0ffh,022h,0ffh,03eh,008h,07fh,049h,07fh,008h	; a735  ....D.".".>..I..
	defb 07fh,008h,0ffh,0feh,040h,0fch,044h,0fch,000h,0beh,022h,06fh,03eh,022h,03eh,022h	; a745  ....@.D..."o>">"
	defb 042h,086h,080h,000h,000h,000h,000h,0ffh,003h,007h,00fh,03fh,07fh,0ffh,0bfh,0cfh	; a755  B..........?....
	defb 0ffh,07fh,03fh,07fh,0ffh,0fdh,0f3h,07fh,01eh,0fdh,080h,0c0h,0fch,07eh,09fh,0ffh	; a765  ..?..........~..
	defb 0feh,0efh,0fch,0feh,0ffh,0fbh,0e7h,07eh,01ch,0f7h,003h,00fh,01fh,03fh,01fh,00fh	; a775  .......~.....?..
	defb 017h,0c7h,079h,0ffh,07fh,03fh,00fh,0f1h,0f0h,0fch,0feh,0ffh,0feh,0f7h,0fch,0fah	; a785  ..y..?..........
	defb 0e7h,0ffh,0feh,0f8h,0e0h,0cch,004h,002h,003h,002h,03bh,03fh,042h,082h,044h,038h	; a795  ..........;?B.D8
	defb 09fh,000h,020h,0c0h,001h,002h,000h,01eh,0c0h,020h,010h,008h,0eeh,0c0h,030h,000h	; a7a5  .. ...... ....0.
	defb 0f0h,008h,004h,017h,008h,010h,020h,040h,0e0h,000h,03fh,000h,007h,040h,030h,00fh	; a7b5  ...... @..?..@0.
	defb 0f7h,002h,001h,0c0h,020h,040h,000h,001h,0e7h,003h,004h,000h,020h,0c0h,000h,0ffh	; a7c5  .... @...... ...
	defb 002h,004h,088h,050h,020h,042h,09fh,0e4h,0f3h,018h,020h,040h,080h,042h,03ch	; a7d5  ...P B.... @.B<

; ----------------------------------------------------------------------
; DATOS largos_letras: Cuanto ocupa el anterior de cada uno; el primero, 0
;   0xa7e4..0xa84e  (106 bytes)
DATA_largos_letras:
	defb 000h,012h,01dh,01eh,018h,01fh,014h,01dh,01fh,021h,01bh,014h,01bh,01eh,018h,011h	; a7e4  .........!......
	defb 00dh,01ch,01dh,020h,01fh,019h,01ah,019h,01ah,01fh,014h,010h,021h,01eh,01ch,013h	; a7f4  ... ........!...
	defb 020h,00ah,018h,020h,022h,017h,011h,01fh,01dh,01bh,017h,01bh,01dh,019h,024h,015h	; a804   .. ".........$.
	defb 011h,01fh,021h,021h,016h,01eh,017h,01fh,01bh,015h,01bh,021h,01ch,01dh,015h,00fh	; a814  ..!!.......!....
	defb 01eh,01dh,01fh,020h,019h,01eh,023h,018h,018h,01bh,016h,017h,022h,012h,01eh,01eh	; a824  ... ..#....."...
	defb 010h,019h,018h,014h,015h,019h,020h,01dh,01fh,01bh,01fh,01ah,013h,01ch,013h,01fh	; a834  ...... .........
	defb 01bh,01ch,016h,018h,022h,005h,022h,01ch,017h,014h	; a844  ...."."...

; ----------------------------------------------------------------------
; DATOS iconos: Tres iconos de 13 bytes: ocho filas y sus colores,
;   comprimidos: un sitio, una fiesta, una cosa
;   0xa84e..0xa875  (39 bytes)
DATA_iconos:
	defb 042h,081h,042h,03ch,07eh,0ffh,07eh,07eh,006h,0b0h,002h,0e0h,000h	; a84e  B.B<~.~~.....
	defb 03ch,07fh,07fh,04eh,030h,00eh,020h,040h,004h,0e0h,004h,0b0h,000h	; a85b  <..N0. @.....
	defb 018h,03ch,042h,0a5h,081h,0ffh,0ffh,07eh,004h,080h,004h,080h,000h	; a868  .<B....~.....

; ----------------------------------------------------------------------
; DATOS d_karamaru: Karamaru, comprimido: 12 dibujos volando y 6 mas (posado,
;   estrellado y las dos nubes)
;   0xa875..0xaa11  (412 bytes)
DATA_d_karamaru:
	defb 0bbh,000h,020h,060h,06dh,06fh,077h,0ebh,07fh,03fh,01fh,003h,001h,000h,03bh,004h	; a875  .. `mow..?....;.
	defb 006h,0b6h,0f6h,0eeh,0ebh,0feh,0fch,0f8h,0c0h,080h,000h,0d9h,007h,00eh,01eh,01fh	; a885  ................
	defb 00bh,098h,007h,003h,000h,07fh,040h,0e0h,0d0h,0f0h,0f8h,0f4h,0feh,0feh,0fch,0f1h	; a895  ......@.........
	defb 0ffh,0bfh,07eh,038h,000h,0e6h,001h,003h,007h,01fh,03fh,033h,01fh,007h,003h,001h	; a8a5  ..~8......?3....
	defb 0ffh,0f8h,0fch,0c0h,080h,070h,0f0h,0c0h,0f0h,07fh,0c0h,0f0h,070h,080h,0c0h,0fch	; a8b5  .....p......p...
	defb 0f8h,097h,000h,00dh,00fh,007h,03fh,057h,07fh,07bh,061h,040h,000h,017h,0b0h,0f0h	; a8c5  ......?W.{a@....
	defb 0e0h,0fch,057h,0feh,0deh,086h,002h,000h,06bh,00eh,01fh,03fh,07fh,073h,0b8h,007h	; a8d5  ..W.....k..?.s..
	defb 003h,001h,000h,0ffh,020h,070h,068h,0f8h,0fch,0fah,0ffh,0feh,0fbh,0f8h,0fch,0feh	; a8e5  .... ph.........
	defb 0beh,07ch,0f0h,0c0h,0eeh,03eh,01fh,00fh,003h,00fh,01fh,03bh,00fh,003h,00fh,01fh	; a8f5  .|...>.....;....
	defb 03eh,0cfh,000h,080h,0b8h,0f8h,0e0h,0f8h,079h,0e0h,0f8h,0b8h,080h,000h,0f8h,000h	; a905  >.......y.......
	defb 001h,003h,007h,000h,00fh,004h,008h,030h,000h,078h,080h,0c0h,0e0h,000h,00fh,020h	; a915  .......0.x..... 
	defb 010h,00ch,000h,002h,040h,0c0h,078h,000h,065h,03ch,00eh,002h,000h,009h,080h,0e0h	; a925  ....@.x.e<......
	defb 0dch,000h,020h,010h,008h,000h,01dh,008h,010h,020h,000h,007h,008h,00ch,00eh,070h	; a935  .. ...... .....p
	defb 00ch,008h,000h,0f0h,001h,003h,007h,000h,009h,004h,01ch,0f0h,080h,0c0h,0e0h,000h	; a945  ................
	defb 009h,020h,038h,080h,000h,07fh,008h,050h,020h,001h,002h,004h,002h,0cah,01eh,007h	; a955  . 8....P .......
	defb 001h,000h,000h,02ch,040h,078h,000h,01ah,078h,040h,000h,007h,004h,006h,007h,070h	; a965  ...,@x..x@.....p
	defb 006h,004h,000h,0ffh,003h,007h,00fh,00bh,00ah,030h,078h,0fch,0fch,0feh,0ffh,06fh	; a975  .........0x....o
	defb 027h,001h,000h,0ffh,0c0h,0e0h,0f0h,0d0h,050h,00ch,01eh,03fh,0fch,07fh,0ffh,0f6h	; a985  '.......P..?....
	defb 0e4h,080h,000h,00fh,001h,00fh,007h,003h,0c9h,001h,000h,002h,00eh,08fh,000h,080h	; a995  ................
	defb 0f0h,0e0h,0c0h,0c9h,080h,000h,040h,070h,0beh,000h,001h,043h,063h,0f3h,0ffh,07fh	; a9a5  ......@p...Cc...
	defb 07fh,03bh,007h,00fh,00eh,00fh,007h,0beh,000h,080h,0c2h,0c6h,0cfh,0ffh,06fh,0d0h	; a9b5  .;............o.
	defb 0e0h,060h,020h,060h,0e0h,0e6h,000h,038h,008h,00ch,000h,000h,066h,01ch,010h,030h	; a9c5  .` `...8....f..0
	defb 000h,073h,00eh,01ch,018h,01ch,00eh,0f7h,003h,00fh,01fh,03fh,01fh,00fh,017h,0c7h	; a9d5  .s.........?....
	defb 079h,0ffh,07fh,03fh,00fh,0f1h,0f0h,0fch,0feh,0ffh,0feh,0f7h,0fch,0fah,0e7h,0ffh	; a9e5  y..?............
	defb 0feh,0f8h,0e0h,0bbh,000h,003h,007h,00fh,017h,03bh,0dch,03ch,03fh,01fh,007h,000h	; a9f5  .........;.<?...
	defb 0b9h,000h,0c0h,0f0h,0f8h,0f4h,09eh,0feh,0fch,0f8h,0e0h,000h	; aa05  ............

; ----------------------------------------------------------------------
; DATOS d_aguila: Las aguilas: arriba y a la izquierda, con las alas de dos
;   formas
;   0xaa11..0xaa91  (128 bytes)
DATA_d_aguila:
	defb 001h,003h,003h,007h,00dh,00bh,00fh,007h,01fh,03fh,03fh,07fh,0f7h,0cfh,01fh,01bh,000h,080h,080h,0c0h,060h,0a0h,0e0h,0c0h,0f0h,0f8h,0f8h,0fch,0deh,0e6h,0f0h,0b0h	; aa11  .........??.........`...........
	defb 000h,000h,001h,001h,01dh,035h,06fh,0ffh,0ffh,06fh,035h,01dh,001h,001h,000h,000h,03ch,0f8h,0f0h,0e8h,0d8h,0f8h,0f0h,0f8h,0f8h,0f0h,0f8h,0d8h,0e8h,0f0h,0f8h,03ch	; aa31  .....5o..o5.....<..............<
	defb 001h,003h,003h,007h,00dh,00bh,0efh,067h,0ffh,07fh,0ffh,077h,007h,00fh,01fh,01bh,000h,080h,080h,0c0h,060h,0a0h,0eeh,0cch,0feh,0fch,0feh,0dch,0c0h,0e0h,0f0h,0b0h	; aa51  .......g...w........`...........
	defb 005h,007h,007h,001h,01dh,035h,06fh,0ffh,0ffh,06fh,035h,01dh,001h,007h,007h,005h,0a0h,0e0h,0e0h,0e8h,0d8h,0b8h,0f0h,0f8h,0f8h,0f0h,0b8h,0d8h,0e8h,0e0h,0e0h,0a0h	; aa71  .....5o..o5.....................

; ----------------------------------------------------------------------
; DATOS d_otros: Comprimido: el rodillo, el avion y el pajaro guia
;   0xaa91..0xab0e  (125 bytes)
DATA_d_otros:
	defb 094h,000h,007h,000h,000h,0b6h,01fh,00fh,0efh,00fh,01fh,080h,000h,080h,0ffh,080h	; aa91  ................
	defb 000h,0b6h,080h,0c0h,0f8h,0c0h,080h,080h,000h,080h,000h,000h,0b6h,060h,0f0h,030h	; aaa1  .............`.0
	defb 0f0h,060h,080h,000h,08fh,000h,0c1h,0e3h,0e7h,0ffh,0b0h,0f8h,0f0h,000h,09fh,000h	; aab1  .`..............
	defb 0f8h,0c0h,080h,0feh,0ffh,0f0h,01fh,03fh,07eh,000h,0fch,000h,03ch,01fh,00fh,006h	; aac1  .......?~...<...
	defb 000h,0afh,007h,00fh,01eh,01ch,038h,000h,08eh,000h,03ch,07ch,000h,0f0h,0e0h,0c0h	; aad1  ......8...<|....
	defb 080h,000h,08fh,000h,01ch,03eh,03fh,05fh,0fch,0efh,0fch,07fh,01fh,00eh,000h,083h	; aae1  .....>?_........
	defb 000h,084h,086h,0f0h,05fh,0deh,084h,000h,08dh,000h,00eh,01fh,02fh,0fch,077h,07eh	; aaf1  ...._......./.w~
	defb 03fh,00fh,007h,000h,083h,000h,0c8h,0cch,0f0h,0beh,07ch,0c8h,000h	; ab01  ?.........|..

; ----------------------------------------------------------------------
; DATOS d_fuegos: Sin comprimir: un fuego artificial y las dos caras de la
;   nube enfadada
;   0xab0e..0xab6e  (96 bytes)
DATA_d_fuegos:
	defb 001h,040h,005h,010h,002h,020h,009h,0a2h,009h,020h,002h,010h,005h,040h,001h,000h,000h,004h,040h,010h,080h,008h,020h,08ah,020h,008h,080h,010h,040h,004h,000h,000h	; ab0e  .@... ... ...@....@... . ...@...
	defb 001h,007h,00fh,01fh,03fh,01bh,009h,01ch,07fh,0ffh,0f7h,0f1h,0f8h,07eh,03fh,007h,0e0h,0f8h,0fch,0fch,0fch,0e8h,0c8h,09ch,0feh,0feh,0f7h,0c7h,00fh,03eh,0fch,0e0h	; ab2e  ....?........~?..............>..
	defb 007h,00fh,01fh,01bh,019h,01ch,00fh,01fh,03ch,078h,070h,070h,078h,03ch,01fh,007h,0e0h,0f0h,0f8h,0e8h,0c8h,098h,0f0h,0f8h,03ch,01eh,00eh,00eh,01ch,03ch,0f8h,0e0h	; ab4e  ........<xppx<..........<....<..

; ----------------------------------------------------------------------
; DATOS d_siguiente: "tsugi wa": siguiente
;   0xab6e..0xabae  (64 bytes)
DATA_d_siguiente:
	defb 002h,042h,062h,003h,012h,014h,028h,020h,020h,060h,0c0h,041h,041h,042h,004h,018h,000h,000h,000h,0feh,042h,044h,048h,040h,040h,0a0h,0a0h,010h,010h,008h,004h,002h	; ab6e  .Bb...(  `.AAB......BDH@@.......
	defb 000h,020h,010h,010h,012h,021h,020h,020h,020h,020h,028h,029h,032h,012h,011h,000h,000h,060h,020h,020h,02ch,0f0h,020h,020h,020h,020h,020h,0e0h,038h,024h,0c0h,000h	; ab8e  . ...!    ()2....`  ,.     .8$..

; ----------------------------------------------------------------------
; DATOS d_enhorabuena: "shuku": enhorabuena, y dos huecos
;   0xabae..0xac0e  (96 bytes)
DATA_d_enhorabuena:
	defb 020h,021h,021h,0f9h,009h,011h,021h,021h,070h,0a8h,020h,020h,020h,020h,021h,026h,000h,0fch,004h,004h,004h,004h,004h,0fch,050h,050h,050h,050h,050h,052h,012h,01eh	; abae   !!...!!p.    !&........PPPPPR..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abce  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abee  ................................

; ----------------------------------------------------------------------
; DATOS d_vuelta: "nihon isshuu": la vuelta a Japon
;   0xac0e..0xac8e  (128 bytes)
DATA_d_vuelta:
	defb 000h,03fh,020h,020h,020h,020h,020h,03fh,020h,020h,020h,020h,020h,03fh,020h,000h,000h,0f0h,010h,010h,010h,010h,010h,0f0h,010h,010h,010h,010h,010h,0f0h,010h,000h	; ac0e  .?     ?     ? .................
	defb 001h,001h,001h,001h,07fh,001h,003h,005h,009h,009h,011h,01fh,0c1h,001h,001h,001h,000h,000h,000h,000h,0fch,000h,080h,040h,020h,020h,010h,0e8h,006h,000h,000h,000h	; ac2e  .......................@  ......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,0feh,000h,000h,000h,000h,000h,000h,000h	; ac4e  ................................
	defb 03fh,020h,020h,027h,020h,020h,02fh,020h,020h,027h,024h,024h,024h,047h,040h,080h,0feh,082h,082h,0f2h,082h,082h,0fah,002h,002h,0f2h,012h,012h,012h,0f2h,002h,00eh	; ac6e  ?  '  /  '$$$G@.................

; ----------------------------------------------------------------------
; DATOS contorno: El mapa: 241 parejas X, Y. 0,0 levanta el lapiz; 1,0 acaba
;   0xac8e..0xae70  (482 bytes)
DATA_contorno:
	defb 0e1h,00fh	; ac8e
	defb 0f3h,018h	; ac90
	defb 0fah,017h	; ac92
	defb 0feh,01eh	; ac94
	defb 0f7h,020h	; ac96
	defb 0f3h,02dh	; ac98
	defb 0e8h,029h	; ac9a
	defb 0e1h,02bh	; ac9c
	defb 0dfh,02fh	; ac9e
	defb 0e6h,031h	; aca0
	defb 0e2h,036h	; aca2
	defb 0dbh,02fh	; aca4
	defb 0ddh,024h	; aca6
	defb 0e3h,020h	; aca8
	defb 0e1h,00fh	; acaa
	defb 000h,000h	; acac
	defb 0e0h,03fh	; acae
	defb 0e2h,037h	; acb0
	defb 0e7h,03ah	; acb2
	defb 0e7h,037h	; acb4
	defb 0e5h,037h	; acb6
	defb 0e5h,035h	; acb8
	defb 0e7h,035h	; acba
	defb 0edh,03fh	; acbc
	defb 0e0h,03fh	; acbe
	defb 0e2h,04ch	; acc0
	defb 0f0h,04ch	; acc2
	defb 0f1h,046h	; acc4
	defb 0edh,03fh	; acc6
	defb 0e8h,03fh	; acc8
	defb 0e9h,058h	; acca
	defb 0e5h,058h	; accc
	defb 0e2h,04ch	; acce
	defb 0f0h,04ch	; acd0
	defb 0eeh,056h	; acd2
	defb 0e9h,056h	; acd4
	defb 000h,000h	; acd6
	defb 0eeh,056h	; acd8
	defb 0efh,05eh	; acda
	defb 0eah,061h	; acdc
	defb 0e8h,05eh	; acde
	defb 0e3h,061h	; ace0
	defb 0e1h,05eh	; ace2
	defb 0e5h,058h	; ace4
	defb 0e2h,052h	; ace6
	defb 0d7h,063h	; ace8
	defb 0d9h,065h	; acea
	defb 0e0h,064h	; acec
	defb 0e3h,061h	; acee
	defb 0e7h,067h	; acf0
	defb 0ebh,064h	; acf2
	defb 0eah,061h	; acf4
	defb 000h,000h	; acf6
	defb 0efh,05eh	; acf8
	defb 0efh,067h	; acfa
	defb 0e7h,067h	; acfc
	defb 0e1h,06ah	; acfe
	defb 0deh,067h	; ad00
	defb 0e0h,064h	; ad02
	defb 000h,000h	; ad04
	defb 0e1h,06ah	; ad06
	defb 0e1h,06ch	; ad08
	defb 0eah,06bh	; ad0a
	defb 0eah,06eh	; ad0c
	defb 0edh,074h	; ad0e
	defb 0f1h,06ah	; ad10
	defb 0efh,067h	; ad12
	defb 000h,000h	; ad14
	defb 0e7h,067h	; ad16
	defb 0eah,06bh	; ad18
	defb 0eah,06eh	; ad1a
	defb 0e4h,06eh	; ad1c
	defb 0e1h,06ch	; ad1e
	defb 0deh,070h	; ad20
	defb 0e0h,072h	; ad22
	defb 0e4h,070h	; ad24
	defb 0e6h,06eh	; ad26
	defb 000h,000h	; ad28
	defb 0eah,06eh	; ad2a
	defb 0e9h,071h	; ad2c
	defb 0e7h,071h	; ad2e
	defb 0e7h,074h	; ad30
	defb 0e4h,070h	; ad32
	defb 000h,000h	; ad34
	defb 0e7h,074h	; ad36
	defb 0e5h,078h	; ad38
	defb 0e3h,074h	; ad3a
	defb 0e1h,078h	; ad3c
	defb 0dbh,07ah	; ad3e
	defb 0ddh,074h	; ad40
	defb 0d9h,074h	; ad42
	defb 0d9h,065h	; ad44
	defb 000h,000h	; ad46
	defb 0ddh,074h	; ad48
	defb 0deh,071h	; ad4a
	defb 000h,000h	; ad4c
	defb 0d3h,065h	; ad4e
	defb 0d2h,063h	; ad50
	defb 0d4h,060h	; ad52
	defb 0cfh,062h	; ad54
	defb 0d1h,067h	; ad56
	defb 0cfh,06dh	; ad58
	defb 0d4h,06fh	; ad5a
	defb 000h,000h	; ad5c
	defb 0d7h,063h	; ad5e
	defb 0d3h,065h	; ad60
	defb 0d3h,06bh	; ad62
	defb 0d4h,06fh	; ad64
	defb 0d1h,072h	; ad66
	defb 0d4h,076h	; ad68
	defb 0d4h,079h	; ad6a
	defb 0dbh,07ah	; ad6c
	defb 000h,000h	; ad6e
	defb 0d3h,06bh	; ad70
	defb 0d9h,069h	; ad72
	defb 000h,000h	; ad74
	defb 0d4h,076h	; ad76
	defb 0d9h,074h	; ad78
	defb 000h,000h	; ad7a
	defb 0cfh,06dh	; ad7c
	defb 0cdh,070h	; ad7e
	defb 0ceh,072h	; ad80
	defb 0c9h,074h	; ad82
	defb 0cdh,075h	; ad84
	defb 0d1h,072h	; ad86
	defb 0d4h,076h	; ad88
	defb 0d0h,07bh	; ad8a
	defb 0ceh,07bh	; ad8c
	defb 0cdh,075h	; ad8e
	defb 000h,000h	; ad90
	defb 0d4h,079h	; ad92
	defb 0d7h,07dh	; ad94
	defb 0d3h,086h	; ad96
	defb 0cfh,083h	; ad98
	defb 0d2h,081h	; ad9a
	defb 0d0h,07bh	; ad9c
	defb 000h,000h	; ad9e
	defb 0cfh,083h	; ada0
	defb 0ceh,081h	; ada2
	defb 0ceh,07bh	; ada4
	defb 0c6h,074h	; ada6
	defb 0c9h,074h	; ada8
	defb 000h,000h	; adaa
	defb 0d3h,086h	; adac
	defb 0d1h,088h	; adae
	defb 0cbh,085h	; adb0
	defb 0cbh,081h	; adb2
	defb 0ceh,081h	; adb4
	defb 000h,000h	; adb6
	defb 0cbh,081h	; adb8
	defb 0cbh,078h	; adba
	defb 000h,000h	; adbc
	defb 0cbh,07dh	; adbe
	defb 0c4h,07dh	; adc0
	defb 0c4h,074h	; adc2
	defb 0c6h,074h	; adc4
	defb 000h,000h	; adc6
	defb 0c4h,07dh	; adc8
	defb 0bdh,081h	; adca
	defb 0bah,07ch	; adcc
	defb 0bbh,077h	; adce
	defb 0c4h,074h	; add0
	defb 0c4h,078h	; add2
	defb 0bah,07ch	; add4
	defb 0b1h,084h	; add6
	defb 0b9h,085h	; add8
	defb 0bdh,081h	; adda
	defb 000h,000h	; addc
	defb 0b1h,084h	; adde
	defb 0aeh,083h	; ade0
	defb 000h,000h	; ade2
	defb 0bbh,077h	; ade4
	defb 0b7h,078h	; ade6
	defb 0abh,086h	; ade8
	defb 0aeh,089h	; adea
	defb 0b9h,085h	; adec
	defb 000h,000h	; adee
	defb 0c7h,082h	; adf0
	defb 0c8h,086h	; adf2
	defb 0c6h,089h	; adf4
	defb 0c1h,086h	; adf6
	defb 0c7h,082h	; adf8
	defb 000h,000h	; adfa
	defb 0bfh,086h	; adfc
	defb 0c1h,086h	; adfe
	defb 0b9h,08fh	; ae00
	defb 0b6h,08dh	; ae02
	defb 0bah,087h	; ae04
	defb 0bfh,086h	; ae06
	defb 0c0h,082h	; ae08
	defb 0c7h,082h	; ae0a
	defb 000h,000h	; ae0c
	defb 0c6h,089h	; ae0e
	defb 0c7h,08bh	; ae10
	defb 0c0h,08ah	; ae12
	defb 0bch,093h	; ae14
	defb 0b9h,08fh	; ae16
	defb 000h,000h	; ae18
	defb 0abh,091h	; ae1a
	defb 0aeh,093h	; ae1c
	defb 0b5h,093h	; ae1e
	defb 0b0h,08bh	; ae20
	defb 0adh,08ch	; ae22
	defb 0abh,08ah	; ae24
	defb 0a7h,08ch	; ae26
	defb 0a8h,090h	; ae28
	defb 0a9h,092h	; ae2a
	defb 0abh,091h	; ae2c
	defb 0adh,08ch	; ae2e
	defb 000h,000h	; ae30
	defb 0b5h,093h	; ae32
	defb 0b3h,0a2h	; ae34
	defb 0afh,0a6h	; ae36
	defb 0aeh,0a0h	; ae38
	defb 0afh,0a6h	; ae3a
	defb 0aeh,0a0h	; ae3c
	defb 0ach,0a4h	; ae3e
	defb 0a9h,09bh	; ae40
	defb 0afh,09bh	; ae42
	defb 0b3h,0a2h	; ae44
	defb 000h,000h	; ae46
	defb 0aeh,093h	; ae48
	defb 0ach,09bh	; ae4a
	defb 0a9h,09bh	; ae4c
	defb 0a9h,092h	; ae4e
	defb 0a8h,090h	; ae50
	defb 0a7h,093h	; ae52
	defb 0a7h,096h	; ae54
	defb 0a1h,091h	; ae56
	defb 0a3h,08eh	; ae58
	defb 0a7h,08ch	; ae5a
	defb 000h,000h	; ae5c
	defb 0a3h,08eh	; ae5e
	defb 0a7h,093h	; ae60
	defb 000h,000h	; ae62
	defb 0abh,0adh	; ae64
	defb 0a9h,0b6h	; ae66
	defb 0a3h,0bbh	; ae68
	defb 0a6h,0b2h	; ae6a
	defb 0abh,0adh	; ae6c
	defb 001h,000h	; ae6e

; ----------------------------------------------------------------------
; DATOS n_montes: Paisaje 0: ocho filas de casillas
;   0xae70..0xaf70  (256 bytes)
DATA_n_montes:
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,029h,02ah,0a0h,02bh,02ch,02dh,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h	; ae70  .............)*.+,-.............
	defb 010h,029h,02ah,0a2h,02ch,02dh,010h,010h,010h,010h,010h,010h,028h,0a1h,02bh,02bh,0a0h,02bh,0a1h,02eh,010h,010h,010h,010h,010h,010h,029h,02ah,0a1h,02ch,02dh,010h	; ae90  .)*.,-......(.++.+........)*.,-.
	defb 028h,02bh,02bh,02bh,02bh,02bh,02eh,010h,010h,010h,010h,028h,02bh,0a1h,02bh,02bh,02bh,02bh,02bh,02bh,02eh,010h,010h,010h,010h,028h,02bh,02bh,02bh,02bh,0a1h,02eh	; aeb0  (+++++.....(+.++++++.....(++++..
	defb 02bh,02bh,02bh,02bh,02bh,02bh,02bh,024h,025h,026h,027h,02bh,02bh,02bh,02bh,02bh,02bh,0a2h,02bh,02bh,0a1h,024h,025h,026h,027h,02bh,0a0h,02bh,02bh,02bh,02bh,02bh	; aed0  +++++++$%&'++++++.++.$%&'+.+++++
	defb 02bh,0a2h,02bh,02bh,0a1h,02bh,0a0h,02bh,02bh,0a1h,02bh,02bh,02bh,0a1h,02bh,02bh,0a1h,02bh,0a2h,02bh,02bh,0a1h,02bh,02bh,02bh,0a1h,02bh,0a0h,02bh,02bh,02bh,02bh	; aef0  +.++.+.++.+++.++.+.++.+++.+.++++
	defb 02bh,02bh,0a2h,02bh,0a0h,02bh,02bh,02bh,02bh,0a0h,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,0a1h,02bh,0a2h,02bh,02bh	; af10  ++.+.++++.+++++++++++++++++.+.++
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; af30  ................................
	defb 02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh,02bh	; af50  ++++++++++++++++++++++++++++++++

; ----------------------------------------------------------------------
; DATOS c_casillas: Los colores de las casillas 1 a 15, comprimidos: cuantos y
;   cual. Los cinco ultimos bytes son otros 96 que no llegan a la pantalla
;   0xaf70..0xaf9e  (46 bytes)
DATA_c_casillas:
	defb 008h,011h	; af70
	defb 004h,0ddh	; af72
	defb 004h,011h	; af74
	defb 008h,0ffh	; af76
	defb 006h,0e1h	; af78
	defb 002h,0ebh	; af7a
	defb 003h,0b1h	; af7c
	defb 003h,041h	; af7e
	defb 002h,0a1h	; af80
	defb 006h,0ech	; af82
	defb 002h,0e6h	; af84
	defb 003h,06ch	; af86
	defb 003h,04ch	; af88
	defb 002h,0ach	; af8a
	defb 010h,0e1h	; af8c
	defb 010h,0ech	; af8e
	defb 010h,0edh	; af90
	defb 005h,0bch	; af92
	defb 003h,07ch	; af94
	defb 008h,015h	; af96
	defb 000h,058h	; af98
	defb 0c1h,008h	; af9a
	defb 0ddh,000h	; af9c

; ----------------------------------------------------------------------
; DATOS d_casillas: Las casillas 4 a 15: una persona dos veces, sus brazos
;   tres veces, una flor y el cuervo de las vidas
;   0xaf9e..0xaffe  (96 bytes)
DATA_d_casillas:
	defb 018h,03ch,05ah,07eh,03ch,018h,018h,000h	; af9e  .<Z~<...
	defb 0ffh,0e7h,07eh,07eh,07eh,066h,066h,0e7h	; afa6  ..~~~ff.
	defb 018h,03ch,05ah,07eh,03ch,018h,018h,000h	; afae  .<Z~<...
	defb 0ffh,0e7h,07eh,07eh,07eh,066h,066h,0e7h	; afb6  ..~~~ff.
	defb 000h,000h,000h,00ch,00eh,003h,001h,001h	; afbe  ........
	defb 000h,000h,000h,030h,070h,0c0h,080h,080h	; afc6  ...0p...
	defb 000h,000h,000h,00ch,00eh,003h,001h,001h	; afce  ........
	defb 000h,000h,000h,030h,070h,0c0h,080h,080h	; afd6  ...0p...
	defb 000h,000h,000h,00ch,00eh,003h,001h,001h	; afde  ........
	defb 000h,000h,000h,030h,070h,070h,080h,080h	; afe6  ...0pp..
	defb 010h,038h,06ch,038h,010h,092h,054h,038h	; afee  .8l8..T8
	defb 010h,038h,038h,07ch,0feh,0bah,010h,038h	; aff6  .88|...8

; ----------------------------------------------------------------------
; DATOS t_paisajes: Los cuatro paisajes: dibujos, sus dos tablas de color,
;   cuantas casillas, donde y cuales
;   0xaffe..0xb02e  (48 bytes)
DATA_t_paisajes:
	defw 0b02eh,0b09eh,0b0a3h,00100h,03e00h,0ae70h	; affe
	defw 0b0aah,0b16ah,0b17bh,00180h,03d80h,0b18ch	; b00a
	defw 0b49eh,0b576h,0b595h,000c0h,03e40h,0b5c4h	; b016
	defw 0b30ch,0b38ch,0b397h,00100h,03e00h,0b39eh	; b022

; ----------------------------------------------------------------------
; DATOS d_montes: Paisaje 0, montes: 14 casillas
;   0xb02e..0xb09e  (112 bytes)
DATA_d_montes:
	defb 080h,0c0h,0e0h,0f0h,0f8h,0fch,0ffh,0ffh	; b02e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,0f0h	; b036  ........
	defb 000h,000h,000h,000h,000h,000h,000h,00fh	; b03e  ........
	defb 001h,003h,007h,00fh,01fh,03fh,0ffh,0ffh	; b046  .....?..
	defb 001h,003h,007h,00fh,01fh,03fh,07fh,0ffh	; b04e  .....?..
	defb 000h,000h,001h,007h,00fh,03fh,07fh,0ffh	; b056  .....?..
	defb 003h,03fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b05e  .?......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b066  ........
	defb 0c0h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b06e  ........
	defb 000h,000h,080h,0e0h,0f0h,0fch,0feh,0ffh	; b076  ........
	defb 080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; b07e  ........
	defb 000h,000h,010h,092h,092h,092h,0d4h,038h	; b086  .......8
	defb 000h,000h,010h,092h,092h,092h,0d4h,038h	; b08e  .......8
	defb 000h,000h,010h,092h,092h,092h,0d4h,038h	; b096  .......8

; ----------------------------------------------------------------------
; DATOS c_montes: Sus colores
;   0xb09e..0xb0a3  (5 bytes)
DATA_c_montes:
	defb 058h,0c0h,008h,0ddh,000h	; b09e

; ----------------------------------------------------------------------
; DATOS c_montes_2
;   0xb0a3..0xb0aa  (7 bytes)
DATA_c_montes_2:
	defb 008h,08ch,008h,0ach,008h,03ch,000h	; b0a3

; ----------------------------------------------------------------------
; DATOS d_puerto: Paisaje 1, un puerto: 24 casillas
;   0xb0aa..0xb16a  (192 bytes)
DATA_d_puerto:
	defb 0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; b0aa  ........
	defb 01fh,03fh,07fh,0ffh,0f8h,0f8h,0f8h,0f8h	; b0b2  .?......
	defb 003h,003h,007h,007h,007h,007h,007h,007h	; b0ba  ........
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; b0c2  ........
	defb 03fh,07fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh	; b0ca  ?.......
	defb 00fh,00fh,00fh,01fh,01fh,01fh,03fh,03fh	; b0d2  ......??
	defb 001h,001h,003h,003h,003h,007h,007h,007h	; b0da  ........
	defb 011h,01fh,011h,01fh,011h,01fh,011h,01fh	; b0e2  ........
	defb 0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; b0ea  ........
	defb 01ch,01eh,01fh,01fh,0ffh,0ffh,01fh,01fh	; b0f2  ........
	defb 038h,078h,0f8h,0f8h,0ffh,0ffh,0f8h,0f8h	; b0fa  8x......
	defb 001h,003h,007h,00fh,01fh,01fh,01eh,01ch	; b102  ........
	defb 080h,0c0h,0e0h,0f0h,0f8h,0f8h,078h,038h	; b10a  ......x8
	defb 0c2h,0c6h,0c4h,0cch,0c8h,0d8h,0d0h,0f0h	; b112  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b11a  ........
	defb 0ffh,0ffh,0ffh,0ffh,08ch,08ch,08ch,08ch	; b122  ........
	defb 08ch,08ch,08ch,08ch,08ch,0ffh,0ffh,0ffh	; b12a  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b132  ........
	defb 0ffh,0ffh,0ffh,0f0h,0f0h,0f0h,080h,080h	; b13a  ........
	defb 0ffh,0fch,0fch,0fch,0e0h,0e0h,080h,080h	; b142  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0fch	; b14a  ........
	defb 0fch,0fch,0fch,0f8h,0f8h,0f8h,0f8h,0f8h	; b152  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b15a  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b162  ........

; ----------------------------------------------------------------------
; DATOS c_puerto
;   0xb16a..0xb17b  (17 bytes)
DATA_c_puerto:
	defb 010h,080h,028h,0e0h,010h,0f0h,004h,070h,004h,0f0h,004h,070h,004h,0f0h,008h,0ddh	; b16a  ..(....p...p....
	defb 000h	; b17a

; ----------------------------------------------------------------------
; DATOS c_puerto_2
;   0xb17b..0xb18c  (17 bytes)
DATA_c_puerto_2:
	defb 006h,0f0h,002h,070h,006h,0f0h,002h,070h,010h,0a0h,018h,0f7h,028h,0c0h,008h,0eeh	; b17b  ...p...p....(...
	defb 000h	; b18b

; ----------------------------------------------------------------------
; DATOS n_puerto: Doce filas
;   0xb18c..0xb30c  (384 bytes)
DATA_n_puerto:
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,0a0h,0a1h,010h,010h	; b18c  ................................
	defb 010h,010h,010h,010h,010h,010h,0a3h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,02dh,02eh,010h,010h	; b1ac  ............................-...
	defb 010h,010h,010h,010h,010h,010h,0a3h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,02bh,02ch,010h,010h	; b1cc  ............................+,..
	defb 010h,010h,010h,010h,010h,010h,0a2h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,02bh,02ch,010h,010h	; b1ec  ............................+,..
	defb 010h,0a6h,0a4h,0a4h,010h,010h,0a3h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,02bh,02ch,010h,010h	; b20c  ............................+,..
	defb 010h,0a6h,0a5h,0a5h,010h,010h,0a3h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,02bh,02ch,010h,010h	; b22c  ............................+,..
	defb 0a6h,0a6h,0a6h,0a6h,010h,010h,0a3h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,02ah,0ach,0ach,0ach,0ach	; b24c  ...........................*....
	defb 0abh,0abh,0abh,0abh,0abh,0abh,0abh,0a7h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,029h,0ach,0ach,0ach,0ach	; b26c  ...........................)....
	defb 0abh,0abh,0abh,0abh,0abh,0abh,0a8h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,028h,0ach,0ach,0ach,0ach	; b28c  ...........................(....
	defb 0abh,0abh,0abh,0abh,0abh,0a9h,010h,025h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,025h,010h,010h,027h,0ach,0ach,0ach,0ach,0ach	; b2ac  .......%...............%..'.....
	defb 0abh,0abh,0abh,0abh,0abh,0aah,010h,024h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,024h,010h,010h,026h,0ach,0ach,0ach,0ach,0ach	; b2cc  .......$...............$..&.....
	defb 0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach	; b2ec  ................................

; ----------------------------------------------------------------------
; DATOS d_capital: Paisaje 3, la gran ciudad: 16 casillas
;   0xb30c..0xb38c  (128 bytes)
DATA_d_capital:
	defb 0ffh,0ffh,013h,013h,013h,0ffh,0ffh,0ffh	; b30c  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b314  ........
	defb 0ffh,0ffh,0ffh,0f8h,0f8h,0f8h,0ffh,0ffh	; b31c  ........
	defb 0ffh,0ffh,0ffh,01fh,01fh,01fh,0ffh,0ffh	; b324  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b32c  ........
	defb 000h,000h,000h,000h,000h,001h,001h,007h	; b334  ........
	defb 000h,000h,000h,000h,000h,080h,080h,0e0h	; b33c  ........
	defb 00fh,00fh,01fh,01fh,03fh,03fh,07fh,07fh	; b344  ....??..
	defb 0f0h,0f0h,0f8h,0f8h,0fch,0fch,0feh,0feh	; b34c  ........
	defb 018h,018h,018h,018h,018h,018h,018h,018h	; b354  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b35c  ........
	defb 00fh,00fh,01fh,01fh,03fh,03fh,07fh,07fh	; b364  ....??..
	defb 0f0h,0f0h,0f8h,0f8h,0fch,0fch,0feh,0feh	; b36c  ........
	defb 000h,000h,001h,001h,003h,003h,007h,007h	; b374  ........
	defb 000h,000h,080h,080h,0c0h,0c0h,0e0h,0e0h	; b37c  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b384  ........

; ----------------------------------------------------------------------
; DATOS c_capital
;   0xb38c..0xb397  (11 bytes)
DATA_c_capital:
	defb 010h,067h,018h,0e7h,020h,0e0h,010h,0a0h,008h,0ddh,000h	; b38c  .g.. ......

; ----------------------------------------------------------------------
; DATOS c_capital_2
;   0xb397..0xb39e  (7 bytes)
DATA_c_capital_2:
	defb 008h,0a0h,018h,0a0h,008h,0e0h,000h	; b397

; ----------------------------------------------------------------------
; DATOS n_capital_grande: Ocho filas
;   0xb39e..0xb49e  (256 bytes)
DATA_n_capital_grande:
	defb 010h,010h,010h,010h,010h,029h,02ah,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,02dh,010h,010h,010h,010h	; b39e  .....)*....................-....
	defb 010h,010h,010h,010h,010h,02bh,02ch,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,02dh,010h,010h,010h,010h	; b3be  .....+,....................-....
	defb 010h,010h,010h,010h,010h,026h,027h,010h,010h,024h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,026h,027h,010h,010h,02eh,010h,010h,010h,010h	; b3de  .....&'..$.............&'.......
	defb 010h,010h,026h,027h,010h,026h,027h,026h,010h,024h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,024h,010h,026h,027h,010h,010h,02eh,010h,010h,026h,027h	; b3fe  ..&'.&'&.$...........$.&'.....&'
	defb 024h,024h,026h,027h,028h,026h,027h,026h,010h,024h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,024h,010h,026h,027h,010h,0a0h,02eh,0a1h,010h,026h,027h	; b41e  $$&'(&'&.$...........$.&'.....&'
	defb 024h,024h,026h,027h,028h,026h,027h,026h,026h,027h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,024h,025h,026h,027h,0a2h,02eh,02eh,02eh,0a3h,026h,027h	; b43e  $$&'(&'&&'...........$%&'.....&'
	defb 024h,024h,026h,027h,028h,028h,028h,026h,026h,027h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,024h,025h,026h,027h,0a0h,02eh,02eh,02eh,0a1h,026h,027h	; b45e  $$&'(((&&'...........$%&'.....&'
	defb 0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h	; b47e  ................................

; ----------------------------------------------------------------------
; DATOS d_ciudad: Paisaje 2, una ciudad: 27 casillas
;   0xb49e..0xb576  (216 bytes)
DATA_d_ciudad:
	defb 000h,001h,003h,007h,00fh,01fh,01fh,007h	; b49e  ........
	defb 0e0h,0f0h,0f8h,03ch,03eh,0ffh,0ffh,0fch	; b4a6  ...<>...
	defb 007h,007h,007h,007h,007h,007h,007h,00fh	; b4ae  ........
	defb 0fch,0fch,0fch,01ch,01ch,01ch,01ch,01fh	; b4b6  ........
	defb 000h,001h,003h,007h,00fh,01fh,03fh,07fh	; b4be  ......?.
	defb 080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; b4c6  ........
	defb 00fh,00ch,00ch,00fh,00fh,00fh,00fh,0ffh	; b4ce  ........
	defb 0f8h,018h,018h,0f8h,0f8h,0f8h,0f8h,0ffh	; b4d6  ........
	defb 0ffh,0ffh,0e7h,0c3h,0c3h,0e7h,0ffh,0ffh	; b4de  ........
	defb 0ffh,0ffh,099h,099h,0ffh,0ffh,0ffh,0c3h	; b4e6  ........
	defb 0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h	; b4ee  ........
	defb 0ffh,0ffh,099h,099h,0ffh,0ffh,0ffh,0ffh	; b4f6  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; b4fe  ........
	defb 000h,000h,000h,000h,007h,00fh,01fh,01fh	; b506  ........
	defb 000h,000h,000h,000h,0fch,0feh,0ffh,0ffh	; b50e  ........
	defb 00fh,00fh,009h,009h,009h,009h,009h,0ffh	; b516  ........
	defb 0feh,01eh,01eh,01eh,0feh,0feh,0feh,0ffh	; b51e  ........
	defb 0c3h,0c3h,0ffh,0ffh,0c3h,0c3h,0ffh,0ffh	; b526  ........
	defb 000h,000h,000h,000h,000h,000h,001h,003h	; b52e  ........
	defb 000h,000h,000h,000h,000h,000h,0e0h,0f0h	; b536  ........
	defb 007h,00fh,0ffh,0ffh,0fbh,0f1h,00eh,004h	; b53e  ........
	defb 038h,03ch,0feh,0ffh,0f7h,0e3h,01ch,008h	; b546  8<......
	defb 000h,000h,000h,000h,000h,000h,003h,006h	; b54e  ........
	defb 000h,000h,000h,000h,000h,000h,0f0h,098h	; b556  ........
	defb 007h,00fh,0ffh,0ffh,0fbh,0f1h,0e0h,004h	; b55e  ........
	defb 09ch,09ch,0ffh,0ffh,0f7h,0e3h,01ch,008h	; b566  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b56e  ........

; ----------------------------------------------------------------------
; DATOS c_ciudad
;   0xb576..0xb595  (31 bytes)
DATA_c_ciudad:
	defb 007h,060h,001h,0f0h,007h,060h,001h,0f0h,007h,0f0h,001h,0c0h,007h,0f0h,001h,0cch	; b576  .`...`..........
	defb 010h,0d0h,010h,070h,00fh,0f7h,001h,0efh,007h,0efh,001h,0cch,008h,0ddh,000h	; b586  ...p...........

; ----------------------------------------------------------------------
; DATOS c_ciudad_2
;   0xb595..0xb5c4  (47 bytes)
DATA_c_ciudad_2:
	defb 008h,0f7h,008h,0ech,010h,020h,007h,0f0h,001h,0cch,007h,0f0h,001h,0cch,008h,0fch	; b595  ..... ..........
	defb 010h,08ch,004h,08ch,002h,081h,002h,01ch,004h,08ch,002h,081h,002h,01ch,010h,0fch	; b5a5  ................
	defb 004h,0fch,002h,0f1h,002h,01ch,004h,0fch,002h,0f1h,002h,01ch,008h,0cch,000h	; b5b5  ...............

; ----------------------------------------------------------------------
; DATOS n_ciudad: Seis filas
;   0xb5c4..0xb684  (192 bytes)
DATA_n_ciudad:
	defb 010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,02ch,010h,010h,010h,010h,010h,010h,010h,010h	; b5c4  .......................,........
	defb 010h,024h,025h,010h,028h,029h,010h,024h,025h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,0a0h,02dh,0a0h,0a0h,010h,0a2h,0a3h,010h,010h,010h	; b5e4  .$%.().$%..............-........
	defb 010h,026h,027h,010h,02ah,02bh,010h,026h,027h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,010h,0a1h,0a1h,02eh,0a1h,0a1h,0a1h,0a4h,0a5h,010h,010h,010h	; b604  .&'.*+.&'.......................
	defb 0afh,0a7h,0a8h,0afh,0afh,0afh,0afh,0abh,0ach,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0a6h,0afh,0abh,0ach,0afh,0afh,0afh,0afh,0afh	; b624  ................................
	defb 0afh,0a9h,0aah,0afh,0afh,0afh,0afh,0adh,0aeh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0a6h,0afh,0adh,0aeh,0afh,0afh,0afh,0afh,0afh	; b644  ................................
	defb 0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh	; b664  ................................

; ----------------------------------------------------------------------
; DATOS d_titulo: Las 55 casillas del titulo
;   0xb684..0xb83c  (440 bytes)
DATA_d_titulo:
	defb 01ch,03eh,07fh,07fh,07fh,07fh,07fh,07fh	; b684  .>......
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; b68c  ........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,03eh,01ch	; b694  ......>.
	defb 000h,000h,000h,000h,001h,001h,003h,003h	; b69c  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b6a4  ........
	defb 003h,003h,001h,001h,000h,000h,000h,000h	; b6ac  ........
	defb 038h,07ch,0feh,0feh,0feh,0fch,0fch,0f8h	; b6b4  8|......
	defb 0f8h,0f0h,0f0h,020h,0e0h,0f0h,0f0h,0f8h	; b6bc  ... ....
	defb 0f8h,0fch,0fch,0feh,0feh,0feh,07ch,038h	; b6c4  ......|8
	defb 001h,007h,00fh,01fh,03fh,03fh,07fh,07fh	; b6cc  ....??..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h	; b6d4  ........
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b6dc  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b6e4  ........
	defb 080h,0e0h,0f0h,0f8h,0fch,0fch,0feh,0feh	; b6ec  ........
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; b6f4  ........
	defb 0feh,0feh,0feh,0feh,0feh,0feh,07ch,038h	; b6fc  ......|8
	defb 01fh,03fh,07fh,07fh,07fh,07fh,07fh,07fh	; b704  .?......
	defb 0f0h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh	; b70c  ........
	defb 0feh,0feh,0feh,0feh,0fch,0fch,0f8h,0f0h	; b714  ........
	defb 000h,000h,000h,01fh,03fh,07fh,07fh,03fh	; b71c  ....?..?
	defb 01fh,000h,000h,000h,019h,03dh,03fh,03fh	; b724  .....=??
	defb 01fh,00fh,01fh,03fh,07fh,07eh,07ch,038h	; b72c  ...?.~|8
	defb 03ch,07eh,07eh,0ffh,0ffh,0ffh,0ffh,0ffh	; b734  <~~.....
	defb 0ffh,0f8h,0f8h,0f8h,0f1h,0f1h,0f1h,0e3h	; b73c  ........
	defb 0e3h,0c3h,0e3h,0f3h,0f3h,0f3h,061h,000h	; b744  ......a.
	defb 000h,000h,000h,0f8h,0fch,0feh,0feh,0feh	; b74c  ........
	defb 0feh,07ch,0f8h,0f8h,0f0h,0f0h,0f0h,0e0h	; b754  .|......
	defb 0e0h,0e0h,0e0h,0fch,0feh,0feh,0feh,0fch	; b75c  ........
	defb 03fh,07fh,07fh,03fh,00eh,00eh,00eh,00eh	; b764  ?..?....
	defb 00eh,00eh,03fh,07fh,07fh,03fh,00eh,00eh	; b76c  ..?..?..
	defb 00eh,00eh,00eh,00eh,03fh,07fh,07fh,03fh	; b774  ....?..?
	defb 083h,0c7h,0cfh,08fh,01fh,01eh,03ch,038h	; b77c  ......<8
	defb 030h,030h,0a7h,0efh,0cfh,087h,000h,007h	; b784  00......
	defb 00fh,00fh,007h,000h,087h,0cfh,0cfh,087h	; b78c  ........
	defb 0e0h,0f0h,0f8h,0f8h,0fch,03ch,01eh,00eh	; b794  .....<..
	defb 006h,006h,0f2h,0f8h,0f8h,0f0h,000h,0f0h	; b79c  ........
	defb 0f8h,0f8h,0f0h,000h,0f0h,0f8h,0f8h,0f0h	; b7a4  ........
	defb 03eh,07fh,03eh,000h,03eh,07fh,07fh,03fh	; b7ac  >.>.>..?
	defb 00fh,00fh,00fh,00fh,01fh,03eh,07ch,078h	; b7b4  .....>|x
	defb 078h,078h,078h,07ch,07fh,07fh,03fh,01fh	; b7bc  xxx|..?.
	defb 03ch,03ch,000h,03fh,07fh,03fh,003h,003h	; b7c4  <<.?.?..
	defb 01fh,03fh,078h,07fh,07fh,070h,07fh,07fh	; b7cc  .?x..p..
	defb 078h,03fh,01fh,000h,0ffh,0ffh,0ffh,0ffh	; b7d4  x?......
	defb 03ch,03ch,000h,0fch,0feh,0fch,0c0h,0c0h	; b7dc  <<......
	defb 0f8h,0fch,01eh,0feh,0feh,00eh,0feh,0feh	; b7e4  ........
	defb 01eh,0fch,0f8h,000h,0fch,0feh,0feh,0fch	; b7ec  ........
	defb 000h,000h,000h,000h,000h,007h,01fh,03fh	; b7f4  .......?
	defb 03fh,07ch,078h,078h,078h,078h,07ch,03fh	; b7fc  ?|xxxx|?
	defb 03fh,01fh,007h,000h,000h,000h,000h,000h	; b804  ?.......
	defb 018h,03ch,03ch,03ch,03ch,0ffh,0ffh,0ffh	; b80c  .<<<<...
	defb 0ffh,03ch,03ch,03ch,03ch,03ch,03ch,0ffh	; b814  .<<<<<<.
	defb 0ffh,0ffh,0ffh,03ch,03ch,03ch,03ch,018h	; b81c  ...<<<<.
	defb 000h,000h,000h,000h,000h,0e0h,0f8h,0fch	; b824  ........
	defb 0fch,03eh,01eh,01eh,01eh,01eh,03eh,0fch	; b82c  .>....>.
	defb 0fch,0f8h,0e0h,000h,000h,000h,000h,000h	; b834  ........

; ----------------------------------------------------------------------
; DATOS d_letras_propias: La flecha, el (C) y el punto
;   0xb83c..0xb854  (24 bytes)
DATA_d_letras_propias:
	defb 000h,0c0h,0e0h,0f8h,0fch,0f8h,0e0h,0c0h	; b83c  ........
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; b844  <B....B<
	defb 000h,000h,000h,000h,000h,000h,018h,018h	; b84c  ........

; ----------------------------------------------------------------------
; DATOS c_titulo: Los colores del titulo
;   0xb854..0xb85f  (11 bytes)
DATA_c_titulo:
	defb 068h,0b4h,078h,0b4h,0e0h,094h,048h,0f4h,008h,0f4h,000h	; b854  h.x...H....

; ----------------------------------------------------------------------
; DATOS d_alma: Karamaru con aureola: tres sprites
;   0xb85f..0xb8bf  (96 bytes)
DATA_d_alma:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,00eh,018h,010h,018h,00eh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,070h,018h,008h,018h,070h,0c0h,000h	; b85f  .........................p...p..
	defb 003h,005h,009h,009h,00ah,0f0h,078h,03ch,03eh,03fh,00fh,00fh,00fh,000h,000h,000h,0c0h,0a0h,090h,090h,050h,00fh,01eh,03ch,07ch,0fch,0f0h,0f0h,0f0h,000h,000h,000h	; b87f  ......x<>?..........P..<|.......
	defb 000h,000h,000h,000h,001h,00fh,007h,003h,001h,000h,000h,000h,000h,002h,002h,006h,000h,000h,000h,000h,080h,0f0h,0e0h,0c0h,080h,000h,000h,000h,000h,040h,040h,060h	; b89f  .............................@@`

; ----------------------------------------------------------------------
; DATOS d_cifras: Las diez cifras, de 16 x 16
;   0xb8bf..0xb9ff  (320 bytes)
DATA_d_cifras:
	defb 000h,01fh,01fh,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,01fh,01fh,000h,000h,0f8h,0f8h,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,0f8h,0f8h,000h	; b8bf  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,000h	; b8df  ................................
	defb 000h,01fh,01fh,000h,000h,000h,000h,01fh,01fh,018h,018h,018h,018h,01fh,01fh,000h,000h,0f8h,0f8h,018h,018h,018h,018h,0f8h,0f8h,000h,000h,000h,000h,0f8h,0f8h,000h	; b8ff  ................................
	defb 000h,01fh,01fh,000h,000h,000h,000h,01fh,01fh,000h,000h,000h,000h,01fh,01fh,000h,000h,0f8h,0f8h,018h,018h,018h,018h,0f8h,0f8h,018h,018h,018h,018h,0f8h,0f8h,000h	; b91f  ................................
	defb 000h,018h,018h,018h,018h,018h,018h,01fh,01fh,000h,000h,000h,000h,000h,000h,000h,000h,018h,018h,018h,018h,018h,018h,0f8h,0f8h,018h,018h,018h,018h,018h,018h,000h	; b93f  ................................
	defb 000h,01fh,01fh,018h,018h,018h,018h,01fh,01fh,000h,000h,000h,000h,01fh,01fh,000h,000h,0f8h,0f8h,000h,000h,000h,000h,0f8h,0f8h,018h,018h,018h,018h,0f8h,0f8h,000h	; b95f  ................................
	defb 000h,01fh,01fh,018h,018h,018h,018h,01fh,01fh,018h,018h,018h,018h,01fh,01fh,000h,000h,0f8h,0f8h,000h,000h,000h,000h,0f8h,0f8h,018h,018h,018h,018h,0f8h,0f8h,000h	; b97f  ................................
	defb 000h,01fh,01fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0f8h,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,018h,000h	; b99f  ................................
	defb 000h,01fh,01fh,018h,018h,018h,018h,01fh,01fh,018h,018h,018h,018h,01fh,01fh,000h,000h,0f8h,0f8h,018h,018h,018h,018h,0f8h,0f8h,018h,018h,018h,018h,0f8h,0f8h,000h	; b9bf  ................................
	defb 000h,01fh,01fh,018h,018h,018h,018h,01fh,01fh,000h,000h,000h,000h,01fh,01fh,000h,000h,0f8h,0f8h,018h,018h,018h,018h,0f8h,0f8h,018h,018h,018h,018h,0f8h,0f8h,000h	; b9df  ................................

; ======================================================================
; CODIGO 0xb9ff..0xba52  (83 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA MUSICA =====
; ----------------------------------------------------------------------
musica_cuadro:		; Cada interrupcion
	ld hl,0e00ah		;b9ff   ; cada cuantos cuadros toca la musica
	dec (hl)			;ba02   ; toca?
	call z,musica_voces		;ba03
	ret			;ba06
musica_voces:
	ld b,002h		;ba07   ; de la 2 a la 0
sonido_voz:
	call voz_en_hl		;ba09   ; IX = la voz
	push hl			;ba0c
	pop ix		;ba0d   ; IX = la voz
	ld a,(ix+00ch)		;ba0f   ; lo que le queda a la nota
	or a			;ba12
	jr z,voz_lee		;ba13   ; ninguna: a leer
	dec (ix+00ch)		;ba15
	jr nz,sonido_corta		;ba18   ; aun dura
	call pon_silencio		;ba1a   ; se ha acabado: calla
voz_lee:
	ld c,(ix+003h)		;ba1d   ; la octava, a C
	call orden		;ba20   ; una orden
	jr c,sonido_corta		;ba23   ; una nota, o el final
	or a			;ba25
	jr z,voz_lee		;ba26   ; otra orden
sonido_corta:
	ld a,(ix+00ch)		;ba28
	or a			;ba2b
	jr z,sonido_otra		;ba2c
	dec (ix+00dh)		;ba2e   ; lo que le queda sonando
	call z,pon_silencio		;ba31   ; el resto, en silencio
sonido_otra:
	dec b			;ba34
	jp p,sonido_voz		;ba35   ; menos de cero: ya estan las tres
	ld a,001h		;ba38
	ld (0e00ah),a		;ba3a   ; hasta el cuadro que viene
	ret			;ba3d
orden:		; Lee un byte y salta segun los bits 4 a 6
	push bc			;ba3e
	call lee_byte		;ba3f   ; el byte
	jr c,L_BA50		;ba42   ; no hay mas
	ld c,a			;ba44
	rrca			;ba45   ; los bits 4 a 6, por dos
	rrca			;ba46
	rrca			;ba47
	and 00eh		;ba48
	ld hl,0ba52h		;ba4a
	call orden_salta		;ba4d   ; a la rutina
L_BA50:
	pop bc			;ba50
	ret			;ba51

; ----------------------------------------------------------------------
; DATOS t_musica: Las rutinas de las ocho ordenes
;   0xba52..0xba62  (16 bytes)
DATA_t_musica:
	defw 0ba71h,0ba84h,0baf1h,0baf9h,0bb04h,0bb04h,0bb0ch,0bb14h	; ba52

; ======================================================================
; CODIGO 0xba62..0xbba1  (319 bytes)
; ======================================================================


orden_salta:		; Con el bit 7 siempre es una nota
	bit 7,c		;ba62   ; lleva la duracion en los bits 4 a 6?
	jr nz,orden_nota		;ba64
salta_tabla:		; A la direccion que hay en HL + A
	push de			;ba66
	ld e,a			;ba67
	ld d,000h		;ba68
	add hl,de			;ba6a   ; la entrada
	pop de			;ba6b
	ld a,(hl)			;ba6c
	inc hl			;ba6d
	ld h,(hl)			;ba6e
	ld l,a			;ba6f   ; en HL
	jp (hl)			;ba70   ; a la orden, que vuelve sola
orden_nota:		; 0n: la nota n, de 1 a 12; el 0 es un silencio. Con el bit 7, la duracion va detras
	ld a,c			;ba71   ; la nota
	and 00fh		;ba72
	jr z,nota_calla		;ba74   ; un silencio
	dec a			;ba76   ; desde cero
	push bc			;ba77
	ld c,(ix+007h)		;ba78   ; la octava
	call pon_tono		;ba7b   ; el tono, al PSG
	pop bc			;ba7e
	ld a,(ix+006h)		;ba7f   ; y el volumen
	jr nota_pone		;ba82   ; a sonar
orden_envolvente:		; 1n y dos bytes: la forma n y su periodo
	ld a,c			;ba84
	ld (ix+00bh),a		;ba85   ; la forma
	call lee_byte		;ba88   ; el periodo, la parte alta
	ld (ix+009h),a		;ba8b
	call lee_byte		;ba8e   ; y la baja
	ld (ix+00ah),a		;ba91
	ld (ix+006h),010h		;ba94   ; 16: el volumen lo lleva la envolvente
	xor a			;ba98   ; cero: que siga leyendo
	ret			;ba99
nota_calla:
	xor a			;ba9a   ; sin volumen
nota_pone:
	ld d,c			;ba9b
	push de			;ba9c
	call pon_volumen		;ba9d   ; al PSG
	pop de			;baa0
	bit 7,d		;baa1   ; lleva su duracion?
	ld a,(ix+008h)		;baa3   ; la de siempre
	call nz,lee_duracion		;baa6   ; la suya
	ld (ix+00ch),a		;baa9   ; lo que dura
	ld l,a			;baac
	ld h,000h		;baad
	ld d,h			;baaf
	ld e,l			;bab0
	ld a,(ix+005h)		;bab1   ; los octavos
	or a			;bab4
	jr nz,nota_octavos		;bab5
	ld l,a			;bab7   ; cero: apenas suena
nota_entre_8:
	ld b,003h		;bab8   ; y entre ocho
nota_entre_8_bit:
	srl h		;baba   ; entre dos
	rr l		;babc
	djnz nota_entre_8_bit		;babe   ; tres veces
	inc l			;bac0
	ld (ix+00dh),l		;bac1   ; lo que suena
	ld a,(ix+00bh)		;bac4
	or a			;bac7
	jr z,nota_suena		;bac8   ; sin envolvente
	ld a,(ix+00bh)		;baca
	and 00fh		;bacd   ; la forma
	ld e,a			;bacf
	ld a,00dh		;bad0   ; R#13
	call 00093h		;bad2   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(ix+009h)		;bad5
	and 00fh		;bad8   ; la parte alta
	ld e,a			;bada
	ld a,00ch		;badb   ; R#12
	call 00093h		;badd   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,(ix+00ah)		;bae0
	ld a,00bh		;bae3   ; R#11
	call 00093h		;bae5   ; BIOS WRTPSG - Writes data to PSG-register | puesto
nota_suena:
	xor a			;bae8
	dec a			;bae9   ; FF: hasta el cuadro que viene
	ret			;baea
nota_octavos:
	dec a			;baeb
	jr z,nota_entre_8		;baec
	add hl,de			;baee   ; tantas veces la duracion
	jr nota_octavos		;baef
orden_octava:		; 2n
	ld a,c			;baf1
	and 007h		;baf2   ; de 0 a 7
	ld (ix+007h),a		;baf4   ; apuntada
	xor a			;baf7
	ret			;baf8
orden_volumen:		; 3n
	ld a,c			;baf9
	and 00fh		;bafa   ; de 0 a 15
	ld (ix+006h),a		;bafc   ; apuntado
	xor a			;baff
	ld (ix+00bh),a		;bb00   ; sin envolvente
	ret			;bb03
orden_octavos:		; 5n
	ld a,c			;bb04
	and 00fh		;bb05
	ld (ix+005h),a		;bb07   ; apuntados
	xor a			;bb0a
	ret			;bb0b
orden_duracion:		; 6n y un byte: la duracion de siempre
	call lee_byte		;bb0c   ; el byte de detras
	ld (ix+008h),a		;bb0f   ; apuntada
	xor a			;bb12
	ret			;bb13
orden_repite:		; 70: desde el principio
	ld (ix+003h),000h		;bb14
	xor a			;bb18
	ret			;bb19
pon_tono:		; La nota A de la octava C, en la voz B
	push bc			;bb1a
	push af			;bb1b
	ld hl,0bba1h		;bb1c   ; los tonos
	sla c		;bb1f
	ld a,c			;bb21   ; 18 bytes por octava
	rlca			;bb22
	rlca			;bb23
	rlca			;bb24
	add a,c			;bb25
	ld c,a			;bb26
	pop af			;bb27
	push af			;bb28
	and 0feh		;bb29   ; las notas van de dos en dos
	ld b,a			;bb2b
	rrca			;bb2c   ; tres bytes por pareja
	add a,b			;bb2d   ; la mitad mas
	add a,c			;bb2e
	ld c,a			;bb2f
	ld b,000h		;bb30
	add hl,bc			;bb32   ; donde esta la pareja
	pop af			;bb33
	rrca			;bb34   ; par o impar?
	jr c,tono_segunda		;bb35   ; la segunda
	ld e,(hl)			;bb37   ; la primera: ocho bits
	inc hl			;bb38
	ld a,(hl)			;bb39   ; y los cuatro altos del byte de en medio
	rlca			;bb3a
	rlca			;bb3b
	rlca			;bb3c
	rlca			;bb3d
	and 00fh		;bb3e
	ld d,a			;bb40
	jr tono_pone		;bb41
tono_segunda:
	inc hl			;bb43
	ld a,(hl)			;bb44
	and 00fh		;bb45   ; los cuatro bajos del de en medio
	ld d,a			;bb47
	inc hl			;bb48
	ld e,(hl)			;bb49   ; y el tercero
tono_pone:
	pop bc			;bb4a
	ld a,b			;bb4b
	add a,b			;bb4c   ; dos registros por voz
	push de			;bb4d
	push af			;bb4e
	call 00093h		;bb4f   ; BIOS WRTPSG - Writes data to PSG-register | el tono, los ocho bajos
	pop af			;bb52
	pop de			;bb53
	ld e,d			;bb54
	inc a			;bb55   ; el registro que sigue
	jp 00093h		;bb56   ; BIOS WRTPSG - Writes data to PSG-register | y los cuatro altos
pon_silencio:
	xor a			;bb59
pon_volumen:
	and 01fh		;bb5a
pon_volumen_tal_cual:
	ld e,a			;bb5c
	ld a,b			;bb5d
	add a,008h		;bb5e   ; R#8, 9 o 10
al_psg:
	call 00093h		;bb60   ; BIOS WRTPSG - Writes data to PSG-register
	xor a			;bb63   ; cero: que siga leyendo
	ret			;bb64
voz_en_hl:		; HL = 0xE00C + 14 x B
	ld a,b			;bb65
	add a,a			;bb66
	add a,a			;bb67
	add a,a			;bb68
	add a,a			;bb69
	sub b			;bb6a   ; quince
	sub b			;bb6b   ; 16 menos 2
	ld e,a			;bb6c
	ld d,000h		;bb6d
	ld hl,0e00ch		;bb6f   ; la voz 0
	add hl,de			;bb72
	ret			;bb73
lee_duracion:		; La de los bits 4 a 6; si son 0, en el byte siguiente
	ld a,c			;bb74
	and 070h		;bb75
	jr z,lee_byte		;bb77   ; viene detras
	rrca			;bb79   ; de 1 a 7
	rrca			;bb7a
	rrca			;bb7b
	rrca			;bb7c
	ld hl,097abh		;bb7d   ; uno antes de la tabla
	ld e,a			;bb80
	ld d,000h		;bb81
	add hl,de			;bb83
	ld a,(hl)			;bb84
	or a			;bb85
	ret			;bb86
lee_byte:		; El byte que toca de la melodia. Acarreo si no quedan
	push bc			;bb87
	push ix		;bb88
	pop hl			;bb8a
	ld e,(hl)			;bb8b   ; donde esta
	inc hl			;bb8c
	ld d,(hl)			;bb8d
	inc hl			;bb8e
	ld a,(hl)			;bb8f   ; cuanto mide
	inc hl			;bb90
	cp (hl)			;bb91   ; y por donde va
	scf			;bb92
	jr z,lee_byte_fin		;bb93   ; se ha acabado
	ld c,(hl)			;bb95   ; por donde va
	ld a,c			;bb96
	inc a			;bb97   ; uno mas
	ld (hl),a			;bb98   ; el siguiente
	ld b,000h		;bb99
	ex de,hl			;bb9b
	add hl,bc			;bb9c   ; ese
	ld a,(hl)			;bb9d   ; el byte
	or a			;bb9e
lee_byte_fin:
	pop bc			;bb9f
	ret			;bba0

; ----------------------------------------------------------------------
; DATOS t_tonos: Los tonos: ocho octavas de doce notas de 12 bits, dos en cada
;   tres bytes
;   0xbba1..0xbc31  (144 bytes)
DATA_t_tonos:
	defb 05dh,0dch,09ch,0e7h,0bbh,03ch,09bh,0aah,002h,073h,098h,0ebh,06bh,087h,0f2h,080h,077h,014h	; bba1  ]....<...s..k...w.
	defb 0aeh,066h,04eh,0f4h,055h,09eh,04dh,055h,001h,0b9h,044h,075h,035h,043h,0f9h,0c0h,033h,08ah	; bbb3  .fN.U.MU..Du5C..3.
	defb 057h,033h,027h,0fah,022h,0cfh,0a7h,022h,081h,05dh,022h,03bh,01bh,021h,0fch,0e0h,011h,0c5h	; bbc5  W3'."..".]";.!....
	defb 0ach,011h,094h,07dh,011h,068h,053h,011h,040h,02eh,011h,01dh,00dh,010h,0feh,0f0h,000h,0e2h	; bbd7  ...}.hS.@.........
	defb 0d6h,000h,0cah,0beh,000h,0b4h,0aah,000h,0a0h,097h,000h,08fh,087h,000h,07fh,078h,000h,071h	; bbe9  ...............x.q
	defb 06bh,000h,065h,05fh,000h,05ah,055h,000h,050h,04ch,000h,047h,043h,000h,040h,03ch,000h,039h	; bbfb  k.e_.ZU.PL.GC.@<.9
	defb 035h,000h,032h,030h,000h,02dh,02ah,000h,028h,026h,000h,024h,022h,000h,020h,01eh,000h,01ch	; bc0d  5.20.-*.(&.$". ...
	defb 01bh,000h,019h,018h,000h,016h,015h,000h,014h,013h,000h,012h,011h,000h,010h,00fh,000h,00eh	; bc1f  ..................

; ----------------------------------------------------------------------
; DATOS t_tonos_resto: Otra copia de un trozo de la misma tabla. No la lee
;   nadie
;   0xbc31..0xbc7f  (78 bytes)
DATA_t_tonos_resto:
	defb 077h,014h,0aeh,066h,04eh,0f4h,055h,09eh,04dh,055h,001h,0b9h,044h,075h,035h,043h,0f9h,0c0h	; bc31  w..fN.U.MU..Du5C..
	defb 033h,08ah,057h,033h,027h,0fah,022h,0cfh,0a7h,022h,081h,05dh,022h,03bh,01bh,021h,0fch,0e0h	; bc43  3.W3'."..".]";.!..
	defb 011h,0c5h,0ach,011h,094h,07dh,011h,068h,053h,011h,040h,02eh,011h,01dh,00dh,010h,0feh,0f0h	; bc55  .....}.hS.@.......
	defb 000h,0e2h,0d6h,000h,0cah,0beh,000h,0b4h,0aah,000h,0a0h,097h,000h,08fh,087h,000h,07fh,078h	; bc67  .................x
	defb 000h,071h,06bh,000h,065h,05fh	; bc79

; ----------------------------------------------------------------------
; DATOS relleno: Sin usar: FD
;   0xbc7f..0xbe00  (385 bytes)
DATA_relleno:
	defb 000h,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bc7f  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bc9f  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bcbf  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bcdf  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bcff  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bd1f  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bd3f  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bd5f  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bd7f  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bd9f  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bdbf  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bddf  ................................
	defb 0f0h	; bdff

; ----------------------------------------------------------------------
; DATOS antes_del_basic: El cero que tiene que ir delante de la primera linea
;   0xbe00..0xbe01  (1 bytes)

; ----------------------------------------------------------------------
; ===== EL PROGRAMA EN BASIC =====
; ----------------------------------------------------------------------
DATA_antes_del_basic:
	defb 000h	; be00

; ----------------------------------------------------------------------
; DATOS basic_10: 10 REM "20TH-APR-84"  --  La fecha que dejó puesta quien
;   hizo el cartucho: 20 de abril de 1984
;   0xbe01..0xbe15  (20 bytes)
DATA_basic_10:
	defb 015h,0beh,00ah,000h,08fh,020h,022h,032h,030h,054h,048h,02dh,041h,050h,052h,02dh	; be01  ..... "20TH-APR-
	defb 038h,034h,022h,000h	; be11

; ----------------------------------------------------------------------
; DATOS basic_20: 20 COLOR 15,4,7  --  Letras blancas, fondo azul y borde azul
;   claro. Aquí se vuelve cuando se acaba la partida
;   0xbe15..0xbe22  (13 bytes)
DATA_basic_20:
	defb 022h,0beh,014h,000h,0bdh,020h,00fh,00fh,02ch,015h,02ch,018h,000h	; be15  ".... ..,.,..

; ----------------------------------------------------------------------
; DATOS basic_30: 30 CALL PRGTOP  --  Comprueba la ROM, prepara la pantalla y
;   borra la memoria del juego
;   0xbe22..0xbe2f  (13 bytes)
DATA_basic_30:
	defb 02fh,0beh,01eh,000h,0cah,020h,050h,052h,047h,054h,04fh,050h,000h	; be22  /.... PRGTOP.

; ----------------------------------------------------------------------
; DATOS basic_40: 40 DEFINT A,B,C,D  --  A, B, C y D son números enteros:
;   JPGET e IDLE dejan en ellas dos bytes
;   0xbe2f..0xbe3d  (14 bytes)
DATA_basic_40:
	defb 03dh,0beh,028h,000h,0ach,020h,041h,02ch,042h,02ch,043h,02ch,044h,000h	; be2f  =.(.. A,B,C,D.

; ----------------------------------------------------------------------
; DATOS basic_50: 50 SCREEN 2  --  La pantalla de gráficos, en blanco
;   0xbe3d..0xbe45  (8 bytes)
DATA_basic_50:
	defb 045h,0beh,032h,000h,0c5h,020h,013h,000h	; be3d  E.2.. ..

; ----------------------------------------------------------------------
; DATOS basic_60: 60 CALL TITLE  --  La portada. Vuelve cuando se pulsa el
;   botón o cuando se acaba el tiempo
;   0xbe45..0xbe51  (12 bytes)
DATA_basic_60:
	defb 051h,0beh,03ch,000h,0cah,020h,054h,049h,054h,04ch,045h,000h	; be45  Q.<.. TITLE.

; ----------------------------------------------------------------------
; DATOS basic_70: 70 COLOR 15,5,7  --  Ahora el fondo es azul claro: el mar
;   0xbe51..0xbe5e  (13 bytes)
DATA_basic_70:
	defb 05eh,0beh,046h,000h,0bdh,020h,00fh,00fh,02ch,016h,02ch,018h,000h	; be51  ^.F.. ..,.,..

; ----------------------------------------------------------------------
; DATOS basic_80: 80 SCREEN 2  --  Pantalla limpia para el mapa
;   0xbe5e..0xbe66  (8 bytes)
DATA_basic_80:
	defb 066h,0beh,050h,000h,0c5h,020h,013h,000h	; be5e  f.P.. ..

; ----------------------------------------------------------------------
; DATOS basic_90: 90 CALL JPGET (;A,B)  --  El primer punto de una línea
;   0xbe66..0xbe79  (19 bytes)
DATA_basic_90:
	defb 079h,0beh,05ah,000h,0cah,020h,04ah,050h,047h,045h,054h,020h,028h,03bh,041h,02ch	; be66  y.Z.. JPGET (;A,
	defb 042h,029h,000h	; be76

; ----------------------------------------------------------------------
; DATOS basic_100: 100 CALL JPGET (;C,D)  --  Y el siguiente
;   0xbe79..0xbe8c  (19 bytes)
DATA_basic_100:
	defb 08ch,0beh,064h,000h,0cah,020h,04ah,050h,047h,045h,054h,020h,028h,03bh,043h,02ch	; be79  ..d.. JPGET (;C,
	defb 044h,029h,000h	; be89

; ----------------------------------------------------------------------
; DATOS basic_110: 110 IF C<2 THEN 160  --  Si no es un punto, ha acabado la
;   línea
;   0xbe8c..0xbe9c  (16 bytes)
DATA_basic_110:
	defb 09ch,0beh,06eh,000h,08bh,020h,043h,0f0h,013h,020h,0dah,020h,00eh,0a0h,000h,000h	; be8c  ..n.. C.. . ....

; ----------------------------------------------------------------------
; DATOS basic_120: 120 LINE (A,B)-(C,D)  --  Une los dos
;   0xbe9c..0xbeae  (18 bytes)
DATA_basic_120:
	defb 0aeh,0beh,078h,000h,0afh,020h,028h,041h,02ch,042h,029h,0f2h,028h,043h,02ch,044h	; be9c  ..x.. (A,B).(C,D
	defb 029h,000h	; beac

; ----------------------------------------------------------------------
; DATOS basic_130: 130 A=C  --  El segundo pasa a ser el primero
;   0xbeae..0xbeb6  (8 bytes)
DATA_basic_130:
	defb 0b6h,0beh,082h,000h,041h,0efh,043h,000h	; beae  ....A.C.

; ----------------------------------------------------------------------
; DATOS basic_140: 140 B=D  --  y también su altura
;   0xbeb6..0xbebe  (8 bytes)
DATA_basic_140:
	defb 0beh,0beh,08ch,000h,042h,0efh,044h,000h	; beb6  ....B.D.

; ----------------------------------------------------------------------
; DATOS basic_150: 150 GOTO 100  --  A por otro
;   0xbebe..0xbec8  (10 bytes)
DATA_basic_150:
	defb 0c8h,0beh,096h,000h,089h,020h,00eh,064h,000h,000h	; bebe  ..... .d..

; ----------------------------------------------------------------------
; DATOS basic_160: 160 IF C<>1 THEN 90  --  Con un 0 empieza otra línea; con
;   un 1 está el mapa entero
;   0xbec8..0xbed9  (17 bytes)
DATA_basic_160:
	defb 0d9h,0beh,0a0h,000h,08bh,020h,043h,0f0h,0eeh,012h,020h,0dah,020h,00eh,05ah,000h	; bec8  ..... C... . .Z.
	defb 000h	; bed8

; ----------------------------------------------------------------------
; DATOS basic_170: 170 CALL IDLE (;A,B)  --  El juego. Vuelve con un punto
;   dentro de la provincia que se acaba de visitar, o con un 0 o un 1 en A
;   0xbed9..0xbeeb  (18 bytes)
DATA_basic_170:
	defb 0ebh,0beh,0aah,000h,0cah,020h,049h,044h,04ch,045h,020h,028h,03bh,041h,02ch,042h	; bed9  ..... IDLE (;A,B
	defb 029h,000h	; bee9

; ----------------------------------------------------------------------
; DATOS basic_180: 180 IF A=1 THEN 20  --  1: se acabó la partida, o la
;   demostración. A la portada
;   0xbeeb..0xbefb  (16 bytes)
DATA_basic_180:
	defb 0fbh,0beh,0b4h,000h,08bh,020h,041h,0efh,012h,020h,0dah,020h,00eh,014h,000h,000h	; beeb  ..... A.. . ....

; ----------------------------------------------------------------------
; DATOS basic_190: 190 IF A=0 THEN 80  --  0: visitadas las 47. Un mapa en
;   blanco y otra vuelta
;   0xbefb..0xbf0b  (16 bytes)
DATA_basic_190:
	defb 00bh,0bfh,0beh,000h,08bh,020h,041h,0efh,011h,020h,0dah,020h,00eh,050h,000h,000h	; befb  ..... A.. . .P..

; ----------------------------------------------------------------------
; DATOS basic_200: 200 PAINT (A,B)  --  Colorea la provincia visitada, hasta
;   donde llegan las líneas
;   0xbf0b..0xbf17  (12 bytes)
DATA_basic_200:
	defb 017h,0bfh,0c8h,000h,0bfh,020h,028h,041h,02ch,042h,029h,000h	; bf0b  ..... (A,B).

; ----------------------------------------------------------------------
; DATOS basic_210: 210 GOTO 170  --  Y sigue el juego donde estaba
;   0xbf17..0xbf21  (10 bytes)
DATA_basic_210:
	defb 021h,0bfh,0d2h,000h,089h,020h,00eh,0aah,000h,000h	; bf17  !.... ....

; ----------------------------------------------------------------------
; DATOS basic_220: 220 REM "BOTTOM"  --  El final del programa. Detrás, tres
;   ceros
;   0xbf21..0xbf30  (15 bytes)
DATA_basic_220:
	defb 030h,0bfh,0dch,000h,08fh,020h,022h,042h,04fh,054h,054h,04fh,04dh,022h,000h	; bf21  0.... "BOTTOM".

; ----------------------------------------------------------------------
; DATOS fin_del_basic: Donde tendria que empezar la linea siguiente, un cero:
;   no hay mas
;   0xbf30..0xbf32  (2 bytes)
DATA_fin_del_basic:
	defw 00000h	; bf30

; ----------------------------------------------------------------------
; DATOS relleno_2: Unos ceros, y sin usar: FD
;   0xbf32..0xbfff  (205 bytes)
DATA_relleno_2:
	defb 000h,000h,000h,000h,000h,000h,000h,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bf32  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bf52  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bf72  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bf92  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bfb2  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bfd2  ................................
	defb 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh	; bff2  .............

; ----------------------------------------------------------------------
; DATOS suma: C3: el byte que hace que toda la ROM sume 0
;   0xbfff..0xc000  (1 bytes)
DATA_suma:
	defb 0c3h	; bfff
