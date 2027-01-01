import 'dart:typed_data';

import 'package:quvlox_compressor/features/media_pick/domain/entities/media_pick_failure.dart';
import 'package:quvlox_compressor/features/media_pick/domain/entities/picked_media.dart';
import 'package:quvlox_compressor/features/media_pick/domain/services/media_picker.dart';

/// A picker that answers however the test needs it to.
class FakeMediaPicker implements MediaPicker {
  FakeMediaPicker({this.media, this.failure});

  final PickedMedia? media;
  final MediaPickFailure? failure;
  int calls = 0;

  @override
  Future<PickedMedia?> pickImage() async {
    calls++;
    if (failure != null) throw failure!;
    return media;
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
    if (failure != null) throw failure!;
    return media;
  }
}

/// A picked file built from bytes the test controls.
PickedMedia pickedMedia(Uint8List bytes, {String name = 'photo.png'}) =>
    PickedMedia(fileName: name, bytes: bytes);
