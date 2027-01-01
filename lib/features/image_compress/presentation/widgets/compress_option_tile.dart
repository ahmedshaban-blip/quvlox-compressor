import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';

/// Equal-width selectable option pill whose width never shifts when selected.
class CompressOptionTile extends StatelessWidget {
  const CompressOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final Color background = !enabled
        ? context.colors.disabledBackground
        : selected
        ? context.colors.accent
        : context.colors.surface;
    final Color borderColor = !enabled
        ? context.colors.borderSubtle
        : selected
        ? context.colors.accent
        : context.colors.borderSubtle;
    final Color foreground = !enabled
        ? context.colors.disabledText
        : selected
        ? context.colors.onAccent
        : context.colors.textPrimary;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppRadii.medium),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          alignment: Alignment.center,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.medium),
            border: Border.all(color: borderColor),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
