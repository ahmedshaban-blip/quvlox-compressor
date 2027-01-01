import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';

/// Equal-width selectable pill with zero width shift on tap and clean borders.
class VideoOptionTile extends StatelessWidget {
  const VideoOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final Color activeBg = isPrimary
        ? context.colors.primary
        : context.colors.accent;
    final Color activeFg = isPrimary
        ? context.colors.onPrimary
        : context.colors.onAccent;
    final Color background = selected ? activeBg : context.colors.surface;
    final Color borderColor = selected ? activeBg : context.colors.borderSubtle;
    final Color foreground = selected ? activeFg : context.colors.textPrimary;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppRadii.medium),
      child: InkWell(
        onTap: onTap,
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
