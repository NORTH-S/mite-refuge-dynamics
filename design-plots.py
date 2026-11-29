from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.colors import LogNorm
root=Path(__file__).resolve().parent
def read(name):
    return np.genfromtxt(root/'results'/(name+'.csv'),delimiter=',',names=True)
trace=read('phase-lift')
fig=plt.figure(figsize=(11.2,3.65))
fig.subplots_adjust(left=.015,right=.94,bottom=.12,top=.88,wspace=.30)
for i,(amp,title) in enumerate(zip([.1,.4,.75],['Weak forcing','Four-cycle','Chaotic response'])):
    ax=fig.add_subplot(1,3,i+1,projection='3d')
    z=trace[np.isclose(trace['epsilon'],amp)]
    for cycle in np.unique(z['cycle']):
        c=z[z['cycle']==cycle]
        ax.plot(c['x'],c['y'],c['phase'],lw=.6,color='#16657e',alpha=.75)
    ax.scatter(z['x'][0],z['y'][0],z['phase'][0],s=28,depthshade=False,color='#a84524')
    ax.set(xlabel='Prey',ylabel='Predator',zlabel='Phase θ/2π',title=f'{title}, ε = {amp}',xlim=(0,1.04*max(trace['x'])),ylim=(0,1.04*max(trace['y'])),zlim=(0,1))
    ax.set_zticks([0,.5,1],labels=['0','0.5','1'])
fig.savefig(root/'figures'/'phase-lift.png',dpi=180)
h=read('annual-floor'); c=read('continuation')
fig,(a,b)=plt.subplots(1,2,figsize=(9.6,3.8),layout='constrained')
for direction,marker,color in [(1,'o','#17627c'),(-1,'+','#ce6726')]:
    z=c[c['direction']==direction]
    a.scatter(z['epsilon'],z['x'],s=2,alpha=.55,marker=marker,color=color,label='Increasing' if direction==1 else 'Decreasing')
a.set(xlabel='Short-cycle amplitude ε',ylabel='Prey at return',title='A   Direction of parameter change');a.legend(markerscale=4,fontsize=8)
q=np.unique(h['q']);e=np.unique(h['epsilon'])
z=h['minimum'].reshape(len(q),len(e))
im=b.pcolormesh(e,q,np.maximum(z,1e-6),shading='nearest',norm=LogNorm(1e-6,4),cmap='viridis')
for v,style in [(2/3,':'),(.7,'--')]:b.axhline(v,c='white',ls=style,lw=1.4,label=f'q = {v:.3f}')
b.legend(fontsize=7,facecolor='black',labelcolor='white')
b.set(xlabel='Annual amplitude ε',ylabel='Access q',title='B   Annual predator floor')
fig.colorbar(im,ax=b,label='Minimum density (floor at 10⁻⁶)')
fig.savefig(root/'figures'/'design-map.png',dpi=190)
