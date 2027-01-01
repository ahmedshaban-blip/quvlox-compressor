# Store policy audit — Google Play and the App Store

Written before the first feature, so it is checked at release time instead of discovered at upload. Every platform fact below is quoted from the store's own policy page on 31 December 2026; every package fact comes from the package's published archive (the tarball pub.dev serves), not from its README.

## 1. Google Play

### Target API level
From the Play Console help, "Target API level requirements for Google Play apps": **starting 31 August 2026, new apps and app updates must target Android 16 (API level 36) or higher**. An extension to 1 November 2026 can be requested. That date has passed, so today the requirement is in force.

- **Decision:** `targetSdk 36`, `minSdk 24` (Ahmed's floor). Nothing in this app needs an API 36 exemption.

### Photo and Video Permissions policy
From Play's "Photo and Video Permissions" help: apps targeting API 33+ **may only request `READ_MEDIA_IMAGES` / `READ_MEDIA_VIDEO` if system pickers (like the Android Photo Picker) are not sufficient for core functionality**; if they are sufficient, the permissions **must be removed from the manifest**. A custom picker is not automatically qualified — it needs a declaration in Play Console.

- A compressor picks the files the user chose. The Android Photo Picker is sufficient, so this app **must not declare `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` or `READ_MEDIA_VISUAL_USER_SELECTED`**, and must not ship a custom gallery. `image_picker` on API 33+ goes through the Photo Picker and needs no permission at all; on API 24-32 it uses `ACTION_GET_CONTENT`, also permission-free.
- Consequence: **`photo_manager` is out.** Its own manifest declares `READ_EXTERNAL_STORAGE` with `maxSdkVersion="32"`, and its API is built for browsing a whole library, which is exactly the "broad access" case Play wants declared. Replaced by `image_picker` + `file_picker`.

### Data safety
- The app has no backend and sends nothing anywhere. The Data safety form must still be completed: **No data collected, no data shared**, and "data is processed on device only".
- The one thing that must be declared honestly: the app reads the user's chosen media files. That is processing, not collection, because nothing leaves the device.
- If a crash reporter or analytics SDK is ever added, the form changes that day. None is in the plan.

### Permissions actually declared (final list)
- `INTERNET` — only if a future feature needs it. Compression does not; omit it if the build allows.
- Storage: none. The Photo Picker and SAF (`file_picker`) need no permission.
- `POST_NOTIFICATIONS` — only if batch progress is shown as a notification. Planned: no; progress lives in the app.
- No `READ_EXTERNAL_STORAGE` from our own manifest. `photo_manager` was the only source of it and it is dropped.
- No ads SDK, no analytics SDK, no attribution SDK: nothing on Play's SDK disclosure list is present.

## 2. App Store

### Privacy manifest (`PrivacyInfo.xcprivacy`)
Apple requires a privacy manifest for the app and for listed third-party SDKs. Flutter plugins are compiled into the app binary, so **the app's own manifest has to cover what the plugins use** when a plugin ships none.

What each package ships, read from its archive:

| Package | Ships `PrivacyInfo.xcprivacy`? | What it declares |
| --- | --- | --- |
| photo_manager 3.13.0 | yes (ios, darwin, macos) | `NSPrivacyAccessedAPICategoryFileTimestamp`, reason `C617.1` |
| device_info_plus 13.3.0 | yes (ios, macos) | no accessed-API categories declared |
| share_plus 13.3.1 | yes (ios, macos) | `NSPrivacyCollectedDataTypes` present, nothing collected |
| every other package in the plan | **no** | — |

So the app's own manifest must declare, at minimum:
- `NSPrivacyAccessedAPICategoryUserDefaults` (reason `CA92.1`) — `shared_preferences` writes to `NSUserDefaults` and ships no manifest.
- `NSPrivacyAccessedAPICategoryFileTimestamp` (reason `C617.1`) — the app and `path_provider`/`file_picker` inspect files it manages.
- `NSPrivacyAccessedAPICategoryDiskSpace` (reason `E174.1`) — the free-space check the prompt requires before a big export.
- `NSPrivacyCollectedDataTypes` — empty: the app collects nothing.
- `NSPrivacyTracking` — `false`.

### Purpose strings the app must carry
- `NSPhotoLibraryAddUsageDescription` — saving the compressed result to the library. Required, and it is the only photo permission this app needs.

### Saving to the gallery (decided 1 January 2027)

Saving writes straight into the gallery, and the declarations stay minimal:

| Platform | How the file is saved | What is declared |
| --- | --- | --- |
| Android API 29+ | `MediaStore` insert (`gal`) | nothing |
| Android 24–28 | the same insert, which needs the legacy write permission there | `WRITE_EXTERNAL_STORAGE` with `android:maxSdkVersion="28"` |
| iOS 13+ | add-only photo access (`gal`) | `NSPhotoLibraryAddUsageDescription`, no read access |
| Web | browser download | nothing |
| Windows | save dialog | nothing |

The permission is capped at API 28 so it does not exist on a modern device, and it is a write permission, not a media-read one: `READ_MEDIA_*` and `READ_EXTERNAL_STORAGE` stay out of the manifest. If the user refuses the photo permission on iOS, the app does not dead-end: it says so and points at Share, which needs no permission at all.
- `NSPhotoLibraryUsageDescription` — only if we ever read the library broadly. We do not: picking uses `PHPickerViewController`, which needs no permission. Keeping the string without the API is a review question, so leave it out.
- `NSMicrophoneUsageDescription` / camera — never.
- `NSDocumentsFolderUsageDescription` — not needed with the document picker.

### App Review guidelines this app touches
- **5.1.1 (data collection and permissions)**: every permission needs its purpose string, and the app must still work if the user refuses.
- **2.5.2 (executable code)**: no downloaded code. Nothing in the plan downloads or interprets code — including the web build, which ships its own Dart-compiled JS.
- **4.2 (minimum functionality)**: the app does real work on device, so this is not a risk.
- **2.1 (completeness)**: no placeholder screens, which is why the plan forbids TODOs in finished features.

## 3. Per-package verdicts

| Package | Version | Verdict | Why / what to do |
| --- | --- | --- | --- |
| flutter_bloc | 9.1.4 | fine | Pure Dart, no native code, collects nothing. |
| get_it | 9.3.0 | fine | Pure Dart. |
| equatable | 3.0.0 | fine | Pure Dart. |
| intl | 0.20.3 | fine | Pure Dart. |
| image | 4.x | fine | Pure Dart; the Windows image path. CPU only. |
| cross_file, mime | current | fine | Pure Dart. |
| image_picker | 1.2.4 | fine | Photo Picker on Android, PHPicker on iOS: no permission, no manifest of its own. |
| file_picker | 13.6.3 | fine | SAF / UIDocumentPicker, no permission. |
| photo_manager | 3.13.0 | **replace** | Broad library access is what Play's Photo/Video policy forbids for this app, and it brings `READ_EXTERNAL_STORAGE` (≤ API 32). Use `image_picker` + `file_picker`. |
| flutter_image_compress | 2.5.2 | needs declaration | No manifest of its own; native encode only. The app's manifest carries the required-reason entries above. |
| video_player | 2.14.1 | fine | AVPlayer / ExoPlayer on local files; no permission, nothing collected. |
| media_kit | current | fine (licence note) | Windows playback only. libmpv is LGPL-2.1: ship it as a separate dynamic library, do not statically link. No store-policy risk. |
| path_provider | 2.1.7 | needs declaration | No manifest; file access is covered by the app's FileTimestamp entry. |
| share_plus | 13.3.1 | fine | Ships its own manifest; nothing collected. |
| permission_handler | 13.1.1 | needs declaration | No manifest of its own, so our app declares only what it uses (in practice: nothing on Android, the add-to-library string on iOS). |
| device_info_plus | 13.3.0 | fine | Ships its own manifest. Reads model/OS only; nothing transmitted, so no Data safety entry. |
| shared_preferences | 2.5.6 | needs declaration | No manifest; covered by the app's `UserDefaults` / `CA92.1` entry. |
| ffmpeg_kit_flutter_new_min (if used) | 5.0.2 | **risky on iOS** | LGPL-3.0. See the licence section: acceptable on Windows, a legal and review question on iOS. |

## 4. Licences, per platform (the GPL decision)

Ahmed said GPL is acceptable. Written plainly, because it collides with shipping on the App Store:

- **A GPL-3.0 build obliges us to publish the app's source under GPL-3.0**, and GPLv3 conflicts with Apple's distribution terms (the DRM/anti-tivoization terms). The precedent is not theoretical: **VLC was pulled from the App Store in January 2011** over exactly this dispute (Ars Technica, 9to5Mac, Jan 2011).
- **Google Play** allows GPL apps; the obligation is that the source is published and the licence stated.
- **Windows** has no such conflict: GPL software ships on Windows everywhere.

Three options, and the cost of each:

| Option | Android | iOS | Windows | Web | Cost |
| --- | --- | --- | --- | --- | --- |
| **(a) LGPL-only FFmpeg** | LGPL build | LGPL build | LGPL build | WebCodecs (no FFmpeg) | No x264/x265, so no software H.264/H.265 encode; FFmpeg's own encoders are poor, so quality suffers exactly where we need it. |
| **(b) Native engines on mobile, FFmpeg on Windows** | Media3 (Apache-2.0) | AVFoundation (OS) | FFmpeg LGPL or GPL | WebCodecs | No copyleft on either store. Windows can take the GPL build without touching the store apps, if the Windows binary is a separate distribution. |
| **(c) Full GPL everywhere** | GPL-3.0 | **GPL-3.0: App Store risk, VLC precedent** | GPL-3.0 | WebCodecs (no FFmpeg) | Source must be published; iOS distribution becomes a legal question, not an engineering one. |

**Recommendation: (b).** It keeps both stores clean, keeps hardware encoding where it matters, and leaves the GPL decision to the one platform where it costs nothing.

## 5. Release checklist (run this before every upload)

Checked against the tree at P4. Each line says where the evidence is, so the next person can re-check it rather than trust this page.

- [x] `targetSdk` is 36 or higher; `minSdk` 24 — `android/app/build.gradle.kts` (`targetSdk = 36`, `minSdk = 24`).
- [x] No `READ_MEDIA_*` and no `READ_EXTERNAL_STORAGE` reach the merged manifest — our own manifest declares neither, and the CI job `build apk` now dumps the built APK's manifest and fails if either appears (`.github/workflows/ci.yml`, step "check the permissions that reached the manifest").
- [x] `WRITE_EXTERNAL_STORAGE` appears only with `android:maxSdkVersion="28"` — `android/app/src/main/AndroidManifest.xml`, and the same CI step fails the build if the cap is ever dropped.
- [x] iOS `PrivacyInfo.xcprivacy` present with UserDefaults `CA92.1`, FileTimestamp `C617.1`, DiskSpace `E174.1`, empty collected data, tracking false — `ios/Runner/PrivacyInfo.xcprivacy`, and it is now a member of the Runner target's Resources phase in `project.pbxproj` (it was on disk but not in the project, so it would not have shipped).
- [x] `NSPhotoLibraryAddUsageDescription` present and honest — `ios/Runner/Info.plist`.
- [x] No ads, analytics or attribution SDK — `pubspec.yaml` has no such dependency; `flutter pub deps` lists only the packages in section 3.
- [ ] Play Data safety form: no data collected, no data shared, processing on device — **a console step, not a file**, so it stays open until the upload. The answers to type are in section 1.
- [x] Licence file stating the app's own licence — `LICENSE` (proprietary, Quvlox Studio, as the README has said since the scaffold), with third-party notices in `docs/third-party.md`.

Two things a store reviewer will look at that this file cannot check for us: the Data safety answers and the App Store privacy questionnaire. Both are filled from section 1 and 2 of this document.
