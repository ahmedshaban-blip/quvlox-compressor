import 'package:material_ui/material_ui.dart';

import '../features/settings/presentation/screens/settings_screen.dart';
import 'shell/app_shell_screen.dart';

/// Every route the app has, in one table.
abstract final class AppRoutes {
  static const String home = '/';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.settings:
        return MaterialPageRoute<void>(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );
      case home:
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const AppShellScreen(),
          settings: settings,
        );
    }
  }
}
