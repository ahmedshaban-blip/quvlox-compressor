import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resize_options.dart';
import '../../domain/entities/resize_source_info.dart';

/// Sticky action bar with source and target dimensions.
class ResizeActionFooter extends StatelessWidget {
  const ResizeActionFooter({
    super.key,
    required this.info,
    required this.options,
    required this.onRun,
  });

  final ResizeSourceInfo info;
  final ResizeOptions options;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated,
        border: Border(top: BorderSide(color: context.colors.borderSubtle)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  isolateLtr(
                    '${info.width} × ${info.height} → '
                    '${options.targetWidth} × ${options.targetHeight}',
                  ),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.icon(
                onPressed: options.targetWidth >= 1 && options.targetHeight >= 1
                    ? onRun
                    : null,
                icon: const Icon(Icons.aspect_ratio_rounded),
                label: Text(l10n.resizeRunAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
