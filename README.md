# EZFN iOS Visual Trainer

A standalone SwiftUI practice app for iPhone. It is designed to be imported as an app through a compatible sideloading/container workflow such as LiveContainer.

## What it does
- Adjustable FOV **visualization** (a circle drawn in this app only)
- Toggleable crosshair
- Crimson control panel
- Offline tap-to-hit practice target with a score counter
- No network calls, game hooks, opponent detection, automated aiming, or game-memory access

## Important LiveContainer limitation
LiveContainer runs apps in a container; it does not turn a normal app into a system-wide floating overlay. This project is a separate practice app and cannot draw over Fortnite or control Fortnite gameplay.

## Build
GitHub Actions uses Xcode and XcodeGen to build an unsigned iOS app bundle and package it as an IPA artifact. The IPA is not signed with a developer certificate. Whether LiveContainer can import it depends on the installed LiveContainer/iOS version and its signing/import workflow.

Open the **Actions** tab and download the `EZFN-Visual-Trainer-unsigned-ipa` artifact from a successful run. No IPA is included in the repository itself.

## Development
Project generation is configured in `project.yml`; SwiftUI source is in `Sources/EZFNVisualTrainer/`.
