void RenderDebug() {
    UI::Text("Time::FrameCount: " + Time::FrameCount);
    UI::Text("Time::Now: " + Time::Now);
    UI::Text("spectating ghost: " + SpectatingGhost());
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
    UI::Text("Sounds::sounds: " + Sounds::sounds.Length);

    if (UI::Button("mute sounds")) {
        Sounds::MuteAll();
    }

    UI::SameLine();
    if (UI::Button("restore sounds")) {
        Sounds::RestoreAll();
    }

    auto App = cast<CTrackMania>(GetApp());
    if (App.GameScene is null) {
        return;
    }

    auto Mgr = Danger::GetGhostClipsManager(App.GameScene);
    if (Mgr is null) {
        return;
    }

    for (uint i = 0; i < Mgr.Ghosts.Length; i++) {
        UI::Text(Text::Format("Mgr.Ghosts[" + i + "]: 0x%x", Dev::ForceCast<uint>(Mgr.Ghosts[i].VisEntUId).Get()));
    }

    UI::Separator();

    auto MainClipPlayer = Danger::GetMainClipPlayer(Mgr);
    if (MainClipPlayer !is null) {
        UI::Text("main clip player: " + Time::Format(uint(Danger::GetClipPlayerCurrentTime(MainClipPlayer) * 1000.0f)));
    }
    auto PBClipPlayer = Danger::GetPBClipPlayer(Mgr);
    if (PBClipPlayer !is null) {
        UI::Text("pb clip player: " + Time::Format(uint(Danger::GetClipPlayerCurrentTime(PBClipPlayer) * 1000.0f)));
    }

    auto ClipPlayer = MainClipPlayer !is null ? MainClipPlayer : PBClipPlayer;
    if (ClipPlayer is null) {
        return;
    }

    if (Playback::pauseAt == -1) {
        if (UI::Button(Icons::Pause + " Pause")) {
            Playback::Pause();
            if (S_SoftenSoundsPaused) {
                Sounds::SetVolumes(S_SofterVolume);
            }
        }
    } else {
        if (UI::Button(Icons::Play + " Play")) {
            Playback::Play();
            if (S_SoftenSoundsPaused) {
                Sounds::RestoreAll();
            }
        }
    }

    UI::Text("race time: " + Time::Format(uint(Danger::GetClipPlayerCurrentTime(ClipPlayer) * 1000.0f)));
}

void RenderScrubber() {
    ;
}
