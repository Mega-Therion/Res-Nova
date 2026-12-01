"""Spacetime-temperature map of a model disk galaxy: the local Unruh temperature T_U = hbar g / (2 pi c k_B) of the
baryonic field, painted as a rainbow over the disk, beside the rotation curve it produces. The color shows where
space is "hot" (Newtonian core) and where it cools to the de Sitter temperature and the boost (nu(g/a0)) turns on."""
import numpy as np, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from scipy.special import i0, i1, k0, k1
G=6.674e-11; kpc=3.086e19; Msun=1.989e30; hbar=1.0546e-34; c=2.998e8; kB=1.381e-23; a0=1.1607e-10
Md, Rd = 5e10*Msun, 3.0*kpc
def g_disk(r):                                   # Freeman exponential disk, midplane radial acceleration
    y=r/(2*Rd); return 2*np.pi*G*(Md/(2*np.pi*Rd**2))*y*(i0(y)*k0(y)-i1(y)*k1(y))*2*y/r*Rd
r=np.linspace(0.05,30,600)*kpc
gb=np.array([G*Md/(Rd**2)*0.5*(x/(2*Rd))**2*4*(i0(x/(2*Rd))*k0(x/(2*Rd))-i1(x/(2*Rd))*k1(x/(2*Rd)))/(x/Rd) for x in r])
gb=np.abs(gb)
nu=0.5+np.sqrt(0.25+a0/gb); gobs=gb*nu
TU=hbar*gb/(2*np.pi*c*kB); TdS=hbar*(2*np.pi*a0/c)/(2*np.pi*kB)   # de Sitter temperature with H0 = 2 pi a0 / c
fig=plt.figure(figsize=(13,5.6)); ax=fig.add_subplot(1,2,1)
X,Y=np.meshgrid(np.linspace(-30,30,500),np.linspace(-30,30,500)); R=np.hypot(X,Y)
T=np.interp(R*kpc,r,np.log10(TU))
im=ax.imshow(T,extent=[-30,30,-30,30],origin='lower',cmap='turbo'); cb=fig.colorbar(im,ax=ax); cb.set_label('log10 local Unruh temperature [K]')
ax.contour(X,Y,R,levels=[np.interp(a0,gb[::-1],r[::-1]/kpc)],colors='white',linewidths=1.5)
ax.set_title('Space-temperature map (white ring: g = a0, boost switches on)'); ax.set_xlabel('kpc'); ax.set_ylabel('kpc')
ax2=fig.add_subplot(1,2,2); rk=r/kpc
ax2.plot(rk,np.sqrt(gb*r)/1e3,'--',label='Newton (baryons only)'); ax2.plot(rk,np.sqrt(gobs*r)/1e3,lw=2.5,label='with temperature-gated boost nu(g/a0)')
ax2.set_xlabel('radius [kpc]'); ax2.set_ylabel('rotation speed [km/s]'); ax2.legend(); ax2.set_title(f'Rotation curve (T_dS ~ {TdS:.1e} K)')
plt.tight_layout(); plt.savefig('SPACETIME_TEMPERATURE_MAP.png',dpi=130); print('saved')
