import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/widgets/video_comparison.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

/// The comparison is layout: two sizes, two surfaces, one hint. The surfaces
/// themselves are stubs here, because what is being checked is that the result
/// screen puts the original and the result where a person can compare them.
void main() {
  Future<void> pumpComparison(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.arabic,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: Locale(language.code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: VideoComparison(
            originalSize: 4200000,
            compressedSize: 900000,
            originalSurface: const SizedBox(key: Key('before'), height: 80),
            compressedSurface: const SizedBox(key: Key('after'), height: 80),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Arabic: the original above the result, both sizes, both '
      'surfaces', (WidgetTester tester) async {
    await pumpComparison(tester);

    expect(find.text('قبل  '), findsOneWidget);
    expect(find.text('بعد  '), findsOneWidget);
    expect(find.text('4.2 MB'), findsOneWidget);
    expect(find.text('900 KB'), findsOneWidget);
    expect(find.byKey(const Key('before')), findsOneWidget);
    expect(find.byKey(const Key('after')), findsOneWidget);
    expect(find.textContaining('اضغط على أي فيديو'), findsOneWidget);

    // The original sits above the result.
    final double before = tester.getTopLeft(find.byKey(const Key('before'))).dy;
    final double after = tester.getTopLeft(find.byKey(const Key('after'))).dy;
    expect(before, lessThan(after));
  });

  testWidgets('English: the same, left to right', (WidgetTester tester) async {
    await pumpComparison(tester, language: AppLanguage.english);

    expect(find.text('Before  '), findsOneWidget);
    expect(find.text('After  '), findsOneWidget);
    expect(find.textContaining('Tap either video'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Before  '))),
      TextDirection.ltr,
    );
  });
}
