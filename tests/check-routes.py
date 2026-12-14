"""Check all level windows, route placements, advancement chains and the quest index."""
import gzip
import json
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
def records(name):
    return {r['id']:r for r in json.load(gzip.open(root/'data'/(name+'.json.gz')))}

page = gzip.decompress((root/'Maple-Field-Atlas-R19.html.gz').read_bytes()).decode()
quests, monsters = records('quests'), records('monsters')
jobs = json.loads((root/'data/jobs.json').read_text())
journal = page.split('id="view-journal"',1)[1].split('</section>',1)[0]
ids = list(map(int,re.findall(r'data-quest="(\d+)"',journal)))
assert len(ids)==433 and set(ids)==set(quests)
assert 'Hyper Body' not in page
total=0
for job in jobs:
    key = job['key']
    route=page.split(f'data-route="{key}"',1)[1].split('</section>',1)[0]
    stops=[int(i) for i in re.findall(r'data-quest="(\d+)"',route)]
    family=job['job']//100
    if family:
        start=19900+family*100
        assert [i for i in stops if 20000<=i<=20303]==list(range(start,start+4))
    legs=re.split(r'<details class="leg" data-low="(\d+)">',route)[1:]
    bands=[1,10,15,20,25]
    if key!=job['family'] or key=='vbegin': bands+=[30,40,50,60,70,80,90]
    assert list(map(int,legs[::2]))==bands
    for low,leg in zip(bands,legs[1::2]):
        total+=1
        end=next((n-1 for n in [10,15,20,25,30,40,50,60,70,80,90] if n>low),100)
        leg=leg.split('<details class="test-chain">')[0]
        assert 'Training focus' in leg and 'data-quest=' in leg
        for q in re.findall(r'data-quest="(\d+)"',leg):
            if 'level_min' not in quests[int(q)]:
                assert int(q)==1001 and low==1 and 'Level unlisted' in leg
            else:
                assert quests[int(q)]['level_min']<=end,(key,low,q)
        matches=re.findall(r'data-mob="(\d+)">.*?<small>#(\d+)</small>',leg)
        assert len(matches)==2
        for monster,place in matches:
            assert int(place) in {s['map_id'] for s in monsters[int(monster)]['spawns']}
    if key in ('vth','vba'):
        assert route.count('class="dagger"')==3
        assert 'Cass</b> #1332009 · Warrior, Thief · Lv 30 · STR 25 · LUK 60' in route
        assert 'Reef Claw</b> #1332010 · Thief · Lv 30 · DEX 25 · LUK 60' in route
assert total==152
print('PASS: 15 job guides, 152 level windows, 304 placements, 433 quests and four advancement chains')
