namespace Safety {
    const vec4 NOTIFY_COLOR = vec4(0.9f, 0.5f, 0.0f, 0.8f);
    const string NOTIFY_MSG = "Looks like your game got an update! This plugin has been disabled."
        " If you want to risk crashing your game, you can override this safety check in the settings."
#if !DEPENDENCY_CURRENTEFFECTS
        " You can also try installing the optional dependency plugin 'Current Effects'."
#endif
    ;
    const string[] SAFE_GAME_VERSIONS = {
        "2026-02-02_17_51",
        "2026-07-22_18_27",
    };

    string gameVersion;
    bool   notified  = false;
    bool   runAnyway = false;
    bool   safe      = false;

    void Check() {
        if (safe) {
            return;
        }

        gameVersion = GetApp().SystemPlatform.ExeVersion;

        if (SAFE_GAME_VERSIONS.Find(gameVersion) != -1) {
            safe = true;
            return;
        }

#if DEPENDENCY_CURRENTEFFECTS
        if (CurrentEffects::Safe()) {
            safe = true;
            return;
        }
#endif
    }

    void NotifyUnsafe() {
        if (notified) {
            return;
        }

        UI::ShowNotification(PLUGIN_TITLE, NOTIFY_MSG, NOTIFY_COLOR, 20000);

        notified = true;
    }

    bool ShouldRun() {
        return safe or runAnyway;
    }
}
