void Cleanup() {
    Events::Hooks::Stop();
    Events::Intercepts::Stop();
    Events::ML::Stop();

    Patches::Stop();

    Sounds::RestoreAll();
}

void Desync() {
    if (g_desync) {
        return;
    }

    g_desync = true;
    LogTrace("Ghostie is now controlling ghost playback", "Desync");
}

string FormatHexUint(const uint u) {
    return Text::Format("0x%x", u);
}

void InitAsync() {
    // const string funcName = "InitAsync";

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

    Meta::StartWithRunContext(Meta::RunContext::BeforeScripts, Loops::CheckBackToMainMenu);
    startnew(Loops::HideFade);
    startnew(Loops::LoopDesyncedGhosts);
    startnew(Loops::SetGhostsStartTime);
    startnew(Loops::SetPhysicsTime);
    startnew(Loops::WheelInteractionsPatch);
}

void LogError(const string&in msg, const string&in funcName = "") {
    error((funcName.Length == 0 ? "" : "[" + funcName + "] ") + msg);
}

void LogPrint(const string&in msg, const string&in funcName = "") {
    print((funcName.Length == 0 ? "" : "[" + funcName + "] ") + msg);
}

void LogTrace(const string&in msg, const string&in funcName = "") {
    trace((funcName.Length == 0 ? "" : "[" + funcName + "] ") + msg);
}

void LogWarn(const string&in msg, const string&in funcName = "") {
    warn((funcName.Length == 0 ? "" : "[" + funcName + "] ") + msg);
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
