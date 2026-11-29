(* Refuge study. Exact inputs are retained for arbitrary-precision repeat runs. *)
ClearAll[response, rhs, runModel, equilibrium, thresholds, traceAt, sample, scenarioRows,
  ensembleRows, envelopeRows, validationRows, scenarioPlot, accessMap, phasePlot, refugeExplorer];
response[x_, q_, "Linear"] := q x;
response[x_, q_, "Saturating"] := q x/(1+x);
rhs[x_, y_, k_, q_, d_, kind_] := With[{g=response[x,q,kind]},
  {x (1-x/k)-g y,(g-d)y}]; (* beta = 1 in all numerical experiments *)
runModel[k_, q_, d_, init_, end_, kind_:"Saturating", precise_:False] := Module[{t,u,v,fields},
  fields=rhs[u[t],v[t],k,q,d,kind];
  NDSolveValue[{u'[t]==fields[[1]],v'[t]==fields[[2]],u[0]==init[[1]],v[0]==init[[2]]},
    {u,v},{t,0,end},WorkingPrecision->If[precise,32,MachinePrecision],
    AccuracyGoal->If[precise,18,10],PrecisionGoal->If[precise,16,9],MaxSteps->Infinity]];
equilibrium[k_,q_,d_] := With[{x=d/(q-d)}, {x,(1+x)(1-x/k)/q}];
thresholds[k_,d_] := {d (1+1/k),If[k>1,d (k+1)/(k-1),Infinity]};
traceAt[k_,q_,d_] := With[{x=d/(q-d)},x/(1+x) (1-(1+2x)/k)];
sample[sol_,times_] := Transpose[{times,sol[[1]]/@times,sol[[2]]/@times}];
cases={{"A",2,1},{"B",5,1},{"C",5,7/10},{"D",5,11/20},{"E",5,2/3}};
scenarioRows[] := Join@@Table[With[{s=runModel[c[[2]],c[[3]],1/2,{1,1},500]},
  (Prepend[#,c[[1]]]& /@ sample[s,N[Range[0,500,1/10]]])],{c,cases}];
ensembleRows[] := Flatten[Table[Module[{s,v},s=runModel[5,q,d,{x0,y0},120];
  v=sample[s,N[Range[0,120,1/10]]];N[Join[{q,d,x0,y0,Min[v[[All,2]]],Min[v[[All,3]]]},
    Table[Min[v[[1+10 cut;;,2]]],{cut,{2,5,10}}]]]],
  {q,{2/3,7/10}},{d,Range[45,55,1]/100},{x0,{1/2,1,3/2}},{y0,{1/2,1,3/2}}],3];
envelopeRows[] := Table[Module[{s,v},s=runModel[5,q,1/2,{1,1},1200];
  v=sample[s,N[Range[1000,1200,1/10]]];N[{q,Min[v[[All,2]]],Max[v[[All,2]]]}]],{q,Range[52,100]/100}];
validationRows[] := Table[Module[{s,vals},s=runModel[5,1,1/2,{1,1},500,"Saturating",precise];
  vals=sample[s,If[precise,N[Range[400,500,1/50],28],N[Range[400,500,1/50]]]];
  N[{If[precise,32,16],Min[vals[[All,2]]],Max[vals[[All,2]]],Length[s[[1]]["Grid"]]}]],{precise,{False,True}}];
scenarioPlot[k_,q_,d_:1/2] := With[{s=runModel[k,q,d,{1,1},120]},Plot[Evaluate[Through[s[t]]],{t,0,120},
 Frame->True,FrameLabel->{"Scaled time","Scaled density"},PlotRange->All,ImagePadding->{{54,12},{42,12}},ImageSize->320,PlotLegends->Placed[{"Prey","Predator"},Below]]];
phasePlot[k_,q_,d_:1/2] := With[{s=runModel[k,q,d,{1,1},250]},ParametricPlot[Evaluate[Through[s[t]]],{t,0,250},
 Frame->True,FrameLabel->{"Prey","Predator"},PlotRange->All]];
accessMap[] := RegionPlot[Evaluate[{q<1/2 (1+1/k),q>1/2 (1+1/k) && q (k-1)<1/2 (k+1),
 q (k-1)>1/2 (k+1)}],{k,1,8},{q,0,1},FrameLabel->{"Capacity k","Hunting access q"},
 PlotLegends->{"Predator loss","Stable coexistence","Unstable coexistence"}];
refugeExplorer[] := Manipulate[With[{s=runModel[k,q,1/2,{1,1},120]},
 Column[{Row[{"k = ",NumberForm[k,{3,1}],"     q = ",NumberForm[q,{3,2}]}],GraphicsRow[{scenarioPlot[k,q],Show[StreamPlot[Evaluate[rhs[x,y,k,q,1/2,"Saturating"]],{x,0,8},{y,0,6},StreamStyle->LightGray,StreamPoints->Fine,FrameLabel->{"Prey","Predator"}],ParametricPlot[Evaluate[Through[s[t]]],{t,0,120},PlotStyle->Blue]]},ImageSize->640]}]],{{k,5,"Capacity"},2,8},{{q,.7,"Access"},.5,1},ControlPlacement->Top,ContinuousAction->False,SaveDefinitions->True];

