import 'package:material_ui/material_ui.dart';

import 'shell/app_shell_screen.dart';

/// Every route the app has, in one table.
abstract final class AppRoutes {
  static const String home = '/';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute<void>(
          builder: (_) => const AppShellScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const AppShellScreen(),
          settings: settings,
        );
    }
  }
}
