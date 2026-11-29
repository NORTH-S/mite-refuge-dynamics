root=DirectoryName[ExpandFileName[$InputFileName]];Get[FileNameJoin[{root,"RefugeModel.wl"}]];
rows=Flatten[Table[With[{s=runModel[5,q,1/2,{1,1},4000]},Table[With[{v=s[[1]]/@N[Range[b-200,b,1/10]]},N[{q,b,Min[v],Max[v]}]],{b,{1200,4000}}]],{q,{74/100,75/100,76/100}}],1];
Export[FileNameJoin[{root,"results","near-boundary.csv"}],Prepend[rows,{"q","end","minPrey","maxPrey"}],"CSV"];Print[rows];

