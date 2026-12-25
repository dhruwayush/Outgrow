"""Soundtrack made from scratch: soft marimba and pad in D, plus the film's own sounds, cut to the timeline."""
import json,subprocess,sys,numpy as np
from pathlib import Path
from scipy.signal import butter,sosfilt,fftconvolve
from scipy.io import wavfile
cut,out=sys.argv[1:3]; P=str(Path(__file__).resolve().parent)+'/'
L=json.loads(subprocess.check_output(['node','--input-type=module','-e',f'import {{layout,CUES,VOICES}} from "file://{P}timeline.js"; console.log(JSON.stringify({{...layout("{cut}"),CUES,FILE:VOICES["{cut}"][0],PHRASES:VOICES["{cut}"][1]}}))']))
sr=48000; T=L['total']; N=int((T+1)*sr); rng=np.random.default_rng(7)
music=np.zeros((N,2)); fx=np.zeros((N,2)); hz=lambda m:440*2**((m-69)/12)
def add(bus,t,x,g=1,pan=0):
    i=int(t*sr); 
    if i<0 or i>=N: return
    x=x[:N-i]; bus[i:i+len(x),0]+=x*g*np.cos((pan+1)*np.pi/4)*1.41; bus[i:i+len(x),1]+=x*g*np.sin((pan+1)*np.pi/4)*1.41
def tt(d): return np.arange(int(d*sr))/sr
def filt(x,lo=None,hi=None):
    if hi: x=sosfilt(butter(2,hi,'low',fs=sr,output='sos'),x)
    if lo: x=sosfilt(butter(2,lo,'high',fs=sr,output='sos'),x)
    return x
def pluck(m,d=1.6):
    t=tt(d); f=hz(m); x=np.sin(2*np.pi*f*t)*np.exp(-t*4.2)+.32*np.sin(2*np.pi*f*3.93*t)*np.exp(-t*16)+.12*np.sin(2*np.pi*f*2*t)*np.exp(-t*7); return x*np.minimum(1,t/.003)
def pad(ms,d):
    t=tt(d); x=sum(np.sin(2*np.pi*hz(m)*(1+k*.0016)*t+k*2+m)*(1/(1+i*.35)) for i,m in enumerate(ms) for k in(-1,0,1)); x+=.25*sum(np.sin(2*np.pi*hz(m)*2*t+m) for m in ms)
    e=np.minimum(1,t/1.1)*np.minimum(1,(d-t)/1.3).clip(0); return x*e/len(ms)/3
def two(a,b,off,d):
    x=np.zeros(int(d*sr)); a=a[:len(x)]; x[:len(a)]+=a; k=int(off*sr); b=b[:len(x)-k]; x[k:k+len(b)]+=b; return x
def noise(d): return rng.standard_normal(int(d*sr))
def step(): t=tt(.45); return np.sin(2*np.pi*(48+55*np.exp(-t*30))*t)*np.exp(-t*11)+.35*filt(noise(.45),200,1600)*np.exp(-t*45)
def click(): t=tt(.08); return filt(noise(.08),1500,7000)*np.exp(-t*160)*.5+.6*np.sin(2*np.pi*1450*t)*np.exp(-t*110)
def marker(): t=tt(.34); return filt(noise(.34),2200,8500)*(.6+.4*np.sin(2*np.pi*31*t))*np.sin(np.pi*np.clip(t/.32,0,1))**.7*.5
def flick(): t=tt(.16); return filt(noise(.16),900,5200)*np.sin(np.pi*np.clip(t/.15,0,1))**2*.6
def breath(d,lo,hi): t=tt(d); p=t/d; return filt(noise(d),lo,hi)*np.sin(np.pi*p**.8)**1.5*.5
def inhale(): return breath(4,700,3200)
def exhale(): return breath(6,300,1500)
def drop(): t=tt(.3); return np.sin(2*np.pi*(260+240*np.exp(-t*22))*t)*np.exp(-t*13)
def whoosh(): t=tt(.7); return filt(noise(.7),250,1700)*np.sin(np.pi*np.clip(t/.7,0,1))**2*.6
def leaf(): return two(pluck(86,1.2)*.5,pluck(90,1.1)*.4,.07,1.2)
def amber(): return two(pluck(69,1.8)*.7,pluck(74,1.6)*.5,.16,1.8)
def door(): t=tt(.6); x=np.sin(2*np.pi*(62+40*np.exp(-t*35))*t)*np.exp(-t*12)*1.1+filt(noise(.6),150,1100)*np.exp(-t*32)*.7; c=click()*.9; x[int(.09*sr):int(.09*sr)+len(c)]+=c; return x
F=dict(inhale=inhale,exhale=exhale,drop=drop,flick=flick,step=step,click=click,marker=marker,whoosh=whoosh,leaf=leaf,amber=amber,door=door)
G=dict(inhale=.2,exhale=.3,drop=.4,flick=.3,step=.75,click=.28,marker=.3,whoosh=.4,leaf=.34,amber=.42,door=.7)
S={s['id']:s for s in L['scenes']}
for s in L['scenes']:
    for t,k,g in L['CUES'][s['id']]: add(fx,s['t0']+t/s['k'],F[k](),g*G[k],.15)
# each leaf on the rings plays a note as it opens
sc=[62,64,66,69,71,74,76,78,81,83,86]
if 'rings' in S:
    for i in range(26): add(fx,S['rings']['t0']+.15+2.3*(i/26)**1.5,pluck(sc[min(10,i//2)]+(0 if i%2 else 12)-(12 if i>21 else 0),1.0),.12,(i%3-1)*.4)
# music: 84 bpm; chords Dadd9 Bm7 Gmaj7 A; sparse, thins out for the "no mark" beat and opens up at the end
b=60/84; bar=b*4; ch=[(50,[62,66,69,76]),(47,[62,66,69,74]),(43,[59,62,66,71]),(45,[61,64,69,76])]
quiet=[(S[k]['t0'],S[k]['t0']+S[k]['dur']) for k in('nomark',) if k in S]; end=next(S[k] for k in('end','endplay','qr') if k in S)
opening={'day41':9.9,'wave':12.8,'clap':9.0}.get(cut) or (S['hook']['dur'] if 'hook' in S else S['shoes']['dur']*.36)
def lvl(t):
    if any(a<=t<z for a,z in quiet): return .25
    if t<opening: return .45
    return 1.0
n=0; t=0
while t<T-.3:
    root,c=ch[(n//1)%4]
    if t>=end['t0']-bar*.5: root,c=ch[0]
    add(music,t,pad([root,c[0]-12,c[1],c[2]],bar+1.3),.30*(.6+.4*lvl(t)))
    if lvl(t)>.3 : 
        tb=tt(bar); add(music,t,np.sin(2*np.pi*hz(root)*tb)*np.exp(-tb*1.4)*np.minimum(1,tb/.01),.22*lvl(t))
    for j,(st,ix) in enumerate([(0,0),(1.5,2),(2,1),(3,3),(3.5,2)]):
        tn=t+st*b
        if tn<T-1.6: add(music,tn,pluck(c[ix]+(12 if (n+j)%5==0 else 0)),.15*lvl(tn),(-.35,.3,-.1,.4,0)[j])
    t+=bar; n+=1
add(music,end['t0']+.2,pluck(74,3)+pluck(78,3)*.8+pluck(81,3)*.8+pluck(62,3),.16)
ir=np.stack([noise(1.8)*np.exp(-tt(1.8)*3.4) for _ in range(2)],1); ir=np.stack([filt(ir[:,i],250,5200) for i in(0,1)],1); ir/=np.sqrt((ir**2).sum(0))
def rv(x,w): return x+w*np.stack([fftconvolve(x[:,i],ir[:,i])[:N] for i in(0,1)],1)
music=rv(music,.30); fx=rv(fx,.14)
# The voice: rumble out, a little presence, evened out, and each phrase put where it's said.
subprocess.run(['ffmpeg','-v','error','-y','-i',P+L['FILE'],'-af','highpass=f=75,equalizer=f=260:t=q:w=1:g=-1.5,equalizer=f=3600:t=q:w=1:g=2,volume=14dB,acompressor=threshold=-22dB:ratio=2.5:attack=8:release=140:makeup=2,alimiter=limit=0.7:level=false','-ar',str(sr),'-ac','1','-c:a','pcm_f32le',out+'.voice.wav'],check=True)
v=wavfile.read(out+'.voice.wav')[1].astype(float); voice=np.zeros((N,2)); talk=np.zeros(N); said=[]
for s in L['scenes']:
    for name,at in s['say']:
        a,z,words=L['PHRASES'][name]; lead=min(a,.05); x=v[int((a-lead)*sr):int((z+.13)*sr)].copy(); f=int(.03*sr)
        x[:f]*=np.linspace(0,1,f); x[-3*f:]*=np.linspace(1,0,3*f)
        t0=s['t0']+at; add(voice,t0-lead,x); said.append((t0,t0+z-a,words)); talk[max(0,int((t0-.15)*sr)):int((t0+z-a+.3)*sr)]=1
for (_,e,w1),(b2,_,w2) in zip(said,said[1:]): assert b2-e>.1,(w1,w2,b2-e)
assert said[-1][1]<T-.3
h=np.hanning(int(.25*sr)); talk=fftconvolve(talk,h/h.sum(),'same').clip(0,1)[:,None]
rms=lambda x:np.sqrt((x[np.abs(x).max(1)>1e-3]**2).mean())
g=.34*rms(voice)/rms(music) # music sits about 9 dB under the voice, 16 dB while it speaks
music=music*g*(1-.55*talk); fx=fx*g*1.25*(1-.35*talk)
speak=talk[:,0]>.9; print('voice over bed, dB:',round(20*np.log10(np.sqrt((voice[speak]**2).mean())/np.sqrt(((music+fx)[speak]**2).mean())),1))
music=music+voice
def stamp(t): ms=int(round(t*1000)); return f'{ms//3600000:02}:{ms//60000%60:02}:{ms//1000%60:02},{ms%1000:03}'
with open(out[:-4]+'.srt','w') as f:
    for i,(a,z,w) in enumerate(said): f.write(f'{i+1}\n{stamp(a)} --> {stamp(min(z+.6,said[i+1][0]-.02 if i+1<len(said) else T))}\n{w}\n\n')
fade=np.ones(N); k=int(1.4*sr); e=int(T*sr); fade[e-k:e]=np.linspace(1,0,k)**1.3; fade[e:]=0
def save(x,p): x=(x*fade[:,None])[:e]; wavfile.write(p,sr,(np.clip(x/max(1e-9,np.abs(x).max())*.7,-1,1)*32767).astype(np.int16))
save(music+fx,out+'.raw.wav')
import re
f='loudnorm=I=-14:TP=-1.2:LRA=11'
m=subprocess.run(['ffmpeg','-hide_banner','-i',out+'.raw.wav','-af',f+':print_format=json','-f','null','-'],capture_output=True,text=True).stderr
j=json.loads(m[m.rindex('{'):m.rindex('}')+1])
subprocess.run(['ffmpeg','-v','error','-y','-i',out+'.raw.wav','-af',f"{f}:measured_I={j['input_i']}:measured_TP={j['input_tp']}:measured_LRA={j['input_lra']}:measured_thresh={j['input_thresh']}:offset={j['target_offset']}:linear=true",'-ar','48000','-c:a','pcm_s16le',out],check=True)
r=subprocess.run(['ffmpeg','-hide_banner','-i',out,'-af','ebur128=peak=true','-f','null','-'],capture_output=True,text=True).stderr[-700:]
print(cut,T,re.findall(r'(?:I:|Peak:)\s+\S+ \S+',r))
