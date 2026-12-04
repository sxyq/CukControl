using System.Text.Json.Serialization;

namespace CuktechTray;

internal sealed class DeviceProfile
{
    public string Mac { get; set; } = "";
    public string TokenHex { get; set; } = "";
    public string Name { get; set; } = "";
    public bool Enabled { get; set; } = true;
    public bool PanelPinned { get; set; }
    public int PanelX { get; set; } = int.MinValue;
    public int PanelY { get; set; } = int.MinValue;
    public bool PanelAlwaysOnTop { get; set; }
    public int ChartSeconds { get; set; } = 60;
    public List<TimerRule> Timers { get; set; } = new();

    internal static string NormalizeMac(string mac) => mac.Trim().Replace('-', ':').Replace('.', ':').ToLowerInvariant();

    [JsonIgnore] public string Id => NormalizeMac(Mac);
    [JsonIgnore] public bool IsComplete => Id.Split(':') is { Length: 6 } parts
        && parts.All(p => p.Length == 2 && p.All(Uri.IsHexDigit))
        && TokenHex.Length == 24 && TokenHex.All(Uri.IsHexDigit);
    [JsonIgnore] public string DisplayName => !string.IsNullOrWhiteSpace(Name) ? Name.Trim()
        : (Id.Length >= 5 ? "10 号 Ultra · " + Id[^5..].Replace(":", "").ToUpperInvariant() : "酷态科 10 号 Ultra");
}
