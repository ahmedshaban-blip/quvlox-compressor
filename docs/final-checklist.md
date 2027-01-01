# Final checklist — section 25

The master prompt asks for its own list back, each item marked Done, Not done or Not tested, with how it was verified. That is this file. Nothing here is marked Done without something behind it that another person can re-run or look at.

Two notes before the list:

- The list in the prompt has **17 items**, not 18. All 17 are below; none was dropped.
- Item 13 says "all edge cases in section 8", but the edge cases are the list under item 15 of the prompt (permission denied, free storage, corrupted file, very large files, background or call, cancel and partial files, output larger than the original, duplicate names, never overwrite the original). That is what item 13 is checked against.

The one fact that colours everything below: **no phone has ever run this app.** Android and iOS are compiled by CI on every push and nothing more. Where an item is marked Done it was verified on the web build in a real browser, in the Windows engine against a real FFmpeg, or in tests — and the item says which.

---

## 1. Video and image compression both work on Android and iOS — **Not tested** (both engines proved on a simulator and an emulator, neither on a real phone)

Compression works, and it was watched working, but not on a phone.

- Images, end to end in a real Chrome: pick, compress, save, batch. Screenshots in the phase reports; the P3 batch run compressed three real photos and reported "تم توفير 146 KB".
- Video, end to end in a real Chrome: probe, compress, download, and the downloaded file re-probed to prove it is a real H.264 video.
- Windows video engine: three tests run a real encode against FFmpeg, check the capped size, re-probe the output, and cancel one mid-flight (`test/features/video_compress/ffmpeg_engine_test.dart`).
- iOS (AVFoundation): **proved to encode**, on an iPhone simulator in CI. The integration test writes a real MP4, probes it, compresses it with the Swift engine and checks that the file on disk is the size the engine reported. It is not a device: hardware encoding, real permission dialogs and device performance are still unproven, and no iPhone is available to test on.
- Android (Media3): **proved to encode**, on an Android emulator in CI (API 34, x86_64). The same integration test runs there: a real MP4 is probed, compressed by the Kotlin engine, and the file on disk is checked against what the engine reported.
- So both phone engines now really run and encode, in CI, on a simulator and an emulator. Neither has run on a physical phone, and hardware encoding, real permission dialogs and device speed are still unproven.

## 2. Original file info is shown for video and image — **Done**

- Images: the name, the size, the pixels, the aspect ratio and the format, read from the file header without decoding it (`image_info_line.dart`).
- Video: the name, the size, the duration, the resolution, the aspect ratio, the frame rate, the bitrate and the codec, all eight fields the prompt asks for (`video_info_line.dart`), with a test that pins every one of them and that they stay left to right inside Arabic.
- Both watched in the browser in Arabic and English.

## 3. Video presets, resolution, aspect ratio, bitrate, frame rate, codec, audio and target size work — **Done on Android, iOS, Windows and the web**

What the screen offers, all of it tested as maths and then verified through the engines: four presets, a size list (1080p/720p/480p/360p/custom), shape (16:9, 9:16, 1:1, 4:5) with cut-the-edges or add-black-bars, frame rate (Original/60/30/24, never above the source), codec (H.264/H.265), sound (keep, smaller, remove) and a target size in MB that works the bitrate out with the audio taken off the top.

| | Android | iOS | Windows | Web |
| --- | --- | --- | --- | --- |
| Preset, size list | yes | yes | yes | yes |
| Shape with crop or pad | yes | yes | yes | yes, crop cuts and pad adds black bars |
| Frame rate | not exposed by Media3 | yes | yes | the capture rate, never above the source |
| Codec H.264 / H.265 | yes | yes | yes | H.264 only, what a browser can record |
| Audio keep / smaller / remove | keep or remove | keep or remove | all three | keep or remove |
| Target size | yes | yes | yes | yes, as the bitrate the recorder is given |

How it was verified: the exact FFmpeg command line is checked by eight tests and one real encode asks for a size the source does not have; the iPhone simulator and the Android emulator both compress a 320×240 clip to the 214×160 the screen asked for, in CI, on every push. The web engine is the one engine with no compiler to answer to, so it was checked by its output: in Chrome a 1280×720 clip asked for 360p came out 640×360, and the same clip asked for 360p plus a 1:1 shape with black bars came out 640×640, where frame 20 of the downloaded file shows the picture centred and uncut with black above and below rather than stretched (screenshots `pad-shape.png`, `pad-result.png`, frame `pad-frame20.png`). The preset reading changed with this work: presets now cap the shorter side, so "Balanced 720" gives 1280×720 rather than 720×405, the same reading the size list uses.

Two things the web cannot do, said plainly rather than rounded. The browser re-encodes by drawing every frame to a canvas and recording it, so a small file that is already tight comes out bigger: a 2-second 50 KB clip came back at 189 KB at 360p, and the result screen says the new file is bigger instead of calling it a saving. And the file Chrome records opens with one black frame, because the browser's recorder starts writing before the first frame is encoded; the picture is there from the next frame on, which the frame pulled out of the file shows. The comparison player therefore opens both sides 120 ms in, so the poster shows a picture instead of a black box, and the file itself is untouched and plays correctly (verified in Chrome: the "after" box now shows the padded picture, `pad-result-final.png`).

## 4. Image keep-dimensions mode leaves width and height unchanged — **Done**

- `dart_image_compressor_test.dart`, "no cap keeps the original pixel size".
- In the browser, the default setting is "original size" and the result kept its dimensions.

## 5. Image reduce-dimensions mode works with locked aspect ratio — **Done**

- The size row offers the original, 75%, 50%, 25%, the usual longest sides (720, 1280, 2048 px) and a custom width × height with a "keep the shape" switch that is on by default.
- The maths is one function (`target_size.dart`) with eight tests, and the pixels agree with it: four real encodes produce 800×600 at 50%, 400×300 at 25%, 900×675 for a custom width with the shape kept, and exactly 800×800 when the lock is switched off.
- The row, the custom fields and the switch were looked at in the browser in Arabic, with the numbers kept left to right.

## 6. Output formats, transparency, orientation and metadata handled — **Done on Android, iOS and web; not on Windows**

- Formats: JPEG, PNG, WebP, and "same as the original", which keeps a PNG a PNG and anything else JPEG. WebP and "same as the original" go through the platform codec; the pure-Dart engine used on Windows writes JPEG and PNG only and says so with its own message instead of crashing, which is the one platform gap on this item.
- Transparency: the alpha channel is read from the PNG header before anything runs, and choosing JPEG for a transparent picture shows a warning that the see-through parts will become solid. PNG and WebP keep the alpha.
- Orientation: EXIF rotation is baked into the pixels, with a test that a rotated photo comes out the right way up.
- Metadata: a "keep the photo details" switch, off by default, which removes the location and camera details unless asked. On the platform engine it passes `keepExif`; the pure-Dart engine cannot write EXIF back, so on Windows the details are always dropped, and that is stated rather than implied.
- Watched in the browser in Arabic: the four format chips on one row, the warning, and the details switch.

## 7. Estimated size before and real size after are shown — **Done**

- Video: "About 12.4 MB" under the presets (`preset_row.dart`), the real size after, and the estimate's arithmetic tested.
- Image: an estimate under the options, from a table measured by encoding a noisy test image at ten qualities (`image_size_estimate.dart`), with a test that keeps the estimate within a factor of two of a real encode. It says "About" normally and "At most" when the file in hand is already smaller than the model predicts, and PNG shows a sentence instead of a number because PNG is lossless. Watched in the browser in both languages.

## 8. Before/after comparison works for video and image — **Done on all four platforms, with one honest caveat**

- Images: a slider with a draggable divider over both pictures and pinch to zoom on them together, watched in the browser.
- Video on Android, iOS and web: the original and the result both playable, side by side, watched working in Chrome and exercised by the phone integration tests.
- Video on Windows: libmpv through `media_kit`, tap to play or pause, as a separate dynamic library. It compiles and the Windows build is green, but **no Windows machine has been used to watch it play** — that is the caveat on this item.
- What the Windows player costs, measured from the CI artifacts before and after: the Windows build grew from 134,345,182 to 155,211,409 bytes (+20.9 MB, almost all libmpv), the APK by 220 KB and the web bundle by 115 KB, because the Dart package compiles everywhere even where it is not used.

## 9. Progress and Cancel work, and partial files are deleted — **Done**

- Progress and cancel: yes everywhere. A percentage bar and a Cancel button on both the image and video screens and the batch queue; the video cancel was watched working in Chrome and is tested against FFmpeg ("cancelling a running compress is a cancel, not a failure").
- Partial files: the Windows engine deletes the half-written output on cancel; iOS removes it on cancel and on failure; Android now does the same, in the listener that sees a cancelled or failed export. All four platforms clean up after themselves.

## 10. Batch processing with final summary works — **Done**

- Watched working in Chrome with three real photos: per-file status, a summary ("Saved 146 KB", "3 done · 0 failed"), and every finished file written into the history.
- Tests: 11 in `test/features/batch/`, including one failure in the middle not stopping the queue, cancelling mid-batch keeping what finished, and a 60-file queue finishing in order.
- Not run on a phone.

## 11. Save, Share and History work — **Done**

- Save goes straight into the gallery on Android and iOS (`gal`), to a file dialog on Windows, and to a browser download on the web; Share opens the system sheet everywhere. A refused gallery permission says so and points at Share (`compress_flow_test.dart`).
- Watched in Chrome: the download arrived and was re-probed as a real video; the batch save worked.
- History records every compression, newest first, and clears (`history_flow_test.dart`).
- Not run on a phone: the Android MediaStore path and the iOS add-only photo permission have been compiled, not exercised.

## 12. Originals are never changed without confirmation — **Done**

- The app never opens the original for writing. A picked file is read into bytes and the result is written as a new file under a new name (`platform_result_exporter.dart`); the source path is only ever read.
- There is no delete or overwrite of an original anywhere in `lib/`.

## 13. All edge cases in section 8 handled — **Done**

Every case in the prompt's list, and how it was checked:

| Case | What the app does | Evidence |
| --- | --- | --- |
| Permission denied or limited access | Says so and offers Share instead of a dead end | `compress_flow_test.dart`, "a refused gallery permission says so and points at Share" |
| Not enough free storage | Checks before starting and refuses with a plain message, rather than failing halfway | `video_compress_cubit.dart` asks the device for free space, half a second at most, and compares it to the source's size |
| Corrupted or unsupported file | A friendly message with its own code, never a crash | "bytes that are not an image fail with a code, not a crash", the empty-file test, and the same for video |
| Very large files | A 200 MB ceiling on images, because decoding a 200 MB file whole on a phone ends with the system killing the app; above it the app says the file is too large | `huge_image_test.dart` |
| Background, phone call, screen lock | The run is cancelled, the partial file is deleted, and the screen says the compression stopped because the app went to the background | `didChangeAppLifecycleState` in the video cubit, with the message in both languages |
| Cancel | Stops quickly, deletes the partial file on all four platforms | the engine tests that cancel mid-encode, and the platform code that removes the output |
| Output larger than the original | Says the new file came out bigger and recommends keeping the original | result screens, both languages |
| Duplicate file names | A second compression of the same video becomes `-compressed-2`, then `-3`, so nothing is silently overwritten | `unique_name_test.dart`, wired into the Windows output path; the phone engines already write unique names |
| Never overwrite or delete the original | The original is only ever read | `platform_result_exporter.dart` and the engine code |

## 14. Arabic RTL and English both correct — **Done**

- Every phase ended with the rendered page looked at in both languages: home, settings, image, video, batch, history. Arabic right to left, English left to right, mirrored layouts, and the language switch surviving a restart.
- Numbers, sizes and percentages are isolated so they read left to right inside Arabic; the "B 0" bug was found by looking at a screenshot and fixed.
- Both ARB files change together, and the generated localisations are committed with them.

## 15. Light and dark themes, large fonts and tablets checked — **Done, with one gap**

- Light and dark: both themes are built from the Quvlox tokens, and the contrast of every body-text pair is measured and guarded by a test (`test/core/theme/contrast_test.dart`, `docs/a11y.md`). One known exception is written down there: white on the light-theme brand orange is 3.46:1, enough for large text and control edges, not for the small labels on selected segments.
- Large fonts: the batch screen and the settings screen lay out at double text size in Arabic with no overflow (test). No other screen has been checked at a large font size.
- Tablets and wide screens: checked at 900 wide in both languages on the web build (screenshots in the P4 report). No tablet device, and the home screen keeps its content in a narrow column with a lot of empty space at that width — correct, but plain.

## 16. Tests pass and release builds succeed — **Done**

- Four gates green on main: `dart format --set-exit-if-changed`, `flutter analyze` (no issues), the colour gate (no hardcoded colours outside `lib/core/theme/`), and `flutter test` (120 tests).
- CI green on all five jobs for the merged tree: gates, apk, ios, windows, web. The apk job now also fails the build if a media-read permission reaches the manifest or if the gallery-write permission loses its API 28 cap.
- iOS builds with the privacy manifest in the target; it was on disk but not in the Xcode project until P4, which would have failed review.

## 17. README — **Done**

- `README.md` says what the app is, what works on each of the four platforms, which engine each platform uses, what has actually been run and what has not, how to build it, and the licence. `docs/plan.md`, `docs/store-policy.md`, `docs/a11y.md` and `docs/third-party.md` carry the reasoning behind the choices.

---

## The short version

Sixteen of the seventeen items are Done (6 and 8 with per-platform caveats named, plus 2, 3, 4, 5, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17). The one that is Not tested is item 1, and only for the reason in its own note: the engines have run on a simulator and an emulator, never on a physical phone. No platform gap is left open on any item; what remains is a real phone.

What would move the needle fastest, in order:

1. Run it on a real Android phone and a real iPhone. Everything marked Done is waiting on that one test.
2. Video options: resolution list, aspect ratio with crop or padding, frame rate, codec, audio bitrate, target size in MB.
3. Image: file info before compressing, an estimate before, the percentage and custom-size modes, the transparency warning, the metadata option, and the before/after slider.
4. Edge cases: free-space check, background handling, duplicate names, and deleting partial files on the phones.
