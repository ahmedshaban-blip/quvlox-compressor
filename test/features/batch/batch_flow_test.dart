import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';

import '../../support/fake_media_picker.dart';
import '../../support/pump_app.dart';

/// The batch path as a person walks it: the button on home, several files, the
/// queue running, and a summary at the end.
void main() {
  Uint8List photoPng() {
    final img.Image picture = img.Image(width: 320, height: 240);
    int seed = 7;
    for (int y = 0; y < 240; y++) {
      for (int x = 0; x < 320; x++) {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        final int noise = (seed >> 16) % 60;
        picture.setPixelRgb(x, y, (x + noise) % 256, (y + noise) % 256, 90);
      }
    }
    return Uint8List.fromList(img.encodePng(picture));
  }

  testWidgets('Arabic: several files go through the queue and are summarised', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      picker: FakeMediaPicker(
        media: pickedMedia(photoPng(), name: 'batch.png'),
      ),
    );

    await tester.tap(find.text('اختر مجموعة صور'));
    await tester.pumpAndSettle();

    expect(find.text('ضغط دفعة'), findsOneWidget);
    expect(find.text('batch.png'), findsNWidgets(2));
    expect(find.textContaining('تم توفير'), findsOneWidget);
    expect(find.textContaining('2 تم · 0 فشل'), findsOneWidget);
  });

  testWidgets('English: the same queue, left to right', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      language: AppLanguage.english,
      picker: FakeMediaPicker(media: pickedMedia(photoPng(), name: 'b.png')),
    );

    await tester.tap(find.text('Choose several images'));
    await tester.pumpAndSettle();

    expect(find.text('Compress a batch'), findsOneWidget);
    expect(find.textContaining('2 done · 0 failed'), findsOneWidget);
  });
}
