import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/resize_options.dart';
import '../../domain/entities/resize_source.dart';
import '../../domain/entities/resize_source_info.dart';
import '../../domain/entities/social_resize_preset.dart';
import 'resize_action_footer.dart';
import 'resize_custom_dimensions_card.dart';
import 'resize_fit_mode_card.dart';
import 'resize_hero_card.dart';
import 'resize_live_preview_card.dart';
import 'resize_output_options_card.dart';
import 'social_preset_selector.dart';

/// Pure layout for the editable image resize flow.
class ResizeBody extends StatelessWidget {
  const ResizeBody({
    super.key,
    required this.source,
    required this.info,
    required this.options,
    required this.platform,
    required this.selectedPreset,
    required this.hasUpscaleWarning,
    required this.onPlatformChanged,
    required this.onPresetSelected,
    required this.onOptionsChanged,
    required this.onClamp,
    required this.onAllowUpscale,
    required this.onRun,
  });

  final ResizeSource source;
  final ResizeSourceInfo info;
  final ResizeOptions options;
  final SocialResizePlatform platform;
  final SocialResizePreset? selectedPreset;
  final bool hasUpscaleWarning;
  final ValueChanged<SocialResizePlatform> onPlatformChanged;
  final ValueChanged<SocialResizePreset> onPresetSelected;
  final ValueChanged<ResizeOptions> onOptionsChanged;
  final VoidCallback onClamp;
  final VoidCallback onAllowUpscale;
  final VoidCallback onRun;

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
                    ResizeHeroCard(source: source, info: info),
                    const SizedBox(height: AppSpacing.sm),
                    SocialPresetSelector(
                      platform: platform,
                      selectedPreset: selectedPreset,
                      onPlatformChanged: onPlatformChanged,
                      onPresetSelected: onPresetSelected,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ResizeCustomDimensionsCard(
                      options: options,
                      sourceInfo: info,
                      onChanged: onOptionsChanged,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ResizeFitModeCard(
                      mode: options.fitMode,
                      background: options.padBackground,
                      onModeChanged: (ResizeFitMode mode) => onOptionsChanged(
                        options.copyWith(fitMode: mode),
                      ),
                      onBackgroundChanged: (ResizePadBackground value) =>
                          onOptionsChanged(
                            options.copyWith(padBackground: value),
                          ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ResizeOutputOptionsCard(
                      options: options,
                      onChanged: onOptionsChanged,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ResizeLivePreviewCard(
                      bytes: source.bytes,
                      info: info,
                      options: options,
                      hasUpscaleWarning: hasUpscaleWarning,
                      onClamp: onClamp,
                      onAllowUpscale: onAllowUpscale,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        ResizeActionFooter(info: info, options: options, onRun: onRun),
      ],
    );
  }
}
