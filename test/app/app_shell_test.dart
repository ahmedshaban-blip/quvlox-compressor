import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_colors.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('opens in Arabic, right to left, with the Quvlox light theme', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('اضغط فيديو أو صورة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('اضغط فيديو أو صورة'))),
      TextDirection.rtl,
    );

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.themeMode, ThemeMode.light);
    expect(app.locale, const Locale('ar'));
    expect(app.theme!.extension<AppColors>(), AppColors.light);
    expect(app.darkTheme!.extension<AppColors>(), AppColors.dark);
  });

  testWidgets('the theme button switches to dark and back', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });
}
