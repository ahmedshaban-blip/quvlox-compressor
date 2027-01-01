import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/theme/app_radii.dart';

/// One video on Windows, played by libmpv.
///
/// `video_player` has no Windows implementation, and a compressor whose
/// before-and-after comparison cannot play the file is only half a comparison.
/// libmpv is LGPL and ships as a separate dynamic library, so nothing is
/// linked into the app and the licence stays clean.
class WindowsVideoSurface extends StatefulWidget {
  const WindowsVideoSurface({super.key, required this.path, this.height = 160});

  final String path;
  final double height;

  @override
  State<WindowsVideoSurface> createState() => _WindowsVideoSurfaceState();
}

class _WindowsVideoSurfaceState extends State<WindowsVideoSurface> {
  late final Player _player;
  late final VideoController _controller;

  @override
  void initState() {
    super.initState();
    _player = Player();
    _controller = VideoController(_player);
    unawaited(_player.open(Media(widget.path), play: false));
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.medium),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: <Widget>[
            Video(
              controller: _controller,
              controls: NoVideoControls,
              fit: BoxFit.contain,
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _player.playOrPause(),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The player for this platform, or null where the app has its own.
Widget? windowsPlayer({required String path, double height = 160}) {
  if (!Platform.isWindows) return null;
  return WindowsVideoSurface(path: path, height: height);
}
