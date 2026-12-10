# Ikon aplikasi: lambang SilangJawi (tanpa kotak putih) di atas latar turquoise.
# Android guna ikon adaptif (latar warna + lapisan depan) supaya pelancar tidak
# meletakkan ikon dalam bulatan putih.
param([string]$Projek = 'C:\silangjawi')
Add-Type -AssemblyName System.Drawing

$turquoise = [System.Drawing.ColorTranslator]::FromHtml('#2EC4C0')
$logo = [System.Drawing.Bitmap]::FromFile((Join-Path $Projek 'assets\images\logo_silangjawi.png'))

# 1. Asingkan lambang: komponen bersambung dari pusat lambang (tulisan terpisah),
#    kemudian buang sisa putih di tepi (isian dari kawasan lutsinar).
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class Lambang {
  public static Bitmap Asing(Bitmap src, int lebar) {
    int w = lebar, h = src.Height;
    var b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    using (var g = Graphics.FromImage(b)) g.DrawImage(src, new Rectangle(0,0,w,h), new Rectangle(0,0,w,h), GraphicsUnit.Pixel);
    var d = b.LockBits(new Rectangle(0,0,w,h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
    int s = d.Stride; var a = new byte[s*h]; Marshal.Copy(d.Scan0, a, 0, a.Length);
    Func<int,int> A = i => a[(i/w)*s+(i%w)*4+3];
    Func<int,bool> putih = i => { int o=(i/w)*s+(i%w)*4; int mn=Math.Min(a[o],Math.Min(a[o+1],a[o+2])), mx=Math.Max(a[o],Math.Max(a[o+1],a[o+2])); return mn>190 && mx-mn<45; };
    // Komponen bersambung dari pusat lambang.
    var simpan = new bool[w*h];
    for (int i=0;i<w*h;i++) { int x=i%w, y=i/w, o=y*s+x*4; if (A(i) <= 8) continue;
      int mx=Math.Max(a[o],Math.Max(a[o+1],a[o+2])), mn=Math.Min(a[o],Math.Min(a[o+1],a[o+2]));
      // Kanan x=505: hanya lengkung emas di atas (buang huruf "S" biru gelap & garis bawah).
      simpan[i] = x < 505 || (y < 300 && mx > 120 && mx - mn > 70); }
    // Sisa putih bersambung dengan luar.
    var buang = new bool[w*h];
    for (int i=0;i<w*h;i++) if (!simpan[i]) { buang[i]=true; }
    var q2 = new Queue<int>(); for (int i=0;i<w*h;i++) if (buang[i]) q2.Enqueue(i);
    while (q2.Count>0) { int i=q2.Dequeue(); int x=i%w,y=i/w;
      foreach (int j in new[]{ x>0?i-1:-1, x<w-1?i+1:-1, y>0?i-w:-1, y<h-1?i+w:-1 }) {
        if (j<0 || buang[j]) continue; if (putih(j)) { buang[j]=true; q2.Enqueue(j); } } }
    // Cahaya putih terkepung dalam lengkung emas kiri bawah (luar petak huruf).
    var q3 = new Queue<int>();
    for (int y=365;y<415;y++) for (int x=45;x<135;x++) { int i=y*w+x; if (!buang[i] && putih(i)) { buang[i]=true; q3.Enqueue(i); } }
    while (q3.Count>0) { int i=q3.Dequeue(); int x=i%w,y=i/w;
      foreach (int j in new[]{ x>0?i-1:-1, x<w-1?i+1:-1, y>0?i-w:-1, y<h-1?i+w:-1 }) {
        if (j<0 || buang[j]) continue; if (putih(j)) { buang[j]=true; q3.Enqueue(j); } } }
    for (int i=0;i<w*h;i++) { int o=(i/w)*s+(i%w)*4; if (buang[i]) { a[o+3]=0; continue; }
      int x=i%w,y=i/w; bool tepi=(x>0&&buang[i-1])||(x<w-1&&buang[i+1])||(y>0&&buang[i-w])||(y<h-1&&buang[i+w]);
      if (tepi) { int mn=Math.Min(a[o],Math.Min(a[o+1],a[o+2])); if (mn>150) a[o+3]=(byte)Math.Min(a[o+3], Math.Max(0,(255-mn)*4)); } }
    Marshal.Copy(a, 0, d.Scan0, a.Length); b.UnlockBits(d); return b;
  }
  public static Rectangle Kotak(Bitmap b) {
    int x0=b.Width,y0=b.Height,x1=0,y1=0;
    for (int y=0;y<b.Height;y++) for (int x=0;x<b.Width;x++) if (b.GetPixel(x,y).A>20){ if(x<x0)x0=x; if(x>x1)x1=x; if(y<y0)y0=y; if(y>y1)y1=y; }
    return Rectangle.FromLTRB(x0,y0,x1+1,y1+1);
  }
}
"@
$lambang = [Lambang]::Asing($logo, 620)
$kotak = [Lambang]::Kotak($lambang)
"lambang: $kotak"
$lambang.Save((Join-Path $Projek 'tools\logo\lambang_lutsinar.png'), [System.Drawing.Imaging.ImageFormat]::Png)

# Lukis lambang di tengah kanvas n x n, mengisi $isi daripada sisi (latar: $warna atau lutsinar).
function Lukis($n, $isi, $warna, $fail, [switch]$Bucu, [switch]$TanpaAlfa) {
  $fmt = if ($TanpaAlfa) { [System.Drawing.Imaging.PixelFormat]::Format24bppRgb } else { [System.Drawing.Imaging.PixelFormat]::Format32bppArgb }
  $bmp = New-Object System.Drawing.Bitmap($n, $n, $fmt)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
  $g.Clear([System.Drawing.Color]::Transparent)
  if ($warna) {
    $berus = New-Object System.Drawing.SolidBrush($warna)
    if ($Bucu) {
      $r = [int]($n * 0.22); $p = New-Object System.Drawing.Drawing2D.GraphicsPath
      $p.AddArc(0, 0, $r, $r, 180, 90); $p.AddArc($n - $r, 0, $r, $r, 270, 90)
      $p.AddArc($n - $r, $n - $r, $r, $r, 0, 90); $p.AddArc(0, $n - $r, $r, $r, 90, 90); $p.CloseFigure()
      $g.FillPath($berus, $p)
    } else { $g.FillRectangle($berus, 0, 0, $n, $n) }
  }
  # Tengahkan pada pusat salib petak huruf (bukan kotak lambang yang condong ke bintang kanan atas).
  $px = 273.5; $py = 286.0; $sx = 2 * [Math]::Max([Math]::Max($px - $kotak.Left, $kotak.Right - $px), [Math]::Max($py - $kotak.Top, $kotak.Bottom - $py))
  $s = $n * $isi / $sx
  $w = $kotak.Width * $s; $h = $kotak.Height * $s
  $g.DrawImage($lambang, [System.Drawing.RectangleF]::new($n / 2 - ($px - $kotak.Left) * $s, $n / 2 - ($py - $kotak.Top) * $s, $w, $h), $kotak, 'Pixel')
  $g.Dispose(); $bmp.Save($fail, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
}

# 2. Android: ikon lama (segi empat penuh) + ikon adaptif (lapisan depan lutsinar 108dp).
$res = Join-Path $Projek 'android\app\src\main\res'
$dpi = [ordered]@{ 'mdpi' = 1.0; 'hdpi' = 1.5; 'xhdpi' = 2.0; 'xxhdpi' = 3.0; 'xxxhdpi' = 4.0 }
foreach ($k in $dpi.Keys) {
  Lukis ([int](48 * $dpi[$k])) 0.8 $turquoise (Join-Path $res "mipmap-$k\ic_launcher.png")
  Lukis ([int](108 * $dpi[$k])) 0.56 $null (Join-Path $res "mipmap-$k\ic_launcher_foreground.png")
}
New-Item -ItemType Directory -Force (Join-Path $res 'mipmap-anydpi-v26') | Out-Null
@'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
'@ | ForEach-Object { [IO.File]::WriteAllText((Join-Path $res 'mipmap-anydpi-v26\ic_launcher.xml'), $_) }
@'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#2EC4C0</color>
</resources>
'@ | ForEach-Object { [IO.File]::WriteAllText((Join-Path $res 'values\ic_launcher_background.xml'), $_) }

# 3. iOS (segi empat penuh tanpa alfa).
$ios = Join-Path $Projek 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
if (Test-Path $ios) {
  Get-ChildItem $ios -Filter 'Icon-App-*.png' | ForEach-Object {
    $n = ([System.Drawing.Image]::FromFile($_.FullName)); $sz = $n.Width; $n.Dispose()
    Lukis $sz 0.8 $turquoise $_.FullName -TanpaAlfa
  }
}

# 4. Web.
$web = Join-Path $Projek 'web'
Lukis 32 0.9 $turquoise (Join-Path $web 'favicon.png') -Bucu
Lukis 192 0.8 $turquoise (Join-Path $web 'icons\Icon-192.png') -Bucu
Lukis 512 0.8 $turquoise (Join-Path $web 'icons\Icon-512.png') -Bucu
Lukis 192 0.66 $turquoise (Join-Path $web 'icons\Icon-maskable-192.png')
Lukis 512 0.66 $turquoise (Join-Path $web 'icons\Icon-maskable-512.png')
Lukis 1024 0.8 $turquoise (Join-Path $Projek 'tools\logo\ikon_turquoise_1024.png') -Bucu

# 5. Windows .ico.
$saizIco = @(16, 24, 32, 48, 64, 256); $data = @()
$tmpDir = [System.IO.Path]::GetTempPath()
foreach ($n in $saizIco) { $tmp = Join-Path $tmpDir "sj_ico_$n.png"; Lukis $n 0.86 $turquoise $tmp -Bucu; $data += , [System.IO.File]::ReadAllBytes($tmp) }
$ms = New-Object System.IO.MemoryStream; $bw = New-Object System.IO.BinaryWriter($ms)
$bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]$saizIco.Count)
$ofset = 6 + 16 * $saizIco.Count
for ($i = 0; $i -lt $saizIco.Count; $i++) {
  $n = $saizIco[$i]; $b = if ($n -ge 256) { 0 } else { $n }
  $bw.Write([byte]$b); $bw.Write([byte]$b); $bw.Write([byte]0); $bw.Write([byte]0)
  $bw.Write([UInt16]1); $bw.Write([UInt16]32); $bw.Write([UInt32]$data[$i].Length); $bw.Write([UInt32]$ofset)
  $ofset += $data[$i].Length
}
foreach ($d in $data) { $bw.Write($d) }
$bw.Flush()
[System.IO.File]::WriteAllBytes((Join-Path $Projek 'windows\runner\resources\app_icon.ico'), $ms.ToArray())
$logo.Dispose(); $lambang.Dispose()
'siap'
