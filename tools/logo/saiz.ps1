param([string]$Logo, [string]$Projek)
Add-Type -AssemblyName System.Drawing

function Saiz($src, $n, $fail, [switch]$TanpaAlfa) {
  $img = [System.Drawing.Image]::FromFile($src)
  $fmt = [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
  if ($TanpaAlfa) { $fmt = [System.Drawing.Imaging.PixelFormat]::Format24bppRgb }
  $bmp = New-Object System.Drawing.Bitmap($n, $n, $fmt)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = 'HighQualityBicubic'
  $g.SmoothingMode = 'AntiAlias'
  $g.PixelOffsetMode = 'HighQuality'
  if ($TanpaAlfa) { $g.Clear([System.Drawing.ColorTranslator]::FromHtml('#1E6B45')) } else { $g.Clear([System.Drawing.Color]::Transparent) }
  $g.DrawImage($img, 0, 0, $n, $n)
  $g.Dispose(); $img.Dispose()
  $bmp.Save($fail, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}

$bulat = Join-Path $Logo 'logo_bulat.png'
$penuh = Join-Path $Logo 'logo_penuh.png'
$mask = Join-Path $Logo 'logo_maskable.png'

# Android
$res = Join-Path $Projek 'android\app\src\main\res'
@{ 'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192 }.GetEnumerator() | ForEach-Object {
  Saiz $bulat $_.Value (Join-Path $res "mipmap-$($_.Key)\ic_launcher.png")
}

# iOS (tanpa lutsinar, segi empat penuh)
$ios = Join-Path $Projek 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
$senarai = @{
  'Icon-App-20x20@1x.png' = 20; 'Icon-App-20x20@2x.png' = 40; 'Icon-App-20x20@3x.png' = 60;
  'Icon-App-29x29@1x.png' = 29; 'Icon-App-29x29@2x.png' = 58; 'Icon-App-29x29@3x.png' = 87;
  'Icon-App-40x40@1x.png' = 40; 'Icon-App-40x40@2x.png' = 80; 'Icon-App-40x40@3x.png' = 120;
  'Icon-App-60x60@2x.png' = 120; 'Icon-App-60x60@3x.png' = 180;
  'Icon-App-76x76@1x.png' = 76; 'Icon-App-76x76@2x.png' = 152;
  'Icon-App-83.5x83.5@2x.png' = 167; 'Icon-App-1024x1024@1x.png' = 1024
}
foreach ($k in $senarai.Keys) { Saiz $penuh $senarai[$k] (Join-Path $ios $k) -TanpaAlfa }

# Web
$web = Join-Path $Projek 'web'
Saiz $bulat 32 (Join-Path $web 'favicon.png')
Saiz $bulat 192 (Join-Path $web 'icons\Icon-192.png')
Saiz $bulat 512 (Join-Path $web 'icons\Icon-512.png')
Saiz $mask 192 (Join-Path $web 'icons\Icon-maskable-192.png')
Saiz $mask 512 (Join-Path $web 'icons\Icon-maskable-512.png')

# Windows .ico (PNG di dalam ICO: 16, 24, 32, 48, 64, 256)
$saizIco = @(16, 24, 32, 48, 64, 256)
$data = @()
foreach ($n in $saizIco) {
  $tmp = Join-Path $Logo "ico_$n.png"
  Saiz $bulat $n $tmp
  $data += , [System.IO.File]::ReadAllBytes($tmp)
}
$ms = New-Object System.IO.MemoryStream
$bw = New-Object System.IO.BinaryWriter($ms)
$bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]$saizIco.Count)
$ofset = 6 + 16 * $saizIco.Count
for ($i = 0; $i -lt $saizIco.Count; $i++) {
  $n = $saizIco[$i]; $b = if ($n -ge 256) { 0 } else { $n }
  $bw.Write([byte]$b); $bw.Write([byte]$b); $bw.Write([byte]0); $bw.Write([byte]0)
  $bw.Write([UInt16]1); $bw.Write([UInt16]32)
  $bw.Write([UInt32]$data[$i].Length); $bw.Write([UInt32]$ofset)
  $ofset += $data[$i].Length
}
foreach ($d in $data) { $bw.Write($d) }
$bw.Flush()
[System.IO.File]::WriteAllBytes((Join-Path $Projek 'windows\runner\resources\app_icon.ico'), $ms.ToArray())
'siap'
