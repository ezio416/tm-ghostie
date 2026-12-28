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
        g_desync = true;
    }

    void Play() {
        pauseAt = -1;
        // LogTrace("", "Playback::Play");
        Patches::noPauseStutter1.Stop();
        Patches::noPauseStutter2.Stop();
    }
}
