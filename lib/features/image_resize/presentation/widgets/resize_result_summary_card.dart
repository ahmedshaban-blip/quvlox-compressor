import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resized_image.dart';
import 'resize_labels.dart';

/// Before-and-after file sizes and output dimensions.
class ResizeResultSummaryCard extends StatelessWidget {
  const ResizeResultSummaryCard({super.key, required this.result});

  final ResizedImage result;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(color: context.colors.borderSubtle),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _SizeCell(
                  label: l10n.beforeLabel,
                  value: formatByteSize(result.originalByteSize),
                  alignment: CrossAxisAlignment.start,
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: context.colors.textSecondary,
              ),
              Expanded(
                child: _SizeCell(
                  label: l10n.afterLabel,
                  value: formatByteSize(result.byteSize),
                  alignment: CrossAxisAlignment.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isolateLtr(
              '${result.width} × ${result.height} · '
              '${resizeFormatLabel(l10n, result.format)}',
            ),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}

class _SizeCell extends StatelessWidget {
  const _SizeCell({
    required this.label,
    required this.value,
    required this.alignment,
  });

  final String label;
  final String value;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: <Widget>[
        Text(label),
        Text(isolateLtr(value)),
      ],
    );
  }
}
