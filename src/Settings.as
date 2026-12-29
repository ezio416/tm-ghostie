[Setting category="General" name="Show scrubber while spectating ghost"]
bool S_Scrubber = true;

[Setting category="General" name="Show/hide with game UI" enableif="S_Scrubber"]
bool S_HideWithGame = true;

[Setting category="General" name="Show/hide with Openplanet UI" enableif="S_Scrubber"]
bool S_HideWithOP = false;

[Setting category="General" name="Soften car and wind sounds while paused or scrubbing"]
bool S_SoftenSoundsPaused = true;

[Setting category="General" name="Softer volume" min=-100.0f max=0.0f enableif="S_SoftenSoundsPaused"]
float S_SofterVolume = -20.0f;

enum LogLevel {
    Error,
    Warning,
    Info,
    Debug,
    Trace
}

[Setting category="General" name="Log level"
description="'Debug' and 'Trace' add more info to all other logs as well. Don't select 'Trace' unless asked!"]
LogLevel S_LogLevel = LogLevel::Info;

[Setting category="General" name="Show debug window"]
bool S_Debug = false;


[Setting hidden]
string S_OverrideVersion;

// [SettingsTab name="Safety" icon="ExclamationTriangle" order=0]
// void SettingsTab_Safety() {
//     if (Safety::safe) {
//         UI::Text("safe :)");
//         return;
//     }

//     Safety::runAnyway = UI::Checkbox(
//         "\\$fa0Override safety and run plugin anyway",
//         Safety::runAnyway
//     );

//     if (Safety::runAnyway) {
//         UI::Indent(30.0f);

//         S_OverrideVersion = UI::Checkbox(
//             "\\$fa0Remember this game version (" + Safety::gameVersion + ")",
//             S_OverrideVersion.Length > 0
//         )
//             ? Safety::gameVersion
//             : ""
//         ;

//         UI::Indent(-30.0f);

//     } else {
//         S_OverrideVersion = "";
//     }

//     OnSettingsChanged();
// }
