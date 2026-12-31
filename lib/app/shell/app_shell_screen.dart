import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/theme_context.dart';
import '../../features/image_compress/domain/entities/compression_source.dart';
import '../../features/media_pick/presentation/logic/pick_image_cubit.dart';
import '../../features/media_pick/domain/entities/picked_media.dart';
import '../../features/media_pick/presentation/logic/pick_image_state.dart';
import '../../features/settings/presentation/logic/theme_cubit.dart';
import '../../l10n/generated/app_localizations.dart';
import 'home_body.dart';
import '../routes.dart';
import 'history_button.dart';
import 'settings_button.dart';
import 'theme_toggle_button.dart';

/// The app frame: the app bar, the theme switch, and the current body.
class AppShellScreen extends StatelessWidget {
  const AppShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocProvider<ThemeCubit>.value(
      value: context.read<ThemeCubit>(),
      child: BlocListener<PickImageCubit, PickImageState>(
        listener: (BuildContext context, PickImageState state) {
          if (state is! PickImageReady) return;
          final PickedMedia media = state.media;
          context.read<PickImageCubit>().clear();
          Navigator.of(context).pushNamed(
            AppRoutes.compress,
            arguments: CompressionSource(
              bytes: media.bytes,
              fileName: media.fileName,
            ),
          );
        },
        child: Scaffold(
          backgroundColor: context.colors.background,
          appBar: AppBar(
            backgroundColor: context.colors.background,
            surfaceTintColor: context.colors.background,
            title: Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: context.colors.textPrimary),
            ),
            actions: const <Widget>[
              HistoryButton(),
              ThemeToggleButton(),
              SettingsButton(),
            ],
          ),
          body: const HomeBody(),
        ),
      ),
    );
  }
}
