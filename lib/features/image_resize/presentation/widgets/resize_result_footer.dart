import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/export_status_line.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resized_image.dart';
import 'resize_export_action.dart';
import '../controllers/resize_picker_actions.dart';

class ResizeResultFooter extends StatelessWidget {
  const ResizeResultFooter({
    super.key,
    required this.result,
    required this.fileName,
    required this.mimeType,
    required this.status,
    required this.onSave,
    required this.onShare,
    required this.onPickAnother,
  });

  final ResizedImage result;
  final String fileName;
  final String mimeType;
  final ExportStatusKind status;
  final ResizeExportAction onSave;
  final ResizeExportAction onShare;
  final ResizePickAnotherAction onPickAnother;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated,
        border: Border(top: BorderSide(color: context.colors.borderSubtle)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ExportStatusLine(status: status),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onSave(result, fileName, mimeType),
                      icon: const Icon(Icons.download_rounded),
                      label: Text(l10n.saveAction),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => onShare(result, fileName, mimeType),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.shareAction),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => onPickAnother(context),
                child: Text(l10n.compressAnother),
              ),
              Text(
                isolateLtr('${result.width} × ${result.height}'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
