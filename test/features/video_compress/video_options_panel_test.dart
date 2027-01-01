import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_compression_settings.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_options.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/widgets/video_options_panel.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

/// Matches a chip label after dropping the invisible marks that keep numbers
/// reading left to right inside Arabic.
Finder chip(String label) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is Text &&
      (widget.data ?? '').replaceAll('\u2066', '').replaceAll('\u2069', '') ==
          label,
);

void main() {
  Future<VideoCompressionSettings> pump(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
  }) async {
    VideoCompressionSettings settings = const VideoCompressionSettings();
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
                child: VideoOptionsPanel(
                  settings: settings,
                  initiallyExpanded: true,
                  onChanged: (VideoCompressionSettings next) =>
                      setState(() => settings = next),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return settings;
  }

  testWidgets('every choice the prompt asks for is on the screen', (
    WidgetTester tester,
  ) async {
    await pump(tester);

    expect(find.text('Resolution'), findsOneWidget);
    expect(find.text('Aspect ratio'), findsOneWidget);
    expect(find.text('Frame rate (fps)'), findsOneWidget);
    expect(find.text('Codec'), findsOneWidget);
    expect(find.text('Audio'), findsOneWidget);
    for (final String label in <String>[
      '720p',
      '1080p',
      '480p',
      '360p',
      '16:9',
      '9:16',
      '1:1',
      '4:5',
      'H.264',
      'H.265',
    ]) {
      expect(chip(label), findsOneWidget, reason: '$label is offered');
    }
  });

  testWidgets('picking a shape offers the choice of cutting or padding', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    expect(find.text('Frame fit'), findsNothing);

    await tester.tap(chip('16:9'));
    await tester.pumpAndSettle();

    expect(find.text('Frame fit'), findsOneWidget);
    expect(find.text('Crop edges'), findsOneWidget);
    expect(find.text('Add black bars'), findsOneWidget);
  });

  testWidgets('a choice reaches the settings', (WidgetTester tester) async {
    VideoCompressionSettings latest = const VideoCompressionSettings();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SingleChildScrollView(
                child: VideoOptionsPanel(
                  settings: latest,
                  initiallyExpanded: true,
                  onChanged: (VideoCompressionSettings next) =>
                      setState(() => latest = next),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(chip('720p'));
    await tester.pumpAndSettle();
    expect(latest.options.resolution, VideoResolution.p720);
  });

  testWidgets('and it reads right to left in Arabic', (
    WidgetTester tester,
  ) async {
    await pump(tester, language: AppLanguage.arabic);
    expect(find.text('الدقة'), findsOneWidget);
    expect(find.text('الترميز (Codec)'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('الدقة'))),
      TextDirection.rtl,
    );
  });
}
