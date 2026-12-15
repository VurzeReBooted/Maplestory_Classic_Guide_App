[Setup]
AppId=Vurze.MapleFieldAtlas
AppName=Maple Field Atlas
AppVersion=31.1
DefaultDirName={localappdata}\Programs\Maple Field Atlas
PrivilegesRequired=lowest
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
UninstallDisplayIcon={app}\Maple-Field-Atlas.exe
OutputBaseFilename=Maple-Field-Atlas-R31.1-Windows-x64
OutputDir=..
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "..\Atlas\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{userprograms}\Maple Field Atlas"; Filename: "{app}\Maple-Field-Atlas.exe"; WorkingDir: "{app}"

[Run]
Filename: "{app}\Maple-Field-Atlas.exe"; Description: "Launch Maple Field Atlas"; Flags: postinstall nowait skipifsilent
