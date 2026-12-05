; GTA 罪恶都市 / 圣安地列斯 Steam 原版 一键汉化安装程序（同一份脚本编译两个独立安装程序）
;   ISCC /DGAME=VC GTA-CHS-Setup.iss   -> 罪恶都市版
;   ISCC /DGAME=SA GTA-CHS-Setup.iss   -> 圣安地列斯版
; 汉化文本与字库：无名汉化组（WMHHZ/VC.SA.Plugin），安装时从其官方发布页下载并核对 SHA256。
; 本程序只负责：识别版本、安装加载器与修复补丁、安装适配 Steam 版的汉化插件、备份与卸载还原。

#ifndef GAME
  #error 请用 /DGAME=VC 或 /DGAME=SA 编译
#endif

#define AppVer "0.1.0"
#include "payload_hashes.iss"

#if GAME == "VC"
  #define AppName    "罪恶都市 Steam 原版汉化"
  #define GameName   "罪恶都市"
  #define GameFull   "《侠盗猎车手：罪恶都市》"
  #define GameFolder "Grand Theft Auto Vice City"
  #define GameExe    "gta-vc.exe"
  #define ExeHash    "8c2318d61bffaaff5e638449543dbf99ea932dca85f297c7190d2efd525b848f"
  #define ZipName    "VCwithGInput.zip"
  #define ZipHash    "a03c8e4e4af66a8012901cec40ca3ec5a39cff82186bfde41426e9b7228b0aad"
  #define DataDir    "wm_vcchs"
  #define GInputAsi  "GInputVC.asi"
  #define AppGuid    "{{6B0E2C1A-9F4D-4E7B-A8C3-2D5F1E9A7C41}"
  #define OutName    "GTA-VC-Steam-Chinese-Setup"
#elif GAME == "SA"
  #define AppName    "圣安地列斯 Steam 原版汉化"
  #define GameName   "圣安地列斯"
  #define GameFull   "《侠盗猎车手：圣安地列斯》"
  #define GameFolder "Grand Theft Auto San Andreas"
  #define GameExe    "gta-sa.exe"
  #define ExeHash    "15e3cfedba9a841df67d8194e7249afb493b0e10d6138fb8ebab2c136e543efb"
  #define ZipName    "SAwithGInput.zip"
  #define ZipHash    "543ab45643954cfe2a284af9461825e11b7dd0fd942a044f9c95dd2508d072ae"
  #define DataDir    "wm_sachs"
  #define GInputAsi  "GInputSA.asi"
  #define AppGuid    "{{6B0E2C1A-9F4D-4E7B-A8C3-2D5F1E9A7C42}"
  #define OutName    "GTA-SA-Steam-Chinese-Setup"
#else
  #error GAME 只能是 VC 或 SA
#endif

#define ZipUrl "https://github.com/WMHHZ/VC.SA.Plugin/releases/download/PlayWithGInput/" + ZipName

[Setup]
AppId={#AppGuid}
AppName={#AppName}
AppVersion={#AppVer}
AppVerName={#AppName} {#AppVer}
DefaultDirName={autopf}\GTA原版汉化\{#GAME}
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchiveExtraction=full
WizardStyle=modern
OutputDir=output
OutputBaseFilename={#OutName}-{#AppVer}
Compression=lzma2
SolidCompression=yes
SetupLogging=yes
UninstallDisplayName={#AppName}

[Languages]
Name: "chs"; MessagesFile: "ChineseSimplified.isl"

[Files]
Source: "README-{#GAME}.txt"; DestName: "README.txt"; DestDir: "{app}"; Flags: ignoreversion isreadme
Source: "licenses\*"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "payload\common\dinput8.dll"; DestDir: "{code:GetGameDir}"; Flags: ignoreversion
#if GAME == "VC"
Source: "payload\vc\ddraw.dll";         DestDir: "{code:GetGameDir}"; Flags: ignoreversion
Source: "payload\vc\SilentPatchVC.asi"; DestDir: "{code:GetGameDir}"; Flags: ignoreversion
Source: "payload\vc\SilentPatchVC.ini"; DestDir: "{code:GetGameDir}"; Flags: ignoreversion onlyifdoesntexist
Source: "payload\vc\wm_vcchs.asi";      DestDir: "{code:GetGameDir}"; Flags: ignoreversion
#else
Source: "payload\sa\SilentPatchSA.asi"; DestDir: "{code:GetGameDir}"; Flags: ignoreversion
Source: "payload\sa\SilentPatchSA.ini"; DestDir: "{code:GetGameDir}"; Flags: ignoreversion onlyifdoesntexist
Source: "payload\sa\wm_sachs.asi";      DestDir: "{code:GetGameDir}"; Flags: ignoreversion
#endif
Source: "{tmp}\zip\{#DataDir}\*"; DestDir: "{code:GetGameDir}\{#DataDir}"; Flags: external ignoreversion

[UninstallDelete]
Type: files;      Name: "{code:GetGameDir}\{#DataDir}.log"
Type: dirifempty; Name: "{code:GetGameDir}\{#DataDir}"

[Messages]
chs.WelcomeLabel2=本程序会为 Steam 上的{#GameFull}原版（不是重制版）安装简体中文汉化，并自动修复这款老游戏在新版 Windows 上的常见问题。%n%n汉化文本与字库来自无名汉化组，安装时会从其 GitHub 官方发布页下载并校验。%n%n安装前请先关闭游戏。

[Code]
const
  CompatKey  = 'Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers';
  CompatFlag = '640X480';

var
  GamePage: TInputDirWizardPage;
  DownloadPage: TDownloadWizardPage;
  GameDir: String;

function GetGameDir(Param: String): String; begin Result := GameDir; end;

function StateFile: String;
begin
  Result := ExpandConstant('{app}\install-state.ini');
end;

{ ---------- 在 Steam 库里找游戏 ---------- }

procedure AddLibrary(var Libs: TArrayOfString; Path: String);
var I: Integer;
begin
  if Path = '' then Exit;
  StringChangeEx(Path, '/', '\', True);
  StringChangeEx(Path, '\\', '\', True);
  Path := RemoveBackslashUnlessRoot(Path);
  for I := 0 to GetArrayLength(Libs) - 1 do
    if CompareText(Libs[I], Path) = 0 then Exit;
  SetArrayLength(Libs, GetArrayLength(Libs) + 1);
  Libs[GetArrayLength(Libs) - 1] := Path;
end;

function GetSteamLibraries: TArrayOfString;
var
  SteamPath, Line, Value: String;
  Lines: TArrayOfString;
  I, P: Integer;
begin
  SetArrayLength(Result, 0);
  if not RegQueryStringValue(HKCU, 'Software\Valve\Steam', 'SteamPath', SteamPath) then
    if not RegQueryStringValue(HKLM32, 'SOFTWARE\Valve\Steam', 'InstallPath', SteamPath) then
      SteamPath := '';
  if SteamPath = '' then Exit;
  StringChangeEx(SteamPath, '/', '\', True);
  AddLibrary(Result, SteamPath);
  if LoadStringsFromFile(AddBackslash(SteamPath) + 'steamapps\libraryfolders.vdf', Lines) then
    for I := 0 to GetArrayLength(Lines) - 1 do
    begin
      Line := Trim(Lines[I]);
      if Pos('"path"', Lowercase(Line)) = 1 then
      begin
        Value := Trim(Copy(Line, 7, Length(Line)));
        P := Pos('"', Value);
        if P > 0 then
        begin
          Value := Copy(Value, P + 1, Length(Value));
          P := Pos('"', Value);
          if P > 0 then
            AddLibrary(Result, Copy(Value, 1, P - 1));
        end;
      end;
    end;
end;

function FindGame: String;
var
  Libs: TArrayOfString;
  I: Integer;
  Dir: String;
begin
  Result := '';
  Libs := GetSteamLibraries;
  for I := 0 to GetArrayLength(Libs) - 1 do
  begin
    Dir := AddBackslash(Libs[I]) + 'steamapps\common\{#GameFolder}';
    if FileExists(AddBackslash(Dir) + '{#GameExe}') then
    begin
      Result := Dir;
      Exit;
    end;
  end;
end;

{ ---------- 备份与还原 ---------- }

{ 目标位置已有文件、且和我们要装的不同（玩家原有的文件）时才备份 }
procedure BackupIfDifferent(RelPath, NewHash: String);
var
  Target, BackupFile: String;
begin
  Target := AddBackslash(GameDir) + RelPath;
  if not FileExists(Target) then Exit;
  if (NewHash <> '') and (CompareText(GetSHA256OfFile(Target), NewHash) = 0) then Exit;
  BackupFile := ExpandConstant('{app}\backup\') + RelPath;
  if FileExists(BackupFile) then Exit;
  ForceDirectories(ExtractFileDir(BackupFile));
  if FileCopy(Target, BackupFile, True) then
    SetIniString('backup', RelPath, '1', StateFile)
  else
    Log('备份失败: ' + Target);
end;

procedure RestoreBackups(Dir: String);
var
  Lines: TArrayOfString;
  Section, Rel: String;
  I: Integer;
begin
  if not LoadStringsFromFile(StateFile, Lines) then Exit;
  Section := '';
  for I := 0 to GetArrayLength(Lines) - 1 do
  begin
    if Copy(Lines[I], 1, 1) = '[' then
      Section := Lines[I]
    else if (Section = '[backup]') and (Pos('=', Lines[I]) > 1) then
    begin
      Rel := Copy(Lines[I], 1, Pos('=', Lines[I]) - 1);
      if FileExists(ExpandConstant('{app}\backup\') + Rel) then
        FileCopy(ExpandConstant('{app}\backup\') + Rel, AddBackslash(Dir) + Rel, False);
    end;
  end;
end;

{ 装过无名汉化组旧包的玩家：GInput 手柄插件在 Steam 版上会让游戏无声退出，先停用 }
procedure DisableGInput;
var Src: String;
begin
  Src := AddBackslash(GameDir) + '{#GInputAsi}';
  if FileExists(Src) then
    if RenameFile(Src, Src + '.disabled-by-chs') then
      SetIniString('ginput', 'disabled', '1', StateFile);
end;

procedure ReenableGInput(Dir: String);
var Dst: String;
begin
  if GetIniString('ginput', 'disabled', '', StateFile) <> '1' then Exit;
  Dst := AddBackslash(Dir) + '{#GInputAsi}';
  if FileExists(Dst + '.disabled-by-chs') and not FileExists(Dst) then
    RenameFile(Dst + '.disabled-by-chs', Dst);
end;

#if GAME == "VC"
{ ---------- 罪恶都市：640x480 兼容标记（缺少时游戏启动后无声退出） ---------- }

procedure SetCompatFlag;
var ExePath, Old: String;
begin
  ExePath := AddBackslash(GameDir) + '{#GameExe}';
  Old := '';
  if GetIniString('compat', 'had-value', '', StateFile) <> '' then
  begin
    { 重复安装：原值已经记录过，只确保标记存在 }
    if RegQueryStringValue(HKCU, CompatKey, ExePath, Old) and (Pos(CompatFlag, Uppercase(Old)) > 0) then Exit;
    if Old = '' then
      RegWriteStringValue(HKCU, CompatKey, ExePath, '~ ' + CompatFlag)
    else
      RegWriteStringValue(HKCU, CompatKey, ExePath, Old + ' ' + CompatFlag);
    Exit;
  end;
  if RegQueryStringValue(HKCU, CompatKey, ExePath, Old) then
  begin
    SetIniString('compat', 'had-value', '1', StateFile);
    SetIniString('compat', 'old-value', Old, StateFile);
    if Pos(CompatFlag, Uppercase(Old)) = 0 then
      RegWriteStringValue(HKCU, CompatKey, ExePath, Old + ' ' + CompatFlag);
  end
  else
  begin
    SetIniString('compat', 'had-value', '0', StateFile);
    RegWriteStringValue(HKCU, CompatKey, ExePath, '~ ' + CompatFlag);
  end;
end;

procedure RestoreCompatFlag(Dir: String);
var ExePath: String;
begin
  ExePath := AddBackslash(Dir) + '{#GameExe}';
  if GetIniString('compat', 'had-value', '', StateFile) = '1' then
    RegWriteStringValue(HKCU, CompatKey, ExePath, GetIniString('compat', 'old-value', '', StateFile))
  else if GetIniString('compat', 'had-value', '', StateFile) = '0' then
    RegDeleteValue(HKCU, CompatKey, ExePath);
end;
#endif

{ ---------- 向导 ---------- }

procedure InitializeWizard;
begin
  GamePage := CreateInputDirPage(wpWelcome,
    '选择游戏目录',
    '已自动在 Steam 库里查找{#GameFull}。',
    '程序会核对 {#GameExe}，只对受支持的 Steam 原版安装；其他版本不会改动任何文件。',
    False, '');
  GamePage.Add('{#GameName}安装目录（里面有 {#GameExe}）：');
  { 命令行可用 /GAMEDIR="..." 指定目录（静默安装或自动查找失败时用） }
  GamePage.Values[0] := ExpandConstant('{param:GAMEDIR|}');
  if GamePage.Values[0] = '' then
    GamePage.Values[0] := FindGame;

  DownloadPage := CreateDownloadPage('下载汉化数据', '正在从无名汉化组的 GitHub 官方发布页下载并校验汉化数据……', nil);
  DownloadPage.ShowBaseNameInsteadOfUrl := True;
end;

{ 检查目录和 exe 版本；通过返回空串，否则返回原因 }
function ValidateGameDir(Dir: String): String;
begin
  Result := '';
  if (Dir = '') or not FileExists(AddBackslash(Dir) + '{#GameExe}') then
    Result := '没有找到 {#GameExe}。请选择{#GameName}的安装目录。'
  else if CompareText(GetSHA256OfFile(AddBackslash(Dir) + '{#GameExe}'), '{#ExeHash}') <> 0 then
    Result := '{#GameExe} 不是受支持的 Steam 原版（可能是其他版本、重制版或已被修改）。' + #13#10#13#10 +
      '为避免游戏崩溃，本程序不会安装，也不会改动任何文件。';
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var Msg: String;
begin
  Result := True;
  if CurPageID = GamePage.ID then
  begin
    Msg := ValidateGameDir(RemoveBackslashUnlessRoot(Trim(GamePage.Values[0])));
    if Msg <> '' then
    begin
      MsgBox(Msg, mbError, MB_OK);
      Result := False;
    end;
  end;
end;

{ 准备安装：静默安装时也一定会执行。再次核对版本，然后下载并校验汉化数据。返回非空串即中止安装。 }
function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  GameDir := RemoveBackslashUnlessRoot(Trim(GamePage.Values[0]));
  Result := ValidateGameDir(GameDir);
  if Result <> '' then
  begin
    GameDir := '';
    Exit;
  end;

  DownloadPage.Clear;
  DownloadPage.Add('{#ZipUrl}', '{#ZipName}', '{#ZipHash}');
  DownloadPage.Show;
  try
    try
      DownloadPage.Download;
      ExtractArchive(ExpandConstant('{tmp}\{#ZipName}'), ExpandConstant('{tmp}\zip'), '', True, nil);
      if not DirExists(ExpandConstant('{tmp}\zip\{#DataDir}')) then
        Result := '汉化数据包里没有 {#DataDir} 文件夹，可能是官方发布页的文件有变化。';
    except
      if DownloadPage.AbortedByUser then
        Result := '已取消下载。'
      else
        Result := '下载或解压汉化数据失败：' + DownloadPage.LastBaseNameOrUrl + ' ' + GetExceptionMessage + #13#10 +
          '请检查网络（需要能访问 github.com）后重试。';
    end;
  finally
    DownloadPage.Hide;
  end;
  if Result <> '' then GameDir := '';
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
  begin
    ForceDirectories(ExpandConstant('{app}'));
    SetIniString('paths', 'game', GameDir, StateFile);
    BackupIfDifferent('dinput8.dll', '{#H_DINPUT8}');
#if GAME == "VC"
    BackupIfDifferent('ddraw.dll', '{#H_DDRAW}');
    BackupIfDifferent('SilentPatchVC.asi', '{#H_SPVC}');
    BackupIfDifferent('wm_vcchs.asi', '{#H_WMVC}');
    BackupIfDifferent('wm_vcchs\wm_vcchs.gxt', GetSHA256OfFile(ExpandConstant('{tmp}\zip\wm_vcchs\wm_vcchs.gxt')));
    BackupIfDifferent('wm_vcchs\wm_vcchs.txd', GetSHA256OfFile(ExpandConstant('{tmp}\zip\wm_vcchs\wm_vcchs.txd')));
    BackupIfDifferent('wm_vcchs\wm_vcchs.dat', GetSHA256OfFile(ExpandConstant('{tmp}\zip\wm_vcchs\wm_vcchs.dat')));
#else
    BackupIfDifferent('SilentPatchSA.asi', '{#H_SPSA}');
    BackupIfDifferent('wm_sachs.asi', '{#H_WMSA}');
    BackupIfDifferent('wm_sachs\wm_sachs.gxt', GetSHA256OfFile(ExpandConstant('{tmp}\zip\wm_sachs\wm_sachs.gxt')));
    BackupIfDifferent('wm_sachs\wm_sachs.png', GetSHA256OfFile(ExpandConstant('{tmp}\zip\wm_sachs\wm_sachs.png')));
#endif
    DisableGInput;
  end;
#if GAME == "VC"
  if CurStep = ssPostInstall then
    SetCompatFlag;
#endif
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var Dir: String;
begin
  if CurUninstallStep = usPostUninstall then
  begin
    Dir := GetIniString('paths', 'game', '', StateFile);
    if Dir <> '' then
    begin
      RestoreBackups(Dir);
      ReenableGInput(Dir);
#if GAME == "VC"
      RestoreCompatFlag(Dir);
#endif
    end;
    DelTree(ExpandConstant('{app}\backup'), True, True, True);
    DeleteFile(StateFile);
    RemoveDir(ExpandConstant('{app}'));
    RemoveDir(ExtractFileDir(ExpandConstant('{app}')));
  end;
end;
