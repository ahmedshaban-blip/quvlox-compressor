# Third-party notices

The app is a Flutter application. Everything below is what ships in a release build and what its licence asks of us.

## The app's own licence

Proprietary, Quvlox Studio; the full text is in `LICENSE` at the root of the repository.

## Engines

| Where | What | Licence | What it asks of us |
| --- | --- | --- | --- |
| Android | Media3 / MediaCodec (the OS codec) | Apache-2.0 | Keep the notice. |
| iOS | AVFoundation / ImageIO (the OS) | Apple SDK terms | Nothing beyond the SDK agreement. |
| Windows | `ffmpeg.exe` and `ffprobe.exe`, run as a process | LGPL-2.1 (BtbN `win64-lgpl` build) | Ship the LGPL text, say where the source is, and do not statically link. Running it as a separate process is why the app itself stays free of copyleft. |
| Windows | libmpv, through `media_kit`, for playback | LGPL-2.1 | Ship it as a separate dynamic library, not linked into the executable. |
| Web | the browser's own canvas and `MediaRecorder` | none | Nothing. |

No GPL component is part of the shipped app on any platform. The GPL build of FFmpeg is deliberately not used: see the licence table in `docs/store-policy.md`.

## Flutter packages

Every package is used under its own licence (BSD-3-Clause, MIT or Apache-2.0; the exceptions are listed above). The full text of each arrives with the package, and `flutter pub deps` names the set that is actually linked. The packages that carry a store obligation are listed in section 3 of `docs/store-policy.md`.

## Fonts

Plus Jakarta Sans, bundled in `assets/fonts/`, under the SIL Open Font License 1.1, which allows bundling in a commercial application.
