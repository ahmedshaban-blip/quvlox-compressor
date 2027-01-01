import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/image_compress/domain/entities/compression_source.dart';
import '../features/image_compress/domain/services/image_compressor.dart';
import '../features/image_compress/presentation/logic/image_compress_cubit.dart';
import '../features/image_compress/presentation/screens/compress_screen.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/result/domain/services/result_exporter.dart';
import '../features/result/presentation/logic/result_export_cubit.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/video_compress/domain/entities/video_source.dart';
import '../features/video_compress/domain/services/video_compressor.dart';
import '../features/video_compress/domain/services/video_probe.dart';
import '../features/video_compress/presentation/logic/video_compress_cubit.dart';
import '../features/video_compress/presentation/screens/video_compress_screen.dart';
import 'shell/app_shell_screen.dart';

/// Every route the app has, in one table.
abstract final class AppRoutes {
  static const String home = '/';
  static const String settings = '/settings';
  static const String compress = '/compress';
  static const String history = '/history';
  static const String video = '/video';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.compress:
        final CompressionSource source =
            settings.arguments! as CompressionSource;
        return MaterialPageRoute<void>(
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
      case AppRoutes.video:
        final VideoSource videoSource = settings.arguments! as VideoSource;
        return MaterialPageRoute<void>(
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
      case home:
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const AppShellScreen(),
          settings: settings,
        );
    }
  }
}
