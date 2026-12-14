using System.Windows;
using System.Windows.Automation;
using System.Windows.Automation.Peers;
using System.Windows.Documents;
using System.Windows.Media;

namespace HeyGenda.App.Controls;

/// <summary>
/// The Todelora wordmark (D-046, AL1-SPEC-0028 V04): live lowercase text "todelora", never an image. "tode" in the
/// primary text brush, "lora" in <c>WordmarkAccentBrush</c> (design token <c>wordmark-accent</c>: #2468B5 light,
/// #69A9EE dark) of the current theme; bundled Manrope SemiBold (600), upright, letter spacing -0.035em, line height
/// 1.1. WPF text has no letter spacing, so the control draws the two parts as glyph runs with the tracking applied to
/// each advance. One element with the accessible name "Todelora"; the colored parts are not separate accessibility
/// nodes. Compact chrome shows only this wordmark; the leaves stay for the app icon and the welcome and About pages.
/// </summary>
public sealed class Wordmark : FrameworkElement
{
    public const string AccessibleName = "Todelora";
    public const string Primary = "tode";
    public const string Accent = "lora";
    public const double LetterSpacingEm = -0.035;
    public const double LineHeight = 1.1;

    /// <summary>The bundled Manrope family (Assets/Fonts, SIL OFL 1.1), Segoe UI when a glyph is missing.</summary>
    public static readonly FontFamily Family = new(new Uri("pack://application:,,,/"), "./Assets/Fonts/#Manrope, Segoe UI");

    public static readonly DependencyProperty FontSizeProperty = TextElement.FontSizeProperty.AddOwner(typeof(Wordmark),
        new FrameworkPropertyMetadata(16.0, FrameworkPropertyMetadataOptions.AffectsMeasure | FrameworkPropertyMetadataOptions.AffectsRender));

    public static readonly DependencyProperty PrimaryBrushProperty = DependencyProperty.Register(nameof(PrimaryBrush), typeof(Brush),
        typeof(Wordmark), new FrameworkPropertyMetadata(null, FrameworkPropertyMetadataOptions.AffectsRender));

    public static readonly DependencyProperty AccentBrushProperty = DependencyProperty.Register(nameof(AccentBrush), typeof(Brush),
        typeof(Wordmark), new FrameworkPropertyMetadata(null, FrameworkPropertyMetadataOptions.AffectsRender));

    public double FontSize { get => (double)GetValue(FontSizeProperty); set => SetValue(FontSizeProperty, value); }
    public Brush? PrimaryBrush { get => (Brush?)GetValue(PrimaryBrushProperty); set => SetValue(PrimaryBrushProperty, value); }
    public Brush? AccentBrush { get => (Brush?)GetValue(AccentBrushProperty); set => SetValue(AccentBrushProperty, value); }

    public FontWeight FontWeight => FontWeights.SemiBold;
    public FontStyle FontStyle => FontStyles.Normal;
    public string Text => Primary + Accent;

    public Wordmark()
    {
        VerticalAlignment = VerticalAlignment.Center;
        Focusable = false;
        IsHitTestVisible = false;
        SetResourceReference(PrimaryBrushProperty, "TextBrush");
        SetResourceReference(AccentBrushProperty, "WordmarkAccentBrush");
        AutomationProperties.SetName(this, AccessibleName);
    }

    /// <summary>The Manrope SemiBold glyphs, or Segoe UI SemiBold if the bundled font cannot be read.</summary>
    public static GlyphTypeface Glyphs()
    {
        foreach (var family in new[] { Family, new FontFamily("Segoe UI") })
        {
            if (new Typeface(family, FontStyles.Normal, FontWeights.SemiBold, FontStretches.Normal).TryGetGlyphTypeface(out var glyphs))
                return glyphs;
        }
        throw new InvalidOperationException("No font for the wordmark");
    }

    private (double width, double height, double baseline) Metrics(GlyphTypeface glyphs)
    {
        var size = FontSize;
        var width = Text.Sum(c => glyphs.AdvanceWidths[glyphs.CharacterToGlyphMap[c]] * size + LetterSpacingEm * size);
        var height = LineHeight * size;
        var baseline = (height - glyphs.Height * size) / 2 + glyphs.Baseline * size;
        return (Math.Max(0, width), height, baseline);
    }

    protected override Size MeasureOverride(Size availableSize)
    {
        var (width, height, _) = Metrics(Glyphs());
        return new Size(width, height);
    }

    protected override void OnRender(DrawingContext drawingContext)
    {
        var glyphs = Glyphs();
        var (_, _, baseline) = Metrics(glyphs);
        var dpi = VisualTreeHelper.GetDpi(this).PixelsPerDip;
        var x = 0.0;
        foreach (var (part, brush) in new[] { (Primary, PrimaryBrush), (Accent, AccentBrush) })
        {
            var indices = part.Select(c => glyphs.CharacterToGlyphMap[c]).ToList();
            var advances = indices.Select(g => glyphs.AdvanceWidths[g] * FontSize + LetterSpacingEm * FontSize).ToList();
            var run = new GlyphRun(glyphs, 0, false, FontSize, (float)dpi, indices, new Point(x, baseline), advances,
                null, part.ToCharArray(), null, null, null, null);
            if (brush is not null) drawingContext.DrawGlyphRun(brush, run);
            x += advances.Sum();
        }
    }

    protected override AutomationPeer OnCreateAutomationPeer() => new WordmarkPeer(this);

    private sealed class WordmarkPeer(Wordmark owner) : FrameworkElementAutomationPeer(owner)
    {
        protected override AutomationControlType GetAutomationControlTypeCore() => AutomationControlType.Text;
        protected override string GetClassNameCore() => nameof(Wordmark);
        protected override string GetNameCore() => AccessibleName;
        protected override bool IsContentElementCore() => true;
    }
}
