# EZFN iOS Overlay

A visual-only iOS overlay and offline aim-training companion project for the EZFN 12.61 environment.

## Current status

This is an initial Theos project scaffold. It has not yet been compiled or tested on-device. The overlay is deliberately disabled until the confirmed target app bundle identifier replaces the placeholder in `Tweak.xm`.

## Planned features

- Draggable crimson overlay menu
- Configurable FOV visualization (a drawn circle only)
- Custom crosshair visualization
- Overlay refresh-rate indicator (measures the overlay's own refresh loop, not Fortnite performance)
- Offline aim-training controls and practice UI
- Clear separation between visual UI and game state

## Safety and scope

This project does not implement opponent detection, player tracking, ESP/wallhacks, automated aiming, game-memory modification, anti-cheat bypasses, or multiplayer targeting.

## Build requirements

- Theos
- iOS SDK supported by the installed Theos toolchain
- A jailbroken test device for installation

The target app's exact bundle identifier and the installed device/toolchain details must be confirmed before enabling injection, configuring a package filter, or claiming compatibility. Do not install the package with the placeholder unchanged and expect the overlay to appear.

## Build

After configuring the target and installing Theos:

```sh
make package
```

No prebuilt package is included.