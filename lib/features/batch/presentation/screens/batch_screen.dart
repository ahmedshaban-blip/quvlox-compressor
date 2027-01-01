import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/batch_item.dart';
import '../../domain/entities/batch_summary.dart';
import '../logic/batch_cubit.dart';
import '../logic/batch_state.dart';
import '../widgets/batch_item_tile.dart';

/// A queue of files, worked through one at a time.
class BatchScreen extends StatelessWidget {
  const BatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        surfaceTintColor: context.colors.background,
        title: Text(
          l10n.batchTitle,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: context.colors.textPrimary),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: BlocBuilder<BatchCubit, BatchState>(
            builder: (BuildContext context, BatchState state) {
              return switch (state) {
                BatchIdle() => Text(
                  l10n.historyEmpty,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: context.colors.textSecondary),
                ),
                BatchRunning(
                  :final List<BatchItem> items,
                  :final double progress,
                ) =>
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      LinearProgressIndicator(value: progress, minHeight: 6),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.batchProgress(
                          items.where((BatchItem i) => i.isFinished).length,
                          items.length,
                        ),
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: context.colors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      for (final BatchItem item in items)
                        BatchItemTile(item: item),
                      const SizedBox(height: AppSpacing.lg),
                      OutlinedButton(
                        onPressed: context.read<BatchCubit>().cancel,
                        child: Text(l10n.videoCancel),
                      ),
                    ],
                  ),
                BatchFinished(:final List<BatchItem> items) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.batchSaved(
                        isolateLtr(
                          formatByteSize(BatchSummary.of(items).savedBytes),
                        ),
                      ),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: context.colors.primary),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.batchCounts(
                        isolateLtr('${BatchSummary.of(items).succeeded}'),
                        isolateLtr('${BatchSummary.of(items).failed}'),
                      ),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: context.colors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (final BatchItem item in items)
                      BatchItemTile(item: item),
                  ],
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}
