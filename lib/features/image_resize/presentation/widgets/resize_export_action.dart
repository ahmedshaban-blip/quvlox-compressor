import '../../domain/entities/resized_image.dart';

/// Save/share action for one resized result and its chosen file details.
typedef ResizeExportAction = void Function(
  ResizedImage result,
  String fileName,
  String mimeType,
);
