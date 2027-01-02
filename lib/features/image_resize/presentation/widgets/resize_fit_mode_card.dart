import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resize_options.dart';
import 'resize_labels.dart';

/// Fit behavior and the background used for padded outputs.
class ResizeFitModeCard extends StatelessWidget {
  const ResizeFitModeCard({
    super.key,
    required this.mode,
    required this.background,
    required this.onModeChanged,
    required this.onBackgroundChanged,
  });

  final ResizeFitMode mode;
  final ResizePadBackground background;
  final ValueChanged<ResizeFitMode> onModeChanged;
  final ValueChanged<ResizePadBackground> onBackgroundChanged;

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            resizeFitModeLabel(l10n, mode),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              for (final ResizeFitMode item in ResizeFitMode.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.xxs,
                    ),
                    child: ChoiceChip(
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          resizeFitModeLabel(l10n, item),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      selected: item == mode,
                      onSelected: (_) => onModeChanged(item),
                    ),
                  ),
                ),
            ],
          ),
          if (mode == ResizeFitMode.pad) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (final ResizePadBackground item
                    in ResizePadBackground.values)
                  ChoiceChip(
                    label: Text(resizeBackgroundLabel(l10n, item)),
                    selected: item == background,
                    onSelected: (_) => onBackgroundChanged(item),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
