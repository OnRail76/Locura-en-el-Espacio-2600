; ------------------------------------------------------------
; BANCO 1: cuadro de juego
;   Kernel multiplexado: P0 es el heroe y P1 se recoloca para cada uno
;   de hasta 3 objetos, de arriba abajo. Fila = 2 lineas, con fondo,
;   playfield y colores propios. bwm filtra los colores (COLOR / BN).
; ------------------------------------------------------------
        include "texto1.asm"
        SUBROUTINE
GameLoop
        lda #2
        sta WSYNC
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        lda #VBT
        sta WSYNC
        ldx #0
        stx VSYNC
        sta TIM64T
        inc frame
        lda rnd
        lsr
        bcc .nx
        eor #$B4
.nx     sta rnd
        ldx #$FF                ; interruptor COLOR / BN
        lda SWCHB
        and #8
        bne .col
        ldx #$0F
.col    stx bwm
        jsr CallBuild
        jmp PlayFrame
        SUBROUTINE
PlayFrame
        lda #59                 ; marcador (P0, P1), M0, M1 y BL
        ldx #0
        jsr PosX
        lda #67
        inx
        jsr PosX
        ldy m0v
        bne .m9
        ldy phase
        cpy #2
        beq .mx
.m9     lda m0x
        ldy phase               ; en el laberinto, x es el pixel exacto
        dey
        bne .m0
        sec
        sbc #2
.m0     inx
        jsr PosObj
.mx
        lda phase               ; M1 y la bola, solo si hacen falta: dos lineas cada uno
        beq .nb
        cmp #2
        bne .si
        ldy m1v                 ; en el reactor, el arma de Michi (y entonces no hay laser)
        beq .bo
.si     lsr
        tay
        lda m1x
        dey
        beq .m1
        ldy phase
        dey
        bne .m1
        sec
        sbc #2
.m1     ldx #3
        jsr PosObj
.bo     lda phase
        lsr
        beq .nb
        lda blv
        beq .nb
        lda blx
        ldx #4
        jsr PosObj
.nb
        sta WSYNC
        sta HMOVE
        lda #>DIGITS
        ldx #11
.hi     sta sp,x
        dex
        dex
        bpl .hi
D       SET 0                   ; desenrollado: ahorra dos lineas
        REPEAT 3
        lda score+D
        pha
        lsr
        lsr
        lsr
        lsr
        tax
        lda DigL,x
        sta sp+4*D
        pla
        and #15
        tax
        lda DigL,x
        sta sp+2+4*D
D       SET D+1
        REPEND
        sta HMCLR
        lda #0
        sta CTRLPF
        sta REFP0
        sta REFP1
        sta COLUBK
        lda #1
        sta VDELP0
        sta VDELP1
        lda #0                  ; restos del panel
        sta GRP0
        sta GRP1
        sta GRP0
        lda #3
        sta NUSIZ0
        sta NUSIZ1
        lda #$1C
        and bwm
        tax
        lda flags               ; en pausa parpadea el marcador
        and #8
        beq .np
        lda frame
        and #$20
        beq .np
        ldx #0
.np     stx COLUP0
        stx COLUP1
        IFCONST DEBUG
        lda INTIM
        sta $F4
        ENDIF
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
        sta WSYNC
        ldx #9
        jsr Text48b1

; ---------------- preparacion de la zona de juego
        SUBROUTINE
AfterScore
        lda #$1E                ; color del laser hasta que aparece el heroe
        and bwm
        sta c0
        sta WSYNC
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        sta VDELP0
        lda #1
        sta VDELP1
        sta CTRLPF
        sta WSYNC
        jsr Tiembla             ; hasta 3 lineas arriba o abajo
.t1     sta WSYNC
        dex
        bpl .t1
        ldy phase               ; X = escenario: 0 F1, 1-3 laberintos, 4 F3, 5 F4
        ldx EscT,y
        cpy #1
        bne .px
        ldx pv7
        inx
.px     lda PNus,x
        sta NUSIZ0
        lda hspr                ; el heroe explota: 8, 16 y 32 pixeles
        cmp #S_BOOM_A
        bcc .nb
        sbc #S_BOOM_A
        tay
        lda BoomN,y
        sta NUSIZ0
        jmp .n9
.nb     cpy #0
        bne .n1
        lda pv5                 ; laser ancho en horizontal
        lsr
        bcc .n9
        bcs .n3
.n1     dey
        bne .n9
        lda m0v                 ; 2 y 4: este y oeste
        lsr
        bcs .n9
.n3     lda #$30
        sta NUSIZ0
.n9     sta WSYNC
        ldy flsh                ; destello: rojo de aviso, o fogonazo de explosion
        beq .nf
        bpl .nr
        tya
        and #7
        tay
        lda Fogon,y
        bne .ng
.nr     lda #$46
        bne .ng
.nf     lda PCol,x
.ng     and bwm
        sta COLUPF
        lda hdir
        sta REFP0
        lda PReg,x
        sta bkr
        lda #$21                ; bola de 4 pixeles; en el reactor es su disparo, y mide 8
        ldy phase
        cpy #2
        bne .cp
        lda #$31
.cp     sta CTRLPF
        sta WSYNC
        lda PBkL,x
        sta bkp
        lda PBkH,x
        sta bkp+1
        lda PFaL,x
        sta pf1p
        lda PFaH,x
        sta pf1p+1
        lda PFbL,x
        sta pf2p
        lda PFbH,x
        sta pf2p+1
        sta WSYNC
        lda bkr                 ; en blanco y negro, fondo negro
        cmp #COLUBK
        bne .bn
        bit bwm
        bmi .bn
        lda #<NEGRO
        sta bkp
        lda #>NEGRO
        sta bkp+1
.bn     lda DisC,x
        and bwm
        sta m1c
        lda PZer,x
        sta PF0
        ldy #PH-1
        lda #0
        tax
        jmp HeroRepos

; ---------------- fila de recolocacion del heroe (P0)
        IF ((* + 15) & $FF) >= $FC
        ds 4, $EA
        ENDIF
HeroRepos
        sta WSYNC
        sta GRP0
        stx GRP1
        lda heroCF
        sta HMP0
        and #$0F
        tax
        lda $80
.hr     dex
        bne .hr
        sta RESP0
        sta WSYNC
        sta HMOVE
        ldx bkr
        lda (bkp),y
        sta 0,x
        lda (pf1p),y
        sta PF1
        lda (pf2p),y
        sta PF2
        sta HMCLR
        dey
        lda hhm1
        dcp p0cnt
        bcs .hp
        lda #0
        beq .hq
.hp     lda (p0c),y
        and bwm
        sta c0
        lda (p0g),y
.hq     jmp Gap0

        include "slots.asm"

; ---------------- fin de la zona de juego y panel
        SUBROUTINE
KernelEnd
        lda #0
        sta WSYNC
        sta COLUBK
        sta PF0
        sta PF1
        sta PF2
        ldx #$FF
        txs
        sta GRP0
        sta GRP1
        sta GRP0
        sta ENAM0
        sta ENAM1
        sta ENABL
        sta REFP0
        sta REFP1
        sta WSYNC
        jsr Tiembla             ; lo que falta hasta 3
        stx tpf1
        lda #3
        sec
        sbc tpf1
        tax
        beq .t3
.t2     sta WSYNC
        dex
        bne .t2
.t3
        sta VDELP0
        sta VDELP1
        lda #4
        ldx #0
        jsr PosX
        ldy phase
        lda PanX,y
        inx
        jsr PosX
        sta WSYNC
        sta HMOVE
        ldx vida                ; icono izquierdo: casco, traje, reactor o bomba cargada
        cpy #3
        bne .i1
        ldx pv4
.i1     lda PIcL,y
        cpx #0
        bne .i2
        lda #<IcNada
.i2     sta pf1p
        lda LifeN,x
        sta NUSIZ0
        lda #>IcTorr
        sta pf1p+1
        sta pf2p+1
        sta WSYNC
        ldx #1                  ; icono derecho: nucleo, reactor o Michi
        lda PanR,y
        beq .d1
        ldx nuc
.d1     lda LifeN,x
        sta NUSIZ1
        lda PIcR,y
        cpx #0
        bne .d2
        lda #<IcNada
.d2     sta pf2p
        lda PanL,y
        and bwm
        sta COLUP0
        sta WSYNC
        lda PanR,y
        bne .c2
        lda flags               ; Michi: apagado hasta que esta a bordo
        and #$20
        beq .c3
        lda #$0C
        bne .c2
.c3     lda #$04
.c2     and bwm
        sta COLUP1
        lda PanC,y              ; c0 barra de arriba, c1 barra de abajo
        and bwm
        sta c1
        lda PanD,y
        and bwm
        sta c0
        sta HMCLR
        sta WSYNC
        lda #0
        sta tpf1
        lda pb1
        sta tpf2
        lda pb2
        sta tpf2+1
        ldy #7
.pl     sta WSYNC
        lda (pf1p),y
        sta GRP0
        lda (pf2p),y
        sta GRP1
        ldx BarSel,y
        lda tpf1,x              ; 0 nada, 1 barra de arriba, 2 la de abajo
        sta PF2
        lda c0-1,x
        sta COLUPF
        dey
        bpl .pl
        sta WSYNC
        lda #0
        sta GRP0
        sta GRP1
        sta PF2
; ---- overscan
        lda #2
        sta WSYNC
        sta VBLANK
        lda #OST
        sta WSYNC
        sta TIM64T
        jsr CallSound
        jsr CallLogic
EnGame
        IFCONST DEBUG
        lda INTIM
        sta $F3
        ENDIF
        lda state
        cmp #M_PLAY
        bcc .os1
        cmp #M_OVER
        bcs .os1
.os2    lda INTIM               ; si se ha pasado (negativo), no se espera a la vuelta entera
        beq .o2
        bpl .os2
.o2
        jmp GameLoop
.os1    lda INTIM
        beq .o1
        bpl .os1
.o1
        jmp GoScreen

; X = lineas de temblor, 0-3
Tiembla bit flsh
        bvc .q
        lda flsh                ; fuerza = tiempo que queda / 4, y un par de cuadros si y otro no
        and #2
        beq .q
        lda flsh
        lsr
        lsr
        and #3
        tax
        rts
.q      ldx #0
        rts
BoomN   .byte 0,5,7,7,0
Fogon   .byte $24,$26,$28,$28,$28,$28,$28,$28, $22,$24,$26,$28,$2A,$2C,$1E,$1E

        SUBROUTINE
PosX    sec
        sta WSYNC
.l      sbc #15
        bcs .l
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0,x
        sta RESP0,x
        rts

; ---------------- subrutinas
        IF ((* + 9) & $FF) >= $FC
        ds 4, $EA
        ENDIF
        SUBROUTINE
PosObj  cmp #149                ; mas a la derecha no cabe en una linea
        bcc .ok
        lda #148
.ok     sta WSYNC
        sec
.d      sbc #15
        bcs .d
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0,x
        sta RESP0,x             ; sin WSYNC al salir: el siguiente ya lo hace
        rts

; ---------------- parametros: 0 = fase 1, 1-3 = laberintos, 4 = fase 3, 5 = fase 4
EscT    .byte 0,1,4,5
PNus    .byte $20,$20,$20,$20,$35,$35
PCol    .byte $06,$94,$C4,$64,$CC,$2C
PZer    .byte $00,$00,$00,$00,$20,$20
PReg    .byte COLUBK,PF0,PF0,PF0,COLUBK,COLUBK
PBkL    .byte <BK1,<LABZ0,<LABZ1,<LABZ2,<BK3,<BK4
PBkH    .byte >BK1,>LABZ0,>LABZ1,>LABZ2,>BK3,>BK4
PFaL    .byte <PFA1,<LABA0,<LABA1,<LABA2,<PFA3,<PFA3
PFaH    .byte >PFA1,>LABA0,>LABA1,>LABA2,>PFA3,>PFA3
PFbL    .byte <PFB1,<LABB0,<LABB1,<LABB2,<PFB3,<PFB3
PFbH    .byte >PFB1,>LABB0,>LABB1,>LABB2,>PFB3,>PFB3
PanC    .byte $2C,$44,$44,$44
PanD    .byte $2C,$44,$44,$AA
PanL    .byte $AC,$AC,$AC,$2C
DisC    .byte $0E,$1E,$1E,$1E,$0E,$CE
PanX    .byte 134,118,118,134
PanR    .byte 0,$9C,$CC,0
PIcL    .byte <IcTorr,<IcTraje,<IcAsc,<IcBomba
PIcR    .byte <IcMichi,<IcNuc,<IcReac,<IcMichi
BarSel  .byte 0,2,2,2,1,1,1,0
LifeN   .byte 0,0,1,3,3,3

        include "pf.asm"
        include "gfx.asm"
