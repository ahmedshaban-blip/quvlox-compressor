import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../l10n/generated/app_localizations.dart';
import 'history_button.dart';
import 'settings_button.dart';
import 'theme_toggle_button.dart';

/// Home AppBar aligned to the 24dp body grid with a two-line brand lockup
/// (never truncates on narrow phones) and a compact utility icon capsule.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  static const double _barHeight = 64;

  @override
  Size get preferredSize => const Size.fromHeight(_barHeight + 1);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final List<String> parts = l10n.appTitle.split(' ');
    final String primaryName = parts.first;
    final String secondaryName = parts.length > 1
        ? parts.sublist(1).join(' ')
        : '';
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      toolbarHeight: _barHeight,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: colors.background,
      surfaceTintColor: colors.background,
      titleSpacing: AppSpacing.lg,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.medium),
            child: SizedBox(
              width: 34,
              height: 34,
              child: Transform.scale(
                scale: 1.12,
                child: Image.asset(
                  'assets/icon/new_app_icon.png',
                  fit: BoxFit.cover,
                  semanticLabel: l10n.appTitle,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  primaryName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title.copyWith(
                    fontFamily: AppTypography.displayFamily,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                    height: 1.05,
                    letterSpacing: -0.3,
                  ),
                ),
                if (secondaryName.isNotEmpty)
                  Text(
                    secondaryName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.numericSmall.copyWith(
                      fontFamily: AppTypography.uiFamily,
                      color: colors.textSecondary,
                      height: 1.15,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppRadii.large),
              border: Border.all(color: colors.borderSubtle),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                HistoryButton(),
                ThemeToggleButton(),
                SettingsButton(),
              ],
            ),
          ),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1),
      ),
    );
  }
}
