import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/compression_failure.dart';
import '../logic/compress_failure_message.dart';
import '../logic/image_compress_cubit.dart';

/// The engine refused: say why in the user's language, and offer the way back.
class CompressFailureView extends StatelessWidget {
  const CompressFailureView({super.key, required this.code});

  final CompressionFailureCode code;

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
          onPressed: context.read<ImageCompressCubit>().reset,
          child: Text(l10n.compressAnother),
        ),
      ],
    );
  }
}
