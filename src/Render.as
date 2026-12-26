void RenderWindow() {
    UI::Text("Time::FrameCount: " + Time::FrameCount);
    UI::Text("Time::Now: " + Time::Now);
    UI::Text("viewing ghost: " + ViewingGhost());
    UI::Text("g_clickedRecordSpectate: " + g_clickedRecordSpectate);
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
    if (App.GameScene !is null) {
        auto Mgr = Danger::GetGhostClipsManager(App.GameScene);
        if (Mgr !is null) {
            for (uint i = 0; i < Mgr.Ghosts.Length; i++) {
                UI::Text(Text::FormatPointer(Dev::ForceCast<uint>(Mgr.Ghosts[i].VisEntUId).Get()));
            }

            UI::Separator();

            auto MainClip = Danger::GetMainClip(Mgr);
            if (MainClip !is null) {
                UI::Text("main clip: " + Danger::GetClipCurrentTime(MainClip));
            }
            auto PBClip = Danger::GetPBClip(Mgr);
            if (PBClip !is null) {
                UI::Text("pb clip: " + Danger::GetClipCurrentTime(PBClip));
            }
        }
    }

    UI::BeginDisabled(!ViewingGhost());
    if (Playback::pauseAt == -1) {
        if (UI::Button(Icons::Pause + " Pause")) {
            Playback::Pause();
        }
    } else {
        if (UI::Button(Icons::Play + " Play")) {
            Playback::Play();
        }
    }

    UI::EndDisabled();
}
