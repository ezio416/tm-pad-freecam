const float   HALF_PI      = Math::PI * 0.5f;
const string  PLUGIN_COLOR = "\\$f5f";
const string  PLUGIN_ICON  = Icons::Gamepad;
Meta::Plugin@ PLUGIN_META  = Meta::ExecutingPlugin();
const string  PLUGIN_TITLE = PLUGIN_COLOR + PLUGIN_ICON + "\\$g " + PLUGIN_META.Name;
const float   TWO_PI       = Math::PI * 2.0f;

void Main() {
    Safety::Check();

    if (S_OverrideVersion.Length > 0) {
        if (S_OverrideVersion == GetApp().SystemPlatform.ExeVersion) {
            Safety::runAnyway = true;
        } else {
            S_OverrideVersion = "";
        }
    }

    if (!Safety::ShouldRun()) {
        Safety::NotifyUnsafe();
    }

    if (true
        and S_Enabled
        and Safety::ShouldRun()
    ) {
        ToggleVanillaControls(false);
    }

    CGameControlCameraFree@ Cam;
    CInputScriptPad@ Pad;

    auto App = cast<CTrackMania>(GetApp());

    while (true) {
        yield();

        if (false
            or !S_Enabled
            or App.Viewport is null
        ) {
            continue;
        }

        auto Playground = cast<CSmArenaClient>(App.CurrentPlayground);
        if (false
            or Playground is null
            or Playground.GameTerminals.Length != 1  // check for splitscreen (unsupported)
            or Playground.GameTerminals[0] is null
            or Dev::GetOffsetUint16(Playground.GameTerminals[0], 0x30) == 0  // alt cam
        ) {
            @Cam = null;
            @Pad = null;
            continue;
        }

        @Cam = GetFreeCamControls();
        if (Cam is null) {
            @Pad = null;
            continue;
        }

        @Pad = GetPad();
        if (Pad is null) {
            @Cam = null;
            continue;
        }

        if (S_ClampPitch) {
            Cam.m_Pitch = Math::Clamp(Cam.m_Pitch, -HALF_PI, HALF_PI);
        }

        const float panSpeed = S_PanMultiplier / App.Viewport.AverageFps;
        const float panUp    = GetControlValue(Pad, S_PanUp);
        const float panDown  = GetControlValue(Pad, S_PanDown);
        const float panLeft  = GetControlValue(Pad, S_PanLeft);
        const float panRight = GetControlValue(Pad, S_PanRight);

        if (panUp > S_Deadzone) {
            Cam.m_Pitch -= panUp * panSpeed;
        }

        if (panDown > S_Deadzone) {
            Cam.m_Pitch += panDown * panSpeed;
        }

        if (panLeft > S_Deadzone) {
            Cam.m_Yaw += panLeft * panSpeed;
        }

        if (panRight > S_Deadzone) {
            Cam.m_Yaw -= panRight * panSpeed;
        }

        const float moveSpeed    = S_MoveMultiplier / App.Viewport.AverageFps;
        const float moveUp       = GetControlValue(Pad, S_MoveUp);
        const float moveDown     = GetControlValue(Pad, S_MoveDown);
        const float moveLeft     = GetControlValue(Pad, S_MoveLeft);
        const float moveRight    = GetControlValue(Pad, S_MoveRight);
        const float moveForward  = GetControlValue(Pad, S_MoveForward);
        const float moveBackward = GetControlValue(Pad, S_MoveBackward);

        if (moveUp > S_Deadzone) {
            Cam.m_FreeVal_Loc_Translation.y += moveUp * moveSpeed;
        }

        if (moveDown > S_Deadzone) {
            Cam.m_FreeVal_Loc_Translation.y -= moveDown * moveSpeed;
        }

        if (moveLeft > S_Deadzone) {
            const float factor = moveLeft * moveSpeed;

            Cam.m_FreeVal_Loc_Translation.x -= factor * Math::Sin(Cam.m_Yaw - HALF_PI);
            Cam.m_FreeVal_Loc_Translation.z -= factor * Math::Cos(Cam.m_Yaw - HALF_PI);
        }

        if (moveRight > S_Deadzone) {
            const float factor = moveRight * moveSpeed;

            Cam.m_FreeVal_Loc_Translation.x += factor * Math::Sin(Cam.m_Yaw - HALF_PI);
            Cam.m_FreeVal_Loc_Translation.z += factor * Math::Cos(Cam.m_Yaw - HALF_PI);
        }

        const float cosPitch = Math::Cos(Cam.m_Pitch);

        if (moveForward > S_Deadzone) {
            const float factor = moveForward * moveSpeed;

            if (Cam.m_TargetIsEnabled) {
                Cam.m_Radius -= factor;
            } else {
                Cam.m_FreeVal_Loc_Translation.x += factor * Math::Sin(Cam.m_Yaw) * cosPitch;
                Cam.m_FreeVal_Loc_Translation.y += factor * -Math::Sin(Cam.m_Pitch);
                Cam.m_FreeVal_Loc_Translation.z += factor * Math::Cos(Cam.m_Yaw) * cosPitch;
            }
        }

        if (moveBackward > S_Deadzone) {
            const float factor = moveBackward * moveSpeed;

            if (Cam.m_TargetIsEnabled) {
                Cam.m_Radius += factor;
            } else {
                Cam.m_FreeVal_Loc_Translation.x -= factor * Math::Sin(Cam.m_Yaw) * cosPitch;
                Cam.m_FreeVal_Loc_Translation.y -= factor * -Math::Sin(Cam.m_Pitch);
                Cam.m_FreeVal_Loc_Translation.z -= factor * Math::Cos(Cam.m_Yaw) * cosPitch;
            }
        }
    }
}

void OnDestroyed() {
    ToggleVanillaControls(true);
}

void OnDisabled() {
    ToggleVanillaControls(true);
}

void OnEnabled() {
    if (true
        and S_Enabled
        and Safety::safe
    ) {
        ToggleVanillaControls(false);
    }
}

void OnSettingsChanged() {
    ToggleVanillaControls(!S_Enabled);
}

void Render() {
    RenderDebug();
}

void RenderMenu() {
    if (UI::MenuItem(
        PLUGIN_TITLE + (Safety::ShouldRun() ? "" : "\\$aaa (disabled)"),
        "",
        S_Enabled,
        Safety::ShouldRun()
    )) {
        S_Enabled = !S_Enabled;
        ToggleVanillaControls(!S_Enabled);
    }
}
