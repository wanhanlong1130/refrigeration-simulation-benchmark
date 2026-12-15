"""Deterministic Python/CoolProp reference for the pilot."""
from CoolProp.CoolProp import PropsSI as prop
from scipy.optimize import root
def calc(te,tc,eta=.72,motor=.90,sh=5.,sc=5.,disp=90.,rpm=1000.,vol=.85,fluid='R134a'):
    assert 0<eta<=1 and 0<motor<=1 and 0<vol<=1 and tc>te and min(sh,sc,disp,rpm)>0
    pe=prop('P','T',te+273.15,'Q',1,fluid)
    pc=prop('P','T',tc+273.15,'Q',0,fluid)
    def suction(k): return prop(k,'P',pe,'T',te+273.15+sh,fluid)
    h1=suction('H')
    h3=prop('H','P',pc,'T',tc+273.15-sc,fluid)
    h2s=prop('H','P',pc,'S',suction('S'),fluid)
    m=disp*1e-6*rpm/60*vol*suction('D')
    shaft=m*(h2s-h1)/eta
    q=m*(h1-h3)
    return dict(cooling_kW=q/1000,power_kW=shaft/motor/1000,cop=q*motor/shaft,
                Te_C=te,Tc_C=tc,mdot_kg_s=m,Qc_W=q+shaft)
def coil(le,lc,ue=10,uc=12):
    def residual(x):
        te,tc=x
        d=calc(te,tc)
        return [d['cooling_kW']*1000-ue*le*(26-te),d['Qc_W']-uc*lc*(tc-35)]
    sol=root(residual,[14.,47.])
    assert sol.success and max(abs(sol.fun))<1e-4
    return dict(calc(*sol.x),Le_m=le,Lc_m=lc,max_residual_W=max(abs(sol.fun)))
