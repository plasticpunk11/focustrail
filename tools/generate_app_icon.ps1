# Generate FocusTrail app icons (1024 master -> Android mipmap-* + iOS AppIcon.appiconset).
# Usage (repo root): powershell -ExecutionPolicy Bypass -File tools/generate_app_icon.ps1
param(
    [string]$FlutterRoot = (Join-Path $PSScriptRoot '..\focustrail_flutter')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function Color([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }

$size = 1024
$bmp = New-Object System.Drawing.Bitmap($size, $size)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

# Paper background
$g.Clear((Color '#F6F6F4'))

# Warm sun
$sunBrush = New-Object System.Drawing.SolidBrush((Color '#E8A87C'))
$g.FillEllipse($sunBrush, 660, 170, 210, 210)

# Back mountain (mid green)
$backBrush = New-Object System.Drawing.SolidBrush((Color '#3F6B52'))
$backPts = @(
    (New-Object System.Drawing.PointF(0, 1024)),
    (New-Object System.Drawing.PointF(260, 480)),
    (New-Object System.Drawing.PointF(460, 720)),
    (New-Object System.Drawing.PointF(620, 520)),
    (New-Object System.Drawing.PointF(1024, 1024))
)
$g.FillPolygon($backBrush, $backPts)

# Front mountain (deep ink green)
$frontBrush = New-Object System.Drawing.SolidBrush((Color '#1E3A2F'))
$frontPts = @(
    (New-Object System.Drawing.PointF(0, 1024)),
    (New-Object System.Drawing.PointF(420, 400)),
    (New-Object System.Drawing.PointF(640, 700)),
    (New-Object System.Drawing.PointF(800, 580)),
    (New-Object System.Drawing.PointF(1024, 1024))
)
$g.FillPolygon($frontBrush, $frontPts)

# Summit flag
$flagPen = New-Object System.Drawing.Pen((Color '#1E3A2F'), 18)
$flagPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$flagPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$g.DrawLine($flagPen, 420, 400, 420, 290)
$flagBrush = New-Object System.Drawing.SolidBrush((Color '#E8A87C'))
$flagPts = @(
    (New-Object System.Drawing.PointF(420, 290)),
    (New-Object System.Drawing.PointF(510, 325)),
    (New-Object System.Drawing.PointF(420, 360))
)
$g.FillPolygon($flagBrush, $flagPts)

# Winding trail (paper color)
$trailPen = New-Object System.Drawing.Pen((Color '#F6F6F4'), 52)
$trailPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$trailPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$trailPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$trailPts = @(
    (New-Object System.Drawing.PointF(540, 1000)),
    (New-Object System.Drawing.PointF(450, 860)),
    (New-Object System.Drawing.PointF(620, 750)),
    (New-Object System.Drawing.PointF(480, 630)),
    (New-Object System.Drawing.PointF(560, 520)),
    (New-Object System.Drawing.PointF(430, 430))
)
$g.DrawCurve($trailPen, $trailPts, 0.5)

$g.Dispose()

function Save-Resized([System.Drawing.Bitmap]$source, [int]$px, [string]$path) {
    $out = New-Object System.Drawing.Bitmap($px, $px)
    $og = [System.Drawing.Graphics]::FromImage($out)
    $og.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $og.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $og.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $og.DrawImage($source, 0, 0, $px, $px)
    $og.Dispose()
    $out.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $out.Dispose()
}

# Android mipmap
$androidSizes = @{
    'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192
}
foreach ($density in $androidSizes.Keys) {
    $dir = Join-Path $FlutterRoot "android\app\src\main\res\mipmap-$density"
    if (Test-Path $dir) {
        Save-Resized $bmp $androidSizes[$density] (Join-Path $dir 'ic_launcher.png')
    }
}

# iOS AppIcon (filename / size / scale from Contents.json)
$iconSet = Join-Path $FlutterRoot 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
$contents = Get-Content (Join-Path $iconSet 'Contents.json') -Raw | ConvertFrom-Json
$done = @{}
foreach ($img in $contents.images) {
    if (-not $img.filename -or $done.ContainsKey($img.filename)) { continue }
    $done[$img.filename] = $true
    $base = [double]($img.size.Split('x')[0])
    $scale = [double]($img.scale.TrimEnd('x'))
    $px = [int][math]::Round($base * $scale)
    Save-Resized $bmp $px (Join-Path $iconSet $img.filename)
}

$bmp.Dispose()
Write-Host "[icon] generated Android mipmap-* and iOS AppIcon ($($done.Count) iOS sizes)"
