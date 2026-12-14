"""Emit script-free job routes and a level index from the offline snapshot."""
import ast
import collections
import re
from html import escape
from functools import lru_cache
from paths import early, late, plans, milestones

BANDS = [(1,9),(10,14),(15,19),(20,24),(25,29),(30,39),(40,49),(50,59),
         (60,69),(70,79),(80,89),(90,100)]
TESTS = {100:20000,200:20100,300:20200,400:20300}
LOCAL = {0:[10000,10001],100:[10411,10400],200:[10210,10211],
         300:[10123,10000],400:[10303,10315,10316]}
STOPS = [[1005,1000,1001,1002,1011,1012,10000],[],[10104,10405,10224,10300],
         [10002,10106,10311,10512,10801],[10509,10800,10213],
         [10500,10414,10700,10607,10608,10609,10610,10611],
         [10514,10605,10606,10612,10614,10615,10003,10603],
         [10621,10622,10623,10624,10625,10626,10627,10636,10511,10429],
         [10006,10007,10008,10430,10431],[10640,10430],[10431,10008],[10635,10640]]
NOTES = [
 'Finish island errands before taking the ship from Southperry. Olaf is in Lith Harbor after the crossing. Islanders should stay on the island and skip mainland stops.',
 'Advance at 10 in your home town. Check nearby quest requirements before selling materials. Buy only the equipment you can wear.',
 'Combine the Ellinia and Perion hunts if you need Axe Stumps for both. Keep drops until you check all turn-ins.',
 'At 21, look for Lakelis in Kerning City for First Time Together. Start Maya’s chain in Henesys for later collections. At 24 take Notes on the Board before hunting Horny Mushrooms.',
 'At 26 get Bad for Business before the Evil Eye hunt. Finish first-job decisions and price a second-job weapon before your test.',
 'Complete the four qualification steps before spending second-job points. Start the Secret Book chain at 32 and follow the Hollow introductions at 39.',
 'At 41, finish Light for the Road before The Road Home party quest. Try a group of three or four. Compare total EXP including time spent finding a party.',
 'Start the lantern chain after Welcome to the Hollow. Collect objectives on the same trip as your hunts. Check the 53 and 55 gates before returning.',
 'John’s level 65 sequence is an alternative to another long hunt. Check the older Gladius chain before attempting The Eyes Glow. Save bosses for a prepared group.',
 'Review skill ranks and test two routes with the same buffs. The snapshot covers second jobs only. Clear missed chain endings if they justify the travel.',
 'Compare your best solo route with a party rotation. Include restocks, missed attacks and travel. Keep the cheaper route if both yield similar EXP.',
 'Measure two ten-minute runs per map. Multiply each EXP gain by six for an hourly estimate. Compare the median cost of potions, ammunition and travel against loot.']
DAGGERS = [
 ('STR Thief → Bandit', [1332017,1332006,1332009,1332013,1332014,1332016,1332019,1332021],
  'Keep LUK as the damage stat. At 22 check Stinger. For Cass at 30, aim for 25 STR and 60 LUK including reliable gear. If you have 18 STR, the shortfall is 7. Korean Fan has no listed STR gate. Check armor DEX separately and compare general clothing before buying a set.'),
 ('DEX Thief → Bandit', [1332017,1332003,1332005,1332007,1332008,1332010,1332011,1332012,1332015,1332018,1332020],
  'At 30 compare Reef Claw with Cass. Both ask for 60 LUK, but Reef Claw needs 25 DEX. At 40 compare Gephart with Korean Fan. Keep DEX only for weapon and armor gates.'),
 ('Low-secondary dagger', [1332000,1332001,1332017,1332013,1332022],
  'Keep a low-requirement backup. The gap before Korean Fan can cost extra hits per kill. Test that cost before locking into a low-DEX or low-STR plan.')]

def generate(root, tables, jobs, out, emit, describe):
    mobs, maps, npc, quests = (tables[k] for k in ('monsters','maps','npcs','quests'))
    skills = tables['skills']
    weapons = {}
    for path in sorted((root/'source').glob('catalog-data-*.vz')):
        for raw in path.read_text().splitlines():
            if not raw.strip().startswith('catalog_entry(f,') or 'Weapon · ' not in raw:
                continue
            key, _, name, kind, req, stats, *_ = ast.literal_eval('('+raw.split('catalog_entry(f,')[1])
            level = re.search(r'Lv (\d+)',req)
            weapons[key] = (int(level[1]) if level else 0,kind.split(' · ')[-1],name,req,stats)
    def place(mid):
        return escape(maps[mid]['name']) + f' <small>#{mid}</small>'
    def hunt(key):
        row = mobs[key]
        spawn = max(row.get('spawns',[]), key=lambda s:s['count'], default=None)
        return place(spawn['map_id']) if spawn else 'No direct placement recorded'
    def stop(key):
        q = quests[key]
        who = npc.get(q.get('npc_id'),{})
        where = who.get('maps',[])
        title = escape(q['name'])
        gate = 'Lv '+str(q['level_min']) if 'level_min' in q else 'Level unlisted'
        xp = sum(x['value'] for x in q.get('rewards',[]) if x['type']=='exp')
        reward = f' · {xp:,} EXP' if xp else ''
        emit(f'<details class="stop" data-quest="{key}"><summary>{gate} · {title}{reward}</summary>')
        emit(f'<p><b>{escape(who.get("name","Contact unlisted"))}</b> · {escape(q["region"])} · Quest #{key}</p>')
        if where:
            emit('<p>NPC maps · '+' · '.join(map(place,where))+'</p>')
        for field, label in [('requirements','Objectives and gates'),('start_items','Received at start'),('rewards','Rewards')]:
            rows=[]
            for r in q.get(field,[]):
                if field=='rewards' and r.get('guaranteed') is False and q.get('reward_random'):
                    continue
                text = re.sub(r'</?a[^>]*>', '', describe(r))
                if r['type']=='mob' and r['id'] in mobs:
                    text += ' · '+hunt(r['id'])
                rows.append(text)
            if rows:
                emit(f'<p><b>{label}</b> '+ ' · '.join(rows)+'</p>')
        if q.get('reward_choices') or q.get('reward_random'):
            emit('<p>Additional choice or random rewards. Check the full pool in World guide before choosing.</p>')
        if 'next_quest_id' in q:
            nxt=q['next_quest_id']
            emit(f'<p>Next · {escape(quests.get(nxt,{}).get("name","Unlisted"))} #{nxt}</p>')
        if q.get('repeat') or q.get('rotation'):
            emit('<p>Schedule · '+escape(q.get('repeat') or q['rotation']['cadence'])+'</p>')
        emit('<label><input type="checkbox">Finished this step</label></details>')
    def equipment(keys):
        emit('<ul>')
        for key in keys:
            _,_,name,req,stats=weapons[key]
            emit(f'<li><b>{escape(name)}</b> #{key} · {escape(req or "Requirements unlisted")} · {escape(stats.split(" · ")[0])}</li>')
        emit('</ul>')
    def panel(title,body):
        emit('<article><h4>'+escape(title)+'</h4>'+escape(body)+'</article>')
    def prerequisites(job):
        emit('<details><summary>Skill prerequisites and caps</summary><ul>')
        for s in skills.values():
            if s['job_id']!=job: continue
            needs = [escape(skills[r['skill_id']]['name'])+' '+str(r['level']) for r in s.get('required_skills',[])]
            emit(f'<li><b>{escape(s["name"])}</b> · max {s["max_level"]} · '+('Requires '+' + '.join(needs) if needs else 'No skill gate listed')+'</li>')
        emit('</ul></details>')
    # One function per quest keeps the generated source small across shared routes.
    for key in quests:
        out.append(f'fn route_q{key}(f: *u8) {{')
        stop(key)
        out.append('}')
    def show(keys):
        for key in dict.fromkeys(keys):
            out.append(f'  route_q{key}(f)')
    out.append('fn quest_journal(f: *u8) {')
    out.append('  start_view(f,"journal","Quests by level","433 client records grouped by minimum level. Job, event, rotation and prerequisite restrictions still apply. Checkmarks are local to each list and reset on reload.")')
    groups=collections.defaultdict(list)
    for key,q in quests.items():
        lv=q.get('level_min',0)
        band=next((a for a,b in BANDS if a<=lv<=b),0)
        groups[band].append(key)
    for low,high in BANDS+[(0,0)]:
        keys=groups[low]
        if not keys: continue
        heading=f'Lv {low}–{high}' if low else 'No minimum listed'
        emit(f'<details class="journal-band"><summary>{heading} · {len(keys)} quests</summary>')
        for region in sorted({quests[k]['region'] for k in keys}):
            emit('<h3>'+escape(region)+'</h3>')
            show(sorted((k for k in keys if quests[k]['region']==region),key=lambda k:(quests[k].get('level_min',0),k)))
        emit('</details>')
    emit('<p>The highest listed minimum is 65. Later levels can revisit unfinished chains.</p></section>')
    out.append('}')
    out.append('fn job_route(f: *u8, id: *u8) {')
    for j in jobs:
        key,job=j['key'],j['job']
        family = job//100*100
        out.append(f'  if strcmp(id,"job-{key}") == 0 {{')
        emit(f'<section class="route" data-route="{key}"><h3>Build choices</h3><div class="plan">')
        a,b,party,types=plans[job]
        for option in (a,b): panel(*option.split('|'))
        panel('In a party',party)
        emit('</div>')
        if job in (400,420):
            for title,keys,note in DAGGERS:
                emit(f'<details class="dagger"><summary>{title}</summary><p>{note}</p>')
                equipment(keys)
                emit('</details>')
        prerequisites(job)
        if types:
            emit('<details><summary>Weapon upgrades and AP requirements</summary><p>Check the class restriction and current gear before spending AP. These are catalog options. Availability and prices vary.</p>')
            for kind in types:
                emit('<details><summary>'+kind+'</summary>')
                equipment(sorted((k for k,v in weapons.items() if v[1]==kind),key=lambda k:weapons[k][0]))
                emit('</details>')
            emit('</details>')
        emit('<h3>Leveling and quest stops</h3><p>Open a level range, then a quest for objectives, contacts and rewards. Maps are trial routes from client placements. Compare EXP and potion costs before moving on. Checkmarks reset on reload and do not sync between lists.</p>')
        if not job:
            emit('<p>After level 9 these are mainland challenge options for permanent Beginners. Islanders can repeat the starter circuit and ignore mainland quests.</p>')
        pairs=[(2,5)]+early[family]+late.get(job,[])
        for idx,(first,second) in enumerate(pairs):
            low,high=BANDS[idx]
            emit(f'<details class="leg" data-low="{low}"><summary>Lv {low}–{high} · {escape(mobs[first]["name"])} or {escape(mobs[second]["name"])}</summary>')
            emit('<div class="plan">')
            for mob in (first,second):
                m=mobs[mob]
                emit(f'<article data-mob="{mob}"><h4>{escape(m["name"])} · Lv {m["level"]}</h4>{hunt(mob)}<br>{stats_for(root,mob)}</article>')
            emit('</div>')
            stage = (0 if idx==0 else family if idx<5 else job)
            step = (0 if idx==0 else min(2,(idx-1)//2) if idx<5 else 0 if idx==5 else 1 if idx<=7 else 2)
            emit('<p><b>Training focus</b> '+escape(milestones[stage][step])+'</p>')
            note=NOTES[idx]
            if job==0 and idx in (1,4,5,9):
                note={1:'Skip advancement. Check the equipment class text before shopping.',4:'Test the Evil Eye hunt after 26. Keep your previous route if misses or potion costs rise.',5:'Skip job tests. Try the Secret Book chain at 32 if your damage is sufficient.',9:'Compare your two most sustainable routes with the same supplies.'}[idx]
            emit('<p>'+escape(note)+'</p>')
            if idx==5 and family:
                emit('<h4>Second job · qualification sequence</h4>')
                show(range(TESTS[family],TESTS[family]+4))
            emit('<h4>'+('Catch-up options' if low>=70 else 'Quest stops')+'</h4>')
            selected=LOCAL[family] if idx==1 else STOPS[idx]
            show([k for k in selected if quests[k].get('level_min',0)<=high])
            emit('</details>')
        if job in TESTS:
            emit('<details class="test-chain"><summary>Lv 30 · Your advancement test</summary>')
            show(range(TESTS[job],TESTS[job]+4))
            emit('</details><p>Choose your second job for levels 30–100.</p>')
        for other in jobs:
            if (job in TESTS and other['family']==key and other!=j) or (job==0 and other['job'] in TESTS):
                emit(f'<label class="jump-job" for="{other["key"]}">{escape(other["name"])}</label>')
        emit('<label class="jump-job" for="vjournal">All quests by level</label></section>')
        out.append('    return\n  }')
    out.append('}')

@lru_cache(None)
def stats_for(root,key):
    for row in (root/'source/dataset.vz').read_text().splitlines():
        if row.strip().startswith(f'monster(f, {key},'):
            _,_,_,hp,xp,tag,*_=ast.literal_eval('('+row.split('monster(f,')[1])
            return f'{hp:,} HP · {xp:,} base EXP<br><small>{escape(tag)}</small>'
    raise ValueError(key)
