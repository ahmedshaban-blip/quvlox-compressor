import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'blob_url.dart';
import 'file_controller.dart';
import 'windows_player.dart';

/// One video, with a tap to play or pause.
///
/// The comparison is the point of a compressor: a number is not proof, the
/// picture is. This plays the file the platform can open, from a path on a
/// phone or from bytes on the web.
class VideoSurface extends StatefulWidget {
  const VideoSurface({super.key, this.path, this.bytes, this.height = 160});

  final String? path;
  final Uint8List? bytes;
  final double height;

  @override
  State<VideoSurface> createState() => _VideoSurfaceState();
}

class _VideoSurfaceState extends State<VideoSurface> {
  VideoPlayerController? _controller;
  String? _objectUrl;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final VideoPlayerController controller;
    final String? path = widget.path;
    if (path != null) {
      controller = openFileController(path);
    } else {
      final Uint8List? bytes = widget.bytes;
      if (bytes == null) {
        setState(() => _failed = true);
        return;
      }
      // A blob URL is how the browser is handed bytes it can play.
      final String url = createBlobUrl(bytes);
      _objectUrl = url;
      controller = VideoPlayerController.networkUrl(Uri.parse(url));
    }
    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(true);
      // A file recorded by the browser starts with a black frame, so its
      // poster would be a black box. Open a beat in, where there is a
      // picture; both sides of the comparison move together.
      if (controller.value.duration > const Duration(milliseconds: 400)) {
        await controller.seekTo(const Duration(milliseconds: 120));
      }
      setState(() => _controller = controller);
    } on Object {
      await controller.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    final VideoPlayerController? controller = _controller;
    _controller = null;
    unawaited(controller?.dispose() ?? Future<void>.value());
    final String? url = _objectUrl;
    if (url != null) revokeBlobUrl(url);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String? filePath = widget.path;
    if (filePath != null) {
      final Widget? windows = windowsPlayer(
        path: filePath,
        height: widget.height,
      );
      if (windows != null) return windows;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_failed) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Text(
            l10n.videoPlaybackUnavailable,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.colors.textSecondary),
          ),
        ),
      );
    }
    final VideoPlayerController? controller = _controller;
    if (controller == null) {
      // A still placeholder, not a spinner: the contract asks for no bare
      // spinners, and a spinner would also keep a widget test from settling.
      return Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: context.colors.background,
          borderRadius: BorderRadius.circular(AppRadii.medium),
          border: Border.all(color: context.colors.textSecondary, width: 0.5),
        ),
      );
    }
    return GestureDetector(
      onTap: () {
        if (controller.value.isPlaying) {
          controller.pause();
        } else {
          controller.play();
        }
        setState(() {});
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            AspectRatio(
              aspectRatio: controller.value.aspectRatio == 0
                  ? 16 / 9
                  : controller.value.aspectRatio,
              child: VideoPlayer(controller),
            ),
            if (!controller.value.isPlaying)
              Container(
                decoration: BoxDecoration(
                  color: context.colors.background.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Icon(
                  Icons.play_arrow,
                  color: context.colors.textPrimary,
                  size: 32,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
