using System.Globalization;
using System.Text.Json.Serialization;

namespace CuktechTray;

internal sealed class TimerRule
{
    public string Kind { get; set; } = "after";
    public int Minutes { get; set; } = 30;
    public string AtLocal { get; set; } = "22:00";
    public bool Daily { get; set; }
    public int Port { get; set; } = -1;
    public long CreatedUnix { get; set; }
    public long DueUnix { get; set; }
    public long LastFireUnix { get; set; }
    internal (DateTimeOffset Due, DateTimeOffset Deadline)? Waiting { get; set; }

    [JsonIgnore] public bool Repeats => Kind == "clock" && Daily;
    [JsonIgnore] public string WhatLabel => Port == -1 ? "关全部口" : "关 " + Snapshot.PortNames[Port];
    [JsonIgnore] public string WhenLabel => Repeats ? "每天 " + AtLocal
        : (Occurrence(DateTimeOffset.Now)?.ToLocalTime().ToString("MM-dd HH:mm") ?? "时间无效");

    public static bool TryClock(string text, out TimeOnly clock)
        => TimeOnly.TryParseExact(text, "HH:mm", CultureInfo.InvariantCulture, DateTimeStyles.None, out clock);

    public static DateTimeOffset NextClock(DateTimeOffset now, TimeOnly clock)
    {
        var date = now.LocalDateTime.Date;
        var due = At(date, clock);
        return due > now ? due : At(date.AddDays(1), clock);
    }

    public DateTimeOffset? Occurrence(DateTimeOffset now)
    {
        if (Port is < -1 or > 3) return null;
        var created = DateTimeOffset.FromUnixTimeSeconds(CreatedUnix);
        if (Kind == "after" && Minutes is >= 1 and <= 1440)
            return DueUnix > 0 ? DateTimeOffset.FromUnixTimeSeconds(DueUnix) : created.AddMinutes(Minutes);
        if (Kind != "clock" || !TryClock(AtLocal, out var clock)) return null;
        if (!Repeats)
            return DueUnix > 0 ? DateTimeOffset.FromUnixTimeSeconds(DueUnix) : NextClock(created, clock);

        var date = now.LocalDateTime.Date;
        var due = At(date, clock);
        if (due > now) due = At(date.AddDays(-1), clock);
        return due > created && due.ToUnixTimeSeconds() > LastFireUnix ? due : null;
    }

    private static DateTimeOffset At(DateTime date, TimeOnly clock)
        => new(date.Add(clock.ToTimeSpan()), TimeZoneInfo.Local.GetUtcOffset(date.Add(clock.ToTimeSpan())));
}
