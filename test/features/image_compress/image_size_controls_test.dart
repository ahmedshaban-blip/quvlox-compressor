import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/format/ltr_isolate.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/presentation/widgets/image_size_controls.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

void main() {
  Future<VideoSettingsHolder> pump(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
  }) async {
    final VideoSettingsHolder holder = VideoSettingsHolder();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: Locale(language.code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SingleChildScrollView(
                child: ImageSizeControls(
                  settings: holder.settings,
                  onChanged: (ImageCompressionSettings next) =>
                      setState(() => holder.settings = next),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return holder;
  }

  testWidgets('the percentages and the usual sizes are offered', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    for (final String label in <String>[
      isolateLtr('75%'),
      isolateLtr('50%'),
      isolateLtr('25%'),
      isolateLtr('2048 px'),
      isolateLtr('1280 px'),
      isolateLtr('720 px'),
      'Custom',
    ]) {
      expect(find.text(label), findsOneWidget, reason: '$label is offered');
    }
  });

  testWidgets('a percentage is kept when it is picked', (
    WidgetTester tester,
  ) async {
    final VideoSettingsHolder holder = await pump(tester);
    await tester.tap(find.text(isolateLtr('50%')));
    await tester.pumpAndSettle();
    expect(holder.settings.percent, 50);
    expect(holder.settings.maxDimension, isNull);
  });

  testWidgets('custom shows the two fields and the shape lock', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    expect(find.text('Width (px)'), findsNothing);

    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();

    expect(find.text('Width (px)'), findsOneWidget);
    expect(find.text('Height (px)'), findsOneWidget);
    expect(find.text('Lock aspect ratio'), findsOneWidget);
  });

  testWidgets('typing a width keeps the aspect by default', (
    WidgetTester tester,
  ) async {
    final VideoSettingsHolder holder = await pump(tester);
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '900');
    await tester.pumpAndSettle();

    expect(holder.settings.customWidth, 900);
    expect(holder.settings.lockAspect, isTrue);
  });

  testWidgets('and it reads right to left in Arabic', (
    WidgetTester tester,
  ) async {
    await pump(tester, language: AppLanguage.arabic);
    expect(find.text('مخصص'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('مخصص'))),
      TextDirection.rtl,
    );
  });
}

/// Holds the settings the widget is editing, so a test can read what a tap did.
class VideoSettingsHolder {
  ImageCompressionSettings settings = const ImageCompressionSettings();
}
