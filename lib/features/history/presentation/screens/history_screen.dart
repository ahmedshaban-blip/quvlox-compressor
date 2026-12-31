import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/history_entry.dart';
import '../logic/history_cubit.dart';
import '../logic/history_state.dart';
import '../widgets/history_tile.dart';

/// Everything that has been compressed, newest first.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        surfaceTintColor: context.colors.background,
        title: Text(
          l10n.historyTitle,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: context.colors.textPrimary),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.historyClear,
            color: context.colors.textPrimary,
            onPressed: context.read<HistoryCubit>().clear,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: BlocBuilder<HistoryCubit, HistoryState>(
            builder: (BuildContext context, HistoryState state) {
              return switch (state) {
                HistoryLoading() => const LinearProgressIndicator(minHeight: 4),
                HistoryReady(:final List<HistoryEntry> entries)
                    when entries.isEmpty =>
                  Text(
                    l10n.historyEmpty,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: context.colors.textSecondary),
                  ),
                HistoryReady(:final List<HistoryEntry> entries) =>
                  ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (BuildContext context, int index) =>
                        HistoryTile(entry: entries[index]),
                  ),
              };
            },
          ),
        ),
      ),
    );
  }
}
