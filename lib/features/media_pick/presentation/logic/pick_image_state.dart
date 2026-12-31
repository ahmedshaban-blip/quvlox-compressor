import '../../domain/entities/media_pick_failure.dart';
import '../../domain/entities/picked_media.dart';

/// Where the pick is.
sealed class PickImageState {
  const PickImageState();
}

/// Nothing happening: the button is ready.
class PickImageIdle extends PickImageState {
  const PickImageIdle();
}

/// The system picker is open.
class PickImagePicking extends PickImageState {
  const PickImagePicking();
}

/// A file was chosen and read.
class PickImageReady extends PickImageState {
  const PickImageReady(this.media);

  final PickedMedia media;
}

/// The file was chosen but could not be read.
class PickImageFailed extends PickImageState {
  const PickImageFailed(this.code);

  final MediaPickFailureCode code;
}
