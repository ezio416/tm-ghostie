// - all Dev:: (and related) calls for the plugin live here (and in Events.as)
// - this should make it easier for maintainers and reviewers
// - namespaced so source files can be grepped for "Danger::"

namespace Danger {
    // offsets
    const uint16 O_APP_BACK_TO_MAIN_MENU_REQUESTED = GetMemberOffset("CGameCtnApp", "Editor") - 0x24;

    bool GetBackToMainMenuRequested(CGameCtnApp@ App) {
        if (!Safety::ShouldRun()) {
            return false;
        }

        return Dev::GetOffsetUint32(App, O_APP_BACK_TO_MAIN_MENU_REQUESTED) > 0;
    }

    uint16 GetMemberOffset(const string&in className, const string&in memberName) {
        return Reflection::GetType(className).GetMember(memberName).Offset;
    }

    uint64 GetPointer(CMwNod@ Nod) {
        return Dev::ForceCast<uint64>(Nod).Get();
    }
}
