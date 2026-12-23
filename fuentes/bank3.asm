; ------------------------------------------------------------
; BANCO 3: preparar cada cuadro (que se dibuja y donde) y el principio de cada fase
; ------------------------------------------------------------
        SUBROUTINE
Parpa   lda phase               ; Logic lo deshace, para que el parpadeo no estorbe al movimiento
        cmp #1
        beq .t                  ; (en el laberinto no: alli ya forma parte de su velocidad)
        lda frame
        lsr
        bcc .r
.t      lda phase               ; tu laser en el reactor, fino y fijo: que no se parezca al suyo
        cmp #2
        beq .m
        lda m0row
        eor #1
        sta m0row
.m      lda m1row
        eor #1
        sta m1row
        lda blrow
        eor #1
        sta blrow
.r      rts

        SUBROUTINE
B3Upd   lda state
        cmp #M_DEAD
        beq DeadUpd
        lda phase
        bne .f4
        jmp P1Upd
.f4     jmp P4Upd
DeadUpd lda stmr                ; la tuya, igual, y varias veces
        cmp #112
        beq .d5
        cmp #105
        beq .d8
        cmp #40
        beq .dn
        bcs .d3
.d1     dec stmr
        beq .d2
        rts
.d2     lda #M_OVER
        sta state
        lda #40
        sta stmr
        lda #0
        sta hcnt
        sta mstep
        rts
.dn     lda #S_NADA
        bne .d4
.d3     cmp #104
        bcs .d1
        and #15
        beq .d7
        cmp #8
        bne .d1
        lda #S_BOOM_D
        bne .d4
.d7     lda stmr                ; se va apagando
        lsr
        lsr
        lsr
        ora #$C0
        sta flsh
        lda #FX_BIG
        sta sfx
        lda #0
        sta sfxt
        lda #S_BOOM_C
.d4     sta hspr
        jmp .d1
.d5     ldy #S_BOOM_B
        lda #5
        bne .d6
.d8     ldy #S_BOOM_C
        lda #8
.d6     sty hspr
        sta t0
        lda hx
        sec
        sbc t0
        cmp #126
        bcc .d9
        lda #126
.d9     sta hx
        dec hbot
        dec hbot
        lda hbot
        cmp #2
        bcs .da
        lda #2
.da     cmp #62
        bcc .db
        lda #62
.db     sta hbot
        jmp .d1

        SUBROUTINE
Bit4x   .byte 1,2,4,8
; ============ FASE 1: LA TORRETA ============
; Cuatro pasillos en cruz: 0 N, 1 E, 2 S, 3 O. ea = pasillo, eb = distancia, ev = fraccion
; pv0 proxima entrada, pv3 distancia del laser (0 no hay), pv4 descanso, pv5 su pasillo
Aim     .byte $FF,0,2,$FF, 3,$FF,$FF,$FF, 1,$FF,$FF,$FF, $FF,$FF,$FF,$FF
TorS    .byte S_TORR_N,S_TORR_E,S_TORR_S,S_TORR_E
Lejos   .byte 62,66,62,66
VTor    .byte 158,170,182,194,206,218,230,242
TTor    .byte 44,42,40,38,36,34,32,30

        SUBROUTINE
P1Upd   lda joyp                ; en diagonal no se mueve: manda la ultima direccion clara
        lsr
        lsr
        lsr
        lsr
        tax
        lda Aim,x
        bmi .na
        sta hst
.na     ldx hst
        lda TorS,x
        sta hspr
        ldy #0
        cpx #3
        bne .nr
        ldy #8
.nr     sty hdir
        lda pv4
        beq .ls
        dec pv4
; ---- laser
.ls     lda pv3
        bne .lm
        lda pv4
        bne .l9k
        jsr Fuego3
        bcs .l0
.l9k    jmp .l9j
.l0     lda hst
        sta pv5
        lda #4
        sta pv3
        lda #FX_SHOT
        jsr PlaySfx3
.lm     lda pv3
        clc
        adc #6
        cmp #68
        bcs .loff
        sta pv3
        ldy pv5
        jsr Radio
        lda pv5
        lsr
        lda t0
        bcs .lh
        adc #2                  ; C=0
.lh     clc
        adc #CX+1
        sta m0x
        lda t1
        clc
        adc #CB+4
        sta m0row
        ldx #2                  ; a quien da
.lt     lda eid,x
        cmp #S_MICH_A           ; a Michi, ni cosquillas
        bcs .ln
        lda ea,x
        cmp pv5
        bne .ln
        lda eb,x
        sec
        sbc pv3
        clc
        adc #7
        cmp #14
        bcs .ln
        lda eid,x
        cmp #S_GATO_A
        bcs .gato
        cmp #S_MINR_A
        lda #PT_100
        adc #0                  ; la rapida, 150
        jsr AddPts3
        jsr Boom3
        jmp .loff
.gato   jsr SubPts3              ; un droide menos
        jsr Boom3
        lda #8
        sta flsh
        lda #FX_ALERT
        jsr PlaySfx3
.loff   lda #0
        sta pv3
        lda #7
        sta pv4
        jsr M0Off3
        jmp .l9j
.ln     dex
        bpl .lt
.l9j    ldx #2                  ; ---- los que vienen
.e1     lda eid,x
        cmp #S_BOOM_A
        bcc .e2
        jmp .en
.e2     ldy #2                  ; si hay otro delante, hace cola
.q      stx t0
        cpy t0
        beq .q1
        lda eid,y
        cmp #S_BOOM_A
        bcs .q1
        lda ea,y
        cmp ea,x
        bne .q1
        lda eb,x
        sec
        sbc eb,y
        bcc .q1
        cmp #24
        bcc .pos
.q1     dey
        bpl .q
        ldy dif
        lda eid,x
        cmp #S_MICH_A
        lda #90                 ; Michi, sin prisa
        bcs .av
        lda eid,x
        and #$FE
        cmp #S_MINR_A
        bne .nm
        lda frame
        and #3
        bne .nm
        dec eb,x
.nm     lda VTor,y
.av     clc
        adc ev,x
        sta ev,x
        bcc .pos
        dec eb,x
.pos    lda eb,x
        cmp #11
        bcs .mv
        lda eid,x
        cmp #S_GATO_A
        bcs .salvo
        jsr Boom3                ; choca con la torreta
        jsr Hurt3
        jmp .en
.salvo  cmp #S_MICH_A
        lda #$FF
        sta eid,x
        bcc .sg
        lda flags               ; Michi, a bordo: el final
        ora #$20
        sta flags
        lda #FX_MEOW
        jsr PlaySfx3
        lda #PT_1000
        bne .sp1
.sg     lda vida                ; el droide arregla el casco
        cmp #3
        bcs .sp0
        inc vida
.sp0    lda #PT_250
.sp1    jsr AddPts3
        lda #FX_PICK
        jsr PlaySfx3
        dec goal
        bne .en
        jmp PhaseClear3
.mv     jsr Coloca
        lda frame               ; animacion
        and #8
        beq .an
        lda #1
.an     sta t0
        lda eid,x
        and #$FE
        ora t0
        sta eid,x
.en     dex
        bmi .sp
        jmp .e1
; ---- entradas
.sp     lda state
        cmp #M_PLAY
        bne .r
        dec pv0
        bne .r
        ldy dif
        lda TTor,y
        sta pv0
        ldy #0                  ; t4 = pasillos ocupados en la entrada; t5 = cuantos hay
        sty t4
        sty t5
        ldx #2
.b1     ldy eid,x
        iny
        beq .b3
        inc t5
        ldy ea,x
        tya
        lsr
        bcc .b2
        lda #$0A                ; uno en horizontal ocupa los dos lados: estan a la misma altura
        bne .b4
.b2     lda eb,x
        cmp #38
        bcc .b5
        lda Bit4x,y
.b4     ora t4
        sta t4
        bne .b5
.b3     stx t3                  ; hueco libre
.b5     dex
        bpl .b1
        lda goal
        cmp #1
        bne .nor
        lda t5                  ; solo falta Michi: espera a que no quede nadie
        beq .mi
.esp    lda #8
        sta pv0
.r      rts
.mi     ldx t3
        lda #S_MICH_A
        sta eid,x
        lda #FX_MEOW
        jsr PlaySfx3
        lda rnd
        ora #1
        and #3
        tay
        bpl .pon
.nor    lda t5
        cmp #3
        bcs .esp
        jsr Rand3
        and #3
        tay
        ldx #3                  ; busca un pasillo libre
.pa     lda Bit4x,y
        and t4
        beq .pa9
        iny
        tya
        and #3
        tay
        dex
        bpl .pa
        bmi .esp
.pa9    ldx t3
        jsr Rand3
        and #15
        cmp #6                  ; 6 de cada 16, un droide
        lda #S_GATO_A
        bcc .pt
        lda rnd
        lsr
        and #7
        cmp #2
        beq .rap
        cmp dif
        lda #S_MINA_A
        bcs .pt
.rap    lda #S_MINR_A
.pt     sta eid,x
.pon    sty ea,x
        lda Lejos,y
        sta eb,x
        lda #0
        sta ev,x
; pone el objeto X en su pasillo
Coloca  lda eb,x
        ldy ea,x
        jsr Radio
        lda t0
        clc
        adc #CX
        sta ex,x
        lda t1
        clc
        adc #CB+7
        sta etop,x
        rts

; Y = pasillo, A = distancia -> t0, t1 = desplazamiento con signo. Conserva X
        SUBROUTINE
Radio   sta t2
        lda #0
        sta t0
        sta t1
        cpy #1
        beq .e
        cpy #3
        beq .o
        lsr t2
        tya
        bne .s
        lda t2
        sta t1
        rts
.s      sec
        sbc t2                  ; 2 - distancia
        sec
        sbc #2
        sta t1
        rts
.e      lda t2
        sta t0
        rts
.o      lda #0
        sec
        sbc t2
        sta t0
        rts

; ============ FASE 4: EL DIABLO ESTELAR ============
; slot 0 Michi en la viga, slot 1 el Diablo abajo, slot 2 explosiones
; pv0 fraccion del Diablo, pv1 fraccion del ascensor, pv2 reloj del disparo, pv3 golpeado, pv4 bomba cargada,
; pv5 reloj de Michi, pv6 agonia, pv7 fraccion de la bomba, hst su velocidad vertical
; ea: sentido de Michi, sentido del Diablo, pendiente de su disparo; eb+2 su fraccion
VDia    .byte 90,94,98,102,106,110,114,118
TDia    .byte 124,118,112,108,104,100,96,92
        SUBROUTINE
P4Upd   lda pv6
        beq .viva
        dec pv6                 ; ---- agonia: explosiones por todo el cuerpo
        bne .ag
        lda #PT_1500
        jsr AddPts3
        jmp PhaseClear3
.ag     lda pv6
        cmp #24
        beq .fin
        bcc .agr
        and #15
        bne .ag1
        lda rnd
        and #15
        clc
        adc ex+1
        adc #4
        sta ex+2
        lda rnd
        lsr
        lsr
        lsr
        and #15
        clc
        adc #14
        sta etop+2
        ldx #2
        jsr Boom3
        lda #$CB
        sta flsh
        lda #FX_BIG
        jsr PlaySfx3
.ag1    ldy #S_DIA_H
        lda pv6
        and #4
        beq .ag2
        ldy #S_DIA_A
.ag2    sty eid+1
.agr    rts
.fin    lda ex+1                ; la ultima, la mas TOCHA
        clc
        adc #12
        sta ex+1
        ldx #1
        jsr Boom3
        lda #$DF
        sta flsh
        lda #FX_BIG
        jmp PlaySfx3

.viva   lda #52
        sta t5
        lda #8
        sta t4
        jsr Ascen3
        lda #S_ASC_O
        ldx pv4
        beq .h0
        lda #S_ASC_C
.h0     sta hspr
; ---- el Diablo, abajo, de lado a lado
        ldy dif
        lda pv0
        clc
        adc VDia,y
        sta pv0
        bcc .d9
        lda ea+1
        bne .dl
        inc ex+1
        lda ex+1
        cmp #62
        bcc .d9
        inc ea+1
        bne .d9
.dl     dec ex+1
        lda ex+1
        cmp #17
        bcs .d9
        lda #0
        sta ea+1
.d9     lda #S_DIA_R
        ldx pv2
        cpx #26
        bcs .g1
        lda #S_DIA_A
.g1     ldx pv3
        beq .g2
        dec pv3
        lda #S_DIA_H
.g2     sta eid+1
; ---- su disparo: avisa, y va hacia donde estabas
        lda m1v
        bne .rv
        dec pv2
        lda pv2
        cmp #25
        bne .r1
        lda #FX_WARN
        jsr PlaySfx3
        lda pv2
.r1     cmp #0
        bne .r9
        ldy dif
        lda TDia,y
        sta pv2
        lda ex+1
        clc
        adc #22
        sta m1x
        lda #21
        sta m1row
        lda hbot                ; pendiente en 1/32 de fila por cuadro
        sec
        sbc #17
        sta ea+2
        lda #0
        sta eb+2
        inc m1v
        lda #FX_ESHOT
        jsr PlaySfx3
        jmp .r9
.rv     lda m1x
        clc
        adc #2
        sta m1x
        cmp #147
        bcs .roff
        lda ea+2
        clc
        adc eb+2
        jsr Quinto3
        sty eb+2
        clc
        adc m1row
        sta m1row
        cmp #74
        bcs .roff
        lda m1x
        cmp #126
        bcc .r9
        lda m1row
        sec
        sbc hbot
        cmp #9
        bcs .r9
        jsr Hurt3
.roff   jsr M1Off3
.r9     lda state
        cmp #M_PLAY
        bne .rt
; ---- Michi pasea por la viga; se para antes de lanzar
        lda frame
        and #16
        beq .m1
        lda #1
.m1     ora #S_MICH_A
        sta eid
        lda pv5
        beq .m3
        cmp #22
        bcs .m2
        cmp #20
        bne .m3
        lda #FX_MEOW
        jsr PlaySfx3
        jmp .m3
.m2     lda frame
        lsr
        bcs .m3
        lda ea
        bne .mr
        dec ex
        lda ex
        cmp #37
        bcs .m3
        inc ea
        bne .m3
.mr     inc ex
        lda ex
        cmp #80
        bcc .m3
        lda #0
        sta ea
.m3     lda blv
        beq .nada
        cmp #1
        beq .viene
        jmp .va
.nada   lda pv4                 ; ---- FIRE lanza la que llevas
        beq .s1
        jsr Fuego3
        bcc .rt
        lda #0
        sta pv4
        sta pv7
        lda #2
        sta blv
        lda #10
        sta hst
        lda hx
        sta blx
        lda hbot
        clc
        adc #6
        sta blrow
        lda #44
        sta pv5
        lda #FX_THROW
        jmp PlaySfx3
.s1     lda pv5
        beq .s2
        dec pv5
.rt     rts
.s2     lda #1                  ; ---- alla va, en arco hacia ti
        sta blv
        sta ea
        lda #0
        sta pv7
        lda #10
        sta hst
        lda ex
        clc
        adc #4
        sta blx
        lda #68
        sta blrow
        lda #FX_THROW
        jmp PlaySfx3
.viene  lda frame               ; pixel y medio por cuadro
        lsr
        lda blx
        adc #1
        sta blx
        cmp #148
        bcs .pierde
        jsr Arco3
        bcc .pierde
        lda blx
        cmp #125
        bcc .rt
        lda blrow
        sec
        sbc hbot
        clc
        adc #3
        cmp #16
        bcs .rt
        lda #1
        sta pv4
        lda #FX_PICK
        jsr PlaySfx3
        jmp .boff
.pierde lda #40                 ; se te ha escapado: a esperar otra
        sta pv5
        lda #FX_LEAK
        jsr PlaySfx3
.boff   lda #0
        sta blv
        lda #$FE
        sta blrow
        rts
.va     lda blx                 ; ---- la tuya
        sec
        sbc #2
        sta blx
        cmp #6
        bcc .boff
        jsr Arco3
        bcc .boff
        lda blx                 ; ---- generoso: cuentan cabeza, hombros y la onda expansiva
        sec
        sbc ex+1
        clc
        adc #8
        cmp #48
        bcs .rt2
        sta t0                  ; 0-7 y 40-47: cerca; 8-39 encima
        lda blrow
        cmp #28
        bcs .rt2
        ldx #1
        ldy t0
        cpy #8
        bcc .cer
        cpy #40
        bcs .cer
        cpy #32                 ; por el hombro de este lado, se le deja llegar a la cara
        bcc .cen
        cmp #22
        bcs .rt2
        bcc .da
.cen    cpy #20                 ; la cara, 9 pixeles en el centro
        bcc .da
        cpy #29
        bcs .da
        cmp #19
        bcc .da
        inx                     ; en plena cara: dos
        bne .da
.cer    cmp #12
        bcc .da
.rt2    rts
.da     stx t5
        lda blx
        sta ex+2
        lda blrow
        clc
        adc #3
        sta etop+2
        ldx #2
        jsr Boom3
        lda #24
        sta pv3
        lda #PT_300
        jsr AddPts3
        lda #FX_ROAR
        jsr PlaySfx3
        lda #FX_BIG
        jsr PlaySfx3
        lda #$87
        sta flsh
        lda goal
        sec
        sbc t5
        bcs .g0
        lda #0
.g0     sta goal
        beq .muer
        jmp .boff
.muer   lda #190
        sta pv6
        jsr M1Off3
        jmp .boff

        include "comun3.asm"

        SUBROUTINE
Build   lda inv                 ; la pantalla de entrada ha usado ea y eb para montar textos
        cmp #100
        bne .no1
        lda #0
        ldx #5
.eb     sta ea,x
        dex
        bpl .eb
.no1    jsr Parpa               ; los proyectiles miden una fila: alternando dos se ven el doble de altos
        lda phase               ; ---- barras del panel: lo que falta, de 0 a 8 (tabla por fase y dificultad)
        asl
        asl
        asl
        ora dif
        tay
        lda BarL,y
        sta t0
        lda BarH,y
        sta t1
        ldy goal
        lda (t0),y
        sta pb1                 ; se guardan hasta el panel
        sta pb2
        lda phase               ; fase 4: arriba tu energia, abajo la del Diablo
        cmp #3
        bne .hero
        ldx vida
        lda BarV,x
        sta pb1
.hero   ldx hspr
        lda #PH-1
        sec
        sbc hbot
        sta p0cnt
        lda state               ; parpadea mientras dura la inmunidad
        cmp #M_PLAY
        bne .vis
        lda inv
        and #4
        beq .vis
        lda #200
        sta p0cnt
.vis    lda SprH,x
        sec
        sbc #1
        sta hhm1
        txa
        tay
        lda hbot
        sta t2
        ldx #p0g
        jsr MkPtr
        lda hx
        jsr CalcF
        sta heroCF
; ---- quien se dibuja: el turno cambia cada cuadro, y se salta al que choca con uno ya elegido
        lda phase               ; los trepadores del reactor comparten hueco con el tercer objeto
        cmp #2
        bne .nt
        ldx nuc
        cpx #3
        bcs .nt
        lda eid+2
        cmp #$FF
        beq .tr
        lda frame
        lsr
        bcc .nt
.tr     lda ex+2                ; se guardan y se devuelven al acabar
        pha
        lda etop+2
        pha
        lda eid+2
        pha
        lda #135
        sta ex+2
        lda TrepY,x
        sta etop+2
        clc
        adc #10
        cmp hbot                ; boca abierta si estas cerca
        lda #S_TREP_A
        bcc .t1
        lda frame
        lsr
        lsr
        lsr
        and #1
        clc
        adc #S_TREP_A
.t1     sta eid+2
.nt     lda frame
        and #3
        sta t0
        asl
        adc t0
        sta t5                  ; indice en Turno
        lda #0
        sta t4                  ; elegidos
        lda #3
        sta t3
.o1     ldy t5
        inc t5
        ldx Turno,y
        lda eid,x
        cmp #S_NADA
        bcs .o9                 ; libre o escondido
        ldy t4
.o2     dey
        bmi .o8
        sty t1
        lda ord,y
        tay
        lda etop,x
        cmp etop,y
        bcs .o3
        sty t0                  ; X debajo de Y: etop(x)+alto(y)+2 < etop(y)
        lda eid,y
        tay
        lda SprH,y
        sec
        adc etop,x
        adc #1
        ldy t0
        cmp etop,y
        bcs .o9
        bcc .o4
.o3     sty t0                  ; X encima
        ldy eid,x
        lda SprH,y
        ldy t0
        sec
        adc etop,y
        adc #1
        cmp etop,x
        bcs .o9
.o4     ldy t1
        bpl .o2
.o8     ldy t4
        stx ord,y
        inc t4
.o9     dec t3
        bne .o1
; ---- de arriba abajo
        ldx #1
        stx t1
.s1     ldx t1
        cpx t4
        bcs .s9
        stx t3
.s2     ldx t3
        beq .s8
        ldy ord,x
        lda etop,y
        sta t0
        ldy ord-1,x
        lda etop,y
        cmp t0
        bcs .s8
        lda ord,x
        sta ord-1,x
        tya
        sta ord,x
        dec t3
        jmp .s2
.s8     inc t1
        jmp .s1
.s9     ldx #0                  ; ---- huecos del kernel
.f1     cpx t4
        bcs .fe
        stx t3
        ldy ord,x
        sty t0
        lda etop,y
        sta t2
        clc
        adc #2                  ; fila de recolocacion + fila vacia sobre el objeto
        sta kR,x
        lda eid,y
        tay
        lda SprN,y
        ldy phase
        ora PNus1,y
        sta kN,x
        ldy t0
        lda phase               ; reflejo: los que vienen del oeste (F1) o van al oeste (F2)
        beq .r1
        cmp #3
        beq .r4
        cmp #1
        bne .r9
        lda ev,y
        cmp #3
        beq .rs
        bne .r9
.r4     lda ea,y                ; fase 4: Michi mira hacia donde anda (el resto es simetrico)
        cpy #0
        bne .r9
        cmp #1
        beq .rs
        bne .r9
.r1     lda ea,y
        cmp #3
        bne .r9
.rs     lda kN,x
        ora #8
        sta kN,x
.r9     lda eid,y
        tay
        lda t2
        sec
        sbc SprH,y
        sta kE,x                ; fila inferior - 1
        sta t2
        inc t2
        txa
        asl
        adc #kG
        tax
        jsr MkPtr
        ldy t0
        lda ex,y
        jsr CalcF
        ldx t3
        sta kCF,x
        inx
        bne .f1
.fe     cpx #3
        bcs .fz
        lda #$FE
        sta kR,x
        ldy phase
        lda PNus1,y
        sta kN,x
        inx
        bne .fe
.fz     tsx                     ; hay tres bytes de mas en la pila si se han pintado trepadores
        lda eid+2
        cmp #S_TREP_A
        beq .dv
        cmp #S_TREP_B
        bne .fy
.dv     pla
        sta eid+2
        pla
        sta etop+2
        pla
        sta ex+2
.fy     lda #0
        sta ajus
        ldx #2                  ; los disparos no deben caer en una fila de recolocacion
.z1     lda kR,x
        cmp m0row
        bne .z2
        dec m0row
        inc ajus
.z2     cmp m1row
        bne .z3
        dec m1row
        inc ajus
        inc ajus
.z3     cmp blrow
        bne .z4
        dec blrow
        lda ajus
        ora #4
        sta ajus
.z4     dex
        bpl .z1
        rts
Turno   .byte 0,1,2, 2,1,0, 1,0,2, 2,0,1
TrepY   .byte 36,26,16
PNus1   .byte $00,$20,$30,$30
BarV    .byte $00,$80,$C0,$E0,$F0,$F8,$FC,$FE,$FF

; Y = sprite, t2 = fila inferior, X = puntero de grafico en RAM (el de color va 6 bytes despues)
        SUBROUTINE
MkPtr   lda SprGL,y
        sec
        sbc t2
        sta 0,x
        lda SprGH,y
        sbc #0
        sta 1,x
        lda SprKL,y
        sec
        sbc t2
        sta 6,x
        lda SprKH,y
        sbc #0
        sta 7,x
        rts

        SUBROUTINE
CalcF   ldy phase               ; en el laberinto, x es el pixel exacto (el sprite sale 3 a la derecha)
        dey
        bne .c
        sec
        sbc #3
.c      tay
        lda TabCF,y             ; (ajuste fino << 4) | vueltas de espera
        rts

        include "sprtab.asm"
        include "tablas.asm"
