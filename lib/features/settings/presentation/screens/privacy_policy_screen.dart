import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_layout.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/settings_section_card.dart';

/// Offline, localized Privacy Policy screen confirming local-only processing.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final TextStyle bodyStyle = AppTypography.label.copyWith(
      color: colors.textPrimary.withValues(alpha: 0.84),
      height: 1.45,
    );
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        surfaceTintColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          l10n.privacyPolicyTitle,
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              children: <Widget>[
                Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadii.large),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadii.medium),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.shield_outlined,
                            size: 22,
                            color: colors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              l10n.privacyPolicyHeroTitle,
                              style: AppTypography.title.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              l10n.privacyPolicyHeroBody,
                              style: AppTypography.label.copyWith(
                                color: colors.textPrimary.withValues(
                                  alpha: 0.78,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SettingsSectionCard(
                  compact: true,
                  title: l10n.privacyPolicySectionLocalTitle,
                  icon: Icons.wifi_off_outlined,
                  children: <Widget>[
                    Text(l10n.privacyPolicySectionLocalBody, style: bodyStyle),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SettingsSectionCard(
                  compact: true,
                  title: l10n.privacyPolicySectionMetadataTitle,
                  icon: Icons.location_off_outlined,
                  children: <Widget>[
                    Text(
                      l10n.privacyPolicySectionMetadataBody,
                      style: bodyStyle,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SettingsSectionCard(
                  compact: true,
                  title: l10n.privacyPolicySectionStorageTitle,
                  icon: Icons.tune_rounded,
                  children: <Widget>[
                    Text(
                      l10n.privacyPolicySectionStorageBody,
                      style: bodyStyle,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SettingsSectionCard(
                  compact: true,
                  title: l10n.privacyPolicySectionPermissionsTitle,
                  icon: Icons.verified_user_outlined,
                  children: <Widget>[
                    Text(
                      l10n.privacyPolicySectionPermissionsBody,
                      style: bodyStyle,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.privacyPolicyFooter,
                  textAlign: TextAlign.center,
                  style: AppTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
