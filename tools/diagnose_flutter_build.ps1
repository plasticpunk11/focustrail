# 运行 Flutter 构建并采样 Java/Dart 内存、系统可用内存和页面文件。
# 用法：powershell -ExecutionPolicy Bypass -File tools/diagnose_flutter_build.ps1 [-TimeoutSeconds 900] [-TargetPlatform android-arm64]
param(
  [int]$TimeoutSeconds = 900,
  [string]$TargetPlatform = ''
)

$FlutterArgs = @('build', 'apk', '--debug', '--no-pub')
if (-not [string]::IsNullOrWhiteSpace($TargetPlatform)) {
  $FlutterArgs += @('--target-platform', $TargetPlatform)
}

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$projectDir = Join-Path $repoRoot 'focustrail_flutter'
$flutterBat = Join-Path $env:FLUTTER_HOME 'bin\flutter.bat'
if (-not (Test-Path $flutterBat)) {
  throw "找不到 Flutter：$flutterBat"
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$stdoutPath = Join-Path $env:TEMP "focustrail-flutter-$stamp.out.log"
$stderrPath = Join-Path $env:TEMP "focustrail-flutter-$stamp.err.log"
$watch = [Diagnostics.Stopwatch]::StartNew()
$minFreePhysicalMb = [int]::MaxValue
$minFreeCommitMb = [int]::MaxValue
$maxPageFileUsedMb = 0
$maxToolWorkingSetMb = 0
$maxJavaWorkingSetMb = 0
$maxDartWorkingSetMb = 0
$sampleCount = 0
$timedOut = $false

$process = Start-Process -FilePath $flutterBat `
  -ArgumentList $FlutterArgs `
  -WorkingDirectory $projectDir `
  -RedirectStandardOutput $stdoutPath `
  -RedirectStandardError $stderrPath `
  -PassThru
$null = $process.Handle

try {
  while (-not $process.WaitForExit(1000)) {
    $sampleCount++
    $os = Get-CimInstance Win32_OperatingSystem
    $freePhysicalMb = [int]($os.FreePhysicalMemory / 1024)
    $freeCommitMb = [int]($os.FreeVirtualMemory / 1024)
    $minFreePhysicalMb = [Math]::Min($minFreePhysicalMb, $freePhysicalMb)
    $minFreeCommitMb = [Math]::Min($minFreeCommitMb, $freeCommitMb)

    $pageFile = Get-CimInstance Win32_PageFileUsage | Select-Object -First 1
    if ($null -ne $pageFile) {
      $maxPageFileUsedMb = [Math]::Max($maxPageFileUsedMb, [int]$pageFile.CurrentUsage)
    }

    $java = @(Get-Process -Name java -ErrorAction SilentlyContinue)
    $dart = @(Get-Process -Name dart,dartvm -ErrorAction SilentlyContinue)
    $javaMb = if ($java.Count) { [int](($java | Measure-Object WorkingSet64 -Sum).Sum / 1MB) } else { 0 }
    $dartMb = if ($dart.Count) { [int](($dart | Measure-Object WorkingSet64 -Sum).Sum / 1MB) } else { 0 }
    $maxJavaWorkingSetMb = [Math]::Max($maxJavaWorkingSetMb, $javaMb)
    $maxDartWorkingSetMb = [Math]::Max($maxDartWorkingSetMb, $dartMb)
    $maxToolWorkingSetMb = [Math]::Max($maxToolWorkingSetMb, $javaMb + $dartMb)

    if ($watch.Elapsed.TotalSeconds -ge $TimeoutSeconds) {
      $timedOut = $true
      $process.Kill($true)
      break
    }
  }
}
finally {
  $watch.Stop()
  if (-not $process.HasExited) {
    $process.Kill($true)
  }
  $process.Refresh()
}

$summary = [ordered]@{
  command = "flutter $($FlutterArgs -join ' ')"
  exitCode = $process.ExitCode
  timedOut = $timedOut
  elapsedSeconds = [Math]::Round($watch.Elapsed.TotalSeconds, 1)
  sampleCount = $sampleCount
  totalPhysicalMemoryMb = [int]((Get-CimInstance Win32_OperatingSystem).TotalVisibleMemorySize / 1024)
  minFreePhysicalMemoryMb = $minFreePhysicalMb
  minFreeCommitMemoryMb = $minFreeCommitMb
  maxPageFileUsedMb = $maxPageFileUsedMb
  maxJavaWorkingSetMb = $maxJavaWorkingSetMb
  maxDartWorkingSetMb = $maxDartWorkingSetMb
  maxToolWorkingSetMb = $maxToolWorkingSetMb
  stdoutLog = $stdoutPath
  stderrLog = $stderrPath
}

$summary | ConvertTo-Json | Write-Output
Write-Output '--- STDOUT (tail) ---'
if (Test-Path $stdoutPath) { Get-Content $stdoutPath -Tail 60 -Encoding UTF8 }
Write-Output '--- STDERR (tail) ---'
if (Test-Path $stderrPath) { Get-Content $stderrPath -Tail 60 -Encoding UTF8 }

if ($timedOut) { exit 124 }
exit $process.ExitCode
