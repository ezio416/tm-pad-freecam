// taken from Current Effects
// valid for game version 2026-02-02_17_51, 2026-07-22_18_27

const uint16 O_APP_CAMERA_CONTROL    = Reflection::GetType("CTrackMania").GetMember("GameScene").Offset + 0x10;
const uint16 O_CAMERA_CONTROL_ACTIVE = 0x80;

CGameControlCameraFree@ GetFreeCamControls() {
#if DEPENDENCY_CURRENTEFFECTS
    if (true) {  // prevents unreachable code warning
        return cast<CGameControlCameraFree>(CurrentEffects::GetControlCamera());
    }
#endif

    if (!Safety::ShouldRun()) {
        return null;
    }

    auto App = cast<CTrackMania>(GetApp());

    auto CameraControl = Dev::GetOffsetNod(App, O_APP_CAMERA_CONTROL);
    if (CameraControl is null) {
        return null;
    }

    auto ActiveCamera = Dev::GetOffsetNod(CameraControl, O_CAMERA_CONTROL_ACTIVE);
    if (ActiveCamera is null) {
        return null;
    }

    return cast<CGameControlCameraFree>(ActiveCamera);
}
