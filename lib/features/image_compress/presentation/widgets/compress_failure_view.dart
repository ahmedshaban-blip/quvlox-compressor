import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../media_pick/domain/entities/media_pick_failure.dart';
import '../../../media_pick/domain/entities/picked_media.dart';
import '../../../media_pick/domain/services/media_picker.dart';
import '../../../media_pick/presentation/logic/pick_failure_message.dart';
import '../../domain/entities/compression_failure.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../logic/compress_failure_message.dart';
import '../logic/image_compress_cubit.dart';

/// The engine refused: say why in the user's language, and offer the way back.
class CompressFailureView extends StatelessWidget {
  const CompressFailureView({super.key, required this.code});

  final CompressionFailureCode code;

  Future<void> _pickAnother(BuildContext context) async {
    try {
      final PickedMedia? media = await RepositoryProvider.of<MediaPicker>(
        context,
      ).pickImage();
      if (media == null || !context.mounted) return;
      context.read<ImageCompressCubit>().choose(
        CompressionSource(bytes: media.bytes, fileName: media.fileName),
        initialSettings: const ImageCompressionSettings(),
      );
    } on MediaPickFailure catch (failure) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            pickFailureMessage(AppLocalizations.of(context), failure.code),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          compressFailureMessage(l10n, code),
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: Theme.of(context).colorScheme.error),
        ),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton(
          onPressed: () => _pickAnother(context),
          child: Text(l10n.compressAnother),
        ),
      ],
    );
  }
}
