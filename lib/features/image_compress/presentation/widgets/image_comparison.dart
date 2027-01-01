import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_context.dart';

/// The original and the result in one frame: drag the handle to see what
/// changed, pinch to look closer at either.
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
  /// Where the divider sits, from 0 (all original) to 1 (all result).
  double _fraction = 0.5;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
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
                  _Handle(
                    key: const ValueKey<String>('comparison-handle'),
                    fraction: _fraction,
                    width: width,
                    color: colors.surfaceSubtle,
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
    );
  }
}

/// Keeps the original visible on the left of the divider.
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

/// The bar a person drags. Only the bar takes the horizontal drag, so the rest
/// of the picture keeps its pinch and pan.
class _Handle extends StatelessWidget {
  const _Handle({
    super.key,
    required this.fraction,
    required this.width,
    required this.color,
    required this.onDrag,
  });

  final double fraction;
  final double width;
  final Color color;
  final ValueChanged<double> onDrag;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: width * fraction - 22,
      top: 0,
      bottom: 0,
      width: 44,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (DragUpdateDetails details) =>
            onDrag(details.delta.dx),
        child: Center(
          child: Container(width: 3, height: double.infinity, color: color),
        ),
      ),
    );
  }
}
