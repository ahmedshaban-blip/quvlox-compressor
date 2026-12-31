import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/app_language.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../logic/language_cubit.dart';
import '../logic/theme_cubit.dart';

/// The two choices the app remembers between launches: theme and language.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppThemeMode mode = context.select((ThemeCubit cubit) => cubit.state);
    final AppLanguage language = context.select(
      (LanguageCubit cubit) => cubit.state,
    );
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        surfaceTintColor: context.colors.background,
        title: Text(
          l10n.navSettings,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: context.colors.textPrimary),
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        children: <Widget>[
          SettingRow(
            label: l10n.themeModeLabel,
            child: SegmentedButton<AppThemeMode>(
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
              selected: <AppThemeMode>{mode},
              onSelectionChanged: (Set<AppThemeMode> selection) =>
                  context.read<ThemeCubit>().use(selection.first),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SettingRow(
            label: l10n.languageLabel,
            child: SegmentedButton<AppLanguage>(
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
              onSelectionChanged: (Set<AppLanguage> selection) =>
                  context.read<LanguageCubit>().use(selection.first),
            ),
          ),
        ],
      ),
    );
  }
}

/// One label with its control underneath.
class SettingRow extends StatelessWidget {
  const SettingRow({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    );
  }
}
