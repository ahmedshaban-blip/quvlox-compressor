import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';

/// The picture itself, so the user sees what they are about to compress and
/// what came out.
class ImagePreview extends StatelessWidget {
  const ImagePreview({super.key, required this.bytes, this.height = 200});

  final Uint8List bytes;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.medium),
      child: Image.memory(
        bytes,
        height: height,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
            const SizedBox(height: AppSpacing.xl),
      ),
    );
  }
}
