RP      SET 0
; ------------------------------------------------------------
; BANCO 0: pantallas de texto y sonido
; ------------------------------------------------------------
        include "dibujos.asm"
        SUBROUTINE
Boot    ldx #0
        txa
.clr    sta 0,x
        inx
        bne .clr
        lda #$A7
        sta rnd
        jmp ScreenLoop
; ============ pantallas de texto ============
        SUBROUTINE
ScreenLoop
        lda #2
        sta WSYNC
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        lda #43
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
        lda #59
        ldx #0
        jsr Pos0
        lda #67
        inx
        jsr Pos0
        sta WSYNC
        sta HMOVE
        lda #3
        sta NUSIZ0
        sta NUSIZ1
        sta VDELP0
        sta VDELP1
        jsr Sound
        jsr CallScr
        sta HMCLR
        ldy #$FF                ; interruptor COLOR / BN
        lda SWCHB
        and #8
        bne .col
        ldy #$0F
.col    sty bwm
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
        lda #230
        sta TIM64T
; lista: lineas de espera, texto, color, fondo
        ldx state
        lda ScrTab,x
        sta zn
.item   ldx zn
        ldy List,x
        bne .it2
        jmp .done
.it2
        lda List+3,x
        cmp #1                  ; 1 = color de la fase
        bne .nb
        ldx phase
        lda IntB,x
.nb     and bwm
        sta WSYNC
        sta COLUBK
.wait   sta WSYNC
        dey
        bne .wait
        ldx zn
        lda List+1,x
        cmp #$FE
        beq .nextj              ; solo una franja
        cmp #$F8
        bcc .nmap
        jmp .map
.nmap
        cmp #$F4
        bcs .tit
        cmp #$F0
        bcc .str
        bne .nrd
        ldx stmr                ; primero la ronda y luego la fase
        cpx #115
        bcc .nrd
        lda #TXRON
        bne .str                ; siempre
.nrd
        asl                     ; $F0-$F2: textos de la fase
        asl
        and #$0F
        adc phase               ; C=1: suma 1
        tax
        lda IntT-1,x
        bcc .str                ; siempre
.nextj  jmp .next
.tit    cmp #$F5                ; $F5: lo que ya hay en la RAM (marcador)
        bne .npr
        jmp .prs
.npr    lda frame               ; $F4: PULSA FUEGO alterna con la dificultad
        and #$40
        beq .pul
        lda flags               ; con el truco se elige fase de salida
        bpl .nch
        ldx startph
        lda IntT,x
        jmp .str
.nch    lsr
        lda #TXNOR
        bcc .str
        lda #TXAPO
        jmp .str
.pul    lda #TXPUL
.str    tay                     ; ---- monta el texto en RAM: 6 columnas de 5 filas
        ldx #29
        lda #0
.c      sta buf,x
        dex
        bpl .c
        lda #$F0
        sta z2
        inx
.ch     lda STR,y
        sty z1
        pha
        and #$7F
        tay
        REPEAT 5
        lda FONT+RP,y
        and z2
        ora buf+RP,x
        sta buf+RP,x
RP      SET RP+1
        REPEND
        lda z2                  ; segundo caracter de la misma columna
        eor #$FF
        sta z2
        bpl .nxc
        txa
        clc
        adc #5
        tax
.nxc    ldy z1
        iny
        pla
        bpl .ch
        cpy #TXRON+8            ; RONDA: se le anaden las dos cifras
        bne .prs
        lda ronda
        lsr
        lsr
        lsr
        lsr
        tax
        lda Mul5b,x
        tax
        lda ronda
        and #15
        tay
        lda Mul5b,y
        tay
        lda #0
        sta z2
.rd     lda DIGB,y
        lsr
        lsr
        lsr
        sta z1
        lda DIGB,x
        asl
        ora z1
        stx z1
        ldx z2
        sta buf+20,x
        ldx z1
        inx
        iny
        inc z2
        lda z2
        cmp #5
        bne .rd
.prs    ldx #10                 ; punteros a la RAM
        lda #buf+25
        ldy #0
.pr     sty sp+1,x
        sta sp,x
        sec
        sbc #5
        dex
        dex
        bpl .pr
        lda state               ; en la entrada de fase, lo que tarda en montarse el texto no mueve nada
        cmp #M_INTRO
        bne .ns
        ldy zn
        lda List+1,y
        cmp #$F0
        bne .ns
.sy     lda INTIM
        cmp #SINC
        bcs .sy
.ns     ldy #9
        bne .draw
.map    cmp #$FC                ; ---- dibujo de la ROM; $FC: Michi, o la Criatura en la fase 4
        bne .m
        ldx phase
        lda IntD,x
.m      and #3
        asl
        asl
        asl
        tay
        ldx #10
.pt     lda BMT,y
        sta sp+1,x
        dex
        dex
        bpl .pt
        ldx #0
.pl     lda BMT+1,y
        sta sp,x
        iny
        inx
        inx
        cpx #12
        bne .pl
        lda BMT+1,y
        tay
.draw   sta WSYNC
        ldx zn
        lda List+2,x
        and bwm
        sta COLUP0
        sta COLUP1
        tya
        tax
        jsr Text48
.next   lda zn
        clc
        adc #4
        sta zn
        jmp .item
.done   sta WSYNC
        lda List+1,x            ; ultima franja
        and bwm
        sta COLUBK
.vw     lda INTIM
        bne .vw
        ldx #2
        sta WSYNC
        stx VBLANK
        lda #32                 ; vence a mitad de linea: siempre 262
        sta WSYNC
        sta WSYNC
        sta TIM64T
        lda state
        cmp #M_PLAY
        bcc .osw
        cmp #M_OVER
        bcs .osw
        jmp GoGame
.osw    lda INTIM
        bne .osw
        jmp ScreenLoop

        SUBROUTINE
Pos0    sec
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

; ============ principio de fase ============
        SUBROUTINE
InitPhase
        lda #0
        ldx #6
.c      sta pv0,x
        dex
        bpl .c
        sta flsh
        sta hst
        sta hcnt
        sta hdir
        sta fbuf
        lda #$FF
        ldx #2
.e      sta eid,x
        dex
        bpl .e
        jsr SinTiros
        lda #100                ; 100 = primer cuadro de la fase (lo mira Build)
        sta inv
        ldx phase
        lda Vidas,x
        sta vida
        lda HxI,x
        sta hx
        lda HbI,x
        sta hbot
        lda HsI,x
        sta hspr
        lda Goals,x             ; meta + dificultad * paso
        ldy dif
        clc
.g      dey
        bmi .g9
        adc GoalD,x
        bne .g
.g9     cpx #3                  ; el Diablo, diez golpes como mucho
        bne .ga
        cmp #11
        bcc .ga
        lda #10
.ga     sta goal
        lda flags
        and #$EF
        sta flags
        lda #40
        sta pv0
        lda #3
        sta nuc
        cpx #1
        beq P2Init
        lda #110
        sta pv3
        cpx #3
        beq P4Init
        rts
Goals   .byte 8,12,20,6
GoalD   .byte 2,3,4,1
Vidas   .byte 3,3,3,5
HxI     .byte CX,72,131,131
HbI     .byte CB,YB+8,36,36
HsI     .byte S_TORR_N,S_BIP_NA,S_ASC_O,S_ASC_O

        SUBROUTINE
P2Init  lda #3
        sta nuc
        lda #S_NUC_A
        sta eid+2
        lda #71                 ; doble ancho: sale un pixel mas alla
        sta ex+2
        lda #YB+11
        sta etop+2
        lda #50
        sta pv2
        lda #150
        sta pv3
        lda ronda               ; laberinto = (ronda-1) mod 3. En BCD, decenas + unidades vale igual
        lsr
        lsr
        lsr
        lsr
        sta t0
        lda ronda
        and #15
        clc
        adc t0
        sec
        sbc #1
.m      cmp #3
        bcc .m2
        sbc #3
        bcs .m
.m2     tax
        stx pv7
        rts

        SUBROUTINE
P4Init  sta pv2                 ; 110
        lda #S_MICH_A
        sta eid
        lda #60
        sta ex
        lda #73
        sta etop
        lda #S_DIA_R
        sta eid+1
        lda #40
        sta ex+1
        lda #27
        sta etop+1
        lda #70
        sta pv5
        lda #0
        sta ea
        sta ea+1
        sta pv3
        rts

        SUBROUTINE
SinTiros
        lda #0
        sta m0v
        sta m1v
        sta blv
        lda #$FE
        sta m0row
        sta m1row
        sta blrow
        rts

; ============ sonido ============
; marcador a la RAM de textos, para GAME OVER
        SUBROUTINE
Digits  ldx #29
        ldy #2
.b      lda score,y
        pha
        jsr .dg
        pla
        lsr
        lsr
        lsr
        lsr
        jsr .dg
        dey
        bpl .b
        rts
.dg     sty z1
        and #15
        tay
        lda Mul5b,y
        clc
        adc #4
        tay
        lda #5
        sta z2
.r      lda DIGB,y
        sta buf,x
        dey
        dex
        dec z2
        bne .r
        ldy z1
        rts
        SUBROUTINE
Sound   lda flags               ; en pausa, silencio
        and #8
        beq .np
        lda #0
        sta AUDV0
        sta AUDV1
        rts
.np     lda state
        cmp #M_OVER
        bcc .go
        jsr Digits
.go     ldx #1
.ch     ldy sfx,x
        beq .nx
        lda FxC,y
        sta AUDC0,x
        lda sfxt,x
        bne .ya
        lda FxL,y
        sta sfxt,x
.ya
        and FxM,y               ; vibracion
        clc
        adc FxF,y
        sta z1
        lda FxL,y               ; barrido: base + tiempo/4 * delta
        sec
        sbc sfxt,x
        lsr
        lsr
        sta z2
        lda FxD,y
        beq .nd
        bmi .dn
        lda z1
        clc
        adc z2
        jmp .sf
.dn     lda z1
        sec
        sbc z2
        jmp .sf
.nd     lda z1
.sf     sta AUDF0,x
        lda sfxt,x
        lsr
        cmp #14
        bcc .v
        lda #14
.v      sta AUDV0,x
        dec sfxt,x
        bne .nx
        lda #0
        sta sfx,x
        sta AUDV0,x
.nx     dex
        bpl .ch
; musica en el canal 1
        dec mtm
        bpl .env
        ldx phase
        lda Tempo,x
        sta mtm
        inc mstep
.env    lda sfx+1
        bne .r
        ldx state
        lda SngS,x
        cpx #M_PLAY
        bcc .sg
        cpx #M_OVER
        bcs .sg
        ldx phase
        lda SngP,x
.sg     sta z1
        lda mstep
        and #15
        ora z1
        tay
        lda Songs,y
        beq .q0
        ldx #6                  ; bajo
        asl
        bpl .bs
        ldx #12                 ; melodia
.bs     lsr
        and #31
        sta AUDF1
        stx AUDC1
        lda mtm
        clc
        adc #2
        cmp #8
        bcc .q
        lda #7
.q      sta AUDV1
.r      rts
.q0     sta AUDV1
        rts

;             -  tick lasr boom golp fuga clnk toma tira mina dead good tocha vict aler rugi miau carg
FxC     .byte 0, 4,   4,   8,   3,   12,  4,   4,   12, 12,  8,   12,  8,   12,  4,   3,   4,   6
FxF     .byte 0, 10,  4,   10,  10,  8,   10,  14,  6, 3,  8,   20,  6,   16,  10,  20,  13,  8
FxM     .byte 0, 0,   0,   3,   3,   0,   3,   0,   0, 0,   7,   0,   7,   3,   8,   7,   0,   0
FxD     .byte 0, 0,   1,   1,   1,   1,   1,   $FF, 1, 1,   1,   $FF, 1,   $FF, 0,   1,   1,   1
FxL     .byte 0, 4,   12,  44,  26,  40,  12,  16,  20, 30,  80,  40,  88,  60,  34,  60,  34,  20
Tempo   .byte 11,9,13,7
SngS    .byte 0,0,0,0,0,0,80
SngP    .byte 16,32,48,64
; 0 silencio; bajo = F; melodia = 64+F. En combate, solo pulsos (GDD, pagina 16)
Songs   .byte 64+31,0,64+23,0,64+20,0,64+15,0, 64+17,0,64+20,0,31,0,31,0
        .byte 31,0,0,0,0,0,0,0, 28,0,0,0,0,0,0,0
        .byte 31,31,0,0,0,0,0,0, 31,31,0,0,24,0,0,0
        .byte 26,0,26,0,0,0,0,0, 24,0,24,0,0,0,0,0
        .byte 31,0,31,0,29,0,31,0, 31,0,31,0,24,0,26,0
        .byte 64+15,0,64+17,0,64+20,0,64+23,0, 64+31,0,0,0,0,0,0,0
Mul5b   .byte 0,5,10,15,20,25,30,35,40,45
DIGB    .byte $70,$50,$50,$50,$70, $70,$20,$20,$60,$20, $70,$40,$70,$10,$70, $70,$10,$30,$10,$70, $10,$10,$70,$50,$50
        .byte $70,$10,$70,$40,$70, $70,$50,$70,$40,$70, $20,$20,$10,$10,$70, $70,$50,$70,$50,$70, $70,$10,$70,$50,$70
; ============ datos ============
ScrTab  .byte LTit-List,LInt-List,0,0,0,LOve-List,LDaw-List
IntT    .byte TXF1,TXF2,TXF3,TXF4, TXN1,TXN2,TXN3,TXN4, TXT1,TXT2,TXT3,TXT4
IntB    .byte $60,$82,$22,$40
IntD    .byte 1,1,1,0
; lineas, texto, color, fondo ... 0, fondo final
List
LTit                            ; ojo: con mucho $5x, $6x o $Bx aqui, Stella cree que el juego es PAL
        .byte 1,$FE,0,$80
        .byte 1,$FE,0,$90
        .byte 1,$F8,$46,$00
        .byte 2,$FA,$9C,$00
        .byte 2,TXELA,$0E,$00
        .byte 2,$FB,$1E,$00
        .byte 2,$FE,0,$90
        .byte 1,$FE,0,$80
        .byte 2,$F4,$0E,$00
        .byte 0,$00
LInt    .byte 6,$F0,$1E,$00
        .byte 2,$F1,$0E,$00
        .byte 1,$FE,0,1
        .byte 2,$FC,$0C,1
        .byte 2,$F2,$1C,1
        .byte 0,$00
LOve    .byte 20,$F5,$1C,$00
        .byte 8,TXGO,$46,$00
        .byte 4,$F8,$06,$00
        .byte 2,TXSIN,$1C,$00
        .byte 0,$00
LDaw    .byte 10,$F5,$1C,$00
        .byte 6,TXAMA,$AE,$00
        .byte 3,$FE,0,$60
        .byte 3,$FE,0,$70
        .byte 3,$FE,0,$80
        .byte 3,$F9,$0C,$92
        .byte 3,TXTU,$1E,$92
        .byte 0,$90
        include "text.asm"
