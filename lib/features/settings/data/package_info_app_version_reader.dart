import 'package:package_info_plus/package_info_plus.dart';

import '../domain/entities/app_version_info.dart';
import '../domain/services/app_version_reader.dart';

/// Reads version and build number written automatically by Flutter from
/// `pubspec.yaml` into the platform build metadata.
class PackageInfoAppVersionReader implements AppVersionReader {
  const PackageInfoAppVersionReader();

  @override
  Future<AppVersionInfo> read() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    return AppVersionInfo(version: info.version, buildNumber: info.buildNumber);
  }
}
