; Generado por tools/gen_text.py: no editar a mano
FONT                            ; 5 filas por letra, de abajo arriba, repetida en los dos nibbles
        .byte $00,$00,$00,$00,$00  ;  
        .byte $AA,$AA,$EE,$AA,$EE  ; A
        .byte $CC,$AA,$CC,$AA,$CC  ; B
        .byte $EE,$88,$88,$88,$EE  ; C
        .byte $CC,$AA,$AA,$AA,$CC  ; D
        .byte $EE,$88,$CC,$88,$EE  ; E
        .byte $88,$88,$CC,$88,$EE  ; F
        .byte $EE,$AA,$AA,$88,$EE  ; G
        .byte $AA,$AA,$EE,$AA,$AA  ; H
        .byte $EE,$44,$44,$44,$EE  ; I
        .byte $EE,$88,$88,$88,$88  ; L
        .byte $AA,$AA,$EE,$EE,$AA  ; M
        .byte $AA,$AA,$AA,$AA,$CC  ; N
        .byte $EE,$AA,$AA,$AA,$EE  ; O
        .byte $88,$88,$EE,$AA,$EE  ; P
        .byte $AA,$AA,$CC,$AA,$CC  ; R
        .byte $EE,$22,$EE,$88,$EE  ; S
        .byte $44,$44,$44,$44,$EE  ; T
        .byte $EE,$AA,$AA,$AA,$AA  ; U
        .byte $44,$AA,$AA,$AA,$AA  ; V
        .byte $44,$44,$44,$AA,$AA  ; Y
STR                             ; letra*5; bit 7 = ultima
TXELA = 0
        .byte 0,0,0,25,60,0,25,178  ;    EN EL
TXPUL = 8
        .byte 70,90,50,80,5,0,30,90,25,35,193  ; PULSA FUEGO
TXNOR = 19
        .byte 0,0,0,60,65,75,55,5,178  ;    NORMAL
TXAPO = 28
        .byte 0,0,15,65,50,5,70,80,193  ;   COLAPSO
TXF1 = 37
        .byte 0,0,0,30,5,80,25,0,173  ;    FASE I
TXF2 = 46
        .byte 0,0,30,5,80,25,0,45,173  ;   FASE II
TXF3 = 55
        .byte 0,0,30,5,80,25,0,45,45,173  ;   FASE III
TXF4 = 65
        .byte 0,0,30,5,80,25,0,45,223  ;   FASE IV
TXN1 = 74
        .byte 0,50,5,0,85,65,75,75,25,85,133  ;  LA TORRETA
TXN2 = 85
        .byte 0,25,50,0,60,90,15,50,25,193  ;  EL NUCLEO
TXN3 = 95
        .byte 0,25,50,0,75,25,5,15,85,65,203  ;  EL REACTOR
TXN4 = 106
        .byte 25,50,0,20,45,5,10,50,193  ; EL DIABLO
TXGO = 115
        .byte 0,35,5,55,25,0,0,65,95,25,203  ;  GAME  OVER
TXSIN = 126
        .byte 5,0,50,5,0,20,25,75,45,95,133  ; A LA DERIVA
TXT1 = 137
        .byte 60,65,0,20,45,80,70,5,75,25,208  ; NO DISPARES
TXT2 = 148
        .byte 55,45,0,80,45,25,80,85,5,0,60,193  ; MI SIESTA NO
TXT3 = 160
        .byte 60,45,0,90,60,65,0,55,5,208  ; NI UNO MAS
TXT4 = 170
        .byte 85,65,55,5,0,10,65,55,10,133  ; TOMA BOMBA
TXAMA = 180
        .byte 60,5,95,25,0,5,0,80,5,50,95,193  ; NAVE A SALVO
TXTU = 192
        .byte 0,55,45,15,40,45,0,100,0,85,218  ;  MICHI Y TU
TXRON = 203
        .byte 0,0,75,65,60,20,5,128  ;   RONDA 
BMT                             ; pagina, 6 columnas, lineas-1
        .byte >BMDRA,<(BMDRA+0),<(BMDRA+23),<(BMDRA+46),<(BMDRA+69),<(BMDRA+92),<(BMDRA+115),45
        .byte >BMMIC,<(BMMIC+0),<(BMMIC+22),<(BMMIC+44),<(BMMIC+66),<(BMMIC+88),<(BMMIC+110),43
        .byte >BMLOC,<(BMLOC+0),<(BMLOC+7),<(BMLOC+14),<(BMLOC+21),<(BMLOC+28),<(BMLOC+35),13
        .byte >BMESP,<(BMESP+0),<(BMESP+7),<(BMESP+14),<(BMESP+21),<(BMESP+28),<(BMESP+35),13
