import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/export_status_line.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../logic/image_resize_cubit.dart';
import '../controllers/resize_picker_actions.dart';
import '../logic/image_resize_state.dart';
import '../widgets/resize_export_action.dart';
import '../widgets/resize_state_content.dart';

/// Composition root for the image resize screen.
class ResizeScreen extends StatelessWidget {
  const ResizeScreen({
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: BlocBuilder<ImageResizeCubit, ImageResizeState>(
          buildWhen: (ImageResizeState previous, ImageResizeState next) =>
              (previous is ImageResizeDone) != (next is ImageResizeDone),
          builder: (BuildContext context, ImageResizeState state) => Text(
            state is ImageResizeDone ? l10n.resultTitle : l10n.resizeTitle,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: context.colors.borderSubtle,
          ),
        ),
      ),
      body: SafeArea(
        child: ResizeStateContent(
          exportStatus: exportStatus,
          onSave: onSave,
          onShare: onShare,
          onPickAnother: onPickAnother,
          onCompleted: onCompleted,
        ),
      ),
    );
  }
}
