// Integrate log densities and a same-phase tangent with classical RK4.
// Use one period as the renormalisation interval for the conditional exponent.
import fs from 'node:fs';
import {fileURLToPath} from 'node:url';
const output = name => fileURLToPath(new URL('./results/'+name+'.csv',import.meta.url));
export function season(q,epsilon,period,burn,keep,steps,initial=[1,1],delta=0.5,trace=null){
  const h=period/steps, inverseK=Array.from({length:2*steps+1},(_,j)=>
    1/(5*(1+epsilon*Math.sin(Math.PI*j/steps))));
  const state=[Math.log(initial[0]),Math.log(initial[1]),1,0];
  const slopes=Array.from({length:4},()=>new Float64Array(4)), temp=new Float64Array(4);
  function field(s,ik,out){
    const x=Math.exp(s[0]), y=Math.exp(s[1]), a=1/(1+x), feed=q*y*a;
    out[0]=1-x*ik-feed; out[1]=q*x*a-delta;
    out[2]=(-x*ik+feed*x*a)*s[2]-feed*s[3];
    out[3]=q*x*a*a*s[2];
  }
  const points=[]; let total=0, first=0,minX=Infinity,minY=Infinity;
  for(let n=0;n<burn+keep;n++){
    for(let j=0;j<steps;j++){
      field(state,inverseK[2*j],slopes[0]);
      for(let s=1;s<=3;s++){
        for(let i=0;i<4;i++) temp[i]=state[i]+(s===3?h:h/2)*slopes[s-1][i];
        field(temp,inverseK[2*j+(s===3?2:1)],slopes[s]);
      }
      for(let i=0;i<4;i++) state[i]+=h/6*(slopes[0][i]+2*slopes[1][i]+2*slopes[2][i]+slopes[3][i]);
      if(n>=burn){minX=Math.min(minX,state[0]);minY=Math.min(minY,state[1]);}
      if(trace && n>=burn && j%4===0) trace.push([n-burn,(j+1)/steps,Math.exp(state[0]),Math.exp(state[1])]);
    }
    const norm=Math.hypot(state[2],state[3]);
    if(!(norm>0 && Number.isFinite(norm))) throw Error('Nonfinite tangent');
    state[2]/=norm; state[3]/=norm;
    if(n>=burn){
      total+=Math.log(norm);
      if(n-burn<keep/2)first+=Math.log(norm);
      points.push([Math.exp(state[0]),Math.exp(state[1])]);
    }
  }
  return {points,lambda:total/(keep*period),half1:first/(keep/2*period),
    half2:(total-first)/(keep/2*period),minX:Math.exp(minX),minY:Math.exp(minY)};
}
if(process.argv[2]==='scan'){
 for(const period of [12,16,20,24,32,42,60,85.775])
 for(const q of [2/3,.7,.85,1])
 for(const e of [.22,.4,.6,.75,.85,.93]){
   const a=season(q,e,period,60,100,Math.ceil(period/.12));
   if(a.half1>.004 && a.half2>.004) console.log(q,e,period,a.lambda.toFixed(4));
 }
}
if(process.argv[2]==='report'){
 const period=365*.235, points=[['q','eps','period','cycle','x','y']], diagnostics=[['q','epsilon','period','delta','burn','keep','steps','lambda','firstHalf','secondHalf','minX','minY']];
 function run(q,e,T,d,burn,keep,h,plot){
   const steps=Math.ceil(T/h),a=season(q,e,T,burn,keep,steps,[1,1],d);
   diagnostics.push([q,e,T,d,burn,keep,steps,a.lambda,a.half1,a.half2,a.minX,a.minY]);
   if(plot)a.points.slice(-100).forEach(([x,y],i)=>points.push([q,e,T,i,x,y]));
 }
 for(const q of [2/3,.7,1])for(let j=0;j<=45;j++)run(q,j/50,period,.5,150,240,.12,true);
 for(const q of [2/3,.7])for(const d of [.45,.55])for(const e of [.2,.5,.8])run(q,e,period,d,150,240,.08,false);
 for(let j=0;j<=90;j++)run(1,j/100,12,.5,180,320,.06,true);
 for(const e of [.4,.6,.75])run(1,e,12,.5,500,1000,.03,false);
 fs.writeFileSync(output('seasonal-points'),points.map(r=>r.join(',')).join('\n')+'\n');
 fs.writeFileSync(output('seasonal-diagnostics'),diagnostics.map(r=>r.join(',')).join('\n')+'\n');
}
