#!/usr/bin/env python3
"""Se ven los disparos enemigos? Pinta cada cuadro con y sin disparo y compara.  uso: STELLA=... seven.py fase cuadros"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu; from bot import Bot
from collections import Counter
from PIL import ImageChops
f=int(sys.argv[1])-1; e=Emu(); [e.step() for i in range(60)]
e['startph']=f; e.step('F'); e.step(); b=Bot(12,1,2); e['flags']=128; V=B=0; C=Counter(); W=Counter(); X=Counter(); n=p=0
a,row=('blv','blrow') if f==2 else ('m1v','m1row')
for i in range(int(sys.argv[2])):
    k=b.keys(e)
    if e['state']==2 and e['phase']==f:
        e['goal']=max(e['goal'],8)
        if e[a]:
            n+=not p; s=e.save(); e.step(k,shot=True); A=e.shot(None,(1,1)); sigue=e[a]; e.load(s); e[row]=200; e.step(k,shot=True); Z=e.shot(None,(1,1)); e.load(s)
            bb=ImageChops.difference(A,Z).getbbox()
            if sigue:
                B+=1
                if bb: V+=1; C[A.getpixel((bb[0],bb[1]))]+=1; W[bb[2]-bb[0]]+=1; X[bb[3]-bb[1]]+=1
        p=e[a]
    e.step(k)
print(f'fase {f+1}: {n} disparos, se ven {V} de {B} cuadros; colores {C.most_common(4)}; anchos {W.most_common(3)}; altos {X.most_common(2)}')
