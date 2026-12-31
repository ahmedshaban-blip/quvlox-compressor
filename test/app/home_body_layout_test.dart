import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_layout.dart';
import 'package:quvlox_compressor/core/theme/app_spacing.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';

import '../support/pump_app.dart';

/// The reading column must start at the correct edge in both languages.
///
/// A `Column` under loose constraints shrink-wraps to its widest line, and a
/// shrink-wrapped block is placed at the left of the body area even when the
/// app runs right to left. These tests pin the anchoring so that regression
/// cannot come back unnoticed: they check the edge, not just the direction.
void main() {
  const String headlineAr = 'اضغط فيديو أو صورة';
  const String bodyAr =
      'كل حاجة بتحصل على الجهاز. مفيش أي رفع، والتطبيق شغال من غير إنترنت.';
  const String headlineEn = 'Compress a video or an image';
  const String bodyEn =
      'Everything happens on this device. Nothing is uploaded, and the app '
      'works offline.';

  testWidgets('Arabic on a wide window: the column hugs the right edge and '
      'stops growing', (WidgetTester tester) async {
    const double width = 1400;
    await pumpApp(tester, size: const Size(width, 900));

    final double startEdge = width - AppSpacing.lg;
    expect(
      tester.getRect(find.text(headlineAr)).right,
      closeTo(startEdge, 0.5),
    );
    expect(tester.getRect(find.text(bodyAr)).right, closeTo(startEdge, 0.5));
    expect(
      tester.getRect(find.text(bodyAr)).width,
      lessThanOrEqualTo(AppLayout.contentMax),
    );
  });

  testWidgets('English on a wide window: the column hugs the left edge and '
      'stops growing', (WidgetTester tester) async {
    const double width = 1400;
    await pumpApp(
      tester,
      size: const Size(width, 900),
      language: AppLanguage.english,
    );

    expect(
      tester.getRect(find.text(headlineEn)).left,
      closeTo(AppSpacing.lg, 0.5),
    );
    expect(tester.getRect(find.text(bodyEn)).left, closeTo(AppSpacing.lg, 0.5));
    expect(
      Directionality.of(tester.element(find.text(headlineEn))),
      TextDirection.ltr,
    );
  });

  testWidgets('a phone fills the width between the margins, both languages', (
    WidgetTester tester,
  ) async {
    const double width = 360;
    await pumpApp(tester, size: const Size(width, 720));
    expect(
      tester.getRect(find.text(headlineAr)).right,
      closeTo(width - AppSpacing.lg, 0.5),
    );

    await pumpApp(
      tester,
      size: const Size(width, 720),
      language: AppLanguage.english,
    );
    expect(
      tester.getRect(find.text(headlineEn)).left,
      closeTo(AppSpacing.lg, 0.5),
    );
  });
}
