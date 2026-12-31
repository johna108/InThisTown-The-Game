"""Original non-musical foley and coastal sound effects, 32 kHz PCM."""
from pathlib import Path
import numpy as np
from scipy import signal
from scipy.io.wavfile import write
root=Path(__file__).resolve().parent.parent/'coastal_audio'
root.mkdir(exist_ok=True)
fs=32000
rng=np.random.default_rng(47)
def noise(t,a,b):
 x=signal.sosfilt(signal.butter(3,(a,b),fs=fs,btype='bandpass',output='sos'),rng.normal(size=t.size))
 return x/np.std(x)
def tm(length): return np.arange(round(fs*length))/fs
def save(name,data):
 x=data/np.max(np.abs(data))
 write(root/(name+'.wav'),fs,np.int16(x*24500))
def sea(t,side):
 y=noise(t,55,280)*.24+noise(t,180,890)*.11
 for start in [-3,2,7.5,13]:
  v=(t-start-.15*side)%20.
  swell=np.exp(-((v-1.65)/1.2)**2)
  foam=np.minimum(1,np.maximum(0,(v-1.3)*2))*np.exp(-v*.5)
  y+=swell*(.35*noise(t,72,345)+.17*noise(t,267,1290))+foam*.66*noise(t,980,5950)
 return y
t=tm(20)
s=sea(t,0)
stereo=np.stack([s*.62+sea(t,i)*.38 for i in [-1,1]],axis=1)
# Crossfade the loop seam.
stereo[:640]=stereo[:640]*np.linspace(0,1,640)[:,None]+stereo[-640:]*np.linspace(1,0,640)[:,None]
save('wash',stereo[:-640])
for i in range(5):
 t=tm(.39)
 heel=noise(t,75,260)*np.exp(-t*29)+.31*noise(t,500,2800)*np.exp(-t*52)
 toe=(.44*noise(t,100,530)+.22*noise(t,1200,4800))*np.exp(-np.maximum(0,t-.073)*24)*np.clip((t-.065)*100,0,1)
 save('step'+str(i),(heel+toe)*np.minimum(1,t*420))
t=tm(5.8)
bell=sum(g*np.sin(2*np.pi*f*t)*np.exp(-t*decay) for f,g,decay in [(91,.9,.79),(183,.72,.69),(184.4,.44,.77),(229,.46,.97),(275,.31,1.02),(378,.22,1.43),(462,.21,1.4),(813,.14,2.1),(1261,.12,3.7)])
save('toll',(bell+.46*noise(t,140,1300)*np.exp(-t*36))*np.minimum(t*210,1)*np.minimum(1,(5.8-t)*3))
t=tm(2.65)
save('timber',(noise(t,41,155)+.31*noise(t,93,410))*np.sin(np.pi*t/2.65)**2+.15*np.sin(2*np.pi*(102*t-11*t*t)+.65*np.sin(36*t))*np.sin(np.pi*t/2.65))
t=tm(.57)
save('latch',(.7*noise(t,360,2600)*np.exp(-t*46)+noise(t,126,450)*np.exp(-abs(t-.126)*42))*np.minimum(t*300,1))

