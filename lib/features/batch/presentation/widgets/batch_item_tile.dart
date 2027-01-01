import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/batch_item.dart';

/// One file in the queue: its name and where it has got to.
class BatchItemTile extends StatelessWidget {
  const BatchItemTile({super.key, required this.item});

  final BatchItem item;

  String _status(AppLocalizations l10n) => switch (item.status) {
    BatchItemStatus.waiting => l10n.batchItemWaiting,
    BatchItemStatus.running => l10n.batchItemRunning,
    BatchItemStatus.done => l10n.batchItemDone,
    BatchItemStatus.failed => l10n.batchItemFailed,
  };

  Color _colour(BuildContext context) => switch (item.status) {
    BatchItemStatus.failed => Theme.of(context).colorScheme.error,
    BatchItemStatus.done => context.colors.primary,
    _ => context.colors.textSecondary,
  };

  IconData get _icon => switch (item.status) {
    BatchItemStatus.waiting => Icons.schedule,
    BatchItemStatus.running => Icons.hourglass_top,
    BatchItemStatus.done => Icons.check_circle_outline,
    BatchItemStatus.failed => Icons.error_outline,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Icon(_icon, size: 18, color: _colour(context)),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              item.source.fileName,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.colors.textPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            _status(l10n),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: _colour(context)),
          ),
        ],
      ),
    );
  }
}
