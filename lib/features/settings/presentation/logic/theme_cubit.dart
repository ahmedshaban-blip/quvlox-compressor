import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/settings_store.dart';

/// Holds the one piece of global UI state: which of the two themes is active.
///
/// Starts on whatever was stored last launch, so the choice survives a
/// restart; the first launch falls back to the light theme.
class ThemeCubit extends Cubit<AppThemeMode> {
  ThemeCubit(this._store) : super(_store.readTheme());

  final SettingsStore _store;

  void use(AppThemeMode mode) {
    if (isClosed) return;
    emit(mode);
    _store.writeTheme(mode);
  }

  void toggle() =>
      use(state == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark);
}
