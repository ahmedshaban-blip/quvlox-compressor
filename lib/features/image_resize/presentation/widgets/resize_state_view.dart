import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/resize_options.dart';
import '../../domain/entities/resize_source.dart';
import '../../domain/entities/resize_source_info.dart';
import '../../domain/entities/social_resize_preset.dart';
import '../controllers/resize_picker_actions.dart';
import '../logic/image_resize_cubit.dart';
import '../logic/image_resize_state.dart';
import 'resize_body.dart';
import 'resize_export_action.dart';
import 'resize_failure_view.dart';
import 'resize_progress_view.dart';
import 'resize_result_view.dart';
import '../../../../core/widgets/export_status_line.dart';

/// Builds the view appropriate to the current resize state.
class ResizeStateView extends StatelessWidget {
  const ResizeStateView({
    super.key,
    required this.state,
    required this.exportStatus,
    required this.onSave,
    required this.onShare,
    required this.onPickAnother,
  });

  final ImageResizeState state;
  final ExportStatusKind exportStatus;
  final ResizeExportAction onSave;
  final ResizeExportAction onShare;
  final ResizePickAnotherAction onPickAnother;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ImageResizeIdle() => const SizedBox.shrink(),
      ImageResizeReady(
        :final ResizeSource source,
        :final ResizeSourceInfo info,
        :final ResizeOptions options,
        :final SocialResizePlatform platform,
        :final SocialResizePreset? preset,
        :final bool hasUpscaleWarning,
      ) =>
        ResizeBody(
          source: source,
          info: info,
          options: options,
          platform: platform,
          selectedPreset: preset,
          hasUpscaleWarning: hasUpscaleWarning,
          onPlatformChanged: context.read<ImageResizeCubit>().selectPlatform,
          onPresetSelected: context.read<ImageResizeCubit>().selectPreset,
          onOptionsChanged: context.read<ImageResizeCubit>().updateOptions,
          onClamp: context.read<ImageResizeCubit>().clampToSource,
          onAllowUpscale: () => context.read<ImageResizeCubit>().updateOptions(
            options.copyWith(allowUpscale: true),
          ),
          onRun: context.read<ImageResizeCubit>().run,
        ),
      ImageResizeRunning() => const ResizeProgressView(),
      ImageResizeDone(:final ResizeSource source, :final result) =>
        ResizeResultView(
          source: source,
          result: result,
          status: exportStatus,
          onSave: onSave,
          onShare: onShare,
          onPickAnother: onPickAnother,
        ),
      ImageResizeFailed(:final code) => ResizeFailureView(
        code: code,
        onPickAnother: onPickAnother,
      ),
    };
  }
}
