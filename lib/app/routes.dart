import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/batch/presentation/logic/batch_cubit.dart';
import '../features/batch/presentation/screens/batch_screen.dart';
import '../features/image_compress/domain/entities/compression_source.dart';
import '../features/image_compress/domain/entities/image_compression_settings.dart';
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
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/splash/presentation/screens/splash_screen.dart';
import '../features/video_compress/domain/entities/video_source.dart';
import '../features/video_compress/domain/services/video_compressor.dart';
import '../features/video_compress/domain/services/video_probe.dart';
import '../features/video_compress/presentation/logic/video_compress_cubit.dart';
import '../features/video_compress/presentation/screens/video_compress_screen.dart';
import 'shell/app_shell_screen.dart';
import 'shell/home_push_route.dart';

/// Every route the app has, in one table.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/';
  static const String settings = '/settings';
  static const String compress = '/compress';
  static const String history = '/history';
  static const String video = '/video';
  static const String batch = '/batch';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.compress:
        final CompressionSource source =
            settings.arguments! as CompressionSource;
        return buildHomePushRoute(
          builder: (BuildContext context) => MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<ImageCompressCubit>(
                create: (BuildContext context) => ImageCompressCubit(
                  RepositoryProvider.of<ImageCompressor>(context),
                )..choose(source),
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
        return buildHomePushRoute(
          builder: (BuildContext context) => BlocProvider<BatchCubit>(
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
                settings: const ImageCompressionSettings(),
              );
              return cubit;
            },
            child: BlocListener<BatchCubit, BatchState>(
              listenWhen: (BatchState previous, BatchState next) =>
                  next is BatchFinished,
              listener: (BuildContext context, BatchState state) {
                if (state is! BatchFinished) return;
                // Each file that worked is a compression the user made, so it
                // belongs in the history like a single one does.
                final HistoryCubit history = context.read<HistoryCubit>();
                for (final BatchItem item in state.items) {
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
        return buildHomePushRoute(
          builder: (BuildContext context) => MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<VideoCompressCubit>(
                create: (BuildContext context) {
                  final VideoCompressCubit cubit = VideoCompressCubit(
                    probe: RepositoryProvider.of<VideoProbe>(context),
                    engine: RepositoryProvider.of<VideoCompressor>(context),
                  );
                  cubit.choose(videoSource);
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
}
