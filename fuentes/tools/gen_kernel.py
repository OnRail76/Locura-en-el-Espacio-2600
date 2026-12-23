#!/usr/bin/env python3
"""Genera slots.asm: los bucles de los 3 huecos del kernel multiplexado (desenrollados)."""
uid = [0]
def p0(filtra=False):
    uid[0] += 1; u = uid[0]; F = '\n        and bwm' if filtra else ''
    return f"""        lda hhm1
        dcp p0cnt
        bcs .p{u}
        lda #0
        beq .q{u}
.p{u}    lda (p0c),y{F}
        sta c0
        lda (p0g),y
.q{u}"""
def line1(colup1):
    s = "        sta WSYNC\n        sta GRP0\n        lda c0\n        and bwm\n        sta COLUP0\n"
    if colup1: s += "        lda c1\n        and bwm\n        sta COLUP1\n"
    else: s += "        lda m1c                 ; donde no hay objeto, el disparo lleva su propio color\n        sta COLUP1\n"
    return s + """        ldx #$1F                ; ENABL, ENAM1 y ENAM0 con tres PHP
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
"""
o = ["; generado por tools/gen_kernel.py", "        SUBROUTINE"]
for k in range(3):
    o.append(f"Gap{k}\n{line1(False)}        lda kN+{k}\n        sta NUSIZ1\n        sta REFP1")
    o.append(p0(True))
    o.append(f"        cpy kR+{k}\n        beq Rep{k}\n        cpy #$FF\n        bne Gap{k}\n        jmp KernelEnd")
    o.append(f"""        IF ((* + 15) & $FF) >= $FD   ; el bucle de espera no debe cruzar de pagina
        ds 3, $EA
        ENDIF
Rep{k}    sta WSYNC
        sta GRP0
        lda c0
        sta COLUP0
        lda kCF+{k}
        sta HMP1
        and #$0F
        tax
.r{k}     dex
        bne .r{k}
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
        dey""")
    o.append(p0()); o.append(f"Draw{k}\n{line1(True)}        lda (kK+{2*k}),y\n        sta c1\n        lda (kG+{2*k}),y\n        sta GRP1")
    o.append(p0()); o.append(f"        cpy kE+{k}\n        bne Draw{k}")
o.append("GapF\n" + line1(False)); o.append(p0()); o.append("        cpy #$FF\n        bne GapF\n        jmp KernelEnd")
open('slots.asm', 'w').write("\n".join(o) + "\n")
