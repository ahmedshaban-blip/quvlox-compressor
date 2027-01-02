# Research: Batch Image Export, Cancellation & Before/After Comparison

## Decisions

### 1. Shared Before/After Comparison Component
- **Decision**: Promote `ImageComparison` from `lib/features/image_compress/presentation/widgets/image_comparison.dart` to `lib/core/widgets/image_comparison.dart`.
- **Rationale**: `AGENTS.md` forbids cross-feature presentation imports and defines the promotion rule: move a widget to `lib/core/widgets/` when it is domain-agnostic and reused by 2+ features (`image_compress` and `batch`). `ImageComparison` takes only `Uint8List original`, `Uint8List result`, and `double aspectRatio`—zero feature-domain coupling.
- **Alternatives considered**: Duplicating the widget inside `lib/features/batch/presentation/widgets/` (rejected: violates DRY and risks drift between single and batch comparisons).

### 2. Separate `BatchExportCubit` vs. Merging Into `BatchCubit`
- **Decision**: Keep `BatchCubit` strictly responsible for compression queue execution and cancellation; add a dedicated `BatchExportCubit` responsible for saving all, saving one item, and sharing one item.
- **Rationale**: Satisfies SRP and `AGENTS.md` ("One Cubit per cohesive domain flow", Cubit file ≤ 200 lines). Also allows `BatchComparisonScreen` to receive the same `BatchExportCubit` instance via `BlocProvider.value` so saving an item inside the comparison screen immediately reflects as "saved" back in the batch list.
- **Alternatives considered**: Merging export logic into `BatchCubit` (rejected: couples compression and platform export states, complicates state transitions and testing).

### 3. Proper Cancellation State Transition
- **Decision**: Add `BatchItemStatus.cancelled` and a `BatchCancelled` subclass of `BatchState`, plus a `bool isCancelling` field on `BatchRunning`.
- **Rationale**: When `cancel()` is called during `BatchRunning`, setting `_cancelled = true` and emitting `BatchRunning(..., isCancelling: true)` immediately disables double-tapping Cancel. Once the in-flight `compress()` completes, remaining unstarted items are marked `BatchItemStatus.cancelled` and `BatchCancelled(items: items)` is emitted. If the cancelled item happened to be the last item in the queue, `BatchFinished(items: items)` is emitted instead.
- **Alternatives considered**: Keeping `BatchRunning` indefinitely after cancel (current bug—rejected).

### 4. Sequential "Save All" With Already-Saved Skipping
- **Decision**: `BatchExportCubit.saveAll(items)` loops sequentially through items where `item.status == BatchItemStatus.done && item.result != null`. Items whose export status is already `saved` are skipped (`skippedCount++`).
- **Rationale**: Sequential saving avoids flooding platform gallery APIs or mobile memory, handles permission denial cleanly without throwing uncaught exceptions, and prevents duplicate gallery entries when a user saves one photo from comparison and then taps "Save all".
- **Alternatives considered**: Parallel `Future.wait` (rejected: can trigger OS rate limits, duplicate permission prompts, or OOM on large batches).

### 5. History Recording Without Duplicates
- **Decision**: In `lib/app/routes.dart`, update `BlocListener<BatchCubit, BatchState>` to trigger when transitioning from `BatchRunning` to either `BatchFinished` or `BatchCancelled`, recording each item with `item.status == BatchItemStatus.done` once.
- **Rationale**: Matches `FR-009` and `SC-005` cleanly without adding persistence dependencies into `BatchCubit`.
