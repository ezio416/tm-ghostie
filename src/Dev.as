// - all Dev:: (and related) calls for the plugin live here (and in Events.as)
// - this should make it easier for maintainers and reviewers
// - namespaced so source files can be grepped for "Danger::"

// valid for game version 2026-12-01_21_31

namespace Danger {
    // indices
    const uint I_SCENE_GHOST_CLIPS_MGR = 37;

    // offsets
    const uint16 O_APP_BACK_TO_MAIN_MENU_REQUESTED = GetMemberOffset("CGameCtnApp", "Editor") - 0x24;
    const uint16 O_ARENA_RULES_GHOSTS_START        = GetMemberOffset("CSmArenaRules", "RulesStateEndTime") + 0x4;
    const uint16 O_CLIP_PLAYER_CURRENT_TIME        = GetMemberOffset("CGameCtnMediaClipPlayer", "EdMediaTracks") + 0x2d0;
    const uint16 O_CLIP_PLAYER_GHOST_VISENTUID     = GetMemberOffset("NGameGhostClips_SClipPlayerGhost", "VisEntUId");
    const uint16 O_CLIP_PLAYER_START_TIME          = GetMemberOffset("CGameCtnMediaClipPlayer", "EdMediaTracks") + 0x2b0;
    const uint16 O_CLIPS_MGR_GHOST_INSTANCE_IDS    = GetMemberOffset("NGameGhostClips_SMgr", "Ghosts") + 0x10;
    const uint16 O_CLIPS_MGR_MAIN_CLIP_PLAYER      = 0x30;
    const uint16 O_CLIPS_MGR_PB_CLIP_PLAYER        = O_CLIPS_MGR_MAIN_CLIP_PLAYER + 0x20;
    const uint16 O_SCENE_MANAGER_COUNT             = 0x8;
    const uint16 O_SCENE_MANAGERS                  = 0x10;

    bool GetBackToMainMenuRequested(CGameCtnApp@ App) {
        if (!Safety::ShouldRun()) {
            return false;
        }

        return Dev::GetOffsetUint32(App, O_APP_BACK_TO_MAIN_MENU_REQUESTED) > 0;
    }

    float GetClipPlayerCurrentTime(CGameCtnMediaClipPlayer@ ClipPlayer) {
        if (!Safety::ShouldRun()) {
            return 0.0f;
        }

        return Dev::GetOffsetFloat(ClipPlayer, O_CLIP_PLAYER_CURRENT_TIME);
    }

    /*
    this function may seem stupid because VisEntUId is exposed on NGameGhostClips_SClipPlayerGhost, however its type is
    a TSceneUId which we can't do much with. I tried force casting to a uint32, but it gave me a garbage value.
    */
    uint GetClipPlayerGhostVisEntUId(NGameGhostClips_SClipPlayerGhost@ Ghost) {
        if (!Safety::ShouldRun()) {
            return 0xff00000;  // default
        }

        return Dev::GetOffsetUint32(Ghost, O_CLIP_PLAYER_GHOST_VISENTUID);
    }

    NGameGhostClips_SMgr@ GetGhostClipsManager(ISceneVis@ Scene) {
        if (!Safety::ShouldRun()) {
            return null;
        }

        const uint mgrCount = Dev::GetOffsetUint32(Scene, O_SCENE_MANAGER_COUNT);
        if (I_SCENE_GHOST_CLIPS_MGR >= mgrCount) {
            return null;
        }

        auto Nod = Dev::GetOffsetNod(Scene, O_SCENE_MANAGERS + 0x8 * I_SCENE_GHOST_CLIPS_MGR);
        if (Nod is null) {
            return null;
        }
            return null;
        }

        return Dev::ForceCast<NGameGhostClips_SMgr@>(nod).Get();
    }

    uint GetGhostsStartTime(CSmArenaRules@ Rules) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint32(Rules, O_ARENA_RULES_GHOSTS_START);
    }

    CGameCtnMediaClipPlayer@ GetMainClipPlayer(NGameGhostClips_SMgr@ Mgr) {
        if (!Safety::ShouldRun()) {
            return null;
        }

        auto Nod = Dev::GetOffsetNod(Mgr, O_CLIPS_MGR_MAIN_CLIP_PLAYER);
        if (Nod is null) {
            return null;
        }

        return cast<CGameCtnMediaClipPlayer>(Nod);
    }

    uint16 GetMemberOffset(const string&in className, const string&in memberName) {
        return Reflection::GetType(className).GetMember(memberName).Offset;
    }

    CGameCtnMediaClipPlayer@ GetPBClipPlayer(NGameGhostClips_SMgr@ Mgr) {
        if (!Safety::ShouldRun()) {
            return null;
        }

        auto Nod = Dev::GetOffsetNod(Mgr, O_CLIPS_MGR_PB_CLIP_PLAYER);
        if (Nod is null) {
            return null;
        }

        return cast<CGameCtnMediaClipPlayer>(Nod);
    }

    uint64 GetPointer(CMwNod@ Nod) {
        return Dev::ForceCast<uint64>(Nod).Get();
    }

    void SetClipPlayerCurrentTime(CGameCtnMediaClipPlayer@ ClipPlayer, const float time) {
        if (!Safety::ShouldRun()) {
            return;
        }

        Dev::SetOffset(ClipPlayer, O_CLIP_PLAYER_CURRENT_TIME, time);
    }
}

namespace Patches {
    Patch noPauseStutter1("f3 0f 11 91 ?? ?? 00 00 76 17 0f 2f 91", "90 90 90 90 90 90 90 90");
    Patch noPauseStutter2("cd cc 4c 3e f3 0f 11 89 ?? ?? 00 00 c3", "90 90 90 90 90 90 90 90", 0x4);
    Patch wheelInteractions("89 91 ?? ?? 00 00 8b 05 ?? ?? ?? ?? 48 89 7c", "90 90 90 90 90 90");

    const Patch@[] patches = {
        noPauseStutter1,
        noPauseStutter2,
        wheelInteractions
    };

    class Patch {
        bool   active    = false;
        uint   byteCount = 0x0;
        string newBytes;
        uint   offset;
        string oldBytes;
        string pattern;
        uint64 ptr;

        Patch(const string&in pattern, const string&in newBytes, const uint offset = 0x0) {
            const string funcName = "Patches::Patch";

            this.pattern = pattern;
            this.newBytes = newBytes;
            this.offset = offset;

            ptr = Dev::FindPattern(pattern);
            if (ptr == NULL) {
                LogWarn("pattern not found: " + pattern, funcName);
                return;
            }

            byteCount = (newBytes.Trim().Length + 1) / 3;
            oldBytes = Read();
        }

        string Read() const {
            return ptr == NULL ? "" : Dev::Read(ptr + offset, byteCount).ToLower();
        }

        void Start() {
            if (false
                or active
                or ptr == NULL
                or newBytes.Length == 0
            ) {
                return;
            }

            const string funcName = "Patches::Patch::Start";

            const string existing = Read();
            if (existing != oldBytes) {
                LogWarn(
                    "unexpected bytes at " + Text::FormatPointer(ptr + offset)
                        + ", found " + existing + " instead of " + oldBytes,
                    funcName
                );
                return;
            }

            Dev::Patch(ptr + offset, newBytes);
            LogTrace(
                "patched bytes at " + Text::FormatPointer(ptr + offset) + " to " + newBytes + " (was " + existing + ")",
                funcName
            );
            active = true;
        }

        void Stop() {
            if (false
                or !active
                or ptr == NULL
                or oldBytes.Length == 0
            ) {
                return;
            }

            const string funcName = "Patches::Patch::Stop";

            const string existing = Dev::Read(ptr + offset, (newBytes.Trim().Length + 1) / 3);
            if (existing != newBytes) {
                LogWarn(
                    "unexpected bytes at " + Text::FormatPointer(ptr + offset)
                        + ", found " + existing + " instead of " + newBytes,
                    funcName
                );
                return;
            }

            Dev::Patch(ptr + offset, oldBytes);
            LogTrace(
                "patched bytes at " + Text::FormatPointer(ptr + offset)
                    + " back to " + oldBytes + " (was " + existing + ")",
                funcName
            );
            active = false;
        }
    }

    void Stop() {
        for (uint i = patches.Length; i --> 0;) {
            patches[i].Stop();
        }

        LogTrace("done", "Patches::Stop");
    }
}
