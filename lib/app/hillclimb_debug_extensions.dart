import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

bool _registered = false;

/// Debug-only VM Service extensions used by flutter-hillclimb to switch theme
/// and locale cleanly during screenshot reviews. Zero effect in release builds.
void registerHillclimbDebugExtensions({
  void Function(String mode)? onThemeMode,
  void Function(String code)? onLocale,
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
}
