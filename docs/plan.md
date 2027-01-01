# Plan — settled 31 December 2026

Approved by Ahmed. Four platforms, one Flutter codebase: Android, iOS, Windows, Web. Nothing in this file is a guess; versions were read from pub.dev and Google's Maven on the day it was written, and the store constraints from the stores' own policy pages (see `store-policy.md`).

## 1. What runs where

| Concern | Android | iOS | Windows | Web |
| --- | --- | --- | --- | --- |
| Video encode | Media3 Transformer 1.11.2 (Apache-2.0, MediaCodec hardware) | AVFoundation / VideoToolbox (OS) | Media Foundation SinkWriter (OS) via a C++ plugin; FFmpeg LGPL 5.0.2 as fallback | WebCodecs `VideoEncoder` + a muxer |
| Image encode | flutter_image_compress 2.5.2 | flutter_image_compress 2.5.2 | `image` 4.x (pure Dart) | flutter_image_compress (canvas path) |
| Picking | Photo Picker / SAF via image_picker + file_picker | PHPicker / UIDocumentPicker | file_picker | file_picker |
| Playback | video_player | video_player | media_kit | video_player |
| Storage | path_provider | path_provider | path_provider | IndexedDB behind a Storage contract |
| Settings | shared_preferences | shared_preferences | shared_preferences | shared_preferences |

No GPL anywhere: the FFmpeg build on Windows is the LGPL one, so the source stays closed. The full GPL build is not used on any platform, and never on iOS (VLC precedent, see `store-policy.md`).

### Why FFmpeg stays off the phones — measured 1 January 2027

The native encoders were chosen because FFmpeg would cost real download size, and the numbers were measured rather than assumed, from the LGPL "min" build (`ffmpeg_kit_flutter_new_min` 5.0.2 / Maven `com.antonkarpenko:ffmpeg-kit-min:3.0.1`):

| Where | What it weighs |
| --- | --- |
| Android | 24.5 MB library; native parts inside are 15.4 MB arm64, 14.7 MB armeabi-v7a |
| iOS | 27.6 MB compressed framework bundle; roughly 12–15 MB after App Store thinning |
| Windows | the same release is downloaded into the build, about 15 MB of DLLs |

So FFmpeg on both phones would add roughly 15 MB to an Android download and 12–15 MB to an iOS one, on an app whose whole job is to make files smaller. The decision (Ahmed, 31 December 2026) stands: Media3 and AVFoundation on the phones, Media Foundation plus LGPL FFmpeg on Windows, nothing GPL anywhere. FFmpeg comes to a phone only if a format turns out to be genuinely missing, and only after saying so.

## 2. Honest limits, per platform

- **Web:** a browser tab has a memory ceiling, so the web path caps at a few hundred MB per file and says so in the UI; hardware encode is not guaranteed; metadata is dropped by the browser encoder; HEIC input only where the browser decodes it (Safari yes, Chrome no).
- **Windows:** needs a C++ plugin for Media Foundation, and that plugin cannot be compiled in the build sandbox (no Windows host, no MSVC). It is compiled on a Windows CI runner.
- **iOS:** cannot be compiled or tested without macOS and Xcode; built on a macOS CI runner, tested by Ahmed on a device.
- **Android:** no SDK and no device in the sandbox; APK built on CI, tested by Ahmed on his A15.

## 3. Architecture

His contract, unchanged: `lib/features/<feature>/{domain,data,presentation}`, `presentation → logic → domain ← data`, domain pure Dart.

The engines sit behind domain contracts, one per concern:

- `VideoCompressor`, `ImageCompressor`, `MediaProbe`, `MediaPlayer`, `FileStore`.

Each platform's implementation lives in `data/` and is selected once at bootstrap, then injected by get_it. Cubits depend on the contract; no widget knows which engine it got, and no feature imports another feature's data or logic.

Features: `media_pick`, `image_compress`, `video_compress`, `processing`, `history`, `settings`, `result`.

## 4. Packages (versions verified 31 Dec 2026)

flutter_bloc 9.1.4 (Cubit only) · get_it 9.3.0 · equatable 3.0.0 · image_picker 1.2.4 · file_picker 13.6.3 · flutter_image_compress 2.5.2 · video_player 2.14.1 · media_kit (Windows playback) · path_provider 2.1.7 · share_plus 13.3.1 · permission_handler 13.1.1 · device_info_plus 13.3.0 · shared_preferences 2.5.6 · intl 0.20.3 · image 4.x · cross_file · mime · dart:js_interop (web only) · ffmpeg_kit_flutter_new_min 5.0.2 (Windows fallback only).

Dropped: `photo_manager` (Play Photo/Video policy, broad access), `video_thumbnail` (stale since May 2025), `go_router` (seven screens, no deep links).

## 5. Platforms and floors

- Android: `minSdk 24`, `targetSdk 36` (Play requires API 36 since 31 Aug 2026).
- iOS: 13.0.
- Windows: Flutter's current desktop baseline.
- Web: Chrome/Edge 94+, Firefox 130+, Safari 26 (WebCodecs), with a stated fallback message on older Safari.

## 6. Identity

Quvlox Studio tokens taken from `quvlox-splitter/src/styles/tokens.css` — light and dark only — as `ThemeExtension`s in `lib/core/theme/`. No colour, spacing, radius or string literal in a feature file.

## 7. Phases

| Phase | Deliverable | Done when |
| --- | --- | --- |
| P0 | Project, contract, tokens, l10n, DI, routes, icon, splash, the four platform folders | `flutter analyze` and `flutter test` clean; CI builds all four |
| P1 | Image compression end to end | pick → settings → process → result → save/share → history, on every platform it can run on |
| P2 | Video compression end to end | probe, presets and custom, target size, progress and cancel, playback comparison |
| P3 | Batch and history | queue, per-file progress, one failure does not stop the batch, summary |
| P4 | Localisation, themes, accessibility, edge cases, tests, release prep | the four gates green, store checklist in `store-policy.md` complete |

## 8. Open items

- Windows Media Foundation spike (P2): confirm the MFTs available on a clean Windows install, and whether the FFmpeg LGPL fallback is needed for H.265.
- Web video engine (P2, still open): decided by measurement rather than by guess. In a secure-context Chrome, `VideoEncoder.isConfigSupported` answers yes for H.264 (`avc1.42001f`, `avc1.4d0028`), VP8, VP9 and AV1, and no for HEVC; `MediaRecorder` accepts `video/mp4;codecs=avc1` and `video/webm;codecs=vp8`. H.264 is the one codec every target can encode, so it is the output.
  The chosen route is a canvas re-encode with `MediaRecorder` (draw each frame to a canvas at the target size, record the canvas stream), not WebCodecs plus a third-party muxer: it needs no npm dependency, no bundled JavaScript, and it is the same code on Safari and Chrome. The cost is that it runs at playback speed rather than faster, which the UI has to say.
  Note for anyone testing it: WebCodecs is only defined in a secure context, so `http://127.0.0.1` and `https` work and a `file://` or plain-http page does not.

## 9. Windows ships FFmpeg as a process

The desktop engine is not a linked library: `ffmpeg.exe` and `ffprobe.exe` sit beside the app's executable and are run as a process, which is why the app itself stays small and why the LGPL build is enough (no linking, nothing to open up).

- The binaries come from BtbN's FFmpeg builds, the `win64-lgpl` variant, and CI fetches them into the Windows release folder. A local Windows build needs the same two files next to the app; the engine falls back to the path, so a development machine with FFmpeg installed just works.
- The probe, the arguments, the progress parsing and the cancel were all exercised here against a real FFmpeg on another host: three tests run an actual encode, check the capped size, re-probe the output to prove it is a real video, and cancel one mid-flight.

## 10. Two languages, every phase

Arabic and English are both first class, and the rule is the same in every phase:

- No string lands in one language only. `lib/l10n/app_en.arb` and `app_ar.arb` change in the same commit, and the generated localisations are committed with them.
- The language switch is visible in settings, and the choice survives a restart (`shared_preferences`, read at bootstrap before the first frame).
- Arabic is right to left, English is left to right, and the whole layout follows the locale, not a hardcoded direction.
- Each phase ends with both languages checked: the RTL layout in Arabic and the LTR layout in English, at phone and wide widths, not just a green test suite.
