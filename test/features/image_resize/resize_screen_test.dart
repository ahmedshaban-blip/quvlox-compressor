import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:quvlox_compressor/core/widgets/image_comparison.dart';
import 'package:quvlox_compressor/features/media_pick/domain/entities/picked_media.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_theme_mode.dart';

import '../../support/fake_media_picker.dart';
import '../../support/pump_app.dart';

Uint8List _png({int width = 8, int height = 4}) {
  final img.Image image = img.Image(width: width, height: height);
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      image.setPixelRgb(x, y, x * 20, y * 40, 100);
    }
  }
  return Uint8List.fromList(img.encodePng(image));
}

Future<void> _openResize(
  WidgetTester tester,
  FakeMediaPicker picker, {
  AppLanguage language = AppLanguage.arabic,
  AppThemeMode mode = AppThemeMode.light,
}) async {
  await pumpApp(tester, picker: picker, language: language, mode: mode);
  final String homeCta = language == AppLanguage.english
      ? 'Resize an image'
      : 'تغيير مقاس صورة';
  await tester.ensureVisible(find.text(homeCta));
  await tester.tap(find.text(homeCta));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders Arabic and English in light and dark themes', (
    WidgetTester tester,
  ) async {
    for (final AppLanguage language in AppLanguage.values) {
      for (final AppThemeMode mode in AppThemeMode.values) {
        await _openResize(
          tester,
          FakeMediaPicker(media: pickedMedia(_png())),
          language: language,
          mode: mode,
        );
        expect(find.byType(Scaffold), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('preset selection updates target and completion shows actions', (
    WidgetTester tester,
  ) async {
    await _openResize(
      tester,
      FakeMediaPicker(media: pickedMedia(_png(), name: 'first.png')),
      language: AppLanguage.english,
    );

    await tester.tap(find.text('Instagram'));
    await tester.pumpAndSettle();
    expect(find.text('1080 × 1080'), findsOneWidget);
    expect(
      find.textContaining('The target is larger than the source'),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Resize image'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Resize image'));
    await tester.pumpAndSettle();

    expect(find.byType(ImageComparison), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'another-image cancel keeps the result, selection loads new file',
    (WidgetTester tester) async {
      final FakeMediaPicker picker = FakeMediaPicker(
        imageResults: <Object?>[
          pickedMedia(_png(), name: 'first.png'),
          null,
          pickedMedia(_png(width: 6, height: 4), name: 'second.png'),
        ],
      );
      await _openResize(tester, picker, language: AppLanguage.english);
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Resize image'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Resize image'));
      await tester.pumpAndSettle();

      expect(find.byType(ImageComparison), findsOneWidget);
      await tester.tap(find.text('Another image'));
      await tester.pumpAndSettle();
      expect(find.byType(ImageComparison), findsOneWidget);

      await tester.tap(find.text('Another image'));
      await tester.pumpAndSettle();
      expect(find.text('second.png'), findsOneWidget);
      expect(find.text('Resize image'), findsWidgets);
      expect(picker.imageCalls, 3);
      expect(tester.takeException(), isNull);
    },
  );
}
