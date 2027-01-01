"""Check replay completeness and compare final-pass events with archived production."""
import json
from pathlib import Path
from statistics import median

work = Path('.work')
def rows(p):
    return [json.loads(line) for line in (work / p).read_text().splitlines()]

ref = {(r['key'],r['file']): r for r in rows('input/experiments/ftftlc-pi5/evidence/run.jsonl')
       if r['mode']=='old'}
runs = rows('final.jsonl')
assert len(runs)==36
summary = {}
for key in ('incremental','native'):
    per_file = {}
    counts = []
    medians = {}
    for mode in ('prod','base','candidate'):
        times = []
        per_file[mode] = []
        for n in range(6):
            name = f'fresh-{n:03}.uc8'
            r, = [x for x in runs if (x['key'],x['mode'],x['file'])==(key,mode,name)]
            old = ref[key,name]
            assert r['match'] and old['sha']==r['sha'] and old['size']==22*r['frames']
            assert len(r['times'])==4 and min(r['times'])>0
            if mode=='prod':
                counts.append(r['frames'])
            times.extend(r['times'][1:])
            per_file[mode].append(median(r['times'][1:]))
        medians[mode] = median(times)
    summary[key] = dict(events=counts, total=sum(counts), cpu_ms=medians,
        saved_pct=100*(1-medians['candidate']/medians['base']),
        over_production_pct=100*(medians['candidate']/medians['prod']-1),
        per_file_saved_pct=[100*(1-c/b) for c,b in zip(per_file['candidate'],per_file['base'])])
print(json.dumps(summary,indent=2))
