import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/image_format.dart';
import 'compress_option_tile.dart';
import 'compress_section_card.dart';

/// Output format selector as a balanced 2×2 grid so every label (including
/// "Same as original" / "نفس الأصل") fits cleanly without truncation even at
/// larger font scales.
class FormatChoiceRow extends StatelessWidget {
  const FormatChoiceRow({
    super.key,
    required this.format,
    required this.onChanged,
  });

  final ImageFormat format;
  final ValueChanged<ImageFormat> onChanged;

  String _hintFor(AppLocalizations l10n, ImageFormat value) => switch (value) {
    ImageFormat.jpeg => l10n.formatHintJpeg,
    ImageFormat.png => l10n.formatHintPng,
    ImageFormat.webp => l10n.formatHintWebp,
    ImageFormat.sameAsOriginal => l10n.formatHintSame,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return CompressSectionCard(
      title: l10n.formatLabel,
      subtitle: _hintFor(l10n, format),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: CompressOptionTile(
                  label: 'JPEG',
                  selected: format == ImageFormat.jpeg,
                  onTap: () => onChanged(ImageFormat.jpeg),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: CompressOptionTile(
                  label: 'PNG',
                  selected: format == ImageFormat.png,
                  onTap: () => onChanged(ImageFormat.png),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              Expanded(
                child: CompressOptionTile(
                  label: 'WebP',
                  selected: format == ImageFormat.webp,
                  onTap: () => onChanged(ImageFormat.webp),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: CompressOptionTile(
                  label: l10n.formatSameAsOriginal,
                  selected: format == ImageFormat.sameAsOriginal,
                  onTap: () => onChanged(ImageFormat.sameAsOriginal),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
