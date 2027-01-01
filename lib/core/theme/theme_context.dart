import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'motion_spec.dart';

/// Reads the Quvlox tokens off the current theme.
///
/// A widget asks for `context.colors.primary`, never for a colour literal, so
/// the light and dark themes stay the only place a value is defined.
extension ThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  MotionSpec get motion => Theme.of(this).extension<MotionSpec>()!;
}
