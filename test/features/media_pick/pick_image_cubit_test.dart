import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/media_pick/domain/entities/media_pick_failure.dart';
import 'package:quvlox_compressor/features/media_pick/presentation/logic/pick_image_cubit.dart';
import 'package:quvlox_compressor/features/media_pick/presentation/logic/pick_image_state.dart';

import '../../support/fake_media_picker.dart';

void main() {
  test('starts idle', () {
    expect(PickImageCubit(FakeMediaPicker()).state, isA<PickImageIdle>());
  });

  test('a chosen file comes back ready, with its bytes', () async {
    final PickImageCubit cubit = PickImageCubit(
      FakeMediaPicker(media: pickedMedia(Uint8List(64))),
    );
    await cubit.pick();

    final PickImageReady ready = cubit.state as PickImageReady;
    expect(ready.media.byteSize, 64);
    expect(ready.media.fileName, 'photo.png');
  });

  test('cancelling goes back to idle, not to an error', () async {
    final FakeMediaPicker picker = FakeMediaPicker();
    final PickImageCubit cubit = PickImageCubit(picker);
    await cubit.pick();

    expect(picker.calls, 1);
    expect(cubit.state, isA<PickImageIdle>());
  });

  test('a file that cannot be read fails with a code', () async {
    final PickImageCubit cubit = PickImageCubit(
      FakeMediaPicker(
        failure: const MediaPickFailure(MediaPickFailureCode.unreadable),
      ),
    );
    await cubit.pick();

    final PickImageFailed failed = cubit.state as PickImageFailed;
    expect(failed.code, MediaPickFailureCode.unreadable);
  });

  test('clear returns to idle', () async {
    final PickImageCubit cubit = PickImageCubit(
      FakeMediaPicker(media: pickedMedia(Uint8List(8))),
    );
    await cubit.pick();
    cubit.clear();
    expect(cubit.state, isA<PickImageIdle>());
  });

  test('nothing is emitted after the cubit is closed', () async {
    final PickImageCubit cubit = PickImageCubit(FakeMediaPicker());
    await cubit.close();
    await cubit.pick();
    expect(cubit.state, isA<PickImageIdle>());
  });
}
