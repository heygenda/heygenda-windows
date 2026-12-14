# Renders the Todelora setup wizard images from leaves-1024.png (heygenda-strategy 04-design/brand/generated/symbol/
# todelora-symbol-1024.png, D-046) and the bundled Manrope (src/HeyGenda.App/Assets/Fonts, SIL OFL 1.1).
# Output: wizard-<w>.bmp (Welcome/Finish side panel) and small-<s>.bmp (page header), one per Windows DPI scale,
# plus docs/images/heygenda-banner.png for the README.
# Run with Windows PowerShell:  powershell -NoProfile -ExecutionPolicy Bypass -File installer\branding\make-branding.ps1
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;

public static class HeyGendaBranding
{
    static Color C(int rgb) { return Color.FromArgb((rgb >> 16) & 255, (rgb >> 8) & 255, rgb & 255); }

    static Graphics Prepare(Bitmap bmp)
    {
        Graphics g = Graphics.FromImage(bmp);
        g.SmoothingMode = SmoothingMode.AntiAlias;
        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
        g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
        return g;
    }

    // The lowercase two-tone wordmark (D-046): "tode" in the light theme's primary text (#23374B), "lora" in its
    // wordmark-accent (#2468B5); Manrope SemiBold, letter spacing -0.035em (drawn glyph by glyph). Draws from (x, y),
    // or centered on x when center is true.
    static float Width(Graphics g, Font font, string text, StringFormat f)
    {
        float w = 0;
        foreach (char c in text) w += g.MeasureString(c.ToString(), font, PointF.Empty, f).Width - 0.035f * font.Size;
        return w;
    }

    static float Draw(Graphics g, Font font, string text, Brush brush, float x, float y, StringFormat f)
    {
        foreach (char c in text)
        {
            g.DrawString(c.ToString(), font, brush, x, y, f);
            x += g.MeasureString(c.ToString(), font, PointF.Empty, f).Width - 0.035f * font.Size;
        }
        return x;
    }

    static void Wordmark(Graphics g, Font font, float x, float y, bool center)
    {
        StringFormat f = (StringFormat)StringFormat.GenericTypographic.Clone();
        f.FormatFlags |= StringFormatFlags.MeasureTrailingSpaces;
        if (center) x -= (Width(g, font, "tode", f) + Width(g, font, "lora", f)) / 2f;
        using (SolidBrush text = new SolidBrush(C(0x23374B)))
        using (SolidBrush accent = new SolidBrush(C(0x2468B5)))
            Draw(g, font, "lora", accent, Draw(g, font, "tode", text, x, y, f), y, f);
    }

    // Side panel shown on the Welcome and Finish pages (base size 164 x 314): the leaves and the wordmark on the page
    // color (#F5F8FB), no gradient, glow or decoration (D-046).
    public static void Wizard(string leavesPath, FontFamily family, string outPath, int w, int h)
    {
        float s = w / 164f;
        using (Bitmap leaves = new Bitmap(leavesPath))
        using (Bitmap bmp = new Bitmap(w, h, PixelFormat.Format24bppRgb))
        using (Graphics g = Prepare(bmp))
        {
            g.Clear(C(0xF5F8FB));
            float bs = 104 * s;
            g.DrawImage(leaves, (w - bs) / 2f, 44 * s, bs, bs);
            StringFormat center = new StringFormat();
            center.Alignment = StringAlignment.Center;
            using (Font title = new Font(family, 26 * s, FontStyle.Regular, GraphicsUnit.Pixel))
                Wordmark(g, title, w / 2f, 158 * s, true);
            using (Font tag = new Font(family, 10.5f * s, FontStyle.Regular, GraphicsUnit.Pixel))
            using (SolidBrush mb = new SolidBrush(C(0x52687B)))
                g.DrawString("To-do " + (char)0xB7 + " Calendar " + (char)0xB7 + " Mail", tag, mb, new RectangleF(0, 196 * s, w, 18 * s), center);
            bmp.Save(outPath, ImageFormat.Bmp);
        }
    }

    // Header image on the inner pages (base size 55 x 55): the leaves on white, matching the header panel.
    public static void Small(string leavesPath, string outPath, int size)
    {
        using (Bitmap leaves = new Bitmap(leavesPath))
        using (Bitmap bmp = new Bitmap(size, size, PixelFormat.Format24bppRgb))
        using (Graphics g = Prepare(bmp))
        {
            g.Clear(Color.White);
            float pad = size * 0.06f;
            g.DrawImage(leaves, pad, pad, size - 2 * pad, size - 2 * pad);
            bmp.Save(outPath, ImageFormat.Bmp);
        }
    }

    // README banner (1280 x 400 PNG): the leaves, the wordmark and the tagline on the page color.
    public static void Banner(string leavesPath, FontFamily family, FontFamily regular, string outPath)
    {
        int w = 1280, h = 400;
        using (Bitmap leaves = new Bitmap(leavesPath))
        using (Bitmap bmp = new Bitmap(w, h, PixelFormat.Format24bppRgb))
        using (Graphics g = Prepare(bmp))
        {
            g.Clear(C(0xF5F8FB));
            g.DrawImage(leaves, 110, 50, 300, 300);
            using (Font title = new Font(family, 112, FontStyle.Regular, GraphicsUnit.Pixel))
                Wordmark(g, title, 470, 92, false);
            using (Font tag = new Font(regular, 32, FontStyle.Regular, GraphicsUnit.Pixel))
            using (SolidBrush mb = new SolidBrush(C(0x52687B)))
                g.DrawString("Your everyday tasks, simply organized. On Windows.", tag, mb, 466, 246);
            bmp.Save(outPath, ImageFormat.Png);
        }
    }
}
"@
$here = $PSScriptRoot
$leaves = Join-Path $here "leaves-1024.png"
# The README banner belongs to the repository's docs folder: installer\branding -> repository root.
$repoRoot = Split-Path -Parent (Split-Path -Parent $here)
$fonts = New-Object System.Drawing.Text.PrivateFontCollection
$fonts.AddFontFile((Join-Path $repoRoot "src\HeyGenda.App\Assets\Fonts\Manrope-SemiBold.ttf"))
$fonts.AddFontFile((Join-Path $repoRoot "src\HeyGenda.App\Assets\Fonts\Manrope-Regular.ttf"))
$semibold = $fonts.Families | Where-Object { $_.Name -eq "Manrope SemiBold" } | Select-Object -First 1
$regular = $fonts.Families | Where-Object { $_.Name -eq "Manrope" } | Select-Object -First 1
if (-not $semibold -or -not $regular) { throw "Manrope not loaded: $($fonts.Families | ForEach-Object { $_.Name })" }
$docsImages = Join-Path $repoRoot "docs\images"
[HeyGendaBranding]::Banner($leaves, $semibold, $regular, (Join-Path $docsImages "heygenda-banner.png"))
$scales = 100, 125, 150, 175, 200, 225, 250
foreach ($p in $scales) {
    $w = [int][math]::Round(164 * $p / 100); $h = [int][math]::Round(314 * $p / 100); $sm = [int][math]::Round(55 * $p / 100)
    [HeyGendaBranding]::Wizard($leaves, $semibold, (Join-Path $here "wizard-$w.bmp"), $w, $h)
    [HeyGendaBranding]::Small($leaves, (Join-Path $here "small-$sm.bmp"), $sm)
}
Get-ChildItem $here -Filter *.bmp | ForEach-Object { $_.Name }
