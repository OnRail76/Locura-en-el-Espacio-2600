; generado por tools/gen_comun.py

; gen_comun.py copia esto al banco 3
PtHi3    .byte $01,$01,$01,$02,$02,$05,$10,$03,$15
PtLo3    .byte $00,$50,$75,$25,$50,$00,$00,$00,$00
        SUBROUTINE
; C=1 si hay un disparo pedido (el boton se recuerda 8 cuadros)
Fuego3   lda fbuf
        cmp #1
        bcc .f
        lda #0
        sta fbuf
        sec
        rts
.f      rts

        SUBROUTINE
PhaseClear3
        lda state               ; la derrota manda sobre la victoria
        cmp #M_PLAY
        bne .r
        lda #M_CLEAR
        sta state
        lda #110
        sta stmr
        jsr ShotsOff3
        lda #PT_500
        jsr AddPts3
        lda #FX_GOOD
        jmp PlaySfx3
.r      rts

; el heroe recibe un golpe
        SUBROUTINE
Hurt3    lda inv
        bne .r
        lda #48                 ; 0,8 s de inmunidad
        sta inv
        lda #6
        sta flsh
        lda #FX_HIT
        jsr PlaySfx3
        bit flags
        bmi .r
        dec vida
        bne .r
Lose3    bit flags
        bmi .r
        lda #M_DEAD
        sta state
        lda #120
        sta stmr
        lda #0
        sta inv
        lda #S_BOOM_A
        sta hspr
        lda #$CF
        sta flsh
        jsr ShotsOff3
        lda #FX_DEAD
        jmp PlaySfx3
.r      rts

        SUBROUTINE
Rand3    lda rnd
        lsr
        bcc .r1
        eor #$B4
.r1     sta rnd
        rts

; A = efecto. Conserva X
        SUBROUTINE
PlaySfx3 cmp #FX_ALERT
        bcs .c1
        tay
        lda sfx
        cmp #FX_DEAD
        bcc .ok
        cpy #FX_DEAD
        bcc .r
.ok     sty sfx
        lda #0
        sta sfxt
.r      rts
.c1     sta sfx+1
        lda #0
        sta sfxt+1
        rts

; A = suceso. Conserva X
        SUBROUTINE
AddPts3  tay
        sed
        clc
        lda score+2
        adc PtLo3,y
        sta score+2
        lda score+1
        adc PtHi3,y
        sta score+1
        lda score
        adc #0
        sta score
        bcc .nc
        lda #$99                ; tope: 999.999
        sta score
        sta score+1
        sta score+2
.nc     cld
        rts
; fuego amigo: 100 puntos menos, nunca por debajo de cero
SubPts3  sed
        sec
        lda score+1
        sbc #1
        tay
        lda score
        sbc #0
        bcc .z
        sty score+1
        sta score
        cld
        rts
.z      cld
        lda #0
        sta score+1
        sta score+2
        rts

; explota el objeto X
        SUBROUTINE
Boom3    lda #S_BOOM_A
        sta eid,x
        lda #24
        sta ev,x
        lda phase               ; fogonazo y temblor, menos en el laberinto
        cmp #1
        beq .s
        lda #$86
        sta flsh
.s
        lda #FX_BOOM
        jmp PlaySfx3

ShotsOff3
        lda #0
        sta blv
        sta m1v
        lda #$FE
        sta blrow
        sta m1row
M0Off3   lda #0
        sta m0v
        lda #$FE
        sta m0row
        rts
M1Off3   lda #0
        sta m1v
        lda #$FE
        sta m1row
        rts

; A = velocidad en cuartos de pixel; devuelve los pixeles de este cuadro
        SUBROUTINE
Step3    asl
        asl
        sta t0
        lda frame
        and #3
        ora t0
        tay
        lda StepT3,y
        rts
StepT3   .byte 0,0,0,0, 0,0,0,1, 0,1,0,1, 0,1,1,1, 1,1,1,1, 1,1,1,2, 1,2,1,2, 1,2,2,2, 2,2,2,2
        SUBROUTINE
Ascen3   lda pv1                 ; 90 lineas por segundo
        clc
        adc #192
        sta pv1
        bcc .r
        lda joyp
        and #JU
        beq .d
        lda hbot
        cmp t5
        bcs .r
        inc hbot
        rts
.d      lda joyp
        and #JD
        beq .r
        lda hbot
        cmp t4                  ; t4 = lo mas bajo + 1, t5 = lo mas alto
        beq .r
        bcc .r
        dec hbot
.r      rts

; la bomba vuela: hst = velocidad vertical en 1/32 de fila, pv7 = fraccion. C=0 si ha caido
        SUBROUTINE
Arco3    dec hst
        lda hst
        clc
        adc pv7
        jsr Quinto3
        sty pv7
        clc
        adc blrow
        cmp #74
        bcc .n
        lda #73
.n      sta blrow
        cmp #5
        rts
; A = 1/32 de fila, con signo -> A filas enteras, Y resto
Quinto3  pha
        and #31
        tay
        pla
        ldx #5
.q      cmp #$80
        ror
        dex
        bne .q
        rts
