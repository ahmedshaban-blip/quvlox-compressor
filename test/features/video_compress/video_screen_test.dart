import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';
import 'package:quvlox_compressor/features/media_pick/domain/entities/media_pick_failure.dart';
import 'package:quvlox_compressor/features/media_pick/domain/entities/picked_media.dart';
import 'package:quvlox_compressor/features/media_pick/domain/services/media_picker.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_info.dart';
import 'package:quvlox_compressor/features/video_compress/domain/entities/video_source.dart';
import 'package:quvlox_compressor/features/video_compress/domain/services/video_compressor.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/logic/video_compress_state.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/logic/video_compress_cubit.dart';
import 'package:quvlox_compressor/features/result/presentation/logic/result_export_cubit.dart';
import 'package:quvlox_compressor/features/video_compress/presentation/screens/video_compress_screen.dart';

import '../../support/fake_media_picker.dart';
import '../../support/fake_result_exporter.dart';
import '../../support/fake_video_engines.dart';

class _VideoScreenSetup {
  const _VideoScreenSetup({
    required this.engine,
    required this.probe,
    required this.cubit,
  });

  final FakeVideoEngine engine;
  final FakeVideoProbe probe;
  final VideoCompressCubit cubit;
}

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

  Future<_VideoScreenSetup> pumpScreenWithPicker(
    WidgetTester tester,
    FakeMediaPicker picker, {
    List<Object?>? probeResponses,
  }) async {
    final FakeVideoEngine engine = FakeVideoEngine();
    final FakeVideoProbe probe = FakeVideoProbe(
      info: info,
      responses: probeResponses,
    );
    final VideoCompressCubit cubit = VideoCompressCubit(
      probe: probe,
      engine: engine,
    );
    await cubit.choose(source);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RepositoryProvider<MediaPicker>.value(
          value: picker,
          child: MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<VideoCompressCubit>.value(value: cubit),
              BlocProvider<ResultExportCubit>(
                create: (_) => ResultExportCubit(FakeResultExporter()),
              ),
            ],
            child: const VideoCompressScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return _VideoScreenSetup(engine: engine, probe: probe, cubit: cubit);
  }

  Future<void> finishVideo(
    WidgetTester tester,
    FakeVideoEngine engine,
  ) async {
    await tester.ensureVisible(find.text('اضغط الفيديو'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط الفيديو'));
    await tester.pumpAndSettle();
    engine.finish();
    await tester.pumpAndSettle();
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

  testWidgets('another video opens the picker and re-probes the selection', (
    WidgetTester tester,
  ) async {
    final _VideoScreenSetup setup = await pumpScreenWithPicker(tester, picker);

    await finishVideo(tester, setup.engine);
    await tester.tap(find.text('فيديو آخر'));
    await tester.pumpAndSettle();

    expect(picker.videoCalls, 1);
    expect(setup.probe.calls, 2);
    final VideoCompressState state = setup.cubit.state;
    if (state case VideoReady(:final VideoSource source)) {
      expect(source.fileName, 'another.mp4');
      expect(source.path, '/tmp/another.mp4');
    } else {
      fail('Expected the selected video to be ready');
    }
  });

  testWidgets('cancelling another video keeps the result screen unchanged', (
    WidgetTester tester,
  ) async {
    final _VideoScreenSetup setup = await pumpScreenWithPicker(tester, picker);

    await finishVideo(tester, setup.engine);
    final VideoCompressState done = setup.cubit.state;
    await tester.tap(find.text('فيديو آخر'));
    await tester.pumpAndSettle();

    expect(picker.videoCalls, 1);
    expect(identical(setup.cubit.state, done), isTrue);
    expect(find.textContaining('تم توفير'), findsOneWidget);
    expect(find.text('فيديو آخر'), findsOneWidget);
  });

  testWidgets('video failure action opens picker and resumes after selection', (
    WidgetTester tester,
  ) async {
    final FakeMediaPicker picker = FakeMediaPicker(
      videoResults: <Object?>[
        PickedMedia(
          fileName: 'retry.mp4',
          bytes: Uint8List(0),
          path: '/tmp/retry.mp4',
        ),
      ],
    );
    final _VideoScreenSetup setup = await pumpScreenWithPicker(
      tester,
      picker,
      probeResponses: <Object?>[
        const VideoFailure(VideoFailureCode.failed),
        info,
      ],
    );
    expect(setup.cubit.state, isA<VideoFailed>());

    await tester.tap(find.text('فيديو آخر'));
    await tester.pumpAndSettle();

    expect(picker.videoCalls, 1);
    expect(setup.probe.calls, 2);
    final VideoCompressState state = setup.cubit.state;
    if (state case VideoReady(:final VideoSource source)) {
      expect(source.fileName, 'retry.mp4');
    } else {
      fail('Expected the selected video to be ready');
    }
  });

  testWidgets('another-video picker failure keeps the result visible', (
    WidgetTester tester,
  ) async {
    final _VideoScreenSetup setup = await pumpScreenWithPicker(tester, picker);

    await finishVideo(tester, setup.engine);
    await tester.tap(find.text('فيديو آخر'));
    await tester.pumpAndSettle();

    expect(find.textContaining('تم توفير'), findsOneWidget);
    expect(find.text('مقدرناش نقرا الملف ده.'), findsOneWidget);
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