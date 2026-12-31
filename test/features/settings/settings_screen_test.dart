import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_theme_mode.dart';

import '../../support/fake_settings_store.dart';
import '../../support/pump_app.dart';

void main() {
  testWidgets('the language switch turns the whole app into English, left to '
      'right, and writes the choice down', (WidgetTester tester) async {
    final FakeSettingsStore store = await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('العربية'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(store.language, AppLanguage.english);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
      const Locale('en'),
    );
    expect(
      Directionality.of(tester.element(find.text('Settings'))),
      TextDirection.ltr,
    );
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('the language switch goes back to Arabic, right to left', (
    WidgetTester tester,
  ) async {
    final FakeSettingsStore store = await pumpApp(
      tester,
      language: AppLanguage.english,
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(store.language, AppLanguage.arabic);
    expect(
      Directionality.of(tester.element(find.text('الإعدادات'))),
      TextDirection.rtl,
    );
    expect(find.text('الثيم'), findsOneWidget);
  });

  testWidgets('the theme switch in settings writes the choice down', (
    WidgetTester tester,
  ) async {
    final FakeSettingsStore store = await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();

    expect(store.mode, AppThemeMode.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });
}
