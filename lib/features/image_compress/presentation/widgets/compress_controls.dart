import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/image_format.dart';
import '../../domain/entities/source_image_info.dart';
import '../logic/image_compress_cubit.dart';
import 'format_choice_row.dart';
import 'image_estimate_line.dart';
import 'image_info_line.dart';
import 'image_preview.dart';
import 'quality_slider.dart';
import 'image_output_notice.dart';
import 'image_size_controls.dart';

/// The three choices, and the button that runs them.
class CompressControls extends StatelessWidget {
  const CompressControls({
    super.key,
    required this.source,
    required this.settings,
    this.info,
  });

  final CompressionSource source;
  final ImageCompressionSettings settings;
  final SourceImageInfo? info;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ImageCompressCubit cubit = context.read<ImageCompressCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ImagePreview(bytes: source.bytes),
        const SizedBox(height: AppSpacing.lg),
        ImageInfoLine(source: source, info: info),
        QualitySlider(
          quality: settings.quality,
          onChanged: (int quality) =>
              cubit.updateSettings(settings.copyWith(quality: quality)),
        ),
        ImageSizeControls(
          settings: settings,
          onChanged: (ImageCompressionSettings next) =>
              cubit.updateSettings(next),
        ),
        FormatChoiceRow(
          format: settings.format,
          onChanged: (ImageFormat format) =>
              cubit.updateSettings(settings.copyWith(format: format)),
        ),
        ImageEstimateLine(source: source, info: info, settings: settings),
        ImageOutputNotice(
          info: info,
          settings: settings,
          onChanged: (ImageCompressionSettings next) =>
              cubit.updateSettings(next),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: cubit.run,
            child: Text(l10n.compressAction),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}
