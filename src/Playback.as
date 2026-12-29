namespace Playback {
    int pauseAt = -1;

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
    }

    void SetProgress(const uint progress) {
        startnew(SetProgressAsync, progress);
    }

    void SetProgressAsync(uint64 progress) {
        const string funcName = "Playback::SetProgressAsync";
        const int oldPauseAt = pauseAt;

        auto App = cast<CTrackMania>(GetApp());

        g_lastSetStartTime = App.Network.PlaygroundClientScriptAPI.GameTime - progress;
        cast<CSmArenaRulesMode>(App.PlaygroundScript).Ghosts_SetStartTime(g_lastSetStartTime);

        if (true
            and App.CurrentPlayground !is null
            and App.CurrentPlayground.UIConfigs.Length > 0
            and App.CurrentPlayground.UIConfigs[0] !is null
        ) {
            App.CurrentPlayground.UIConfigs[0].Spectator_SetForcedTarget_Ghost(MwId(g_lastRequestedSpecId));
        }

        LogTrace(Time::Format(pauseAt), funcName);
        Patches::noPauseStutter1.Start();
        Patches::noPauseStutter2.Start();
        g_desync = true;
        pauseAt = -1;
        yield();
        if (oldPauseAt == -1) {
            Patches::noPauseStutter1.Stop();
            Patches::noPauseStutter2.Stop();
        } else {
            Pause();
        }
    }
}
