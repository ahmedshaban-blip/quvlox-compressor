import 'package:get_it/get_it.dart';

import '../../features/settings/presentation/logic/theme_cubit.dart';

/// The one place a dependency is registered.
///
/// Cubits are factories, so each screen gets its own instance; services and
/// repositories (from P1 on) are lazy singletons.
final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt.registerFactory<ThemeCubit>(ThemeCubit.new);
}
