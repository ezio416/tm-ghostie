namespace Playback {
    void Pause() {
        auto App = cast<CTrackMania>(GetApp());

        auto Playground = cast<CSmArenaClient>(App.CurrentPlayground);
        if (false
            or Playground is null
            or Playground.Arena is null
        ) {
            return;
        }

        g_ghostsSetTime = App.Network.PlaygroundClientScriptAPI.GameTime
            - Danger::GetGhostsStartTime(Playground.Arena.Rules);
        LogTrace(Time::Format(g_ghostsSetTime), "Playback::Pause");
        Patches::noFlashCar1.Start();
        Patches::noFlashCar2.Start();
    }

    void Play() {
        g_ghostsSetTime = -1;
        LogTrace("", "Playback::Play");
        Patches::noFlashCar1.Stop();
        Patches::noFlashCar2.Stop();
    }
}
