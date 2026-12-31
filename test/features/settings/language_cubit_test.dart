import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/language_cubit.dart';

import '../../support/fake_settings_store.dart';

void main() {
  group('LanguageCubit', () {
    test('starts on the stored language, Arabic when nothing is stored', () {
      expect(LanguageCubit(FakeSettingsStore()).state, AppLanguage.arabic);
      expect(
        LanguageCubit(FakeSettingsStore(language: AppLanguage.english)).state,
        AppLanguage.english,
      );
    });

    test('use() sets the language and writes it down', () async {
      final FakeSettingsStore store = FakeSettingsStore();
      final LanguageCubit cubit = LanguageCubit(store);
      cubit.use(AppLanguage.english);
      expect(cubit.state, AppLanguage.english);
      await Future<void>.delayed(Duration.zero);
      expect(store.language, AppLanguage.english);
    });

    test('an unknown stored code falls back to Arabic', () {
      expect(AppLanguage.fromCode('fr'), AppLanguage.arabic);
      expect(AppLanguage.fromCode(null), AppLanguage.arabic);
      expect(AppLanguage.fromCode('en'), AppLanguage.english);
    });

    test('does not emit after it is closed', () async {
      final LanguageCubit cubit = LanguageCubit(FakeSettingsStore());
      await cubit.close();
      cubit.use(AppLanguage.english);
      expect(cubit.state, AppLanguage.arabic);
    });
  });
}
