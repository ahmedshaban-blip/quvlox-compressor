import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/image_compress/presentation/widgets/image_comparison.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

void main() {
  Uint8List picture(int r, int g, int b) {
    final img.Image image = img.Image(width: 40, height: 30)
      ..clear(img.ColorRgb8(r, g, b));
    return Uint8List.fromList(img.encodePng(image));
  }

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: ImageComparison(
              original: picture(200, 40, 40),
              result: picture(40, 40, 200),
              aspectRatio: 4 / 3,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('both pictures are in the frame, one over the other', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('dragging the handle moves the divider and stops at the edges', (
    WidgetTester tester,
  ) async {
    await pump(tester);

    final Finder handle = find.byKey(
      const ValueKey<String>('comparison-handle'),
    );
    final double start = tester.getCenter(handle).dx;
    await tester.drag(handle, const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(handle).dx, greaterThan(start));

    // Dragging far past the right edge stops at the edge rather than leaving
    // the picture.
    await tester.drag(handle, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(handle).dx, lessThanOrEqualTo(300));

    await tester.drag(handle, const Offset(-900, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(handle).dx, greaterThanOrEqualTo(0));
  });

  testWidgets('pinching zooms both pictures together', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    final Finder viewer = find.byType(InteractiveViewer);
    expect(viewer, findsOneWidget);
    // One viewer holds both images, so a pinch cannot zoom one and not the
    // other.
    expect(
      find.descendant(of: viewer, matching: find.byType(Image)),
      findsNWidgets(2),
    );
  });
}
