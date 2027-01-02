import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/image_compress/domain/entities/compressed_image.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_failure.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/image_compressor.dart';
import 'package:quvlox_compressor/features/media_pick/domain/entities/media_pick_failure.dart';
import 'package:quvlox_compressor/features/media_pick/domain/entities/picked_media.dart';
import 'package:quvlox_compressor/features/result/domain/services/result_exporter.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';

import '../../support/fake_media_picker.dart';
import '../../support/fake_result_exporter.dart';
import '../../support/pump_app.dart';

/// The whole first path through the app, driven the way a person drives it:
/// pick a file, keep the settings, press compress, read the saving.
class _FailingImageCompressor implements ImageCompressor {
  const _FailingImageCompressor();

  @override
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  }) async {
    throw const CompressionFailure(CompressionFailureCode.undecodable);
  }
}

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

    await tester.tap(find.text('اختر صورة'));
    await tester.pumpAndSettle();

    expect(find.text('ضغط الصورة'), findsOneWidget);
    expect(find.textContaining('جودة الضغط'), findsOneWidget);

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

    await tester.tap(find.text('Choose an image'));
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

    await tester.tap(find.text('اختر صورة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احفظ'));
    await tester.pumpAndSettle();

    expect(find.text('تم الحفظ في المعرض'), findsOneWidget);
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

    await tester.tap(find.text('اختر صورة'));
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

    await tester.tap(find.text('اختر صورة'));
    await tester.pumpAndSettle();

    expect(find.text('ضغط الصورة'), findsNothing);
    expect(find.text('اختر صورة'), findsOneWidget);
  });

  testWidgets('another image opens the picker and loads its selection', (
    WidgetTester tester,
  ) async {
    final FakeMediaPicker picker = FakeMediaPicker(
      imageResults: <Object?>[
        pickedMedia(photoPng(), name: 'first.png'),
        pickedMedia(photoPng(width: 320, height: 240), name: 'another.png'),
      ],
    );
    await pumpApp(tester, picker: picker);

    await tester.tap(find.text('اختر صورة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    expect(find.text('صورة أخرى'), findsOneWidget);

    await tester.tap(find.text('صورة أخرى'));
    await tester.pumpAndSettle();

    expect(picker.imageCalls, 2);
    expect(find.text('another.png'), findsOneWidget);
    expect(find.text('اضغط الصورة'), findsOneWidget);
  });

  testWidgets('cancelling another image keeps the result screen visible', (
    WidgetTester tester,
  ) async {
    final FakeMediaPicker picker = FakeMediaPicker(
      imageResults: <Object?>[pickedMedia(photoPng()), null],
    );
    await pumpApp(tester, picker: picker);

    await tester.tap(find.text('اختر صورة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('تم توفير'), findsOneWidget);

    await tester.tap(find.text('صورة أخرى'));
    await tester.pumpAndSettle();

    expect(picker.imageCalls, 2);
    expect(find.textContaining('تم توفير'), findsOneWidget);
    expect(find.text('صورة أخرى'), findsOneWidget);
  });

  testWidgets('another image from the failure screen loads the selection', (
    WidgetTester tester,
  ) async {
    final FakeMediaPicker picker = FakeMediaPicker(
      imageResults: <Object?>[
        pickedMedia(photoPng(), name: 'bad-first.png'),
        pickedMedia(photoPng(width: 320, height: 240), name: 'retry.png'),
      ],
    );
    await pumpApp(
      tester,
      picker: picker,
      compressor: const _FailingImageCompressor(),
    );

    await tester.tap(find.text('اختر صورة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الصورة'));
    await tester.pumpAndSettle();
    expect(find.text('صورة أخرى'), findsOneWidget);

    await tester.tap(find.text('صورة أخرى'));
    await tester.pumpAndSettle();

    expect(picker.imageCalls, 2);
    expect(find.text('retry.png'), findsOneWidget);
    expect(find.text('اضغط الصورة'), findsOneWidget);
  });

  testWidgets(
    'another image picker failure shows a localized message and keeps the result',
    (WidgetTester tester) async {
      final FakeMediaPicker picker = FakeMediaPicker(
        imageResults: <Object?>[
          pickedMedia(photoPng()),
          const MediaPickFailure(MediaPickFailureCode.unreadable),
        ],
      );
      await pumpApp(tester, picker: picker);

      await tester.tap(find.text('اختر صورة'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('اضغط الصورة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('اضغط الصورة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('صورة أخرى'));
      await tester.pumpAndSettle();

      expect(find.textContaining('تم توفير'), findsOneWidget);
      expect(find.text('مقدرناش نقرا الملف ده.'), findsOneWidget);
    },
  );
}
