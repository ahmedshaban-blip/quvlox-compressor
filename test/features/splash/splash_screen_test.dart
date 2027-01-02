import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/splash/presentation/screens/splash_screen.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

Widget _harness({
  required Locale locale,
  required ThemeData theme,
  bool disableAnimations = false,
  double textScale = 1.0,
  VoidCallback? onFinished,
}) {
  return MaterialApp(
    locale: locale,
    theme: theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (BuildContext context, Widget? child) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      );
    },
    home: SplashScreen(onFinished: onFinished),
  );
}

void main() {
  testWidgets('renders Arabic RTL light splash and finishes automatically', (
    WidgetTester tester,
  ) async {
    int finished = 0;
    await tester.pumpWidget(
      _harness(
        locale: const Locale('ar'),
        theme: AppTheme.light(),
        onFinished: () => finished++,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Quvlox Compressor'), findsOneWidget);
    expect(find.text('حجم أصغر، ونفس جودة صورك وفيديوهاتك.'), findsOneWidget);
    expect(find.text('يعمل بدون إنترنت'), findsOneWidget);
    expect(finished, 0);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 750));
    await tester.pumpAndSettle();
    expect(finished, 1);
  });

  testWidgets('renders English LTR dark splash with reduced motion', (
    WidgetTester tester,
  ) async {
    int finished = 0;
    await tester.pumpWidget(
      _harness(
        locale: const Locale('en'),
        theme: AppTheme.dark(),
        disableAnimations: true,
        onFinished: () => finished++,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Smaller files. Same sharp quality.'), findsOneWidget);
    expect(find.text('Works offline'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 200));
    expect(finished, 1);
  });

  testWidgets('does not overflow on narrow viewport at 200% text scale', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _harness(
        locale: const Locale('ar'),
        theme: AppTheme.light(),
        textScale: 2.0,
        disableAnimations: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
  });
}
