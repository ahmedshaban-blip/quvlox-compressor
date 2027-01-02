import 'package:equatable/equatable.dart';

/// Total byte size of removable temporary files created by the app.
class CacheSummary extends Equatable {
  const CacheSummary({required this.bytes});

  final int bytes;

  @override
  List<Object?> get props => <Object?>[bytes];
}
