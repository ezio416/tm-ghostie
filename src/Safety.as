namespace Safety {
    const vec4 NOTIFY_COLOR = vec4(0.9f, 0.5f, 0.0f, 0.8f);
    const string NOTIFY_MSG = "Looks like your game got an update! This plugin will have limited functionality until "
        "the developer updates it. If you want to risk crashing your game, you can override this safety check in the "
        "settings.";
    const string[] SAFE_GAME_VERSIONS = {
        "2026-12-01_21_31"
    };
    const string VERSION_COMPAT_URL = "https://api.openplanet.dev/plugin/ghostie/config/versions";

    string gameVersion;
    bool   notified  = false;
    bool   runAnyway = false;
    bool   safe      = false;

    void CheckAsync() {
        gameVersion = GetApp().SystemPlatform.ExeVersion;

        if (S_OverrideVersion.Length > 0) {
            if (S_OverrideVersion == gameVersion) {
                runAnyway = true;
            } else {
                S_OverrideVersion = "";
            }
        }

        if (!safe) {
            if (SAFE_GAME_VERSIONS.Find(gameVersion) != -1) {
                safe = true;
            } else if (!GetVersionCompatAsync()) {
                NotifyUnsafe();
            }
        }
    }

    bool GetVersionCompatAsync() {
        const string funcName = "Safety::GetVersionCompatAsync";

        LogInfo("starting", funcName);

        for (uint i = 5; i --> 0;) {
            Net::HttpRequest@ req = Net::HttpGet(VERSION_COMPAT_URL);
            while (!req.Finished()) {
                yield();
            }

            const int code = req.ResponseCode();
            if (code != 200) {
                LogWarning("bad response (" + code + "): " + req.String(), funcName);
                LogWarning("retrying in a second...", funcName);
                sleep(1000);
                continue;
            }

            Json::Value@ response;
            try {
                @response = req.Json();
            } catch {
                LogError(getExceptionInfo(), funcName);
                LogError("response: " + req.String(), funcName);
                LogError("retrying in a second...", funcName);
                sleep(1000);
                continue;
            }

            if (false
                or response.GetType() != Json::Type::Object
                or response[gameVersion].GetType() != Json::Type::Object
            ) {
                LogWarning("GetVersionCompatAsync: unrecognized game version: " + gameVersion, funcName);
                return false;
            }

            if (false
                or response[gameVersion][PLUGIN_META.Version].GetType() != Json::Type::Boolean
                or !bool(response[gameVersion][PLUGIN_META.Version])
            ) {
                LogWarning("GetVersionCompatAsync: outdated plugin version: " + PLUGIN_META.Version, funcName);
                return false;
            }

            LogInfo("plugin version " + PLUGIN_META.Version + " still works on game version " + gameVersion, funcName);
            safe = true;
            return true;
        }

        LogError("retried too many times", funcName);
        return false;
    }

    void NotifyUnsafe() {
        if (!notified) {
            UI::ShowNotification(PLUGIN_TITLE, NOTIFY_MSG, NOTIFY_COLOR, 20000);
            notified = true;
        }
    }

    void Reset() {
        gameVersion = "";
        notified    = false;
        runAnyway   = false;
        safe        = false;
    }

    bool ShouldRun() {
        return safe or runAnyway;
    }
}
