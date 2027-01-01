import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/result/domain/services/result_exporter.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';

import '../../support/fake_media_picker.dart';
import '../../support/fake_result_exporter.dart';
import '../../support/pump_app.dart';

/// The whole first path through the app, driven the way a person drives it:
/// pick a file, keep the settings, press compress, read the saving.
void main() {
  Uint8List photoPng({int width = 800, int height = 600}) {
    final img.Image picture = img.Image(width: width, height: height);
    int seed = 99;
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        final int noise = (seed >> 16) % 50;
        picture.setPixelRgb(
          x,
          y,
          (x * 255 ~/ width + noise) % 256,
          (y * 255 ~/ height + noise) % 256,
          120,
        );
      }
    }
    return Uint8List.fromList(img.encodePng(picture));
  }

  testWidgets('Arabic: pick, compress, and the saving appears', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      picker: FakeMediaPicker(
        media: pickedMedia(photoPng(), name: 'holiday.png'),
      ),
    );

    await tester.tap(find.text('اختر صورة من جهازك'));
    await tester.pumpAndSettle();

    expect(find.text('ضغط الصورة'), findsOneWidget);
    expect(find.textContaining('الجودة'), findsOneWidget);

    await tester.ensureVisible(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();

    expect(find.textContaining('تم توفير'), findsOneWidget);
    expect(find.text('800 × 600'), findsOneWidget);

    // Numeric runs stay left to right inside an Arabic layout.
    final Text dimensions = tester.widget<Text>(find.text('800 × 600'));
    expect(dimensions.textDirection, TextDirection.ltr);
  });

  testWidgets('English: the same path, left to right', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      language: AppLanguage.english,
      picker: FakeMediaPicker(media: pickedMedia(photoPng())),
    );

    await tester.tap(find.text('Choose a file from this device'));
    await tester.pumpAndSettle();
    expect(find.text('Compress image'), findsOneWidget);

    await tester.ensureVisible(find.text('Compress it'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compress it'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved'), findsOneWidget);
  });

  testWidgets('saving the result says it was saved, with the right name', (
    WidgetTester tester,
  ) async {
    final FakeResultExporter exporter = FakeResultExporter();
    await pumpApp(
      tester,
      picker: FakeMediaPicker(
        media: pickedMedia(photoPng(), name: 'holiday.png'),
      ),
      exporter: exporter,
    );

    await tester.tap(find.text('اختر صورة من جهازك'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احفظ'));
    await tester.pumpAndSettle();

    expect(find.text('تم الحفظ.'), findsOneWidget);
    expect(exporter.lastFileName, 'holiday-compressed.jpg');
    expect(exporter.lastMimeType, 'image/jpeg');
  });

  testWidgets('a refused gallery permission says so and points at Share', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      picker: FakeMediaPicker(media: pickedMedia(photoPng())),
      exporter: FakeResultExporter(saveOutcome: SaveOutcome.permissionDenied),
    );

    await tester.tap(find.text('اختر صورة من جهازك'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احفظ'));
    await tester.pumpAndSettle();

    expect(find.textContaining('جرّب «شارك»'), findsOneWidget);
    expect(find.text('شارك'), findsOneWidget);
  });

  testWidgets('cancelling the picker leaves the home screen as it was', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, picker: FakeMediaPicker());

    await tester.tap(find.text('اختر صورة من جهازك'));
    await tester.pumpAndSettle();

    expect(find.text('ضغط الصورة'), findsNothing);
    expect(find.text('اختر صورة من جهازك'), findsOneWidget);
  });
}
