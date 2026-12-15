"""Recompute the simplified reference only. No access to the detailed simulator."""
from audit import rows,D,lengths
from core import calc,root
import json,math
tasks=json.loads((D/'targets.json').read_text())
count=0
for r in rows('reference'):
    if r['base']!='A2':continue
    t=tasks[r['id']];x=t['points'][int(r['case'])-1]
    if t['level']<=2:
        s=calc(x['Te_C'],x['Tc_C'],x['isentropic_efficiency'],fluid=x['fluid'])
    else:
        le,lc=lengths(x)
        def residual(z):
            te,tc=z
            a=calc(te,tc)
            return [1000*a['cooling_kW']-10*le*(26-te),a['Qc_W']-12*lc*(tc-x['condenser_air_C'])]
        sol=root(residual,[14.,47.])
        assert sol.success and max(abs(sol.fun))<1e-4
        s=calc(*sol.x)
    for k in ('cop','cooling_kW','power_kW'):assert math.isclose(float(r[k]),s[k],rel_tol=1e-7)
    count+=1
assert count==100
print('Recomputed 100 simplified reference rows.')
