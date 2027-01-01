import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../domain/entities/media_pick_failure.dart';
import '../domain/entities/picked_media.dart';
import '../domain/services/media_picker.dart';

/// Picks images with the platform's own picker or file dialog.
///
/// On Android and iOS this is the system picker, which is why the app asks for
/// no photo-library permission at all: the user hands over the one file they
/// chose and nothing else.
class FilePickerMediaPicker implements MediaPicker {
  const FilePickerMediaPicker();

  @override
  Future<PickedMedia?> pickImage() => _pick(FileType.image);

  @override
  Future<PickedMedia?> pickVideo() => _pick(FileType.video);

  @override
  Future<List<PickedMedia>> pickImages() async {
    // The platform picker decides whether the user may select several; the
    // call returns however many they chose.
    final List<PlatformFile> files = await FilePicker.pickFiles(
      type: FileType.image,
    );
    final List<PickedMedia> picked = <PickedMedia>[];
    for (final PlatformFile file in files) {
      final Uint8List bytes = await file.readAsBytes();
      picked.add(
        PickedMedia(fileName: file.name, bytes: bytes, path: file.path),
      );
    }
    return picked;
  }

  Future<PickedMedia?> _pick(FileType type) async {
    final List<PlatformFile> files = await FilePicker.pickFiles(type: type);
    if (files.isEmpty) return null;

    final PlatformFile file = files.first;
    try {
      final Uint8List bytes = await file.readAsBytes();
      return PickedMedia(fileName: file.name, bytes: bytes, path: file.path);
    } on Object catch (error) {
      throw MediaPickFailure(MediaPickFailureCode.unreadable, detail: '$error');
    }
  }
}
