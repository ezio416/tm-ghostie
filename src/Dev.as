// - all Dev:: (and related) calls for the plugin live here (and in Events.as)
// - this should make it easier for maintainers and reviewers
// - namespaced so source files can be grepped for "Danger::"

namespace Danger {
    // indices
    const uint I_SCENE_GHOST_CLIPS_MGR = 37;

    // offsets
    const uint16 O_APP_BACK_TO_MAIN_MENU_REQUESTED = GetMemberOffset("CGameCtnApp", "Editor") - 0x24;
    const uint16 O_SCENE_MANAGER_COUNT             = 0x8;
    const uint16 O_SCENE_MANAGERS                  = 0x10;

    bool GetBackToMainMenuRequested(CGameCtnApp@ App) {
        if (!Safety::ShouldRun()) {
            return false;
        }

        return Dev::GetOffsetUint32(App, O_APP_BACK_TO_MAIN_MENU_REQUESTED) > 0;
    }

    NGameGhostClips_SMgr@ GetGhostClipsManager(ISceneVis@ Scene) {
        if (!Safety::ShouldRun()) {
            return null;
        }

        const uint mgrCount = Dev::GetOffsetUint32(Scene, O_SCENE_MANAGER_COUNT);
        if (I_SCENE_GHOST_CLIPS_MGR >= mgrCount) {
            return null;
        }

        auto nod = Dev::GetOffsetNod(Scene, O_SCENE_MANAGERS + 0x8 * I_SCENE_GHOST_CLIPS_MGR);
        if (nod is null) {
            return null;
        }

        return Dev::ForceCast<NGameGhostClips_SMgr@>(nod).Get();
    }

    uint16 GetMemberOffset(const string&in className, const string&in memberName) {
        return Reflection::GetType(className).GetMember(memberName).Offset;
    }

    uint64 GetPointer(CMwNod@ Nod) {
        return Dev::ForceCast<uint64>(Nod).Get();
    }
}
