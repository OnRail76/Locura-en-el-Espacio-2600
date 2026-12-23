; ============================================================
; LOCURA EN EL ESPACIO  -  Atari 2600, 16 KB F6, NTSC
;   banco 0: pantallas de texto y sonido
;   banco 1: cuadro de juego (kernel multiplexado) y graficos
;   banco 2: logica de las pantallas y de las 4 fases
;   banco 3: preparar cada cuadro y el principio de cada fase
; ============================================================
        processor 6502
        include "vcs.h"
        include "tipos.asm"

PH      = 78            ; filas de la zona de juego (2 lineas cada una)
VBT     = 42            ; INTIM llega a 0 en el ciclo 40 de una linea...
OST     = 32            ; ...y aqui en el 8: lejos de los bordes
M_TITLE = 0
M_INTRO = 1
M_PLAY  = 2
M_DEAD  = 3
M_CLEAR = 4
M_OVER  = 5
M_WIN   = 6
SINC    = 176           ; marca del reloj en las entradas de fase
; efectos: canal 0
FX_TICK  = 1
FX_SHOT  = 2
FX_BOOM  = 3
FX_HIT   = 4
FX_LEAK  = 5
FX_CLANK = 6
FX_PICK  = 7
FX_THROW = 8
FX_ESHOT = 9
FX_DEAD  = 10           ; desde aqui no se interrumpen
FX_GOOD  = 11
FX_BIG   = 12
FX_WIN   = 13
; canal 1
FX_ALERT = 14
FX_ROAR  = 15
FX_MEOW  = 16
FX_WARN  = 17

CX      = 73            ; fase 1: la torreta en el centro
CB      = 35
YB      = 3             ; fase 2: fila de abajo del laberinto
JR      = $80
JL      = $40
JD      = $20
JU      = $10
; sucesos que dan puntos (indice de PtHi / PtLo)
PT_100  = 0
PT_150  = 1
PT_175  = 2
PT_225  = 3
PT_250  = 4
PT_500  = 5
PT_1000 = 6
PT_300  = 7
PT_1500 = 8

        SEG.U vars
        ORG $80
frame   ds 1
rnd     ds 1
state   ds 1
stmr    ds 1
phase   ds 1            ; 0-3
ronda   ds 1            ; BCD, 1-99
dif     ds 1            ; 0-7: ronda-1 (+3 en Colapso), con tope
score   ds 3            ; BCD, byte alto primero
joyp    ds 1            ; mando, bits 7-4 = R L D U
btnp    ds 1            ; bit 7 fuego del cuadro anterior
fbuf    ds 1            ; memoria del boton
flags   ds 1            ; 7 invencible, 6 SELECT pulsado, 5 Michi a bordo, 4 ha salido el gordo, 3 pausa, 0 Colapso
goal    ds 1            ; lo que falta de la fase
vida    ds 1            ; casco, traje, toques o energia
nuc     ds 1            ; nucleo (fase 2) o fugas que aguanta el reactor (fase 3)
startph ds 1            ; fase de salida (solo con el truco)
inv     ds 1
flsh    ds 1            ; destello del escenario: rojo, o con el bit 7, explosion y temblor
hx      ds 1
hbot    ds 1            ; fila de abajo
hst     ds 1
hcnt    ds 1
hdir    ds 1            ; REFP0
hspr    ds 1
ex      ds 3            ; objetos de P1
etop    ds 3
eid     ds 3            ; sprite; $FF = libre
ev      ds 3            ; fraccion, direccion (F2) o reloj de la explosion
m0x     ds 1
m0row   ds 1
m0v     ds 1
m1x     ds 1
m1row   ds 1
m1v     ds 1
blx     ds 1
blrow   ds 1
blv     ds 1
pv0     ds 1            ; variables de cada fase
pv1     ds 1
pv2     ds 1
pv3     ds 1
pv4     ds 1
pv5     ds 1
pv6     ds 1
pv7     ds 1            ; laberinto, 0-2
ajus    ds 1            ; proyectiles bajados una fila para esquivar la recolocacion: 1 M0, 2 M1, 4 bola
pb1     ds 1            ; barras del panel
pb2     ds 1
bwm     ds 1            ; $FF color, $0F blanco y negro
mstep   ds 1
; --- p0c = p0g + 6, kK = kG + 6 (los usa MkPtr)
p0g     ds 2
p0cnt   ds 1
hhm1    ds 1
heroCF  ds 1
mtm     ds 1
p0c     ds 2
sfx     ds 2
sfxt    ds 2
ea      ds 3            ; sector (F1) o tipo (F3)
eb      ds 3            ; distancia (F1) o espera (F3)
kR      ds 3
kE      ds 3
kCF     ds 3
kN      ds 3
kG      ds 6
kK      ds 6
U       ds 14           ; punteros de 48 px / punteros de fondo / temporales de la logica
FINRAM
sp      = U
tmpcnt  = U+12
tmp48   = U+13
pf1p    = U
pf2p    = U+2
bkp     = U+4
c0      = U+6
c1      = U+7
tbk     = U+8
tpf1    = U+9
tpf2    = U+10
m1c     = U+13          ; color del disparo enemigo (durante el kernel)
bkr     = U+11          ; registro que recibe la tabla de fondo: COLUBK o PF0
t0      = U
t1      = U+1
t2      = U+2
t3      = U+3
ord     = U+4
t4      = U+8
t5      = U+9
mp      = U+10          ; puntero a la tabla de rutas
cheat   = goal          ; en el titulo
buf     = ea            ; 30 bytes para montar textos (pantallas)
z1      = p0cnt         ; temporales de las pantallas y del sonido
z2      = hhm1
zn      = heroCF
        ECHO "RAM usada:",(FINRAM-$80)d," libres para pila:",($100-FINRAM)d

; bancos F6: 0 = $FFF6, 1 = $FFF7, 2 = $FFF8, 3 = $FFF9
        MAC COMMON              ; identico en los cuatro bancos, siempre en $FFA0
Reset{1} sei
        cld
        ldx #$FF
        txs
        sta $FFF6
        jmp Boot
CallLogic{1}
        sta $FFF8
        jsr Logic
        sta $FFF7
        rts
CallSound{1}
        sta $FFF6
        jsr Sound
        sta $FFF7
        rts
CallScr{1}
        sta $FFF8
        jsr ScrLogic
        sta $FFF6
        rts
CallBuild{1}
        sta $FFF9
        jsr Build
        sta $FFF7
        rts
CallInit{1}
        sta $FFF6
        jsr InitPhase
        sta $FFF8
        rts
CallB3{1}
        sta $FFF9
        jsr B3Upd
        sta $FFF8
        rts
GoGame{1} sta $FFF7
        jmp EnGame
GoScreen{1}
        sta $FFF6
        jmp ScreenLoop
        ENDM
        MAC BANCO               ; numero, principio en la ROM
        ORG {2}+$FA0
        RORG $FFA0
        COMMON {1}
        ORG {2}+$FFC
        RORG $FFFC
        .word Reset{1},Reset{1}
        ENDM

        SEG code
        ORG $1000
        RORG $F000
        include "bank0.asm"
        ECHO "Banco 0 (pantallas y sonido) libre:",($FFA0-*)d
        BANCO 0,$1000

        ORG $2000
        RORG $F000
        include "bank1.asm"
        ECHO "Banco 1 (cuadro de juego) libre:",($FFA0-*)d
        BANCO 1,$2000

        ORG $3000
        RORG $F000
        include "bank2.asm"
        ECHO "Banco 2 (logica) libre:",($FFA0-*)d
        BANCO 2,$3000

        ORG $4000
        RORG $F000
        include "bank3.asm"
        ECHO "Banco 3 (preparar) libre:",($FFA0-*)d
        BANCO 3,$4000
CallLogic = CallLogic0
CallSound = CallSound0
CallBuild = CallBuild0
CallInit  = CallInit0
CallB3    = CallB30
CallScr   = CallScr0
GoGame    = GoGame0
GoScreen  = GoScreen0
