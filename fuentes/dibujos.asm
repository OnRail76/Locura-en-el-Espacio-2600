; Generado por tools/gen_text.py: ninguna columna puede cruzar pagina
BMMIC
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $1E,$0E,$0F,$0F,$0F,$0F,$07,$07,$03,$01,$07,$1F,$0F,$1F,$1C,$1C,$1F,$1F,$0F,$0F,$0E,$0C
        .byte $F7,$F7,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$E7,$DB,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FE,$F8,$E0,$80,$E0,$F8,$F0,$F8,$38,$38,$F8,$F8,$F0,$F0,$70,$30
        .byte $FF,$FF,$FF,$FF,$E0,$80,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $80,$E0,$F0,$F8,$F0,$78,$38,$38,$78,$70,$E0,$E0,$EC,$FC,$78,$00,$00,$00,$00,$00,$00,$00
BMLOC
        .byte $FE,$C0,$C0,$C0,$C0,$C0,$C0
        .byte $7C,$C6,$C6,$C6,$C6,$C6,$7C
        .byte $7E,$C0,$C0,$C0,$C0,$C0,$7E
        .byte $7C,$C6,$C6,$C6,$C6,$C6,$C6
        .byte $C6,$CC,$D8,$FC,$C6,$C6,$FC
        .byte $C6,$C6,$C6,$FE,$C6,$C6,$7C
BMESP
        .byte $3F,$30,$30,$3E,$30,$30,$3F
        .byte $7C,$06,$06,$3C,$60,$60,$3E
        .byte $C1,$C1,$C1,$F9,$CD,$CD,$F8
        .byte $99,$9B,$9B,$FB,$9B,$9B,$F1
        .byte $F6,$06,$06,$06,$06,$06,$F6
        .byte $78,$CC,$CC,$CC,$CC,$CC,$78
        ALIGN 256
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
        ALIGN 256
BMDRA
        .byte $00,$00,$00,$00,$00,$00,$00,$01,$01,$03,$07,$0F,$0E,$0E,$0F,$0F,$1F,$1F,$3F,$3C,$70,$60,$C0
        .byte $00,$07,$1F,$3F,$7C,$70,$E2,$C7,$EF,$FF,$C3,$07,$0F,$1F,$FF,$FF,$FF,$F8,$80,$00,$00,$00,$00
        .byte $FF,$FF,$FF,$5D,$89,$01,$19,$3F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$1F,$00,$00,$00,$00,$00
        .byte $FF,$FF,$FF,$BA,$91,$80,$98,$FC,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$00,$00,$00,$00
        .byte $00,$E0,$F8,$FC,$3E,$0E,$47,$E3,$F7,$FF,$C3,$E0,$F0,$F8,$FF,$FF,$FF,$1F,$01,$00,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$80,$80,$C0,$E0,$F0,$70,$70,$F0,$F0,$F8,$F8,$FC,$3C,$0E,$06,$03
