# Quickstart Validation: Batch Image Export, Cancellation & Before/After Comparison

## Prerequisites
- Flutter SDK installed and available in PATH.
- Project dependencies resolved (`flutter pub get`).

## Validation Commands

```powershell
# 1. Regenerate localizations after ARB edits
flutter gen-l10n

# 2. Format modified files
dart format lib test

# 3. Static analysis
flutter analyze

# 4. Raw color check
Select-String -Path (Get-ChildItem -Path lib/features,lib/core/widgets,lib/app -Recurse -Filter *.dart).FullName -Pattern 'Color\(0x|Colors\.[a-zA-Z]'

# 5. Automated tests
flutter test test/features/batch test/features/image_compress/image_comparison_test.dart
flutter test
```

## Manual Verification Scenarios
1. **Save All**: Select 3 images → wait for completion → tap **Save all** → verify progress and saved count summary.
2. **Per-Item Save & Share**: Tap Save or Share on one completed image → verify individual status updates cleanly.
3. **Before/After Comparison**: Tap a completed image row → verify draggable divider, Before/After badges, pinch-to-zoom, size info, and Save/Share actions.
4. **Cancel Flow**: Start a batch of 4+ images → tap Cancel mid-run → verify button disables/acknowledges, current item finishes, unstarted items show Cancelled, and completed items remain inspectable and saveable.
5. **RTL/LTR & Dark/Light**: Verify both Arabic (RTL) and English (LTR) layouts in Light and Dark themes.
