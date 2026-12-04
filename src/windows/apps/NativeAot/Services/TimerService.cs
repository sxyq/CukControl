namespace CuktechTray;

internal sealed class TimerService(Settings settings, Action<string, string> notify)
{
    private static readonly TimeSpan Window = TimeSpan.FromMinutes(5);
    private static readonly TimeSpan CatchUp = TimeSpan.FromHours(2);
    private sealed record Run(TimerRule[] Rules, DateTimeOffset Due, DateTimeOffset Deadline, CancellationTokenSource Cancel,
        Task<DeviceClient.ControlResult> Task);

    private readonly Dictionary<DeviceProfile, Run> _runs = new();
    private long _nextTick;

    public void Tick(Func<DeviceProfile, DeviceClient?> clientFor)
    {
        long tick = Environment.TickCount64;
        if (tick < _nextTick) return;
        _nextTick = tick + 1000;
        var now = DateTimeOffset.Now;
        foreach (var device in settings.Devices)
        {
            if (_runs.TryGetValue(device, out var run))
            {
                if (!run.Task.IsCompleted)
                {
                    if (now >= run.Deadline) run.Cancel.Cancel();
                    continue;
                }

                _runs.Remove(device);
                run.Cancel.Dispose();
                var result = run.Task.GetAwaiter().GetResult();
                if (!result.CanRetry || now >= run.Deadline)
                    foreach (var rule in run.Rules)
                        Finish(device, rule, run.Due, result.Ok ? "已执行" : "未完成", result.Error);
                continue;
            }

            var client = clientFor(device);
            var dueRules = new List<(TimerRule Rule, DateTimeOffset Due, DateTimeOffset Deadline)>();
            foreach (var rule in device.Timers.ToArray())
            {
                if (rule.Occurrence(now) is not { } due || due > now) continue;
                var latest = due + CatchUp;
                if (rule.Waiting is not { } waiting || waiting.Due != due)
                    rule.Waiting = (due, now + Window < latest ? now + Window : latest);
                var deadline = rule.Waiting.Value.Deadline;
                if (!device.Enabled || now >= deadline)
                {
                    Finish(device, rule, due, "已跳过",
                        !device.Enabled ? "设备已停用" : now >= latest ? "已超过补执行时限" : "等待连接超时");
                    continue;
                }
                dueRules.Add((rule, due, deadline));
            }

            if (client is not { IsReady: true } || dueRules.Count == 0) continue;
            var first = dueRules.Min(item => item.Due);
            var batch = dueRules.Where(item => item.Due == first).ToArray();
            var rules = batch.Select(item => item.Rule).ToArray();
            uint ports = 0;
            foreach (var rule in rules) ports |= rule.Port == -1 ? 0x0fu : 1u << rule.Port;
            var runDeadline = batch.Min(item => item.Deadline);
            var cancel = new CancellationTokenSource(runDeadline - now);
            _runs.Add(device, new Run(rules, first, runDeadline, cancel,
                client.RunShutdownAsync(ports, runDeadline, cancel.Token)));
        }
    }

    public bool Cancel(DeviceProfile device, TimerRule rule)
    {
        int index = device.Timers.IndexOf(rule);
        if (index < 0) return true;
        device.Timers.RemoveAt(index);
        if (!settings.Save())
        {
            device.Timers.Insert(index, rule);
            return false;
        }
        if (_runs.TryGetValue(device, out var run) && run.Rules.Contains(rule)) Stop(device);
        return true;
    }

    public void Stop(DeviceProfile device, bool skipOccurrence = false)
    {
        if (!_runs.Remove(device, out var run)) return;
        run.Cancel.Cancel();
        run.Cancel.Dispose();
        if (skipOccurrence)
            foreach (var rule in run.Rules)
                Finish(device, rule, run.Due, "已跳过", device.Enabled ? "连接中断，实际状态未知" : "设备已停用");
    }

    private void Finish(DeviceProfile device, TimerRule rule, DateTimeOffset due, string status, string detail)
    {
        rule.Waiting = null;
        if (rule.Repeats) rule.LastFireUnix = due.ToUnixTimeSeconds();
        else device.Timers.Remove(rule);
        settings.Save();

        string message = device.DisplayName + " · " + rule.WhatLabel
            + (detail.Length == 0 ? "" : "：" + detail);
        LogSink.Write("[timer] " + (status.Length == 0 ? "跳过" : status) + " " + message);
        if (status.Length != 0) notify("本机定时关闭" + status, message);
    }
}
