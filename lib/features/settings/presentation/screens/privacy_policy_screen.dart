import 'package:material_ui/material_ui.dart';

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
    final TextStyle bodyStyle = AppTypography.body.copyWith(
      color: colors.textSecondary,
    );
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        surfaceTintColor: colors.background,
        title: Text(
          l10n.privacyPolicyTitle,
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
        ),
        children: <Widget>[
          SettingsSectionCard(
            title: l10n.privacyPolicySectionLocalTitle,
            icon: Icons.wifi_off_outlined,
            children: <Widget>[
              Text(l10n.privacyPolicySectionLocalBody, style: bodyStyle),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SettingsSectionCard(
            title: l10n.privacyPolicySectionMetadataTitle,
            icon: Icons.location_off_outlined,
            children: <Widget>[
              Text(l10n.privacyPolicySectionMetadataBody, style: bodyStyle),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SettingsSectionCard(
            title: l10n.privacyPolicySectionStorageTitle,
            icon: Icons.storage_outlined,
            children: <Widget>[
              Text(l10n.privacyPolicySectionStorageBody, style: bodyStyle),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SettingsSectionCard(
            title: l10n.privacyPolicySectionPermissionsTitle,
            icon: Icons.verified_user_outlined,
            children: <Widget>[
              Text(l10n.privacyPolicySectionPermissionsBody, style: bodyStyle),
            ],
          ),
        ],
      ),
    );
  }
}
