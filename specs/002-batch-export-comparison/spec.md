# Feature Specification: Batch Image Export, Cancellation & Before/After Comparison

**Feature Branch**: `002-batch-export-comparison`

**Created**: 2027-01-02

**Status**: Draft

**Input**: User description: "اه عاوز اكمل الحاجات الناقصة دي ولو نقدر نعمل بردو الصورة قبل وبعد لكل صورة من المجموعه زي اللي في مسار ضغط الصورة الفردية"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Save and Share Compressed Batch Images (Priority: P1)

After compressing a group of images, the user can save all successfully compressed images to their device in one action, or save/share any individual compressed image from the batch results without leaving the app or re-compressing.

**Why this priority**: Without saving or sharing, batch compression produces results trapped in memory that the user cannot actually use. This is the core missing value of the batch feature.

**Independent Test**: Compress a batch of 3 images; verify a "Save all" action saves all 3 images and reports the outcome, and verify individual save and share actions work on a single completed image.

**Acceptance Scenarios**:

1. **Given** a finished batch with 3 successfully compressed images, **When** the user taps "Save all", **Then** the system attempts to save each completed image in sequence, shows progress/completion feedback, and reports how many images were saved and how many failed (if any).
2. **Given** a finished batch containing completed and failed images, **When** the user taps "Save all", **Then** only successfully compressed images are saved; failed images are skipped without blocking the rest.
3. **Given** a finished batch where the user requests to save an individual image, **When** the platform saves it successfully, **Then** that image shows a clear "saved" confirmation without forcing re-export of other images.
4. **Given** a finished batch where the user requests to share an individual image, **When** the share action is triggered, **Then** the system share sheet opens with that compressed image.
5. **Given** gallery/storage permission is denied during save, **When** the outcome is returned, **Then** the user sees a clear localized message explaining the denial and can still use Share as an alternative.
6. **Given** the user cancels a save dialog (e.g., on desktop), **When** saving stops, **Then** the app treats it as cancelled (not an error) and keeps the remaining results accessible.

---

### User Story 2 - Interactive Before/After Comparison Per Image (Priority: P2)

For any successfully compressed image in the batch, the user can open an interactive before/after comparison view matching the single-image compression experience—allowing them to visually compare the original and compressed versions side-by-side inside a single frame with a draggable divider, labeled "Before" and "After" badges, pinch-to-zoom, and size details.

**Why this priority**: Users want confidence that batch compression preserved acceptable visual quality on every photo before saving or deleting originals.

**Independent Test**: Complete a batch with 2 images, tap one completed image, verify the before/after comparison opens with original and compressed images, drag the divider handle, zoom in/out, and trigger save/share for that image from the comparison view.

**Acceptance Scenarios**:

1. **Given** a completed image item in the batch list, **When** the user taps that item (or its compare action), **Then** a before/after comparison view opens showing that image's original and compressed versions in one frame with labeled "Before" and "After" badges.
2. **Given** the before/after comparison view is open, **When** the user drags the divider handle horizontally, **Then** the split between original and compressed images updates smoothly across the full image width.
3. **Given** the before/after comparison view is open, **When** the user pinches to zoom or pans, **Then** they can inspect fine details of both versions up to 4x magnification.
4. **Given** the before/after comparison view is open, **When** the user reviews the details, **Then** the original size, compressed size, and savings are displayed alongside Save and Share actions for that specific image.
5. **Given** a failed or not-yet-finished image item in the batch list, **When** the user views it, **Then** the before/after comparison cannot be opened for it, and failed items show a clear failure indicator.

---

### User Story 3 - Proper Batch Cancellation State (Priority: P1)

When the user cancels an in-progress batch, the system stops starting new images after the image currently being compressed finishes, transitions cleanly out of the "running" state into a stopped/cancelled summary state, preserves all already-completed images so the user can still compare, save, or share them, and records completed images in compression history.

**Why this priority**: Currently cancelling a batch leaves the screen stuck in a running state with no summary or recovery, which feels broken.

**Independent Test**: Start a batch of 4 images, tap Cancel while the 2nd image is running; verify the 2nd image finishes (or stops safely), images 3 and 4 are not compressed, the screen transitions to a cancelled summary showing the completed count and remaining unstarted count, and the completed images can be compared, saved, or shared.

**Acceptance Scenarios**:

1. **Given** a batch of 4 images is running and image 1 is done while image 2 is in progress, **When** the user taps Cancel, **Then** the UI immediately acknowledges the cancellation request (preventing double-cancel), finishes image 2, skips images 3 and 4, and transitions to a cancelled summary state.
2. **Given** a batch was cancelled with at least 1 completed image, **When** the cancelled summary is displayed, **Then** the user can still inspect before/after comparison, save, share, and see the saved bytes for the completed images.
3. **Given** a batch was cancelled with at least 1 completed image, **When** it transitions to the cancelled summary, **Then** each completed image is recorded in the user's compression history exactly once.
4. **Given** a batch was cancelled before any image completed, **When** it transitions to the cancelled summary, **Then** it shows that 0 images were completed and disables/hides "Save all".

---

### User Story 4 - Per-Item Size and Savings Visibility (Priority: P3)

Each completed item in the batch list displays its original size, compressed size, and saved space (or percentage), giving users an instant overview before opening individual comparisons.

**Why this priority**: Helps users quickly spot outliers (e.g., an image that barely shrank or grew) without opening every single photo one by one.

**Independent Test**: Complete a batch of 3 images; verify each completed row shows the filename, status, original vs. compressed size, and clear visual cues in both Arabic (RTL) and English (LTR).

**Acceptance Scenarios**:

1. **Given** a completed batch item, **When** displayed in the batch list, **Then** the row shows the file name, completion status, and formatted original → compressed size (with bidirectional isolation so numbers and units render accurately in RTL).
2. **Given** a batch item that was cancelled before starting, **When** displayed in the cancelled summary, **Then** it clearly shows a "cancelled" / unstarted status distinct from "waiting" or "failed".

---

### Edge Cases

- What happens when all images in a batch fail? The finished summary shows 0 succeeded, N failed, and hides or disables "Save all".
- What happens when the user saves an individual image and then taps "Save all"? Already-saved items may either be skipped cleanly (preferred) or clearly tracked so users are not confused by duplicate counts.
- What happens when the user taps Cancel right before the last image finishes? The batch settles cleanly into either Finished (all items completed) or Cancelled (some items remained unstarted) — never stuck in Running.
- What happens when a compressed image ends up the same size or larger than the original? Saved bytes display accurately without crashing or misleading percentages.
- What happens when saving encounters a failure on one image during "Save all"? Remaining images still attempt to save, and the final summary reports saved vs. failed counts.
- What happens when switching between Arabic (RTL) and English (LTR), or between Light and Dark themes? All new labels, badges, sizes, and comparison controls adapt cleanly with proper directional layout and theme tokens.
- What happens when a user has a large batch on a low-memory device? Only the comparison view for the single currently-inspected image decodes/displays full-resolution before/after images at a time.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide a "Save all" action on batch completion (and on cancelled batches with at least one completed image) that exports every completed, not-yet-saved compressed image through the existing device export capability.
- **FR-002**: System MUST provide per-image Save and Share actions for each completed image in the batch (accessible from the item row or its comparison view).
- **FR-003**: System MUST handle every export outcome distinctly: saved, cancelled by user, permission denied (offering Share as fallback), and failed.
- **FR-004**: System MUST display progress and a final summary for "Save all" showing how many images were saved and how many failed/skipped.
- **FR-005**: System MUST allow the user to open an interactive before/after comparison view for any completed image in the batch, displaying both the original and compressed image inside one frame with a draggable divider, labeled "Before" and "After" badges, and pinch-to-zoom.
- **FR-006**: The before/after comparison view for a batch image MUST display the image's file name, original size, compressed size, and savings, plus Save and Share actions for that image.
- **FR-007**: When the user cancels an active batch, the system MUST stop starting subsequent items after the in-flight item completes and transition out of the running state into a distinct cancelled summary state.
- **FR-008**: On a cancelled batch, all already-completed items MUST remain inspectable (before/after comparison), saveable, and shareable, and unstarted items MUST be marked as cancelled rather than waiting or failed.
- **FR-009**: Completed images from a cancelled batch MUST be recorded in compression history exactly once, matching the behavior of a fully finished batch.
- **FR-010**: Each completed item in the batch list MUST display its original size and compressed size clearly with proper RTL/LTR formatting.
- **FR-011**: All new user-facing text MUST be localized in both Arabic (RTL, default) and English (LTR) with no hardcoded UI strings.
- **FR-012**: All visual styling MUST follow the application's theme tokens for both Light and Dark modes without hardcoded visual literals.

### Key Entities

- **Batch Item**: Represents one image in the queue with its source data, compression settings, status (waiting, running, done, failed, cancelled), optional compression result, optional failure reason, and export status (not saved, saving, saved, permission denied, failed, cancelled).
- **Batch Summary**: Aggregated view of a finished or cancelled batch containing total count, succeeded count, failed count, cancelled/unstarted count, total original bytes, total compressed bytes, saved bytes, and saved fraction.
- **Batch Export Summary**: Tracks an in-progress or completed "Save all" operation, including count of images attempted, saved, skipped, and failed, plus the latest permission-denied state if encountered.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Users can save all successfully compressed images in a batch in a single tap and see an accurate saved/failed summary.
- **SC-002**: Users can open an interactive before/after comparison for any completed image in a batch in a single tap and compare original vs. compressed quality using a draggable divider and zoom.
- **SC-003**: Users can save or share any individual completed image directly from the batch results or its comparison view.
- **SC-004**: Cancelling a running batch transitions the screen to a cancelled summary state 100% of the time after the in-flight image completes (0 stuck "running" states).
- **SC-005**: 100% of completed images (from both finished and cancelled batches) are recorded in compression history once, with no duplicates.
- **SC-006**: All automated tests, static analysis, formatting checks, and hardcoded-style checks pass cleanly with zero regressions.

## Assumptions

- Batch compression continues to use the existing compression defaults and sequential one-by-one execution behavior (adding a pre-compression settings/preview step before the batch starts is out of scope for this feature).
- The existing image comparison experience from the single-image flow will be reused/promoted so both single-image and batch flows share one consistent comparison component.
- The existing platform export capability (`save` and `share`) is reused for batch exporting; saving works sequentially per image (no ZIP archiving in this feature).
- When a user taps "Save all", images already individually marked as saved are skipped to avoid accidental duplicate gallery entries.
- Opening the before/after comparison happens in a dedicated view/route or modal screen pushed on top of the batch screen so users can inspect full-width imagery and return directly to their batch queue state without losing progress.
