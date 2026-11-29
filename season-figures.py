"""Seasonal diagnostics, from the phase-matched samples in results/."""
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt
root=Path(__file__).resolve().parent
def read(name):
    return np.genfromtxt(root/'results'/f'{name}.csv',delimiter=',',names=True)
p=read('seasonal-points')
d=read('seasonal-diagnostics')
fig,axes=plt.subplots(2,2,figsize=(9,5.4),layout='constrained')
a,b,c,e=axes.flat
s=p[p['period']==12]
a.scatter(s['eps'],s['x'],s=.55,color='#126079',rasterized=True)
a.set(xlabel='Capacity forcing amplitude ε',ylabel='Prey at each return',title='A   Short-cycle forcing, full access')
for amp,color in [(.4,'#a4472c'),(.75,'#126079')]:
    v=s[np.isclose(s['eps'],amp)]
    b.scatter(v['x'],v['y'],s=9 if amp==.4 else 5,alpha=.8,c=color,label=f'ε = {amp:g}')
b.set(xlabel='Prey at return',ylabel='Predator at return',title='B   Same-phase Poincaré section');b.legend(frameon=False)
v=d[(d['period']==12)&(d['keep']==320)]
c.axhline(0,color='gray',lw=.8)
c.plot(v['epsilon'],v['lambda'],color='#126079',lw=.8,marker='.',ms=2.5)
c.set(xlabel='Capacity forcing amplitude ε',ylabel='Exponent per growth time',title='C   Largest same-phase exponent')
floor=1e-3
for q,label,style in [(2/3,'q = 2/3','-'),(.7,'q = 0.70','--')]:
    v=d[(d['period']>80)&np.isclose(d['q'],q)&np.isclose(d['delta'],.5)]
    e.plot(v['epsilon'],np.maximum(v['minY'],floor),style,label=label)
    lost=v['minY']<floor
    if lost.any():
        e.plot(v['epsilon'][lost],np.full(lost.sum(),floor),'v',color='C0',ms=6,clip_on=False)
        e.annotate('3×10⁻²⁸ at ε = 0.9\n(predator lost)',xy=(v['epsilon'][lost][0],floor),xytext=(.47,4e-3),
                   fontsize=8,arrowprops={'arrowstyle':'->','lw':.8})
e.set_yscale('log');e.set_ylim(floor*.8,4)
e.set(xlabel='Annual forcing amplitude ε',ylabel='Late predator minimum (log)',title='D   Yearly cycle, nominal mortality');e.legend(frameon=False,loc='upper right')
for ax in (a,c):
    ax.axvspan(-.02,.165,color='0.9',zorder=0,lw=0)
a.text(.075,4.75,'quasiperiodic',ha='center',fontsize=7.5,color='0.35')
for ax in axes.flat:
    ax.spines[['top','right']].set_visible(False)
    ax.title.set_fontsize(10)
fig.savefig(root/'figures'/'seasonal.png',dpi=220)

