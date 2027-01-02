# Implementation Plan: Expand Settings Screen

**Branch**: `001-expand-settings-screen` | **Date**: 2027-01-02 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/001-expand-settings-screen/spec.md`

## Summary

Expand the existing two-control `SettingsScreen` into a six-section, 100% offline settings hub backed by `SharedPreferences`:
1. Appearance & Language (existing `ThemeCubit` and `LanguageCubit`)
2. Image Compression Defaults (quality, format, max dimension, keep metadata)
3. Video Compression Defaults (preset, codec, audio handling, frame rate)
4. Batch Compression Preferences (continue on error, apply default image settings, clean up temp files)
5. Storage, Naming & Privacy (output filename suffix, cache size + clear cache, clear history with confirmation, reset all settings with confirmation)
6. About & Single-Source Version Info (version & build number read via `package_info_plus` synced from `pubspec.yaml`, offline privacy statement, localized offline Privacy Policy screen, and Flutter's `showLicensePage`)

Per `AGENTS.md`, the screen follows 3-tier presentation separation (`SettingsScreen` → `SettingsBody` → focused section/tile widgets), uses Cubit + immutable `Equatable` states, keeps `domain/` pure Dart, enforces zero cross-feature imports by placing shared default value contracts in `lib/core/settings/`, keeps all text in AR/EN ARB files, and uses only `lib/core/theme/` tokens.

## Technical Context

**Language/Version**: Dart `^3.14.0` / Flutter (project SDK)

**Primary Dependencies**:
- Existing: `flutter_bloc: ^9.1.4`, `get_it: ^9.3.0`, `equatable: ^3.0.0`, `shared_preferences: ^2.5.6`, `path_provider: ^2.1.7`, `material_ui: ^1.14.0`, `intl: ^0.20.3`
- New (minimal, single purpose): `package_info_plus` (latest compatible resolved via `flutter pub add package_info_plus`) to read app version & build number automatically synced from `pubspec.yaml`

**Storage**: `SharedPreferences` only (local key-value store on device; zero cloud sync, zero database, zero network)

**Testing**: `flutter_test` unit tests (Cubits, repositories, cache service, suffix sanitizer) + widget tests (all 6 sections, confirmation dialogs, RTL/LTR rendering, empty/error fallbacks)

**Target Platform**: Android & iOS (primary), Windows & Web (graceful fallbacks for `path_provider` / `package_info_plus`)

**Project Type**: Offline Flutter mobile application

**Performance Goals**: Settings screen paints instantly with synchronous `SharedPreferences` reads; cache size calculation runs asynchronously without blocking UI; all controls react immediately.

**Constraints**:
- Zero hardcoded colors, spacing, radii, or user-facing strings in `lib/features/`
- Strict file size limits: Screen ≤ 120 lines, Widget ≤ 150 lines, Cubit ≤ 200 lines, Model/Repository ≤ 200 lines
- Pure Dart `domain/` layer; no cross-feature imports
- Offline 100%; no FFmpeg additions, no HTTP client, no accounts

**Scale/Scope**: 6 settings sections, 1 new dependency (`package_info_plus`), ~15–20 small focused files, full AR/EN localization.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Note: `.specify/memory/constitution.md` is currently an unfilled template. Governance is enforced from the project's active engineering contract (`AGENTS.md`):

- [x] **Offline-only / No backend**: All persistence uses `SharedPreferences` and `getTemporaryDirectory()`. Zero HTTP clients.
- [x] **State Management (Cubit only)**: `SettingsPreferencesCubit`, `StorageSettingsCubit`, and `AppInfoCubit` (or unified cohesive `SettingsPreferencesCubit` + `StorageActionsCubit`) — zero `ChangeNotifier`/`Provider`/`ValueNotifier`.
- [x] **No cross-feature imports**: Shared default preference types & `FilenameSuffixSanitizer` live in `lib/core/preferences/` (or `AppPreferences` contract in `lib/core/`) so `image_compress`, `video_compress`, and `batch` never import `features/settings/`.
- [x] **3-tier Presentation Separation**: `SettingsScreen` (composition/listeners) → `SettingsBody` (pure layout) → focused widgets under `presentation/widgets/` (each ≤ 150 lines, one public widget per file).
- [x] **Design System Tokens**: Zero `Color(0x...)`, `Colors.*`, magic `EdgeInsets`, or inline unstyled `TextStyle`. All layouts RTL-safe (`EdgeInsetsDirectional`, `AlignmentDirectional`).
- [x] **Localization**: All labels, descriptions, dialogs, and snackbars in `app_ar.arb` and `app_en.arb`, regenerated via `flutter gen-l10n`.
- [x] **Verification Gates**: `dart format .`, `flutter analyze`, raw color `rg` check, `flutter test`.

## Project Structure

### Documentation (this feature)

```text
specs/001-expand-settings-screen/
├── spec.md              # Feature specification
├── plan.md              # This implementation plan
├── research.md          # Phase 0 architectural & dependency decisions
├── data-model.md        # Entities, SharedPreferences keys, validation rules
├── quickstart.md        # End-to-end validation guide
└── checklists/
    └── requirements.md  # Spec quality checklist
```

### Source Code (repository layout)

```text
lib/
├── core/
│   └── preferences/                          # Pure Dart cross-feature defaults contract
│       ├── default_compression_preferences.dart  # Immutable value objects (Image/Video/Batch/Suffix)
│       └── filename_suffix_sanitizer.dart        # Pure helper validating/sanitizing output suffix
├── l10n/
│   ├── app_ar.arb                            # Arabic (RTL) strings for all new settings items
│   └── app_en.arb                            # English (LTR) strings for all new settings items
├── app/
│   ├── di/injector.dart                      # Register new services/repositories/cubits
│   └── routes.dart                           # Add AppRoutes.privacyPolicy route (optional offline view)
└── features/
    └── settings/
        ├── domain/
        │   ├── entities/
        │   │   ├── app_language.dart             # Existing
        │   │   ├── app_theme_mode.dart           # Existing
        │   │   ├── app_version_info.dart         # Version name + build number
        │   │   └── cache_summary.dart            # Total temporary bytes
        │   ├── repositories/
        │   │   └── settings_store.dart           # Extended with image/video/batch/suffix + resetAll()
        │   └── services/
        │       ├── app_version_reader.dart       # Pure abstract interface
        │       └── cache_storage_service.dart    # Pure abstract interface (measure + clear)
        ├── data/
        │   ├── shared_preferences_settings_store.dart  # Extended with safe fallbacks & resetAll()
        │   ├── package_info_app_version_reader.dart    # Reads from package_info_plus (pubspec.yaml source)
        │   └── temp_dir_cache_storage_service.dart     # Measures/clears path_provider temp dir
        └── presentation/
            ├── logic/
            │   ├── language_cubit.dart           # Existing
            │   ├── theme_cubit.dart              # Existing
            │   ├── preferences_cubit.dart        # Image/Video/Batch/Suffix defaults + resetAll()
            │   ├── storage_settings_cubit.dart   # Cache size loading + clearCache + clearHistory state
            │   └── app_version_cubit.dart        # Loads AppVersionInfo once
            ├── screens/
            │   ├── settings_screen.dart          # ≤120 lines: BlocProviders + listeners + Scaffold
            │   └── privacy_policy_screen.dart    # Offline localized Privacy Policy view
            └── widgets/
                ├── settings_body.dart            # Pure StatelessWidget composing 6 sections
                ├── settings_section_card.dart    # Reusable titled card container
                ├── appearance_section.dart       # Theme & Language controls
                ├── image_defaults_section.dart   # Quality, Format, Max dimension, Keep metadata
                ├── video_defaults_section.dart   # Preset, Codec (+ H.265 note), Audio, Frame rate
                ├── batch_defaults_section.dart   # Continue on error, apply defaults, temp cleanup
                ├── storage_privacy_section.dart  # Filename suffix, Cache size/clear, History/Reset
                ├── about_section.dart            # Version, Offline badge, Privacy Policy, Licenses
                ├── filename_suffix_tile.dart     # Validated suffix input row
                └── confirm_action_dialog.dart    # Reusable confirmation dialog for destructive actions
```

### Consumer Feature Integration (minimal, surgical updates)

- `lib/features/image_compress/`: initialize `ImageCompressionSettings` from `DefaultImagePreferences` when starting a new session; use configured filename suffix on save/export.
- `lib/features/video_compress/`: initialize `VideoPreset` & `VideoOptions` from `DefaultVideoPreferences` when starting a new session; use configured filename suffix on save/export.
- `lib/features/batch/`: read `BatchPreferences` (`continueOnError`, `applyDefaultImageSettings`, `cleanupTempFilesAfterSave`) when starting a batch run.

## Post-Design Constitution Check

- [x] Every new file fits its layer (`domain/` pure Dart, `data/` platform adapters, `presentation/` 3-tier).
- [x] No cross-feature imports introduced; `lib/core/preferences/` holds pure Dart shared defaults.
- [x] Every widget/screen/cubit file is scoped to stay well under `AGENTS.md` line limits.
- [x] Zero hardcoded visual literals or strings planned.
- [x] Single new dependency (`package_info_plus`) directly satisfies the user's explicit `pubspec.yaml` version sync requirement with zero bloat.

## Complexity Tracking

No constitution violations. Only one well-justified dependency addition (`package_info_plus`) to avoid manual version duplication and satisfy FR-012.
