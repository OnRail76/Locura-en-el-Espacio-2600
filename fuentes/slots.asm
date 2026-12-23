; generado por tools/gen_kernel.py
        SUBROUTINE
Gap0
        sta WSYNC
        sta GRP0
        lda c0
        and bwm
        sta COLUP0
        lda m1c                 ; donde no hay objeto, el disparo lleva su propio color
        sta COLUP1
        ldx #$1F                ; ENABL, ENAM1 y ENAM0 con tres PHP
        txs
        cpy blrow
        php
        cpy m1row
        php
        cpy m0row
        php
        lda (pf1p),y
        sta tpf1
        lda (pf2p),y
        sta tpf2
        lda (bkp),y
        sta tbk
        dey
        sta WSYNC
        ldx bkr                 ; COLUBK, o PF0 en el laberinto
        lda tbk
        sta 0,x
        lda tpf1
        sta PF1
        lda tpf2
        sta PF2
        lda kN+0
        sta NUSIZ1
        sta REFP1
        lda hhm1
        dcp p0cnt
        bcs .p1
        lda #0
        beq .q1
.p1    lda (p0c),y
        and bwm
        sta c0
        lda (p0g),y
.q1
        cpy kR+0
        beq Rep0
        cpy #$FF
        bne Gap0
        jmp KernelEnd
        IF ((* + 15) & $FF) >= $FD   ; el bucle de espera no debe cruzar de pagina
        ds 3, $EA
        ENDIF
Rep0    sta WSYNC
        sta GRP0
        lda c0
        sta COLUP0
        lda kCF+0
        sta HMP1
        and #$0F
        tax
.r0     dex
        bne .r0
        sta RESP1
        sta WSYNC
        sta HMOVE
        ldx bkr
        lda (bkp),y
        sta 0,x
        lda (pf1p),y
        sta PF1
        lda (pf2p),y
        sta PF2
        dey
        lda hhm1
        dcp p0cnt
        bcs .p2
        lda #0
        beq .q2
.p2    lda (p0c),y
        sta c0
        lda (p0g),y
.q2
Draw0
        sta WSYNC
        sta GRP0
        lda c0
        and bwm
        sta COLUP0
        lda c1
        and bwm
        sta COLUP1
        ldx #$1F                ; ENABL, ENAM1 y ENAM0 con tres PHP
        txs
        cpy blrow
        php
        cpy m1row
        php
        cpy m0row
        php
        lda (pf1p),y
        sta tpf1
        lda (pf2p),y
        sta tpf2
        lda (bkp),y
        sta tbk
        dey
        sta WSYNC
        ldx bkr                 ; COLUBK, o PF0 en el laberinto
        lda tbk
        sta 0,x
        lda tpf1
        sta PF1
        lda tpf2
        sta PF2
        lda (kK+0),y
        sta c1
        lda (kG+0),y
        sta GRP1
        lda hhm1
        dcp p0cnt
        bcs .p3
        lda #0
        beq .q3
.p3    lda (p0c),y
        sta c0
        lda (p0g),y
.q3
        cpy kE+0
        bne Draw0
Gap1
        sta WSYNC
        sta GRP0
        lda c0
        and bwm
        sta COLUP0
        lda m1c                 ; donde no hay objeto, el disparo lleva su propio color
        sta COLUP1
        ldx #$1F                ; ENABL, ENAM1 y ENAM0 con tres PHP
        txs
        cpy blrow
        php
        cpy m1row
        php
        cpy m0row
        php
        lda (pf1p),y
        sta tpf1
        lda (pf2p),y
        sta tpf2
        lda (bkp),y
        sta tbk
        dey
        sta WSYNC
        ldx bkr                 ; COLUBK, o PF0 en el laberinto
        lda tbk
        sta 0,x
        lda tpf1
        sta PF1
        lda tpf2
        sta PF2
        lda kN+1
        sta NUSIZ1
        sta REFP1
        lda hhm1
        dcp p0cnt
        bcs .p4
        lda #0
        beq .q4
.p4    lda (p0c),y
        and bwm
        sta c0
        lda (p0g),y
.q4
        cpy kR+1
        beq Rep1
        cpy #$FF
        bne Gap1
        jmp KernelEnd
        IF ((* + 15) & $FF) >= $FD   ; el bucle de espera no debe cruzar de pagina
        ds 3, $EA
        ENDIF
Rep1    sta WSYNC
        sta GRP0
        lda c0
        sta COLUP0
        lda kCF+1
        sta HMP1
        and #$0F
        tax
.r1     dex
        bne .r1
        sta RESP1
        sta WSYNC
        sta HMOVE
        ldx bkr
        lda (bkp),y
        sta 0,x
        lda (pf1p),y
        sta PF1
        lda (pf2p),y
        sta PF2
        dey
        lda hhm1
        dcp p0cnt
        bcs .p5
        lda #0
        beq .q5
.p5    lda (p0c),y
        sta c0
        lda (p0g),y
.q5
Draw1
        sta WSYNC
        sta GRP0
        lda c0
        and bwm
        sta COLUP0
        lda c1
        and bwm
        sta COLUP1
        ldx #$1F                ; ENABL, ENAM1 y ENAM0 con tres PHP
        txs
        cpy blrow
        php
        cpy m1row
        php
        cpy m0row
        php
        lda (pf1p),y
        sta tpf1
        lda (pf2p),y
        sta tpf2
        lda (bkp),y
        sta tbk
        dey
        sta WSYNC
        ldx bkr                 ; COLUBK, o PF0 en el laberinto
        lda tbk
        sta 0,x
        lda tpf1
        sta PF1
        lda tpf2
        sta PF2
        lda (kK+2),y
        sta c1
        lda (kG+2),y
        sta GRP1
        lda hhm1
        dcp p0cnt
        bcs .p6
        lda #0
        beq .q6
.p6    lda (p0c),y
        sta c0
        lda (p0g),y
.q6
        cpy kE+1
        bne Draw1
Gap2
        sta WSYNC
        sta GRP0
        lda c0
        and bwm
        sta COLUP0
        lda m1c                 ; donde no hay objeto, el disparo lleva su propio color
        sta COLUP1
        ldx #$1F                ; ENABL, ENAM1 y ENAM0 con tres PHP
        txs
        cpy blrow
        php
        cpy m1row
        php
        cpy m0row
        php
        lda (pf1p),y
        sta tpf1
        lda (pf2p),y
        sta tpf2
        lda (bkp),y
        sta tbk
        dey
        sta WSYNC
        ldx bkr                 ; COLUBK, o PF0 en el laberinto
        lda tbk
        sta 0,x
        lda tpf1
        sta PF1
        lda tpf2
        sta PF2
        lda kN+2
        sta NUSIZ1
        sta REFP1
        lda hhm1
        dcp p0cnt
        bcs .p7
        lda #0
        beq .q7
.p7    lda (p0c),y
        and bwm
        sta c0
        lda (p0g),y
.q7
        cpy kR+2
        beq Rep2
        cpy #$FF
        bne Gap2
        jmp KernelEnd
        IF ((* + 15) & $FF) >= $FD   ; el bucle de espera no debe cruzar de pagina
        ds 3, $EA
        ENDIF
Rep2    sta WSYNC
        sta GRP0
        lda c0
        sta COLUP0
        lda kCF+2
        sta HMP1
        and #$0F
        tax
.r2     dex
        bne .r2
        sta RESP1
        sta WSYNC
        sta HMOVE
        ldx bkr
        lda (bkp),y
        sta 0,x
        lda (pf1p),y
        sta PF1
        lda (pf2p),y
        sta PF2
        dey
        lda hhm1
        dcp p0cnt
        bcs .p8
        lda #0
        beq .q8
.p8    lda (p0c),y
        sta c0
        lda (p0g),y
.q8
Draw2
        sta WSYNC
        sta GRP0
        lda c0
        and bwm
        sta COLUP0
        lda c1
        and bwm
        sta COLUP1
        ldx #$1F                ; ENABL, ENAM1 y ENAM0 con tres PHP
        txs
        cpy blrow
        php
        cpy m1row
        php
        cpy m0row
        php
        lda (pf1p),y
        sta tpf1
        lda (pf2p),y
        sta tpf2
        lda (bkp),y
        sta tbk
        dey
        sta WSYNC
        ldx bkr                 ; COLUBK, o PF0 en el laberinto
        lda tbk
        sta 0,x
        lda tpf1
        sta PF1
        lda tpf2
        sta PF2
        lda (kK+4),y
        sta c1
        lda (kG+4),y
        sta GRP1
        lda hhm1
        dcp p0cnt
        bcs .p9
        lda #0
        beq .q9
.p9    lda (p0c),y
        sta c0
        lda (p0g),y
.q9
        cpy kE+2
        bne Draw2
GapF
        sta WSYNC
        sta GRP0
        lda c0
        and bwm
        sta COLUP0
        lda m1c                 ; donde no hay objeto, el disparo lleva su propio color
        sta COLUP1
        ldx #$1F                ; ENABL, ENAM1 y ENAM0 con tres PHP
        txs
        cpy blrow
        php
        cpy m1row
        php
        cpy m0row
        php
        lda (pf1p),y
        sta tpf1
        lda (pf2p),y
        sta tpf2
        lda (bkp),y
        sta tbk
        dey
        sta WSYNC
        ldx bkr                 ; COLUBK, o PF0 en el laberinto
        lda tbk
        sta 0,x
        lda tpf1
        sta PF1
        lda tpf2
        sta PF2

        lda hhm1
        dcp p0cnt
        bcs .p10
        lda #0
        beq .q10
.p10    lda (p0c),y
        sta c0
        lda (p0g),y
.q10
        cpy #$FF
        bne GapF
        jmp KernelEnd
