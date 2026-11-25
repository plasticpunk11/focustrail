# Generates FocusTrail splash artwork (transparent PNG marks).
# Run from focustrail_flutter: powershell -ExecutionPolicy Bypass -File ../tools/generate_splash_art.ps1

param(
  [string]$OutDir = (Join-Path $PSScriptRoot '..\focustrail_flutter\assets\branding')
)

Add-Type -AssemblyName System.Drawing

function New-FocusTrailMark {
  param(
    [int]$Size,
    [double]$ContentScale,
    [string]$Path
  )

  $bmp = New-Object System.Drawing.Bitmap $Size, $Size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.Clear([System.Drawing.Color]::Transparent)

  $scale = ($Size * $ContentScale) / 512.0
  $offset = $Size / 2.0
  $g.TranslateTransform($offset, $offset)
  $g.ScaleTransform($scale, $scale)
  $g.TranslateTransform(-256, -256)

  $white = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 245, 245, 243)), 22
  $white.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $white.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $white.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round

  $ghost = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(80, 245, 245, 243)), 12
  $ghost.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $ghost.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $ghost.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round

  $trail = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(230, 56, 189, 248)), 9
  $trail.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $trail.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $trail.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dot
  $trail.DashCap = [System.Drawing.Drawing2D.DashCap]::Round

  # Background ridge
  $ghostPoints = @(
    (New-Object System.Drawing.PointF 70, 350),
    (New-Object System.Drawing.PointF 176, 258),
    (New-Object System.Drawing.PointF 250, 326),
    (New-Object System.Drawing.PointF 318, 270),
    (New-Object System.Drawing.PointF 446, 350)
  )
  $g.DrawLines($ghost, $ghostPoints)

  # Main ridge
  $ridgePoints = @(
    (New-Object System.Drawing.PointF 28, 396),
    (New-Object System.Drawing.PointF 150, 196),
    (New-Object System.Drawing.PointF 244, 336),
    (New-Object System.Drawing.PointF 330, 248),
    (New-Object System.Drawing.PointF 486, 396)
  )
  $g.DrawLines($white, $ridgePoints)

  # Winding trail from the base to the right peak
  $curve = New-Object System.Drawing.Drawing2D.GraphicsPath
  $curve.AddBezier(248, 466, 338, 424, 190, 360, 330, 248)
  $g.DrawPath($trail, $curve)
  $curve.Dispose()

  # Sun
  $sunBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 245, 158, 11))
  $g.FillEllipse($sunBrush, 344, 96, 78, 78)

  $sunBrush.Dispose()
  $trail.Dispose()
  $ghost.Dispose()
  $white.Dispose()
  $g.Dispose()

  $bmp.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
New-FocusTrailMark -Size 512 -ContentScale 0.82 -Path (Join-Path $OutDir 'splash_mark.png')
New-FocusTrailMark -Size 960 -ContentScale 0.58 -Path (Join-Path $OutDir 'splash_mark_android12.png')

Write-Output "Splash artwork written to $OutDir"