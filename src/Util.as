void Cleanup() {
    Events::Hooks::Stop();
    Events::Intercepts::Stop();
    Events::ML::Stop();
}

void InitAsync() {
    // const string funcName = "InitAsync";

    Safety::Reset();
    Safety::CheckAsync();
    if (Safety::safe) {
        Safety::runAnyway = false;
        S_OverrideVersion = "";
    }

    if (!(g_run = Safety::ShouldRun())) {
        return;
    }

    Events::Hooks::Start();
    Events::Intercepts::Start();
    Events::ML::Start();
    startnew(Loops::RemoveFadeOut);
    Meta::StartWithRunContext(Meta::RunContext::BeforeScripts, Loops::BeforeScripts);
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

bool ViewingGhost() {
    return CurrentEffects::StatusViewMode() == CurrentEffects::ViewMode::Replay;
}
