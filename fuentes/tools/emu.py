"""Arnes en Python sobre el nucleo libretro de Stella (ctypes): mandos, RAM, video y audio.

  e = Emu('juego.bin','juego.sym')     una sola instancia por proceso
  e.step('RF', shot=True)              un cuadro; botones U D L R F S T, A/B dificultad izq., c/b COLOR/BN
  e['lives'] ; e['lives'] = 9          leer o escribir RAM por nombre (.sym de dasm)
  e['enemx', 2]                        elemento 2 de una tabla
  e.bad                                cuadros fuera de 262 lineas: [(cuadro, lineas)]
  e.shot('x.png', (4,2))               captura del ultimo cuadro pedido con shot=True
  e.keepaud = True ... e.wav('x.wav')  audio
La RAM no existe hasta el primer step()."""
import ctypes as C,wave,re,os
def _core():
    if os.environ.get('STELLA'): return os.environ['STELLA']
    d=os.path.dirname(os.path.abspath(__file__))
    for r in('..','../..'):
        p=os.path.join(d,r,'ext/stella/src/os/libretro/stella_libretro.so')
        if os.path.exists(p): return p
    raise SystemExit('No encuentro stella_libretro.so: ejecuta montar.sh o define STELLA=/ruta/stella_libretro.so')
BT=dict(F=0,S=2,T=3,U=4,D=5,L=6,R=7,A=10,B=12,c=14,b=15)   # A/B dificultad izq, c/b color/BN
class GI(C.Structure): _fields_=[('path',C.c_char_p),('data',C.c_char_p),('size',C.c_size_t),('meta',C.c_char_p)]
class Emu:
    def __init__(s,rom='ESPACIO.bin',sym='espacio.sym'):
        o1,o2=os.dup(1),os.dup(2); n=os.open('/dev/null',1); os.dup2(n,1); os.dup2(n,2)
        try: s._init(rom,sym)
        finally: C.CDLL(None).fflush(None); os.dup2(o1,1); os.dup2(o2,2)
    def _init(s,rom,sym):
        s.L=L=C.CDLL(_core()); s.mask=0; s.aud=bytearray(); s.want=False; s.img=None; s.keepaud=False
        ENV=C.CFUNCTYPE(C.c_bool,C.c_uint,C.c_void_p);VID=C.CFUNCTYPE(None,C.c_void_p,C.c_uint,C.c_uint,C.c_size_t)
        AS=C.CFUNCTYPE(None,C.c_int16,C.c_int16);AB=C.CFUNCTYPE(C.c_size_t,C.c_void_p,C.c_size_t);PO=C.CFUNCTYPE(None);IN=C.CFUNCTYPE(C.c_int16,C.c_uint,C.c_uint,C.c_uint,C.c_uint)
        def env(c,d):
            if c==10: return C.cast(d,C.POINTER(C.c_int))[0]==1
            if c in(9,31): C.cast(d,C.POINTER(C.c_char_p))[0]=b'/tmp'; return True
            if c==3: C.cast(d,C.POINTER(C.c_bool))[0]=True; return True
            return False
        def vid(d,w,h,p):
            if d and s.want: s.img=(w,h,p,C.string_at(d,p*h))
        def ab(d,n):
            if s.keepaud: s.aud+=C.string_at(d,n*4)
            return n
        def inp(p,d,i,id):
            if p or d!=1: return 0
            return C.c_int16(s.mask).value if id==256 else (s.mask>>id)&1
        s.cb=[ENV(env),VID(vid),AS(lambda l,r:None),AB(ab),PO(lambda:None),IN(inp)]
        for n,c in zip(['environment','video_refresh','audio_sample','audio_sample_batch','input_poll','input_state'],s.cb):
            getattr(L,'retro_set_'+n)(c)
            if n=='environment': L.retro_init()
        d=open(rom,'rb').read(); s.gi=GI(rom.encode(),d,len(d),None); assert L.retro_load_game(C.byref(s.gi))
        L.retro_get_memory_data.restype=C.c_void_p
        s.ram=None; s.f=0; s.bad=[]; s.sym={}
        for l in open(sym):
            m=re.match(r'(\S+)\s+([0-9a-f]{4})\b',l)
            if m: s.sym[m[1]]=int(m[2],16)
    def step(s,keys='',shot=False):
        s.mask=sum(1<<BT[k] for k in keys); s.want=shot; s.L.retro_run(); s.f+=1
        n=s.L.retro_harness_scanlines()
        if s.ram is None: s.ram=(C.c_uint8*128).from_address(s.L.retro_get_memory_data(2))
        if s.f>4 and n!=262: s.bad.append((s.f,n))
        return n
    def __getitem__(s,k):
        i=0
        if isinstance(k,tuple): k,i=k
        return s.ram[s.sym[k]-0x80+i]
    def __setitem__(s,k,v):
        i=0
        if isinstance(k,tuple): k,i=k
        s.ram[s.sym[k]-0x80+i]=v
    def shot(s,path=None,scale=(4,2)):
        from PIL import Image
        w,h,p,d=s.img; im=Image.frombuffer('RGB',(w,h),d,'raw','BGRX',p,1).copy()
        im=im.resize((w*scale[0]*(1 if w>200 else 1),h*scale[1]),0)
        if path: im.save(path)
        return im
    def wav(s,path):
        w=wave.open(path,'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(31440); w.writeframes(bytes(s.aud)); w.close()
    def save(s):
        n=s.L.retro_serialize_size(); b=C.create_string_buffer(n); assert s.L.retro_serialize(b,C.c_size_t(n)); return b
    def load(s,b): assert s.L.retro_unserialize(b,C.c_size_t(len(b)))
