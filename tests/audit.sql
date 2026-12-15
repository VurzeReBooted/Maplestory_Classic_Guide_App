.read setup.sql
.mode tabs
.import data/community.tsv reports
.import data/enemy-drop-links.tsv sources
create temp table checks(test text primary key, errors integer not null check(errors=0));
create temp table kinds(file text,section text);
insert into kinds values ('items','Items'),('monsters','Bestiary'),('maps','Maps'),
 ('npcs','NPCs'),('quests','Quests'),('skills','Skills'),('recipes','Crafting'),('quest_chains','Quest chains');
create temp table ref as
 select section, value doc, value->>'id' code, value->>'name' title
 from kinds,json_each(cast(readfile('api/'||file||'.json') as text));
create index ref_key on ref(section,code);
update ref set title='Unnamed client record' where section='Bestiary' and title='';
update ref as a set title=(select title from ref where section='Items' and code=a.doc->>'output_item_id')
 ||' × '||(doc->>'output_count') where section='Crafting';
-- Chains only have names in the source. Check membership and order separately.
update ref as a set code=(select code from index_cards where section=a.section and title=a.title)
 where section='Quest chains';
create unique index ref_unique on ref(section,code);
select 'Snapshot',r.section,count(*),count(a.art) from ref r left join atlas.records a using(section,code)
 group by r.section order by r.section;
insert into checks select 'integrity',count(*) from pragma_integrity_check(NULL,'atlas') where integrity_check<>'ok';
insert into checks select 'IDs and titles',count(*) from ref r left join index_cards a using(section,code)
 where a.id is null or a.title is not r.title;
insert into checks select 'extra IDs',count(*) from index_cards a join kinds using(section)
 left join ref r using(section,code) where r.code is null;
insert into checks select 'chains',count(*) from ref r join atlas.records a using(section,code)
 where r.section='Quest chains' and substr(a.body,instr(a.body,char(10))+1) is not
 (select group_concat(trim(q.title)||' #'||j.value,' · ') from json_each(r.doc,'$.quest_ids') j
 join ref q on q.section='Quests' and q.code=j.value);
create temp table expected as
 select 'Exit' kind,code src,j.value dst,1 qty from ref,json_each(doc,'$.exits') j where section='Maps'
 union all select 'NPC',code,j.value->>'npc_id',1 from ref,json_each(doc,'$.npcs') j where section='Maps'
 union all select 'Monster',j.value->>'map_id',code,1 from ref,json_each(doc,'$.spawns') j where section='Bestiary'
 union all select 'Makes',code,doc->>'output_item_id',1 from ref where section='Crafting'
 union all select 'Ingredient',code,j.value->>'item_id',j.value->>'count' from ref,json_each(doc,'$.ingredients') j where section='Crafting'
 union all select 'Gate',code,j.value->>'id',j.value->>'state' from ref,json_each(doc,'$.requirements') j
 where section='Quests' and j.value->>'type'='quest';
create temp table actual as
 select kind,a.code src,b.code dst,1 qty from links join index_cards a on a.id=src join index_cards b on b.id=dst
 where (a.section='Maps' and kind in ('Monster','NPC','Exit')) or kind='Makes'
 union all select 'Ingredient',a.code,b.code,qty from materials join index_cards a on a.id=recipe join index_cards b on b.id=item
 union all select 'Gate',code,prereq,required from atlas.gates;
select 'Relationships',kind,count(*) from actual group by kind order by kind;
insert into checks select 'missing relationships',count(*) from (select * from expected except select * from actual);
insert into checks select 'unexpected relationships',count(*) from (select * from actual except select * from expected);
insert into checks select 'duplicates',count(*) from (select * from actual group by kind,src,dst,qty having count(*)>1);
select 'Unlisted prerequisite',code,prereq from atlas.gates where prereq not in (select code from atlas.quest);
insert into checks select 'new unresolved gate',count(*) from atlas.gates where prereq not in (select code from atlas.quest)
 and (code<>506018 or prereq<>80117);
insert into checks select 'skill requirements',count(*) from atlas.needs n left join atlas.skills s on s.code=n.prereq
 where s.code is null or n.rank not between 1 and s.cap or n.code not in (select code from atlas.skills);

-- A community observation is evidence of a pairing, never a rate.
insert into checks select 'source identities',count(*) from reports p
 left join sources s on s.id=p.enemy_id and s.status='community_reports'
 left join ref r on r.section='Bestiary' and r.code=cast(p.enemy_id as int)
 where s.id is null or cast(p.level as int) is not (doc->>'level')
 or cast(p.hp as int) is not (doc->>'hp') or cast(p.exp as int) is not (doc->>'exp');
create temp view singles as select cast(enemy_id as int) mob,cast(candidate_item_ids as int) item from reports
 where candidate_item_ids<>'' and candidate_item_ids not glob '*[^0-9]*';
create temp view drops as select b.code mob,a.code item from links join index_cards a on a.id=src
 join index_cards b on b.id=dst where kind='Reported source';
insert into checks select 'community coverage',count(*) from (select * from singles except select * from drops);
insert into checks select 'report totals',case when (select count(*) from reports)=641
 and (select count(distinct enemy_id) from reports)=92 and (select count(*) from singles)=565
 and (select count(*) from reports where candidate_item_ids like '%,%')=68
 and (select count(*) from reports where candidate_item_ids like 'name:%')=8 then 0 else 1 end;
select 'Community pairs / all reported pairs',(select count(*) from singles),count(*) from drops;
select 'Cards with no outgoing navigation',section,count(*) from index_cards
 where id not in (select src from connections) group by section order by section;

-- Check the candidate join against the independent spawn table in monsters.json.
create temp view matched as select distinct m.code map_id,h.code mob from hunting h
 join index_cards m on m.section='Maps' and trim(m.title)=trim(h.title)
 join links l on l.src=m.id and l.kind='Monster'
 join index_cards b on b.id=l.dst and b.code=h.code and b.section='Bestiary';
create temp view spawns as select src map_id,dst mob from expected where kind='Monster';
insert into checks select 'missing spawn',count(*) from (select * from spawns except select * from matched);
insert into checks select 'extra spawn',count(*) from (select * from matched except select * from spawns);
create temp view by_name as select distinct m.code map_id,h.code mob from hunting h
 join index_cards m on m.section='Maps' and m.title=h.title;
select 'Unsafe title match misses',* from (select * from spawns except select * from by_name);
select 'Unsafe title match adds',* from (select * from by_name except select * from spawns);
select 'Validated map and monster pairs',count(*) from matched;

insert into checks select 'quest planner',count(*) from ref r left join atlas.quest q using(code)
 where r.section='Quests' and (q.code is null or q.lv is not coalesce(doc->>'level_min',0)
 or q.region is not coalesce(doc->>'region','') or q.xp is not coalesce(
 (select sum(value->>'value') from json_each(doc,'$.rewards') where value->>'type'='exp'),0));
insert into checks select 'skill planner',count(*) from ref r left join atlas.skills s using(code)
 where r.section='Skills' and r.code<92000000 and
 (s.job is not (doc->>'job_id') or s.cap is not (doc->>'max_level') or s.name is not r.title);
insert into checks select 'enemy stats',count(*) from ref r join atlas.records a using(section,code)
 where r.section='Bestiary' and (instr(a.body,'Level   '||(doc->>'level')||char(10))=0
 or instr(a.body,'HP   '||(doc->>'hp')||char(10))=0
 or instr(a.body,'Base EXP   '||(doc->>'exp')||char(10))=0);
insert into checks select 'gear requirements',count(*) from atlas.gear g left join ref r
 on r.code=g.code and r.section='Items' where r.code is null or
 g.lv is not coalesce(doc->>'$.stats.reqLevel',0) or g.str is not coalesce(doc->>'$.stats.reqSTR',0)
 or g.dex is not coalesce(doc->>'$.stats.reqDEX',0) or g.intel is not coalesce(doc->>'$.stats.reqINT',0)
 or g.luk is not coalesce(doc->>'$.stats.reqLUK',0);
attach 'expected.db' as rebuilt;
attach 'data/extra.db' as extra;
insert into checks select 'catalog missing',count(*) from (select * from rebuilt.catalog except select * from extra.catalog);
insert into checks select 'catalog extra',count(*) from (select * from extra.catalog except select * from rebuilt.catalog);
insert into checks select 'map positions missing',count(*) from (select rowid,* from rebuilt.points except select rowid,* from extra.points);
insert into checks select 'map positions extra',count(*) from (select rowid,* from extra.points except select rowid,* from rebuilt.points);
insert into checks select 'map links',count(*) from (select distinct h.id,m.id from matched p join index_cards m on m.code=p.map_id and m.section='Maps' join hunting h on trim(h.title)=trim(m.title) and h.code=p.mob except select src,dst from links where kind='Map');
insert into checks select 'districts missing',count(*) from (select * from rebuilt.districts except select * from extra.districts);
insert into checks select 'districts extra',count(*) from (select * from extra.districts except select * from rebuilt.districts);
insert into checks select 'spawn coverage',count(*) from (select * from spawns except select map,dest from extra.points where kind='Monster');
insert into checks select 'extra spawn positions',count(*) from (select map,dest from extra.points where kind='Monster' except select * from spawns);
insert into checks select 'marker capacity',count(*) from (select map from extra.points group by map having count(*)>128);
attach 'expected-sim.db' as reference_sim; attach 'data/sim.db' as sim;
insert into checks select 'kit missing',count(*) from (select * from reference_sim.kit except select * from sim.kit);
insert into checks select 'kit extra',count(*) from (select * from sim.kit except select * from reference_sim.kit);
insert into checks select 'scrolls missing',count(*) from (select * from reference_sim.scrolls except select * from sim.scrolls);
insert into checks select 'scrolls extra',count(*) from (select * from sim.scrolls except select * from reference_sim.scrolls);
insert into checks select 'effects missing',count(*) from (select * from reference_sim.effects except select * from sim.effects);
insert into checks select 'effects extra',count(*) from (select * from sim.effects except select * from reference_sim.effects);
insert into checks select 'foes missing',count(*) from (select * from reference_sim.foes except select * from sim.foes);
insert into checks select 'foes extra',count(*) from (select * from sim.foes except select * from reference_sim.foes);
insert into checks select 'affinity missing',count(*) from (select * from reference_sim.affinity except select * from sim.affinity);
insert into checks select 'affinity extra',count(*) from (select * from sim.affinity except select * from reference_sim.affinity);
insert into checks select 'techniques missing',count(*) from (select * from reference_sim.techniques except select * from sim.techniques);
insert into checks select 'techniques extra',count(*) from (select * from sim.techniques except select * from reference_sim.techniques);
insert into checks select 'rank coverage',abs(count(*)-555) from sim.techniques where potency>0;
insert into checks select 'threats missing',count(*) from (select * from reference_sim.threats except select * from sim.threats);
insert into checks select 'threats extra',count(*) from (select * from sim.threats except select * from reference_sim.threats);
insert into checks select 'boss coverage',abs(count(*)-19) from sim.threats where boss;
insert into checks select 'remedies missing',count(*) from (select * from reference_sim.remedies except select * from sim.remedies);
insert into checks select 'remedies extra',count(*) from (select * from sim.remedies except select * from reference_sim.remedies);
insert into checks select 'wards missing',count(*) from (select * from reference_sim.wards except select * from sim.wards);
insert into checks select 'wards extra',count(*) from (select * from sim.wards except select * from reference_sim.wards);
insert into checks select 'ward ranks',abs(count(*)-125) from sim.wards;
insert into checks select 'recovery item coverage',abs(count(*)-59) from sim.remedies;
insert into checks select 'chapters missing',count(*) from (select * from reference_sim.chapters except select * from sim.chapters);
insert into checks select 'chapters extra',count(*) from (select * from sim.chapters except select * from reference_sim.chapters);
insert into checks select 'chapters coverage',abs(count(*)-267) from sim.chapters;
insert into checks select 'contacts missing',count(*) from (select * from reference_sim.contacts except select * from sim.contacts);
insert into checks select 'contacts extra',count(*) from (select * from sim.contacts except select * from reference_sim.contacts);
insert into checks select 'contacts coverage',abs(count(*)-433) from sim.contacts;
insert into checks select 'patterns missing',count(*) from (select * from reference_sim.patterns except select * from sim.patterns);
insert into checks select 'patterns extra',count(*) from (select * from sim.patterns except select * from reference_sim.patterns);
insert into checks select 'patterns coverage',abs(count(*)-380) from sim.patterns;
insert into checks select 'inputs missing',count(*) from (select * from reference_sim.inputs except select * from sim.inputs);
insert into checks select 'inputs extra',count(*) from (select * from sim.inputs except select * from reference_sim.inputs);
insert into checks select 'inputs coverage',abs(count(*)-1101) from sim.inputs;
select 'Passed checks',count(*) from checks;
