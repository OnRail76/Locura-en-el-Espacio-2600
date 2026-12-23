#!/usr/bin/env python3
"""Una fase suelta, muchas veces: que quita traje y nucleo.  uso: STELLA=... fase.py fase retraso punteria dificultad veces"""
import sys,os,collections; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu; from bot import Bot
f,r,p,d,n=map(int,sys.argv[1:6]); f-=1; e=Emu(); C=collections.Counter(); segs=[]
for i in range(60): e.step()
for s in range(n):
    e.step('T'); [e.step() for i in range(25+s*3)]; e['startph']=f; e.step('F'); e.step(); e['ronda']=int(sys.argv[6]) if len(sys.argv)>6 else 1+s%3; e['dif']=d; b=Bot(r,p,s); v=[3,3,3,5][f]; nu=3; m=0; T=0
    for i in range(60*90):
        m=e['m1v']; e.step(b.keys(e)); T+=e['state']==2
        if e['state']!=2:
            if e['state'] in(3,4): C['gana' if e['state']==4 else 'pierde']+=1; segs.append(round(T/60)); break
            continue
        if e['vida']<v: C['disparo' if m and not e['m1v'] else 'contacto']+=1; v=e['vida']
        v=max(v,e['vida'])
        if e['nuc']<nu: C['nucleo/fuga']+=1; nu=e['nuc']
print(f'fase {f+1}, retraso {r}, dificultad {d}, {n} veces:',dict(C),'segundos',segs,' fuera de 262:',len(e.bad))
