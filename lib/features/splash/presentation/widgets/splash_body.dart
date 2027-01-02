import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_layout.dart';
import '../../../../core/theme/app_spacing.dart';
import 'splash_mark.dart';
import 'splash_trust_pill.dart';
import 'splash_wordmark.dart';

/// Pure layout composition for the splash screen; safe on narrow and 200% text scales.
class SplashBody extends StatelessWidget {
  const SplashBody({
    super.key,
    required this.logoProgress,
    required this.titleProgress,
    required this.taglineProgress,
    required this.pillProgress,
    required this.travel,
    required this.title,
    required this.tagline,
    required this.offlineBadge,
  });

  final double logoProgress;
  final double titleProgress;
  final double taglineProgress;
  final double pillProgress;
  final double travel;
  final String title;
  final String tagline;
  final String offlineBadge;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double markSize = (constraints.maxWidth * 0.28).clamp(
            84.0,
            116.0,
          );
          return SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.lg,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - (AppSpacing.lg * 2),
                maxWidth: AppLayout.contentMax,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const SizedBox(height: AppSpacing.xl),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SplashMark(progress: logoProgress, size: markSize),
                        const SizedBox(height: AppSpacing.lg),
                        SplashWordmark(
                          title: title,
                          tagline: tagline,
                          titleProgress: titleProgress,
                          taglineProgress: taglineProgress,
                          travel: travel,
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: AppSpacing.xl,
                        bottom: AppSpacing.lg,
                      ),
                      child: SplashTrustPill(
                        label: offlineBadge,
                        progress: pillProgress,
                        travel: travel,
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
