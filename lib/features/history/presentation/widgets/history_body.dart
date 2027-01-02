import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_layout.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/history_entry.dart';
import '../logic/history_state.dart';
import 'history_empty_view.dart';
import 'history_error_view.dart';
import 'history_loading_view.dart';
import 'history_summary_card.dart';
import 'history_tile.dart';

/// Pure layout body for the History screen, responsive up to [AppLayout.contentMax].
class HistoryBody extends StatelessWidget {
  const HistoryBody({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onStartCompressing,
    required this.onOpenEntry,
  });

  final HistoryState state;
  final VoidCallback onRetry;
  final VoidCallback onStartCompressing;
  final ValueChanged<HistoryEntry> onOpenEntry;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: switch (state) {
            HistoryLoading() => const HistoryLoadingView(),
            HistoryError() => HistoryErrorView(onRetry: onRetry),
            HistoryReady(:final List<HistoryEntry> entries)
                when entries.isEmpty =>
              HistoryEmptyView(onStartCompressing: onStartCompressing),
            HistoryReady(:final List<HistoryEntry> entries) => ListView.builder(
              itemCount: entries.length + 1,
              itemBuilder: (BuildContext context, int index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: AppSpacing.md,
                    ),
                    child: HistorySummaryCard(entries: entries),
                  );
                }
                final HistoryEntry entry = entries[index - 1];
                return HistoryTile(
                  entry: entry,
                  onTap: () => onOpenEntry(entry),
                );
              },
            ),
          },
        ),
      ),
    );
  }
}
