; The installer from the folder made by tools/bundle.py: iscc /DVersion=0.1.2 installer.iss,
; and with /DArm64 for that one.
#ifdef Arm64
  #define Computers "arm64"
  #define Mark "-arm64"
#else
  #define Computers "x64compatible"
  #define Mark ""
#endif

[Setup]
AppId={{7E0B5C4E-6B0D-4C53-9B53-0B1C5C1D7C5A}
AppName=Pwnger
AppVersion={#Version}
AppPublisher=PWN-ALL AUDITING, REVIEWING &TESTING CYBER RISKS CO. L.L.C
AppPublisherURL=https://pwn-all.com/company-details.html
AppSupportURL=https://github.com/Pwnger/windows-client/issues
LicenseFile=LICENSE
; For one person: no rights of an administrator are needed.
PrivilegesRequired=lowest
DefaultDirName={autopf}\Pwnger
DisableProgramGroupPage=yes
ArchitecturesAllowed={#Computers}
ArchitecturesInstallIn64BitMode={#Computers}
MinVersion=10.0.17763
OutputDir=dist
OutputBaseFilename=pwnger-{#Version}{#Mark}-setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern dynamic
SetupIconFile=assets\pwnger.ico
UninstallDisplayIcon={app}\pwnger.exe
; The name from src/system.rs: asks to quit Pwnger first, before a file is touched.
AppMutex=PwngerRuns

[Languages]
Name: en; MessagesFile: compiler:Default.isl
Name: ru; MessagesFile: compiler:Languages\Russian.isl

[Tasks]
Name: desktop; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

; Libraries of the former version that the new one no longer needs. A folder without the program is somebody else's.
[InstallDelete]
Type: files; Name: "{app}\*.dll"; Check: FileExists(ExpandConstant('{app}\pwnger.exe'))
Type: filesandordirs; Name: "{app}\share"; Check: FileExists(ExpandConstant('{app}\pwnger.exe'))
Type: filesandordirs; Name: "{app}\licenses"; Check: FileExists(ExpandConstant('{app}\pwnger.exe'))

[Files]
Source: bundle\*; DestDir: {app}; Flags: ignoreversion recursesubdirs

[Icons]
Name: {autoprograms}\Pwnger; Filename: {app}\pwnger.exe
Name: {autodesktop}\Pwnger; Filename: {app}\pwnger.exe; Tasks: desktop

[Run]
Filename: {app}\pwnger.exe; Description: "{cm:LaunchProgram,Pwnger}"; Flags: nowait postinstall skipifsilent
