import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/image_format.dart';

/// Centered, calm progress state showing what is being compressed, the target
/// settings, a single-tone rounded progress bar, and an explicit cancel button.
class CompressingView extends StatelessWidget {
  const CompressingView({super.key, this.source, this.settings, this.onCancel});

  final CompressionSource? source;
  final ImageCompressionSettings? settings;
  final VoidCallback? onCancel;

  String _formatLabel(AppLocalizations l10n, ImageFormat format) =>
      switch (format) {
        ImageFormat.jpeg => 'JPEG',
        ImageFormat.png => 'PNG',
        ImageFormat.webp => 'WebP',
        ImageFormat.sameAsOriginal => l10n.formatSameAsOriginal,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final CompressionSource? file = source;
    final ImageCompressionSettings? opts = settings;

    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            children: <Widget>[
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: context.colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppRadii.large),
                  border: Border.all(color: context.colors.borderSubtle),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _PreviewBadge(source: file),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.compressing,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        color: context.colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.compressingHint,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.small),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        color: context.colors.primary,
                        backgroundColor: context.colors.disabledBackground,
                      ),
                    ),
                    if (file != null || opts != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          if (file != null)
                            _MetaPill(
                              label: isolateLtr(formatByteSize(file.byteSize)),
                            ),
                          if (opts != null) ...<Widget>[
                            _MetaPill(label: _formatLabel(l10n, opts.format)),
                            _MetaPill(label: isolateLtr('${opts.quality}%')),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Spacer(),
              if (onCancel != null) ...<Widget>[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.medium),
                      ),
                      side: BorderSide(color: context.colors.borderSubtle),
                      foregroundColor: context.colors.textPrimary,
                    ),
                    child: Text(l10n.compressCancel),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewBadge extends StatelessWidget {
  const _PreviewBadge({required this.source});

  final CompressionSource? source;

  @override
  Widget build(BuildContext context) {
    final CompressionSource? file = source;
    return Container(
      width: 96,
      height: 96,
      padding: const EdgeInsetsDirectional.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(color: context.colors.borderSubtle),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        child: file != null
            ? Image.memory(
                file.bytes,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => Icon(
                  Icons.image_outlined,
                  size: 36,
                  color: context.colors.primary,
                ),
              )
            : Icon(
                Icons.compress_outlined,
                size: 36,
                color: context.colors.primary,
              ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.small),
        border: Border.all(color: context.colors.borderSubtle),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: context.colors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
