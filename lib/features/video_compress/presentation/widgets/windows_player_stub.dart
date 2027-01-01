import 'package:material_ui/material_ui.dart';

/// Windows is the only platform without a player in `video_player`, so the
/// libmpv surface is only compiled where it is used.
Widget? windowsPlayer({required String path, double height = 160}) => null;
