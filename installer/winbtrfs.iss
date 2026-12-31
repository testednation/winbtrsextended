; ButterNT Inno Setup 6 Installer Script
; Copyright (c) 2016-2026 Mark Harmstone / testednation fork
; Licensed under the GNU Lesser General Public License v3.0 (LGPL-3.0)

#ifndef MyAppVersion
  #define MyAppVersion "1.11.0"
#endif

#ifndef StageDir
  #define StageDir "..\dist\stage"
#endif

#ifndef OutputDirPath
  #define OutputDirPath "..\dist"
#endif

#define MyAppName "ButterNT"
#define MyAppPublisher "ButterNT (testednation)"
#define MyAppURL "https://github.com/testednation/butternt"

[Setup]
AppId={{7A9B4C2E-6F1D-4E8A-9B3C-2D5E8F1A4B7C}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion} (No-Compression / Secure Boot Edition)
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases
DefaultDirName={autopf}\ButterNT
UsePreviousAppDir=yes
DefaultGroupName={#MyAppName}
AllowNoIcons=yes
LicenseFile=..\LICENCE
OutputDir={#OutputDirPath}
OutputBaseFilename=ButterNT-{#MyAppVersion}-Setup
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible arm64 x86compatible
ArchitecturesInstallIn64BitMode=x64compatible arm64
AlwaysRestart=yes
ChangesEnvironment=yes
MinVersion=6.1sp1
VersionInfoVersion={#MyAppVersion}.0
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}
VersionInfoDescription=ButterNT Btrfs filesystem driver installer for Windows (compression disabled)

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "upgradedsystem"; Description: "Keep Secure Boot enabled: apply Code Integrity policy tweak (UpgradedSystem = 1)"; GroupDescription: "Secure Boot & Code Integrity (Windows 10/11 / Server 2025 / Insider):"; Flags: checkedonce
Name: "disablecompress"; Description: "Write Compress=0 and CompressForce=0 defaults to Btrfs service registry key"; GroupDescription: "Driver Configuration:"; Flags: checkedonce
Name: "removecipolicy"; Description: "Remove Windows 11 / Server 2025+ cross-certificate block policy ({{8F9CB695-5D48-48D6-A329-7202B44607E3}) via CiTool"; GroupDescription: "Secure Boot & Code Integrity (Windows 10/11 / Server 2025 / Insider):"; Flags: unchecked
Name: "addpath"; Description: "Add mkbtrfs.exe directory to system PATH"; GroupDescription: "Additional Options:"; Flags: checkedonce

[Files]
; Root INF, catalog, license, and helper scripts
Source: "{#StageDir}\btrfs.inf"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#StageDir}\btrfs-vol.inf"; DestDir: "{app}"; Flags: ignoreversion
#if FileExists(StageDir + "\btrfs.cat")
Source: "{#StageDir}\btrfs.cat"; DestDir: "{app}"; Flags: ignoreversion
#endif
Source: "..\LICENCE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "apply-secureboot-tweak.reg"; DestDir: "{app}"; Flags: ignoreversion
Source: "uninstall-driver.ps1"; DestDir: "{app}"; Flags: ignoreversion

; x64 (amd64) driver & tools
#if FileExists(StageDir + "\amd64\btrfs.sys")
Source: "{#StageDir}\amd64\btrfs.sys"; DestDir: "{app}\amd64"; Flags: ignoreversion
Source: "{#StageDir}\amd64\shellbtrfs.dll"; DestDir: "{app}\amd64"; Flags: ignoreversion
Source: "{#StageDir}\amd64\ubtrfs.dll"; DestDir: "{app}\amd64"; Flags: ignoreversion
Source: "{#StageDir}\amd64\mkbtrfs.exe"; DestDir: "{app}\amd64"; Flags: ignoreversion
#endif

; x86 driver & tools
#if FileExists(StageDir + "\x86\btrfs.sys")
Source: "{#StageDir}\x86\btrfs.sys"; DestDir: "{app}\x86"; Flags: ignoreversion
Source: "{#StageDir}\x86\shellbtrfs.dll"; DestDir: "{app}\x86"; Flags: ignoreversion
Source: "{#StageDir}\x86\ubtrfs.dll"; DestDir: "{app}\x86"; Flags: ignoreversion
Source: "{#StageDir}\x86\mkbtrfs.exe"; DestDir: "{app}\x86"; Flags: ignoreversion
#endif

; ARM64 (aarch64) driver & tools (when built)
#if FileExists(StageDir + "\aarch64\btrfs.sys")
Source: "{#StageDir}\aarch64\btrfs.sys"; DestDir: "{app}\aarch64"; Flags: ignoreversion
Source: "{#StageDir}\aarch64\shellbtrfs.dll"; DestDir: "{app}\aarch64"; Flags: ignoreversion
Source: "{#StageDir}\aarch64\ubtrfs.dll"; DestDir: "{app}\aarch64"; Flags: ignoreversion
Source: "{#StageDir}\aarch64\mkbtrfs.exe"; DestDir: "{app}\aarch64"; Flags: ignoreversion
#endif

[Registry]
; Documented ButterNT Secure Boot Code Integrity policy registry tweak
Root: HKLM; Subkey: "SYSTEM\CurrentControlSet\Control\CI\Policy"; ValueType: dword; ValueName: "UpgradedSystem"; ValueData: "1"; Tasks: upgradedsystem

; Explicit disabled-compression driver defaults
Root: HKLM; Subkey: "SYSTEM\CurrentControlSet\Services\btrfs"; ValueType: dword; ValueName: "Compress"; ValueData: "0"; Tasks: disablecompress
Root: HKLM; Subkey: "SYSTEM\CurrentControlSet\Services\btrfs"; ValueType: dword; ValueName: "CompressForce"; ValueData: "0"; Tasks: disablecompress

[Icons]
Name: "{group}\README"; Filename: "{app}\README.md"
Name: "{group}\Apply Secure Boot CI Policy Tweak"; Filename: "{app}\apply-secureboot-tweak.reg"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"

[Run]
; Install ButterNT driver, shell extension, and service from INF (flag 128 = no premature reboot)
Filename: "{sys}\rundll32.exe"; Parameters: "setupapi.dll,InstallHinfSection DefaultInstall 128 {app}\btrfs.inf"; StatusMsg: "Installing ButterNT filesystem driver and shell extension..."; Flags: runhidden waituntilterminated
; Stage PnP volume driver into Windows Driver Store
Filename: "{sys}\pnputil.exe"; Parameters: "/add-driver ""{app}\btrfs-vol.inf"" /install"; StatusMsg: "Registering ButterNT volume driver package..."; Flags: runhidden waituntilterminated
; Optional: remove Windows 11 / Server 2025+ cross-certificate driver block policy
Filename: "{sys}\CiTool.exe"; Parameters: "--remove-policy ""{{8F9CB695-5D48-48D6-A329-7202B44607E3}"""; StatusMsg: "Removing cross-certificate driver block policy..."; Flags: runhidden waituntilterminated; Tasks: removecipolicy; Check: FileExists(ExpandConstant('{sys}\CiTool.exe'))

[UninstallRun]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\uninstall-driver.ps1"""; RunOnceId: "UninstallWinBtrfsDriver"; Flags: runhidden waituntilterminated

[Code]
function GetArchSubDir(): string;
begin
  if ProcessorArchitecture = paARM64 then
    Result := ExpandConstant('{app}\aarch64')
  else if Is64BitInstallMode then
    Result := ExpandConstant('{app}\amd64')
  else
    Result := ExpandConstant('{app}\x86');
end;

procedure EnvAddPath(PathToAdd: string);
var
  Paths: string;
begin
  if not RegQueryStringValue(HKLM, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', Paths) then
    Paths := '';

  if Pos(';' + Uppercase(PathToAdd) + ';', ';' + Uppercase(Paths) + ';') > 0 then
    Exit;

  if (Length(Paths) > 0) and (Paths[Length(Paths)] <> ';') then
    Paths := Paths + ';';

  Paths := Paths + PathToAdd;
  RegWriteExpandStringValue(HKLM, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', Paths);
end;

procedure EnvRemovePath(PathToRemove: string);
var
  Paths: string;
  P: Integer;
begin
  if not RegQueryStringValue(HKLM, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', Paths) then
    Exit;

  P := Pos(';' + Uppercase(PathToRemove) + ';', ';' + Uppercase(Paths) + ';');
  if P = 0 then
    Exit;

  Delete(Paths, P - 1, Length(PathToRemove) + 1);
  if (Length(Paths) > 0) and (Paths[1] = ';') then
    Delete(Paths, 1, 1);

  RegWriteExpandStringValue(HKLM, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', Paths);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsTaskSelected('addpath') then
    EnvAddPath(GetArchSubDir());
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
    EnvRemovePath(GetArchSubDir());
end;
