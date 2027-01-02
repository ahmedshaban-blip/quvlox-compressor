import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resize_failure.dart';
import '../controllers/resize_picker_actions.dart';
import 'resize_labels.dart';

/// Localized resize error with a direct path back to the image picker.
class ResizeFailureView extends StatelessWidget {
  const ResizeFailureView({
    super.key,
    required this.code,
    required this.onPickAnother,
  });

  final ResizeFailureCode code;
  final ResizePickAnotherAction onPickAnother;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.error_outline_rounded, color: context.colors.error),
            const SizedBox(height: AppSpacing.sm),
            Text(
              resizeFailureMessage(l10n, code),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: context.colors.error,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () => onPickAnother(context),
              child: Text(l10n.compressAnother),
            ),
          ],
        ),
      ),
    );
  }
}
