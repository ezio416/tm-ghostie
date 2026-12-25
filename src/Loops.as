namespace Loops {
    bool beforeScripts      = false;
    bool kinematicsPatch    = false;
    bool removeFadeOut      = false;
    bool setGhostsStartTime = false;

    void BeforeScripts() {
        // const string funcName = "Loops::BeforeScripts";

        if (beforeScripts) {
            return;
        }

        beforeScripts = true;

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

    void KinematicsPatch() {
        // const string funcName = "Loops::KinematicsPatch";

        if (kinematicsPatch) {
            return;
        }

        kinematicsPatch = true;

        while (true) {
            yield();

            if (ViewingGhost()) {
                Patches::kinematics.Start();
            } else {
                Patches::kinematics.Stop();
            }
        }
    }

    void RemoveFadeOut() {
        // const string funcName = "Loops::RemoveFadeOut";

        if (removeFadeOut) {
            return;
        }

        removeFadeOut = true;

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
                    }
                }
            }

            while (Network.ClientManiaAppPlayground !is null) {
                yield();
            }
        }
    }

    void SetGhostsStartTime() {
        // const string funcName = "Loops::SetGhostsStartTime";

        if (setGhostsStartTime) {
            return;
        }

        setGhostsStartTime = true;

        auto App = cast<CTrackMania>(GetApp());

        while (true) {
            yield();

            if (Playback::pauseAt == -1) {
                continue;
            }

            auto Mode = cast<CSmArenaRulesMode>(App.PlaygroundScript);
            if (false
                or Mode is null
                or !ViewingGhost()
            ) {
                g_doSwitchTarget = false;
                g_switchingTarget = false;
                Playback::Play();
                continue;
            }

            g_lastSetStartTime = App.Network.PlaygroundClientScriptAPI.GameTime - Playback::pauseAt;
            Mode.Ghosts_SetStartTime(g_lastSetStartTime);

            if (g_doSwitchTarget) {
                g_doSwitchTarget = false;
                g_switchingTarget = true;
                Patches::noFlashCar1.Stop();
                Patches::noFlashCar2.Stop();

            } else if (g_switchingTarget) {
                g_switchingTarget = false;
                Patches::noFlashCar1.Start();
                Patches::noFlashCar2.Start();
            }
        }
    }
}
