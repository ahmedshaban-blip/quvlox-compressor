import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resize_options.dart';
import '../../domain/entities/resize_source_info.dart';
import 'resize_dimension_fields.dart';

/// Custom width and height inputs with an optional source-aspect lock.
class ResizeCustomDimensionsCard extends StatelessWidget {
  const ResizeCustomDimensionsCard({
    super.key,
    required this.options,
    required this.sourceInfo,
    required this.onChanged,
  });

  final ResizeOptions options;
  final ResizeSourceInfo sourceInfo;
  final ValueChanged<ResizeOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(color: context.colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ResizeDimensionFields(
            options: options,
            sourceInfo: sourceInfo,
            onChanged: onChanged,
          ),
          const SizedBox(height: AppSpacing.xs),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(
              l10n.resizeLockAspect,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            value: options.lockAspect,
            onChanged: (bool value) =>
                onChanged(options.copyWith(lockAspect: value)),
          ),
        ],
      ),
    );
  }
}
