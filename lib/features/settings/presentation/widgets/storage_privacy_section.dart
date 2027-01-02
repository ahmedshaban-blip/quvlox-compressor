import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/format/byte_size.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../logic/storage_settings_cubit.dart';
import 'filename_suffix_tile.dart';
import 'settings_section_card.dart';

/// Storage, naming, cache cleanup, history clearing, and settings reset.
class StoragePrivacySection extends StatelessWidget {
  const StoragePrivacySection({
    super.key,
    required this.filenameSuffix,
    required this.onSaveSuffix,
    required this.storageState,
    required this.onClearCache,
    required this.onClearHistory,
    required this.onResetAll,
  });

  final String filenameSuffix;
  final Future<bool> Function(String rawSuffix) onSaveSuffix;
  final StorageSettingsState storageState;
  final VoidCallback onClearCache;
  final VoidCallback onClearHistory;
  final VoidCallback onResetAll;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final bool busy =
        storageState.status == StorageActionStatus.clearingCache ||
        storageState.status == StorageActionStatus.clearingHistory;
    return SettingsSectionCard(
      title: l10n.settingsSectionStoragePrivacy,
      icon: Icons.storage_outlined,
      children: <Widget>[
        FilenameSuffixTile(suffix: filenameSuffix, onSave: onSaveSuffix),
        const Divider(height: AppSpacing.lg),
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.settingsCacheSizeLabel,
                    style: AppTypography.body.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    formatByteSize(storageState.cacheBytes),
                    style: AppTypography.numericSmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            OutlinedButton(
              onPressed: busy ? null : onClearCache,
              child: Text(l10n.settingsClearCacheAction),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: busy ? null : onClearHistory,
                icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                label: Text(l10n.settingsClearHistoryAction),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: busy ? null : onResetAll,
                icon: const Icon(Icons.restart_alt, size: 18),
                label: Text(l10n.settingsResetAllAction),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
