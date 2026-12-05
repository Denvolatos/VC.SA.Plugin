<#
  从源码构建两个汉化插件和两个安装程序。

  需要：
    - Visual Studio 2022 生成工具（"使用 C++ 的桌面开发"，含 CMake 与 Ninja）
    - Inno Setup 6.5 或更新版本
    - git，以及能访问 github.com 的网络

  用法（在仓库根目录）：
    git submodule update --init
    powershell -ExecutionPolicy Bypass -File installer\build.ps1

  输出：installer\output\GTA-VC-Steam-Chinese-Setup-<版本>.exe、GTA-SA-Steam-Chinese-Setup-<版本>.exe

  第三方运行库（Ultimate ASI Loader、SilentPatch）不放在仓库里：本脚本从各自的 GitHub 官方发布页
  下载，核对 SHA256 后打包进安装程序。汉化文本与字库也不放在仓库里：由安装程序在安装时从
  无名汉化组官方发布页下载并核对。
#>
$ErrorActionPreference = 'Stop'
$Root      = Split-Path -Parent $PSScriptRoot
$Installer = $PSScriptRoot
$Work      = Join-Path $Root 'out\deps'
$Payload   = Join-Path $Installer 'payload'

# ---------- 第三方文件：来源与 SHA256（与 GitHub 发布页公布的值一致） ----------
$Deps = @(
  @{ Url = 'https://github.com/ThirteenAG/Ultimate-ASI-Loader/releases/download/v10.1.2/Ultimate-ASI-Loader-NoPDB.zip'
     Sha = 'bdb9563b806f213c4d350a1445808f17c8e5aacfa84fa35603add5404571d425'
     Take = @{ 'dinput8.dll' = 'common\dinput8.dll' } },
  @{ Url = 'https://github.com/CookiePLMonster/SilentPatch/releases/download/1.1-BUILD34.1-SA/SilentPatchDDraw.zip'
     Sha = 'e41b3b84dc185789884588af56c9916d223c527fb495e355435e2e8e263f84e0'
     Take = @{ 'ddraw.dll' = 'vc\ddraw.dll' } },
  @{ Url = 'https://github.com/CookiePLMonster/SilentPatch/releases/download/1.1-BUILD34.1-SA/SilentPatchVC.zip'
     Sha = '37189b72835316ac1d20d13e686d5fe986ffde51755de5d730ba5795378840ab'
     Take = @{ 'SilentPatchVC.asi' = 'vc\SilentPatchVC.asi'; 'SilentPatchVC.ini' = 'vc\SilentPatchVC.ini' } },
  @{ Url = 'https://github.com/CookiePLMonster/SilentPatch/releases/download/1.1-BUILD34.1-SA/SilentPatchSA.zip'
     Sha = '0837bbdc0548a4a952f924adefd2bb6eacc866407f153844fe1f56995668c42c'
     Take = @{ 'SilentPatchSA.asi' = 'sa\SilentPatchSA.asi'; 'SilentPatchSA.ini' = 'sa\SilentPatchSA.ini' } }
)
# utfcpp（header-only）固定到已测试的提交
$UtfcppRepo   = 'https://github.com/nemtrif/utfcpp.git'
$UtfcppCommit = 'e8d9f678e249b8553a168c5b3656231745428a33'

function Get-Tool([string[]]$Candidates, [string]$Name) {
  foreach ($c in $Candidates) { if ($c -and (Test-Path $c)) { return $c } }
  throw "找不到 $Name。请先安装后再运行。"
}

New-Item -ItemType Directory -Force $Work, "$Payload\common", "$Payload\vc", "$Payload\sa" | Out-Null

# ---------- 1. 下载并核对第三方文件 ----------
foreach ($d in $Deps) {
  $zip = Join-Path $Work (Split-Path $d.Url -Leaf)
  if (-not (Test-Path $zip) -or (Get-FileHash $zip -Algorithm SHA256).Hash -ne $d.Sha.ToUpper()) {
    Write-Host "下载 $($d.Url)"
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest $d.Url -OutFile $zip -UseBasicParsing
  }
  if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $d.Sha.ToUpper()) { throw "SHA256 不符：$zip" }
  $x = "$zip.x"; if (Test-Path $x) { Remove-Item $x -Recurse -Force }
  Expand-Archive $zip $x
  foreach ($k in $d.Take.Keys) {
    $src = Get-ChildItem $x -Recurse -File -Filter $k | Select-Object -First 1
    if (-not $src) { throw "$zip 里没有 $k" }
    Copy-Item $src.FullName (Join-Path $Payload $d.Take[$k]) -Force
  }
}

# ---------- 2. 编译两个插件（x86 Release） ----------
$Utf = Join-Path $Work 'utfcpp'
if (-not (Test-Path "$Utf\.git")) { git clone -q $UtfcppRepo $Utf }
git -C $Utf checkout -q $UtfcppCommit
$UtfCfg = Join-Path $Work 'utf8cpp-config'
New-Item -ItemType Directory -Force $UtfCfg | Out-Null
$inc = ("$Utf\source").Replace('\', '/')
@"
add_library(utf8cpp::utf8cpp INTERFACE IMPORTED)
set_target_properties(utf8cpp::utf8cpp PROPERTIES INTERFACE_INCLUDE_DIRECTORIES "$inc")
add_library(utf8::cpp ALIAS utf8cpp::utf8cpp)
"@ | Set-Content "$UtfCfg\utf8cppConfig.cmake" -Encoding ASCII

$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (-not $vs) { throw '找不到 Visual Studio 2022 的 C++ 生成工具。' }
$cmakeBin = "$vs\Common7\IDE\CommonExtensions\Microsoft\CMake"
$cfgDir   = $UtfCfg.Replace('\', '/')
$bat = @"
@call "$vs\VC\Auxiliary\Build\vcvarsall.bat" x86 >nul || exit /b 1
set PATH=$cmakeBin\CMake\bin;$cmakeBin\Ninja;%PATH%
cd /d "$Root"
cmake -S . -B out\x86 -G "Ninja Multi-Config" -DCMAKE_C_COMPILER=cl.exe -DCMAKE_CXX_COMPILER=cl.exe -DCMAKE_CXX_STANDARD=23 -Dutf8cpp_DIR=$cfgDir || exit /b 2
cmake --build out\x86 --config Release --target wm_vcchs wm_sachs || exit /b 3
"@
$batFile = Join-Path $Work 'build-plugins.cmd'
Set-Content $batFile $bat -Encoding Default
cmd /c "`"$batFile`""
if ($LASTEXITCODE -ne 0) { throw "插件编译失败（$LASTEXITCODE）" }
Copy-Item "$Root\out\x86\wm_vcchs\Release\wm_vcchs.asi" "$Payload\vc\" -Force
Copy-Item "$Root\out\x86\wm_sachs\Release\wm_sachs.asi" "$Payload\sa\" -Force

# ---------- 3. 生成附带文件的 SHA256，编译两个安装程序 ----------
$h = { param($p) (Get-FileHash (Join-Path $Payload $p) -Algorithm SHA256).Hash.ToLower() }
@(
  '; 由 build.ps1 生成：随安装包附带文件的 SHA256',
  "#define H_DINPUT8 `"$(& $h 'common\dinput8.dll')`"",
  "#define H_DDRAW `"$(& $h 'vc\ddraw.dll')`"",
  "#define H_SPVC `"$(& $h 'vc\SilentPatchVC.asi')`"",
  "#define H_WMVC `"$(& $h 'vc\wm_vcchs.asi')`"",
  "#define H_SPSA `"$(& $h 'sa\SilentPatchSA.asi')`"",
  "#define H_WMSA `"$(& $h 'sa\wm_sachs.asi')`""
) | Set-Content "$Installer\payload_hashes.iss" -Encoding UTF8

$iscc = Get-Tool @("$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe", "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe") 'Inno Setup 6（ISCC.exe）'
Push-Location $Installer
try {
  foreach ($g in 'VC', 'SA') {
    & $iscc /Qp "/DGAME=$g" GTA-CHS-Setup.iss
    if ($LASTEXITCODE -ne 0) { throw "安装程序编译失败：$g" }
  }
} finally { Pop-Location }

Get-ChildItem "$Installer\output\*.exe" | ForEach-Object {
  '{0}  {1}' -f (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower(), $_.Name
}
