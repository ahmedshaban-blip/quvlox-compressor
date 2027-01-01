import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/source_image_info.dart';
import 'compress_option_tile.dart';
import 'compress_section_card.dart';
import 'custom_size_fields.dart';

/// How big the result should be in pixels, presented as a balanced 4×2 grid of
/// equal-width choices (no ragged wrap, no horizontal shift on selection).
class ImageSizeControls extends StatelessWidget {
  const ImageSizeControls({
    super.key,
    required this.settings,
    required this.onChanged,
    this.info,
  });

  final ImageCompressionSettings settings;
  final ValueChanged<ImageCompressionSettings> onChanged;
  final SourceImageInfo? info;

  static const List<int> _percentages = <int>[75, 50, 25];
  static const List<int> _caps = <int>[2048, 1280, 720];

  bool get _isCustom =>
      settings.customWidth != null || settings.customHeight != null;

  bool _isUpscale(int cap) {
    final SourceImageInfo? src = info;
    if (src == null) return false;
    final int longest = src.width >= src.height ? src.width : src.height;
    return cap > longest;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool original =
        settings.percent == null && settings.maxDimension == null && !_isCustom;
    final bool anyUpscaleDisabled = _caps.any(_isUpscale);

    return CompressSectionCard(
      title: l10n.maxSizeLabel,
      subtitle: l10n.maxSizeHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: CompressOptionTile(
                  label: l10n.sizeOriginal,
                  selected: original,
                  onTap: () => onChanged(
                    settings.copyWith(
                      clearMaxDimension: true,
                      clearSizeMode: true,
                    ),
                  ),
                ),
              ),
              for (final int percent in _percentages) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: CompressOptionTile(
                    label: isolateLtr('$percent%'),
                    selected: settings.percent == percent,
                    onTap: () => onChanged(
                      settings
                          .copyWith(
                            percent: percent,
                            clearMaxDimension: true,
                            clearSizeMode: true,
                          )
                          .copyWith(percent: percent),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              for (final int cap in _caps) ...<Widget>[
                Expanded(
                  child: CompressOptionTile(
                    label: isolateLtr('$cap px'),
                    selected: settings.maxDimension == cap && !_isCustom,
                    enabled: !_isUpscale(cap),
                    onTap: () => onChanged(
                      settings.copyWith(maxDimension: cap, clearSizeMode: true),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Expanded(
                child: CompressOptionTile(
                  label: l10n.sizeCustom,
                  selected: _isCustom,
                  onTap: () => onChanged(
                    settings
                        .copyWith(clearMaxDimension: true, clearSizeMode: true)
                        .copyWith(
                          customWidth:
                              settings.customWidth ?? info?.width ?? 1280,
                          customHeight:
                              settings.customHeight ?? info?.height ?? 720,
                        ),
                  ),
                ),
              ),
            ],
          ),
          if (anyUpscaleDisabled) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.upscaleHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.colors.textSecondary),
            ),
          ],
          if (_isCustom)
            CustomSizeFields(
              settings: settings,
              info: info,
              onChanged: onChanged,
            ),
        ],
      ),
    );
  }
}
