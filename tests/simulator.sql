-- Rebuild inside the pinned OSMS API directory. Retain numeric IDs.
create temp table items as select value doc,value->>'id' code,value->>'name' title from json_each(cast(readfile('items.json') as text));
create table kit as select code,doc->>'sub_category' slot,coalesce(doc->>'$.weapon.type',doc->>'sub_category') subtype,
 coalesce(doc->>'req_classes','') classes,coalesce(doc->>'$.stats.reqPOP',0) fame,coalesce(doc->>'$.stats.tuc',0) capacity
 from items where doc->>'category'='Equipment';
create unique index kit_id on kit(code);
create table scrolls(n integer primary key,code int unique,subtype text,success int,ruin int);
insert into scrolls(code,subtype,success,ruin)
 select code,case doc->>'$.scroll.slot' when '1H Blunt' then '1H Blunt Weapon' when '2H Blunt' then '2H Blunt Weapon'
 when 'Other' then case when title like 'Hat %' then 'Hat' when title like 'Topwear %' then 'Top' when title like 'Bottomwear %' then 'Bottom' else 'Pet Equip' end
 else doc->>'$.scroll.slot' end,doc->>'$.scroll.success_rate',coalesce(doc->>'$.scroll.destroy_rate',0)
 from items where json_type(doc,'$.scroll')='object' order by code;
create table effects as select code,case j.key when 'incWAT' then 'Weapon attack' when 'incMAD' then 'Magic attack' when 'incPDD' then 'Weapon defense'
 when 'incMDD' then 'Magic defense' when 'incMHP' then 'Max HP' when 'incMMP' then 'Max MP' when 'incACC' then 'Accuracy' when 'incEVA' then 'Avoidability'
 when 'incCRT' then 'Crit rate' when 'incCRD' then 'Crit damage' else substr(j.key,4) end stat,j.value amount
 from items,json_each(doc,'$.scroll.stats') j where j.key like 'inc%';
create index effects_id on effects(code);
create table foes(n integer primary key,code int unique,lv int,hp int,eva int,def int,mdef int,invincible int);
insert into foes(code,lv,hp,eva,def,mdef,invincible)
 select value->>'id',value->>'level',value->>'hp',value->>'$.stats.eva',value->>'$.stats.PDDamage',value->>'$.stats.MDDamage',value->>'invincible'
 from json_each(cast(readfile('monsters.json') as text)) order by value->>'id';
create table affinity as select m.value->>'id' code,e.key element,e.value response from json_each(cast(readfile('monsters.json') as text)) m,json_each(m.value,'$.elements') e;
create unique index element_id on affinity(code,element);

-- Primary attacks plus relevant passive and party effects. Two skills
-- supply potency only in their English per-rank descriptions.
create table techniques as
with raw as (
 select s.value->>'id' code,s.value->>'name' title,j.value->>'level' tier,j.value v,
 json_extract(s.value,'$.level_descriptions['||j.key||']') descr
 from json_each(cast(readfile('skills.json') as text)) s,json_each(s.value,'$.levels') j
 where s.value->>'id' in (1001001,1001002,1101005,1201005,1301005,
 2001002,2001003,2101003,2101004,2201003,2201004,2301004,
 3001001,3001002,3001003,3101004,3201004,4001000,4001002,4001003,4101002,4201002,4201003,
 1000002,3000000,4100001,1100001,1101004,2101000,2201000)
)
select code,title,tier,case code when 3101004 then cast(substr(descr,instr(descr,'damage ')+7) as int)
 when 2101004 then cast(substr(descr,instr(descr,'Basic Attack ')+13) as int)
 else coalesce(v->>'mad',v->>'damage') end potency,
 case code when 2101004 then cast(substr(descr,instr(descr,'Mastery level ')+14) as int) else v->>'mastery' end training,
 case when code in (3001002,4001003) then 2 else coalesce(v->>'attackCount',1) end strikes,
 case code when 2101003 then 'Fire' when 2101004 then 'Poison' when 2201003 then 'Ice' when 2201004 then 'Lightning' when 2301004 then 'Holy' else 'Neutral' end attr,
 coalesce(v->>'mpCon',0) mp,coalesce(v->>'hpCon',0) hp_cost,coalesce(v->>'cooltime',0)*1000 cooldown,
 case code when 2101004 then cast(substr(descr,instr(descr,'deals ')+6) as int) else v->>'dot' end damage_time,
 case code when 2101004 then cast(substr(descr,instr(descr,'over ')+5) as int) else v->>'dotTime' end seconds,
 case code when 2101004 then cast(substr(descr,instr(descr,'% success')-2,2) as int) else v->>'prop' end proc,
 v->>'crtX' cr,v->>'crdX' cd,v->>'accX' precision,v->>'indiePad' pad,v->>'indieMad' mad
from raw order by code,tier;
create unique index technique_id on techniques(code,tier);

create table threats as
select value->>'id' code,value->>'is_boss' boss,value->>'$.stats.PADamage' physical,value->>'$.stats.MADamage' magical
from json_each(cast(readfile('monsters.json') as text)) order by code;
create unique index threat_id on threats(code);

-- Recovery effects. NPC sell values cannot substitute for purchase prices.
create table remedies as
select code,title,coalesce(doc->>'$.spec.hp',0) hp_gain,coalesce(doc->>'$.spec.mp',0) mp_gain,
 coalesce(doc->>'$.spec.hpR',0) hp_pct,coalesce(doc->>'$.spec.mpR',0) mp_pct,
 coalesce(doc->>'$.stats.useCooldown',0) cooldown
from items where doc->>'$.spec.morph' is null and max(hp_gain,mp_gain,hp_pct,mp_pct)>0 order by code;
create unique index remedy_key on remedies(code);
create table wards as
select s.value->>'id' code,s.value->>'name' title,j.value->>'level' tier,j.value->>'mpCon' cost,
 coalesce(j.value->>'indiePdd',0) wd,coalesce(j.value->>'indieMdd',0) md,
 coalesce(j.value->>'indiePddR',0) wd_pct,coalesce(j.value->>'x',0) x,coalesce(j.value->>'y',0) y
from json_each(cast(readfile('skills.json') as text)) s,json_each(s.value,'$.levels') j
where s.value->>'id' in (1001000,1301004,2001000,2001001,2301002,2301003) order by code,tier;
create unique index ward_key on wards(code,tier);

-- Retain declared chain order separately from actual state prerequisites.
create table chapters as select c.value->>'name' title,q.key+1 position,q.value quest
 from json_each(cast(readfile('quest_chains.json') as text)) c,json_each(c.value,'$.quest_ids') q order by title,position;
create unique index chapter_key on chapters(title,position);
create table contacts as select value->>'id' quest,value->>'npc_id' npc from json_each(cast(readfile('quests.json') as text)) order by quest;
create unique index contact_key on contacts(quest);
create table patterns as select value->>'id' recipe,value->>'output_item_id' product,value->>'output_count' units,
 value->>'discipline' trade,value->>'req_skill_level' tier,coalesce(value->>'meso_cost',0) fee
 from json_each(cast(readfile('recipes.json') as text)) order by recipe;
create unique index pattern_key on patterns(recipe);
create table inputs as select a.value->>'id' recipe,b.value->>'item_id' material,sum(b.value->>'count') qty
 from json_each(cast(readfile('recipes.json') as text)) a,json_each(a.value,'$.ingredients') b
 group by recipe,material order by recipe,material;
create unique index input_key on inputs(recipe,material);
