const uint64  NULL         = 0x0;
const string  PLUGIN_COLOR = "\\$fff";
const string  PLUGIN_ICON  = Icons::SnapchatGhost;
Meta::Plugin@ PLUGIN_META  = Meta::ExecutingPlugin();
const string  PLUGIN_TITLE = PLUGIN_COLOR + PLUGIN_ICON + "\\$g " + PLUGIN_META.Name;

bool   g_clickedRecordSpectate   = false;
// bool   g_desync                  = false;  // TODO desync logic
bool   g_doSwitchTarget          = false;
float  g_dt;
int    g_lastSetStartTime        = -1;
bool   g_run                     = false;
bool   g_switchingTarget         = false;
uint64 g_whenBlockedSetStartTime = 0;

void Main() {
    InitAsync();
}

void OnDestroyed() {
    Cleanup();
}

void OnDisabled() {
    OnDestroyed();
}

void Render() {
    if (false
        or !S_Enabled
        or (true
            and S_HideWithGame
            and !UI::IsGameUIVisible()
        )
        or (true
            and S_HideWithOP
            and !UI::IsOverlayShown()
        )
    ) {
        return;
    }

    if (UI::Begin(PLUGIN_TITLE + "###main-" + PLUGIN_META.ID, S_Enabled)) {
        RenderWindow();
    }
    UI::End();
}

void RenderMenu() {
    if (UI::MenuItem(PLUGIN_TITLE, "", S_Enabled)) {
        S_Enabled = !S_Enabled;
    }
}

void Update(float dt) {
    g_dt = dt;
}
