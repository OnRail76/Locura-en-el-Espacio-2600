; ------------------------------------------------------------
; BANCO 2: logica de las pantallas y de las 4 fases
; ------------------------------------------------------------
        SUBROUTINE
Input   lda SWCHA
        eor #$FF
        and #$F0
        sta joyp
        lda fbuf
        beq .z
        dec fbuf
.z      lda INPT4
        eor #$FF
        and #$80
        tax
        eor btnp
        stx btnp
        and btnp                ; recien pulsado
        beq .r
        ldx #9
        stx fbuf
.r      rts
; ============ pantallas ============
        SUBROUTINE
ScrLogic
        lda SWCHB
        lsr
        bcs .nors
        lda state               ; RESET: al titulo
        beq .cont
        jmp ToTitle
.nors   lsr
        bcs .nosel
        bit flags               ; SELECT en el titulo: Normal / Colapso (o la fase, con el truco)
        bvs .cont
        lda flags
        ora #$40
        sta flags
        lda state
        bne .cont
        lda #FX_TICK
        jsr PlaySfx
        bit flags
        bmi .ph
        lda flags
        eor #1
        sta flags
        jmp .cont
.ph     inc startph
        lda startph
        and #3
        sta startph
        jmp .cont
.nosel  lda flags
        and #$BF
        sta flags
.cont   jsr Input
        ldx state
        beq .title
        cpx #M_WIN
        beq .win
        lda stmr
        beq .ready
        dec stmr
        cpx #M_INTRO            ; la entrada de fase se puede saltar
        bne .rt
        cmp #130
        bcs .rt
        jsr Fuego
        bcc .rt
.ready  cpx #M_INTRO
        bne .over
        jsr CallInit
        lda #M_PLAY
        sta state
.rt     rts
.over   inc hcnt                ; a los 5 segundos, solo al titulo
        beq .tt
        jsr Fuego
        bcc .rt
.tt     jmp ToTitle
.win    lda pv0                 ; 250 puntos por ronda, uno a uno
        beq .w1
        sed
        sec
        sbc #1
        sta pv0
        cld
        lda #PT_250
        jsr AddPts
        jmp .w2
.w1     lda stmr
        cmp #210
        bcs .w2
        jsr Fuego
        bcs .w3
.w2     dec stmr
        bne .rt
.w3     lda ronda               ; ronda + 1, hasta 99
        cmp #$99
        beq .w4
        sed
        clc
        adc #1
        sta ronda
        cld
.w4     lda dif
        cmp #7
        bcs .w5
        inc dif
.w5     lda flags               ; Michi ha vuelto a salir a pasear
        and #$DF
        sta flags
        lda #0
        jmp ToPhase
.title  lda joyp                ; truco de siempre: abajo, abajo y FIRE
        cmp hcnt
        beq .same
        sta hcnt
        cmp #JD
        bne .ch1
        inc cheat
        bne .same
.ch1    cmp #0
        beq .same
        lda #0
        sta cheat
.same   lda stmr
        beq .t1
        dec stmr
        rts
.t1     jsr Fuego
        bcc .rt2
        lda cheat
        cmp #2
        bne NewGame
        lda flags
        eor #$80
        sta flags
        lda #0
        sta cheat
        sta startph
        lda #FX_MEOW
        jmp PlaySfx
.rt2    rts

        SUBROUTINE
ToTitle lda #M_TITLE
        sta state
        sta cheat
        sta hcnt
        sta sfx
        sta sfx+1
        sta fbuf
        lda flags
        and #$C1
        sta flags
        lda #15
        sta stmr
        rts

        SUBROUTINE
NewGame lda #0
        sta score
        sta score+1
        sta score+2
        sta sfx
        sta sfx+1
        lda flags
        and #$C1
        sta flags
        and #1
        beq .n
        lda #3                  ; Colapso empieza con la dificultad de la ronda 4
.n      sta dif
        lda #1
        sta ronda
        lda startph
; A = fase nueva
ToPhase sta phase
        tay
        ldx #0
        stx mstep
        stx fbuf
        tya
        beq .p1
        lda flags               ; desde la fase 2, Michi va a bordo
        ora #$20
        sta flags
.p1     lda #M_INTRO
        sta state
        lda #180
        sta stmr
        lda #FX_MEOW
        cpy #3
        bne .s
        lda #FX_ROAR
.s      jmp PlaySfx

; ============ logica de un cuadro de juego ============
        SUBROUTINE
Logic   lsr ajus                ; deshace lo que se movio solo para dibujar (banco 3)
        bcc .a1
        inc m0row
.a1     lsr ajus
        bcc .a2
        inc m1row
.a2     lsr ajus
        bcc .a3
        inc blrow
.a3     lda phase
        cmp #1
        beq .np
        lda frame
        lsr
        bcc .np
        lda phase
        cmp #2
        beq .a4
        lda m0row
        eor #1
        sta m0row
.a4     lda m1row
        eor #1
        sta m1row
        lda blrow
        eor #1
        sta blrow
.np     lda SWCHB
        lsr
        bcs .nors
        jmp ToTitle
.nors   lsr
        bcs .nosel
        bit flags               ; SELECT: pausa
        bvs .sel
        lda flags
        eor #$48
        sta flags
        jmp .sel
.nosel  lda flags
        and #$BF
        sta flags
.sel    lda flags
        and #8
        bne .r
        jsr Input
        lda inv
        beq .ni
        dec inv
.ni     lda flsh
        beq .nf
        dec flsh
        lda flsh
        and #$3F
        bne .nf
        sta flsh
.nf     lda state
        cmp #M_DEAD
        bne .nd
        jmp CallB3
.nd
        cmp #M_CLEAR
        bne .nc
        jmp ClearUpd
.nc
        ldx #2                  ; explosiones
.bo     lda eid,x
        cmp #S_BOOM_A
        bcc .b9
        cmp #S_NADA
        bcs .b9
        cmp #S_PORT_A
        bcs .port
        jsr Crece
        jmp .b9
.port   dec ev,x                ; trampilla abriendose
        bne .po1
        lda #2
        sta ev,x
        lda #S_INV_VA
        bne .po2
.po1    lda ev,x
        lsr
        lsr
        and #1
        clc
        adc #S_PORT_A
.po2    sta eid,x
.b9     dex
        bpl .bo
        lda phase
        beq .j1
        cmp #2
        bcc .j2
        beq .j3
.j1     jmp CallB3              ; las fases 1 y 4 estan en el banco 3
.j2     jmp P2Upd
.j3     jmp P3Upd
.r      rts

; la explosion X: 8, 16 y 32 pixeles de ancho
Crece   dec ev,x
        beq .c0
        lda ev,x
        cmp #19
        beq .cb
        ldy phase               ; en el laberinto se queda en 16
        dey
        beq .cr
        cmp #14
        beq .cc
        cmp #7
        bne .cr
        lda #S_BOOM_D
        sta eid,x
        rts
.c0     lda #$FF
        sta eid,x
.cr     rts
.cb     lda #5
        ldy #S_BOOM_B
        bne .cd
.cc     lda #8
        ldy #S_BOOM_C
.cd     sty eid,x
        sta t0
        lda ex,x
        sec
        sbc t0
        bcs .c1
        lda #0
.c1     cmp #126
        bcc .c2
        lda #126
.c2     sta ex,x
        inc etop,x
        inc etop,x
        lda etop,x
        cmp #74
        bcc .c3
        lda #73
.c3     cmp #15
        bcs .c4
        lda #15
.c4     sta etop,x
        rts

ClearUpd
        dec stmr
        beq .cu
        rts
.cu
        lda phase
        cmp #3
        beq .w
        clc
        adc #1
        jmp ToPhase
.w      lda #M_WIN
        sta state
        lda #240
        sta stmr
        lda #0
        sta mstep
        lda ronda
        sta pv0
        lda #FX_WIN
        jmp PlaySfx

;<COMUN
; gen_comun.py copia esto al banco 3
PtHi    .byte $01,$01,$01,$02,$02,$05,$10,$03,$15
PtLo    .byte $00,$50,$75,$25,$50,$00,$00,$00,$00
        SUBROUTINE
; C=1 si hay un disparo pedido (el boton se recuerda 8 cuadros)
Fuego   lda fbuf
        cmp #1
        bcc .f
        lda #0
        sta fbuf
        sec
        rts
.f      rts

        SUBROUTINE
PhaseClear
        lda state               ; la derrota manda sobre la victoria
        cmp #M_PLAY
        bne .r
        lda #M_CLEAR
        sta state
        lda #110
        sta stmr
        jsr ShotsOff
        lda #PT_500
        jsr AddPts
        lda #FX_GOOD
        jmp PlaySfx
.r      rts

; el heroe recibe un golpe
        SUBROUTINE
Hurt    lda inv
        bne .r
        lda #48                 ; 0,8 s de inmunidad
        sta inv
        lda #6
        sta flsh
        lda #FX_HIT
        jsr PlaySfx
        bit flags
        bmi .r
        dec vida
        bne .r
Lose    bit flags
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
        jsr ShotsOff
        lda #FX_DEAD
        jmp PlaySfx
.r      rts

        SUBROUTINE
Rand    lda rnd
        lsr
        bcc .r1
        eor #$B4
.r1     sta rnd
        rts

; A = efecto. Conserva X
        SUBROUTINE
PlaySfx cmp #FX_ALERT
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
AddPts  tay
        sed
        clc
        lda score+2
        adc PtLo,y
        sta score+2
        lda score+1
        adc PtHi,y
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
SubPts  sed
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
Boom    lda #S_BOOM_A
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
        jmp PlaySfx

ShotsOff
        lda #0
        sta blv
        sta m1v
        lda #$FE
        sta blrow
        sta m1row
M0Off   lda #0
        sta m0v
        lda #$FE
        sta m0row
        rts
M1Off   lda #0
        sta m1v
        lda #$FE
        sta m1row
        rts

; A = velocidad en cuartos de pixel; devuelve los pixeles de este cuadro
        SUBROUTINE
Step    asl
        asl
        sta t0
        lda frame
        and #3
        ora t0
        tay
        lda StepT,y
        rts
StepT   .byte 0,0,0,0, 0,0,0,1, 0,1,0,1, 0,1,1,1, 1,1,1,1, 1,1,1,2, 1,2,1,2, 1,2,2,2, 2,2,2,2
        SUBROUTINE
Ascen   lda pv1                 ; 90 lineas por segundo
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
Arco    dec hst
        lda hst
        clc
        adc pv7
        jsr Quinto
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
Quinto  pha
        and #31
        tay
        pla
        ldx #5
.q      cmp #$80
        ror
        dex
        bne .q
        rts
;COMUN>

; ============ FASE 2: EL NUCLEO ============
; Casillas de 8 pixeles por 8 filas. Direcciones: 0 N, 1 E, 2 S, 3 O
; pv0 fraccion invasores, pv1 fraccion heroe, pv2 aparicion, pv3 reloj del disparo, pv4 aviso, pv5 quien, pv6 lado de entrada
; hst direccion del heroe; m0v / m1v = direccion + 1
        include "rutas.asm"
RutL    .byte <RUTA0,<RUTA1,<RUTA2
RutH    .byte >RUTA0,>RUTA1,>RUTA2
Mul10   .byte 0,10,20,30,40,50,60,70,80
DX      .byte 0,1,0,$FF
DY      .byte 1,0,$FF,0
Bit4    .byte 1,2,4,8
VInv    .byte 98,104,111,118,126,134,142,150
VHer    = 232
TFue    .byte 150,142,134,126,118,110,102,94
TApa    .byte 112,108,104,100,96,92,88,84

; t0 = x, t1 = fila -> A = casilla (0 muro, $0F nucleo); N/Z segun A. Conserva X
        SUBROUTINE
Celda   lda t1
        sec
        sbc #YB
        bcc .muro
        lsr
        lsr
        lsr
        cmp #9
        bcs .muro
        tay
        lda t0
        lsr
        lsr
        lsr
        cmp #10
        bcs .der
        adc Mul10,y
        tay
        lda (mp),y
        rts
.der    eor #$FF                ; 19 - columna
        adc #19                 ; C=1
        bmi .muro
        clc
        adc Mul10,y
        tay
        lda (mp),y
        cmp #$10                ; muro y nucleo no tienen lados
        bcc .r
        sta t2                  ; cambia este por oeste
        and #$55
        sta t3
        lda t2
        and #$22
        asl
        asl
        ora t3
        sta t3
        lda t2
        and #$88
        lsr
        lsr
        ora t3
.r      cmp #0
        rts
.muro   lda #0
        rts

        SUBROUTINE
P2Upd   ldx pv7
        lda RutL,x
        sta mp
        lda RutH,x
        sta mp+1
; ---- heroe
        lda pv1
        clc
        adc #VHer
        sta pv1
        bcs .h0
        jmp .hd
.h0     lda hx
        and #7
        bne .hx
        lda hbot
        sec
        sbc #YB
        and #7
        beq .nodo
        ldy #0                  ; a media casilla en vertical
        lda joyp
        and #JU
        bne .hgo
        ldy #2
        lda joyp
        and #JD
        bne .hgo
        beq .hper
.hx     ldy #1                  ; a media casilla en horizontal
        lda joyp
        bmi .hgo
        ldy #3
        and #JL
        bne .hgo
.hper   lda joyp                ; pide girar: sigue hasta el centro de la casilla
        beq .hd
        ldy hst
.hgo    sty hst
        jmp .hm
.nodo   lda hx
        sta t0
        lda hbot
        sta t1
        jsr Celda
        lsr
        lsr
        lsr
        lsr
        sta t4                  ; salidas
        ldx #3
        lda #$FF
        sta t5
.n1     ldy JDir,x
        lda joyp
        and JBit,y
        beq .n2
        lda t5                  ; al menos se gira hacia alli
        bpl .n1b
        sty t5
.n1b    lda t4
        and Bit4,y
        beq .n2
        sty t5
        tya                     ; abierto: mejor si es un giro
        eor hst
        and #1
        bne .n3
        lda t4
        ora #$80
        sta t4
        sty t3
.n2     dex
        bpl .n1
        lda t4
        bpl .n4
        ldy t3
        sty hst
        jmp .hm
.n3     ldy t5
        sty hst
        jmp .hm
.n4     ldy t5                  ; muro: solo mira
        bmi .hd
        sty hst
        bpl .hd
.hm     ldy hst
        lda hx
        clc
        adc DX,y
        sta hx
        lda hbot
        clc
        adc DY,y
        sta hbot
.hd     ldy hst
        lda hx
        clc
        adc hbot
        lsr
        lsr
        and #1
        clc
        adc BipS,y
        sta hspr
        lda #0
        cpy #3
        bne .hr
        lda #8
.hr     sta hdir
; ---- laser
        lda m0v
        bne .lm
        jsr Fuego
        bcc .l9
        ldy hst
        iny
        sty m0v
        lda hx
        clc
        adc #3
        sta m0x
        lda hbot
        clc
        adc #3
        sta m0row
        lda #FX_SHOT
        jsr PlaySfx
.lm     ldy m0v                 ; 4 pixeles por cuadro; los muros miden 8
        lda DX-1,y
        asl
        asl
        clc
        adc m0x
        sta m0x
        sta t0
        lda DY-1,y
        asl
        asl
        clc
        adc m0row
        sta m0row
        sta t1
        jsr LasHit
        lda m0v
        beq .l9
        jsr Celda
        cmp #$10
        bcs .l9
        jsr M0Off
.l9     jmp P2Inv
TanS    .byte S_TAN_N,S_TAN_E,S_TAN_S,S_TAN_E
TTan    .byte 6,5,5,4,4,4,3,3
BipS    .byte S_BIP_NA,S_BIP_EA,S_BIP_SA,S_BIP_EA
JBit    .byte JU,JR,JD,JL
JDir    .byte 0,1,2,3

; el laser contra invasores y contra su disparo
        SUBROUTINE
LasHit  ldx #1
.1      lda eid,x
        cmp #S_BOOM_A
        bcs .2
        lda ex,x
        sec
        sbc m0x
        clc
        adc #9
        cmp #13
        bcs .2
        lda etop,x
        sec
        sbc m0row
        clc
        adc #2
        cmp #10
        bcs .2
        lda ea,x                ; el TANQUE: de frente, tres tiros; por detras o de lado, uno
        beq .a15
        ldy m0v
        dey
        tya
        eor #2
        cmp ev,x
        beq .fren
        lda #PT_500
        bne .mata
.fren   dec ea,x
        beq .a25
        lda #FX_CLANK
        jsr PlaySfx
        jmp M0Off
.a25    lda #PT_250
        bne .mata
.a15    lda #PT_150
.mata   jsr AddPts
        jsr Boom
        lda #0
        sta ea,x
        jsr M0Off
        dec goal
        bne .r
        jmp PhaseClear
.2      dex
        bpl .1
        lda m1v
        beq .r
        lda m1x
        sec
        sbc m0x
        clc
        adc #5
        cmp #10
        bcs .r
        lda m1row
        sec
        sbc m0row
        clc
        adc #4
        cmp #8
        bcs .r
        jsr M1Off
        lda #FX_CLANK
        jsr PlaySfx
        jmp M0Off
.r      rts

        SUBROUTINE
P2Inv   ldy dif                 ; ---- invasores
        lda pv0                 ; el segundo va medio paso desfasado: asi no piensan los dos en el mismo cuadro
        eor #$80
        clc
        adc VInv,y
        ror t4
        lda pv0
        clc
        adc VInv,y
        sta pv0
        ror t4                  ; bit 7: avanza el 0; bit 6: avanza el 1
        ldx #1
.i1     lda eid,x
        cmp #S_BOOM_A
        bcc .inz
        jmp .in
.inz
        lda pv4                 ; el que va a disparar se planta
        beq .i2
        cpx pv5
        beq .iaj
.i2     txa
        beq .iv
        bit t4
        bvc .iaj
        bvs .iw
.iv     bit t4
        bpl .iaj
.iw
        lda ea,x                ; el TANQUE se salta uno de cada tres pasos
        beq .i3
        dec eb,x
        bpl .i3
        lda #2
        sta eb,x
        bne .iaj
.i3
        lda ex,x
        sta t0
        and #7
        bne .pas
        lda etop,x
        sec
        sbc #6
        sta t1
        sec
        sbc #YB
        and #7
        bne .pas
        jsr Celda
        sta t5
        lda ea,x                ; rodeo: un cruce al azar, sin dar media vuelta. El TANQUE va a lo suyo
        bne .der
        lda eb,x
        beq .der
        lda rnd
        and #3
        tay
        eor #2
        cmp ev,x
        beq .der
        lda t5
        lsr
        lsr
        lsr
        lsr
        and Bit4,y
        beq .der
        dec eb,x
        sty ev,x
.pas    jmp .paso
.der    lda t5
        and #$0F
        sta t5
        ldy #0
        txa                     ; en los empates, cada uno por su lado
        beq .el
        ldy #3
.el     lda Bit4,y
        and t5
        bne .el9
        txa
        beq .elu
        dey
        bpl .el
.iaj    jmp .ian
.inj    jmp .in
.elu    iny
        cpy #4
        bne .el
        beq .iaj
.el9    sty ev,x
        lda t1                  ; el paso siguiente es el nucleo?
        cmp #YB
        beq .c1
        cmp #YB+8
        bne .paso
        cpy #2
        bne .paso
        lda t0
        cmp #72
        beq .golpe
        cmp #80
        bne .paso
        beq .golpe
.c1     lda t0
        cmp #64
        beq .golpe
        cmp #88
        bne .paso
.golpe  jsr Boom
        jsr CoreHit
        jmp .in
.paso   ldy ev,x
        lda ex,x
        clc
        adc DX,y
        sta ex,x
        lda etop,x
        clc
        adc DY,y
        sta etop,x
.ian    txa                     ; dibujo y contacto: un invasor por cuadro
        eor frame
        lsr
        bcs .inj
        lda ea,x
        beq .nt
        ldy ev,x
        lda TanS,y
        bne .frt
.nt     lda ev,x                ; de frente o de lado
        and #1
        beq .fr
        lda #S_INV_HA-S_INV_VA
.fr     sta t0
        lda frame
        and #8
        beq .fr1
        lda #1
.fr1    clc
        adc t0
        adc #S_INV_VA
.frt    sta eid,x
        lda ex,x                ; toca al heroe?
        sec
        sbc hx                  ; con margen: hay que pisarse de verdad
        clc
        adc #4
        cmp #9
        bcs .in
        lda etop,x
        sec
        sbc hbot
        sec
        sbc #2
        cmp #9
        bcs .in
        lda inv
        bne .in
        lda ea,x                ; al TANQUE no lo para nadie: quita traje y sigue
        beq .pla
        jsr Hurt
        lda inv
        beq .inx
        lda #90
        sta inv
.inx    jmp .in
.pla    jsr Boom                ; placaje: cuesta traje, pero cuenta como baja (sin puntos)
        dec goal
        jsr Hurt
        lda goal
        bne .in
        jmp PhaseClear
.in     dex
        bmi .ap
        jmp .i1
; ---- apariciones
.ap     ldy #S_NUC_A            ; Michi duerme encima. Abre los ojos si alguien ronda, y se eriza si hay golpe
        lda flsh
        beq .n1
        and #2
        beq .n3
        bne .n4
.n1     ldx #1
.n2     lda eid,x
        cmp #S_BOOM_A
        bcs .n5
        lda etop,x
        cmp #YB+31
        bcc .n4
.n5     dex
        bpl .n2
        bmi .n3
.n4     iny
.n3     sty eid+2
        lda frame               ; cuanto llevas en el mismo rincon (ea+2, eb+2: cuartos de segundo)
        and #15
        ora m1v
        ora pv4
        bne .q3
        lda hx
        lsr
        lsr
        lsr
        lsr
        eor hbot
        and #$E7
        eor hbot
        and #$37
        cmp ea+2
        beq .q1
        sta ea+2
        lda #$FF
        sta eb+2
.q1     inc eb+2
        rts                     ; este cuadro no se apunta: no da tiempo a todo
.q3     lda pv2
        beq .a1
        dec pv2
        jmp P2Tir
.a1     ldx #1
.a2     lda eid,x
        cmp #$FF
        beq .a3
        dex
        bpl .a2
        jmp P2Tir
.a3     lda t4                  ; las trampillas, en cuadros en los que el otro no ha tenido que pensar
        cpx #1
        beq .a3a
        asl
.a3a    asl
        bcs .no2
        lda state
        cmp #M_PLAY
        beq .a3b
.no2    rts
.a3b    lda eb+2                ; quieto cinco segundos: entran dos a la vez, uno por puerta
        cmp #20
        bcc .a7
        cmp #$F0
        bcs .a8
        lda eid
        and eid+1
        cmp #$FF
        beq .dos                ; espera a que los dos esten libres
        jmp P2Tir
.dos
        jmp .a7
.a8     lda #0
        sta eb+2
        lda pv6                 ; el segundo, por la otra
        eor #1
        jmp .a6
.a7     lda #4                  ; una trampilla al azar: cuatro en la ronda 1, seis despues
        ldy dif
        beq .a9
        lda #6
.a9     sta t0
        lda rnd
        and #7
        cmp t0
        bcs .no                 ; si no vale, se prueba en el cuadro siguiente
        cmp pv6
        beq .no                 ; nunca la misma dos veces seguidas
        jsr Tramp
        lda TraX,y              ; ni encima de ti
        sbc hx
        bcs .b1
        eor #$FF
.b1     sta t1
        lda TraY,y
        sec
        sbc hbot
        bcs .b2
        eor #$FF
.b2     clc
        adc t1
        cmp #40
        bcc .no
        lda t0
.a6     sta pv6
        jsr Tramp
        lda TraX,y
        sta ex,x
        lda TraY,y
        sta etop,x
        lda #S_PORT_A
        sta eid,x
        lda #54
        sta ev,x
        lda rnd                 ; algunos daran un rodeo: tantos cruces al azar
        lsr
        lsr
        lsr
        and #3
        sta eb,x
        lda #FX_WARN
        jsr PlaySfx
        lda #0
        sta ea,x
        ldy dif
        inc hcnt                ; cada pocos, un TANQUE. Nunca dos
        lda hcnt
        cmp TTan,y
        bcc .nq
        lda ea
        ora ea+1
        bne .nq
        sta hcnt
        lda #3
        sta ea,x
        lda #FX_ROAR
        jsr PlaySfx
        ldy dif
.nq     lda TApa,y
        ldx eb+2                ; la primera de dos: la otra, en seguida
        cpx #20
        bcc .nr
        lda #$F0
        sta eb+2
        lda #1
.nr     sta pv2
        rts
.no

        SUBROUTINE
; A = trampilla -> Y = indice en TraX y TraY, t0 = trampilla. Sale con C=1
Tramp   sta t0
        lda pv7
        asl
        adc pv7
        asl
        adc t0
        tay
        sec
        rts
        SUBROUTINE
P2Tir   lda m1v                 ; ---- disparo enemigo
        bne .vuela
        lda pv4
        bne .aviso
        lda pv3
        beq .busca
        dec pv3
.r0     rts
.busca  lda frame
        and #1
        tax
        lda t4                  ; solo si este no ha tenido que pensar en este cuadro
        cpx #0
        beq .bu1
        asl
.bu1    asl
        bcs .r0
        jsr Mira
        bcc .r0
        stx pv5
        lda #28
        sta pv4
        lda #FX_WARN
        jmp PlaySfx
.aviso  ldx pv5
        lda eid,x
        cmp #S_BOOM_A
        bcs .anula              ; lo han matado antes
        dec pv4
        bne .r0
        ldy ev,x
        iny
        sty m1v
        lda ex,x
        clc
        adc #2
        sta m1x
        lda etop,x
        sec
        sbc #3
        sta m1row
        lda #FX_ESHOT
        jsr PlaySfx
.anula  lda #0
        sta pv4
        ldy dif
        lda TFue,y
        sta pv3
        rts
.vuela  lda #6                  ; pixel y medio por cuadro
        jsr Step
        sta t5
.v1     lda t5
        beq .choca
        dec t5
        ldy m1v
        lda m1x
        clc
        adc DX-1,y
        sta m1x
        lda m1row
        clc
        adc DY-1,y
        sta m1row
        jmp .v1
.choca  lda m1x
        clc
        adc #1
        sta t0
        lda m1row
        sta t1
        jsr Celda
        bne .v2
.off    jmp M1Off
.v2     cmp #$0F
        bne .v3
        jsr M1Off
        jmp CoreHit
.v3     lda m1x
        sec
        sbc hx
        clc
        adc #2
        cmp #9
        bcs .r1
        lda m1row
        sec
        sbc hbot
        cmp #7
        bcs .r1
        jsr M1Off
        jmp Hurt
.r1     rts

; el nucleo pierde una unidad
        SUBROUTINE
CoreHit lda #20
        sta flsh
        lda #FX_ALERT
        jsr PlaySfx
        bit flags
        bmi .r
        lda nuc
        beq .r
        dec nuc
        bne .r
        jsr Lose
        ldx #2
        jmp Boom
.r      rts

; ve el invasor X al heroe o al nucleo hacia donde camina? C=1 si si
        SUBROUTINE
Mira    lda eid,x
        cmp #S_BOOM_A
        bcs .nn
        ldy dif                 ; recien llegado (20 cuadros): no dispara
        lda pv2
        clc
        adc #20
        cmp TApa,y
        bcs .nn
        lda hx
        sta t0
        lda hbot
        sta t1
        jsr .una
        bcc .nu
        rts
.nn     clc
        rts
.nu     lda #76
        sta t0
        lda #YB
        sta t1
        jsr .una
        bcc .r1
        cmp #41                 ; al nucleo, solo desde cinco casillas o menos: hay que dejarle acercarse
        lda #0                  ; invierte C
        rol
        eor #1
        lsr
.r1     rts
.una    lda ex,x
        sec
        sbc t0
        sta t2                  ; + = el objetivo esta al oeste
        lda etop,x
        sec
        sbc #6
        sec
        sbc t1
        sta t3                  ; + = el objetivo esta al sur
        lda ev,x
        lsr
        bcs .hor
        lda t2
        jsr .cerca
        bcc .no
        lda ev,x
        beq .n
        lda t3
        bmi .no
.lej    cmp #16                 ; nunca a quemarropa
        rts
.n      lda #0
        sec
        sbc t3
        bmi .no
        bpl .lej
.hor    lda t3
        jsr .cerca
        bcc .no
        lda ev,x
        cmp #3
        bne .e
        lda ex,x
        cmp t0
        bcc .no
        sbc t0
        cmp #24
        rts
.e      lda t0
        sec
        sbc ex,x
        bcc .no
        cmp #24
        rts
.cerca  clc
        adc #4
        cmp #9
        bcs .no
        sec
        rts
.no     clc
.r      rts

; ============ FASE 3: EL REACTOR ============
; pv0 aparicion, pv1 fraccion del ascensor, pv2 ultimo carril, pv3 reloj del disparo, pv4 arma de Michi en la mano,
; pv5 quien apunta, pv6 bajas hasta el arma, pv7 fraccion del arma; hst su velocidad vertical; hcnt aviso
; ea tipo (0 rojo, 1 rapido, 2 con escudo, 3 gordo), eb impactos que aguanta, ev fraccion
Carril  .byte 24,42,60,78,96
VCae    .byte 62,67,72,77,82,87,92,97
VExt    .byte 0,60,$F4,$EA              ; el violeta cae en picado; escudo y gordo, mas lentos
TCae    .byte 62,60,58,56,54,52,50,48
TTir    .byte 74,69,64,59,54,49,45,42
AscT    .byte S_ASC_OM,S_ASC_O,S_ASC_CM,S_ASC_C
CaeS    .byte S_CAE_A,S_CAER_A,S_CAEE_A,S_GORD_A
CaeH    .byte 1,1,3,4
CaeT    .byte 0,0,0,1,1,2,2,2          ; reparto
Vaiv    .byte 8,0,16,8
CaeP    .byte PT_175,PT_225,PT_250,PT_500
Limite  .byte 38,28,18,8                ; hasta donde se puede bajar, segun lo que queda de reactor

        SUBROUTINE
P3Upd   lda #60                 ; hay un gato en el techo
        sta t5
        ldx nuc
        lda Limite,x
        sta t4
        cpx #3
        bcs .na
        dec t4
.na     jsr Ascen
        ldx nuc                 ; los trepadores muerden
        lda hbot
        cmp Limite,x
        bcs .nm
        lda Limite,x
        clc
        adc #5
        sta hbot
        jsr Hurt
.nm     lda hcnt                ; Michi se agacha si apuntan o hay un disparo en el aire
        ora blv
        cmp #1
        lda pv4
        rol
        tax
        lda AscT,x
        sta hspr
        lda pv4                 ; ---- FIRE: el arma de Michi, si la llevas
        beq .las
        jsr Fuego
        bcc .las
        jsr M0Off
        lda #0
        sta pv4
        lda #1
        sta m1v
        lda #16
        sta hst
        lda hx
        sta m1x
        lda hbot
        clc
        adc #6
        sta m1row
        lda #FX_THROW
        jsr PlaySfx
.las    lda m0v                 ; ---- laser
        bne .l1
        lda m1v
        bne .l9
        jsr Fuego
        bcc .l9
        lda #1
        sta m0v
        lda hx
        sec
        sbc #4
        sta m0x
        lda hbot
        clc
        adc #4
        sta m0row
        lda #FX_SHOT
        jsr PlaySfx
        jmp .l9
.l1     lda m0x
        sec
        sbc #4
        sta m0x
        cmp #12
        bcc .loff
        ldx #2
.l2     lda m0x
        ldy m0row
        jsr Toca
        bcs .l3
        dec eb,x
        beq .mata
        ldy ea,x                ; el escudo se agrieta y luego salta; el gordo solo se queja
        cpy #3
        beq .cl
        lda eb,x
        cmp #1
        bne .cl
        lda #0
        sta ea,x
.cl     lda #FX_CLANK
        jsr PlaySfx
        jmp .loff
.mata   ldy ea,x
        lda CaeP,y
        jsr Baja
.loff   jsr M0Off
        jmp .l9
.l3     dex
        bpl .l2
.l9     lda m1v                 ; ---- el arma vuela en arco y arrasa
        beq .b9
        lda m1x
        sec
        sbc #2
        sta m1x
        cmp #10
        bcc .boff
        jsr ArcoM
        bcc .boff
        ldx #2
.b2     lda frame               ; arrasa: cuenta una franja de casi veinte filas
        lsr
        lda m1row
        bcc .b0
        sbc #6
.b0     tay
        lda m1x
        jsr Toca
        bcs .b3
        ldy m1v                 ; 250, 500, 1.000
        lda #PT_250-1
        clc
        adc m1v
        cpy #3
        bcs .b4
        inc m1v
.b4     jsr Baja
.b3     dex
        bpl .b2
        jmp .b9
.boff   lda #0
        sta m1v
        lda #$FE
        sta m1row
.b9     jsr P3Tir
        ldx #2                  ; ---- bajan
.e1     lda eid,x
        cmp #S_BOOM_A
        bcs .enj
        ldy dif
        lda VCae,y
        ldy ea,x
        clc
        adc VExt,y
        ldy goal                ; la oleada final baja mas deprisa
        cpy #6
        bcs .v1
        adc #30                 ; C=0
.v1     clc
        adc ev,x
        sta ev,x
        bcc .an
        ldy #2                  ; si alcanza a otro, hace cola detras; el violeta adelanta
        lda ea,x
        cmp #1
        beq .baja
.q      stx t0
        cpy t0
        beq .q1
        lda eid,y
        cmp #S_BOOM_A
        bcs .q1
        lda etop,x
        sec
        sbc etop,y
        bcc .q1
        cmp #15
        bcc .an
.q1     dey
        bpl .q
.baja   dec etop,x
        ldy ea,x                ; vaiven: el violeta, recto; el del escudo, el doble
        lda etop,x
        and Vaiv,y
        beq .va
        cpy #1
        beq .vb
        inc ex,x
        bne .vb
.va     cpy #1
        beq .vb
        dec ex,x
.vb     lda etop,x
        cmp #15
        bcs .an
        jsr Boom                ; fuga: uno mas trepando por tu lado
        lda #20
        sta flsh
        lda #FX_LEAK
        jsr PlaySfx
        lda #FX_ALERT
        jsr PlaySfx
        bit flags
        bmi .enj
        dec nuc
        bpl .enj
        lda #0
        sta nuc
        jmp Lose                ; la cuarta
.enj    jmp .en
.an     lda hcnt                ; el que apunta, encendido
        beq .a0
        and #4
        beq .a0
        cpx pv5
        bne .a0
        lda #S_CAE_F
        bne .a2
.a0     lda frame
        lsr
        lsr
        lsr
        lda #0
        rol
        and #1
        ldy ea,x
        cpy #2                  ; escudo agrietado: se ve lo de dentro a ratos
        bne .ag
        pha
        lda eb,x
        cmp #2
        bne .ag0
        lda frame
        and #4
        beq .ag0
        ldy #0
.ag0    pla
.ag     clc
        adc CaeS,y
.a2     sta eid,x
.en     dex
        bmi .e9
        jmp .e1
.e9     lda goal
        bne .sp
        jmp PhaseClear
.sp     lda pv0                 ; ---- apariciones
        beq .s1
        dec pv0
.r      rts
.s1     ldx #2                  ; la entrada tiene que estar libre
        ldy #$FF
.s2     lda eid,x
        cmp #$FF
        bne .s3
        txa
        tay
        bpl .s4
.s3     cmp #S_BOOM_A
        bcs .s4
        lda etop,x
        cmp #61
        bcs .r
.s4     dex
        bpl .s2
        tya
        bmi .r
        tax
        jsr Rand
        and #7
        cmp #5
        bcc .c1
        sbc #4
.c1     cmp pv2                 ; nunca dos veces seguidas el mismo carril
        bne .c2
        clc
        adc #2
        cmp #5
        bcc .c2
        sbc #5
.c2     sta pv2
        tay
        lda Carril,y
        sta ex,x
        lda #73
        sta etop,x
        ldy dif
        lda TCae,y
        ldy goal
        cpy #6
        bcs .c4
        sbc #12
.c4     sta pv0
        cpy #6                  ; empieza la oleada final: el gordo
        bcs .c5
        lda flags
        and #$10
        bne .c5
        lda flags
        ora #$10
        sta flags
        lda #FX_ROAR
        jsr PlaySfx
        ldy #3
        bne .c6
.c5     jsr Rand
        and #7
        tay
        lda CaeT,y
        cmp #2                  ; si ya hay uno con escudo, el siguiente es rapido: a elegir
        bne .c7
        cmp ea
        beq .c8
        cmp ea+1
        beq .c8
        cmp ea+2
        bne .c7
.c8     lda #1
.c7     tay
.c6     sty ea,x
        lda CaeH,y
        sta eb,x
        lda CaeS,y
        sta eid,x
        rts

; una baja del objeto X; A = puntos. Cada cinco, Michi te pasa su arma
        SUBROUTINE
Baja    jsr AddPts
        jsr Boom
        ldy ea,x
        lda #0
        sta ea,x
        cpy #3
        bne .n
        lda #$CF                ; el gordo si que hace temblar
        sta flsh
        lda #FX_BIG
        jsr PlaySfx
.n      lda goal
        beq .r
        dec goal
        inc pv6
        lda pv6
        cmp #5
        bcc .r
        lda m1v
        bne .r
        sta pv6
        lda #1
        sta pv4
        lda #FX_MEOW
        jmp PlaySfx
.r      rts

; toca el proyectil (A = x, Y = fila) al objeto X? C=0 si si
        SUBROUTINE
Toca    sty t1
        sta t0
        lda eid,x
        cmp #S_BOOM_A
        bcs .r
        lda ea,x                ; el gordo mide el doble
        cmp #3
        lda ex,x
        bcc .n
        adc #3
.n      sec
        sbc t0
        clc
        adc #8
        cmp #17
        bcs .r
        lda etop,x
        sec
        sbc t1
        clc
        adc #2
        cmp #13
.r      rts

; ---- disparo enemigo: aviso, nunca de cerca, uno a la vez y descanso
        SUBROUTINE
P3Tir   lda blv
        bne .vuela
        lda hcnt
        bne .aviso
        lda pv3
        beq .busca
        dec pv3
.r      rts
.busca  lda rnd
        and #3
        tax
        cpx #3
        beq .r
        jsr .vale
        bcs .r
        stx pv5
        lda #30
        sta hcnt
        lda #FX_WARN
        jmp PlaySfx
.vale   lda eid,x
        cmp #S_BOOM_A
        bcs .v9
        lda etop,x
        cmp #70
        bcs .v9
        cmp #24
        bcs .v8
        sec
        rts
.v8     clc
.v9     rts
.aviso  dec hcnt
        bne .r
        ldy dif
        lda TTir,y
        sta pv3
        ldx pv5
        jsr .vale
        bcs .rz
        lda ea,x                ; el gordo dispara el doble
        cmp #3
        bne .ng
        lsr pv3
.ng     lda ex,x
        clc
        adc #6
        sta blx
        lda etop,x
        sec
        sbc #5
        sta blrow
        inc blv
        lda #FX_ESHOT
        jmp PlaySfx
.rz     rts
.vuela  lda blx
        ldy frame               ; pixel y medio por cuadro
        cpy #0
        clc
        adc #1
        sta blx
        tya
        lsr
        bcc .vv
        inc blx
.vv     lda blx
        cmp #147
        bcs .off
        cmp #126
        bcc .rz
        lda blrow
        sec
        sbc hbot
        cmp #9
        bcs .rz
        jsr Hurt
.off    lda #0
        sta blv
        lda #$FE
        sta blrow
        rts
; el arma vuela en el misil 1: se le presta a Arco la fila
ArcoM   lda blrow
        sta t5
        lda m1row
        sta blrow
        jsr Arco
        lda blrow
        sta m1row
        lda t5
        sta blrow
        rts
