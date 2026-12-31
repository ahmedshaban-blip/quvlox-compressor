import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_theme_mode.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/theme_cubit.dart';

import '../../support/fake_settings_store.dart';

void main() {
  group('ThemeCubit', () {
    test('starts on the stored theme, light when nothing is stored', () {
      expect(ThemeCubit(FakeSettingsStore()).state, AppThemeMode.light);
      expect(
        ThemeCubit(FakeSettingsStore(mode: AppThemeMode.dark)).state,
        AppThemeMode.dark,
      );
    });

    test('toggles between the two themes and never a third', () {
      final ThemeCubit cubit = ThemeCubit(FakeSettingsStore());
      cubit.toggle();
      expect(cubit.state, AppThemeMode.dark);
      cubit.toggle();
      expect(cubit.state, AppThemeMode.light);
    });

    test('use() sets the mode it is given and writes it down', () async {
      final FakeSettingsStore store = FakeSettingsStore();
      final ThemeCubit cubit = ThemeCubit(store);
      cubit.use(AppThemeMode.dark);
      expect(cubit.state, AppThemeMode.dark);
      await Future<void>.delayed(Duration.zero);
      expect(store.mode, AppThemeMode.dark);
    });

    test('does not emit after it is closed', () async {
      final ThemeCubit cubit = ThemeCubit(FakeSettingsStore());
      await cubit.close();
      cubit.toggle();
      expect(cubit.state, AppThemeMode.light);
    });
  });
}
