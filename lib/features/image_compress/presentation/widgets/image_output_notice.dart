import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/image_format.dart';
import '../../domain/entities/source_image_info.dart';

/// The two things a person should be told before the file is written: that
/// JPEG will flatten a transparent picture, and whether their location and
/// other metadata travel with the result.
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
    final TextStyle? body = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.colors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (flattens)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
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
                    style: body?.copyWith(color: context.colors.warning),
                  ),
                ),
              ],
            ),
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: settings.keepMetadata,
          onChanged: (bool value) =>
              onChanged(settings.copyWith(keepMetadata: value)),
          title: Text(l10n.keepMetadataLabel, style: body),
          subtitle: Text(l10n.keepMetadataHint, style: body),
        ),
      ],
    );
  }
}
