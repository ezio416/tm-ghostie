void RenderWindow() {
    UI::Text("Time::FrameCount: " + Time::FrameCount);
    UI::Text("Time::Now: " + Time::Now);
    UI::Text("viewing ghost: " + ViewingGhost());
    UI::Text("g_clickedRecordSpectate: " + g_clickedRecordSpectate);
    UI::Text("g_desync: " + g_desync);
    UI::Text("g_doSwitchTarget: " + g_doSwitchTarget);
    UI::Text("g_lastSetStartTime: " + g_lastSetStartTime);
    UI::Text("g_run: " + g_run);
    UI::Text("g_switchingTarget: " + g_switchingTarget);
    UI::Text("g_whenBlockedSetStartTime: " + g_whenBlockedSetStartTime);
    UI::Text("Playback::pauseAt: " + Playback::pauseAt + " (" + Time::Format(Playback::pauseAt) + ")");
    UI::Text("Events::Hooks::updateGPSClipTime.ptr: " + Text::FormatPointer(Events::Hooks::updateGPSClipTime.ptr));
    UI::Text("Events::Hooks::updateGPSClipTime.cavePtr: " + Text::FormatPointer(Events::Hooks::updateGPSClipTime.cavePtr));
    UI::Text("Events::Hooks::updateGPSClipTime.oldBytes: " + Events::Hooks::updateGPSClipTime.oldBytes);

    auto App = cast<CTrackMania>(GetApp());
    if (false
        or App.GameScene is null
        or !ViewingGhost()
    ) {
        return;
    }

    auto Mgr = Danger::GetGhostClipsManager(App.GameScene);
    if (Mgr is null) {
        return;
    }

    for (uint i = 0; i < Mgr.Ghosts.Length; i++) {
        UI::Text(Text::Format("0x%x", Dev::ForceCast<uint>(Mgr.Ghosts[i].VisEntUId).Get()));
    }

    UI::Separator();

    auto MainClipPlayer = Danger::GetMainClipPlayer(Mgr);
    if (MainClipPlayer !is null) {
        UI::Text("main clip player: " + Danger::GetClipPlayerCurrentTime(MainClipPlayer));
    }
    auto PBClipPlayer = Danger::GetPBClipPlayer(Mgr);
    if (PBClipPlayer !is null) {
        UI::Text("pb clip player: " + Danger::GetClipPlayerCurrentTime(PBClipPlayer));
    }

    auto ClipPlayer = MainClipPlayer !is null ? MainClipPlayer : PBClipPlayer;
    if (ClipPlayer is null) {
        return;
    }

    if (Playback::pauseAt == -1) {
        if (UI::Button(Icons::Pause + " Pause")) {
            Playback::Pause();
        }
    } else {
        if (UI::Button(Icons::Play + " Play")) {
            Playback::Play();
        }
    }

    UI::Text("race time: " + Time::Format(uint(Danger::GetClipPlayerCurrentTime(ClipPlayer) * 1000.0f)));
}
