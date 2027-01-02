import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/batch_item.dart';
import '../logic/batch_cubit.dart';
import '../logic/batch_export_cubit.dart';
import '../logic/batch_export_state.dart';
import '../logic/batch_state.dart';
import '../widgets/batch_body.dart';
import 'batch_comparison_screen.dart';

/// A queue of files, worked through one at a time, with export and comparison.
class BatchScreen extends StatelessWidget {
  const BatchScreen({super.key});

  void _openComparison(BuildContext context, int index, BatchItem item) {
    final BatchExportCubit exporter = context.read<BatchExportCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<BatchExportCubit>.value(
          value: exporter,
          child: BatchComparisonScreen(index: index, item: item),
        ),
      ),
    );
  }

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
        child: BlocBuilder<BatchCubit, BatchState>(
          builder: (BuildContext context, BatchState batchState) {
            return BlocBuilder<BatchExportCubit, BatchExportState>(
              builder: (BuildContext context, BatchExportState exportState) {
                final BatchCubit batch = context.read<BatchCubit>();
                final BatchExportCubit exporter = context
                    .read<BatchExportCubit>();
                return BatchBody(
                  batchState: batchState,
                  exportState: exportState,
                  onCancel: batch.cancel,
                  onSaveAll: exporter.saveAll,
                  onCompare: (int i, BatchItem item) =>
                      _openComparison(context, i, item),
                  onSaveItem: exporter.saveItem,
                  onShareItem: exporter.shareItem,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
