import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Original and compressed images in one frame with labeled corner badges,
/// a high-contrast draggable handle (48dp touch target), and pinch-to-zoom.
class ImageComparison extends StatefulWidget {
  const ImageComparison({
    super.key,
    required this.original,
    required this.result,
    required this.aspectRatio,
  });

  final Uint8List original;
  final Uint8List result;
  final double aspectRatio;

  @override
  State<ImageComparison> createState() => _ImageComparisonState();
}

class _ImageComparisonState extends State<ImageComparison> {
  double _fraction = 0.5;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.large),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.large),
            border: Border.all(color: colors.borderSubtle),
          ),
          child: InteractiveViewer(
            maxScale: 4,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double width = constraints.maxWidth;
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Image.memory(
                      widget.result,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                    ClipRect(
                      clipper: _LeftFraction(_fraction),
                      child: Image.memory(
                        widget.original,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                    ),
                    Positioned(
                      top: AppSpacing.xs,
                      left: AppSpacing.xs,
                      child: _CornerBadge(label: l10n.beforeLabel),
                    ),
                    Positioned(
                      top: AppSpacing.xs,
                      right: AppSpacing.xs,
                      child: _CornerBadge(label: l10n.afterLabel),
                    ),
                    _Handle(
                      key: const ValueKey<String>('comparison-handle'),
                      fraction: _fraction,
                      width: width,
                      colors: colors,
                      onDrag: (double dx) => setState(() {
                        _fraction = (_fraction + dx / width).clamp(0.0, 1.0);
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _LeftFraction extends CustomClipper<Rect> {
  const _LeftFraction(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_LeftFraction oldClipper) =>
      oldClipper.fraction != fraction;
}

class _CornerBadge extends StatelessWidget {
  const _CornerBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadii.small),
        border: Border.all(color: context.colors.borderSubtle),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: context.colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle({
    super.key,
    required this.fraction,
    required this.width,
    required this.colors,
    required this.onDrag,
  });

  final double fraction;
  final double width;
  final AppColors colors;
  final ValueChanged<double> onDrag;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: width * fraction - 24,
      top: 0,
      bottom: 0,
      width: 48,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (DragUpdateDetails details) =>
            onDrag(details.delta.dx),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: 3,
              height: double.infinity,
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                boxShadow: <BoxShadow>[
                  BoxShadow(color: colors.scrim, blurRadius: 4),
                ],
              ),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: colors.borderSubtle),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: colors.scrim,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.compare_arrows_rounded,
                size: 20,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
