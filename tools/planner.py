"""Build the offline planner. Bind the CSP to the exact UTF-8 script bytes."""
import ast
import base64
import hashlib
import json
import re


def generate(root, tables, jobs, output, emit):
    data = {'jobs': jobs, 'gear': {}, 'skills': {}, 'quests': {}, 'mobs': {}}
    for path in sorted((root/'source').glob('catalog-data-*.vz')):
        for line in path.read_text().splitlines():
            if not line.strip().startswith('catalog_entry(f,'):
                continue
            key, cat, name, kind, req, stats, flags, _ = ast.literal_eval('('+line.split('catalog_entry(f,')[1])
            if cat in (1, 2):
                data['gear'][key] = dict(name=name, kind=kind, req=req, stats=stats, flags=flags)
    for s in tables['skills'].values():
        if s['job_id'] in {j['job'] for j in jobs}:
            data['skills'][s['id']] = dict(job=s['job_id'],name=s['name'],max=s['max_level'],
                needs=[[r['skill_id'],r['level']] for r in s.get('required_skills',[])])
    for q in tables['quests'].values():
        data['quests'][q['id']] = dict(name=q['name'],area=q['region'],level=q.get('level_min'),
            npc=tables['npcs'].get(q.get('npc_id'),{}).get('name',''),
            needs=[[r['id'],r['state']] for r in q.get('requirements',[]) if r['type']=='quest'],
            xp=sum(x['value'] for x in q.get('rewards',[]) if x['type']=='exp'))
    for line in (root/'source/dataset.vz').read_text().splitlines():
        if line.strip().startswith('monster(f,'):
            key,name,lv,hp,xp,*_=ast.literal_eval('('+line.split('monster(f,')[1])
            if xp>0 and key in tables['monsters'] and tables['monsters'][key].get('spawns'):
                data['mobs'][key]=dict(name=name,level=lv,xp=xp)
    assert len(data['gear'])==1240 and len(data['skills'])==93 and len(data['quests'])==433
    base=root/'source'
    payload=json.dumps(data,separators=(',',':'),ensure_ascii=False).replace('<','\\u003c')
    script=(base/'planner.js').read_text().replace('/*DATA*/null', payload)
    assert not re.search('</script',script,re.I)
    digest=base64.b64encode(hashlib.sha256(script.encode()).digest()).decode()
    for name,text in [('hash',digest),('style',(base/'planner.css').read_text()),
                      ('view',(base/'planner.html').read_text()),('script','<script>'+script+'</script>')]:
        output.append(f'fn planner_{name}(f: *u8) {{')
        for i in range(0,len(text),8000):
            emit(text[i:i+8000])
        output.append('}')
