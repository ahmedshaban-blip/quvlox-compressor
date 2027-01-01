import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';

import '../../support/fake_media_picker.dart';
import '../../support/pump_app.dart';

void main() {
  Uint8List photo() {
    final img.Image picture = img.Image(width: 1600, height: 1200);
    for (int y = 0; y < picture.height; y++) {
      for (int x = 0; x < picture.width; x++) {
        picture.setPixelRgb(x, y, x % 255, y % 255, (x + y) % 255);
      }
    }
    return Uint8List.fromList(img.encodeJpg(picture, quality: 90));
  }

  testWidgets('the screen says what the file is, before anything runs', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      language: AppLanguage.english,
      picker: FakeMediaPicker(media: pickedMedia(photo(), name: 'holiday.jpg')),
    );

    await tester.tap(find.text('Choose an image'));
    await tester.pumpAndSettle();

    expect(find.text('holiday.jpg'), findsOneWidget);
    expect(find.textContaining('1600×1200'), findsOneWidget);
    expect(find.textContaining('4:3'), findsOneWidget);
    expect(find.textContaining('JPG'), findsOneWidget);
  });

  testWidgets('and it estimates the result before running, in Arabic too', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      picker: FakeMediaPicker(media: pickedMedia(photo(), name: 'holiday.jpg')),
    );

    await tester.tap(find.text('اختر صورة'));
    await tester.pumpAndSettle();

    // Either wording is right: "about" when the model has a number, "at most"
    // when the file in hand is already smaller than the model predicts.
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is Text &&
            ((widget.data ?? '').contains('→') ||
                (widget.data ?? '').contains('حوالي') ||
                (widget.data ?? '').contains('على الأكثر')),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('1600×1200'), findsOneWidget);
  });
}
