(() => {
'use strict';
const db = /*DATA*/null;
const stats = ['STR','DEX','INT','LUK'];
const builds = {
  0:['Island','Mainland'],100:['STR','Accuracy'],110:['Sword','Axe'],120:['Blunt Weapon','Sword'],
  130:['Spear','Polearm'],200:['Standard LUK','Low LUK'],210:['Fire Arrow','Poison Breath'],
  220:['Cold Beam','Thunder Bolt'],230:['Support','Holy Arrow'],300:['Standard STR','Low STR'],
  310:['Arrow Bomb','Single target'],320:['Iron Arrow','Single target'],400:['Claw','STR dagger','DEX dagger'],
  410:['Standard DEX','Low DEX'],420:['STR dagger','DEX dagger','Sindit']
};
const family = job => Math.floor(job/100)*100;
const jobById = id => db.jobs.find(x=>x.job===Number(id));
const entries = obj => Object.entries(obj||{});
const num = (v,max=1e12) => Math.min(max,Math.max(0,Math.floor(Number(v)||0)));
const text = v => String(v ?? '').slice(0,50);
const fmt = v => v.toLocaleString('en-US',{maximumFractionDigits:1});
const baseStat = j => ['STR','STR','INT','DEX','LUK'][family(j)/100];
const skillsOf = j => entries(db.skills).filter(([,s])=>s.job===j);
const fresh = name => ({name,job:0,level:1,goal:10,build:'Island',region:'',special:false,
  STR:4,DEX:4,INT:4,LUK:4,ap:0,apRate:5,primary:'STR',left:0,right:0,tier:0,
  budgets:{},priority:{},ranks:{},targets:{},states:{},remaining:0,gain:0,minutes:10,questXP:0,mob:2,
  perKill:0,cost:0,runName:'',runs:[]});
const tiers = j => [...new Set([j,family(j),0])];
function validate(raw){
  if(!raw || typeof raw.name!=='string'||!jobById(raw.job)||!raw.states) throw Error('Unknown character format');
  const p=fresh(text(raw.name));
  for(const k of [...stats,'job','level','goal','ap','apRate','left','right','tier','remaining','gain','questXP','mob','perKill','cost']) p[k]=num(raw[k]);
  p.level=Math.max(1,Math.min(200,p.level)); p.goal=Math.min(200,Math.max(1,p.goal));
  p.minutes=Math.max(0,Math.min(1e6,Number(raw.minutes)||0));
  p.apRate=num(p.apRate,99);p.ap=num(p.ap,9999);
  p.primary=stats.includes(raw.primary)?raw.primary:baseStat(p.job);
  p.build=builds[p.job].includes(raw.build)?raw.build:builds[p.job][0];
  p.special=!!raw.special;p.region=text(raw.region);p.runName=text(raw.runName);
  if(!tiers(p.job).includes(p.tier))p.tier=p.job;
  if(!db.mobs[p.mob])p.mob=2;
  for(const side of ['left','right'])if(!db.gear[p[side]])p[side]=0;
  for(const j of db.jobs){
    p.budgets[j.job]=num(raw.budgets?.[j.job],999);
    const order=raw.priority?.[j.job];
    if(Array.isArray(order))p.priority[j.job]=[...new Set(order.filter(id=>Number.isInteger(id)&&db.skills[id]?.job===j.job))];
  }
  for(const [id,s] of entries(db.skills))for(const key of ['ranks','targets']){
    const n=num(raw[key]?.[id],s.max);if(n)p[key][id]=n;
  }
  for(const id of Object.keys(db.quests))if([1,2].includes(raw.states[id]))p.states[id]=raw.states[id];
  if(Array.isArray(raw.runs))p.runs=raw.runs.slice(0,12).map(x=>({name:text(x.name),rate:num(x.rate,1e18),cost:num(x.cost,1e18)}));
  return p;
}
function gearPlan(p,item){
  const gate={};for(const [,k,n] of (item?.req||'').matchAll(/(STR|DEX|INT|LUK|Lv) (\d+)/g))gate[k]=+n;
  const restrictions=(item?.req||'').match(/Warrior|Magician|Thief|Bowman|Beginner/g)||[];
  const eligible=!restrictions.length||restrictions.includes(jobById(family(p.job)).name);
  const budget=p.ap+Math.max(0,p.goal-p.level)*p.apRate;
  const added={},missing={};let left=budget;
  for(const k of [...stats.filter(k=>k!==p.primary),p.primary]){
    const need=Math.max(0,(gate[k]||0)-p[k]);
    added[k]=Math.min(left,need);left-=added[k];missing[k]=need-added[k];
  }
  added[p.primary]+=left;
  return {budget,eligible,level:gate.Lv||0,added,missing};
}
function priorities(p){
  const tier=p.tier,alt=p.build===builds[tier][1];
  return {
    0:[1000,1001,1002],
    100:alt?[1000002,1001001,1001002]:[1001002,1001001,1000002],
    110:alt?[1101003,1100001,1101004,1101001]:[1101002,1100000,1101004,1101000],
    120:alt?[1201002,1200000,1201004,1201000]:[1201003,1200001,1201004,1201001],
    130:alt?[1301003,1300001,1301005,1301001]:[1301002,1300000,1301005,1301000],
    200:[2001003,2000001,2001000],
    210:[alt?2101004:2101003,2101001,2101000],
    220:[alt?2201004:2201003,2201001,2201000],
    230:alt?[2301004,2301001,2301000]:[2301001,2301003,2301000],
    300:alt?[3001001,3000000,3000001]:[3001002,3000000,3000001],
    310:[alt?3101000:3101004,3100000,3101001,3101003],
    320:[alt?3201000:3201004,3200000,3201001,3201003],
    400:p.build.includes('dagger')?[4001002,4000000,4001001]:[4001003,4000001,4000000],
    410:[4100001,4100000,4101000,4101001],
    420:[4201003,4200000,4201000,4201001]
  }[tier];
}
function ordered(p){
  const order=p.priority[p.tier]||[];
  return skillsOf(p.tier).sort(([a],[b])=>((order.indexOf(+a)+1)||100)-((order.indexOf(+b)+1)||100));
}
function spPlan(p){
  const rank={...p.ranks},steps=[],tier=p.tier;
  let needed=0;
  const budget=p.budgets[tier]||0;
  function raise(id,target){
    const s=db.skills[id];
    if(!s||s.job!==tier||target<=0)return;
    for(const [req,n] of s.needs)raise(req,n);
    const from=rank[id]||0,to=Math.min(target,s.max);
    if(to<=from)return;
    const now=Math.max(0,Math.min(to-from,budget-needed));
    steps.push({id:+id,from,to,now});needed+=to-from;rank[id]=to;
  }
  for(const [id] of ordered(p))raise(id,p.targets[id]||p.ranks[id]||0);
  return {steps,needed,budget};
}
function quests(p,mode,find){
  const list=[],familyName=jobById(family(p.job)).name;
  for(const [id,q] of entries(db.quests)){
    const state=p.states[id]||0;
    if(find&&!(id+' '+q.name+' '+q.npc).toLowerCase().includes(find.toLowerCase()))continue;
    if(['Warrior','Magician','Thief','Bowman'].includes(q.area)&&q.area!==familyName)continue;
    if(mode==='ready'&&!p.special&&['Event','Crafting','Citizenship'].includes(q.area))continue;
    if(mode==='ready'&&p.build==='Island'&&q.area!=='Maple Island')continue;
    const locks=[];
    if(q.level>p.level)locks.push('Reach level '+q.level);
    for(const [key,status] of q.needs)if(p.states[key]!==status)
      locks.push((status===1?'Have active: ':'Finish: ')+(db.quests[key]?.name||'unlisted quest')+' #'+key);
    if(mode==='done'?state!==2:mode==='active'?state!==1:state===2||((mode==='blocked')!==!!locks.length))continue;
    const score=(state===1?10000:0)+(p.region===q.area?5000:0)+(q.area===familyName&&p.level>=30&&p.job===family(p.job)?8000:0)
      -(Math.abs(p.level-(q.level||1))*10)+(q.xp?2:0);
    list.push({q,id,state,locks,score});
  }
  return list.sort((a,b)=>b.score-a.score||b.q.xp-a.q.xp||+a.id-+b.id);
}
function chain(p,goal){
  const steps=[],seen=new Set();
  function visit(id,required){
    const key=Number(id);
    if(seen.has(key)||p.states[key]===required)return;
    seen.add(key);
    const q=db.quests[key];
    if(!q){steps.push('Unlisted prerequisite #'+key+' · verify in game');return;}
    if(required===1&&p.states[key]===2){
      steps.push('Needs '+q.name+' active, but marked completed. Check repeat availability.');return;
    }
    for(const [prior,status] of q.needs)visit(prior,status);
    const gate=q.level?'Lv '+q.level:'Level unlisted';
    steps.push((required===1?'Keep active: ':'Finish: ')+q.name+' #'+key+' · '+gate+' · '+[q.area,q.npc].filter(Boolean).join(' · '));
  }
  visit(goal,2);return steps;
}
function estimate(p){
  const xp=Math.max(0,p.remaining-p.questXP),per=p.perKill||db.mobs[p.mob].xp;
  const rate=p.minutes>0?p.gain*60/p.minutes:0;
  return {xp,rate,kills:Math.ceil(xp/per),minutes:xp===0?0:rate?Math.ceil(xp*60/rate):null,cost:p.minutes>0?p.cost*60/p.minutes:0};
}
if(typeof document==='undefined'){
  module.exports={db,fresh,validate,gearPlan,spPlan,quests,estimate,builds,priorities,chain};return;
}
const $=id=>document.getElementById(id);
function node(tag,value,cls){
  const e=document.createElement(tag);if(value!=null)e.textContent=value;if(cls)e.className=cls;return e;
}
function options(el,rows,value){
  el.replaceChildren();
  for(const [id,title] of rows){const o=node('option',title);o.value=String(id);el.append(o);}
  el.value=String(value);
}
function button(label,action){const b=node('button',label);b.onclick=action;return b;}
function inputField(label,id,type='number'){
  const l=node('label',label),e=node('input');e.type=type;e.id=id;if(type==='number')e.min='0';l.append(e);return l;
}
const STORE='maple-field-atlas.characters.v1';
let all=[fresh('Adventurer 1')],index=0,storageOK=true,limit=8;
try{
  const saved=JSON.parse(localStorage.getItem(STORE)||'null');
  if(saved){const src=saved.all.map(validate);if(!src.length)throw Error();all=src;index=num(saved.index,all.length-1);}
}catch{storageOK=false;}
let p=all[index];
function save(){
  try{
    if(!storageOK)throw Error();
    localStorage.setItem(STORE,JSON.stringify({all,index}));
    $('saveState').textContent='Saved on this device · '+Object.values(p.states).filter(x=>x===2).length+' quests completed';
  }catch{$('saveState').textContent='Session only. Storage unavailable or full. Copy a backup before closing.';}
}
const checks=[...document.querySelectorAll('.stop[data-quest] input[type=checkbox]')];
function sync(){
  for(const c of checks)c.checked=p.states[c.closest('.stop').dataset.quest]===2;
}
// Reuse only exact-ID art already bundled in this document.
function picture(container,source,description){
  const original=$(source)?.querySelector('img[data-snapshot]');
  if(!original)return;
  const img=original.cloneNode(false);
  img.removeAttribute('data-snapshot');img.className='record-art';
  img.alt=description;container.replaceChildren(img);
}
for(const mark of document.querySelectorAll('.record-symbol[data-art-source]')){
  const source=mark.dataset.artSource;
  if(source)picture(mark,source,source.startsWith('catalog-')?'Crafted item':'Quest contact');
}
function trailText(id,value){
  const b=$('trail-'+id);b.querySelector('strong').textContent=value;b.title=value;
}
function updateTrail(){
  const next=quests(p,'ready','')[0];
  trailText('resume',jobById(p.job).name+' · Lv '+p.level);
  trailText('next',next?.q.name||'Review upcoming quests');
  trailText('training',p.runs.length?fmt(p.runs[0].rate)+' EXP/h · '+p.runs[0].name:'Time your first run');
  $('trail-next').onclick=()=>showRoute(next?'ready':'blocked');
}
function showRoute(mode){
  $('qfind').value='';$('qmode').value=mode;limit=8;renderQ();
  jump('vplan');tab('routePanel');$('routePanel').scrollIntoView();
}
$('trail-resume').onclick=()=>jump(jobById(p.job).key);
$('trail-training').onclick=()=>{jump('vplan');tab('xpPanel');$('xpPanel').scrollIntoView();};
function hint(box,title,detail){
  const panel=node('div',null,'guide-hint');
  panel.append(node('strong',title),node('p',detail));box.append(panel);
  return panel;
}
function setQuest(id,status){
  if(status)p.states[id]=status;else delete p.states[id];
  sync();renderQ();save();
}
for(const c of checks)c.onchange=()=>setQuest(c.closest('.stop').dataset.quest,c.checked?2:0);
function tab(id){
  for(const el of document.querySelectorAll('.planner .toolbox'))el.hidden=el.id!==id;
  for(const b of document.querySelectorAll('.planner [data-tab]'))b.setAttribute('aria-pressed',String(b.dataset.tab===id));
}
for(const b of document.querySelectorAll('.planner [data-tab]'))b.onclick=()=>tab(b.dataset.tab);
function jump(id){$(id).checked=true;$('atlas-reference').scrollIntoView();}
$('openGuide').onclick=()=>jump(jobById(p.job).key);
function renderQ(){
  updateTrail();
  const list=quests(p,$('qmode').value,$('qfind').value.trim());
  $('qinfo').textContent=list.length+' matches · Active quests, advancement, preferred region and nearby levels come first. Confirm items, skills, timing and other gates in the quest details.';
  $('qrows').replaceChildren();$('moreQ').hidden=list.length<=limit;
  if(!list.length){
    const term=$('qfind').value.trim(),mode=$('qmode').value;
    const message={
      ready:['No suggestions for this build right now','Check the next level or quest prerequisite.'],
      active:['No quests in progress','Choose Start on a suggested quest to track it here.'],
      done:['No completed quests here','Check off a quest in your journal or choose Complete on your route.'],
      blocked:['No upcoming quests found','Check the ready list or browse the full journal.']
    };
    const panel=hint($('qrows'),...(term?['No matching quests','Try a shorter name, NPC or numeric ID.']:message[mode]));
    panel.append(button(term?'Clear search':mode==='ready'?'See upcoming quests':'See suggestions',()=>showRoute(term?mode:mode==='ready'?'blocked':'ready')),
                 button('Open quest journal',()=>jump('vjournal')));
    return;
  }
  const journal=$('view-journal');
  for(const {q,id,state,locks} of list.slice(0,limit)){
    const row=node('div',null,'row');
    row.append(node('strong',q.name+' #'+id),node('p',[q.area,q.npc,q.level?'Lv '+q.level:'Level unlisted',q.xp?fmt(q.xp)+' EXP':''].filter(Boolean).join(' · ')));
    if(locks.length)row.append(node('p',locks.join(' · '),'result warn'));
    row.append(button('Quest details',()=>{
      const target=journal.querySelector('[data-quest="'+id+'"]');
      if(!target)return;
      $('vjournal').checked=true;target.closest('.journal-band').open=true;target.open=true;target.scrollIntoView();
    }));
    if(state!==2)row.append(button(state===1?'Unstart':'Start',()=>setQuest(id,state===1?0:1)));
    row.append(button(state===2?'Undo completion':'Complete',()=>setQuest(id,state===2?0:2)));
    if(state!==2&&q.xp)row.append(button('Use '+fmt(q.xp)+' EXP',()=>{
      p.questXP=q.xp;$('questXP').value=p.questXP;renderXP();save();tab('xpPanel');
    }));
    if(state!==2&&q.needs.length){
      const steps=chain(p,id),details=node('details'),ol=node('ol');
      details.append(node('summary','Quest order · '+steps.length+' steps'));
      for(const label of steps)ol.append(node('li',label));
      details.append(ol);row.append(details);
    }
    $('qrows').append(row);
  }
}
$('moreQ').onclick=()=>{limit+=10;renderQ();};
for(const id of ['qfind','qmode'])$(id).oninput=()=>{limit=8;renderQ();};
for(const k of stats)$('stats').append(inputField(k,k));
for(const side of ['left','right']){
  const col=node('div'),l=node('label',side==='left'?'Current item':'Target item'),select=node('select');
  select.id=side;l.append(select);
  const filter=inputField('Filter by name, type or ID',side+'Query','search');
  filter.lastChild.placeholder=side==='left'?'Current gear, e.g. Cass':'Upgrade, e.g. Reef Claw';
  const preview=node('div',null,'gear-preview');preview.id=side+'Preview';
  const status=node('small');status.id=side+'Status';status.setAttribute('role','status');
  col.append(filter,l,status,preview);$('equipment').append(col);
  $(side+'Query').oninput=()=>gearOptions(side);
  select.onchange=()=>{p[side]=+select.value;renderGear();save();};
}
function gearOptions(side){
  const term=$(side+'Query').value.trim().toLowerCase();
  const matches=entries(db.gear).filter(([id,g])=>(g.name+' '+g.kind+' '+id).toLowerCase().includes(term));
  const rows=matches.slice();
  const kept=p[side]&&!rows.some(([id])=>+id===p[side]);
  $(side+'Status').textContent=(matches.length?fmt(matches.length)+' items found':'No matches. Clear the filter to see all gear.')+(kept?' Current selection kept.':'');
  if(p[side]&&!rows.some(([id])=>+id===p[side]))rows.unshift([p[side],db.gear[p[side]]]);
  options($(side),[[0,matches.length?'Choose gear · '+matches.length:'No matches'],...rows.map(([id,g])=>[id,g.name+' #'+id])],p[side]);
}
function renderGear(){
  const a=db.gear[p.left],b=db.gear[p.right],r=gearPlan(p,b);
  const msg=$('apResult');msg.replaceChildren();
  const warn=v=>msg.append(node('p',v,'result warn'));
  if(p.goal<p.level)warn('Plan to a level at or above your current level. Only unspent AP counted.');
  if(!r.eligible)warn('Target class restriction does not match this job. Choose another item before spending AP.');
  if(r.level>Math.max(p.level,p.goal))warn('Target requires level '+r.level+'.');
  if(!b)warn('Choose a target to reserve its required stats. All AP currently goes to your chosen stat.');
  if(b&&p.build==='STR dagger'&&b.kind.includes('Dagger')&&b.req.includes('DEX'))warn('This dagger requires DEX. Check your STR path before spending.');
  if(r.eligible){
    msg.append(node('p',fmt(r.budget)+' AP available · '+stats.map(k=>k+' +'+r.added[k]+' → '+(p[k]+r.added[k])).join(' · '),'result'));
    const shortage=stats.filter(k=>r.missing[k]).map(k=>r.missing[k]+' '+k);
    if(shortage.length)warn('Still needed: '+shortage.join(', '));
  }
  const box=$('compare');box.replaceChildren();
  for(const side of ['left','right']){
    const slot=$(side+'Preview'),gear=db.gear[p[side]];
    slot.replaceChildren();
    if(!gear){
      slot.append(node('strong',side==='left'?'Current slot open':'Choose an upgrade'),
                  node('small',side==='left'?'Select equipped gear to see stat changes.':'See required stats and plan your AP.'));
      continue;
    }
    const art=node('span');picture(art,'catalog-'+p[side],gear.name);
    slot.append(art,node('strong',gear.name),node('small',gear.kind+' · #'+p[side]));
  }
  if(!a&&!b){hint(box,'Compare equipment','Choose two items above to compare their base stats, requirements and bonuses.');return;}
  if(a&&b&&a.kind!==b.kind)warn('Different equipment types. Compare individual stats, not a direct upgrade.');
  const table=node('table');
  function row(values,tag='td'){const tr=node('tr');for(const v of values)tr.append(node(tag,v));table.append(tr);}
  row(['Base stats',a?.name||'Current',b?.name||'Target','Change'],'th');
  for(const [k,title] of [['kind','Type'],['req','Requires'],['flags','Notes']])if(a?.[k]||b?.[k])row([title,a?.[k]||'—',b?.[k]||'—',!a||!b?'Select both':a[k]===b[k]?'Same':'Different']);
  function values(g){const v={};for(const x of (g?.stats||'').split(' · ')){const m=x.match(/^(.+) (-?\d+)$/);if(m)v[m[1]]=+m[2];}return v;}
  const va=values(a),vb=values(b);
  for(const k of new Set([...Object.keys(va),...Object.keys(vb)])){
    const delta=(vb[k]||0)-(va[k]||0);
    row([k,va[k]??'—',vb[k]??'—',a&&b&&(k!=='Attack speed code'||k in va&&k in vb)?(delta>0?'+':'')+delta:'—']);
  }
  box.append(table,node('small','Dashes mean unlisted. Changes treat unlisted bonuses as zero.'));
}
function renderSP(){
  $('sp').value=p.budgets[p.tier]||0;$('skillRows').replaceChildren();
  for(const [id,s] of ordered(p)){
    const r=node('div',null,'skill row');r.append(node('strong',s.name+' · '+s.max));
    for(const [src,label] of [['ranks','Learned'],['targets','Goal']]){
      const l=inputField(label,src+id),e=l.lastChild;
      e.max=s.max;e.value=p[src][id]||0;e.setAttribute('aria-label',s.name+' '+label);
      e.oninput=()=>{p[src][id]=num(e.value,s.max);showSP();save();};e.onchange=()=>e.value=p[src][id];
      r.append(l);
    }
    $('skillRows').append(r);
  }
  showSP();
}
function showSP(){
  const {steps,budget,needed}=spPlan(p),box=$('spResult');box.replaceChildren();
  box.append(node('p',needed+' SP needed · '+(budget>=needed?(budget-needed)+' left over':(needed-budget)+' short'),'result'+(needed>budget?' warn':'')));
  if(!steps.length)box.append(node('p','Choose a goal above a learned rank, or suggest priorities for your build.'));
  for(const s of steps)box.append(node('p',db.skills[s.id].name+' · '+s.from+' → '+s.to+' · spend '+s.now+' now'+(s.now<s.to-s.from?' · defer '+(s.to-s.from-s.now):'')));
}
function clearGoals(){delete p.priority[p.tier];for(const [id] of skillsOf(p.tier))delete p.targets[id];}
$('clearGoals').onclick=()=>{clearGoals();renderSP();save();};
$('suggest').onclick=()=>{
  clearGoals();
  $('buildHint').textContent='';
  const order=priorities(p);
  p.priority[p.tier]=order;
  for(const id of order)p.targets[id]=db.skills[id].max;
  renderSP();save();
};
$('sp').oninput=()=>{p.budgets[p.tier]=num($('sp').value,999);showSP();save();};
$('tier').onchange=()=>{p.tier=+$('tier').value;renderSP();save();};
function renderXP(){
  const r=estimate(p),box=$('xpResult');box.replaceChildren();
  box.append(node('p',fmt(r.xp)+' EXP after quests · '+fmt(r.kills)+' kills at '+fmt(p.perKill||db.mobs[p.mob].xp)+' EXP each','result'));
  box.append(node('p',r.minutes===null?'Enter a positive timed sample for an ETA.':fmt(r.rate)+' EXP/hour · '+Math.floor(r.minutes/60)+'h '+(r.minutes%60)+'m remaining · '+fmt(r.cost)+' mesos/hour'));
  $('logRun').disabled=!r.rate;$('runs').replaceChildren();
  if(!p.runs.length)hint($('runs'),'No training runs yet','Enter EXP gained and minutes played, then save your run. Your last 12 runs stay with this character.');
  updateTrail();
  p.runs.forEach((v,i)=>{
    const row=node('div',null,'row');
    row.append(node('strong',v.name),node('span',fmt(v.rate)+' EXP/h · '+fmt(v.cost)+' mesos/h '),button('Forget run',()=>{p.runs.splice(i,1);renderXP();save();}));
    $('runs').append(row);
  });
}
$('logRun').onclick=()=>{
  const r=estimate(p);if(!r.rate)return;
  p.runs.unshift({name:p.runName||db.mobs[p.mob].name,rate:Math.round(r.rate),cost:Math.round(r.cost)});
  p.runs=p.runs.slice(0,12);renderXP();save();
};
const fields=['pname','level','goal','primary','ap','apRate',...stats,'region','special','remaining','gain','minutes','questXP','mob','perKill','cost','runName'];
function profiles(){$('active-name').textContent=(p.name||'Adventurer')+' · Lv '+p.level;options($('profiles'),all.map((x,i)=>[i,(x.name||'Unnamed')+' · Lv '+x.level+' '+jobById(x.job).name]),index);}
for(const id of fields){
  const e=$(id),k=id==='pname'?'name':id;
  e.oninput=()=>{
    p[k]=e.type==='checkbox'?e.checked:typeof p[k]==='string'?text(e.value):k==='minutes'?Math.min(1e6,Math.max(0,+e.value||0)):Math.max(+(e.min||0),num(e.value,+(e.max||1e12)));
    if(['region','special','level'].includes(id)){limit=8;renderQ();}
    if(['level','pname'].includes(id))profiles();
    if(['level','goal','ap','apRate','primary',...stats].includes(id))renderGear();
    if(['remaining','gain','minutes','questXP','mob','perKill','cost','runName'].includes(id))renderXP();
    save();
  };
  if(e.type==='number')e.onchange=()=>{e.value=p[k];};
}
function activate(i){
  index=i;p=all[i];profiles();$('buildHint').textContent='';
  $('remove').textContent='Remove character';$('transfer').value='';$('manageMsg').textContent='';$('qfind').value='';$('qmode').value='ready';limit=8;
  options($('job'),db.jobs.map(j=>[j.job,j.name]),p.job);
  options($('build'),builds[p.job].map(b=>[b,b]),p.build);
  options($('tier'),tiers(p.job).map(t=>[t,jobById(t).name]),p.tier);
  options($('primary'),stats.map(k=>[k,k]),p.primary);
  options($('region'),[['','Any region'],...[...new Set(Object.values(db.quests).map(q=>q.area))].sort().map(x=>[x,x])],p.region);
  options($('mob'),entries(db.mobs).sort((a,b)=>a[1].level-b[1].level).map(([id,m])=>[id,'Lv '+m.level+' '+m.name+' #'+id]),p.mob);
  for(const id of fields){
    if(id==='special')$(id).checked=p.special;else $(id).value=p[id==='pname'?'name':id];
  }
  for(const side of ['left','right']){$(side+'Query').value='';gearOptions(side);}
  sync();renderQ();renderGear();renderSP();renderXP();save();
}
$('job').onchange=()=>{
  const old=p.build;
  p.job=+$('job').value;p.tier=p.job;p.primary=baseStat(p.job);
  p.build=builds[p.job].includes(old)?old:builds[p.job][0];
  activate(index);
};
$('build').onchange=()=>{p.build=$('build').value;renderQ();renderGear();save();
  $('buildHint').textContent='Build changed. Use Suggest priorities to replace your SP goals for the selected tier.';};
$('profiles').onchange=()=>activate(+$('profiles').value);
$('newChar').onclick=()=>{all.push(fresh('Adventurer '+(all.length+1)));activate(all.length-1);$('pname').select();};
$('backup').onclick=()=>{$('transfer').value=JSON.stringify({version:1,character:p});$('transfer').select();$('manageMsg').textContent='Copy the selected backup text somewhere safe.';};
$('restore').onclick=()=>{
  try{
    const parsed=JSON.parse($('transfer').value);
    if(parsed.version!==1)throw Error();
    const copy=validate(parsed.character);all.push(copy);activate(all.length-1);$('manageMsg').textContent='Restored as a separate character.';
  }catch{$('manageMsg').textContent='Invalid character backup. No profile replaced.';}
};
$('remove').onclick=()=>{
  if($('remove').textContent!=='Confirm removal'){
    $('remove').textContent='Confirm removal';
    $('manageMsg').textContent='Press Confirm removal within five seconds to delete this character.';
    setTimeout(()=>{$('remove').textContent='Remove character';if($('manageMsg').textContent.startsWith('Press Confirm'))$('manageMsg').textContent='';},5000);
    return;
  }
  all.splice(index,1);if(!all.length)all.push(fresh('Adventurer 1'));activate(0);
};
{
// Index the rendered reference only on the first search. Keep names out of HTML strings.
const search=$('atlas-search'), results=$('matches');
search.parentElement.hidden=false;
let searchRows, highlighted;
function atlasIndex(){
  const rows=db.jobs.map(j=>({title:j.name,view:j.key,kind:'Job'}));
  for(const control of document.querySelectorAll('.rail input[name=view]')){
    if(!control.closest('.job-index'))rows.push({title:control.parentElement.textContent.trim(),view:control.id,kind:'Section'});
  }
  const types={catalog:'Item',enemy:'Monster',quests:'Quest',maps:'Map',npcs:'NPC',skills:'Skill',recipes:'Recipe'};
  for(const el of document.querySelectorAll('.catalog-entry[id],.mobband tr[id],.records article[id]')){
    const [group,id]=el.id.split('-');
    if(!types[group])continue;
    const title=el.querySelector('h5,summary,strong').textContent.split('#')[0].trim();
    rows.push({title,id,el,kind:types[group],view:group==='catalog'?'vcatalog':group==='enemy'?'v8':'vdirectory'});
  }
  for(const row of rows)row.key=row.title.toLowerCase();
  return rows;
}
function chooseMatch(row){
  results.hidden=true;search.value='';search.blur();
  if(highlighted)highlighted.classList.remove('search-hit');
  if(row.view==='v8')$('mb7').checked=true;
  if(row.view==='vcatalog')$('cc0').checked=true;
  jump(row.view);
  if(row.el){
    if(row.view==='vcatalog')row.el.open=true;
    highlighted=row.el;row.el.classList.add('search-hit');
    row.el.scrollIntoView({block:'center'});
  }
}
search.oninput=()=>{
  const q=search.value.trim().toLowerCase().replace(/^#/,'');
  results.replaceChildren();results.hidden=!q;
  if(!q)return;
  if(!searchRows)searchRows=atlasIndex();
  const buckets=[[],[],[]];
  for(const row of searchRows){
    const rank=row.key===q||row.id===q?0:row.key.startsWith(q)?1:row.key.includes(q)||row.id?.startsWith(q)?2:-1;
    if(rank>=0&&buckets[rank].length<8)buckets[rank].push(row);
  }
  for(const row of buckets.flat().slice(0,8)){
    const b=button(row.title,()=>chooseMatch(row));
    b.append(node('small',row.kind+(row.id?' #'+row.id:'')));results.append(b);
  }
  if(!results.childElementCount){
    results.append(node('p','No matches. Try a shorter name or ID.'));
    for(const view of ['v8','vcatalog','vdirectory']){
      const section=searchRows.find(r=>r.view===view&&r.kind==='Section');
      if(section)results.append(button('Browse '+section.title,()=>chooseMatch(section)));
    }
  }
};
search.onfocus=search.oninput;
document.addEventListener('keydown',e=>{
  if(e.key==='Escape'){$('open-nav').checked=false;results.hidden=true;search.blur();}
  if(e.key==='/'&&!e.ctrlKey&&!e.metaKey&&!e.altKey&&!e.target.closest?.('input,select,textarea,[contenteditable]')){
    e.preventDefault();search.focus();
  }
  if(!results.hidden&&e.target.closest?.('.finder')){
    const choices=[...results.querySelectorAll('button')];
    if(!choices.length)return;
    if(e.key==='Enter'&&e.target===search){e.preventDefault();choices[0].click();}
    if(['ArrowDown','ArrowUp'].includes(e.key)){
      e.preventDefault();
      const i=choices.indexOf(e.target);
      choices[i<0?(e.key==='ArrowDown'?0:choices.length-1):(i+(e.key==='ArrowDown'?1:-1)+choices.length)%choices.length].focus();
    }
  }
});
document.addEventListener('click',e=>{
  if(!e.target.closest('.finder'))results.hidden=true;
  if(e.target.closest('.rail a,.rail input[name=view],.brand'))$('open-nav').checked=false;
});
document.addEventListener('change',e=>{
  if(e.target.name==='view'){$('open-nav').checked=false;$('atlas-reference').scrollIntoView();}
});
for(const label of document.querySelectorAll('label[for].atlas-cover,label.job-branch,.landscape label,.brand,.profile-shortcut,.nav-trigger,.atlas-chapter label')){
  label.tabIndex=0;label.setAttribute('role','button');
  label.onkeydown=e=>{if(e.key==='Enter'||e.key===' '){e.preventDefault();label.click();}};
}
const filters=$('branch-filters'),cards=[...document.querySelectorAll('.job-branch')];
const parents=new Set(db.jobs.filter(j=>j.family!==j.key).map(j=>j.family));
for(const path of [null,...db.jobs.filter(j=>parents.has(j.key))]){
  const b=button(path?.name||'All',()=>{
    for(const other of filters.children)other.setAttribute('aria-pressed',String(other===b));
    for(const card of cards)card.hidden=!!path&&db.jobs.find(j=>j.key===card.getAttribute('for')).family!==path.key;
  });
  b.setAttribute('aria-pressed',String(!path));filters.append(b);
}
filters.hidden=false;
}
tab('routePanel');activate(index);
$('trail').hidden=false;$('planner-body').hidden=false;
})();
