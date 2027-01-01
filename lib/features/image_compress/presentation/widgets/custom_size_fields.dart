import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/source_image_info.dart';

/// Top-aligned, bordered width/height inputs that auto-compute the paired
/// dimension when aspect-ratio lock is enabled.
class CustomSizeFields extends StatefulWidget {
  const CustomSizeFields({
    super.key,
    required this.settings,
    required this.info,
    required this.onChanged,
  });

  final ImageCompressionSettings settings;
  final SourceImageInfo? info;
  final ValueChanged<ImageCompressionSettings> onChanged;

  @override
  State<CustomSizeFields> createState() => _CustomSizeFieldsState();
}

class _CustomSizeFieldsState extends State<CustomSizeFields> {
  late final TextEditingController _widthController;
  late final TextEditingController _heightController;
  bool _editingWidth = false;
  bool _editingHeight = false;

  @override
  void initState() {
    super.initState();
    _widthController = TextEditingController(
      text: widget.settings.customWidth?.toString() ?? '',
    );
    _heightController = TextEditingController(
      text: widget.settings.customHeight?.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant CustomSizeFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    final String wText = widget.settings.customWidth?.toString() ?? '';
    final String hText = widget.settings.customHeight?.toString() ?? '';
    if (!_editingWidth && _widthController.text != wText) {
      _widthController.text = wText;
    }
    if (!_editingHeight && _heightController.text != hText) {
      _heightController.text = hText;
    }
  }

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _onWidthChanged(String raw) {
    _editingWidth = true;
    final int? width = int.tryParse(raw.trim());
    final int? validW = width != null && width > 0 ? width : null;
    int? nextHeight = widget.settings.customHeight;
    final SourceImageInfo? src = widget.info;
    if (widget.settings.lockAspect &&
        validW != null &&
        src != null &&
        src.width > 0) {
      nextHeight = (validW * src.height / src.width).round().clamp(1, 99999);
      _heightController.text = nextHeight.toString();
    }
    widget.onChanged(
      widget.settings.copyWith(customWidth: validW, customHeight: nextHeight),
    );
    _editingWidth = false;
  }

  void _onHeightChanged(String raw) {
    _editingHeight = true;
    final int? height = int.tryParse(raw.trim());
    final int? validH = height != null && height > 0 ? height : null;
    int? nextWidth = widget.settings.customWidth;
    final SourceImageInfo? src = widget.info;
    if (widget.settings.lockAspect &&
        validH != null &&
        src != null &&
        src.height > 0) {
      nextWidth = (validH * src.width / src.height).round().clamp(1, 99999);
      _widthController.text = nextWidth.toString();
    }
    widget.onChanged(
      widget.settings.copyWith(customWidth: nextWidth, customHeight: validH),
    );
    _editingHeight = false;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle? labelStyle = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.colors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _LabeledNumberBox(
                label: l10n.sizeWidthLabel,
                controller: _widthController,
                onChanged: _onWidthChanged,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _LabeledNumberBox(
                label: l10n.sizeHeightLabel,
                controller: _heightController,
                onChanged: _onHeightChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.sizeLockAspect,
                style: labelStyle?.copyWith(color: context.colors.textPrimary),
              ),
            ),
            Switch(
              value: widget.settings.lockAspect,
              onChanged: (bool value) =>
                  widget.onChanged(widget.settings.copyWith(lockAspect: value)),
            ),
          ],
        ),
      ],
    );
  }
}

class _LabeledNumberBox extends StatelessWidget {
  const _LabeledNumberBox({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: context.colors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
