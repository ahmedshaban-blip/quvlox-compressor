# Data Model: Expand Settings Screen

**Feature**: `001-expand-settings-screen` | **Date**: 2027-01-02

All data is stored locally on-device using `SharedPreferences` (except runtime `CacheSummary` and `AppVersionInfo`). Zero database sync, zero network access.

## Shared Core Entities (`lib/core/preferences/`)

### 1. `DefaultImagePreferences` (immutable, `Equatable`)

| Field | Type | Default | Storage Key | Validation / Fallback |
| --- | --- | --- | --- | --- |
| `quality` | `int` | `80` | `settings.image.quality` | Clamped to `1..100`; missing/invalid → `80` |
| `formatName` | `String` | `'jpeg'` | `settings.image.format` | One of `jpeg`, `png`, `webp`, `sameAsOriginal`; else `'jpeg'` |
| `maxDimension` | `int?` | `null` (Original) | `settings.image.maxDimension` | `null` or one of `2560`, `1920`, `1080`, `720` (`> 0`); else `null` |
| `keepMetadata` | `bool` | `false` | `settings.image.keepMetadata` | Missing → `false` |

### 2. `DefaultVideoPreferences` (immutable, `Equatable`)

| Field | Type | Default | Storage Key | Validation / Fallback |
| --- | --- | --- | --- | --- |
| `presetName` | `String` | `'medium'` | `settings.video.preset` | One of `original`, `high`, `medium`, `low`; else `'medium'` |
| `codecName` | `String` | `'h264'` | `settings.video.codec` | One of `h264`, `h265`; else `'h264'` |
| `audioOptionName` | `String` | `'keep'` | `settings.video.audio` | One of `keep`, `reduce`, `remove`; else `'keep'` |
| `frameRateName` | `String` | `'original'` | `settings.video.frameRate` | One of `original`, `fps60`, `fps30`, `fps24`; else `'original'` |

### 3. `DefaultBatchPreferences` (immutable, `Equatable`)

| Field | Type | Default | Storage Key | Validation / Fallback |
| --- | --- | --- | --- | --- |
| `continueOnError` | `bool` | `true` | `settings.batch.continueOnError` | Missing → `true` |
| `applyDefaultImageSettings` | `bool` | `true` | `settings.batch.applyDefaultImageSettings` | Missing → `true` |
| `cleanupTempFilesAfterSave` | `bool` | `true` | `settings.batch.cleanupTempFilesAfterSave` | Missing → `true` |

### 4. `CompressionDefaults` (aggregate, immutable, `Equatable`)

| Field | Type | Default | Storage Key | Validation / Fallback |
| --- | --- | --- | --- | --- |
| `image` | `DefaultImagePreferences` | const default | (above) | Per-field fallback |
| `video` | `DefaultVideoPreferences` | const default | (above) | Per-field fallback |
| `batch` | `DefaultBatchPreferences` | const default | (above) | Per-field fallback |
| `filenameSuffix` | `String` | `'_compressed'` | `settings.output.filenameSuffix` | Sanitized via `FilenameSuffixSanitizer`; empty/invalid → `'_compressed'` |

### 5. `FilenameSuffixSanitizer` Rules

- Trim leading/trailing whitespace.
- Reject characters forbidden in device filenames: `/`, `\`, `:`, `*`, `?`, `"`, `<`, `>`, `|`, and control characters.
- Max length: `24` characters.
- If empty after trimming or contains forbidden characters → return invalid result (UI shows localized validation message and keeps previous valid suffix, or restores `'_compressed'`).

## Settings Feature Entities (`lib/features/settings/domain/entities/`)

### 6. `CacheSummary` (immutable, `Equatable`)

| Field | Type | Notes |
| --- | --- | --- |
| `bytes` | `int` | Non-negative total size of removable temporary files (`>= 0`). |

### 7. `AppVersionInfo` (immutable, `Equatable`)

| Field | Type | Notes |
| --- | --- | --- |
| `version` | `String` | Semantic version from `pubspec.yaml` (e.g. `1.0.0`). |
| `buildNumber` | `String` | Build number from `pubspec.yaml` (e.g. `1`). |
| `formatted` | `String` | Helper getter: `buildNumber.isEmpty ? version : '$version+$buildNumber'`. |

## Existing Keys Preserved

| Key | Entity | Default |
| --- | --- | --- |
| `settings.language` | `AppLanguage` | `arabic` (`'ar'`) |
| `settings.theme` | `AppThemeMode` | `light` |

## Reset Semantics (`resetAll()`)

When the user confirms "Reset all settings":
- Removes all `settings.*` keys (language, theme, image defaults, video defaults, batch preferences, filename suffix).
- Immediately emits factory defaults across `ThemeCubit`, `LanguageCubit`, and `PreferencesCubit`.
- Does **not** delete saved gallery media or compression history.

## State Models (`presentation/logic/`)

- **`PreferencesCubit`** (`Cubit<CompressionDefaults>`): emits updated immutable `CompressionDefaults` synchronously on every user change and writes to `SettingsStore`.
- **`StorageSettingsState`** (single immutable `Equatable` class with `copyWith`):
  - `cacheBytes` (`int`, default `0`)
  - `status` (`StorageActionStatus`: `idle`, `loadingCache`, `clearingCache`, `clearingHistory`, `success`, `empty`, `error`)
  - `feedback` (`StorageFeedback?`: `cacheCleared`, `cacheAlreadyEmpty`, `historyCleared`, `historyAlreadyEmpty`, `error`)
- **`AppVersionState`**: `sealed class` (`AppVersionLoading`, `AppVersionLoaded(AppVersionInfo)`, `AppVersionUnavailable`).
