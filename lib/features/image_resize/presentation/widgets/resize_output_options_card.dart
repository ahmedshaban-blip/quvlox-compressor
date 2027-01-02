import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resize_options.dart';
import 'resize_labels.dart';

/// Output encoding, quality and metadata choices.
class ResizeOutputOptionsCard extends StatelessWidget {
  const ResizeOutputOptionsCard({
    super.key,
    required this.options,
    required this.onChanged,
  });

  final ResizeOptions options;
  final ValueChanged<ResizeOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool lossy = options.outputFormat != ResizeOutputFormat.png;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(color: context.colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DropdownButtonFormField<ResizeOutputFormat>(
            value: options.outputFormat,
            decoration: InputDecoration(labelText: l10n.resizeOutputFormat),
            items: <DropdownMenuItem<ResizeOutputFormat>>[
              for (final ResizeOutputFormat format
                  in ResizeOutputFormat.values)
                DropdownMenuItem<ResizeOutputFormat>(
                  value: format,
                  child: Text(resizeFormatLabel(l10n, format)),
                ),
            ],
            onChanged: (ResizeOutputFormat? format) {
              if (format == null) return;
              onChanged(options.copyWith(outputFormat: format));
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              Expanded(child: Text(l10n.resizeQuality)),
              Text(
                isolateLtr(options.quality.toString()),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          Slider(
            min: 1,
            max: 100,
            divisions: 99,
            value: options.quality.clamp(1, 100).toDouble(),
            onChanged: lossy
                ? (double value) => onChanged(
                    options.copyWith(quality: value.round()),
                  )
                : null,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(l10n.resizeAllowUpscale),
            value: options.allowUpscale,
            onChanged: (bool value) => onChanged(
              options.copyWith(allowUpscale: value),
            ),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(l10n.resizeKeepMetadata),
            value: options.keepMetadata,
            onChanged: (bool value) => onChanged(
              options.copyWith(keepMetadata: value),
            ),
          ),
        ],
      ),
    );
  }
}
