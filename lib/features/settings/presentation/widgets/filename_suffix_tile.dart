import 'package:material_ui/material_ui.dart';

import '../../../../core/preferences/filename_suffix_sanitizer.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Validated input row for the saved output filename suffix.
class FilenameSuffixTile extends StatefulWidget {
  const FilenameSuffixTile({
    super.key,
    required this.suffix,
    required this.onSave,
  });

  final String suffix;
  final Future<bool> Function(String rawSuffix) onSave;

  @override
  State<FilenameSuffixTile> createState() => _FilenameSuffixTileState();
}

class _FilenameSuffixTileState extends State<FilenameSuffixTile> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.suffix);
  }

  @override
  void didUpdateWidget(covariant FilenameSuffixTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.suffix != widget.suffix &&
        _controller.text != widget.suffix) {
      _controller.text = widget.suffix;
      _errorText = null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String raw = _controller.text;
    if (FilenameSuffixSanitizer.validate(raw) == null) {
      setState(() => _errorText = l10n.settingsFilenameSuffixInvalid);
      return;
    }
    final bool saved = await widget.onSave(raw);
    if (!mounted) return;
    setState(
      () => _errorText = saved ? null : l10n.settingsFilenameSuffixInvalid,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.settingsFilenameSuffixLabel,
          style: AppTypography.body.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.settingsFilenameSuffixHint,
          style: AppTypography.label.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: _controller,
                maxLength: FilenameSuffixSanitizer.maxLength,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  isDense: true,
                  errorText: _errorText,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            FilledButton.tonal(
              onPressed: _submit,
              child: Text(l10n.settingsSaveSuffixAction),
            ),
          ],
        ),
      ],
    );
  }
}
