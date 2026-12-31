import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/app/app.dart';
import 'package:quvlox_compressor/core/theme/app_colors.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/theme_cubit.dart';

void main() {
  testWidgets('opens in Arabic, right to left, with the Quvlox light theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(QuvloxCompressorApp(themeCubit: ThemeCubit()));
    await tester.pumpAndSettle();

    expect(find.text('اضغط فيديو أو صورة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('اضغط فيديو أو صورة'))),
      TextDirection.rtl,
    );

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.themeMode, ThemeMode.light);
    expect(app.theme!.extension<AppColors>(), AppColors.light);
    expect(app.darkTheme!.extension<AppColors>(), AppColors.dark);
  });

  testWidgets('the theme button switches to dark and back', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(QuvloxCompressorApp(themeCubit: ThemeCubit()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });
}
