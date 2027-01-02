import 'package:material_ui/material_ui.dart';

import '../../../../core/preferences/default_compression_preferences.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_section_card.dart';

/// Preferences governing batch image compression behavior.
class BatchDefaultsSection extends StatelessWidget {
  const BatchDefaultsSection({
    super.key,
    required this.defaults,
    required this.onChanged,
  });

  final DefaultBatchPreferences defaults;
  final ValueChanged<DefaultBatchPreferences> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSectionCard(
      title: l10n.settingsSectionBatchDefaults,
      icon: Icons.collections_outlined,
      children: <Widget>[
        SwitchListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          title: Text(l10n.settingsBatchContinueOnError),
          subtitle: Text(l10n.settingsBatchContinueOnErrorHint),
          value: defaults.continueOnError,
          onChanged: (bool value) =>
              onChanged(defaults.copyWith(continueOnError: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          title: Text(l10n.settingsBatchApplyDefaults),
          subtitle: Text(l10n.settingsBatchApplyDefaultsHint),
          value: defaults.applyDefaultImageSettings,
          onChanged: (bool value) =>
              onChanged(defaults.copyWith(applyDefaultImageSettings: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          title: Text(l10n.settingsBatchCleanupTemp),
          subtitle: Text(l10n.settingsBatchCleanupTempHint),
          value: defaults.cleanupTempFilesAfterSave,
          onChanged: (bool value) =>
              onChanged(defaults.copyWith(cleanupTempFilesAfterSave: value)),
        ),
      ],
    );
  }
}
