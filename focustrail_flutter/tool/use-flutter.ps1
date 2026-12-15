# 项目内固定 Flutter SDK（3.47.9）。
#
# 用法（PowerShell，必须 dot-source，前面的点不能省）：
#   . .\tool\use-flutter.ps1
#   flutter --version
#
# 只打印 SDK 的 bin 目录（供 use-flutter.cmd 调用）：
#   .\tool\use-flutter.ps1 -PrintBin
#
# 其他机器可通过环境变量覆盖默认路径：
#   $env:FOCUSTRAIL_FLUTTER_SDK = 'D:\path\to\flutter-3.47.9'

param(
    [switch]$PrintBin
)

$ErrorActionPreference = 'Stop'
$expectedVersion = '3.47.9'

$candidates = @()
if ($env:FOCUSTRAIL_FLUTTER_SDK) {
    $candidates += $env:FOCUSTRAIL_FLUTTER_SDK
}
$candidates += @(
    'D:\flutter-3.47.9',
    (Join-Path $env:USERPROFILE 'flutter-3.47.9'),
    'C:\flutter-3.47.9'
)

$sdk = $null
foreach ($candidate in $candidates) {
    if ([string]::IsNullOrWhiteSpace($candidate)) { continue }
    if (Test-Path (Join-Path $candidate 'bin\flutter.bat')) {
        $sdk = (Resolve-Path $candidate).Path
        break
    }
}

if (-not $sdk) {
    throw "[flutter] 未找到 Flutter $expectedVersion SDK。请设置 FOCUSTRAIL_FLUTTER_SDK 指向 SDK 根目录。"
}

$versionJson = Join-Path $sdk 'bin\cache\flutter.version.json'
if (-not (Test-Path $versionJson)) {
    throw "[flutter] 缺少 $versionJson，无法校验版本；请先完整安装并运行一次该 SDK。"
}

$actualVersion = (Get-Content $versionJson -Raw | ConvertFrom-Json).frameworkVersion
if ($actualVersion -notlike "$expectedVersion*") {
    throw "[flutter] SDK 版本不匹配：期望 $expectedVersion，实际 $actualVersion（$sdk）。"
}

$flutterBin = Join-Path $sdk 'bin'
if ($PrintBin) {
    Write-Output $flutterBin
    return
}

# 前置到 PATH；保留其他 SDK 条目，但本项目窗口内优先使用 3.47.9。
$pathParts = @($env:Path -split ';' | Where-Object { $_ -and $_ -ne $flutterBin })
$env:Path = (@($flutterBin) + $pathParts) -join ';'
$env:FOCUSTRAIL_FLUTTER_SDK = $sdk

Write-Host "[flutter] 已固定：$actualVersion" -ForegroundColor Green
Write-Host "[flutter] SDK：$sdk"
Write-Host "[flutter] flutter：$((Get-Command flutter.bat -ErrorAction SilentlyContinue).Source)"
