namespace Loops {
    bool beforeScripts = false;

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
}
