namespace Playback {
    const uint MIN_PROGRESS = 10;  // below this and the game acts weird

    uint lastProgress = MAX_UINT;
    int  newPauseAt   = -1;
    int  pauseAt      = -1;
    int  scrubAt      = -1;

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

        pauseAt = App.Network.PlaygroundClientScriptAPI.GameTime - Danger::GetGhostsStartTime(Playground.Arena.Rules);
        LogTrace(Time::Format(pauseAt), "Playback::Pause");
        Patches::noPauseStutter1.Start();
        Patches::noPauseStutter2.Start();
        Desync();
    }

    void Play() {
        pauseAt = -1;
        // LogTrace("", "Playback::Play");
        Patches::noPauseStutter1.Stop();
        Patches::noPauseStutter2.Stop();
    }

    void Restart() {
        LogTrace("", "Playback::Restart");

        if (pauseAt != -1) {
            newPauseAt = MIN_PROGRESS;
        } else {
            SetProgress(MIN_PROGRESS);
        }
    }

    void SetProgress(const uint ghostTimeMs) {
        if (ghostTimeMs == MAX_UINT) {
            return;
        }

        if (true
            and ghostTimeMs != uint(pauseAt)
            and ghostTimeMs != lastProgress
        ) {
            LogTrace("new time: " + Time::Format(ghostTimeMs), "Playback::SetProgress");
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

        const float current = float(ghostTimeMs) * 0.001f;
        const float start = float(g_lastSetStartTime) * 0.001f;

        CGameCtnMediaClipPlayer@ ClipPlayer = Danger::GetMainClipPlayer(Mgr);
        if (ClipPlayer !is null) {
            Danger::SetClipPlayerCurrentTime(ClipPlayer, current);
            Danger::SetClipPlayerStartTime(ClipPlayer, start);
        }

        @ClipPlayer = Danger::GetPBClipPlayer(Mgr);
        if (ClipPlayer !is null) {
            Danger::SetClipPlayerCurrentTime(ClipPlayer, current);
            Danger::SetClipPlayerStartTime(ClipPlayer, start);
        }
    }
}
