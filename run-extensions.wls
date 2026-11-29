base=DirectoryName[ExpandFileName[$InputFileName]];
Get[FileNameJoin[{base,"extensions.wl"}]];
Export[FileNameJoin[{base,"results","joint.csv"}],Prepend[jointRows[],
 {"draw","q","k","beta","delta","x0","y0","stable","preyFrom2","minPredator"}],"CSV"];
checks=Table[s=seasonCheck[1.,eps,12.,300,600];{eps,s["Exponent"]},{eps,{0.4,0.75}}];
Export[FileNameJoin[{base,"results","adaptive-check.csv"}],Prepend[checks,{"epsilon","lambda"}],"CSV"];Print[checks];
Export[FileNameJoin[{base,"results","seasonal-invasion.csv"}],Prepend[
 Table[{eps,annualAccess[eps,.55,85.775]},{eps,{0.,.2,.5,.8}}],{"epsilon","qInvasionAtHighMortality"}],"CSV"];

