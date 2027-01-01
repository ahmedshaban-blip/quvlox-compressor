import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme_context.dart';
import '../../features/media_pick/domain/entities/media_pick_failure.dart';
import '../../features/media_pick/domain/entities/picked_media.dart';
import '../../features/media_pick/domain/services/media_picker.dart';
import '../../features/video_compress/domain/entities/video_source.dart';
import '../../l10n/generated/app_localizations.dart';
import '../routes.dart';
import 'home_action_card.dart';

/// Wired video-compression action card using Quvlox accent styling.
class HomeVideoAction extends StatelessWidget {
  const HomeVideoAction({super.key});

  Future<void> _pick(BuildContext context) async {
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MediaPicker picker = RepositoryProvider.of<MediaPicker>(context);
    try {
      final PickedMedia? media = await picker.pickVideo();
      if (media == null) return;
      await navigator.pushNamed(
        AppRoutes.video,
        arguments: VideoSource(
          fileName: media.fileName,
          path: media.path,
          bytes: media.path == null ? media.bytes : null,
        ),
      );
    } on MediaPickFailure catch (failure) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            failure.code == MediaPickFailureCode.tooLarge
                ? l10n.failureTooLarge
                : l10n.failurePickUnreadable,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return HomeActionCard(
      icon: Icons.video_library_outlined,
      iconBackground: colors.accent.withValues(alpha: 0.12),
      iconColor: colors.accent,
      title: l10n.pickVideoCta,
      subtitle: l10n.pickVideoHint,
      formatsLabel: l10n.pickVideoFormats,
      onPressed: () => _pick(context),
    );
  }
}
