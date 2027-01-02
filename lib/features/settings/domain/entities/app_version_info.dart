import 'package:equatable/equatable.dart';

/// Read-only release version metadata synchronized from `pubspec.yaml` at build
/// time.
class AppVersionInfo extends Equatable {
  const AppVersionInfo({required this.version, required this.buildNumber});

  final String version;
  final String buildNumber;

  String get formatted => version;

  @override
  List<Object?> get props => <Object?>[version, buildNumber];
}
