#!/usr/bin/env python3
"""Copia al banco 3 (comun3.asm) las rutinas del banco 2 que hay entre ;<COMUN y ;COMUN>, con un 3 al final del nombre."""
import re
t=open('bank2.asm').read(); t=t[t.index(';<COMUN')+7:t.index(';COMUN>')]
n=[x for x in re.findall(r'^([A-Za-z]\w*)',t,re.M)]
for x in n: t=re.sub(r'(?<![\w.$])'+x+r'(?!\w)',x+'3',t)
open('comun3.asm','w').write('; generado por tools/gen_comun.py\n'+t); print('comun:',len(n),'rutinas y tablas')
