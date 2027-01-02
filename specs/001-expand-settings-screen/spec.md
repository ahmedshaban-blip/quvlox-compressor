# Feature Specification: Expand Settings Screen

**Feature Branch**: `001-expand-settings-screen`

**Created**: 2027-01-02

**Status**: Draft

**Input**: User description: "إضافة كل الأقسام المقترحة لشاشة الإعدادات مع حفظ كل الإعدادات محليًا على جهاز المستخدم بدون مزامنة أو قاعدة بيانات: المظهر واللغة، افتراضيات ضغط الصور، افتراضيات ضغط الفيديو، إعدادات الضغط الجماعي، الحفظ والمساحة والخصوصية، وحول التطبيق مع قراءة رقم الإصدار ومزامنته من ملف pubspec.yaml."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Appearance & Language Preferences (Priority: P1)

As a user, I want to choose my preferred theme (light or dark) and language (Arabic or English) in the Settings screen so the app always matches my comfort and reading direction across launches.

**Why this priority**: These are existing core preferences that anchor the Settings screen and affect every screen immediately.

**Independent Test**: Open Settings, switch theme and language, close and reopen the app, and verify both preferences persist and apply immediately.

**Acceptance Scenarios**:

1. **Given** the user is on the Settings screen, **When** they switch between light and dark themes, **Then** the entire app updates immediately and remembers the choice after restart.
2. **Given** the user is on the Settings screen, **When** they switch between Arabic and English, **Then** all visible labels and layout direction (RTL/LTR) update immediately and persist after restart.

---

### User Story 2 - Default Image Compression Settings (Priority: P1)

As a user who compresses images frequently, I want to configure default image compression preferences once in Settings (quality, format, max dimension, and metadata preservation) so new image compression sessions start with my preferred baseline.

**Why this priority**: Directly saves repeated manual adjustments on every image compression session.

**Independent Test**: Change default image quality, format, max dimension, and metadata toggle in Settings, restart the app, open the image compression flow, and confirm those defaults are pre-selected.

**Acceptance Scenarios**:

1. **Given** the user sets default image quality to a value between 1% and 100%, **When** they start a new image compression session, **Then** the quality control initializes to that saved value.
2. **Given** the user picks a default format (JPEG, PNG, WebP, or same as original), **When** they start a new image compression session, **Then** that format is pre-selected.
3. **Given** the user sets a default max dimension (Original or a capped side length), **When** they start a new image compression session, **Then** that cap is pre-selected.
4. **Given** the user toggles "Keep metadata" (off by default to protect privacy), **When** they start a new image compression session, **Then** metadata handling matches the saved choice.
5. **Given** the user overrides any setting inside the image compression screen for a single file, **When** they finish and open another image later, **Then** the global default remains unchanged.

---

### User Story 3 - Default Video Compression Settings (Priority: P1)

As a user who compresses videos, I want to configure default video compression preferences (preset, codec, audio handling, and frame rate) so new video sessions open with the balance of size and quality I prefer.

**Why this priority**: Video compression has multiple technical choices that users often reuse consistently.

**Independent Test**: Update video preset, codec, audio option, and frame rate in Settings, restart the app, open video compression, and verify the defaults are pre-filled.

**Acceptance Scenarios**:

1. **Given** the user selects a default preset (Original, High 1080p, Medium 720p, or Low 480p), **When** they open a new video compression session, **Then** that preset is pre-selected.
2. **Given** the user selects a default codec (H.264 or H.265), **When** they open a new video compression session, **Then** that codec is pre-selected, with a clear note that H.265 availability depends on device capability.
3. **Given** the user selects default audio handling (Keep, Reduce, or Remove), **When** they open a new video compression session, **Then** that audio choice is pre-selected.
4. **Given** the user selects a default frame rate (Original, 60, 30, or 24 fps), **When** they open a new video compression session, **Then** that frame rate is pre-selected.
5. **Given** the user temporarily changes any option during a video session, **When** they start a subsequent session, **Then** the saved global defaults remain untouched.

---

### User Story 4 - Batch Compression Preferences (Priority: P2)

As a user compressing multiple images at once, I want to control how batch runs behave (error handling, applying default image settings, and temporary file cleanup) so large batches behave predictably without constant supervision.

**Why this priority**: Prevents frustration when one corrupt or unsupported file appears in a large batch and helps manage storage cleanly.

**Independent Test**: Toggle batch error handling, default-settings reuse, and temporary cleanup options in Settings, restart the app, run a batch with a mix of valid and invalid items, and verify behavior follows the saved settings.

**Acceptance Scenarios**:

1. **Given** "Continue on error" is enabled, **When** one image fails during batch compression, **Then** that item is marked as failed and the remaining items continue processing.
2. **Given** "Continue on error" is disabled, **When** one image fails during batch compression, **Then** the batch stops processing remaining items immediately and reports the failure.
3. **Given** "Apply default image settings" is enabled, **When** a new batch starts, **Then** every item uses the user's saved default image compression settings.
4. **Given** "Clean up temporary files after saving" is enabled, **When** a batch finishes and results are saved, **Then** temporary intermediate files for that batch are removed.

---

### User Story 5 - Storage, Naming & Privacy Controls (Priority: P2)

As a privacy- and storage-conscious user, I want to control output filename suffixes, inspect and clear temporary cache files, clear compression history with confirmation, and reset all settings to their factory defaults.

**Why this priority**: An offline media compressor can accumulate temporary files and history entries over time; users need clear, safe control over local device storage.

**Independent Test**: Set a custom filename suffix, view cache size, clear cache (seeing size drop to 0 or near 0), clear history via confirmation dialog, and reset all settings to defaults.

**Acceptance Scenarios**:

1. **Given** the user enters a filename suffix (default `_compressed`), **When** a compressed file is saved or exported, **Then** the output name includes that suffix before the file extension.
2. **Given** the user opens Settings, **When** the Storage section renders, **Then** the current temporary cache size is calculated and shown in a human-readable unit (e.g., KB/MB).
3. **Given** the user taps "Clear cache", **When** they confirm or trigger the action, **Then** temporary cache files are removed, a confirmation message is displayed, and the displayed cache size updates immediately.
4. **Given** the user taps "Clear history", **When** they confirm in the dialog, **Then** all saved history entries are removed and a confirmation message is displayed; if canceled, nothing is deleted.
5. **Given** the user taps "Reset all settings", **When** they confirm in the dialog, **Then** every preference returns to its initial default value immediately and persists on restart; if canceled, nothing changes.

---

### User Story 6 - About & Single-Source Version Info (Priority: P3)

As a user, I want to view the app's exact version number (always synchronized with the app's single release version source), read a clear offline-privacy statement, view the privacy policy, and browse open-source licenses.

**Why this priority**: Builds trust in an offline compressor and prevents stale, manually hardcoded version numbers.

**Independent Test**: Open the About section in Settings, verify the displayed version matches the release version defined in `pubspec.yaml`, confirm the 100% offline processing statement is visible, and open both the privacy policy view and open-source licenses view.

**Acceptance Scenarios**:

1. **Given** the app version is defined in `pubspec.yaml` (e.g., `1.0.0+1`), **When** the user views the About section, **Then** the displayed version and build number match that exact release value with no manual duplication.
2. **Given** the user views the About section, **When** reading the privacy assurance, **Then** it clearly states that all compression runs locally on the device with zero uploads, accounts, or servers.
3. **Given** the user taps "Privacy Policy", **When** the view opens, **Then** a readable, localized privacy policy explaining local-only processing is shown offline.
4. **Given** the user taps "Open-source licenses", **When** the view opens, **Then** the standard list of included library licenses is displayed.

---

### Edge Cases

- What happens when a user clears the filename suffix field completely or enters characters invalid for filenames (e.g., `/`, `\`, `:`, `*`, `?`, `"`, `<`, `>`, `|`)? The system MUST reject invalid filename characters and either disallow empty suffix or fall back to `_compressed` cleanly with feedback.
- What happens when the user selects PNG as the default image format? Quality slider still stores its value (for when switching back to JPEG/WebP) and clearly indicates quality does not apply to lossless PNG.
- What happens when a user enables H.265 on a device without hardware H.265 encoding support? A clear note warns that H.265 depends on device capability, and compression continues to rely on engine capability fallback/error reporting.
- What happens when cache size calculation fails or the cache directory is empty? Display `0 B` gracefully without crashing or blocking the rest of the Settings screen.
- What happens when "Clear cache" or "Clear history" is tapped while no cache/history exists? Show a friendly message that nothing needed clearing without errors.
- What happens if stored local preference values are corrupted, missing, or from an older app version? Fall back safely to the defined default value for each field.
- What happens when the app runs completely offline? Every section, action, privacy policy, license viewer, and version display works without network access.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST store and restore all Settings locally on the user's device only, with zero database sync, cloud backup logic, or network calls.
- **FR-002**: System MUST organize the Settings screen into six clear sections: Appearance & Language, Image Compression Defaults, Video Compression Defaults, Batch Compression, Storage & Privacy, and About.
- **FR-003**: System MUST preserve existing theme (light/dark) and language (Arabic/English) controls with immediate effect and persistence across restarts.
- **FR-004**: System MUST allow configuring default image compression settings: quality (1–100, default 80), format (JPEG, PNG, WebP, or same as original; default JPEG), max dimension (Original or preset caps such as 2560, 1920, 1080, 720 px; default Original), and keep metadata toggle (default off).
- **FR-005**: System MUST allow configuring default video compression settings: preset (Original, High, Medium, Low; default Medium), codec (H.264, H.265; default H.264), audio handling (Keep, Reduce, Remove; default Keep), and frame rate (Original, 60, 30, 24 fps; default Original).
- **FR-006**: System MUST apply saved image and video defaults as initial values when starting a new compression session, without overwriting global defaults when a user makes per-session changes.
- **FR-007**: System MUST allow configuring batch compression preferences: continue on error (default on), apply saved default image settings to new batches (default on), and clean up temporary batch files after saving (default on).
- **FR-008**: System MUST allow configuring the output filename suffix (default `_compressed`), sanitizing or rejecting characters invalid for device filesystems.
- **FR-009**: System MUST calculate and display current temporary cache size, allow clearing temporary cache files with immediate UI refresh, and report the outcome to the user.
- **FR-010**: System MUST provide a "Clear history" action protected by a confirmation dialog that permanently deletes saved compression history entries only when confirmed.
- **FR-011**: System MUST provide a "Reset all settings" action protected by a confirmation dialog that restores all preferences to factory defaults only when confirmed.
- **FR-012**: System MUST display the app version and build number read automatically from the release version defined in `pubspec.yaml` (single source of truth, never hardcoded manually in UI strings or code).
- **FR-013**: System MUST display a localized 100% offline processing notice, an accessible offline Privacy Policy view, and an open-source licenses viewer inside the About section.
- **FR-014**: System MUST localize every visible label, description, dialog, option, and feedback message in both Arabic (RTL) and English (LTR).
- **FR-015**: System MUST fall back to safe default values if any persisted preference is missing or unrecognized.

### Key Entities *(include if feature involves data)*

- **AppPreferences**: Represents all user-configurable local preferences across Appearance & Language, Image Defaults, Video Defaults, Batch Behavior, and Output Naming.
- **ImageDefaultSettings**: Default quality (1–100), format, optional max dimension cap, and metadata preservation flag.
- **VideoDefaultSettings**: Default preset, codec, audio option, and frame rate cap.
- **BatchPreferences**: Continue-on-error flag, apply-default-image-settings flag, and clean-up-temp-files flag.
- **CacheSummary**: Total byte count of temporary files created by the app that can be safely cleared.
- **AppVersionInfo**: Read-only version name and build number synchronized with `pubspec.yaml`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of configurable settings persist accurately across app restarts without network connectivity.
- **SC-002**: Users opening a new image, video, or batch session see their saved default options pre-selected 100% of the time without manual re-entry.
- **SC-003**: Overriding an option inside an individual compression session alters global defaults 0% of the time.
- **SC-004**: Displayed app version and build number match the active `pubspec.yaml` version 100% of the time with zero hardcoded version strings.
- **SC-005**: Destructive actions (Clear history, Reset all settings) require explicit confirmation 100% of the time before modifying or deleting data.
- **SC-006**: Clearing temporary cache reduces the displayed temporary cache size to `0 B` (or only currently active in-use files) immediately after completion.
- **SC-007**: All Settings controls and text render cleanly without truncation or overlap in both Arabic (RTL) and English (LTR) at standard and enlarged font scales.

## Assumptions

- All settings remain strictly on-device with no user accounts, cloud sync, or backend database.
- Output filename suffix defaults to `_compressed` and invalid path characters are disallowed.
- Clearing cache removes only temporary files generated in the app's own temporary/cache directory and never deletes user-saved gallery photos/videos or history entries.
- Clearing history removes saved history entries without deleting compressed files already saved to the device gallery/storage.
- Resetting settings resets theme, language, image defaults, video defaults, batch preferences, and filename suffix to their initial defaults, without deleting history or saved media.
- Version reading uses platform build metadata synchronized automatically from `pubspec.yaml` during build (no runtime parsing of raw `pubspec.yaml` file from disk).
- The Privacy Policy is bundled locally inside the app so it remains readable offline.
