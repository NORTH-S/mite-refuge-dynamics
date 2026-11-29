base=DirectoryName[ExpandFileName[$InputFileName]];
book=Get[FileNameJoin[{base,"RefugeStudy.nb"}]];
boxes=Cases[book,Cell[BoxData[z_],"Input",___]:>z,Infinity];
Print["Input cells: ",Length[boxes]];
Do[ToExpression[box,StandardForm],{box,Take[boxes,LengthWhile[boxes,FreeQ[#,"Clear"]&]]}];
good=Length[DownValues[runModel]]>0 && Length[DownValues[refugeExplorer]]>0 && Length[cases]==5;
If[TrueQ[good],s=runModel[5,7/10,1/2,{1,1},500];good=Max[Abs[Through[s[500]]-{2.5,2.5}]]<10^-6];
If[TrueQ[good],test=seasonCheck[1.,.4,12.,3,4];
 good=Length[jointRows[1]]==2 && Length[test["Section"]]==4 &&
      Abs[annualAccess[.5,.55,85.775]-.67349627]<10^-6];
Print["Embedded definitions, equilibrium, paired ensemble, seasonal section and invasion test: ",good];Exit[If[TrueQ[good],0,1]];

