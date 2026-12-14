"""Verify that cards, chapter art and skill lists use the intended IDs."""
import base64
import gzip
import json
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
def read(name):
    return json.load(gzip.open(root/'data'/(name+'.json.gz')))

page = gzip.decompress((root/'Maple-Field-Atlas-R17.html.gz').read_bytes()).decode()
jobs = json.loads((root/'data/jobs.json').read_text())
portraits = read('portraits')
assert len(set(portraits.values())) == len(jobs) == 15
skills = read('skills')
classes = re.findall(r'<label class="(atlas-cover|job-branch)" for="(\w+)">(.*?)</label>',page)
assert len(classes) == 15
assert sum(c[0]=='job-branch' for c in classes) == 10
cards = {key:body for _,key,body in classes}
for job in jobs:
    key = job['key']
    assert f'id="{key}"' in page
    chapter = page.split(f'id="view-job-{key}"',1)[1].split('</section>',1)[0]
    for block in [cards[key],chapter]:
        assert f'data-job-art="{key}"' in block
        assert f'data:image/webp;base64,{portraits[key]}"' in block
    raw = base64.b64decode(portraits[key],validate=True)
    assert raw[:4]==b'RIFF' and raw[8:12]==b'WEBP' and int.from_bytes(raw[4:8],'little')==len(raw)-8
    expected = {s['id']:s for s in skills if s['job_id']==job['job']}
    found = re.findall(r'<li data-job-skill="(\d+)">(.*?)</li>',chapter)
    assert set(map(int, [i for i,_ in found]))==set(expected) and expected
    for sid,body in found:
        row = expected[int(sid)]
        assert row['png'] in body and f'Max level {row["max_level"]}<' in body
    assert 'for="v7"' in chapter
assert page.count('data-job-skill=')==93
print('PASS: 15 distinct job illustrations on 30 surfaces and 93 correctly assigned class skill icons')
