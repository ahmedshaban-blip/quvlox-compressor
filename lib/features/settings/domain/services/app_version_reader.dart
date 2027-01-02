import '../entities/app_version_info.dart';

/// Reads the installed app's release version metadata.
abstract interface class AppVersionReader {
  Future<AppVersionInfo> read();
}
