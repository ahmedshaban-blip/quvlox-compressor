---
description: "Task list for expanding the Quvlox Compressor Settings screen"
---

# Tasks: Expand Settings Screen

**Input**: Design documents from `specs/001-expand-settings-screen/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [quickstart.md](quickstart.md)

**Tests**: Unit and widget tests are included per `AGENTS.md` Section 8 (Verification Gates require `flutter test` green).

**Organization**: Tasks are grouped by user story (US1–US6) so each slice is independently implementable and testable.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies on incomplete tasks)
- **[Story]**: User story label (`[US1]`–`[US6]`) for user story phases only
- Exact repository-relative file paths included in every task

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Add the single required dependency and confirm baseline localization tooling.

- [ ] T001 Add `package_info_plus` dependency via `flutter pub add package_info_plus` and verify `pubspec.yaml` and `pubspec.lock` update cleanly
- [ ] T002 Add Arabic (RTL) and English (LTR) localization keys for all 6 Settings sections, labels, hints, dialogs, Privacy Policy content, and feedback messages in `lib/l10n/app_ar.arb` and `lib/l10n/app_en.arb`, then run `flutter gen-l10n`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Pure Dart cross-feature preference models, extended `SettingsStore` contract & implementation, DI wiring, and reusable Settings layout shell widgets.

**⚠️ CRITICAL**: Complete this phase before implementing user story sections.

- [ ] T003 [P] Create immutable `Equatable` preference entities (`DefaultImagePreferences`, `DefaultVideoPreferences`, `DefaultBatchPreferences`, `CompressionDefaults`) in `lib/core/preferences/default_compression_preferences.dart`, referencing `data-model.md` for `DefaultImagePreferences.quality`, `DefaultImagePreferences.formatName`, `DefaultImagePreferences.maxDimension`, `DefaultImagePreferences.keepMetadata`, `DefaultVideoPreferences.presetName`, `DefaultVideoPreferences.codecName`, `DefaultVideoPreferences.audioOptionName`, `DefaultVideoPreferences.frameRateName`, `DefaultBatchPreferences.continueOnError`, `DefaultBatchPreferences.applyDefaultImageSettings`, `DefaultBatchPreferences.cleanupTempFilesAfterSave`, and `CompressionDefaults.filenameSuffix`
- [ ] T004 [P] Create `FilenameSuffixSanitizer` in `lib/core/preferences/filename_suffix_sanitizer.dart` enforcing validation/fallback rules from `data-model.md` (`CompressionDefaults.filenameSuffix`)
- [ ] T005 Extend `SettingsStore` contract in `lib/features/settings/domain/repositories/settings_store.dart` with `readCompressionDefaults()`, `writeImageDefaults()`, `writeVideoDefaults()`, `writeBatchDefaults()`, `writeFilenameSuffix()`, and `resetAll()`
- [ ] T006 Implement the extended `SettingsStore` methods with granular per-key fallbacks and `resetAll()` in `lib/features/settings/data/shared_preferences_settings_store.dart` (depends on T003, T004, T005)
- [ ] T007 [P] Create reusable `SettingsSectionCard` widget (using `lib/core/theme/` tokens only, RTL-safe) in `lib/features/settings/presentation/widgets/settings_section_card.dart`
- [ ] T008 [P] Create reusable `ConfirmActionDialog` widget for destructive actions in `lib/features/settings/presentation/widgets/confirm_action_dialog.dart`
- [ ] T009 Create `PreferencesCubit` (`Cubit<CompressionDefaults>`) with `updateImageDefaults()`, `updateVideoDefaults()`, `updateBatchDefaults()`, `updateFilenameSuffix()`, and `resetAll()` in `lib/features/settings/presentation/logic/preferences_cubit.dart` (depends on T005)
- [ ] T010 Register `PreferencesCubit` and any new settings services/cubits in `lib/app/di/injector.dart` (depends on T006, T009)
- [ ] T011 Refactor `lib/features/settings/presentation/screens/settings_screen.dart` (≤ 120 lines, composition + `BlocProvider` + `BlocListener`) and create pure `SettingsBody` in `lib/features/settings/presentation/widgets/settings_body.dart` (depends on T007, T009, T010)

**Checkpoint**: Foundation ready — all 6 user story sections can now be implemented cleanly.

---

## Phase 3: User Story 1 - Appearance & Language Preferences (Priority: P1) 🎯 MVP

**Goal**: Preserve and house the existing Light/Dark theme and Arabic/English language controls inside the new `SettingsSectionCard` layout.

**Independent Test**: Open Settings, switch theme and language, restart the app, verify both apply immediately and persist.

- [ ] T012 [US1] Create `AppearanceSection` widget consuming theme and language values + typed callbacks in `lib/features/settings/presentation/widgets/appearance_section.dart`
- [ ] T013 [US1] Wire `AppearanceSection` into `lib/features/settings/presentation/widgets/settings_body.dart` and `lib/features/settings/presentation/screens/settings_screen.dart` (depends on T011, T012)

**Checkpoint**: User Story 1 works inside the refreshed Settings layout.

---

## Phase 4: User Story 2 - Default Image Compression Settings (Priority: P1)

**Goal**: Let users configure default quality, format, max dimension, and metadata preservation, and apply them as initial values in new image compression sessions without mutating globals on per-session edits.

**Independent Test**: Change all 4 image defaults in Settings, restart the app, open Image Compression, verify defaults pre-populate and per-session overrides do not alter saved defaults.

- [ ] T014 [P] [US2] Create `ImageDefaultsSection` widget (quality slider 1–100 with PNG lossless hint, format selector, max dimension selector, keep-metadata switch) in `lib/features/settings/presentation/widgets/image_defaults_section.dart` citing `data-model.md` (`DefaultImagePreferences.quality`, `DefaultImagePreferences.formatName`, `DefaultImagePreferences.maxDimension`, `DefaultImagePreferences.keepMetadata`)
- [ ] T015 [US2] Wire `ImageDefaultsSection` into `lib/features/settings/presentation/widgets/settings_body.dart` and `lib/features/settings/presentation/screens/settings_screen.dart` (depends on T014)
- [ ] T016 [US2] Update image compression initialization (e.g., `lib/features/image_compress/presentation/logic/image_compress_cubit.dart` or its screen/entry initializer) to read `DefaultImagePreferences` via `lib/core/preferences/` as initial session values without writing back on per-session edits
- [ ] T017 [P] [US2] Add unit tests verifying `DefaultImagePreferences` fallback/persistence in `test/features/settings/preferences_cubit_test.dart`

**Checkpoint**: User Story 2 is complete and independently testable.

---

## Phase 5: User Story 3 - Default Video Compression Settings (Priority: P1)

**Goal**: Let users configure default video preset, codec (with H.265 device-capability note), audio option, and frame rate, applied as initial values for new video sessions.

**Independent Test**: Change all 4 video defaults in Settings, restart the app, open Video Compression, verify defaults pre-populate and per-session overrides leave globals untouched.

- [ ] T018 [P] [US3] Create `VideoDefaultsSection` widget (preset, codec + H.265 note, audio handling, frame rate) in `lib/features/settings/presentation/widgets/video_defaults_section.dart` citing `data-model.md` (`DefaultVideoPreferences.presetName`, `DefaultVideoPreferences.codecName`, `DefaultVideoPreferences.audioOptionName`, `DefaultVideoPreferences.frameRateName`)
- [ ] T019 [US3] Wire `VideoDefaultsSection` into `lib/features/settings/presentation/widgets/settings_body.dart` and `lib/features/settings/presentation/screens/settings_screen.dart` (depends on T018)
- [ ] T020 [US3] Update video compression session initialization under `lib/features/video_compress/` to seed initial `VideoPreset` and `VideoOptions` from `DefaultVideoPreferences` via `lib/core/preferences/` without overwriting globals on per-session edits

**Checkpoint**: User Story 3 is complete and independently testable.

---

## Phase 6: User Story 4 - Batch Compression Preferences (Priority: P2)

**Goal**: Let users configure batch error behavior (`continueOnError`), default image settings reuse (`applyDefaultImageSettings`), and temporary file cleanup (`cleanupTempFilesAfterSave`).

**Independent Test**: Toggle batch options in Settings, restart the app, run a batch with one failing item, verify behavior matches saved preference.

- [ ] T021 [P] [US4] Create `BatchDefaultsSection` widget in `lib/features/settings/presentation/widgets/batch_defaults_section.dart` citing `data-model.md` (`DefaultBatchPreferences.continueOnError`, `DefaultBatchPreferences.applyDefaultImageSettings`, `DefaultBatchPreferences.cleanupTempFilesAfterSave`)
- [ ] T022 [US4] Wire `BatchDefaultsSection` into `lib/features/settings/presentation/widgets/settings_body.dart` and `lib/features/settings/presentation/screens/settings_screen.dart` (depends on T021)
- [ ] T023 [US4] Update `lib/features/batch/presentation/logic/batch_cubit.dart` (and its DI registration in `lib/app/di/injector.dart`) to honor `continueOnError` (stop immediately when disabled, continue when enabled), `applyDefaultImageSettings`, and `cleanupTempFilesAfterSave`
- [ ] T024 [P] [US4] Add unit tests verifying `BatchCubit` stops vs continues based on `DefaultBatchPreferences.continueOnError` in `test/features/batch/batch_cubit_preferences_test.dart`

**Checkpoint**: User Story 4 is complete and independently testable.

---

## Phase 7: User Story 5 - Storage, Naming & Privacy Controls (Priority: P2)

**Goal**: Provide validated output filename suffix editing, temporary cache size display + clear cache, clear history with confirmation, and reset all settings with confirmation.

**Independent Test**: Test invalid suffix rejection, verify cache size drops to `0 B` on clear, confirm Cancel/OK dialogs for Clear history and Reset all settings.

- [ ] T025 [P] [US5] Create pure `CacheSummary` entity in `lib/features/settings/domain/entities/cache_summary.dart` (`data-model.md`: `CacheSummary.bytes`) and `CacheStorageService` interface in `lib/features/settings/domain/services/cache_storage_service.dart`
- [ ] T026 [US5] Implement `TempDirCacheStorageService` using `path_provider`'s `getTemporaryDirectory()` (with safe Web/error fallback returning `0 B`) in `lib/features/settings/data/temp_dir_cache_storage_service.dart` (depends on T025)
- [ ] T027 [US5] Create `StorageSettingsCubit` and immutable `StorageSettingsState` (measuring cache, clearing cache, clearing history, snackbar feedback enum) in `lib/features/settings/presentation/logic/storage_settings_cubit.dart` (depends on T025)
- [ ] T028 [P] [US5] Create `FilenameSuffixTile` widget with inline validation feedback in `lib/features/settings/presentation/widgets/filename_suffix_tile.dart` (uses `FilenameSuffixSanitizer`)
- [ ] T029 [P] [US5] Create `StoragePrivacySection` widget (suffix tile, formatted cache size + clear button, clear history button, reset settings button) in `lib/features/settings/presentation/widgets/storage_privacy_section.dart` (depends on T028)
- [ ] T030 [US5] Register `CacheStorageService` and `StorageSettingsCubit` in `lib/app/di/injector.dart`, wire `StoragePrivacySection` and `ConfirmActionDialog` + `BlocListener` feedback into `lib/features/settings/presentation/screens/settings_screen.dart` and `settings_body.dart`, and wire configured `filenameSuffix` into save/export naming in `lib/features/result/` (or image/video save helpers)
- [ ] T031 [P] [US5] Add unit tests for `FilenameSuffixSanitizer` and `StorageSettingsCubit` (including empty cache/history and error fallback) in `test/features/settings/storage_settings_test.dart`

**Checkpoint**: User Story 5 is complete and independently testable.

---

## Phase 8: User Story 6 - About & Single-Source Version Info (Priority: P3)

**Goal**: Display app version & build number automatically synced from `pubspec.yaml`, a 100% offline assurance notice, an offline localized Privacy Policy screen, and open-source licenses.

**Independent Test**: Verify About section displays exact `pubspec.yaml` version (`1.0.0+1`), Privacy Policy renders offline, and Open-source licenses opens cleanly.

- [ ] T032 [P] [US6] Create `AppVersionInfo` entity in `lib/features/settings/domain/entities/app_version_info.dart` (`data-model.md`: `AppVersionInfo.version`, `AppVersionInfo.buildNumber`, `AppVersionInfo.formatted`) and `AppVersionReader` interface in `lib/features/settings/domain/services/app_version_reader.dart`
- [ ] T033 [US6] Implement `PackageInfoAppVersionReader` using `package_info_plus` (no hardcoded version fallback) in `lib/features/settings/data/package_info_app_version_reader.dart` (depends on T032)
- [ ] T034 [US6] Create `AppVersionCubit` with `sealed class AppVersionState` in `lib/features/settings/presentation/logic/app_version_cubit.dart` (depends on T032)
- [ ] T035 [P] [US6] Create offline localized `PrivacyPolicyScreen` in `lib/features/settings/presentation/screens/privacy_policy_screen.dart` and register `AppRoutes.privacyPolicy` in `lib/app/routes.dart`
- [ ] T036 [P] [US6] Create `AboutSection` widget (version row, offline processing note, Privacy Policy link, `showLicensePage` link) in `lib/features/settings/presentation/widgets/about_section.dart`
- [ ] T037 [US6] Register `AppVersionReader` and `AppVersionCubit` in `lib/app/di/injector.dart` and wire `AboutSection` into `lib/features/settings/presentation/widgets/settings_body.dart` and `lib/features/settings/presentation/screens/settings_screen.dart` (depends on T033, T034, T035, T036)

**Checkpoint**: All 6 user stories are complete and independently testable.

---

## Phase 9: Polish & Verification Gates

**Purpose**: End-to-end widget tests, `AGENTS.md` compliance checks, and full verification gates.

- [ ] T038 [P] Add widget test verifying all 6 Settings sections render cleanly in both AR (RTL) and EN (LTR), confirmation dialogs block unconfirmed deletes, and version text binds from `AppVersionReader` in `test/features/settings/settings_screen_test.dart`
- [ ] T039 Run `dart format .`, `flutter analyze`, raw color leak check (`Color(0x` / `Colors.*` in `lib/features`, `lib/core/widgets`, `lib/app`), and `flutter test`; fix any warnings, failures, or file-size limit violations (`AGENTS.md` Section 6 & 9)
- [ ] T040 Walk through `specs/001-expand-settings-screen/quickstart.md` scenarios and confirm zero regressions

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Starts immediately (T001 → T002).
- **Foundational (Phase 2)**: Depends on Phase 1; blocks all user story UI wiring.
- **User Stories (Phases 3–8)**: Depend on Phase 2; can run in priority order (US1 → US2 → US3 → US4 → US5 → US6) or in parallel across separate widget files.
- **Polish (Phase 9)**: Depends on Phases 3–8 completion.

### Parallel Opportunities

- In Phase 2: T003, T004, T007, T008 can run in parallel.
- In Phases 4–8: Section widgets (`image_defaults_section.dart`, `video_defaults_section.dart`, `batch_defaults_section.dart`, `filename_suffix_tile.dart`, `about_section.dart`, `privacy_policy_screen.dart`) and domain interfaces/entities can be created in parallel before wiring into `settings_body.dart` / `settings_screen.dart`.
- Unit test tasks (T017, T024, T031, T038) can run in parallel with unrelated stories.

---

## Implementation Strategy

1. **MVP Increment**: Complete Phase 1 + Phase 2 + Phase 3 (US1) + Phase 4 (US2) to get the refreshed Settings architecture and image defaults live first.
2. **Core Compression Defaults**: Add Phase 5 (US3) and Phase 6 (US4).
3. **Trust, Storage & Release Hygiene**: Add Phase 7 (US5) and Phase 8 (US6).
4. **Gate Sign-off**: Run Phase 9 (`dart format`, `flutter analyze`, raw-color check, `flutter test`).
