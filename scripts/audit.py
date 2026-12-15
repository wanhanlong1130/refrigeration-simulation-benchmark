"""Recompute coverage, conditional COP errors and the geometry audit offline."""
import csv,json,math
from pathlib import Path
from statistics import mean
D=Path(__file__).resolve().parents[1]/'data'
def rows(name):
    with (D/(name+'.csv')).open() as f:return list(csv.DictReader(f))
def numbers(r):
    return all(r[k] and math.isfinite(float(r[k])) and float(r[k])>0 for k in ('cooling_kW','power_kW','cop'))
def lengths(d):
    return [n*d[k+'_coil']['geometry']['tube_length_m'] for n,k in [(84,'evaporator'),(30,'condenser')]]
def near(a,b):return math.isclose(a,b,rel_tol=1e-5,abs_tol=1e-5)
def audit():
    targets=json.loads((D/'targets.json').read_text())
    calls=json.loads((D/'calls.json').read_text())
    scores=rows('tasks_scored')
    cases=rows('cases_scored')
    ref={(x['id'],x['base'],int(x['case'])):x for x in rows('reference')}
    assert (len(targets),len(scores),len(cases),len(ref))==(40,120,300,170)
    for z in rows('summary'):
        grp=z['group'];lvl=int(z['level']);errors=[]
        for t in scores:
            if t['group']!=grp or int(t['level'])!=lvl:continue
            key=t['id']; data=[x for x in cases if x['tag']==grp+key]
            assert len(data)==len(targets[key]['points'])
            ok=all(numbers(x) for x in data)
            assert ok==bool(int(t['complete']))
            if ok:
                e=mean(abs(100*(float(x['cop'])/float(ref[key,x['ref'],int(x['case'])]['cop'])-1)) for x in data)
                assert near(e,float(t['ape_cop']))
                errors.append(e)
        assert len(errors)==int(z['complete'])
        if errors:assert near(mean(errors),float(z['ape_cop']))
        print('L%d %s   %2d/10   COP MAPE %%  %s'%(lvl,grp,len(errors),f'{mean(errors):.6g}' if errors else 'NA'))
    hits=clean=matched=total=0
    for tag,d in calls.items():
        key=tag[1:];target=targets[key]
        x=d['calls'];y=target['points']
        assert len(x)==len(y)==len(d['returns'])
        good=True
        for i,(call,t) in enumerate(zip(x,y)):
            q=call['arguments'].get('inputs',call['arguments']).copy()
            if target['level']>=3:
                correct=all(near(a,b) for a,b in zip(lengths(q),lengths(t)))
                for k in ('evaporator','condenser'):
                    q.pop(k+'_coil')
                    if q.get(k+'_hx')=='geometry':q.pop(k+'_hx')
                assert q=={k:v for k,v in t.items() if not k.endswith('_coil')}
            else:correct=q==t
            total+=1; matched+=int(correct)
            good=good and correct
        if target['level']==4:
            best=max(range(len(y)),key=lambda j:float(ref[key,'A1',j+1]['cop']))
            guess=next(float(s['chosen']) for s in scores if s['id']==key and s['group']=='C')
            hit=near(lengths(y[best])[1],guess)
            hits+=hit;clean+=int(hit and good)
    print(f'Target-matched calls {matched}/{total}. L4 choice hits {hits}/10. All inputs matched and choice correct {clean}/10.')
    assert (matched,total,hits,clean)==(83,100,8,6)
if __name__=='__main__':audit()
