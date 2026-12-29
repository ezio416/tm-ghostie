namespace Loops {
    bool checkBackToMainMenu    = false;
    bool hideFade               = false;
    bool loopDesyncedGhosts     = false;
    bool setGhostsStartTime     = false;
    bool setPhysicsTime         = false;
    bool wheelInteractionsPatch = false;

    void CheckBackToMainMenu() {
        // const string funcName = "Loops::CheckBackToMainMenu";

        if (checkBackToMainMenu) {
            return;
        }

        checkBackToMainMenu = true;

        auto App = cast<CTrackMania>(GetApp());

        while (true) {
            yield();

            if (Danger::GetBackToMainMenuRequested(App)) {
                Events::Triggers::OnBackToMainMenu();

                while (Danger::GetBackToMainMenuRequested(App)) {
                    yield();
                }
            }
        }
    }

    void HideFade() {
        const string funcName = "Loops::HideFade";

        if (hideFade) {
            return;
        }

        hideFade = true;

        auto App = cast<CTrackMania>(GetApp());
        auto Network = cast<CTrackManiaNetwork>(App.Network);

        while (true) {
            do {
                yield();
            } while (false
                or App.PlaygroundScript is null
                or Network.ClientManiaAppPlayground is null
                or Network.ClientManiaAppPlayground.UILayers.Length < 5
            );

            sleep(1000);

            if (false
                or Network.ClientManiaAppPlayground is null
                or App.RootMap is null
            ) {
                continue;
            }

            for (uint i = 0; i < Network.ClientManiaAppPlayground.UILayers.Length; i++) {
                if (Network.ClientManiaAppPlayground.UILayers[i].LocalPage !is null) {
                    auto quad = cast<CGameManialinkQuad>(
                        Network.ClientManiaAppPlayground.UILayers[i].LocalPage.GetFirstChild("quad-fade")
                    );
                    if (quad !is null) {
                        quad.Size = vec2();
                        LogDebug("hidden at layer index " + i, funcName);
                    }
                }
            }

            while (Network.ClientManiaAppPlayground !is null) {
                yield();
            }
        }
    }

    void LoopDesyncedGhosts() {
        const string funcName = "Loops::LoopDesyncedGhosts";

        if (loopDesyncedGhosts) {
            return;
        }

        loopDesyncedGhosts = true;

        auto App = cast<CTrackMania>(GetApp());

        while (true) {
            yield();

            if (false
                or !g_desync
                or Playback::scrubAt != -1
                or !SpectatingGhost()
            ) {
                continue;
            }

            auto Mgr = Danger::GetGhostClipsManager(App.GameScene);
            if (Mgr is null) {
                continue;
            }

            auto MainClipPlayer = Danger::GetMainClipPlayer(Mgr);
            auto ClipPlayer = MainClipPlayer !is null ? MainClipPlayer : Danger::GetPBClipPlayer(Mgr);
            if (ClipPlayer is null) {
                continue;
            }

            auto Ghost = Danger::GetGhostFromInstanceId(Mgr, g_lastRequestedSpecId);
            if (false
                or Ghost is null
                or Ghost.GhostModel is null
            ) {
                continue;
            }

            const uint currTimeMs = uint(Danger::GetClipPlayerCurrentTime(ClipPlayer) * 1000.0f);
            const uint totalTimeMs = Ghost.GhostModel.RaceTime;

            // subtracting 1 allows pausing at the end of the scrubber (depending on map, needs to be fixed)
            if (currTimeMs + Playback::MIN_PROGRESS - 1 >= totalTimeMs) {
                LogDebug("end of playback, restarting", funcName);
                Playback::Restart();
            }

            // TODO account for negative playback speed
        }
    }

    void SetGhostsStartTime() {
        const string funcName = "Loops::SetGhostsStartTime";

        if (setGhostsStartTime) {
            return;
        }

        setGhostsStartTime = true;

        auto App = cast<CTrackMania>(GetApp());

        while (true) {
            yield();

            auto Script = cast<CSmArenaRulesMode>(App.PlaygroundScript);
            if (false
                or Script is null
                or !SpectatingGhost()
            ) {  // TODO there should be less here
                g_clickedRecordSpectate = false;
                g_desync = false;
                g_doSwitchTarget = false;
                g_lastRequestedSpecId = MAX_UINT;
                g_lastSpectatedLogin = "";
                g_switchingTarget = false;
                Playback::Play();
                Playback::mode = Playback::Mode::Normal;
                Playback::scrubAt = -1;
                Playback::speed = 1.0f;
                continue;
            }

            if (Playback::newPauseAt != -1) {
                Playback::SetProgress(Playback::newPauseAt);
                Playback::pauseAt = Playback::newPauseAt;
                Playback::newPauseAt = -1;
            } else if (Playback::scrubAt != -1) {
                Playback::SetProgress(Playback::scrubAt);
            } else if (Playback::pauseAt != -1) {
                Playback::SetProgress(Playback::pauseAt);
            } else if (Playback::speed != 1.0f) {
                Desync();
                Playback::mode = Playback::Mode::CustomSpeed;

                auto Mgr = Danger::GetGhostClipsManager(App.GameScene);
                if (Mgr is null) {
                    continue;
                }

                auto ClipPlayer = Danger::GetMainClipPlayer(Mgr);
                if (ClipPlayer is null) {
                    @ClipPlayer = Danger::GetPBClipPlayer(Mgr);
                }
                if (ClipPlayer is null) {
                    continue;
                }

                const float cur = Danger::GetClipPlayerCurrentTime(ClipPlayer);
                const float t = cur + Playback::speed * g_dt * 0.001f;
                if (uint(cur * 1000.0f) == uint(t * 1000.0f)) {
                    /*
                    Playback::SetProgress expects a uint of milliseconds, but I think we can set a sub-ms time with a
                    float so slow playback works correctly
                    this is framerate dependent - with a high framerate and slow playback speed, if less than a ms of
                    time would've been added on that frame, it's disregarded entirely
                    */
                    warn(Text::Format("cur == t: %.6f", t));
                }
                Playback::SetProgress(uint(t * 1000.0f));
                Patches::noPauseStutter1.Start();
                Patches::noPauseStutter2.Start();

            } else {
                Patches::noPauseStutter1.Stop();
                Patches::noPauseStutter2.Stop();
                continue;
            }

            /*
            without this logic below, a lot of UI interactions cause the camera to jump to the map thumbnail's position,
            and even with it, it will show that for a frame when switching. I want it to not do that.
            I was going to need to do this for toggle ghost and toggle pb events but I guess I don't now? also, toggling
            ghosts works without even the frame on thumbnail which is exactly what I want for switching and toggling PB!
            */

            if (g_doSwitchTarget) {
                LogDebug("switching target", funcName);
                g_doSwitchTarget = false;
                g_switchingTarget = true;
                Patches::noPauseStutter1.Stop();
                Patches::noPauseStutter2.Stop();

            } else if (g_switchingTarget) {
                g_switchingTarget = false;
                Patches::noPauseStutter1.Start();
                Patches::noPauseStutter2.Start();
                LogDebug("done switching target", funcName);
            }
        }
    }

    void SetPhysicsTime() {
        const string funcName = "Loops::SetPhysicsTime";

        if (setPhysicsTime) {
            return;
        }

        setPhysicsTime = true;

        auto App = cast<CTrackMania>(GetApp());

        while (true) {
            yield();

            if (false
                or App.GameScene is null
                or !SpectatingGhost()
            ) {
                continue;
            }

            if (Playback::pauseAt != -1) {
                LogTrace("pauseAt: " + Time::Format(Playback::pauseAt), funcName);
                Danger::SetPhysicsTime(App.GameScene, Playback::pauseAt);
                continue;
            }

            if (Playback::scrubAt != -1) {
                LogTrace("scrubAt: " + Time::Format(Playback::scrubAt), funcName);
                Danger::SetPhysicsTime(App.GameScene, Playback::scrubAt);
                continue;
            }

            NGameGhostClips_SMgr@ Mgr = Danger::GetGhostClipsManager(App.GameScene);
            if (Mgr is null) {
                continue;
            }

            CGameCtnMediaClipPlayer@ ClipPlayer = Danger::GetMainClipPlayer(Mgr);
            if (ClipPlayer is null) {
                continue;
            }

            const uint time = uint(Danger::GetClipPlayerCurrentTime(ClipPlayer) * 1000.0f);
            LogTrace("clip player: " + Time::Format(time), funcName);
            Danger::SetPhysicsTime(App.GameScene, time);
        }
    }

    void Start() {
        Meta::StartWithRunContext(Meta::RunContext::BeforeScripts, Loops::CheckBackToMainMenu);
        startnew(Loops::HideFade);
        startnew(Loops::LoopDesyncedGhosts);
        startnew(Loops::SetGhostsStartTime);
        startnew(Loops::SetPhysicsTime);
        startnew(Loops::WheelInteractionsPatch);
        LogDebug("done", "Loops::Start");
    }

    void WheelInteractionsPatch() {
        // const string funcName = "Loops::WheelInteractionsPatch";

        if (wheelInteractionsPatch) {
            return;
        }

        wheelInteractionsPatch = true;

        while (true) {
            yield();

            if (SpectatingGhost()) {
                Patches::wheelInteractions.Start();
            } else {
                Patches::wheelInteractions.Stop();
            }
        }
    }
}
