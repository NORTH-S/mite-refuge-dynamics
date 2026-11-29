base=DirectoryName[ExpandFileName[$InputFileName]];
Get[FileNameJoin[{base,"RefugeModel.wl"}]];
UsingFrontEnd[Export[FileNameJoin[{base,"figures","explorer.png"}],Rasterize[refugeExplorer[],"Image",ImageResolution->144]]];

