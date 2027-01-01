import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_layout.dart';
import 'package:quvlox_compressor/core/theme/app_spacing.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';

import '../support/pump_app.dart';

/// Verifies HomeBody column width, centering on wide windows, and edge margins
/// on phones in both Arabic (RTL) and English (LTR).
void main() {
  const String headlineAr = 'اضغط فيديو أو صورة';
  const String bodyAr = 'حجم أصغر مع الحفاظ على جودة صورك وفيديوهاتك.';
  const String headlineEn = 'Compress video or image';
  const String bodyEn =
      'Smaller files while keeping sharp detail in your photos and videos.';

  testWidgets('Arabic on a wide window: capped width and RTL alignment', (
    WidgetTester tester,
  ) async {
    const double width = 1400;
    await pumpApp(tester, size: const Size(width, 900));

    final Rect headlineRect = tester.getRect(find.text(headlineAr));
    final Rect bodyRect = tester.getRect(find.text(bodyAr));
    expect(headlineRect.right, closeTo(bodyRect.right, 0.5));
    expect(bodyRect.width, lessThanOrEqualTo(AppLayout.contentMax));
    expect(
      Directionality.of(tester.element(find.text(headlineAr))),
      TextDirection.rtl,
    );
  });

  testWidgets('English on a wide window: capped width and LTR alignment', (
    WidgetTester tester,
  ) async {
    const double width = 1400;
    await pumpApp(
      tester,
      size: const Size(width, 900),
      language: AppLanguage.english,
    );

    final Rect headlineRect = tester.getRect(find.text(headlineEn));
    final Rect bodyRect = tester.getRect(find.text(bodyEn));
    expect(headlineRect.left, closeTo(bodyRect.left, 0.5));
    expect(bodyRect.width, lessThanOrEqualTo(AppLayout.contentMax));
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
