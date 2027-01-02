import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resize_options.dart';
import '../../domain/entities/resize_source_info.dart';

/// The two editable pixel dimensions.
class ResizeDimensionFields extends StatefulWidget {
  const ResizeDimensionFields({
    super.key,
    required this.options,
    required this.sourceInfo,
    required this.onChanged,
  });

  final ResizeOptions options;
  final ResizeSourceInfo sourceInfo;
  final ValueChanged<ResizeOptions> onChanged;

  @override
  State<ResizeDimensionFields> createState() => _ResizeDimensionFieldsState();
}

class _ResizeDimensionFieldsState extends State<ResizeDimensionFields> {
  late final TextEditingController _width;
  late final TextEditingController _height;

  @override
  void initState() {
    super.initState();
    _width = TextEditingController(text: widget.options.targetWidth.toString());
    _height = TextEditingController(
      text: widget.options.targetHeight.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant ResizeDimensionFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(_width, widget.options.targetWidth);
    _sync(_height, widget.options.targetHeight);
  }

  void _sync(TextEditingController controller, int value) {
    if (value < 1) return;
    final String text = value.toString();
    if (controller.text == text) return;
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _updateWidth(String raw) {
    final int? width = int.tryParse(raw);
    if (width == null || width < 1) {
      widget.onChanged(widget.options.copyWith(targetWidth: 0));
      return;
    }
    final int height = widget.options.lockAspect
        ? (width * widget.sourceInfo.height / widget.sourceInfo.width).round()
        : widget.options.targetHeight;
    if (height < 1) return;
    widget.onChanged(
      widget.options.copyWith(targetWidth: width, targetHeight: height),
    );
  }

  void _updateHeight(String raw) {
    final int? height = int.tryParse(raw);
    if (height == null || height < 1) {
      widget.onChanged(widget.options.copyWith(targetHeight: 0));
      return;
    }
    final int width = widget.options.lockAspect
        ? (height * widget.sourceInfo.width / widget.sourceInfo.height).round()
        : widget.options.targetWidth;
    if (width < 1) return;
    widget.onChanged(
      widget.options.copyWith(targetWidth: width, targetHeight: height),
    );
  }

  @override
  void dispose() {
    _width.dispose();
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: TextField(
            controller: _width,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.resizeWidth,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.medium),
              ),
            ),
            onChanged: _updateWidth,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: TextField(
            controller: _height,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.resizeHeight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.medium),
              ),
            ),
            onChanged: _updateHeight,
          ),
        ),
      ],
    );
  }
}
