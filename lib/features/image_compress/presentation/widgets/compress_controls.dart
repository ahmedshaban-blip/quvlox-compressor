import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/image_format.dart';
import '../../domain/entities/source_image_info.dart';
import '../logic/image_compress_cubit.dart';
import 'compress_action_footer.dart';
import 'compress_hero_card.dart';
import 'format_choice_row.dart';
import 'image_output_notice.dart';
import 'image_size_controls.dart';
import 'quality_slider.dart';

/// Responsive settings layout: stacked cards on mobile, two-column preview +
/// controls on desktop, always anchored above a sticky estimate & CTA footer.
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

  static const double _desktopBreakpoint = 840;

  @override
  Widget build(BuildContext context) {
    final ImageCompressCubit cubit = context.read<ImageCompressCubit>();
    final List<Widget> settingsCards = <Widget>[
      QualitySlider(
        quality: settings.quality,
        onChanged: (int quality) =>
            cubit.updateSettings(settings.copyWith(quality: quality)),
      ),
      const SizedBox(height: AppSpacing.sm),
      ImageSizeControls(
        settings: settings,
        info: info,
        onChanged: (ImageCompressionSettings next) =>
            cubit.updateSettings(next),
      ),
      const SizedBox(height: AppSpacing.sm),
      FormatChoiceRow(
        format: settings.format,
        onChanged: (ImageFormat format) =>
            cubit.updateSettings(settings.copyWith(format: format)),
      ),
      const SizedBox(height: AppSpacing.sm),
      ImageOutputNotice(
        info: info,
        settings: settings,
        onChanged: (ImageCompressionSettings next) =>
            cubit.updateSettings(next),
      ),
    ];

    return Column(
      children: <Widget>[
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              if (constraints.maxWidth >= _desktopBreakpoint) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                CompressHeroCard(source: source, info: info),
                                const SizedBox(height: AppSpacing.sm),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.large,
                                    ),
                                    child: ColoredBox(
                                      color: context.colors.surface,
                                      child: Image.memory(
                                        source.bytes,
                                        fit: BoxFit.contain,
                                        gaplessPlayback: true,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            flex: 6,
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: settingsCards,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        CompressHeroCard(source: source, info: info),
                        const SizedBox(height: AppSpacing.sm),
                        ...settingsCards,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        CompressActionFooter(
          source: source,
          info: info,
          settings: settings,
          onCompress: cubit.run,
        ),
      ],
    );
  }
}
