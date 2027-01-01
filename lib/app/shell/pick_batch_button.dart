import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/media_pick/domain/entities/picked_media.dart';
import '../../features/media_pick/domain/services/media_picker.dart';
import '../../l10n/generated/app_localizations.dart';
import '../routes.dart';

/// The way into a batch: several files at once, then the queue screen.
class PickBatchButton extends StatelessWidget {
  const PickBatchButton({super.key});

  Future<void> _pick(BuildContext context) async {
    final NavigatorState navigator = Navigator.of(context);
    final MediaPicker picker = RepositoryProvider.of<MediaPicker>(context);
    final List<PickedMedia> media = await picker.pickImages();
    if (media.isEmpty) return;
    await navigator.pushNamed(AppRoutes.batch, arguments: media);
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _pick(context),
      icon: const Icon(Icons.library_add_outlined),
      label: Text(AppLocalizations.of(context).pickBatchCta),
    );
  }
}
