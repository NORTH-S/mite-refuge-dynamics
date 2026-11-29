root=DirectoryName[ExpandFileName[$InputFileName]];
Get[FileNameJoin[{root,"RefugeModel.wl"}]];
dest=FileNameJoin[{root,"results"}];If[!DirectoryQ[dest],CreateDirectory[dest]];
save[name_,header_,rows_] := Export[FileNameJoin[{dest,name<>".csv"}],Prepend[rows,header],"CSV"];
save["trajectories",{"case","time","prey","predator"},scenarioRows[]];
save["ensemble",{"q","delta","prey0","predator0","minPrey","minPredator","preyFrom2","preyFrom5","preyFrom10"},ensembleRows[]];
save["envelope",{"q","minPrey","maxPrey"},envelopeRows[]];
save["precision",{"precision","minPrey","maxPrey","meshPoints"},validationRows[]];
mechanisms={{"linear","Linear",1},{"saturated","Saturating",1},{"refuge","Saturating",7/10}};
save["mechanisms",{"stage","time","prey","predator"},Join@@Table[
  With[{s=runModel[5,c[[3]],1/2,{1,1},120,c[[2]]]},Prepend[#,c[[1]]]& /@ sample[s,N[Range[0,120,1/10]]]],{c,mechanisms}]];
Print[$Version];Print["Wolfram study complete"];

