# Data Model: Batch Image Export, Cancellation & Before/After Comparison

## Entities & State

### `BatchItemStatus` (enum — extended)
- `waiting`: Queued, not started yet.
- `running`: Currently being compressed.
- `done`: Compressed successfully; `result` is non-null.
- `failed`: Compression threw `CompressionFailure`; `failureCode` is non-null.
- `cancelled`: Queue was cancelled before this item started.

### `BatchItem` (existing entity — unchanged core fields + helper)
- `source: CompressionSource`
- `settings: ImageCompressionSettings`
- `status: BatchItemStatus`
- `result: CompressedImage?`
- `failureCode: CompressionFailureCode?`
- Computed getter `isFinished`: `true` when `status` is `done`, `failed`, or `cancelled`.
- Computed getter `outputFileName`: `'${source.baseName}-compressed.${result!.format.extension}'` (safe when `result != null`).

### `BatchSummary` (existing entity — extended)
- `total: int`
- `succeeded: int`
- `failed: int`
- `cancelled: int` *(new)*
- `originalBytes: int`
- `resultBytes: int`
- Computed: `savedBytes => originalBytes - resultBytes`, `savedFraction => originalBytes == 0 ? 0 : savedBytes / originalBytes`.

### `BatchState` (sealed class — extended)
- `BatchIdle`
- `BatchRunning({items, currentIndex, isCancelling = false})`
- `BatchFinished({items})` — all items completed or failed (or stopped on `continueOnError: false`).
- `BatchCancelled({items})` *(new)* — user cancelled while items remained unstarted.

### `BatchItemExportStatus` (new enum)
- `idle` (not yet exported)
- `saving`
- `saved`
- `permissionDenied`
- `failed`
- `cancelled` (user dismissed save dialog)

### `BatchExportState` (new immutable state class)
- `itemStatuses: Map<int, BatchItemExportStatus>` — keyed by batch item index.
- `isSavingAll: bool`
- `saveAllCurrent: int`
- `saveAllTotal: int`
- `savedCount: int`
- `failedCount: int`
- `skippedCount: int`
- `permissionDenied: bool`
- `lastShareFailed: bool`
- `hasCompletedSaveAll: bool`
- Computed helpers: `statusFor(int index)`, `hasAnyWorking`.

## State Transitions

```text
Compression Queue (BatchCubit):
  BatchIdle ──start()──> BatchRunning(isCancelling: false)
  BatchRunning ──cancel()──> BatchRunning(isCancelling: true)
  BatchRunning(completed all / !continueOnError) ──> BatchFinished
  BatchRunning(cancelled with unstarted items) ──> BatchCancelled
  BatchFinished | BatchCancelled ──reset()──> BatchIdle

Export State (BatchExportCubit):
  idle ──saveItem(i)──> itemStatuses[i] = saving ──> saved | cancelled | permissionDenied | failed
  idle ──saveAll(items)──> isSavingAll = true (loop sequentially, skip already saved)
                      ──> isSavingAll = false, hasCompletedSaveAll = true
```
