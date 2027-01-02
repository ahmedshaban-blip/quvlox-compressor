import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/injector.dart';
import 'core/player/desktop_player.dart';
import 'features/image_compress/domain/services/image_compressor.dart';
import 'features/image_resize/domain/services/image_resizer.dart';
import 'features/history/presentation/logic/history_cubit.dart';
import 'features/media_pick/domain/services/media_picker.dart';
import 'features/media_pick/presentation/logic/pick_image_cubit.dart';
import 'features/result/domain/services/result_exporter.dart';
import 'features/video_compress/domain/services/video_compressor.dart';
import 'features/video_compress/domain/services/video_probe.dart';
import 'features/settings/presentation/logic/language_cubit.dart';
import 'features/settings/presentation/logic/preferences_cubit.dart';
import 'features/settings/presentation/logic/theme_cubit.dart';

/// Bootstrap only: dependencies, then the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // libmpv on Windows, where the platform has no player of its own.
  ensureDesktopPlayer();
  await configureDependencies();
  runApp(
    QuvloxCompressorApp(
      themeCubit: getIt<ThemeCubit>(),
      languageCubit: getIt<LanguageCubit>(),
      preferencesCubit: getIt<PreferencesCubit>(),
      pickImageCubit: getIt<PickImageCubit>(),
      imageCompressor: getIt<ImageCompressor>(),
      imageResizer: getIt<ImageResizer>(),
      resultExporter: getIt<ResultExporter>(),
      historyCubit: getIt<HistoryCubit>()..load(),
      mediaPicker: getIt<MediaPicker>(),
      videoProbe: getIt<VideoProbe>(),
      videoCompressor: getIt<VideoCompressor>(),
    ),
  );
}
