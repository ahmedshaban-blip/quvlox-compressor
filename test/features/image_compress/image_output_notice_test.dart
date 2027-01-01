import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_format.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/source_image_info.dart';
import 'package:quvlox_compressor/features/image_compress/presentation/widgets/image_output_notice.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required bool hasAlpha,
    ImageCompressionSettings settings = const ImageCompressionSettings(),
    ValueChanged<ImageCompressionSettings>? onChanged,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ImageOutputNotice(
            info: SourceImageInfo(
              width: 100,
              height: 100,
              formatName: 'PNG',
              hasAlpha: hasAlpha,
            ),
            settings: settings,
            onChanged: onChanged ?? (ImageCompressionSettings _) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a transparent picture going to JPEG is warned about', (
    WidgetTester tester,
  ) async {
    await pump(tester, hasAlpha: true);
    expect(
      find.textContaining('JPEG cannot keep transparency'),
      findsOneWidget,
    );
  });

  testWidgets('a picture with no transparency is not', (
    WidgetTester tester,
  ) async {
    await pump(tester, hasAlpha: false);
    expect(find.textContaining('JPEG cannot keep transparency'), findsNothing);
  });

  testWidgets('and PNG says nothing, because it keeps the alpha', (
    WidgetTester tester,
  ) async {
    await pump(
      tester,
      hasAlpha: true,
      settings: const ImageCompressionSettings(format: ImageFormat.png),
    );
    expect(find.textContaining('JPEG cannot keep transparency'), findsNothing);
  });

  testWidgets('the details switch starts off and reports a change', (
    WidgetTester tester,
  ) async {
    ImageCompressionSettings? latest;
    await pump(
      tester,
      hasAlpha: false,
      onChanged: (ImageCompressionSettings next) => latest = next,
    );
    expect(find.text('Keep the photo details'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(latest?.keepMetadata, isTrue);
  });
}
