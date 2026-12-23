#!/usr/bin/env python3
"""Comprueba la lista de pruebas del GDD y otras reglas, forzando cada situacion.  uso: STELLA=... reglas.py"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu
S={l.split()[0][2:]:int(l.split()[2]) for l in open('tipos.asm') if l.startswith('S_')}
e=Emu(); mal=0; nb=0
def go(n,k=''):
    for i in range(n): e.step(k)
def ph(p,ro=1,d=0,**kw):
    if e['state']!=0: go(3,'T'); go(3)
    e['flags']=0; e['startph']=p; go(17); go(2,'F'); e['ronda']=ro; e['dif']=d; e['stmr']=0; go(2); e['inv']=0; e['startph']=0
    for j in range(3):                                      # sitios validos para los objetos que se fuercen
        e['ea',j]=0; e['eb',j]=0; e['ev',j]=0
        if e['eid',j]==255: e['ex',j]=20; e['etop',j]=60-j*15
    for a,b in kw.items(): e[a]=b
def ok(t,c):
    global mal,nb
    if len(e.bad)>nb: print('   ! fuera de 262:',e.bad[nb:nb+3]); nb=len(e.bad)
    mal+=not c; print('bien ' if c else 'MAL  ',t)
pts=lambda:int('%02X%02X%02X'%(e['score'],e['score',1],e['score',2]))
go(60); ok('empieza en el titulo',e['state']==0)
go(3,'S'); go(3); ok('SELECT en el titulo pone Colapso',e['flags']&1); go(3,'F'); go(2); ok('Colapso empieza con la dificultad de la ronda 4',e['dif']==3 and e['ronda']==1)
go(3,'T'); go(20); ok('RESET vuelve al titulo',e['state']==0); go(3,'S'); go(3)
for k in 'DD': go(3,k); go(3)
go(2,'F'); go(2); ok('truco: abajo, abajo y FIRE',e['flags']&128 and e['state']==0)
for k in 'DD': go(3,k); go(3)
go(2,'F'); go(2); ok('y se quita igual',not e['flags']&128)
# --- fase 1
P='URDL'
def pon(j,id,p,d,**k): e['eid',j]=S[id]; e['ea',j]=p; e['eb',j]=d; e['ev',j]=0; e['ex',j]=73; e['etop',j]=60-j*15
ph(0); ok('la torreta: 8 por salvar y 3 de casco',e['goal']==8 and e['vida']==3)
r=[]
for p in range(4): ph(0,pv0=200); pon(0,'MINA_A',p,50); go(3,P[p]); go(3,P[p]+'F'); go(12,P[p]); r.append(e['hst']==p and pts()==100)
ok('las cuatro direcciones apuntan y dan (100)',all(r))
ph(0,pv0=200); go(4,'R'); go(4,'UR'); go(4,'DL'); ok('las diagonales no hacen nada',e['hst']==1)
ph(0,pv0=200); pon(0,'MINR_A',0,50); go(3,'U'); go(3,'UF'); go(12); ok('mina rapida: 150',pts()==150)
ph(0,pv0=250); e['score',1]=5; pon(0,'GATO_A',1,44); pon(1,'MINA_A',0,60); go(3,'R'); go(3,'RF'); go(6,'R'); ok('droide alcanzado: -100, explota y no suma',pts()==400 and e['goal']==8 and S['BOOM_A']<=e['eid']<S['NADA'])
ph(0,pv0=250); pon(0,'GATO_A',1,44); go(3,'R'); go(3,'RF'); go(9); ok('los puntos no bajan de cero',pts()==0)
ph(0,pv0=250,vida=2); pon(0,'GATO_A',3,16); go(20); ok('droide en casa: +250, uno menos y casco reparado',pts()==250 and e['goal']==7 and e['vida']==3)
ph(0,pv0=250); pon(0,'GATO_A',0,34); pon(1,'MINA_A',0,60); go(3,'U'); go(3,'UF'); go(12,'U'); ok('un droide delante tapa a la mina: el laser le da a el',e['eid']>=S['BOOM_A'] and e['eid',1]<S['BOOM_A'])
ph(0,pv0=250); pon(0,'MINA_A',0,50); pon(1,'MINR_A',0,62); m=99
for i in range(60): e.step(); m=min(m,e['eb',1]-e['eb']) if e['eid']<S['BOOM_A'] else m
ok(f'hacen cola: nunca se pisan (minimo {m})',12<=m<99)
ph(0,goal=1,pv0=3); pon(0,'MINA_A',0,40); go(8); a=all(e['eid',j]==255 or e['eid',j]==S['MINA_A'] or e['eid',j]==S['MINA_B'] for j in range(3)); go(3,'U'); go(3,'UF'); go(60); q=[j for j in range(3) if e['eid',j] in(S['MICH_A'],S['MICH_B'])]
ok('el ultimo es Michi, y espera a que no quede nadie',a and len(q)==1)
j=q[0]; k=P[e['ea',j]]; go(3,k); go(3,k+'F'); go(20,k); ok('a Michi el laser no le hace nada',e['eid',j] in(S['MICH_A'],S['MICH_B']) and pts()==100)
ok('y viene solo',sum(e['eid',x]!=255 for x in range(3))==1); go(200); ok('Michi en casa: 1.000, +500, a bordo y fase superada',pts()==1600 and e['flags']&32)
for i in range(200):
    if e['phase']==1: break
    go(1)
ok('y entra la fase 2',e['phase']==1)
ph(0,pv0=250); v=[]
for i in range(3): e['pv0']=250; pon(0,'MINA_A',1,14); go(25); v.append(e['vida']); go(50)
ok(f'tres impactos: Game Over ({v})',v==[2,1,0] and e['state'] in(3,5))
ph(0,pv0=250); pon(0,'MINA_A',0,14); pon(1,'MINA_A',2,18); go(40); ok('0,8 s de inmunidad: dos seguidas cuentan una',e['vida']==2)
# --- fase 2
for ro,m in((1,0),(2,1),(3,2),(4,0),(0x10,0),(0x99,2)):
    ph(1,ro); 
    if e['pv7']!=m: ok(f'laberinto de la ronda {ro:x}: {e["pv7"]}',0)
ok('los tres laberintos rotan por ronda',1); T=[l for l in open('rutas.asm')]; tx=[int(v[1:],16) for l in T if l.startswith('TraX') for v in l.split('.byte')[1].strip().split(',')]; ty=[int(v[1:],16) for l in T if l.startswith('TraY') for v in l.split('.byte')[1].strip().split(',')]
tr=[]
for ro in(1,2,3):
    for q in range(6):
        ph(1,ro,1,pv3=255,pv2=250); e['hx']=8 if tx[(ro-1)*6+q]>76 else 144; e['hbot']=3; e['eid']=S['INV_VA']; e['ex']=tx[(ro-1)*6+q]; e['etop']=ty[(ro-1)*6+q]; e['ev']=2; e['eb']=3
        for i in range(2500):
            e['pv3']=255; e['pv2']=250; e['inv']=9; e['eb',2]=0; e.step()
            if e['nuc']<3: break
        tr.append(i)
ok(f'desde las 18 trampillas se llega al nucleo, rodeos incluidos ({min(tr)/60:.1f}-{max(tr)/60:.1f} s)',max(tr)<2400)
for di,n in((0,4),(1,6)):
    vis=[]; cerca=0; ph(1,1,di)
    for i in range(6000):
        e['vida']=3; e['nuc']=3; e['inv']=99; e['fbuf']=0; pre=[e['eid',j] for j in(0,1)]; e.step()
        for j in(0,1):
            if e['eid',j] in(S['PORT_A'],S['PORT_B']) and pre[j]==255:
                vis.append(e['pv6']); 
                if abs(e['ex',j]-e['hx'])+abs(e['etop',j]-6-e['hbot'])<32: cerca+=1
                e['eid',j]=255; e['hx']=[8,72,136,72][len(vis)%4]; e['hbot']=[3,35,3,67][len(vis)%4]
    ok(f'dificultad {di}: se abren {n} trampillas ({len(vis)} entradas), sin repetir y nunca encima',set(vis)==set(range(n)) and all(a!=b for a,b in zip(vis,vis[1:])) and cerca==0)
ph(1,pv2=255,pv3=255); go(200,'L'); ok('las paredes bloquean',e['hx']>=8 and e['hx']%8==0); x=e['hx']
ph(1,pv2=255,pv3=255,hx=72,hbot=11); e['eid']=S['INV_VA']; e['ex']=40; e['etop']=17; e['ev']=1; go(3,'L'); go(3,'LF'); go(12,'L'); ok(f'baja: 150 puntos ({pts()})',pts()==150 and e['goal']==11)
ph(1,pv2=255,pv3=255,goal=1); e['eid']=S['INV_VA']; e['ex']=40; e['etop']=17; e['ev']=1; go(3,'L'); go(3,'LF'); go(12,'L'); ok('ultima baja con todo en pie: fase superada',e['state']==4)
ph(1,pv2=255,nuc=1); e['eid']=S['INV_VA']; e['ex']=57; e['etop']=9; e['ev']=1; go(60); ok('sin nucleo: Game Over',e['state'] in(3,5) and e['nuc']==0)
ph(1,pv2=255,pv3=255,hx=72,hbot=11); e['m1v']=2; e['m1x']=40; e['m1row']=14; go(40); ok('un disparo enemigo quita traje',e['vida']==2)
ph(1,pv2=255,pv3=255,hx=72,hbot=11); e['m1v']=2; e['m1x']=20; e['m1row']=14; go(2,'L'); e['hx']=72; go(3,'LF'); go(25); ok('el laser para el disparo enemigo',e['vida']==3)
def tanque(x,y,d): e['eid']=S['TAN_E']; e['ea']=3; e['eb']=2; e['ex']=x; e['etop']=y+6; e['ev']=d
ph(1,pv2=255,pv3=255,hx=72,hbot=11); tanque(24,11,1); go(3,'L')
for i in range(2): e['ex']=24; go(3,'LF'); go(14,'L')
a=(pts(),e['goal'],e['ea']); e['ex']=24; go(3,'LF'); go(14,'L'); ok(f'TANQUE: de frente aguanta dos y cae al tercero, 250 {a}',a==(0,12,1) and pts()==250 and e['goal']==11)
ph(1,pv2=255,pv3=255,hx=72,hbot=11); tanque(30,11,3); go(3,'LF'); go(14,'L'); ok(f'TANQUE: por detras cae de uno, 500 ({pts()})',pts()==500 and e['goal']==11)
ph(1,pv2=255,pv3=255,hx=36,hbot=11); tanque(26,11,1); go(50); ok('TANQUE: te arrolla, quita traje y sigue andando',e['vida']==2 and e['eid']<S['BOOM_A'] and e['goal']==12); 
n=0; ph(1); vis=set()
for i in range(3000):
    e['vida']=3; e['nuc']=3; e['inv']=99; e['hx']=8; e['hbot']=11; e['fbuf']=0; e.step()
    if any(e['ea',j] for j in(0,1)) : vis.add('t')
    if e['ea'] and e['ea',1]: vis.add('dos')
ok('salen TANQUES, nunca dos a la vez',vis=={'t'})
n=e['eid',2]; ph(1,pv2=250); go(3); a=e['eid',2]; e['eid']=S['INV_VA']; e['ex']=72; e['etop']=25; e['ev']=1; go(2); ok('Michi duerme sobre el nucleo y abre los ojos si alguien ronda',a==S['NUC_A'] and e['eid',2]==S['NUC_B'])
for di in(0,5,7):
    ph(1,1,di); a=t=0; pa=[255]*2; pm=0
    for i in range(4000):
        e['vida']=3; e['nuc']=3; e['inv']=99; e.step(); q=[e['eid',0],e['eid',1]]
        a+=sum(S['PORT_A']<=x<S['NADA'] and y==255 for x,y in zip(q,pa)); t+=e['m1v'] and not pm; pa=q; pm=e['m1v']
    ok(f'dificultad {di}: siguen saliendo ({a}) y disparando ({t})',a>=8 and t>=2)
ph(1); dob=0; pr=[255,255]
for i in range(1500):
    e['vida']=3; e['nuc']=3; e['inv']=99; e.step(); q=[e['eid',0],e['eid',1]]
    if all(S['PORT_A']<=x<S['NADA'] for x in q) and e['ex',0]+e['ex',1]==152: dob=1
ok('si te quedas quieto entran dos a la vez, por trampillas opuestas',dob==1)
# --- fase 3
def cae(j,k,x,y,h=None): e['eid',j]=S[['CAE_A','CAER_A','CAEE_A','GORD_A'][k]]; e['ea',j]=k; e['eb',j]=h or [1,1,3,4][k]; e['ex',j]=x; e['etop',j]=y; e['ev',j]=0
ph(2); ok('fase 3: 20 bajas, 3 toques y 3 fugas de margen',e['goal']==20 and e['vida']==3 and e['nuc']==3)
e['flags']=128; go(300,'U'); a=e['hbot']; go(300,'D'); ok(f'el ascensor no se sale ({e["hbot"]}-{a})',e['hbot']==8 and a==60)
for k,p in((0,175),(1,225)): ph(2,pv0=250,pv3=250); cae(0,k,96,47); go(3,'F'); go(12); ok(f'tipo {k}: {p}',pts()==p and e['goal']==19)
ph(2,pv0=250,pv3=250); cae(0,2,96,47); go(3,'F'); go(12); ok('con escudo: el primer tiro lo agrieta',e['ea']==2 and e['eb']==2); go(3,'F'); go(12); ok('el segundo se lo quita',pts()==0 and e['ea']==0 and e['eb']==1); go(3,'F'); go(12); ok('y el tercero lo derriba',e['goal']==19)
ph(2,pv0=250,pv3=250); cae(0,3,90,49); 
for i in range(4): go(3,'F'); go(14)
ok(f'el gordo aguanta cuatro: 500 ({pts()})',pts()==500 and e['goal']==19)
def fuga(n):
    ph(2)
    for i in range(n):
        for j in range(3): e['eid',j]=255
        e['pv0']=250; e['pv3']=250; cae(0,0,24,15); go(40)
fuga(3); ok('tres fugas permiten seguir',e['state']==2 and e['nuc']==0); go(200,'D'); ok('y ya no se puede bajar: muerden',e['hbot']>=37 and e['vida']<3); fuga(4); ok('la cuarta es el fin',e['state'] in(3,5))
ph(2,nuc=1,pv0=250,pv3=250); go(60,'U'); v=e['vida']; go(5); ok('lejos de los trepadores no pasa nada',v==3)
ph(2,pv0=250,pv3=250,nuc=0); e['goal']=1; cae(0,0,60,47); cae(1,0,24,15); e['hbot']=36+3; e['ev',1]=0; e['hbot']=39
cae(0,0,70,48); go(2,'F')
for i in range(80):
    if e['eid']<S['BOOM_A'] and e['m0v'] and e['m0x']-e['ex']<=12: e['ev',1]=250
    e.step()
    if e['state']!=2: break
ok('si la cuarta fuga coincide con la cuota, manda la fuga',e['state'] in(3,5))
ph(2,pv0=250,pv3=0,hbot=36); cae(0,0,50,46); a=b=0
for i in range(200):
    e['pv0']=250; cae(0,0,50,46); go(1); a+=e['hcnt']>0
    if e['vida']<3: b=i; break
ok(f'dispara con aviso (cuadros de aviso: {a}) y quita un toque',a>=28 and e['vida']==2)
ph(2,pv0=250,pv3=250,pv4=1,hbot=40); cae(0,0,96,52); cae(1,0,70,48); cae(2,0,46,34)
go(3,'F'); go(60); ok(f'el arma de Michi arrasa: {20-e["goal"]} de un tiro, {pts()} puntos',e['goal']<=18 and pts()>=750)
ph(2,pv0=250,pv3=250,pv6=4); cae(0,0,96,47); go(3,'F'); go(12); ok('Michi va en el ascensor, y con el arma se la ves en las manos',e['hspr']==S['ASC_CM']); e['hcnt']=9; go(1); ok('se agacha si apuntan',e['hspr']==S['ASC_C']); ok('Michi la da cada cinco bajas',e['pv4']==1)
ph(2,pv0=1,pv3=250,goal=5); go(5); ok('oleada final: sale el gordo',any(e['eid',j] in(S['GORD_A'],S['GORD_B']) for j in range(3)))
# --- fase 4
ph(3); ok('Diablo 6, tu 5',e['goal']==6 and e['vida']==5); ph(3,2,1); ok('una mas por ronda',e['goal']==7)
r=[]
for x in range(37,80,6):
    ph(3,pv2=250,pv5=0); e['ex']=x; go(1); alt=set()
    while e['blv']==1:
        e['hbot']=8; e['pv2']=250; go(1)
        if 125<=e['blx']<=147: alt.add(e['blrow'])
    r.append((min(alt),max(alt)))
ok(f'la bomba siempre llega a donde alcanza el ascensor (filas {r})',all(a<=64 and b>=8 for a,b in r))
ph(3,pv2=250,pv5=0); e['ex']=76; e['hbot']=8; go(1)
while e['blv']==1: e['hbot']=8; e['pv2']=250; go(1)
ok('si no la coges, la pierdes, sin castigo',e['pv4']==0 and e['vida']==5 and 0<e['pv5']<=40)
def tiro(dx,h=36):
    ph(3,pv2=250,pv4=1); e['hbot']=h; go(3,'F')
    while e['blv']==2:
        e['ex',1]=max(0,e['blx']-dx) if dx<50 else 62 if e['blx']<60 else 0; e['pv2']=250; go(1)
        if e['blrow']<29: break
    for i in range(6): e['pv2']=250; go(1)
tiro(16); ok(f'en plena cara: 300 y dos menos ({pts()})',e['goal']==4 and pts()==300); tiro(3); ok('en el hombro: uno menos',e['goal']==5); 
for dx in(-4,36):
    ph(3,pv2=250); e['blv']=2; e['blx']=e['ex',1]+dx+2; e['blrow']=11; e['hst']=236; go(8); ok(f'la onda expansiva alcanza a {dx} pixeles: uno menos',e['goal']==5)
ph(3,pv2=250); e['blv']=2; e['blx']=e['ex',1]+75; e['blrow']=13; e['hst']=236; go(12); ok('lejos: nada',e['goal']==6); tiro(80); ok('fuera: nada',e['goal']==6 and pts()==0)
ph(3,pv2=250,pv5=200); go(20,'F'); ok('sin bomba no se dispara',e['blv']==0)
v=[]
for h in(8,20,35,52):
    ph(3,pv2=1,pv5=250); e['hbot']=h; go(2)
    while e['m1v']: e['hbot']=h; e['pv5']=250; go(1)
    v.append(e['vida'])
ok(f'el Diablo apunta a donde estas {v}',v==[4]*4)
v=[]
for h in(8,20,35,50):
    ph(3,pv2=1,pv5=250); e['hbot']=h; go(2); k='U' if h<30 else 'D'
    while e['m1v']: e['pv5']=250; e['pv2']=250; go(1,k)
    v.append(e['vida'])
ok(f'y moviendose se esquiva siempre {v}',v==[5]*4)
ph(3,vida=1,pv2=1); go(80); ok('energia a cero: Game Over',e['state'] in(3,5))
ph(3,goal=1); e['pv4']=1; e['hbot']=36; go(3,'F')
while e['blv']==2: e['ex',1]=max(0,e['blx']-16); e['pv2']=250; go(1)
go(200); ok(f'Diablo vencido: 300+1.500+500 ({pts()})',pts()==2300 and e['state']==4)
go(115); ok('NAVE A SALVO y 250 x ronda',e['state']==6 and pts()==2550); go(250); ok('sigue sola con la ronda 2, mas dificil, desde la fase 1',e['ronda']==2 and e['dif']==1 and e['phase']==0 and e['state']==1)
ph(3); e['ronda']=0x99; e['dif']=7; e['score']=0x99; e['score',1]=0x99; e['state']=4; e['stmr']=1; go(450); ok('ronda 99 y marcador al tope',e['ronda']==0x99 and e['dif']==7 and pts()==999999)
# --- pausa
ph(0); go(100); go(3,'S'); a=(e['pv0'],e['eb'],e['ev']); e.keepaud=True; e.aud=bytearray(); go(120); import array; w=array.array('h',bytes(e.aud))[8000:]; e.keepaud=False
ok('SELECT pausa: nada avanza y no suena',a==(e['pv0'],e['eb'],e['ev']) and max(w)-min(w)<50); go(3,'S'); go(5); ok('SELECT sigue',a!=(e['pv0'],e['eb'],e['ev']))
ph(1,pv2=255); e['nuc']=1; e['eid']=S['INV_VA']; e['ex']=57; e['etop']=9; e['ev']=1; go(60+130); a=e['state']; go(300); ok('Game Over y vuelta sola al titulo',a==5 and e['state']==0)
print('fallos:',mal,' fuera de 262:',len(e.bad))
