; texto de 48 px: X = lineas-1, punteros en sp
        SUBROUTINE
Text48  stx tmpcnt
        sta WSYNC
        ldx #11
.w      dex
        bne .w
        nop
        nop
        nop
.tl     lda tmpcnt                  ; 76 ciclos exactos por linea
        lsr
        tay
        lda (sp),y
        sta GRP0
        lda (sp+2),y
        sta GRP1
        lda (sp+4),y
        sta GRP0
        lda (sp+6),y
        sta tmp48
        lda (sp+8),y
        tax
        lda (sp+10),y
        tay
        lda tmp48
        sta GRP1
        stx GRP0
        sty GRP1
        sta GRP0
        dec tmpcnt
        bpl .tl
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        rts
