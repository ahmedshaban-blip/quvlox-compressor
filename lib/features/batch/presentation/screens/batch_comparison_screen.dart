import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/batch_item.dart';
import '../logic/batch_export_cubit.dart';
import '../logic/batch_export_state.dart';
import '../widgets/batch_comparison_body.dart';

/// Dedicated screen to compare before/after for one completed batch image and
/// save or share it while staying synced with [BatchExportCubit].
class BatchComparisonScreen extends StatelessWidget {
  const BatchComparisonScreen({
    super.key,
    required this.index,
    required this.item,
  });

  final int index;
  final BatchItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        surfaceTintColor: context.colors.background,
        title: Text(
          l10n.batchCompareTitle,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: context.colors.textPrimary),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<BatchExportCubit, BatchExportState>(
          buildWhen: (BatchExportState prev, BatchExportState next) =>
              prev.statusFor(index) != next.statusFor(index),
          builder: (BuildContext context, BatchExportState state) {
            final BatchExportCubit exporter = context.read<BatchExportCubit>();
            return BatchComparisonBody(
              item: item,
              exportStatus: state.statusFor(index),
              onSave: () => exporter.saveItem(index, item),
              onShare: () => exporter.shareItem(index, item),
            );
          },
        ),
      ),
    );
  }
}
