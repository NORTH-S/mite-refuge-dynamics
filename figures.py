"""Render the report figures from Wolfram output. Run after run-study.wls."""
from pathlib import Path
import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.colors import ListedColormap
from matplotlib.lines import Line2D
root=Path(__file__).resolve().parent
directory=root/"figures"
directory.mkdir(exist_ok=True)
def load(name):
    with (root/"results"/(name+".csv")).open(encoding="utf-8-sig") as f:
        return list(csv.DictReader(f))
def col(rows, key):
    return np.array([float(r[key]) for r in rows])
def save(fig,name):
    fig.savefig(directory/(name+".png"),dpi=210,bbox_inches="tight",facecolor="white")
    plt.close(fig)
plt.rcParams.update({"font.size":9,"axes.spines.top":False,"axes.spines.right":False,"axes.labelcolor":"#293943","axes.titlelocation":"left","axes.titleweight":"bold"})
blue="#126079"
orange="#ae492d"
rows=load("trajectories")
names=["Baseline","Enrichment","Moderate refuge","Strong refuge"]
f,axs=plt.subplots(2,4,figsize=(10.1,4.6),layout="constrained")
for j,(label,name) in enumerate(zip("ABCD",names)):
    sel=[r for r in rows if r["case"]==label and float(r["time"])<=120]
    t,x,y=(col(sel,z) for z in ("time","prey","predator"))
    ax=axs[0,j]
    ax.plot(t,x,color=blue,lw=1.2);ax.plot(t,y,color=orange,ls="--",lw=1.2)
    ax.set(xlim=(0,120),ylim=(-.1,5.25),xlabel="Scaled time");ax.set_title(label+"   "+name,fontsize=9)
    ax=axs[1,j];ax.plot(x,y,color=blue,lw=1);ax.plot(x[0],y[0],"o",color="black",ms=3)
    ax.set(xlim=(-.1,5.2),ylim=(-.1,4.3),xlabel="Prey density")
    if j==0:
        axs[0,j].set_ylabel("Scaled density");ax.set_ylabel("Predator density")
f.legend(handles=[Line2D([],[],color=blue,label="Prey"),Line2D([],[],color=orange,ls="--",label="Predator")],loc="outside lower center",ncol=2,frameon=False)
save(f,"scenarios")
mechanisms=load("mechanisms")
f,axes=plt.subplots(1,3,figsize=(9,3.25),layout="constrained")
xx=np.linspace(0,5,240)
for a,(stage,title,access) in zip(axes,[("linear","1  Linear encounters",1),("saturated","2  Saturating intake",1),("refuge","3  Reduced access",.7)]):
    sel=[r for r in mechanisms if r["stage"]==stage]
    prey_null=(1-xx/5) if stage=="linear" else (1+xx)*(1-xx/5)/access
    xe=.5 if stage=="linear" else .5/(access-.5)
    gx,gy=np.meshgrid(np.linspace(0,5,55),np.linspace(0,4,45))
    intake=gx if stage=="linear" else access*gx/(1+gx)
    a.streamplot(gx,gy,gx*(1-gx/5)-intake*gy,(intake-.5)*gy,color="#c0cbd0",density=.72,linewidth=.65,arrowsize=.75)
    ye=(1-xe/5) if stage=="linear" else (1+xe)*(1-xe/5)/access
    for x,y,stable in [(0,0,False),(5,0,False),(xe,ye,stage!="saturated")]:
        a.plot(x,y,"o",mec="black",mfc="black" if stable else "white",ms=5,zorder=6,clip_on=False)
    a.plot(xx,prey_null,color=orange,ls="--",lw=1.3)
    a.axvline(xe,color="#666666",ls=":",lw=1.6)
    a.plot(col(sel,"prey"),col(sel,"predator"),color=blue,lw=1)
    a.set(xlim=(0,5),ylim=(0,4),xlabel="Prey density");a.set_title(title,fontsize=10)
axes[0].set_ylabel("Predator density")
f.legend(handles=[Line2D([],[],color=blue,label="Trajectory"),Line2D([],[],color=orange,ls="--",label="Prey nullcline"),Line2D([],[],color="#666666",ls=":",label="Predator nullcline")],loc="outside lower center",ncol=3,frameon=False)
save(f,"mechanisms")
f,(a,b)=plt.subplots(1,2,figsize=(9,3.5),layout="constrained")
k=np.linspace(1.05,8,450);q=np.linspace(.15,1,450)
K,Q=np.meshgrid(k,q)
Z=np.where(Q<.5*(1+1/K),0,np.where(Q*(K-1)<.5*(K+1),1,2))
a.pcolormesh(k,q,Z,cmap=ListedColormap(["#e7dfd5","#afe0d8","#f5c6a9"]),shading="auto")
a.plot(k,.5*(1+1/k),color=blue);a.plot(k,.5*(k+1)/(k-1),color=orange)
a.set(xlim=(1.05,8),ylim=(.15,1.01),xlabel="Capacity k",ylabel="Hunting access q");a.set_title("A   Long-run regimes",fontsize=10)
for x,y,s in [(4,.38,"Predator loss"),(2.5,.78,"Stable"),(6.4,.93,"Cycles")]:a.text(x,y,s,fontsize=9)
a.axvline(5,ls=":",c="black",lw=.9)
data=[row for row in load("envelope") if float(row["q"])>.75]
for lo,hi,style in [(.52,.60,"-"),(.60,1,"--")]:
    b.plot([lo,hi],[5,5],style,color="#555555",lw=1.6)
for lo,hi,style in [(.60,.75,"-"),(.75,1,"--")]:
    access=np.linspace(lo,hi,180)
    b.plot(access,.5/(access-.5),style,color=blue,lw=2)
for key in ("minPrey","maxPrey"):
    b.plot(col(data,"q"),col(data,key),".",ms=3.4,color=orange)
for x,y,name in [(.60,5,"Transcritical"),(.75,2,"Hopf")]:
    b.plot(x,y,"o",color="black",ms=3.5)
    b.annotate(name,(x,y),xytext=(5,-13),textcoords="offset points",fontsize=8)
b.set(xlabel="Hunting access q at k = 5",ylabel="Scaled prey density",ylim=(-.1,5.5));b.set_title("B   Equilibria and cycle extrema",fontsize=10)
b.legend(handles=[Line2D([],[],color=blue,label="Stable equilibrium"),Line2D([],[],color=blue,ls="--",label="Unstable equilibrium"),Line2D([],[],color=orange,marker=".",ls="",label="Cycle extrema")],loc="lower left",fontsize=7,frameon=False)
save(f,"regimes")
data=load("ensemble")
f,axes=plt.subplots(1,2,figsize=(9,3.45),layout="constrained")
for a,key,s in zip(axes,["preyFrom2","minPredator"],["Prey, times 2–120","Predator, times 0–120"]):
    for value,color,style,name in [(2/3,blue,"-","q = 2/3"),(.7,orange,"--","q = 0.70")]:
        sel=[r for r in data if abs(float(r["q"])-value)<1e-6];ds=np.unique(col(sel,"delta"))
        v=[col([r for r in sel if float(r["delta"])==d],key) for d in ds]
        a.fill_between(ds,[min(x) for x in v],[max(x) for x in v],alpha=.12,color=color)
        a.plot(ds,[np.median(x) for x in v],style,c=color,label=name)
    a.set_title(s,fontsize=10);a.set(xlabel="Scaled mortality",ylabel="Sampled minimum density");a.legend(frameon=False)
save(f,"sensitivity")
for value in (2/3,.7):
    sel=[r for r in data if abs(float(r["q"])-value)<1e-6]
    for key in ["preyFrom2","preyFrom5","preyFrom10","minPredator"]:
        vals=col(sel,key);print(value,key,min(vals),np.median(vals),max(vals),sum(vals<.25))

