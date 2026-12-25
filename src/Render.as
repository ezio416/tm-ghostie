void RenderWindow() {
    UI::Text("Time::FrameCount: " + Time::FrameCount);
    UI::Text("Time::Now: " + Time::Now);
    UI::Text("viewing ghost: " + ViewingGhost());

    auto App = cast<CTrackMania>(GetApp());
    if (App.GameScene !is null) {
        auto mgr = Danger::GetGhostClipsManager(App.GameScene);
        if (mgr !is null) {
            for (uint i = 0; i < mgr.Ghosts.Length; i++) {
                UI::Text(Text::FormatPointer(Dev::ForceCast<uint>(mgr.Ghosts[i].VisEntUId).Get()));
            }
        }
    }
}
