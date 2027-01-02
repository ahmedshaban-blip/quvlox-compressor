import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

bool _registered = false;

/// Debug-only VM Service extensions used by flutter-hillclimb to switch theme,
/// locale, and navigate cleanly during screenshot reviews. Zero effect in
/// release builds.
void registerHillclimbDebugExtensions({
  void Function(String mode)? onThemeMode,
  void Function(String code)? onLocale,
  void Function(String route, String? tab)? onNavigate,
  void Function(String route, String? tab)? onResetView,
}) {
  if (!kDebugMode || _registered) return;
  _registered = true;
  if (onThemeMode != null) {
    developer.registerExtension('ext.hillclimb.setTheme', (_, p) async {
      onThemeMode(p['mode'] ?? 'light');
      return developer.ServiceExtensionResponse.result('{"ok":true}');
    });
  }
  if (onLocale != null) {
    developer.registerExtension('ext.hillclimb.setLocale', (_, p) async {
      onLocale(p['code'] ?? 'ar');
      return developer.ServiceExtensionResponse.result('{"ok":true}');
    });
  }
  if (onNavigate != null) {
    developer.registerExtension('ext.hillclimb.navigate', (_, p) async {
      onNavigate(p['route'] ?? '/', p['tab']);
      return developer.ServiceExtensionResponse.result('{"ok":true}');
    });
  }
  if (onResetView != null) {
    developer.registerExtension('ext.hillclimb.resetView', (_, p) async {
      onResetView(p['route'] ?? '/', p['tab']);
      return developer.ServiceExtensionResponse.result('{"ok":true}');
    });
  }
}
