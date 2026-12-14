// Optional DOM integration test with linkedom 0.18.15 and Node 22+.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {gunzipSync} from 'node:zlib';
import {runInNewContext} from 'node:vm';
const {parseHTML,HTMLSelectElement,HTMLElement}=await import(process.env.ATLAS_DOM||'linkedom/worker');
// linkedom lacks native select.value writes, focus selection and scroll layout.
Object.defineProperty(HTMLSelectElement.prototype,'value',{
  get(){return this.getAttribute('data-value')??this.options[0]?.value;},
  set(v){this.setAttribute('data-value',String(v));}
});
HTMLElement.prototype.scrollIntoView=HTMLElement.prototype.select=()=>{};
const page=gunzipSync(readFileSync(new URL('../Maple-Field-Atlas-R20.html.gz',import.meta.url))).toString();
let saved=null;
const storage={getItem:()=>saved,setItem:(key,value)=>saved=value};
function load(localStorage){
  const {document}=parseHTML(page);
  runInNewContext(document.querySelector('script').textContent,{document,localStorage,setTimeout:()=>{},window:{confirm:()=>true}});
  return id=>document.getElementById(id);
}
let $=load(storage);
function edit(id,v){const e=$(id);e.value=String(v);(e.oninput||e.onchange)();}
assert.match($('runs').textContent,/No training runs/);
assert.match($('compare').textContent,/Compare equipment/);
assert.equal($('trail').hidden,false);
assert($('trail-next').querySelector('strong').textContent.length>0);
$('trail-training').onclick();assert.equal($('xpPanel').hidden,false);
$('trail-next').onclick();assert.equal($('routePanel').hidden,false);
edit('qmode','done');
assert.match($('qrows').textContent,/No completed quests/);
$('qrows').querySelector('button').onclick();assert.equal($('qmode').value,'ready');
edit('qfind','qqqqqqqq');assert.match($('qrows').textContent,/No matching quests/);
$('qrows').querySelector('button').onclick();assert.equal($('qfind').value,'');
edit('pname','Panda');edit('job',420);edit('level',30);
assert.match($('active-name').textContent,/Panda.*30/);
assert.match($('trail-resume').textContent,/Bandit.*30/);
const filters=$('branch-filters');
assert.equal(filters.children.length,5);
[...filters.children].find(b=>b.textContent==='Thief').onclick();
assert.equal(filters.parentElement.querySelectorAll('.job-branch:not([hidden])').length,2);
filters.firstElementChild.onclick();
for(const [q,view,id] of [['Green Mushroom','v8','enemy-13'],['1472016','vcatalog','catalog-1472016'],['Henesys Hunting Ground I','vdirectory',null],['Bandit','vba',null]]){
  edit('atlas-search',q);
  $('matches').querySelector('button').onclick();
  assert($(view).checked,q);
  if(id)assert($(id).classList.contains('search-hit'));
}
edit('rightQuery','Cass');edit('right',1332009);edit('STR',18);edit('LUK',60);edit('ap',9);
assert.match($('apResult').textContent,/STR \+7/);
assert.match($('rightPreview').textContent,/Cass/);
assert($('rightPreview').querySelector('img'));
edit('rightQuery','qqqqqqqq');assert.match($('rightStatus').textContent,/No matches.*kept/);
assert.equal($('right').value,'1332009');
edit('sp',4);edit('targets4201000',5);
assert.match($('spResult').textContent,/Dagger Mastery.*spend 4 now/);
const box=$('view-journal').querySelector('[data-quest="1000"] input');
box.checked=true;box.onchange();
assert($('view-job-vbegin').querySelector('[data-quest="1000"] input').checked);
edit('gain',2500);edit('minutes',5);edit('remaining',10000);$('logRun').onclick();
assert.match($('xpResult').textContent,/20m/);
assert.match($('trail-training').textContent,/30,000 EXP/);
$('backup').onclick();const backup=$('transfer').value;
$('newChar').onclick();assert.equal(box.checked,false);
assert.match($('trail-training').textContent,/first run/);
assert.match($('trail-resume').textContent,/Beginner/);
edit('pname','Other');edit('profiles',0);assert.equal(box.checked,true);
$=load(storage);
assert.equal($('pname').value,'Panda');assert.equal($('right').value,'1332009');
assert.match($('runs').textContent,/30,000/);
assert.equal($('view-journal').querySelector('[data-quest="1000"] input').checked,true);
$('transfer').value=backup;$('restore').onclick();assert.equal($('profiles').options.length,3);
$('remove').onclick();$('remove').onclick();assert.equal($('profiles').options.length,2);
$=load({getItem(){throw Error();}});assert.match($('saveState').textContent,/Session only/);
console.log('PASS: atlas search, branch filters, DOM profile switching, save/reload, backup and restore, storage fallback, AP, SP, runs and cross-list checks');
