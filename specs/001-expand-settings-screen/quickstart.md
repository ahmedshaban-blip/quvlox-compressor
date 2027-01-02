# Quickstart Validation Guide: Expand Settings Screen

**Feature**: `001-expand-settings-screen` | **Date**: 2027-01-02

## Prerequisites

- Flutter SDK installed and matching `pubspec.yaml` (`sdk: ^3.14.0`).
- Local workspace at `d:\Flutter\Quvlox-Compressor\quvlox-compressor`.
- No network required after `flutter pub get`.

## Setup & Verification Commands

```powershell
# 1. Fetch dependencies (including package_info_plus)
flutter pub get

# 2. Regenerate localization files after ARB edits
flutter gen-l10n

# 3. Run code formatting & static analysis
dart format lib test
flutter analyze

# 4. Check for hardcoded color literals in feature/widget/app code
Select-String -Path (Get-ChildItem -Recurse lib/features,lib/core/widgets,lib/app -Filter *.dart).FullName -Pattern "Color\(0x|Colors\.[a-zA-Z]"

# 5. Run automated tests
flutter test
```

## End-to-End Validation Scenarios

1. **Persistence across restart (SC-001)**:
   - Open Settings, modify theme, language, image quality/format/max dimension/metadata, video preset/codec/audio/frame rate, batch toggles, and filename suffix.
   - Restart the app offline and verify every section displays the saved values.
2. **Per-session isolation (SC-002, SC-003)**:
   - Set default image quality to `60` and video preset to `low` in Settings.
   - Open Image Compression → confirm quality starts at `60`; change it to `90` for that session only.
   - Re-open Image Compression → confirm it still starts at `60`.
   - Repeat for Video Compression preset (`low`).
3. **Batch preferences (US4)**:
   - Disable "Continue on error" → run a batch with an invalid item first → verify the batch stops after the failure.
   - Enable "Continue on error" → run the same batch → verify valid items still complete.
4. **Filename suffix validation (US5, Edge Case)**:
   - Attempt to enter `a/b` or empty string → verify rejection with localized validation message and previous valid suffix preserved.
   - Set `_opt` → confirm exported files use `_opt` before extension.
5. **Storage & destructive confirmations (SC-005, SC-006)**:
   - Verify cache size displays in human-readable format (`B`/`KB`/`MB`).
   - Tap "Clear cache" → confirm cache size drops to `0 B` and feedback banner/snackbar appears.
   - Tap "Clear history" → cancel dialog (history intact) → tap again and confirm (history cleared).
   - Tap "Reset all settings" → cancel dialog (unchanged) → tap again and confirm (all 6-section preferences revert to factory defaults; history remains intact).
6. **Version sync with `pubspec.yaml` (SC-004)**:
   - Compare displayed version in About section against `version:` in [pubspec.yaml](../../pubspec.yaml) (`1.0.0+1`).
   - Open Privacy Policy view offline and Open-source licenses view.
7. **RTL/LTR & font scaling (SC-007)**:
   - Switch between Arabic (RTL) and English (LTR) with enlarged system font scale and verify zero overflow/truncation across all 6 sections.
