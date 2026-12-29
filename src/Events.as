namespace Events {
    namespace Hooks {
        const uint JMP     = 0x1;  // length of JMP instruction
        const uint JMP_OFF = 0x4;  // length of JMP instruction's relative offset

        FunctionHook updateGPSClipTime(
            "f3 0f 59 c7 f3 0f 5d c8 e8 ?? ?? ?? ?? 0f 2f",
            "Events::Hooks::_UpdateGPSClipTime",
            0x8
        );

        const Hook@[] hooks = {
            updateGPSClipTime
        };

        /*
        hooking at exactly a jump or call instruction causes an issue - because it jumps to
        a relative offset, and we move the exact bytes that were at our hook location to the
        cave, the game jumps into our cave, then jumps to a relative offset from the cave,
        which is likely null bytes, so it crashes. to fix this, when hooking we adjust the
        relative offset from the cave so the execution path hits the intended instruction.
        */
        class FunctionHook : Hook {
            private bool funcHookActive = false;
            uint64       funcPtr        = NULL;
            int          newRelOffset   = 0x0;
            int          oldRelOffset   = 0x0;

            FunctionHook(
                const string&in pattern,
                const string&in func,
                const uint      offset  = 0x0,
                const uint      padding = 0x0
            ) {
                super(pattern, func, offset, padding);
            }

            bool Start() override {
                if (false
                    or byteCount != JMP + JMP_OFF
                    or !Hook::Start()
                ) {
                    return false;
                }

                if (funcHookActive) {
                    return true;
                }

                const string funcName = "Events::Hooks::FunctionHook::Start";

                oldRelOffset = Dev::ReadInt32(cavePtr + JMP);
                funcPtr = ptr + offset + JMP + JMP_OFF + oldRelOffset;
                newRelOffset = funcPtr - cavePtr - (JMP + JMP_OFF);

                Dev::Write(cavePtr + JMP, newRelOffset);

                LogTrace(
                    "fixed relative offset for " + func + " (cave at " + Text::FormatPointer(cavePtr)
                        + ", intended jump location is " + (Text::FormatPointer(funcPtr)) + ")",
                    funcName
                );
                funcHookActive = true;
                return true;
            }

            bool Stop() override {
                if (false
                    or !funcHookActive
                    or cavePtr == NULL
                ) {
                    return false;
                }

                const string funcName = "Events::Hooks::FunctionHook::Stop";

                Dev::Write(cavePtr + JMP, oldRelOffset);

                LogTrace("restored relative offset for " + func, funcName);
                funcHookActive = false;
                return Hook::Stop();
            }
        }

        class Hook {
            bool           active    = false;
            uint           byteCount = 0x0;
            uint64         cavePtr   = NULL;
            string         func;
            Dev::HookInfo@ hook;
            uint           offset;
            string         oldBytes;
            uint           padding;
            string         pattern;
            uint64         ptr;

            /*
            who says angelscript doesn't have reflection?
            */
            string get_className() const final {
                if (cast<FunctionHook>(this) !is null) {
                    return "Events::Hooks::FunctionHook";
                }

                return "Events::Hooks::Hook";
            }

            Hook(const string&in pattern, const string&in func, const uint offset = 0x0, const uint padding = 0x0) {
                const string funcName = className;

                this.pattern = pattern;
                this.func = func;
                this.offset = offset;
                this.padding = padding;

                ptr = Dev::FindPattern(pattern);
                if (ptr == NULL) {
                    LogWarn("pattern not found: " + pattern, funcName);
                    return;
                }

                byteCount = JMP + JMP_OFF + padding;
                oldBytes = Read();
            }

            ~Hook() {
                Stop();
            }

            string Read() const {
                return ptr == NULL ? "" : Dev::Read(ptr + offset, byteCount).ToLower();
            }

            /*
            returns true when the hook is active, whether or not it already was
            */
            bool Start() {
                if (false
                    or active
                    or cavePtr != NULL
                    or hook !is null
                ) {
                    return true;
                }

                if (false
                    or ptr == NULL
                    or func.Length == 0
                ) {
                    return false;
                }

                const string funcName = "Events::Hooks::Hook::Start";

                const string existing = Read();
                if (existing != oldBytes) {
                    LogWarn(
                        "unexpected bytes at " + Text::FormatPointer(ptr + offset)
                            + ", found " + existing + " instead of " + oldBytes,
                        funcName
                    );
                    return false;
                }

                try {
                    @hook = Dev::Hook(ptr + offset, padding, func);
                    cavePtr = ptr + offset + JMP + JMP_OFF + Dev::ReadInt32(ptr + offset + JMP);
                    active = true;
                    LogTrace("hooked " + func + " at " + Text::FormatPointer(ptr + offset), funcName);
                    return true;
                } catch {
                    LogError(getExceptionInfo(), funcName);
                    return false;
                }
            }

            /*
            returns true when we actually did work to unhook
            */
            bool Stop() {
                if (false
                    or !active
                    or cavePtr == NULL
                    or hook is null
                    or ptr == NULL
                    or func.Length == 0
                ) {
                    return false;
                }

                const string funcName = "Events::Hooks::Hook::Stop";

                const uint64 existing = ptr + offset + JMP + JMP_OFF + Dev::ReadInt32(ptr + offset + JMP);
                if (existing != cavePtr) {
                    LogWarn(
                        "unexpected pointer at " + Text::FormatPointer(ptr + offset)
                            + ", found " + Text::FormatPointer(existing)
                            + " instead of " + Text::FormatPointer(cavePtr),
                        funcName
                    );
                }

                Dev::Unhook(hook);
                @hook = null;
                cavePtr = NULL;
                active = false;
                LogTrace("unhooked " + func + " from " + Text::FormatPointer(ptr + offset), funcName);
                return true;
            }
        }

        void Stop() {
            for (uint i = hooks.Length; i --> 0;) {
                hooks[i].Stop();
            }

            LogTrace("done", "Events::Hooks::Stop");
        }

        void _UpdateGPSClipTime(CGameCtnMediaClipPlayer@ rbx) {
            if (rbx !is null) {
                Triggers::OnUpdateGPSClipTime(rbx);
            }
        }
    }

    namespace Intercepts {
        const Intercept@[] intercepts = {
            Intercept("CGameScriptHandlerPlaygroundInterface", "CloseInGameMenu", _CloseInGameMenu),
            Intercept("CSmArenaRulesMode", "Ghosts_SetStartTime", _Ghosts_SetStartTime),
            Intercept("CGamePlaygroundUIConfig", "Spectator_SetForcedTarget_Ghost", _Spectator_SetForcedTarget_Ghost)
        };

        class Intercept {
            bool                  active = false;
            string                cls;
            Dev::ProcInterceptEx@ func;
            string                proc;

            Intercept(const string&in cls, const string&in proc, Dev::ProcInterceptEx@ func) {
                this.cls = cls;
                this.proc = proc;
                @this.func = func;
            }

            ~Intercept() {
                Stop();
            }

            bool Start() {
                if (active) {
                    return true;
                }

                if (false
                    or cls.Length == 0
                    or proc.Length == 0
                    or func is null
                ) {
                    return false;
                }

                const string funcName = "Events::Intercepts::Intercept::Start";

                try {
                    Dev::InterceptProc(cls, proc, func);
                    active = true;
                    LogTrace(cls + "::" + proc, funcName);
                    return true;
                } catch {
                    LogError(cls + "::" + proc + ": " + getExceptionInfo(), funcName);
                    return false;
                }
            }

            void Stop() {
                if (false
                    or !active
                    or cls.Length == 0
                    or proc.Length == 0
                    or func is null
                ) {
                    return;
                }

                const string funcName = "Events::Intercepts::Intercept::Stop";

                try {
                    Dev::ResetInterceptProc(cls, proc, func);
                    active = false;
                    LogTrace(cls + "::" + proc, funcName);
                } catch {
                    LogError(cls + "::" + proc + ": " + getExceptionInfo(), funcName);
                }
            }
        }

        void Start() {
            const string funcName = "Events::Intercepts::Start";

            if (!g_run) {
                LogWarn("plugin is not running", funcName);
                return;
            }

            for (uint i = intercepts.Length; i --> 0;) {
                if (!intercepts[i].Start()) {
                    Stop();
                    g_run = false;
                    return;
                }
            }

            LogTrace("done", funcName);
        }

        void Stop() {
            for (uint i = intercepts.Length; i --> 0;) {
                intercepts[i].Stop();
            }

            LogTrace("done", "Events::Intercepts::Stop");
        }

        bool _CloseInGameMenu(CMwStack&in stack, CMwNod@) {
            if (stack.CurrentEnum(0) == int(CGameScriptHandlerPlaygroundInterface::EInGameMenuResult::Quit)) {
                Triggers::OnCloseInGameMenu();
            }

            return true;
        }

        bool _Ghosts_SetStartTime(CMwStack&in stack, CMwNod@) {
            return Triggers::OnGhostsSetStartTime(stack.CurrentInt(0));
        }

        bool _Spectator_SetForcedTarget_Ghost(CMwStack&in stack, CMwNod@) {
            g_lastRequestedSpecId = stack.CurrentId(0).Value;
            return Triggers::OnSpectatorSetForcedTargetGhost();
        }
    }

    namespace ML {
        const MLHook::HookMLEventsByType@[] hooks = {
            RecordSpectate(),
            RecordToggleGhost(),
            RecordUpdatePBGhostVisibility()
        };

        class RecordSpectate : MLHook::HookMLEventsByType {
            RecordSpectate() {
                super("TMGame_Record_Spectate");
            }

            void OnEvent(MLHook::PendingEvent@ event) override {
                Triggers::OnRecordSpectate(event);
            }
        }

        class RecordToggleGhost : MLHook::HookMLEventsByType {
            RecordToggleGhost() {
                super("TMGame_Record_ToggleGhost");
            }

            void OnEvent(MLHook::PendingEvent@ event) override {
                Triggers::OnRecordToggleGhost(event);
            }
        }

        class RecordUpdatePBGhostVisibility : MLHook::HookMLEventsByType {
            RecordUpdatePBGhostVisibility() {
                super("TMGame_Record_UpdatePBGhostVisibility");
            }

            void OnEvent(MLHook::PendingEvent@ event) override {
                Triggers::OnRecordUpdatePBGhostVisibility(event);
            }
        }

        string EventToString(MLHook::PendingEvent@ event) {
            string ret = "event (\\$aaf" + event.type + "\\$g) with data <";
            for (uint i = 0; i < event.data.Length; i++) {
                if (i > 0) {
                    ret += ", ";
                }
                ret += "\\$aaf" + event.data[i] + "\\$g";
            }
            return ret + ">";
        }

        void Start() {
            const string funcName = "Events::ML::Start";

            if (!g_run) {
                LogWarn("plugin is not running", funcName);
                return;
            }

            for (uint i = hooks.Length; i --> 0;) {
                MLHook::RegisterMLHook(hooks[i], hooks[i].type, true);
            }

            LogTrace("done", funcName);
        }

        void Stop() {
            MLHook::UnregisterMLHooksAndRemoveInjectedML();

            LogTrace("done", "Events::ML::Stop");
        }
    }

    namespace Triggers {
        void OnBackToMainMenu() {
            const string funcName = "Events::Triggers::OnBackToMainMenu";
            LogPrint("", funcName);
            // TODO OnBackToMainMenu
        }

        void OnCloseInGameMenu() {
            const string funcName = "Events::Triggers::OnCloseInGameMenu";
            LogPrint("", funcName);
            // TODO OnCloseInGameMenu
        }

        bool OnGhostsSetStartTime(const int time) {
            if (time == g_lastSetStartTime) {
                return true;
            }

            const string funcName = "Events::Triggers::OnGhostsSetStartTime";

            if (true
                and Playback::pauseAt == -1
                and g_desync
                and time != -1
            ) {
                LogWarn("blocking " + time + " (desynced)", funcName);

                g_whenBlockedSetStartTime = Time::Now;

                return false;
            }

            if (true
                and g_clickedRecordSpectate
                and time != -1
            ) {
                LogWarn("blocking " + time + " (switching ghost)", funcName);

                g_whenBlockedSetStartTime = Time::Now;

                return false;
            }

            if (false
                or Playback::pauseAt == -1
                or time == -1
            ) {
                return true;
            }

            LogWarn("blocking " + time, funcName);

            g_whenBlockedSetStartTime = Time::Now;

            // auto App = cast<CTrackMania>(GetApp());

            // if (true
            //     and App.CurrentPlayground !is null
            //     and App.CurrentPlayground.UIConfigs.Length > 0
            //     and App.CurrentPlayground.UIConfigs[0] !is null
            // ) {
            //     App.CurrentPlayground.UIConfigs[0].Spectator_SetForcedTarget_Ghost(MwId(g_lastRequestedSpecId));
            // }

            return false;
        }

        void OnRecordSpectate(MLHook::PendingEvent@ event) {
            const string funcName = "Events::Triggers::OnRecordSpectate";
            LogPrint(ML::EventToString(event), funcName);
            g_clickedRecordSpectate = true;
        }

        void OnRecordToggleGhost(MLHook::PendingEvent@ event) {
            // const string funcName = "Events::Triggers::OnRecordToggleGhost";
            // LogPrint(ML::EventToString(event), funcName);
            // TODO OnRecordToggleGhost
            // actually this might not be needed?
        }

        void OnRecordUpdatePBGhostVisibility(MLHook::PendingEvent@ event) {
            // const string funcName = "Events::Triggers::OnRecordUpdatePBGhostVisibility";
            // LogPrint(ML::EventToString(event), funcName);
            // TODO OnRecordUpdatePBGhostVisibility
            // actually this might not be needed?
        }

        bool OnSpectatorSetForcedTargetGhost() {
            const string funcName = "Events::Triggers::OnSpectatorSetForcedTargetGhost";
            // LogTrace("", funcName);

            NGameGhostClips_SMgr@ Mgr = Danger::GetGhostClipsManager(GetApp().GameScene);
            if (Mgr is null) {
                g_lastSpectatedLogin = "";
            } else {
                NGameGhostClips_SClipPlayerGhost@ Ghost = Danger::GetGhostFromInstanceId(Mgr, g_lastRequestedSpecId);
                if (true
                    and Ghost !is null
                    and Ghost.GhostModel !is null
                ) {
                    const string login = Ghost.GhostModel.GhostLogin;

                    if (g_lastSpectatedLogin != login) {
                        g_lastSpectatedLogin = login;
                        LogTrace("now spectating: " + login, funcName);
                    }
                }
            }

            if (true
                and !g_clickedRecordSpectate
                and g_whenBlockedSetStartTime > 0
                and g_whenBlockedSetStartTime + 25 >= Time::Now
                and SpectatingGhost()
            ) {
                LogWarn("blocking (blocked start time)", funcName);
                return false;
            }

            g_clickedRecordSpectate = false;

            if (Playback::pauseAt != -1) {
                g_doSwitchTarget = true;
            }

            return true;
        }

        void OnUpdateGPSClipTime(CGameCtnMediaClipPlayer@ ClipPlayer) {
            const string funcName = "Events::Triggers::OnUpdateGPSClipTime";
            LogPrint(ClipPlayer.IdName, funcName);
            // TODO OnUpdateGPSClipTime
        }
    }
}
