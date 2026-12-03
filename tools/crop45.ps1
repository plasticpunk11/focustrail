param(
  [Parameter(Mandatory=$true)][string]$In,
  [Parameter(Mandatory=$true)][string]$Out,
  [int]$W = 1080,
  [int]$H = 1350
)
Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Image]::FromFile($In)
$srcRatio = $img.Width / $img.Height
$dstRatio = $W / $H
if ($srcRatio -gt $dstRatio) {
  $cropH = $img.Height
  $cropW = [int]($img.Height * $dstRatio)
} else {
  $cropW = $img.Width
  $cropH = [int]($img.Width / $dstRatio)
}
$srcX = [int](($img.Width - $cropW) / 2)
$srcY = [int](($img.Height - $cropH) / 2)
$bmp = New-Object System.Drawing.Bitmap $W, $H
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$dst = New-Object System.Drawing.Rectangle 0, 0, $W, $H
$src = New-Object System.Drawing.Rectangle $srcX, $srcY, $cropW, $cropH
$g.DrawImage($img, $dst, $src, [System.Drawing.GraphicsUnit]::Pixel)
$enc = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters 1
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, 88L)
$bmp.Save($Out, $enc, $ep)
$g.Dispose(); $bmp.Dispose(); $img.Dispose()
Write-Output ("saved " + $Out + " (" + $W + "x" + $H + ") from " + $In)