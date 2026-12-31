import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/media_pick_failure.dart';
import '../../domain/entities/picked_media.dart';
import '../../domain/services/media_picker.dart';
import 'pick_image_state.dart';

/// Asks for a file and holds the answer.
///
/// Cancelling puts it back to idle, because a cancelled pick is not a failure
/// and must not show an error.
class PickImageCubit extends Cubit<PickImageState> {
  PickImageCubit(this._picker) : super(const PickImageIdle());

  final MediaPicker _picker;

  Future<void> pick() async {
    if (isClosed || state is PickImagePicking) return;
    emit(const PickImagePicking());
    try {
      final PickedMedia? media = await _picker.pickImage();
      if (isClosed) return;
      emit(media == null ? const PickImageIdle() : PickImageReady(media));
    } on MediaPickFailure catch (failure) {
      if (isClosed) return;
      emit(PickImageFailed(failure.code));
    }
  }

  void clear() {
    if (isClosed) return;
    emit(const PickImageIdle());
  }
}
