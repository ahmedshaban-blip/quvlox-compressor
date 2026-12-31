import 'package:equatable/equatable.dart';

/// One compression that happened, kept so the user can see what they did.
class HistoryEntry extends Equatable {
  const HistoryEntry({
    required this.fileName,
    required this.originalBytes,
    required this.resultBytes,
    required this.width,
    required this.height,
    required this.createdAt,
  });

  final String fileName;
  final int originalBytes;
  final int resultBytes;
  final int width;
  final int height;
  final DateTime createdAt;

  int get savedBytes => originalBytes - resultBytes;

  double get savedFraction =>
      originalBytes == 0 ? 0 : savedBytes / originalBytes;

  Map<String, Object?> toJson() => <String, Object?>{
    'fileName': fileName,
    'originalBytes': originalBytes,
    'resultBytes': resultBytes,
    'width': width,
    'height': height,
    'createdAt': createdAt.toIso8601String(),
  };

  static HistoryEntry? fromJson(Map<String, Object?> json) {
    final Object? created = json['createdAt'];
    if (created is! String) return null;
    final DateTime? at = DateTime.tryParse(created);
    if (at == null) return null;
    return HistoryEntry(
      fileName: json['fileName'] as String? ?? '',
      originalBytes: (json['originalBytes'] as num?)?.toInt() ?? 0,
      resultBytes: (json['resultBytes'] as num?)?.toInt() ?? 0,
      width: (json['width'] as num?)?.toInt() ?? 0,
      height: (json['height'] as num?)?.toInt() ?? 0,
      createdAt: at,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    fileName,
    originalBytes,
    resultBytes,
    width,
    height,
    createdAt,
  ];
}
