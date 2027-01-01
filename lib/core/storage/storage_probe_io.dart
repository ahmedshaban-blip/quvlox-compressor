import 'package:disk_space_plus/disk_space_plus.dart';

/// How much room is left on the device, in bytes, or null when the platform
/// will not say.
Future<int?> freeBytes() async {
  try {
    final double? megabytes = await DiskSpacePlus().getFreeDiskSpace;
    if (megabytes == null) return null;
    return (megabytes * 1024 * 1024).round();
  } on Object {
    // A platform that will not answer is not a reason to refuse to compress:
    // the engine still fails honestly if the disk really is full.
    return null;
  }
}
