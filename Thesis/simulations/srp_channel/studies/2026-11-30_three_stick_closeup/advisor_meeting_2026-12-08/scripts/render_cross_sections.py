import sys
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
S=Path(sys.argv[1]); out=Path(sys.argv[2]); sys.path.insert(0,str(S))
from render_wall_fix_proof import load
ALL={"ellipse_thin":("Elliptical sticks, thin walls (jets)",S/"paraview_data/g1_fix_active_3373198"),
 "flat_flush":("Flat sticks, flush full-depth walls (no jets)",S/"paraview_data/g1_sens_flatfull_active_3398851"),
 "meas_thinseal":("Measured sticks, thin seal",S/"paraview_data/meas_thinseal_field_active_3416058"),
 "meas_pinched":("Measured sticks, pinched, thin seal",S/"paraview_data/meas_pinched_field_active_3416060"),
 "meas_fullseal":("Measured sticks, flush full-depth seal",S/"paraview_data/meas_fullseal_field_active_3416059")}
keys=sys.argv[3].split(","); tag=sys.argv[4]; tlabel=sys.argv[5]
cases=[(ALL[k][0],k,ALL[k][1]) for k in keys]
X=[1.0,1.95,1.98,2.0,2.02,2.06,2.1,2.2,2.5,2.9]
data={}
for title,key,run in cases:
    x,y,z,u,v,vf,chi,flow=load(run); data[key]=(title,x,y,z,u,vf,chi)
kw=dict(cmap="coolwarm",vmin=0.3,vmax=2.3,shading="flat")
def panel(ax,key,xs,label=True):
    title,x,y,z,u,vf,chi=data[key]; xm=.5*(x[1:]+x[:-1]); i=int(np.argmin(abs(xm-xs)))
    us=np.ma.masked_where(vf[:,:,i]<1e-6,u[:,:,i]).T          # (y,z)
    m=ax.pcolormesh(z,y,us,**kw)
    ax.pcolormesh(z,y,np.ma.masked_where(vf[:,:,i].T>=1e-6,np.ones_like(us)),cmap="Greys",vmin=0,vmax=1.2,shading="flat")
    if chi[:,:,i].max()>0.01:
        zc,yc=.5*(z[1:]+z[:-1]),.5*(y[1:]+y[:-1]); ax.contour(zc,yc,chi[:,:,i].T,levels=[0.5],colors="k",linewidths=0.8)
    ax.set_aspect("equal"); ax.set_xlabel("z"); ax.set_ylabel("y")
    ok=~np.ma.getmaskarray(us)
    ax.set_title(f"x = {xm[i]:.3f}   max u = {us.max():.2f}",fontsize=10)
    return m
# side-by-side per station
for xs in X:
    fig,axes=plt.subplots(1,2,figsize=(10,4.6),constrained_layout=True)
    for ax,(title,key,_) in zip(axes,cases):
        m=panel(ax,key,xs); t=ax.get_title(); ax.set_title(""); ax.set_title(f"{title}\n"+t,fontsize=10,loc="left")
    fig.colorbar(m,ax=axes,label="u / U_in",shrink=0.85)
    d=out/{"g1":"old_geometry_ellipse_vs_flush","measured":"measured_thin_vs_flush_seal"}.get(tag,tag); d.mkdir(exist_ok=True)
    fig.savefig(d/f"xsec_compare_{tag}_x{xs:.2f}.png",dpi=150); plt.close(fig)
# overview grid per case
for title,key,_ in cases[:int(sys.argv[6])]:
    fig,axes=plt.subplots(2,5,figsize=(17,7.6),constrained_layout=True)
    for ax,xs in zip(axes.flat,X): m=panel(ax,key,xs)
    fig.colorbar(m,ax=axes,label="u / U_in",shrink=0.8); fig.suptitle(f"{title}: y-z cross-sections of streamwise velocity ({tlabel})",fontsize=13)
    (out/"overviews_all_stations").mkdir(exist_ok=True); fig.savefig(out/"overviews_all_stations"/f"xsec_overview_{key}.png",dpi=130); plt.close(fig)
print("done")
