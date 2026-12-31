import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/media_pick/domain/entities/media_pick_failure.dart';
import '../../features/media_pick/domain/entities/picked_media.dart';
import '../../features/media_pick/domain/services/media_picker.dart';
import '../../features/video_compress/domain/entities/video_source.dart';
import '../../l10n/generated/app_localizations.dart';
import '../routes.dart';

/// The way into video compression: the system picker, then the video screen.
class PickVideoButton extends StatelessWidget {
  const PickVideoButton({super.key});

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
    return OutlinedButton.icon(
      onPressed: () => _pick(context),
      icon: const Icon(Icons.video_library_outlined),
      label: Text(AppLocalizations.of(context).pickVideoCta),
    );
  }
}
