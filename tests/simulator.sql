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
