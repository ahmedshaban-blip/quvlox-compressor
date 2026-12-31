import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/entities/compressed_video.dart';
import '../domain/entities/video_compression_settings.dart';
import '../domain/entities/video_info.dart';
import '../domain/entities/video_preset.dart';
import '../domain/entities/video_source.dart';
import '../domain/services/video_compressor.dart';
import '../domain/services/video_probe.dart';
import 'ffmpeg_parsing.dart';

/// The desktop video engine: the FFmpeg build that ships next to the app.
///
/// Windows has no Flutter-side encoder worth shipping, and the plan allows the
/// LGPL FFmpeg build on Windows only. It is invoked as a process, so nothing
/// is linked in and the app itself stays small; the binaries sit beside the
/// executable and are found by name.
class FfmpegVideoEngine implements VideoProbe, VideoCompressor {
  FfmpegVideoEngine({String? ffmpeg, String? ffprobe})
    : ffmpeg = ffmpeg ?? _binary('ffmpeg'),
      ffprobe = ffprobe ?? _binary('ffprobe');

  /// The binaries ship beside the app's own executable; a development machine
  /// that has them on the path falls back to the name.
  final String ffmpeg;
  final String ffprobe;

  static String _binary(String name) {
    final String exe = Platform.resolvedExecutable;
    final int cut = exe.lastIndexOf(Platform.pathSeparator);
    if (cut > 0) {
      final String dir = exe.substring(0, cut);
      final String file =
          '$dir${Platform.pathSeparator}$name'
          '${Platform.isWindows ? '.exe' : ''}';
      if (File(file).existsSync()) return file;
    }
    return name;
  }

  Process? _running;
  bool _cancelled = false;

  @override
  Future<VideoInfo> probe(VideoSource source) async {
    final String? path = source.path;
    if (path == null) {
      throw const VideoFailure(VideoFailureCode.unreadable);
    }
    try {
      final ProcessResult result = await Process.run(ffprobe, <String>[
        '-v',
        'quiet',
        '-print_format',
        'json',
        '-show_format',
        '-show_streams',
        path,
      ]);
      if (result.exitCode != 0) {
        throw const VideoFailure(VideoFailureCode.unreadable);
      }
      final VideoInfo? info = parseFfprobeJson('${result.stdout}');
      if (info == null) {
        throw const VideoFailure(VideoFailureCode.unsupported);
      }
      return info;
    } on ProcessException catch (error) {
      throw VideoFailure(VideoFailureCode.engineMissing, detail: error.message);
    }
  }

  @override
  Future<CompressedVideo> compress({
    required VideoSource source,
    required VideoCompressionSettings settings,
    required VideoInfo info,
    required void Function(double progress) onProgress,
  }) async {
    final String? path = source.path;
    if (path == null) {
      throw const VideoFailure(VideoFailureCode.unreadable);
    }
    final File input = File(path);
    if (!input.existsSync()) {
      throw const VideoFailure(VideoFailureCode.unreadable);
    }
    final String output = _outputPath(input);

    _cancelled = false;
    final Process process;
    try {
      process = await Process.start(ffmpeg, <String>[
        '-y',
        '-i',
        path,
        ..._videoArguments(settings, info),
        '-progress',
        'pipe:1',
        '-nostats',
        output,
      ]);
    } on ProcessException catch (error) {
      throw VideoFailure(VideoFailureCode.engineMissing, detail: error.message);
    }
    _running = process;
    // A cancel can arrive while the process is still starting: it must not be
    // lost, or the user's Stop would leave a long encode running to the end.
    if (_cancelled) process.kill(ProcessSignal.sigkill);

    final Completer<void> done = Completer<void>();
    process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((String line) {
          final double? progress = parseProgressLine(line, info.duration);
          if (progress != null) onProgress(progress);
        });
    // Drain stderr so a full buffer cannot stall the encode.
    process.stderr.drain<void>();
    final int exitCode = await process.exitCode;
    _running = null;
    if (!done.isCompleted) done.complete();

    if (exitCode != 0) {
      final File out = File(output);
      if (out.existsSync()) out.deleteSync();
      // A killed process is a cancel, not a failure: the screen returns to its
      // settings rather than showing an error the user did not cause.
      if (_cancelled) throw const VideoCompressionCancelled();
      throw const VideoFailure(VideoFailureCode.failed);
    }

    final File file = File(output);
    if (!file.existsSync()) {
      throw const VideoFailure(VideoFailureCode.failed);
    }
    final VideoInfo produced = await probe(
      VideoSource(fileName: file.uri.pathSegments.last, path: output),
    );
    return CompressedVideo(
      byteSize: file.lengthSync(),
      originalByteSize: input.lengthSync(),
      width: produced.width,
      height: produced.height,
      path: output,
    );
  }

  /// The codec arguments: H.264 with the bitrate the preset asks for, the cap
  /// as a scale filter, and audio either copied at a modest bitrate or dropped.
  List<String> _videoArguments(
    VideoCompressionSettings settings,
    VideoInfo info,
  ) {
    final int? cap =
        settings.customMaxDimension ?? settings.preset.maxDimension;
    final int bitrate =
        settings.customVideoBitrate ?? settings.preset.targetBitrate(info);
    return <String>[
      '-c:v',
      'libx264',
      '-preset',
      'medium',
      '-b:v',
      '${(bitrate / 1000).round()}k',
      if (cap != null) '-vf' else '-vf',
      if (cap != null)
        'scale=min(iw\\,$cap):min(ih\\,$cap):force_original_aspect_ratio=decrease'
      else
        'scale=iw:ih',
      if (settings.removeAudio) ...<String>['-an'] else ...<String>[
        '-c:a',
        'aac',
        '-b:a',
        '${(VideoPreset.audioBitrate / 1000).round()}k',
      ],
      '-movflags',
      '+faststart',
    ];
  }

  String _outputPath(File input) {
    final String name = input.uri.pathSegments.last;
    final int dot = name.lastIndexOf('.');
    final String base = dot > 0 ? name.substring(0, dot) : name;
    final Directory dir = input.parent;
    return '${dir.path}${Platform.pathSeparator}$base-compressed.mp4';
  }

  @override
  Future<void> cancel() async {
    _cancelled = true;
    _running?.kill(ProcessSignal.sigkill);
    _running = null;
  }
}
