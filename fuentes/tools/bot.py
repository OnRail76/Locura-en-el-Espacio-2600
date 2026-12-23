"""Jugador automatico: mira la RAM y devuelve los mandos. Con 'retraso' ve las cosas unos cuadros tarde, como una persona."""
import os,random,collections; from sprites_def import MAPAS
HERE=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S={l.split()[0][2:]:int(l.split()[2]) for l in open(os.path.join(HERE,'tipos.asm')) if l.startswith('S_')}
VCAE=[62,73,83,94,105,115,126,137]; VCAR=[84,98,112,127,141,156,170,184]; VDIA=[58,66,75,83,92,100,109,117]
D={'U':(-1,0),'R':(0,1),'D':(1,0),'L':(0,-1)}
class Vista:
    def __init__(s,e): s.r=bytes(e.ram); s.sym=e.sym
    def __getitem__(s,k):
        i=0
        if isinstance(k,tuple): k,i=k
        return s.r[s.sym[k]-0x80+i]
class Bot:
    def __init__(s,retraso=0,punt=0,sem=0): s.q=[]; s.n=retraso; s.pul=0; s.punt=punt; s.rg=random.Random(sem); s.err=0; s.i=0
    def keys(s,e):
        s.i+=1; s.q.append(Vista(e)); v=s.q.pop(0) if len(s.q)>s.n else s.q[0]
        if e['state']!=2: s.q=[]; return 'F' if e['state'] in(0,1,6) and s.i%20==0 else ''
        if s.i%30==0: s.err=s.rg.uniform(-s.punt,s.punt)              # punteria: error en filas
        k=[s.f1,s.f2,s.f3,s.f4][e['phase']](v,e)
        if 'F' in k:
            if s.pul: k=k.replace('F',''); s.pul-=1
            else: s.pul=4
        return k
    def f1(s,v,e):
        o=[(v['eb',j],v['ea',j],v['eid',j]) for j in range(3) if v['eid',j]<S['BOOM_A']]
        c=[]
        for d,p,i in o:
            if i>=S['GATO_A']: continue
            tapa=any(q==p and d2<d and k>=S['GATO_A'] for d2,q,k in o)       # un droide delante
            if not tapa: c.append((d,p))
        if not c: return ''
        d,p=min(c); return 'URDL'[p]+('F' if e['hst']==p and not e['pv3'] else '')
    def f2(s,v,e):
        M=MAPAS[e['pv7']]; wall=lambda r,c: not(0<=r<9 and 0<=c<20) or M[r][c]=='#' or M[r][c]=='C'
        cel=lambda x,b:(8-(b-3+4)//8,(x+4)//8); me=cel(e['hx'],e['hbot'])
        T=[cel(v['ex',j],v['etop',j]-6) for j in(0,1) if v['eid',j]<S['BOOM_A']]
        if v['m1v']: T.insert(0,(8-(v['m1row']-3)//8,v['m1x']//8))
        for t in T:                                                   # a tiro en linea recta: mirar y disparar
            for k,(dr,dc) in D.items():
                r,c=me
                while not wall(r+dr,c+dc):
                    r+=dr;c+=dc
                    if (r,c)==t: return k+('F' if e['hst']=='URDL'.index(k) else '')
        G=[t for t in T if not wall(*t)] or [(7,9)]
        dc_=lambda t:abs(t[0]-8)+abs(t[1]-9.5)
        g=min(G,key=dc_); q=collections.deque([g]); ds={g:0}
        while q:
            a=q.popleft()
            for dr,dc in D.values():
                n=(a[0]+dr,a[1]+dc)
                if n not in ds and not wall(*n): ds[n]=ds[a]+1; q.append(n)
        op=[(ds.get((me[0]+dr,me[1]+dc),99),k) for k,(dr,dc) in D.items() if not wall(me[0]+dr,me[1]+dc)]
        if not op or me==g: return ''
        for j in (0,1):                                               # en la esquina: atras
            if v['eid',j]<S['BOOM_A'] and abs(v['ex',j]-e['hx'])+abs(v['etop',j]-6-e['hbot'])<20 and not(e['hx']%8==0 and (e['hbot']-3)%8==0):
                return 'DLUR'[e['hst']]
        nodo=e['hx']%8==0 and (e['hbot']-3)%8==0
        if T and ds.get(me,99)<=3 and nodo:                           # cerca y sin tiro: esperarlo en la esquina
            far=[o for o in op if o[0]>ds[me] and o[0]<99]
            return max(far)[1] if ds[me]<=2 and far else ''
        return min(op)[1]
    def f3(s,v,e):
        hb=e['hbot']; n=e['nuc'] if e['nuc']<4 else 0; lim=[38,28,18,8][n]+2
        if v['blv'] and v['blx']<e['hx'] and hb-3<=v['blrow']<=hb+11:
            up=v['blrow']-hb<5 and hb<62 or hb<lim+6; return 'U' if up else 'D'
        c=[]
        for j in range(3):
            if v['eid',j]<S['BOOM_A']:
                k=v['ea',j]; vel=(62+8*e['dif']+[0,24,0,-16][k]+(30 if e['goal']<6 else 0))/256
                t=(e['hx']-4-v['ex',j])/4+s.n; y=v['etop',j]-5-vel*t-4+s.err
                if y>=lim-3: c.append((v['etop',j]-(8 if k==1 else 0),max(lim,min(66,y))))
        if not c: return ''
        d=min(c)[1]-hb
        if e['pv4']: return 'F'
        return ('U' if d>1 else 'D' if d<-1 else '')+('F' if abs(d)<=2 and not e['m0v'] else '')
    def f4(s,v,e):
        hb=e['hbot']
        def ir(y): d=y-hb; return 'U' if d>1 else 'D' if d<-1 else ''
        if v['m1v'] and v['m1x']<e['hx']:
            sl=v['ea',2]; sl-=256*(sl>127); t=(134-v['m1x'])/2; y=v['m1row']+sl*t/32
            if hb-3<=y<=hb+11 and t<30: return 'U' if y<hb+4 and hb<50 or hb<14 else 'D'
        if e['pv4']:
            x=v['ex',1]+7; x+=(1-2*(v['ea',1]>0))*(90+12*e['dif'])/256*(35+s.n)
            t=(e['hx']-min(78,max(33,x)))/2; cae=t*t/64-10*t/32
            y=23+cae-6+s.err; return ir(min(51,y))+('F' if abs(min(51,y)-hb)<=2 else '')
        if v['blv']==1:
            t=(138-v['blx'])/1.5; vy=v['hst']; vy-=256*(vy>127); y=v['blrow']+vy*t/32-t*t/64
            return ir(max(9,min(51,y-4)))
        return ir(30)
