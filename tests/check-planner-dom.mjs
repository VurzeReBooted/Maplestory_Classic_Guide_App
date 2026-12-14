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
const page=gunzipSync(readFileSync(new URL('../Maple-Field-Atlas-R18.html.gz',import.meta.url))).toString();
let saved=null;
const storage={getItem:()=>saved,setItem:(key,value)=>saved=value};
function load(localStorage){
  const {document}=parseHTML(page);
  runInNewContext(document.querySelector('script').textContent,{document,localStorage,setTimeout:()=>{},window:{confirm:()=>true}});
  return id=>document.getElementById(id);
}
let $=load(storage);
function edit(id,v){const e=$(id);e.value=String(v);(e.oninput||e.onchange)();}
edit('pname','Panda');edit('job',420);edit('level',30);
edit('rightQuery','Cass');edit('right',1332009);edit('STR',18);edit('LUK',60);edit('ap',9);
assert.match($('apResult').textContent,/STR \+7/);
edit('sp',4);edit('targets4201000',5);
assert.match($('spResult').textContent,/Dagger Mastery.*spend 4 now/);
const box=$('view-journal').querySelector('[data-quest="1000"] input');
box.checked=true;box.onchange();
assert($('view-job-vbegin').querySelector('[data-quest="1000"] input').checked);
edit('gain',2500);edit('minutes',5);edit('remaining',10000);$('logRun').onclick();
assert.match($('xpResult').textContent,/20m/);
$('backup').onclick();const backup=$('transfer').value;
$('newChar').onclick();assert.equal(box.checked,false);
edit('pname','Other');edit('profiles',0);assert.equal(box.checked,true);
$=load(storage);
assert.equal($('pname').value,'Panda');assert.equal($('right').value,'1332009');
assert.match($('runs').textContent,/30,000/);
assert.equal($('view-journal').querySelector('[data-quest="1000"] input').checked,true);
$('transfer').value=backup;$('restore').onclick();assert.equal($('profiles').options.length,3);
$('remove').onclick();$('remove').onclick();assert.equal($('profiles').options.length,2);
$=load({getItem(){throw Error();}});assert.match($('saveState').textContent,/Session only/);
console.log('PASS: DOM profile switching, save/reload, backup and restore, storage fallback, AP, SP, runs and cross-list checks');
