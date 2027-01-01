import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_source.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/widgets/video_info_line.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: Locale(language.code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: VideoInfoLine(
            source: VideoSource(
              fileName: 'holiday.mp4',
              bytes: Uint8List(2048),
            ),
            info: const VideoInfo(
              duration: Duration(seconds: 75),
              width: 1920,
              height: 1080,
              codec: 'avc1',
              bitrate: 8000000,
              frameRate: 30,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the name and all the numbers a person needs are shown', (
    WidgetTester tester,
  ) async {
    await pump(tester);

    expect(find.text('holiday.mp4'), findsOneWidget);
    final String numbers = tester
        .widget<Text>(find.textContaining('1920'))
        .data!;
    expect(numbers, contains('1:15'));
    expect(numbers, contains('1920×1080'));
    expect(numbers, contains('16:9'));
    expect(numbers, contains('30fps'));
    expect(numbers, contains('8000 kbps'));
    expect(numbers, contains('avc1'));
    expect(numbers, contains('2.0 KB'));
  });

  testWidgets('the numbers stay left to right inside Arabic', (
    WidgetTester tester,
  ) async {
    await pump(tester, language: AppLanguage.arabic);
    final Text numbers = tester.widget<Text>(find.textContaining('1920'));
    expect(numbers.textDirection, TextDirection.ltr);
    expect(
      Directionality.of(tester.element(find.text('holiday.mp4'))),
      TextDirection.rtl,
    );
  });
}
