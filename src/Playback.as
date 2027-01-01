namespace Playback {
    const float MIN_PROGRESS = 0.01f;  // below this and the game acts weird

    uint  lastProgress = MAX_UINT;
    Mode  mode         = Mode::Normal;
    // float newPauseAt   = -1.0f;
    float pauseAt      = -1.0f;
    // int   scrubAt      = -1;
    float speed        = 1.0f;

    enum Mode {
        // CustomSpeed,
        Normal,
        Pause,
        // Scrub
    }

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
        mode = Mode::Pause;
        Patches::noPauseStutter1.Start();
        Patches::noPauseStutter2.Start();
        Desync();
    }

    void Play() {
        if (pauseAt != -1.0f) {
            LogInfo(Time::Format(stoms(pauseAt)), "Playback::Play");
            pauseAt = -1.0f;
        }

        // mode = speed == 1.0f ? Mode::Normal : Mode::CustomSpeed;
        mode = Mode::Normal;
        // scrubAt = -1;
        Patches::noPauseStutter1.Stop();
        Patches::noPauseStutter2.Stop();
    }

    void Restart() {
        LogInfo("", "Playback::Restart");

        if (pauseAt != -1.0f) {
            // newPauseAt = stoms(MIN_PROGRESS);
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

        LogTrace(Text::Format("%.6f (", ghostTimeS) + Time::Format(ghostTimeMs) + ")", funcName);

        if (true
            and ghostTimeMs != stoms(pauseAt)
            and ghostTimeMs != lastProgress
        ) {
            LogDebug("new time: " + Time::Format(ghostTimeMs), funcName);
        }

        lastProgress = ghostTimeMs;

        auto App = cast<CTrackMania>(GetApp());

        g_lastSetStartTime = App.Network.PlaygroundClientScriptAPI.GameTime - ghostTimeMs;
        cast<CSmArenaRulesMode>(App.PlaygroundScript).Ghosts_SetStartTime(g_lastSetStartTime);

        Desync();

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
