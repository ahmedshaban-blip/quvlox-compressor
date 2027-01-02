import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resize_options.dart';
import '../../domain/entities/resize_source_info.dart';

/// Live fit preview and clear warning when a requested size would upscale.
class ResizeLivePreviewCard extends StatelessWidget {
  const ResizeLivePreviewCard({
    super.key,
    required this.bytes,
    required this.info,
    required this.options,
    required this.hasUpscaleWarning,
    required this.onClamp,
    required this.onAllowUpscale,
  });

  final Uint8List bytes;
  final ResizeSourceInfo info;
  final ResizeOptions options;
  final bool hasUpscaleWarning;
  final VoidCallback onClamp;
  final VoidCallback onAllowUpscale;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double ratio = options.targetWidth > 0 && options.targetHeight > 0
        ? options.targetWidth / options.targetHeight
        : info.width / info.height;
    final BoxFit fit = switch (options.fitMode) {
      ResizeFitMode.crop => BoxFit.cover,
      ResizeFitMode.pad => BoxFit.contain,
      ResizeFitMode.stretch => BoxFit.fill,
    };
    final Color padColor = switch (options.padBackground) {
      ResizePadBackground.white => context.colors.imagePadWhite,
      ResizePadBackground.black => context.colors.imagePadBlack,
      ResizePadBackground.transparent => context.colors.background,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l10n.resizePreview, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: AspectRatio(
              aspectRatio: ratio.clamp(0.2, 5).toDouble(),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.medium),
                child: ColoredBox(
                  color: options.fitMode == ResizeFitMode.pad
                      ? padColor
                      : context.colors.surface,
                  child: Image.memory(bytes, fit: fit),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          ltrTarget(options.targetWidth, options.targetHeight),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        if (hasUpscaleWarning) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: context.colors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadii.medium),
              border: Border.all(
                color: context.colors.warning.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l10n.resizeUpscaleWarning,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.colors.warning,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: onClamp,
                      child: Text(l10n.resizeClampAction),
                    ),
                    TextButton(
                      onPressed: onAllowUpscale,
                      child: Text(l10n.resizeAllowUpscaleAction),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String ltrTarget(int width, int height) => isolateLtr('$width × $height');
}
