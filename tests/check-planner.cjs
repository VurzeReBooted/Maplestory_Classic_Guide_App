const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto'),vm=require('node:vm');
const page=require('node:zlib').gunzipSync(fs.readFileSync(path.join(__dirname,'../Maple-Field-Atlas-R19.html.gz'))).toString();
const scripts=[...page.matchAll(/<script>([\s\S]*?)<\/script>/g)];
assert.equal(scripts.length,1);
assert.equal((page.match(/<script\b/gi)||[]).length,1);
const js=scripts[0][1];
const hash=crypto.createHash('sha256').update(js).digest('base64');
assert(page.includes("script-src 'sha256-"+hash+"';"));
const mod={exports:{}};
vm.runInNewContext(js,{module:mod});
const {db,fresh,validate,gearPlan,spPlan,quests,estimate,builds}=mod.exports;
assert.equal(Object.keys(db.gear).length,1240);
const p=Object.assign(fresh('A'),{job:420,tier:420,primary:'LUK',build:'STR dagger',level:29,goal:30,STR:18,LUK:60,ap:4});
let r=gearPlan(p,db.gear[1332009]);
assert.equal(r.added.STR,7);assert.equal(r.added.LUK,2);assert.equal(r.budget,9);assert(r.eligible);
assert.equal(gearPlan(p,db.gear[1332010]).missing.DEX,12);
assert(!gearPlan(p,db.gear[1452009]).eligible);
for(const [id,s] of Object.entries(db.skills)){
  const player=fresh('test');player.job=s.job;player.tier=s.job;player.targets[id]=s.max;player.budgets[s.job]=8;
  const ranks={};const plan=spPlan(player);
  for(const step of plan.steps){
    const skill=db.skills[step.id];assert.equal(skill.job,s.job);
    for(const [req,min] of skill.needs)assert(ranks[req]>=min);
    assert(step.to<=skill.max);ranks[step.id]=step.to;
  }
  assert.equal(ranks[id],s.max);
  assert.equal(plan.steps.reduce((a,b)=>a+b.now,0),Math.min(plan.needed,8));
}
for(const j of db.jobs)assert(builds[j.job].length>=2);
p.level=30;p.job=400;
const ready=()=>quests(p,'ready','').map(x=>+x.id);
assert.equal(ready()[0],20300);assert(!ready().includes(20000));assert(!ready().includes(20301));
p.states[20300]=2;assert(ready().includes(20301));assert(!ready().includes(20300));
p.states[20301]=1;assert.equal(quests(p,'active','')[0].id,'20301');
Object.assign(p,{remaining:10000,gain:2500,minutes:5,questXP:1000,perKill:90,cost:100});
r=estimate(p);assert.equal(r.minutes,18);assert.equal(r.rate,30000);assert.equal(r.kills,100);assert.equal(r.cost,1200);
p.minutes=0;assert.equal(estimate(p).minutes,null);
p.questXP=20000;assert.equal(estimate(p).minutes,0);
assert.equal(validate(JSON.parse(JSON.stringify(p))).states[20300],2);
assert.throws(()=>validate({}));
console.log('PASS: exact inline script hash, AP and class gates, all skill prerequisites, quests, EXP and profile restore');
for(const j of db.jobs)for(const build of builds[j.job]){
  const x=Object.assign(fresh('test'),{job:j.job,tier:j.job,build});
  x.priority[j.job]=mod.exports.priorities(x);
  for(const id of x.priority[j.job]){
    assert.equal(db.skills[id].job,j.job);
    x.targets[id]=db.skills[id].max;
  }
  const plan=spPlan(validate(x));assert(plan.steps.length>=3);
  assert.equal(plan.steps.reduce((n,s)=>n+s.now,0),0);
}
for(const id in db.quests){
  const order=mod.exports.chain(fresh('test'),id);
  assert(order.at(-1).includes('#'+id+' ·'));
}
const thief=mod.exports.chain(fresh('test'),20303);
assert.equal(thief.length,4);
assert(thief[0].includes('#20300'));
assert.equal(mod.exports.chain({states:{20300:2}},20303).length,3);
console.log('PASS: every build preset and all 433 quest prerequisite traversals');
