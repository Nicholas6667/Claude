"""Genera voz, música y línea de tiempo: python3 audio.py MODELO.onnx SALIDA [guion|guion2]"""
import sys,re,json,wave,os,subprocess,numpy as np
from piper_tts import PiperVoice, SynthesisConfig
import importlib
model,out=sys.argv[1:3]; VIDEOS=importlib.import_module(sys.argv[3] if len(sys.argv)>3 else 'guion').VIDEOS; os.makedirs(out,exist_ok=True)
v=PiperVoice.load(model); SR=v.config.sample_rate; FPS=30
rng=np.random.default_rng(4)
def say(t):
    a=np.concatenate([c.audio_float_array for c in v.synthesize(t,SynthesisConfig(length_scale=1.12,noise_scale=.5,noise_w_scale=.6))])
    i=np.where(np.abs(a)>.01)[0]; return a[max(0,i[0]-400):i[-1]+1500]
def note(f,d=1.1):
    t=np.arange(int(d*SR))/SR   # marimba
    return (np.sin(2*np.pi*f*t)*np.exp(-t*5)+.25*np.sin(2*np.pi*f*3.93*t)*np.exp(-t*16))*np.minimum(1,t*300)
def bubble(f0=380,d=.16):
    t=np.arange(int(d*SR))/SR; return np.sin(2*np.pi*(f0*t+f0*3*t*t))*np.sin(np.pi*t/d)
def add(b,x,s,g):
    i=int(s*SR); x=x[:max(0,len(b)-i)]; b[i:i+len(x)]+=x*g
def music(n):
    b=np.zeros(n); beat=.33; ch=[[0,4,7,12],[9,12,16,21],[5,9,12,17],[7,11,14,19]]; pat=[0,2,1,3,2,1,3,2]
    for k in range(int(n/SR/beat)):
        c=ch[(k//8)%4]
        if k%8 in(0,3): add(b,note(130.8*2**(c[0]/12),1.6),k*beat,.5)
        if rng.random()<.8: add(b,note(261.6*2**(c[pat[k%8]]/12)),k*beat,.33)
    return b
tl=[]
for V in VIDEOS:
    t=.5; parts=[]; esc=[]; tics=[]
    for name,lines in V["escenas"]:
        s0=t; L=[]
        if name=="titulo": t+=.4
        else: t+=.35
        for l in lines:
            l,pausa=l if isinstance(l,tuple) else (l,0)
            show=re.sub(r"\{(.*?)\|.*?\}",r"\1",l); sp=re.sub(r"\{.*?\|(.*?)\}",r"\1",l)
            a=say(sp); d=len(a)/SR; parts.append((t,a)); L.append(dict(t=t-s0,d=d,p=pausa,txt=show)); t+=d+.38+pausa
            for k in range(pausa): tics.append(t-.3-pausa+k)
        t+=1.8 if name=="fin" else .3
        esc.append(dict(n=name,s=s0,e=t,L=L))
    n=int(t*SR); vo=np.zeros(n)
    for s,a in parts: add(vo,a,s,1)
    nf=int(t*FPS); h=SR//FPS
    env=np.array([np.sqrt(np.mean(vo[i*h:(i+1)*h]**2)) if (i+1)*h<n else 0 for i in range(nf)])
    env=np.clip(env/np.percentile(env[env>.01],90),0,1)
    vo*=.85/np.abs(vo).max(); m=music(n); m*=.11/np.abs(m).max()*1.0
    fade=np.minimum(1,(n-np.arange(n))/(1.5*SR)); mix=vo+m*fade
    for e in esc: add(mix,bubble(),e["s"],.10); add(mix,bubble(520),e["s"]+.12,.08)
    for s in tics: add(mix,note(784,.4),s,.12)
    with wave.open(f"{out}/{V['id']}.wav","wb") as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(SR);w.writeframes((np.clip(mix,-1,1)*32000).astype("<i2").tobytes())
    tl.append(dict(id=V["id"],titulo=V["titulo"],dur=t,frames=nf,env=[round(float(x),2) for x in env],escenas=esc)); print(V["id"],round(t,1))
json.dump(tl,open(f"{out}/tl.json","w"),ensure_ascii=False)
