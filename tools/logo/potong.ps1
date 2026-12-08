param([string]$Dir, [int]$X = 22, [int]$Y = 0, [int]$W = 492, [int]$Hs = 533)
Add-Type -AssemblyName System.Drawing
$src = [System.Drawing.Image]::FromFile((Join-Path $Dir 'asal.png'))
$H = [Math]::Min($Hs, $src.Height - $Y)
# Warna latar asal (sudut kiri atas imej) supaya sambungan tidak kelihatan.
$sb = New-Object System.Drawing.Bitmap($src)
$bg = $sb.GetPixel(4, 4)
"latar: $($bg.R),$($bg.G),$($bg.B)"

function SegiBulat($x, $y, $w, $h, $r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = $r * 2
  $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $p.CloseFigure(); return $p
}

function Lukis($mod, $fail) {
  $S = 1024
  $bmp = New-Object System.Drawing.Bitmap($S, $S, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
  $g.Clear([System.Drawing.Color]::Transparent)
  if ($mod -eq 'bulat') { $latar = SegiBulat 24 24 976 976 220 } else { $latar = SegiBulat 0 0 $S $S 1 }
  $g.FillPath((New-Object System.Drawing.SolidBrush($bg)), $latar)
  $isi = 900
  if ($mod -eq 'bulat') { $isi = 860 }
  if ($mod -eq 'maskable') { $isi = 720 }
  $lw = [int]($isi * $W / $H)
  $ox = [int](($S - $lw) / 2); $oy = [int](($S - $isi) / 2)
  $g.SetClip($latar)
  $g.DrawImage($src, (New-Object System.Drawing.Rectangle($ox, $oy, $lw, $isi)), (New-Object System.Drawing.Rectangle($X, $Y, $W, $H)), 'Pixel')
  $g.ResetClip()
  if ($mod -eq 'bulat') { $g.DrawPath((New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(60, 29, 43, 58), 6)), $latar) }
  $g.Dispose()
  $bmp.Save($fail, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
}
Lukis 'bulat' (Join-Path $Dir 'logo_bulat.png')
Lukis 'penuh' (Join-Path $Dir 'logo_penuh.png')
Lukis 'maskable' (Join-Path $Dir 'logo_maskable.png')
$src.Dispose(); $sb.Dispose()
'siap'
