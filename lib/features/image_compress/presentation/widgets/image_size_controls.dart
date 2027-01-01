import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/image_compression_settings.dart';

/// How big the result should be: the original, a percentage of it, one of the
/// usual longest sides, or an exact width and height.
class ImageSizeControls extends StatelessWidget {
  const ImageSizeControls({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final ImageCompressionSettings settings;
  final ValueChanged<ImageCompressionSettings> onChanged;

  static const List<int> _percentages = <int>[75, 50, 25];
  static const List<int> _caps = <int>[2048, 1280, 720];

  bool get _isCustom =>
      settings.customWidth != null || settings.customHeight != null;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle? label = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.colors.textSecondary);
    final bool original =
        settings.percent == null && settings.maxDimension == null && !_isCustom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.maxSizeLabel, style: label),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            ChoiceChip(
              label: Text(l10n.sizeOriginal),
              selected: original,
              onSelected: (_) => onChanged(
                settings.copyWith(clearMaxDimension: true, clearSizeMode: true),
              ),
            ),
            for (final int percent in _percentages)
              ChoiceChip(
                label: Text('$percent%'),
                selected: settings.percent == percent,
                onSelected: (_) => onChanged(
                  settings.copyWith(percent: percent, clearMaxDimension: true),
                ),
              ),
            for (final int cap in _caps)
              ChoiceChip(
                label: Text('$cap px'),
                selected: settings.maxDimension == cap && !_isCustom,
                onSelected: (_) => onChanged(
                  settings.copyWith(maxDimension: cap, clearSizeMode: true),
                ),
              ),
            ChoiceChip(
              label: Text(l10n.sizeCustom),
              selected: _isCustom,
              onSelected: (_) => onChanged(
                settings.copyWith(
                  clearMaxDimension: true,
                  customWidth: settings.customWidth ?? 1280,
                ),
              ),
            ),
          ],
        ),
        if (_isCustom) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: _SizeField(
                  label: l10n.sizeWidthLabel,
                  value: settings.customWidth,
                  onChanged: (int? value) =>
                      onChanged(settings.copyWith(customWidth: value)),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _SizeField(
                  label: l10n.sizeHeightLabel,
                  value: settings.customHeight,
                  onChanged: (int? value) =>
                      onChanged(settings.copyWith(customHeight: value)),
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: settings.lockAspect,
            onChanged: (bool value) =>
                onChanged(settings.copyWith(lockAspect: value)),
            title: Text(l10n.sizeLockAspect, style: label),
          ),
        ],
      ],
    );
  }
}

/// One number, typed. Empty means "work it out from the other side".
class _SizeField extends StatelessWidget {
  const _SizeField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value?.toString() ?? '',
      keyboardType: TextInputType.number,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(labelText: label, isDense: true),
      onChanged: (String text) {
        final int? parsed = int.tryParse(text.trim());
        onChanged(parsed == null || parsed <= 0 ? null : parsed);
      },
    );
  }
}
