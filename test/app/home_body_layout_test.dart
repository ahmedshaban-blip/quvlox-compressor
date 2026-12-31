import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/app/app.dart';
import 'package:quvlox_compressor/core/theme/app_layout.dart';
import 'package:quvlox_compressor/core/theme/app_spacing.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/theme_cubit.dart';

/// The reading column must start at the right edge in Arabic, at every width.
///
/// A `Column` under loose constraints shrink-wraps to its widest line, and a
/// shrink-wrapped block is placed at the left of the body area even when the
/// app runs right to left. These tests pin the anchoring so that regression
/// cannot come back unnoticed: they check the right edge, not just the
/// direction.
void main() {
  const String headline = 'اضغط فيديو أو صورة';
  const String body =
      'كل حاجة بتحصل على الجهاز. مفيش أي رفع، والتطبيق شغال من غير إنترنت.';

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(QuvloxCompressorApp(themeCubit: ThemeCubit()));
    await tester.pumpAndSettle();
  }

  testWidgets('on a wide window the column hugs the right edge and stops '
      'growing', (WidgetTester tester) async {
    const double width = 1400;
    await pumpAt(tester, const Size(width, 900));

    final double startEdge = width - AppSpacing.lg;
    final Rect headlineRect = tester.getRect(find.text(headline));
    final Rect bodyRect = tester.getRect(find.text(body));

    expect(headlineRect.right, closeTo(startEdge, 0.5));
    expect(bodyRect.right, closeTo(startEdge, 0.5));
    expect(bodyRect.width, lessThanOrEqualTo(AppLayout.contentMax));
  });

  testWidgets('on a phone the column fills the width between the margins', (
    WidgetTester tester,
  ) async {
    const double width = 360;
    await pumpAt(tester, const Size(width, 720));

    final double startEdge = width - AppSpacing.lg;
    expect(tester.getRect(find.text(headline)).right, closeTo(startEdge, 0.5));
    expect(tester.getRect(find.text(body)).right, closeTo(startEdge, 0.5));
  });
}
