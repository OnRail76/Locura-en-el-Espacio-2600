#!/usr/bin/env python3
"""Fase 2 sin moverse de un rincon: gira y dispara al que se ponga en linea. Deberia perder casi siempre.
uso: STELLA=... plantado.py ronda dificultad"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu; from bot import S,D; from sprites_def import MAPAS
ro,di=int(sys.argv[1]),int(sys.argv[2]); e=Emu(); [e.step() for i in range(60)]; M=MAPAS[ro-1]
muro=lambda r,c: not(0<=r<9 and 0<=c<20) or M[r][c] in '#C'
sit=[(r,c) for r in range(9) for c in range(10) if not muro(r,c)]; res=[]
for r,c in sit[::3]:
    e.step('T'); [e.step() for i in range(25)]; e['startph']=1; e.step('F'); e.step(); e['ronda']=ro; e['dif']=di; e['stmr']=0; e.step(); e.step(); x,y=c*8,3+8*(8-r); e['hx']=x; e['hbot']=y
    for i in range(3600):
        k=''
        for j in (0,1):
            if e['eid',j]<S['BOOM_A']:
                t=(8-(e['etop',j]-6-3+4)//8,(e['ex',j]+4)//8)
                for q,(dr,dc) in D.items():
                    a,b=r,c
                    while not muro(a+dr,b+dc):
                        a+=dr;b+=dc
                        if (a,b)==t: k=q
        e['hx']=x; e['hbot']=y; e.step(k+('F' if i%6<2 else ''))
        if e['state']!=2: break
    res.append((r,c,'gana' if e['state']==4 else 'pierde' if e['state'] in(3,5) else 'sigue'))
print(f'ronda {ro}:',sum(q[2]=='gana' for q in res),'sitios de',len(res),'en los que ganaria plantado',[q[:2] for q in res if q[2]=='gana'],' fuera de 262:',len(e.bad))
