import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/preferences/filename_suffix_sanitizer.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/export_status_line.dart';
import '../../../../core/widgets/image_comparison.dart';
import '../../domain/entities/resized_image.dart';
import '../../domain/entities/resize_options.dart';
import '../../domain/entities/resize_source.dart';
import '../controllers/resize_picker_actions.dart';
import 'resize_export_action.dart';
import 'resize_result_footer.dart';
import 'resize_result_summary_card.dart';

/// Before/after result with save, share and a direct another-image picker.
class ResizeResultView extends StatelessWidget {
  const ResizeResultView({
    super.key,
    required this.source,
    required this.result,
    required this.status,
    required this.onSave,
    required this.onShare,
    required this.onPickAnother,
  });

  final ResizeSource source;
  final ResizedImage result;
  final ExportStatusKind status;
  final ResizeExportAction onSave;
  final ResizeExportAction onShare;
  final ResizePickAnotherAction onPickAnother;

  String get _extension => switch (result.format) {
    ResizeOutputFormat.jpeg => 'jpg',
    ResizeOutputFormat.png => 'png',
    ResizeOutputFormat.webp => 'webp',
    ResizeOutputFormat.sameAsOriginal => 'png',
  };

  String get _mimeType => switch (result.format) {
    ResizeOutputFormat.jpeg => 'image/jpeg',
    ResizeOutputFormat.png => 'image/png',
    ResizeOutputFormat.webp => 'image/webp',
    ResizeOutputFormat.sameAsOriginal => 'image/png',
  };

  String get _fileName => FilenameSuffixSanitizer.apply(
    '${source.baseName}.$_extension',
    '-resized',
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ResizeResultSummaryCard(result: result),
                    const SizedBox(height: AppSpacing.sm),
                    ImageComparison(
                      original: source.bytes,
                      result: result.bytes,
                      aspectRatio: result.width / result.height,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        ResizeResultFooter(
          result: result,
          fileName: _fileName,
          mimeType: _mimeType,
          status: status,
          onSave: onSave,
          onShare: onShare,
          onPickAnother: onPickAnother,
        ),
      ],
    );
  }
}
