void RenderDebug() {
    UI::Text("Time::FrameCount: " + Time::FrameCount);
    UI::Text("Time::Now: " + Time::Now);
    UI::Text("spectating ghost: " + SpectatingGhost());
    UI::Text("g_clickedRecordSpectate: " + g_clickedRecordSpectate);
    UI::Text("g_desync: " + g_desync);
    UI::Text("g_dt: " + g_dt);
    UI::Text("g_doSwitchTarget: " + g_doSwitchTarget);
    UI::Text("g_lastRequestedSpecId: " + FormatHexUint(g_lastRequestedSpecId));
    UI::Text("g_lastSetStartTime: " + g_lastSetStartTime);
    UI::Text("g_lastSpectatedLogin: " + g_lastSpectatedLogin);
    UI::Text("g_run: " + g_run);
    UI::Text("g_switchingTarget: " + g_switchingTarget);
    UI::Text("g_whenBlockedSetStartTime: " + g_whenBlockedSetStartTime);
    UI::Text("Patches::noPauseStutter1: " + Patches::noPauseStutter1.active);
    UI::Text("Patches::noPauseStutter2: " + Patches::noPauseStutter2.active);
    UI::Text("Patches::wheelInteractions: " + Patches::wheelInteractions.active);
    UI::Text("Playback::mode: " + tostring(Playback::mode));
    // UI::Text("Playback::newPauseAt: " + Playback::newPauseAt + " (" + Time::Format(Playback::newPauseAt) + ")");
    UI::Text("Playback::pauseAt: " + Text::Format("%.6f", Playback::pauseAt) + " (" + Time::Format(stoms(Playback::pauseAt)) + ")");
    // UI::Text("Playback::scrubAt: " + Playback::scrubAt + " (" + Time::Format(Playback::scrubAt) + ")");
    // UI::Text("Playback::speed: " + Playback::speed);
    UI::Text("Events::Hooks::updateGPSClipTime.ptr: " + Text::FormatPointer(Events::Hooks::updateGPSClipTime.ptr));
    UI::Text("Events::Hooks::updateGPSClipTime.cavePtr: " + Text::FormatPointer(Events::Hooks::updateGPSClipTime.cavePtr));
    UI::Text("Events::Hooks::updateGPSClipTime.oldBytes: " + Events::Hooks::updateGPSClipTime.oldBytes);
    UI::Text("Sounds::sounds: " + (Sounds::sounds.Length + (Sounds::temporaryEngineSound !is null ? 1 : 0)));
    UI::Indent(30.0f);
    string s;
    for (uint i = 0; i < Sounds::sounds.Length; i++) {
        if (i > 0) {
            s += "\n";
        }
        s += Sounds::sounds[i].name;
    }
    if (Sounds::temporaryEngineSound !is null) {
        if (s.Length > 0) {
            s += "\n";
        }
        s += Sounds::temporaryEngineSound.name;
    }
    UI::Text(s);
    UI::Indent(-30.0f);

    if (UI::Button("mute sounds")) {
        Sounds::Mute();
    }

    UI::SameLine();
    if (UI::Button("soften sounds")) {
        Sounds::Soften();
    }

    UI::SameLine();
    if (UI::Button("restore sounds")) {
        Sounds::Restore();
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
        if (UI::TreeNode("Mgr.Ghosts[" + i + "] at " + Text::FormatPointer(Dev::ForceCast<uint64>(Mgr.Ghosts[i]).Get()) + "###debug-tree-mgr-ghosts-" + i, UI::TreeNodeFlags::Framed)) {
            UI::Text("VisEntUId: " + FormatHexUint(Danger::GetClipPlayerGhostVisEntUId(Mgr.Ghosts[i])));
            if (Mgr.Ghosts[i].GhostModel !is null) {
                auto tmp = Mgr.Ghosts[i].GhostModel;
                // UI::Text("CGameCtnGhost.Duration: " + tostring(tmp.Duration));
                // UI::Text("CGameCtnGhost.Size: " + tostring(tmp.Size));
                // UI::Text("CGameCtnGhost.ModelIdentName: " + tmp.ModelIdentName.GetName());
                // UI::Text("CGameCtnGhost.ModelIdentAuthor: " + tmp.ModelIdentAuthor.GetName());
                // UI::Text("CGameCtnGhost.ModelIdentCollection: " + tostring(tmp.ModelIdentCollection));
                // UI::Text("CGameCtnGhost.ModelIdentCollection_Text: " + tostring(tmp.ModelIdentCollection_Text));
                UI::Text("CGameCtnGhost.GhostLogin: " + tostring(tmp.GhostLogin));
                // UI::Text("CGameCtnGhost.GhostTrigram: " + tostring(tmp.GhostTrigram));
                // UI::Text("CGameCtnGhost.GhostCountryPath: " + tostring(tmp.GhostCountryPath));
                UI::Text("CGameCtnGhost.GhostNickname: \\$0f0" + tostring(tmp.GhostNickname));
                // UI::Text("CGameCtnGhost.m_GhostNameLogoType: " + tostring(tmp.m_GhostNameLogoType));
                // UI::Text("CGameCtnGhost.GhostAvatarName: " + tostring(tmp.GhostAvatarName));
                // UI::Text("CGameCtnGhost.RecordingContext: " + tostring(tmp.RecordingContext));
                // UI::Text("CGameCtnGhost.LightTrailColor: " + tostring(tmp.LightTrailColor));
                UI::Text("CGameCtnGhost.RaceTime: " + tostring(tmp.RaceTime));
                // UI::Text("CGameCtnGhost.NbRespawns: " + tostring(tmp.NbRespawns));
                // UI::Text("CGameCtnGhost.StuntsScore: " + tostring(tmp.StuntsScore));
                // UI::Text("CGameCtnGhost.Validate_ChallengeUid: " + tostring(tmp.Validate_ChallengeUid.GetName()));
                // UI::Text("CGameCtnGhost.Validate_ScopeType: " + tostring(tmp.Validate_ScopeType));
                // UI::Text("CGameCtnGhost.Validate_ScopeId: " + tostring(tmp.Validate_ScopeId));
                // UI::Text("CGameCtnGhost.Validate_GameMode: " + tostring(tmp.Validate_GameMode));
                // UI::Text("CGameCtnGhost.Validate_GameModeCustomData: " + tostring(tmp.Validate_GameModeCustomData));
                UI::Text("CGameCtnGhost.Validate_ExeVersion: " + tostring(tmp.Validate_ExeVersion));
                // UI::Text("CGameCtnGhost.Validate_ExeChecksum: " + tostring(tmp.Validate_ExeChecksum));
                // UI::Text("CGameCtnGhost.Validate_TitleId: " + tostring(tmp.Validate_TitleId));
                UI::Text("CGameCtnGhost.Validate_ExtraTool_Info: " + tostring(tmp.Validate_ExtraTool_Info));
                // UI::Text("CGameCtnGhost.Validate_OsKind: " + tostring(tmp.Validate_OsKind));
                // UI::Text("CGameCtnGhost.Validate_CpuKind: " + tostring(tmp.Validate_CpuKind));
                // UI::Text("CGameCtnGhost.IdName: " + tostring(tmp.IdName));
                // UI::Text("CGameCtnGhost.Id: " + tostring(tmp.Id.Value));
            }
            UI::TreePop();
        }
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

    if (!SpectatingGhost()) {
        return;
    }

    auto Ghost = Danger::GetGhostFromInstanceId(Mgr, g_lastRequestedSpecId);
    if (true
        and Ghost !is null
        and Ghost.GhostModel !is null
    ) {
        UI::Text("spectating: " + Ghost.GhostModel.GhostNickname);
        UI::Text("ghost length: " + Time::Format(Ghost.GhostModel.RaceTime));
    } else {
        UI::Text("\\$ff0ghost null");
    }

    if (Playback::pauseAt == -1.0f) {
        if (UI::Button(Icons::Pause + " Pause")) {
            Playback::Pause();
            if (S_SoftenSoundsPaused) {
                Sounds::Soften();
            }
        }

    } else {
        if (UI::Button(Icons::Play + " Play")) {
            Playback::Play();
            if (S_SoftenSoundsPaused) {
                Sounds::Restore();
            }
        }
    }

    if (UI::Button(Icons::Refresh + " Restart")) {
        Playback::Restart();
    }

    if (UI::Button("set spec target")) {
        try {
            App.CurrentPlayground.UIConfigs[0].Spectator_SetForcedTarget_Ghost(MwId(g_lastRequestedSpecId));
        } catch { }
    }
}

void RenderScrubber() {
    const string funcName = "RenderScrubber";

    auto App = cast<CTrackMania>(GetApp());

    auto Mgr = Danger::GetGhostClipsManager(App.GameScene);
    if (Mgr is null) {
        UI::Text("\\$f00missing manager");
        return;
    }

    auto MainClipPlayer = Danger::GetMainClipPlayer(Mgr);
    auto ClipPlayer = MainClipPlayer !is null ? MainClipPlayer : Danger::GetPBClipPlayer(Mgr);
    if (ClipPlayer is null) {
        UI::Text("\\$f00missing player");
        return;
    }

    if (g_lastRequestedSpecId == MAX_UINT) {
        LogWarning("did you reload or install Ghostie while watching a ghost?", funcName);

        if (false
            or App.CurrentPlayground is null
            or App.CurrentPlayground.UIConfigs.Length == 0
            or App.CurrentPlayground.UIConfigs[0] is null
        ) {
            return;
        }

        g_lastRequestedSpecId = Danger::GetSpectatingGhostInstanceId(App.CurrentPlayground.UIConfigs[0]);
        LogInfo("found spectating ghost instance id: " + FormatHexUint(g_lastRequestedSpecId), funcName);
        Events::Triggers::OnSpectatorSetForcedTargetGhost(false);  // only used to get the login
    }

    auto Ghost = Danger::GetGhostFromInstanceId(Mgr, g_lastRequestedSpecId);
    if (false
        or Ghost is null
        or Ghost.GhostModel is null
    ) {
        UI::Text("\\$f00missing ghost");
        return;
    }

    if (Playback::pauseAt == -1.0f) {
        if (UI::Button(Icons::Pause + " Pause")) {
            Playback::Pause();
            if (S_SoftenSoundsPaused) {
                Sounds::Soften();
            }
        }
    } else {
        if (UI::Button(Icons::Play + " Play")) {
            Playback::Play();
            if (S_SoftenSoundsPaused) {
                Sounds::Restore();
            }
        }
    }

    UI::SameLine();
    if (UI::Button(Icons::Refresh + " Restart")) {
        Playback::Restart();
    }

    const float currTime = Danger::GetClipPlayerCurrentTime(ClipPlayer);
    const uint currTimeMs = stoms(currTime);
    const uint totalTimeMs = Ghost.GhostModel.RaceTime;

    // const uint new = UI::SliderUint(
    //     "##scrubber",
    //     currTimeMs,
    //     Playback::MIN_PROGRESS,
    //     totalTimeMs - Playback::MIN_PROGRESS,  // TODO not actually good enough for all maps
    //     Time::Format(currTimeMs) + " / " + Time::Format(totalTimeMs)
    // );
    const string flt = Text::Format("%.6f", currTime);
    const float new = UI::SliderFloat(
        "##scrubber",
        currTime,
        Playback::MIN_PROGRESS,
        mstos(totalTimeMs) - Playback::MIN_PROGRESS,  // TODO not actually good enough for all maps
        Time::Format(currTimeMs) + flt.SubStr(flt.Length - 3, 3) + " / " + Time::Format(totalTimeMs)
    );

    // if (UI::IsItemClicked()) {
    //     startnew(ScrubAsync, 0);

    // } else if (UI::IsItemHovered()) {
    //     // this logic with scrolling kinda sucks, but thankfully I think it can be made simpler

    //     const float wheel = UI::GetMouseWheelDelta();
    //     if (wheel != 0.0f) {
    //         int64 scroll = 1;
    //         if (!UI::IsKeyDown(UI::Key::LeftAlt)   and !UI::IsKeyDown(UI::Key::RightAlt))   { scroll *= 10; }
    //         if (!UI::IsKeyDown(UI::Key::LeftCtrl)  and !UI::IsKeyDown(UI::Key::RightCtrl))  { scroll *= 10; }
    //         if (!UI::IsKeyDown(UI::Key::LeftShift) and !UI::IsKeyDown(UI::Key::RightShift)) { scroll *= 10; }

    //         if (wheel > 0.0f) {
    //             Playback::scrubAt = Math::Min(currTimeMs + scroll, totalTimeMs - Playback::MIN_PROGRESS);
    //         } else {
    //             Playback::scrubAt = Math::Max(int(currTimeMs) - scroll, Playback::MIN_PROGRESS);
    //             scroll *= -1;
    //         }

    //         if (Playback::mode == Playback::Mode::Pause) {
    //             if (Playback::pauseAt != mstos(Playback::scrubAt)) {
    //                 Playback::pauseAt = mstos(Playback::scrubAt);
    //                 startnew(ScrubAsync, scroll);
    //             }
    //         } else {
    //             startnew(ScrubAsync, scroll);
    //         }
    //     }
    // }

    // if (new != currTimeMs) {
    //     Playback::SetProgress(new);
    //     Playback::scrubAt = new;
    //     if (S_SoftenSoundsPaused) {
    //         Sounds::Soften();
    //     }
    //     if (Playback::pauseAt != -1.0f) {
    //         Playback::newPauseAt = new;
    //     }
    // }

    UI::SliderFloat("speed", Playback::speed, -2.0f, 2.0f, "%.5f");
}

// void ScrubAsync(int64 scroll) {
//     const string funcName = "ScrubAsync";

//     if (scroll != 0) {  // TODO broken under nonstandard playback speed
//         LogInfo(
//             "scrolled " + (scroll > 0 ? "+" : "") + scroll + " ms to " + Time::Format(Playback::scrubAt),
//             funcName
//         );
//     } else {
//         LogInfo("started scrubbing at " + Time::Format(Playback::scrubAt), funcName);
//     }

//     if (Playback::pauseAt != -1.0f) {
//         Patches::noPauseStutter1.Start();
//         Patches::noPauseStutter2.Start();
//     }

//     bool spec = false;

//     while (true
//         and UI::IsMouseDown()
//         and (spec = SpectatingGhost())
//     ) {
//         Playback::mode = Playback::Mode::Scrub;
//         yield();
//     }

//     if (!spec) {
//         if (Playback::pauseAt == -1.0f) {
//             Patches::noPauseStutter1.Stop();
//             Patches::noPauseStutter2.Stop();
//         }

//         if (scroll != 0) {
//             Playback::scrubAt = -1;
//         }

//         return;
//     }

//     LogInfo("scrubbed to " + Time::Format(Playback::scrubAt), funcName);

//     Playback::SetProgress(Playback::scrubAt);
//     Playback::scrubAt = -1;

//     if (Playback::pauseAt == -1.0f) {
//         if (Playback::speed == 1.0f) {
//             Playback::mode = Playback::Mode::Normal;
//         } else {
//             Playback::mode = Playback::Mode::CustomSpeed;
//         }

//         Patches::noPauseStutter1.Stop();
//         Patches::noPauseStutter2.Stop();

//         if (S_SoftenSoundsPaused) {
//             Sounds::Restore();
//         }

//     } else {
//         Playback::mode = Playback::Mode::Pause;
//     }
// }
