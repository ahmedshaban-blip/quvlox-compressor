import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../result/presentation/logic/result_export_cubit.dart';
import '../../../result/presentation/logic/result_export_state.dart';

/// One line that says how saving or sharing went, in the user's language.
class ExportStatusLine extends StatelessWidget {
  const ExportStatusLine({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<ResultExportCubit, ResultExportState>(
      builder: (BuildContext context, ResultExportState state) {
        final (String text, Color colour) = switch (state) {
          ResultExportIdle() => ('', context.colors.textSecondary),
          ResultExportWorking() => (
            l10n.savingFile,
            context.colors.textSecondary,
          ),
          ResultExportSaved() => (l10n.savedLabel, context.colors.primary),
          ResultExportDenied() => (
            l10n.saveDeniedUseShare,
            Theme.of(context).colorScheme.error,
          ),
          ResultExportFailed(:final bool saving) => (
            saving ? l10n.saveFailedLabel : l10n.shareFailedLabel,
            Theme.of(context).colorScheme.error,
          ),
        };
        return Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colour),
        );
      },
    );
  }
}
