import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/history_entry.dart';
import '../logic/history_cubit.dart';
import '../logic/history_state.dart';
import '../widgets/history_body.dart';
import '../widgets/history_clear_dialog.dart';
import '../widgets/history_entry_sheet.dart';

/// Everything that has been compressed, newest first.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const HistoryClearDialog(),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<HistoryCubit>().clear();
  }

  void _openEntry(BuildContext context, HistoryEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.large),
        ),
      ),
      builder: (_) => HistoryEntrySheet(entry: entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        surfaceTintColor: colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          l10n.historyTitle,
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
        actions: <Widget>[
          BlocBuilder<HistoryCubit, HistoryState>(
            buildWhen: (HistoryState prev, HistoryState next) =>
                (prev is HistoryReady && !prev.isEmpty) !=
                (next is HistoryReady && !next.isEmpty),
            builder: (BuildContext context, HistoryState state) {
              if (state is! HistoryReady || state.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                child: IconButton(
                  tooltip: l10n.historyClear,
                  color: colors.textSecondary,
                  onPressed: () => _confirmClear(context),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              );
            },
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (BuildContext context, HistoryState state) {
            return HistoryBody(
              state: state,
              onRetry: context.read<HistoryCubit>().load,
              onStartCompressing: () => Navigator.of(context).pop(),
              onOpenEntry: (HistoryEntry entry) => _openEntry(context, entry),
            );
          },
        ),
      ),
    );
  }
}
