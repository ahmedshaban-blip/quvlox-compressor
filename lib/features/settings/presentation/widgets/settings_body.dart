import 'package:material_ui/material_ui.dart';

import '../../../../core/preferences/default_compression_preferences.dart';
import '../../../../core/theme/app_layout.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/app_language.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../logic/app_version_cubit.dart';
import '../logic/storage_settings_cubit.dart';
import 'about_section.dart';
import 'appearance_section.dart';
import 'batch_defaults_section.dart';
import 'image_defaults_section.dart';
import 'storage_privacy_section.dart';
import 'video_defaults_section.dart';

/// Pure layout composition of all six Settings sections.
class SettingsBody extends StatelessWidget {
  const SettingsBody({
    super.key,
    required this.themeMode,
    required this.language,
    required this.defaults,
    required this.storageState,
    required this.versionState,
    required this.onThemeChanged,
    required this.onLanguageChanged,
    required this.onImageDefaultsChanged,
    required this.onVideoDefaultsChanged,
    required this.onBatchDefaultsChanged,
    required this.onSaveSuffix,
    required this.onClearCache,
    required this.onClearHistory,
    required this.onResetAll,
    required this.onOpenPrivacyPolicy,
    required this.onOpenLicenses,
  });

  final AppThemeMode themeMode;
  final AppLanguage language;
  final CompressionDefaults defaults;
  final StorageSettingsState storageState;
  final AppVersionState versionState;
  final ValueChanged<AppThemeMode> onThemeChanged;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final ValueChanged<DefaultImagePreferences> onImageDefaultsChanged;
  final ValueChanged<DefaultVideoPreferences> onVideoDefaultsChanged;
  final ValueChanged<DefaultBatchPreferences> onBatchDefaultsChanged;
  final Future<bool> Function(String rawSuffix) onSaveSuffix;
  final VoidCallback onClearCache;
  final VoidCallback onClearHistory;
  final VoidCallback onResetAll;
  final VoidCallback onOpenPrivacyPolicy;
  final ValueChanged<String?> onOpenLicenses;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          children: <Widget>[
            AppearanceSection(
              themeMode: themeMode,
              language: language,
              onThemeChanged: onThemeChanged,
              onLanguageChanged: onLanguageChanged,
            ),
            const SizedBox(height: AppSpacing.md),
            ImageDefaultsSection(
              defaults: defaults.image,
              onChanged: onImageDefaultsChanged,
            ),
            const SizedBox(height: AppSpacing.md),
            VideoDefaultsSection(
              defaults: defaults.video,
              onChanged: onVideoDefaultsChanged,
            ),
            const SizedBox(height: AppSpacing.md),
            BatchDefaultsSection(
              defaults: defaults.batch,
              onChanged: onBatchDefaultsChanged,
            ),
            const SizedBox(height: AppSpacing.md),
            StoragePrivacySection(
              filenameSuffix: defaults.filenameSuffix,
              onSaveSuffix: onSaveSuffix,
              storageState: storageState,
              onClearCache: onClearCache,
              onClearHistory: onClearHistory,
              onResetAll: onResetAll,
            ),
            const SizedBox(height: AppSpacing.md),
            AboutSection(
              versionState: versionState,
              onOpenPrivacyPolicy: onOpenPrivacyPolicy,
              onOpenLicenses: onOpenLicenses,
            ),
          ],
        ),
      ),
    );
  }
}
