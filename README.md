![](https://img.shields.io/badge/Signed-No-FF3333)
![](https://img.shields.io/badge/Game-TM-blue)

# Ghostie

## Introduction
[Ghosts++](https://openplanet.dev/plugin/ghosts-pp) is a very useful and popular plugin, however in 2026, the plugin was being automatically disabled by its game version check, and while this *is* a good thing (it prevents crashing the game unexpectedly until the developer can verify it still works or make any necessary changes), it lasted from February until September. We had dozens, if not hundreds, of players asking how to update the plugin because it wasn't working, so for each and every one of them, we walked them through overriding that check in the settings. I think at one point there was even a pinned post on Discord that we started linking to.

## Openplanet and Trackmania Updates
On 2026-10-03, Openplanet [released an update](https://openplanet.dev/download/version/333) on the edge branch. This included an update to the Angelscript language itself, which broke an exported function Ghosts++ was providing, and ultimately made it fail to compile. I made a [pull request](https://github.com/XertroV/tm-ghosts-plus-plus/pull/46) on 2026-10-13, fixing the compilation issue. This sat dormant for over 2 months. On 2026-12-15, Trackmania released their [Update 2027](https://www.trackmania.com/news/9377) (even though they claimed the vistas update in January would be the last content update for the game). This broke Openplanet, which forced Miss to release a public update right away, including the changes in the edge branch with it. This means that for everyone who played Trackmania's new update and had Ghosts++ installed, it failed to compile. Questions started pouring in again, and Miss decided to push a quick fix to the plugin just so it would compile for everyone again.

## Purpose
I started code-golfing Ghosts++ as part a recent project of mine to do so for a lot of plugins (this was the 4th one thus far). In case you're unaware, "code golf" is a fun game programmers play where they try to shrink a piece of source code into as few characters as possible. This is usually done by removing abstractions, dead code paths, comments, whitespace, and more. There will also be some optimizations done in order to reduce the amount of work the program is doing, and therefore the number of legitimate code paths to take. Right away, this may sound like a great thing for performance, considering the primary way to make computers faster is to make them literally do less, but it is actually often the case that performance and source code length are inversely related. You *could* get a faster program, but you *probably* won't. You can also get pretty extreme and make the code completely obfuscated, but I choose not to do so.

Why would someone want to do this then? It sounds like a lot of work for no benefit. I like code golf for the following
reasons:
  - it breaks a codebase down to its constituent parts, or "atoms" - the smallest blocks of code that accomplish
definable, individual tasks
  - it forces one to look at every part of a codebase many times over, reinforcing understanding
  - it's fun!

In doing this for Ghosts++, I found myself at a point where I felt I could write something new to accomplish the same goals, but in a way that keeps more of the future in mind. Plugin developers have lives and sometimes move on, even though their works are still being used by thousands and still need love and care. I want Ghostie (and most of my plugins, there are a lot) to be more maintainable for someone else looking at it later. I did technically work in software, but I don't know (or really care to know) the "best" practices for software development, so don't expect that. Expect an approach to maintainability that is explained through comments and this document. I also want Ghostie to exist simply as an alternative. Ghosts++ used to be the alternative to [Ghost Scrubber]( https://openplanet.dev/plugin/ghostscrubber), then that broke, so we have been left with Ghosts++ as the only option, and as a result, it became quite relied upon.

## Real Stupidity
I see code as a form of art. When I write code, every single character is purposefully placed. This is not true when a computer writes the code for you. I only use real stupidity in my projects (including documentation like this).

## Dependencies (and the opposite?)
Ghostie requires [MLHook](https://openplanet.dev/plugin/mlhook). Ghostie also blocks Ghosts++ from loading, largely due to the fact both plugins need to make hooks in the same places and it is complicated to make that work safely.

## How Ghostie Works
[`CSmArenaRulesMode`](https://next.openplanet.dev/ShootMania/CSmArenaRulesMode)`.Ghosts_SetStartTime(int StartTime)` sets the start time for ghosts while spectating them. Ghostie, like many other ghost plugins, is essentially just a complicated wrapper for this function. This object is found at `App.PlaygroundScript` when playing a map but is `null` while on a server. Pausing and scrubbing a GPS ghost works a bit differently.

### Cleanup
Ghostie should be quite good about cleaning up its remnants upon unloading or disabling. If there is anything that feels like it isn't being cleaned up properly (besides the fade animations), [please report it!](https://github.com/ezio416/tm-ghostie/issues)

### Events
- #### Hooks (`Dev::Hook`)
  - ##### _UpdateGPSClipTime
    - gets the [`CGameCtnMediaClipPlayer`](https://next.openplanet.dev/Game/CGameCtnMediaClipPlayer) for the active GPS clip
    - used to set the clip player's start time for pausing/scrubbing
    - hooks a function call directly - this weirdness is explained in the source code
    - applied always (doesn't hurt and is simpler)

- #### Intercepts (`Dev::InterceptProc`)
  - ##### _CloseInGameMenu
    - [`CGameScriptHandlerPlaygroundInterface`](https://next.openplanet.dev/Game/CGameScriptHandlerPlaygroundInterface)`.CloseInGameMenu(CGameScriptHandlerPlaygroundInterface::EInGameMenuResult Result)`
    - detects the "exit" button from the pause menu
    - earliest known detection for map exit but requires vanilla menu interaction
    - same function that most plugins use to close the pause menu before exiting a map via `App.BackToMainMenu()`

  - ##### _Ghosts_SetStartTime
    - `CSmArenaRulesMode.Ghosts_SetStartTime(int StartTime)`
    - we block this call when:
      - the game switches which ghost we're spectating
      - we desynced from the game's ghost loop by pausing or scrubbing and it tries to restart it
    - same function I claim Ghostie is a wrapper for

  - ##### _Spectator_SetForcedTarget_Ghost
    - [`CGamePlaygroundUIConfig`](https://next.openplanet.dev/Game/CGamePlaygroundUIConfig)`.Spectator_SetForcedTarget_Ghost(MwId GhostInstanceId)`
    - we block this call when:
      - we just blocked [`Ghosts_SetStartTime`](#_ghosts_setstarttime) and the player didn't just choose another ghost to spectate in the records panel

- #### Manialink (`MLHook`)
  - ##### TMGame_Record_Spectate
    - triggered when the player clicks a name in the records panel to spectate

  - ##### TMGame_Record_ToggleGhost
    - triggered when the player clicks an "eye" icon in the records panel to add or remove a record

  - ##### TMGame_Record_UpdatePBGhostVisibility
    - triggered often, such as when the player clicks the "hide PB ghost" checkbox in the records panel

### Loops (`awaitable`)
**All loops are run in a default context unless one is specified*

- ##### CheckBackToMainMenu
  - runs with `Meta::RunContext::BeforeScripts`
  - used to detect when `App.BackToMainMenu()` is called
  - detects map exit 1 frame after [Events::Intercepts::_CloseInGameMenu](#_closeingamemenu)

- ##### GetTemporaryEngineSound
  - finds the temporary engine sound that gets created for stadium car ghosts when loading a map
  - loading a ghost on a new map creates a new temporary sound every time so we always have to look for it

- ##### HideFade
  - removes the fade in/out effects when ghosts start/end
  - looks through `App.Network.ClientManiaAppPlayground.UILayers` for element `"quad-fade"` and sets its size to `0,0`
  - only runs once on every map enter
  - it would be nice to leave this behavior in, but its animation runs on a fixed clock that desyncs from the ghosts when we pause or scrub
  - this is not cleaned up by Ghostie in any way, but you can just re-enter a map (with Ghostie disabled) to get it back

- ##### LoopDesyncedGhosts
  - checks if ghosts are at the end of the timer and restarts them
  - this is needed because we block the game's calls to restart ghosts

- ##### SetGhostsStartTime
  - sets ghosts' start time in order to pause or scrub them
  - also watches for a flag that the loaded ghosts changed and:
    - disables [Patches::NoPauseStutter](#nopausestutter) and re-enables on the next frame
    - if not done and we're paused, the game's camera gets stuck at the thumbnail location until time is resumed
    - flag gets set from various places, essentially it's a "pause state needs refreshing" flag

- ##### SetPhysicsTime
  - sets the physics time in the game scene to the pause time, scrub time, or the ghost's own time
  - this is a way to ensure reactor animations (and probably other things) display correctly, regardless of the playback state

- ##### WheelInteractionsPatch
  - applies [Patches::WheelInteractions](#wheelinteractions) while spectating a ghost

### Modes
Ghostie only works in solo mode while spectating a ghost or watching a GPS. This is to prevent any kind of cheating or accusations of such. If you find that the plugin is accessible in any other circumstance, [please report it!](https://github.com/ezio416/tm-ghostie/issues)

### Patches (`Dev::Patch`)
It's worth noting that `Patch` does the same thing as `Write` (except also returning the original bytes which are not used in this case), but is used explicitly in Ghostie for clarity of intention.

- ##### NoPauseStutter
  - prevents ghosts from stuttering when paused or scrubbing
  - actually 2 separate patches, but if only one patch (either) is used, one of the PB ghosts will desync
  - applied while paused or scrubbing

- ##### WheelInteractions
  - fixes ghosts' wheels' interactions with the environment, e.g. skids, smoke, etc.
  - applied while spectating a ghost

### Sounds
Sounds are handled in the same way as one of my other plugins, [Quieter](https://openplanet.dev/plugin/quieter). Upon initialization, the plugin loads [`CPlugSound`](https://next.openplanet.dev/Plug/CPlugSound) objects from GameData which seem to be safe to hold handles onto forever. When the setting is enabled and when playback is nonstandard, these sounds' volumes are reduced by the desired amount. The amazing thing is that this is persistent for the lifetime of the game, and applies to all [`CAudioSource`](https://next.openplanet.dev/Audio/CAudioSource)s that already exist or will. The downside is this - if not cleaned up properly, a full game restart is required to restore volumes back to their original states.

## Tests
Openplanet has a fairly new testing API which Ghostie makes some use of.

- ### HooksExist
  - checks that all patterns for hooks were found

- ### PatchesExist
  - checks that all patterns for patches were found

## Reverse Engineering Process
I use [Cheat Engine](https://www.cheatengine.org/) as my debugger and [Ghidra](https://github.com/NationalSecurityAgency/ghidra) as my disassembler. Yes, there are better tools than Cheat Engine for this (please keep in mind I'm on Linux though), and yes I know even Ghidra has a debugger, but I'm used to what I'm used to and I have a decent flow for finding offsets and function hooks. I have also written countless little helper plugins along the way to inspect the memory of certain objects, verify pointers, and various other things. Eventually I will make some video tutorials for everything I do relating to plugins.

<!-- ![Signed](https://img.shields.io/badge/Signed-Yes-00AA00) -->
<!-- ![Signed](https://img.shields.io/badge/Signed-School_Mode-CC1199) -->
<!-- ![Number of downloads](https://img.shields.io/badge/dynamic/json?query=downloads&url=https%3A%2F%2Fopenplanet.dev%2Fapi%2Fplugin%2F___&label=Downloads&color=purple) -->
<!-- ![Version](https://img.shields.io/badge/dynamic/json?query=version&url=https%3A%2F%2Fopenplanet.dev%2Fapi%2Fplugin%2F___&label=Version&color=red) -->
