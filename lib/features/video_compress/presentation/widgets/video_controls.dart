import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/video_options.dart';
import '../../domain/entities/video_preset.dart';
import '../../domain/entities/video_source.dart';
import '../logic/video_compress_cubit.dart';
import 'preset_row.dart';
import 'video_action_footer.dart';
import 'video_hero_card.dart';
import 'video_options_panel.dart';

/// Responsive video settings layout: stacked cards on mobile, two-column on
/// desktop, always anchored above a sticky estimate & CTA footer.
class VideoControls extends StatelessWidget {
  const VideoControls({
    super.key,
    required this.info,
    required this.settings,
    required this.source,
    this.interrupted = false,
  });

  final VideoInfo info;
  final VideoSource source;
  final bool interrupted;
  final VideoCompressionSettings settings;

  static const double _desktopBreakpoint = 840;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final VideoCompressCubit cubit = context.read<VideoCompressCubit>();
    final Widget? interruptedBanner = interrupted
        ? Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: context.colors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadii.medium),
                border: Border.all(
                  color: context.colors.warning.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: context.colors.warning,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.videoInterrupted,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.colors.warning,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        : null;

    return Column(
      children: <Widget>[
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool desktop = constraints.maxWidth >= _desktopBreakpoint;
              if (desktop) {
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
                                VideoHeroCard(info: info, source: source),
                                if (interruptedBanner != null) ...<Widget>[
                                  const SizedBox(height: AppSpacing.sm),
                                  interruptedBanner,
                                ],
                                const SizedBox(height: AppSpacing.sm),
                                PresetRow(
                                  info: info,
                                  preset: settings.preset,
                                  onChanged: (VideoPreset preset) =>
                                      cubit.updateSettings(
                                        settings.copyWith(
                                          preset: preset,
                                          clearCustom: true,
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
                              child: VideoOptionsPanel(
                                settings: settings,
                                initiallyExpanded: true,
                                onChanged: (VideoCompressionSettings next) =>
                                    cubit.updateSettings(
                                      next.copyWith(
                                        removeAudio:
                                            next.options.audio ==
                                            AudioOption.remove,
                                      ),
                                    ),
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
                        VideoHeroCard(info: info, source: source),
                        const SizedBox(height: AppSpacing.sm),
                        ?interruptedBanner,
                        PresetRow(
                          info: info,
                          preset: settings.preset,
                          onChanged: (VideoPreset preset) =>
                              cubit.updateSettings(
                                settings.copyWith(
                                  preset: preset,
                                  clearCustom: true,
                                ),
                              ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        VideoOptionsPanel(
                          settings: settings,
                          onChanged: (VideoCompressionSettings next) =>
                              cubit.updateSettings(
                                next.copyWith(
                                  removeAudio:
                                      next.options.audio == AudioOption.remove,
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        VideoActionFooter(
          info: info,
          source: source,
          preset: settings.preset,
          onCompress: cubit.run,
        ),
      ],
    );
  }
}
