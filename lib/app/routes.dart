import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/preferences/default_compression_preferences.dart';
import '../features/batch/presentation/logic/batch_cubit.dart';
import '../features/batch/presentation/logic/batch_export_cubit.dart';
import '../features/batch/presentation/screens/batch_screen.dart';
import '../features/image_compress/domain/entities/compression_source.dart';
import '../features/image_compress/domain/entities/image_compression_settings.dart';
import '../features/image_compress/domain/entities/image_format.dart';
import '../features/image_compress/domain/services/image_compressor.dart';
import '../features/image_compress/presentation/logic/image_compress_cubit.dart';
import '../features/image_compress/presentation/screens/compress_screen.dart';
import '../features/batch/domain/entities/batch_item.dart';
import '../features/batch/presentation/logic/batch_state.dart';
import '../features/history/domain/entities/history_entry.dart';
import '../features/history/presentation/logic/history_cubit.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/media_pick/domain/entities/picked_media.dart';
import '../features/result/domain/services/result_exporter.dart';
import '../features/result/presentation/logic/result_export_cubit.dart';
import '../features/settings/presentation/screens/privacy_policy_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/splash/presentation/screens/splash_screen.dart';
import '../features/video_compress/domain/entities/video_compression_settings.dart';
import '../features/video_compress/domain/entities/video_options.dart';
import '../features/video_compress/domain/entities/video_preset.dart';
import '../features/video_compress/domain/entities/video_source.dart';
import '../features/video_compress/domain/services/video_compressor.dart';
import '../features/video_compress/domain/services/video_probe.dart';
import '../features/video_compress/presentation/logic/video_compress_cubit.dart';
import '../features/video_compress/presentation/screens/video_compress_screen.dart';
import 'di/injector.dart';
import 'shell/app_shell_screen.dart';
import 'shell/home_push_route.dart';

/// Every route the app has, in one table.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/';
  static const String settings = '/settings';
  static const String privacyPolicy = '/settings/privacy-policy';
  static const String compress = '/compress';
  static const String history = '/history';
  static const String video = '/video';
  static const String batch = '/batch';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.compress:
        final CompressionSource source =
            settings.arguments! as CompressionSource;
        final CompressionDefaults defaults = _readDefaults();
        return buildHomePushRoute(
          builder: (BuildContext context) => MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<ImageCompressCubit>(
                create: (BuildContext context) =>
                    ImageCompressCubit(
                      RepositoryProvider.of<ImageCompressor>(context),
                    )..choose(
                      source,
                      initialSettings: _toImageSettings(defaults.image),
                    ),
              ),
              BlocProvider<ResultExportCubit>(
                create: (BuildContext context) => ResultExportCubit(
                  RepositoryProvider.of<ResultExporter>(context),
                ),
              ),
            ],
            child: const CompressScreen(),
          ),
          settings: settings,
        );
      case AppRoutes.batch:
        final List<PickedMedia> media =
            settings.arguments! as List<PickedMedia>;
        final CompressionDefaults defaults = _readDefaults();
        return buildHomePushRoute(
          builder: (BuildContext context) => MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<BatchCubit>(
                create: (BuildContext context) {
                  final BatchCubit cubit = BatchCubit(
                    RepositoryProvider.of<ImageCompressor>(context),
                  );
                  cubit.start(
                    sources: <CompressionSource>[
                      for (final PickedMedia file in media)
                        CompressionSource(
                          bytes: file.bytes,
                          fileName: file.fileName,
                        ),
                    ],
                    settings: defaults.batch.applyDefaultImageSettings
                        ? _toImageSettings(defaults.image)
                        : const ImageCompressionSettings(),
                    continueOnError: defaults.batch.continueOnError,
                  );
                  return cubit;
                },
              ),
              BlocProvider<BatchExportCubit>(
                create: (BuildContext context) => BatchExportCubit(
                  RepositoryProvider.of<ResultExporter>(context),
                ),
              ),
            ],
            child: BlocListener<BatchCubit, BatchState>(
              listenWhen: (BatchState previous, BatchState next) =>
                  previous is BatchRunning &&
                  (next is BatchFinished || next is BatchCancelled),
              listener: (BuildContext context, BatchState state) {
                final List<BatchItem> items = switch (state) {
                  BatchFinished(:final List<BatchItem> items) => items,
                  BatchCancelled(:final List<BatchItem> items) => items,
                  _ => const <BatchItem>[],
                };
                // Each file that worked is a compression the user made, so it
                // belongs in the history like a single one does.
                final HistoryCubit history = context.read<HistoryCubit>();
                for (final BatchItem item in items) {
                  if (item.status != BatchItemStatus.done) continue;
                  history.record(
                    HistoryEntry(
                      fileName: item.source.fileName,
                      originalBytes: item.source.byteSize,
                      resultBytes: item.result!.byteSize,
                      width: item.result!.width,
                      height: item.result!.height,
                      createdAt: DateTime.now(),
                    ),
                  );
                }
              },
              child: const BatchScreen(),
            ),
          ),
          settings: settings,
        );
      case AppRoutes.video:
        final VideoSource videoSource = settings.arguments! as VideoSource;
        final CompressionDefaults defaults = _readDefaults();
        return buildHomePushRoute(
          builder: (BuildContext context) => MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<VideoCompressCubit>(
                create: (BuildContext context) {
                  final VideoCompressCubit cubit = VideoCompressCubit(
                    probe: RepositoryProvider.of<VideoProbe>(context),
                    engine: RepositoryProvider.of<VideoCompressor>(context),
                  );
                  cubit.choose(
                    videoSource,
                    initialSettings: _toVideoSettings(defaults.video),
                  );
                  return cubit;
                },
              ),
              BlocProvider<ResultExportCubit>(
                create: (BuildContext context) => ResultExportCubit(
                  RepositoryProvider.of<ResultExporter>(context),
                ),
              ),
            ],
            child: const VideoCompressScreen(),
          ),
          settings: settings,
        );
      case AppRoutes.history:
        return MaterialPageRoute<void>(
          builder: (_) => const HistoryScreen(),
          settings: settings,
        );
      case AppRoutes.settings:
        return MaterialPageRoute<void>(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );
      case AppRoutes.privacyPolicy:
        return MaterialPageRoute<void>(
          builder: (_) => const PrivacyPolicyScreen(),
          settings: settings,
        );
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case home:
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const AppShellScreen(),
          settings: settings,
        );
    }
  }

  static CompressionDefaults _readDefaults() {
    if (!getIt.isRegistered<CompressionDefaultsProvider>()) {
      return const CompressionDefaults();
    }
    return getIt<CompressionDefaultsProvider>().readCompressionDefaults();
  }

  static ImageCompressionSettings _toImageSettings(
    DefaultImagePreferences prefs,
  ) {
    final ImageFormat format = ImageFormat.values.firstWhere(
      (ImageFormat f) => f.name == prefs.formatName,
      orElse: () => ImageFormat.jpeg,
    );
    return ImageCompressionSettings(
      quality: prefs.quality.clamp(1, 100),
      format: format,
      maxDimension: prefs.maxDimension,
      keepMetadata: prefs.keepMetadata,
    );
  }

  static VideoCompressionSettings _toVideoSettings(
    DefaultVideoPreferences prefs,
  ) {
    final VideoPreset preset = VideoPreset.values.firstWhere(
      (VideoPreset p) => p.name == prefs.presetName,
      orElse: () => VideoPreset.medium,
    );
    final VideoCodec codec = VideoCodec.values.firstWhere(
      (VideoCodec c) => c.name == prefs.codecName,
      orElse: () => VideoCodec.h264,
    );
    final AudioOption audio = AudioOption.values.firstWhere(
      (AudioOption a) => a.name == prefs.audioOptionName,
      orElse: () => AudioOption.keep,
    );
    final VideoFrameRate frameRate = VideoFrameRate.values.firstWhere(
      (VideoFrameRate f) => f.name == prefs.frameRateName,
      orElse: () => VideoFrameRate.original,
    );
    return VideoCompressionSettings(
      preset: preset,
      options: VideoOptions(codec: codec, audio: audio, frameRate: frameRate),
    );
  }
}
