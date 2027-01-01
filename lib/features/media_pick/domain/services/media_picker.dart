import '../entities/picked_media.dart';

/// Asks the user for a file.
///
/// Cancelling is a normal answer, so it comes back as null rather than as an
/// error the caller has to catch.
abstract interface class MediaPicker {
  Future<PickedMedia?> pickImage();

  Future<PickedMedia?> pickVideo();

  /// Several images at once, for a batch. Cancelling comes back empty.
  Future<List<PickedMedia>> pickImages();
}
