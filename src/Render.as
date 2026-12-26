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
    UI::Text("Events::Hooks::updateClipTime.ptr: " + Text::FormatPointer(Events::Hooks::updateClipTime.ptr));
    UI::Text("Events::Hooks::updateClipTime.cavePtr: " + Text::FormatPointer(Events::Hooks::updateClipTime.cavePtr));
    UI::Text("Events::Hooks::updateClipTime.oldBytes: " + Events::Hooks::updateClipTime.oldBytes);

    auto App = cast<CTrackMania>(GetApp());
    if (App.GameScene !is null) {
        auto mgr = Danger::GetGhostClipsManager(App.GameScene);
        if (mgr !is null) {
            for (uint i = 0; i < mgr.Ghosts.Length; i++) {
                UI::Text(Text::FormatPointer(Dev::ForceCast<uint>(mgr.Ghosts[i].VisEntUId).Get()));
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
