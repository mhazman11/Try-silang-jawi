param([string]$Masuk, [string]$Keluar)
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class Lutsinar {
  public static void Buat(string masuk, string keluar) {
    Bitmap src = new Bitmap(masuk);
    int w = src.Width, h = src.Height;
    Bitmap bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    using (Graphics g = Graphics.FromImage(bmp)) g.DrawImage(src, 0, 0, w, h);
    src.Dispose();
    BitmapData d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
    byte[] px = new byte[d.Stride * h];
    Marshal.Copy(d.Scan0, px, 0, px.Length);
    bool[] latar = new bool[w * h];
    Queue<int> q = new Queue<int>();
    Func<int, bool> cerah = i => {
      int o = (i / w) * d.Stride + (i % w) * 4;
      int b = px[o], gg = px[o + 1], r = px[o + 2];
      int mn = Math.Min(r, Math.Min(gg, b)), mx = Math.Max(r, Math.Max(gg, b));
      return mn >= 200 && mx - mn < 22;
    };
    for (int x = 0; x < w; x++) { q.Enqueue(x); q.Enqueue((h - 1) * w + x); }
    for (int y = 0; y < h; y++) { q.Enqueue(y * w); q.Enqueue(y * w + w - 1); }
    while (q.Count > 0) {
      int i = q.Dequeue();
      if (latar[i] || !cerah(i)) continue;
      latar[i] = true;
      int x = i % w, y = i / w;
      if (x > 0) q.Enqueue(i - 1);
      if (x < w - 1) q.Enqueue(i + 1);
      if (y > 0) q.Enqueue(i - w);
      if (y < h - 1) q.Enqueue(i + w);
    }
    for (int i = 0; i < w * h; i++) {
      if (!latar[i]) continue;
      int o = (i / w) * d.Stride + (i % w) * 4;
      int mn = Math.Min(px[o + 2], Math.Min(px[o + 1], px[o]));
      // Latar asal ~248 jadi lutsinar; cahaya putih lembut di sekeliling dikekalkan separa.
      int a = (int)Math.Round((246 - mn) * 255.0 / 46.0);
      if (a < 0) a = 0; if (a > 255) a = 255;
      px[o] = 255; px[o + 1] = 255; px[o + 2] = 255; px[o + 3] = (byte)a;
    }
    Marshal.Copy(px, 0, d.Scan0, px.Length);
    bmp.UnlockBits(d);
    bmp.Save(keluar, ImageFormat.Png);
    bmp.Dispose();
  }
}
"@
[Lutsinar]::Buat($Masuk, $Keluar)
'siap'
