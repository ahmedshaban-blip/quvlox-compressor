# Quvlox Compressor

Compress videos and images on the device. Pick one file or twenty, choose the settings, see the size and the quality before and after, then save or share. No account, no server, no uploads: everything runs on the device, and the app works offline.

Flutter, on Android, iOS, Windows and the web. Built to the engineering contract in [AGENTS.md](AGENTS.md): feature-based Clean Architecture, Cubit only, one widget per file, tokens from `lib/core/theme/`, nothing hardcoded, Arabic and English with full RTL.

## What works

| | Android | iOS | Windows | Web |
| --- | --- | --- | --- | --- |
| Images: pick, settings, compress | yes | yes | yes | yes |
| Videos: probe, presets, compress, progress, cancel | yes | yes | yes | yes |
| Before and after comparison | yes | yes | images only | images only |
| Save straight into the gallery | yes | yes | file dialog | browser download |
| Share through the system sheet | yes | yes | yes | yes |
| Batch queue | yes | yes | yes | yes |
| History | yes | yes | yes | yes |
| Arabic and English, both directions | yes | yes | yes | yes |

Engines, all behind one Dart interface:

- **Android** — Media3 / MediaCodec for video, the platform image codec for images. Apache-2.0, no copyleft.
- **iOS** — AVFoundation and ImageIO, the OS engines.
- **Windows** — Media Foundation for video, with `ffmpeg.exe` run as a separate process as the fallback; the pure-Dart encoder for images. LGPL build only, never linked.
- **Web** — the browser's canvas and `MediaRecorder` for video, the canvas for images. Nothing to install.

The reasoning, the measured sizes and the licence position are in [docs/plan.md](docs/plan.md) and [docs/store-policy.md](docs/store-policy.md).

## What has and has not been run

Being straight about this, because it matters more than a green test suite:

- The **web** build is exercised end to end in a real browser: pick, compress, compare, save, batch. The screenshots in the phase reports come from that.
- The **tests** cover the domain, the cubits, the screens in both languages, the queue under pressure, and the contrast of the theme tokens. `flutter test` is 118 tests.
- **No phone has ever compressed anything.** Android and iOS are compiled by CI on every push; nothing has run on a device or a simulator. Kotlin and Swift that only ever compiled is not the same as Kotlin and Swift that works.
- **Windows** has been built by CI, not run by hand.

## Running it

```bash
flutter pub get
flutter analyze
flutter test
flutter build web --release
```

An APK build needs an Android SDK; this build environment has none, so release builds run on CI or on a machine with the SDK. The iOS build needs macOS and Xcode, so it runs on a macOS runner. A Windows build needs the two FFmpeg binaries beside the executable, or FFmpeg on the PATH.

## Licence

Proprietary, Quvlox Studio. See [LICENSE](LICENSE) and the third-party notices in [docs/third-party.md](docs/third-party.md).
