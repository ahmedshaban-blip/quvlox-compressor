import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';

import '../../support/fake_media_picker.dart';
import '../../support/fake_video_engines.dart';
import '../../support/pump_app.dart';

/// The video path as a person walks it: the button on home, the picker, the
/// screen, a preset, and a result.
void main() {
  testWidgets('Arabic: choose a video, compress it, see the saving', (
    WidgetTester tester,
  ) async {
    final FakeVideoEngine engine = FakeVideoEngine();
    await pumpApp(
      tester,
      picker: FakeMediaPicker(
        media: pickedMedia(Uint8List(64), name: 'clip.mp4'),
      ),
      videoEngine: engine,
    );

    await tester.tap(find.text('اختر فيديو'));
    await tester.pumpAndSettle();

    expect(find.text('ضغط الفيديو'), findsOneWidget);
    expect(find.textContaining('حوالي'), findsOneWidget);

    await tester.ensureVisible(find.text('اضغط الفيديو'));

    await tester.pumpAndSettle();

    await tester.tap(find.text('اضغط الفيديو'));
    await tester.pumpAndSettle();
    expect(find.textContaining('جاري الضغط'), findsOneWidget);

    engine.finish();
    await tester.pumpAndSettle();
    expect(find.textContaining('تم توفير'), findsOneWidget);
    expect(find.text('احفظ'), findsOneWidget);
    expect(find.text('شارك'), findsOneWidget);
  });

  testWidgets('English: the same path, left to right', (
    WidgetTester tester,
  ) async {
    final FakeVideoEngine engine = FakeVideoEngine();
    await pumpApp(
      tester,
      language: AppLanguage.english,
      picker: FakeMediaPicker(
        media: pickedMedia(Uint8List(64), name: 'clip.mp4'),
      ),
      videoEngine: engine,
    );

    await tester.tap(find.text('Choose a video'));
    await tester.pumpAndSettle();
    expect(find.text('Compress video'), findsOneWidget);

    await tester.ensureVisible(find.text('Compress it'));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Compress it'));
    await tester.pumpAndSettle();
    engine.finish();
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved'), findsOneWidget);
  });

  testWidgets('cancelling the video picker stays on home', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, picker: FakeMediaPicker());

    await tester.tap(find.text('اختر فيديو'));
    await tester.pumpAndSettle();

    expect(find.text('ضغط الفيديو'), findsNothing);
    expect(find.text('اختر فيديو'), findsOneWidget);
  });
}
