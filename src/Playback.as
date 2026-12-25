namespace Playback {
    int pauseAt = -1;

    void Pause() {
        auto App = cast<CTrackMania>(GetApp());

        auto Playground = cast<CSmArenaClient>(App.CurrentPlayground);
        if (false
            or Playground is null
            or Playground.Arena is null
        ) {
            return;
        }

        pauseAt = App.Network.PlaygroundClientScriptAPI.GameTime - Danger::GetGhostsStartTime(Playground.Arena.Rules);
        LogTrace(Time::Format(pauseAt), "Playback::Pause");
        Patches::noFlashCar1.Start();
        Patches::noFlashCar2.Start();
    }

    void Play() {
        pauseAt = -1;
        LogTrace("", "Playback::Play");
        Patches::noFlashCar1.Stop();
        Patches::noFlashCar2.Stop();
    }
}
