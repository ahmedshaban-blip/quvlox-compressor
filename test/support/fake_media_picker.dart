import 'dart:typed_data';

import 'package:quvlox_compressor/features/media_pick/domain/entities/media_pick_failure.dart';
import 'package:quvlox_compressor/features/media_pick/domain/entities/picked_media.dart';
import 'package:quvlox_compressor/features/media_pick/domain/services/media_picker.dart';

/// A picker that answers however the test needs it to.
class FakeMediaPicker implements MediaPicker {
  FakeMediaPicker({
    this.media,
    this.failure,
    this.imageResults,
    this.videoResults,
  });

  final PickedMedia? media;
  final MediaPickFailure? failure;
  final List<Object?>? imageResults;
  final List<Object?>? videoResults;
  int calls = 0;
  int imageCalls = 0;
  int videoCalls = 0;

  Object? _next(List<Object?>? results, int index) =>
      results == null || index >= results.length ? media : results[index];

  PickedMedia? _resolve(Object? response) {
    if (response == null) return null;
    if (response is MediaPickFailure) throw response;
    if (response is PickedMedia) return response;
    throw StateError('Unexpected fake picker response');
  }

  @override
  Future<PickedMedia?> pickImage() async {
    calls++;
    final Object? response = _next(imageResults, imageCalls++);
    if (failure != null) throw failure!;
    return _resolve(response);
  }

  @override
  Future<List<PickedMedia>> pickImages() async {
    calls++;
    if (failure != null) throw failure!;
    final PickedMedia? single = media;
    return single == null ? <PickedMedia>[] : <PickedMedia>[single, single];
  }

  @override
  Future<PickedMedia?> pickVideo() async {
    calls++;
    final Object? response = _next(videoResults, videoCalls++);
    if (failure != null) throw failure!;
    return _resolve(response);
  }
}

/// A picked file built from bytes the test controls.
PickedMedia pickedMedia(Uint8List bytes, {String name = 'photo.png'}) =>
    PickedMedia(fileName: name, bytes: bytes);
