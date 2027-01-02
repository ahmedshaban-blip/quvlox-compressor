import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quvlox_compressor/app/di/injector.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/history/presentation/logic/history_cubit.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_version_info.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/cache_summary.dart';
import 'package:quvlox_compressor/features/settings/domain/services/app_version_reader.dart';
import 'package:quvlox_compressor/features/settings/domain/services/cache_storage_service.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/app_version_cubit.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/language_cubit.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/preferences_cubit.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/storage_settings_cubit.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/theme_cubit.dart';
import 'package:quvlox_compressor/features/settings/presentation/screens/settings_screen.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

import '../../support/fake_history_repository.dart';
import '../../support/fake_settings_store.dart';

class _FakeVersionReader implements AppVersionReader {
  @override
  Future<AppVersionInfo> read() async =>
      const AppVersionInfo(version: '1.0.0', buildNumber: '1');
}

class _FakeCacheService implements CacheStorageService {
  @override
  Future<CacheSummary> measure() async => const CacheSummary(bytes: 1024);

  @override
  Future<CacheSummary> clear() async => const CacheSummary(bytes: 0);
}

void main() {
  setUp(() async {
    await getIt.reset();
    getIt.registerFactory<StorageSettingsCubit>(
      () => StorageSettingsCubit(_FakeCacheService()),
    );
    getIt.registerFactory<AppVersionCubit>(
      () => AppVersionCubit(_FakeVersionReader()),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpSettings(WidgetTester tester, AppLanguage language) async {
    final FakeSettingsStore store = FakeSettingsStore(language: language);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(store)),
          BlocProvider<LanguageCubit>(create: (_) => LanguageCubit(store)),
          BlocProvider<PreferencesCubit>(
            create: (_) => PreferencesCubit(store),
          ),
          BlocProvider<HistoryCubit>(
            create: (_) => HistoryCubit(FakeHistoryRepository())..load(),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(language.code),
          theme: AppTheme.light(),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders all 6 sections and synced version in English', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester, AppLanguage.english);
    expect(find.text('Appearance & language'), findsOneWidget);
    expect(find.text('Image compression defaults'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Video compression defaults'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Video compression defaults'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('1.0.0'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('1.0.0'), findsOneWidget);
  });

  testWidgets('renders Arabic RTL layout cleanly', (WidgetTester tester) async {
    await pumpSettings(tester, AppLanguage.arabic);
    expect(find.text('المظهر واللغة'), findsOneWidget);
    expect(find.text('افتراضيات ضغط الصور'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
