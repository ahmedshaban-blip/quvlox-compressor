import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../media_pick/domain/entities/media_pick_failure.dart';
import '../../../media_pick/domain/entities/picked_media.dart';
import '../../../media_pick/domain/services/media_picker.dart';
import '../../../media_pick/presentation/logic/pick_failure_message.dart';
import '../../../result/presentation/logic/result_export_cubit.dart';
import '../../domain/entities/compressed_image.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../logic/image_compress_cubit.dart';
import 'export_status_line.dart';
import '../../../../core/widgets/image_comparison.dart';

/// Compression outcome fitted cleanly above the fold: semantic summary card
/// (warning when larger, success when smaller), flexible before/after splitter,
/// and sticky Save/Share/Another footer.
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

  Future<void> _pickAnother(BuildContext context) async {
    try {
      final PickedMedia? media = await RepositoryProvider.of<MediaPicker>(
        context,
      ).pickImage();
      if (media == null || !context.mounted) return;
      context.read<ImageCompressCubit>().choose(
        CompressionSource(bytes: media.bytes, fileName: media.fileName),
        initialSettings: const ImageCompressionSettings(),
      );
    } on MediaPickFailure catch (failure) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            pickFailureMessage(AppLocalizations.of(context), failure.code),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int percent = (result.savedFraction * 100).round();
    final bool grew = result.savedBytes <= 0;
    final int grewPercent = result.originalByteSize == 0
        ? 0
        : (((result.byteSize - result.originalByteSize) /
                      result.originalByteSize) *
                  100)
              .round();
    final Color statusColor = grew
        ? context.colors.warning
        : context.colors.success;
    final ResultExportCubit exporter = context.read<ResultExportCubit>();
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      children: <Widget>[
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _ResultSummaryCard(
                      grew: grew,
                      statusColor: statusColor,
                      headline: grew
                          ? l10n.resultGrew
                          : l10n.resultSaved(isolateLtr('$percent%')),
                      deltaText: grew
                          ? isolateLtr('+$grewPercent%')
                          : isolateLtr('−$percent%'),
                      beforeLabel: l10n.beforeLabel,
                      beforeSize: formatByteSize(result.originalByteSize),
                      afterLabel: l10n.afterLabel,
                      afterSize: formatByteSize(result.byteSize),
                      dimensions: '${result.width} × ${result.height}',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Expanded(
                      child: Center(
                        child: ImageComparison(
                          original: source.bytes,
                          result: result.bytes,
                          aspectRatio: result.width / result.height,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.imageComparisonHint,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _ResultActionFooter(
          saveLabel: l10n.saveAction,
          shareLabel: l10n.shareAction,
          anotherLabel: l10n.compressAnother,
          onSave: () => exporter.save(
            bytes: result.bytes,
            fileName: _fileName,
            mimeType: result.format.mimeType,
          ),
          onShare: () => exporter.share(
            bytes: result.bytes,
            fileName: _fileName,
            mimeType: result.format.mimeType,
          ),
          onAnother: () => _pickAnother(context),
        ),
      ],
    );
  }
}

class _ResultSummaryCard extends StatelessWidget {
  const _ResultSummaryCard({
    required this.grew,
    required this.statusColor,
    required this.headline,
    required this.deltaText,
    required this.beforeLabel,
    required this.beforeSize,
    required this.afterLabel,
    required this.afterSize,
    required this.dimensions,
  });

  final bool grew;
  final Color statusColor;
  final String headline;
  final String deltaText;
  final String beforeLabel;
  final String beforeSize;
  final String afterLabel;
  final String afterSize;
  final String dimensions;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(
          color: grew ? statusColor : context.colors.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                grew
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline_rounded,
                size: 22,
                color: statusColor,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  headline,
                  style: textTheme.titleSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.small),
                  border: Border.all(color: statusColor),
                ),
                child: Text(
                  deltaText,
                  textDirection: TextDirection.ltr,
                  style: textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xxs,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    beforeLabel,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    beforeSize,
                    textDirection: TextDirection.ltr,
                    style: textTheme.labelLarge?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: context.colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    afterLabel,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    afterSize,
                    textDirection: TextDirection.ltr,
                    style: textTheme.labelLarge?.copyWith(
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Text(
                dimensions,
                textDirection: TextDirection.ltr,
                style: textTheme.bodySmall?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultActionFooter extends StatelessWidget {
  const _ResultActionFooter({
    required this.saveLabel,
    required this.shareLabel,
    required this.anotherLabel,
    required this.onSave,
    required this.onShare,
    required this.onAnother,
  });

  final String saveLabel;
  final String shareLabel;
  final String anotherLabel;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onAnother;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.surfaceElevated,
        border: Border(top: BorderSide(color: context.colors.borderSubtle)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const ExportStatusLine(),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onSave,
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: Text(saveLabel),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onShare,
                      icon: const Icon(Icons.share_outlined, size: 18),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.medium),
                        ),
                        side: BorderSide(color: context.colors.borderSubtle),
                        foregroundColor: context.colors.textPrimary,
                      ),
                      label: Text(shareLabel),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              TextButton(onPressed: onAnother, child: Text(anotherLabel)),
            ],
          ),
        ),
      ),
    );
  }
}
