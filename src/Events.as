namespace Events {
    namespace Hooks {
        class Hook {
            ;
        }

        void Start() {
            const string funcName = "Events::Hooks::Start";

            if (!g_run) {
                LogWarn("plugin is not running", funcName);
                return;
            }

            ;
        }

        void Stop() {
            ;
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
                    LogError(getExceptionInfo());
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

        bool _Spectator_SetForcedTarget_Ghost(CMwStack&in, CMwNod@) {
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
            const string funcName = "Events::Triggers::OnGhostsSetStartTime";
            if (false
                or Playback::pauseAt == -1
                or time == -1
                or time == g_lastSetStartTime
            ) {
                return true;
            }

            LogWarn("blocking " + time, funcName);

            g_whenBlockedSetStartTime = Time::Now;

            auto App = cast<CTrackMania>(GetApp());

            if (true
                and App.CurrentPlayground !is null
                and App.CurrentPlayground.UIConfigs.Length > 0
                and App.CurrentPlayground.UIConfigs[0] !is null
            ) {
                App.CurrentPlayground.UIConfigs[0].Spectator_SetForcedTarget_Ghost(MwId(2));
            }

            return false;
        }

        void OnRecordSpectate(MLHook::PendingEvent@ event) {
            const string funcName = "Events::Triggers::OnRecordSpectate";
            LogPrint(ML::EventToString(event), funcName);
            g_clickedRecordSpectate = true;
        }

        void OnRecordToggleGhost(MLHook::PendingEvent@ event) {
            const string funcName = "Events::Triggers::OnRecordToggleGhost";
            LogPrint(ML::EventToString(event), funcName);
            // TODO OnRecordToggleGhost
        }

        void OnRecordUpdatePBGhostVisibility(MLHook::PendingEvent@ event) {
            const string funcName = "Events::Triggers::OnRecordUpdatePBGhostVisibility";
            LogPrint(ML::EventToString(event), funcName);
            // TODO OnRecordUpdatePBGhostVisibility
        }

        bool OnSpectatorSetForcedTargetGhost() {
            const string funcName = "Events::Triggers::OnSpectatorSetForcedTargetGhost";
            LogTrace("", funcName);

            if (true
                and !g_clickedRecordSpectate
                and g_whenBlockedSetStartTime > 0
                and g_whenBlockedSetStartTime + 25 >= Time::Now
                and ViewingGhost()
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
    }
}
