import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/resize_picker_actions.dart';
import '../logic/image_resize_cubit.dart';
import '../logic/image_resize_state.dart';
import 'resize_export_action.dart';
import 'resize_state_view.dart';
import '../../../../core/widgets/export_status_line.dart';

/// Listens for completion and renders the latest resize state.
class ResizeStateContent extends StatelessWidget {
  const ResizeStateContent({
    super.key,
    required this.exportStatus,
    required this.onSave,
    required this.onShare,
    required this.onPickAnother,
    this.onCompleted,
  });

  final ExportStatusKind exportStatus;
  final ResizeExportAction onSave;
  final ResizeExportAction onShare;
  final ResizePickAnotherAction onPickAnother;
  final ValueChanged<ImageResizeDone>? onCompleted;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageResizeCubit, ImageResizeState>(
      listenWhen: (ImageResizeState previous, ImageResizeState next) =>
          next is ImageResizeDone && previous is! ImageResizeDone,
      listener: (BuildContext context, ImageResizeState state) {
        if (state is ImageResizeDone) onCompleted?.call(state);
      },
      child: BlocBuilder<ImageResizeCubit, ImageResizeState>(
        builder: (BuildContext context, ImageResizeState state) =>
            ResizeStateView(
              state: state,
              exportStatus: exportStatus,
              onSave: onSave,
              onShare: onShare,
              onPickAnother: onPickAnother,
            ),
      ),
    );
  }
}
