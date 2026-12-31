import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_language.dart';
import '../../domain/repositories/settings_store.dart';

/// Holds the app's language, which decides both the strings and the
/// direction of the whole layout: Arabic is right to left, English is left to
/// right.
///
/// Starts on whatever was stored last launch, so the choice survives a
/// restart; the first launch is Arabic.
class LanguageCubit extends Cubit<AppLanguage> {
  LanguageCubit(this._store) : super(_store.readLanguage());

  final SettingsStore _store;

  void use(AppLanguage language) {
    if (isClosed) return;
    emit(language);
    _store.writeLanguage(language);
  }
}
