#!/usr/bin/env python3
"""Tiempo que sobra (en pasos de 64 ciclos) al terminar la logica y al preparar el cuadro. Compilar con -DDEBUG=1.
uso: STELLA=... tiempos.py rom sym"""
import sys,os,random; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu
e=Emu(*sys.argv[1:3]); random.seed(1)
for i in range(60): e.step()
e.step('F'); e.step()
for p in range(4):
    lo=hi=99; b0=len(e.bad)
    for s in range(6):
        e['flags']=0x80; e['phase']=p; e['ronda']=1+s; e['dif']=min(7,s*2); e['state']=1; e['stmr']=0; k=''
        for i in range(1500):
            if random.random()<.08: k=random.choice(['','U','D','L','R'])
            e.step(k+('F' if i%12<4 else ''))
            if e['state']==2 and i>5:
                a,b=e.ram[0x73],e.ram[0x74]; a=a-256 if a>200 else a; b=b-256 if b>200 else b
                lo=min(lo,a); hi=min(hi,b)
    print(f'fase {p+1}: sobra en la logica {lo}, al preparar {hi}; fuera de 262: {len(e.bad)-b0}')
