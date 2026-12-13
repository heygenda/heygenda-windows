using System.Windows;
using System.Windows.Automation;
using System.Windows.Controls;
using System.Windows.Documents;

namespace HeyGenda.App.Controls;

/// <summary>
/// The Todelora wordmark (D-029, D-040, AL1-SPEC-0028): live text, never an image. "Tode" in the primary text brush,
/// "lora" in the accent-text brush (<c>BlueBrush</c>, design token <c>link</c>: #55569E light, #BEBFF2 dark) of the
/// current theme, semibold, non-italic. One label with the accessible name "Todelora". Compact chrome shows only this
/// wordmark; the bird stays for the app icon and the welcome and About pages.
/// </summary>
public sealed class Wordmark : TextBlock
{
    public const string AccessibleName = "Todelora";

    public Wordmark()
    {
        FontWeight = FontWeights.SemiBold;
        FontStyle = FontStyles.Normal;
        VerticalAlignment = VerticalAlignment.Center;
        Focusable = false;
        IsHitTestVisible = false;
        var primary = new Run("Tode");
        primary.SetResourceReference(TextElement.ForegroundProperty, "TextBrush");
        var accent = new Run("lora");
        accent.SetResourceReference(TextElement.ForegroundProperty, "BlueBrush");
        Inlines.Add(primary);
        Inlines.Add(accent);
        AutomationProperties.SetName(this, AccessibleName);
    }
}
