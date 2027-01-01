namespace Playback {
    const float MIN_PROGRESS = 0.01f;  // below this and the game acts weird

    float lastProgress = -1.0f;
    // Mode  mode         = Mode::Normal;
    // float newPauseAt   = -1.0f;
    float pauseAt      = -1.0f;
    float scrubAt      = -1.0f;
    float speed        = 1.0f;

    // enum Mode {
    //     // CustomSpeed,
    //     Normal,
    //     Pause,
    //     // Scrub
    // }

    void Pause() {
        auto App = cast<CTrackMania>(GetApp());

        auto Playground = cast<CSmArenaClient>(App.CurrentPlayground);
        if (false
            or Playground is null
            or Playground.Arena is null
            or Playground.Arena.Rules is null
            or App.GameScene is null
        ) {
            return;
        }

        NGameGhostClips_SMgr@ Mgr = Danger::GetGhostClipsManager(App.GameScene);
        if (Mgr is null) {
            return;
        }

        CGameCtnMediaClipPlayer@ ClipPlayer = Danger::GetMainClipPlayer(Mgr);
        if (ClipPlayer is null) {
            @ClipPlayer = Danger::GetPBClipPlayer(Mgr);
        }
        if (ClipPlayer is null) {
            return;
        }

        // pauseAt = mstos(App.Network.PlaygroundClientScriptAPI.GameTime - Danger::GetGhostsStartTime(Playground.Arena.Rules));
        pauseAt = Danger::GetClipPlayerCurrentTime(ClipPlayer);
        LogInfo(Time::Format(stoms(pauseAt)), "Playback::Pause");
        // mode = Mode::Pause;
        // Patches::noPauseStutter1.Start();
        // Patches::noPauseStutter2.Start();
        Desync();
    }

    void Play() {
        if (pauseAt != -1.0f) {
            LogInfo(Time::Format(stoms(pauseAt)), "Playback::Play");
            pauseAt = -1.0f;
        }

        // mode = speed == 1.0f ? Mode::Normal : Mode::CustomSpeed;
        // mode = Mode::Normal;
        scrubAt = -1.0f;
        // Patches::noPauseStutter1.Stop();
        // Patches::noPauseStutter2.Stop();
    }

    void Restart() {
        LogInfo("", "Playback::Restart");

        if (pauseAt != -1.0f) {
            pauseAt = MIN_PROGRESS;  // TODO stuck on thumbnail cam
        } else {
            SetProgressFloat(MIN_PROGRESS);
        }
    }

    // void SetProgress(const uint ghostTimeMs) {
    //     if (ghostTimeMs == MAX_UINT) {
    //         return;
    //     }

    //     const string funcName = "Playback::SetProgress";

    //     LogTrace(Time::Format(ghostTimeMs), funcName);

    //     if (true
    //         and ghostTimeMs != stoms(pauseAt)
    //         and ghostTimeMs != lastProgress
    //     ) {
    //         LogDebug("new time: " + Time::Format(ghostTimeMs), funcName);
    //     }

    //     lastProgress = ghostTimeMs;

    //     auto App = cast<CTrackMania>(GetApp());

    //     g_lastSetStartTime = App.Network.PlaygroundClientScriptAPI.GameTime - ghostTimeMs;
    //     cast<CSmArenaRulesMode>(App.PlaygroundScript).Ghosts_SetStartTime(g_lastSetStartTime);

    //     Desync();

    //     /*
    //     we need to set some values in the clip players to fix small things like scrubbing forward
    //     */

    //     NGameGhostClips_SMgr@ Mgr = Danger::GetGhostClipsManager(App.GameScene);
    //     if (Mgr is null) {
    //         return;
    //     }

    //     const float current = float(ghostTimeMs) * 0.001f;
    //     const float start = float(g_lastSetStartTime) * 0.001f;

    //     CGameCtnMediaClipPlayer@ ClipPlayer = Danger::GetMainClipPlayer(Mgr);
    //     if (ClipPlayer !is null) {
    //         Danger::SetClipPlayerCurrentTime(ClipPlayer, current);
    //         Danger::SetClipPlayerStartTime(ClipPlayer, start);
    //     }

    //     @ClipPlayer = Danger::GetPBClipPlayer(Mgr);
    //     if (ClipPlayer !is null) {
    //         Danger::SetClipPlayerCurrentTime(ClipPlayer, current);
    //         Danger::SetClipPlayerStartTime(ClipPlayer, start);
    //     }
    // }

    /*
    avoids sub-ms precision loss with high framerate and slow playback speed
    */
    void SetProgressFloat(const float ghostTimeS) {
        if (ghostTimeS < 0.0f) {
            return;
        }

        const string funcName = "Playback::SetProgressFloat";

        const uint ghostTimeMs = stoms(ghostTimeS);
        const string flt = Text::Format("%.6f", ghostTimeS);
        const string us = flt.SubStr(flt.Length - 3, 3);

        LogTrace(Time::Format(ghostTimeMs) + us, funcName);

        if (true
            and ghostTimeS != pauseAt
            and ghostTimeS != lastProgress
        ) {
            LogTrace("new time: " + Time::Format(ghostTimeMs) + us, funcName);
        }

        lastProgress = ghostTimeS;

        Desync();

        auto App = cast<CTrackMania>(GetApp());

        g_lastSetStartTime = App.Network.PlaygroundClientScriptAPI.GameTime - ghostTimeMs;
        cast<CSmArenaRulesMode>(App.PlaygroundScript).Ghosts_SetStartTime(g_lastSetStartTime);

        Danger::SetPhysicsTime(App.GameScene, ghostTimeMs);

        /*
        we need to set some values in the clip players to fix small things like scrubbing forward
        */

        NGameGhostClips_SMgr@ Mgr = Danger::GetGhostClipsManager(App.GameScene);
        if (Mgr is null) {
            return;
        }

        const float start = mstos(g_lastSetStartTime);

        CGameCtnMediaClipPlayer@ ClipPlayer = Danger::GetMainClipPlayer(Mgr);
        if (ClipPlayer !is null) {
            Danger::SetClipPlayerCurrentTime(ClipPlayer, ghostTimeS);
            Danger::SetClipPlayerStartTime(ClipPlayer, start);
        }

        @ClipPlayer = Danger::GetPBClipPlayer(Mgr);
        if (ClipPlayer !is null) {
            Danger::SetClipPlayerCurrentTime(ClipPlayer, ghostTimeS);
            Danger::SetClipPlayerStartTime(ClipPlayer, start);
        }
    }
}
