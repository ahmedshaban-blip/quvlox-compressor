import 'dart:io';

import 'package:media_kit/media_kit.dart';

/// Starts libmpv on the one platform that needs it.
///
/// `video_player` has no Windows implementation, so the before/after
/// comparison there is played by libmpv through `media_kit`. On every other
/// platform this does nothing.
void ensureDesktopPlayer() {
  if (Platform.isWindows) MediaKit.ensureInitialized();
}
