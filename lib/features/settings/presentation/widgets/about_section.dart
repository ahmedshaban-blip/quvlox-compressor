import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../logic/app_version_cubit.dart';
import 'settings_section_card.dart';

/// About section displaying the release version synced from `pubspec.yaml`,
/// offline guarantee, Privacy Policy link, and open-source licenses.
class AboutSection extends StatelessWidget {
  const AboutSection({
    super.key,
    required this.versionState,
    required this.onOpenPrivacyPolicy,
    required this.onOpenLicenses,
  });

  final AppVersionState versionState;
  final VoidCallback onOpenPrivacyPolicy;
  final ValueChanged<String?> onOpenLicenses;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final String? version = switch (versionState) {
      AppVersionLoaded(:final info) => info.formatted,
      _ => null,
    };
    final String versionLabel = version ?? l10n.settingsVersionUnavailable;
    return SettingsSectionCard(
      title: l10n.settingsSectionAbout,
      icon: Icons.info_outline,
      children: <Widget>[
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: BorderRadius.circular(AppRadii.medium),
            border: Border.all(color: colors.borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.shield_outlined, size: 18, color: colors.accent),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.settingsOfflineTitle,
                      style: AppTypography.body.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.settingsOfflineBody,
                      style: AppTypography.label.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          title: Text(l10n.settingsVersionLabel),
          trailing: Text(
            versionLabel,
            style: AppTypography.numericSmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          leading: const Icon(Icons.privacy_tip_outlined, size: 20),
          title: Text(l10n.settingsPrivacyPolicyLabel),
          trailing: const Icon(Icons.chevron_right),
          onTap: onOpenPrivacyPolicy,
        ),
        ListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          leading: const Icon(Icons.description_outlined, size: 20),
          title: Text(l10n.settingsLicensesLabel),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => onOpenLicenses(version),
        ),
      ],
    );
  }
}
