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
            Intercept("CGameScriptHandlerPlaygroundInterface", "CloseInGameMenu", _CloseInGameMenu)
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

        bool _CloseInGameMenu(CMwStack&in stack, CMwNod@ nod) {
            if (stack.CurrentEnum(0) == int(CGameScriptHandlerPlaygroundInterface::EInGameMenuResult::Quit)) {
                Triggers::OnCloseInGameMenu();
            }

            return true;
        }
    }

    namespace Triggers {
        void OnBackToMainMenu() {
            const string funcName = "Events::Triggers::OnBackToMainMenu";
            LogPrint("frame: " + Time::FrameCount, funcName);
            // TODO OnBackToMainMenu
        }

        void OnCloseInGameMenu() {
            const string funcName = "Events::Triggers::OnCloseInGameMenu";
            LogPrint("frame: " + Time::FrameCount, funcName);
            // TODO OnCloseInGameMenu
        }
    }
}
