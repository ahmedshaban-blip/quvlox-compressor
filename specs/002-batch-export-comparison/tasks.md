# Tasks: Batch Image Export, Cancellation & Before/After Comparison

**Input**: Design documents from `specs/002-batch-export-comparison/`
**Prerequisites**: [plan.md](file:///d:/Flutter/Quvlox-Compressor/quvlox-compressor/specs/002-batch-export-comparison/plan.md), [spec.md](file:///d:/Flutter/Quvlox-Compressor/quvlox-compressor/specs/002-batch-export-comparison/spec.md), [research.md](file:///d:/Flutter/Quvlox-Compressor/quvlox-compressor/specs/002-batch-export-comparison/research.md), [data-model.md](file:///d:/Flutter/Quvlox-Compressor/quvlox-compressor/specs/002-batch-export-comparison/data-model.md)

## Phase 1: Setup & Shared Component Promotion

**Purpose**: Promote the shared before/after comparison widget and add required localizations.

- [ ] T001 Promote `ImageComparison` to `lib/core/widgets/image_comparison.dart` and remove `lib/features/image_compress/presentation/widgets/image_comparison.dart`
- [ ] T002 [P] Update `ImageComparison` import in `lib/features/image_compress/presentation/widgets/compress_result_view.dart`
- [ ] T003 [P] Update `ImageComparison` import in `test/features/image_compress/image_comparison_test.dart`
- [ ] T004 Add AR and EN localization keys for save all, saved/failed/skipped/cancelled statuses, compare hint, and permission denied in `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, then run `flutter gen-l10n`

---

## Phase 2: Foundational (Batch Domain & State Contracts)

**Purpose**: Extend domain entities and state models required by US1, US2, US3, and US4.

- [ ] T005 [P] Add `BatchItemStatus.cancelled` and `outputFileName` getter citing `data-model.md` (`BatchItemStatus`, `BatchItem.outputFileName`) in `lib/features/batch/domain/entities/batch_item.dart`
- [ ] T006 [P] Add `cancelled` count citing `data-model.md` (`BatchSummary.cancelled`) in `lib/features/batch/domain/entities/batch_summary.dart`
- [ ] T007 Add `isCancelling` on `BatchRunning` and `BatchCancelled` state citing `data-model.md` (`BatchState`) in `lib/features/batch/presentation/logic/batch_state.dart`

---

## Phase 3: User Story 3 - Proper Batch Cancellation State (Priority: P1)

**Goal**: Cancelling an active batch finishes the in-flight item, marks unstarted items as cancelled, emits `BatchCancelled`, and records completed items in history once.

**Independent Test**: Start a batch of 3+ images, call `cancel()`, verify state transitions to `BatchCancelled` with unstarted items marked `cancelled` and completed items preserved.

- [ ] T008 [US3] Update `BatchCubit.cancel()` and `start()` to emit `BatchRunning(isCancelling: true)` and settle into `BatchCancelled` (or `BatchFinished` if no unstarted items remain) in `lib/features/batch/presentation/logic/batch_cubit.dart`
- [ ] T009 [US3] Update `BlocListener<BatchCubit, BatchState>` in `lib/app/routes.dart` to record completed items in `HistoryCubit` once when transitioning from `BatchRunning` to `BatchFinished` or `BatchCancelled`
- [ ] T010 [P] [US3] Update cancel test and add cancelled-state assertions in `test/features/batch/batch_cubit_test.dart`

---

## Phase 4: User Story 1 - Save and Share Compressed Batch Images (Priority: P1) 🎯 MVP

**Goal**: Provide `BatchExportCubit` for sequential "Save all" (skipping already-saved items) plus per-item save and share with full outcome handling.

**Independent Test**: Unit test `BatchExportCubit` covering save all, skip already saved, permission denied, cancel dialog, partial failures, and share.

- [ ] T011 [P] [US1] Create `BatchItemExportStatus` and `BatchExportState` citing `data-model.md` (`BatchItemExportStatus`, `BatchExportState`) in `lib/features/batch/presentation/logic/batch_export_state.dart`
- [ ] T012 [US1] Implement `BatchExportCubit` (`saveAll`, `saveItem`, `shareItem`) in `lib/features/batch/presentation/logic/batch_export_cubit.dart`
- [ ] T013 [US1] Wire `BlocProvider<BatchExportCubit>` into `AppRoutes.batch` in `lib/app/routes.dart`
- [ ] T014 [P] [US1] Create `BatchSummaryHeader` widget with saved bytes, counts, "Save all" button, progress, and outcome banner in `lib/features/batch/presentation/widgets/batch_summary_header.dart`
- [ ] T015 [P] [US1] Add unit tests for `BatchExportCubit` in `test/features/batch/batch_export_cubit_test.dart`

---

## Phase 5: User Story 2 & 4 - Before/After Comparison & Per-Item Size Visibility (Priority: P2/P3)

**Goal**: Show formatted original → compressed size per item, allow tapping any completed item to open `BatchComparisonScreen` using the shared `ImageComparison` widget with per-item Save/Share actions.

**Independent Test**: Widget test verifies completed item shows sizes, tapping opens comparison with `ImageComparison` and Save/Share buttons, and failed/cancelled items cannot open comparison.

- [ ] T016 [P] [US2] Create `BatchComparisonBody` using `lib/core/widgets/image_comparison.dart`, size summary card, export status feedback, and Save/Share footer in `lib/features/batch/presentation/widgets/batch_comparison_body.dart`
- [ ] T017 [US2] Create `BatchComparisonScreen` reusing `BatchExportCubit` via `BlocProvider.value` in `lib/features/batch/presentation/screens/batch_comparison_screen.dart`
- [ ] T018 [US4] Enhance `BatchItemTile` with original → compressed size display, cancelled status badge, tap-to-compare callback for `done` items, and compact per-item save/share/saved indicators in `lib/features/batch/presentation/widgets/batch_item_tile.dart`
- [ ] T019 [US1] Create `BatchBody` pure layout composition widget in `lib/features/batch/presentation/widgets/batch_body.dart`
- [ ] T020 [US1] Refactor `BatchScreen` to thin composition wiring `BatchCubit`, `BatchExportCubit`, `BatchBody`, and navigation to `BatchComparisonScreen` in `lib/features/batch/presentation/screens/batch_screen.dart`
- [ ] T021 [P] [US2] Expand widget tests in `test/features/batch/batch_screen_test.dart` for sizes, save-all, cancelled summary, and tap-to-compare flow

---

## Phase 6: Polish & Verification Gates

**Purpose**: Ensure code quality, formatting, localization, token hygiene, and all tests pass.

- [ ] T022 Run `dart format lib test`
- [ ] T023 Run `flutter analyze` and resolve any warnings or errors
- [ ] T024 Run raw color/style leak check across `lib/features`, `lib/core/widgets`, and `lib/app`
- [ ] T025 Run `flutter test` and verify zero regressions

## Dependencies & Execution Order

- Phase 1 (Setup/Promotion + L10n) → Phase 2 (Foundational entities/states) → Phases 3 & 4 (Cancellation & Export Cubits) → Phase 5 (Comparison & Batch UI) → Phase 6 (Verification).
- MVP scope: Phases 1–4 + T018–T020 deliver Save All, per-item Save/Share, and proper Cancellation.
- Full scope adds `BatchComparisonScreen` and expanded tests (T016, T017, T021).
