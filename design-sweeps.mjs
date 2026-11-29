import {season} from './seasonal.mjs';
import fs from 'node:fs';
function save(name,rows){fs.writeFileSync(new URL('./results/'+name+'.csv',import.meta.url),rows.map(r=>r.join(',')).join('\n')+'\n');}
const runs=[['direction','epsilon','x','y','lambda']];
let start=[1,1];
for(const direction of [1,-1])for(let j=0;j<=90;j++){
 const e=(direction===1?j:90-j)/100;
 const a=season(1,e,12,240,120,200,start);
 for(const [x,y] of a.points)runs.push([direction,e,x,y,a.lambda]);
 start=a.points.at(-1);
}
save('continuation',runs);
const check=[['direction','epsilon','minReturn','maxReturn','lambda']];
for(const dir of [1,-1]){
 const row=runs.filter(v=>v[0]===dir && v[1]===.6).at(-1);
 const a=season(1,.6,12,1000,300,400,row.slice(2,4));
 const x=a.points.map(p=>p[0]); check.push([dir,.6,Math.min(...x),Math.max(...x),a.lambda]);
}
save('continuation-check',check);
const traces=[['epsilon','cycle','phase','x','y']];
for(const e of [.1,.4,.75]){
 const path=[];season(1,e,12,250,24,200,[1,1],.5,path);
 for(const row of path)traces.push([e,...row]);
}
save('phase-lift',traces);
const heat=[['q','epsilon','minimum']];
for(const q of [...new Set([...Array.from({length:21},(_,i)=>(60+i)/100),2/3])].sort())for(let i=0;i<=30;i++){
 const a=season(q,i*.03,85.775,150,100,720);
 heat.push([q,i*.03,a.minY]);
}
save('annual-floor',heat);
