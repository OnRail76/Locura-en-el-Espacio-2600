#!/usr/bin/env python3
"""Capturas de cada pantalla.  uso: STELLA=... capturas.py carpeta"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu; from bot import Bot,S
from PIL import Image
out=sys.argv[1]; os.makedirs(out,exist_ok=True); e=Emu(); L=[]; b=Bot(6,1,3)
def go(n,k=''):
    for i in range(n): e.step(k)
def sh(n,k=''): e.step(k,shot=True); e.shot(None,(5,3)).save(f'{out}/{n}.png'); L.append(n)
SC=[(0,0),(0x31,0x50),(0x56,0x50),(0x92,0x75)]
def ph(p,ro=1,salta=True,inm=1,**kw):
    b.q=[]; b.rg.seed(3)
    if e['state']!=0: go(3,'T'); go(3)
    e['flags']=128 if inm else 0; e['startph']=p; go(17); go(2,'F'); e['ronda']=ro; e['startph']=0; e['score',1],e['score',2]=SC[p]
    if salta: e['stmr']=0; go(4); e['inv']=0
    for a,c in kw.items(): e[a]=c
def hasta(cond,n=3000,extra=''):
    for i in range(n):
        e.step(b.keys(e)+extra)
        if cond(): return
    print('no llega',L[-1])
viv=lambda:sum(e['eid',j]<S['BOOM_A'] for j in range(3))
go(40)
while e['frame']&0x40: go(1)
go(3); sh('01_titulo'); go(3,'S')
while not e['frame']&0x40: go(1)
go(3); sh('02_colapso'); go(3,'S'); go(5)
ph(0,salta=False); go(20); sh('03_ronda'); go(70); sh('04_fase1')
def est(L):
    for j,(k,p,d) in enumerate(L): e['eid',j]=S[k]; e['ea',j]=p; e['eb',j]=d; e['ev',j]=0; e['ex',j]=73; e['etop',j]=70-j*15
ph(0,pv0=250,goal=6); est([('GATO_A',0,30),('MINA_A',0,58),('MINR_A',1,60)]); go(3,'R'); go(3,'RF'); go(3); sh('05_torreta')
go(5); e['frame']=(e['frame']&252); go(1); sh('06_tocha')
ph(0,goal=1,pv0=3); go(70); sh('07_michi')
ph(1,salta=False); go(90); sh('08_fase2')
for r,n,k in((1,210,'L'),(2,200,'R'),(3,190,'L')):
    ph(1,r); go(40,k); go(n-40); e['goal']=9; go((-e['frame'])%4); sh(f'{8+r:02d}_laberinto{r}')
ph(1,pv2=250,hx=88,hbot=11); e['eid']=S['TAN_E']; e['ea']=3; e['ex']=66; e['etop']=17; e['ev']=1; e['hdir']=8; e['hst']=3; e['eid',1]=S['INV_VA']; e['ea',1]=0; e['ex',1]=136; e['etop',1]=49; e['ev',1]=2; go(3); sh('11b_tanque')
ph(1,2,1); go(150,'R')
for i in range(400):
    go(1); 
    if any(S['PORT_A']<=e['eid',j]<S['NADA'] and 10<e['ev',j]<44 and 25<e['etop',j]<70 for j in(0,1)) and e['eid',2]==S['NUC_B'] and e['frame']%4==0: break
sh('11c_trampilla')
ph(1,pv2=250,pv3=1,hx=112,hbot=11); e['eid']=S['INV_HA']; e['ex']=24; e['etop']=17; e['ev']=1; e['ea']=0; e['eb']=0; e['hdir']=8; e['hst']=3
for i in range(200):
    e['pv2']=20; go(1)
    if e['m1v'] and e['m1x']>66: break
sh('12_disparo')
ph(2,salta=False); go(90); sh('13_fase3')
ph(2,goal=11); go(215); go(2,'F'); go(9); sh('14_reactor')
ph(2,pv0=250,pv3=0,hbot=24); e['eid']=S['CAE_A']; e['eb']=1; e['ex']=50; e['etop']=58; e['eid',1]=S['CAEE_A']; e['ea',1]=2; e['eb',1]=2; e['ex',1]=84; e['etop',1]=34
for i in range(200):
    e['pv0']=250; go(1)
    if e['blv'] and e['blx']>92: break
sh('14b_disparo')
ph(2,goal=5,nuc=1,pv0=1); go(30,'U'); go(45); sh('15_gordo_y_trepadores')
ph(2,pv0=250,pv3=250,pv4=1)
for j,(x,y) in enumerate(((92,58),(66,44),(36,30))): e['eid',j]=S['CAE_A']; e['ea',j]=0; e['eb',j]=1; e['ex',j]=x; e['etop',j]=y; e['ev',j]=0
go(3,'F'); go(24); sh('15b_arma')
ph(2,pv0=250,pv3=250,hbot=36); e['eid']=S['CAEE_A']; e['ea']=2; e['eb']=3; e['ex']=60; e['etop']=62; e['eid',1]=S['CAER_A']; e['ea',1]=1; e['eb',1]=1; e['ex',1]=96; e['etop',1]=38; go(12); sh('14c_michi_en_el_ascensor')
ph(3,salta=False); go(90); sh('16_fase4')
ph(3); hasta(lambda:e['blv']==1 and e['blx']>98); sh('17_michi_lanza'); hasta(lambda:e['blv']==2 and e['blx']<100); sh('18_parabola'); go(20); hasta(lambda:e['m1v'] and 80<e['m1x']<100); sh('19_fuego'); hasta(lambda:any(e['eid',j]==S['BOOM_C'] for j in(2,))); go(2); sh('20_golpe')
ph(3,goal=1); hasta(lambda:e['pv6']>0); go(100); sh('21_agonia')
while e['pv6']>13: go(1)
sh('21b_fin')
while e['state']!=6: go(1)
go(30); sh('22_a_salvo')
ph(0,inm=0,vida=1); 
for i in range(1200):
    go(1)
    if e['state']==5: break
go(30); sh('23_deriva')
ph(1); 
for i in range(400): e.step(b.keys(e)+'b')
sh('24_bn','b'); ph(3); [e.step(b.keys(e)+'b') for i in range(200)]; sh('25_bn2','b')
im=[Image.open(f'{out}/{x}.png') for x in L]; w,h=im[0].size; w=w*2//5; h=h*2//5
o=Image.new('RGB',((w+8)*5,(h+8)*6),(60,60,60))
for i,m in enumerate(im): o.paste(m.resize((w,h)),((i%5)*(w+8),(i//5)*(h+8)))
o.save(f'{out}/../hoja.png'); print(len(L),'capturas, fuera de 262:',len(e.bad))
