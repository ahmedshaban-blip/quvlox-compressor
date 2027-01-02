import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/routes.dart';
import '../../../../core/preferences/default_compression_preferences.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../history/presentation/logic/history_cubit.dart';
import '../../../history/presentation/logic/history_state.dart';
import '../../domain/entities/app_language.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../logic/app_version_cubit.dart';
import '../logic/language_cubit.dart';
import '../logic/preferences_cubit.dart';
import '../logic/storage_settings_cubit.dart';
import '../logic/theme_cubit.dart';
import '../widgets/confirm_action_dialog.dart';
import '../widgets/settings_body.dart';

/// Composition root for the six-section offline Settings screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<StorageSettingsCubit>(
          create: (_) => getIt<StorageSettingsCubit>()..loadCacheSize(),
        ),
        BlocProvider<AppVersionCubit>(
          create: (_) => getIt<AppVersionCubit>()..load(),
        ),
      ],
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return BlocListener<StorageSettingsCubit, StorageSettingsState>(
      listenWhen: (StorageSettingsState prev, StorageSettingsState next) =>
          prev.feedbackVersion != next.feedbackVersion && next.feedback != null,
      listener: (BuildContext context, StorageSettingsState state) {
        final String message = switch (state.feedback!) {
          StorageFeedback.cacheCleared => l10n.settingsCacheCleared,
          StorageFeedback.cacheAlreadyEmpty => l10n.settingsCacheAlreadyEmpty,
          StorageFeedback.historyCleared => l10n.settingsHistoryCleared,
          StorageFeedback.historyAlreadyEmpty =>
            l10n.settingsHistoryAlreadyEmpty,
          StorageFeedback.resetDone => l10n.settingsResetAllDone,
          StorageFeedback.error => l10n.settingsStorageError,
        };
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.background,
          surfaceTintColor: colors.background,
          foregroundColor: colors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            l10n.navSettings,
            style: AppTypography.title.copyWith(color: colors.textPrimary),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1),
          ),
        ),
        body: SafeArea(
          child: SettingsBody(
            themeMode: context.select((ThemeCubit c) => c.state),
            language: context.select((LanguageCubit c) => c.state),
            defaults: context.select((PreferencesCubit c) => c.state),
            storageState: context.select((StorageSettingsCubit c) => c.state),
            versionState: context.select((AppVersionCubit c) => c.state),
            onThemeChanged: (AppThemeMode m) =>
                context.read<ThemeCubit>().use(m),
            onLanguageChanged: (AppLanguage l) =>
                context.read<LanguageCubit>().use(l),
            onImageDefaultsChanged: (DefaultImagePreferences d) =>
                context.read<PreferencesCubit>().updateImageDefaults(d),
            onVideoDefaultsChanged: (DefaultVideoPreferences d) =>
                context.read<PreferencesCubit>().updateVideoDefaults(d),
            onBatchDefaultsChanged: (DefaultBatchPreferences d) =>
                context.read<PreferencesCubit>().updateBatchDefaults(d),
            onSaveSuffix: (String raw) =>
                context.read<PreferencesCubit>().updateFilenameSuffix(raw),
            onClearCache: () =>
                context.read<StorageSettingsCubit>().clearCache(),
            onClearHistory: () => _confirmClearHistory(context, l10n),
            onResetAll: () => _confirmResetAll(context, l10n),
            onOpenPrivacyPolicy: () =>
                Navigator.of(context).pushNamed(AppRoutes.privacyPolicy),
            onOpenLicenses: (String? version) => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
              applicationVersion: version,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmClearHistory(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final bool confirmed = await ConfirmActionDialog.show(
      context,
      title: l10n.settingsClearHistoryTitle,
      body: l10n.settingsClearHistoryBody,
      confirmLabel: l10n.settingsConfirmAction,
    );
    if (!confirmed || !context.mounted) return;
    final HistoryCubit history = context.read<HistoryCubit>();
    final bool wasEmpty = switch (history.state) {
      HistoryReady(:final entries) => entries.isEmpty,
      _ => false,
    };
    await history.clear();
    if (!context.mounted) return;
    context.read<StorageSettingsCubit>().notifyHistoryCleared(
      wasEmpty: wasEmpty,
    );
  }

  Future<void> _confirmResetAll(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final bool confirmed = await ConfirmActionDialog.show(
      context,
      title: l10n.settingsResetAllTitle,
      body: l10n.settingsResetAllBody,
      confirmLabel: l10n.settingsConfirmAction,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<PreferencesCubit>().resetAll();
    if (!context.mounted) return;
    context.read<ThemeCubit>().use(AppThemeMode.light);
    context.read<LanguageCubit>().use(AppLanguage.arabic);
    context.read<StorageSettingsCubit>().notifyResetDone();
  }
}
