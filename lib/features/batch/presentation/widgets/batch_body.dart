import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/batch_item.dart';
import '../../domain/entities/batch_summary.dart';
import '../logic/batch_export_state.dart';
import '../logic/batch_state.dart';
import 'batch_item_tile.dart';
import 'batch_summary_header.dart';

/// Pure layout body for [BatchScreen].
class BatchBody extends StatelessWidget {
  const BatchBody({
    super.key,
    required this.batchState,
    required this.exportState,
    required this.onCancel,
    required this.onSaveAll,
    required this.onCompare,
    required this.onSaveItem,
    required this.onShareItem,
  });

  final BatchState batchState;
  final BatchExportState exportState;
  final VoidCallback onCancel;
  final ValueChanged<List<BatchItem>> onSaveAll;
  final void Function(int index, BatchItem item) onCompare;
  final void Function(int index, BatchItem item) onSaveItem;
  final void Function(int index, BatchItem item) onShareItem;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: switch (batchState) {
        BatchIdle() => Text(
          l10n.historyEmpty,
          style: textTheme.bodyLarge?.copyWith(color: colors.textSecondary),
        ),
        BatchRunning(
          :final List<BatchItem> items,
          :final double progress,
          :final bool isCancelling,
        ) =>
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LinearProgressIndicator(value: progress, minHeight: 6),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isCancelling
                    ? l10n.batchCancelling
                    : l10n.batchProgress(
                        items.where((BatchItem i) => i.isFinished).length,
                        items.length,
                      ),
                textDirection: isCancelling ? null : TextDirection.ltr,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (int i = 0; i < items.length; i++)
                BatchItemTile(
                  item: items[i],
                  exportStatus: exportState.statusFor(i),
                  onCompare: items[i].status == BatchItemStatus.done
                      ? () => onCompare(i, items[i])
                      : null,
                  onSave: items[i].status == BatchItemStatus.done
                      ? () => onSaveItem(i, items[i])
                      : null,
                  onShare: items[i].status == BatchItemStatus.done
                      ? () => onShareItem(i, items[i])
                      : null,
                ),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton(
                onPressed: isCancelling ? null : onCancel,
                child: Text(l10n.videoCancel),
              ),
            ],
          ),
        BatchFinished(:final List<BatchItem> items) => _CompletedList(
          items: items,
          cancelled: false,
          exportState: exportState,
          onSaveAll: () => onSaveAll(items),
          onCompare: onCompare,
          onSaveItem: onSaveItem,
          onShareItem: onShareItem,
        ),
        BatchCancelled(:final List<BatchItem> items) => _CompletedList(
          items: items,
          cancelled: true,
          exportState: exportState,
          onSaveAll: () => onSaveAll(items),
          onCompare: onCompare,
          onSaveItem: onSaveItem,
          onShareItem: onShareItem,
        ),
      },
    );
  }
}

class _CompletedList extends StatelessWidget {
  const _CompletedList({
    required this.items,
    required this.cancelled,
    required this.exportState,
    required this.onSaveAll,
    required this.onCompare,
    required this.onSaveItem,
    required this.onShareItem,
  });

  final List<BatchItem> items;
  final bool cancelled;
  final BatchExportState exportState;
  final VoidCallback onSaveAll;
  final void Function(int index, BatchItem item) onCompare;
  final void Function(int index, BatchItem item) onSaveItem;
  final void Function(int index, BatchItem item) onShareItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BatchSummaryHeader(
          summary: BatchSummary.of(items),
          cancelled: cancelled,
          exportState: exportState,
          onSaveAll: onSaveAll,
        ),
        const SizedBox(height: AppSpacing.md),
        for (int i = 0; i < items.length; i++)
          BatchItemTile(
            item: items[i],
            exportStatus: exportState.statusFor(i),
            onCompare: items[i].status == BatchItemStatus.done
                ? () => onCompare(i, items[i])
                : null,
            onSave: items[i].status == BatchItemStatus.done
                ? () => onSaveItem(i, items[i])
                : null,
            onShare: items[i].status == BatchItemStatus.done
                ? () => onShareItem(i, items[i])
                : null,
          ),
      ],
    );
  }
}
