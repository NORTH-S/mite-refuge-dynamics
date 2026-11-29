(* Generate a self-contained standard Mathematica notebook from readable source. *)
base=DirectoryName[ExpandFileName[$InputFileName]];
src=StringJoin[Import[FileNameJoin[{base,"RefugeModel.wl"}],"Text"],"\n",Import[FileNameJoin[{base,"extensions.wl"}],"Text"]];
src=StringReplace[src,RegularExpression["(?s)\\(\\*.*?\\*\\)"]->""];
chunks=StringSplit[src,RegularExpression["\\n(?=(?:ClearAll\\[|cases=|[a-zA-Z]+\\[[^\\n]+:=))"]];
make[txt_]:=Module[{held=ToExpression[StringTrim[txt],InputForm,HoldComplete]},held /. HoldComplete[expr_] :> Cell[BoxData[MakeBoxes[expr,StandardForm]],"Input"]];
SetAttributes[inp,HoldAllComplete];inp[expr_]:=Cell[BoxData[MakeBoxes[expr,StandardForm]],"Input"];
section[s_]:=Cell[s,"Section"];note[s_]:=Cell[s,"Text"];
cells=Join[{Cell["How much shelter sustains a predator-prey mite colony?","Title"],
note["DESE71019 | Evaluate Notebook in a fresh kernel. All model definitions are included. Times and densities are dimensionless. No external data or packages are required."],
section["1. Model and numerical methods"],note["The linear response benchmarks the model with finite prey capacity. The saturating response imposes a finite feeding ceiling. Hunting access scales the entire feeding response. Nominal beta is one. The joint ensemble also varies beta. Whole-leaf growth at 0.235 per day makes one scaled time unit 4.26 days."]},make/@Select[chunks,StringContainsQ[#,";"]&],{
section["2. Reconstruct the stability boundary"],note["Keep beta symbolic in this check. At an interior equilibrium the determinant is positive. A negative trace gives local attraction. Inspect the parameter restrictions before using the algebraic solution."],
inp[Clear[x,y,k,q,b,d]],
inp[field={x(1-x/k)-q x y/(1+x),(b q x/(1+x)-d)y};jac=D[field,{{x,y}}];],
inp[xs=d/(b q-d);ys=(1+xs)(1-xs/k)/q;Simplify[{field,Tr[jac],Det[jac]}/.{x->xs,y->ys},Assumptions->k>xs>0&&q>0&&b>0]],
inp[{thresholds[5,1/2],{thresholds[5,55/100][[1]],thresholds[5,45/100][[2]]}}],
section["3. Compare mechanisms"],note["Use the same nominal initial densities, capacity and mortality for the linear and saturating comparisons."],
inp[Table[With[{s=runModel[5,1,1/2,{1,1},120,kind]},Plot[Evaluate[Through[s[t]]],{t,0,120},PlotRange->All,Frame->True,PlotLabel->kind,PlotLegends->{"Prey","Predator"}]],{kind,{"Linear","Saturating"}}]],
section["4. Compare interventions"],inp[Grid[Table[{c[[1]],scenarioPlot[c[[2]],c[[3]]],phasePlot[c[[2]],c[[3]]]},{c,cases}],Frame->All]],
section["5. Stability map and finite-window envelopes"],inp[accessMap[]],
inp[env=envelopeRows[];ListLinePlot[{env[[All,{1,2}]],env[[All,{1,3}]]},Frame->True,FrameLabel->{"Access q","Prey density"},PlotLegends->{"Late minimum","Late maximum"}]],
section["6. Mortality and initial-condition ensemble"],note["Two access levels, eleven mortality values and nine initial states. Prey cutoffs are 2, 5 and 10 growth times. Predator minima include time zero. Rows are deterministic scenarios."],
inp[ens=ensembleRows[];Table[With[{r=Select[ens,Abs[First[#]-v]<10^-6&]}, {v,Length[r],Table[{Min[r[[All,j]]],Median[r[[All,j]]]},{j,{7,8,9,6}}]}],{v,{2/3,7/10}}]],
section["7. Verify solver and observation window"],inp[validationRows[]],
inp[Table[With[{s=runModel[5,v,1/2,{1,1},4000]},Table[With[{z=s[[1]]/@N[Range[e-200,e,1/10]]},{v,e,MinMax[z]}],{e,{1200,4000}}]],{v,{74/100,75/100,76/100}}]],
section["8. Joint uncertainty"],note["The five independent uniform draws are matched across policies. Columns are draw, q, k, beta, mortality, initial densities, local stability, prey trough from time two and predator trough from time zero."],
inp[jr=jointRows[];Table[With[{rr=Select[jr,Abs[#[[2]]-v]<10^-6&]},{v,Total[rr[[All,8]]],Median[rr[[All,9]]],Min[rr[[All,10]]]}],{v,{2/3,7/10}}]],
section["9. Seasonal forcing and chaos"],note["The annual invasion test averages the prey-only periodic orbit. The second experiment compares a four-cycle with a chaotic short-cycle response. The tangent exponent is per growth time at fixed forcing phase."],
inp[Table[{amp,annualAccess[amp,.55,85.775]},{amp,{0,.2,.5,.8}}]],
inp[seasonRuns=Table[seasonCheck[1.,amp,12.,300,600],{amp,{.4,.75}}];Table[{a["Exponent"],ListPlot[a["Section"],Frame->True,FrameLabel->{"Prey at return","Predator at return"}]},{a,seasonRuns}]],
note["Wolfram cross-check of Figure 6A and 6C. The report figure uses the fixed-step RK4 integrator in seasonal.mjs on a 0.01 amplitude grid; this adaptive NDSolve sweep uses a 0.05 grid and takes several minutes. Expect exponents near zero below about 0.16 (quasiperiodic), negative in the locked windows and positive near 0.75 (chaotic)."],
inp[seasonSweep[]:=Table[With[{z=seasonCheck[1.,amp,12.,180,320]},{amp,z["Exponent"],Take[z["Section"],-100][[All,1]]}],{amp,0.,.9,.05}]],
inp[Button["Run amplitude sweep",Module[{sw=seasonSweep[]},Print[GraphicsRow[{ListPlot[Flatten[Table[{r[[1]],#}&/@r[[3]],{r,sw}],1],Frame->True,FrameLabel->{"Amplitude","Prey at return"},PlotLabel->"Return diagram (Fig. 6A)"],ListLinePlot[sw[[All,{1,2}]],Mesh->All,Frame->True,GridLines->{None,{0}},FrameLabel->{"Amplitude","Exponent per growth time"},PlotLabel->"Largest exponent (Fig. 6C)"]},ImageSize->900]]],Method->"Queued"]],
note["Phase lifts (Fig. 7): every curve covers one period, so the wrap introduces no vertical connector. Red marks the first sample."],
Cell[BoxData["Table[With[{s=forcedLogs[1.,amp,12.,274]},Module[{curves},curves=Table[Table[{Exp[s[[1]][12 n+f 12]],Exp[s[[2]][12 n+f 12]],f},{f,N[Range[1,197,4]/200]}],{n,250,273}];Graphics3D[{Blue,Line/@curves,Red,PointSize[.025],Point[curves[[1,1]]]},Axes->True,AxesLabel->{\"Prey\",\"Predator\",\"Phase / 2 Pi\"},PlotLabel->amp]]],{amp,{.1,.4,.75}}]"],"Input"],
note["Annual predator floor (Fig. 8B): adaptive log-density integration from (1,1), nominal mortality, 150 settling and 100 observation cycles. The 5 by 5 check samples 300 times per period. Colour is log10 density with a lower display bound of -6."],
inp[coarse=Flatten[Table[{amp,q,Log10[Max[10^-6,annualFloor[q,amp]]]},{q,{.60,2/3,.70,.75,.80}},{amp,{0.,.24,.45,.69,.9}}],1];ListDensityPlot[coarse,InterpolationOrder->0,PlotLegends->Automatic,FrameLabel->{"Annual amplitude","Access q"}]],
section["10. Explore the intervention"],inp[refugeExplorer[]],
note["References: Rosenzweig and MacArthur (1963), DOI 10.1086/282272. Toyokawa (2017), DOI 10.1098/rsos.160830. See the accompanying report for the interpretation and scope."]}];
nbPath=FileNameJoin[{base,"RefugeStudy.nb"}];Put[Notebook[cells,StyleDefinitions->"Default.nb"],nbPath];
Print["Notebook written: ",Length[cells]," cells."];
