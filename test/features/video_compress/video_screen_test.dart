import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_source.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/logic/video_compress_cubit.dart';
import 'package:quvlox_compressor/features/result/presentation/logic/result_export_cubit.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/screens/video_compress_screen.dart';

import '../../support/fake_result_exporter.dart';
import '../../support/fake_video_engines.dart';

/// The video screen on its own, with a fake probe and a fake engine: this is
/// the part of P2 that does not depend on which native engine a platform gets.
void main() {
  const VideoSource source = VideoSource(
    fileName: 'holiday.mp4',
    path: '/tmp/holiday.mp4',
  );
  const VideoInfo info = VideoInfo(
    duration: Duration(seconds: 95),
    width: 1920,
    height: 1080,
    codec: 'h264',
    bitrate: 8000000,
  );

  Future<FakeVideoEngine> pumpScreen(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.arabic,
  }) async {
    final FakeVideoEngine engine = FakeVideoEngine();
    final VideoCompressCubit cubit = VideoCompressCubit(
      probe: FakeVideoProbe(info: info),
      engine: engine,
    );
    await cubit.choose(source);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: Locale(language.code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<VideoCompressCubit>.value(value: cubit),
            BlocProvider<ResultExportCubit>(
              create: (_) => ResultExportCubit(FakeResultExporter()),
            ),
          ],
          child: const VideoCompressScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return engine;
  }

  testWidgets('Arabic: the video reads, the presets show what they weigh, and '
      'it runs to a result', (WidgetTester tester) async {
    final FakeVideoEngine engine = await pumpScreen(tester);

    expect(find.text('ضغط الفيديو'), findsOneWidget);
    expect(find.textContaining('1:35'), findsOneWidget);
    expect(find.textContaining('1920×1080'), findsOneWidget);
    expect(find.text('الحجم المتوقع'), findsOneWidget);

    await tester.tap(find.text('صغير'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اضغط الفيديو'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الفيديو'));
    await tester.pumpAndSettle();

    expect(find.textContaining('جاري ضغط'), findsOneWidget);
    engine.finish();
    await tester.pumpAndSettle();

    expect(find.textContaining('تم توفير'), findsOneWidget);
    expect(find.text('فيديو آخر'), findsOneWidget);
  });

  testWidgets('English: the same screen, left to right', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, language: AppLanguage.english);

    expect(find.text('Compress video'), findsOneWidget);
    expect(find.text('Estimated size'), findsOneWidget);
    expect(find.textContaining('~'), findsOneWidget);
    expect(find.text('Small'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Compress video'))),
      TextDirection.ltr,
    );
  });

  testWidgets('stopping a running compression goes back to the controls', (
    WidgetTester tester,
  ) async {
    final FakeVideoEngine engine = await pumpScreen(tester);

    await tester.ensureVisible(find.text('اضغط الفيديو'));

    await tester.pumpAndSettle();

    await tester.tap(find.text('اضغط الفيديو'));
    await tester.pumpAndSettle();
    expect(find.text('إلغاء'), findsOneWidget);

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(engine.cancelled, isTrue);
    expect(find.text('اضغط الفيديو'), findsOneWidget);
  });
}
