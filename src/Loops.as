namespace Loops {
    bool beforeScripts = false;
    bool removeFadeOut = false;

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
}
