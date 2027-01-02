import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_layout.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../l10n/generated/app_localizations.dart';
import 'home_batch_tile.dart';
import 'home_header.dart';
import 'home_image_action.dart';
import 'home_privacy_footer.dart';
import 'home_resize_tile.dart';
import 'home_stagger_item.dart';
import 'home_video_action.dart';

/// Main Home layout: balanced mobile stack and side-by-side desktop cards.
class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  static const double _wideBreakpoint = 600;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth >= _wideBreakpoint;
          final double contentWidth =
              constraints.maxWidth - (AppSpacing.lg * 2);
          final double columnWidth = contentWidth > AppLayout.contentMax
              ? AppLayout.contentMax
              : contentWidth.clamp(0, double.infinity);
          return SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - (AppSpacing.md * 2)).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    SizedBox(
                      width: columnWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const HomeHeader(),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.homeActionsLabel,
                            style: AppTypography.label.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          if (wide)
                            const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: HomeStaggerItem(
                                    index: 0,
                                    child: HomeImageAction(),
                                  ),
                                ),
                                SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: HomeStaggerItem(
                                    index: 1,
                                    child: HomeVideoAction(),
                                  ),
                                ),
                              ],
                            )
                          else ...<Widget>[
                            const HomeStaggerItem(
                              index: 0,
                              child: HomeImageAction(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            const HomeStaggerItem(
                              index: 1,
                              child: HomeVideoAction(),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          const HomeStaggerItem(
                            index: 2,
                            child: HomeBatchTile(),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const HomeStaggerItem(
                            index: 3,
                            child: HomeResizeTile(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: columnWidth,
                      child: const Padding(
                        padding: EdgeInsetsDirectional.only(top: AppSpacing.lg),
                        child: HomePrivacyFooter(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
