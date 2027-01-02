import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/app_language.dart';
import '../../domain/entities/app_theme_mode.dart';
import 'settings_section_card.dart';

/// Appearance & Language section preserving light/dark and AR/EN controls.
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({
    super.key,
    required this.themeMode,
    required this.language,
    required this.onThemeChanged,
    required this.onLanguageChanged,
  });

  final AppThemeMode themeMode;
  final AppLanguage language;
  final ValueChanged<AppThemeMode> onThemeChanged;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final TextStyle labelStyle = AppTypography.body.copyWith(
      color: colors.textSecondary,
    );
    return SettingsSectionCard(
      title: l10n.settingsSectionAppearance,
      icon: Icons.palette_outlined,
      children: <Widget>[
        Text(l10n.themeModeLabel, style: labelStyle),
        const SizedBox(height: AppSpacing.xs),
        SegmentedButton<AppThemeMode>(
          segments: <ButtonSegment<AppThemeMode>>[
            ButtonSegment<AppThemeMode>(
              value: AppThemeMode.light,
              label: Text(l10n.themeLight),
            ),
            ButtonSegment<AppThemeMode>(
              value: AppThemeMode.dark,
              label: Text(l10n.themeDark),
            ),
          ],
          selected: <AppThemeMode>{themeMode},
          onSelectionChanged: (Set<AppThemeMode> s) => onThemeChanged(s.first),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.languageLabel, style: labelStyle),
        const SizedBox(height: AppSpacing.xs),
        SegmentedButton<AppLanguage>(
          segments: <ButtonSegment<AppLanguage>>[
            ButtonSegment<AppLanguage>(
              value: AppLanguage.arabic,
              label: Text(l10n.languageArabic),
            ),
            ButtonSegment<AppLanguage>(
              value: AppLanguage.english,
              label: Text(l10n.languageEnglish),
            ),
          ],
          selected: <AppLanguage>{language},
          onSelectionChanged: (Set<AppLanguage> s) =>
              onLanguageChanged(s.first),
        ),
      ],
    );
  }
}
