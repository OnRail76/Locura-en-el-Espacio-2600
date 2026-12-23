#!/usr/bin/env python3
"""Genera gfx.asm, pf.asm y sprtab.asm (banco 1), rutas.asm (banco 2) y tipos.asm (numeros de sprite)."""
import sys, os
from collections import deque
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sprites_def import *
PH = 78
out = lambda p, s: open(p, 'w').write(s)
bits = lambda p: int(''.join('1' if c == '#' else '0' for c in p), 2)
B = lambda v: "        .byte " + ",".join(f"${x:02X}" for x in v)
# ---------------- sprites: de abajo arriba, con un 0 delante. Los dibujos y colores repetidos se comparten
order = list(SPR); g = ["; generado por tools/gen_gfx.py"]; k = []; sg = {}; sk = {}
for n in sorted(order, key=lambda n: -len(SPR[n])):
    rows = SPR[n][::-1]; b = tuple(bits(p) for p, c in rows); c = tuple(C[x] for p, x in rows)
    pre = next((q for q in sg if len(q) > len(b) and q[:len(b)] == b), None); b = pre or b
    if b in sg: g.append(f"G_{n} = G_{sg[b]}")
    else: sg[b] = n; g += [f"        .byte 0\nG_{n}", B(b)]
    pre = next((q for q in sk if len(q) > len(c) and q[:len(c)] == c), None); c = pre or c
    if c in sk: k.append(f"K_{n} = K_{sk[c]}")
    else: sk[c] = n; k += [f"        .byte 0\nK_{n}", B(c)]
# ---------------- cifras e iconos
digs = ["###|# #|# #|# #|###"," # |## | # | # |###","###|  #|###|#  |###","###|  #| ##|  #|###","# #|# #|###|  #|  #",
        "###|#  |###|  #|###","###|#  |###|# #|###","###|  #|  #| # | # ","###|# #|###|# #|###","###|# #|###|  #|###"]
f = ["        IF (* & $FF) > 206", "        ALIGN 256", "        ENDIF", "DIGITS"]
for d in digs: f.append(B([int(r.replace('#','1').replace(' ','0'),2)<<3 for r in d.split('|')[::-1]]))
f.append("DigL    .byte " + ",".join(f"<(DIGITS+{5*i})" for i in range(10)))
ico = lambda n, t: f.append(f"{n}") or f.append(B([bits(p) for p in t.split()[::-1]]))
f += ["        IF (* & $FF) > 192", "        ALIGN 256", "        ENDIF"]
ico('IcTorr', "...##... ...##... .#.##.#. .######. ######## ######## .######. ........")
ico('IcTraje',"...##... ..####.. .######. ##.##.## ######## ..####.. ..#..#.. .##..##.")
ico('IcAsc',  "...##... ..####.. ...##... .######. ...##... ..#..#.. ######## ........")
ico('IcReac', "........ .######. ##.##.## #.####.# #.####.# ##.##.## .######. ........")
ico('IcNuc',  "........ ..####.. ##.##.## ##.##.## .######. ..####.. .######. ........")
ico('IcBomba',"......#. ....##.. ..####.. .######. .######. .######. ..####.. ........")
ico('IcMichi',"##....## ###..### ######## ##.##.## ######## ###..### .######. ..####..")
f.append("IcNada"); f.append(B([0]*8))
# ---------------- playfield y fondo por fila (indice = fila, 0 = abajo). Fila del laberinto r: 3+8*(8-r)
def fila(r):                                   # laberinto: celda de la fila de pantalla r, o None (muro)
    return 8 - (r-3)//8 if 3 <= r < 75 else None
def lab(m):
    p0, p1, p2 = [0]*PH, [0]*PH, [0]*PH
    for r in range(PH):
        q = fila(r); s = '#'*10 if q is None else MAPAS[m][q][:10]
        if q is None and r < 3: s = '#'*10
        w = [ch == '#' for ch in s for _ in (0, 1)]              # 20 bits de playfield
        p0[r] = sum(16 << i for i in range(4) if w[i])
        p1[r] = sum(128 >> i for i in range(8) if w[4+i])
        p2[r] = sum(1 << i for i in range(8) if w[12+i])
    return p0, p1, p2
def estacion():                                # cuatro pasillos en cruz: 24 pixeles de ancho, 16 filas de alto
    a, b = [0]*PH, [0]*PH
    for r in range(8, 76):
        d = r-31 if r > 38 else 46-r                             # distancia al pasillo horizontal
        if 31 <= r <= 46: continue
        q = r-47 if r > 46 else 30-r                             # 0 = pared del pasillo
        a[r], b[r] = 0x00, 0x18
        if q < 2: a[r], b[r] = 0xFF, 0x1F
        elif q in (4, 5): a[r] = 0x66; b[r] = 0x18
        elif q in (8, 9): a[r], b[r] = 0x3F, 0x1F
        elif q > 9: a[r] = 0x20 if q % 4 < 2 else 0x00
        if q in (18, 19): a[r], b[r] = 0x3F, 0x1F
        if q > 19: a[r] = 0x00
    return a, b
BK1 = [0x9A,0x98,0x96,0x94,0x92,0x84,0x82,0x80] + [0]*(PH-8)      # el planeta, abajo
for r in (31, 46): BK1[r] = 0x90
def reactor(peine):
    a, b = [0]*PH, [0]*PH
    for r in range(0, 7): a[r] = b[r] = [0xFF, 0xFF, 0x99, 0x99, 0x99, 0xFF, 0x66][r]
    return a, b
BK3 = [0xC6,0xC6,0xC4,0xC4,0xC4,0xC2,0xC2,0xC2,0xC0,0xC0,0xD0] + [0x00]*(PH-11)
for r in (30, 31, 52, 53): BK3[r] = 0x02
BK4 = [0x46,0x46,0x44,0x44,0x42,0x42,0x40,0x40,0x50,0x50,0x60] + [0x00]*(PH-11)
for r, v in ((62,0x22),(63,0x28),(64,0x2C),(65,0x26)): BK4[r] = v      # la viga de Michi
P3 = reactor(0); E1 = estacion()
L = [lab(m) for m in range(3)]
tabs = {'BK1': BK1, 'BK3': BK3, 'BK4': BK4, 'PFA1': E1[0], 'PFB1': E1[1], 'PFA3': P3[0], 'PFB3': P3[1]}
for m in range(3):
    for n, t in zip('ZAB', L[m]): tabs[f'LAB{n}{m}'] = t
pf = ["; generado por tools/gen_gfx.py (las tablas iguales se comparten y se solapan por los extremos)"]
flat = []; pos = {}
def mete(n, t):
    for i in range(len(flat)-PH+1):
        if flat[i:i+PH] == t: pos[n] = i; return
    for ov in range(PH-1, -1, -1):
        if ov == 0 or flat[-ov:] == t[:ov]:
            pos[n] = len(flat)-ov; flat.extend(t[ov:]); return
for n in ['BK4','BK1','BK3','PFA3','PFB3','PFA1','PFB1']+[f'LAB{n}{m}' for n in 'ZAB' for m in range(3)]: mete(n, tabs[n])
mete('NEGRO', [0]*PH)
pf.append("PFBASE"); pf += [B(flat[i:i+26]) for i in range(0, len(flat), 26)]
pf += [f"{n} = PFBASE+{i}" for n, i in pos.items()]
out('pf.asm', "\n".join(pf) + "\n"); out('gfx.asm', "\n".join(g + k + f) + "\n")
# ---------------- rutas: por celda de la mitad izquierda, alto = salidas, bajo = mejores caminos al nucleo. N=1 E=2 S=4 O=8
D = [(-1, 0), (0, 1), (1, 0), (0, -1)]
ru = ["; generado por tools/gen_gfx.py: rutas de los tres laberintos. 0 = muro, $0F = nucleo. Primera fila, la de abajo"]
tx = []; ty = []
for m, M in enumerate(MAPAS):
    dist = {(8, 9): 0, (8, 10): 0}; q = deque(dist)
    while q:
        r, c = q.popleft()
        for dr, dc in D:
            n = (r+dr, c+dc)
            if 0 <= n[0] < 9 and M[n[0]][n[1]] != '#' and n not in dist: dist[n] = dist[(r, c)]+1; q.append(n)
    assert all(M[r][c] == '#' or (r, c) in dist for r in range(9) for c in range(20))
    ru.append(f"RUTA{m}")
    for r in range(8, -1, -1):
        v = []
        for c in range(10):
            if M[r][c] == '#': v.append(0); continue
            if M[r][c] == 'C': v.append(0x0F); continue
            hi = lo = 0
            for i, (dr, dc) in enumerate(D):
                n = (r+dr, c+dc)
                if n in dist:
                    if M[n[0]][n[1]] != 'C': hi |= 1 << i
                    if dist[n] < dist[(r, c)]: lo |= 1 << i
            v.append(hi << 4 | lo)
        ru.append(B(v))
# trampillas: por parejas simetricas; las dos de arriba, las dos de media altura y las dos de abajo
    e = MAPAS[m][0].index('E'); T = [(0, e)]
    for filas in ((3, 4, 5), (7, 6)):
        c = [(abs(dist[(r, c)]-9), c, r) for r in filas for c in range(1, 6) if (r, c) in dist and dist[(r, c)] >= 7]
        T.append(min(c)[::-1][:2])
    for r, c in T: tx += [c*8, (19-c)*8]; ty += [3+8*(8-r)+6]*2
    print(f'laberinto {m+1}: trampillas', T, 'a', [dist[t] for t in T], 'casillas del nucleo')
ru += ["TraX" + B(tx)[7:].replace("  .byte"," .byte"), "TraY" + B(ty)[7:]]
out('rutas.asm', "\n".join(ru) + "\n")
# ---------------- tabla de sprites
t = []
for nm, e in (('SprGL','<G_'),('SprGH','>G_'),('SprKL','<K_'),('SprKH','>K_')):
    t.append(f"{nm}"); t += ["        .byte " + ",".join(e+n for n in order[i:i+12]) for i in range(0, len(order), 12)]
t += ["SprH", B([len(SPR[n]) for n in order]), "SprN", B([WIDE.get(n, 0) for n in order])]
out('sprtab.asm', "\n".join(t) + "\n")
def cf(x):                                     # espera y ajuste fino para RESP0/RESP1 en mitad de la zona
    a, y = max(0, x-6), 0
    while a >= 0: a -= 15; y += 1
    return ((a & 255 ^ 7) << 4 & 0xF0) | y
o = ["; generado por tools/gen_gfx.py", "TabCF"] + [B([cf(x) for x in range(i, i+16)]) for i in range(0, 160, 16)]
bar = [0x00, 0x80, 0xC0, 0xE0, 0xF0, 0xF8, 0xFC, 0xFE, 0xFF]; ref = []
for p, (m, d) in enumerate([(8, 2), (12, 3), (20, 4), (6, 1)]):
    for q in range(8):
        M = min(10, m+d*q) if p == 3 else m+d*q; ref.append(f"Bar{p}{q}"); o += [ref[-1], B([bar[-(-8*v//M)] for v in range(M+1)])]
o += ["BarL    .byte " + ",".join("<"+x for x in ref), "BarH    .byte " + ",".join(">"+x for x in ref)]
out('tablas.asm', "\n".join(o) + "\n")
out('tipos.asm', "; generado por tools/gen_gfx.py\n" + "\n".join(f"S_{n} = {i}" for i, n in enumerate(order)) + "\n")
print(len(order), "sprites;", len(flat), "bytes de escenarios")
