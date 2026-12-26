; Installer for the Windows app. Built by .github/workflows/windows.yml:
;   iscc /DAppVersion=1.0.7 /DOutputName=... windows\installer\hamro_futsal.iss

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef OutputName
  #define OutputName "hamro_futsal-setup"
#endif
#define Root "..\.."

[Setup]
; Never change AppId: Windows uses it to update the app already installed.
AppId={{7C2B5E0B-6A64-4F0E-9B53-2E4C1D8A7F36}
AppName=Hamro Futsal
AppVersion={#AppVersion}
AppPublisher=Yak Stack Solution
DefaultDirName={autopf}\Hamro Futsal
DefaultGroupName=Hamro Futsal
DisableProgramGroupPage=yes
; Installs for the current user, so no administrator password is needed.
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
CloseApplications=yes
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupIconFile={#Root}\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\hamro_futsal.exe
OutputDir={#Root}\dist
OutputBaseFilename={#OutputName}

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#Root}\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Hamro Futsal"; Filename: "{app}\hamro_futsal.exe"
Name: "{autodesktop}\Hamro Futsal"; Filename: "{app}\hamro_futsal.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\hamro_futsal.exe"; Description: "{cm:LaunchProgram,Hamro Futsal}"; Flags: nowait postinstall skipifsilent
