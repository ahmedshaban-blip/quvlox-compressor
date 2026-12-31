import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_theme_mode.dart';

/// Holds the one piece of global UI state: which of the two themes is active.
class ThemeCubit extends Cubit<AppThemeMode> {
  ThemeCubit() : super(AppThemeMode.light);

  void use(AppThemeMode mode) {
    if (isClosed) return;
    emit(mode);
  }

  void toggle() {
    if (isClosed) return;
    emit(state == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark);
  }
}
