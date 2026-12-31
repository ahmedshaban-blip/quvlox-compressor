import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../logic/pick_failure_message.dart';
import '../logic/pick_image_cubit.dart';
import '../logic/pick_image_state.dart';

/// The way into the app: one button that opens the system picker.
class PickImageButton extends StatelessWidget {
  const PickImageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PickImageState state = context.watch<PickImageCubit>().state;
    final bool picking = state is PickImagePicking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FilledButton.icon(
          onPressed: picking
              ? null
              : () => context.read<PickImageCubit>().pick(),
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(picking ? l10n.pickingFile : l10n.pickImageCta),
        ),
        if (state is PickImageFailed) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            pickFailureMessage(l10n, state.code),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}
