#!/usr/bin/env python3
"""262 lineas con mandos al azar, saltando de fase, ronda y situacion. Vigila tambien la pila.
uso: STELLA=... estres.py semilla cuadros"""
import sys,os,random,collections; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu
seed,n=int(sys.argv[1]),int(sys.argv[2]); random.seed(seed); e=Emu(); k=''; bad=collections.Counter(); ex={}
for i in range(60): e.step()
fin=e.sym['FINRAM']-0x80; pila=0; sal=0
def fase(p):                                    # por el camino normal: desde el titulo, con la fase de salida elegida
    global sal
    e.step('T'); 
    for j in range(25): e.step('T' if j<3 else '')
    e['startph']=p; e.step('F'); e.step(); e['dif']=random.randrange(8); e['ronda']=random.choice([1,2,3,8,0x10,0x99])
    if random.random()<.3: e['flags']|=128
    e['stmr']=1
for i in range(n):
    if i%1500==0: fase((i//1500)%4)
    if i%1500 in (700,1100) and e['state']==2:
        r=random.random()
        if r<.3: e['goal']=1
        elif r<.5: e['vida']=1
        elif r<.7 and e['phase']==1: e['nuc']=1
    if random.random()<.08: k=random.choice(['','U','D','L','R','UR','DL','UL','DR'])+random.choice(['','F','F'])
    if i%4<2: k2=k.replace('F','')
    else: k2=k
    x=k2+('b' if (i//3000)%2 else 'c')
    if random.random()<.0002: x+='T'
    if random.random()<.0005: x+='S'
    for j in range(fin,fin+6): e.ram[j]=0xA5
    pre=(e['phase'],e['state']); l=e.step(x)
    pila=max(pila,sum(e.ram[j]!=0xA5 for j in range(fin,fin+6)))
    if l!=262: bad[pre+(l,)]+=1; ex.setdefault(pre,(i,[e['ex',j] for j in range(3)],[e['etop',j] for j in range(3)],e['hx'],e['hbot'],e['m0row'],e['m1row']))
print(f'semilla {seed}: {n} cuadros, fuera de 262: {sum(bad.values())}, bytes de pila sin usar: {6-pila} de 6'); [print(a,c,ex.get(a[:-1])) for a,c in bad.most_common(8)]
sys.exit(3 if bad or pila==6 else 0)
