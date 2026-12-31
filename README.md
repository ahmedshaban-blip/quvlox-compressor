# Quvlox Compressor

Compress videos and images on the device. Pick one file or twenty, choose the settings, see the size and the quality before and after, then save or share. No account, no server, no uploads: everything runs on the phone, and the app works offline.

Flutter, Android and iOS. Built to the engineering contract in [AGENTS.md](AGENTS.md) — feature-based Clean Architecture, Cubit only, one widget per file, tokens from `lib/core/theme/`, nothing hardcoded, Arabic and English with full RTL.

## Status

The plan is with Ahmed for approval. This repository holds the scaffold, the contract and this README, and nothing else yet: no feature code until the plan is approved and the two open questions are answered (whether GPL-3.0 is ever acceptable for the app, and the minimum Android and iOS versions).

## How it will be built

| Phase | What it delivers |
| --- | --- |
| P0 | Project, contract, Quvlox tokens (light and dark), l10n scaffold, DI, routes, icon and splash |
| P1 | Image compression end to end: pick, settings, process, result, save or share, history entry |
| P2 | Video compression end to end: probe, presets and custom, target size, progress and cancel, playback comparison |
| P3 | Batch and history: queue, per-file progress, a failure does not stop the batch, summary |
| P4 | Localisation, themes, accessibility, edge cases, tests, release preparation |

Compression is native behind one Dart interface: Media3 Transformer on Android, AVFoundation on iOS. No FFmpeg in the build, and the reason is written down in the plan (licence).

## Running it

```bash
flutter pub get
flutter analyze
flutter test
```

An APK build needs an Android SDK; this build environment has none, so release builds run on CI or on a machine with the SDK. The iOS build needs macOS and Xcode, so it runs on a macOS runner.

## Licence

Proprietary. Quvlox Studio.
