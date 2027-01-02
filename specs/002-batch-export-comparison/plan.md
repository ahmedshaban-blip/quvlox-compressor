# Implementation Plan: Batch Image Export, Cancellation & Before/After Comparison

**Branch**: `002-batch-export-comparison` | **Date**: 2027-01-02 | **Spec**: [spec.md](file:///d:/Flutter/Quvlox-Compressor/quvlox-compressor/specs/002-batch-export-comparison/spec.md)

## Summary

Complete the batch image compression workflow by:
1. Promoting the existing before/after `ImageComparison` widget to `lib/core/widgets/` so both single-image and batch flows share one component.
2. Fixing `BatchCubit` cancellation to emit `BatchCancelled` with unstarted items marked `BatchItemStatus.cancelled` and already-completed items preserved and recorded in history.
3. Adding `BatchExportCubit` for sequential "Save all" (skipping already-saved items) plus per-item Save and Share with full outcome handling (`saved`, `cancelled`, `permissionDenied`, `failed`).
4. Updating `BatchScreen` (decomposed into `BatchBody` + focused widgets) to show per-item sizes, tap-to-compare navigation to `BatchComparisonScreen`, "Save all" controls/progress/summary, and per-item Save/Share indicators.
5. Localizing all new strings in Arabic (RTL) and English (LTR).

## Technical Context

- **Language/Version**: Dart 3 / Flutter
- **State Management**: `flutter_bloc` (`Cubit` + immutable states, `isClosed` guards)
- **DI**: `RepositoryProvider` / `get_it` (reusing existing `ImageCompressor` and `ResultExporter`)
- **Localization**: `lib/l10n/app_ar.arb` (default, RTL) + `lib/l10n/app_en.arb` (LTR) via `flutter gen-l10n`
- **Design System**: `lib/core/theme/` tokens only (`context.colors.*`, `AppSpacing`, `AppRadii`, `AppTypography`)
- **Testing**: `flutter_test` unit + widget tests (offline, faked `ImageCompressor` and `ResultExporter`)

## Constitution & AGENTS.md Check

- [x] Strict feature-based architecture (`lib/features/batch/{domain,presentation}/`).
- [x] Zero cross-feature presentation imports (`ImageComparison` promoted to `lib/core/widgets/`).
- [x] Pure Dart `domain/` (no Flutter imports in `batch_item.dart` or `batch_summary.dart`).
- [x] Cubits only (`BatchCubit`, `BatchExportCubit`), no `ChangeNotifier`/`Provider`.
- [x] Hard file/method limits honored (Screen ≤ 120 lines, Widget ≤ 150 lines, Cubit ≤ 200 lines).
- [x] Zero hardcoded colors, spacing, radii, or user-facing strings; RTL-safe layout.
- [x] Verification gates: `dart format`, `flutter analyze`, raw color check, `flutter test`.

## File Changes Overview

| Path | Action | Purpose |
|------|--------|---------|
| `lib/core/widgets/image_comparison.dart` | New (moved) | Shared before/after image comparison widget |
| `lib/features/image_compress/presentation/widgets/image_comparison.dart` | Delete | Replaced by `lib/core/widgets/image_comparison.dart` |
| `lib/features/image_compress/presentation/widgets/compress_result_view.dart` | Edit | Import `core/widgets/image_comparison.dart` |
| `lib/features/batch/domain/entities/batch_item.dart` | Edit | Add `BatchItemStatus.cancelled`, `outputFileName` helper |
| `lib/features/batch/domain/entities/batch_summary.dart` | Edit | Add `cancelled` count |
| `lib/features/batch/presentation/logic/batch_state.dart` | Edit | Add `isCancelling` on `BatchRunning`, add `BatchCancelled` |
| `lib/features/batch/presentation/logic/batch_cubit.dart` | Edit | Transition cleanly to `BatchCancelled` on cancel |
| `lib/features/batch/presentation/logic/batch_export_state.dart` | New | Immutable export state for batch & per-item export |
| `lib/features/batch/presentation/logic/batch_export_cubit.dart` | New | Sequential save-all, single save, single share |
| `lib/features/batch/presentation/screens/batch_screen.dart` | Edit | Composition, listeners, comparison navigation |
| `lib/features/batch/presentation/screens/batch_comparison_screen.dart` | New | Full before/after screen for a single batch item |
| `lib/features/batch/presentation/widgets/batch_body.dart` | New | Pure layout body for `BatchScreen` |
| `lib/features/batch/presentation/widgets/batch_summary_header.dart` | New | Summary stats, save-all action/progress/outcome |
| `lib/features/batch/presentation/widgets/batch_item_tile.dart` | Edit | Size delta, tap-to-compare, save/share/status actions |
| `lib/features/batch/presentation/widgets/batch_comparison_body.dart` | New | Summary card + shared `ImageComparison` + save/share footer |
| `lib/app/routes.dart` | Edit | Provide `BatchExportCubit`; record history on `BatchFinished` & `BatchCancelled` |
| `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` | Edit | New localized strings for save-all, cancelled, compare, statuses |
| `test/features/image_compress/image_comparison_test.dart` | Edit | Update import to `core/widgets/image_comparison.dart` |
| `test/features/batch/batch_cubit_test.dart` | Edit | Update cancel test to expect `BatchCancelled` |
| `test/features/batch/batch_export_cubit_test.dart` | New | Unit tests for save-all, skip saved, permission denied, share |
| `test/features/batch/batch_screen_test.dart` | Edit | Tests for save-all, cancelled state, sizes, tap-to-compare |
