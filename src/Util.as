void Cleanup() {
    const string funcName = "Cleanup";

    LogInfo("", funcName);

    Events::Hooks::Stop();
    Events::Intercepts::Stop();
    Events::ML::Stop();

    Patches::Stop();

    Sounds::Restore();

    LogInfo("done", funcName);
}

string DebugTimestamp() {
    if (S_LogLevel < LogLevel::Debug) {
        return "";
    }

    return "[n" + Time::Now + " f" + Time::FrameCount + "] ";
}

void Desync() {
    if (g_desync) {
        return;
    }

    g_desync = true;
    LogInfo("Ghostie is now controlling ghost playback", "Desync");
}

string FormatHexUint(const uint u) {
    return Text::Format("0x%x", u);
}

string FormatLog(const string&in msg, const string&in funcName = "") {
    return DebugTimestamp() + (funcName.Length == 0 ? "" : "[" + funcName + "] ") + msg;
}

void InitAsync() {
    const string funcName = "InitAsync";

    LogInfo("", funcName);

    Safety::Reset();
    Safety::CheckAsync();
    if (Safety::safe) {
        Safety::runAnyway = false;
        S_OverrideVersion = "";
    }

    if (false
        or !Safety::ShouldRun()
        or !Permissions::PlayRecords()
        or !Permissions::ViewRecords()
        or !Sounds::Init()
    ) {
        g_run = false;
        return;
    }

    g_run = true;

    Events::Hooks::updateGPSClipTime.Start();
    Events::Intercepts::Start();
    Events::ML::Start();
    Loops::Start();

    LogInfo("done", funcName);
}

void LogDebug(const string&in msg, const string&in funcName = "") {
    if (S_LogLevel >= LogLevel::Debug) {
        trace("[d] " + FormatLog(msg, funcName));
    }
}

void LogError(const string&in msg, const string&in funcName = "") {
    error("[e] " + FormatLog(msg, funcName));
}

void LogInfo(const string&in msg, const string&in funcName = "") {
    if (S_LogLevel >= LogLevel::Info) {
        print("[i] " + FormatLog(msg, funcName));
    }
}

void LogTrace(const string&in msg, const string&in funcName = "") {
    if (S_LogLevel >= LogLevel::Trace) {
        trace("[t] " + FormatLog(msg, funcName));
    }
}

void LogWarning(const string&in msg, const string&in funcName = "") {
    if (S_LogLevel >= LogLevel::Warning) {
        warn("[w] " + FormatLog(msg, funcName));
    }
}

float mstos(const uint ms) {
    return float(ms) * 0.001f;
}

bool SpectatingGhost() {
    auto App = cast<CTrackMania>(GetApp());

    return true
        and App.PlaygroundScript !is null
        and App.PlaygroundScript.UIManager !is null
        and App.PlaygroundScript.UIManager.UIAll !is null
        and App.PlaygroundScript.UIManager.UIAll.ForceSpectator
    ;
}

uint stoms(const float s) {
    return uint(s * 1000.0f);
}
