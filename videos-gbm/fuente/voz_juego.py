"""Voz del juego: python3 voz_juego.py MODELO.onnx (lee juego/datos.json, escribe juego/voces.json)"""
import sys,json,os,subprocess,base64,numpy as np
from piper_tts import PiperVoice, SynthesisConfig
J=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','juego'); v=PiperVoice.load(sys.argv[1]); VOCES=[]
def di(n,t):
    a=np.concatenate([c.audio_float_array for c in v.synthesize(t,SynthesisConfig(length_scale=1.1,noise_scale=.5,noise_w_scale=.6))]); a=a/np.abs(a).max()*.85
    m=subprocess.run(['ffmpeg','-y','-v','error','-f','f32le','-ar',str(v.config.sample_rate),'-ac','1','-i','-','-b:a','40k','-f','mp3','-'],input=a.astype('<f4').tobytes(),check=True,capture_output=True).stdout
    VOCES.append({'n':n,'mp3':base64.b64encode(m).decode()})
for e in json.load(open(J+'/datos.json')):
    di(e['id']+'-intro',e['intro']); di(e['id']+'-resp',e['resp'])
    for i,n in enumerate(e['noticias']): di(f"{e['id']}-{i}n",n['t']+' ¿Qué hace la acción?'); di(f"{e['id']}-{i}e",n['e'])
json.dump(VOCES,open(J+'/voces.json','w'),indent=0)
