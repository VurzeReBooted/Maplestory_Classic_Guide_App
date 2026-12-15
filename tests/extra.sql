-- From the pinned OSMS API directory. Omit descriptions, URLs and artwork.
create table catalog(id integer primary key,kind text,code int,title text,detail text,unique(kind,code));
insert into catalog(kind,code,title,detail)
 select case value->>'type' when 'hair' then 'Hair' else 'Faces' end,value->>'id',value->>'name',coalesce(value->>'gender','Any')
 from json_each(cast(readfile('beauty.json') as text));
insert into catalog(kind,code,title,detail)
 select 'Shop / '||(value->>'category'),value->>'item_id',value->>'name',
 coalesce((value->>'price')||' NX','Price unlisted')||' · ×'||coalesce(value->>'count',1)||
 case when value->>'period_days'>0 then ' · '||(value->>'period_days')||' days' else '' end
 from json_each(cast(readfile('cash_shop.json') as text));
create table points(map int,kind text,label text,x int,y int,dest int);
insert into points select m.value->>'id','Portal',p.value->>'name',p.value->>'x',p.value->>'y',p.value->>'dest_map_id'
 from json_each(cast(readfile('maps.json') as text)) m,json_each(m.value,'$.portals') p;
insert into points select m.value->>'id','NPC','',p.value->>'x',p.value->>'y',p.value->>'npc_id'
 from json_each(cast(readfile('maps.json') as text)) m,json_each(m.value,'$.npcs') p;
create index places on points(map);
insert into points select m.value->>'id','Monster','',p.value->>'x',p.value->>'y',p.value->>'mob_id'
 from json_each(cast(readfile('maps.json') as text)) m,json_each(m.value,'$.mobs') p;
create table districts(code integer primary key,region text,street text,town int);
insert into districts select value->>'id',value->>'region',value->>'street_name',coalesce(value->>'is_town',0)
 from json_each(cast(readfile('maps.json') as text));
