param(
  [string]$Root = "<repo>/focustrail_flutter",
  [string]$Out  = "<repo>/output/covers_contact.jpg",
  [int]$Cols = 6,
  [int]$CellW = 200,
  [int]$CellH = 250
)
Add-Type -AssemblyName System.Drawing
$paths = Get-ChildItem (Join-Path $Root "assets/images") -Filter "route_cover_*.jpg" | Sort-Object Name | ForEach-Object { $_.FullName }
$n = $paths.Count
$rows = [math]::Ceiling($n / $Cols)
$bmp = New-Object System.Drawing.Bitmap ($Cols * $CellW), ($rows * $CellH)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::White)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$cellRatio = $CellW / $CellH
for ($i = 0; $i -lt $n; $i++) {
  $img = [System.Drawing.Image]::FromFile($paths[$i])
  $sr = $img.Width / $img.Height
  if ($sr -gt $cellRatio) { $ch = $img.Height; $cw = [int]($img.Height * $cellRatio) } else { $cw = $img.Width; $ch = [int]($img.Width / $cellRatio) }
  $sx = [int](($img.Width - $cw) / 2); $sy = [int](($img.Height - $ch) / 2)
  $col = $i % $Cols; $row = [math]::Floor($i / $Cols)
  $dst = New-Object System.Drawing.Rectangle ($col * $CellW), ($row * $CellH), $CellW, $CellH
  $src = New-Object System.Drawing.Rectangle $sx, $sy, $cw, $ch
  $g.DrawImage($img, $dst, $src, [System.Drawing.GraphicsUnit]::Pixel)
  $img.Dispose()
}
$enc = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters 1
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, 85L)
$bmp.Save($Out, $enc, $ep)
$g.Dispose(); $bmp.Dispose()
Write-Output ("saved " + $Out + " : " + $n + " images, " + $Cols + " x " + $rows)