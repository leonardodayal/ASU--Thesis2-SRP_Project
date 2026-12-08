import sys
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
S=Path(sys.argv[1]); sys.path.insert(0,str(S)); from render_wall_fix_proof import load
P=S/"paraview_data"
runs=[("Measured sticks, tapered, thin seal",P/"meas_thinseal_field_active_3416058"),
      ("Measured sticks, pinched, thin seal",P/"meas_pinched_field_active_3416060"),
      ("Measured sticks, tapered, flush full-depth seal",P/"meas_fullseal_field_active_3416059")]
x0,x1=1.9,2.4
fig,axes=plt.subplots(1,3,figsize=(18,5.4),constrained_layout=True)
for ax,(label,run) in zip(axes,runs):
    x,y,z,u,v,vf,chi,flow=load(run)
    u,v,vf,chi=u.mean(0),v.mean(0),vf.mean(0),chi.mean(0)
    xm,ym=.5*(x[1:]+x[:-1]),.5*(y[1:]+y[:-1])
    m=ax.pcolormesh(x,y,np.ma.masked_where(vf<1e-6,u),cmap="coolwarm",vmin=0.3,vmax=2.3,shading="flat")
    ax.pcolormesh(x,y,np.ma.masked_where(vf>=1e-6,np.ones_like(vf)),cmap="Greys",vmin=0,vmax=1.2,shading="flat")
    ax.contour(xm,ym,chi,levels=[0.5],colors="k",linewidths=0.8)
    keep=(xm>x0-0.05)&(xm<x1+0.05)
    xs=np.linspace(float(xm[keep][0]),float(xm[keep][-1]),int(keep.sum())); ys=np.linspace(float(ym[0]),float(ym[-1]),len(ym))
    ax.streamplot(xs,ys,u[:,keep],v[:,keep],color="white",density=1.4,linewidth=0.6,arrowsize=0.5)
    i=np.argmin(abs(xm-2.06))
    ax.set_xlim(x0,x1); ax.set_aspect("equal"); ax.set_xlabel("x"); ax.set_ylabel("y")
    ax.set_title(f"{label}\n{Path(run).name}   peak u at x=2.06: {u[:,i].max():.2f}",loc="left",fontsize=10)
fig.colorbar(m,ax=axes,label="x velocity u/U_in (z-averaged, t*=0.5)",shrink=0.8)
fig.savefig(sys.argv[2],dpi=140,bbox_inches="tight")
