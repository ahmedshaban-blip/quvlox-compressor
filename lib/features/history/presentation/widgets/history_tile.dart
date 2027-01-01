import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/history_entry.dart';

/// One past compression: the file, what it went from and to, and when.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.entry});

  final HistoryEntry entry;

  String get _when {
    final DateTime at = entry.createdAt.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${at.year}-${two(at.month)}-${two(at.day)} '
        '${two(at.hour)}:${two(at.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int percent = (entry.savedFraction * 100).round();
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            entry.fileName,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: context.colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${formatByteSize(entry.originalBytes)} → '
            '${formatByteSize(entry.resultBytes)} · '
            '${l10n.resultSaved('$percent%')}',
            // Sizes and the arrow are a left-to-right run.
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            _when,
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
