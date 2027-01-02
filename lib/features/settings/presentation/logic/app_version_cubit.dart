import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_version_info.dart';
import '../../domain/services/app_version_reader.dart';

sealed class AppVersionState extends Equatable {
  const AppVersionState();

  @override
  List<Object?> get props => const <Object?>[];
}

final class AppVersionLoading extends AppVersionState {
  const AppVersionLoading();
}

final class AppVersionLoaded extends AppVersionState {
  const AppVersionLoaded(this.info);

  final AppVersionInfo info;

  @override
  List<Object?> get props => <Object?>[info];
}

final class AppVersionUnavailable extends AppVersionState {
  const AppVersionUnavailable();
}

/// Loads release version metadata synchronized from `pubspec.yaml`.
class AppVersionCubit extends Cubit<AppVersionState> {
  AppVersionCubit(this._reader) : super(const AppVersionLoading());

  final AppVersionReader _reader;

  Future<void> load() async {
    try {
      final AppVersionInfo info = await _reader.read();
      if (isClosed) return;
      emit(AppVersionLoaded(info));
    } on Object {
      if (isClosed) return;
      emit(const AppVersionUnavailable());
    }
  }
}
