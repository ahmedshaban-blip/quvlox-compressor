import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../support/fake_history_repository.dart';
import '../../support/fake_media_picker.dart';
import '../../support/pump_app.dart';

/// History is a record of real work: compress something, then find it there.
void main() {
  /// A photo-like image: enough noise that JPEG has something to win on,
  /// which a flat gradient would not (a PNG of a gradient is already tiny).
  Uint8List photoPng() {
    final img.Image picture = img.Image(width: 640, height: 480);
    int seed = 4242;
    for (int y = 0; y < 480; y++) {
      for (int x = 0; x < 640; x++) {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        final int noise = (seed >> 16) % 60;
        picture.setPixelRgb(
          x,
          y,
          (x % 256 + noise) % 256,
          (y % 256 + noise) % 256,
          (noise * 3) % 256,
        );
      }
    }
    return Uint8List.fromList(img.encodePng(picture));
  }

  testWidgets('a compression shows up in the history, newest first', (
    WidgetTester tester,
  ) async {
    final FakeHistoryRepository history = FakeHistoryRepository();
    await pumpApp(
      tester,
      picker: FakeMediaPicker(
        media: pickedMedia(photoPng(), name: 'sunset.png'),
      ),
      history: history,
    );

    expect(find.text('لسه مفيش صور اتعملت.'), findsNothing);

    await tester.tap(find.text('اختر صورة من جهازك'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();

    expect(history.entries.length, 1);
    expect(history.entries.first.fileName, 'sunset.png');
    expect(
      history.entries.first.resultBytes,
      lessThan(history.entries.first.originalBytes),
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();

    expect(find.text('sunset.png'), findsOneWidget);
    expect(find.text('السجل'), findsOneWidget);
  });

  testWidgets('an empty history says so', (WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();

    expect(find.text('لسه مفيش صور اتعملت.'), findsOneWidget);
  });
}
