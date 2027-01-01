import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../result/presentation/logic/result_export_cubit.dart';
import '../../domain/entities/compressed_image.dart';
import '../../domain/entities/compression_source.dart';
import '../logic/image_compress_cubit.dart';
import 'export_status_line.dart';
import 'image_comparison.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/widgets/size_line.dart';

/// What came out: the two sizes, the share that is gone, and what to do with
/// the file.
class CompressResultView extends StatelessWidget {
  const CompressResultView({
    super.key,
    required this.source,
    required this.result,
  });

  final CompressionSource source;
  final CompressedImage result;

  String get _fileName =>
      '${source.baseName}-compressed.${result.format.extension}';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int percent = (result.savedFraction * 100).round();
    final bool grew = result.savedBytes <= 0;
    final ResultExportCubit exporter = context.read<ResultExportCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          grew
              ? l10n.resultGrew
              // A percentage is a left-to-right run: in Arabic it otherwise
              // prints as "%98".
              : l10n.resultSaved(isolateLtr('$percent%')),
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: context.colors.primary),
        ),
        const SizedBox(height: AppSpacing.md),
        SizeLine(label: l10n.beforeLabel, bytes: result.originalByteSize),
        SizeLine(label: l10n.afterLabel, bytes: result.byteSize),
        const SizedBox(height: AppSpacing.md),
        ImageComparison(
          original: source.bytes,
          result: result.bytes,
          aspectRatio: result.width / result.height,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.imageComparisonHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${result.width} × ${result.height}',
          // Dimensions are a left-to-right run: in an Arabic paragraph the
          // bidi algorithm would otherwise print them reversed.
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: <Widget>[
            FilledButton(
              onPressed: () => exporter.save(
                bytes: result.bytes,
                fileName: _fileName,
                mimeType: result.format.mimeType,
              ),
              child: Text(l10n.saveAction),
            ),
            const SizedBox(width: AppSpacing.sm),
            OutlinedButton(
              onPressed: () => exporter.share(
                bytes: result.bytes,
                fileName: _fileName,
                mimeType: result.format.mimeType,
              ),
              child: Text(l10n.shareAction),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const ExportStatusLine(),
        const SizedBox(height: AppSpacing.lg),
        TextButton(
          onPressed: context.read<ImageCompressCubit>().reset,
          child: Text(l10n.compressAnother),
        ),
      ],
    );
  }
}
