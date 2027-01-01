const uint    MAX_UINT     = 0xffffffff;
const uint64  NULL         = 0x0;
const string  PLUGIN_COLOR = "\\$fff";
const string  PLUGIN_ICON  = Icons::SnapchatGhost;
Meta::Plugin@ PLUGIN_META  = Meta::ExecutingPlugin();
const string  PLUGIN_TITLE = PLUGIN_COLOR + PLUGIN_ICON + "\\$g " + PLUGIN_META.Name;

const int DEFAULT_SCRUBBER_WINDOW_FLAGS = 0
    | UI::WindowFlags::AlwaysAutoResize
    | UI::WindowFlags::NoFocusOnAppearing
    | UI::WindowFlags::NoNavFocus
    | UI::WindowFlags::NoNavInputs
    | UI::WindowFlags::NoTitleBar
;

bool   g_clickedRecordSpectate   = false;
bool   g_desync                  = false;
bool   g_doSwitchTarget          = false;
float  g_dt;
uint   g_lastRequestedSpecId     = MAX_UINT;
int    g_lastSetStartTime        = -1;
string g_lastSpectatedLogin;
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

void OnEnabled() {
    // this is the cleanest way to make sure everything is in a valid state
    Meta::ReloadPlugin(PLUGIN_META);
}

void OnSettingsChanged() {
    if (S_SoftenSoundsPaused) {
        if (false
            or Playback::pauseAt != -1.0f
            or Playback::scrubAt != -1.0f
            or Playback::speed != 1.0f  // TODO sounds with nonstandard speed
        ) {
            Sounds::Soften();
        } else {
            Sounds::Restore();
        }
    } else {
        Sounds::Restore();
    }
}

void Render() {
    if (S_Debug) {  // debug window disregards visibility settings
        if (UI::Begin(
            PLUGIN_TITLE + " (debug)###debug-" + PLUGIN_META.ID,
            S_Debug,
            UI::GetDefaultWindowFlags() | UI::WindowFlags::NoFocusOnAppearing
        )) {
            RenderDebug();
        }
        UI::End();
    }

    if (false
        or !S_Scrubber
        or !g_run
        or (true
            and S_HideWithGame
            and !UI::IsGameUIVisible()
        )
        or (true
            and S_HideWithOP
            and !UI::IsOverlayShown()
        )
        or !SpectatingGhost()
    ) {
        return;
    }

    int flags = UI::GetDefaultWindowFlags() | DEFAULT_SCRUBBER_WINDOW_FLAGS;
    if (!UI::IsOverlayShown()) {
        flags |= UI::WindowFlags::NoMove;
    }

    if (UI::Begin(PLUGIN_TITLE + "###main-" + PLUGIN_META.ID, S_Scrubber, flags)) {
        RenderScrubber();
    }
    UI::End();
}

void RenderMenu() {
    if (UI::MenuItem(PLUGIN_TITLE, "", S_Scrubber)) {
        S_Scrubber = !S_Scrubber;
    }
}

void Update(float dt) {
    g_dt = dt;
}
