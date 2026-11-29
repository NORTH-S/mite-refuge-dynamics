"""Stocks, intake flows and controls for the mite colony."""
from pathlib import Path
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
fig, ax=plt.subplots(figsize=(9,2.9))
ax.set(xlim=(0,10),ylim=(0,3.9))
ax.axis('off')
def box(x,y,w,label,color):
    ax.add_patch(FancyBboxPatch((x,y),w,.50,boxstyle='round,pad=0.04',facecolor=color,edgecolor='#325261'))
    ax.text(x+w/2,y+.25,label,ha='center',va='center',fontsize=10)
def arrow(start,end,label='',dy=.15):
    ax.annotate('',xy=end,xytext=start,arrowprops={'arrowstyle':'->','color':'#325261','lw':1.5})
    if label: ax.text((start[0]+end[0])/2,(start[1]+end[1])/2+dy,label,ha='center',fontsize=9)
box(.6,.65,2.25,'Spider mites   N','#d6e9de')
box(6.25,.65,2.30,'Predatory mites   P','#dcebf2')
box(3.72,.65,1.65,'Intake   g(N)P','#fbdfc9')
arrow((2.89,.9),(3.68,.9),'prey loss',.22)
arrow((5.41,.9),(6.21,.9),'gain × e',.22)
arrow((8.59,.9),(9.65,.9),'loss mP',.2)
arrow((1.72,2.05),(1.72,1.20))
ax.text(1.72,2.2,'Recruitment rN(1 − N/K)',ha='center',fontsize=10)
ax.text(1.72,3.45,'Leaf capacity K(t), periodic in stage 4',ha='center',fontsize=10)
arrow((1.72,3.35),(1.72,2.55))
ax.text(4.52,2.2,'Leaf cover sets access q',ha='center',fontsize=10)
arrow((4.52,2.05),(4.52,1.20))
ax.plot([7.4,7.4,4.55],[.6,.18,.18],color='#325261',lw=1.2)
arrow((4.55,.18),(4.55,.60))
ax.text(6.0,.25,'more predators, higher intake',ha='center',fontsize=8)
fig.savefig(Path(__file__).resolve().parent/'figures'/'system.png',dpi=210,bbox_inches='tight',pad_inches=.02)

