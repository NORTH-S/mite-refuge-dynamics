(* Matched perturbations of capacity, recruitment, mortality and both starting densities. *)
jointRows[count_:200] := BlockRandom[Module[{draws},
  SeedRandom[71019,Method->"MersenneTwister"];draws=RandomReal[{0.9,1.1},{count,5}];
  Flatten[Table[Module[{k,b,d,x0,y0,u,v,t,s,times,xstar,stable},
    {k,b,d,x0,y0}=draws[[i]] {5,1,0.5,1,1};
    s=NDSolveValue[{u'[t]==u[t](1-u[t]/k)-q u[t]v[t]/(1+u[t]),
      v'[t]==(b q u[t]/(1+u[t])-d)v[t],u[0]==x0,v[0]==y0},
      {u,v},{t,0,120},AccuracyGoal->10,PrecisionGoal->9];
    times=N[Range[0,120,1/10]];xstar=d/(b q-d);
    stable=Boole[0<xstar<k && 2 xstar>k-1];
    {i,N[q],k,b,d,x0,y0,stable,Min[s[[1]]/@Drop[times,20]],Min[s[[2]]/@times]}],
    {i,count},{q,{2/3,7/10}}],1]]];
(* On the prey-only orbit z=1/x obeys a linear ODE. *)
annualAccess[eps_,d_,period_] := Module[{z,t,s},
 s=NDSolveValue[{z'[t]==-z[t]+1/(5 (1+eps Sin[2 Pi t/period])),z[0]==1/5},z,{t,0,3 period},AccuracyGoal->12,PrecisionGoal->10];
 d period/NIntegrate[1/(1+s[t]),{t,2 period,3 period}]];
(* Fixed forcing phase. Integrate a tangent in log densities, then normalise each period. *)
seasonCheck[q_,eps_,period_,burn_,keep_,d_:0.5] := Module[
 {t,u,v,a,b,field,jac,z,var,eqs,step,start={0.,0.,1.,0.},out,len,pts,logs},
 z={u[t],v[t]};var={a[t],b[t]};
 field={1-Exp[u[t]]/(5(1+eps Sin[2 Pi t/period]))-q Exp[v[t]]/(1+Exp[u[t]]),
   q Exp[u[t]]/(1+Exp[u[t]])-d};
 jac=Table[D[field[[i]],z[[j]]],{i,2},{j,2}];
 eqs=Thread[D[Join[z,var],t]==Join[field,jac.var]];
 step[ic_]:=NDSolveValue[Join[eqs,Thread[{u[0],v[0],a[0],b[0]}==ic]],
   {u[period],v[period],a[period],b[period]},{t,0,period},AccuracyGoal->10,PrecisionGoal->9,MaxSteps->Infinity];
 pts=Table[out=step[start];len=Norm[out[[3;;4]]];start=Join[out[[1;;2]],out[[3;;4]]/len];
   {Exp[out[[1]]],Exp[out[[2]]],Log[len]},{burn+keep}];
 pts=Drop[pts,burn];logs=pts[[All,3]];
 <|"Exponent"->Mean[logs]/period,"Section"->pts[[All,1;;2]]|>];
forcedLogs[q_,eps_,period_,cycles_] := Module[{u,v,t},NDSolveValue[{
 u'[t]==1-Exp[u[t]]/(5(1+eps Sin[2 Pi t/period]))-q Exp[Max[-700,v[t]]]/(1+Exp[u[t]]),
 v'[t]==q Exp[u[t]]/(1+Exp[u[t]])-.5,u[0]==0,v[0]==0},{u,v},{t,0,period cycles},
 AccuracyGoal->10,PrecisionGoal->9,MaxSteps->Infinity]];
annualFloor[q_,amp_] := With[{p=85.775},Module[{s=forcedLogs[q,amp,p,250]},
 Exp[Max[-700,Min[s[[2]]/@Subdivide[150 p,250 p,30000]]]]]];

