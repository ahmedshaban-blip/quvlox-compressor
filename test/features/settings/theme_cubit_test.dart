import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_theme_mode.dart';
import 'package:quvlox_compressor/features/settings/presentation/logic/theme_cubit.dart';

void main() {
  group('ThemeCubit', () {
    test('starts on the light theme', () {
      expect(ThemeCubit().state, AppThemeMode.light);
    });

    test('toggles between the two themes and never a third', () {
      final ThemeCubit cubit = ThemeCubit();
      cubit.toggle();
      expect(cubit.state, AppThemeMode.dark);
      cubit.toggle();
      expect(cubit.state, AppThemeMode.light);
    });

    test('use() sets the mode it is given', () {
      final ThemeCubit cubit = ThemeCubit();
      cubit.use(AppThemeMode.dark);
      expect(cubit.state, AppThemeMode.dark);
    });

    test('does not emit after it is closed', () async {
      final ThemeCubit cubit = ThemeCubit();
      await cubit.close();
      cubit.toggle();
      expect(cubit.state, AppThemeMode.light);
    });
  });
}
