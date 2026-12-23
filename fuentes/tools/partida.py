#!/usr/bin/env python3
"""Partidas enteras del jugador automatico.  uso: STELLA=... partida.py [retraso] [error de punteria] [partidas] [ronda max] [0 normal, 1 Colapso]"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu; from bot import Bot
a=[float(x) for x in sys.argv[1:]]; a+=[0,0,5,4,0][len(a):]; e=Emu()
for i in range(60): e.step()
ini=e.save(); fin=[]
for s in range(int(a[2])):
    e.load(ini); [e.step() for i in range(1+s*7)]
    if a[4]: e['flags']=1
    b=Bot(int(a[0]),a[1],s); e.step('F'); reg={}; pre=0; t=0; dan={}
    for i in range(60*60*25):
        e.step(b.keys(e)); st=e['state']; p=(e['ronda'],e['phase'])
        if st==2: t+=1
        if st==4 and pre!=4: reg[p]=(round(t/60),{0:3,1:3,2:3,3:5}[p[1]]-e['vida'],3-e['nuc'] if p[1] in(1,2) else 0); t=0
        if st==5 or (st==6 and e['ronda']>=a[3]): break
        pre=st
    print(flush=True,end='') or print(f"partida {s}: {'cae en' if st==5 else 'llega a'} ronda {e['ronda']:x} fase {e['phase']+1}, {e['score']:02X}{e['score',1]:02X}{e['score',2]:02X}",' '.join(f'{r}.{f+1}:{x[0]}s-{x[1]}'+(f'/{x[2]}' if f in(1,2) else '') for (r,f),x in reg.items()))
print('fuera de 262:',len(e.bad))
