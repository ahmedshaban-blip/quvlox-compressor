# Research: Expand Settings Screen

**Feature**: `001-expand-settings-screen` | **Date**: 2027-01-02

## Decision 1: Single-Source App Version Sync from `pubspec.yaml`

- **Decision**: Use `package_info_plus` behind an abstract `AppVersionReader` interface in `features/settings/domain/services/`, returning `AppVersionInfo(version, buildNumber)`.
- **Rationale**: Flutter automatically writes `pubspec.yaml`'s `version: X.Y.Z+B` into Android `versionName`/`versionCode`, iOS `CFBundleShortVersionString`/`CFBundleVersion`, and Windows/Web build metadata at build time. `package_info_plus` reads that exact metadata at runtime without bundling raw `pubspec.yaml` as an asset or requiring manual codegen.
- **Alternatives considered**:
  - *Hardcoded Dart constant*: Rejected — drifts out of sync with `pubspec.yaml` and violates FR-012.
  - *Bundling `pubspec.yaml` in `flutter.assets` and parsing it*: Rejected — ships internal project configuration (dependencies, dev notes) inside the release app and adds parsing complexity.
  - *`--dart-define` flags*: Rejected — requires custom CI/local run flags every time someone runs `flutter run` or `flutter build`.

## Decision 2: Cross-Feature Default Sharing Without Violating Clean Architecture

- **Decision**: Place pure Dart, immutable preference value types (`DefaultImagePreferences`, `DefaultVideoPreferences`, `DefaultBatchPreferences`, `CompressionDefaults`, and `FilenameSuffixSanitizer`) in `lib/core/preferences/` and expose a read-only `CompressionDefaultsProvider` (implemented by `SettingsStore`).
- **Rationale**: `AGENTS.md` strictly forbids cross-feature imports (`image_compress`, `video_compress`, and `batch` must not import `features/settings/`). Putting pure Dart value types and the sanitizer in `lib/core/preferences/` keeps all features decoupled while using a single `SharedPreferences` backing store.
- **Alternatives considered**:
  - *Importing `SettingsStore` directly from `image_compress` / `video_compress` / `batch`*: Rejected — violates `AGENTS.md`'s no-cross-feature-imports rule.
  - *Passing settings solely via `Navigator` route arguments from Home*: Rejected — fragile and duplicates wiring across entry points.

## Decision 3: Local Persistence & Safe Fallback Strategy

- **Decision**: Extend the existing `SettingsStore` and `SharedPreferencesSettingsStore` with namespaced keys (`settings.image.*`, `settings.video.*`, `settings.batch.*`, `settings.output.suffix`) and `resetAll()`. Every reader returns a defined default when the key is missing or its stored string/int is invalid or out of range.
- **Rationale**: Reuses existing `SharedPreferences` singleton already registered in `lib/app/di/injector.dart`. No schema migration or database required.
- **Alternatives considered**:
  - *SQLite / Hive / Isar*: Rejected — unnecessary dependency weight for a small set of flat preferences.
  - *JSON blob under one key*: Rejected — one corrupted field could break all preferences; individual keys allow granular fallback.

## Decision 4: Temporary Cache Measurement & Cleanup

- **Decision**: Create `CacheStorageService` (abstract interface in `domain/services/`) implemented by `TempDirCacheStorageService` using `path_provider`'s `getTemporaryDirectory()`.
  - Measure: recursively sum file sizes safely (skip unreadable/missing entries, return `0` on failure or on Web).
  - Clear: delete files/subdirectories created inside the temp directory safely without touching gallery files, app documents, or `SharedPreferences`.
- **Rationale**: `path_provider` is already a direct dependency. Never throws uncaught exceptions to the UI layer; maps failures cleanly to a user-friendly state.
- **Alternatives considered**:
  - *Deleting `getApplicationDocumentsDirectory()`*: Rejected — could delete persisted user data.

## Decision 5: Offline Privacy Policy & Open-Source Licenses

- **Decision**:
  - Open-source licenses: use Flutter's built-in `showLicensePage(context: context, applicationName: l10n.appTitle, applicationVersion: versionLabel)` (works 100% offline).
  - Privacy Policy: add a clean, localized `PrivacyPolicyScreen` (accessible via `AppRoutes.privacyPolicy`) explaining local-only on-device processing, zero uploads/accounts/tracking, and metadata stripping behavior.
- **Rationale**: Works offline with zero external URL dependencies or WebView bloat.
- **Alternatives considered**:
  - *External URL launch*: Rejected — fails offline and requires adding `url_launcher`.

## Decision 6: State Management Decomposition

- **Decision**: Split Settings logic into cohesive Cubits matching `AGENTS.md`:
  - Existing: `ThemeCubit`, `LanguageCubit` (app-wide singletons)
  - New: `PreferencesCubit` (image/video/batch defaults + filename suffix + `resetAll()`), `StorageSettingsCubit` (cache measurement, clear cache, clear history with status), `AppVersionCubit` (loads `AppVersionInfo` once)
- **Rationale**: Respects SRP and the 200-line Cubit limit, and makes each flow straightforward to unit test independently.
