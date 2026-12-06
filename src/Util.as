float GetControlValue(CInputScriptPad@ Pad, const ControlAxis axis) {
    if (Pad is null) {
        return 0.0f;
    }

    switch (axis) {
        case ControlAxis::Left_Stick_X_Left:
            return Pad.LeftStickX < 0.0f ? Math::Abs(Pad.LeftStickX) : 0.0f;

        case ControlAxis::Left_Stick_X_Right:
            return Pad.LeftStickX > 0.0f ? Pad.LeftStickX : 0.0f;

        case ControlAxis::Left_Stick_Y_Up:
            return Pad.LeftStickY < 0.0f ? Math::Abs(Pad.LeftStickY) : 0.0f;

        case ControlAxis::Left_Stick_Y_Down:
            return Pad.LeftStickY > 0.0f ? Pad.LeftStickY : 0.0f;

        case ControlAxis::Right_Stick_X_Left:
            return Pad.RightStickX < 0.0f ? Math::Abs(Pad.RightStickX) : 0.0f;

        case ControlAxis::Right_Stick_X_Right:
            return Pad.RightStickX > 0.0f ? Pad.RightStickX : 0.0f;

        case ControlAxis::Right_Stick_Y_Up:
            return Pad.RightStickY < 0.0f ? Math::Abs(Pad.RightStickY) : 0.0f;

        case ControlAxis::Right_Stick_Y_Down:
            return Pad.RightStickY > 0.0f ? Pad.RightStickY : 0.0f;

        case ControlAxis::Left_Trigger:
            return Pad.L2;

        case ControlAxis::Right_Trigger:
            return Pad.R2;

        default:
            return 0.0f;
    }
}

CInputScriptPad@ GetPad() {
    auto App = cast<CTrackMania>(GetApp());

    if (false
        or App.InputPort is null
        or App.InputPort.Script_Pads.Length == 0
    ) {
        return null;
    }

    CInputScriptPad@ Recent;
    for (uint i = 0; i < App.InputPort.Script_Pads.Length; i++) {
        CInputScriptPad@ Pad = App.InputPort.Script_Pads[i];
        if (false
            or Pad is null
            or Pad.Type == CInputScriptPad::EPadType::Keyboard
            or Pad.Type == CInputScriptPad::EPadType::Mouse
        ) {
            continue;
        }

        if (false
            or Recent is null
            or Pad.IdleDuration < Recent.IdleDuration
        ) {
            @Recent = Pad;
        }
    }

    return Recent;
}

void ToggleVanillaControls(const bool b) {
    GetApp().SystemConfig.InputsDisableFreeCamPadControl = !b;
}
