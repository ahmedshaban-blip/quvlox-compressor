import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/image_format.dart';
import '../../domain/entities/source_image_info.dart';
import 'compress_section_card.dart';

/// Pre-compression notices: transparency warning when JPEG would flatten alpha,
/// and the metadata privacy switch in a balanced card row.
class ImageOutputNotice extends StatelessWidget {
  const ImageOutputNotice({
    super.key,
    required this.info,
    required this.settings,
    required this.onChanged,
  });

  final SourceImageInfo? info;
  final ImageCompressionSettings settings;
  final ValueChanged<ImageCompressionSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool flattens =
        (info?.hasAlpha ?? false) && settings.format == ImageFormat.jpeg;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (flattens) ...<Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(AppRadii.medium),
              border: Border.all(color: context.colors.warning),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.warning_amber_outlined,
                  size: 20,
                  color: context.colors.warning,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.transparencyWarning,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        CompressSectionCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      l10n.keepMetadataLabel,
                      style: textTheme.titleSmall?.copyWith(
                        color: context.colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.keepMetadataHint,
                      style: textTheme.bodySmall?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Switch(
                value: settings.keepMetadata,
                onChanged: (bool value) =>
                    onChanged(settings.copyWith(keepMetadata: value)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
